import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/plans.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/helpers.dart';

class _MockRepository extends Mock implements PlansRepository {}

const _body = PlanRequestModel(name: 'Premium', maxQuality: '1080p', maxProfiles: 2, maxScreens: 2);

const _trial = PlanModel(id: 't', name: 'Essai gratuit', type: 'trial', isTrial: true, maxQuality: '480p');
const _subscribed = PlanModel(
  id: 's',
  name: 'Premium Mois',
  type: 'premium',
  priceAmount: 3000,
  isActive: true,
  activeSubscribers: 4,
  totalSubscriptions: 9,
);
const _euro = PlanModel(id: 'e', name: 'Premium Month', priceAmount: 8, currency: 'EUR', zone: 'international');

void main() {
  setUpAll(() => registerFallbackValue(_body));

  group('PlansRepository (contrat HTTP)', () {
    late FakeHttpAdapter http;
    late PlansRepository repository;

    setUp(() {
      http = FakeHttpAdapter();
      repository = PlansRepository(PlansApi(fakeDio(http)));
    });

    test('liste filtrée, abonnés lus', () async {
      http.body = '''
        {"hasError":false,"items":[{"id":"p","name":"Premium","type":"premium","interval":"monthly",
         "price_amount":3000,"currency":"XOF","zone":"africa","max_quality":"1080p","max_profiles":2,"max_screens":2,
         "offline_enabled":true,"is_active":true,"is_trial":false,
         "stats":{"active_subscribers":4,"total_subscriptions":9}}]}''';
      final plan = (await repository.getAll(zone: 'africa', active: true)).getOrThrow().single;
      expect(http.last.uri.path, '/admin/plans');
      expect(http.last.uri.queryParameters, {'zone': 'africa', 'active': 'true'});
      expect((plan.priceAmount, plan.activeSubscribers, plan.totalSubscriptions), (3000, 4, 9));
      expect((plan.isOfferLocked, plan.hasForeignCurrency), (true, false));
    });

    test('création', () async {
      await repository.create(_body);
      expect(http.lastCall, 'POST /admin/plans');
    });

    test('modification : les champs figés ne sont pas envoyés', () async {
      await repository.update('p', _body);
      expect(http.lastCall, 'PATCH /admin/plans/p');
      expect(http.last.data, {
        'name': 'Premium',
        'description': null,
        'maxQuality': '1080p',
        'maxProfiles': 2,
        'maxScreens': 2,
      });
    });

    test('mise en vente : seul isActive est envoyé', () async {
      await repository.setActive('p', isActive: false);
      expect(http.last.data, {'isActive': false});
    });

    test('suppression : distingue supprimé et retiré de la vente', () async {
      http.body = '{"hasError":false,"item":{"result":"deleted"}}';
      expect((await repository.delete('p')).getOrThrow(), isTrue);
      expect(http.lastCall, 'DELETE /admin/plans/p');
      http.body = '{"hasError":false,"item":{"result":"deactivated"}}';
      expect((await repository.delete('p')).getOrThrow(), isFalse);
    });
  });

  test('PlansController : doublon refusé → false + message du backend', () async {
    final repository = _MockRepository();
    when(
      () => repository.create(any()),
    ).thenAnswer((_) async => const Left(ServerFailure('Un plan actif existe déjà')));
    final container = createContainer(overrides: [plansRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(plansControllerProvider, (_, _) {});

    expect(await container.read(plansControllerProvider.notifier).create(_body), isFalse);
    expect(sub.read().error, isA<ServerFailure>().having((f) => f.message, 'message', 'Un plan actif existe déjà'));
  });

  group('PlansScreen', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(
        () => repository.getAll(
          zone: any(named: 'zone'),
          active: any(named: 'active'),
        ),
      ).thenAnswer((_) async => const Right([_trial, _subscribed, _euro]));
      when(() => repository.create(any())).thenAnswer((_) async => const Right(unit));
      when(() => repository.update(any(), any())).thenAnswer((_) async => const Right(unit));
    });

    Finder field(String label) => find.widgetWithText(TextFormField, label);

    PlanRequestModel sentUpdate(String id) =>
        verify(() => repository.update(id, captureAny())).captured.single as PlanRequestModel;

    Future<void> pump(WidgetTester tester, {bool canManage = true, Size size = const Size(1300, 1600)}) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            plansRepositoryProvider.overrideWithValue(repository),
            canManagePlansProvider.overrideWithValue(canManage),
          ],
          child: MaterialApp(
            theme: ThemeData(extensions: AppTheme.light.extensions.values),
            locale: const Locale('fr'),
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: PlansScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('création : prix obligatoire, entier et positif', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Nouveau plan'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Nom'), 'Premium Trimestre');
      for (final invalid in ['', '0', '2,5']) {
        await tester.enterText(field('Prix (XOF)'), invalid);
        await tester.tap(find.text('Créer'));
        await tester.pumpAndSettle();
      }
      verifyNever(() => repository.create(any()));

      await tester.enterText(field('Prix (XOF)'), '8000');
      await tester.tap(find.text('Créer'));
      await tester.pumpAndSettle();
      final sent = verify(() => repository.create(captureAny())).captured.single as PlanRequestModel;
      expect((sent.priceAmount, sent.type, sent.interval, sent.zone), (8000, 'basic', 'monthly', 'africa'));
      expect((sent.isActive, sent.offlineEnabled), (true, false));
    });

    testWidgets('essai : ni interrupteur ni suppression, offre et prix non envoyés', (tester) async {
      await pump(tester);
      // Trois plans, mais l'essai n'a ni vente ni suppression.
      expect(find.byType(Switch), findsNWidgets(2));
      expect(find.byTooltip('Supprimer'), findsNWidgets(2));
      await tester.tap(find.text('Essai gratuit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(sentUpdate('t').toJson().keys, ['name', 'description', 'maxQuality', 'maxProfiles', 'maxScreens']);
    });

    testWidgets('plan déjà souscrit : prix modifiable, offre figée', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Premium Mois'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Prix (XOF)'), '3500');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      final sent = sentUpdate('s');
      expect((sent.priceAmount, sent.type, sent.interval, sent.zone), (3500, null, null, null));
    });

    testWidgets('plan en EUR : signalé, prix non modifiable', (tester) async {
      await pump(tester);
      expect(find.byTooltip(RegExp('Prix en EUR')), findsOneWidget);
      await tester.tap(find.text('Premium Month'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextFormField>(field('Prix (EUR)')).enabled, isFalse);
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(sentUpdate('e').priceAmount, isNull);
    });

    testWidgets('lecture seule', (tester) async {
      await pump(tester, canManage: false);
      expect(find.text('Nouveau plan'), findsNothing);
      expect(find.byType(Switch), findsNothing);
      await tester.tap(find.text('Premium Mois'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('mobile sans débordement', (tester) async {
      await pump(tester, size: const Size(400, 1400));
      expect(tester.takeException(), isNull);
    });
  });
}
