import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/country/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/data.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/helpers.dart';

class _MockCountryApi extends Mock implements CountryApi {}

class _MockCountryRepository extends Mock implements CountryRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const CountryModel()));

  group('CountryRepository', () {
    late _MockCountryApi api;
    late CountryRepository repository;

    setUp(() {
      api = _MockCountryApi();
      repository = CountryRepository(api);
    });

    test('getAll succès → Paginated', () async {
      when(() => api.getCountries(any(), any(), any(), any())).thenAnswer(
        (_) async => const DataResponse(
          items: [CountryModel(code: 'CI', name: "Côte d'Ivoire")],
          pagination: Pagination(total: 1, totalPages: 1),
        ),
      );
      final page = (await repository.getAll(search: 'cote')).getOrThrow();
      expect(page.items.single.code, 'CI');
      verify(() => api.getCountries('cote', 1, 20, null)).called(1);
    });

    test('getAll hasError → ServerFailure', () async {
      when(() => api.getCountries(any(), any(), any(), any())).thenAnswer((_) async => backendError('Interdit'));
      expect((await repository.getAll()).getLeft().toNullable(), isA<ServerFailure>());
    });

    test('create exception Dio → NetworkFailure', () async {
      when(() => api.createCountry(any())).thenThrow(networkError());
      expect((await repository.create(const CountryModel(code: 'SN'))).isLeft(), isTrue);
    });
  });

  group('CountryController', () {
    test('create succès → AsyncData', () async {
      final repository = _MockCountryRepository();
      when(() => repository.create(any())).thenAnswer((_) async => const Right(unit));
      final container = createContainer(overrides: [countryRepositoryProvider.overrideWithValue(repository)]);
      final sub = container.listen(countryControllerProvider, (_, _) {});

      await container.read(countryControllerProvider.notifier).create(const CountryModel(code: 'SN'));

      expect(sub.read().hasError, isFalse);
    });

    test('update échoue → AsyncError(Failure)', () async {
      final repository = _MockCountryRepository();
      when(() => repository.update(any(), any())).thenAnswer((_) async => const Left(ServerFailure('KO')));
      final container = createContainer(overrides: [countryRepositoryProvider.overrideWithValue(repository)]);
      final sub = container.listen(countryControllerProvider, (_, _) {});

      await container.read(countryControllerProvider.notifier).updateCountry('SN', const CountryModel(name: 'x'));

      expect(sub.read().error, isA<ServerFailure>());
    });
  });

  test('delete → DELETE /admin/countries/SN', () async {
    final http = FakeHttpAdapter();
    expect((await CountryRepository(CountryApi(fakeDio(http))).delete('SN')).isRight(), isTrue);
    expect(http.lastCall, 'DELETE /admin/countries/SN');
  });

  test('suppression refusée → AsyncError avec le message du backend', () async {
    final repository = _MockCountryRepository();
    when(() => repository.delete(any())).thenAnswer((_) async => const Left(ServerFailure('Utilisé')));
    final container = createContainer(overrides: [countryRepositoryProvider.overrideWithValue(repository)]);
    final sub = container.listen(countryControllerProvider, (_, _) {});

    await container.read(countryControllerProvider.notifier).delete('SN');

    expect(sub.read().error, isA<ServerFailure>().having((f) => f.message, 'message', 'Utilisé'));
  });

  test('changer de zone filtre la liste et revient en page 1', () async {
    final repository = _MockCountryRepository();
    when(
      () => repository.getAll(
        search: any(named: 'search'),
        zone: any(named: 'zone'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const Right(Paginated()));
    final container = createContainer(overrides: [countryRepositoryProvider.overrideWithValue(repository)]);
    container.listen(countriesProvider, (_, _) {});
    container.read(countryQueryProvider.notifier).goToPage(3);

    container.read(countryZoneProvider.notifier).select('africa');
    await container.read(countriesProvider.future);

    expect(container.read(countryQueryProvider).page, 1);
    verify(() => repository.getAll(zone: 'africa')).called(1);
  });
}
