import 'package:checkly/core/util/format.dart';
import 'package:checkly/features/entries/domain/entities/entry.dart';
import 'package:uuid/uuid.dart';

/// Builds a new empty entry: date = today (editable later), author = the
/// name saved in settings. Not persisted until the first change.
class CreateEntry {
  const CreateEntry();

  Entry call({required String templateId, required String inspector}) {
    final now = DateTime.now();
    return Entry(
      id: const Uuid().v4(),
      templateId: templateId,
      inspectionDate: dateOnly(now),
      inspector: inspector,
      createdAt: now,
      updatedAt: now,
    );
  }
}
