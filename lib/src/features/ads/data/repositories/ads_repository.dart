import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/models/models.dart';

class AdsRepository {
  AdsRepository(this._api);

  final AdsApi _api;

  Future<Result<Paginated<AdCampaignModel>>> getAll({bool? active, int page = 1, int limit = 20}) =>
      safeApiCall(() => _api.getCampaigns(active, page, limit), (r) => r.paginated);

  Future<Result<Unit>> create(AdCampaignRequestModel body) => safeApiCall(() => _api.createCampaign(body), (_) => unit);

  Future<Result<Unit>> update(String id, AdCampaignRequestModel body) =>
      safeApiCall(() => _api.updateCampaign(id, body.toJson()), (_) => unit);

  Future<Result<Unit>> setActive(String id, {required bool isActive}) =>
      safeApiCall(() => _api.updateCampaign(id, {'isActive': isActive}), (_) => unit);

  /// `true` si la campagne est supprimée, `false` si l'API l'a seulement
  /// désactivée (elle a déjà des impressions, conservées pour les revenus).
  Future<Result<bool>> delete(String id) => safeApiCall(
    () => _api.deleteCampaign(id),
    (r) => switch (r.item) {
      {'deleted': false} => false,
      _ => true,
    },
  );
}
