/// Exceptions are thrown by data sources only; repositories turn them
/// into Failures.
class StorageException implements Exception {
  const StorageException([this.message = 'Erreur de stockage local']);
  final String message;
}

class TemplateException implements Exception {
  const TemplateException([this.message = 'Impossible de lire les modèles']);
  final String message;
}

class PrintException implements Exception {
  const PrintException([this.message = 'Erreur d\'impression']);
  final String message;
}
