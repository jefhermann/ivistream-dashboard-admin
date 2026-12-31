import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

abstract final class PlanOptions {
  /// Types vendables (`trial` est réservé au plan d'essai).
  static const types = ['basic', 'premium'];
  static const intervals = ['daily', 'weekly', 'monthly', 'quarterly', 'semiannually', 'annually'];
  static const qualities = ['480p', '720p', '1080p', '2160p'];
}

extension PlanLabelsX on AppLocalizations {
  String planType(String type) => switch (type) {
    'basic' => plansTypeBasic,
    'premium' => plansTypePremium,
    'trial' => plansTypeTrial,
    _ => type,
  };

  String planInterval(String interval) => switch (interval) {
    'daily' => plansIntervalDaily,
    'weekly' => plansIntervalWeekly,
    'monthly' => plansIntervalMonthly,
    'quarterly' => plansIntervalQuarterly,
    'semiannually' => plansIntervalSemiannually,
    'annually' => plansIntervalAnnually,
    _ => interval,
  };
}

StatusTone planTypeTone(String type) => switch (type) {
  'premium' => StatusTone.warning,
  'trial' => StatusTone.neutral,
  _ => StatusTone.info,
};
