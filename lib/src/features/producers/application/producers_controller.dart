import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/application/producers_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';

/// Actions sur les producteurs et leurs membres.
class ProducersController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> create(ProducerRequestModel body) => _run(() async {
    (await ref.read(producersRepositoryProvider).create(body)).getOrThrow();
    ref.invalidate(producersProvider);
  });

  Future<void> updateProducer(String id, ProducerRequestModel body) => _run(() async {
    (await ref.read(producersRepositoryProvider).update(id, body)).getOrThrow();
    ref
      ..invalidate(producersProvider)
      ..invalidate(producerDetailsProvider(id));
  });

  /// Renvoie le lien à transmettre si l'email d'invitation n'est pas parti.
  Future<String?> addMember({
    required String producerId,
    required String email,
    required ProducerMemberRole role,
    String? firstName,
    String? lastName,
  }) async {
    String? inviteUrl;
    await _run(() async {
      final result = await ref
          .read(producersRepositoryProvider)
          .addMember(producerId: producerId, email: email, role: role, firstName: firstName, lastName: lastName);
      inviteUrl = result.getOrThrow();
      ref.invalidate(producerDetailsProvider(producerId));
    });
    return inviteUrl;
  }

  Future<void> removeMember(String producerId, String memberId) => _run(() async {
    (await ref.read(producersRepositoryProvider).removeMember(producerId, memberId)).getOrThrow();
    ref.invalidate(producerDetailsProvider(producerId));
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}
