import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/team/data/models/models.dart';

part 'team_api.g.dart';

@RestApi()
abstract class TeamApi {
  factory TeamApi(Dio dio, {String? baseUrl}) = _TeamApi;

  @GET('/admin/team')
  Future<DataResponse<AdminMemberModel>> getMembers(
    @Query('q') String? query,
    @Query('page') int page,
    @Query('limit') int limit,
  );

  @GET('/admin/team/invitations')
  Future<DataResponse<AdminInvitationModel>> getInvitations();

  @POST('/admin/team')
  Future<DataResponse<Object?>> inviteMember(@Body() Map<String, dynamic> body);

  @PATCH('/admin/team/{id}')
  Future<DataResponse<Object?>> updateMember(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/team/{id}')
  Future<DataResponse<Object?>> removeMember(@Path('id') String id);

  @DELETE('/admin/team/invitations/{id}')
  Future<DataResponse<Object?>> cancelInvitation(@Path('id') String id);
}
