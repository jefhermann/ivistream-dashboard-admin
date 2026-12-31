import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/person/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/helpers.dart';

class _MockApi extends Mock implements PersonApi {}

class _MockRepository extends Mock implements PersonRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const PersonModel());
    registerFallbackValue(FormData());
  });

  group('PersonRepository', () {
    late _MockApi api;
    late PersonRepository repository;

    setUp(() {
      api = _MockApi();
      repository = PersonRepository(api);
    });

    test('getAll succès', () async {
      when(() => api.getPersons(any(), any(), any())).thenAnswer(
        (_) async => const DataResponse(
          items: [PersonModel(id: '1', name: 'Ama')],
        ),
      );
      expect((await repository.getAll()).getOrThrow().items, hasLength(1));
    });

    test('create hasError → ServerFailure', () async {
      when(() => api.createPerson(any())).thenAnswer((_) async => backendError('KO'));
      expect((await repository.create(const PersonModel())).isLeft(), isTrue);
    });

    test('create envoie la photo en fichier multipart', () async {
      when(() => api.createPerson(any())).thenAnswer((_) async => const DataResponse<PersonModel>());
      await repository.create(
        const PersonModel(name: 'Ama'),
        photo: ImageUpload(bytes: Uint8List(1), filename: 'ama.png'),
      );
      final form = verify(() => api.createPerson(captureAny())).captured.single as FormData;
      expect(Map.fromEntries(form.fields), {'name': 'Ama'});
      expect(form.files.single.key, 'photo');
    });

    test('update exception Dio → NetworkFailure', () async {
      when(() => api.updatePerson(any(), any())).thenThrow(networkError());
      expect((await repository.update('1', const PersonModel())).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  test('PersonController.updatePerson en erreur → AsyncError', () async {
    final repository = _MockRepository();
    when(() => repository.update(any(), any())).thenAnswer((_) async => const Left(NetworkFailure()));
    final container = createContainer(overrides: [personRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(personControllerProvider, (_, _) {});

    await container.read(personControllerProvider.notifier).updatePerson('1', const PersonModel(name: 'x'));

    expect(sub.read().error, isA<NetworkFailure>());
  });

  test('delete → DELETE /admin/persons/1', () async {
    final http = FakeHttpAdapter();
    expect((await PersonRepository(PersonApi(fakeDio(http))).delete('1')).isRight(), isTrue);
    expect(http.lastCall, 'DELETE /admin/persons/1');
  });

  test('suppression refusée → AsyncError avec le message du backend', () async {
    final repository = _MockRepository();
    when(() => repository.delete(any())).thenAnswer((_) async => const Left(ServerFailure('Utilisé')));
    final container = createContainer(overrides: [personRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(personControllerProvider, (_, _) {});

    await container.read(personControllerProvider.notifier).delete('1');

    expect(sub.read().error, isA<ServerFailure>().having((f) => f.message, 'message', 'Utilisé'));
  });

  test('changement de statut : seul is_active est envoyé', () async {
    final http = FakeHttpAdapter();
    await PersonRepository(PersonApi(fakeDio(http))).update('1', const PersonModel(isActive: false));
    expect(http.lastCall, 'PUT /admin/persons/1');
    expect(Map.fromEntries((http.last.data as FormData).fields), {'is_active': 'false'});
  });
}
