import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';

class SaveEntry implements UseCase<Unit, Entry> {
  const SaveEntry(this._repository);

  final EntryRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(Entry params) => _repository.saveEntry(params);
}
