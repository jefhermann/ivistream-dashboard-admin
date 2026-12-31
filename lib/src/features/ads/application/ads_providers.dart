import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/application/ads_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

final adsApiProvider = Provider<AdsApi>((ref) => AdsApi(ref.watch(dioProvider)));

final adsRepositoryProvider = Provider<AdsRepository>((ref) => AdsRepository(ref.watch(adsApiProvider)));

/// Rôles autorisés par l'API à modifier les campagnes (l'analyste ne fait que consulter).
final canManageAdsProvider = Provider<bool>(
  (ref) => switch (ref.watch(currentAdminProvider)?.role) {
    AdminRole.superAdmin || AdminRole.contentManager || AdminRole.financeManager => true,
    _ => false,
  },
);

class AdsQueryNotifier extends Notifier<PageQuery> {
  @override
  PageQuery build() => const PageQuery();

  void goToPage(int page) => state = state.withPage(page);
}

final adsQueryProvider = NotifierProvider<AdsQueryNotifier, PageQuery>(AdsQueryNotifier.new);

/// Filtre actives / inactives (`null` = toutes).
class AdsActiveNotifier extends Notifier<bool?> {
  @override
  bool? build() => null;

  void select({required bool? active}) {
    state = active;
    ref.read(adsQueryProvider.notifier).goToPage(1);
  }
}

final adsActiveProvider = NotifierProvider<AdsActiveNotifier, bool?>(AdsActiveNotifier.new);

final FutureProvider<Paginated<AdCampaignModel>> adCampaignsProvider =
    FutureProvider.autoDispose<Paginated<AdCampaignModel>>((ref) async {
      final query = ref.watch(adsQueryProvider);
      final active = ref.watch(adsActiveProvider);
      final result = await ref
          .watch(adsRepositoryProvider)
          .getAll(active: active, page: query.page, limit: query.limit);
      return result.getOrThrow();
    });

final AsyncNotifierProvider<AdsController, void> adsControllerProvider =
    AsyncNotifierProvider.autoDispose<AdsController, void>(AdsController.new);
