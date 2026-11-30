import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/env/env.dart';
import 'package:ivistream_dashboard_admin/src/core/network/interceptors/auth_interceptor.dart';
import 'package:ivistream_dashboard_admin/src/core/session/session_notifier.dart';

/// Client HTTP unique de l'application.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiUrl,
      headers: const {'Accept': 'application/json', 'X-Client-Type': 'WEB_ADMIN'},
      contentType: Headers.jsonContentType,
      // Cookies httpOnly envoyés par le navigateur (session admin).
      extra: const {'withCredentials': true},
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      // Tout statut ≥ 400 lève une DioException → ErrorHandler.
      validateStatus: (status) => status != null && status < 400,
    ),
  );

  dio.interceptors.add(AuthInterceptor(dio: dio, onSessionExpired: () => ref.read(sessionProvider.notifier).expire()));

  if (kDebugMode) {
    // dio.interceptors.add(LogInterceptor(requestBody: true, logPrint: (o) => debugPrint('$o')));
  }

  ref.onDispose(dio.close);
  return dio;
});
