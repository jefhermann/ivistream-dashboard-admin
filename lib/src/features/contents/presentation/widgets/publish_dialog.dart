import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Choix de publication : `at` nul = maintenant.
typedef PublishChoice = ({DateTime? at});

/// Publier maintenant ou programmer. `null` si annulé.
Future<PublishChoice?> showPublishDialog(BuildContext context, AdminContentModel content) => showDialog<PublishChoice>(
  context: context,
  builder: (_) => _PublishDialog(content: content),
);

class _PublishDialog extends HookWidget {
  const _PublishDialog({required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schedule = useState(content.isScheduled);
    final date = useState<DateTime?>(content.isScheduled ? content.publishedAt.toDateOrNull : null);
    final error = useState<String?>(null);

    void submit() {
      if (!schedule.value) return Navigator.of(context).pop((at: null));
      // Une date passée publierait immédiatement côté API.
      if (date.value == null || !date.value!.isAfter(DateTime.now())) {
        error.value = l10n.contentsScheduleInvalid;
        return;
      }
      Navigator.of(context).pop((at: date.value));
    }

    return FormDialog(
      title: l10n.contentsPublishTitle(content.title ?? ''),
      icon: LucideIcons.send,
      maxWidth: 480,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: schedule.value ? l10n.contentsSchedule : l10n.contentsPublish,
          icon: schedule.value ? LucideIcons.calendarClock : LucideIcons.send,
          onPressed: submit,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.contentsPublishNow)),
              ButtonSegment(value: true, label: Text(l10n.contentsSchedule)),
            ],
            selected: {schedule.value},
            onSelectionChanged: (s) => schedule.value = s.first,
          ),
          Spacers.md,
          if (schedule.value)
            DateTimeField(
              label: l10n.contentsScheduleDate,
              value: date.value,
              firstDate: DateTime.now(),
              clearable: false,
              helperText: l10n.contentsScheduleHint,
              errorText: error.value,
              onChanged: (v) {
                date.value = v;
                error.value = null;
              },
            )
          else
            Text(l10n.contentsPublishMessage, style: context.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
