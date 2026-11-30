import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';

import '../helpers/helpers.dart';

void main() {
  group('ErrorHandler', () {
    test('erreur de connexion → NetworkFailure', () {
      expect(ErrorHandler.handle(networkError()), isA<NetworkFailure>());
    });

    test('timeout → NetworkFailure', () {
      final e = DioException(requestOptions: RequestOptions(), type: DioExceptionType.receiveTimeout);
      expect(ErrorHandler.handle(e), isA<NetworkFailure>());
    });

    test('401 → UnauthorizedFailure', () {
      expect(ErrorHandler.handle(httpError(401)), isA<UnauthorizedFailure>());
    });

    test('400 avec message backend → ServerFailure avec message et statut', () {
      final failure = ErrorHandler.handle(httpError(400, message: 'Email déjà utilisé'));
      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'Email déjà utilisé');
      expect((failure as ServerFailure).statusCode, 400);
    });

    test('message backend sous forme de liste → lignes jointes', () {
      expect(
        ErrorHandler.backendMessage({
          'message': ['a', 'b'],
        }),
        'a\nb',
      );
    });

    test('Failure existante renvoyée telle quelle', () {
      const failure = ServerFailure('x');
      expect(ErrorHandler.handle(failure), same(failure));
    });

    test('exception quelconque → UnknownFailure', () {
      expect(ErrorHandler.handle(const FormatException('bad')), isA<UnknownFailure>());
    });
  });
}
