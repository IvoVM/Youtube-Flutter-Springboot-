import 'package:dio/dio.dart';

import '../auth/app_session.dart';
import '../config/environment.dart';

/// Cliente HTTP compartido (base URL, JSON y Bearer si hay sesión).
abstract final class AppDio {
  AppDio._();

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: '${Environment.apiBaseUrl}${Environment.apiPrefix}',
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AppSession.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
    return dio;
  }
}
