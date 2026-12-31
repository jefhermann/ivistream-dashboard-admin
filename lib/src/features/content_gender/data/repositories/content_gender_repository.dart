import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/models/models.dart';

class ContentGenderRepository {
  ContentGenderRepository(this._api);

  final ContentGenderApi _api;

  Future<Result<Paginated<GenreModel>>> getAll({String? search, int page = 1, int limit = 20}) =>
      safeApiCall(() => _api.getGenres(search, page, limit), (r) => r.paginated);

  Future<Result<Unit>> create(GenreModel genre) => safeApiCall(() => _api.createGenre(genre), (_) => unit);

  Future<Result<Unit>> update(String id, GenreModel genre) =>
      safeApiCall(() => _api.updateGenre(id, genre), (_) => unit);

  Future<Result<Unit>> delete(String id) => safeApiCall(() => _api.deleteGenre(id), (_) => unit);
}
