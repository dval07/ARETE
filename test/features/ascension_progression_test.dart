import 'dart:convert';

import 'package:arete/core/providers.dart';
import 'package:arete/features/arena/data/workout_repository.dart';
import 'package:arete/features/arena/domain/active_workout.dart';
import 'package:arete/features/arena/domain/last_performance.dart';
import 'package:arete/features/arena/domain/routine.dart';
import 'package:arete/features/ascension/application/ascension_controller.dart';
import 'package:arete/features/ascension/data/strength_repository.dart';
import 'package:arete/features/ascension/domain/one_rep_max.dart';
import 'package:arete/features/ascension/domain/rank.dart';
import 'package:arete/features/ascension/domain/strength_assessment.dart';
import 'package:arete/features/ascension/domain/strength_record.dart';
import 'package:arete/features/ascension/domain/workout_strength.dart';
import 'package:arete/features/onboarding/application/profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/arete_test_app.dart';

/// Five lifts that all sit exactly on the novice-to-intermediate midpoint for
/// an 80 kg lifter. Each scores 50, so the overall score is 50 (Gladiator).
const List<AssessmentLift> _gladiatorLifts = [
  AssessmentLift(exerciseId: 'ex-bench-press', weightKg: 60, reps: 5),
  AssessmentLift(exerciseId: 'ex-back-squat', weightKg: 80, reps: 6),
  AssessmentLift(exerciseId: 'ex-deadlift', weightKg: 122, reps: 1),
  AssessmentLift(exerciseId: 'ex-overhead-press', weightKg: 40, reps: 6),
  AssessmentLift(exerciseId: 'ex-barbell-row', weightKg: 58, reps: 1),
];

Future<ProviderContainer> _container([Map<String, Object>? prefsValues]) async {
  final prefs = await mockPrefs(prefsValues ?? profilePrefs());
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  await container.read(profileProvider.future);
  await container.read(ascensionProvider.future);
  return container;
}

