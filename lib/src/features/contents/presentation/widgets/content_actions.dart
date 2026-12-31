import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/publish_dialog.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Publie un contenu tout de suite, ou programme sa sortie.
Future<void> publishContent(BuildContext context, WidgetRef ref, AdminContentModel content) async {
  final id = content.id;
  if (id == null) return;
  final l10n = context.l10n;
  final choice = await showPublishDialog(context, content);
  if (choice == null) return;
  final ok = await ref.read(contentsControllerProvider.notifier).publish(id, publishAt: choice.at);
  if (ok && context.mounted) context.showSuccess(choice.at == null ? l10n.contentsPublished : l10n.contentsScheduled);
}

/// Annule une sortie programmée : le contenu repasse en brouillon.
Future<void> cancelContentSchedule(BuildContext context, WidgetRef ref, AdminContentModel content) async {
  final id = content.id;
  if (id == null) return;
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.contentsUnscheduleTitle(content.title ?? ''),
    message: l10n.contentsUnscheduleMessage,
    confirmLabel: l10n.contentsUnschedule,
    cancelLabel: l10n.commonClose,
    icon: LucideIcons.calendarX,
    destructive: true,
  );
  if (!confirmed) return;
  final ok = await ref.read(contentsControllerProvider.notifier).cancelSchedule(id);
  if (ok && context.mounted) context.showSuccess(l10n.contentsUnscheduled);
}

/// Archive un contenu après confirmation.
Future<void> archiveContent(BuildContext context, WidgetRef ref, AdminContentModel content) async {
  final id = content.id;
  if (id == null) return;
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.contentsArchiveTitle(content.title ?? ''),
    message: l10n.contentsArchiveMessage,
    confirmLabel: l10n.contentsArchive,
    icon: LucideIcons.archive,
    destructive: true,
  );
  if (!confirmed) return;
  final ok = await ref.read(contentsControllerProvider.notifier).archive(id);
  if (ok && context.mounted) context.showSuccess(l10n.contentsArchived);
}

/// Boutons publier / archiver selon le statut.
class ContentStatusActions extends ConsumerWidget {
  const ContentStatusActions({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!content.isPublished)
          IconButton(
            tooltip: l10n.contentsPublish,
            onPressed: () => publishContent(context, ref, content),
            icon: const Icon(LucideIcons.send, size: 18, color: Color(0xFF10B981)),
          ),
        if (content.isScheduled)
          IconButton(
            tooltip: l10n.contentsUnschedule,
            onPressed: () => cancelContentSchedule(context, ref, content),
            icon: Icon(LucideIcons.calendarX, size: 18, color: context.colors.error),
          ),
        if (content.isPublished)
          IconButton(
            tooltip: l10n.contentsArchive,
            onPressed: () => archiveContent(context, ref, content),
            icon: Icon(LucideIcons.archive, size: 18, color: context.colors.error),
          ),
      ],
    );
  }
}
