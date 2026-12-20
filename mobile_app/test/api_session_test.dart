import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/core/errors/app_exception.dart';
import 'package:surviwer/core/storage/secure_storage_service.dart';

class _MemoryStorage extends SecureStorageService {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class _ResponseAdapter implements HttpClientAdapter {
  _ResponseAdapter(this.status, this.body);
  final int status;
  final String body;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
  @override
  void close({bool force = false}) {}
}

void main() {
  test('expired API sessions clear bearer and cached identity', () async {
    final storage = _MemoryStorage();
    final api = ApiClient(storage);
    await api.saveAccessToken('token');
    await api.saveCachedUser({'id': 1, 'role': 'user', 'is_active': true});
    api.dio.httpClientAdapter = _ResponseAdapter(
      401,
      '{"message":"Session expired"}',
    );
    await expectLater(
      api.get<dynamic>('/api/v1/auth/me'),
      throwsA(isA<ApiException>()),
    );
    expect(await api.readAccessToken(), isNull);
    expect(await api.readCachedUser(), isNull);
  });
  test(
    'cancelled searches are distinguishable from offline/API failures',
    () async {
      final api = ApiClient(_MemoryStorage());
      final token = CancelToken()..cancel();
      await expectLater(
        api.get<dynamic>('/api/v1/surveys', cancelToken: token),
        throwsA(isA<RequestCancelledException>()),
      );
    },
  );
  test(
    'reports reject a successful HTTP response containing non-PDF data',
    () async {
      final api = ApiClient(_MemoryStorage());
      api.dio.httpClientAdapter = _ResponseAdapter(200, 'not a PDF');
      await expectLater(
        api.getBytes('/report.pdf'),
        throwsA(isA<ApiException>()),
      );
    },
  );
  test(
    'invalid server identity cannot clear the current account data',
    () async {
      final storage = _MemoryStorage();
      var cleaned = 0;
      final api = ApiClient(
        storage,
        onAccountSwitch: () async {
          cleaned++;
        },
      );
      await api.saveCachedUser({'id': 1});
      await expectLater(api.saveCachedUser({}), throwsStateError);
      expect(cleaned, 0);
      expect((await api.readCachedUser())?['id'], 1);
    },
  );
  test('account switching requires explicit device data cleanup', () async {
    final storage = _MemoryStorage();
    var cleaned = 0;
    final api = ApiClient(
      storage,
      onAccountSwitch: () async {
        cleaned++;
      },
    );
    await api.saveCachedUser({'id': 1});
    await api.saveCachedUser({'id': 1});
    expect(cleaned, 0);
    await api.saveCachedUser({'id': 2});
    expect(cleaned, 1);
  });
}
