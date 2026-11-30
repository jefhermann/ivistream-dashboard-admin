import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/models/models.dart';

part 'producers_api.g.dart';

@RestApi()
abstract class ProducersApi {
  factory ProducersApi(Dio dio, {String? baseUrl}) = _ProducersApi;

  @GET('/admin/producers')
  Future<DataResponse<AdminProducerModel>> getProducers(
    @Query('page') int page,
    @Query('limit') int limit,
    @Query('search') String? search,
  );

  @GET('/admin/producers/{id}')
  Future<DataResponse<AdminProducerModel>> getProducer(@Path('id') String id);

  @POST('/admin/producers')
  Future<DataResponse<AdminProducerModel>> createProducer(@Body() ProducerRequestModel body);

  @PUT('/admin/producers/{id}')
  Future<DataResponse<AdminProducerModel>> updateProducer(@Path('id') String id, @Body() ProducerRequestModel body);

  /// Le propriétaire passe par un endpoint dédié (`ownerEmail`).
  @POST('/admin/producers/{id}/owner')
  Future<DataResponse<Object?>> setOwner(@Path('id') String id, @Body() Map<String, dynamic> body);

  @POST('/admin/producers/{id}/members')
  Future<DataResponse<Object?>> addMember(@Path('id') String id, @Body() Map<String, dynamic> body);

  @DELETE('/admin/producers/{id}/members/{memberId}')
  Future<DataResponse<Object?>> removeMember(@Path('id') String id, @Path('memberId') String memberId);
}
