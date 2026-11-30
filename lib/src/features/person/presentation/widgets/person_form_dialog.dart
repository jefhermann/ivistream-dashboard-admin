import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/person/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création (person `null`) ou modification d'une personne.
/// Renvoie `true` via `Navigator.pop` si l'opération a réussi.
class PersonFormDialog extends HookConsumerWidget {
  const PersonFormDialog({super.key, this.person});

  final PersonModel? person;

  static Future<bool> show(BuildContext context, {PersonModel? person}) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => PersonFormDialog(person: person),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController(text: person?.name);
    final bioController = useTextEditingController(text: person?.bio);
    final photoController = useTextEditingController(text: person?.photoUrl);
    final isActive = useState(person?.isActive ?? true);
    useListenable(nameController);
    useListenable(photoController);
    final state = ref.watch(personControllerProvider);
    final isEdit = person != null;

    String? validateUrl(String? value) {
      final v = value?.trim() ?? '';
      if (v.isEmpty) return null;
      final uri = Uri.tryParse(v);
      return (uri != null && uri.hasScheme && uri.host.isNotEmpty) ? null : l10n.personsInvalidUrl;
    }

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final body = PersonModel(
        name: nameController.text.trim(),
        bio: bioController.text.trim().trimmedOrNull,
        photoUrl: photoController.text.trimmedOrNull,
        isActive: isEdit ? isActive.value : null,
      );
      final notifier = ref.read(personControllerProvider.notifier);
      if (isEdit) {
        await notifier.updatePerson(person!.id ?? '', body);
      } else {
        await notifier.create(body);
      }
      if (!context.mounted) return;
      if (!ref.read(personControllerProvider).hasError) Navigator.of(context).pop(true);
    }

    return FormDialog(
      title: isEdit ? l10n.personsEditTitle(person!.name ?? '') : l10n.personsCreateTitle,
      icon: LucideIcons.contact,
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
            Row(
              children: [
                AppAvatar(
                  name: nameController.text.isEmpty ? '?' : nameController.text,
                  imageUrl: validateUrl(photoController.text) == null ? photoController.text.trim() : null,
                  size: 56,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppTextField(
                    controller: nameController,
                    label: l10n.commonName,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    validator: Validators.required(l10n.commonRequiredField),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: photoController,
              label: l10n.personsPhotoUrl,
              prefixIcon: LucideIcons.image,
              keyboardType: TextInputType.url,
              validator: validateUrl,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: bioController,
              label: l10n.personsBio,
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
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
