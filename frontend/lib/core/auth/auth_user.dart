/// Usuario autenticado (datos mínimos guardados en sesión).
final class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    this.name,
  });

  final int id;
  final String email;
  final String? name;

  factory AuthUser.fromLoginUserJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      name: json['name'] as String?,
    );
  }
}
