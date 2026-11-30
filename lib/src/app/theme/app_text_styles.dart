import 'package:material_ui/material_ui.dart';

/// Styles texte hors thème. Couleur `null` par défaut : le `Text` hérite alors
/// de la couleur du thème courant (clair/sombre).
///
/// Préférer `Theme.of(context).textTheme` quand c'est possible.
abstract final class AppTextStyles {
  static TextStyle regular({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    TextDecoration? decoration,
    FontStyle? fontStyle,
    double? height,
  }) => TextStyle(
    fontSize: fontSize ?? 14,
    fontWeight: fontWeight ?? FontWeight.w400,
    fontStyle: fontStyle,
    decoration: decoration,
    color: color,
    height: height ?? 1.4,
  );

  static TextStyle medium({Color? color, double? fontSize, FontWeight? fontWeight, double? height}) =>
      regular(color: color, fontSize: fontSize, fontWeight: fontWeight ?? FontWeight.w500, height: height);

  static TextStyle semiBold({Color? color, double? fontSize, double? height}) =>
      regular(color: color, fontSize: fontSize, fontWeight: FontWeight.w600, height: height);

  static TextStyle bold({Color? color, double? fontSize, double? height}) =>
      regular(color: color, fontSize: fontSize, fontWeight: FontWeight.w700, height: height);
}
