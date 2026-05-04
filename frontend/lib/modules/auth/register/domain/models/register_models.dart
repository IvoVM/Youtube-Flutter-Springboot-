final class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    this.name,
  });

  final String email;
  final String password;
  final String? name;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        if (name != null) 'name': name,
      };
}

final class RegisterResult {
  const RegisterResult({
    required this.ok,
    this.message,
    this.rawBody,
    this.accessToken,
    this.userId,
    this.userEmail,
  });

  final bool ok;
  final String? message;
  final String? rawBody;

  /// Solo cuando [ok] es verdadero y el backend devolvió token.
  final String? accessToken;
  final int? userId;
  final String? userEmail;
}
