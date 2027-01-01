double _double(Object? v) => (v as num?)?.toDouble() ?? 0;

/// Synthèse des revenus de la plateforme.
class RevenueOverviewModel {
  const RevenueOverviewModel({
    this.totalGross = 0,
    this.totalProducer = 0,
    this.totalPlatform = 0,
    this.bySource = const {},
    this.monthly = const [],
    this.pendingPayoutsCount = 0,
    this.pendingPayoutsAmount = 0,
    this.estimatedProducerAmount = 0,
    this.currency = 'XOF',
  });

  factory RevenueOverviewModel.fromJson(Map<String, dynamic> json) => RevenueOverviewModel(
    totalGross: _double(json['total_gross']),
    totalProducer: _double(json['total_producer']),
    totalPlatform: _double(json['total_platform']),
    bySource: {
      if (json['by_source'] is Map)
        for (final e in (json['by_source'] as Map).entries)
          e.key.toString(): RevenueSourceModel.fromJson(Map<String, dynamic>.from(e.value as Map)),
    },
    monthly: (json['monthly'] as List? ?? const [])
        .map((m) => MonthlyRevenueModel.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList(),
    pendingPayoutsCount: (json['pending_payouts_count'] as num?)?.toInt() ?? 0,
    pendingPayoutsAmount: _double(json['pending_payouts_amount']),
    estimatedProducerAmount: _double(json['estimated_producer_amount']),
    currency: json['currency']?.toString() ?? 'XOF',
  );

  final double totalGross;
  final double totalProducer;
  final double totalPlatform;

  /// Clés : subscription | rental | advertising
  final Map<String, RevenueSourceModel> bySource;
  final List<MonthlyRevenueModel> monthly;
  final int pendingPayoutsCount;
  final double pendingPayoutsAmount;

  /// Part producteurs des mois pas encore figés (incluse dans [totalProducer]).
  final double estimatedProducerAmount;
  final String currency;

  Map<String, dynamic> toJson() => {
    'total_gross': totalGross,
    'total_producer': totalProducer,
    'total_platform': totalPlatform,
    'by_source': bySource.map((k, v) => MapEntry(k, v.toJson())),
    'monthly': monthly.map((m) => m.toJson()).toList(),
    'pending_payouts_count': pendingPayoutsCount,
    'pending_payouts_amount': pendingPayoutsAmount,
    'estimated_producer_amount': estimatedProducerAmount,
    'currency': currency,
  };

  RevenueOverviewModel copyWith({String? currency}) => RevenueOverviewModel(
    totalGross: totalGross,
    totalProducer: totalProducer,
    totalPlatform: totalPlatform,
    bySource: bySource,
    monthly: monthly,
    pendingPayoutsCount: pendingPayoutsCount,
    pendingPayoutsAmount: pendingPayoutsAmount,
    estimatedProducerAmount: estimatedProducerAmount,
    currency: currency ?? this.currency,
  );
}

class RevenueSourceModel {
  const RevenueSourceModel({this.gross = 0, this.producer = 0, this.platform = 0});

  factory RevenueSourceModel.fromJson(Map<String, dynamic> json) => RevenueSourceModel(
    gross: _double(json['gross']),
    producer: _double(json['producer']),
    platform: _double(json['platform']),
  );

  final double gross;
  final double producer;
  final double platform;

  Map<String, dynamic> toJson() => {'gross': gross, 'producer': producer, 'platform': platform};

  RevenueSourceModel copyWith({double? gross}) =>
      RevenueSourceModel(gross: gross ?? this.gross, producer: producer, platform: platform);
}

class MonthlyRevenueModel {
  const MonthlyRevenueModel({
    required this.month,
    this.gross = 0,
    this.subscription = 0,
    this.rental = 0,
    this.advertising = 0,
    this.producerAmount = 0,
    this.platformAmount = 0,
    this.isEstimated = false,
  });

  factory MonthlyRevenueModel.fromJson(Map<String, dynamic> json) => MonthlyRevenueModel(
    month: json['month']?.toString() ?? '',
    gross: _double(json['gross']),
    subscription: _double(json['subscription']),
    rental: _double(json['rental']),
    advertising: _double(json['advertising']),
    producerAmount: _double(json['producer_amount']),
    platformAmount: _double(json['platform_amount']),
    isEstimated: json['estimated'] as bool? ?? false,
  );

  /// Format `YYYY-MM`.
  final String month;
  final double gross;
  final double subscription;
  final double rental;
  final double advertising;
  final double producerAmount;
  final double platformAmount;

  /// Mois pas encore figé : les parts peuvent changer.
  final bool isEstimated;

  Map<String, dynamic> toJson() => {
    'month': month,
    'gross': gross,
    'subscription': subscription,
    'rental': rental,
    'advertising': advertising,
    'producer_amount': producerAmount,
    'platform_amount': platformAmount,
    'estimated': isEstimated,
  };

  MonthlyRevenueModel copyWith({double? gross}) => MonthlyRevenueModel(
    month: month,
    gross: gross ?? this.gross,
    subscription: subscription,
    rental: rental,
    advertising: advertising,
    producerAmount: producerAmount,
    platformAmount: platformAmount,
    isEstimated: isEstimated,
  );
}
