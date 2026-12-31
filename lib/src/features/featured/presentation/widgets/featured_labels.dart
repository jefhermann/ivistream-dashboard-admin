import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

abstract final class FeaturedStates {
  /// Valeurs du filtre ; `null` = en cours + à venir.
  static const filters = <String?>[null, 'active', 'upcoming', 'expired', 'all'];

  static StatusTone tone(String? state) => switch (state) {
    'active' => StatusTone.success,
    'upcoming' => StatusTone.info,
    _ => StatusTone.neutral,
  };
}

extension FeaturedLabelsX on AppLocalizations {
  String featuredState(String? state) => switch (state) {
    'active' => featuredStateActive,
    'upcoming' => featuredStateUpcoming,
    'expired' => featuredStateExpired,
    _ => state ?? commonUnknown,
  };

  String featuredFilter(String? filter) => switch (filter) {
    null => featuredFilterCurrent,
    'all' => commonAll,
    _ => featuredState(filter),
  };
}
