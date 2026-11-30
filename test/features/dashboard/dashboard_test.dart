import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/data/data.dart';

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
}
