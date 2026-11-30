import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/country/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/country/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class CountryScreen extends ConsumerWidget {
  const CountryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(countryQueryProvider);
    final countries = ref.watch(countriesProvider);

    ref.listen(countryControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> openForm([CountryModel? country]) async {
      final saved = await CountryFormDialog.show(context, country: country);
      if (saved && context.mounted) {
        context.showSuccess(country == null ? l10n.countriesCreated : l10n.countriesUpdated);
      }
    }

    Future<void> toggleActive(CountryModel country, bool value) async {
      final code = country.code ?? '';
      await ref.read(countryControllerProvider.notifier).updateCountry(code, country.copyWith(isActive: value));
      if (context.mounted && !ref.read(countryControllerProvider).hasError) context.showSuccess(l10n.countriesUpdated);
    }

    return PageBody(
      onRefresh: () async {
        ref.invalidate(countriesProvider);
        await ref.read(countriesProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.countriesTitle,
          subtitle: countries.hasValue
              ? l10n.countriesSubtitle(countries.requireValue.pagination.total)
              : l10n.commonLoading,
          actions: [AppButton(label: l10n.countriesNew, icon: LucideIcons.plus, onPressed: openForm)],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SearchField(
            width: 380,
            initialValue: query.search,
            hint: l10n.countriesSearch,
            onChanged: ref.read(countryQueryProvider.notifier).search,
          ),
        ),
        switch (countries) {
          AsyncValue(:final value?) => AppTable<CountryModel>(
            items: value.items,
            pagination: value.pagination,
            onPageChanged: ref.read(countryQueryProvider.notifier).goToPage,
            isRefreshing: countries.isLoading,
            emptyMessage: query.search == null ? l10n.countriesEmpty : l10n.commonNoResults,
            minWidth: 640,
            onRowTap: openForm,
            columns: [
              TableColumnDef(
                label: l10n.commonName,
                flex: 2,
                cell: (c) => Row(
                  children: [
                    Container(
                      width: 40,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        c.code ?? '—',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        c.name ?? '—',
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              TableColumnDef(
                label: l10n.countriesZone,
                cell: (c) => StatusBadge(
                  l10n.countryZone(c.zone),
                  tone: c.zone == CountryZones.africa ? StatusTone.warning : StatusTone.info,
                  dot: false,
                  icon: LucideIcons.mapPin,
                ),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                cell: (c) => StatusBadge(
                  c.isActive ?? false ? l10n.commonActive : l10n.commonInactive,
                  tone: c.isActive ?? false ? StatusTone.success : StatusTone.neutral,
                ),
              ),
            ],
            actionBuilder: (c) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(value: c.isActive ?? false, onChanged: (v) => toggleActive(c, v)),
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  onPressed: () => openForm(c),
                ),
              ],
            ),
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(countriesProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
