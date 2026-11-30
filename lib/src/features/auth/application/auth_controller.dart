import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/application/auth_providers.dart';

class AuthController extends AsyncNotifier<void> {
  Future<void>? _restoring;

  @override
  FutureOr<void> build() {}

  /// Vérifie au démarrage si un cookie de session valide existe.
  /// Appelé par l'`AuthGuard` tant que la session est `unknown`.
  Future<void> restore() => _restoring ??= _restore().whenComplete(() => _restoring = null);

  Future<void> _restore() async {
    final result = await ref.read(authRepositoryProvider).me();
    final session = ref.read(sessionProvider.notifier);
    result.fold((_) => session.close(), (admin) {
      ref.read(currentAdminProvider.notifier).set(admin);
      session.open();
    });
  }

  Future<void> login({required String email, required String password}) => _run(() async {
    final repository = ref.read(authRepositoryProvider);
    (await repository.login(email: email.trim(), password: password)).getOrThrow();
    final admin = (await repository.me()).getOrThrow();
    ref.read(currentAdminProvider.notifier).set(admin);
    ref.read(sessionProvider.notifier).open();
  });

  /// La session locale est fermée même si l'appel serveur échoue.
  Future<void> logout() => _run(() async {
    await ref.read(authRepositoryProvider).logout();
    ref.read(sessionProvider.notifier).close();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}
