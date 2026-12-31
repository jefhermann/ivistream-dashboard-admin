import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/application/featured_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/data.dart';

/// Actions sur les mises en avant. Chaque méthode renvoie `true` si elle a réussi.
class FeaturedController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  FeaturedRepository get _repository => ref.read(featuredRepositoryProvider);

  Future<bool> create(FeaturedRequestModel body) => _run(() async => (await _repository.create(body)).getOrThrow());

  Future<bool> updateFeatured(String id, FeaturedRequestModel body) =>
      _run(() async => (await _repository.update(id, body)).getOrThrow());

  Future<bool> delete(String id) => _run(() async => (await _repository.delete(id)).getOrThrow());

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(featuredProvider);
    return !state.hasError;
  }
}
