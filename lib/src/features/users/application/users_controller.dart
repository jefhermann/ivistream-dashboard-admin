import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/users/application/users_providers.dart';

/// Actions sur les abonnés : activation, prolongation d'essai.
class UsersController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> setActive(String userId, {required bool isActive}) => _run(userId, () async {
    (await ref.read(usersRepositoryProvider).setActive(userId, isActive: isActive)).getOrThrow();
  });

  Future<void> extendTrial(String userId, int days) => _run(userId, () async {
    (await ref.read(usersRepositoryProvider).extendTrial(userId, days)).getOrThrow();
  });

  Future<void> _run(String userId, Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) {
      ref
        ..invalidate(usersProvider)
        ..invalidate(userDetailsProvider(userId));
    }
  }
}
