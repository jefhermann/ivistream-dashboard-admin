import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/models/models.dart';

part 'users_api.g.dart';

@RestApi()
abstract class UsersApi {
  factory UsersApi(Dio dio, {String? baseUrl}) = _UsersApi;

  @GET('/admin/users')
  Future<DataResponse<AdminUserModel>> getUsers({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('trial_status') String? trialStatus,
  });

  @GET('/admin/users/{id}')
  Future<DataResponse<AdminUserModel>> getUser(@Path('id') String id);

  @PATCH('/admin/users/{id}/status')
  Future<DataResponse<Object?>> updateStatus(@Path('id') String id, @Body() Map<String, dynamic> body);

  @PATCH('/admin/users/{id}/trial')
  Future<DataResponse<Object?>> extendTrial(@Path('id') String id, @Body() Map<String, dynamic> body);
}
