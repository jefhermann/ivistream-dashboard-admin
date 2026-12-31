import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création ([producer] null) ou modification d'un producteur.
/// Le dialogue reste ouvert si l'API renvoie une erreur.
class ProducerFormDialog extends HookConsumerWidget {
  const ProducerFormDialog({super.key, this.producer});

  final AdminProducerModel? producer;

  static Future<void> show(BuildContext context, {AdminProducerModel? producer}) => showDialog<void>(
    context: context,
    builder: (_) => ProducerFormDialog(producer: producer),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final editing = producer != null;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController(text: producer?.name);
    final descriptionController = useTextEditingController(text: producer?.description);
    final contactController = useTextEditingController(text: producer?.contact);
    final emailController = useTextEditingController(text: producer?.email);
    final logoController = useTextEditingController(text: producer?.logoUrl);
    final country = useRef<String?>(producer?.countryCode);
    final isLoading = ref.watch(producersControllerProvider).isLoading;

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final body = ProducerRequestModel(
        name: nameController.text.trim(),
        description: descriptionController.text.trimmedOrNull,
        countryCode: country.value,
        logoUrl: logoController.text.trimmedOrNull,
        contact: contactController.text.trimmedOrNull,
        email: emailController.text.trimmedOrNull,
      );
      final controller = ref.read(producersControllerProvider.notifier);
      if (editing) {
        await controller.updateProducer(producer!.id, body);
      } else {
        await controller.create(body);
      }
      if (!context.mounted || ref.read(producersControllerProvider).hasError) return;
      context.showSuccess(editing ? l10n.producersUpdated : l10n.producersCreated);
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: editing ? l10n.producersEditTitle(producer!.name) : l10n.producersCreateTitle,
      icon: editing ? LucideIcons.pencil : LucideIcons.building2,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: editing ? l10n.commonSave : l10n.commonCreate,
          icon: editing ? LucideIcons.check : LucideIcons.plus,
          isLoading: isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: nameController,
              label: '${l10n.commonName} *',
              prefixIcon: LucideIcons.building2,
              autofocus: !editing,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required(l10n.commonRequiredField),
            ),
            Spacers.md,
            AppTextField(
              controller: descriptionController,
              label: l10n.commonDescription,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            Spacers.md,
            AppTextField(
              controller: logoController,
              label: l10n.producersLogoUrl,
              prefixIcon: LucideIcons.image,
              keyboardType: TextInputType.url,
              validator: Validators.url(l10n.personsInvalidUrl),
            ),
            Spacers.md,
            SearchDropdownField(
              label: l10n.producersOriginCountry,
              singleSelect: true,
              isRequired: false,
              preSelectedItems: producer?.countryCode == null
                  ? null
                  : [DropdownItem(label: producer!.countryCode!, value: producer!.countryCode!)],
              onSelectionChange: (codes) => country.value = codes.firstOrNull,
              onSearch: (query) async {
                final countries = await ref.read(countrySearchProvider(query).future);
                return [
                  for (final c in countries)
                    if (c.code != null) DropdownItem(label: c.name ?? c.code!, value: c.code!),
                ];
              },
            ),
            Spacers.md,
            AppTextField(controller: contactController, label: l10n.producersContact, prefixIcon: LucideIcons.phone),
            Spacers.md,
            AppTextField(
              controller: emailController,
              label: l10n.commonEmail,
              prefixIcon: LucideIcons.mail,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email(l10n.commonInvalidEmail, optional: true),
            ),
          ],
        ),
      ),
    );
  }
}
