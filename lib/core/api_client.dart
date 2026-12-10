import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static VoidCallback? onUnauthorized;
  static const FlutterSecureStorage storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );

  static String get baseUrl {
    if (kDebugMode && kIsWeb && (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')) {
      return 'http://localhost:8006/api';
    }
    return 'https://www.astroziva.com/api';
  }

  static String formatError(Object err) {
    if (err is DioException) {
      final data = err.response?.data;
      if (data is Map) {
        final msg = (data['error'] ?? data['message'] ?? '').toString().trim();
        if (msg.isNotEmpty) return msg;
      }
      if (err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.receiveTimeout ||
          err.type == DioExceptionType.sendTimeout) {
        return 'Request timed out. Please check your internet connection.';
      }
      if (err.type == DioExceptionType.connectionError) {
        return 'No internet connection. Please check your network.';
      }
      final code = err.response?.statusCode;
      if (code == 401) return 'Session expired. Please sign in again.';
      if (code != null) return 'Server error ($code). Please try again.';
    }
    return err.toString().replaceFirst('Exception: ', '');
  }

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  ));

  ApiClient() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: 'jwt_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
          options.headers['X-Auth-Token'] = token;
        }
        return handler.next(options);
      },
      onError: (err, handler) async {
        if (err.response?.statusCode == 401) {
          await storage.delete(key: 'jwt_token');
          onUnauthorized?.call();
        }
        return handler.next(err);
      },
    ));
  }

  Dio get client => _dio;
}
