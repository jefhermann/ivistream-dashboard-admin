import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Pays où le contenu est disponible (quand il n'est pas mondial).
class ContentAvailabilitySection extends ConsumerWidget {
  const ContentAvailabilitySection({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = content.id ?? '';
    if (content.isGlobal) {
      return AppCard(
        title: l10n.contentsAvailability,
        icon: LucideIcons.earth,
        child: Text(l10n.contentsAvailabilityGlobalHint, style: context.textTheme.bodyMedium),
      );
    }

    final countries = ref.watch(contentAvailabilityProvider(id));
    final isBusy = ref.watch(contentsControllerProvider.select((s) => s.isLoading));

    Future<void> remove(ContentAvailabilityModel country) async {
      final ok = await ref.read(contentsControllerProvider.notifier).removeCountry(id, country.countryCode);
      if (ok && context.mounted) context.showSuccess(l10n.commonSaved);
    }

    return AppCard(
      title: l10n.contentsAvailability,
      icon: LucideIcons.earth,
      trailing: AppButton.ghost(
        label: l10n.contentsAddCountries,
        icon: LucideIcons.plus,
        compact: true,
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _AddCountriesDialog(contentId: id),
        ),
      ),
      child: switch (countries) {
        AsyncValue(:final value?) when value.isEmpty => EmptyView(
          message: l10n.contentsNoCountry,
          icon: LucideIcons.mapPinOff,
          compact: true,
        ),
        AsyncValue(:final value?) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in value)
              InputChip(
                label: Text(c.name ?? c.countryCode),
                deleteIcon: const Icon(LucideIcons.x, size: 14),
                deleteButtonTooltipMessage: l10n.commonRemove,
                onDeleted: isBusy ? null : () => remove(c),
              ),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentAvailabilityProvider(id)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _AddCountriesDialog extends HookConsumerWidget {
  const _AddCountriesDialog({required this.contentId});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final codes = useState<List<String>>(const []);
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));

    Future<void> submit() async {
      final ok = await ref.read(contentsControllerProvider.notifier).addCountries(contentId, codes.value);
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.commonSaved);
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: l10n.contentsAddCountries,
      icon: LucideIcons.earth,
      maxWidth: 480,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonAdd, isLoading: isSaving, onPressed: codes.value.isEmpty ? null : submit),
      ],
      child: SearchDropdownField(
        label: l10n.navCountries,
        onSelectionChange: (ids) => codes.value = ids,
        onSearch: (q) async {
          final countries = (await ref.read(countryRepositoryProvider).getAll(search: q, limit: 50)).getOrThrow();
          return [
            for (final c in countries.items)
              if (c.code != null) DropdownItem(label: c.name ?? c.code!, value: c.code!),
          ];
        },
      ),
    );
  }
}

/// Prix de location par zone (ceux réellement facturés aux utilisateurs).
class ContentPricesSection extends ConsumerWidget {
  const ContentPricesSection({super.key, required this.contentId});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prices = ref.watch(contentPricesProvider(contentId));
    return AppCard(
      title: l10n.contentsRentalPrices,
      subtitle: l10n.contentsRentalPricesHint,
      icon: LucideIcons.ticket,
      trailing: prices.hasValue
          ? AppButton.ghost(
              label: l10n.commonEdit,
              icon: LucideIcons.pencil,
              compact: true,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _PricesDialog(contentId: contentId, prices: prices.requireValue),
              ),
            )
          : null,
      child: switch (prices) {
        AsyncValue(:final value?) => Column(
          children: [
            for (final zone in CountryZones.values)
              InfoRow(l10n.countryZone(zone), switch (value.where((p) => p.zone == zone).firstOrNull) {
                final price? => '${AmountUtil.format(price.amount)} ${price.currency}',
                null => l10n.contentsNoRentalPrice,
              }),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentPricesProvider(contentId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _PricesDialog extends HookConsumerWidget {
  const _PricesDialog({required this.contentId, required this.prices});

  final String contentId;
  final List<ContentPriceModel> prices;

  /// Devise imposée par l'API selon la zone.
  static const Map<String, String> _currencies = {CountryZones.africa: 'XOF', CountryZones.international: 'USD'};

  static num? _parse(String? value) => num.tryParse((value ?? '').replaceAll(',', '.').trim());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    String initial(String zone) => prices.where((p) => p.zone == zone).firstOrNull?.amount.toString() ?? '';
    final africa = useTextEditingController(text: initial(CountryZones.africa));
    final international = useTextEditingController(text: initial(CountryZones.international));
    final controllers = {CountryZones.africa: africa, CountryZones.international: international};
    final isSaving = ref.watch(contentsControllerProvider.select((s) => s.isLoading));

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      final ok = await ref
          .read(contentsControllerProvider.notifier)
          .savePrices(
            contentId,
            prices: [
              for (final MapEntry(key: zone, value: controller) in controllers.entries)
                if (_parse(controller.text) case final amount?) ContentPriceModel(zone: zone, amount: amount),
            ],
            // Champ vidé → le prix existant est retiré.
            removedZones: [
              for (final p in prices)
                if (controllers[p.zone]?.text.trim().isEmpty ?? false) p.zone,
            ],
          );
      if (!ok || !context.mounted) return;
      context.showSuccess(l10n.commonSaved);
      Navigator.of(context).pop();
    }

    return FormDialog(
      title: l10n.contentsRentalPrices,
      subtitle: l10n.contentsRentalPricesEmptyHint,
      icon: LucideIcons.ticket,
      maxWidth: 460,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        AppButton(label: l10n.commonSave, isLoading: isSaving, onPressed: submit),
      ],
      child: Form(
        key: formKey,
        child: Column(
          children: [
            for (final zone in CountryZones.values) ...[
              if (zone != CountryZones.values.first) Spacers.md,
              AppTextField(
                controller: controllers[zone],
                label: '${l10n.countryZone(zone)} (${_currencies[zone]})',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v.isNullOrBlank) return null;
                  final amount = _parse(v);
                  return amount == null || amount < 0 ? l10n.commonInvalidNumber : null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
