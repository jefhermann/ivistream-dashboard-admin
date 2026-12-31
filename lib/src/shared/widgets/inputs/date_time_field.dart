import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/dialogs/date_pickers.dart';

/// Champ date + heure (heure locale). [clearable] permet de revenir à `null`.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
    this.errorText,
    this.firstDate,
    this.clearable = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? helperText;
  final String? errorText;
  final DateTime? firstDate;
  final bool clearable;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () async {
      final picked = await pickDateTime(context, initial: value, firstDate: firstDate);
      if (picked != null) onChanged(picked);
    },
    child: InputDecorator(
      isEmpty: value == null,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        helperMaxLines: 2,
        errorText: errorText,
        prefixIcon: const Icon(LucideIcons.calendarClock, size: 18),
        suffixIcon: clearable && value != null
            ? IconButton(
                tooltip: context.l10n.commonRemove,
                icon: const Icon(LucideIcons.x, size: 16),
                onPressed: () => onChanged(null),
              )
            : null,
      ),
      child: value == null ? null : Text(value!.dateTime),
    ),
  );
}
