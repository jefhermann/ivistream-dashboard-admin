import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/models/models.dart';

class WithdrawalsRepository {
  WithdrawalsRepository(this._api);

  final WithdrawalsApi _api;

  Future<Result<Paginated<WithdrawalModel>>> getAll({
    int page = 1,
    int limit = 20,
    WithdrawalStatus? status,
    String? producerId,
  }) => safeApiCall(
    () => _api.getAll(page: page, limit: limit, status: status?.name, producerId: producerId),
    (r) => r.paginated,
  );

  Future<Result<WithdrawalModel>> getById(String id) => safeApiCall(() => _api.getById(id), _item);

  Future<Result<ProviderBalanceModel>> getProviderBalance() => safeApiCall(_api.getProviderBalance, _item);

  Future<Result<ProducerBalanceModel>> getProducerBalance(String producerId) =>
      safeApiCall(() => _api.getProducerBalance(producerId), _item);

  Future<Result<Unit>> updateAccount(String producerId, PayoutAccountModel account) =>
      safeApiCall(() => _api.updateAccount(producerId, account.toJson()), (_) => unit);

  Future<Result<WithdrawalModel>> create(String producerId, {required int amount, String? note}) => safeApiCall(
    () => _api.create(producerId, {'amount': amount, if (note != null && note.trim().isNotEmpty) 'note': note.trim()}),
    _item,
  );

  Future<Result<WithdrawalModel>> approve(String id) => safeApiCall(() => _api.approve(id), _item);

  Future<Result<WithdrawalModel>> reject(String id, String reason) =>
      safeApiCall(() => _api.reject(id, {'reason': reason.trim()}), _item);

  Future<Result<WithdrawalModel>> send(String id) => safeApiCall(() => _api.send(id), _item);

  Future<Result<WithdrawalModel>> refresh(String id) => safeApiCall(() => _api.refresh(id), _item);

  Future<Result<WithdrawalModel>> resolve(
    String id, {
    required bool succeeded,
    required String comment,
    String? operatorReference,
  }) => safeApiCall(
    () => _api.resolve(id, {
      'outcome': succeeded ? 'succeeded' : 'failed',
      'comment': comment.trim(),
      if (operatorReference != null && operatorReference.trim().isNotEmpty)
        'operatorReference': operatorReference.trim(),
    }),
    _item,
  );

  Future<Result<WithdrawalModel>> cancel(String id) => safeApiCall(() => _api.cancel(id), _item);

  static T _item<T>(DataResponse<T> response) =>
      response.item ?? (throw ServerFailure(response.message, statusCode: response.statusCode));
}
