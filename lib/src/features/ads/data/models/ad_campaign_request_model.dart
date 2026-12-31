/// Corps complet du formulaire (création ou modification).
///
/// Les champs facultatifs sont envoyés même à `null`, pour pouvoir les vider.
/// La devise n'est pas envoyée : l'API retient XOF à la création.
class AdCampaignRequestModel {
  const AdCampaignRequestModel({
    required this.advertiserName,
    required this.title,
    required this.videoUrl,
    required this.durationSeconds,
    required this.isActive,
    this.targetCountries = const [],
    this.cpmAmount,
    this.startsAt,
    this.endsAt,
    this.skippableAfterSeconds,
    this.clickUrl,
    this.weight = 1,
  });

  final String advertiserName;
  final String title;
  final String videoUrl;
  final int durationSeconds;
  final bool isActive;
  final List<String> targetCountries;
  final num? cpmAmount;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? skippableAfterSeconds;
  final String? clickUrl;
  final int weight;

  Map<String, dynamic> toJson() => {
    'advertiserName': advertiserName,
    'title': title,
    'videoUrl': videoUrl,
    'durationSeconds': durationSeconds,
    'targetCountries': targetCountries,
    'cpmAmount': cpmAmount,
    'startsAt': startsAt?.toUtc().toIso8601String(),
    'endsAt': endsAt?.toUtc().toIso8601String(),
    'isActive': isActive,
    'skippableAfterSeconds': skippableAfterSeconds,
    'clickUrl': clickUrl,
    'weight': weight,
  };
}
