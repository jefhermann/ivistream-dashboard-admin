import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/revenues/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Part gardée par la plateforme sur les revenus d'un producteur.
class PlatformShareDialog extends HookConsumerWidget {
  const PlatformShareDialog({super.key, required this.producer});

  final ProducerRevenueModel producer;

  /// Accepte la virgule décimale ; `null` hors de 0–100.
  static num? parse(String? value) {
    final pct = num.tryParse((value ?? '').trim().replaceAll(',', '.'));
    return pct != null && pct >= 0 && pct <= 100 ? pct : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final current = producer.platformSharePct;
    final pct = useTextEditingController(text: '${current % 1 == 0 ? current.toInt() : current}');

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final ok = await ref
          .read(revenuesControllerProvider.notifier)
          .setPlatformShare(producer.producerId, parse(pct.text)!);
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.commonSaved);
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: producer.producerName ?? l10n.commonUnknown,
      subtitle: l10n.revenuesShareHint,
      icon: LucideIcons.percent,
      maxWidth: 420,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: l10n.commonSave,
          icon: LucideIcons.check,
          isLoading: ref.watch(revenuesControllerProvider).isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: AppTextField(
          controller: pct,
          label: l10n.revenuesShareLabel,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          validator: (v) => parse(v) == null ? l10n.revenuesShareInvalid : null,
          onSubmitted: (_) => submit(),
        ),
      ),
    );
  }
}
