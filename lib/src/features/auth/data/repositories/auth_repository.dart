import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/data/models/models.dart';

class AuthRepository {
  AuthRepository(this._api);

  final AuthApi _api;

  Future<Result<Unit>> login({required String email, required String password}) =>
      safeApiCall(() => _api.login(LoginRequestModel(email: email, password: password)), (_) => unit);

  Future<Result<Unit>> logout() => safeApiCall(_api.logout, (_) => unit);

  Future<Result<AdminModel>> me() => safeApiCall(_api.me, (r) {
    final admin = r.item;
    if (admin == null) throw const UnauthorizedFailure();
    return admin;
  });
}
