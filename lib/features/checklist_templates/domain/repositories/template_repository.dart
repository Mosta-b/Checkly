import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';

abstract class TemplateRepository {
  Future<Either<Failure, List<ChecklistTemplate>>> getTemplates();
}
