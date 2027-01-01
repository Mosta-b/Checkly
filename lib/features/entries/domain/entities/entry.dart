import 'package:equatable/equatable.dart';

/// draft = filled but not printed, printed = on paper waiting for signature,
/// signed = signed paper is in the archive.
enum EntryStatus { draft, printed, signed }

enum Answer { c, nc }

/// One filled-in checklist (immutable; use [copyWith]).
class Entry extends Equatable {
  const Entry({
    required this.id,
    required this.templateId,
    required this.inspectionDate,
    required this.inspector,
    required this.createdAt,
    required this.updatedAt,
    this.status = EntryStatus.draft,
    this.fields = const {},
    this.answers = const {},
    this.notes = const {},
    this.comment = '',
    this.printedAt,
    this.signedAt,
  });

  final String id;
  final String templateId;
  final DateTime inspectionDate;
  final String inspector;
  final DateTime createdAt;
  final DateTime updatedAt;
  final EntryStatus status;
  final Map<String, String> fields; // template field key -> value
  final Map<String, Answer> answers; // "section.item" -> C / NC
  final Map<String, String> notes; // "section.item" -> observation
  final String comment;
  final DateTime? printedAt;
  final DateTime? signedAt;

  static String key(int section, int item) => '$section.$item';

  Entry copyWith({
    DateTime? inspectionDate,
    String? inspector,
    DateTime? updatedAt,
    EntryStatus? status,
    Map<String, String>? fields,
    Map<String, Answer>? answers,
    Map<String, String>? notes,
    String? comment,
    DateTime? printedAt,
    DateTime? signedAt,
    bool clearPrintedAt = false,
    bool clearSignedAt = false,
  }) {
    return Entry(
      id: id,
      templateId: templateId,
      createdAt: createdAt,
      inspectionDate: inspectionDate ?? this.inspectionDate,
      inspector: inspector ?? this.inspector,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      fields: fields ?? this.fields,
      answers: answers ?? this.answers,
      notes: notes ?? this.notes,
      comment: comment ?? this.comment,
      printedAt: clearPrintedAt ? null : (printedAt ?? this.printedAt),
      signedAt: clearSignedAt ? null : (signedAt ?? this.signedAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        templateId,
        inspectionDate,
        inspector,
        createdAt,
        updatedAt,
        status,
        fields,
        answers,
        notes,
        comment,
        printedAt,
        signedAt,
      ];
}
