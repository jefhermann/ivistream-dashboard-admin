import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/models/models.dart';

part 'revenues_api.g.dart';

@RestApi()
abstract class RevenuesApi {
  factory RevenuesApi(Dio dio, {String? baseUrl}) = _RevenuesApi;

  @GET('/admin/revenues/overview')
  Future<DataResponse<RevenueOverviewModel>> getOverview();

  @GET('/admin/revenues/producers')
  Future<DataResponse<ProducerRevenueModel>> getProducerRevenues();

  @GET('/admin/revenues/payouts')
  Future<DataResponse<PayoutModel>> getPayouts({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('status') String? status,
    @Query('producer_id') String? producerId,
    @Query('period') String? period,
  });

  @GET('/admin/revenues/payouts/{id}')
  Future<DataResponse<PayoutModel>> getPayout(@Path('id') String id);

  @PATCH('/admin/revenues/payouts/{id}/approve')
  Future<DataResponse<Object?>> approvePayout(@Path('id') String id);

  @PATCH('/admin/revenues/payouts/{id}/pay')
  Future<DataResponse<Object?>> markPaid(@Path('id') String id, @Body() Map<String, dynamic> body);

  @PATCH('/admin/revenues/payouts/{id}/dispute')
  Future<DataResponse<Object?>> disputePayout(@Path('id') String id);
}
