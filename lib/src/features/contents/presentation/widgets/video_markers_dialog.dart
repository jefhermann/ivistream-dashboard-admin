import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Marqueurs de lecture d'une vidéo prête : intro et générique de fin.
Future<void> showVideoMarkersDialog(BuildContext context, {required String videoId, required String title}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _VideoMarkersDialog(videoId: videoId, title: title),
    );

class _VideoMarkersDialog extends ConsumerWidget {
  const _VideoMarkersDialog({required this.videoId, required this.title});

  final String videoId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(videoStatusProvider(videoId))) {
    AsyncValue(:final value?) => _MarkersForm(videoId: videoId, title: title, video: value),
    AsyncValue(:final error?) => FormDialog(
      title: context.l10n.contentsMarkers,
      icon: LucideIcons.timer,
      child: ErrorView(error: error, onRetry: () => ref.invalidate(videoStatusProvider(videoId))),
    ),
    _ => FormDialog(title: context.l10n.contentsMarkers, icon: LucideIcons.timer, child: const LoadingView()),
  };
}

class _MarkersForm extends HookConsumerWidget {
  const _MarkersForm({required this.videoId, required this.title, required this.video});

  final String videoId;
  final String title;
  final VideoStatusModel video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    String text(int? seconds) => seconds == null ? '' : TimecodeUtil.format(seconds);
    final introStart = useTextEditingController(text: text(video.markers.introStart));
    final introEnd = useTextEditingController(text: text(video.markers.introEnd));
    final credits = useTextEditingController(text: text(video.markers.creditsStart));
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));
    final duration = video.durationSeconds;

    String? timecode(String? value) {
      if (value.isNullOrBlank) return null;
      final seconds = TimecodeUtil.parse(value!);
      if (seconds == null) return l10n.contentsMarkersInvalid;
      return duration != null && seconds >= duration ? l10n.contentsMarkersTooLong : null;
    }

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final markers = VideoMarkersModel(
        introStart: TimecodeUtil.parse(introStart.text),
        introEnd: TimecodeUtil.parse(introEnd.text),
        creditsStart: TimecodeUtil.parse(credits.text),
      );
      final ok = await ref.read(contentsControllerProvider.notifier).updateMarkers(videoId, markers);
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.commonSaved);
      Navigator.of(context).pop();
    }

    Widget field(TextEditingController controller, String label, {FormFieldValidator<String>? validator}) =>
        AppTextField(
          controller: controller,
          label: label,
          hint: '1:35',
          prefixIcon: LucideIcons.timer,
          validator: validator ?? timecode,
        );

    return FormDialog(
      title: l10n.contentsMarkers,
      subtitle: duration == null ? title : '$title · ${TimecodeUtil.format(duration)}',
      icon: LucideIcons.timer,
      maxWidth: 460,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonSave, isLoading: isSaving, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.contentsMarkersHint, style: context.textTheme.bodySmall),
            Spacers.md,
            field(introStart, l10n.contentsIntroStart),
            Spacers.md,
            field(
              introEnd,
              l10n.contentsIntroEnd,
              validator: (value) {
                final error = timecode(value);
                if (error != null) return error;
                // L'intro a un début ET une fin, dans cet ordre.
                if (value.isNullOrBlank != introStart.text.isNullOrBlank) return l10n.contentsIntroBothRequired;
                final start = TimecodeUtil.parse(introStart.text);
                final end = TimecodeUtil.parse(value ?? '');
                return start != null && end != null && end <= start ? l10n.contentsIntroOrder : null;
              },
            ),
            Spacers.md,
            field(
              credits,
              l10n.contentsCreditsStart,
              validator: (value) {
                final error = timecode(value);
                if (error != null) return error;
                final start = TimecodeUtil.parse(value ?? '');
                final minimum = TimecodeUtil.parse(introEnd.text) ?? 0;
                return start != null && start <= minimum ? l10n.contentsCreditsOrder : null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
