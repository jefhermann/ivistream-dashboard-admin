import 'package:flutter_test/flutter_test.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';

import '../../helpers/fake_http.dart';

/// Contrat HTTP des endpoints contenus, tel que décrit par la doc API.
void main() {
  late FakeHttpAdapter http;
  late ContentsRepository repository;

  setUp(() {
    http = FakeHttpAdapter();
    repository = ContentsRepository(ContentApi(fakeDio(http)));
  });

  final date = DateTime.utc(2027, 1, 15, 20);
  const iso = '2027-01-15T20:00:00.000Z';

  final cases = <String, (Future<Result<Object?>> Function(), Object?)>{
    'PATCH /admin/contents/c/publish': (() => repository.publish('c', publishAt: date), {'publishAt': iso}),
    'DELETE /admin/contents/c/schedule': (() => repository.cancelSchedule('c'), null),
    'PATCH /admin/contents/c/archive': (() => repository.archive('c'), null),
    'GET /admin/contents/c/prices': (() => repository.getPrices('c'), null),
    'DELETE /admin/contents/c/prices': (
      () => repository.removePrices('c', ['africa']),
      {
        'zones': ['africa'],
      },
    ),
    'PUT /admin/contents/c/prices': (
      () => repository.setPrices('c', const [
        ContentPriceModel(zone: 'africa', amount: 500),
        ContentPriceModel(zone: 'africa', amount: 300, seasonId: 's'),
      ]),
      {
        'prices': [
          {'zone': 'africa', 'amount': 500},
          {'zone': 'africa', 'amount': 300, 'seasonId': 's'},
        ],
      },
    ),
    'GET /admin/contents/c/availability': (() => repository.getAvailability('c'), null),
    'POST /admin/contents/c/availability': (
      () => repository.addAvailability('c', ['CI', 'SN']),
      {
        'countryCodes': ['CI', 'SN'],
      },
    ),
    'DELETE /admin/contents/c/availability': (
      () => repository.removeAvailability('c', ['CI']),
      {
        'countryCodes': ['CI'],
      },
    ),
    'PATCH /admin/contents/seasons/s': (() => repository.updateSeason('s', {'title': 'T'}), {'title': 'T'}),
    'POST /admin/contents/seasons/s/episodes': (
      () => repository.createEpisode('s', number: 3, title: ' Fin ', description: ' ', availableAt: date),
      {'number': 3, 'title': 'Fin', 'availableAt': iso},
    ),
    'PATCH /admin/contents/episodes/e': (
      () => repository.updateEpisode('e', {'availableAt': null}),
      {'availableAt': null},
    ),
    'POST /admin/contents/c/videos/trailers/attach': (
      () => repository.attachVideo('c', segment: 'trailers', video: const ExistingVideoRef.library('v')),
      {'videoId': 'v'},
    ),
    'POST /admin/contents/mux/assets/a/import': (() => repository.importMuxAsset('a'), null),
    'PATCH /admin/contents/videos/v/markers': (
      () => repository.updateMarkers('v', const VideoMarkersModel(introStart: 5, introEnd: 60)),
      {'introStartSeconds': 5, 'introEndSeconds': 60, 'creditsStartSeconds': null},
    ),
  };

  for (final MapEntry(key: call, value: (run, body)) in cases.entries) {
    test(call, () async {
      expect((await run()).isRight(), isTrue);
      expect(http.lastCall, call);
      if (body != null) expect(http.last.data, body);
    });
  }

  test('bibliothèque : recherche + pagination, titres des contenus liés', () async {
    http.body = '''
      {"hasError":false,"items":[{"id":"v","title":"Rushs","durationSeconds":95,
       "usedBy":[{"type":"content","title":"Film"},{"type":"episode","title":"Pilote"}]}],
       "pagination":{"page":2,"limit":8,"total":9,"totalPages":2}}''';
    final page = (await repository.getVideoLibrary(page: 2, limit: 8, search: 'ru')).getOrThrow();
    expect(http.last.uri.path, '/admin/contents/videos/library');
    expect(http.last.uri.queryParameters, {'page': '2', 'limit': '8', 'search': 'ru'});
    expect(page.items.single.usedBy, ['Film', 'Pilote']);
    expect(page.pagination.totalPages, 2);
  });

  test('assets Mux : curseur envoyé et curseur suivant lu', () async {
    http.body = '''
      {"hasError":false,"items":[{"assetId":"a","status":"ready","videoId":null}],
       "pagination":{"nextCursor":"n2"}}''';
    final page = (await repository.getMuxAssets(cursor: 'n1')).getOrThrow();
    expect(http.last.uri.queryParameters['cursor'], 'n1');
    expect(page.pagination.nextCursor, 'n2');
    expect((page.items.single.isReady, page.items.single.isImported), (true, false));
  });

  test('retrait du prix d’une saison : seasonId transmis', () async {
    await repository.removePrices('c', ['africa'], seasonId: 's');
    expect(http.last.data, {
      'zones': ['africa'],
      'seasonId': 's',
    });
  });

  test('prix : montant numérique ou texte', () async {
    http.body = '''
      {"hasError":false,"items":[{"zone":"africa","price_amount":1500,"currency":"XOF"},
       {"zone":"international","price_amount":"2.50","currency":"USD"}]}''';
    final prices = (await repository.getPrices('c')).getOrThrow();
    expect(prices.map((p) => p.amount), [1500, 2.5]);
  });

  test('détail : is_global, statut programmé et id vidéo des épisodes', () async {
    http.body = '''
      {"hasError":false,"item":{"id":"c","status":"scheduled","is_global":false,
       "seasons":[{"id":"s","episodes":[{"id":"e","video_id":"v"}]}]}}''';
    final content = (await repository.getById('c')).getOrThrow();
    expect((content.isGlobal, content.isScheduled), (false, true));
    expect(content.seasons!.single.episodes!.single.videoId, 'v');
  });
}
