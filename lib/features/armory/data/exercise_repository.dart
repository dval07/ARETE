import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/exercise.dart';

/// Local storage for custom exercises, favourites, and recent exercises.
class ExerciseRepository {
  ExerciseRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String customKey = 'arete.custom_exercises.v1';
  static const String favouritesKey = 'arete.favourite_exercises.v1';
  static const String recentKey = 'arete.recent_exercises.v1';

  List<Exercise> loadCustom() {
    final raw = _prefs.getString(customKey);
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

  Future<void> saveCustom(List<Exercise> exercises) async {
    await _prefs.setString(
      customKey,
      jsonEncode(exercises.map((item) => item.toJson()).toList()),
    );
  }

  Set<String> loadFavourites() {
    return _prefs.getStringList(favouritesKey)?.toSet() ?? {};
  }

  Future<void> saveFavourites(Set<String> ids) async {
    await _prefs.setStringList(favouritesKey, ids.toList()..sort());
  }

  List<String> loadRecent() {
    return _prefs.getStringList(recentKey) ?? [];
  }

  Future<void> saveRecent(List<String> ids) async {
    await _prefs.setStringList(recentKey, ids);
  }
}
