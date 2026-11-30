import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/country/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/country/presentation/widgets/country_zone_label.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création (country `null`) ou modification d'un pays.
/// Le code ISO sert d'identifiant : il n'est pas modifiable après création.
class CountryFormDialog extends HookConsumerWidget {
  const CountryFormDialog({super.key, this.country});

  final CountryModel? country;

  static Future<bool> show(BuildContext context, {CountryModel? country}) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => CountryFormDialog(country: country),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController(text: country?.name);
    final codeController = useTextEditingController(text: country?.code);
    final zone = useState(CountryZones.values.contains(country?.zone) ? country!.zone! : CountryZones.africa);
    final isActive = useState(country?.isActive ?? true);
    final state = ref.watch(countryControllerProvider);
    final isEdit = country != null;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final code = codeController.text.trim().toUpperCase();
      final body = CountryModel(
        code: code,
        name: nameController.text.trim(),
        zone: zone.value,
        isActive: isEdit ? isActive.value : null,
      );
      final notifier = ref.read(countryControllerProvider.notifier);
      if (isEdit) {
        await notifier.updateCountry(country!.code ?? code, body);
      } else {
        await notifier.create(body);
      }
      if (!context.mounted) return;
      if (!ref.read(countryControllerProvider).hasError) Navigator.of(context).pop(true);
    }

    return FormDialog(
      title: isEdit ? l10n.countriesEditTitle(country!.name ?? '') : l10n.countriesCreateTitle,
      icon: LucideIcons.earth,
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
              textCapitalization: TextCapitalization.words,
              validator: Validators.required(l10n.commonRequiredField),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: codeController,
              label: l10n.countriesCode,
              hint: l10n.countriesCodeHint,
              readOnly: isEdit,
              enabled: !isEdit,
              maxLength: 2,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]'))],
              validator: (v) => RegExp(r'^[A-Za-z]{2}$').hasMatch(v?.trim() ?? '') ? null : l10n.countriesCodeInvalid,
            ),
            const SizedBox(height: 16),
            Text(l10n.countriesZone, style: context.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                for (final z in CountryZones.values) ButtonSegment(value: z, label: Text(l10n.countryZone(z))),
              ],
              selected: {zone.value},
              onSelectionChanged: (s) => zone.value = s.first,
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
