import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/person/person.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création rapide d'une personne depuis le formulaire de contenu, sans
/// quitter la page (passe par le contrôleur de la feature `person`).
Future<void> showQuickPersonDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _QuickPersonDialog());

class _QuickPersonDialog extends HookConsumerWidget {
  const _QuickPersonDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController();
    final bioController = useTextEditingController();
    final isSaving = ref.watch(personControllerProvider.select((s) => s.isLoading));
    final l10n = context.l10n;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final controller = ref.read(personControllerProvider.notifier);
      await controller.create(
        PersonModel(
          name: nameController.text.trim(),
          bio: bioController.text.trim().isEmpty ? null : bioController.text.trim(),
        ),
      );
      if (!context.mounted) return;
      final state = ref.read(personControllerProvider);
      if (state.hasError) {
        context.showError(state.error!.toLocalizedMessage(context));
      } else {
        context.showSuccess(l10n.contentsPersonCreated);
        Navigator.of(context).pop();
      }
    }

    return FormDialog(
      title: l10n.contentsNewPerson,
      subtitle: l10n.contentsNewPersonHint,
      icon: LucideIcons.userRoundPlus,
      maxWidth: 460,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: isSaving ? null : () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonCreate, isLoading: isSaving, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
          children: [
            AppTextField(
              controller: nameController,
              label: l10n.commonName,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required(l10n.commonRequiredField),
            ),
            Spacers.md,
            AppTextField(controller: bioController, label: l10n.contentsPersonBio, maxLines: 3),
          ],
        ),
      ),
    );
  }
}
