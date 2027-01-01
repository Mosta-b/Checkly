import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/grammar_check/domain/entities/grammar_issue.dart';

abstract class GrammarRepository {
  Future<Either<Failure, List<GrammarIssue>>> check(String text);
}
