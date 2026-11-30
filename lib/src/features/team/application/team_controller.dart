import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/team/application/team_providers.dart';

/// Actions sur l'équipe admin (invitations, rôles, activation).
class TeamController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> invite({required String email, required AdminRole role}) => _run(() async {
    (await ref.read(teamRepositoryProvider).invite(email: email.trim(), role: role)).getOrThrow();
    ref.invalidate(teamInvitationsProvider);
  });

  Future<void> changeRole(String memberId, AdminRole role) => _run(() async {
    (await ref.read(teamRepositoryProvider).updateMember(memberId, role: role)).getOrThrow();
    ref.invalidate(teamMembersProvider);
  });

  Future<void> setActive(String memberId, {required bool isActive}) => _run(() async {
    (await ref.read(teamRepositoryProvider).updateMember(memberId, isActive: isActive)).getOrThrow();
    ref.invalidate(teamMembersProvider);
  });

  Future<void> remove(String memberId) => _run(() async {
    (await ref.read(teamRepositoryProvider).removeMember(memberId)).getOrThrow();
    ref.invalidate(teamMembersProvider);
  });

  Future<void> cancelInvitation(String invitationId) => _run(() async {
    (await ref.read(teamRepositoryProvider).cancelInvitation(invitationId)).getOrThrow();
    ref.invalidate(teamInvitationsProvider);
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}
