import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_labels.dart';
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
void _closeSoon(BuildContext context) {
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
          VideoUploadField(
            label: l10n.contentsVideoFile,
            // Le titre est lu au moment où le fichier est choisi.
            initiateUpload: (fileName) =>
                uploader.initiateVideo(contentId, segment: segment, fileName: fileName, title: titleController.text),
            fetchStatus: uploader.status,
            onCompleted: (result) {
              if (result == null) return;
              ref.read(contentsControllerProvider.notifier).videosChanged(contentId);
              context.showSuccess(l10n.contentsVideoUploaded);
              _closeSoon(context);
            },
          ),
        ],
      ),
    );
  }
}

/// Création d'une saison (métadonnées seules).
Future<void> showAddSeasonDialog(BuildContext context, {required String contentId, required int nextNumber}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _AddSeasonDialog(contentId: contentId, nextNumber: nextNumber),
    );

class _AddSeasonDialog extends HookConsumerWidget {
  const _AddSeasonDialog({required this.contentId, required this.nextNumber});

  final String contentId;
  final int nextNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final numberController = useTextEditingController(text: '$nextNumber');
    final titleController = useTextEditingController();
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));
    final l10n = context.l10n;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final ok = await ref
          .read(contentsControllerProvider.notifier)
          .addSeason(
            contentId,
            number: int.parse(numberController.text.trim()),
            title: titleController.text.trim().isEmpty ? null : titleController.text.trim(),
          );
      if (!context.mounted) return;
      // En cas d'échec, l'écran de détail affiche l'erreur (ref.listen) ; la boîte reste ouverte.
      if (ok) {
        context.showSuccess(l10n.contentsSeasonCreated);
        Navigator.of(context).pop();
      }
    }

    return FormDialog(
      title: l10n.contentsAddSeason,
      icon: LucideIcons.layers,
      maxWidth: 440,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonCreate, isLoading: isSaving, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
          children: [
            AppTextField(
              controller: numberController,
              label: l10n.contentsSeasonNumber,
              keyboardType: TextInputType.number,
              validator: Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1),
            ),
            Spacers.md,
            AppTextField(controller: titleController, label: l10n.contentsTitleOptional, onSubmitted: (_) => submit()),
          ],
        ),
      ),
    );
  }
}

/// Création d'un épisode : métadonnées puis upload de la vidéo.
Future<void> showAddEpisodeDialog(
  BuildContext context, {
  required String contentId,
  required int seasonNumber,
  required int nextEpisodeNumber,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _AddEpisodeDialog(contentId: contentId, seasonNumber: seasonNumber, nextNumber: nextEpisodeNumber),
);

class _AddEpisodeDialog extends HookConsumerWidget {
  const _AddEpisodeDialog({required this.contentId, required this.seasonNumber, required this.nextNumber});

  final String contentId;
  final int seasonNumber;
  final int nextNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numberController = useTextEditingController(text: '$nextNumber');
    final titleController = useTextEditingController();
    final descriptionController = useTextEditingController();
    useListenable(numberController);
    useListenable(titleController);
    final uploader = ref.watch(contentUploaderProvider);
    final l10n = context.l10n;

    final episodeNumber = int.tryParse(numberController.text.trim());
    // L'upload n'est proposé qu'une fois les métadonnées valides
    // (avant : un numéro vide partait en « 0 »).
    final metadataValid = episodeNumber != null && episodeNumber > 0 && titleController.text.trim().isNotEmpty;
    // Une fois affiché, le champ reste en place (pas de démontage en cours d'upload).
    final showUpload = useState(false);
    useEffect(() {
      if (metadataValid) showUpload.value = true;
      return null;
    }, [metadataValid]);

    return FormDialog(
      title: l10n.contentsAddEpisode,
      subtitle: l10n.contentsSeasonLabel(seasonNumber),
      icon: LucideIcons.tvMinimalPlay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: numberController,
            label: l10n.contentsEpisodeNumber,
            keyboardType: TextInputType.number,
            validator: Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1),
          ),
          Spacers.md,
          AppTextField(
            controller: titleController,
            label: l10n.contentsEpisodeTitle,
            validator: Validators.required(l10n.commonRequiredField),
          ),
          Spacers.md,
          AppTextField(controller: descriptionController, label: l10n.commonDescription, maxLines: 3),
          Spacers.lg,
          if (showUpload.value)
            VideoUploadField(
              label: l10n.contentsVideoFile,
              initiateUpload: (fileName) => uploader.initiateEpisode(
                contentId,
                seasonNumber: seasonNumber,
                episodeNumber: int.tryParse(numberController.text.trim()) ?? nextNumber,
                title: titleController.text,
                description: descriptionController.text,
                fileName: fileName,
              ),
              fetchStatus: uploader.status,
              onCompleted: (result) {
                if (result == null) return;
                ref.read(contentsControllerProvider.notifier).videosChanged(contentId);
                context.showSuccess(l10n.contentsVideoUploaded);
                _closeSoon(context);
              },
            )
          else
            Text(l10n.contentsEpisodeFillFirst, style: context.textTheme.bodySmall),
        ],
      ),
    );
  }
}
