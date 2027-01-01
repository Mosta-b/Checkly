import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/usecases/delete_entry.dart';
import 'package:checkly/features/entries/domain/usecases/sign_entry.dart';
import 'package:checkly/features/entries/domain/usecases/unsign_entry.dart';
import 'package:checkly/features/entries/domain/usecases/watch_entries.dart';
import 'package:checkly/features/pdf_export/domain/usecases/print_entry.dart';

part 'entries_event.dart';
part 'entries_state.dart';

/// App-wide list of documents (pending + archive). It listens to the
/// repository stream, so anything saved anywhere shows up here by itself.
class EntriesBloc extends Bloc<EntriesEvent, EntriesState> {
  EntriesBloc({
    required WatchEntries watchEntries,
    required DeleteEntry deleteEntry,
    required SignEntry signEntry,
    required UnsignEntry unsignEntry,
    required PrintEntry printEntry,
  })  : _watchEntries = watchEntries,
        _deleteEntry = deleteEntry,
        _signEntry = signEntry,
        _unsignEntry = unsignEntry,
        _printEntry = printEntry,
        super(const EntriesState()) {
    on<EntriesSubscriptionRequested>(_onSubscription);
    on<EntryDeleted>((e, emit) async => _report(emit, await _deleteEntry(e.entry)));
    on<EntrySigned>((e, emit) async => _report(emit, await _signEntry(e.entry)));
    on<EntryUnsigned>((e, emit) async => _report(emit, await _unsignEntry(e.entry)));
    on<EntryPrintRequested>(_onPrint);
  }

  final WatchEntries _watchEntries;
  final DeleteEntry _deleteEntry;
  final SignEntry _signEntry;
  final UnsignEntry _unsignEntry;
  final PrintEntry _printEntry;

  Future<void> _onSubscription(
    EntriesSubscriptionRequested event,
    Emitter<EntriesState> emit,
  ) async {
    emit(state.copyWith(status: EntriesStatus.loading));
    await emit.forEach<Either<Failure, List<Entry>>>(
      _watchEntries(),
      onData: (result) => result.fold(
        (failure) => state.copyWith(status: EntriesStatus.failure, message: failure.message),
        (entries) => state.copyWith(status: EntriesStatus.loaded, entries: entries),
      ),
    );
  }

  Future<void> _onPrint(EntryPrintRequested event, Emitter<EntriesState> emit) async {
    final result = await _printEntry(EntryDocumentParams(event.template, event.entry));
    _report(emit, result);
  }

  /// Shows a one-off error message (snackbar); success needs nothing because
  /// the repository stream refreshes the list.
  void _report(Emitter<EntriesState> emit, Either<Failure, Object?> result) {
    result.fold((failure) => emit(state.copyWith(message: failure.message)), (_) {});
  }
}
