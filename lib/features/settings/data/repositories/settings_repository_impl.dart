import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/exceptions.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:checkly/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<Either<Failure, String>> getInspectorName() async => Right(_local.getInspectorName());

  @override
  Future<Either<Failure, Unit>> setInspectorName(String name) async {
    try {
      await _local.setInspectorName(name);
      return const Right(unit);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    }
  }
}
