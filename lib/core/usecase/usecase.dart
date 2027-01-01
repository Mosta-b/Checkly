import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:checkly/core/error/failures.dart';

abstract class UseCase<T, P> {
  Future<Either<Failure, T>> call(P params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
