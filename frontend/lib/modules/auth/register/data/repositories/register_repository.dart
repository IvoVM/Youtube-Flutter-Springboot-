import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../../core/config/environment.dart';
import '../../../../../core/network/app_dio.dart';
import '../../domain/models/register_models.dart';
import '../../domain/repositories/register_repository.dart' as domain;

final class RegisterRepository implements domain.RegisterRepository {
  RegisterRepository({Dio? dio})
      : _dio = dio ?? AppDio.create(),
        _ownsDio = dio == null;

  final Dio _dio;
  final bool _ownsDio;

  @override
  Future<RegisterResult> register(RegisterRequest request) async {
    try {
      final response = await _dio.post<dynamic>(
        Environment.registerPath,
        data: request.toJson(),
      );
      final data = response.data;
      String? token;
      int? uid;
      String? mail;
      if (data is Map<String, dynamic>) {
        token = data['accessToken']?.toString();
        final idRaw = data['id'];
        if (idRaw is num) uid = idRaw.toInt();
        mail = data['email']?.toString();
      }
      return RegisterResult(
        ok: true,
        message: 'Cuenta creada',
        rawBody: _serializeBody(response.data),
        accessToken: token,
        userId: uid,
        userEmail: mail,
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
      return RegisterResult(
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
