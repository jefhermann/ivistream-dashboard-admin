import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/ads/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Campagnes publicitaires diffusées pendant la période d'essai.
@RoutePage()
class AdsScreen extends ConsumerWidget {
  const AdsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(adsActiveProvider);
    final campaigns = ref.watch(adCampaignsProvider);
    final canManage = ref.watch(canManageAdsProvider);

    ref.listen(adsControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> openForm([AdCampaignModel? item]) async {
      final saved = await AdCampaignFormDialog.show(context, campaign: item);
      if (saved && context.mounted) context.showSuccess(item == null ? l10n.adsCreated : l10n.commonSaved);
    }

    Future<void> toggle(AdCampaignModel item, bool value) async {
      final ok = await ref.read(adsControllerProvider.notifier).setActive(item.id, isActive: value);
      if (ok && context.mounted) context.showSuccess(l10n.commonSaved);
    }

    Future<void> remove(AdCampaignModel item) async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.adsDeleteTitle(item.title),
        message: l10n.adsDeleteMessage,
        confirmLabel: l10n.commonDelete,
        icon: LucideIcons.trash2,
        destructive: true,
      );
      if (!confirmed) return;
      final deleted = await ref.read(adsControllerProvider.notifier).delete(item.id);
      if (deleted != null && context.mounted) context.showSuccess(deleted ? l10n.commonDeleted : l10n.adsDeactivated);
    }

    return PageBody(
      onRefresh: () async {
        ref.invalidate(adCampaignsProvider);
        await ref.read(adCampaignsProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.navAds,
          subtitle: l10n.adsSubtitle,
          actions: [if (canManage) AppButton(label: l10n.adsNew, icon: LucideIcons.plus, onPressed: openForm)],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, label) in [(null, l10n.commonAll), (true, l10n.adsActive), (false, l10n.adsInactive)])
              ChoiceChip(
                label: Text(label),
                selected: value == filter,
                onSelected: (_) => ref.read(adsActiveProvider.notifier).select(active: value),
              ),
          ],
        ),
        switch (campaigns) {
          AsyncValue(:final value?) => AppTable<AdCampaignModel>(
            items: value.items,
            pagination: value.pagination,
            onPageChanged: ref.read(adsQueryProvider.notifier).goToPage,
            isRefreshing: campaigns.isLoading,
            emptyMessage: l10n.adsEmpty,
            onRowTap: canManage ? openForm : null,
            columns: [
              TableColumnDef(
                label: l10n.adsCampaign,
                flex: 3,
                cell: (c) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(c.advertiserName, overflow: TextOverflow.ellipsis, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                flex: 2,
                cell: (c) => StatusBadge(l10n.adState(c), tone: adTone(c)),
              ),
              TableColumnDef(
                label: l10n.navCountries,
                flex: 2,
                cell: (c) => Text(
                  c.targetCountries.isEmpty ? l10n.adsAllCountries : c.targetCountries.join(', '),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TableColumnDef(label: l10n.adsEndsAt, flex: 2, cell: (c) => Text(c.endsAt.toDateTime(l10n.adsNoLimit))),
              TableColumnDef(
                label: l10n.adsImpressions,
                flex: 2,
                cell: (c) =>
                    Tooltip(message: l10n.adsSkipped(c.skipped), child: Text(AmountUtil.format(c.impressions))),
              ),
              TableColumnDef(
                label: l10n.adsRevenue,
                flex: 2,
                cell: (c) => Text(AmountUtil.money(c.estimatedRevenue, c.currency), overflow: TextOverflow.ellipsis),
              ),
            ],
            actionWidth: 160,
            actionBuilder: canManage
                ? (c) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(value: c.isActive, onChanged: (v) => toggle(c, v)),
                      IconButton(
                        tooltip: l10n.commonEdit,
                        icon: const Icon(LucideIcons.pencil, size: 18),
                        onPressed: () => openForm(c),
                      ),
                      IconButton(
                        tooltip: l10n.commonDelete,
                        icon: Icon(LucideIcons.trash2, size: 18, color: context.colors.error),
                        onPressed: () => remove(c),
                      ),
                    ],
                  )
                : null,
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(adCampaignsProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
