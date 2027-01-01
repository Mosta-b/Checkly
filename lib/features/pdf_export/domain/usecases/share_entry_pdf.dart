import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/pdf_export/domain/usecases/print_entry.dart';
import 'package:checkly/features/pdf_export/domain/repositories/pdf_repository.dart';

class ShareEntryPdf implements UseCase<Unit, EntryDocumentParams> {
  const ShareEntryPdf(this._pdf);

  final PdfRepository _pdf;

  @override
  Future<Either<Failure, Unit>> call(EntryDocumentParams params) =>
      _pdf.share(params.template, params.entry);
}
