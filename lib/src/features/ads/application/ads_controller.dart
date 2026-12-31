import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/application/ads_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/data.dart';

/// Actions sur les campagnes publicitaires.
class AdsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  AdsRepository get _repository => ref.read(adsRepositoryProvider);

  Future<bool> create(AdCampaignRequestModel body) => _run(() async => (await _repository.create(body)).getOrThrow());

  Future<bool> updateCampaign(String id, AdCampaignRequestModel body) =>
      _run(() async => (await _repository.update(id, body)).getOrThrow());

  Future<bool> setActive(String id, {required bool isActive}) =>
      _run(() async => (await _repository.setActive(id, isActive: isActive)).getOrThrow());

  /// `true` : supprimée ; `false` : seulement désactivée ; `null` : échec.
  Future<bool?> delete(String id) async {
    bool? deleted;
    await _run(() async => deleted = (await _repository.delete(id)).getOrThrow());
    return deleted;
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(adCampaignsProvider);
    return !state.hasError;
  }
}
