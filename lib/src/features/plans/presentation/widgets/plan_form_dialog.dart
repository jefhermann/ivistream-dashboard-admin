import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/presentation/widgets/plan_labels.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création ([plan] nul) ou modification d'un plan.
class PlanFormDialog extends HookConsumerWidget {
  const PlanFormDialog({super.key, this.plan});

  final PlanModel? plan;

  /// Renvoie `true` si l'enregistrement a réussi.
  static Future<bool> show(BuildContext context, {PlanModel? plan}) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => PlanFormDialog(plan: plan),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = plan;
    final isTrial = p?.isTrial ?? false;
    final offerLocked = p?.isOfferLocked ?? false;
    // Changer le prix ne change pas la devise du plan côté API.
    final priceLocked = isTrial || (p?.hasForeignCurrency ?? false);
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final name = useTextEditingController(text: p?.name);
    final description = useTextEditingController(text: p?.description);
    final price = useTextEditingController(text: p == null ? '' : '${p.priceAmount}');
    final profiles = useTextEditingController(text: '${p?.maxProfiles ?? 1}');
    final screens = useTextEditingController(text: '${p?.maxScreens ?? 1}');
    final type = useState(p?.type ?? PlanOptions.types.first);
    final interval = useState(p?.interval ?? 'monthly');
    final zone = useState(p?.zone ?? CountryZones.africa);
    final quality = useState(p?.maxQuality ?? '720p');
    final offline = useState(p?.offlineEnabled ?? false);
    final isActive = useState(p?.isActive ?? true);
    final state = ref.watch(plansControllerProvider);

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final about = description.text.trim();
      final body = PlanRequestModel(
        name: name.text.trim(),
        description: about.isEmpty ? null : about,
        type: offerLocked ? null : type.value,
        interval: offerLocked ? null : interval.value,
        zone: offerLocked ? null : zone.value,
        priceAmount: priceLocked ? null : int.parse(price.text.trim()),
        maxQuality: quality.value,
        maxProfiles: int.parse(profiles.text.trim()),
        maxScreens: int.parse(screens.text.trim()),
        offlineEnabled: isTrial ? null : offline.value,
        isActive: isTrial ? null : isActive.value,
      );
      final notifier = ref.read(plansControllerProvider.notifier);
      final ok = p == null ? await notifier.create(body) : await notifier.updatePlan(p.id, body);
      if (ok && context.mounted) Navigator.of(context).pop(true);
    }

    final maxCount = Validators.integer(l10n.plansCountInvalid, optional: false, min: 1, max: 10);

    return FormDialog(
      title: p == null ? l10n.plansNew : l10n.plansEdit,
      subtitle: isTrial
          ? l10n.plansTrialHint
          : offerLocked
          ? l10n.plansLockedHint
          : l10n.plansUniqueHint,
      icon: LucideIcons.badgeCheck,
      maxWidth: 560,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        AppButton(
          label: p == null ? l10n.commonCreate : l10n.commonSave,
          icon: LucideIcons.check,
          isLoading: state.isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.hasError) ...[ErrorView(error: state.error!, compact: true), Spacers.md],
            AppTextField(
              controller: name,
              label: l10n.commonName,
              maxLength: 100,
              validator: Validators.required(l10n.commonRequiredField),
            ),
            Spacers.md,
            AppTextField(controller: description, label: l10n.plansDescription, minLines: 2, maxLines: 4),
            Spacers.md,
            _Select(
              label: l10n.plansType,
              value: type.value,
              values: PlanOptions.types,
              labelOf: l10n.planType,
              onChanged: offerLocked ? null : (v) => type.value = v,
            ),
            Spacers.md,
            _Select(
              label: l10n.plansInterval,
              value: interval.value,
              values: PlanOptions.intervals,
              labelOf: l10n.planInterval,
              onChanged: offerLocked ? null : (v) => interval.value = v,
            ),
            Spacers.md,
            _Select(
              label: l10n.countriesZone,
              value: zone.value,
              values: CountryZones.values,
              labelOf: l10n.countryZone,
              onChanged: offerLocked ? null : (v) => zone.value = v,
            ),
            Spacers.md,
            AppTextField(
              controller: price,
              label: '${l10n.plansPrice} (${p?.currency ?? PlanModel.saleCurrency})',
              helperText: p?.hasForeignCurrency ?? false
                  ? l10n.plansForeignCurrency(p!.currency)
                  : p == null || isTrial
                  ? null
                  : l10n.plansPriceHint,
              enabled: !priceLocked,
              keyboardType: TextInputType.number,
              // Un plan à 0 lancerait un paiement de 0.
              validator: priceLocked
                  ? null
                  : Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1, max: 10000000),
            ),
            Spacers.md,
            _Select(
              label: l10n.plansQuality,
              value: quality.value,
              values: PlanOptions.qualities,
              labelOf: (q) => q,
              onChanged: (v) => quality.value = v,
            ),
            Spacers.md,
            AppTextField(
              controller: profiles,
              label: l10n.plansMaxProfiles,
              keyboardType: TextInputType.number,
              validator: maxCount,
            ),
            Spacers.md,
            AppTextField(
              controller: screens,
              label: l10n.plansMaxScreens,
              keyboardType: TextInputType.number,
              validator: maxCount,
            ),
            if (!isTrial) ...[
              Spacers.sm,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.plansOffline),
                value: offline.value,
                onChanged: (v) => offline.value = v,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.plansOnSale),
                subtitle: Text(l10n.plansOnSaleHint),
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

/// Liste déroulante ; désactivée si [onChanged] est nul.
class _Select extends StatelessWidget {
  const _Select({
    required this.label,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final String Function(String value) labelOf;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      // La valeur actuelle peut être hors liste (type du plan d'essai).
      for (final v in {...values, value}) DropdownMenuItem(value: v, child: Text(labelOf(v))),
    ],
    onChanged: onChanged == null ? null : (v) => onChanged!(v!),
  );
}
