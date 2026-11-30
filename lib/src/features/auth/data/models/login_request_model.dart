/// Corps de `POST /admin/login`. Jamais persisté.
class LoginRequestModel {
  const LoginRequestModel({required this.email, required this.password});

  factory LoginRequestModel.fromJson(Map<String, dynamic> json) =>
      LoginRequestModel(email: json['email'] as String? ?? '', password: json['password'] as String? ?? '');

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'email': email, 'password': password};

  LoginRequestModel copyWith({String? email, String? password}) =>
      LoginRequestModel(email: email ?? this.email, password: password ?? this.password);
}
