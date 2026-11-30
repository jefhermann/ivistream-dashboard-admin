import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/team/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/team/data/models/models.dart';

class TeamRepository {
  TeamRepository(this._api);

  final TeamApi _api;

  Future<Result<Paginated<AdminMemberModel>>> getMembers({String? search, int page = 1, int limit = 20}) =>
      safeApiCall(() => _api.getMembers(search, page, limit), (r) => r.paginated);

  Future<Result<List<AdminInvitationModel>>> getInvitations() =>
      safeApiCall(_api.getInvitations, (r) => r.items ?? const []);

  Future<Result<Unit>> invite({required String email, required AdminRole role}) =>
      safeApiCall(() => _api.inviteMember({'email': email, 'role': role.apiValue}), (_) => unit);

  Future<Result<Unit>> updateMember(String memberId, {AdminRole? role, bool? isActive}) => safeApiCall(
    () => _api.updateMember(memberId, {if (role != null) 'role': role.apiValue, 'isActive': ?isActive}),
    (_) => unit,
  );

  Future<Result<Unit>> removeMember(String memberId) => safeApiCall(() => _api.removeMember(memberId), (_) => unit);

  Future<Result<Unit>> cancelInvitation(String invitationId) =>
      safeApiCall(() => _api.cancelInvitation(invitationId), (_) => unit);
}
