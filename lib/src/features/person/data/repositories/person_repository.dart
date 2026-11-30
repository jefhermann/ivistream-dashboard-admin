import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/models/models.dart';

class PersonRepository {
  PersonRepository(this._api);

  final PersonApi _api;

  Future<Result<Paginated<PersonModel>>> getAll({String? search, int page = 1, int limit = 20}) =>
      safeApiCall(() => _api.getPersons(search, page, limit), (r) => r.paginated);

  Future<Result<Unit>> create(PersonModel person) => safeApiCall(() => _api.createPerson(person), (_) => unit);

  Future<Result<Unit>> update(String id, PersonModel person) =>
      safeApiCall(() => _api.updatePerson(id, person), (_) => unit);
}
