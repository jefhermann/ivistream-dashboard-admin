import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

extension AdLabelsX on AppLocalizations {
  /// Diffusée, active mais hors de ses dates, ou inactive.
  String adState(AdCampaignModel c) => c.isLive
      ? adsLive
      : c.isActive
      ? adsOutOfPeriod
      : commonInactive;
}

StatusTone adTone(AdCampaignModel c) => c.isLive
    ? StatusTone.success
    : c.isActive
    ? StatusTone.info
    : StatusTone.neutral;
