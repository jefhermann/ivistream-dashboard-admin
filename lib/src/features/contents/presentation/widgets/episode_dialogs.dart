import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/video_dialogs.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création d'une saison (métadonnées seules).
Future<void> showAddSeasonDialog(BuildContext context, {required String contentId, required int nextNumber}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _SeasonDialog(contentId: contentId, nextNumber: nextNumber),
    );

/// Modification du numéro, du titre et de l'affiche d'une saison.
Future<void> showEditSeasonDialog(BuildContext context, {required String contentId, required SeasonModel season}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _SeasonDialog(contentId: contentId, nextNumber: season.number ?? 1, season: season),
    );

class _SeasonDialog extends HookConsumerWidget {
  const _SeasonDialog({required this.contentId, required this.nextNumber, this.season});

  final String contentId;
  final int nextNumber;

  /// Non nul → modification.
  final SeasonModel? season;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final numberController = useTextEditingController(text: '$nextNumber');
    final titleController = useTextEditingController(text: season?.title);
    final posterController = useTextEditingController(text: season?.posterUrl);
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));
    final l10n = context.l10n;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final controller = ref.read(contentsControllerProvider.notifier);
      final number = int.parse(numberController.text.trim());
      final title = titleController.text.trim();
      final posterUrl = posterController.text.trim();
      final edited = season;
      final bool ok;
      if (edited == null) {
        ok = await controller.addSeason(contentId, number: number, title: title.trimmedOrNull);
      } else {
        // Seuls les champs modifiés sont envoyés.
        final changes = <String, dynamic>{
          if (number != edited.number) 'number': number,
          if (title != (edited.title ?? '')) 'title': title.trimmedOrNull,
          if (posterUrl != (edited.posterUrl ?? '')) 'posterUrl': posterUrl.trimmedOrNull,
        };
        ok = changes.isEmpty || await controller.updateSeason(contentId, edited.id ?? '', changes);
      }
      if (!context.mounted) return;
      // En cas d'échec, l'écran de détail affiche l'erreur (ref.listen) ; la boîte reste ouverte.
      if (ok) {
        context.showSuccess(edited == null ? l10n.contentsSeasonCreated : l10n.commonSaved);
        Navigator.of(context).pop();
      }
    }

    return FormDialog(
      title: season == null ? l10n.contentsAddSeason : l10n.contentsEditSeason,
      icon: LucideIcons.layers,
      maxWidth: 440,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: season == null ? l10n.commonCreate : l10n.commonSave, isLoading: isSaving, onPressed: submit),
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
            if (season != null) ...[
              Spacers.md,
              AppTextField(
                controller: posterController,
                label: l10n.contentsPosterUrl,
                prefixIcon: LucideIcons.image,
                keyboardType: TextInputType.url,
                validator: Validators.url(l10n.personsInvalidUrl),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Épisode + sa vidéo (envoi ou vidéo existante).
///
/// [episode] non nul → ajoute la vidéo manquante de cet épisode ; l'API
/// retrouve l'épisode par ses numéros de saison et d'épisode.
Future<void> showEpisodeVideoDialog(
  BuildContext context, {
  required String contentId,
  required int seasonNumber,
  required int nextEpisodeNumber,
  String? seasonId,
  EpisodeModel? episode,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _EpisodeVideoDialog(
    contentId: contentId,
    seasonId: seasonId,
    seasonNumber: seasonNumber,
    nextNumber: episode?.number ?? nextEpisodeNumber,
    episode: episode,
  ),
);

class _EpisodeVideoDialog extends HookConsumerWidget {
  const _EpisodeVideoDialog({
    required this.contentId,
    required this.seasonNumber,
    required this.nextNumber,
    this.seasonId,
    this.episode,
  });

  final String contentId;

  /// Requis pour créer l'épisode sans vidéo.
  final String? seasonId;
  final int seasonNumber;
  final int nextNumber;
  final EpisodeModel? episode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numberController = useTextEditingController(text: '$nextNumber');
    final titleController = useTextEditingController(text: episode?.title);
    final descriptionController = useTextEditingController(text: episode?.description);
    final availableAt = useState<DateTime?>(episode?.availableAt.toDateOrNull);
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));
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
    final uploadStarted = useState(false);
    useEffect(() {
      if (metadataValid) showUpload.value = true;
      return null;
    }, [metadataValid]);

    Future<void> createWithoutVideo() async {
      final ok = await ref
          .read(contentsControllerProvider.notifier)
          .createEpisode(
            contentId,
            seasonId!,
            number: episodeNumber!,
            title: titleController.text,
            description: descriptionController.text,
            availableAt: availableAt.value,
          );
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.contentsEpisodeCreated);
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: episode == null ? l10n.contentsAddEpisode : l10n.contentsAddVideo,
      subtitle: l10n.contentsSeasonLabel(seasonNumber),
      icon: LucideIcons.tvMinimalPlay,
      actions: [
        if (episode == null && seasonId != null)
          AppButton.secondary(
            label: l10n.contentsCreateWithoutVideo,
            isLoading: isSaving,
            onPressed: metadataValid && !uploadStarted.value ? createWithoutVideo : null,
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: numberController,
            label: l10n.contentsEpisodeNumber,
            // Changer le numéro viserait un autre épisode.
            readOnly: episode != null,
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
          Spacers.md,
          DateTimeField(
            label: l10n.contentsAvailableAt,
            helperText: l10n.contentsAvailableAtHint,
            value: availableAt.value,
            onChanged: (v) => availableAt.value = v,
          ),
          Spacers.lg,
          if (showUpload.value)
            VideoSourceField(
              initiateUpload: (fileName) {
                uploadStarted.value = true;
                return uploader.initiateEpisode(
                  contentId,
                  seasonNumber: seasonNumber,
                  episodeNumber: int.tryParse(numberController.text.trim()) ?? nextNumber,
                  title: titleController.text,
                  description: descriptionController.text,
                  availableAt: availableAt.value,
                  fileName: fileName,
                );
              },
              onUploaded: () {
                ref.read(contentsControllerProvider.notifier).videosChanged(contentId);
                context.showSuccess(l10n.contentsVideoUploaded);
                closeDialogSoon(context);
              },
              onAttach: (video) async {
                if (!metadataValid) {
                  context.showError(l10n.contentsEpisodeFillFirst);
                  return false;
                }
                return await ref
                    .read(contentsControllerProvider.notifier)
                    .attachEpisodeVideo(
                      contentId,
                      seasonNumber: seasonNumber,
                      episodeNumber: episodeNumber,
                      title: titleController.text,
                      description: descriptionController.text,
                      availableAt: availableAt.value,
                      video: video,
                    );
              },
            )
          else
            Text(l10n.contentsEpisodeFillFirst, style: context.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Modification des métadonnées d'un épisode (jamais de sa vidéo).
Future<void> showEditEpisodeDialog(BuildContext context, {required String contentId, required EpisodeModel episode}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _EditEpisodeDialog(contentId: contentId, episode: episode),
    );

class _EditEpisodeDialog extends HookConsumerWidget {
  const _EditEpisodeDialog({required this.contentId, required this.episode});

  final String contentId;
  final EpisodeModel episode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final numberController = useTextEditingController(text: episode.number?.toString());
    final titleController = useTextEditingController(text: episode.title);
    final descriptionController = useTextEditingController(text: episode.description);
    final thumbnailController = useTextEditingController(text: episode.thumbnailUrl);
    final initialDate = episode.availableAt.toDateOrNull;
    final availableAt = useState<DateTime?>(initialDate);
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final number = int.parse(numberController.text.trim());
      final title = titleController.text.trim();
      final description = descriptionController.text.trim();
      final thumbnailUrl = thumbnailController.text.trim();
      // Seuls les champs modifiés sont envoyés : la miniature affichée peut
      // être celle générée par Mux, qu'il ne faut pas figer sur l'épisode.
      final changes = <String, dynamic>{
        if (number != episode.number) 'number': number,
        if (title != (episode.title ?? '')) 'title': title,
        if (description != (episode.description ?? '')) 'description': description,
        if (thumbnailUrl != (episode.thumbnailUrl ?? '')) 'thumbnailUrl': thumbnailUrl.trimmedOrNull,
        if (availableAt.value != initialDate) 'availableAt': availableAt.value?.toUtc().toIso8601String(),
      };
      final ok =
          changes.isEmpty ||
          await ref.read(contentsControllerProvider.notifier).updateEpisode(contentId, episode.id ?? '', changes);
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.commonSaved);
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: l10n.contentsEditEpisode,
      icon: LucideIcons.pencil,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonSave, isLoading: isSaving, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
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
            Spacers.md,
            AppTextField(
              controller: thumbnailController,
              label: l10n.contentsThumbnailUrl,
              prefixIcon: LucideIcons.image,
              keyboardType: TextInputType.url,
              validator: Validators.url(l10n.personsInvalidUrl),
            ),
            Spacers.md,
            DateTimeField(
              label: l10n.contentsAvailableAt,
              helperText: l10n.contentsAvailableAtHint,
              value: availableAt.value,
              onChanged: (v) => availableAt.value = v,
            ),
          ],
        ),
      ),
    );
  }
}
