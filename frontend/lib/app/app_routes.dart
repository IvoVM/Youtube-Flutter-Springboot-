import 'package:flutter/material.dart';

import '../features/auth/register/register.dart';

/// Nombres de rutas y mapa para [MaterialApp.routes].
abstract final class AppRoutes {
  AppRoutes._();

  static const String initial = '/';

  /// Registro de usuario.
  static const String register = '/register';

  static Map<String, WidgetBuilder> get routes => {
        initial: (_) => const RegisterScreen(),
        register: (_) => const RegisterScreen(),
      };
}
