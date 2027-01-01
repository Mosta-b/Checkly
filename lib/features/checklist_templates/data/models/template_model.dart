import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';

class TemplateModel extends ChecklistTemplate {
  const TemplateModel({
    required super.id,
    required super.title,
    required super.code,
    required super.revisionDate,
    required super.dateLabel,
    required super.fields,
    required super.sections,
    required super.commentLabel,
    required super.signatureLabel,
    required super.visaLabel,
    required super.quickNotes,
    super.guide,
  });

  factory TemplateModel.fromJson(Map<String, dynamic> j) {
    return TemplateModel(
      id: j['id'] as String,
      title: j['title'] as String,
      code: (j['code'] ?? '') as String,
      revisionDate: (j['revisionDate'] ?? '') as String,
      dateLabel: (j['dateLabel'] ?? 'Date') as String,
      fields: ((j['fields'] ?? []) as List)
          .map((f) => TemplateField(f['key'] as String, f['label'] as String))
          .toList(),
      sections: (j['sections'] as List)
          .map((s) => TemplateSection(
                s['title'] as String,
                (s['items'] as List).cast<String>(),
              ))
          .toList(),
      commentLabel: (j['commentLabel'] ?? 'Observations et Commentaire :') as String,
      signatureLabel: (j['signatureLabel'] ?? 'Nom et prénom') as String,
      visaLabel: (j['visaLabel'] ?? 'Visa') as String,
      quickNotes: ((j['quickNotes'] ?? []) as List).cast<String>(),
      guide: ((j['guide'] ?? {}) as Map<String, dynamic>).map(
        (title, g) => MapEntry(
          title,
          GuideEntry(g['text'] as String, (g['image'] ?? '') as String),
        ),
      ),
    );
  }
}
