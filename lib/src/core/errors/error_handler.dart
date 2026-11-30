import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:ivistream_dashboard_admin/src/core/errors/failure.dart';

/// Convertit n'importe quelle exception en [Failure]. Une seule voie d'erreur.
abstract final class ErrorHandler {
  static Failure handle(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) return error;
    if (error is DioException) return _fromDio(error);
    if (kDebugMode) debugPrint('ErrorHandler: $error\n$stackTrace');
    return UnknownFailure(error.toString());
  }

  static Failure _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.cancel:
        return const UnknownFailure('cancelled');
      default:
        final response = e.response;
        if (response == null) return const NetworkFailure();
        final message = backendMessage(response.data);
        if (response.statusCode == 401) return UnauthorizedFailure(message);
        return ServerFailure(message, statusCode: response.statusCode);
    }
  }

  /// Extrait `message` du corps renvoyé par le backend (String ou List).
  static String? backendMessage(Object? data) {
    if (data is! Map) return null;
    final raw = data['message'];
    if (raw is String && raw.trim().isNotEmpty) return raw;
    if (raw is List && raw.isNotEmpty) return raw.join('\n');
    return null;
  }
}
