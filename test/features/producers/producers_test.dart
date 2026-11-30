import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements ProducersApi {}

class _MockRepository extends Mock implements ProducersRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const ProducerRequestModel()));

  group('ProducersRepository', () {
    late _MockApi api;
    late ProducersRepository repository;

    setUp(() {
      api = _MockApi();
      repository = ProducersRepository(api);
    });

    test('addMember owner → endpoint /owner avec ownerEmail', () async {
      when(() => api.setOwner(any(), any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.addMember(producerId: 'p', email: ' o@b.c ', role: ProducerMemberRole.owner, firstName: 'Ama');
      final body = verify(() => api.setOwner('p', captureAny())).captured.single as Map<String, dynamic>;
      expect(body, {'firstName': 'Ama', 'ownerEmail': 'o@b.c'});
      verifyNever(() => api.addMember(any(), any()));
    });

    test('addMember manager → endpoint /members avec rôle', () async {
      when(() => api.addMember(any(), any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.addMember(producerId: 'p', email: 'm@b.c', role: ProducerMemberRole.manager);
      final body = verify(() => api.addMember('p', captureAny())).captured.single as Map<String, dynamic>;
      expect(body['role'], 'manager');
    });

    test('getAll hasError → ServerFailure', () async {
      when(() => api.getProducers(any(), any(), any())).thenAnswer((_) async => backendError('KO'));
      expect((await repository.getAll()).isLeft(), isTrue);
    });

    test('create exception Dio → NetworkFailure', () async {
      when(() => api.createProducer(any())).thenThrow(networkError());
      expect(
        (await repository.create(const ProducerRequestModel(name: 'x'))).getLeft().toNullable(),
        isA<NetworkFailure>(),
      );
    });
  });

  test('ProducersController.removeMember en erreur → AsyncError', () async {
    final repository = _MockRepository();
    when(() => repository.removeMember(any(), any())).thenAnswer((_) async => const Left(ServerFailure('KO')));
    final container = createContainer(overrides: [producersRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(producersControllerProvider, (_, _) {});

    await container.read(producersControllerProvider.notifier).removeMember('p', 'm');

    expect(sub.read().hasError, isTrue);
  });
}
