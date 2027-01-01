import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/settings/domain/repositories/settings_repository.dart';

class SetInspectorName implements UseCase<Unit, String> {
  const SetInspectorName(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) => _repository.setInspectorName(params);
}
