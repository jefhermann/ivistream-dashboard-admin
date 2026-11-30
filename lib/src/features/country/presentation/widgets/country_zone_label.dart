import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';

/// Zones acceptées par l'API.
abstract final class CountryZones {
  static const africa = 'africa';
  static const international = 'international';
  static const List<String> values = [africa, international];
}

extension CountryZoneLabel on AppLocalizations {
  String countryZone(String? zone) => switch (zone) {
    CountryZones.africa => countriesZoneAfrica,
    CountryZones.international => countriesZoneInternational,
    _ => zone ?? commonNotAvailable,
  };
}
