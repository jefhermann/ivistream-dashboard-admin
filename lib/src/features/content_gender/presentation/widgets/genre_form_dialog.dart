import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/content_gender/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création (genre `null`) ou modification d'un genre.
/// Renvoie `true` via `Navigator.pop` si l'opération a réussi.
class GenreFormDialog extends HookConsumerWidget {
  const GenreFormDialog({super.key, this.genre});

  final GenreModel? genre;

  static Future<bool> show(BuildContext context, {GenreModel? genre}) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => GenreFormDialog(genre: genre),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController(text: genre?.name);
    final isActive = useState(genre?.isActive ?? true);
    final state = ref.watch(contentGenderControllerProvider);
    final isEdit = genre != null;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final notifier = ref.read(contentGenderControllerProvider.notifier);
      if (isEdit) {
        await notifier.updateGenre(genre!.id ?? '', name: nameController.text, isActive: isActive.value);
      } else {
        await notifier.create(nameController.text);
      }
      if (!context.mounted) return;
      if (!ref.read(contentGenderControllerProvider).hasError) Navigator.of(context).pop(true);
    }

    return FormDialog(
      title: isEdit ? l10n.genresEditTitle(genre!.name ?? '') : l10n.genresCreateTitle,
      icon: LucideIcons.tags,
      maxWidth: 480,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        AppButton(
          label: isEdit ? l10n.commonSave : l10n.commonCreate,
          icon: isEdit ? LucideIcons.check : LucideIcons.plus,
          isLoading: state.isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.hasError) ...[ErrorView(error: state.error!, compact: true), const SizedBox(height: 16)],
            AppTextField(
              controller: nameController,
              label: l10n.commonName,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required(l10n.commonRequiredField),
              onSubmitted: (_) => submit(),
            ),
            if (isEdit) ...[
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.commonActive),
                value: isActive.value,
                onChanged: (v) => isActive.value = v,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
