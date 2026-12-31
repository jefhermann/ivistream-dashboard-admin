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

  /// Corps : `{ publishAt? }` (ISO 8601) — une date future programme la sortie.
  @PATCH('/admin/contents/{id}/publish')
  Future<DataResponse<Object?>> publishContent(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/contents/{id}/schedule')
  Future<DataResponse<Object?>> cancelSchedule(@Path('id') String id);

  @PATCH('/admin/contents/{id}/archive')
  Future<DataResponse<Object?>> archiveContent(@Path('id') String id);

  @GET('/admin/contents/{id}/prices')
  Future<DataResponse<ContentPriceModel>> getPrices(@Path('id') String id);

  @PUT('/admin/contents/{id}/prices')
  Future<DataResponse<Object?>> setPrices(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/contents/{id}/prices')
  Future<DataResponse<Object?>> removePrices(@Path('id') String id, @Body() Map<String, dynamic> body);

  @GET('/admin/contents/{id}/availability')
  Future<DataResponse<ContentAvailabilityModel>> getAvailability(@Path('id') String id);

  @POST('/admin/contents/{id}/availability')
  Future<DataResponse<Object?>> addAvailability(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/contents/{id}/availability')
  Future<DataResponse<Object?>> removeAvailability(@Path('id') String id, @Body() Map<String, dynamic> body);

  @GET('/admin/contents/{id}/videos')
  Future<DataResponse<ContentVideoModel>> getContentVideos(@Path('id') String id);

  @GET('/admin/contents/{id}/seasons')
  Future<DataResponse<SeasonModel>> getContentSeasons(@Path('id') String id);

  @POST('/admin/contents/{id}/seasons')
  Future<DataResponse<Object?>> addSeason(@Path('id') String id, @Body() SeasonModel body);

  @PATCH('/admin/contents/seasons/{seasonId}')
  Future<DataResponse<Object?>> updateSeason(@Path('seasonId') String seasonId, @Body() Map<String, dynamic> body);

  @POST('/admin/contents/seasons/{seasonId}/episodes')
  Future<DataResponse<Object?>> createEpisode(@Path('seasonId') String seasonId, @Body() Map<String, dynamic> body);

  @PATCH('/admin/contents/episodes/{episodeId}')
  Future<DataResponse<Object?>> updateEpisode(@Path('episodeId') String episodeId, @Body() Map<String, dynamic> body);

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

  /// [segment] : main | trailers | previews
  @POST('/admin/contents/{id}/videos/{segment}/attach')
  Future<DataResponse<Object?>> attachVideo(
    @Path('id') String id,
    @Path('segment') String segment,
    @Body() Map<String, dynamic> body,
  );

  @POST('/admin/contents/{id}/episodes/attach')
  Future<DataResponse<Object?>> attachEpisodeVideo(@Path('id') String id, @Body() Map<String, dynamic> body);

  @GET('/admin/contents/videos/library')
  Future<DataResponse<LibraryVideoModel>> getVideoLibrary({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('search') String? search,
  });

  @GET('/admin/contents/mux/assets')
  Future<DataResponse<MuxAssetModel>> getMuxAssets({@Query('cursor') String? cursor, @Query('limit') int limit = 25});

  @POST('/admin/contents/mux/assets/{assetId}/import')
  Future<DataResponse<Object?>> importMuxAsset(@Path('assetId') String assetId);

  @GET('/admin/contents/videos/{videoId}')
  Future<DataResponse<VideoStatusModel>> getVideoStatus(@Path('videoId') String videoId);

  @PATCH('/admin/contents/videos/{videoId}/markers')
  Future<DataResponse<Object?>> updateMarkers(@Path('videoId') String videoId, @Body() VideoMarkersModel body);
}
