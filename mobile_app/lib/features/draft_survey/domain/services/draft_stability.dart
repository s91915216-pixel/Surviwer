class DraftSample {
  const DraftSample(this.value, this.capturedAt, {this.confidence});
  final double value;
  final DateTime capturedAt;
  final double? confidence;
}

/// Consistency check for suggestions. Human verification remains mandatory;
/// parser results without measured confidence never become verified readings.
class DraftStability {
  DraftStability({this.toleranceM = 0.03, this.minimumSamples = 3}) {
    if (!toleranceM.isFinite ||
        toleranceM <= 0 ||
        toleranceM > 0.1 ||
        minimumSamples < 3) {
      throw ArgumentError('Invalid capture stability configuration.');
    }
  }
  final double toleranceM;
  final int minimumSamples;
  final List<DraftSample> samples = [];
  final List<DraftSample> rejected = [];
  void add(DraftSample sample) {
    if (!sample.value.isFinite ||
        sample.value < 0.5 ||
        sample.value > 25 ||
        (sample.confidence != null &&
            (!sample.confidence!.isFinite ||
                sample.confidence! < 0.8 ||
                sample.confidence! > 1))) {
      rejected.add(sample);
      return;
    }
    samples.add(sample);
  }

  List<DraftSample> get recent => samples
      .skip(
        samples.length > minimumSamples ? samples.length - minimumSamples : 0,
      )
      .toList();
  bool get isStable {
    final values = recent.map((s) => s.value).toList()..sort();
    return values.length >= minimumSamples &&
        values.last - values.first <= toleranceM;
  }

  double? get mean {
    if (!isStable) return null;
    final values = recent;
    final median = (values.map((s) => s.value).toList()
      ..sort())[values.length ~/ 2];
    final retained = values.where(
      (s) => (s.value - median).abs() <= toleranceM,
    );
    var total = 0.0, weight = 0.0;
    for (final sample in retained) {
      final w = sample.confidence ?? 1.0;
      total += sample.value * w;
      weight += w;
    }
    return total / weight;
  }

  void clear() {
    samples.clear();
    rejected.clear();
  }
}
