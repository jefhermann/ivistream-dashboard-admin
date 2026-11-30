import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/producers.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class RevenuesScreen extends ConsumerWidget {
  const RevenuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    ref.listen(revenuesControllerProvider, (_, next) {
      if (next.hasError) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> refresh() async {
      ref
        ..invalidate(revenueOverviewProvider)
        ..invalidate(producerRevenuesProvider)
        ..invalidate(payoutsProvider);
      await ref.read(revenueOverviewProvider.future);
    }

    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          return ListenableBuilder(
            listenable: tabController,
            builder: (context, _) => PageBody(
              onRefresh: refresh,
              children: [
                PageHeader(
                  title: l10n.revenuesTitle,
                  subtitle: l10n.revenuesSubtitle,
                  actions: [
                    AppButton.secondary(label: l10n.commonRefresh, icon: LucideIcons.refreshCw, onPressed: refresh),
                  ],
                ),
                const _KpiRow(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(icon: const Icon(LucideIcons.chartColumn, size: 18), text: l10n.revenuesTabOverview),
                      Tab(icon: const Icon(LucideIcons.building2, size: 18), text: l10n.revenuesTabProducers),
                      Tab(icon: const Icon(LucideIcons.receipt, size: 18), text: l10n.revenuesTabPayouts),
                    ],
                  ),
                ),
                switch (tabController.index) {
                  0 => const _OverviewTab(),
                  1 => const _ProducersTab(),
                  _ => const _PayoutsTab(),
                },
              ],
            ),
          );
        },
      ),
    );
  }
}

class _KpiRow extends ConsumerWidget {
  const _KpiRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return switch (ref.watch(revenueOverviewProvider)) {
      AsyncValue(:final value?) => ResponsiveGrid(
        minItemWidth: 240,
        children: [
          StatCard(
            icon: LucideIcons.trendingUp,
            label: l10n.revenuesTotalGross,
            value: AmountUtil.money(value.totalGross, value.currency),
            color: AppColors.brand,
          ),
          StatCard(
            icon: LucideIcons.building2,
            label: l10n.revenuesProducerShare,
            value: AmountUtil.money(value.totalProducer, value.currency),
            color: AppColors.success,
          ),
          StatCard(
            icon: LucideIcons.landmark,
            label: l10n.revenuesPlatformShare,
            value: AmountUtil.money(value.totalPlatform, value.currency),
            color: AppColors.violet,
          ),
          StatCard(
            icon: LucideIcons.hourglass,
            label: l10n.revenuesPendingPayouts,
            value: AmountUtil.money(value.pendingPayoutsAmount, value.currency),
            subtitle: l10n.revenuesPendingCount(value.pendingPayoutsCount),
            color: AppColors.warning,
          ),
        ],
      ),
      AsyncValue(:final error?) => ErrorView(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(revenueOverviewProvider),
      ),
      _ => const LoadingView(),
    };
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(revenueOverviewProvider).value;
    if (overview == null) return const SizedBox.shrink();

    final monthly = AppCard(
      title: l10n.revenuesMonthlyTitle,
      subtitle: l10n.revenuesMonthlySubtitle,
      icon: LucideIcons.chartColumn,
      child: overview.monthly.isEmpty
          ? EmptyView(message: l10n.revenuesNoData, compact: true)
          : MonthlyRevenueChart(monthly: overview.monthly, currency: overview.currency),
    );
    final donut = AppCard(
      title: l10n.revenuesBySourceTitle,
      icon: LucideIcons.chartPie,
      child: RevenueSourceDonut(bySource: overview.bySource, currency: overview.currency),
    );

    if (!context.isDesktop) {
      return Column(children: [monthly, const SizedBox(height: 16), donut]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: monthly),
        const SizedBox(width: 16),
        Expanded(flex: 2, child: donut),
      ],
    );
  }
}

class _ProducersTab extends ConsumerWidget {
  const _ProducersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(revenueOverviewProvider).value?.currency ?? 'XOF';
    final producers = ref.watch(producerRevenuesProvider);
    String money(num v) => AmountUtil.money(v, currency);

