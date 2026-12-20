import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/features/admin/presentation/widgets/live_admin_page.dart';

class _AdminApi implements ApiClient {
  bool fail = false;
  final paths = <String>[];
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    paths.add(path);
    if (fail) throw StateError('Offline');
    final Map<String, dynamic> body = path.endsWith('/summary')
        ? {
            'vessels': 7,
            'active_members': 9,
            'surveys_this_month': 11,
            'needs_review': 3,
          }
        : path.endsWith('/users')
        ? {
            'users': [
              {
                'id': 8,
                'name': 'Server member',
                'role': 'surveyor',
                'approval_status': 'pending',
                'is_active': false,
              },
            ],
          }
        : path.endsWith('/surveys')
        ? {
            'data': [
              {
                'id': 'live-survey',
                'vessel': {'name': 'Server survey vessel'},
                'survey_date': '2026-12-20T00:00:00Z',
                'status': 'draft',
              },
            ],
            'last_page': 1,
          }
        : {
            'data': [
              {
                'id': 'live-vessel',
                'name': 'Server vessel',
                'imo_number': '1234567',
                'hydrostatic_points_count': 1140,
              },
            ],
            'last_page': 1,
          };
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: body as T,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(
    WidgetTester tester,
    _AdminApi api,
    AdminSection section,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(api)],
        child: MaterialApp(home: LiveAdminPage(section: section)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'admin overview displays server counts rather than demo records',
    (tester) async {
      final api = _AdminApi();
      await open(tester, api, AdminSection.overview);
      expect(api.paths.single, '/api/v1/admin/summary');
      expect(find.text('7'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('MV Ocean Star'), findsNothing);
      expect(find.text('Open web administration'), findsOneWidget);
    },
  );
  for (final entry in {
    AdminSection.fleet: 'Server vessel',
    AdminSection.stability: 'Server vessel',
    AdminSection.users: 'Server member',
    AdminSection.surveys: 'Server survey vessel',
  }.entries) {
    testWidgets(
      '${entry.key.name} displays live records and explicit statuses',
      (tester) async {
        await open(tester, _AdminApi(), entry.key);
        expect(find.text(entry.value), findsOneWidget);
        if (entry.key == AdminSection.users)
          expect(find.text('surveyor • pending • Inactive'), findsOneWidget);
        if (entry.key == AdminSection.stability)
          expect(find.textContaining('1140 hydrostatic rows'), findsOneWidget);
      },
    );
  }
  testWidgets(
    'failed live admin load shows retry with no fabricated fallback',
    (tester) async {
      final api = _AdminApi()..fail = true;
      await open(tester, api, AdminSection.overview);
      expect(
        find.textContaining('Could not load live records'),
        findsOneWidget,
      );
      expect(find.text('7'), findsNothing);
      api.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('7'), findsOneWidget);
      expect(api.paths.length, 2);
    },
  );
}
