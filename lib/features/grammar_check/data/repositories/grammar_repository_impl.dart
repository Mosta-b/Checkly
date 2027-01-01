import 'package:dartz/dartz.dart';
import 'package:checkly/core/error/failures.dart';
import 'package:checkly/features/grammar_check/data/datasources/language_tool_data_source.dart';
import 'package:checkly/features/grammar_check/domain/entities/grammar_issue.dart';
import 'package:checkly/features/grammar_check/domain/repositories/grammar_repository.dart';

class GrammarRepositoryImpl implements GrammarRepository {
  const GrammarRepositoryImpl(this._source);

  final LanguageToolDataSource _source;

  @override
  Future<Either<Failure, List<GrammarIssue>>> check(String text) async {
    try {
      return Right(await _source.check(text));
    } catch (_) {
      return const Left(GrammarFailure());
    }
  }
}
