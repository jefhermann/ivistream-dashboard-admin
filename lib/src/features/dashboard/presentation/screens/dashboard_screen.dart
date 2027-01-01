import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // L'API réserve chaque bloc à certains rôles.
    final role = ref.watch(currentAdminProvider)?.role;
    final canReadStats = role?.canReadStats ?? false;
    final recent = [
      if (role?.canReadUsers ?? false) const _RecentUsersCard(),
      if (role?.canReadContents ?? false) const _RecentContentsCard(),
    ];
    final stats = canReadStats ? ref.watch(adminStatsProvider) : null;

    Future<void> refresh() async {
      ref
        ..invalidate(adminStatsProvider)
        ..invalidate(recentUsersProvider)
        ..invalidate(recentContentsProvider);
      if (canReadStats) await ref.read(adminStatsProvider.future);
    }

    return PageBody(
      onRefresh: refresh,
      children: [
        PageHeader(
          title: l10n.dashboardTitle,
          subtitle: l10n.dashboardSubtitle,
          actions: [AppButton.secondary(label: l10n.commonRefresh, icon: LucideIcons.refreshCw, onPressed: refresh)],
        ),
        if (stats != null)
          switch (stats) {
            AsyncValue(:final value?) => _StatsGrid(stats: value),
            AsyncValue(:final error?) => ErrorView(
              error: error,
              compact: true,
              onRetry: () => ref.invalidate(adminStatsProvider),
            ),
            _ => const LoadingView(),
          },
        if (stats?.value case final s?) _RatesRow(stats: s),
        if (recent.isNotEmpty) ResponsiveGrid(minItemWidth: 420, maxColumns: 2, children: recent),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final AdminStatsModel stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ResponsiveGrid(
      minItemWidth: 240,
      children: [
        StatCard(
          icon: LucideIcons.users,
          label: l10n.dashboardUsers,
          value: AmountUtil.format(stats.totalUsers),
          subtitle: l10n.dashboardActiveUsers(AmountUtil.format(stats.activeUsers)),
          color: AppColors.brand,
        ),
        StatCard(
          icon: LucideIcons.clapperboard,
          label: l10n.dashboardContents,
          value: AmountUtil.format(stats.totalContents),
          subtitle: l10n.dashboardPublished(AmountUtil.format(stats.publishedContents)),
          color: AppColors.warning,
        ),
        StatCard(
          icon: LucideIcons.building2,
          label: l10n.dashboardProducers,
          value: AmountUtil.format(stats.totalProducers),
          color: AppColors.success,
        ),
        StatCard(
          icon: LucideIcons.creditCard,
          label: l10n.dashboardSubscriptions,
          value: AmountUtil.format(stats.activeSubscriptions),
          color: AppColors.cyan,
        ),
        StatCard(
          icon: LucideIcons.eye,
          label: l10n.dashboardViews,
          value: AmountUtil.compact(stats.totalViews),
          color: AppColors.violet,
        ),
        StatCard(
          icon: LucideIcons.clock,
          label: l10n.dashboardWatchTime,
          value: AmountUtil.duration(stats.totalWatchMinutes),
          color: AppColors.pink,
        ),
        StatCard(
          icon: LucideIcons.ticket,
          label: l10n.dashboardRentals,
          value: AmountUtil.format(stats.totalRentals),
          color: AppColors.info,
        ),
      ],
    );
  }
}

/// Deux jauges : part des contenus publiés, part des utilisateurs actifs.
class _RatesRow extends StatelessWidget {
  const _RatesRow({required this.stats});

  final AdminStatsModel stats;

  @override
  Widget build(BuildContext context) {
    double ratio(int part, int total) => total == 0 ? 0 : part / total;
    return ResponsiveGrid(
      minItemWidth: 320,
      maxColumns: 2,
      children: [
        _RateCard(
          label: context.l10n.dashboardPublicationRate,
          ratio: ratio(stats.publishedContents, stats.totalContents),
          color: AppColors.success,
        ),
        _RateCard(
          label: context.l10n.dashboardActivationRate,
          ratio: ratio(stats.activeUsers, stats.totalUsers),
          color: AppColors.brand,
        ),
      ],
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({required this.label, required this.ratio, required this.color});

  final String label;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.textTheme.titleSmall)),
            Text(AmountUtil.percent(ratio * 100), style: context.textTheme.titleMedium?.copyWith(color: color)),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio.clamp(0, 1),
            minHeight: 10,
            color: color,
            backgroundColor: color.withValues(alpha: .12),
          ),
        ),
      ],
    ),
  );
}

class _RecentUsersCard extends ConsumerWidget {
  const _RecentUsersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final users = ref.watch(recentUsersProvider);
    return AppCard(
      title: l10n.dashboardRecentUsers,
      icon: LucideIcons.userPlus,
      child: switch (users) {
        AsyncValue(:final value?) when value.isEmpty => EmptyView(message: l10n.dashboardNoUsers, compact: true),
        AsyncValue(:final value?) => Column(
          children: [
            for (final user in value)
              _ListRow(
                leading: AppAvatar(name: user.fullName.or(user.email)),
                title: user.fullName.or(user.email),
                subtitle: user.email,
                trailing: user.trialStatus == null
                    ? null
                    : StatusBadge(l10n.trialStatus(user.trialStatus), tone: DomainTones.trialStatus(user.trialStatus)),
              ),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(recentUsersProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _RecentContentsCard extends ConsumerWidget {
  const _RecentContentsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final contents = ref.watch(recentContentsProvider);
    return AppCard(
      title: l10n.dashboardRecentContents,
      icon: LucideIcons.film,
      child: switch (contents) {
        AsyncValue(:final value?) when value.isEmpty => EmptyView(message: l10n.dashboardNoContents, compact: true),
        AsyncValue(:final value?) => Column(
          children: [
            for (final content in value)
              _ListRow(
                leading: AppAvatar(
                  name: content.title,
                  imageUrl: content.posterUrl,
                  square: true,
                  color: AppColors.warning,
                ),
                title: content.title,
                subtitle: l10n.contentType(content.type),
                trailing: StatusBadge(
                  l10n.contentStatus(content.status),
                  tone: DomainTones.contentStatus(content.status),
                ),
              ),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(recentContentsProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.leading, required this.title, required this.subtitle, this.trailing});

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
              Text(subtitle, style: context.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    ),
  );
}
