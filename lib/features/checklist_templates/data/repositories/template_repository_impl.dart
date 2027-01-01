import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/exceptions.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/checklist_templates/data/datasources/template_local_data_source.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/checklist_templates/domain/repositories/template_repository.dart';

class TemplateRepositoryImpl implements TemplateRepository {
  const TemplateRepositoryImpl(this._local);

  final TemplateLocalDataSource _local;

  @override
  Future<Either<Failure, List<ChecklistTemplate>>> getTemplates() async {
    try {
      return Right(await _local.getTemplates());
    } on TemplateException catch (e) {
      return Left(TemplateFailure(e.message));
    }
  }
}
