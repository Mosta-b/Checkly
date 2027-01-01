import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/usecases/create_entry.dart';
import 'package:checkly/features/entries/domain/usecases/save_entry.dart';
import 'package:checkly/features/pdf_export/domain/usecases/print_entry.dart';
import 'package:checkly/features/pdf_export/domain/usecases/share_entry_pdf.dart';
import 'package:checkly/features/settings/domain/usecases/get_inspector_name.dart';
import 'package:checkly/features/settings/domain/usecases/set_inspector_name.dart';

part 'fill_event.dart';
part 'fill_state.dart';

/// One open document. Every change is applied immediately (UI never waits)
/// and saved ~0.5 s later, so nothing is lost if the app is closed.
class FillBloc extends Bloc<FillEvent, FillState> {
  FillBloc({
    required CreateEntry createEntry,
    required SaveEntry saveEntry,
    required PrintEntry printEntry,
    required ShareEntryPdf shareEntryPdf,
    required GetInspectorName getInspectorName,
    required SetInspectorName setInspectorName,
  })  : _createEntry = createEntry,
        _saveEntry = saveEntry,
        _printEntry = printEntry,
        _shareEntryPdf = shareEntryPdf,
        _getInspectorName = getInspectorName,
        _setInspectorName = setInspectorName,
        super(const FillState()) {
    on<FillStarted>(_onStarted);
    on<FillAnswerSet>((e, emit) => _apply(emit, (en) {
          final answers = Map<String, Answer>.of(en.answers);
          if (answers[e.key] == e.answer) {
            answers.remove(e.key); // tap again = clear
          } else {
            answers[e.key] = e.answer;
          }
          return en.copyWith(answers: answers);
        }));
    on<FillSectionMarkedAllC>(_onAllC);
    on<FillNoteChanged>((e, emit) => _apply(
          emit,
          (en) => en.copyWith(notes: {...en.notes, e.key: e.text}),
        ));
    on<FillFieldChanged>((e, emit) => _apply(
          emit,
          (en) => en.copyWith(fields: {...en.fields, e.key: e.text}),
        ));
    on<FillCommentChanged>((e, emit) => _apply(emit, (en) => en.copyWith(comment: e.text)));
    on<FillDateChanged>((e, emit) => _apply(emit, (en) => en.copyWith(inspectionDate: e.date)));
    on<FillInspectorChanged>(_onInspectorChanged);
    on<FillMissingHighlighted>((e, emit) => emit(state.copyWith(highlightMissing: true)));
    on<FillSaveRequested>((e, emit) => _flush());
    on<FillPrintRequested>(_onPrint);
    on<FillShareRequested>(_onShare);
  }

  final CreateEntry _createEntry;
  final SaveEntry _saveEntry;
  final PrintEntry _printEntry;
  final ShareEntryPdf _shareEntryPdf;
  final GetInspectorName _getInspectorName;
  final SetInspectorName _setInspectorName;

  Timer? _saveTimer;
  bool _dirty = false;

  // ----------------------------------------------------------------- start
  Future<void> _onStarted(FillStarted event, Emitter<FillState> emit) async {
    var entry = event.entry;
    if (entry == null) {
      // New document: author comes from Réglages, date = today.
      final name = (await _getInspectorName(const NoParams())).getOrElse(() => '');
      entry = _createEntry(templateId: event.template.id, inspector: name);
    }
    emit(state.copyWith(status: FillStatus.ready, template: event.template, entry: entry));
  }

  // ---------------------------------------------------------------- change
  /// Every change goes through here: ignored when signed (read-only), flips a
  /// printed paper back to "not printed" (the paper no longer matches),
  /// then schedules the autosave.
  void _apply(Emitter<FillState> emit, Entry Function(Entry) change) {
    final current = state.entry;
    if (current == null || state.isReadOnly) return;

    var next = change(current);
    if (next.status == EntryStatus.printed) {
      next = next.copyWith(status: EntryStatus.draft, clearPrintedAt: true);
    }
    _dirty = true;
    emit(state.copyWith(entry: next));
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      if (!isClosed) add(const FillSaveRequested());
    });
  }

  Future<void> _flush() async {
    _saveTimer?.cancel();
    final entry = state.entry;
    if (!_dirty || entry == null) return;
    _dirty = false;
    await _saveEntry(entry.copyWith(updatedAt: DateTime.now()));
  }

  void _onAllC(FillSectionMarkedAllC event, Emitter<FillState> emit) {
    final t = state.template;
    if (t == null) return;
    final section = t.sections[event.sectionIndex];
    _apply(emit, (en) {
      final answers = Map<String, Answer>.of(en.answers);
      for (var i = 0; i < section.items.length; i++) {
        answers.putIfAbsent(Entry.key(event.sectionIndex, i), () => Answer.c);
      }
      return en.copyWith(answers: answers);
    });
  }

  Future<void> _onInspectorChanged(
    FillInspectorChanged event,
    Emitter<FillState> emit,
  ) async {
    _apply(emit, (en) => en.copyWith(inspector: event.name));
    final saved = (await _getInspectorName(const NoParams())).getOrElse(() => '');
    if (saved.isEmpty) await _setInspectorName(event.name); // remember it
  }

  // -------------------------------------------------------- print / share
  Future<void> _onPrint(FillPrintRequested event, Emitter<FillState> emit) async {
    final template = state.template;
    if (template == null) return;
    await _flush();
    final entry = state.entry!;
    final wasDraft = entry.status == EntryStatus.draft;

    final result = await _printEntry(EntryDocumentParams(template, entry));
    result.fold(
      (failure) => emit(state.copyWith(entry: entry, message: failure.message)),
      (printed) {
        if (printed && wasDraft) {
          // Mirror what PrintEntry saved, so the screen shows the new status.
          emit(state.copyWith(
            entry: entry.copyWith(status: EntryStatus.printed, printedAt: DateTime.now()),
            outcome: FillOutcome.printedPending,
          ));
        }
      },
    );
  }

  Future<void> _onShare(FillShareRequested event, Emitter<FillState> emit) async {
    final template = state.template;
    if (template == null) return;
    await _flush();
    final result = await _shareEntryPdf(EntryDocumentParams(template, state.entry!));
    result.fold((failure) => emit(state.copyWith(message: failure.message)), (_) {});
  }

  @override
  Future<void> close() async {
    _saveTimer?.cancel();
    await _flush(); // leaving the screen never loses a change
    return super.close();
  }
}
