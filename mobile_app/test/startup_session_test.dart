import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:surviwer/core/errors/app_exception.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/features/dashboard/presentation/pages/home_page.dart';

class _StartupApi implements ApiClient {
  final token = Completer<String?>();
  final response = Completer<Response<Map<String, dynamic>>>();
  bool offlineAllowed = false;
  bool cleared = false;
  String cachedRole = 'user';
  int sessionRequests = 0;
  @override
  Future<String?> readAccessToken() => token.future;
  @override
  Future<Map<String, dynamic>?> readCachedUser() async => {'role': cachedRole};
  @override
  Future<bool> hasValidOfflineSession() async => offlineAllowed;
  @override
  Future<void> clearAccessToken() async {
    cleared = true;
  }

  @override
  Future<void> clearCachedUser() async {}
  @override
  Future<void> saveCachedUser(Map<String, dynamic> user) async {}
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    sessionRequests++;
    return await response.future as Response<T>;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(
    WidgetTester tester,
    _StartupApi api, {
    bool rejectDashboard = false,
  }) async {
    final router = GoRouter(
      initialLocation: '/startup',
      routes: [
        GoRoute(
          path: '/startup',
          builder: (context, state) => const HomePage(restoreSession: true),
        ),
        GoRoute(
          name: 'home',
          path: '/',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          name: 'dashboard',
          path: '/dashboard',
          redirect: rejectDashboard ? (context, state) => '/' : null,
          builder: (context, state) =>
              const Scaffold(body: Text('Restored dashboard')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(api)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Login'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  }

  void accept(_StartupApi api) => api.response.complete(
    Response(
      requestOptions: RequestOptions(path: '/api/v1/auth/me'),
      data: {
        'user': {'id': 1, 'role': 'user', 'is_active': true},
      },
    ),
  );

  testWidgets('logged-out startup resolves splash to login', (tester) async {
    final api = _StartupApi();
    await open(tester, api);
    api.token.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(api.sessionRequests, 0);
  });
  testWidgets('slow saved-session check never renders login before dashboard', (
    tester,
  ) async {
    final api = _StartupApi();
    await open(tester, api);
    api.token.complete('saved-token');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Login'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    accept(api);
    await tester.pumpAndSettle();
    expect(find.text('Restored dashboard'), findsOneWidget);
    expect(find.text('Login'), findsNothing);
  });
  testWidgets('rejected session clears token and shows login', (tester) async {
    final api = _StartupApi();
    await open(tester, api);
    api.token.complete('expired-token');
    await tester.pump();
    api.response.completeError(const ApiException('Expired', statusCode: 401));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(api.cleared, isTrue);
  });
  for (final allowed in [true, false]) {
    testWidgets('offline startup respects cached authorization: $allowed', (
      tester,
    ) async {
      final api = _StartupApi()..offlineAllowed = allowed;
      await open(tester, api);
      api.token.complete('saved-token');
      await tester.pump();
      api.response.completeError(const ApiException('Offline'));
      await tester.pumpAndSettle();
      expect(
        find.text(allowed ? 'Restored dashboard' : 'Login'),
        findsOneWidget,
      );
    });
  }
  testWidgets('dashboard redirect rejection cannot leave splash stuck', (
    tester,
  ) async {
    final api = _StartupApi();
    await open(tester, api, rejectDashboard: true);
    api.token.complete('saved-token');
    await tester.pump();
    accept(api);
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
  testWidgets('changed cached role requires a new login', (tester) async {
    final api = _StartupApi()..cachedRole = 'admin';
    await open(tester, api);
    api.token.complete('saved-token');
    await tester.pump();
    accept(api);
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(api.cleared, isTrue);
  });
}
