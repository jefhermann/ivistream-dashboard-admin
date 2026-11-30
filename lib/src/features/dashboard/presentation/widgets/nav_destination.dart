import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';

/// Entrée du menu latéral. [index] = position de l'onglet dans `AutoTabsRouter`.
class NavDestination {
  const NavDestination({required this.index, required this.icon, required this.label, this.superAdminOnly = false});

  final int index;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final bool superAdminOnly;
}

/// Groupe d'entrées avec un titre de section optionnel.
class NavSection {
  const NavSection({required this.items, this.title});

  final String Function(AppLocalizations l10n)? title;
  final List<NavDestination> items;
}
