import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/users/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/data.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements UsersApi {}

class _MockRepository extends Mock implements UsersRepository {}

void main() {
  group('UsersRepository', () {
    late _MockApi api;
    late UsersRepository repository;

    setUp(() {
      api = _MockApi();
      repository = UsersRepository(api);
    });

    test('getAll transmet les filtres', () async {
      when(
        () => api.getUsers(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          search: any(named: 'search'),
          status: any(named: 'status'),
          trialStatus: any(named: 'trialStatus'),
        ),
      ).thenAnswer(
        (_) async => const DataResponse(
          items: [AdminUserModel(id: '1', email: 'a@b.c')],
        ),
      );

      final page = (await repository.getAll(page: 2, search: 'a', trialStatus: 'active')).getOrThrow();

      expect(page.items.single.displayName, 'a@b.c');
      verify(() => api.getUsers(page: 2, limit: 20, search: 'a', trialStatus: 'active')).called(1);
    });

    test('getById sans item → ServerFailure 404', () async {
      when(() => api.getUser(any())).thenAnswer((_) async => const DataResponse<AdminUserModel>());
      final failure = (await repository.getById('1')).getLeft().toNullable();
      expect((failure! as ServerFailure).statusCode, 404);
    });

    test('extendTrial exception Dio → NetworkFailure', () async {
      when(() => api.extendTrial(any(), any())).thenThrow(networkError());
      expect((await repository.extendTrial('1', 7)).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  test('UsersController.setActive succès', () async {
    final repository = _MockRepository();
    when(
      () => repository.setActive(any(), isActive: any(named: 'isActive')),
    ).thenAnswer((_) async => const Right(unit));
    final container = createContainer(overrides: [usersRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(usersControllerProvider, (_, _) {});

    await container.read(usersControllerProvider.notifier).setActive('1', isActive: false);

    expect(sub.read().hasError, isFalse);
    verify(() => repository.setActive('1', isActive: false)).called(1);
  });

  test('UsersFilter : changer de filtre revient en page 1', () {
    final container = createContainer();
    container.read(usersFilterProvider.notifier)
      ..goToPage(3)
      ..setStatus('active');
    expect(container.read(usersFilterProvider).page, 1);
    expect(container.read(usersFilterProvider).status, 'active');
  });
}
