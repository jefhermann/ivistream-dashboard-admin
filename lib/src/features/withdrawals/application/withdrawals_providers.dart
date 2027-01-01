import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/application/withdrawals_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';

final withdrawalsApiProvider = Provider<WithdrawalsApi>((ref) => WithdrawalsApi(ref.watch(dioProvider)));

final withdrawalsRepositoryProvider = Provider<WithdrawalsRepository>(
  (ref) => WithdrawalsRepository(ref.watch(withdrawalsApiProvider)),
);

/// Filtres de la liste ; `null` = tous.
typedef WithdrawalsFilter = ({int page, WithdrawalStatus? status, String? producerId});

class WithdrawalsFilterNotifier extends Notifier<WithdrawalsFilter> {
  @override
  WithdrawalsFilter build() => (page: 1, status: null, producerId: null);

  void setStatus(WithdrawalStatus? status) => state = (page: 1, status: status, producerId: state.producerId);
  void setProducer(String? producerId) => state = (page: 1, status: state.status, producerId: producerId);
  void goToPage(int page) => state = (page: page, status: state.status, producerId: state.producerId);
  void reset() => state = (page: 1, status: null, producerId: null);
}

final withdrawalsFilterProvider = NotifierProvider<WithdrawalsFilterNotifier, WithdrawalsFilter>(
  WithdrawalsFilterNotifier.new,
);

final FutureProvider<Paginated<WithdrawalModel>> withdrawalsProvider =
    FutureProvider.autoDispose<Paginated<WithdrawalModel>>((ref) async {
      final f = ref.watch(withdrawalsFilterProvider);
      final result = await ref
          .watch(withdrawalsRepositoryProvider)
          .getAll(page: f.page, status: f.status, producerId: f.producerId);
      return result.getOrThrow();
    });

final FutureProviderFamily<WithdrawalModel, String> withdrawalProvider = FutureProvider.autoDispose
    .family<WithdrawalModel, String>(
      (ref, id) async => (await ref.watch(withdrawalsRepositoryProvider).getById(id)).getOrThrow(),
    );

final FutureProvider<ProviderBalanceModel> providerBalanceProvider = FutureProvider.autoDispose<ProviderBalanceModel>(
  (ref) async => (await ref.watch(withdrawalsRepositoryProvider).getProviderBalance()).getOrThrow(),
  // Pas de relance automatique : chaque essai interroge le fournisseur de paiement.
  retry: (_, _) => null,
);

final FutureProviderFamily<ProducerBalanceModel, String> producerBalanceProvider = FutureProvider.autoDispose
    .family<ProducerBalanceModel, String>(
      (ref, id) async => (await ref.watch(withdrawalsRepositoryProvider).getProducerBalance(id)).getOrThrow(),
    );

final AsyncNotifierProvider<WithdrawalsController, void> withdrawalsControllerProvider =
    AsyncNotifierProvider.autoDispose<WithdrawalsController, void>(WithdrawalsController.new);
