/// Pays (code ISO alpha-2).
class CountryModel {
  const CountryModel({this.code, this.name, this.zone, this.isActive});

  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
    code: json['code']?.toString(),
    name: json['name']?.toString(),
    zone: json['zone']?.toString(),
    isActive: json['is_active'] as bool?,
  );

  final String? code;
  final String? name;
  final String? zone;
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    if (code != null) 'code': code,
    if (name != null) 'name': name,
    if (zone != null) 'zone': zone,
    if (isActive != null) 'is_active': isActive,
  };

  CountryModel copyWith({String? code, String? name, String? zone, bool? isActive}) => CountryModel(
    code: code ?? this.code,
    name: name ?? this.name,
    zone: zone ?? this.zone,
    isActive: isActive ?? this.isActive,
  );
}
