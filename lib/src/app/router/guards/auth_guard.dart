import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/application/application.dart';

/// Laisse passer si la session est ouverte, sinon redirige vers la connexion
/// puis reprend la navigation demandée (deep link conservé).
class AuthGuard extends AutoRouteGuard {
  AuthGuard(this._ref);

  final Ref _ref;

  @override
  Future<void> onNavigation(NavigationResolver resolver, StackRouter router) async {
    if (_ref.read(sessionProvider) == SessionStatus.unknown) {
      await _ref.read(authControllerProvider.notifier).restore();
    }
    if (_ref.read(sessionProvider).isAuthenticated) {
      resolver.next();
    } else {
      resolver.redirectUntil(const AuthRoute());
    }
  }
}
