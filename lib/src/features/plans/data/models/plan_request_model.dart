/// Corps de création, ou de modification partielle : un champ facultatif laissé
/// à `null` n'est pas envoyé (l'API refuse les champs figés, même inchangés, sur
/// le plan d'essai).
class PlanRequestModel {
  const PlanRequestModel({
    required this.name,
    required this.maxQuality,
    required this.maxProfiles,
    required this.maxScreens,
    this.description,
    this.type,
    this.interval,
    this.zone,
    this.priceAmount,
    this.offlineEnabled,
    this.isActive,
  });

  final String name;

  /// Toujours envoyée : `null` efface la description.
  final String? description;
  final String maxQuality;
  final int maxProfiles;
  final int maxScreens;
  final String? type;
  final String? interval;
  final String? zone;

  /// Montant entier en XOF.
  final int? priceAmount;
  final bool? offlineEnabled;
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'type': ?type,
    'interval': ?interval,
    'zone': ?zone,
    'priceAmount': ?priceAmount,
    'maxQuality': maxQuality,
    'maxProfiles': maxProfiles,
    'maxScreens': maxScreens,
    'offlineEnabled': ?offlineEnabled,
    'isActive': ?isActive,
  };
}
