import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/app/router/guards/auth_guard.dart';
import 'package:ivistream_dashboard_admin/src/app/router/routes/common_routes.dart';
import 'package:ivistream_dashboard_admin/src/app/router/routes/dashboard_routes.dart';

export 'app_router.gr.dart';

/// Routeur de l'application.
///
/// Pas de `deferredLoading` : incompatible avec `--web-content-hash`, et un onglet resté ouvert
/// après un déploiement ne retrouvait plus les morceaux de code de l'ancienne version.
/// Les routes sont générées dans `app_router.gr.dart` (bibliothèque séparée).
@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter(this._ref);

  final Ref _ref;

  @override
  RouteType get defaultRouteType => RouteType.custom(
    transitionsBuilder: TransitionsBuilders.fadeIn,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 120),
  );

  @override
  List<AutoRoute> get routes => [
    ...commonRoutes(),
    ...dashboardRoutes(AuthGuard(_ref)),
    RedirectRoute(path: '*', redirectTo: '/'),
  ];
}

final appRouterProvider = Provider<AppRouter>(AppRouter.new);
