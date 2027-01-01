import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/models/models.dart';

class RevenuesRepository {
  RevenuesRepository(this._api);

  final RevenuesApi _api;

  Future<Result<RevenueOverviewModel>> getOverview() =>
      safeApiCall(_api.getOverview, (r) => r.item ?? const RevenueOverviewModel());

  Future<Result<List<ProducerRevenueModel>>> getProducerRevenues() =>
      safeApiCall(_api.getProducerRevenues, (r) => r.items ?? const []);

  Future<Result<MonthRevenueModel>> getMonth(String month) =>
      safeApiCall(() => _api.getMonth(month), (r) => r.item ?? MonthRevenueModel(month: month));

  Future<Result<PayoutComputationModel>> computePayouts(String month, {required bool dryRun}) => safeApiCall(
    () => _api.computePayouts({'month': month, 'dryRun': dryRun}),
    (r) => r.item ?? const PayoutComputationModel(),
  );

  Future<Result<Unit>> setPlatformShare(String producerId, num pct) =>
      safeApiCall(() => _api.setPlatformShare(producerId, {'platformSharePct': pct}), (_) => unit);

  Future<Result<Paginated<PayoutModel>>> getPayouts({
    int page = 1,
    int limit = 20,
    PayoutStatus? status,
    String? producerId,
    String? period,
  }) => safeApiCall(
    () => _api.getPayouts(page: page, limit: limit, status: status?.name, producerId: producerId, period: period),
    (r) => r.paginated,
  );

  Future<Result<PayoutModel>> getPayout(String id) => safeApiCall(() => _api.getPayout(id), (r) {
    final payout = r.item;
    if (payout == null) throw const ServerFailure(null, statusCode: 404);
    return payout;
  });

  Future<Result<Unit>> approve(String id) => safeApiCall(() => _api.approvePayout(id), (_) => unit);

  Future<Result<Unit>> markPaid(String id, {String? paymentRef}) => safeApiCall(
    () => _api.markPaid(id, {if (paymentRef != null && paymentRef.trim().isNotEmpty) 'paymentRef': paymentRef.trim()}),
    (_) => unit,
  );

  Future<Result<Unit>> dispute(String id) => safeApiCall(() => _api.disputePayout(id), (_) => unit);
}
