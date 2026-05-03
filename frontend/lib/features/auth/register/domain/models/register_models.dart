final class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    this.displayName,
  });

  final String email;
  final String password;
  final String? displayName;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        if (displayName != null) 'displayName': displayName,
      };
}

final class RegisterResult {
  const RegisterResult({
    required this.ok,
    this.message,
    this.rawBody,
  });

  final bool ok;
  final String? message;
  final String? rawBody;
}
