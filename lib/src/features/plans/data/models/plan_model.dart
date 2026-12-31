/// Plan d'abonnement, avec son nombre d'abonnés.
class PlanModel {
  const PlanModel({
    required this.id,
    this.name = '',
    this.description,
    this.type = 'basic',
    this.interval = 'monthly',
    this.priceAmount = 0,
    this.currency = saleCurrency,
    this.zone = 'africa',
    this.maxQuality = '720p',
    this.maxProfiles = 1,
    this.maxScreens = 1,
    this.offlineEnabled = false,
    this.isActive = false,
    this.isTrial = false,
    this.activeSubscribers = 0,
    this.totalSubscriptions = 0,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map ? json['stats'] as Map : const <String, dynamic>{};
    return PlanModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      type: json['type']?.toString() ?? '',
      interval: json['interval']?.toString() ?? '',
      priceAmount: json['price_amount'] as num? ?? 0,
      currency: json['currency']?.toString() ?? saleCurrency,
      zone: json['zone']?.toString() ?? '',
      maxQuality: json['max_quality']?.toString() ?? '',
      maxProfiles: (json['max_profiles'] as num?)?.toInt() ?? 1,
      maxScreens: (json['max_screens'] as num?)?.toInt() ?? 1,
      offlineEnabled: json['offline_enabled'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? false,
      isTrial: json['is_trial'] as bool? ?? false,
      activeSubscribers: (stats['active_subscribers'] as num?)?.toInt() ?? 0,
      totalSubscriptions: (stats['total_subscriptions'] as num?)?.toInt() ?? 0,
    );
  }

  /// Seule devise facturée pour l'instant (montant envoyé à xPaye sans devise).
  static const saleCurrency = 'XOF';

  final String id;
  final String name;
  final String? description;

  /// basic | premium | trial
  final String type;

  /// daily | weekly | monthly | quarterly | semiannually | annually
  final String interval;
  final num priceAmount;
  final String currency;

  /// africa | international
  final String zone;

  /// 480p | 720p | 1080p | 2160p
  final String maxQuality;
  final int maxProfiles;
  final int maxScreens;

  /// Téléchargement hors connexion.
  final bool offlineEnabled;

  /// Proposé à la vente.
  final bool isActive;

  /// Plan d'essai automatique : ni supprimable, ni désactivable, ni vendable.
  final bool isTrial;
  final int activeSubscribers;

  /// Tous les abonnements, passés compris.
  final int totalSubscriptions;

  /// Type, durée et zone figés par l'API : essai, ou plan déjà souscrit.
  bool get isOfferLocked => isTrial || totalSubscriptions > 0;

  /// Ancien plan dans une devise que xPaye ne reçoit pas : 8 EUR partirait comme 8 XOF.
  bool get hasForeignCurrency => !isTrial && currency != saleCurrency;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'type': type,
    'interval': interval,
    'price_amount': priceAmount,
    'currency': currency,
    'zone': zone,
    'max_quality': maxQuality,
    'max_profiles': maxProfiles,
    'max_screens': maxScreens,
    'offline_enabled': offlineEnabled,
    'is_active': isActive,
    'is_trial': isTrial,
    'stats': {'active_subscribers': activeSubscribers, 'total_subscriptions': totalSubscriptions},
  };
}
