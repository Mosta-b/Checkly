import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/checklist_templates/domain/entities/checklist_template.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:checkly/features/entries/domain/repositories/entry_repository.dart';
import 'package:checkly/features/pdf_export/domain/repositories/pdf_repository.dart';

class EntryDocumentParams extends Equatable {
  const EntryDocumentParams(this.template, this.entry);

  final ChecklistTemplate template;
  final Entry entry;

  @override
  List<Object?> get props => [template, entry];
}

/// Opens the system print dialog. If the paper was really sent to print and
/// the entry was a draft, it becomes "printed - waiting for signature".
/// Returns true when printed.
class PrintEntry implements UseCase<bool, EntryDocumentParams> {
  const PrintEntry(this._pdf, this._entries);

  final PdfRepository _pdf;
  final EntryRepository _entries;

  @override
  Future<Either<Failure, bool>> call(EntryDocumentParams params) async {
    final printed = await _pdf.print(params.template, params.entry);
    if (printed.isLeft()) return printed;

    final ok = printed.getOrElse(() => false);
    if (ok && params.entry.status == EntryStatus.draft) {
      final now = DateTime.now();
      final saved = await _entries.saveEntry(
        params.entry.copyWith(status: EntryStatus.printed, printedAt: now, updatedAt: now),
      );
      if (saved.isLeft()) {
        return saved.fold((f) => Left(f), (_) => const Right(true));
      }
    }
    return Right(ok);
  }
}
