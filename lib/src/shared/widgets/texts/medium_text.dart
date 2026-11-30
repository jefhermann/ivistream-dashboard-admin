import 'package:material_ui/material_ui.dart';

/// Texte d'interface (labels, cellules). Une ligne par défaut.
class MediumText extends StatelessWidget {
  const MediumText(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.textAlign,
    this.maxLines = 1,
    this.fontWeight,
  });

  final String text;
  final Color? color;
  final double? fontSize;
  final TextAlign? textAlign;
  final int? maxLines;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    textAlign: textAlign,
    style: Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight ?? FontWeight.w500),
  );
}
