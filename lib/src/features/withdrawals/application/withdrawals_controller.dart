import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/application/withdrawals_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/data.dart';

/// Actions sur les retraits. Chaque action renvoie le retrait à jour, ou
/// `null` en cas d'échec (erreur dans l'état du controller).
class WithdrawalsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  WithdrawalsRepository get _repository => ref.read(withdrawalsRepositoryProvider);

  Future<WithdrawalModel?> create(String producerId, {required int amount, String? note}) =>
      _run(() => _repository.create(producerId, amount: amount, note: note));

  Future<WithdrawalModel?> approve(String id) => _run(() => _repository.approve(id));

  Future<WithdrawalModel?> reject(String id, String reason) => _run(() => _repository.reject(id, reason));

  Future<WithdrawalModel?> send(String id) => _run(() => _repository.send(id));

  Future<WithdrawalModel?> refresh(String id) => _run(() => _repository.refresh(id));

  Future<WithdrawalModel?> resolve(
    String id, {
    required bool succeeded,
    required String comment,
    String? operatorReference,
  }) =>
      _run(() => _repository.resolve(id, succeeded: succeeded, comment: comment, operatorReference: operatorReference));

  Future<WithdrawalModel?> cancel(String id) => _run(() => _repository.cancel(id));

  Future<bool> updateAccount(String producerId, PayoutAccountModel account) async =>
      await _run(() => _repository.updateAccount(producerId, account)) != null;

  Future<T?> _run<T>(Future<Result<T>> Function() action) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    T? value;
    state = await AsyncValue.guard(() async => value = (await action()).getOrThrow());
    // Même en cas d'échec : sur une coupure réseau, le transfert a pu partir.
    ref
      ..invalidate(withdrawalsProvider)
      ..invalidate(withdrawalProvider)
      ..invalidate(producerBalanceProvider)
      ..invalidate(providerBalanceProvider);
    return value;
  }
}
