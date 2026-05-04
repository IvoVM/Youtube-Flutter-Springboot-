import 'auth_user.dart';

/// Sesión global en memoria (token JWT + usuario).
///
/// Tras cerrar la app hay que volver a iniciar sesión; si quieres persistencia,
/// añade `shared_preferences` o `flutter_secure_storage`.
final class AppSession {
  AppSession._();

  static String? accessToken;
  static AuthUser? user;

  static bool get isAuthenticated =>
      accessToken != null && accessToken!.isNotEmpty;

  static void setSession({required String token, required AuthUser u}) {
    accessToken = token;
    user = u;
  }

  static void clear() {
    accessToken = null;
    user = null;
  }
}
