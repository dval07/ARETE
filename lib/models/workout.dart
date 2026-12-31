class WorkoutExercise {
  final String exerciseId;
  int sets;
  int reps;

  WorkoutExercise({required this.exerciseId, this.sets = 3, this.reps = 8});

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      exerciseId: json['exerciseId'] as String,
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      reps: (json['reps'] as num?)?.toInt() ?? 8,
    );
  }

  Map<String, dynamic> toJson() {
    return {'exerciseId': exerciseId, 'sets': sets, 'reps': reps};
  }

  WorkoutExercise copy() {
    return WorkoutExercise(exerciseId: exerciseId, sets: sets, reps: reps);
  }
}

class Workout {
  final String id;
  String name;
  String? splitId;
  String? dayName;
  final List<WorkoutExercise> exercises;

  Workout({
    required this.id,
    required this.name,
    this.splitId,
    this.dayName,
    List<WorkoutExercise>? exercises,
  }) : exercises = exercises ?? [];

  factory Workout.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? const [];
    return Workout(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      splitId: json['splitId'] as String?,
      dayName: json['dayName'] as String?,
      exercises: rawExercises
          .map((item) => WorkoutExercise.fromJson(item as Map<String, dynamic>))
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

  Workout copy() {
    return Workout(
      id: id,
      name: name,
      splitId: splitId,
      dayName: dayName,
      exercises: exercises.map((item) => item.copy()).toList(),
    );
  }
}
