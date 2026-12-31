/// Pays où un contenu non mondial est disponible.
class ContentAvailabilityModel {
  const ContentAvailabilityModel({required this.countryCode, this.name, this.zone});

  factory ContentAvailabilityModel.fromJson(Map<String, dynamic> json) {
    final country = json['countries'] is Map ? json['countries'] as Map : const <String, dynamic>{};
    return ContentAvailabilityModel(
      countryCode: json['country_code']?.toString() ?? '',
      name: country['name']?.toString(),
      zone: country['zone']?.toString(),
    );
  }

  final String countryCode;
  final String? name;
  final String? zone;

  Map<String, dynamic> toJson() => {
    'country_code': countryCode,
    'countries': {'name': name, 'zone': zone},
  };
}

/// Prix de location d'une zone. La devise est déduite de la zone par l'API.
///
/// Une série se loue par saison : [seasonId] null est alors le prix par défaut
/// de chaque saison, remplacé par le prix propre à la saison s'il existe.
class ContentPriceModel {
  const ContentPriceModel({required this.zone, required this.amount, this.currency = 'XOF', this.seasonId});

  factory ContentPriceModel.fromJson(Map<String, dynamic> json) => ContentPriceModel(
    zone: json['zone']?.toString() ?? '',
    amount: num.tryParse('${json['price_amount']}') ?? 0,
    currency: json['currency']?.toString() ?? 'XOF',
    seasonId: json['season_id']?.toString(),
  );

  /// africa | international
  final String zone;
  final num amount;
  final String currency;
  final String? seasonId;

  /// Corps attendu par `PUT /prices`.
  Map<String, dynamic> toJson() => {'zone': zone, 'amount': amount, 'seasonId': ?seasonId};
}
