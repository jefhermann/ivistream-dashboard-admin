import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/content_uploader.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/contents_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/mux_assets_notifier.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final contentApiProvider = Provider<ContentApi>((ref) => ContentApi(ref.watch(dioProvider)));

final contentsRepositoryProvider = Provider<ContentsRepository>(
  (ref) => ContentsRepository(ref.watch(contentApiProvider)),
);

/// Filtres de la liste des contenus.
@immutable
class ContentsFilter {
  const ContentsFilter({this.page = 1, this.search, this.status, this.type});

  final int page;
  final String? search;

  /// draft | processing | scheduled | published | archived
  final String? status;

  /// movie | series | documentary | short
  final String? type;

  bool get hasFilters => search != null || status != null || type != null;

  @override
  bool operator ==(Object other) =>
      other is ContentsFilter &&
      other.page == page &&
      other.search == search &&
      other.status == status &&
      other.type == type;

  @override
  int get hashCode => Object.hash(page, search, status, type);
}

class ContentsFilterNotifier extends Notifier<ContentsFilter> {
  @override
  ContentsFilter build() => const ContentsFilter();

  void search(String? value) => state = ContentsFilter(
    search: (value?.trim().isEmpty ?? true) ? null : value!.trim(),
    status: state.status,
    type: state.type,
  );

  void setStatus(String? status) => state = ContentsFilter(search: state.search, status: status, type: state.type);

  void setType(String? type) => state = ContentsFilter(search: state.search, status: state.status, type: type);

  void goToPage(int page) =>
      state = ContentsFilter(page: page, search: state.search, status: state.status, type: state.type);

  void reset() => state = const ContentsFilter();
}

final contentsFilterProvider = NotifierProvider<ContentsFilterNotifier, ContentsFilter>(ContentsFilterNotifier.new);

final FutureProvider<Paginated<AdminContentModel>> contentsProvider =
    FutureProvider.autoDispose<Paginated<AdminContentModel>>((ref) async {
      final f = ref.watch(contentsFilterProvider);
      final result = await ref
          .watch(contentsRepositoryProvider)
          .getAll(page: f.page, search: f.search, status: f.status, type: f.type);
      return result.getOrThrow();
    });

final FutureProviderFamily<AdminContentModel, String> contentDetailsProvider = FutureProvider.autoDispose
    .family<AdminContentModel, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getById(id)).getOrThrow(),
    );

final FutureProviderFamily<List<ContentVideoModel>, String> contentVideosProvider = FutureProvider.autoDispose
    .family<List<ContentVideoModel>, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getVideos(id)).getOrThrow(),
    );

final FutureProviderFamily<List<SeasonModel>, String> contentSeasonsProvider = FutureProvider.autoDispose
    .family<List<SeasonModel>, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getSeasons(id)).getOrThrow(),
    );

final FutureProviderFamily<StatContentModel, String> contentStatsProvider = FutureProvider.autoDispose
    .family<StatContentModel, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getStats(id)).getOrThrow(),
    );

final FutureProviderFamily<ContentPayoutSummaryModel?, String> contentPayoutsProvider = FutureProvider.autoDispose
    .family<ContentPayoutSummaryModel?, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getPayouts(id)).getOrThrow(),
    );

final FutureProviderFamily<List<ContentPriceModel>, String> contentPricesProvider = FutureProvider.autoDispose
    .family<List<ContentPriceModel>, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getPrices(id)).getOrThrow(),
    );

final FutureProviderFamily<List<ContentAvailabilityModel>, String> contentAvailabilityProvider = FutureProvider
    .autoDispose
    .family<List<ContentAvailabilityModel>, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getAvailability(id)).getOrThrow(),
    );

/// Statut et marqueurs d'une vidéo.
final FutureProviderFamily<VideoStatusModel, String> videoStatusProvider = FutureProvider.autoDispose
    .family<VideoStatusModel, String>(
      (ref, id) async => (await ref.watch(contentsRepositoryProvider).getVideoStatus(id)).getOrThrow(),
    );

/// Vidéos prêtes, réutilisables sur un autre contenu.
final FutureProviderFamily<Paginated<LibraryVideoModel>, PageQuery> videoLibraryProvider = FutureProvider.autoDispose
    .family<Paginated<LibraryVideoModel>, PageQuery>((ref, query) async {
      final result = await ref
          .watch(contentsRepositoryProvider)
          .getVideoLibrary(page: query.page, limit: query.limit, search: query.search);
      return result.getOrThrow();
    });

final AsyncNotifierProvider<MuxAssetsNotifier, MuxAssetsPage> muxAssetsProvider =
    AsyncNotifierProvider.autoDispose<MuxAssetsNotifier, MuxAssetsPage>(MuxAssetsNotifier.new);

/// Contenus publiés ou programmés (les seuls qui peuvent être mis à la une).
final FutureProviderFamily<List<AdminContentModel>, String> releasedContentSearchProvider = FutureProvider.autoDispose
    .family<List<AdminContentModel>, String>((ref, search) async {
      final repository = ref.watch(contentsRepositoryProvider);
      final pages = await Future.wait([
        for (final status in const ['published', 'scheduled'])
          repository.getAll(limit: 30, search: search.trimmedOrNull, status: status),
      ]);
      return [for (final page in pages) ...page.getOrThrow().items];
    });

final AsyncNotifierProvider<ContentsController, void> contentsControllerProvider =
    AsyncNotifierProvider.autoDispose<ContentsController, void>(ContentsController.new);

final contentUploaderProvider = Provider<ContentUploader>(
  (ref) => ContentUploader(ref.watch(contentsRepositoryProvider)),
);
