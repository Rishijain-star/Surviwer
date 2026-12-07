import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage_service.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(secureStorageServiceProvider)),
);

class ApiClient {
  ApiClient(this._secureStorage)
    : dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: AppConfig.apiConnectTimeout,
          receiveTimeout: AppConfig.apiReceiveTimeout,
          headers: <String, Object>{'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(_accessTokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static const _accessTokenKey = 'laravel_access_token';
  static const _cachedUserKey = 'cached_authenticated_user';

  final SecureStorageService _secureStorage;
  final Dio dio;

  Future<void> saveAccessToken(String token) =>
      _secureStorage.write(_accessTokenKey, token);

  Future<void> clearAccessToken() => _secureStorage.delete(_accessTokenKey);

  Future<String?> readAccessToken() => _secureStorage.read(_accessTokenKey);

  Future<void> saveCachedUser(Map<String, dynamic> user) =>
      _secureStorage.write(_cachedUserKey, jsonEncode(user));

  Future<Map<String, dynamic>?> readCachedUser() async {
    final raw = await _secureStorage.read(_cachedUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCachedUser() => _secureStorage.delete(_cachedUserKey);

  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
  }) async {
    try {
      return await dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> post<T>(String path, {Object? data}) async {
    try {
      return await dio.post<T>(path, data: data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> postMultipart<T>(
    String path, {
    required String filePath,
    String fieldName = 'media',
  }) async {
    try {
      final form = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
      });
      return await dio.post<T>(path, data: form);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> put<T>(String path, {Object? data}) async {
    try {
      return await dio.put<T>(path, data: data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> delete<T>(String path, {Object? data}) async {
    try {
      return await dio.delete<T>(path, data: data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
    final data = error.response?.data;
    String? serverMessage;
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.trim().isNotEmpty) {
        serverMessage = msg.trim();
      }
    }
    if (serverMessage == null &&
        (error.response?.statusCode == 401 ||
            error.response?.statusCode == 422)) {
      serverMessage =
          'Invalid credentials. Please check your username/email and password.';
    }
    return ApiException(
      serverMessage ?? error.message ?? 'The request could not be completed.',
      cause: error,
      statusCode: error.response?.statusCode,
    );
  }
}
