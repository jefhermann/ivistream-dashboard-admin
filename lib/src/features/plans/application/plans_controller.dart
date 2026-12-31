import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/application/plans_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/data.dart';

/// Actions sur les plans d'abonnement.
class PlansController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  PlansRepository get _repository => ref.read(plansRepositoryProvider);

  Future<bool> create(PlanRequestModel body) => _run(() async => (await _repository.create(body)).getOrThrow());

  Future<bool> updatePlan(String id, PlanRequestModel body) =>
      _run(() async => (await _repository.update(id, body)).getOrThrow());

  Future<bool> setActive(String id, {required bool isActive}) =>
      _run(() async => (await _repository.setActive(id, isActive: isActive)).getOrThrow());

  /// `true` : supprimé ; `false` : seulement retiré de la vente ; `null` : échec.
  Future<bool?> delete(String id) async {
    bool? deleted;
    await _run(() async => deleted = (await _repository.delete(id)).getOrThrow());
    return deleted;
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(plansProvider);
    return !state.hasError;
  }
}
