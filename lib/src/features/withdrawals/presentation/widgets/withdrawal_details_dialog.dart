import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/presentation/widgets/withdrawal_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Détail d'un retrait et actions permises par son statut.
class WithdrawalDetailsDialog extends ConsumerWidget {
  const WithdrawalDetailsDialog({super.key, required this.withdrawalId});

  final String withdrawalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(withdrawalProvider(withdrawalId));
    final w = async.value;
    final isBusy = ref.watch(withdrawalsControllerProvider).isLoading || async.isLoading;
    final canManage = ref.watch(canManageFinanceProvider);
    final controller = ref.read(withdrawalsControllerProvider.notifier);

    Future<void> send(WithdrawalModel w, {required bool approve}) async {
      final confirmed = await showConfirmDialog(
        context,
        title: approve ? l10n.withdrawalsApproveTitle : l10n.withdrawalsResendTitle,
        message: [
          l10n.withdrawalsSendMessage(
            AmountUtil.money(w.amount, w.currency),
            w.payoutName ?? w.producerName ?? l10n.withdrawalsTheProducer,
            payoutMethodLabel(w.payoutMethod),
            w.payoutPhone,
          ),
          if (w.sendUncertain) l10n.withdrawalsUncertain,
        ].join('\n\n'),
        confirmLabel: approve ? l10n.withdrawalsApprove : l10n.withdrawalsResend,
        icon: LucideIcons.banknote,
      );
      if (!confirmed) return;
      final result = await (approve ? controller.approve(w.id) : controller.send(w.id));
      if (result != null && context.mounted) showSendOutcome(context, result);
    }

    Future<void> reject(WithdrawalModel w) async {
      final reason = await showDialog<String>(context: context, builder: (_) => const _RejectDialog());
      if (reason == null) return;
      final result = await controller.reject(w.id, reason);
      if (result != null && context.mounted) context.showSuccess(l10n.withdrawalsRejected);
    }

    Future<void> cancel(WithdrawalModel w) async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.withdrawalsCancelTitle,
        message: l10n.withdrawalsCancelMessage,
        confirmLabel: l10n.withdrawalsCancel,
        cancelLabel: l10n.commonClose,
        destructive: true,
      );
      if (!confirmed) return;
      final result = await controller.cancel(w.id);
      if (result != null && context.mounted) context.showSuccess(l10n.withdrawalsCancelled);
    }

    Future<void> refresh(WithdrawalModel w) async {
      final result = await controller.refresh(w.id);
      if (result != null && context.mounted) context.showInfo(l10n.withdrawalStatus(result.status));
    }

    Future<void> resolve(WithdrawalModel w) async {
      final answer = await showDialog<_Resolution>(context: context, builder: (_) => const _ResolveDialog());
      if (answer == null) return;
      final result = await controller.resolve(
        w.id,
        succeeded: answer.succeeded,
        comment: answer.comment,
        operatorReference: answer.reference,
      );
      if (result != null && context.mounted) context.showSuccess(l10n.withdrawalsResolved);
    }

    return FormDialog(
      title: l10n.withdrawalsDetailsTitle(w?.producerName ?? l10n.commonUnknown),
      subtitle: w == null ? null : AmountUtil.money(w.amount, w.currency),
      icon: LucideIcons.banknote,
      maxWidth: 620,
      actions: [
        if (w != null && canManage) ...[
          if (w.canCancel)
            AppButton.ghost(
              label: l10n.withdrawalsCancel,
              icon: LucideIcons.ban,
              onPressed: isBusy ? null : () => cancel(w),
            ),
          if (w.canResolve)
            AppButton.secondary(
              label: l10n.withdrawalsResolve,
              icon: LucideIcons.clipboardCheck,
              onPressed: isBusy ? null : () => resolve(w),
            ),
          if (w.canReview) ...[
            AppButton.secondary(
              label: l10n.withdrawalsReject,
              icon: LucideIcons.x,
              onPressed: isBusy ? null : () => reject(w),
            ),
            AppButton(
              label: l10n.withdrawalsApprove,
              icon: LucideIcons.check,
              isLoading: isBusy,
              onPressed: () => send(w, approve: true),
            ),
          ],
          if (w.canSend)
            AppButton(
              label: l10n.withdrawalsResend,
              icon: LucideIcons.send,
              isLoading: isBusy,
              onPressed: () => send(w, approve: false),
            ),
          if (w.canRefresh)
            AppButton(
              label: l10n.withdrawalsRefresh,
              icon: LucideIcons.refreshCw,
              isLoading: isBusy,
              onPressed: () => refresh(w),
            ),
        ],
      ],
      child: switch (async) {
        AsyncValue(:final value?) => _Body(withdrawal: value),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(withdrawalProvider(withdrawalId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.withdrawal});

  final WithdrawalModel withdrawal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = withdrawal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StatusBadge(l10n.withdrawalStatus(w.status), tone: withdrawalStatusTone(w.status)),
        ),
        const SizedBox(height: 12),
        if (w.sendUncertain) ...[WithdrawalNotice(l10n.withdrawalsUncertain), const SizedBox(height: 12)],
        InfoRow(l10n.withdrawalsAmountLabel, AmountUtil.money(w.amount, w.currency)),
        if (w.feeAmount case final fee?) InfoRow(l10n.withdrawalsFee, AmountUtil.money(fee, w.currency)),
        InfoRow(l10n.withdrawalsAccount, [payoutMethodLabel(w.payoutMethod), w.payoutPhone, ?w.payoutName].join(' · ')),
        InfoRow(l10n.withdrawalsOrigin, w.isAdminInitiated ? l10n.withdrawalsByAdmin : l10n.withdrawalsByProducer),
        InfoRow(l10n.withdrawalsRequestedAt, w.createdAt.toDateTime()),
        if (w.reviewedAt != null) InfoRow(l10n.withdrawalsReviewedAt, w.reviewedAt.toDateTime()),
        if (w.sentAt != null) InfoRow(l10n.withdrawalsSentAt, w.sentAt.toDateTime()),
        if (w.completedAt != null) InfoRow(l10n.withdrawalsCompletedAt, w.completedAt.toDateTime()),
        if (w.note case final note?) InfoRow(l10n.withdrawalsNote, note),
        if (w.rejectionReason case final reason?) InfoRow(l10n.withdrawalsReason, reason),
        if (w.provider case final provider?) InfoRow(l10n.withdrawalsProvider, provider),
        if (w.operatorReference case final reference?) InfoRow(l10n.withdrawalsReference, reference),
        if (w.lastError case final error?) InfoRow(l10n.withdrawalsLastMessage, error),
      ],
    );
  }
}

