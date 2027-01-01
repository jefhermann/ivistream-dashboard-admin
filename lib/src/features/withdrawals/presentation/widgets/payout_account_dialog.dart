import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/withdrawals/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/presentation/widgets/withdrawal_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Compte Mobile Money de réception d'un producteur.
class PayoutAccountDialog extends HookConsumerWidget {
  const PayoutAccountDialog({super.key, required this.producerId, this.account});

  final String producerId;
  final PayoutAccountModel? account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final method = useState(
      PayoutAccountModel.methods.contains(account?.method) ? account!.method : PayoutAccountModel.methods.first,
    );
    final phone = useTextEditingController(text: account?.phone ?? '+225');
    final name = useTextEditingController(text: account?.name);

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final ok = await ref
          .read(withdrawalsControllerProvider.notifier)
          .updateAccount(producerId, PayoutAccountModel(method: method.value, phone: phone.text, name: name.text));
      if (ok && context.mounted) Navigator.of(context).pop();
    }

    return FormDialog(
      title: l10n.withdrawalsAccount,
      subtitle: l10n.withdrawalsAccountHint,
      icon: LucideIcons.smartphone,
      maxWidth: 460,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.commonSave,
          icon: LucideIcons.check,
          isLoading: ref.watch(withdrawalsControllerProvider).isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: method.value,
              decoration: InputDecoration(labelText: l10n.withdrawalsMethod),
              items: [
                for (final m in PayoutAccountModel.methods)
                  DropdownMenuItem(value: m, child: Text(payoutMethodLabel(m))),
              ],
              onChanged: (v) => method.value = v ?? method.value,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: phone,
              label: l10n.commonPhone,
              prefixIcon: LucideIcons.phone,
              keyboardType: TextInputType.phone,
              validator: (v) => PayoutAccountModel.isValidPhone(v ?? '') ? null : l10n.withdrawalsPhoneInvalid,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: name,
              label: l10n.withdrawalsHolder,
              prefixIcon: LucideIcons.user,
              maxLength: 100,
              validator: (v) => (v?.trim().length ?? 0) == 1 ? l10n.withdrawalsHolderInvalid : null,
            ),
          ],
        ),
      ),
    );
  }
}
