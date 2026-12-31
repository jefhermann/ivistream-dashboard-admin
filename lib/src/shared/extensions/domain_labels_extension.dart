import 'package:ivistream_dashboard_admin/l10n/app_localizations.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/feedback/status_tone.dart';

/// Libellés traduits du vocabulaire métier partagé par plusieurs features
/// (types et statuts de contenu, statuts d'essai). Les valeurs sont celles
/// renvoyées par l'API.
extension DomainLabelsX on AppLocalizations {
  String contentType(String? type) => switch (type) {
    'movie' => contentTypeMovie,
    'series' => contentTypeSeries,
    'documentary' => contentTypeDocumentary,
    'short' => contentTypeShort,
    _ => type ?? commonUnknown,
  };

  String contentStatus(String? status) => switch (status) {
    'draft' => contentStatusDraft,
    'processing' => contentStatusProcessing,
    'scheduled' => contentStatusScheduled,
    'published' => contentStatusPublished,
    'archived' => contentStatusArchived,
    _ => status ?? commonUnknown,
  };

  String trialStatus(String? status) => switch (status) {
    'available' => trialStatusAvailable,
    'active' => trialStatusActive,
    'expired' => trialStatusExpired,
    'converted' => trialStatusConverted,
    _ => status ?? commonNotAvailable,
  };
}

/// Tonalités associées aux statuts métier.
abstract final class DomainTones {
  static StatusTone contentStatus(String? status) => switch (status) {
    'published' => StatusTone.success,
    'processing' => StatusTone.info,
    'scheduled' => StatusTone.violet,
    'archived' => StatusTone.neutral,
    _ => StatusTone.warning,
  };

  static StatusTone trialStatus(String? status) => switch (status) {
    'active' => StatusTone.info,
    'converted' => StatusTone.success,
    'expired' => StatusTone.danger,
    _ => StatusTone.neutral,
  };
}
