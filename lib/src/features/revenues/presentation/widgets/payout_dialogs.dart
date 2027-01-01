import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/presentation/widgets/revenue_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Actions disponibles sur un reversement.
enum PayoutAction { details, approve, pay, dispute }

/// Exécute [action] (avec confirmation) via le controller. Les erreurs sont
/// affichées par le `ref.listen` de l'écran.
Future<void> runPayoutAction(BuildContext context, WidgetRef ref, PayoutModel payout, PayoutAction action) async {
  final l10n = context.l10n;
  final producer = payout.producerName ?? l10n.commonUnknown;
  final amount = AmountUtil.money(payout.producerAmount, payout.currency);
  final controller = ref.read(revenuesControllerProvider.notifier);

  switch (action) {
    case PayoutAction.details:
      await showDialog<void>(
        context: context,
        builder: (_) => PayoutDetailsDialog(payoutId: payout.id),
      );
    case PayoutAction.approve:
      final ok = await showConfirmDialog(
        context,
        title: l10n.revenuesApproveTitle,
        message: l10n.revenuesApproveMessage(amount, producer),
        confirmLabel: l10n.revenuesActionApprove,
        icon: LucideIcons.circleCheck,
      );
      if (!ok) return;
      await controller.approve(payout.id);
      if (context.mounted && !ref.read(revenuesControllerProvider).hasError) context.showSuccess(l10n.revenuesApproved);
    case PayoutAction.pay:
      final ref0 = await showDialog<String>(
        context: context,
        builder: (_) => _MarkPaidDialog(message: l10n.revenuesPayMessage(amount, producer)),
      );
      if (ref0 == null) return;
      await controller.markPaid(payout.id, paymentRef: ref0);
      if (context.mounted && !ref.read(revenuesControllerProvider).hasError) context.showSuccess(l10n.revenuesPaid);
    case PayoutAction.dispute:
      final ok = await showConfirmDialog(
        context,
        title: l10n.revenuesDisputeTitle,
        message: l10n.revenuesDisputeMessage,
        confirmLabel: l10n.revenuesActionDispute,
        destructive: true,
      );
      if (!ok) return;
      await controller.dispute(payout.id);
      if (context.mounted && !ref.read(revenuesControllerProvider).hasError) context.showSuccess(l10n.revenuesDisputed);
  }
}

/// Saisie de la référence de virement. Renvoie la référence (éventuellement
/// vide) si confirmé, `null` si annulé.
class _MarkPaidDialog extends HookWidget {
  const _MarkPaidDialog({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController();
    final l10n = context.l10n;
    return FormDialog(
      title: l10n.revenuesPayTitle,
      icon: LucideIcons.banknote,
      maxWidth: 460,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.commonConfirm,
          icon: LucideIcons.check,
          onPressed: () => Navigator.of(context).pop(controller.text.trim()),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: context.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Text(l10n.revenuesPayWarning, style: context.textTheme.bodySmall?.copyWith(color: context.colors.error)),
          const SizedBox(height: 16),
          AppTextField(
            controller: controller,
            label: l10n.revenuesPaymentRef,
            prefixIcon: LucideIcons.hash,
            autofocus: true,
            onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
          ),
        ],
      ),
    );
  }
}

/// Détail d'un reversement : chiffres clés, lignes par contenu, actions.
class PayoutDetailsDialog extends ConsumerWidget {
  const PayoutDetailsDialog({super.key, required this.payoutId});

  final String payoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final payoutAsync = ref.watch(payoutDetailsProvider(payoutId));
    final payout = payoutAsync.value;
    final isBusy = ref.watch(revenuesControllerProvider).isLoading;

    return FormDialog(
      title: l10n.revenuesPayoutTitle(payout?.producerName ?? l10n.commonUnknown),
      subtitle: payout == null ? null : l10n.revenueSource(payout.source),
      icon: LucideIcons.receipt,
      maxWidth: 640,
      actions: [
        if (payout != null && payout.canDispute)
          AppButton.ghost(
            label: l10n.revenuesActionDispute,
            icon: LucideIcons.triangleAlert,
            onPressed: isBusy ? null : () => runPayoutAction(context, ref, payout, PayoutAction.dispute),
          ),
        if (payout != null && payout.canApprove)
          AppButton(
            label: l10n.revenuesActionApprove,
            icon: LucideIcons.circleCheck,
            isLoading: isBusy,
            onPressed: () => runPayoutAction(context, ref, payout, PayoutAction.approve),
          ),
        if (payout != null && payout.canPay)
          AppButton(
            label: l10n.revenuesActionPay,
            icon: LucideIcons.banknote,
            isLoading: isBusy,
            onPressed: () => runPayoutAction(context, ref, payout, PayoutAction.pay),
          ),
      ],
      child: switch (payoutAsync) {
        AsyncValue(:final value?) => _PayoutDetailsBody(payout: value),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(payoutDetailsProvider(payoutId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _PayoutDetailsBody extends StatelessWidget {
  const _PayoutDetailsBody({required this.payout});

  final PayoutModel payout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String money(num v) => AmountUtil.money(v, payout.currency);
    final details = payout.details ?? const <PayoutDetailModel>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StatusBadge(l10n.payoutStatus(payout.status), tone: payoutStatusTone(payout.status)),
        ),
        const SizedBox(height: 12),
        InfoRow(
          l10n.revenuesColPeriod,
          l10n.revenuesPeriod(payout.periodStart.toShortDate(), payout.periodEnd.toShortDate()),
        ),
        InfoRow(l10n.revenuesGross, money(payout.grossRevenue)),
        InfoRow(
          l10n.revenuesPlatformPart,
          l10n.revenuesPlatformPct(AmountUtil.percent(payout.platformSharePct), money(payout.platformAmount)),
        ),
        InfoRow(l10n.revenuesProducerPart, money(payout.producerAmount)),
        if (payout.totalWatchMinutes > 0)
          InfoRow(l10n.revenuesWatchMinutes, AmountUtil.format(payout.totalWatchMinutes)),
        if (payout.totalRentals > 0) InfoRow(l10n.revenuesRentals, AmountUtil.format(payout.totalRentals)),
        if (payout.paymentRef != null) InfoRow(l10n.revenuesPaymentRef, payout.paymentRef!),
        if (payout.paidAt != null) InfoRow(l10n.revenuesPaidAt, payout.paidAt.toDateTime()),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(l10n.revenuesDetailsByContent(details.length), style: context.textTheme.titleSmall),
          const SizedBox(height: 10),
          for (final d in details)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.palette.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.palette.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.contentTitle ?? l10n.commonUnknown,
                          style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          [
                            if (d.watchMinutes > 0) l10n.revenuesDetailMinutes(AmountUtil.format(d.watchMinutes)),
                            if (d.rentalCount > 0) l10n.revenuesDetailRentals(d.rentalCount),
                            if (d.adImpressions > 0) l10n.revenuesDetailAds(d.adImpressions),
                          ].join(' • '),
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    money(d.revenueShare),
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
