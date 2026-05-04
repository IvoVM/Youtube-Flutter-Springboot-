import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../../core/config/environment.dart';
import '../../../../../core/network/app_dio.dart';
import '../../domain/models/login_models.dart';
import '../../domain/repositories/login_repository.dart' as domain;

final class LoginRepository implements domain.LoginRepository {
  LoginRepository({Dio? dio})
      : _dio = dio ?? AppDio.create(),
        _ownsDio = dio == null;

  final Dio _dio;
  final bool _ownsDio;

  @override
  Future<LoginResult> login(LoginRequest request) async {
    try {
      final response = await _dio.post<dynamic>(
        Environment.loginPath,
        data: request.toJson(),
      );
      final data = response.data;
      String? token;
      Map<String, dynamic>? userMap;
      if (data is Map<String, dynamic>) {
        token = data['accessToken']?.toString();
        final u = data['user'];
        if (u is Map<String, dynamic>) userMap = u;
      }
      return LoginResult(
        ok: true,
        message: 'Sesión iniciada',
        rawBody: _serializeBody(response.data),
        accessToken: token,
        userJson: userMap,
      );
    } on DioException catch (e) {
      final response = e.response;
      final text = _serializeBody(response?.data);

      String? message;
      final data = response?.data;
      if (data is Map<String, dynamic>) {
        message = data['message']?.toString() ??
            data['error']?.toString() ??
            data['detail']?.toString();
      } else if (data is String && data.isNotEmpty) {
        message = data;
      }

      final code = response?.statusCode;
      return LoginResult(
        ok: false,
        message: message ?? 'Error ${code ?? e.message ?? 'desconocido'}',
        rawBody: text,
      );
    }
  }

  static String? _serializeBody(Object? data) {
    if (data == null) return null;
    if (data is String) return data.isEmpty ? null : data;
    if (data is Map<String, dynamic>) return jsonEncode(data);
    return data.toString();
  }

  @override
  void dispose() {
    if (_ownsDio) _dio.close();
  }
}
