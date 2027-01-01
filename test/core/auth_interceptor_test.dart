import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/core/network/interceptors/auth_interceptor.dart';

/// Adaptateur HTTP factice : répond selon une fonction.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add('${options.method} ${options.path}');
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, [String body = '{}']) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Dio _dio(_FakeAdapter adapter, {required void Function() onExpired}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test', validateStatus: (s) => s != null && s < 400))
    ..httpClientAdapter = adapter;
  dio.interceptors.add(AuthInterceptor(dio: dio, onSessionExpired: onExpired));
  return dio;
}

void main() {
  group('AuthInterceptor', () {
    test('401 → refresh puis rejoue la requête', () async {
      var refreshed = false;
      final adapter = _FakeAdapter((o) {
        if (o.path == '/admin/refresh') {
          refreshed = true;
          return _json(200);
        }
        return refreshed ? _json(200, '{"ok":true}') : _json(401);
      });
      var expired = false;
      final dio = _dio(adapter, onExpired: () => expired = true);

      final response = await dio.get<dynamic>('/admin/users');

      expect(response.statusCode, 200);
      expect(adapter.calls, ['GET /admin/users', 'POST /admin/refresh', 'GET /admin/users']);
      expect(expired, isFalse);
    });

    test('refresh refusé → onSessionExpired et erreur propagée', () async {
      final adapter = _FakeAdapter((o) => _json(401));
      var expired = false;
      final dio = _dio(adapter, onExpired: () => expired = true);

      await expectLater(dio.get<dynamic>('/admin/users'), throwsA(isA<DioException>()));
      expect(expired, isTrue);
    });

    for (final status in [429, 500]) {
      test('refresh en $status → erreur propagée sans déconnexion', () async {
        final adapter = _FakeAdapter((o) => _json(o.path == '/admin/refresh' ? status : 401));
        var expired = false;
        final dio = _dio(adapter, onExpired: () => expired = true);

        await expectLater(
          dio.get<dynamic>('/admin/users'),
          throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'statut', status)),
        );
        expect(expired, isFalse);
      });
    }

    test('401 après un refresh réussi (compte désactivé) → onSessionExpired', () async {
      final adapter = _FakeAdapter((o) => _json(o.path == '/admin/refresh' ? 200 : 401));
      var expired = false;
      final dio = _dio(adapter, onExpired: () => expired = true);

      await expectLater(dio.get<dynamic>('/admin/users'), throwsA(isA<DioException>()));
      expect(expired, isTrue);
      expect(adapter.calls.length, 3);
    });

    test('requêtes concurrentes → un seul refresh', () async {
      var refreshCount = 0;
      var refreshed = false;
      final adapter = _FakeAdapter((o) {
        if (o.path == '/admin/refresh') {
          refreshCount++;
          refreshed = true;
          return _json(200);
        }
        return refreshed ? _json(200) : _json(401);
      });
      final dio = _dio(adapter, onExpired: () {});

      await Future.wait([dio.get<dynamic>('/a'), dio.get<dynamic>('/b'), dio.get<dynamic>('/c')]);

      expect(refreshCount, 1);
    });

    test('skipAuth → pas de refresh', () async {
      final adapter = _FakeAdapter((o) => _json(401));
      final dio = _dio(adapter, onExpired: () {});

      await expectLater(
        dio.post<dynamic>('/admin/login', options: Options(extra: {ApiFlags.skipAuth: true})),
        throwsA(isA<DioException>()),
      );
      expect(adapter.calls, ['POST /admin/login']);
    });
  });
}
