import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/network/api_client.dart';
import 'package:surviwer/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:surviwer/features/dashboard/presentation/pages/survey_history_page.dart';
import 'package:surviwer/features/dashboard/presentation/widgets/survey_history_skeleton.dart';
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
                'survey_type': 'History $i',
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
  for (final vesselHistory in [false, true]) {
    final screen = vesselHistory ? 'vessel history' : 'dashboard';
    String title(int id) => vesselHistory ? 'History $id' : 'Survey $id';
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
          child: MaterialApp(
            home: vesselHistory
                ? const SurveyHistoryPage(
                    vesselId: 'qa-vessel',
                    vesselName: 'QA',
                  )
                : const DashboardPage(),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> bottom(WidgetTester tester) async {
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
    }

    testWidgets('$screen skeleton then infinite ten + ten + one', (
      tester,
    ) async {
      final api = _PagesApi();
      await open(tester, api);
      expect(find.byType(SurveyHistorySkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(api.requests.single.query, containsPair('per_page', 10));
      expect(api.requests.single.query, containsPair('sort', 'desc'));
      expect(api.requests.single.query, containsPair('order_by', 'created_at'));
      api.requests[0].reply(21, 10);
      await tester.pumpAndSettle();
      expect(find.byType(SurveyHistorySkeleton), findsNothing);
      await bottom(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(api.requests[1].query['page'], 2);
      await bottom(tester);
      expect(api.requests.length, 2);
      api.requests[1].reply(11, 10);
      await tester.pumpAndSettle();
      await bottom(tester);
      expect(api.requests[2].query['page'], 3);
      api.requests[2].reply(1, 1);
      await tester.pumpAndSettle();
      await bottom(tester);
      await tester.pumpAndSettle();
      expect(find.text(title(1)), findsOneWidget);
      expect(api.requests.length, 3);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('1 / 3'), findsNothing);
      expect(find.byTooltip('Next 10 surveys'), findsNothing);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(0);
      await tester.pumpAndSettle();
      if (!vesselHistory) {
        expect(find.text(title(21)), findsOneWidget);
      } else {
        await tester.scrollUntilVisible(
          find.text(title(21)),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(title(21)), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('$screen search resets and ignores cancelled append', (
      tester,
    ) async {
      final api = _PagesApi();
      await open(tester, api);
      api.requests[0].reply(21, 10);
      await tester.pumpAndSettle();
      await bottom(tester);
      final older = api.requests[1];
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(0);
      await tester.pump();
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
      await bottom(tester);
      expect(find.text(title(99)), findsOneWidget);
      expect(find.text(title(11)), findsNothing);
    });

    testWidgets(
      '$screen append failure preserves cards and retries same page',
      (tester) async {
        final api = _PagesApi();
        await open(tester, api);
        api.requests[0].reply(21, 10);
        await tester.pumpAndSettle();
        await bottom(tester);
        api.requests[1].response.completeError(StateError('Offline'));
        await tester.pumpAndSettle();
        await bottom(tester);
        await tester.pumpAndSettle();
        expect(api.requests.length, 2);
        await tester.tap(find.text('Could not load more. Tap to retry'));
        await tester.pump();
        expect(api.requests[2].query['page'], 2);
        api.requests[2].reply(11, 10);
        await tester.pumpAndSettle();
        expect(find.text('Could not load more. Tap to retry'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
