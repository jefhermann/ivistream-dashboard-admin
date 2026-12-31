import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/models/models.dart';

class CountryRepository {
  CountryRepository(this._api);

  final CountryApi _api;

  Future<Result<Paginated<CountryModel>>> getAll({String? search, String? zone, int page = 1, int limit = 20}) =>
      safeApiCall(() => _api.getCountries(search, page, limit, zone), (r) => r.paginated);

  Future<Result<Unit>> create(CountryModel country) => safeApiCall(() => _api.createCountry(country), (_) => unit);

  Future<Result<Unit>> update(String code, CountryModel country) =>
      safeApiCall(() => _api.updateCountry(code, country), (_) => unit);

  Future<Result<Unit>> delete(String code) => safeApiCall(() => _api.deleteCountry(code), (_) => unit);
}
