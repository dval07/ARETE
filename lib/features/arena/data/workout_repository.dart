import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/active_workout.dart';
import '../domain/last_performance.dart';
import '../domain/routine.dart';

/// Local storage for routines, the active workout, and last performance.
class WorkoutRepository {
  WorkoutRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String routinesKey = 'arete.routines.v1';
  static const String activeWorkoutKey = 'arete.active_workout.v1';
  static const String lastPerformanceKey = 'arete.last_performance.v1';

  List<Routine> loadRoutines() {
    final raw = _prefs.getString(routinesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Routine.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRoutines(List<Routine> routines) async {
    await _prefs.setString(
      routinesKey,
      jsonEncode(routines.map((item) => item.toJson()).toList()),
    );
  }

  ActiveWorkout? loadActiveWorkout() {
    final raw = _prefs.getString(activeWorkoutKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return ActiveWorkout.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveActiveWorkout(ActiveWorkout workout) async {
    await _prefs.setString(activeWorkoutKey, jsonEncode(workout.toJson()));
  }

  Future<void> clearActiveWorkout() async {
    await _prefs.remove(activeWorkoutKey);
  }

  Map<String, LastPerformance> loadLastPerformance() {
    final raw = _prefs.getString(lastPerformanceKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(
          key,
          LastPerformance.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> saveLastPerformance(Map<String, LastPerformance> records) async {
    await _prefs.setString(
      lastPerformanceKey,
      jsonEncode(records.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }
}
