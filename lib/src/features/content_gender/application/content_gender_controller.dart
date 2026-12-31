import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/application/content_gender_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/data.dart';

class ContentGenderController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> create(String name) => _run(() async {
    (await ref.read(contentGenderRepositoryProvider).create(GenreModel(name: name.trim()))).getOrThrow();
  });

  Future<void> updateGenre(String id, {String? name, bool? isActive}) => _run(() async {
    final body = GenreModel(name: name?.trim(), isActive: isActive);
    (await ref.read(contentGenderRepositoryProvider).update(id, body)).getOrThrow();
  });

  /// Réservé au super admin par l'API.
  Future<void> delete(String id) => _run(() async {
    (await ref.read(contentGenderRepositoryProvider).delete(id)).getOrThrow();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(genresProvider);
  }
}
