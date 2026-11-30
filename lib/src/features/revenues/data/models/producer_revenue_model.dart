/// Revenus cumulés d'un producteur.
class ProducerRevenueModel {
  const ProducerRevenueModel({
    required this.producerId,
    this.producerName,
    this.producerLogo,
    this.totalGross = 0,
    this.totalProducer = 0,
    this.totalPlatform = 0,
  });

  factory ProducerRevenueModel.fromJson(Map<String, dynamic> json) => ProducerRevenueModel(
    producerId: json['producer_id']?.toString() ?? '',
    producerName: json['producer_name']?.toString(),
    producerLogo: json['producer_logo']?.toString(),
    totalGross: (json['total_gross'] as num?)?.toDouble() ?? 0,
    totalProducer: (json['total_producer'] as num?)?.toDouble() ?? 0,
    totalPlatform: (json['total_platform'] as num?)?.toDouble() ?? 0,
  );

  final String producerId;
  final String? producerName;
  final String? producerLogo;
  final double totalGross;
  final double totalProducer;
  final double totalPlatform;

  Map<String, dynamic> toJson() => {
    'producer_id': producerId,
    'producer_name': producerName,
    'producer_logo': producerLogo,
    'total_gross': totalGross,
    'total_producer': totalProducer,
    'total_platform': totalPlatform,
  };

  ProducerRevenueModel copyWith({String? producerName}) => ProducerRevenueModel(
    producerId: producerId,
    producerName: producerName ?? this.producerName,
    producerLogo: producerLogo,
    totalGross: totalGross,
    totalProducer: totalProducer,
    totalPlatform: totalPlatform,
  );
}
