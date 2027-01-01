import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';

abstract class EntryRepository {
  /// Emits the full list now, then again after every save / delete.
  Stream<Either<Failure, List<Entry>>> watchEntries();

  Future<Either<Failure, Unit>> saveEntry(Entry entry);

  Future<Either<Failure, Unit>> deleteEntry(String id);
}
