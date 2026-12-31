import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/models/models.dart';

part 'plans_api.g.dart';

@RestApi()
abstract class PlansApi {
  factory PlansApi(Dio dio, {String? baseUrl}) = _PlansApi;

  @GET('/admin/plans')
  Future<DataResponse<PlanModel>> getPlans(@Query('zone') String? zone, @Query('active') bool? active);

  @POST('/admin/plans')
  Future<DataResponse<PlanModel>> createPlan(@Body() PlanRequestModel body);

  /// Champs partiels.
  @PATCH('/admin/plans/{id}')
  Future<DataResponse<PlanModel>> updatePlan(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/plans/{id}')
  Future<DataResponse<Object?>> deletePlan(@Path('id') String id);
}
