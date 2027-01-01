import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';

abstract class PdfRepository {
  /// Builds the official form with the answers typed in and opens the system
  /// print dialog. Right(true) = sent to print / saved, Right(false) = cancelled.
  Future<Either<Failure, bool>> print(ChecklistTemplate template, Entry entry);

  /// Opens the system share sheet with the PDF.
  Future<Either<Failure, Unit>> share(ChecklistTemplate template, Entry entry);
}
