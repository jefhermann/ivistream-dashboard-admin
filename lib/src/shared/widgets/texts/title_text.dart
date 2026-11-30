import 'package:material_ui/material_ui.dart';

/// Texte gras (titres de cartes, valeurs). Couleur héritée du thème par défaut.
class TitleText extends StatelessWidget {
  const TitleText(this.text, {super.key, this.color, this.fontSize, this.textAlign, this.maxLines, this.overflow});

  final String text;
  final Color? color;
  final double? fontSize;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(color: color, fontSize: fontSize, fontWeight: FontWeight.w700),
  );
}
