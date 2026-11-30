import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/models/models.dart';

part 'dashboard_api.g.dart';

@RestApi()
abstract class DashboardApi {
  factory DashboardApi(Dio dio, {String? baseUrl}) = _DashboardApi;

  @GET('/admin/stats')
  Future<DataResponse<AdminStatsModel>> getStats();

  @GET('/admin/users')
  Future<DataResponse<RecentUserModel>> getRecentUsers(@Query('page') int page, @Query('limit') int limit);

  @GET('/admin/contents')
  Future<DataResponse<RecentContentModel>> getRecentContents(@Query('page') int page, @Query('limit') int limit);
}
