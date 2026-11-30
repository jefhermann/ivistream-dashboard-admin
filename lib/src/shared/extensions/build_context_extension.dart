import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/feedback/status_tone.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Size get screenSize => MediaQuery.sizeOf(this);
  bool get isMobile => screenSize.width < Breakpoints.tablet;
  bool get isTablet => screenSize.width >= Breakpoints.tablet && screenSize.width < Breakpoints.desktop;
  bool get isDesktop => screenSize.width >= Breakpoints.desktop;

  void showSuccess(String message) => _snack(message, StatusTone.success);
  void showError(String message) => _snack(message, StatusTone.danger);
  void showInfo(String message) => _snack(message, StatusTone.info);

  void _snack(String message, StatusTone tone) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: tone.color,
          content: Row(
            children: [
              Icon(tone.icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

/// Points de rupture du layout (largeur en px logiques).
abstract final class Breakpoints {
  static const double tablet = 768;
  static const double desktop = 1200;
}
