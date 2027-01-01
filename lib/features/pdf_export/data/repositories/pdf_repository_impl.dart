import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/pdf_export/data/datasources/pdf_document_builder.dart';
import 'package:checkly/features/pdf_export/data/datasources/printing_data_source.dart';
import 'package:checkly/features/pdf_export/domain/repositories/pdf_repository.dart';

class PdfRepositoryImpl implements PdfRepository {
  const PdfRepositoryImpl(this._builder, this._printing);

  final PdfDocumentBuilder _builder;
  final PrintingDataSource _printing;

  @override
  Future<Either<Failure, bool>> print(ChecklistTemplate template, Entry entry) async {
    try {
      final bytes = await _builder.build(template, entry);
      return Right(await _printing.printPdf(bytes, _builder.fileName(template, entry)));
    } catch (e) {
      return Left(PrintFailure('Impression impossible : $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> share(ChecklistTemplate template, Entry entry) async {
    try {
      final bytes = await _builder.build(template, entry);
      await _printing.sharePdf(bytes, _builder.fileName(template, entry));
      return const Right(unit);
    } catch (e) {
      return Left(PrintFailure('Partage impossible : $e'));
    }
  }
}
