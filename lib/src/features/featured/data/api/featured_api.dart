import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/models/models.dart';

part 'featured_api.g.dart';

@RestApi()
abstract class FeaturedApi {
  factory FeaturedApi(Dio dio, {String? baseUrl}) = _FeaturedApi;

  /// [state] : active | upcoming | expired | all (absent = active + upcoming)
  @GET('/admin/featured')
  Future<DataResponse<FeaturedModel>> getFeatured(@Query('state') String? state);

  @POST('/admin/featured')
  Future<DataResponse<FeaturedModel>> createFeatured(@Body() FeaturedRequestModel body);

  @PATCH('/admin/featured/{id}')
  Future<DataResponse<FeaturedModel>> updateFeatured(@Path('id') String id, @Body() FeaturedRequestModel body);

  @DELETE('/admin/featured/{id}')
  Future<DataResponse<Object?>> deleteFeatured(@Path('id') String id);
}
