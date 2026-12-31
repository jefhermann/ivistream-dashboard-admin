import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/models/models.dart';

class ContentsRepository {
  ContentsRepository(this._api);

  final ContentApi _api;

  String? _iso(DateTime? date) => date?.toUtc().toIso8601String();

  T _required<T>(T? value) => value ?? (throw const ServerFailure(null, statusCode: 404));

  Future<Result<Paginated<AdminContentModel>>> getAll({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
    String? type,
  }) => safeApiCall(
    () => _api.getContents(page: page, limit: limit, search: search, status: status, type: type),
    (r) => r.paginated,
  );

  Future<Result<AdminContentModel>> getById(String id) =>
      safeApiCall(() => _api.getContent(id), (r) => _required(r.item));

  /// Le `FormData` est construit à chaque appel (un FormData ne s'envoie qu'une fois).
  Future<Result<AdminContentModel?>> create(CreateContentModel body) =>
      safeApiCall(() => _api.createContent(body.toFormData()), (r) => r.item);

  Future<Result<Unit>> update(String id, CreateContentModel body) =>
      safeApiCall(() => _api.updateContent(id, body.toFormData()), (_) => unit);

  /// [publishAt] future → sortie programmée ; `null` → publication immédiate.
  Future<Result<Unit>> publish(String id, {DateTime? publishAt}) =>
      safeApiCall(() => _api.publishContent(id, {if (publishAt != null) 'publishAt': _iso(publishAt)}), (_) => unit);

  Future<Result<Unit>> cancelSchedule(String id) => safeApiCall(() => _api.cancelSchedule(id), (_) => unit);

  Future<Result<Unit>> archive(String id) => safeApiCall(() => _api.archiveContent(id), (_) => unit);

  Future<Result<List<ContentPriceModel>>> getPrices(String id) =>
      safeApiCall(() => _api.getPrices(id), (r) => r.items ?? const []);

  /// Crée ou met à jour le prix des zones fournies.
  Future<Result<Unit>> setPrices(String id, List<ContentPriceModel> prices) => safeApiCall(
    () => _api.setPrices(id, {
      'prices': [for (final p in prices) p.toJson()],
    }),
    (_) => unit,
  );

  /// Sans [seasonId], seul le prix du contenu est retiré, pas ceux des saisons.
  Future<Result<Unit>> removePrices(String id, List<String> zones, {String? seasonId}) =>
      safeApiCall(() => _api.removePrices(id, {'zones': zones, 'seasonId': ?seasonId}), (_) => unit);

  Future<Result<List<ContentAvailabilityModel>>> getAvailability(String id) =>
      safeApiCall(() => _api.getAvailability(id), (r) => r.items ?? const []);

  Future<Result<Unit>> addAvailability(String id, List<String> countryCodes) =>
      safeApiCall(() => _api.addAvailability(id, {'countryCodes': countryCodes}), (_) => unit);

  Future<Result<Unit>> removeAvailability(String id, List<String> countryCodes) =>
      safeApiCall(() => _api.removeAvailability(id, {'countryCodes': countryCodes}), (_) => unit);

  Future<Result<List<ContentVideoModel>>> getVideos(String id) =>
      safeApiCall(() => _api.getContentVideos(id), (r) => r.items ?? const []);

  Future<Result<List<SeasonModel>>> getSeasons(String id) =>
      safeApiCall(() => _api.getContentSeasons(id), (r) => r.items ?? const []);

  Future<Result<Unit>> addSeason(String id, {required int number, String? title}) =>
      safeApiCall(() => _api.addSeason(id, SeasonModel(number: number, title: title)), (_) => unit);

  /// [changes] : seuls les champs présents sont modifiés (`title`, `posterUrl`, `number`).
  Future<Result<Unit>> updateSeason(String seasonId, Map<String, dynamic> changes) =>
      safeApiCall(() => _api.updateSeason(seasonId, changes), (_) => unit);

  /// Épisode sans vidéo : elle pourra être ajoutée plus tard.
  Future<Result<Unit>> createEpisode(
    String seasonId, {
    required int number,
    required String title,
    String? description,
    DateTime? availableAt,
  }) => safeApiCall(
    () => _api.createEpisode(seasonId, {
      'number': number,
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'availableAt': _iso(availableAt),
    }),
    (_) => unit,
  );

  /// [changes] : `title`, `description`, `thumbnailUrl`, `number`, `availableAt`.
  Future<Result<Unit>> updateEpisode(String episodeId, Map<String, dynamic> changes) =>
      safeApiCall(() => _api.updateEpisode(episodeId, changes), (_) => unit);

  Future<Result<StatContentModel>> getStats(String id) =>
      safeApiCall(() => _api.getContentStats(id), (r) => r.item ?? const StatContentModel());

  Future<Result<ContentPayoutSummaryModel?>> getPayouts(String id) =>
      safeApiCall(() => _api.getContentPayouts(id), (r) => r.item);

  Future<Result<UploadTicketModel>> initiateVideoUpload(
    String id, {
    required String segment,
    required String fileName,
    String? title,
  }) => safeApiCall(
    () => _api.initiateVideoUpload(id, segment, {
      'originalFilename': fileName,
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
    }),
    (r) => _required(r.item),
  );

  Future<Result<UploadTicketModel>> initiateEpisodeUpload(
    String id, {
    required int seasonNumber,
    required int episodeNumber,
    required String title,
    required String fileName,
    String? description,
    DateTime? availableAt,
  }) => safeApiCall(
    () => _api.initiateEpisodeUpload(id, {
      'seasonNumber': seasonNumber,
      'episodeNumber': episodeNumber,
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'availableAt': _iso(availableAt),
      'originalFilename': fileName,
    }),
    (r) => _required(r.item),
  );

  /// Réutilise une vidéo existante. [segment] : main | trailers | previews.
  Future<Result<Unit>> attachVideo(String id, {required String segment, required ExistingVideoRef video}) =>
      safeApiCall(() => _api.attachVideo(id, segment, video.toJson()), (_) => unit);

  Future<Result<Unit>> attachEpisodeVideo(
    String id, {
    required int seasonNumber,
    required int episodeNumber,
    required String title,
    required ExistingVideoRef video,
    String? description,
    DateTime? availableAt,
  }) => safeApiCall(
    () => _api.attachEpisodeVideo(id, {
      'seasonNumber': seasonNumber,
      'episodeNumber': episodeNumber,
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'availableAt': _iso(availableAt),
      ...video.toJson(),
    }),
    (_) => unit,
  );

  Future<Result<Paginated<LibraryVideoModel>>> getVideoLibrary({int page = 1, int limit = 20, String? search}) =>
      safeApiCall(() => _api.getVideoLibrary(page: page, limit: limit, search: search), (r) => r.paginated);

  /// Pagination par curseur : voir `pagination.nextCursor`.
  Future<Result<Paginated<MuxAssetModel>>> getMuxAssets({String? cursor}) =>
      safeApiCall(() => _api.getMuxAssets(cursor: cursor), (r) => r.paginated);

  Future<Result<Unit>> importMuxAsset(String assetId) => safeApiCall(() => _api.importMuxAsset(assetId), (_) => unit);

  Future<Result<Unit>> updateMarkers(String videoId, VideoMarkersModel markers) =>
      safeApiCall(() => _api.updateMarkers(videoId, markers), (_) => unit);

  Future<Result<VideoStatusModel>> getVideoStatus(String videoId) =>
      safeApiCall(() => _api.getVideoStatus(videoId), (r) => _required(r.item));
}
