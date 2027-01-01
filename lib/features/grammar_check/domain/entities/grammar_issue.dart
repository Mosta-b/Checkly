import 'package:equatable/equatable.dart';

class GrammarIssue extends Equatable {
  const GrammarIssue({
    required this.offset,
    required this.length,
    required this.message,
    required this.replacements,
  });

  final int offset;
  final int length;
  final String message;
  final List<String> replacements;

  GrammarIssue shifted(int delta) => GrammarIssue(
        offset: offset + delta,
        length: length,
        message: message,
        replacements: replacements,
      );

  @override
  List<Object?> get props => [offset, length, message, replacements];
}
