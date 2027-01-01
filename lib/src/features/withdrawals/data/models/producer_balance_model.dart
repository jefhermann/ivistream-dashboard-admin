/// Compte Mobile Money sur lequel un producteur reçoit ses retraits.
class PayoutAccountModel {
  const PayoutAccountModel({required this.method, required this.phone, this.name});

  factory PayoutAccountModel.fromJson(Map<String, dynamic> json) => PayoutAccountModel(
    method: json['payment_method']?.toString() ?? '',
    phone: json['phone']?.toString() ?? '',
    name: json['name']?.toString(),
  );

  /// Moyens acceptés par l'API (Côte d'Ivoire).
  static const methods = ['orange_ci', 'mtn_ci', 'moov_ci', 'wave_ci'];

  static final RegExp _phone = RegExp(r'^\+\d{8,15}$');

  /// Retire espaces, points et tirets, comme l'API.
  static String cleanPhone(String value) => value.replaceAll(RegExp(r'[\s.-]'), '');

  static bool isValidPhone(String value) => _phone.hasMatch(cleanPhone(value));

  final String method;

  /// Format international (+225…).
  final String phone;
  final String? name;

  /// Corps attendu par l'API (camelCase).
  Map<String, dynamic> toJson() => {
    'paymentMethod': method,
    'phone': cleanPhone(phone),
    if (name != null && name!.trim().isNotEmpty) 'name': name!.trim(),
  };
}

/// Solde retirable d'un producteur.
class ProducerBalanceModel {
  const ProducerBalanceModel({
    this.credited = 0,
    this.reserved = 0,
    this.withdrawn = 0,
    this.available = 0,
    this.minWithdrawal = 0,
    this.currency = 'XOF',
    this.account,
  });

  factory ProducerBalanceModel.fromJson(Map<String, dynamic> json) => ProducerBalanceModel(
    credited: json['credited'] as num? ?? 0,
    reserved: json['reserved'] as num? ?? 0,
    withdrawn: json['withdrawn'] as num? ?? 0,
    available: json['available'] as num? ?? 0,
    minWithdrawal: json['min_withdrawal'] as num? ?? 0,
    currency: json['currency']?.toString() ?? 'XOF',
    account: json['payout_account'] is Map
        ? PayoutAccountModel.fromJson(Map<String, dynamic>.from(json['payout_account'] as Map))
        : null,
  );

  /// Parts des mois figés.
  final num credited;

  /// Retraits demandés ou en cours.
  final num reserved;
  final num withdrawn;
  final num available;
  final num minWithdrawal;
  final String currency;
  final PayoutAccountModel? account;

  bool get canWithdraw => account != null && available > 0 && available >= minWithdrawal;
}

/// Solde du compte de transferts chez le fournisseur.
class ProviderBalanceModel {
  const ProviderBalanceModel({required this.provider, this.balance});

  factory ProviderBalanceModel.fromJson(Map<String, dynamic> json) =>
      ProviderBalanceModel(provider: json['provider']?.toString() ?? '', balance: _format(json['balance']));

  final String provider;

  /// Montant lisible ; `null` si le format du fournisseur n'est pas reconnu.
  final String? balance;

  /// xPaye : `[{currency, available}]` ; PaiementPro : `{balance | amount, currency}`.
  static String? _format(Object? raw) {
    String line(Map<dynamic, dynamic> m) =>
        [m['available'] ?? m['balance'] ?? m['amount'], m['currency']].nonNulls.join(' ').trim();
    final text = switch (raw) {
      final List<dynamic> list =>
        list.whereType<Map<dynamic, dynamic>>().map(line).where((s) => s.isNotEmpty).join(', '),
      final Map<dynamic, dynamic> map when map['balance'] != null || map['amount'] != null => line(map),
      _ => '',
    };
    return text.isEmpty ? null : text;
  }
}
