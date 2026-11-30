import 'package:material_ui/material_ui.dart';

/// Couleurs de marque et couleurs sémantiques, indépendantes du thème.
abstract final class AppColors {
  // Marque IviStream
  static const Color brand900 = Color(0xFF005F8F);
  static const Color brand700 = Color(0xFF0078BD);
  static const Color brand = Color(0xFF0099D1);
  static const Color brand300 = Color(0xFF36C9FF);
  static const Color brand100 = Color(0xFFE0F5FD);
  static const Color accent = Color(0xFFF35C49);

  // Sémantique
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color pink = Color(0xFFEC4899);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color slate = Color(0xFF64748B);

  /// Palette de graphiques (catégories), ordre stable.
  static const List<Color> chart = [brand, success, warning, violet, pink, cyan];
}

/// Jetons de surface dépendants du thème (clair/sombre).
/// Accès : `context.palette` (voir `BuildContextX`).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.sidebar,
    required this.sidebarActive,
    required this.shadow,
  });

  static const light = AppPalette(
    background: Color(0xFFF5F7FB),
    surface: Colors.white,
    surfaceMuted: Color(0xFFF8FAFC),
    border: Color(0xFFE5E9F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    sidebar: Colors.white,
    sidebarActive: Color(0xFFE6F6FC),
    shadow: Color(0x0F0F172A),
  );

  static const dark = AppPalette(
    background: Color(0xFF0B1120),
    surface: Color(0xFF111827),
    surfaceMuted: Color(0xFF162032),
    border: Color(0xFF1F2A3D),
    textPrimary: Color(0xFFE2E8F0),
    textSecondary: Color(0xFFA0AEC0),
    textMuted: Color(0xFF64748B),
    sidebar: Color(0xFF0F172A),
    sidebarActive: Color(0xFF0B2E40),
    shadow: Color(0x33000000),
  );

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color sidebar;
  final Color sidebarActive;
  final Color shadow;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? sidebar,
    Color? sidebarActive,
    Color? shadow,
  }) => AppPalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    sidebar: sidebar ?? this.sidebar,
    sidebarActive: sidebarActive ?? this.sidebarActive,
    shadow: shadow ?? this.shadow,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      sidebarActive: Color.lerp(sidebarActive, other.sidebarActive, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppThemeX on BuildContext {
  /// Jetons de surface du thème courant.
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
