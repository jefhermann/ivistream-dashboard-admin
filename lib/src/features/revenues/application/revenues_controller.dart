import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/revenues_providers.dart';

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
