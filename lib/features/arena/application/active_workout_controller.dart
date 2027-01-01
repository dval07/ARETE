import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ids.dart';
import '../../armory/domain/exercise.dart';
import '../../ascension/application/ascension_controller.dart';
import '../../ascension/domain/ascension_summary.dart';
import '../data/workout_repository.dart';
import '../domain/active_workout.dart';
import '../domain/last_performance.dart';
import '../domain/routine.dart';
import 'last_performance_controller.dart';

final activeWorkoutProvider =
    AsyncNotifierProvider<ActiveWorkoutController, ActiveWorkout?>(
      ActiveWorkoutController.new,
    );

/// Result of finishing a workout.
class WorkoutFinishResult {
  const WorkoutFinishResult({required this.finished, this.promotion});

  static const WorkoutFinishResult notFinished = WorkoutFinishResult(
    finished: false,
  );

  final bool finished;

  /// A new rank earned from the strength records of this workout, if any.
  final RankPromotion? promotion;
}

class ActiveWorkoutController extends AsyncNotifier<ActiveWorkout?> {
  static const int defaultSets = 3;
  static const int defaultReps = 8;

  WorkoutRepository get _repository =>
      WorkoutRepository(ref.read(sharedPreferencesProvider));

  @override
  Future<ActiveWorkout?> build() async {
    return WorkoutRepository(ref.watch(sharedPreferencesProvider))
        .loadActiveWorkout();
  }

  Map<String, LastPerformance> get _lastPerformance =>
      ref.read(lastPerformanceProvider).value ?? const {};

  Future<void> _persist(ActiveWorkout? workout) async {
    state = AsyncData(workout);
    if (workout == null) {
      await _repository.clearActiveWorkout();
    } else {
      await _repository.saveActiveWorkout(workout);
    }
  }

  ActiveWorkout? get _current => state.value;

  Future<ActiveWorkout> startFromRoutine(Routine routine) async {
    final last = _lastPerformance;
    final workout = ActiveWorkout(
      id: newId('session'),
      name: routine.name,
      startedAt: DateTime.now(),
      routineId: routine.id,
      splitId: routine.splitId,
      dayName: routine.dayName,
      exercises: [
        for (final item in routine.exercises)
          ActiveExercise(
            exerciseId: item.exerciseId,
            sets: [
              for (var i = 0; i < item.sets; i++)
                WorkoutSet(
                  id: newId('set'),
                  weight: last[item.exerciseId]?.weight ?? 0,
                  reps: last[item.exerciseId]?.reps ?? item.reps,
                ),
            ],
          ),
      ],
    );
    await _persist(workout);
    return workout;
  }

  Future<ActiveWorkout> startEmpty() async {
    final workout = ActiveWorkout(
      id: newId('session'),
      name: 'Quick workout',
      startedAt: DateTime.now(),
      exercises: const [],
    );
    await _persist(workout);
    return workout;
  }

  Future<void> addExercise(Exercise exercise) async {
    final workout = _current;
    if (workout == null) return;
    final last = _lastPerformance[exercise.id];
    workout.exercises.add(
      ActiveExercise(
        exerciseId: exercise.id,
        sets: [
          for (var i = 0; i < defaultSets; i++)
            WorkoutSet(
              id: newId('set'),
              weight: last?.weight ?? 0,
              reps: last?.reps ?? defaultReps,
            ),
        ],
      ),
    );
    await _persist(workout);
  }

  Future<void> addSet(int exerciseIndex, {bool warmUp = false}) async {
    final workout = _current;
    if (workout == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= workout.exercises.length) return;
    final exercise = workout.exercises[exerciseIndex];
    final working = exercise.sets.where((set) => !set.isWarmUp);
    final template = working.isNotEmpty
        ? working.last
        : (exercise.sets.isNotEmpty ? exercise.sets.last : null);
    final newSet = WorkoutSet(
      id: newId('set'),
      weight:
          template?.weight ??
          _lastPerformance[exercise.exerciseId]?.weight ??
          0,
      reps:
          template?.reps ??
          _lastPerformance[exercise.exerciseId]?.reps ??
          defaultReps,
      isWarmUp: warmUp,
    );
    if (warmUp) {
      final firstWorking = exercise.sets.indexWhere((set) => !set.isWarmUp);
      exercise.sets.insert(
        firstWorking == -1 ? exercise.sets.length : firstWorking,
        newSet,
      );
    } else {
      exercise.sets.add(newSet);
    }
    await _persist(workout);
  }

  Future<void> removeSet(int exerciseIndex, String setId) async {
    final workout = _current;
    if (workout == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= workout.exercises.length) return;
    workout.exercises[exerciseIndex].sets.removeWhere((set) => set.id == setId);
    await _persist(workout);
  }

  Future<void> updateSet(
    int exerciseIndex,
    String setId, {
    double? weight,
    int? reps,
    double? rpe,
    bool clearRpe = false,
    bool? isWarmUp,
    bool? isDone,
  }) async {
    final workout = _current;
    if (workout == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= workout.exercises.length) return;
    final sets = workout.exercises[exerciseIndex].sets;
    final index = sets.indexWhere((set) => set.id == setId);
    if (index == -1) return;
    final set = sets[index];
    if (weight != null) set.weight = weight;
    if (reps != null) set.reps = reps;
    if (clearRpe) {
      set.rpe = null;
    } else if (rpe != null) {
      set.rpe = rpe;
    }
    if (isWarmUp != null) set.isWarmUp = isWarmUp;
    if (isDone != null) set.isDone = isDone;
    await _persist(workout);
  }

  Future<void> removeExercise(int exerciseIndex) async {
    final workout = _current;
    if (workout == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= workout.exercises.length) return;
    workout.exercises.removeAt(exerciseIndex);
    workout.cleanupSupersets();
    await _persist(workout);
  }

  Future<void> toggleSupersetWithNext(int exerciseIndex) async {
    final workout = _current;
    if (workout == null) return;
    workout.toggleSupersetWithNext(exerciseIndex);
    await _persist(workout);
  }

  /// Finishes the workout and saves each exercise's best working set as the
  /// last performance. Valid benchmark lifts that beat a previous best become
  /// strength records. Returns a failed result when no set is done yet.
  Future<WorkoutFinishResult> finish() async {
    final workout = _current;
    if (workout == null || !workout.hasCompletedSet) {
      return WorkoutFinishResult.notFinished;
    }
    final now = DateTime.now();
    final updates = <String, LastPerformance>{};
    for (final exercise in workout.exercises) {
      final working = exercise.sets
          .where((set) => set.isDone && !set.isWarmUp)
          .toList();
      final candidates = working.isNotEmpty
          ? working
          : exercise.sets.where((set) => set.isDone).toList();
      if (candidates.isEmpty) continue;
      candidates.sort((a, b) {
        final byWeight = b.weight.compareTo(a.weight);
        if (byWeight != 0) return byWeight;
        return b.reps.compareTo(a.reps);
      });
      final best = candidates.first;
      updates[exercise.exerciseId] = LastPerformance(
        weight: best.weight,
        reps: best.reps,
        doneSets: candidates.length,
        date: now,
      );
    }
    await ref.read(lastPerformanceProvider.notifier).recordSession(updates);
    final promotion = await ref
        .read(ascensionProvider.notifier)
        .recordWorkoutRecords(workout, now: now);
    await _persist(null);
    return WorkoutFinishResult(finished: true, promotion: promotion);
  }

  Future<void> discard() async {
    await _persist(null);
  }
}
