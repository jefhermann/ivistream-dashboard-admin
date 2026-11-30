import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:ivistream_dashboard_admin/src/core/network/api_flags.dart';

/// Session par cookies httpOnly (web) : sur un 401, on tente UN refresh
/// partagé entre toutes les requêtes en échec, puis on rejoue la requête.
/// Si le refresh échoue, `onSessionExpired` notifie l'UI (le guard redirige).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required Dio dio, required VoidCallback onSessionExpired, this.refreshPath = '/admin/refresh'})
    : _dio = dio,
      _onSessionExpired = onSessionExpired;

  final Dio _dio;
  final VoidCallback _onSessionExpired;
  final String refreshPath;

  Future<bool>? _refreshing;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final shouldRefresh =
        err.response?.statusCode == 401 &&
        options.extra[ApiFlags.skipAuth] != true &&
        options.extra[ApiFlags.retried] != true;

    if (!shouldRefresh) return handler.next(err);

    _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
    final refreshed = await _refreshing!;

    if (!refreshed) {
      _onSessionExpired();
      return handler.next(err);
    }

    try {
      options.extra[ApiFlags.retried] = true;
      // Un FormData déjà envoyé est « finalisé » : il faut le cloner pour le rejouer.
      final data = options.data;
      if (data is FormData) options.data = data.clone();
      final response = await _dio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }

  Future<bool> _refresh() async {
    try {
      await _dio.post<dynamic>(refreshPath, options: Options(extra: {ApiFlags.skipAuth: true}));
      return true;
    } on DioException catch (e) {
      if (kDebugMode) debugPrint('Session refresh failed: ${e.response?.statusCode}');
      return false;
    }
  }
}
