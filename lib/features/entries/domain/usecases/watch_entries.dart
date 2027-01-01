import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';

class WatchEntries {
  const WatchEntries(this._repository);

  final EntryRepository _repository;

  Stream<Either<Failure, List<Entry>>> call() => _repository.watchEntries();
}
