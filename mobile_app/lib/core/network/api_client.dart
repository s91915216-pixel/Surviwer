import '../../features/authentication/domain/entities/session_policy.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../app/config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage_service.dart';
import '../storage/account_retention.dart';
import '../storage/local_database/database_provider.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    ref.watch(secureStorageServiceProvider),
    onAccountSwitch: () async {
      final db = ref.read(appDatabaseProvider);
      if ((await db.select(db.syncQueueEntries).get()).isNotEmpty) {
        throw StateError(
          'Another account has pending surveys on this device. Sign in as that account and sync or explicitly clear its data before switching.',
        );
      }
      await clearAccountData(db);
    },
  ),
);

final sessionRevision = ValueNotifier<int>(0);

class ApiClient {
  ApiClient(this._secureStorage, {this.onAccountSwitch})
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
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 ||
              error.response?.statusCode == 403) {
            await clearAccessToken();
            await clearCachedUser();
          }
          handler.next(error);
        },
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
  final Future<void> Function()? onAccountSwitch;
  final Dio dio;

  Future<void> saveAccessToken(String token) =>
      _secureStorage.write(_accessTokenKey, token);

  Future<void> clearAccessToken() async {
    await _secureStorage.delete(_accessTokenKey);
    sessionRevision.value++;
  }

  Future<String?> readAccessToken() => _secureStorage.read(_accessTokenKey);

  Future<void> saveCachedUser(Map<String, dynamic> user) async {
    final id = user['id'];
    if (id == null || id.toString().trim().isEmpty) {
      throw StateError('The server returned an invalid account identity.');
    }
    final owner = await _secureStorage.read('local_data_owner');
    if (owner != null && owner != user['id'].toString()) {
      if (onAccountSwitch == null)
        throw StateError(
          'Account data must be cleared before switching users.',
        );
      await onAccountSwitch!();
    }
    await _secureStorage.write('local_data_owner', user['id'].toString());
    await _secureStorage.write(
      _cachedUserKey,
      jsonEncode({
        ...user,
        '_validated_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  Future<bool> hasValidOfflineSession() async {
    return SessionPolicy.permitsOffline(
      await readCachedUser(),
      await readAccessToken(),
      DateTime.now().toUtc(),
    );
  }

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
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) throw const RequestCancelledException();
      throw _mapError(error);
    }
  }

  Future<List<int>> getBytes(String path) async {
    try {
      final response = await dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': 'application/pdf'},
        ),
      );
      if (response.data == null)
        throw const ApiException('The server returned an empty report.');
      if (response.data!.length < 5 ||
          String.fromCharCodes(response.data!.take(5)) != '%PDF-') {
        throw const ApiException(
          'The server did not return a valid PDF report.',
        );
      }
      return response.data!;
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
