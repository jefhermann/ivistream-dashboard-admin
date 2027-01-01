double _double(Object? v) => (v as num?)?.toDouble() ?? 0;

/// Calcul détaillé d'un mois. Estimation tant que le mois n'est pas figé.
class MonthRevenueModel {
  const MonthRevenueModel({
    required this.month,
    this.isFinalized = false,
    this.subscription = 0,
    this.rental = 0,
    this.total = 0,
    this.unallocatedSubscription = 0,
    this.lines = const [],
    this.currency = 'XOF',
  });

  factory MonthRevenueModel.fromJson(Map<String, dynamic> json) {
    final collected = json['collected'] is Map ? json['collected'] as Map : const <String, dynamic>{};
    return MonthRevenueModel(
      month: json['month']?.toString() ?? '',
      isFinalized: json['finalized'] as bool? ?? false,
      subscription: _double(collected['subscription']),
      rental: _double(collected['rental']),
      total: _double(collected['total']),
      unallocatedSubscription: _double(json['unallocated_subscription']),
      lines: (json['lines'] as List? ?? const [])
          .map((l) => MonthRevenueLine.fromJson(Map<String, dynamic>.from(l as Map)))
          .toList(),
      currency: json['currency']?.toString() ?? 'XOF',
    );
  }

  /// Format `YYYY-MM`.
  final String month;
  final bool isFinalized;
  final double subscription;
  final double rental;
  final double total;

  /// Part d'abonnement sans aucune minute vue : reste à la plateforme.
  final double unallocatedSubscription;
  final List<MonthRevenueLine> lines;
  final String currency;
}

/// Part d'un producteur pour un mois et une source.
class MonthRevenueLine {
  const MonthRevenueLine({
    required this.producerId,
    this.source = '',
    this.grossRevenue = 0,
    this.platformSharePct = 0,
    this.producerAmount = 0,
  });

  factory MonthRevenueLine.fromJson(Map<String, dynamic> json) => MonthRevenueLine(
    producerId: json['producer_id']?.toString() ?? '',
    source: json['source']?.toString() ?? '',
    grossRevenue: _double(json['gross_revenue']),
    platformSharePct: _double(json['platform_share_pct']),
    producerAmount: _double(json['producer_amount']),
  );

  final String producerId;
  final String source;
  final double grossRevenue;
  final double platformSharePct;
  final double producerAmount;
}

/// Résultat (ou simulation) du calcul des reversements d'un mois.
class PayoutComputationModel {
  const PayoutComputationModel({this.writtenCount = 0, this.writtenAmount = 0, this.keptCount = 0, this.removed = 0});

  factory PayoutComputationModel.fromJson(Map<String, dynamic> json) {
    final written = json['written'] as List? ?? const [];
    return PayoutComputationModel(
      writtenCount: written.length,
      writtenAmount: written.fold(0, (sum, w) => sum + _double((w as Map)['producer_amount'])),
      keptCount: (json['kept'] as List? ?? const []).length,
      removed: (json['removed'] as num?)?.toInt() ?? 0,
    );
  }

  final int writtenCount;
  final double writtenAmount;

  /// Déjà approuvés, payés ou contestés : jamais recalculés.
  final int keptCount;
  final int removed;
}
