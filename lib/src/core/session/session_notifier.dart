import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// État de la session admin. Le profil lui-même vit dans la feature `auth`.
enum SessionStatus {
  /// Démarrage : la session n'a pas encore été vérifiée (`/admin/me`).
  unknown,
  authenticated,
  unauthenticated,

  /// Le refresh a échoué : l'utilisateur doit se reconnecter.
  expired;

  bool get isAuthenticated => this == SessionStatus.authenticated;
}

class SessionNotifier extends Notifier<SessionStatus> {
  @override
  SessionStatus build() => SessionStatus.unknown;

  void open() => state = SessionStatus.authenticated;

  void close() => state = SessionStatus.unauthenticated;

  /// Appelé par l'`AuthInterceptor` quand le refresh échoue.
  void expire() {
    if (state == SessionStatus.authenticated) state = SessionStatus.expired;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionStatus>(SessionNotifier.new);

/// `Listenable` pour `reevaluateListenable` d'auto_route : les guards sont
/// rejoués à chaque changement de session (login, logout, expiration).
final sessionListenableProvider = Provider<Listenable>((ref) {
  final notifier = ValueNotifier<SessionStatus>(ref.read(sessionProvider));
  ref
    ..listen(sessionProvider, (_, next) => notifier.value = next)
    ..onDispose(notifier.dispose);
  return notifier;
});
