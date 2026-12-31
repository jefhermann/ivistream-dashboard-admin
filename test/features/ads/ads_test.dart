import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/ads.dart';
import 'package:ivistream_dashboard_admin/src/features/country/country.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/helpers.dart';

class _MockRepository extends Mock implements AdsRepository {}

class _MockCountries extends Mock implements CountryRepository {}

const _body = AdCampaignRequestModel(
  advertiserName: 'Orange',
  title: 'Fibre',
  videoUrl: 'https://cdn.test/a.mp4',
  durationSeconds: 30,
  isActive: true,
);

const _campaign = AdCampaignModel(
  id: 'a',
  advertiserName: 'Orange',
  title: 'Fibre',
  videoUrl: 'https://cdn.test/a.mp4',
  durationSeconds: 30,
  targetCountries: ['CI'],
  cpmAmount: 1500,
  isActive: true,
  isLive: true,
  impressions: 12,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    registerFallbackValue(_body);
  });

  group('AdsRepository (contrat HTTP)', () {
    late FakeHttpAdapter http;
    late AdsRepository repository;

    setUp(() {
      http = FakeHttpAdapter();
      repository = AdsRepository(AdsApi(fakeDio(http)));
    });

    test('liste filtrée et paginée, statistiques lues', () async {
      http.body = '''
        {"hasError":false,"items":[{"id":"a","title":"Fibre","advertiser_name":"Orange","is_live":true,
         "target_countries":["CI"],"cpm_amount":1500,"weight":2,
         "stats":{"impressions":10,"skipped":3,"estimated_revenue":15.5}}],
         "pagination":{"page":2,"limit":20,"total":21,"totalPages":2}}''';
      final page = (await repository.getAll(active: true, page: 2)).getOrThrow();
      expect(http.last.uri.path, '/admin/ad-campaigns');
      expect(http.last.uri.queryParameters, {'active': 'true', 'page': '2', 'limit': '20'});
      final c = page.items.single;
      expect((c.isLive, c.targetCountries.single, c.weight), (true, 'CI', 2));
      expect((c.impressions, c.skipped, c.estimatedRevenue), (10, 3, 15.5));
      expect(page.pagination.totalPages, 2);
    });

    test('création et modification : champs vides envoyés à null', () async {
      await repository.create(_body);
      expect(http.lastCall, 'POST /admin/ad-campaigns');
      await repository.update('a', _body);
      expect(http.lastCall, 'PATCH /admin/ad-campaigns/a');
      expect(http.last.data, {
        'advertiserName': 'Orange',
        'title': 'Fibre',
        'videoUrl': 'https://cdn.test/a.mp4',
        'durationSeconds': 30,
        'targetCountries': <String>[],
        'cpmAmount': null,
        'startsAt': null,
        'endsAt': null,
        'isActive': true,
        'skippableAfterSeconds': null,
        'clickUrl': null,
        'weight': 1,
      });
    });

    test('activation : seul isActive est envoyé', () async {
      await repository.setActive('a', isActive: false);
      expect(http.last.data, {'isActive': false});
    });

    test('suppression : distingue supprimée et désactivée', () async {
      http.body = '{"hasError":false,"item":{"id":"a","deleted":true,"deactivated":false}}';
      expect((await repository.delete('a')).getOrThrow(), isTrue);
      expect(http.lastCall, 'DELETE /admin/ad-campaigns/a');
      http.body = '{"hasError":false,"item":{"id":"a","deleted":false,"deactivated":true}}';
      expect((await repository.delete('a')).getOrThrow(), isFalse);
    });
  });

  test('AdsController.delete en erreur → null + AsyncError', () async {
    final repository = _MockRepository();
    when(() => repository.delete(any())).thenAnswer((_) async => const Left(NetworkFailure()));
    final container = createContainer(overrides: [adsRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(adsControllerProvider, (_, _) {});

    expect(await container.read(adsControllerProvider.notifier).delete('a'), isNull);
    expect(sub.read().error, isA<NetworkFailure>());
  });

  group('AdsScreen', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(
        () => repository.getAll(
          active: any(named: 'active'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const Right(Paginated(items: [_campaign])));
      when(() => repository.update(any(), any())).thenAnswer((_) async => const Right(unit));
    });

    Future<void> pump(WidgetTester tester, {required bool canManage, Size size = const Size(1300, 1600)}) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final countries = _MockCountries();
      when(
        () => countries.getAll(
          search: any(named: 'search'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          Paginated(
            items: [CountryModel(code: 'SN', name: 'Sénégal')],
          ),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            adsRepositoryProvider.overrideWithValue(repository),
            countryRepositoryProvider.overrideWithValue(countries),
            canManageAdsProvider.overrideWithValue(canManage),
          ],
          child: MaterialApp(
            theme: ThemeData(extensions: AppTheme.light.extensions.values),
            locale: const Locale('fr'),
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: AdsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('modification : valeurs invalides refusées, ciblage conservé', (tester) async {
      await pump(tester, canManage: true);
      expect(find.text('En diffusion'), findsOneWidget);
      await tester.tap(find.text('Fibre'));
      await tester.pumpAndSettle();

      Finder field(String label) => find.widgetWithText(TextFormField, label);
      await tester.enterText(field('Passable après (secondes)'), '30');
      await tester.enterText(field('Lien « En savoir plus »'), 'ftp://x');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('Doit être inférieur à la durée'), findsOneWidget);
      expect(find.text('URL invalide'), findsOneWidget);
      verifyNever(() => repository.update(any(), any()));

      await tester.enterText(field('Passable après (secondes)'), '5');
      await tester.enterText(field('Lien « En savoir plus »'), 'https://orange.ci/fibre');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      final sent = verify(() => repository.update('a', captureAny())).captured.single as AdCampaignRequestModel;
      expect((sent.skippableAfterSeconds, sent.clickUrl), (5, 'https://orange.ci/fibre'));
      expect((sent.targetCountries.join(), sent.cpmAmount), ('CI', 1500));
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('lecture seule pour l’analyste', (tester) async {
      await pump(tester, canManage: false);
      expect(find.text('Nouvelle campagne'), findsNothing);
      expect(find.byType(Switch), findsNothing);
      await tester.tap(find.text('Fibre'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('mobile sans débordement', (tester) async {
      await pump(tester, canManage: true, size: const Size(400, 1400));
      expect(tester.takeException(), isNull);
    });
  });
}
