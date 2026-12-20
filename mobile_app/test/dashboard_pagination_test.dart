import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:surviwer/features/draft_survey/presentation/providers/active_survey_provider.dart';

class _PageRequest {
  _PageRequest(this.query, this.cancelToken);
  final Map<String, Object?> query;
  final CancelToken? cancelToken;
  final response = Completer<Response<Map<String, dynamic>>>();
  void reply(int newest, int count, {int total = 21}) {
    final page = query['page'] as int;
    response.complete(
      Response(
        requestOptions: RequestOptions(path: '/api/v1/surveys'),
        data: {
          'data': [
            for (var i = newest; i > newest - count; i--)
              {
                'id': 'qa-$i',
                'vessel': {'name': 'Survey $i', 'imo_number': 'QA-$i'},
                'survey_date': '2026-12-20',
                'survey_type': 'QA test',
                'status': 'draft',
              },
          ],
          'current_page': page,
          'last_page': (total / 10).ceil(),
          'total': total,
        },
      ),
    );
  }
}

class _PagesApi implements ApiClient {
  final requests = <_PageRequest>[];
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (path.endsWith('/auth/me'))
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data:
            {
                  'user': {
                    'id': 1,
                    'name': 'QA user',
                    'role': 'user',
                    'is_active': true,
                  },
                }
                as T,
      );
    final request = _PageRequest(Map.from(queryParameters!), cancelToken);
    requests.add(request);
    return await request.response.future as Response<T>;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoPendingSync extends ActiveSurveyNotifier {
  @override
  Future<int> syncPendingSurveys() async => 0;
}

void main() {
  Future<void> open(WidgetTester tester, _PagesApi api) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(api),
          activeSurveyProvider.overrideWith(_NoPendingSync.new),
          savedCaptureDraftsProvider.overrideWith(
            (ref) => const Stream.empty(),
          ),
        ],
        child: const MaterialApp(home: DashboardPage()),
      ),
    );
    await tester.pump();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.ensureVisible(find.byTooltip('Next 10 surveys'));
    await tester.tap(find.byTooltip('Next 10 surveys'));
    await tester.pump();
  }

  testWidgets('loads latest ten with spinner and pages 11–20 then 21', (
    tester,
  ) async {
    final api = _PagesApi();
    await open(tester, api);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(api.requests.single.query, containsPair('per_page', 10));
    expect(api.requests.single.query, containsPair('sort', 'desc'));
    expect(api.requests.single.query, containsPair('order_by', 'created_at'));
    api.requests[0].reply(21, 10);
    await tester.pumpAndSettle();
    expect(find.text('1–10 of 21'), findsOneWidget);
    expect(find.text('Survey 21'), findsOneWidget);
    expect(find.text('Survey 11'), findsNothing);
    await next(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(api.requests[1].query['page'], 2);
    api.requests[1].reply(11, 10);
    await tester.pumpAndSettle();
    expect(find.text('11–20 of 21'), findsOneWidget);
    expect(find.text('Survey 21'), findsNothing);
    expect(find.text('Survey 11'), findsOneWidget);
    await next(tester);
    api.requests[2].reply(1, 1);
    await tester.pumpAndSettle();
    expect(find.text('21–21 of 21'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is IconButton && widget.tooltip == 'Next 10 surveys',
            ),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('new search resets page and ignores an older page response', (
    tester,
  ) async {
    final api = _PagesApi();
    await open(tester, api);
    api.requests[0].reply(21, 10);
    await tester.pumpAndSettle();
    await next(tester);
    final older = api.requests[1];
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'needle');
    await tester.pump(const Duration(milliseconds: 400));
    final search = api.requests.last;
    expect(search.query['page'], 1);
    expect(search.query['search'], 'needle');
    expect(older.cancelToken!.isCancelled, isTrue);
    search.reply(99, 1, total: 1);
    await tester.pumpAndSettle();
    older.reply(11, 10);
    await tester.pumpAndSettle();
    expect(find.text('Survey 99'), findsOneWidget);
    expect(find.text('Survey 11'), findsNothing);
    expect(find.text('1–1 of 1'), findsOneWidget);
  });
}
