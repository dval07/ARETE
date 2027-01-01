import 'one_rep_max.dart';
import 'strength_standard.dart';

/// Where a strength record came from.
enum StrengthRecordSource {
  assessment,
  workout,
  manual;

  static StrengthRecordSource fromName(String? name) {
    for (final value in StrengthRecordSource.values) {
      if (value.name == name) return value;
    }
    return StrengthRecordSource.manual;
  }
}

/// A recorded lift that counts towards ASCENSION strength scores.
///
/// Records are history entries. Rank and score are never stored on a record;
/// they are recalculated from the records.
class StrengthRecord {
  const StrengthRecord({
    required this.id,
    required this.exerciseId,
    required this.weightKg,
    required this.reps,
    this.isVerifiedPr = false,
    this.source = StrengthRecordSource.manual,
    required this.achievedAt,
    this.sessionId,
  });

  final String id;
  final String exerciseId;
  final double weightKg;
  final int reps;

  /// True when the user marked this set as a verified personal record.
  final bool isVerifiedPr;
  final StrengthRecordSource source;
  final DateTime achievedAt;
  final String? sessionId;

  double? get estimatedOneRepMax =>
      estimateOneRepMax(weightKg: weightKg, reps: reps);

  LiftStandard? get standard => benchmarkLiftFor(exerciseId);

  StrengthRecord copyWith({
    double? weightKg,
    int? reps,
    bool? isVerifiedPr,
    DateTime? achievedAt,
  }) {
    return StrengthRecord(
      id: id,
      exerciseId: exerciseId,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      isVerifiedPr: isVerifiedPr ?? this.isVerifiedPr,
      source: source,
      achievedAt: achievedAt ?? this.achievedAt,
      sessionId: sessionId,
    );
  }

  factory StrengthRecord.fromJson(Map<String, dynamic> json) {
    return StrengthRecord(
      id: json['id'] as String? ?? '',
      exerciseId: json['exerciseId'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      isVerifiedPr: json['isVerifiedPr'] as bool? ?? false,
      source: StrengthRecordSource.fromName(json['source'] as String?),
      achievedAt:
          DateTime.tryParse(json['achievedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      sessionId: json['sessionId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'weightKg': weightKg,
      'reps': reps,
      'isVerifiedPr': isVerifiedPr,
      'source': source.name,
      'achievedAt': achievedAt.toIso8601String(),
      'sessionId': sessionId,
    };
  }
}

/// A rank change event saved in the rank history.
class RankEvent {
  const RankEvent({
    required this.rank,
    required this.score,
    required this.achievedAt,
    required this.reason,
  });

  final String rank;
  final double score;
  final DateTime achievedAt;

  /// Short machine label: `initial_assessment`, `promotion`, or `correction`.
  final String reason;

  factory RankEvent.fromJson(Map<String, dynamic> json) {
    return RankEvent(
      rank: json['rank'] as String? ?? 'mortal',
      score: (json['score'] as num?)?.toDouble() ?? 0,
      achievedAt:
          DateTime.tryParse(json['achievedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      reason: json['reason'] as String? ?? 'promotion',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rank': rank,
      'score': score,
      'achievedAt': achievedAt.toIso8601String(),
      'reason': reason,
    };
  }
}
