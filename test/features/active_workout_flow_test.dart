import 'dart:convert';

import 'package:arete/features/arena/data/workout_repository.dart';
import 'package:arete/features/arena/domain/last_performance.dart';
import 'package:arete/features/arena/domain/routine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/arete_test_app.dart';

void main() {
  testWidgets('logs a set, runs the rest timer, and finishes the workout', (
    tester,
  ) async {
    const routine = Routine(
      id: 'routine-push',
      name: 'Push day',
      splitId: 'split-push-pull-legs',
      dayName: 'Push',
      exercises: [
        RoutineExercise(exerciseId: 'ex-bench-press', sets: 2, reps: 8),
      ],
    );
    final lastPerformance = LastPerformance(
      weight: 80,
      reps: 8,
      doneSets: 3,
      date: DateTime(2026, 1, 5),
    );

    await pumpArete(
      tester,
      size: const Size(800, 1400),
      prefsValues: {
        ...profilePrefs(),
        WorkoutRepository.routinesKey: jsonEncode([routine.toJson()]),
        WorkoutRepository.lastPerformanceKey: jsonEncode({
          'ex-bench-press': lastPerformance.toJson(),
        }),
      },
    );

    await tester.tap(find.text('Arena'));
    await tester.pumpAndSettle();
    expect(find.text('Push day'), findsOneWidget);

    await tester.tap(find.byTooltip('Start routine'));
    await tester.pumpAndSettle();

    // Active workout shows the exercise, previous performance, and prefilled
    // sets from the last session.
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Last time: 80 kg × 8 · 5 Jan'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));

    // Edit the first working set's weight and reps.
    final weightField = find.byType(TextField).at(0);
    final repsField = find.byType(TextField).at(1);
    await tester.enterText(weightField, '82.5');
    await tester.enterText(repsField, '7');
    await tester.pump();

    // Mark the set done: rest timer starts.
    await tester.tap(find.byTooltip('Mark set done').first);
    await tester.pump();
    expect(find.text('Rest 01:30'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Rest 01:29'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '+15s'));
    await tester.pump();
    expect(find.text('Rest 01:44'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Skip'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Rest '), findsNothing);

    // Finish and confirm.
    await tester.tap(find.widgetWithText(TextButton, 'Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Finish workout?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Finish'));
    await tester.pumpAndSettle();

    expect(find.text('ARENA'), findsOneWidget);
    expect(find.text('SESSION IN PROGRESS'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(WorkoutRepository.activeWorkoutKey), isNull);
    final stored = jsonDecode(
      prefs.getString(WorkoutRepository.lastPerformanceKey)!,
    ) as Map<String, dynamic>;
    final bench = stored['ex-bench-press'] as Map<String, dynamic>;
    expect(bench['weight'], 82.5);
    expect(bench['reps'], 7);
    expect(bench['doneSets'], 1);
  });
}
