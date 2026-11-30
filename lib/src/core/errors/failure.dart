/// Erreur métier renvoyée par la couche data dans un `Result`.
///
/// Les messages affichés à l'utilisateur ne vivent PAS ici : voir
/// `FailureX.localizedMessage` dans `shared/extensions`.
sealed class Failure implements Exception {
  const Failure([this.message]);

  /// Message éventuellement fourni par le backend (peut être vide).
  final String? message;

  @override
  String toString() => 'Failure(${message ?? ''})';
}

/// Pas de réseau, timeout, CORS…
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message]);
}

/// 401 après échec du refresh : la session est terminée.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message]);
}

/// Le serveur a répondu une erreur (statut ≥ 400 ou `hasError: true`).
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

/// Tout le reste (parsing, bug…).
final class UnknownFailure extends Failure {
  const UnknownFailure([super.message]);
}
