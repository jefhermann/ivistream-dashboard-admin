import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/application/producers_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final producersApiProvider = Provider<ProducersApi>((ref) => ProducersApi(ref.watch(dioProvider)));

final producersRepositoryProvider = Provider<ProducersRepository>(
  (ref) => ProducersRepository(ref.watch(producersApiProvider)),
);

class ProducersQueryNotifier extends Notifier<PageQuery> {
  @override
  PageQuery build() => const PageQuery();

  void search(String? value) => state = state.withSearch(value);
  void goToPage(int page) => state = state.withPage(page);
}

final producersQueryProvider = NotifierProvider<ProducersQueryNotifier, PageQuery>(ProducersQueryNotifier.new);

final FutureProvider<Paginated<AdminProducerModel>> producersProvider =
    FutureProvider.autoDispose<Paginated<AdminProducerModel>>((ref) async {
      final query = ref.watch(producersQueryProvider);
      final result = await ref
          .watch(producersRepositoryProvider)
          .getAll(page: query.page, limit: query.limit, search: query.search);
      return result.getOrThrow();
    });

final FutureProviderFamily<AdminProducerModel, String> producerDetailsProvider = FutureProvider.autoDispose
    .family<AdminProducerModel, String>(
      (ref, id) async => (await ref.watch(producersRepositoryProvider).getById(id)).getOrThrow(),
    );

/// Recherche pour les listes déroulantes (formulaire de contenu, revenus).
final FutureProviderFamily<List<AdminProducerModel>, String> producerSearchProvider = FutureProvider.autoDispose
    .family<List<AdminProducerModel>, String>((ref, search) async {
      final result = await ref.watch(producersRepositoryProvider).getAll(search: search, limit: 30);
      return result.getOrThrow().items;
    });

final AsyncNotifierProvider<ProducersController, void> producersControllerProvider =
    AsyncNotifierProvider.autoDispose<ProducersController, void>(ProducersController.new);
