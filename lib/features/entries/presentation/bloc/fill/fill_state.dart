part of 'fill_bloc.dart';

enum FillStatus { initial, ready }

/// One-off result of a print request (cleared by the next emission).
enum FillOutcome { printedPending }

class FillState extends Equatable {
  const FillState({
    this.status = FillStatus.initial,
    this.template,
    this.entry,
    this.highlightMissing = false,
    this.outcome,
    this.message,
  });

  final FillStatus status;
  final ChecklistTemplate? template;
  final Entry? entry;
  final bool highlightMissing;
  final FillOutcome? outcome;
  final String? message;

  bool get isReadOnly => entry?.status == EntryStatus.signed;

  int get answeredCount => entry?.answers.length ?? 0;

  /// Keys ("section.item") of lines without any answer, in form order.
  List<String> get missingKeys {
    final t = template;
    final e = entry;
    if (t == null || e == null) return const [];
    final out = <String>[];
    for (var si = 0; si < t.sections.length; si++) {
      for (var ii = 0; ii < t.sections[si].items.length; ii++) {
        final k = Entry.key(si, ii);
        if (!e.answers.containsKey(k)) out.add(k);
      }
    }
    return out;
  }

  FillState copyWith({
    FillStatus? status,
    ChecklistTemplate? template,
    Entry? entry,
    bool? highlightMissing,
    FillOutcome? outcome,
    String? message,
  }) {
    return FillState(
      status: status ?? this.status,
      template: template ?? this.template,
      entry: entry ?? this.entry,
      highlightMissing: highlightMissing ?? this.highlightMissing,
      outcome: outcome,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, template, entry, highlightMissing, outcome, message];
}
