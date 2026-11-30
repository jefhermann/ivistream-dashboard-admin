import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/models/models.dart';

class UsersRepository {
  UsersRepository(this._api);

  final UsersApi _api;

  Future<Result<Paginated<AdminUserModel>>> getAll({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
    String? trialStatus,
  }) => safeApiCall(
    () => _api.getUsers(page: page, limit: limit, search: search, status: status, trialStatus: trialStatus),
    (r) => r.paginated,
  );

  Future<Result<AdminUserModel>> getById(String id) => safeApiCall(() => _api.getUser(id), (r) {
    final user = r.item;
    if (user == null) throw const ServerFailure(null, statusCode: 404);
    return user;
  });

  Future<Result<Unit>> setActive(String id, {required bool isActive}) =>
      safeApiCall(() => _api.updateStatus(id, {'isActive': isActive}), (_) => unit);

  Future<Result<Unit>> extendTrial(String id, int days) =>
      safeApiCall(() => _api.extendTrial(id, {'trialDays': days}), (_) => unit);
}