    return switch (producers) {
      AsyncValue(:final value?) => AppTable<ProducerRevenueModel>(
        items: [...value]..sort((a, b) => b.totalGross.compareTo(a.totalGross)),
        emptyMessage: l10n.revenuesNoProducers,
        minWidth: 720,
        columns: [
          TableColumnDef(
            label: l10n.revenuesColProducer,
            flex: 3,
            cell: (p) => Row(
              children: [
                AppAvatar(
                  name: p.producerName ?? '?',
                  imageUrl: p.producerLogo,
                  square: true,
                  color: AppColors.success,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    p.producerName ?? l10n.commonUnknown,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          TableColumnDef(
            label: l10n.revenuesColGross,
            flex: 2,
            alignment: Alignment.centerRight,
            cell: (p) => Text(money(p.totalGross), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          TableColumnDef(
            label: l10n.revenuesColProducerShare,
            flex: 2,
            alignment: Alignment.centerRight,
            cell: (p) => Text(money(p.totalProducer), style: const TextStyle(color: AppColors.success)),
          ),
          TableColumnDef(
            label: l10n.revenuesColPlatformShare,
            flex: 2,
            alignment: Alignment.centerRight,
            cell: (p) => Text(money(p.totalPlatform)),
          ),
        ],
      ),
      AsyncValue(:final error?) => ErrorView(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(producerRevenuesProvider),
      ),
      _ => const LoadingView(),
    };
  }
}

class _PayoutsTab extends ConsumerWidget {
  const _PayoutsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(payoutsFilterProvider);
    final payouts = ref.watch(payoutsProvider);
    final page = payouts.value;
    final filterNotifier = ref.read(payoutsFilterProvider.notifier);

    final toolbar = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<PayoutStatus?>(
            key: ValueKey(filter.status),
            initialValue: filter.status,
            decoration: InputDecoration(
              labelText: l10n.revenuesFilterStatus,
              prefixIcon: const Icon(LucideIcons.listFilter, size: 18),
            ),
            items: [
              DropdownMenuItem(child: Text(l10n.commonAll)),
              for (final s in PayoutStatus.values) DropdownMenuItem(value: s, child: Text(l10n.payoutStatus(s))),
            ],
            onChanged: filterNotifier.setStatus,
          ),
        ),
        SizedBox(
          width: 300,
          child: SearchDropdownField(
            // Recréé au reset pour vider la sélection.
            key: ValueKey(filter.producerId == null),
            label: l10n.revenuesFilterProducer,
            singleSelect: true,
            isRequired: false,
            onSearch: (q) async {
              final producers = await ref.read(producerSearchProvider(q).future);
              return [for (final p in producers) DropdownItem(label: p.name, value: p.id)];
            },
            onSelectionChange: (ids) => filterNotifier.setProducer(ids.firstOrNull),
          ),
        ),
        if (filter.status != null || filter.producerId != null)
          AppButton.ghost(label: l10n.commonClearFilters, icon: LucideIcons.x, onPressed: filterNotifier.reset),
      ],
    );

    if (page == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toolbar,
            const SizedBox(height: 16),
            if (payouts.error case final error?)
              ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(payoutsProvider))
            else
              const LoadingView(),
          ],
        ),
      );
    }

    return AppTable<PayoutModel>(
      toolbar: toolbar,
      items: page.items,
      pagination: page.pagination,
      onPageChanged: filterNotifier.goToPage,
      isRefreshing: payouts.isLoading,
      emptyMessage: l10n.revenuesNoPayouts,
      onRowTap: (p) => runPayoutAction(context, ref, p, PayoutAction.details),
      actionWidth: 60,
      actionBuilder: (p) => _PayoutMenu(payout: p),
      columns: [
        TableColumnDef(
          label: l10n.revenuesColProducer,
          flex: 3,
          cell: (p) => Text(
            p.producerName ?? l10n.commonUnknown,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        TableColumnDef(
          label: l10n.revenuesColSource,
          flex: 2,
          cell: (p) => Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: revenueSourceColor(p.source), shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(l10n.revenueSource(p.source), overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
        TableColumnDef(
          label: l10n.revenuesColPeriod,
          flex: 3,
          cell: (p) => Text(
            l10n.revenuesPeriod(p.periodStart.toShortDate(), p.periodEnd.toShortDate()),
            style: context.textTheme.bodySmall,
          ),
        ),
        TableColumnDef(
          label: l10n.revenuesColAmount,
          flex: 2,
          alignment: Alignment.centerRight,
          cell: (p) =>
              Text(AmountUtil.money(p.producerAmount, p.currency), style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        TableColumnDef(
          label: l10n.commonStatus,
          flex: 2,
          alignment: Alignment.center,
          cell: (p) => StatusBadge(l10n.payoutStatus(p.status), tone: payoutStatusTone(p.status)),
        ),
      ],
    );
  }
}

class _PayoutMenu extends ConsumerWidget {
  const _PayoutMenu({required this.payout});

  final PayoutModel payout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    PopupMenuItem<PayoutAction> item(PayoutAction a, IconData icon, String label, {Color? color}) => PopupMenuItem(
      value: a,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );

    return PopupMenuButton<PayoutAction>(
      tooltip: l10n.commonActions,
      icon: const Icon(LucideIcons.ellipsisVertical, size: 18),
      onSelected: (a) => runPayoutAction(context, ref, payout, a),
      itemBuilder: (_) => [
        item(PayoutAction.details, LucideIcons.eye, l10n.revenuesActionDetails),
        if (payout.canApprove)
          item(PayoutAction.approve, LucideIcons.circleCheck, l10n.revenuesActionApprove, color: AppColors.success),
        if (payout.canPay) item(PayoutAction.pay, LucideIcons.banknote, l10n.revenuesActionPay, color: AppColors.brand),
        if (payout.canDispute)
          item(
            PayoutAction.dispute,
            LucideIcons.triangleAlert,
            l10n.revenuesActionDispute,
            color: context.colors.error,
          ),
      ],
    );
  }
}
