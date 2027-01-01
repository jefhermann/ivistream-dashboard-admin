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
import 'package:ivistream_dashboard_admin/src/features/withdrawals/withdrawals.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/helpers.dart';

class _MockRepository extends Mock implements WithdrawalsRepository {}

WithdrawalModel _w(
  WithdrawalStatus status, {
  String? payoutId,
  bool uncertain = false,
  String? sendError,
  String? lastError,
}) => WithdrawalModel(
  id: 'w1',
  producerId: 'p1',
  producerName: 'Studio A',
  amount: 15000,
  status: status,
  payoutMethod: 'wave_ci',
  payoutPhone: '+2250700000101',
  providerPayoutId: payoutId,
  sendUncertain: uncertain,
  sendError: sendError,
  lastError: lastError,
);

const _balance = ProducerBalanceModel(
  credited: 50000,
  available: 20000,
  reserved: 30000,
  minWithdrawal: 1000,
  account: PayoutAccountModel(method: 'wave_ci', phone: '+2250700000101', name: 'Awa'),
);

void main() {
  setUpAll(() => registerFallbackValue(const PayoutAccountModel(method: 'wave_ci', phone: '+2250700000101')));

  group('WithdrawalsRepository (contrat HTTP)', () {
    late FakeHttpAdapter http;
    late WithdrawalsRepository repository;

    setUp(() {
      http = FakeHttpAdapter()..body = '{"hasError":false,"item":{"id":"w1","producer_id":"p1","status":"approved"}}';
      repository = WithdrawalsRepository(WithdrawalsApi(fakeDio(http)));
    });

    test('liste filtrée', () async {
      http.body = '''
        {"hasError":false,"items":[{"id":"w1","producer_id":"p1","amount":15000,"currency":"XOF","status":"requested",
         "initiated_by":"producer","payout_method":"wave_ci","payout_phone":"+225","send_uncertain":false,
         "producers":{"id":"p1","name":"Studio A"}}],"pagination":{"page":2,"limit":20,"total":21,"totalPages":2}}''';
      final page = (await repository.getAll(
        page: 2,
        status: WithdrawalStatus.requested,
        producerId: 'p1',
      )).getOrThrow();
      expect(http.last.uri.queryParameters, {'page': '2', 'limit': '20', 'status': 'requested', 'producer_id': 'p1'});
      final w = page.items.single;
      expect(
        (w.producerName, w.amount, w.status, w.isAdminInitiated),
        ('Studio A', 15000, WithdrawalStatus.requested, false),
      );
    });

    test('actions : verbe, chemin et corps', () async {
      await repository.approve('w1');
      expect((http.lastCall, http.last.data), ('POST /admin/withdrawals/w1/approve', null));
      await repository.reject('w1', ' doublon ');
      expect(http.lastCall, 'POST /admin/withdrawals/w1/reject');
      expect(http.last.data, {'reason': 'doublon'});
      await repository.send('w1');
      expect(http.lastCall, 'POST /admin/withdrawals/w1/send');
      await repository.refresh('w1');
      expect(http.lastCall, 'POST /admin/withdrawals/w1/refresh');
      await repository.cancel('w1');
      expect(http.lastCall, 'POST /admin/withdrawals/w1/cancel');
      await repository.resolve('w1', succeeded: false, comment: 'vu', operatorReference: ' ');
      expect(http.lastCall, 'POST /admin/withdrawals/w1/resolve');
      expect(http.last.data, {'outcome': 'failed', 'comment': 'vu'});
      await repository.create('p1', amount: 5000, note: '');
      expect(http.lastCall, 'POST /admin/withdrawals/producers/p1');
      expect(http.last.data, {'amount': 5000});
      await repository.updateAccount(
        'p1',
        const PayoutAccountModel(method: 'mtn_ci', phone: '+225 07.00-00 01 01', name: ''),
      );
      expect(http.lastCall, 'PUT /admin/withdrawals/producers/p1/payout-account');
      expect(http.last.data, {'paymentMethod': 'mtn_ci', 'phone': '+2250700000101'});
    });

    test('envoi échoué malgré un HTTP 200', () async {
      http.body =
          '{"hasError":false,"item":{"id":"w1","producer_id":"p1","status":"approved",'
          '"send_error":{"code":"E1","message":"Solde marchand insuffisant","retryable":false}}}';
      expect((await repository.approve('w1')).getOrThrow().sendError, 'Solde marchand insuffisant');
    });

    test('soldes', () async {
      http.body =
          '{"hasError":false,"item":{"credited":9,"reserved":1,"withdrawn":2,"available":6,"min_withdrawal":5,'
          '"currency":"XOF","payout_account":null}}';
      final balance = (await repository.getProducerBalance('p1')).getOrThrow();
      expect((balance.available, balance.account, balance.canWithdraw), (6, null, false));
    });
  });

  test('solde fournisseur : formats xPaye, PaiementPro et inconnu', () {
    String? read(Object? raw) => ProviderBalanceModel.fromJson({'provider': 'x', 'balance': raw}).balance;
    expect(
      read([
        {'currency': 'XOF', 'available': 1200, 'pending': 0},
      ]),
      '1200 XOF',
    );
    expect(read({'code': '0', 'balance': '900'}), '900');
    expect(read({'code': '0'}), isNull);
    expect(read(null), isNull);
  });

  test('actions permises par statut', () {
    List<bool> flags(WithdrawalModel w) => [w.canReview, w.canSend, w.canRefresh, w.canResolve, w.canCancel];
    expect(flags(_w(WithdrawalStatus.requested)), [true, false, false, false, false]);
    expect(flags(_w(WithdrawalStatus.approved)), [false, true, false, true, true]);
    // Issue inconnue : l'API interdit l'annulation.
    expect(flags(_w(WithdrawalStatus.approved, uncertain: true)), [false, true, false, true, false]);
    expect(flags(_w(WithdrawalStatus.processing, payoutId: 'x')), [false, false, true, true, false]);
    for (final s in ['succeeded', 'failed', 'rejected', 'cancelled', 'nouveau_statut']) {
      expect(flags(_w(WithdrawalStatus.fromApi(s))), everyElement(isFalse), reason: s);
    }
  });

  test('téléphone au format international', () {
    expect(PayoutAccountModel.isValidPhone('+225 07 00 00 01 01'), isTrue);
    for (final bad in ['', '+225', '0700000101', '+22507abc']) {
      expect(PayoutAccountModel.isValidPhone(bad), isFalse, reason: bad);
    }
  });

  group('WithdrawalsScreen', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(
        repository.getProviderBalance,
      ).thenAnswer((_) async => const Right(ProviderBalanceModel(provider: 'xpaye', balance: '1200 XOF')));
      when(() => repository.getProducerBalance(any())).thenAnswer((_) async => const Right(_balance));
    });

    Future<void> pump(
      WidgetTester tester,
      WithdrawalModel w, {
      bool canManage = true,
      Size size = const Size(1300, 1400),
    }) async {
      when(
        () => repository.getAll(
          page: any(named: 'page'),
          status: any(named: 'status'),
          producerId: any(named: 'producerId'),
        ),
      ).thenAnswer((_) async => Right(Paginated(items: [w])));
      when(() => repository.getById('w1')).thenAnswer((_) async => Right(w));
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            withdrawalsRepositoryProvider.overrideWithValue(repository),
            canManageFinanceProvider.overrideWithValue(canManage),
            producerRevenuesProvider.overrideWith(
              (_) async => const [ProducerRevenueModel(producerId: 'p1', producerName: 'Studio A')],
            ),
          ],
          child: MaterialApp(
            theme: ThemeData(extensions: AppTheme.light.extensions.values),
            locale: const Locale('fr'),
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: WithdrawalsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openDetails(WidgetTester tester) => tap(tester, find.text('Studio A').first);

    Finder field(String label) => find.widgetWithText(TextFormField, label);

    testWidgets("valider : confirmation avant l'envoi, échec d'envoi annoncé comme un échec", (tester) async {
      when(
        () => repository.approve('w1'),
      ).thenAnswer((_) async => Right(_w(WithdrawalStatus.approved, sendError: 'Compte vide')));
      await pump(tester, _w(WithdrawalStatus.requested));
      await openDetails(tester);
      await tap(tester, find.text('Valider et envoyer'));
      expect(find.textContaining('Wave +2250700000101'), findsOneWidget);
      verifyNever(() => repository.approve(any()));
      await tap(tester, find.text('Valider et envoyer').last);
      verify(() => repository.approve('w1')).called(1);
      expect(find.text("Le transfert n'a pas abouti : Compte vide"), findsOneWidget);
    });

    testWidgets('refuser : motif obligatoire', (tester) async {
      when(() => repository.reject(any(), any())).thenAnswer((_) async => Right(_w(WithdrawalStatus.rejected)));
      await pump(tester, _w(WithdrawalStatus.requested));
      await openDetails(tester);
      await tap(tester, find.text('Refuser'));
      await tap(tester, find.text('Refuser').last);
      verifyNever(() => repository.reject(any(), any()));
      await tester.enterText(field('Motif du refus'), 'Compte erroné');
      await tap(tester, find.text('Refuser').last);
      verify(() => repository.reject('w1', 'Compte erroné')).called(1);
    });

    testWidgets('issue inconnue : alerte, pas d’annulation, résolution sans choix par défaut', (tester) async {
      await pump(tester, _w(WithdrawalStatus.approved, uncertain: true));
      await openDetails(tester);
      expect(find.textContaining("l'argent est peut-être parti"), findsOneWidget);
      expect(find.text('Annuler le retrait'), findsNothing);
      await tap(tester, find.text('Résoudre manuellement'));
      await tester.enterText(field('Ce qui a été vérifié'), 'Vu chez xPaye');
      await tap(tester, find.text('Confirmer'));
      expect(find.text('Champ obligatoire'), findsOneWidget);
    });

    testWidgets('analyste : consultation seule', (tester) async {
      await pump(tester, _w(WithdrawalStatus.requested), canManage: false);
      expect(find.text('Reversement direct'), findsNothing);
      verifyNever(repository.getProviderBalance);
      await openDetails(tester);
      expect(find.byType(WithdrawalDetailsDialog), findsOneWidget);
      expect(find.text('Valider et envoyer'), findsNothing);
      expect(find.text('Refuser'), findsNothing);
    });

    Future<void> fillDirect(WidgetTester tester, String amount) async {
      await tap(tester, find.text('Reversement direct'));
      await tap(
        tester,
        find.descendant(of: find.byType(DirectWithdrawalDialog), matching: find.text('Producteur')).first,
      );
      await tap(tester, find.text('Studio A').last);
      await tester.enterText(field('Montant (XOF)'), amount);
      await tap(tester, find.text('Envoyer'));
    }

    testWidgets('reversement direct : solde respecté puis confirmation', (tester) async {
      when(
        () => repository.create(
          any(),
          amount: any(named: 'amount'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => Right(_w(WithdrawalStatus.processing)));
      await pump(tester, _w(WithdrawalStatus.succeeded));
      await fillDirect(tester, '20001');
      expect(find.text("Envoyer l'argent ?"), findsNothing);
      await tester.enterText(field('Montant (XOF)'), '20000');
      await tap(tester, find.text('Envoyer'));
      await tap(tester, find.text('Envoyer').last);
      verify(() => repository.create('p1', amount: 20000, note: '')).called(1);
      expect(find.byType(DirectWithdrawalDialog), findsNothing);
    });

    testWidgets('reversement direct : réponse perdue, alerte contre le double paiement', (tester) async {
      when(
        () => repository.create(
          any(),
          amount: any(named: 'amount'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      await pump(tester, _w(WithdrawalStatus.succeeded));
      await fillDirect(tester, '5000');
      await tap(tester, find.text('Envoyer').last);
      expect(find.text('Réponse du serveur non reçue'), findsOneWidget);
      expect(find.byType(DirectWithdrawalDialog), findsNothing);
      // La liste est relue même après l'échec.
      verify(() => repository.getAll()).called(2);
    });

    testWidgets('mobile sans débordement', (tester) async {
      await pump(tester, _w(WithdrawalStatus.approved, uncertain: true), size: const Size(400, 1400));
      await openDetails(tester);
      expect(tester.takeException(), isNull);
    });
  });

  test('controller : pas de second envoi pendant le premier', () async {
    final repository = _MockRepository();
    when(() => repository.approve(any())).thenAnswer((_) async {
      await Future<void>.delayed(Duration.zero);
      return Right(_w(WithdrawalStatus.processing));
    });
    final container = createContainer(overrides: [withdrawalsRepositoryProvider.overrideWithValue(repository)])
      ..listen(withdrawalsControllerProvider, (_, _) {});
    final controller = container.read(withdrawalsControllerProvider.notifier);
    await Future.wait([controller.approve('w1'), controller.approve('w1')]);
    verify(() => repository.approve('w1')).called(1);
  });
}
