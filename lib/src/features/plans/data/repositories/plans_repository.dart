import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/models/models.dart';

class PlansRepository {
  PlansRepository(this._api);

  final PlansApi _api;

  Future<Result<List<PlanModel>>> getAll({String? zone, bool? active}) =>
      safeApiCall(() => _api.getPlans(zone, active), (r) => r.items ?? const []);

  Future<Result<Unit>> create(PlanRequestModel body) => safeApiCall(() => _api.createPlan(body), (_) => unit);

  Future<Result<Unit>> update(String id, PlanRequestModel body) =>
      safeApiCall(() => _api.updatePlan(id, body.toJson()), (_) => unit);

  Future<Result<Unit>> setActive(String id, {required bool isActive}) =>
      safeApiCall(() => _api.updatePlan(id, {'isActive': isActive}), (_) => unit);

  /// `true` si le plan est supprimé, `false` si l'API l'a seulement retiré de
  /// la vente (il a déjà eu des abonnés).
  Future<Result<bool>> delete(String id) => safeApiCall(
    () => _api.deletePlan(id),
    (r) => switch (r.item) {
      {'result': 'deactivated'} => false,
      _ => true,
    },
  );
}
