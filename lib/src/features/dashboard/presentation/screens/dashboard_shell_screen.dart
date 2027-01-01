import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Ordre = ordre des enfants de la route shell (`dashboard_routes.dart`).
const _tabs = <PageRouteInfo>[
  DashboardRoute(),
  UsersRoute(),
  ContentsShellRoute(),
  ContentGenderRoute(),
  ProducersRoute(),
  PersonRoute(),
  CountryRoute(),
  RevenuesRoute(),
  AdminTeamRoute(),
  FeaturedRoute(),
  VideoLibraryRoute(),
  AdsRoute(),
  PlansRoute(),
  WithdrawalsRoute(),
];

// Rôles acceptés par l'API pour lire chaque écran.
const Set<AdminRole> _contentRoles = {AdminRole.superAdmin, AdminRole.contentManager};
const Set<AdminRole> _supportRoles = {AdminRole.superAdmin, AdminRole.supportAgent};
const Set<AdminRole> _financeRoles = {AdminRole.superAdmin, AdminRole.financeManager, AdminRole.analyst};

final _sections = <NavSection>[
  NavSection(
    items: [NavDestination(index: 0, icon: LucideIcons.layoutDashboard, label: (l) => l.navDashboard)],
  ),
  NavSection(
    title: (l) => l.navSectionCatalog,
    items: [
      NavDestination(index: 2, icon: LucideIcons.clapperboard, label: (l) => l.navContents, roles: _contentRoles),
      NavDestination(index: 9, icon: LucideIcons.sparkles, label: (l) => l.navFeatured, roles: _contentRoles),
      NavDestination(index: 10, icon: LucideIcons.library, label: (l) => l.navVideoLibrary, roles: _contentRoles),
      NavDestination(index: 3, icon: LucideIcons.tags, label: (l) => l.navGenres, roles: _contentRoles),
      NavDestination(index: 5, icon: LucideIcons.contact, label: (l) => l.navPersons, roles: _contentRoles),
      NavDestination(index: 6, icon: LucideIcons.earth, label: (l) => l.navCountries, roles: _contentRoles),
    ],
  ),
  NavSection(
    title: (l) => l.navSectionCommunity,
    items: [
      NavDestination(index: 1, icon: LucideIcons.users, label: (l) => l.navUsers, roles: _supportRoles),
      NavDestination(index: 4, icon: LucideIcons.building2, label: (l) => l.navProducers, roles: _contentRoles),
    ],
  ),
  NavSection(
    title: (l) => l.navSectionFinance,
    items: [
      NavDestination(index: 7, icon: LucideIcons.handCoins, label: (l) => l.navRevenues, roles: _financeRoles),
      NavDestination(index: 13, icon: LucideIcons.banknote, label: (l) => l.navWithdrawals, roles: _financeRoles),
      NavDestination(
        index: 12,
        icon: LucideIcons.badgeCheck,
        label: (l) => l.navPlans,
        roles: const {AdminRole.superAdmin, AdminRole.financeManager, AdminRole.analyst, AdminRole.supportAgent},
      ),
      NavDestination(
        index: 11,
        icon: LucideIcons.megaphone,
        label: (l) => l.navAds,
        roles: const {AdminRole.superAdmin, AdminRole.contentManager, AdminRole.financeManager, AdminRole.analyst},
      ),
    ],
  ),
  NavSection(
    title: (l) => l.navSectionAdmin,
    items: [
      NavDestination(
        index: 8,
        icon: LucideIcons.shieldCheck,
        label: (l) => l.navTeam,
        roles: const {AdminRole.superAdmin},
      ),
    ],
  ),
];

@RoutePage()
class DashboardShellScreen extends HookConsumerWidget {
  const DashboardShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentAdminProvider.select((a) => a?.role));
    final collapsed = useState(false);
    final sections = [
      for (final s in _sections)
        NavSection(title: s.title, items: s.items.where((i) => i.roles?.contains(role) ?? true).toList()),
    ].where((s) => s.items.isNotEmpty).toList();

    ref.listen(authControllerProvider, (_, next) {
      if (next.hasError) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> signOut() async {
      final confirmed = await showConfirmDialog(
        context,
        title: context.l10n.authSignOutConfirmTitle,
        message: context.l10n.authSignOutConfirmMessage,
        confirmLabel: context.l10n.authSignOut,
        icon: LucideIcons.logOut,
        destructive: true,
      );
      if (confirmed) await ref.read(authControllerProvider.notifier).logout();
    }

    return AutoTabsRouter(
      routes: _tabs,
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        final title =
            sections
                .expand((s) => s.items)
                .where((i) => i.index == tabsRouter.activeIndex)
                .map((i) => i.label(context.l10n))
                .firstOrNull ??
            context.l10n.appName;

        if (context.isMobile) {
          return Scaffold(
            drawer: Drawer(
              width: 280,
              child: Sidebar(
                sections: sections,
                activeIndex: tabsRouter.activeIndex,
                onSelect: (index) {
                  Navigator.of(context).pop();
                  tabsRouter.setActiveIndex(index);
                },
              ),
            ),
            body: Column(
              children: [
                Builder(
                  builder: (context) => TopBar(
                    title: title,
                    onSignOut: signOut,
                    leading: IconButton(
                      icon: const Icon(LucideIcons.menu),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              Sidebar(
                sections: sections,
                activeIndex: tabsRouter.activeIndex,
                onSelect: tabsRouter.setActiveIndex,
                collapsed: collapsed.value || context.isTablet,
                onToggleCollapsed: context.isTablet ? null : () => collapsed.value = !collapsed.value,
              ),
              Expanded(
                child: Column(
                  children: [
                    TopBar(title: title, onSignOut: signOut),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
