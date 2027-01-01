import 'package:equatable/equatable.dart';

/// Failures cross the domain boundary (inside `Either<Failure, T>`).
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Erreur de stockage local']);
}

class TemplateFailure extends Failure {
  const TemplateFailure([super.message = 'Impossible de lire les modèles']);
}

class PrintFailure extends Failure {
  const PrintFailure([super.message = 'Erreur d\'impression']);
}

class GrammarFailure extends Failure {
  const GrammarFailure([super.message = 'Vérification impossible. Vérifiez internet et réessayez.']);
}
