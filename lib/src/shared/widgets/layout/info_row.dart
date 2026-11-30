import 'package:material_ui/material_ui.dart';

/// Ligne « libellé : valeur » pour les fiches détail.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.labelWidth = 140, this.trailing});

  final String label;
  final String value;
  final double labelWidth;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
