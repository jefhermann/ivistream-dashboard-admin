import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/application/content_gender_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final contentGenderApiProvider = Provider<ContentGenderApi>((ref) => ContentGenderApi(ref.watch(dioProvider)));

final contentGenderRepositoryProvider = Provider<ContentGenderRepository>(
  (ref) => ContentGenderRepository(ref.watch(contentGenderApiProvider)),
);

class GenreQueryNotifier extends Notifier<PageQuery> {
  @override
  PageQuery build() => const PageQuery();

  void search(String? value) => state = state.withSearch(value);
  void goToPage(int page) => state = state.withPage(page);
}

final genreQueryProvider = NotifierProvider<GenreQueryNotifier, PageQuery>(GenreQueryNotifier.new);

final FutureProvider<Paginated<GenreModel>> genresProvider = FutureProvider.autoDispose<Paginated<GenreModel>>((
  ref,
) async {
  final query = ref.watch(genreQueryProvider);
  final result = await ref
      .watch(contentGenderRepositoryProvider)
      .getAll(search: query.search, page: query.page, limit: query.limit);
  return result.getOrThrow();
});

/// Recherche pour les listes déroulantes (formulaire de contenu).
final FutureProviderFamily<List<GenreModel>, String> genreSearchProvider = FutureProvider.autoDispose
    .family<List<GenreModel>, String>((ref, search) async {
      final result = await ref.watch(contentGenderRepositoryProvider).getAll(search: search, limit: 30);
      return result.getOrThrow().items;
    });

final AsyncNotifierProvider<ContentGenderController, void> contentGenderControllerProvider =
    AsyncNotifierProvider.autoDispose<ContentGenderController, void>(ContentGenderController.new);
