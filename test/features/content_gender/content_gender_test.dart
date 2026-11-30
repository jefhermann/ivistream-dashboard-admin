import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/data.dart';

import '../../helpers/helpers.dart';

class _MockApi extends Mock implements ContentGenderApi {}

class _MockRepository extends Mock implements ContentGenderRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const GenreModel()));

  group('ContentGenderRepository', () {
    late _MockApi api;
    late ContentGenderRepository repository;

    setUp(() {
      api = _MockApi();
      repository = ContentGenderRepository(api);
    });

    test('getAll succès', () async {
      when(() => api.getGenres(any(), any(), any())).thenAnswer(
        (_) async => const DataResponse(
          items: [GenreModel(id: '1', name: 'Drame')],
        ),
      );
      expect((await repository.getAll()).getOrThrow().items.single.name, 'Drame');
    });

    test('create hasError → ServerFailure', () async {
      when(() => api.createGenre(any())).thenAnswer((_) async => backendError('Existe déjà'));
      expect((await repository.create(const GenreModel(name: 'Drame'))).getLeft().toNullable()?.message, 'Existe déjà');
    });

    test('update exception Dio → Failure', () async {
      when(() => api.updateGenre(any(), any())).thenThrow(httpError(500));
      expect((await repository.update('1', const GenreModel())).getLeft().toNullable(), isA<ServerFailure>());
    });
  });

  test('ContentGenderController.create envoie le nom trimé', () async {
    final repository = _MockRepository();
    when(() => repository.create(any())).thenAnswer((_) async => const Right(unit));
    final container = createContainer(overrides: [contentGenderRepositoryProvider.overrideWithValue(repository)]);
    container.listen(contentGenderControllerProvider, (_, _) {});

    await container.read(contentGenderControllerProvider.notifier).create('  Action ');

    final sent = verify(() => repository.create(captureAny())).captured.single as GenreModel;
    expect(sent.name, 'Action');
  });
}
