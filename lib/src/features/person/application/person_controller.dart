import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/application/person_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/data.dart';

class PersonController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> create(PersonModel person) => _run(() async {
    (await ref.read(personRepositoryProvider).create(person)).getOrThrow();
  });

  Future<void> updatePerson(String id, PersonModel person) => _run(() async {
    (await ref.read(personRepositoryProvider).update(id, person)).getOrThrow();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(personsProvider);
  }
}
