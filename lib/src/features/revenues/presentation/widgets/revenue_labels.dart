import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

/// Sources de revenus connues, dans un ordre stable (graphiques, légendes).
const revenueSources = ['subscription', 'rental'];

/// L'API ne fige qu'un mois terminé (mois civils UTC).
bool isFinishedMonth(String month, {DateTime? now}) =>
    month.compareTo((now ?? DateTime.now()).toUtc().toIso8601String().substring(0, 7)) < 0;

extension RevenueLabelsX on AppLocalizations {
  /// `2026-12` → « décembre 2026 ».
  String revenueMonth(String month) {
    final date = DateTime.tryParse('$month-01');
    return date == null ? month : DateFormat.yMMMM(localeName).format(date);
  }

  String revenueSource(String source) => switch (source) {
    'subscription' => revenuesSourceSubscription,
    'rental' => revenuesSourceRental,
    'advertising' => revenuesSourceAdvertising,
    _ => source,
  };

  String payoutStatus(PayoutStatus status) => switch (status) {
    PayoutStatus.pending => revenuesStatusPending,
    PayoutStatus.calculated => revenuesStatusCalculated,
    PayoutStatus.approved => revenuesStatusApproved,
    PayoutStatus.paid => revenuesStatusPaid,
    PayoutStatus.disputed => revenuesStatusDisputed,
  };
}

Color revenueSourceColor(String source) => switch (source) {
  'subscription' => AppColors.chart[0],
  'rental' => AppColors.chart[1],
  'advertising' => AppColors.chart[2],
  _ => AppColors.slate,
};

StatusTone payoutStatusTone(PayoutStatus status) => switch (status) {
  PayoutStatus.pending => StatusTone.warning,
  PayoutStatus.calculated => StatusTone.info,
  PayoutStatus.approved => StatusTone.primary,
  PayoutStatus.paid => StatusTone.success,
  PayoutStatus.disputed => StatusTone.danger,
};
