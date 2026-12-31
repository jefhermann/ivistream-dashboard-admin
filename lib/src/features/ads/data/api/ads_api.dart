import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/models/models.dart';

part 'ads_api.g.dart';

@RestApi()
abstract class AdsApi {
  factory AdsApi(Dio dio, {String? baseUrl}) = _AdsApi;

  @GET('/admin/ad-campaigns')
  Future<DataResponse<AdCampaignModel>> getCampaigns(
    @Query('active') bool? active,
    @Query('page') int page,
    @Query('limit') int limit,
  );

  @POST('/admin/ad-campaigns')
  Future<DataResponse<AdCampaignModel>> createCampaign(@Body() AdCampaignRequestModel body);

  /// Champs partiels.
  @PATCH('/admin/ad-campaigns/{id}')
  Future<DataResponse<AdCampaignModel>> updateCampaign(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/ad-campaigns/{id}')
  Future<DataResponse<Object?>> deleteCampaign(@Path('id') String id);
}
