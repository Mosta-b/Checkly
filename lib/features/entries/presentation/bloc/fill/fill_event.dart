part of 'fill_bloc.dart';

sealed class FillEvent extends Equatable {
  const FillEvent();

  @override
  List<Object?> get props => [];
}

/// Open a document: [entry] null = brand new one.
final class FillStarted extends FillEvent {
  const FillStarted(this.template, {this.entry});

  final ChecklistTemplate template;
  final Entry? entry;

  @override
  List<Object?> get props => [template, entry];
}

/// Tap on C or NC. Tapping the selected answer again clears it.
final class FillAnswerSet extends FillEvent {
  const FillAnswerSet(this.key, this.answer);

  final String key;
  final Answer answer;

  @override
  List<Object?> get props => [key, answer];
}

/// "Tout C": sets C on every unanswered line of the section.
final class FillSectionMarkedAllC extends FillEvent {
  const FillSectionMarkedAllC(this.sectionIndex);

  final int sectionIndex;

  @override
  List<Object?> get props => [sectionIndex];
}

final class FillNoteChanged extends FillEvent {
  const FillNoteChanged(this.key, this.text);

  final String key;
  final String text;

  @override
  List<Object?> get props => [key, text];
}

final class FillFieldChanged extends FillEvent {
  const FillFieldChanged(this.key, this.text);

  final String key;
  final String text;

  @override
  List<Object?> get props => [key, text];
}

final class FillCommentChanged extends FillEvent {
  const FillCommentChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class FillDateChanged extends FillEvent {
  const FillDateChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

/// Author for this document. If no default author is saved yet in
/// Réglages, it is also saved there.
final class FillInspectorChanged extends FillEvent {
  const FillInspectorChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// Highlight the lines still unanswered (after the user chose "Compléter").
final class FillMissingHighlighted extends FillEvent {
  const FillMissingHighlighted();
}

/// Internal: debounced autosave.
final class FillSaveRequested extends FillEvent {
  const FillSaveRequested();
}

final class FillPrintRequested extends FillEvent {
  const FillPrintRequested();
}

final class FillShareRequested extends FillEvent {
  const FillShareRequested();
}
