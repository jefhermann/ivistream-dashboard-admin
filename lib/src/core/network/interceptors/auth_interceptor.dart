import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:ivistream_dashboard_admin/src/core/network/api_flags.dart';

/// Session par cookies httpOnly (web) : sur un 401, on tente UN refresh
/// partagé entre toutes les requêtes en échec, puis on rejoue la requête.
/// Session refusée (refresh en 4xx, ou encore 401 après un refresh réussi :
/// compte désactivé) : `onSessionExpired` notifie l'UI, le guard redirige.
/// Un refresh limité (429) ou en panne ne déconnecte pas.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required Dio dio, required VoidCallback onSessionExpired, this.refreshPath = '/admin/refresh'})
    : _dio = dio,
      _onSessionExpired = onSessionExpired;

  final Dio _dio;
  final VoidCallback _onSessionExpired;
  final String refreshPath;

  Future<_Refresh>? _refreshing;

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

    switch (refreshed) {
      case _Refresh.done:
        break;
      case _Refresh.refused:
        _onSessionExpired();
        return handler.next(err);
      case _Refresh.failed:
        // L'erreur du refresh (429, réseau…) est plus juste que le 401.
        return handler.next(_refreshError ?? err);
    }

    try {
      options.extra[ApiFlags.retried] = true;
      // Un FormData déjà envoyé est « finalisé » : il faut le cloner pour le rejouer.
      final data = options.data;
      if (data is FormData) options.data = data.clone();
      final response = await _dio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) _onSessionExpired();
      return handler.next(retryError);
    }
  }

  DioException? _refreshError;

  Future<_Refresh> _refresh() async {
    try {
      await _dio.post<dynamic>(refreshPath, options: Options(extra: {ApiFlags.skipAuth: true}));
      return _Refresh.done;
    } on DioException catch (e) {
      if (kDebugMode) debugPrint('Session refresh failed: ${e.response?.statusCode}');
      _refreshError = e;
      final status = e.response?.statusCode;
      return status != null && status >= 400 && status < 500 && status != 429 ? _Refresh.refused : _Refresh.failed;
    }
  }
}

enum _Refresh { done, refused, failed }
