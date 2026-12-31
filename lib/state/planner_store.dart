import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/library.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/storage.dart';

/// Holds the workout list and custom exercises in memory.
/// Every change is also written to local storage.
class PlannerStore extends ChangeNotifier {
  PlannerStore(this._storage);

  final Storage _storage;
  final Random _random = Random();

  List<Workout> _workouts = [];
  List<Exercise> _customExercises = [];
  bool _loaded = false;

  List<Workout> get workouts => List.unmodifiable(_workouts);
  List<Exercise> get customExercises => List.unmodifiable(_customExercises);
  List<Exercise> get allExercises => [...presetExercises, ..._customExercises];
  bool get isLoaded => _loaded;

  Future<void> load() async {
    _workouts = await _storage.loadWorkouts();
    _customExercises = await _storage.loadCustomExercises();
    _loaded = true;
    notifyListeners();
  }

  String newId(String prefix) {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(1 << 20).toRadixString(36);
    return '$prefix-$time-$salt';
  }

  Exercise? exerciseById(String id) {
    for (final exercise in allExercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  Future<Exercise> addCustomExercise({
    required String name,
    required String muscleGroup,
  }) async {
    final exercise = Exercise(
      id: newId('custom'),
      name: name.trim(),
      muscleGroup: muscleGroup,
      isCustom: true,
    );
    _customExercises = [..._customExercises, exercise];
    await _storage.saveCustomExercises(_customExercises);
    notifyListeners();
    return exercise;
  }

  /// Adds a new workout, or replaces the saved one with the same id.
  Future<void> saveWorkout(Workout workout) async {
    final index = _workouts.indexWhere((item) => item.id == workout.id);
    if (index == -1) {
      _workouts = [..._workouts, workout];
    } else {
      final updated = [..._workouts];
      updated[index] = workout;
      _workouts = updated;
    }
    await _storage.saveWorkouts(_workouts);
    notifyListeners();
  }

  Future<void> deleteWorkout(String id) async {
    _workouts = _workouts.where((item) => item.id != id).toList();
    await _storage.saveWorkouts(_workouts);
    notifyListeners();
  }
}
