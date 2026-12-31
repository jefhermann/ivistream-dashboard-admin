import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/contents_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';

/// Assets Mux déjà chargés + curseur de la page suivante.
class MuxAssetsPage {
  const MuxAssetsPage({this.items = const [], this.nextCursor, this.isLoadingMore = false});

  final List<MuxAssetModel> items;
  final String? nextCursor;
  final bool isLoadingMore;

  bool get hasMore => nextCursor != null;
}

/// Liste des assets Mux, paginée par curseur (« Charger plus »).
class MuxAssetsNotifier extends AsyncNotifier<MuxAssetsPage> {
  @override
  Future<MuxAssetsPage> build() async {
    final page = (await ref.watch(contentsRepositoryProvider).getMuxAssets()).getOrThrow();
    return MuxAssetsPage(items: page.items, nextCursor: page.pagination.nextCursor);
  }

  /// Ajoute la page suivante. Renvoie l'erreur éventuelle : la liste déjà
  /// chargée reste affichée.
  Future<Failure?> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore || state.isLoading) return null;
    state = AsyncData(MuxAssetsPage(items: current.items, nextCursor: current.nextCursor, isLoadingMore: true));
    final result = await ref.read(contentsRepositoryProvider).getMuxAssets(cursor: current.nextCursor);
    if (!ref.mounted) return null;
    return result.fold<Failure?>(
      (failure) {
        state = AsyncData(current);
        return failure;
      },
      (page) {
        state = AsyncData(
          MuxAssetsPage(items: [...current.items, ...page.items], nextCursor: page.pagination.nextCursor),
        );
        return null;
      },
    );
  }
}
