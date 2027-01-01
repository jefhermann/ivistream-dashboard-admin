/// Étapes d'un retrait producteur.
enum WithdrawalStatus {
  /// Demandé par le producteur, à valider.
  requested,

  /// Validé, envoi à faire ou à relancer.
  approved,

  /// Accepté par le fournisseur, en cours chez l'opérateur.
  processing,
  succeeded,
  failed,
  rejected,
  cancelled,

  /// Statut inconnu de cette version : aucune action proposée.
  unknown;

  static WithdrawalStatus fromApi(String? value) =>
      WithdrawalStatus.values.firstWhere((s) => s.name == value, orElse: () => WithdrawalStatus.unknown);

  /// Statuts acceptés par le filtre de l'API.
  static List<WithdrawalStatus> get filters => [
    for (final s in values)
      if (s != unknown) s,
  ];
}

/// Retrait d'un producteur, payé par transfert Mobile Money.
class WithdrawalModel {
  const WithdrawalModel({
    required this.id,
    required this.producerId,
    this.producerName,
    this.amount = 0,
    this.currency = 'XOF',
    this.status = WithdrawalStatus.unknown,
    this.isAdminInitiated = false,
    this.note,
    this.rejectionReason,
    this.payoutMethod = '',
    this.payoutPhone = '',
    this.payoutName,
    this.provider,
    this.providerPayoutId,
    this.feeAmount,
    this.operatorReference,
    this.lastError,
    this.sendUncertain = false,
    this.createdAt,
    this.reviewedAt,
    this.sentAt,
    this.completedAt,
    this.sendError,
  });

  factory WithdrawalModel.fromJson(Map<String, dynamic> json) => WithdrawalModel(
    id: json['id']?.toString() ?? '',
    producerId: json['producer_id']?.toString() ?? '',
    producerName: json['producers'] is Map ? (json['producers'] as Map)['name']?.toString() : null,
    amount: json['amount'] as num? ?? 0,
    currency: json['currency']?.toString() ?? 'XOF',
    status: WithdrawalStatus.fromApi(json['status']?.toString()),
    isAdminInitiated: json['initiated_by'] == 'admin',
    note: json['note']?.toString(),
    rejectionReason: json['rejection_reason']?.toString(),
    payoutMethod: json['payout_method']?.toString() ?? '',
    payoutPhone: json['payout_phone']?.toString() ?? '',
    payoutName: json['payout_name']?.toString(),
    provider: json['provider']?.toString(),
    providerPayoutId: json['provider_payout_id']?.toString(),
    feeAmount: json['fee_amount'] as num?,
    operatorReference: json['operator_reference']?.toString(),
    lastError: json['last_error']?.toString(),
    sendUncertain: json['send_uncertain'] as bool? ?? false,
    createdAt: json['created_at']?.toString(),
    reviewedAt: json['reviewed_at']?.toString(),
    sentAt: json['sent_at']?.toString(),
    completedAt: json['completed_at']?.toString(),
    sendError: json['send_error'] is Map ? (json['send_error'] as Map)['message']?.toString() : null,
  );

  final String id;
  final String producerId;
  final String? producerName;
  final num amount;
  final String currency;
  final WithdrawalStatus status;
  final bool isAdminInitiated;
  final String? note;
  final String? rejectionReason;

  // Bénéficiaire figé à la création.
  final String payoutMethod;
  final String payoutPhone;
  final String? payoutName;

  // Transfert
  final String? provider;
  final String? providerPayoutId;
  final num? feeAmount;
  final String? operatorReference;
  final String? lastError;

  /// Dernier envoi à l'issue inconnue : le transfert est peut-être parti.
  final bool sendUncertain;
  final String? createdAt;
  final String? reviewedAt;
  final String? sentAt;
  final String? completedAt;

  /// Renvoyé par l'API (HTTP 200) quand le retrait est validé mais pas envoyé.
  final String? sendError;

  bool get canReview => status == WithdrawalStatus.requested;
  bool get canSend => status == WithdrawalStatus.approved && providerPayoutId == null;
  bool get canRefresh => status == WithdrawalStatus.processing && providerPayoutId != null;
  bool get canResolve => status == WithdrawalStatus.approved || status == WithdrawalStatus.processing;

  /// Une demande en attente se refuse (avec motif) plutôt qu'elle ne s'annule.
  bool get canCancel => canSend && !sendUncertain;
}
