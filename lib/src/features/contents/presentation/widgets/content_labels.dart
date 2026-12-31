import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Valeurs acceptées par l'API pour le formulaire de contenu.
abstract final class ContentOptions {
  static const types = ['movie', 'series', 'documentary', 'short'];
  static const statuses = ['draft', 'processing', 'scheduled', 'published', 'archived'];
  static const accesses = ['free', 'premium'];

  /// Enum `maturity_rating` du backend.
  static const maturities = ['all', '7+', '13+', '16+', '18+'];
}

/// Libellés traduits propres à la feature contenus.
extension ContentLabelsX on AppLocalizations {
  String contentAccess(String? access) => switch (access) {
    'premium' => contentsAccessPremium,
    'rental' => contentsAccessRental,
    _ => contentsAccessFree,
  };

  String contentMaturity(String? maturity) => switch (maturity) {
    null || '' => commonNotAvailable,
    'all' => contentsMaturityAll,
    _ => maturity,
  };

  String videoRole(String? role) => switch (role) {
    'main' => contentsVideoRoleMain,
    'trailer' => contentsVideoRoleTrailer,
    'preview' => contentsVideoRolePreview,
    'recap' => contentsVideoRoleRecap,
    _ => role ?? commonUnknown,
  };

  String videoStatus(String? status) => switch (status) {
    'ready' => contentsVideoReady,
    'failed' => contentsVideoFailed,
    null => contentsVideoNone,
    _ => contentsVideoProcessing,
  };

  String payoutSource(String? source) => switch (source) {
    'subscription' => contentsSourceSubscription,
    'rental' => contentsSourceRental,
    'advertising' => contentsSourceAdvertising,
    _ => source ?? commonUnknown,
  };
}

abstract final class ContentTones {
  static StatusTone access(String? access) => access == 'premium' ? StatusTone.violet : StatusTone.success;

  static StatusTone video(String? status) => switch (status) {
    'ready' => StatusTone.success,
    'failed' => StatusTone.danger,
    null => StatusTone.neutral,
    _ => StatusTone.info,
  };
}

/// « 1 h 32 » / « 45 min ».
String formatVideoDuration(Duration? duration) {
  if (duration == null) return '—';
  final h = duration.inHours;
  final m = duration.inMinutes % 60;
  if (h > 0) return '$h h ${m.toString().padLeft(2, '0')}';
  return '${duration.inMinutes} min';
}
