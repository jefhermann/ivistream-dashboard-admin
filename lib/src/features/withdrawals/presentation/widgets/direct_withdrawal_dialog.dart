import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/revenues.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/presentation/widgets/payout_account_dialog.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/presentation/widgets/withdrawal_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Reversement direct à un producteur, sans demande de sa part. Sert aussi à
/// consulter son solde et à saisir son compte de réception.
class DirectWithdrawalDialog extends HookConsumerWidget {
  const DirectWithdrawalDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final amount = useTextEditingController();
    final note = useTextEditingController();
    final producerId = useState<String?>(null);
    final id = producerId.value;
    final balanceAsync = id == null ? null : ref.watch(producerBalanceProvider(id));
    // Pas de solde de l'ancien producteur ou d'un calcul en cours.
    final balance = (balanceAsync?.isLoading ?? true) ? null : balanceAsync?.value;

    Future<void> submit(ProducerBalanceModel balance) async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final account = balance.account!;
      final value = int.parse(amount.text.trim());
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.withdrawalsSendTitle,
        message: l10n.withdrawalsSendMessage(
          AmountUtil.money(value, balance.currency),
          account.name ?? l10n.withdrawalsTheProducer,
          payoutMethodLabel(account.method),
          account.phone,
        ),
        confirmLabel: l10n.withdrawalsSendNow,
        icon: LucideIcons.banknote,
      );
      if (!confirmed || !context.mounted) return;
      final result = await ref.read(withdrawalsControllerProvider.notifier).create(id!, amount: value, note: note.text);
      if (!context.mounted) return;
      if (result != null) {
        showSendOutcome(context, result);
        Navigator.of(context).pop();
      } else if (ref.read(withdrawalsControllerProvider).error is NetworkFailure) {
        // Réponse jamais reçue : recommencer pourrait payer deux fois.
        final navigator = Navigator.of(context)..pop();
        if (!navigator.mounted) return;
        await showDialog<void>(
          context: navigator.context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(LucideIcons.triangleAlert),
            title: Text(l10n.withdrawalsUnknownTitle),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Text(l10n.withdrawalsUnknownMessage),
            ),
            actions: [FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.commonClose))],
          ),
        );
      }
    }

    return FormDialog(
      title: l10n.withdrawalsDirect,
      subtitle: l10n.withdrawalsDirectHint,
      icon: LucideIcons.banknote,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.withdrawalsSendNow,
          icon: LucideIcons.send,
          isLoading: ref.watch(withdrawalsControllerProvider).isLoading,
          onPressed: balance != null && balance.canWithdraw ? () => submit(balance) : null,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchDropdownField(
              label: l10n.withdrawalsProducer,
              singleSelect: true,
              onSearch: (q) async {
                final producers = await ref.read(revenueProducerSearchProvider(q).future);
                return [
                  for (final p in producers)
                    DropdownItem(label: p.producerName ?? l10n.commonUnknown, value: p.producerId),
                ];
              },
              onSelectionChange: (ids) => producerId.value = ids.firstOrNull,
            ),
            if (id != null) ...[
              const SizedBox(height: 16),
              if (balance != null) ...[
                _Balance(producerId: id, balance: balance),
                if (balance.canWithdraw) ...[
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: amount,
                    label: l10n.withdrawalsAmount(balance.currency),
                    helperText: l10n.withdrawalsAmountRange(
                      AmountUtil.format(balance.minWithdrawal),
                      AmountUtil.format(balance.available),
                    ),
                    prefixIcon: LucideIcons.coins,
                    keyboardType: TextInputType.number,
                    validator: Validators.integer(
                      l10n.withdrawalsAmountInvalid,
                      optional: false,
                      min: balance.minWithdrawal.ceil(),
                      max: balance.available.floor(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(controller: note, label: l10n.withdrawalsNoteOptional, maxLines: 2, maxLength: 500),
                ],
              ] else if (balanceAsync?.error case final error? when !balanceAsync!.isLoading)
                ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(producerBalanceProvider(id)))
              else
                const LoadingView(),
            ],
          ],
        ),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({required this.producerId, required this.balance});

  final String producerId;
  final ProducerBalanceModel balance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final account = balance.account;
    String money(num v) => AmountUtil.money(v, balance.currency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoRow(l10n.withdrawalsAvailable, money(balance.available)),
        InfoRow(l10n.withdrawalsCredited, money(balance.credited)),
        InfoRow(l10n.withdrawalsReserved, money(balance.reserved)),
        InfoRow(l10n.withdrawalsWithdrawn, money(balance.withdrawn)),
        InfoRow(
          l10n.withdrawalsAccount,
          account == null
              ? l10n.withdrawalsNoAccount
              : [payoutMethodLabel(account.method), account.phone, ?account.name].join(' · '),
          trailing: IconButton(
            tooltip: l10n.withdrawalsEditAccount,
            icon: const Icon(LucideIcons.pencil, size: 18),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => PayoutAccountDialog(producerId: producerId, account: account),
            ),
          ),
        ),
        if (!balance.canWithdraw) ...[
          const SizedBox(height: 8),
          WithdrawalNotice(
            account == null ? l10n.withdrawalsAccountRequired : l10n.withdrawalsTooLow(money(balance.minWithdrawal)),
          ),
        ],
      ],
    );
  }
}
