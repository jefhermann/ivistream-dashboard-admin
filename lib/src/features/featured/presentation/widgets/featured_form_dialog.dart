import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/contents.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Mise à la une ([featured] nul) ou modification de sa période / position.
class FeaturedFormDialog extends HookConsumerWidget {
  const FeaturedFormDialog({super.key, this.featured});

  final FeaturedModel? featured;

  /// Renvoie `true` si l'enregistrement a réussi.
  static Future<bool> show(BuildContext context, {FeaturedModel? featured}) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => FeaturedFormDialog(featured: featured),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isEdit = featured != null;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final contentId = useState<String?>(null);
    final positionController = useTextEditingController(text: '${featured?.position ?? 1}');
    final startsAt = useState<DateTime?>(featured?.startsAt.toDateOrNull);
    final endsAt = useState<DateTime?>(featured?.endsAt.toDateOrNull);
    final pinned = useState(featured?.isPinned ?? false);
    final periodError = useState<String?>(null);
    final state = ref.watch(featuredControllerProvider);

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      if (!isEdit && contentId.value == null) return;
      final end = endsAt.value;
      if (end != null && !end.isAfter(startsAt.value ?? DateTime.now())) {
        periodError.value = l10n.featuredInvalidPeriod;
        return;
      }
      final body = FeaturedRequestModel(
        contentId: contentId.value,
        startsAt: startsAt.value,
        endsAt: end,
        position: int.parse(positionController.text.trim()),
        pinned: pinned.value,
      );
      final notifier = ref.read(featuredControllerProvider.notifier);
      final ok = isEdit ? await notifier.updateFeatured(featured!.id, body) : await notifier.create(body);
      if (ok && context.mounted) Navigator.of(context).pop(true);
    }

    return FormDialog(
      title: isEdit ? l10n.featuredEdit : l10n.featuredNew,
      subtitle: featured?.content?.title,
      icon: LucideIcons.sparkles,
      maxWidth: 520,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        AppButton(
          label: isEdit ? l10n.commonSave : l10n.commonAdd,
          icon: LucideIcons.check,
          isLoading: state.isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.hasError) ...[ErrorView(error: state.error!, compact: true), Spacers.md],
            if (!isEdit) ...[
              SearchDropdownField(
                label: l10n.featuredContent,
                singleSelect: true,
                onSelectionChange: (ids) => contentId.value = ids.firstOrNull,
                onSearch: (q) async {
                  final contents = await ref.read(releasedContentSearchProvider(q).future);
                  return [
                    for (final c in contents)
                      if (c.id != null) DropdownItem(label: c.title ?? l10n.commonUnknown, value: c.id!),
                  ];
                },
              ),
              Spacers.xs,
              Text(l10n.featuredContentHint, style: context.textTheme.bodySmall),
              Spacers.md,
            ],
            DateTimeField(
              label: l10n.featuredStartsAt,
              helperText: isEdit ? null : l10n.featuredStartsAtHint,
              value: startsAt.value,
              clearable: !isEdit,
              onChanged: (v) {
                startsAt.value = v;
                periodError.value = null;
              },
            ),
            Spacers.md,
            DateTimeField(
              label: l10n.featuredEndsAt,
              helperText: l10n.featuredEndsAtHint,
              errorText: periodError.value,
              value: endsAt.value,
              onChanged: (v) {
                endsAt.value = v;
                periodError.value = null;
              },
            ),
            Spacers.md,
            AppTextField(
              controller: positionController,
              label: l10n.featuredPosition,
              helperText: l10n.featuredPositionHint,
              keyboardType: TextInputType.number,
              validator: Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1),
            ),
            Spacers.sm,
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.featuredPinned),
              subtitle: Text(l10n.featuredPinnedHint),
              value: pinned.value,
              onChanged: (v) => pinned.value = v,
            ),
          ],
        ),
      ),
    );
  }
}
