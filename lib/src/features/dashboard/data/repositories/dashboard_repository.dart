import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/models/models.dart';

class DashboardRepository {
  DashboardRepository(this._api);

  final DashboardApi _api;

  Future<Result<AdminStatsModel>> getStats() => safeApiCall(_api.getStats, (r) => r.item ?? const AdminStatsModel());

  Future<Result<List<RecentUserModel>>> getRecentUsers({int limit = 5}) =>
      safeApiCall(() => _api.getRecentUsers(1, limit), (r) => r.items ?? const []);

  Future<Result<List<RecentContentModel>>> getRecentContents({int limit = 5}) =>
      safeApiCall(() => _api.getRecentContents(1, limit), (r) => r.items ?? const []);
}
