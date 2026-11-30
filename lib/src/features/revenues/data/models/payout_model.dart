double _double(Object? v) => (v as num?)?.toDouble() ?? 0;
int _int(Object? v) => (v as num?)?.toInt() ?? 0;

/// Statuts d'un reversement producteur.
enum PayoutStatus {
  pending,
  calculated,
  approved,
  paid,
  disputed;

  static PayoutStatus fromApi(String? value) =>
      PayoutStatus.values.firstWhere((s) => s.name == value, orElse: () => PayoutStatus.pending);
}

/// Reversement à un producteur pour une période et une source.
class PayoutModel {
  const PayoutModel({
    required this.id,
    required this.producerId,
    this.periodStart,
    this.periodEnd,
    this.source = '',
    this.totalWatchMinutes = 0,
    this.totalRentals = 0,
    this.grossRevenue = 0,
    this.platformSharePct = 0,
    this.producerAmount = 0,
    this.platformAmount = 0,
    this.currency = 'XOF',
    this.status = PayoutStatus.pending,
    this.approvedBy,
    this.paidAt,
    this.paymentRef,
    this.createdAt,
    this.producer,
    this.details,
  });

  factory PayoutModel.fromJson(Map<String, dynamic> json) => PayoutModel(
    id: json['id']?.toString() ?? '',
    producerId: json['producer_id']?.toString() ?? '',
    periodStart: json['period_start']?.toString(),
    periodEnd: json['period_end']?.toString(),
    source: json['source']?.toString() ?? '',
    totalWatchMinutes: _int(json['total_watch_minutes']),
    totalRentals: _int(json['total_rentals']),
    grossRevenue: _double(json['gross_revenue']),
    platformSharePct: _double(json['platform_share_pct']),
    producerAmount: _double(json['producer_amount']),
    platformAmount: _double(json['platform_amount']),
    currency: json['currency']?.toString() ?? 'XOF',
    status: PayoutStatus.fromApi(json['status']?.toString()),
    approvedBy: json['approved_by']?.toString(),
    paidAt: json['paid_at']?.toString(),
    paymentRef: json['payment_ref']?.toString(),
    createdAt: json['created_at']?.toString(),
    producer: json['producers'] is Map ? Map<String, dynamic>.from(json['producers'] as Map) : null,
    details: (json['details'] as List?)
        ?.map((d) => PayoutDetailModel.fromJson(Map<String, dynamic>.from(d as Map)))
        .toList(),
  );

  final String id;
  final String producerId;
  final String? periodStart;
  final String? periodEnd;

  /// subscription | rental | advertising
  final String source;
  final int totalWatchMinutes;
  final int totalRentals;
  final double grossRevenue;
  final double platformSharePct;
  final double producerAmount;
  final double platformAmount;
  final String currency;
  final PayoutStatus status;
  final String? approvedBy;
  final String? paidAt;
  final String? paymentRef;
  final String? createdAt;
  final Map<String, dynamic>? producer;
  final List<PayoutDetailModel>? details;

  String? get producerName => producer?['name']?.toString();

  bool get canApprove => status == PayoutStatus.pending || status == PayoutStatus.calculated;
  bool get canPay => status == PayoutStatus.approved;
  bool get canDispute => status != PayoutStatus.paid && status != PayoutStatus.disputed;

  Map<String, dynamic> toJson() => {
    'id': id,
    'producer_id': producerId,
    'period_start': periodStart,
    'period_end': periodEnd,
    'source': source,
    'total_watch_minutes': totalWatchMinutes,
    'total_rentals': totalRentals,
    'gross_revenue': grossRevenue,
    'platform_share_pct': platformSharePct,
    'producer_amount': producerAmount,
    'platform_amount': platformAmount,
    'currency': currency,
    'status': status.name,
    'approved_by': approvedBy,
    'paid_at': paidAt,
    'payment_ref': paymentRef,
    'created_at': createdAt,
    'producers': producer,
    'details': details?.map((d) => d.toJson()).toList(),
  };

  PayoutModel copyWith({PayoutStatus? status, String? paymentRef}) => PayoutModel(
    id: id,
    producerId: producerId,
    periodStart: periodStart,
    periodEnd: periodEnd,
    source: source,
    totalWatchMinutes: totalWatchMinutes,
    totalRentals: totalRentals,
    grossRevenue: grossRevenue,
    platformSharePct: platformSharePct,
    producerAmount: producerAmount,
    platformAmount: platformAmount,
    currency: currency,
    status: status ?? this.status,
    approvedBy: approvedBy,
    paidAt: paidAt,
    paymentRef: paymentRef ?? this.paymentRef,
    createdAt: createdAt,
    producer: producer,
    details: details,
  );
}

/// Ligne de détail d'un reversement (par contenu).
class PayoutDetailModel {
  const PayoutDetailModel({
    required this.id,
    required this.payoutId,
    required this.contentId,
    this.watchMinutes = 0,
    this.rentalCount = 0,
    this.adImpressions = 0,
    this.revenueShare = 0,
    this.content,
  });

  factory PayoutDetailModel.fromJson(Map<String, dynamic> json) => PayoutDetailModel(
    id: json['id']?.toString() ?? '',
    payoutId: json['payout_id']?.toString() ?? '',
    contentId: json['content_id']?.toString() ?? '',
    watchMinutes: _int(json['watch_minutes']),
    rentalCount: _int(json['rental_count']),
    adImpressions: _int(json['ad_impressions']),
    revenueShare: _double(json['revenue_share']),
    content: json['contents'] is Map ? Map<String, dynamic>.from(json['contents'] as Map) : null,
  );

  final String id;
  final String payoutId;
  final String contentId;
  final int watchMinutes;
  final int rentalCount;
  final int adImpressions;
  final double revenueShare;
  final Map<String, dynamic>? content;

  String? get contentTitle => content?['title']?.toString();
  String? get contentType => content?['type']?.toString();

  Map<String, dynamic> toJson() => {
    'id': id,
    'payout_id': payoutId,
    'content_id': contentId,
    'watch_minutes': watchMinutes,
    'rental_count': rentalCount,
    'ad_impressions': adImpressions,
    'revenue_share': revenueShare,
    'contents': content,
  };

  PayoutDetailModel copyWith({double? revenueShare}) => PayoutDetailModel(
    id: id,
    payoutId: payoutId,
    contentId: contentId,
    watchMinutes: watchMinutes,
    rentalCount: rentalCount,
    adImpressions: adImpressions,
    revenueShare: revenueShare ?? this.revenueShare,
    content: content,
  );
}
