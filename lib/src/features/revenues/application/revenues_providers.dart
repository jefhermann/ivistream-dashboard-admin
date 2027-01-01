import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/revenues_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final revenuesApiProvider = Provider<RevenuesApi>((ref) => RevenuesApi(ref.watch(dioProvider)));

final revenuesRepositoryProvider = Provider<RevenuesRepository>(
  (ref) => RevenuesRepository(ref.watch(revenuesApiProvider)),
);

final FutureProvider<RevenueOverviewModel> revenueOverviewProvider = FutureProvider.autoDispose<RevenueOverviewModel>(
  (ref) async => (await ref.watch(revenuesRepositoryProvider).getOverview()).getOrThrow(),
);

final FutureProvider<List<ProducerRevenueModel>> producerRevenuesProvider =
    FutureProvider.autoDispose<List<ProducerRevenueModel>>(
      (ref) async => (await ref.watch(revenuesRepositoryProvider).getProducerRevenues()).getOrThrow(),
    );

final FutureProviderFamily<MonthRevenueModel, String> monthRevenueProvider = FutureProvider.autoDispose
    .family<MonthRevenueModel, String>(
      (ref, month) async => (await ref.watch(revenuesRepositoryProvider).getMonth(month)).getOrThrow(),
    );

/// Producteurs ayant des revenus, filtrés par nom. L'API refuse la liste
/// générale des producteurs (`/admin/producers`) au responsable financier.
final FutureProviderFamily<List<ProducerRevenueModel>, String> revenueProducerSearchProvider = FutureProvider
    .autoDispose
    .family<List<ProducerRevenueModel>, String>((ref, query) async {
      final q = query.trim().toLowerCase();
      final producers = await ref.watch(producerRevenuesProvider.future);
      return [
        for (final p in producers)
          if ((p.producerName ?? '').toLowerCase().contains(q)) p,
      ];
    });

/// Filtres de la liste des reversements.
@immutable
class PayoutsFilter {
  const PayoutsFilter({this.page = 1, this.status, this.producerId});

  final int page;
  final PayoutStatus? status;
  final String? producerId;

  @override
  bool operator ==(Object other) =>
      other is PayoutsFilter && other.page == page && other.status == status && other.producerId == producerId;

  @override
  int get hashCode => Object.hash(page, status, producerId);
}

class PayoutsFilterNotifier extends Notifier<PayoutsFilter> {
  @override
  PayoutsFilter build() => const PayoutsFilter();

  void setStatus(PayoutStatus? status) => state = PayoutsFilter(status: status, producerId: state.producerId);

  void setProducer(String? producerId) => state = PayoutsFilter(status: state.status, producerId: producerId);

  void goToPage(int page) => state = PayoutsFilter(page: page, status: state.status, producerId: state.producerId);

  void reset() => state = const PayoutsFilter();
}

final payoutsFilterProvider = NotifierProvider<PayoutsFilterNotifier, PayoutsFilter>(PayoutsFilterNotifier.new);

final FutureProvider<Paginated<PayoutModel>> payoutsProvider = FutureProvider.autoDispose<Paginated<PayoutModel>>((
  ref,
) async {
  final f = ref.watch(payoutsFilterProvider);
  final result = await ref
      .watch(revenuesRepositoryProvider)
      .getPayouts(page: f.page, status: f.status, producerId: f.producerId);
  return result.getOrThrow();
});

final FutureProviderFamily<PayoutModel, String> payoutDetailsProvider = FutureProvider.autoDispose
    .family<PayoutModel, String>(
      (ref, id) async => (await ref.watch(revenuesRepositoryProvider).getPayout(id)).getOrThrow(),
    );

final AsyncNotifierProvider<RevenuesController, void> revenuesControllerProvider =
    AsyncNotifierProvider.autoDispose<RevenuesController, void>(RevenuesController.new);
