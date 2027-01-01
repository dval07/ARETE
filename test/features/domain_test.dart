import 'package:arete/features/arena/domain/active_workout.dart';
import 'package:arete/features/arena/domain/last_performance.dart';
import 'package:arete/features/arena/domain/routine.dart';
import 'package:arete/features/arena/domain/training_split.dart';
import 'package:arete/features/armory/domain/exercise_library.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('exercise library', () {
    test('ships preset exercises with complete data', () {
      expect(presetExercises, hasLength(41));
      expect(
        presetExercises.map((exercise) => exercise.id).toSet(),
        hasLength(41),
      );
      for (final exercise in presetExercises) {
        expect(exercise.name, isNotEmpty);
        expect(muscleGroups, contains(exercise.muscleGroup));
        expect(equipmentTypes, contains(exercise.equipment));
        expect(exercise.instructions, isNotEmpty);
        expect(exercise.isCustom, isFalse);
      }
    });

    test('filters by search, muscle group, equipment, and favourites', () {
      final chest = filterExercises(presetExercises, muscleGroup: 'Chest');
      expect(chest, hasLength(4));
      expect(
        chest.every((exercise) => exercise.muscleGroup == 'Chest'),
        isTrue,
      );

      final bodyweightChest = filterExercises(
        presetExercises,
        muscleGroup: 'Chest',
        equipment: 'Bodyweight',
      );
      expect(bodyweightChest.map((exercise) => exercise.name), ['Push-Up']);

      final search = filterExercises(presetExercises, query: 'bench');
      expect(search.map((exercise) => exercise.name), ['Bench Press']);

      final favourites = filterExercises(
        presetExercises,
        favouritesOnly: true,
        favouriteIds: {'ex-plank', 'ex-back-squat'},
      );
      expect(favourites.map((exercise) => exercise.id).toSet(), {
        'ex-plank',
        'ex-back-squat',
      });
    });
  });

  group('routines and splits', () {
    test('round-trips routine JSON', () {
      const routine = Routine(
        id: 'routine-1',
        name: 'Push day',
        splitId: 'split-push-pull-legs',
        dayName: 'Push',
        exercises: [
          RoutineExercise(exerciseId: 'ex-bench-press', sets: 4, reps: 6),
        ],
      );

      final copy = Routine.fromJson(routine.toJson());

      expect(copy.id, routine.id);
      expect(copy.name, 'Push day');
      expect(copy.splitId, 'split-push-pull-legs');
      expect(copy.dayName, 'Push');
      expect(copy.exercises.single.exerciseId, 'ex-bench-press');
      expect(copy.exercises.single.sets, 4);
      expect(copy.exercises.single.reps, 6);
      expect(copy.totalSets, 4);
    });

    test('labels splits and days', () {
      expect(
        splitLabel('split-push-pull-legs', 'Push'),
        'Push / Pull / Legs · Push',
      );
      expect(splitLabel(null, null), 'No split');
      expect(splitById('split-upper-lower')?.days, hasLength(4));
    });
  });

  group('active workout', () {
    test('round-trips active workout JSON with warm-up sets and RPE', () {
      final workout = ActiveWorkout(
        id: 'session-1',
        name: 'Push day',
        startedAt: DateTime.utc(2026, 1, 5, 18, 30),
        exercises: [
          ActiveExercise(
            exerciseId: 'ex-bench-press',
            sets: [
              WorkoutSet(
                id: 'set-1',
                weight: 60,
                reps: 8,
                isWarmUp: true,
                isDone: true,
              ),
              WorkoutSet(
                id: 'set-2',
                weight: 80,
                reps: 6,
                rpe: 8.5,
                isDone: true,
              ),
            ],
          ),
        ],
      );

      final copy = ActiveWorkout.fromJson(workout.toJson());

      expect(copy.id, 'session-1');
      expect(copy.startedAt, DateTime.utc(2026, 1, 5, 18, 30));
      expect(copy.exercises.single.sets, hasLength(2));
      expect(copy.exercises.single.sets.first.isWarmUp, isTrue);
      expect(copy.exercises.single.sets.last.rpe, 8.5);
      expect(copy.doneSetCount, 2);
      expect(copy.hasCompletedSet, isTrue);
    });

    test('toggles and cleans up supersets', () {
      final workout = ActiveWorkout(
        id: 'session-2',
        name: 'Quick workout',
        startedAt: DateTime.utc(2026, 1, 5),
        exercises: [
          ActiveExercise(exerciseId: 'ex-bench-press', sets: []),
          ActiveExercise(exerciseId: 'ex-barbell-row', sets: []),
          ActiveExercise(exerciseId: 'ex-plank', sets: []),
        ],
      );

      workout.toggleSupersetWithNext(0);
      expect(workout.exercises[0].supersetGroup, 1);
      expect(workout.exercises[1].supersetGroup, 1);
      expect(workout.exercises[2].supersetGroup, isNull);

      workout.toggleSupersetWithNext(0);
      expect(workout.exercises[0].supersetGroup, isNull);
      expect(workout.exercises[1].supersetGroup, isNull);

      // Removing the second exercise leaves a single member, so the group is
      // cleared.
      workout.toggleSupersetWithNext(0);
      workout.exercises.removeAt(1);
      workout.cleanupSupersets();
      expect(workout.exercises[0].supersetGroup, isNull);
    });
  });

  group('last performance', () {
    test('formats weights and dates', () {
      final record = LastPerformance(
        weight: 80,
        reps: 8,
        doneSets: 3,
        date: DateTime(2026, 1, 5),
      );
      expect(record.summary, '80 kg × 8');
      expect(record.shortDate, '5 Jan');
      expect(formatWeight(82.5), '82.5');
      expect(formatWeight(82.0), '82');

      final copy = LastPerformance.fromJson(record.toJson());
      expect(copy.summary, '80 kg × 8');
      expect(copy.doneSets, 3);
    });
  });
}