void main() {
  group('ASCENSION controller', () {
    test('saves the initial assessment and assigns a rank', () async {
      final container = await _container();
      final controller = container.read(ascensionProvider.notifier);

      final promotion = await controller.saveAssessment(
        bodyWeightKg: 80,
        experience: 'Intermediate',
        lifts: _gladiatorLifts,
      );

      expect(promotion, isNull, reason: 'initial rank is not a promotion');
      final state = container.read(ascensionProvider).value!;
      expect(state.assessment, isNotNull);
      expect(state.records, hasLength(5));
      expect(
        state.records.every(
          (record) => record.source == StrengthRecordSource.assessment,
        ),
        isTrue,
      );
      expect(state.history, hasLength(1));
      expect(state.history.single.rank, 'gladiator');
      expect(state.history.single.reason, 'initial_assessment');
    });

    test(
      'promotes when a new record raises the rank, then corrects on delete',
      () async {
        final container = await _container();
        final controller = container.read(ascensionProvider.notifier);
        await controller.saveAssessment(
          bodyWeightKg: 80,
          experience: 'Intermediate',
          lifts: _gladiatorLifts,
        );

        // 100 kg x 5 -> e1RM 116.7 kg. Bench score rises from 50 to about 84.1,
        // which lifts the overall score from 50 to about 58.5 (Centurion).
        final promotion = await controller.addRecord(
          exerciseId: 'ex-bench-press',
          weightKg: 100,
          reps: 5,
          isVerifiedPr: true,
        );

        expect(promotion, isNotNull);
        expect(promotion!.from, AscensionRank.gladiator);
        expect(promotion.to, AscensionRank.centurion);
        expect(promotion.score, closeTo(58.51, 0.1));

        var state = container.read(ascensionProvider).value!;
        expect(state.history, hasLength(2));
        expect(state.history.last.reason, 'promotion');
        expect(state.history.last.rank, 'centurion');
        final added = state.records.firstWhere(
          (record) => record.source == StrengthRecordSource.manual,
        );
        expect(added.exerciseId, 'ex-bench-press');
        expect(added.isVerifiedPr, isTrue);

        // A weaker entry does not change the best record or the rank.
        await controller.addRecord(
          exerciseId: 'ex-bench-press',
          weightKg: 65,
          reps: 3,
        );
        state = container.read(ascensionProvider).value!;
        expect(state.history, hasLength(2));

        // Removing the best record drops the score back to Gladiator.
        final down = await controller.deleteRecord(added.id);
        expect(down, isNull);
        state = container.read(ascensionProvider).value!;
        expect(state.history, hasLength(3));
        expect(state.history.last.rank, 'gladiator');
        expect(state.history.last.reason, 'correction');
      },
    );

    test(
      'editing an assessment record also updates its assessment lift',
      () async {
        final container = await _container();
        final controller = container.read(ascensionProvider.notifier);
        await controller.saveAssessment(
          bodyWeightKg: 80,
          experience: 'Intermediate',
          lifts: _gladiatorLifts,
        );
        final state = container.read(ascensionProvider).value!;
        final bench = state.records.firstWhere(
          (record) => record.exerciseId == 'ex-bench-press',
        );

        await controller.updateRecord(bench.copyWith(weightKg: 40, reps: 5));
        final updated = container.read(ascensionProvider).value!;
        final lift = updated.assessment!.lifts.firstWhere(
          (item) => item.exerciseId == 'ex-bench-press',
        );
        expect(lift.weightKg, 40);
        expect(lift.reps, 5);
      },
    );

    test(
      'deleting an assessment record also removes its assessment lift',
      () async {
        final container = await _container();
        final controller = container.read(ascensionProvider.notifier);
        await controller.saveAssessment(
          bodyWeightKg: 80,
          experience: 'Intermediate',
          lifts: _gladiatorLifts,
        );
        final state = container.read(ascensionProvider).value!;
        final bench = state.records.firstWhere(
          (record) => record.exerciseId == 'ex-bench-press',
        );

        await controller.deleteRecord(bench.id);
        final updated = container.read(ascensionProvider).value!;
        expect(
          updated.assessment!.lifts.any(
            (item) => item.exerciseId == 'ex-bench-press',
          ),
          isFalse,
        );
        // Without the bench, only 75% of the score remains: 37.5 -> Spartan.
        expect(updated.history.last.rank, 'spartan');
        expect(updated.history.last.reason, 'correction');
      },
    );

    test('allows correcting a mistyped record', () async {
      final container = await _container();
      final controller = container.read(ascensionProvider.notifier);
      final promotion = await controller.addRecord(
        exerciseId: 'ex-bench-press',
        weightKg: 100,
        reps: 5,
      );
      expect(promotion, isNull, reason: 'no history yet');
      final state = container.read(ascensionProvider).value!;
      expect(state.history.single.rank, 'acolyte');
      final record = state.records.single;

      // Correct 100 kg down to 80 kg x 5 -> e1RM 93.3 -> overall about 17.4,
      // still inside Acolyte, so no rank change event is added.
      await controller.updateRecord(record.copyWith(weightKg: 80));
      final updated = container.read(ascensionProvider).value!;
      expect(updated.records.single.weightKg, 80);
      expect(updated.history, hasLength(1));

      // Correct it further down to 40 kg x 5 -> e1RM 46.7 -> overall 8.7
      // (Mortal), which records a correction event.
      await controller.updateRecord(record.copyWith(weightKg: 40));
      final corrected = container.read(ascensionProvider).value!;
      expect(corrected.records.single.weightKg, 40);
      expect(corrected.history.last.rank, 'mortal');
      expect(corrected.history.last.reason, 'correction');
    });

    test('rejects invalid manual entries', () async {
      final container = await _container();
      final controller = container.read(ascensionProvider.notifier);

      await expectLater(
        controller.addRecord(
          exerciseId: 'ex-bench-press',
          weightKg: 0,
          reps: 5,
        ),
        throwsA(isA<StrengthEntryException>()),
      );
      await expectLater(
        controller.addRecord(
          exerciseId: 'ex-bench-press',
          weightKg: 100,
          reps: 0,
        ),
        throwsA(isA<StrengthEntryException>()),
      );
      await expectLater(
        controller.addRecord(
          exerciseId: 'ex-bench-press',
          weightKg: 100,
          reps: 20,
        ),
        throwsA(isA<StrengthEntryException>()),
      );
      await expectLater(
        controller.addRecord(
          exerciseId: 'ex-incline-db-press',
          weightKg: 30,
          reps: 8,
        ),
        throwsA(isA<StrengthEntryException>()),
      );
      final state = container.read(ascensionProvider).value!;
      expect(state.records, isEmpty);
      expect(state.history, isEmpty);
    });

    test('validates assessment entries and skips invalid ones', () async {
      final container = await _container();
      final controller = container.read(ascensionProvider.notifier);
      await controller.saveAssessment(
        bodyWeightKg: 80,
        experience: 'Beginner',
        lifts: const [
          AssessmentLift(exerciseId: 'ex-bench-press', weightKg: 0, reps: 5),
          AssessmentLift(exerciseId: 'ex-back-squat', weightKg: 100, reps: 20),
          AssessmentLift(exerciseId: 'ex-deadlift', weightKg: 120, reps: 5),
          AssessmentLift(
            exerciseId: 'ex-incline-db-press',
            weightKg: 30,
            reps: 8,
          ),
        ],
      );
      final state = container.read(ascensionProvider).value!;
      expect(state.records, hasLength(1));
      expect(state.records.single.exerciseId, 'ex-deadlift');
      expect(state.assessment!.lifts, hasLength(1));
    });

    test('persists assessment, records, and history', () async {
      final prefs = await mockPrefs(profilePrefs());
      final first = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(first.dispose);
      await first.read(ascensionProvider.future);
      await first
          .read(ascensionProvider.notifier)
          .saveAssessment(
            bodyWeightKg: 80,
            experience: 'Intermediate',
            lifts: _gladiatorLifts,
          );
      await first
          .read(ascensionProvider.notifier)
          .addRecord(
            exerciseId: 'ex-bench-press',
            weightKg: 100,
            reps: 5,
            isVerifiedPr: true,
          );

      // A fresh container reads the same data from preferences.
      final second = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(second.dispose);
      final restored = await second.read(ascensionProvider.future);
      expect(restored.assessment, isNotNull);
      expect(restored.records, hasLength(6));
      expect(restored.history, hasLength(2));
      expect(restored.history.last.rank, 'centurion');

      // Stored JSON keeps estimated one-rep max out of the saved record.
      final raw = jsonDecode(
        prefs.getString(StrengthRepository.recordsKey)!,
      ) as List<dynamic>;
      expect(
        (raw.first as Map<String, dynamic>).containsKey('estimatedOneRepMax'),
        isFalse,
      );
    });
  });

  group('workout strength records', () {
    ActiveWorkout workoutWith(List<ActiveExercise> exercises) {
      return ActiveWorkout(
        id: 'session-strength',
        name: 'Push day',
        startedAt: DateTime.utc(2026, 1, 10, 18),
        exercises: exercises,
      );
    }

    test(
      'picks the best valid completed working set and ignores bad entries',
      () {
        final workout = workoutWith([
          ActiveExercise(
            exerciseId: 'ex-bench-press',
            sets: [
              WorkoutSet(
                id: 'warmup',
                weight: 120,
                reps: 5,
                isWarmUp: true,
                isDone: true,
              ),
              WorkoutSet(id: 'not-done', weight: 120, reps: 5),
              WorkoutSet(id: 'zero', weight: 0, reps: 5, isDone: true),
              WorkoutSet(id: 'no-reps', weight: 100, reps: 0, isDone: true),
              WorkoutSet(id: 'too-many', weight: 100, reps: 20, isDone: true),
              WorkoutSet(id: 'best', weight: 100, reps: 5, isDone: true),
              WorkoutSet(id: 'second', weight: 90, reps: 8, isDone: true),
            ],
          ),
          ActiveExercise(
            exerciseId: 'ex-back-squat',
            sets: [WorkoutSet(id: 'squat', weight: 140, reps: 3, isDone: true)],
          ),
          ActiveExercise(
            exerciseId: 'ex-plank',
            sets: [WorkoutSet(id: 'plank', weight: 10, reps: 5, isDone: true)],
          ),
        ]);

        final candidates = strengthCandidatesFromWorkout(workout);
        expect(candidates.map((item) => item.standard.exerciseId).toList(), [
          'ex-bench-press',
          'ex-back-squat',
        ]);
        // 90 kg x 8 -> e1RM 114 kg beats 100 kg x 5 -> e1RM 116.7 kg? No:
        // 100 x 5 = 116.67 kg, 90 x 8 = 114.0 kg. The 100 x 5 set wins.
        expect(candidates.first.weightKg, 100);
        expect(candidates.first.reps, 5);
        expect(candidates.first.estimatedOneRepMaxKg, closeTo(116.667, 0.001));
        expect(candidates.last.weightKg, 140);
        expect(candidates.last.reps, 3);
      },
    );

    test(
      'records workout improvements only when they beat the previous best',
      () async {
        final container = await _container();
        final controller = container.read(ascensionProvider.notifier);

        // Start from the Gladiator assessment (score 50).
        await controller.saveAssessment(
          bodyWeightKg: 80,
          experience: 'Intermediate',
          lifts: _gladiatorLifts,
        );

        final firstWorkout = workoutWith([
          ActiveExercise(
            exerciseId: 'ex-bench-press',
            sets: [WorkoutSet(id: 'b1', weight: 100, reps: 5, isDone: true)],
          ),
        ]);
        final preview = await controller.previewWorkoutRecords(firstWorkout);
        expect(preview, hasLength(1));
        final promotion = await controller.recordWorkoutRecords(
          firstWorkout,
          now: DateTime.utc(2026, 1, 10),
        );
        var state = container.read(ascensionProvider).value!;
        expect(state.records, hasLength(6));
        final workoutRecord = state.records.firstWhere(
          (record) => record.source == StrengthRecordSource.workout,
        );
        expect(workoutRecord.sessionId, 'session-strength');
        expect(promotion, isNotNull);
        expect(promotion!.from, AscensionRank.gladiator);
        expect(promotion.to, AscensionRank.centurion);
        expect(state.history.last.reason, 'promotion');

        // A lighter session does not add a record.
        final lighterWorkout = workoutWith([
          ActiveExercise(
            exerciseId: 'ex-bench-press',
            sets: [WorkoutSet(id: 'b2', weight: 90, reps: 5, isDone: true)],
          ),
        ]);
        expect(await controller.previewWorkoutRecords(lighterWorkout), isEmpty);
        await controller.recordWorkoutRecords(lighterWorkout);
        state = container.read(ascensionProvider).value!;
        expect(state.records, hasLength(6));
        expect(state.history, hasLength(2));
      },
    );

    test('rejects entries above the rep limit through validation', () {
      expect(estimateOneRepMax(weightKg: 50, reps: 30), isNull);
      expect(maxEstimateReps, 12);
    });
  });

  group('Milestone 02 data compatibility', () {
    test(
      'loads old prefs without ascension keys and keeps workout data',
      () async {
        const routine = Routine(
          id: 'routine-old',
          name: 'Legacy push day',
          exercises: [
            RoutineExercise(exerciseId: 'ex-bench-press', sets: 3, reps: 8),
          ],
        );
        final lastPerformance = LastPerformance(
          weight: 75,
          reps: 8,
          doneSets: 3,
          date: DateTime(2026, 1, 5),
        );
        final container = await _container({
          ...profilePrefs(),
          WorkoutRepository.routinesKey: jsonEncode([routine.toJson()]),
          WorkoutRepository.lastPerformanceKey: jsonEncode({
            'ex-bench-press': lastPerformance.toJson(),
          }),
        });

        final ascension = container.read(ascensionProvider).value!;
        expect(ascension.assessment, isNull);
        expect(ascension.records, isEmpty);
        expect(ascension.history, isEmpty);

        // Milestone 02 data is untouched.
        final prefs = await SharedPreferences.getInstance();
        final storedRoutine = jsonDecode(
          prefs.getString(WorkoutRepository.routinesKey)!,
        ) as List<dynamic>;
        expect(
          (storedRoutine.single as Map<String, dynamic>)['name'],
          'Legacy push day',
        );
        expect(prefs.getString(StrengthRepository.assessmentKey), isNull);
        expect(prefs.getString(WorkoutRepository.activeWorkoutKey), isNull);
      },
    );
  });
}
