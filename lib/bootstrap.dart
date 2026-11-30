import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/app.dart';

/// Initialise l'application puis lance `runApp` dans un `ProviderScope`.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // URLs propres (`/contents/42` au lieu de `/#/contents/42`).
  // Firebase Hosting réécrit déjà toutes les routes vers index.html.
  usePathUrlStrategy();

  await Future.wait([initializeDateFormatting('fr_FR'), initializeDateFormatting('en')]);

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kReleaseMode) debugPrint('FlutterError: ${details.exceptionAsString()}');
  };

  runApp(const ProviderScope(child: App()));
}
