class DraftSurveyReadings {
  const DraftSurveyReadings({
    required this.forwardPort,
    required this.forwardStarboard,
    required this.midPort,
    required this.midStarboard,
    required this.aftPort,
    required this.aftStarboard,
  });

  final double forwardPort;
  final double forwardStarboard;
  final double midPort;
  final double midStarboard;
  final double aftPort;
  final double aftStarboard;

  double get meanForward => (forwardPort + forwardStarboard) / 2;
  double get meanMid => (midPort + midStarboard) / 2;
  double get meanAft => (aftPort + aftStarboard) / 2;
}

class HydrostaticPoint {
  const HydrostaticPoint({
    required this.draft,
    required this.displacement,
    required this.lcf,
    required this.tpc,
    required this.mctc,
  });

  final double draft;
  final double displacement;
  final double lcf;
  final double tpc;
  final double mctc;
}

class ShipHydrostaticProfile {
  const ShipHydrostaticProfile({
    required this.lbp,
    required this.lbm,
    required this.lightShip,
    required this.forwardMarkDistance,
    required this.midMarkDistance,
    required this.aftMarkDistance,
  });

  final double lbp;
  final double lbm;
  final double lightShip;
  final double forwardMarkDistance;
  final double midMarkDistance;
  final double aftMarkDistance;
}

class DraftSurveyCalculation {
  const DraftSurveyCalculation({
    required this.meanForward,
    required this.meanMid,
    required this.meanAft,
    required this.apparentTrim,
    required this.forwardCorrection,
    required this.midCorrection,
    required this.aftCorrection,
    required this.correctedForward,
    required this.correctedMid,
    required this.correctedAft,
    required this.quarterMeanDraft,
    required this.realTrim,
    required this.hogSag,
    required this.swDisplacement,
    required this.lcf,
    required this.tpc,
    required this.mctcPlus50,
    required this.mctcMinus50,
    required this.firstTrimCorrection,
    required this.secondTrimCorrection,
    required this.densityCorrection,
    required this.finalDisplacement,
    required this.netDisplacement,
    required this.totalDeductables,
  });

  final double meanForward;
  final double meanMid;
  final double meanAft;
  final double apparentTrim;
  final double forwardCorrection;
  final double midCorrection;
  final double aftCorrection;
  final double correctedForward;
  final double correctedMid;
  final double correctedAft;
  final double quarterMeanDraft;
  final double realTrim;
  final String hogSag;
  final double swDisplacement;
  final double lcf;
  final double tpc;
  final double mctcPlus50;
  final double mctcMinus50;
  final double firstTrimCorrection;
  final double secondTrimCorrection;
  final double densityCorrection;
  final double finalDisplacement;
  final double netDisplacement;
  final double totalDeductables;
}

/// Deterministic draft-survey calculation engine.
///
/// The hydrostatic table is supplied by the vessel profile/database. This
/// keeps calculation logic independent from UI, OCR and persistence, which
/// makes every result reproducible and testable.
class DraftSurveyCalculator {
  const DraftSurveyCalculator._();

  static DraftSurveyCalculation calculate({
    required DraftSurveyReadings readings,
    required ShipHydrostaticProfile profile,
    required List<HydrostaticPoint> hydrostaticTable,
    required Iterable<double> deductables,
    double? density,
  }) {
    _requireFinite(profile.lbp, 'LBP');
    if (profile.lbp <= 0) {
      throw ArgumentError.value(profile.lbp, 'LBP', 'must not be zero');
    }
    _requireFinite(profile.lbm, 'LBM');
    if (profile.lbm <= 0) {
      throw ArgumentError.value(profile.lbm, 'LBM', 'must not be zero');
    }

    final points = [...hydrostaticTable]
      ..sort((a, b) => a.draft.compareTo(b.draft));
    if (points.length < 2) {
      throw ArgumentError.value(
        hydrostaticTable,
        'hydrostaticTable',
        'at least two hydrostatic points are required',
      );
    }

    for (final value in [
      profile.lightShip,
      profile.forwardMarkDistance,
      profile.midMarkDistance,
      profile.aftMarkDistance,
    ]) {
      _requireFinite(value, 'Ship particulars');
    }
    if (profile.lightShip <= 0)
      throw ArgumentError('Lightship must be positive.');
    for (final value in [
      readings.forwardPort,
      readings.forwardStarboard,
      readings.midPort,
      readings.midStarboard,
      readings.aftPort,
      readings.aftStarboard,
    ]) {
      if (!value.isFinite || value < 0 || value > 30)
        throw ArgumentError(
          'Draft reading must be finite and between 0 and 30 m.',
        );
    }
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      if (![
            p.draft,
            p.displacement,
            p.lcf,
            p.tpc,
            p.mctc,
          ].every((v) => v.isFinite) ||
          p.draft <= 0 ||
          p.displacement < 0 ||
          p.tpc <= 0 ||
          p.mctc <= 0 ||
          (i > 0 &&
              (p.draft <= points[i - 1].draft ||
                  p.displacement < points[i - 1].displacement))) {
        throw ArgumentError(
          'Invalid hydrostatic table: finite fields, unique drafts and increasing displacement required.',
        );
      }
    }
    if (density != null && (!density.isFinite || density < 0.5 || density > 2))
      throw ArgumentError('Invalid water density.');
    for (final value in deductables) {
      if (!value.isFinite || value < 0)
        throw ArgumentError('Invalid deductable.');
    }
    final meanForwardRaw = readings.meanForward;
    final meanMidRaw = readings.meanMid;
    final meanAftRaw = readings.meanAft;
    final apparentTrimRaw = meanAftRaw - meanForwardRaw;