/// Renvoie le motif saisi, `null` si annulé.
class _RejectDialog extends HookWidget {
  const _RejectDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final reason = useTextEditingController();
    return FormDialog(
      title: l10n.withdrawalsRejectTitle,
      subtitle: l10n.withdrawalsRejectHint,
      icon: LucideIcons.x,
      maxWidth: 460,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton.danger(
          label: l10n.withdrawalsReject,
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.of(context).pop(reason.text.trim());
          },
        ),
      ],
      child: Form(
        key: formKey,
        child: AppTextField(
          controller: reason,
          label: l10n.withdrawalsReason,
          maxLines: 3,
          maxLength: 500,
          autofocus: true,
          validator: (v) => (v?.trim().length ?? 0) < 3 ? l10n.withdrawalsTextTooShort : null,
        ),
      ),
    );
  }
}

typedef _Resolution = ({bool succeeded, String comment, String reference});

/// Résolution manuelle après vérification chez le fournisseur.
class _ResolveDialog extends HookWidget {
  const _ResolveDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final outcome = useState<bool?>(null);
    final comment = useTextEditingController();
    final reference = useTextEditingController();
    return FormDialog(
      title: l10n.withdrawalsResolve,
      subtitle: l10n.withdrawalsResolveHint,
      icon: LucideIcons.clipboardCheck,
      maxWidth: 500,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.commonConfirm,
          icon: LucideIcons.check,
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.of(
              context,
            ).pop<_Resolution>((succeeded: outcome.value!, comment: comment.text, reference: reference.text));
          },
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<bool>(
              // Aucun choix par défaut : une erreur ferait payer deux fois.
              initialValue: outcome.value,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.withdrawalsOutcome),
              validator: (v) => v == null ? l10n.commonRequiredField : null,
              items: [
                DropdownMenuItem(value: true, child: Text(l10n.withdrawalsOutcomeSucceeded)),
                DropdownMenuItem(value: false, child: Text(l10n.withdrawalsOutcomeFailed)),
              ],
              onChanged: (v) => outcome.value = v,
            ),
            if (outcome.value == false) ...[
              const SizedBox(height: 12),
              WithdrawalNotice(l10n.withdrawalsOutcomeFailedHint),
            ],
            const SizedBox(height: 16),
            AppTextField(
              controller: comment,
              label: l10n.withdrawalsComment,
              maxLines: 3,
              maxLength: 500,
              validator: (v) => (v?.trim().length ?? 0) < 3 ? l10n.withdrawalsTextTooShort : null,
            ),
            const SizedBox(height: 16),
            AppTextField(controller: reference, label: l10n.withdrawalsReferenceOptional, maxLength: 100),
          ],
        ),
      ),
    );
  }
}
