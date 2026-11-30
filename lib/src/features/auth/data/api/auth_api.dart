import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/data/models/models.dart';

part 'auth_api.g.dart';

@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  /// La session est posée par cookies httpOnly : le corps n'est pas utilisé.
  @POST('/admin/login')
  @Extra({ApiFlags.skipAuth: true})
  Future<DataResponse<Object?>> login(@Body() LoginRequestModel body);

  @POST('/admin/logout')
  @Extra({ApiFlags.skipAuth: true})
  Future<DataResponse<Object?>> logout();

  @GET('/admin/me')
  Future<DataResponse<AdminModel>> me();
}