    final forwardCorrectionRaw =
        apparentTrimRaw * profile.forwardMarkDistance / profile.lbm;
    final midCorrectionRaw =
        apparentTrimRaw * profile.midMarkDistance / profile.lbm;
    final aftCorrectionRaw =
        apparentTrimRaw * profile.aftMarkDistance / profile.lbm;

    final correctedForwardRaw = meanForwardRaw + forwardCorrectionRaw;
    final correctedMidRaw = meanMidRaw + midCorrectionRaw;
    final correctedAftRaw = meanAftRaw + aftCorrectionRaw;
    final quarterMeanDraftRaw =
        (correctedForwardRaw + correctedAftRaw + (6 * correctedMidRaw)) / 8;
    final realTrimRaw = correctedAftRaw - correctedForwardRaw;
    final hogSagValue = _round3(
      (((correctedForwardRaw + correctedAftRaw) / 2) - correctedMidRaw) * 100,
    );
    final hogSag = hogSagValue == 0
        ? 'Even'
        : hogSagValue > 0
        ? '${hogSagValue.abs().toStringAsFixed(1)} cm Hog'
        : '${hogSagValue.abs().toStringAsFixed(1)} cm Sag';

    final lowerDraft = (quarterMeanDraftRaw / 0.05).floor() * 0.05;
    final upperDraft = (quarterMeanDraftRaw / 0.05).ceil() * 0.05;
    final displacement = _interpolate(
      points,
      quarterMeanDraftRaw,
      (point) => point.displacement,
    );
    final lcf = _interpolate(points, quarterMeanDraftRaw, (point) => point.lcf);
    final tpc = _interpolate(points, quarterMeanDraftRaw, (point) => point.tpc);

    // MCTC values must be interpolated using both bracketing drafts at the
    // +0.50 m and -0.50 m offsets. Using one offset row for both bounds makes
    // the result artificially constant and loses hydrostatic accuracy.
    final mctcPlus50 = _interpolate(
      points,
      quarterMeanDraftRaw + 0.50,
      (point) => point.mctc,
    );
    final mctcMinus50 = _interpolate(
      points,
      quarterMeanDraftRaw - 0.50,
      (point) => point.mctc,
    );

    // Keep these values in the calculation path so a table missing either
    // bracket is rejected rather than silently producing a plausible result.
    _requireTableCoverage(points, lowerDraft);
    _requireTableCoverage(points, upperDraft);

    final diffMctc = mctcPlus50 - mctcMinus50;
    final firstTrimCorrectionRaw = realTrimRaw * 100 * lcf * tpc / profile.lbp;
    final secondTrimCorrectionRaw =
        realTrimRaw * realTrimRaw * 50 * diffMctc / profile.lbp;
    final trimCorrectedDisplacement =
        displacement + firstTrimCorrectionRaw + secondTrimCorrectionRaw;
    final densityCorrectionRaw = density == null
        ? 0.0
        : trimCorrectedDisplacement * ((density - 1.025) / 1.025);
    final finalDisplacementRaw =
        trimCorrectedDisplacement + densityCorrectionRaw;
    final totalDeductablesRaw = deductables.fold<double>(0, (sum, value) {
      _requireFinite(value, 'deductable');
      return sum + value;
    });

    return DraftSurveyCalculation(
      meanForward: _round3(meanForwardRaw),
      meanMid: _round3(meanMidRaw),
      meanAft: _round3(meanAftRaw),
      apparentTrim: _round3(apparentTrimRaw),
      forwardCorrection: _round3(forwardCorrectionRaw),
      midCorrection: _round3(midCorrectionRaw),
      aftCorrection: _round3(aftCorrectionRaw),
      correctedForward: _round3(correctedForwardRaw),
      correctedMid: _round3(correctedMidRaw),
      correctedAft: _round3(correctedAftRaw),
      quarterMeanDraft: _round3(quarterMeanDraftRaw),
      realTrim: _round3(realTrimRaw),
      hogSag: hogSag,
      swDisplacement: _round3(displacement),
      lcf: _round3(lcf),
      tpc: _round3(tpc),
      mctcPlus50: _round3(mctcPlus50),
      mctcMinus50: _round3(mctcMinus50),
      firstTrimCorrection: _round3(firstTrimCorrectionRaw),
      secondTrimCorrection: _round3(secondTrimCorrectionRaw),
      densityCorrection: _round3(densityCorrectionRaw),
      finalDisplacement: _round3(finalDisplacementRaw),
      netDisplacement: _round3(finalDisplacementRaw - totalDeductablesRaw),
      totalDeductables: _round3(totalDeductablesRaw),
    );
  }

  static double _interpolate(
    List<HydrostaticPoint> points,
    double draft,
    double Function(HydrostaticPoint point) value,
  ) {
    const tolerance = 1e-9;
    for (final point in points) {
      if ((point.draft - draft).abs() < tolerance) return value(point);
    }

    HydrostaticPoint? lower;
    HydrostaticPoint? upper;
    for (final point in points) {
      if (point.draft < draft) lower = point;
      if (point.draft > draft) {
        upper = point;
        break;
      }
    }
    if (lower == null || upper == null) {
      throw StateError(
        'Hydrostatic table does not cover draft ${draft.toStringAsFixed(3)} m.',
      );
    }
    final fraction = (draft - lower.draft) / (upper.draft - lower.draft);
    return value(lower) + ((value(upper) - value(lower)) * fraction);
  }

  static void _requireTableCoverage(
    List<HydrostaticPoint> points,
    double draft,
  ) {
    _interpolate(points, draft, (point) => point.displacement);
  }

  static double _round3(double value) {
    final rounded = (value * 1000).roundToDouble() / 1000;
    return rounded == 0 ? 0 : rounded;
  }

  static void _requireFinite(double value, String field) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, field, 'must be finite');
    }
  }
}
