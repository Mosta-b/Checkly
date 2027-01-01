import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/core/usecase/usecase.dart';
import 'package:checkly/features/grammar_check/domain/entities/grammar_issue.dart';
import 'package:checkly/features/grammar_check/domain/repositories/grammar_repository.dart';

class CheckFrench implements UseCase<List<GrammarIssue>, String> {
  const CheckFrench(this._repository);

  final GrammarRepository _repository;

  @override
  Future<Either<Failure, List<GrammarIssue>>> call(String text) => _repository.check(text);
}
