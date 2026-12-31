import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Adaptateur Dio qui enregistre les requêtes et répond un succès vide.
/// Vérifie le contrat HTTP réel (verbe, chemin, corps) sans serveur.
class FakeHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  /// Corps JSON renvoyé à chaque appel.
  String body = '{"hasError":false,"code":200,"message":"ok"}';

  RequestOptions get last => requests.last;

  /// « PATCH /admin/… » de la dernière requête.
  String get lastCall => '${last.method} ${last.uri.path}';

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Dio branché sur [adapter].
Dio fakeDio(FakeHttpAdapter adapter) => Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = adapter;
