import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/data/data.dart';

import '../../helpers/helpers.dart';

class _MockAuthApi extends Mock implements AuthApi {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const LoginRequestModel(email: '', password: '')));

  group('AuthRepository', () {
    late _MockAuthApi api;
    late AuthRepository repository;

    setUp(() {
      api = _MockAuthApi();
      repository = AuthRepository(api);
    });

    test('me() succès → AdminModel', () async {
      when(() => api.me()).thenAnswer(
        (_) async => const DataResponse(
          item: AdminModel(id: '1', email: 'a@b.c', role: AdminRole.superAdmin),
        ),
      );
      final admin = (await repository.me()).getOrThrow();
      expect(admin.isSuperAdmin, isTrue);
    });

    test('me() sans item → UnauthorizedFailure', () async {
      when(() => api.me()).thenAnswer((_) async => const DataResponse<AdminModel>());
      expect((await repository.me()).getLeft().toNullable(), isA<UnauthorizedFailure>());
    });

    test('login() hasError → ServerFailure', () async {
      when(() => api.login(any())).thenAnswer((_) async => backendError<Object?>('Identifiants invalides'));
      final failure = (await repository.login(email: 'a', password: 'b')).getLeft().toNullable();
      expect(failure?.message, 'Identifiants invalides');
    });

    test('login() exception Dio → NetworkFailure', () async {
      when(() => api.login(any())).thenThrow(networkError());
      expect((await repository.login(email: 'a', password: 'b')).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  group('AuthController', () {
    late _MockAuthRepository repository;

    setUp(() => repository = _MockAuthRepository());

    test('login réussi → session ouverte et admin courant renseigné', () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Right(unit));
      when(() => repository.me()).thenAnswer((_) async => const Right(AdminModel(id: '1', email: 'a@b.c')));
      final container = createContainer(overrides: [authRepositoryProvider.overrideWithValue(repository)]);

      await container.read(authControllerProvider.notifier).login(email: ' a@b.c ', password: 'x');

      expect(container.read(sessionProvider), SessionStatus.authenticated);
      expect(container.read(currentAdminProvider)?.email, 'a@b.c');
      verify(() => repository.login(email: 'a@b.c', password: 'x')).called(1);
    });

    test('login refusé → AsyncError, session inchangée', () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Left(ServerFailure('KO')));
      final container = createContainer(overrides: [authRepositoryProvider.overrideWithValue(repository)]);

      await container.read(authControllerProvider.notifier).login(email: 'a', password: 'b');

      expect(container.read(authControllerProvider).error, isA<ServerFailure>());
      expect(container.read(sessionProvider), SessionStatus.unknown);
    });

    test('restore() sans cookie valide → session fermée', () async {
      when(() => repository.me()).thenAnswer((_) async => const Left(UnauthorizedFailure()));
      final container = createContainer(overrides: [authRepositoryProvider.overrideWithValue(repository)]);

      await container.read(authControllerProvider.notifier).restore();

      expect(container.read(sessionProvider), SessionStatus.unauthenticated);
    });

    test('logout() ferme la session même si le serveur échoue', () async {
      when(() => repository.logout()).thenAnswer((_) async => const Left(NetworkFailure()));
      final container = createContainer(overrides: [authRepositoryProvider.overrideWithValue(repository)]);
      container.read(sessionProvider.notifier).open();

      await container.read(authControllerProvider.notifier).logout();

      expect(container.read(sessionProvider), SessionStatus.unauthenticated);
      expect(container.read(currentAdminProvider), isNull);
    });
  });
}
