import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/checklist_templates/domain/repositories/template_repository.dart';

class GetTemplates implements UseCase<List<ChecklistTemplate>, NoParams> {
  const GetTemplates(this._repository);

  final TemplateRepository _repository;

  @override
  Future<Either<Failure, List<ChecklistTemplate>>> call(NoParams params) =>
      _repository.getTemplates();
}
