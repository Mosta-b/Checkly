import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/settings/domain/repositories/settings_repository.dart';

class GetInspectorName implements UseCase<String, NoParams> {
  const GetInspectorName(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, String>> call(NoParams params) => _repository.getInspectorName();
}
