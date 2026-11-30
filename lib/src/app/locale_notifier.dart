import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Langue de l'interface, persistée dans le stockage local.
class LocaleNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    unawaited(_restore());
    return AppLanguage.fr;
  }

  Future<void> _restore() async {
    final saved = await ref.read(secureStorageProvider).read(StorageKeys.locale);
    if (saved != null && ref.mounted) state = AppLanguage.fromCode(saved);
  }

  Future<void> set(AppLanguage language) async {
    state = language;
    await ref.read(secureStorageProvider).write(StorageKeys.locale, language.name);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, AppLanguage>(LocaleNotifier.new);
