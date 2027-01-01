import 'dart:io';

import 'package:arete/features/ascension/domain/ascension_summary.dart';
import 'package:arete/features/ascension/domain/one_rep_max.dart';
import 'package:arete/features/ascension/domain/rank.dart';
import 'package:arete/features/ascension/domain/strength_assessment.dart';
import 'package:arete/features/ascension/domain/strength_record.dart';
import 'package:arete/features/ascension/domain/strength_score.dart';
import 'package:arete/features/ascension/domain/strength_standard.dart';
import 'package:flutter_test/flutter_test.dart';

StrengthRecord _record(
  String exerciseId,
  double weightKg,
  int reps, {
  String id = 'r',
  DateTime? at,
}) {
  return StrengthRecord(
    id: id,
    exerciseId: exerciseId,
    weightKg: weightKg,
    reps: reps,
    source: StrengthRecordSource.manual,
    achievedAt: at ?? DateTime.utc(2026, 1, 1),
  );
}

void main() {
  group('Epley one-rep max estimate', () {
    test('uses weight x (1 + reps / 30)', () {
      expect(
        estimateOneRepMax(weightKg: 100, reps: 5),
        closeTo(116.6667, 0.001),
      );
      expect(
        estimateOneRepMax(weightKg: 80, reps: 10),
        closeTo(106.6667, 0.001),
      );
      expect(estimateOneRepMax(weightKg: 60, reps: 3), closeTo(66, 0.001));
    });

    test('returns the weight itself for a single rep', () {
      expect(estimateOneRepMax(weightKg: 140, reps: 1), 140);
    });

    test('rejects invalid entries and very high reps', () {
      expect(estimateOneRepMax(weightKg: 0, reps: 5), isNull);
      expect(estimateOneRepMax(weightKg: -10, reps: 5), isNull);
      expect(estimateOneRepMax(weightKg: 100, reps: 0), isNull);
      expect(estimateOneRepMax(weightKg: 100, reps: -2), isNull);
      expect(estimateOneRepMax(weightKg: 100, reps: 13), isNull);
      expect(estimateOneRepMax(weightKg: 600, reps: 5), isNull);
      expect(estimateOneRepMax(weightKg: double.nan, reps: 5), isNull);
    });

    test('validates weight and rep entries', () {
      expect(validateStrengthEntry(weightKg: 100, reps: 5), isNull);
      expect(validateStrengthEntry(weightKg: null, reps: 5), isNotNull);
      expect(validateStrengthEntry(weightKg: 0, reps: 5), isNotNull);
      expect(validateStrengthEntry(weightKg: 100, reps: null), isNotNull);
      expect(validateStrengthEntry(weightKg: 100, reps: 13), contains('12'));
      expect(validateStrengthEntry(weightKg: double.nan, reps: 5), isNotNull);
      expect(
        validateStrengthEntry(weightKg: double.infinity, reps: 5),
        isNotNull,
      );
    });
  });

  group('strength scoring', () {
    final bench = benchmarkLiftFor('ex-bench-press')!;

    test('scores body-weight-relative strength, not raw weight', () {
      // 60 kg lifter benches 100 kg: ratio 1.67.
      final lighter = liftStrengthScore(
        lift: bench,
        estimatedOneRepMaxKg: 100,
        bodyWeightKg: 60,
      );
      // 100 kg lifter benches 120 kg: ratio 1.2.
      final heavier = liftStrengthScore(
        lift: bench,
        estimatedOneRepMaxKg: 120,
        bodyWeightKg: 100,
      );

      expect(lighter, greaterThan(heavier));
      expect(lighter, closeTo(91.875, 0.01));
      expect(heavier, closeTo(71.4286, 0.01));
    });

    test('returns 0 for invalid body weight or lift data', () {
      expect(
        liftStrengthScore(
          lift: bench,
          estimatedOneRepMaxKg: 100,
          bodyWeightKg: 0,
        ),
        0,
      );
      expect(
        liftStrengthScore(
          lift: bench,
          estimatedOneRepMaxKg: 0,
          bodyWeightKg: 80,
        ),
        0,
      );
      expect(
        liftStrengthScore(
          lift: bench,
          estimatedOneRepMaxKg: 100,
          bodyWeightKg: 20,
        ),
        0,
      );
    });

    test('caps the score at 100 and passes through the anchors', () {
      expect(
        liftStrengthScore(
          lift: bench,
          estimatedOneRepMaxKg: 80,
          bodyWeightKg: 80,
        ),
        closeTo(60, 0.001),
      );
      expect(
        liftStrengthScore(
          lift: bench,
          estimatedOneRepMaxKg: 400,
          bodyWeightKg: 80,
        ),
        100,
      );
      // The same ratio gain is worth fewer points near the top.
      double gain(double from, double to) {
        return liftStrengthScore(
              lift: bench,
              estimatedOneRepMaxKg: 80 * to,
              bodyWeightKg: 80,
            ) -
            liftStrengthScore(
              lift: bench,
              estimatedOneRepMaxKg: 80 * from,
              bodyWeightKg: 80,
            );
      }

      final noviceGain = gain(0.75, 0.80);
      final advancedGain = gain(1.50, 1.55);
      final eliteGain = gain(1.75, 1.80);
      expect(noviceGain, greaterThan(advancedGain));
      expect(advancedGain, greaterThan(eliteGain));
      expect(eliteGain, greaterThan(0));
    });

    test('combines a balanced profile; a missing lift counts as zero', () {
      // All five lifts at intermediate ratios for an 80 kg lifter.
      final intermediate = {
        'ex-bench-press': 80 * 1.0,
        'ex-back-squat': 80 * 1.4,
        'ex-deadlift': 80 * 1.75,
        'ex-overhead-press': 80 * 0.7,
        'ex-barbell-row': 80 * 0.85,
      };
      expect(
        overallStrengthScore(
          bestOneRepMaxByExercise: intermediate,
          bodyWeightKg: 80,
        ),
        closeTo(60, 0.001),
      );
      // One elite bench press alone is far lower than a balanced profile.
      final oneLift = overallStrengthScore(
        bestOneRepMaxByExercise: {'ex-bench-press': 80 * 1.75},
        bodyWeightKg: 80,
      );
      expect(oneLift, closeTo(23.75, 0.001));
      expect(
        overallStrengthScore(
          bestOneRepMaxByExercise: const {},
          bodyWeightKg: 80,
        ),
        0,
      );
    });
  });

  group('rank hierarchy and assignment', () {
    test('has eight ranks from Mortal to Titan in order', () {
      expect(AscensionRank.values, hasLength(8));
      expect(AscensionRank.values.map((rank) => rank.displayName).toList(), [
        'Mortal',
        'Acolyte',
        'Spartan',
        'Gladiator',
        'Centurion',
        'Demigod',
        'Olympian',
        'Titan',
      ]);
      for (final rank in AscensionRank.values) {
        expect(rank.description, isNotEmpty);
        expect(
          File(rank.emblemAsset).existsSync(),
          isTrue,
          reason: 'Missing emblem for ${rank.displayName}',
        );
      }
      expect(
        AscensionRank.values.map((rank) => rank.emblemAsset).toSet(),
        hasLength(8),
      );
      expect(AscensionRank.mortal.previous, isNull);
      expect(AscensionRank.titan.next, isNull);
      expect(AscensionRank.gladiator.next, AscensionRank.centurion);
    });

    test('thresholds increase and map scores to ranks', () {
      const config = AscensionConfig.standard;
      var previous = -1.0;
      for (final rank in AscensionRank.values) {
        final threshold = config.thresholdFor(rank);
        expect(threshold, greaterThan(previous));
        previous = threshold;
        expect(config.rankForScore(threshold), rank);
        expect(config.rankForScore(100), AscensionRank.titan);
      }
      expect(config.rankForScore(0), AscensionRank.mortal);
      expect(config.rankForScore(9.99), AscensionRank.mortal);
      expect(config.rankForScore(90.99), AscensionRank.olympian);
      expect(config.rankForScore(70), AscensionRank.demigod);
    });

    test('rank thresholds are configurable', () {
      const easy = AscensionConfig(
        thresholds: {
          AscensionRank.mortal: 0,
          AscensionRank.acolyte: 1,
          AscensionRank.spartan: 2,
          AscensionRank.gladiator: 3,
          AscensionRank.centurion: 4,
          AscensionRank.demigod: 5,
          AscensionRank.olympian: 6,
          AscensionRank.titan: 7,
        },
      );
      expect(easy.rankForScore(7), AscensionRank.titan);
      expect(easy.rankForScore(6.9), AscensionRank.olympian);
    });
  });

  group('summary and progression', () {
    test('assigns an initial rank from an assessment', () {
      final summary = AscensionSummary.from(
        assessment: StrengthAssessment(
          bodyWeightKg: 80,
          experience: 'Intermediate',
          lifts: const [
            AssessmentLift(exerciseId: 'ex-bench-press', weightKg: 80, reps: 1),
            AssessmentLift(exerciseId: 'ex-back-squat', weightKg: 112, reps: 1),
            AssessmentLift(exerciseId: 'ex-deadlift', weightKg: 140, reps: 1),
            AssessmentLift(
              exerciseId: 'ex-overhead-press',
              weightKg: 56,
              reps: 1,
            ),
            AssessmentLift(exerciseId: 'ex-barbell-row', weightKg: 68, reps: 1),
          ],
          completedAt: DateTime.utc(2026, 1, 1),
        ),
        records: const [],
        bodyWeightKg: 80,
      );

      expect(summary.currentScore, closeTo(60, 0.001));
      expect(summary.currentRank, AscensionRank.centurion);
      expect(summary.nextRank, AscensionRank.demigod);
      expect(summary.pointsToNext, closeTo(10, 0.001));
      expect(summary.progressToNext, closeTo(4 / 14, 0.001));
    });

    test('starts a new user at Mortal with no records', () {
      final summary = AscensionSummary.from(
        records: const [],
        bodyWeightKg: 80,
      );
      expect(summary.currentRank, AscensionRank.mortal);
      expect(summary.currentScore, 0);
      expect(summary.hasRecords, isFalse);
      expect(summary.strongest, isEmpty);
      expect(summary.missingLifts, hasLength(5));
      expect(summary.progressToNext, 0);
      expect(summary.pointsToNext, 10);
    });

    test('shows the strongest lift, the weak lift, and improvements', () {
      final records = [
        _record('ex-bench-press', 80, 1, id: 'a', at: DateTime.utc(2026, 1, 1)),
        _record(
          'ex-bench-press',
          85,
          1,
          id: 'b',
          at: DateTime.utc(2026, 1, 10),
        ),
        _record('ex-back-squat', 80, 1, id: 'c', at: DateTime.utc(2026, 1, 5)),
      ];
      final summary = AscensionSummary.from(records: records, bodyWeightKg: 80);

      expect(summary.strongest.first.standard.exerciseId, 'ex-bench-press');
      expect(summary.strongest.first.estimatedOneRepMaxKg, 85);
      expect(summary.weakest.first.standard.exerciseId, 'ex-back-squat');
      expect(summary.missingLifts, hasLength(3));
      expect(summary.recentImprovements, hasLength(1));
      expect(
        summary.recentImprovements.single.standard.exerciseId,
        'ex-bench-press',
      );
      expect(summary.recentImprovements.single.previousBestKg, 80);
      expect(summary.recentImprovements.single.newBestKg, 85);
    });

    test('ignores invalid records and unknown exercises', () {
      final summary = AscensionSummary.from(
        records: [
          _record('ex-bench-press', 0, 5, id: 'zero'),
          _record('ex-bench-press', 100, 20, id: 'too-many-reps'),
          _record('ex-bench-press', 600, 5, id: 'too-heavy'),
          _record('ex-incline-db-press', 30, 8, id: 'not-benchmark'),
        ],
        bodyWeightKg: 80,
      );
      expect(summary.hasRecords, isFalse);
      expect(summary.currentScore, 0);
      expect(summary.currentRank, AscensionRank.mortal);
    });

    test('Titan is the top rank with no next rank', () {
      final best = {
        'ex-bench-press': 80 * 1.75,
        'ex-back-squat': 80 * 2.3,
        'ex-deadlift': 80 * 2.75,
        'ex-overhead-press': 80 * 1.1,
        'ex-barbell-row': 80 * 1.35,
      };
      final records = [
        for (final entry in best.entries) _record(entry.key, entry.value, 1),
      ];
      final summary = AscensionSummary.from(records: records, bodyWeightKg: 80);
      expect(summary.currentScore, closeTo(95, 0.001));
      expect(summary.currentRank, AscensionRank.titan);
      expect(summary.nextRank, isNull);
      expect(summary.progressToNext, 1);
      expect(summary.pointsToNext, 0);
    });
  });
}
