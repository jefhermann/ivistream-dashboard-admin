/// Campagne publicitaire diffusée aux utilisateurs en période d'essai.
class AdCampaignModel {
  const AdCampaignModel({
    required this.id,
    this.advertiserName = '',
    this.title = '',
    this.videoUrl = '',
    this.durationSeconds = 0,
    this.targetCountries = const [],
    this.cpmAmount,
    this.currency = 'XOF',
    this.isActive = false,
    this.isLive = false,
    this.startsAt,
    this.endsAt,
    this.skippableAfterSeconds,
    this.clickUrl,
    this.weight = 1,
    this.impressions = 0,
    this.skipped = 0,
    this.estimatedRevenue = 0,
  });

  factory AdCampaignModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map ? json['stats'] as Map : const <String, dynamic>{};
    final countries = json['target_countries'];
    return AdCampaignModel(
      id: json['id']?.toString() ?? '',
      advertiserName: json['advertiser_name']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      videoUrl: json['video_url']?.toString() ?? '',
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      targetCountries: countries is List ? [for (final c in countries) c.toString()] : const [],
      cpmAmount: json['cpm_amount'] as num?,
      currency: json['currency']?.toString() ?? 'XOF',
      isActive: json['is_active'] as bool? ?? false,
      isLive: json['is_live'] as bool? ?? false,
      startsAt: json['starts_at']?.toString(),
      endsAt: json['ends_at']?.toString(),
      skippableAfterSeconds: (json['skippable_after_seconds'] as num?)?.toInt(),
      clickUrl: json['click_url']?.toString(),
      weight: (json['weight'] as num?)?.toInt() ?? 1,
      impressions: (stats['impressions'] as num?)?.toInt() ?? 0,
      skipped: (stats['skipped'] as num?)?.toInt() ?? 0,
      estimatedRevenue: stats['estimated_revenue'] as num? ?? 0,
    );
  }

  final String id;
  final String advertiserName;
  final String title;

  /// HLS ou MP4.
  final String videoUrl;
  final int durationSeconds;

  /// Codes pays ; vide = tous.
  final List<String> targetCountries;

  /// Revenu pour 1000 impressions.
  final num? cpmAmount;
  final String currency;
  final bool isActive;

  /// Diffusée en ce moment : active et dans ses dates.
  final bool isLive;
  final String? startsAt;
  final String? endsAt;

  /// `null` = non passable.
  final int? skippableAfterSeconds;
  final String? clickUrl;

  /// Poids du tirage entre campagnes éligibles (1 à 100).
  final int weight;
  final int impressions;
  final int skipped;
  final num estimatedRevenue;

  Map<String, dynamic> toJson() => {
    'id': id,
    'advertiser_name': advertiserName,
    'title': title,
    'video_url': videoUrl,
    'duration_seconds': durationSeconds,
    'target_countries': targetCountries,
    'cpm_amount': cpmAmount,
    'currency': currency,
    'is_active': isActive,
    'is_live': isLive,
    'starts_at': startsAt,
    'ends_at': endsAt,
    'skippable_after_seconds': skippableAfterSeconds,
    'click_url': clickUrl,
    'weight': weight,
    'stats': {'impressions': impressions, 'skipped': skipped, 'estimated_revenue': estimatedRevenue},
  };
}
