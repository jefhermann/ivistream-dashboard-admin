import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/data/data.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements RevenuesApi {}

class _MockRepository extends Mock implements RevenuesRepository {}

void main() {
  group('RevenuesRepository', () {
    late _MockApi api;
    late RevenuesRepository repository;

    setUp(() {
      api = _MockApi();
      repository = RevenuesRepository(api);
    });

    test('getPayouts envoie le statut en valeur API', () async {
      when(
        () => api.getPayouts(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          status: any(named: 'status'),
          producerId: any(named: 'producerId'),
          period: any(named: 'period'),
        ),
      ).thenAnswer(
        (_) async => const DataResponse(
          items: [PayoutModel(id: '1', producerId: 'p')],
        ),
      );

      await repository.getPayouts(status: PayoutStatus.approved);

      verify(() => api.getPayouts(page: 1, limit: 20, status: 'approved')).called(1);
    });

    test('markPaid ignore une référence vide', () async {
      when(() => api.markPaid(any(), any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.markPaid('1', paymentRef: '  ');
      final body = verify(() => api.markPaid('1', captureAny())).captured.single as Map<String, dynamic>;
      expect(body, isEmpty);
    });

    test('getOverview hasError → ServerFailure', () async {
      when(() => api.getOverview()).thenAnswer((_) async => backendError('KO'));
      expect((await repository.getOverview()).isLeft(), isTrue);
    });

    test('approve exception Dio → NetworkFailure', () async {
      when(() => api.approvePayout(any())).thenThrow(networkError());
      expect((await repository.approve('1')).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  test('PayoutModel : actions autorisées selon le statut', () {
    expect(const PayoutModel(id: '1', producerId: 'p').canApprove, isTrue);
    expect(const PayoutModel(id: '1', producerId: 'p', status: PayoutStatus.approved).canPay, isTrue);
    expect(const PayoutModel(id: '1', producerId: 'p', status: PayoutStatus.paid).canDispute, isFalse);
  });

  test('RevenuesController.dispute succès', () async {
    final repository = _MockRepository();
    when(() => repository.dispute(any())).thenAnswer((_) async => const Right(unit));
    final container = createContainer(overrides: [revenuesRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(revenuesControllerProvider, (_, _) {});

    await container.read(revenuesControllerProvider.notifier).dispute('1');

    expect(sub.read().hasError, isFalse);
  });
}
