import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Seul point d'accès au stockage local. Toujours via [secureStorageProvider].
///
/// Sur le web, la session est portée par des cookies httpOnly : on n'y stocke
/// JAMAIS de token, seulement des préférences (thème, langue…).
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on Object {
      return null; // contexte non sécurisé / stockage bloqué : on ignore
    }
  }

  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on Object {
      // préférences non persistées : pas bloquant
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on Object {
      // ignore
    }
  }

  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } on Object {
      // ignore
    }
  }
}

abstract final class StorageKeys {
  static const themeMode = 'theme_mode';
  static const locale = 'locale';
  static const sidebarCollapsed = 'sidebar_collapsed';
}

final secureStorageProvider = Provider<SecureStorageService>((ref) => SecureStorageService());
