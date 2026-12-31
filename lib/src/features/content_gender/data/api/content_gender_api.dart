import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/models/models.dart';

part 'content_gender_api.g.dart';

@RestApi()
abstract class ContentGenderApi {
  factory ContentGenderApi(Dio dio, {String? baseUrl}) = _ContentGenderApi;

  @GET('/admin/genres')
  Future<DataResponse<GenreModel>> getGenres(
    @Query('q') String? query,
    @Query('page') int page,
    @Query('limit') int limit,
  );

  @POST('/admin/genres')
  Future<DataResponse<GenreModel>> createGenre(@Body() GenreModel body);

  @PUT('/admin/genres/{id}')
  Future<DataResponse<GenreModel>> updateGenre(@Path('id') String id, @Body() GenreModel body);

  @DELETE('/admin/genres/{id}')
  Future<DataResponse<Object?>> deleteGenre(@Path('id') String id);
}
