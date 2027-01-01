import 'package:equatable/equatable.dart';

/// A checklist form definition. The official wording lives in the template
/// data only: the app never edits it.
class ChecklistTemplate extends Equatable {
  const ChecklistTemplate({
    required this.id,
    required this.title,
    required this.code,
    required this.revisionDate,
    required this.dateLabel,
    required this.fields,
    required this.sections,
    required this.commentLabel,
    required this.signatureLabel,
    required this.visaLabel,
    required this.quickNotes,
  });

  final String id;
  final String title;
  final String code;
  final String revisionDate;
  final String dateLabel;
  final List<TemplateField> fields;
  final List<TemplateSection> sections;
  final String commentLabel;
  final String signatureLabel;
  final String visaLabel;
  final List<String> quickNotes;

  int get totalItems => sections.fold(0, (n, s) => n + s.items.length);

  @override
  List<Object?> get props => [
        id,
        title,
        code,
        revisionDate,
        dateLabel,
        fields,
        sections,
        commentLabel,
        signatureLabel,
        visaLabel,
        quickNotes,
      ];
}

class TemplateField extends Equatable {
  const TemplateField(this.key, this.label);

  final String key;
  final String label;

  @override
  List<Object?> get props => [key, label];
}

class TemplateSection extends Equatable {
  const TemplateSection(this.title, this.items);

  final String title;
  final List<String> items;

  @override
  List<Object?> get props => [title, items];
}
