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

  @POST('/admin/persons')
  Future<DataResponse<PersonModel>> createPerson(@Body() PersonModel body);

  @PUT('/admin/persons/{id}')
  Future<DataResponse<PersonModel>> updatePerson(@Path('id') String id, @Body() PersonModel body);
}
