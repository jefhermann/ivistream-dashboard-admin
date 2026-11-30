import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/models/models.dart';

part 'content_api.g.dart';

@RestApi()
abstract class ContentApi {
  factory ContentApi(Dio dio, {String? baseUrl}) = _ContentApi;

  @GET('/admin/contents')
  Future<DataResponse<AdminContentModel>> getContents({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('type') String? type,
  });

  @GET('/admin/contents/{id}')
  Future<DataResponse<AdminContentModel>> getContent(@Path('id') String id);

  @POST('/admin/contents')
  @MultiPart()
  Future<DataResponse<AdminContentModel>> createContent(@Body() FormData body);

  @PUT('/admin/contents/{id}')
  @MultiPart()
  Future<DataResponse<AdminContentModel>> updateContent(@Path('id') String id, @Body() FormData body);

  @PATCH('/admin/contents/{id}/publish')
  Future<DataResponse<Object?>> publishContent(@Path('id') String id);

  @PATCH('/admin/contents/{id}/archive')
  Future<DataResponse<Object?>> archiveContent(@Path('id') String id);

  @PATCH('/admin/contents/{id}/rental-price')
  Future<DataResponse<Object?>> updateRentalPrice(@Path('id') String id, @Body() Map<String, dynamic> body);

  @GET('/admin/contents/{id}/videos')
  Future<DataResponse<ContentVideoModel>> getContentVideos(@Path('id') String id);

  @GET('/admin/contents/{id}/seasons')
  Future<DataResponse<SeasonModel>> getContentSeasons(@Path('id') String id);

  @POST('/admin/contents/{id}/seasons')
  Future<DataResponse<Object?>> addSeason(@Path('id') String id, @Body() SeasonModel body);

  @GET('/admin/stats/contents/{id}')
  Future<DataResponse<StatContentModel>> getContentStats(@Path('id') String id);

  @GET('/admin/contents/{id}/payouts')
  Future<DataResponse<ContentPayoutSummaryModel>> getContentPayouts(@Path('id') String id);

  /// [segment] : main | trailers | previews (valeurs attendues par le backend)
  @POST('/admin/contents/{id}/videos/{segment}/upload')
  Future<DataResponse<UploadTicketModel>> initiateVideoUpload(
    @Path('id') String id,
    @Path('segment') String segment,
    @Body() Map<String, dynamic> body,
  );

  @POST('/admin/contents/{id}/episodes/upload')
  Future<DataResponse<UploadTicketModel>> initiateEpisodeUpload(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/admin/contents/videos/{videoId}')
  Future<DataResponse<VideoStatusModel>> getVideoStatus(@Path('videoId') String videoId);
}
