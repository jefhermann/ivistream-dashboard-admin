import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/team/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/team/data/data.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements TeamApi {}

class _MockRepository extends Mock implements TeamRepository {}

void main() {
  group('TeamRepository', () {
    late _MockApi api;
    late TeamRepository repository;

    setUp(() {
      api = _MockApi();
      repository = TeamRepository(api);
    });

    test('invite envoie la valeur API du rôle', () async {
      when(() => api.inviteMember(any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.invite(email: 'a@b.c', role: AdminRole.financeManager);
      final body = verify(() => api.inviteMember(captureAny())).captured.single as Map<String, dynamic>;
      expect(body['role'], 'finance_manager');
    });

    test('getInvitations hasError → ServerFailure', () async {
      when(() => api.getInvitations()).thenAnswer((_) async => backendError('KO'));
      expect((await repository.getInvitations()).getLeft().toNullable(), isA<ServerFailure>());
    });

    test('removeMember exception Dio → Failure', () async {
      when(() => api.removeMember(any())).thenThrow(httpError(403, message: 'Interdit'));
      expect((await repository.removeMember('1')).getLeft().toNullable()?.message, 'Interdit');
    });
  });

  test('TeamController.cancelInvitation en erreur → AsyncError', () async {
    final repository = _MockRepository();
    when(() => repository.cancelInvitation(any())).thenAnswer((_) async => const Left(ServerFailure('KO')));
    final container = createContainer(overrides: [teamRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(teamControllerProvider, (_, _) {});

    await container.read(teamControllerProvider.notifier).cancelInvitation('inv');

    expect(sub.read().hasError, isTrue);
  });
}
