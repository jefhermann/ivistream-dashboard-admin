import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/application/person_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final personApiProvider = Provider<PersonApi>((ref) => PersonApi(ref.watch(dioProvider)));

final personRepositoryProvider = Provider<PersonRepository>((ref) => PersonRepository(ref.watch(personApiProvider)));

class PersonQueryNotifier extends Notifier<PageQuery> {
  @override
  PageQuery build() => const PageQuery();

  void search(String? value) => state = state.withSearch(value);
  void goToPage(int page) => state = state.withPage(page);
}

final personQueryProvider = NotifierProvider<PersonQueryNotifier, PageQuery>(PersonQueryNotifier.new);

final FutureProvider<Paginated<PersonModel>> personsProvider = FutureProvider.autoDispose<Paginated<PersonModel>>((
  ref,
) async {
  final query = ref.watch(personQueryProvider);
  final result = await ref
      .watch(personRepositoryProvider)
      .getAll(search: query.search, page: query.page, limit: query.limit);
  return result.getOrThrow();
});

/// Recherche pour les listes déroulantes (casting d'un contenu).
final FutureProviderFamily<List<PersonModel>, String> personSearchProvider = FutureProvider.autoDispose
    .family<List<PersonModel>, String>((ref, search) async {
      final result = await ref.watch(personRepositoryProvider).getAll(search: search, limit: 30);
      return result.getOrThrow().items;
    });

final AsyncNotifierProvider<PersonController, void> personControllerProvider =
    AsyncNotifierProvider.autoDispose<PersonController, void>(PersonController.new);
