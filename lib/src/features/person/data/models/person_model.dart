/// Personne du casting (réalisateur, acteur…).
class PersonModel {
  const PersonModel({this.id, this.name, this.bio, this.photoUrl, this.role, this.isActive});

  factory PersonModel.fromJson(Map<String, dynamic> json) => PersonModel(
    id: json['id']?.toString(),
    name: json['name']?.toString(),
    bio: json['bio']?.toString(),
    photoUrl: json['photo_url']?.toString(),
    role: json['role']?.toString(),
    isActive: json['is_active'] as bool?,
  );

  final String? id;
  final String? name;
  final String? bio;
  final String? photoUrl;

  /// director | actor (dans le contexte d'un contenu)
  final String? role;
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (bio != null) 'bio': bio,
    if (photoUrl != null) 'photo_url': photoUrl,
    if (role != null) 'role': role,
    if (isActive != null) 'is_active': isActive,
  };

  PersonModel copyWith({String? id, String? name, String? bio, String? photoUrl, String? role, bool? isActive}) =>
      PersonModel(
        id: id ?? this.id,
        name: name ?? this.name,
        bio: bio ?? this.bio,
        photoUrl: photoUrl ?? this.photoUrl,
        role: role ?? this.role,
        isActive: isActive ?? this.isActive,
      );
}
