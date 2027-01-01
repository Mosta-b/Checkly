import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/exceptions.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/entries/data/datasources/entry_local_data_source.dart';
import 'package:checkly/features/entries/data/models/entry_model.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';

class EntryRepositoryImpl implements EntryRepository {
  EntryRepositoryImpl(this._local);

  final EntryLocalDataSource _local;
  final _changes = StreamController<void>.broadcast();

  Future<Either<Failure, List<Entry>>> _load() async {
    try {
      return Right(await _local.getAll());
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    }
  }

  @override
  Stream<Either<Failure, List<Entry>>> watchEntries() async* {
    yield await _load();
    await for (final _ in _changes.stream) {
      yield await _load();
    }
  }

  @override
  Future<Either<Failure, Unit>> saveEntry(Entry entry) async {
    try {
      await _local.upsert(EntryModel.fromEntity(entry));
      _changes.add(null);
      return const Right(unit);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteEntry(String id) async {
    try {
      await _local.delete(id);
      _changes.add(null);
      return const Right(unit);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    }
  }
}
