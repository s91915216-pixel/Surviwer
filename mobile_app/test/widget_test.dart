import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:surviwer/app/app.dart';
import 'package:surviwer/core/network/api_client.dart';

class _NoSavedSession implements ApiClient {
  @override
  Future<String?> readAccessToken() async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('foundation app renders without Firebase configuration', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(_NoSavedSession())],
        child: const VesselDraftSurveyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vessel Draft\nSurvey'), findsOneWidget);
    expect(find.text('Vessel Draft\nSurvey'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Work Offline'), findsOneWidget);
  });
}
