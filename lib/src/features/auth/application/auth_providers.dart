import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/application/auth_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/data/data.dart';

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(dioProvider)));

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(authApiProvider)));

/// Administrateur connecté. `null` hors session.
class CurrentAdminNotifier extends Notifier<AdminModel?> {
  @override
  AdminModel? build() {
    // Fin de session (logout, expiration) → on oublie le profil.
    ref.listen(sessionProvider, (_, status) {
      if (!status.isAuthenticated) state = null;
    });
    return null;
  }

  // ignore: use_setters_to_change_properties
  void set(AdminModel admin) => state = admin;
}

final currentAdminProvider = NotifierProvider<CurrentAdminNotifier, AdminModel?>(CurrentAdminNotifier.new);

/// Rôles autorisés par l'API à agir sur les finances (plans, reversements, retraits).
final canManageFinanceProvider = Provider<bool>(
  (ref) => switch (ref.watch(currentAdminProvider)?.role) {
    AdminRole.superAdmin || AdminRole.financeManager => true,
    _ => false,
  },
);

/// Actions d'authentification (connexion, déconnexion, restauration).
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(AuthController.new);
