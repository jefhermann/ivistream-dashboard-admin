import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/withdrawals/data/models/models.dart';

part 'withdrawals_api.g.dart';

@RestApi()
abstract class WithdrawalsApi {
  factory WithdrawalsApi(Dio dio, {String? baseUrl}) = _WithdrawalsApi;

  @GET('/admin/withdrawals')
  Future<DataResponse<WithdrawalModel>> getAll({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('status') String? status,
    @Query('producer_id') String? producerId,
  });

  @GET('/admin/withdrawals/{id}')
  Future<DataResponse<WithdrawalModel>> getById(@Path('id') String id);

  @GET('/admin/withdrawals/provider-balance')
  Future<DataResponse<ProviderBalanceModel>> getProviderBalance();

  @GET('/admin/withdrawals/producers/{producerId}/balance')
  Future<DataResponse<ProducerBalanceModel>> getProducerBalance(@Path('producerId') String producerId);

  @PUT('/admin/withdrawals/producers/{producerId}/payout-account')
  Future<DataResponse<Object?>> updateAccount(@Path('producerId') String producerId, @Body() Map<String, dynamic> body);

  /// Retrait direct : l'argent part aussitôt.
  @POST('/admin/withdrawals/producers/{producerId}')
  Future<DataResponse<WithdrawalModel>> create(
    @Path('producerId') String producerId,
    @Body() Map<String, dynamic> body,
  );

  /// Valide la demande : l'argent part aussitôt.
  @POST('/admin/withdrawals/{id}/approve')
  Future<DataResponse<WithdrawalModel>> approve(@Path('id') String id);

  @POST('/admin/withdrawals/{id}/reject')
  Future<DataResponse<WithdrawalModel>> reject(@Path('id') String id, @Body() Map<String, dynamic> body);

  @POST('/admin/withdrawals/{id}/send')
  Future<DataResponse<WithdrawalModel>> send(@Path('id') String id);

  @POST('/admin/withdrawals/{id}/refresh')
  Future<DataResponse<WithdrawalModel>> refresh(@Path('id') String id);

  @POST('/admin/withdrawals/{id}/resolve')
  Future<DataResponse<WithdrawalModel>> resolve(@Path('id') String id, @Body() Map<String, dynamic> body);

  @POST('/admin/withdrawals/{id}/cancel')
  Future<DataResponse<WithdrawalModel>> cancel(@Path('id') String id);
}
