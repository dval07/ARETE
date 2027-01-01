import 'rank.dart';
import 'strength_assessment.dart';
import 'strength_record.dart';
import 'strength_score.dart';
import 'strength_standard.dart';

/// The best recorded strength for one benchmark lift.
class LiftStrength {
  const LiftStrength({
    required this.standard,
    required this.bestRecord,
    required this.estimatedOneRepMaxKg,
    required this.score,
  });

  final LiftStandard standard;
  final StrengthRecord? bestRecord;
  final double estimatedOneRepMaxKg;
  final double score;

  bool get hasRecord => bestRecord != null || estimatedOneRepMaxKg > 0;
}

/// A record that beat the previous best estimated one-rep max for a lift.
class StrengthImprovement {
  const StrengthImprovement({
    required this.standard,
    required this.previousBestKg,
    required this.newBestKg,
    required this.achievedAt,
  });

  final LiftStandard standard;
  final double previousBestKg;
  final double newBestKg;
  final DateTime achievedAt;
}

/// A rank change that needs the rank-up celebration.
class RankPromotion {
  const RankPromotion({
    required this.from,
    required this.to,
    required this.score,
  });

  final AscensionRank from;
  final AscensionRank to;
  final double score;
}

/// Everything the Ascension screen and Pantheon need.
///
/// Current rank and score are always calculated from records and the active
/// [AscensionConfig]. They are never read from stored statistics.
class AscensionSummary {
  const AscensionSummary({
    required this.config,
    required this.bodyWeightKg,
    required this.currentRank,
    required this.currentScore,
    required this.nextRank,
    required this.progressToNext,
    required this.lifts,
    required this.strongest,
    required this.weakest,
    required this.missingLifts,
    required this.recentImprovements,
    required this.history,
    required this.recordCount,
  });

  final AscensionConfig config;
  final double bodyWeightKg;
  final AscensionRank currentRank;
  final double currentScore;
  final AscensionRank? nextRank;

  /// 0 to 1 progress from [currentRank] to [nextRank]. 1 at Titan.
  final double progressToNext;

  /// One entry for each benchmark lift, in standard order.
  final List<LiftStrength> lifts;

  /// Recorded lifts sorted by score, strongest first.
  final List<LiftStrength> strongest;

  /// Recorded lifts sorted by score, weakest first.
  final List<LiftStrength> weakest;

  /// Benchmark lifts with no valid record yet.
  final List<LiftStrength> missingLifts;

  /// Improvements found by walking each lift's history in time order.
  final List<StrengthImprovement> recentImprovements;

  /// Rank events, newest first.
  final List<RankEvent> history;

  final int recordCount;

  bool get hasRecords => recordCount > 0;

  bool get hasAnyLift => lifts.any((lift) => lift.hasRecord);

  /// Score still needed for the next rank. Zero at Titan.
  double get pointsToNext {
    final next = nextRank;
    if (next == null) return 0;
    final remaining = config.thresholdFor(next) - currentScore;
    return remaining > 0 ? remaining : 0;
  }

  static AscensionSummary from({
    StrengthAssessment? assessment,
    required List<StrengthRecord> records,
    List<RankEvent> history = const [],
    required double bodyWeightKg,
    AscensionConfig config = AscensionConfig.standard,
  }) {
    final bestEstimate = <String, double>{};
    final bestRecordByExercise = <String, StrengthRecord>{};
    var validRecordCount = 0;
    for (final record in records) {
      final estimate = record.estimatedOneRepMax;
      if (estimate == null) continue;
      if (benchmarkLiftFor(record.exerciseId) == null) continue;
      validRecordCount++;
      final current = bestEstimate[record.exerciseId];
      final currentRecord = bestRecordByExercise[record.exerciseId];
      final isLaterTie =
          currentRecord != null &&
          (estimate - current!).abs() <= 0.001 &&
          record.achievedAt.isAfter(currentRecord.achievedAt);
      if (current == null || estimate > current + 0.001 || isLaterTie) {
        bestEstimate[record.exerciseId] = estimate;
        bestRecordByExercise[record.exerciseId] = record;
      }
    }
    // Assessment lifts count even before (or without) matching records.
    for (final lift in assessment?.lifts ?? const <AssessmentLift>[]) {
      final standard = benchmarkLiftFor(lift.exerciseId);
      final estimate = lift.estimatedOneRepMax;
      if (standard == null || estimate == null) continue;
      if (estimate > (bestEstimate[lift.exerciseId] ?? 0) + 0.001) {
        bestEstimate[lift.exerciseId] = estimate;
        bestRecordByExercise.remove(lift.exerciseId);
      }
    }

    final lifts = <LiftStrength>[];
    for (final standard in config.lifts) {
      final best = bestRecordByExercise[standard.exerciseId];
      final estimate = bestEstimate[standard.exerciseId] ?? 0;
      final score = estimate <= 0
          ? 0.0
          : liftStrengthScore(
              lift: standard,
              estimatedOneRepMaxKg: estimate,
              bodyWeightKg: bodyWeightKg,
            );
      lifts.add(
        LiftStrength(
          standard: standard,
          bestRecord: best,
          estimatedOneRepMaxKg: estimate,
          score: score,
        ),
      );
    }

    final score = overallStrengthScore(
      bestOneRepMaxByExercise: bestEstimate,
      bodyWeightKg: bodyWeightKg,
      lifts: config.lifts,
    );
    final rank = config.rankForScore(score);

    final withRecords = lifts.where((lift) => lift.hasRecord).toList();
    final strongest = [...withRecords]
      ..sort((a, b) => b.score.compareTo(a.score));
    final weakest = [...withRecords]
      ..sort((a, b) => a.score.compareTo(b.score));
    final missing = lifts.where((lift) => !lift.hasRecord).toList();

    return AscensionSummary(
      config: config,
      bodyWeightKg: bodyWeightKg,
      currentRank: rank,
      currentScore: score,
      nextRank: rank.next,
      progressToNext: config.progressToNext(score),
      lifts: lifts,
      strongest: strongest,
      weakest: weakest,
      missingLifts: missing,
      recentImprovements: _improvements(records, config),
      history: [...history]..sort((a, b) => b.achievedAt.compareTo(a.achievedAt)),
      recordCount: validRecordCount,
    );
  }

  static List<StrengthImprovement> _improvements(
    List<StrengthRecord> records,
    AscensionConfig config,
  ) {
    final improvements = <StrengthImprovement>[];
    for (final standard in config.lifts) {
      final forLift =
          records
              .where((record) => record.exerciseId == standard.exerciseId)
              .where((record) => record.estimatedOneRepMax != null)
              .toList()
            ..sort((a, b) => a.achievedAt.compareTo(b.achievedAt));
      double? best;
      for (final record in forLift) {
        final estimate = record.estimatedOneRepMax!;
        if (best != null && estimate > best + 0.05) {
          improvements.add(
            StrengthImprovement(
              standard: standard,
              previousBestKg: best,
              newBestKg: estimate,
              achievedAt: record.achievedAt,
            ),
          );
        }
        if (best == null || estimate > best) best = estimate;
      }
    }
    improvements.sort((a, b) => b.achievedAt.compareTo(a.achievedAt));
    return improvements;
  }
}
