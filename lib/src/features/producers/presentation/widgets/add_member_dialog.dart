import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/producers/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/widgets/invite_link_dialog.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/widgets/producer_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Ajoute un membre (ou désigne le propriétaire) d'un producteur.
class AddMemberDialog extends HookConsumerWidget {
  const AddMemberDialog({super.key, required this.producerId});

  final String producerId;

  static Future<void> show(BuildContext context, String producerId) => showDialog<void>(
    context: context,
    builder: (_) => AddMemberDialog(producerId: producerId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final lastNameController = useTextEditingController();
    final firstNameController = useTextEditingController();
    final emailController = useTextEditingController();
    final role = useState(ProducerMemberRole.viewer);
    final isLoading = ref.watch(producersControllerProvider).isLoading;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final email = emailController.text.trim();
      final inviteUrl = await ref
          .read(producersControllerProvider.notifier)
          .addMember(
            producerId: producerId,
            email: email,
            role: role.value,
            firstName: firstNameController.text,
            lastName: lastNameController.text,
          );
      if (!context.mounted || ref.read(producersControllerProvider).hasError) return;
      if (inviteUrl == null) {
        context.showSuccess(l10n.producersMemberAdded);
        Navigator.of(context).pop();
        return;
      }
      final navigator = Navigator.of(context)..pop();
      if (!navigator.mounted) return;
      await showDialog<void>(
        context: navigator.context,
        // Le lien serait perdu en cas de clic à côté.
        barrierDismissible: false,
        builder: (_) => InviteLinkDialog(email: email, url: inviteUrl),
      );
    }

    return FormDialog(
      title: l10n.producersAddMember,
      icon: LucideIcons.userPlus,
      maxWidth: 480,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonAdd, icon: LucideIcons.userPlus, isLoading: isLoading, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: lastNameController,
                    label: l10n.producersMemberLastName,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: firstNameController,
                    label: l10n.producersMemberFirstName,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            ),
            Spacers.md,
            AppTextField(
              controller: emailController,
              label: '${l10n.commonEmail} *',
              prefixIcon: LucideIcons.mail,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              validator: Validators.email(l10n.commonInvalidEmail),
            ),
            Spacers.md,
            DropdownButtonFormField<ProducerMemberRole>(
              initialValue: role.value,
              decoration: InputDecoration(
                labelText: l10n.commonRole,
                prefixIcon: const Icon(LucideIcons.shield, size: 18),
              ),
              items: [
                for (final r in ProducerMemberRole.values) DropdownMenuItem(value: r, child: Text(r.label(l10n))),
              ],
              onChanged: (value) => role.value = value ?? ProducerMemberRole.viewer,
            ),
            if (role.value == ProducerMemberRole.owner) ...[
              Spacers.sm,
              Text(l10n.producersOwnerHint, style: context.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
