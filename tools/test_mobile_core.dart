import '../mobile_app/lib/features/draft_survey/domain/services/draft_survey_calculator.dart';
import '../mobile_app/lib/features/draft_survey/domain/services/draft_text_parser.dart';
import '../mobile_app/lib/features/draft_survey/domain/services/reconciliation.dart';
import '../mobile_app/lib/features/draft_survey/domain/services/draft_stability.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void rejects(void Function() action, String message) {
  var rejected = false;
  try {
    action();
  } catch (_) {
    rejected = true;
  }
  check(rejected, message);
}

void main() {
  const profile = ShipHydrostaticProfile(
    lbp: 200,
    lbm: 180,
    lightShip: 10000,
    forwardMarkDistance: 18,
    midMarkDistance: 9,
    aftMarkDistance: -3.6,
  );
  const readings = DraftSurveyReadings(
    forwardPort: 9.40,
    forwardStarboard: 9.42,
    midPort: 9.48,
    midStarboard: 9.50,
    aftPort: 9.55,
    aftStarboard: 9.58,
  );
  final table = [
    for (var i = 0; i <= 40; i++)
      HydrostaticPoint(
        draft: 8 + i * 0.05,
        displacement: 70000 + (8 + i * 0.05 - 9) * 1000,
        lcf: 10 + 8 + i * 0.05,
        tpc: 20 + (8 + i * 0.05) * 0.5,
        mctc: 100 + (8 + i * 0.05) * 2,
      ),
  ];
  DraftSurveyCalculation calculate(List<HydrostaticPoint> points) =>
      DraftSurveyCalculator.calculate(
        readings: readings,
        profile: profile,
        hydrostaticTable: points,
        deductables: [100, 50, 25],
        density: 1.025,
      );
  final result = calculate(table);
  check(result.quarterMeanDraft == 9.497, 'six-station quarter mean');
  check(result.netDisplacement == 70354.654, 'deterministic displacement');
  check(
    calculate(table.reversed.toList()).finalDisplacement ==
        result.finalDisplacement,
    'unsorted input',
  );
  rejects(() => calculate([]), 'missing hydrostatics');
  rejects(() => calculate([table.first]), 'single hydrostatic point');
  rejects(() => calculate([...table, table.first]), 'duplicate drafts');
  rejects(
    () => calculate([
      const HydrostaticPoint(
        draft: double.nan,
        displacement: 1,
        lcf: 0,
        tpc: 1,
        mctc: 1,
      ),
      table.last,
    ]),
    'nonfinite drafts',
  );
  rejects(
    () => calculate([
      const HydrostaticPoint(
        draft: 8,
        displacement: 1,
        lcf: 0,
        tpc: 0,
        mctc: 1,
      ),
      table.last,
    ]),
    'invalid TPC',
  );
  rejects(() => calculate(table.sublist(20)), 'table coverage at offsets');
  for (final entry in {
    'FWD PORT 9.42 M': 9.42,
    '10M 4': 10.4,
    '942': 9.42,
  }.entries) {
    check(
      DraftTextParser.extract(entry.key).reading == entry.value,
      'parse ${entry.key}',
    );
  }
  for (final text in [
    'No marks',
    '9.40 10.20',
    'IMO 942',
    'ID 9.42',
    'AB942',
    'REF 942',
    '26.00',
  ]) {
    check(
      DraftTextParser.extract(text).reading == null,
      'reject unrelated/ambiguous: $text',
    );
  }
  check(
    DraftTextParser.extract('9.42').confidence == 0,
    'do not fabricate OCR confidence',
  );
  check(Reconciliation.difference(105, 100) == 5, 'excess');
  check(Reconciliation.difference(95, 100) == -5, 'short');
  check(Reconciliation.difference(0, 0) == 0, 'zero');
  check(Reconciliation.difference(null, 100) == null, 'missing is not zero');
  check(Reconciliation.percent(5, 0) == null, 'zero denominator');
  rejects(() => Reconciliation.difference(double.nan, 1), 'invalid quantity');
  final window = DraftStability();
  for (final value in [9.4, 9.41, 9.42]) {
    window.add(DraftSample(value, DateTime.now(), confidence: 0.9));
  }
  check(
    window.isStable && (window.mean! - 9.41).abs() < 0.000001,
    'weighted consistent samples',
  );
  window.add(DraftSample(12, DateTime.now()));
  check(!window.isStable, 'outlier prevents automatic stability');
  window.add(DraftSample(9.4, DateTime.now(), confidence: 0.5));
  check(window.rejected.length == 1, 'low confidence samples are rejected');
  rejects(() => DraftStability(toleranceM: -1), 'invalid stability threshold');
  print(
    'Mobile core regression checks passed: calculations, invalid tables, OCR ambiguity, reconciliation.',
  );
}
