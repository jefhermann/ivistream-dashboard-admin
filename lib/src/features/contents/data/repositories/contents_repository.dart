import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/models/models.dart';

class ContentsRepository {
  ContentsRepository(this._api);

  final ContentApi _api;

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

  Future<Result<Unit>> publish(String id) => safeApiCall(() => _api.publishContent(id), (_) => unit);

  Future<Result<Unit>> archive(String id) => safeApiCall(() => _api.archiveContent(id), (_) => unit);

  Future<Result<Unit>> updateRentalPrice(String id, num price) =>
      safeApiCall(() => _api.updateRentalPrice(id, {'price': price}), (_) => unit);

  Future<Result<List<ContentVideoModel>>> getVideos(String id) =>
      safeApiCall(() => _api.getContentVideos(id), (r) => r.items ?? const []);

  Future<Result<List<SeasonModel>>> getSeasons(String id) =>
      safeApiCall(() => _api.getContentSeasons(id), (r) => r.items ?? const []);

  Future<Result<Unit>> addSeason(String id, {required int number, String? title}) =>
      safeApiCall(() => _api.addSeason(id, SeasonModel(number: number, title: title)), (_) => unit);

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
  }) => safeApiCall(
    () => _api.initiateEpisodeUpload(id, {
      'seasonNumber': seasonNumber,
      'episodeNumber': episodeNumber,
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'originalFilename': fileName,
    }),
    (r) => _required(r.item),
  );

  Future<Result<VideoStatusModel>> getVideoStatus(String videoId) =>
      safeApiCall(() => _api.getVideoStatus(videoId), (r) => _required(r.item));
}
