import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/data.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/helpers.dart';

class _MockApi extends Mock implements FeaturedApi {}

class _MockRepository extends Mock implements FeaturedRepository {}

const _body = FeaturedRequestModel(position: 1, pinned: false);

void main() {
  setUpAll(() => registerFallbackValue(_body));

  group('FeaturedRepository', () {
    late _MockApi api;
    late FeaturedRepository repository;

    setUp(() {
      api = _MockApi();
      repository = FeaturedRepository(api);
    });

    test('getAll succès', () async {
      when(() => api.getFeatured(any())).thenAnswer((_) async => const DataResponse(items: [FeaturedModel(id: '1')]));
      expect((await repository.getAll()).getOrThrow(), hasLength(1));
    });

    test('create hasError → ServerFailure', () async {
      when(() => api.createFeatured(any())).thenAnswer((_) async => backendError('KO'));
      expect((await repository.create(_body)).getLeft().toNullable()?.message, 'KO');
    });

    test('delete exception Dio → NetworkFailure', () async {
      when(() => api.deleteFeatured(any())).thenThrow(networkError());
      expect((await repository.delete('1')).getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  test('FeaturedModel.fromJson lit le contenu joint', () {
    final model = FeaturedModel.fromJson(const {
      'id': 'f',
      'state': 'active',
      'position': 2,
      'is_pinned': true,
      'contents': {'id': 'c', 'title': 'Film'},
    });
    expect((model.position, model.isPinned, model.content?.title), (2, true, 'Film'));
  });

  test('FeaturedRequestModel : endsAt null est envoyé, startsAt null ne l’est pas', () {
    expect(_body.toJson(), {'endsAt': null, 'position': 1, 'pinned': false});
  });

  test('FeaturedController.delete en erreur → false + AsyncError', () async {
    final repository = _MockRepository();
    when(() => repository.delete(any())).thenAnswer((_) async => const Left(ServerFailure('KO')));
    final container = createContainer(overrides: [featuredRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(featuredControllerProvider, (_, _) {});

    expect(await container.read(featuredControllerProvider.notifier).delete('1'), isFalse);
    expect(sub.read().hasError, isTrue);
  });

  test('contrat HTTP : liste filtrée, création, modification, retrait', () async {
    final http = FakeHttpAdapter();
    final repository = FeaturedRepository(FeaturedApi(fakeDio(http)));

    await repository.getAll(state: 'expired');
    expect(http.last.uri.toString(), endsWith('/admin/featured?state=expired'));
    await repository.create(_body);
    expect(http.lastCall, 'POST /admin/featured');
    await repository.update('f', _body);
    expect(http.lastCall, 'PATCH /admin/featured/f');
    await repository.delete('f');
    expect(http.lastCall, 'DELETE /admin/featured/f');
  });
}
