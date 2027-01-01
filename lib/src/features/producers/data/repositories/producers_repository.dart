import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/api/api.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/models/models.dart';

class ProducersRepository {
  ProducersRepository(this._api);

  final ProducersApi _api;

  Future<Result<Paginated<AdminProducerModel>>> getAll({int page = 1, int limit = 20, String? search}) =>
      safeApiCall(() => _api.getProducers(page, limit, search), (r) => r.paginated);

  Future<Result<AdminProducerModel>> getById(String id) => safeApiCall(() => _api.getProducer(id), (r) {
    final producer = r.item;
    if (producer == null) throw const ServerFailure(null, statusCode: 404);
    return producer;
  });

  Future<Result<Unit>> create(ProducerRequestModel body) => safeApiCall(() => _api.createProducer(body), (_) => unit);

  Future<Result<Unit>> update(String id, ProducerRequestModel body) =>
      safeApiCall(() => _api.updateProducer(id, body), (_) => unit);

  /// Renvoie le lien d'invitation si l'email n'a pas pu partir, sinon `null`.
  Future<Result<String?>> addMember({
    required String producerId,
    required String email,
    required ProducerMemberRole role,
    String? firstName,
    String? lastName,
  }) {
    final identity = {
      if (firstName != null && firstName.trim().isNotEmpty) 'firstName': firstName.trim(),
      if (lastName != null && lastName.trim().isNotEmpty) 'lastName': lastName.trim(),
    };
    return safeApiCall(
      () => role == ProducerMemberRole.owner
          ? _api.setOwner(producerId, {...identity, 'ownerEmail': email.trim()})
          : _api.addMember(producerId, {...identity, 'email': email.trim(), 'role': role.name}),
      (r) => switch (r.item) {
        {'email_sent': false, 'invite_url': final String url} => url,
        _ => null,
      },
    );
  }

  Future<Result<Unit>> removeMember(String producerId, String memberId) =>
      safeApiCall(() => _api.removeMember(producerId, memberId), (_) => unit);
}
