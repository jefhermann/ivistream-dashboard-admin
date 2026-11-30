import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Bouton de filtre à choix unique (re-sélectionner l'option active l'efface).
class FilterMenu extends StatelessWidget {
  const FilterMenu({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    final color = active ? context.colors.primary : context.colors.onSurfaceVariant;
    return PopupMenuButton<String>(
      tooltip: label,
      onSelected: (selected) => onChanged(selected == value ? null : selected),
      itemBuilder: (_) => [
        for (final entry in options.entries)
          CheckedPopupMenuItem<String>(value: entry.key, checked: entry.key == value, child: Text(entry.value)),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: .08) : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? color.withValues(alpha: .4) : context.colors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.listFilter, size: 16, color: color),
            const SizedBox(width: 8),
            Text(
              active ? options[value] ?? label : label,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 6),
            Icon(LucideIcons.chevronDown, size: 16, color: color),
          ],
        ),
      ),
    );
  }
}
