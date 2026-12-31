/// Corps de création ([contentId] requis) ou de modification.
class FeaturedRequestModel {
  const FeaturedRequestModel({
    required this.position,
    required this.pinned,
    this.contentId,
    this.startsAt,
    this.endsAt,
  });

  final String? contentId;

  /// `null` = dès maintenant (création) ou inchangé (modification).
  final DateTime? startsAt;

  /// `null` = sans fin (toujours envoyé pour pouvoir retirer la date).
  final DateTime? endsAt;
  final int position;
  final bool pinned;

  Map<String, dynamic> toJson() => {
    if (contentId != null) 'contentId': contentId,
    if (startsAt != null) 'startsAt': startsAt!.toUtc().toIso8601String(),
    'endsAt': endsAt?.toUtc().toIso8601String(),
    'position': position,
    'pinned': pinned,
  };
}
