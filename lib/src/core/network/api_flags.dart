/// Clés passées dans `RequestOptions.extra` via `@Extra({...})` (Retrofit).
abstract final class ApiFlags {
  /// La requête ne déclenche pas de refresh de session sur 401 (login, refresh…).
  static const String skipAuth = 'skipAuth';

  /// Marque une requête déjà rejouée après refresh (évite les boucles).
  static const String retried = 'retried';
}
