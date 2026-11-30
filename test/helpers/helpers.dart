import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show Override;

import 'package:ivistream_dashboard_admin/src/core/core.dart';

/// Erreur réseau Dio (pas de réponse).
DioException networkError() => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: DioExceptionType.connectionError,
);

/// Erreur HTTP Dio avec corps backend.
DioException httpError(int status, {String? message}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: {'hasError': true, 'message': message},
    ),
  );
}

/// `DataResponse` en erreur métier (`hasError: true`).
DataResponse<T> backendError<T>(String message) => DataResponse<T>(hasError: true, message: message, statusCode: 400);

/// Container de test, libéré automatiquement en fin de test.
/// Le retry automatique de Riverpod 3 est désactivé pour des tests déterministes.
ProviderContainer createContainer({List<Override> overrides = const []}) {
  final container = ProviderContainer(overrides: overrides, retry: (_, _) => null);
  addTearDown(container.dispose);
  return container;
}
