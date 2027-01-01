import 'package:auto_route/auto_route.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';
import 'package:ivistream_dashboard_admin/src/app/router/guards/auth_guard.dart';

/// Espace d'administration : shell (menu latéral) + onglets.
///
/// L'ordre des enfants = l'ordre des onglets de `DashboardShellScreen`.
List<AutoRoute> dashboardRoutes(AuthGuard authGuard) => [
  AutoRoute(
    path: '/',
    page: DashboardShellRoute.page,
    guards: [authGuard],
    children: [
      AutoRoute(path: 'dashboard', page: DashboardRoute.page, initial: true),
      AutoRoute(path: 'users', page: UsersRoute.page),
      AutoRoute(
        path: 'contents',
        page: ContentsShellRoute.page,
        children: [
          AutoRoute(path: '', page: ContentsRoute.page),
          // Routes statiques AVANT `:contentId`, sinon « add » est pris pour un id.
          AutoRoute(path: 'add', page: AddContentRoute.page),
          AutoRoute(path: ':contentId', page: ContentDetailRoute.page),
          AutoRoute(path: ':contentId/edit', page: EditContentRoute.page),
        ],
      ),
      AutoRoute(path: 'genres', page: ContentGenderRoute.page),
      AutoRoute(path: 'producers', page: ProducersRoute.page),
      AutoRoute(path: 'persons', page: PersonRoute.page),
      AutoRoute(path: 'countries', page: CountryRoute.page),
      AutoRoute(path: 'revenues', page: RevenuesRoute.page),
      AutoRoute(path: 'team', page: AdminTeamRoute.page),
      AutoRoute(path: 'featured', page: FeaturedRoute.page),
      AutoRoute(path: 'videos', page: VideoLibraryRoute.page),
      AutoRoute(path: 'ads', page: AdsRoute.page),
      AutoRoute(path: 'plans', page: PlansRoute.page),
      AutoRoute(path: 'withdrawals', page: WithdrawalsRoute.page),
    ],
  ),
];
