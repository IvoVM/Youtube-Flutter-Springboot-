import 'package:dio/dio.dart';

import '../config/environment.dart';

/// Cliente HTTP compartido (base URL y cabeceras por defecto).
abstract final class AppDio {
  AppDio._();

  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: '${Environment.apiBaseUrl}${Environment.apiPrefix}',
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      ),
    );
  }
}
