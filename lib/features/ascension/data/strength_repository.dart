import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/strength_assessment.dart';
import '../domain/strength_record.dart';

/// Local storage for ASCENSION: assessment, strength records, rank history.
///
/// Milestone 02 keys stay unchanged, so existing workout data keeps working.
class StrengthRepository {
  StrengthRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String assessmentKey = 'arete.strength_assessment.v1';
  static const String recordsKey = 'arete.strength_records.v1';
  static const String historyKey = 'arete.rank_history.v1';

  StrengthAssessment? loadAssessment() {
    final raw = _prefs.getString(assessmentKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return StrengthAssessment.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAssessment(StrengthAssessment? assessment) async {
    if (assessment == null) {
      await _prefs.remove(assessmentKey);
      return;
    }
    await _prefs.setString(assessmentKey, jsonEncode(assessment.toJson()));
  }

  List<StrengthRecord> loadRecords() {
    final raw = _prefs.getString(recordsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => StrengthRecord.fromJson(item as Map<String, dynamic>))
          .where((record) => record.id.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRecords(List<StrengthRecord> records) async {
    await _prefs.setString(
      recordsKey,
      jsonEncode(records.map((record) => record.toJson()).toList()),
    );
  }

  List<RankEvent> loadHistory() {
    final raw = _prefs.getString(historyKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => RankEvent.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<RankEvent> events) async {
    await _prefs.setString(
      historyKey,
      jsonEncode(events.map((event) => event.toJson()).toList()),
    );
  }
}
