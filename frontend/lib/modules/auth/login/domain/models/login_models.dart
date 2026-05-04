final class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

final class LoginResult {
  const LoginResult({
    required this.ok,
    this.message,
    this.rawBody,
    this.accessToken,
    this.userJson,
  });

  final bool ok;
  final String? message;
  final String? rawBody;
  final String? accessToken;

  /// Map `user` del JSON de login; solo si [ok].
  final Map<String, dynamic>? userJson;
}
