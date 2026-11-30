import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/team/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/team/presentation/widgets/admin_role_label.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Invitation d'un nouvel administrateur. Se ferme sur succès (`true`).
class InviteMemberDialog extends HookConsumerWidget {
  const InviteMemberDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final emailController = useTextEditingController();
    final role = useState(AdminRole.analyst);
    final state = ref.watch(teamControllerProvider);

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      await ref.read(teamControllerProvider.notifier).invite(email: emailController.text, role: role.value);
      if (!context.mounted || ref.read(teamControllerProvider).hasError) return;
      context.showSuccess(l10n.teamInviteSent);
      Navigator.of(context).pop(true);
    }

    return FormDialog(
      title: l10n.teamInviteTitle,
      subtitle: l10n.teamInviteSubtitle,
      icon: LucideIcons.userPlus,
      maxWidth: 480,
      actions: [
        AppButton.secondary(
          label: l10n.commonCancel,
          onPressed: state.isLoading ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(label: l10n.teamInviteSend, icon: LucideIcons.send, isLoading: state.isLoading, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: emailController,
              label: l10n.commonEmail,
              prefixIcon: LucideIcons.mail,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              validator: Validators.email(l10n.commonInvalidEmail),
              onSubmitted: (_) => submit(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AdminRole>(
              initialValue: role.value,
              decoration: InputDecoration(
                labelText: l10n.commonRole,
                prefixIcon: const Icon(LucideIcons.shield, size: 18),
              ),
              items: [for (final r in AdminRole.values) DropdownMenuItem(value: r, child: Text(r.label(l10n)))],
              onChanged: (r) => role.value = r ?? role.value,
            ),
          ],
        ),
      ),
    );
  }
}

/// Choix d'un rôle. Renvoie le rôle sélectionné.
class RolePickerDialog extends StatelessWidget {
  const RolePickerDialog({super.key, required this.current});

  final AdminRole current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormDialog(
      title: l10n.teamChangeRole,
      icon: LucideIcons.shield,
      maxWidth: 420,
      child: RadioGroup<AdminRole>(
        groupValue: current,
        onChanged: (r) => Navigator.of(context).pop(r),
        child: Column(
          children: [
            for (final r in AdminRole.values)
              RadioListTile<AdminRole>(value: r, contentPadding: EdgeInsets.zero, title: Text(r.label(l10n))),
          ],
        ),
      ),
    );
  }
}
