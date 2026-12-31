import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_labels.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements ContentApi {}

class _MockRepository extends Mock implements ContentsRepository {}

const _body = CreateContentModel(producerId: 'p', title: 'Film', type: 'movie');

void main() {
  setUpAll(() {
    registerFallbackValue(_body);
    registerFallbackValue(const VideoMarkersModel());
  });

  group('ContentsRepository', () {
    late _MockApi api;
    late ContentsRepository repository;

    setUp(() {
      api = _MockApi();
      repository = ContentsRepository(api);
    });

    test('initiateVideoUpload → ticket', () async {
      when(() => api.initiateVideoUpload(any(), any(), any())).thenAnswer(
        (_) async => const DataResponse(
          item: UploadTicketModel(videoId: 'v', uploadUrl: 'https://upload'),
        ),
      );
      final ticket = (await repository.initiateVideoUpload(
        'c',
        segment: 'trailers',
        fileName: 'a.mp4',
        title: ' BA ',
      )).getOrThrow();
      expect(ticket.videoId, 'v');
      final body =
          verify(() => api.initiateVideoUpload('c', 'trailers', captureAny())).captured.single as Map<String, dynamic>;
      expect(body, {'originalFilename': 'a.mp4', 'title': 'BA'});
    });

    test('getById sans item → ServerFailure', () async {
      when(() => api.getContent(any())).thenAnswer((_) async => const DataResponse<AdminContentModel>());
      expect((await repository.getById('c')).getLeft().toNullable(), isA<ServerFailure>());
    });

    test('publish hasError → ServerFailure', () async {
      when(() => api.publishContent(any(), any())).thenAnswer((_) async => backendError('Vidéo manquante'));
      expect((await repository.publish('c')).getLeft().toNullable()?.message, 'Vidéo manquante');
    });

    test('publish programmé → publishAt en UTC ; immédiat → corps vide', () async {
      when(() => api.publishContent(any(), any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.publish('c', publishAt: DateTime.utc(2027, 1, 15, 20));
      await repository.publish('c');
      expect(verify(() => api.publishContent('c', captureAny())).captured, [
        {'publishAt': '2027-01-15T20:00:00.000Z'},
        <String, dynamic>{},
      ]);
    });

    test('setPrices → { prices: [{ zone, amount }] }', () async {
      when(() => api.setPrices(any(), any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.setPrices('c', const [ContentPriceModel(zone: 'africa', amount: 1500)]);
      expect(verify(() => api.setPrices('c', captureAny())).captured.single, {
        'prices': [
          {'zone': 'africa', 'amount': 1500},
        ],
      });
    });

    test('attachEpisodeVideo envoie la référence et la disponibilité', () async {
      when(() => api.attachEpisodeVideo(any(), any())).thenAnswer((_) async => const DataResponse<Object?>());
      await repository.attachEpisodeVideo(
        'c',
        seasonNumber: 1,
        episodeNumber: 2,
        title: ' Pilote ',
        video: const ExistingVideoRef.mux('asset'),
      );
      expect(verify(() => api.attachEpisodeVideo('c', captureAny())).captured.single, {
        'seasonNumber': 1,
        'episodeNumber': 2,
        'title': 'Pilote',
        'availableAt': null,
        'muxAssetId': 'asset',
      });
    });

    test('getAll exception Dio → NetworkFailure', () async {
      when(
        () => api.getContents(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          search: any(named: 'search'),
          status: any(named: 'status'),
          type: any(named: 'type'),
        ),
      ).thenThrow(networkError());
      expect((await repository.getAll()).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  group('ContentsController', () {
    test('create renvoie le contenu créé', () async {
      final repository = _MockRepository();
      when(() => repository.create(any())).thenAnswer((_) async => const Right(AdminContentModel(id: 'new')));
      final container = createContainer(overrides: [contentsRepositoryProvider.overrideWithValue(repository)]);
      container.listen(contentsControllerProvider, (_, _) {});

      final created = await container.read(contentsControllerProvider.notifier).create(_body);

      expect(created?.id, 'new');
    });

    test('archive en erreur → false + AsyncError', () async {
      final repository = _MockRepository();
      when(() => repository.archive(any())).thenAnswer((_) async => const Left(ServerFailure('KO')));
      final container = createContainer(overrides: [contentsRepositoryProvider.overrideWithValue(repository)]);
      final sub = container.listen(contentsControllerProvider, (_, _) {});

      final ok = await container.read(contentsControllerProvider.notifier).archive('c');

      expect(ok, isFalse);
      expect(sub.read().hasError, isTrue);
    });
  });

  group('ContentsController.savePrices', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(() => repository.setPrices(any(), any())).thenAnswer((_) async => const Right(unit));
      when(() => repository.removePrices(any(), any())).thenAnswer((_) async => const Right(unit));
      when(() => repository.getPrices(any())).thenAnswer((_) async => const Right([]));
    });

    test('zones vidées seulement → aucun PUT', () async {
      final container = createContainer(overrides: [contentsRepositoryProvider.overrideWithValue(repository)]);
      container.listen(contentsControllerProvider, (_, _) {});

      final ok = await container
          .read(contentsControllerProvider.notifier)
          .savePrices('c', removedZones: ['international']);

      expect(ok, isTrue);
      verify(() => repository.removePrices('c', ['international'])).called(1);
      verifyNever(() => repository.setPrices(any(), any()));
    });

    test('échec du retrait → false, mais les prix sont relus', () async {
      when(() => repository.removePrices(any(), any())).thenAnswer((_) async => const Left(NetworkFailure()));
      final container = createContainer(overrides: [contentsRepositoryProvider.overrideWithValue(repository)]);
      container
        ..listen(contentsControllerProvider, (_, _) {})
        ..listen(contentPricesProvider('c'), (_, _) {});
      await container.read(contentPricesProvider('c').future);

      final ok = await container
          .read(contentsControllerProvider.notifier)
          .savePrices(
            'c',
            prices: const [ContentPriceModel(zone: 'africa', amount: 1)],
            removedZones: ['international'],
          );
      await container.read(contentPricesProvider('c').future);

      expect(ok, isFalse);
      verify(() => repository.getPrices('c')).called(2);
    });
  });

  group('MuxAssetsNotifier.loadMore', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(() => repository.getMuxAssets()).thenAnswer(
        (_) async => const Right(
          Paginated(
            items: [MuxAssetModel(assetId: 'a')],
            pagination: Pagination(nextCursor: 'n'),
          ),
        ),
      );
    });

    test('ajoute la page suivante', () async {
      when(
        () => repository.getMuxAssets(cursor: 'n'),
      ).thenAnswer((_) async => const Right(Paginated(items: [MuxAssetModel(assetId: 'b')])));
      final container = createContainer(overrides: [contentsRepositoryProvider.overrideWithValue(repository)]);
      final sub = container.listen(muxAssetsProvider, (_, _) {});
      await container.read(muxAssetsProvider.future);

      expect(await container.read(muxAssetsProvider.notifier).loadMore(), isNull);

      expect(sub.read().requireValue.items.map((a) => a.assetId), ['a', 'b']);
      expect(sub.read().requireValue.hasMore, isFalse);
    });

    test('erreur → liste conservée', () async {
      when(() => repository.getMuxAssets(cursor: 'n')).thenAnswer((_) async => const Left(NetworkFailure()));
      final container = createContainer(overrides: [contentsRepositoryProvider.overrideWithValue(repository)]);
      final sub = container.listen(muxAssetsProvider, (_, _) {});
      await container.read(muxAssetsProvider.future);

      expect(await container.read(muxAssetsProvider.notifier).loadMore(), isA<NetworkFailure>());

      expect(sub.read().requireValue.items, hasLength(1));
      expect(sub.read().requireValue.hasMore, isTrue);
    });
  });

  test('isGlobal: false est transmis (sinon l’API retient « partout »)', () {
    const body = CreateContentModel(producerId: 'p', title: 'Film', type: 'movie', isGlobal: false);
    expect(Map.fromEntries(body.toFormData().fields)['isGlobal'], 'false');
  });

  test('CreateContentModel.toFormData crée un nouveau FormData à chaque appel', () {
    expect(identical(_body.toFormData(), _body.toFormData()), isFalse);
  });

  test('les classifications proposées sont celles de l’enum du backend', () {
    expect(ContentOptions.maturities, ['all', '7+', '13+', '16+', '18+']);
  });
}
