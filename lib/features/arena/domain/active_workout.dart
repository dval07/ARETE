import 'dart:math' as math;

class WorkoutSet {
  WorkoutSet({
    required this.id,
    this.weight = 0,
    this.reps = 8,
    this.rpe,
    this.isWarmUp = false,
    this.isDone = false,
  });

  final String id;
  double weight;
  int reps;
  double? rpe;
  bool isWarmUp;
  bool isDone;

  factory WorkoutSet.fromJson(Map<String, dynamic> json) {
    return WorkoutSet(
      id: json['id'] as String,
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      rpe: (json['rpe'] as num?)?.toDouble(),
      isWarmUp: json['isWarmUp'] as bool? ?? false,
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weight': weight,
      'reps': reps,
      'rpe': rpe,
      'isWarmUp': isWarmUp,
      'isDone': isDone,
    };
  }
}

class ActiveExercise {
  ActiveExercise({
    required this.exerciseId,
    required this.sets,
    this.supersetGroup,
  });

  final String exerciseId;
  final List<WorkoutSet> sets;
  int? supersetGroup;

  factory ActiveExercise.fromJson(Map<String, dynamic> json) {
    final rawSets = json['sets'] as List<dynamic>? ?? const [];
    return ActiveExercise(
      exerciseId: json['exerciseId'] as String,
      sets: rawSets
          .map((item) => WorkoutSet.fromJson(item as Map<String, dynamic>))
          .toList(),
      supersetGroup: (json['supersetGroup'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'sets': sets.map((item) => item.toJson()).toList(),
      'supersetGroup': supersetGroup,
    };
  }
}

/// The workout in progress. Saved after every change so a sudden app close
/// does not lose logged sets.
class ActiveWorkout {
  ActiveWorkout({
    required this.id,
    required this.name,
    required this.startedAt,
    this.routineId,
    this.splitId,
    this.dayName,
    required this.exercises,
  });

  final String id;
  final String name;
  final DateTime startedAt;
  final String? routineId;
  final String? splitId;
  final String? dayName;
  final List<ActiveExercise> exercises;

  factory ActiveWorkout.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return ActiveWorkout(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Workout',
      startedAt:
          DateTime.tryParse(json['startedAt'] as String? ?? '') ??
          DateTime.now(),
      routineId: json['routineId'] as String?,
      splitId: json['splitId'] as String?,
      dayName: json['dayName'] as String?,
      exercises: rawExercises
          .map((item) => ActiveExercise.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startedAt': startedAt.toIso8601String(),
      'routineId': routineId,
      'splitId': splitId,
      'dayName': dayName,
      'exercises': exercises.map((item) => item.toJson()).toList(),
    };
  }

  int get doneSetCount => exercises.fold(
    0,
    (sum, exercise) => sum + exercise.sets.where((set) => set.isDone).length,
  );

  bool get hasCompletedSet => doneSetCount > 0;

  /// Links this exercise and the next one as a superset, or breaks the link
  /// when they are already paired.
  void toggleSupersetWithNext(int index) {
    if (index < 0 || index + 1 >= exercises.length) return;
    final current = exercises[index];
    final next = exercises[index + 1];
    if (current.supersetGroup != null &&
        current.supersetGroup == next.supersetGroup) {
      current.supersetGroup = null;
      next.supersetGroup = null;
    } else {
      final highest = exercises.fold<int>(
        0,
        (value, exercise) => math.max(value, exercise.supersetGroup ?? 0),
      );
      final group = highest + 1;
      current.supersetGroup = group;
      next.supersetGroup = group;
    }
    cleanupSupersets();
  }

  /// A superset needs two exercises. Remove groups with only one member.
  void cleanupSupersets() {
    final counts = <int, int>{};
    for (final exercise in exercises) {
      final group = exercise.supersetGroup;
      if (group != null) counts[group] = (counts[group] ?? 0) + 1;
    }
    for (final exercise in exercises) {
      final group = exercise.supersetGroup;
      if (group != null && (counts[group] ?? 0) < 2) {
        exercise.supersetGroup = null;
      }
    }
  }
}
