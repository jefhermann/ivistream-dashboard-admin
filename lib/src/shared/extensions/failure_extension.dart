import 'package:flutter/widgets.dart';

import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';

extension FailureX on Failure {
  /// Message traduit. Le message serveur n'est utilisé que s'il est non vide.
  String localizedMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final serverMessage = message?.trim();
    return switch (this) {
      NetworkFailure() => l10n.errorNetwork,
      UnauthorizedFailure() => l10n.errorUnauthorized,
      ServerFailure() => (serverMessage?.isNotEmpty ?? false) ? serverMessage! : l10n.errorServer,
      UnknownFailure() => l10n.errorUnknown,
    };
  }
}

extension ErrorObjectX on Object {
  /// Message traduit pour n'importe quelle erreur d'un `AsyncValue`.
  String toLocalizedMessage(BuildContext context) => ErrorHandler.handle(this).localizedMessage(context);
}
