import 'package:flutter_test/flutter_test.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';

import '../helpers/helpers.dart';

void main() {
  group('safeApiCall', () {
    test('succès → Right(map(response))', () async {
      final result = await safeApiCall(() async => const DataResponse<int>(items: [1, 2, 3]), (r) => r.items!.length);
      expect(result.getOrThrow(), 3);
    });

    test('hasError: true → Left(ServerFailure) avec le message backend', () async {
      final result = await safeApiCall(() async => backendError<int>('Refusé'), (r) => r.item);
      expect(result.isLeft(), isTrue);
      result.match((f) {
        expect(f, isA<ServerFailure>());
        expect(f.message, 'Refusé');
      }, (_) => fail('devrait échouer'));
    });

    test('exception Dio → Left(NetworkFailure)', () async {
      final result = await safeApiCall<DataResponse<int>, int?>(() async => throw networkError(), (r) => r.item);
      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    });

    test('exception levée dans map → Left(Failure)', () async {
      final result = await safeApiCall(
        () async => const DataResponse<int>(),
        (r) => r.item ?? (throw const UnauthorizedFailure()),
      );
      expect(result.getLeft().toNullable(), isA<UnauthorizedFailure>());
    });
  });

  group('DataResponse.fromJson', () {
    test('parse items, pagination et hasError', () {
      final response = DataResponse<String>.fromJson({
        'hasError': false,
        'items': ['a', 'b'],
        'pagination': {'page': 2, 'limit': 10, 'total': 12, 'totalPages': 2},
      }, (json) => json! as String);
      expect(response.items, ['a', 'b']);
      expect(response.pagination?.page, 2);
      expect(response.paginated.pagination.hasNext, isFalse);
    });

    test('hasError: true → pas de parsing des données', () {
      final response = DataResponse<String>.fromJson({
        'hasError': true,
        'message': 'boom',
        'item': {'x': 1},
      }, (json) => throw StateError('ne doit pas être appelé'));
      expect(response.hasError, isTrue);
      expect(response.message, 'boom');
      expect(response.item, isNull);
    });
  });
}
