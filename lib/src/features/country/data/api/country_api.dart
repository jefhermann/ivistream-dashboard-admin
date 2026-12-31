import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/models/models.dart';

part 'country_api.g.dart';

@RestApi()
abstract class CountryApi {
  factory CountryApi(Dio dio, {String? baseUrl}) = _CountryApi;

  @GET('/admin/countries')
  Future<DataResponse<CountryModel>> getCountries(
    @Query('q') String? query,
    @Query('page') int page,
    @Query('limit') int limit,
    @Query('zone') String? zone,
  );

  @POST('/admin/countries')
  Future<DataResponse<CountryModel>> createCountry(@Body() CountryModel body);

  @PUT('/admin/countries/{code}')
  Future<DataResponse<CountryModel>> updateCountry(@Path('code') String code, @Body() CountryModel body);

  @DELETE('/admin/countries/{code}')
  Future<DataResponse<Object?>> deleteCountry(@Path('code') String code);
}
