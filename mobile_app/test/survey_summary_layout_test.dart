import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/draft_survey/domain/services/draft_survey_calculator.dart';
import 'package:surviwer/features/draft_survey/presentation/pages/survey_summary_page.dart';
import 'package:surviwer/features/draft_survey/presentation/providers/active_survey_provider.dart';
import 'package:surviwer/features/ships/domain/entities/ship.dart';

class _SummaryFixture extends ActiveSurveyNotifier {
  @override
  ActiveSurveyState build() => ActiveSurveyState(
    surveyId: 'QA-LAYOUT',
    ship: const Ship(
      id: 'qa',
      name: 'QA vessel',
      imo: 'QA-ONLY',
      alignment: Alignment.center,
      lbpM: 95,
      lbmM: 95,
      lightshipMt: 1000,
      forwardMarkDistanceM: 0,
      midMarkDistanceM: 0,
      aftMarkDistanceM: 0,
    ),
    surveyDate: DateTime(2026, 12, 20),
    port: 'QA port',
    surveyType: 'Draft Survey',
    alongsideSide: 'port',
    density: 1.025,
    blCargoMt: 9000,
    shoreScaleCargoMt: 9000,
    readings: {
      for (final code in ['FP', 'FS', 'MP', 'MS', 'AP', 'AS'])
        code: StationReadingRecord(
          stationCode: code,
          stationName: code,
          reading: 5,
          confidence: 0,
          capturedAt: DateTime(2026),
        ),
    },
    hydrostaticTable: const [
      HydrostaticPoint(
        draft: 1,
        displacement: 2000,
        lcf: 0,
        tpc: 20,
        mctc: 100,
      ),
      HydrostaticPoint(
        draft: 10,
        displacement: 20000,
        lcf: 0,
        tpc: 20,
        mctc: 100,
      ),
    ],
  );
}

void main() {
  testWidgets('summary reconciliation rows fit a narrow phone screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [activeSurveyProvider.overrideWith(_SummaryFixture.new)],
        child: const MaterialApp(home: SurveySummaryPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text('B/L excess (+) / short (-): Draft - B/L'),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Shore discrepancy: Shore - Draft'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
