import 'package:material_ui/material_ui.dart';

/// Texte courant (paragraphes, descriptions). Couleur secondaire si [muted].
class BodyText extends StatelessWidget {
  const BodyText(this.text, {super.key, this.color, this.fontSize, this.textAlign, this.maxLines, this.muted = false});

  final String text;
  final Color? color;
  final double? fontSize;
  final TextAlign? textAlign;
  final int? maxLines;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: color ?? (muted ? theme.colorScheme.onSurfaceVariant : null),
        fontSize: fontSize,
      ),
    );
  }
}
