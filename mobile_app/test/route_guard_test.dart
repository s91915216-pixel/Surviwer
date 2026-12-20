import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/app/router/app_router.dart';
import 'package:surviwer/core/errors/app_exception.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/core/storage/local_database/app_database.dart';
import 'package:surviwer/core/storage/local_database/database_provider.dart';
import 'package:surviwer/features/draft_survey/presentation/providers/active_survey_provider.dart';

class _RouteApi implements ApiClient {
  _RouteApi({
    this.token,
    this.role = 'user',
    this.cachedRole,
    this.offline = false,
  });
  String? token;
  final String role;
  final String? cachedRole;
  final bool offline;
  @override
  Future<String?> readAccessToken() async => token;
  @override
  Future<Map<String, dynamic>?> readCachedUser() async => token == null
      ? null
      : {'id': 1, 'role': cachedRole ?? role, 'is_active': true};
  @override
  Future<void> saveCachedUser(Map<String, dynamic> user) async {}
  @override
  Future<void> clearAccessToken() async {
    token = null;
  }

  @override
  Future<void> clearCachedUser() async {}
  @override
  Future<bool> hasValidOfflineSession() async =>
      token != null && role != 'admin';
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (offline)
      throw const ApiException('Connection unavailable', statusCode: 503);
    final data = path.endsWith('/auth/me')
        ? {
            'user': {
              'id': 1,
              'name': 'Test',
              'role': role,
              'is_active': true,
              'approval_status': 'approved',
            },
          }
        : {'data': <dynamic>[], 'last_page': 1};
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: data as T,
      statusCode: 200,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(WidgetTester tester, _RouteApi api, String path) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(api),
          appDatabaseProvider.overrideWithValue(db),
          savedCaptureDraftsProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();
    appRouter.go(path);
    await tester.pumpAndSettle();
  }

  testWidgets('unauthenticated deep links cannot open admin or survey pages', (
    tester,
  ) async {
    final api = _RouteApi();
    await open(tester, api, '/admin');
    expect(appRouter.routeInformationProvider.value.uri.path, '/');
    appRouter.go('/survey-report');
    await tester.pumpAndSettle();
    expect(appRouter.routeInformationProvider.value.uri.path, '/');
  });
  testWidgets('normal users are redirected away from administrator screens', (
    tester,
  ) async {
    await open(tester, _RouteApi(token: 'token'), '/admin/fleet');
    expect(appRouter.routeInformationProvider.value.uri.path, '/dashboard');
  });
  testWidgets(
    'cached administrators cannot enter admin pages without server authorization',
    (tester) async {
      await open(
        tester,
        _RouteApi(token: 'token', role: 'admin', offline: true),
        '/admin',
      );
      expect(appRouter.routeInformationProvider.value.uri.path, '/');
    },
  );
  testWidgets('a changed server role requires reauthentication', (
    tester,
  ) async {
    final api = _RouteApi(token: 'token', role: 'user', cachedRole: 'admin');
    await open(tester, api, '/profile');
    expect(appRouter.routeInformationProvider.value.uri.path, '/');
    expect(api.token, isNull);
  });
}
