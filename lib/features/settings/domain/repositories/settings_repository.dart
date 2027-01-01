import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';

abstract class SettingsRepository {
  Future<Either<Failure, String>> getInspectorName();

  Future<Either<Failure, Unit>> setInspectorName(String name);
}
