import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';

/// Libellé traduit du rôle d'une personne dans un contenu (`director`, `actor`).
extension PersonRoleLabel on AppLocalizations {
  String personRole(String? role) => switch (role) {
    'director' => personsRoleDirector,
    'actor' => personsRoleActor,
    _ => role ?? commonNotAvailable,
  };
}
