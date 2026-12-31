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
/// Série : prix par défaut, puis prix propres à chaque saison.
class ContentPricesSection extends ConsumerWidget {
  const ContentPricesSection({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = content.id ?? '';
    final prices = ref.watch(contentPricesProvider(id));
    final defaults = [...?prices.value?.where((p) => p.seasonId == null)];
    return AppCard(
      title: l10n.contentsRentalPrices,
      subtitle: content.isSeries ? l10n.contentsRentalPricesSeriesHint : l10n.contentsRentalPricesHint,
      icon: LucideIcons.ticket,
      trailing: prices.hasValue
          ? AppButton.ghost(
              label: l10n.commonEdit,
              icon: LucideIcons.pencil,
              compact: true,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _PricesDialog(contentId: id, prices: defaults),
              ),
            )
          : null,
      child: switch (prices) {
        AsyncValue(:final value?) => Column(
          children: [
            for (final zone in CountryZones.values)
              InfoRow(l10n.countryZone(zone), defaults.ofZone(zone)?.label ?? l10n.contentsNoRentalPrice),
            if (content.isSeries) _SeasonPrices(contentId: id, prices: value, defaults: defaults),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentPricesProvider(id)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

extension on List<ContentPriceModel> {
  ContentPriceModel? ofZone(String zone) => where((p) => p.zone == zone).firstOrNull;
}

extension on ContentPriceModel {
  String get label => '${AmountUtil.format(amount)} $currency';
}

class _SeasonPrices extends ConsumerWidget {
  const _SeasonPrices({required this.contentId, required this.prices, required this.defaults});

  final String contentId;
  final List<ContentPriceModel> prices;
  final List<ContentPriceModel> defaults;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final seasons = ref.watch(contentSeasonsProvider(contentId));
    if (seasons.value == null && seasons.hasError) {
      return ErrorView(
        error: seasons.error!,
        compact: true,
        onRetry: () => ref.invalidate(contentSeasonsProvider(contentId)),
      );
    }
    final list = [...?seasons.value]..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));

    /// Prix facturé dans chaque zone : celui de la saison, sinon celui par défaut.
    String summary(List<ContentPriceModel> own) => [
      for (final zone in CountryZones.values)
        if (own.ofZone(zone) case final price?)
          price.label
        else if (defaults.ofZone(zone) case final price?)
          l10n.contentsPriceByDefault(price.label),
    ].join(' · ');

    return Column(
      children: [
        if (list.isNotEmpty) const Divider(),
        for (final season in list)
          Builder(
            builder: (context) {
              final own = [...prices.where((p) => p.seasonId == season.id)];
              final text = summary(own);
              final title = l10n.contentsSeasonPrices(season.number ?? 0);
              return InfoRow(
                l10n.contentsSeasonLabel(season.number ?? 0),
                text.isEmpty ? l10n.contentsNoRentalPrice : text,
                trailing: IconButton(
                  tooltip: title,
                  icon: const Icon(LucideIcons.pencil, size: 16),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _PricesDialog(contentId: contentId, prices: own, seasonId: season.id, title: title),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _PricesDialog extends HookConsumerWidget {
  const _PricesDialog({required this.contentId, required this.prices, this.seasonId, this.title});

  final String contentId;

  /// Prix actuels de la saison [seasonId], sinon du contenu.
  final List<ContentPriceModel> prices;
  final String? seasonId;
  final String? title;

  /// Devise de toutes les zones, imposée par l'API (pas de centimes).
  static const _currency = 'XOF';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    // Un ancien prix dans une autre devise n'est pas repris : 4 USD ne vaut pas 4 XOF.
    String initial(String zone) {
      final price = prices.ofZone(zone);
      return price != null && price.currency == _currency ? '${price.amount.round()}' : '';
    }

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
            seasonId: seasonId,
            prices: [
              for (final MapEntry(key: zone, value: controller) in controllers.entries)
                if (int.tryParse(controller.text.trim()) case final amount?)
                  ContentPriceModel(zone: zone, amount: amount, seasonId: seasonId),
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
      title: title ?? l10n.contentsRentalPrices,
      subtitle: seasonId == null ? l10n.contentsRentalPricesEmptyHint : l10n.contentsSeasonPricesEmptyHint,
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
                label: '${l10n.countryZone(zone)} ($_currency)',
                hint: prices.ofZone(zone)?.label,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v.isNullOrBlank) return null;
                  final amount = int.tryParse(v!.trim());
                  // Un prix à 0 lancerait un paiement de 0 : pas de prix = pas de location.
                  return amount == null || amount <= 0 ? l10n.commonInvalidNumber : null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
