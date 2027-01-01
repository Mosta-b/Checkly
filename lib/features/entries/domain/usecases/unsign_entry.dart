import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';

/// Undo a signature made by mistake -> back to "printed, waiting for signature".
class UnsignEntry implements UseCase<Unit, Entry> {
  const UnsignEntry(this._repository);

  final EntryRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(Entry params) {
    return _repository.saveEntry(
      params.copyWith(
        status: EntryStatus.printed,
        clearSignedAt: true,
        updatedAt: DateTime.now(),
      ),
    );
  }
}
