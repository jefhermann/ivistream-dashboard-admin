import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/users/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Prolonge la période d'essai d'un utilisateur. Se ferme seulement en cas de succès.
class ExtendTrialDialog extends HookConsumerWidget {
  const ExtendTrialDialog({super.key, required this.user});

  final AdminUserModel user;

  static Future<void> show(BuildContext context, AdminUserModel user) => showDialog<void>(
    context: context,
    builder: (_) => ExtendTrialDialog(user: user),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final daysController = useTextEditingController(text: '7');
    final isLoading = ref.watch(usersControllerProvider).isLoading;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final days = int.parse(daysController.text.trim());
      await ref.read(usersControllerProvider.notifier).extendTrial(user.id, days);
      if (!context.mounted || ref.read(usersControllerProvider).hasError) return;
      context.showSuccess(l10n.usersTrialExtended(days));
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: l10n.usersExtendTrialTitle,
      subtitle: l10n.usersExtendTrialFor(user.displayName),
      icon: LucideIcons.clock,
      maxWidth: 440,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.usersExtendTrialSubmit,
          icon: LucideIcons.calendarPlus,
          isLoading: isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: AppTextField(
          controller: daysController,
          label: l10n.usersExtendTrialDays,
          prefixIcon: LucideIcons.calendarDays,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          onSubmitted: (_) => submit(),
          validator: Validators.integer(l10n.usersExtendTrialDaysError, optional: false, min: 1, max: 365),
        ),
      ),
    );
  }
}
