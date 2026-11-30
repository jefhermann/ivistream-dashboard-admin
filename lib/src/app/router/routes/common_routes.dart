import 'package:auto_route/auto_route.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';

/// Routes hors du shell (publiques ou plein écran).
List<AutoRoute> commonRoutes() => [
  AutoRoute(page: AuthRoute.page, path: '/login'),
  // mason:routes — `mason make feature` ajoute les routes au-dessus de cette ligne
];
