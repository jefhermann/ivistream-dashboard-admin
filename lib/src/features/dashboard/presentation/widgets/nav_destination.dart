import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';

/// Entrée du menu latéral. [index] = position de l'onglet dans `AutoTabsRouter`.
class NavDestination {
  const NavDestination({required this.index, required this.icon, required this.label, this.roles});

  final int index;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;

  /// Rôles autorisés par l'API à consulter l'écran ; `null` = tous.
  final Set<AdminRole>? roles;
}

/// Groupe d'entrées avec un titre de section optionnel.
class NavSection {
  const NavSection({required this.items, this.title});

  final String Function(AppLocalizations l10n)? title;
  final List<NavDestination> items;
}
