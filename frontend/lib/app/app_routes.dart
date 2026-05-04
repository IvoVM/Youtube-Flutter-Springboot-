import 'package:flutter/material.dart';

import '../core/routing/app_route.dart';
import '../modules/auth/home/presentation/home_screen.dart';
import '../modules/auth/login/login.dart';
import '../modules/auth/register/register.dart';

/// Mapa [MaterialApp.routes] ligado a [AppRoute].
abstract final class AppRoutes {
  AppRoutes._();

  static String get initial => AppRoute.entry.path;

  static Map<String, WidgetBuilder> get routes => {
        AppRoute.login.path: (_) => const LoginScreen(),
        AppRoute.register.path: (_) => const RegisterScreen(),
        AppRoute.home.path: (_) => const HomeScreen(),
      };
}
