part of 'entries_bloc.dart';

sealed class EntriesEvent extends Equatable {
  const EntriesEvent();

  @override
  List<Object?> get props => [];
}

final class EntriesSubscriptionRequested extends EntriesEvent {
  const EntriesSubscriptionRequested();
}

final class EntryDeleted extends EntriesEvent {
  const EntryDeleted(this.entry);

  final Entry entry;

  @override
  List<Object?> get props => [entry];
}

final class EntrySigned extends EntriesEvent {
  const EntrySigned(this.entry);

  final Entry entry;

  @override
  List<Object?> get props => [entry];
}

final class EntryUnsigned extends EntriesEvent {
  const EntryUnsigned(this.entry);

  final Entry entry;

  @override
  List<Object?> get props => [entry];
}

final class EntryPrintRequested extends EntriesEvent {
  const EntryPrintRequested(this.template, this.entry);

  final ChecklistTemplate template;
  final Entry entry;

  @override
  List<Object?> get props => [template, entry];
}
