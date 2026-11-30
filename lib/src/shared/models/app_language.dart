import 'package:flutter/widgets.dart';

/// Langues proposées dans l'interface.
enum AppLanguage {
  fr('Français', '🇫🇷'),
  en('English', '🇬🇧');

  const AppLanguage(this.label, this.flag);

  final String label;
  final String flag;

  Locale get locale => Locale(name);

  static AppLanguage fromCode(String? code) =>
      AppLanguage.values.firstWhere((l) => l.name == code, orElse: () => AppLanguage.fr);
}
