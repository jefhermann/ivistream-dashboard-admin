import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:material_ui/material_ui.dart';

/// Sources de revenus connues, dans un ordre stable (graphiques, légendes).
const revenueSources = ['subscription', 'rental', 'advertising'];

extension RevenueLabelsX on AppLocalizations {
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
