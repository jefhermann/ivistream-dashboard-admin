import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/models/models.dart';

class FeaturedRepository {
  FeaturedRepository(this._api);

  final FeaturedApi _api;

  Future<Result<List<FeaturedModel>>> getAll({String? state}) =>
      safeApiCall(() => _api.getFeatured(state), (r) => r.items ?? const []);

  Future<Result<Unit>> create(FeaturedRequestModel body) => safeApiCall(() => _api.createFeatured(body), (_) => unit);

  Future<Result<Unit>> update(String id, FeaturedRequestModel body) =>
      safeApiCall(() => _api.updateFeatured(id, body), (_) => unit);

  Future<Result<Unit>> delete(String id) => safeApiCall(() => _api.deleteFeatured(id), (_) => unit);
}
