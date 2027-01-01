import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/revenues.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Retraits des producteurs : demandes à valider et transferts Mobile Money.
@RoutePage()
class WithdrawalsScreen extends ConsumerWidget {
  const WithdrawalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canManage = ref.watch(canManageFinanceProvider);
    final filter = ref.watch(withdrawalsFilterProvider);
    final notifier = ref.read(withdrawalsFilterProvider.notifier);
    final withdrawals = ref.watch(withdrawalsProvider);

    ref.listen(withdrawalsControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> refresh() async {
      ref
        ..invalidate(withdrawalsProvider)
        ..invalidate(providerBalanceProvider);
      await ref.read(withdrawalsProvider.future);
    }

    final toolbar = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<WithdrawalStatus?>(
            key: ValueKey(filter.status),
            initialValue: filter.status,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.commonStatus,
              prefixIcon: const Icon(LucideIcons.listFilter, size: 18),
            ),
            items: [
              DropdownMenuItem(child: Text(l10n.commonAll)),
              for (final s in WithdrawalStatus.filters)
                DropdownMenuItem(value: s, child: Text(l10n.withdrawalStatus(s))),
            ],
            onChanged: notifier.setStatus,
          ),
        ),
        SizedBox(
          width: 300,
          child: SearchDropdownField(
            // Recréé au reset pour vider la sélection.
            key: ValueKey(filter.producerId == null),
            label: l10n.withdrawalsProducer,
            singleSelect: true,
            isRequired: false,
            onSearch: (q) async {
              final producers = await ref.read(revenueProducerSearchProvider(q).future);
              return [
                for (final p in producers)
                  DropdownItem(label: p.producerName ?? l10n.commonUnknown, value: p.producerId),
              ];
            },
            onSelectionChange: (ids) => notifier.setProducer(ids.firstOrNull),
          ),
        ),
        if (filter.status != null || filter.producerId != null)
          AppButton.ghost(label: l10n.commonClearFilters, icon: LucideIcons.x, onPressed: notifier.reset),
      ],
    );

    return PageBody(
      onRefresh: refresh,
      children: [
        PageHeader(
          title: l10n.navWithdrawals,
          subtitle: l10n.withdrawalsSubtitle,
          actions: [
            AppButton.secondary(label: l10n.commonRefresh, icon: LucideIcons.refreshCw, onPressed: refresh),
            if (canManage)
              AppButton(
                label: l10n.withdrawalsDirect,
                icon: LucideIcons.plus,
                onPressed: () => showDialog<void>(context: context, builder: (_) => const DirectWithdrawalDialog()),
              ),
          ],
        ),
        if (canManage) const _ProviderBalance(),
        switch (withdrawals) {
          AsyncValue(:final value?) => AppTable<WithdrawalModel>(
            toolbar: toolbar,
            items: value.items,
            pagination: value.pagination,
            onPageChanged: notifier.goToPage,
            isRefreshing: withdrawals.isLoading,
            emptyMessage: l10n.withdrawalsEmpty,
            onRowTap: (w) => showDialog<void>(
              context: context,
              builder: (_) => WithdrawalDetailsDialog(withdrawalId: w.id),
            ),
            columns: [
              TableColumnDef(
                label: l10n.withdrawalsProducer,
                flex: 3,
                cell: (w) => Text(
                  w.producerName ?? l10n.commonUnknown,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              TableColumnDef(
                label: l10n.withdrawalsAmountLabel,
                flex: 2,
                cell: (w) =>
                    Text(AmountUtil.money(w.amount, w.currency), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              TableColumnDef(
                label: l10n.withdrawalsAccount,
                flex: 3,
                cell: (w) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.payoutPhone),
                    Text(payoutMethodLabel(w.payoutMethod), style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              TableColumnDef(label: l10n.withdrawalsRequestedAt, flex: 2, cell: (w) => Text(w.createdAt.toDateTime())),
              TableColumnDef(
                label: l10n.commonStatus,
                flex: 2,
                cell: (w) => Row(
                  children: [
                    Flexible(child: StatusBadge(l10n.withdrawalStatus(w.status), tone: withdrawalStatusTone(w.status))),
                    if (w.sendUncertain) ...[
                      Spacers.xs,
                      Tooltip(
                        message: l10n.withdrawalsUncertain,
                        child: Icon(LucideIcons.triangleAlert, size: 16, color: context.colors.error),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          AsyncValue(:final error?) => AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                toolbar,
                ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(withdrawalsProvider)),
              ],
            ),
          ),
          _ => const LoadingView(),
        },
      ],
    );
  }
}

/// Solde du compte d'où partent les transferts.
class _ProviderBalance extends ConsumerWidget {
  const _ProviderBalance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return switch (ref.watch(providerBalanceProvider)) {
      AsyncValue(:final error?) => WithdrawalNotice(
        l10n.withdrawalsProviderUnavailable(error.toLocalizedMessage(context)),
      ),
      AsyncValue(:final value?) => WithdrawalNotice(
        l10n.withdrawalsProviderBalance(value.provider, value.balance ?? l10n.commonNotAvailable),
        tone: StatusTone.info,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
