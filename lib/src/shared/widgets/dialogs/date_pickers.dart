import 'package:material_ui/material_ui.dart';

/// Sélection d'une année (année de sortie…).
Future<DateTime?> pickYear(BuildContext context, {DateTime? initial}) {
  final now = DateTime.now();
  return showDialog<DateTime>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: SizedBox(
        width: 320,
        height: 320,
        child: YearPicker(
          firstDate: DateTime(now.year - 100),
          lastDate: DateTime(now.year + 2),
          selectedDate: initial ?? now,
          onChanged: (value) => Navigator.of(ctx).pop(value),
        ),
      ),
    ),
  );
}

/// Sélection d'une date.
Future<DateTime?> pickDate(BuildContext context, {DateTime? initial, DateTime? firstDate, DateTime? lastDate}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: firstDate ?? DateTime(now.year - 50),
    lastDate: lastDate ?? DateTime(now.year + 10),
  );
}

/// Sélection d'une date puis d'une heure (heure locale). `null` si annulé.
Future<DateTime?> pickDateTime(BuildContext context, {DateTime? initial, DateTime? firstDate}) async {
  final start = (initial ?? DateTime.now()).toLocal();
  // `showDatePicker` exige initialDate >= firstDate.
  final first = firstDate != null && firstDate.isAfter(start) ? start : firstDate;
  final date = await pickDate(context, initial: start, firstDate: first);
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
