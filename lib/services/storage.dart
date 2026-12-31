import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/exercise.dart';
import '../models/workout.dart';

/// Saves workouts and custom exercises on the device only.
class Storage {
  static const String workoutsKey = 'workout_planner.workouts.v1';
  static const String customExercisesKey =
      'workout_planner.custom_exercises.v1';

  Future<List<Workout>> loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(workoutsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Workout.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveWorkouts(List<Workout> workouts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      workoutsKey,
      jsonEncode(workouts.map((item) => item.toJson()).toList()),
    );
  }

  Future<List<Exercise>> loadCustomExercises() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(customExercisesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomExercises(List<Exercise> exercises) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      customExercisesKey,
      jsonEncode(exercises.map((item) => item.toJson()).toList()),
    );
  }
}
