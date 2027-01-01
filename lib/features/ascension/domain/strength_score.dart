import 'one_rep_max.dart';
import 'strength_standard.dart';

/// Low and high accepted body weights, in kilograms.
const double minBodyWeightKg = 30;
const double maxBodyWeightKg = 300;

/// Returns a user-facing error for an invalid weight or rep entry, or `null`.
String? validateStrengthEntry({required double? weightKg, required int? reps}) {
  if (weightKg == null || !weightKg.isFinite || weightKg <= 0) {
    return 'Enter a weight above 0 kg.';
  }
  if (weightKg < minEntryWeightKg || weightKg > maxEntryWeightKg) {
    return 'Enter a weight from 1 to 500 kg.';
  }
  if (reps == null || reps < 1) {
    return 'Enter at least 1 rep.';
  }
  if (reps > maxEstimateReps) {
    return 'Use 1 to $maxEstimateReps reps for strength scoring.';
  }
  return null;
}

/// Converts one lift into a 0-100 strength score.
///
/// The score uses body-weight-relative strength, not raw weight. The ratio
/// (estimated one-rep max / body weight) is placed on a piecewise line through
/// these anchors:
///
/// | Ratio                | Score |
/// | -------------------- | ----- |
/// | 0                    | 0     |
/// | beginner             | 20    |
/// | novice               | 40    |
/// | intermediate         | 60    |
/// | advanced             | 80    |
/// | elite                | 95    |
/// | elite × 1.25         | 100   |
///
/// The last step is short on purpose. Each point becomes harder near the top.
double liftStrengthScore({
  required LiftStandard lift,
  required double estimatedOneRepMaxKg,
  required double bodyWeightKg,
}) {
  if (!bodyWeightKg.isFinite ||
      bodyWeightKg < minBodyWeightKg ||
      bodyWeightKg > maxBodyWeightKg ||
      !estimatedOneRepMaxKg.isFinite ||
      estimatedOneRepMaxKg <= 0) {
    return 0;
  }

  final ratio = estimatedOneRepMaxKg / bodyWeightKg;
  final ratios = <double>[
    0,
    lift.beginnerRatio,
    lift.noviceRatio,
    lift.intermediateRatio,
    lift.advancedRatio,
    lift.eliteRatio,
    lift.eliteRatio * 1.25,
  ];
  const scores = <double>[0, 20, 40, 60, 80, 95, 100];

  if (ratio <= 0) return 0;
  if (ratio >= ratios.last) return 100;

  for (var i = 0; i < ratios.length - 1; i++) {
    final low = ratios[i];
    final high = ratios[i + 1];
    if (ratio <= high) {
      final t = (ratio - low) / (high - low);
      final score = scores[i] + (scores[i + 1] - scores[i]) * t;
      return score.clamp(0, 100).toDouble();
    }
  }
  return 100;
}

/// Combines the best estimated one-rep max of each benchmark lift into one
/// 0-100 overall strength score.
///
/// Each lift contributes its standard weight. A lift with no record counts as
/// zero, so a balanced strength profile climbs faster than one single lift.
double overallStrengthScore({
  required Map<String, double> bestOneRepMaxByExercise,
  required double bodyWeightKg,
  List<LiftStandard> lifts = benchmarkLifts,
}) {
  var total = 0.0;
  for (final lift in lifts) {
    final best = bestOneRepMaxByExercise[lift.exerciseId];
    if (best == null) continue;
    total += lift.weight * liftStrengthScore(
      lift: lift,
      estimatedOneRepMaxKg: best,
      bodyWeightKg: bodyWeightKg,
    );
  }
  return total.clamp(0, 100).toDouble();
}
