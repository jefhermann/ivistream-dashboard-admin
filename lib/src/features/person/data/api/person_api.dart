import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/models/models.dart';

part 'person_api.g.dart';

@RestApi()
abstract class PersonApi {
  factory PersonApi(Dio dio, {String? baseUrl}) = _PersonApi;

  @GET('/admin/persons')
  Future<DataResponse<PersonModel>> getPersons(
    @Query('q') String? query,
    @Query('page') int page,
    @Query('limit') int limit,
  );

  /// Multipart : `name`, `bio`, `photo` (fichier).
  @POST('/admin/persons')
  @MultiPart()
  Future<DataResponse<PersonModel>> createPerson(@Body() FormData body);

  @PUT('/admin/persons/{id}')
  @MultiPart()
  Future<DataResponse<PersonModel>> updatePerson(@Path('id') String id, @Body() FormData body);

  @DELETE('/admin/persons/{id}')
  Future<DataResponse<Object?>> deletePerson(@Path('id') String id);
}
