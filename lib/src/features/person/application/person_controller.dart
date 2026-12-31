import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/application/person_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/models/models.dart';

class PersonController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> create(PersonModel person, {ImageUpload? photo}) => _run(() async {
    (await ref.read(personRepositoryProvider).create(person, photo: photo)).getOrThrow();
  });

  Future<void> updatePerson(String id, PersonModel person, {ImageUpload? photo}) => _run(() async {
    (await ref.read(personRepositoryProvider).update(id, person, photo: photo)).getOrThrow();
  });

  /// Réservé au super admin par l'API.
  Future<void> delete(String id) => _run(() async {
    (await ref.read(personRepositoryProvider).delete(id)).getOrThrow();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(personsProvider);
  }
}
