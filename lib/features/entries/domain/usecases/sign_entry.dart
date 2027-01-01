import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';

/// The signed paper is in the physical archive -> move to Archive.
class SignEntry implements UseCase<Unit, Entry> {
  const SignEntry(this._repository);

  final EntryRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(Entry params) {
    final now = DateTime.now();
    return _repository.saveEntry(
      params.copyWith(status: EntryStatus.signed, signedAt: now, updatedAt: now),
    );
  }
}
