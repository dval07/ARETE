import '../../arena/domain/active_workout.dart';
import 'one_rep_max.dart';
import 'strength_score.dart';
import 'strength_standard.dart';

/// A completed benchmark set from a workout that could become a strength
/// record.
class StrengthCandidate {
  const StrengthCandidate({
    required this.standard,
    required this.weightKg,
    required this.reps,
    required this.estimatedOneRepMaxKg,
  });

  final LiftStandard standard;
  final double weightKg;
  final int reps;
  final double estimatedOneRepMaxKg;
}

/// Finds the best valid completed working set for each benchmark lift in a
/// workout.
///
/// Invalid entries (zero or out-of-range weight, no reps, reps above
/// [maxEstimateReps]) and warm-up sets are ignored. The result follows the
/// benchmark lift order.
List<StrengthCandidate> strengthCandidatesFromWorkout(
  ActiveWorkout workout,
) {
  final bestByExercise = <String, StrengthCandidate>{};
  for (final exercise in workout.exercises) {
    final standard = benchmarkLiftFor(exercise.exerciseId);
    if (standard == null) continue;
    for (final set in exercise.sets) {
      if (!set.isDone || set.isWarmUp) continue;
      final error = validateStrengthEntry(weightKg: set.weight, reps: set.reps);
      if (error != null) continue;
      final estimate = estimateOneRepMax(weightKg: set.weight, reps: set.reps);
      if (estimate == null) continue;
      final current = bestByExercise[exercise.exerciseId];
      if (current == null || estimate > current.estimatedOneRepMaxKg) {
        bestByExercise[exercise.exerciseId] = StrengthCandidate(
          standard: standard,
          weightKg: set.weight,
          reps: set.reps,
          estimatedOneRepMaxKg: estimate,
        );
      }
    }
  }
  return [
    for (final standard in benchmarkLifts)
      if (bestByExercise[standard.exerciseId] != null)
        bestByExercise[standard.exerciseId]!,
  ];
}
