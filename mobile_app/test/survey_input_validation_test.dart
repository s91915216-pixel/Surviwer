import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/draft_survey/presentation/pages/new_survey_page.dart';
import 'package:surviwer/features/draft_survey/presentation/providers/active_survey_provider.dart';

void main() {
  testWidgets(
    'invalid survey numbers stay on the form without altering state',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: NewSurveyPage()),
        ),
      );
      final fields = find.byType(TextField);
      Future<void> fill(int index, String value) async {
        await tester.ensureVisible(fields.at(index));
        await tester.enterText(fields.at(index), value);
      }

      Future<void> start() async {
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Start Capture'));
        await tester.tap(find.text('Start Capture'));
        await tester.pumpAndSettle();
      }

      final before = container.read(activeSurveyProvider);
      await fill(0, '9');
      await start();
      expect(
        find.textContaining('Enter water density between'),
        findsOneWidget,
      );
      expect(container.read(activeSurveyProvider), same(before));
      await fill(0, '1.025');
      await fill(1, '-5');
      await start();
      expect(find.textContaining('non-negative B/L'), findsOneWidget);
      expect(container.read(activeSurveyProvider), same(before));
      await fill(1, '');
      await fill(2, 'NaN');
      await start();
      expect(find.textContaining('non-negative shore'), findsOneWidget);
      expect(container.read(activeSurveyProvider), same(before));
      expect(tester.takeException(), isNull);
    },
  );
}
