/// Genre de contenu (Action, Drame…).
class GenreModel {
  const GenreModel({this.id, this.name, this.slug, this.isActive});

  factory GenreModel.fromJson(Map<String, dynamic> json) => GenreModel(
    id: json['id']?.toString(),
    name: json['name']?.toString(),
    slug: json['slug']?.toString(),
    isActive: json['is_active'] as bool?,
  );

  final String? id;
  final String? name;
  final String? slug;
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (slug != null) 'slug': slug,
    if (isActive != null) 'is_active': isActive,
  };

  GenreModel copyWith({String? id, String? name, String? slug, bool? isActive}) => GenreModel(
    id: id ?? this.id,
    name: name ?? this.name,
    slug: slug ?? this.slug,
    isActive: isActive ?? this.isActive,
  );
}
