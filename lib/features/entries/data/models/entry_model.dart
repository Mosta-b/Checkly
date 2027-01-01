import 'package:checkly/features/entries/domain/entities/entry.dart';

class EntryModel extends Entry {
  const EntryModel({
    required super.id,
    required super.templateId,
    required super.inspectionDate,
    required super.inspector,
    required super.createdAt,
    required super.updatedAt,
    super.status,
    super.fields,
    super.answers,
    super.notes,
    super.comment,
    super.printedAt,
    super.signedAt,
  });

  factory EntryModel.fromEntity(Entry e) => EntryModel(
        id: e.id,
        templateId: e.templateId,
        inspectionDate: e.inspectionDate,
        inspector: e.inspector,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
        status: e.status,
        fields: e.fields,
        answers: e.answers,
        notes: e.notes,
        comment: e.comment,
        printedAt: e.printedAt,
        signedAt: e.signedAt,
      );

  factory EntryModel.fromJson(Map<String, dynamic> j) {
    DateTime? d(dynamic v) => v == null ? null : DateTime.parse(v as String);
    return EntryModel(
      id: j['id'] as String,
      templateId: j['templateId'] as String,
      inspectionDate: DateTime.parse(j['inspectionDate'] as String),
      inspector: (j['inspector'] ?? '') as String,
      createdAt: DateTime.parse(j['createdAt'] as String),
      updatedAt: DateTime.parse(j['updatedAt'] as String),
      status: EntryStatus.values.byName(j['status'] as String),
      fields: Map<String, String>.from(j['fields'] as Map),
      answers: (j['answers'] as Map)
          .map((k, v) => MapEntry(k as String, v == 'NC' ? Answer.nc : Answer.c)),
      notes: Map<String, String>.from(j['notes'] as Map),
      comment: (j['comment'] ?? '') as String,
      printedAt: d(j['printedAt']),
      signedAt: d(j['signedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'inspectionDate': inspectionDate.toIso8601String(),
        'inspector': inspector,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'status': status.name,
        'fields': fields,
        'answers': answers.map((k, v) => MapEntry(k, v == Answer.nc ? 'NC' : 'C')),
        'notes': notes,
        'comment': comment,
        'printedAt': printedAt?.toIso8601String(),
        'signedAt': signedAt?.toIso8601String(),
      };
}
