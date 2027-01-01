import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

extension WithdrawalLabelsX on AppLocalizations {
  String withdrawalStatus(WithdrawalStatus status) => switch (status) {
    WithdrawalStatus.requested => withdrawalsStatusRequested,
    WithdrawalStatus.approved => withdrawalsStatusApproved,
    WithdrawalStatus.processing => withdrawalsStatusProcessing,
    WithdrawalStatus.succeeded => withdrawalsStatusSucceeded,
    WithdrawalStatus.failed => withdrawalsStatusFailed,
    WithdrawalStatus.rejected => withdrawalsStatusRejected,
    WithdrawalStatus.cancelled => withdrawalsStatusCancelled,
    WithdrawalStatus.unknown => commonUnknown,
  };
}

String payoutMethodLabel(String method) => switch (method) {
  'orange_ci' => 'Orange Money',
  'mtn_ci' => 'MTN MoMo',
  'moov_ci' => 'Moov Money',
  'wave_ci' => 'Wave',
  _ => method,
};

StatusTone withdrawalStatusTone(WithdrawalStatus status) => switch (status) {
  WithdrawalStatus.requested || WithdrawalStatus.approved => StatusTone.warning,
  WithdrawalStatus.processing => StatusTone.info,
  WithdrawalStatus.succeeded => StatusTone.success,
  WithdrawalStatus.failed || WithdrawalStatus.rejected => StatusTone.danger,
  WithdrawalStatus.cancelled || WithdrawalStatus.unknown => StatusTone.neutral,
};

/// Annonce le résultat d'un envoi : l'API répond un succès même quand le
/// transfert a échoué, seul le retrait renvoyé fait foi.
void showSendOutcome(BuildContext context, WithdrawalModel w) {
  final l10n = context.l10n;
  if (w.sendError case final error?) {
    context.showError(l10n.withdrawalsSendFailed(error));
  } else if (w.status == WithdrawalStatus.failed) {
    context.showError(l10n.withdrawalsSendFailed(w.lastError ?? l10n.withdrawalsStatusFailed));
  } else if (w.status == WithdrawalStatus.succeeded) {
    context.showSuccess(l10n.withdrawalsReceived);
  } else {
    context.showSuccess(l10n.withdrawalsSent);
  }
}

/// Encadré d'information ou d'alerte.
class WithdrawalNotice extends StatelessWidget {
  const WithdrawalNotice(this.message, {super.key, this.tone = StatusTone.warning});

  final String message;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: tone.color.withValues(alpha: .1), borderRadius: BorderRadius.circular(10)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(tone.icon, size: 18, color: tone.color),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: context.textTheme.bodySmall)),
      ],
    ),
  );
}
