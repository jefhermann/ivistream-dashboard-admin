import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/revenues_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';

/// Actions sur les reversements : approuver, marquer payé, contester.
class RevenuesController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> approve(String payoutId) =>
      _run(payoutId, () async => (await ref.read(revenuesRepositoryProvider).approve(payoutId)).getOrThrow());

  Future<void> markPaid(String payoutId, {String? paymentRef}) => _run(
    payoutId,
    () async => (await ref.read(revenuesRepositoryProvider).markPaid(payoutId, paymentRef: paymentRef)).getOrThrow(),
  );

  Future<void> dispute(String payoutId) =>
      _run(payoutId, () async => (await ref.read(revenuesRepositoryProvider).dispute(payoutId)).getOrThrow());

  /// Fige les reversements d'un mois terminé, ou les simule. `null` : échec.
  Future<PayoutComputationModel?> computeMonth(String month, {required bool dryRun}) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    PayoutComputationModel? result;
    state = await AsyncValue.guard(
      () async =>
          result = (await ref.read(revenuesRepositoryProvider).computePayouts(month, dryRun: dryRun)).getOrThrow(),
    );
    if (!dryRun) _invalidateRevenues();
    return result;
  }

  Future<bool> setPlatformShare(String producerId, num pct) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () async => (await ref.read(revenuesRepositoryProvider).setPlatformShare(producerId, pct)).getOrThrow(),
    );
    if (state.hasError) return false;
    _invalidateRevenues();
    return true;
  }

  void _invalidateRevenues() => ref
    ..invalidate(payoutsProvider)
    ..invalidate(monthRevenueProvider)
    ..invalidate(producerRevenuesProvider)
    ..invalidate(revenueOverviewProvider);

  Future<void> _run(String payoutId, Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) {
      ref
        ..invalidate(payoutsProvider)
        ..invalidate(payoutDetailsProvider(payoutId))
        ..invalidate(revenueOverviewProvider);
    }
  }
}
