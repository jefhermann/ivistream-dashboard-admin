import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_labels.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/existing_video_browser.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Upload de la vidéo principale (film, documentaire, court-métrage).
Future<void> showMainVideoDialog(BuildContext context, {required String contentId, required String contentTitle}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VideoUploadDialog(
        contentId: contentId,
        title: context.l10n.contentsMainVideo,
        subtitle: contentTitle,
        segment: 'main',
      ),
    );

/// Upload d'une bande-annonce ([role] = trailer) ou d'un aperçu (preview).
Future<void> showPromoVideoDialog(BuildContext context, {required String contentId, required String role}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VideoUploadDialog(
        contentId: contentId,
        title: role == 'trailer' ? context.l10n.contentsAddTrailer : context.l10n.contentsAddPreview,
        // Le backend expose /videos/trailers/upload et /videos/previews/upload.
        segment: role == 'trailer' ? 'trailers' : 'previews',
        withTitle: true,
        defaultTitle: context.l10n.videoRole(role),
      ),
    );

/// Ferme la boîte de dialogue peu après la fin du traitement (le temps de
/// voir le badge « prêt »).
void closeDialogSoon(BuildContext context) {
  unawaited(
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (context.mounted) Navigator.of(context).pop();
    }),
  );
}

class _VideoUploadDialog extends HookConsumerWidget {
  const _VideoUploadDialog({
    required this.contentId,
    required this.title,
    required this.segment,
    this.subtitle,
    this.withTitle = false,
    this.defaultTitle,
  });

  final String contentId;
  final String title;
  final String? subtitle;
  final String segment;
  final bool withTitle;
  final String? defaultTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleController = useTextEditingController();
    final uploader = ref.watch(contentUploaderProvider);
    final l10n = context.l10n;

    return FormDialog(
      title: title,
      subtitle: subtitle,
      icon: LucideIcons.upload,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (withTitle) ...[
            AppTextField(controller: titleController, label: l10n.contentsVideoTitleOptional, hint: defaultTitle),
            Spacers.md,
          ],
          VideoSourceField(
            // Le titre est lu au moment où le fichier est choisi.
            initiateUpload: (fileName) =>
                uploader.initiateVideo(contentId, segment: segment, fileName: fileName, title: titleController.text),
            onUploaded: () {
              ref.read(contentsControllerProvider.notifier).videosChanged(contentId);
              context.showSuccess(l10n.contentsVideoUploaded);
              closeDialogSoon(context);
            },
            onAttach: (video) =>
                ref.read(contentsControllerProvider.notifier).attachVideo(contentId, segment: segment, video: video),
          ),
        ],
      ),
    );
  }
}

/// Origine de la vidéo : nouveau fichier à envoyer, ou vidéo existante.
class VideoSourceField extends HookConsumerWidget {
  const VideoSourceField({super.key, required this.initiateUpload, required this.onUploaded, required this.onAttach});

  final Future<VideoUploadTicket> Function(String fileName) initiateUpload;
  final VoidCallback onUploaded;

  /// Renvoie `true` si la vidéo a été rattachée (la boîte de dialogue se ferme).
  final Future<bool> Function(ExistingVideoRef video) onAttach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final useExisting = useState(false);
    // Changer d'onglet démonterait le champ et couperait l'envoi en cours.
    final uploadStarted = useState(false);

    Future<void> attach(ExistingVideoRef video) async {
      final ok = await onAttach(video);
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.contentsVideoAttached);
      Navigator.of(context).pop();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(l10n.contentsNewFile)),
            ButtonSegment(value: true, label: Text(l10n.contentsExistingVideo)),
          ],
          selected: {useExisting.value},
          onSelectionChanged: uploadStarted.value ? null : (s) => useExisting.value = s.first,
        ),
        Spacers.md,
        if (useExisting.value)
          ExistingVideoBrowser(pageSize: 8, onSelect: attach)
        else
          VideoUploadField(
            label: l10n.contentsVideoFile,
            initiateUpload: (fileName) {
              uploadStarted.value = true;
              return initiateUpload(fileName);
            },
            fetchStatus: ref.watch(contentUploaderProvider).status,
            onCompleted: (result) {
              // `null` = champ réinitialisé (nouvel essai).
              if (result == null) {
                uploadStarted.value = false;
              } else {
                onUploaded();
              }
            },
          ),
      ],
    );
  }
}
