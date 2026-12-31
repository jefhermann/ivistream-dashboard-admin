import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Plans d'abonnement vendus aux utilisateurs, et plan d'essai.
@RoutePage()
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(plansFilterProvider);
    final notifier = ref.read(plansFilterProvider.notifier);
    final plans = ref.watch(plansProvider);
    final canManage = ref.watch(canManagePlansProvider);

    ref.listen(plansControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> openForm([PlanModel? plan]) async {
      final saved = await PlanFormDialog.show(context, plan: plan);
      if (saved && context.mounted) context.showSuccess(plan == null ? l10n.plansCreated : l10n.commonSaved);
    }

    Future<void> toggle(PlanModel plan, bool value) async {
      final ok = await ref.read(plansControllerProvider.notifier).setActive(plan.id, isActive: value);
      if (ok && context.mounted) context.showSuccess(l10n.commonSaved);
    }

    Future<void> remove(PlanModel plan) async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.plansDeleteTitle(plan.name),
        message: plan.totalSubscriptions > 0 ? l10n.plansWithdrawMessage : l10n.plansDeleteMessage,
        confirmLabel: plan.totalSubscriptions > 0 ? l10n.plansWithdraw : l10n.commonDelete,
        icon: LucideIcons.trash2,
        destructive: true,
      );
      if (!confirmed) return;
      final deleted = await ref.read(plansControllerProvider.notifier).delete(plan.id);
      if (deleted != null && context.mounted) context.showSuccess(deleted ? l10n.commonDeleted : l10n.plansWithdrawn);
    }

    return PageBody(
      onRefresh: () async {
        ref.invalidate(plansProvider);
        await ref.read(plansProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.navPlans,
          subtitle: l10n.plansSubtitle,
          actions: [if (canManage) AppButton(label: l10n.plansNew, icon: LucideIcons.plus, onPressed: openForm)],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final zone in [null, ...CountryZones.values])
              ChoiceChip(
                label: Text(zone == null ? l10n.plansAllZones : l10n.countryZone(zone)),
                selected: zone == filter.zone,
                onSelected: (_) => notifier.selectZone(zone),
              ),
            Spacers.md,
            for (final (active, label) in [(true, l10n.plansOnSale), (false, l10n.plansOffSale)])
              FilterChip(
                label: Text(label),
                selected: filter.active == active,
                onSelected: (selected) => notifier.selectActive(active: selected ? active : null),
              ),
          ],
        ),
        switch (plans) {
          AsyncValue(:final value?) => AppTable<PlanModel>(
            items: value,
            isRefreshing: plans.isLoading,
            emptyMessage: l10n.plansEmpty,
            minWidth: 940,
            onRowTap: canManage ? openForm : null,
            columns: [
              TableColumnDef(
                label: l10n.plansPlan,
                flex: 3,
                cell: (p) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${l10n.planInterval(p.interval)} · ${l10n.countryZone(p.zone)}',
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TableColumnDef(
                label: l10n.plansType,
                flex: 2,
                cell: (p) => StatusBadge(l10n.planType(p.type), tone: planTypeTone(p.type), dot: false),
              ),
              TableColumnDef(
                label: l10n.plansPrice,
                flex: 2,
                cell: (p) => Row(
                  children: [
                    Flexible(
                      child: Text('${AmountUtil.format(p.priceAmount)} ${p.currency}', overflow: TextOverflow.ellipsis),
                    ),
                    if (p.hasForeignCurrency) ...[
                      Spacers.xs,
                      Tooltip(
                        message: l10n.plansForeignCurrency(p.currency),
                        child: Icon(LucideIcons.triangleAlert, size: 16, color: context.colors.error),
                      ),
                    ],
                  ],
                ),
              ),
              TableColumnDef(
                label: l10n.plansBenefits,
                flex: 3,
                cell: (p) => Text(
                  [
                    p.maxQuality,
                    l10n.plansScreensCount(p.maxScreens),
                    if (p.offlineEnabled) l10n.plansOfflineShort,
                  ].join(' · '),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TableColumnDef(
                label: l10n.plansSubscribers,
                flex: 2,
                cell: (p) => Tooltip(
                  message: l10n.plansTotalSubscriptions(p.totalSubscriptions),
                  child: Text(AmountUtil.format(p.activeSubscribers)),
                ),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                flex: 2,
                // L'essai est attribué automatiquement, jamais vendu.
                cell: (p) => p.isTrial
                    ? StatusBadge(l10n.plansAutomatic)
                    : StatusBadge(
                        p.isActive ? l10n.plansOnSale : l10n.plansOffSale,
                        tone: p.isActive ? StatusTone.success : StatusTone.neutral,
                      ),
              ),
            ],
            actionWidth: 160,
            actionBuilder: canManage
                ? (p) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!p.isTrial) Switch(value: p.isActive, onChanged: (v) => toggle(p, v)),
                      IconButton(
                        tooltip: l10n.commonEdit,
                        icon: const Icon(LucideIcons.pencil, size: 18),
                        onPressed: () => openForm(p),
                      ),
                      if (!p.isTrial)
                        IconButton(
                          tooltip: l10n.commonDelete,
                          icon: Icon(LucideIcons.trash2, size: 18, color: context.colors.error),
                          onPressed: () => remove(p),
                        ),
                    ],
                  )
                : null,
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(plansProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
