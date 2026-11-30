import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/app/locale_notifier.dart';
import 'package:ivistream_dashboard_admin/src/app/router/app_router.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class App extends HookConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider);
    final routerConfig = useMemoized(() => router.config(reevaluateListenable: ref.read(sessionListenableProvider)), [
      router,
    ]);

    // Session expirée (refresh refusé) : le guard redirige, on explique pourquoi.
    ref.listen(sessionProvider, (previous, next) {
      if (next == SessionStatus.expired) {
        final messengerContext = scaffoldMessengerKey.currentContext;
        if (messengerContext != null) messengerContext.showInfo(messengerContext.l10n.authSessionExpired);
      }
    });

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: routerConfig,
      // Pont pour les packages encore basés sur `package:flutter/material.dart` (fl_chart…).
      // ignore: deprecated_member_use — retiré quand fl_chart migrera vers material_ui.
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink()),
    );
  }
}
