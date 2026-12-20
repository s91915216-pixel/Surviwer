/// Quantities are MT. Positive B/L difference means excess; negative means short.
/// Positive shore difference means the shore scale exceeds the draft survey.
abstract final class Reconciliation {
  static double? difference(double? left, double? right) {
    if (left == null || right == null) return null;
    if (!left.isFinite || !right.isFinite || left < 0 || right < 0) {
      throw ArgumentError(
        'Reconciliation quantities must be finite and non-negative.',
      );
    }
    return left - right;
  }

  static double? percent(double? difference, double? baseline) =>
      difference == null ||
          baseline == null ||
          !baseline.isFinite ||
          baseline <= 0
      ? null
      : difference / baseline * 100;
}
