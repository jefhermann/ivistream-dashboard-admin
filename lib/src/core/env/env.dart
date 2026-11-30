import 'package:envied/envied.dart';

part 'env.g.dart';

/// Variables d'environnement lues dans `.env` au moment de `build_runner`.
///
/// `--dart-define=API_URL=...` reste prioritaire (utile en CI ou pour pointer
/// ponctuellement un autre backend sans regénérer).
@Envied(path: '.env', requireEnvFile: false)
abstract final class Env {
  @EnviedField(varName: 'API_URL', defaultValue: 'http://localhost:3000/api')
  static const String _apiUrl = _Env._apiUrl;

  static const String _apiUrlOverride = String.fromEnvironment('API_URL');

  /// URL de base de l'API admin.
  static String get apiUrl => _apiUrlOverride.isNotEmpty ? _apiUrlOverride : _apiUrl;
}
