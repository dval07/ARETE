/// A benchmark lift used for ASCENSION strength scoring.
///
/// Ratios are expressed as an estimated one-rep max divided by body weight.
/// They are provisional, unisex reference points inspired by common strength
/// standards (for example, ExRx and Symmetric Strength). They are not an
/// official classification.
class LiftStandard {
  const LiftStandard({
    required this.exerciseId,
    required this.name,
    required this.area,
    required this.weight,
    required this.beginnerRatio,
    required this.noviceRatio,
    required this.intermediateRatio,
    required this.advancedRatio,
    required this.eliteRatio,
  });

  /// ID of the matching exercise in the Armory library.
  final String exerciseId;
  final String name;

  /// Short label for the strength area this lift represents.
  final String area;

  /// Share of the overall strength score. All weights in [benchmarkLifts] add
  /// up to 1.0. A lift with no record contributes zero.
  final double weight;

  final double beginnerRatio;
  final double noviceRatio;
  final double intermediateRatio;
  final double advancedRatio;
  final double eliteRatio;
}

const List<LiftStandard> benchmarkLifts = [
  LiftStandard(
    exerciseId: 'ex-bench-press',
    name: 'Bench Press',
    area: 'Upper push',
    weight: 0.25,
    beginnerRatio: 0.50,
    noviceRatio: 0.75,
    intermediateRatio: 1.00,
    advancedRatio: 1.35,
    eliteRatio: 1.75,
  ),
  LiftStandard(
    exerciseId: 'ex-back-squat',
    name: 'Back Squat',
    area: 'Lower body',
    weight: 0.25,
    beginnerRatio: 0.75,
    noviceRatio: 1.00,
    intermediateRatio: 1.40,
    advancedRatio: 1.80,
    eliteRatio: 2.30,
  ),
  LiftStandard(
    exerciseId: 'ex-deadlift',
    name: 'Deadlift',
    area: 'Pull',
    weight: 0.25,
    beginnerRatio: 1.00,
    noviceRatio: 1.30,
    intermediateRatio: 1.75,
    advancedRatio: 2.25,
    eliteRatio: 2.75,
  ),
  LiftStandard(
    exerciseId: 'ex-overhead-press',
    name: 'Overhead Press',
    area: 'Shoulders',
    weight: 0.15,
    beginnerRatio: 0.35,
    noviceRatio: 0.50,
    intermediateRatio: 0.70,
    advancedRatio: 0.90,
    eliteRatio: 1.10,
  ),
  LiftStandard(
    exerciseId: 'ex-barbell-row',
    name: 'Barbell Row',
    area: 'Back',
    weight: 0.10,
    beginnerRatio: 0.40,
    noviceRatio: 0.60,
    intermediateRatio: 0.85,
    advancedRatio: 1.10,
    eliteRatio: 1.35,
  ),
];

/// Returns the benchmark standard for an exercise ID, or `null`.
LiftStandard? benchmarkLiftFor(String exerciseId) {
  for (final lift in benchmarkLifts) {
    if (lift.exerciseId == exerciseId) return lift;
  }
  return null;
}
