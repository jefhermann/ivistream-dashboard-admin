import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/models/models.dart';
import 'package:ivistream_dashboard_admin/src/shared/models/models.dart';

class PersonRepository {
  PersonRepository(this._api);

  final PersonApi _api;

  Future<Result<Paginated<PersonModel>>> getAll({String? search, int page = 1, int limit = 20}) =>
      safeApiCall(() => _api.getPersons(search, page, limit), (r) => r.paginated);

  /// L'API n'accepte la photo que sous forme de fichier (pas d'URL).
  FormData _formData(PersonModel person, ImageUpload? photo) => FormData.fromMap({
    if (person.name != null) 'name': person.name,
    if (person.bio != null) 'bio': person.bio,
    if (person.isActive != null) 'is_active': person.isActive.toString(),
    if (photo != null) 'photo': photo.toMultipartFile(),
  });

  Future<Result<Unit>> create(PersonModel person, {ImageUpload? photo}) =>
      safeApiCall(() => _api.createPerson(_formData(person, photo)), (_) => unit);

  Future<Result<Unit>> update(String id, PersonModel person, {ImageUpload? photo}) =>
      safeApiCall(() => _api.updatePerson(id, _formData(person, photo)), (_) => unit);

  Future<Result<Unit>> delete(String id) => safeApiCall(() => _api.deletePerson(id), (_) => unit);
}
