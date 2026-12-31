import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/country/application/country_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final countryApiProvider = Provider<CountryApi>((ref) => CountryApi(ref.watch(dioProvider)));

final countryRepositoryProvider = Provider<CountryRepository>(
  (ref) => CountryRepository(ref.watch(countryApiProvider)),
);

/// Page + recherche de la liste des pays.
class CountryQueryNotifier extends Notifier<PageQuery> {
  @override
  PageQuery build() => const PageQuery();

  void search(String? value) => state = state.withSearch(value);
  void goToPage(int page) => state = state.withPage(page);
}

final countryQueryProvider = NotifierProvider<CountryQueryNotifier, PageQuery>(CountryQueryNotifier.new);

/// Filtre par zone (`null` = toutes).
class CountryZoneNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? zone) {
    state = zone;
    ref.read(countryQueryProvider.notifier).goToPage(1);
  }
}

final countryZoneProvider = NotifierProvider<CountryZoneNotifier, String?>(CountryZoneNotifier.new);

final FutureProvider<Paginated<CountryModel>> countriesProvider = FutureProvider.autoDispose<Paginated<CountryModel>>((
  ref,
) async {
  final query = ref.watch(countryQueryProvider);
  final zone = ref.watch(countryZoneProvider);
  final result = await ref
      .watch(countryRepositoryProvider)
      .getAll(search: query.search, zone: zone, page: query.page, limit: query.limit);
  return result.getOrThrow();
});

/// Recherche pour les listes déroulantes (autres features).
final FutureProviderFamily<List<CountryModel>, String> countrySearchProvider = FutureProvider.autoDispose
    .family<List<CountryModel>, String>((ref, search) async {
      final result = await ref.watch(countryRepositoryProvider).getAll(search: search, limit: 30);
      return result.getOrThrow().items;
    });

final AsyncNotifierProvider<CountryController, void> countryControllerProvider =
    AsyncNotifierProvider.autoDispose<CountryController, void>(CountryController.new);
