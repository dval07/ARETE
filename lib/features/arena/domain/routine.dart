class RoutineExercise {
  const RoutineExercise({
    required this.exerciseId,
    this.sets = 3,
    this.reps = 8,
  });

  final String exerciseId;
  final int sets;
  final int reps;

  factory RoutineExercise.fromJson(Map<String, dynamic> json) {
    return RoutineExercise(
      exerciseId: json['exerciseId'] as String,
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      reps: (json['reps'] as num?)?.toInt() ?? 8,
    );
  }

  Map<String, dynamic> toJson() {
    return {'exerciseId': exerciseId, 'sets': sets, 'reps': reps};
  }

  RoutineExercise copyWith({int? sets, int? reps}) {
    return RoutineExercise(
      exerciseId: exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
    );
  }
}

/// A reusable workout template.
class Routine {
  const Routine({
    required this.id,
    required this.name,
    this.splitId,
    this.dayName,
    this.exercises = const [],
  });

  final String id;
  final String name;
  final String? splitId;
  final String? dayName;
  final List<RoutineExercise> exercises;

  factory Routine.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return Routine(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      splitId: json['splitId'] as String?,
      dayName: json['dayName'] as String?,
      exercises: rawExercises
          .map((item) => RoutineExercise.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'splitId': splitId,
      'dayName': dayName,
      'exercises': exercises.map((item) => item.toJson()).toList(),
    };
  }

  int get totalSets => exercises.fold(0, (sum, item) => sum + item.sets);
}
