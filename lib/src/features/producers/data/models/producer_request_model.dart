/// Corps de création / mise à jour d'un producteur (camelCase côté API).
class ProducerRequestModel {
  const ProducerRequestModel({
    this.name,
    this.description,
    this.countryCode,
    this.logoUrl,
    this.isVerified,
    this.contact,
    this.email,
  });

  factory ProducerRequestModel.fromJson(Map<String, dynamic> json) => ProducerRequestModel(
    name: json['name'] as String?,
    description: json['description'] as String?,
    countryCode: json['countryCode'] as String?,
    logoUrl: json['logoUrl'] as String?,
    isVerified: json['isVerified'] as bool?,
    contact: json['contact'] as String?,
    email: json['email'] as String?,
  );

  final String? name;
  final String? description;
  final String? countryCode;
  final String? logoUrl;
  final bool? isVerified;
  final String? contact;
  final String? email;

  Map<String, dynamic> toJson() => {
    if (name != null) 'name': name,
    if (description != null) 'description': description,
    if (countryCode != null) 'countryCode': countryCode,
    if (logoUrl != null) 'logoUrl': logoUrl,
    if (isVerified != null) 'isVerified': isVerified,
    if (contact != null) 'contact': contact,
    if (email != null) 'email': email,
  };

  ProducerRequestModel copyWith({String? name, bool? isVerified}) => ProducerRequestModel(
    name: name ?? this.name,
    description: description,
    countryCode: countryCode,
    logoUrl: logoUrl,
    isVerified: isVerified ?? this.isVerified,
    contact: contact,
    email: email,
  );
}
