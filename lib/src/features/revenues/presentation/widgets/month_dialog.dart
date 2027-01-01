import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/presentation/widgets/revenue_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Détail d'un mois et calcul de ses reversements (« figer »).
class MonthDialog extends ConsumerWidget {
  const MonthDialog({super.key, required this.month});

  /// Format `YYYY-MM`.
  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(monthRevenueProvider(month));
    final value = async.value;
    final label = l10n.revenueMonth(month);

    Future<void> finalize() async {
      final controller = ref.read(revenuesControllerProvider.notifier);
      // Simulation d'abord : rien n'est écrit avant confirmation.
      final preview = await controller.computeMonth(month, dryRun: true);
      if (preview == null || !context.mounted) return;
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.revenuesFinalizeTitle(label),
        message: [
          l10n.revenuesFinalizeSummary(preview.writtenCount, AmountUtil.money(preview.writtenAmount)),
          if (preview.keptCount > 0) l10n.revenuesFinalizeKept(preview.keptCount),
          if (preview.removed > 0) l10n.revenuesFinalizeRemoved(preview.removed),
          if (preview.writtenCount > 0) l10n.revenuesFinalizeEffect,
        ].join('\n\n'),
        confirmLabel: l10n.commonConfirm,
        icon: LucideIcons.lock,
      );
      if (!confirmed) return;
      final done = await controller.computeMonth(month, dryRun: false);
      if (done != null && context.mounted) context.showSuccess(l10n.revenuesFinalizeDone);
    }

    return FormDialog(
      title: l10n.revenuesMonthDetails(label),
      icon: LucideIcons.calendarDays,
      maxWidth: 640,
      actions: [
        if (value != null && ref.watch(canManageFinanceProvider) && isFinishedMonth(month))
          AppButton(
            label: value.isFinalized ? l10n.revenuesRecompute : l10n.revenuesFinalize,
            icon: LucideIcons.lock,
            isLoading: ref.watch(revenuesControllerProvider).isLoading || async.isLoading,
            onPressed: finalize,
          ),
      ],
      child: switch (async) {
        AsyncValue(:final value?) => _MonthBody(value: value),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(monthRevenueProvider(month)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _MonthBody extends ConsumerWidget {
  const _MonthBody({required this.value});

  final MonthRevenueModel value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    String money(num v) => AmountUtil.money(v, value.currency);
    // Le détail du mois ne donne que les identifiants.
    final names = {
      for (final p in ref.watch(producerRevenuesProvider).value ?? const <ProducerRevenueModel>[])
        p.producerId: p.producerName,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: MonthStatusBadge(isEstimated: !value.isFinalized),
        ),
        if (value.isFinalized) ...[
          const SizedBox(height: 8),
          Text(l10n.revenuesMonthFinalizedHint, style: context.textTheme.bodySmall),
        ],
        const SizedBox(height: 12),
        InfoRow(l10n.revenuesGross, money(value.total)),
        InfoRow(l10n.revenuesSourceSubscription, money(value.subscription)),
        InfoRow(l10n.revenuesSourceRental, money(value.rental)),
        if (value.unallocatedSubscription > 0) ...[
          InfoRow(l10n.revenuesMonthUnallocated, money(value.unallocatedSubscription)),
          Text(l10n.revenuesMonthUnallocatedHint, style: context.textTheme.bodySmall),
        ],
        const SizedBox(height: 20),
        Text(l10n.revenuesMonthLines, style: context.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (value.lines.isEmpty) EmptyView(message: l10n.revenuesMonthNoLines, compact: true),
        for (final line in value.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        names[line.producerId] ?? l10n.commonUnknown,
                        style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${l10n.revenueSource(line.source)} · ${l10n.revenuesColGross} ${money(line.grossRevenue)} · '
                        '${l10n.revenuesColPlatformShare} ${AmountUtil.percent(line.platformSharePct)}',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  money(line.producerAmount),
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// « Estimé » ou « Figé ».
class MonthStatusBadge extends StatelessWidget {
  const MonthStatusBadge({super.key, required this.isEstimated});

  final bool isEstimated;

  @override
  Widget build(BuildContext context) => isEstimated
      ? StatusBadge(context.l10n.revenuesEstimated, tone: StatusTone.warning)
      : StatusBadge(context.l10n.revenuesFinalized, tone: StatusTone.success);
}
