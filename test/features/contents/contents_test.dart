import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements ContentApi {}

class _MockRepository extends Mock implements ContentsRepository {}

const _body = CreateContentModel(producerId: 'p', title: 'Film', type: 'movie');

void main() {
  setUpAll(() => registerFallbackValue(_body));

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
      when(() => api.publishContent(any())).thenAnswer((_) async => backendError('Vidéo manquante'));
      expect((await repository.publish('c')).getLeft().toNullable()?.message, 'Vidéo manquante');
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

  test('CreateContentModel.toFormData crée un nouveau FormData à chaque appel', () {
    expect(identical(_body.toFormData(), _body.toFormData()), isFalse);
  });
}
