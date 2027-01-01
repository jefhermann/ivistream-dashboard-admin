import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/revenues/revenues.dart';

import '../../helpers/fake_http.dart';

class _MockRepository extends Mock implements RevenuesRepository {}

const _overview = RevenueOverviewModel(
  totalGross: 9000,
  totalProducer: 6300,
  estimatedProducerAmount: 2100,
  monthly: [MonthlyRevenueModel(month: '2026-11', gross: 9000, subscription: 9000, isEstimated: true)],
);
const _producer = ProducerRevenueModel(producerId: 'p1', producerName: 'Studio A', platformSharePct: 25);

void main() {
  group('contrat HTTP', () {
    late FakeHttpAdapter http;
    late RevenuesRepository repository;

    setUp(() {
      http = FakeHttpAdapter();
      repository = RevenuesRepository(RevenuesApi(fakeDio(http)));
    });

    test('détail du mois', () async {
      http.body = '''
        {"hasError":false,"item":{"month":"2026-11","finalized":true,"currency":"XOF","unallocated_subscription":500,
         "collected":{"subscription":8000,"rental":1000,"total":9000},
         "lines":[{"producer_id":"p1","source":"rental","gross_revenue":1000,"platform_share_pct":30,
                   "producer_amount":700}]}}''';
      final month = (await repository.getMonth('2026-11')).getOrThrow();
      expect(http.lastCall, 'GET /admin/revenues/months/2026-11');
      expect((month.isFinalized, month.total, month.unallocatedSubscription), (true, 9000, 500));
      expect(month.lines.single.producerAmount, 700);
    });

    test('simulation du calcul', () async {
      http.body = '''
        {"hasError":false,"item":{"written":[{"producer_id":"p1","producer_amount":700},
         {"producer_id":"p2","producer_amount":50}],"kept":[{"producer_id":"p3","status":"paid"}],"removed":2}}''';
      final result = (await repository.computePayouts('2026-11', dryRun: true)).getOrThrow();
      expect(http.lastCall, 'POST /admin/revenues/payouts/compute');
      expect(http.last.data, {'month': '2026-11', 'dryRun': true});
      expect((result.writtenCount, result.writtenAmount, result.keptCount, result.removed), (2, 750, 1, 2));
    });

    test('taux plateforme envoyé en nombre', () async {
      await repository.setPlatformShare('p1', 12.5);
      expect(http.lastCall, 'PUT /admin/revenues/producers/p1/share');
      expect(http.last.data, {'platformSharePct': 12.5});
    });
  });

  test('seul un mois terminé (UTC) peut être figé', () {
    final now = DateTime.utc(2027, 1, 1, 0, 30);
    expect(isFinishedMonth('2026-12', now: now), isTrue);
    expect(isFinishedMonth('2027-01', now: now), isFalse);
  });

  test('taux : virgule acceptée, hors bornes refusé', () {
    expect(PlatformShareDialog.parse('12,5'), 12.5);
    expect(PlatformShareDialog.parse('0'), 0);
    for (final bad in ['', '-1', '101', 'abc']) {
      expect(PlatformShareDialog.parse(bad), isNull, reason: bad);
    }
  });

  group('RevenuesScreen', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(repository.getOverview).thenAnswer((_) async => const Right(_overview));
      when(repository.getProducerRevenues).thenAnswer((_) async => const Right([_producer]));
      when(() => repository.getMonth(any())).thenAnswer(
        (_) async => const Right(
          MonthRevenueModel(
            month: '2026-11',
            lines: [MonthRevenueLine(producerId: 'p1', source: 'subscription', producerAmount: 6300)],
          ),
        ),
      );
      when(() => repository.computePayouts(any(), dryRun: any(named: 'dryRun'))).thenAnswer(
        (_) async => const Right(PayoutComputationModel(writtenCount: 1, writtenAmount: 6300, keptCount: 1)),
      );
      when(() => repository.setPlatformShare(any(), any())).thenAnswer((_) async => const Right(unit));
    });

    Future<void> pump(WidgetTester tester, {bool canManage = true, Size size = const Size(1300, 1600)}) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            revenuesRepositoryProvider.overrideWithValue(repository),
            canManageFinanceProvider.overrideWithValue(canManage),
          ],
          child: MaterialApp(
            theme: ThemeData(extensions: AppTheme.light.extensions.values),
            locale: const Locale('fr'),
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: RevenuesScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('figer : simulation, confirmation, puis calcul', (tester) async {
      await pump(tester);
      await tap(tester, find.text('novembre 2026'));
      expect(find.text('Studio A'), findsOneWidget);
      await tap(tester, find.text('Figer ce mois'));
      verify(() => repository.computePayouts('2026-11', dryRun: true)).called(1);
      verifyNever(() => repository.computePayouts(any(), dryRun: false));
      expect(find.textContaining('1 reversement sera créé'), findsOneWidget);
      await tap(tester, find.text('Confirmer'));
      verify(() => repository.computePayouts('2026-11', dryRun: false)).called(1);
    });

    testWidgets('taux plateforme modifié', (tester) async {
      await pump(tester);
      await tap(tester, find.text('Producteurs'));
      await tap(tester, find.byTooltip('Modifier le taux plateforme'));
      await tester.enterText(find.byType(TextFormField), '20');
      await tap(tester, find.text('Enregistrer'));
      verify(() => repository.setPlatformShare('p1', 20)).called(1);
    });

    testWidgets('analyste : ni reversements ni actions', (tester) async {
      await pump(tester, canManage: false);
      expect(find.text('Reversements'), findsNothing);
      await tap(tester, find.text('novembre 2026'));
      expect(find.text('Figer ce mois'), findsNothing);
      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Producteurs'));
      expect(find.byTooltip('Modifier le taux plateforme'), findsNothing);
    });

    testWidgets('mobile sans débordement', (tester) async {
      await pump(tester, size: const Size(400, 2200));
      expect(tester.takeException(), isNull);
    });
  });
}
