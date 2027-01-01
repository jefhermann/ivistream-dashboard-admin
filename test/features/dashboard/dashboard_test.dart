import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/screens/dashboard_screen.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements DashboardApi {}

class _MockRepository extends Mock implements DashboardRepository {}

void main() {
  group('DashboardRepository', () {
    late _MockApi api;
    late DashboardRepository repository;

    setUp(() {
      api = _MockApi();
      repository = DashboardRepository(api);
    });

    test('getStats sans item → statistiques à zéro', () async {
      when(() => api.getStats()).thenAnswer((_) async => const DataResponse<AdminStatsModel>());
      expect((await repository.getStats()).getOrThrow().totalUsers, 0);
    });

    test('getStats hasError → ServerFailure', () async {
      when(() => api.getStats()).thenAnswer((_) async => backendError('KO'));
      expect((await repository.getStats()).isLeft(), isTrue);
    });

    test('getRecentUsers exception Dio → NetworkFailure', () async {
      when(() => api.getRecentUsers(any(), any())).thenThrow(networkError());
      expect((await repository.getRecentUsers()).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  test('adminStatsProvider propage la Failure en AsyncError', () async {
    final repository = _MockRepository();
    when(repository.getStats).thenAnswer((_) async => const Left(NetworkFailure()));
    final container = createContainer(overrides: [dashboardRepositoryProvider.overrideWithValue(repository)]);
    container.listen(adminStatsProvider, (_, _) {});

    await expectLater(container.read(adminStatsProvider.future), throwsA(isA<NetworkFailure>()));
  });

  group('DashboardScreen : seules les données permises au rôle sont demandées', () {
    for (final (role, stats, users, contents) in [
      (AdminRole.superAdmin, 1, 1, 1),
      (AdminRole.contentManager, 1, 0, 1),
      (AdminRole.supportAgent, 0, 1, 0),
      (AdminRole.financeManager, 1, 0, 0),
      (AdminRole.analyst, 1, 0, 0),
    ]) {
      testWidgets(role.apiValue, (tester) async {
        final repository = _MockRepository();
        when(repository.getStats).thenAnswer((_) async => const Right(AdminStatsModel()));
        when(repository.getRecentUsers).thenAnswer((_) async => const Right([]));
        when(repository.getRecentContents).thenAnswer((_) async => const Right([]));
        tester.view
          ..physicalSize = const Size(1300, 1600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            retry: (_, _) => null,
            overrides: [
              dashboardRepositoryProvider.overrideWithValue(repository),
              currentAdminProvider.overrideWithBuild((_, _) => AdminModel(id: '1', email: 'a@b.c', role: role)),
            ],
            child: MaterialApp(
              theme: ThemeData(extensions: AppTheme.light.extensions.values),
              localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: DashboardScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        stats == 0 ? verifyNever(repository.getStats) : verify(repository.getStats).called(stats);
        users == 0 ? verifyNever(repository.getRecentUsers) : verify(repository.getRecentUsers).called(users);
        contents == 0
            ? verifyNever(repository.getRecentContents)
            : verify(repository.getRecentContents).called(contents);
      });
    }
  });
}
