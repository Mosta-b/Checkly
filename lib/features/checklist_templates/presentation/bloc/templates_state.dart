part of 'templates_bloc.dart';

enum TemplatesStatus { initial, loading, loaded, failure }

class TemplatesState extends Equatable {
  const TemplatesState({
    this.status = TemplatesStatus.initial,
    this.templates = const [],
    this.message,
  });

  final TemplatesStatus status;
  final List<ChecklistTemplate> templates;
  final String? message;

  ChecklistTemplate? templateById(String id) {
    for (final t in templates) {
      if (t.id == id) return t;
    }
    return null;
  }

  TemplatesState copyWith({
    TemplatesStatus? status,
    List<ChecklistTemplate>? templates,
    String? message,
  }) {
    return TemplatesState(
      status: status ?? this.status,
      templates: templates ?? this.templates,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, templates, message];
}
