import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/featured.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

class _MockRepository extends Mock implements ContentsRepository {}

class _MockFeatured extends Mock implements FeaturedRepository {}

const _content = AdminContentModel(
  id: 'c',
  title: 'Série',
  type: 'series',
  isGlobal: false,
  seasons: [
    SeasonModel(
      episodes: [EpisodeModel(id: 'e1', videoId: 'v1')],
    ),
  ],
);

void main() {
  late _MockRepository repository;

  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    registerFallbackValue(const VideoMarkersModel());
    registerFallbackValue(const <ContentPriceModel>[]);
    registerFallbackValue(const ExistingVideoRef.library('v'));
  });

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.getAvailability(any()),
    ).thenAnswer((_) async => const Right([ContentAvailabilityModel(countryCode: 'CI', name: 'Côte d’Ivoire')]));
    when(
      () => repository.getPrices(any()),
    ).thenAnswer((_) async => const Right([ContentPriceModel(zone: 'international', amount: 2500)]));
    when(() => repository.getSeasons(any())).thenAnswer(
      (_) async => const Right([
        SeasonModel(
          id: 's1',
          number: 1,
          episodes: [
            EpisodeModel(id: 'e1', number: 1, title: 'Pilote', videoStatus: 'ready'),
            EpisodeModel(id: 'e2', number: 2, title: 'Suite'),
          ],
        ),
      ]),
    );
    when(
      () => repository.getVideoStatus(any()),
    ).thenAnswer((_) async => const Right(VideoStatusModel(status: 'ready', durationSeconds: 600)));
    when(() => repository.updateMarkers(any(), any())).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.getVideoLibrary(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
        search: any(named: 'search'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        Paginated(
          items: [LibraryVideoModel(id: 'v9', title: 'Rushs')],
        ),
      ),
    );
    when(
      () => repository.attachEpisodeVideo(
        any(),
        seasonNumber: any(named: 'seasonNumber'),
        episodeNumber: any(named: 'episodeNumber'),
        title: any(named: 'title'),
        video: any(named: 'video'),
        description: any(named: 'description'),
        availableAt: any(named: 'availableAt'),
      ),
    ).thenAnswer((_) async => const Right(unit));
  });

  Future<void> pump(WidgetTester tester, Widget child, {Size size = const Size(1100, 1400)}) async {
    // `view` (et pas `setSurfaceSize`) pour que MediaQuery voie la vraie largeur.
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final featured = _MockFeatured();
    when(() => featured.getAll(state: any(named: 'state'))).thenAnswer(
      (_) async => const Right([
        FeaturedModel(
          id: 'f',
          state: 'active',
          isPinned: true,
          content: AdminContentModel(id: 'c', title: 'Film'),
        ),
      ]),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          contentsRepositoryProvider.overrideWithValue(repository),
          featuredRepositoryProvider.overrideWithValue(featured),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: AppTheme.light.extensions.values),
          locale: const Locale('fr'),
          // Comme dans `App` : la liste générée par gen-l10n dépend de la version de Flutter.
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const sections = SingleChildScrollView(
    child: Column(
      children: [
        ContentAvailabilitySection(content: _content),
        ContentPricesSection(content: _content),
        ContentSeasonsSection(content: _content),
      ],
    ),
  );

  testWidgets('pays et prix par zone affichés', (tester) async {
    final n = AmountUtil.format(2500);
    await pump(tester, sections);
    expect(find.text('Côte d’Ivoire'), findsOneWidget);
    expect(find.text('$n XOF'), findsOneWidget);
    expect(find.text('Aucun prix de location défini'), findsOneWidget);
    // Sans prix propre, la saison reprend celui de la série.
    expect(find.text('$n XOF (par défaut)'), findsOneWidget);
  });

  testWidgets('prix d’une saison : distinct du prix par défaut, 0 refusé, retrait ciblé', (tester) async {
    when(() => repository.getPrices(any())).thenAnswer(
      (_) async => const Right([
        ContentPriceModel(zone: 'africa', amount: 300, seasonId: 's1'),
        ContentPriceModel(zone: 'africa', amount: 500),
        ContentPriceModel(zone: 'international', amount: 4, currency: 'USD', seasonId: 's1'),
      ]),
    );
    when(() => repository.setPrices(any(), any())).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.removePrices(any(), any(), seasonId: any(named: 'seasonId')),
    ).thenAnswer((_) async => const Right(unit));
    await pump(tester, sections);
    expect(find.text('500 XOF'), findsOneWidget);
    expect(find.text('300 XOF · 4 USD'), findsOneWidget);

    await tester.tap(find.byTooltip('Prix de la saison 1'));
    await tester.pumpAndSettle();
    // L'ancien prix en USD est rappelé, mais pas repris comme montant en XOF.
    expect(tester.widget<TextFormField>(find.byType(TextFormField).at(1)).controller?.text, isEmpty);
    for (final invalid in ['0', '2,5']) {
      await tester.enterText(find.byType(TextFormField).at(0), invalid);
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      verifyNever(() => repository.setPrices(any(), any()));
    }

    await tester.enterText(find.byType(TextFormField).at(0), '350');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final sent = verify(() => repository.setPrices('c', captureAny())).captured.single as List<ContentPriceModel>;
    expect(sent.map((p) => (p.zone, p.amount, p.seasonId)), [('africa', 350, 's1')]);
    verify(() => repository.removePrices('c', ['international'], seasonId: 's1')).called(1);
  });

  testWidgets('épisode sans vidéo : rattacher une vidéo existante', (tester) async {
    await pump(tester, sections);
    await tester.tap(find.widgetWithText(ExpansionTile, 'Saison 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajouter la vidéo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vidéo existante'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Utiliser'));
    await tester.tap(find.text('Utiliser'));
    await tester.pumpAndSettle();

    final ref =
        verify(
              () => repository.attachEpisodeVideo(
                'c',
                seasonNumber: 1,
                episodeNumber: 2,
                title: 'Suite',
                video: captureAny(named: 'video'),
                description: any(named: 'description'),
              ),
            ).captured.single
            as ExistingVideoRef;
    expect(ref.videoId, 'v9');
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('marqueurs : intro incomplète refusée, puis enregistrée', (tester) async {
    await pump(tester, sections);
    await tester.tap(find.widgetWithText(ExpansionTile, 'Saison 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Marqueurs de lecture'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '0:10');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    verifyNever(() => repository.updateMarkers(any(), any()));

    await tester.enterText(find.byType(TextFormField).at(1), '1:05');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final markers = verify(() => repository.updateMarkers('v1', captureAny())).captured.single as VideoMarkersModel;
    expect((markers.introStart, markers.introEnd, markers.creditsStart), (10, 65, null));
  });

  testWidgets('programmer sans date est refusé', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) =>
            TextButton(onPressed: () => showPublishDialog(context, _content), child: const Text('go')),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Programmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Programmer').last);
    await tester.pumpAndSettle();
    expect(find.text('Choisissez une date future'), findsOneWidget);
  });

  testWidgets('écran « À la une » et son formulaire', (tester) async {
    await pump(tester, const FeaturedScreen());
    await tester.tap(find.text('Film'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier la mise en avant'), findsOneWidget);
    expect(find.text('Imposé à tous les profils'), findsOneWidget);
  });

  testWidgets('mobile : sections sans débordement', (tester) async {
    await pump(tester, sections, size: const Size(400, 1400));
    await tester.tap(find.widgetWithText(ExpansionTile, 'Saison 1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
