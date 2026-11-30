import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Publie un contenu après confirmation.
Future<void> publishContent(BuildContext context, WidgetRef ref, AdminContentModel content) async {
  final id = content.id;
  if (id == null) return;
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.contentsPublishTitle(content.title ?? ''),
    message: l10n.contentsPublishMessage,
    confirmLabel: l10n.contentsPublish,
    icon: LucideIcons.send,
  );
  if (!confirmed) return;
  final ok = await ref.read(contentsControllerProvider.notifier).publish(id);
  if (ok && context.mounted) context.showSuccess(l10n.contentsPublished);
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
