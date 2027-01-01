part of 'entries_bloc.dart';

enum EntriesStatus { initial, loading, loaded, failure }

class EntriesState extends Equatable {
  const EntriesState({
    this.status = EntriesStatus.initial,
    this.entries = const [],
    this.message,
  });

  final EntriesStatus status;
  final List<Entry> entries;

  /// One-off message (error). Cleared by the next emission.
  final String? message;

  List<Entry> get notPrinted =>
      entries.where((e) => e.status == EntryStatus.draft).toList();
  List<Entry> get printedWaiting =>
      entries.where((e) => e.status == EntryStatus.printed).toList();
  List<Entry> get pending =>
      entries.where((e) => e.status != EntryStatus.signed).toList();
  List<Entry> get archived =>
      entries.where((e) => e.status == EntryStatus.signed).toList();

  EntriesState copyWith({
    EntriesStatus? status,
    List<Entry>? entries,
    String? message,
  }) {
    return EntriesState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, entries, message];
}
