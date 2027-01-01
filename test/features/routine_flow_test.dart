import 'dart:convert';

import 'package:arete/features/arena/data/workout_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/arete_test_app.dart';

void main() {
  testWidgets('creates a routine with a split and an exercise, then saves it', (
    tester,
  ) async {
    await pumpArete(tester, size: const Size(800, 1400));

    await tester.tap(find.text('Arena'));
    await tester.pumpAndSettle();
    expect(find.text('No routines yet'), findsOneWidget);

    await tester.tap(find.text('New routine'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Push day');

    // Pick a split and a day.
    await tester.tap(find.text('No split'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push / Pull / Legs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push').last);
    await tester.pumpAndSettle();
    expect(find.text('Push / Pull / Legs · Push'), findsOneWidget);

    // Add an exercise from the library.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('1 added'), findsOneWidget);

    // Reps counter changes the planned reps.
    await tester.tap(find.byTooltip('Increase reps'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    // Back on Arena with the saved routine.
    expect(find.text('ARENA'), findsOneWidget);
    expect(find.text('Push day'), findsOneWidget);
    expect(find.text('Push / Pull / Legs · Push'), findsOneWidget);
    expect(find.text('1 exercise · 3 sets'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    final routines = jsonDecode(
      prefs.getString(WorkoutRepository.routinesKey)!,
    ) as List<dynamic>;
    expect(routines, hasLength(1));
    final saved = routines.first as Map<String, dynamic>;
    expect(saved['name'], 'Push day');
    expect(saved['splitId'], 'split-push-pull-legs');
    expect(saved['dayName'], 'Push');
    final exercises = saved['exercises'] as List<dynamic>;
    expect(exercises, hasLength(1));
    expect(
      (exercises.first as Map<String, dynamic>)['exerciseId'],
      'ex-bench-press',
    );
    expect((exercises.first as Map<String, dynamic>)['reps'], 9);
  });

  testWidgets('shows a resume card for an active workout after restart', (
    tester,
  ) async {
    final active = {
      'id': 'session-recover',
      'name': 'Quick workout',
      'startedAt': DateTime.utc(2026, 1, 5, 18).toIso8601String(),
      'exercises': [
        {
          'exerciseId': 'ex-plank',
          'sets': [
            {
              'id': 'set-1',
              'weight': 0,
              'reps': 30,
              'rpe': null,
              'isWarmUp': false,
              'isDone': true,
            },
          ],
          'supersetGroup': null,
        },
      ],
    };
    await pumpArete(
      tester,
      size: const Size(800, 1400),
      prefsValues: {
        ...profilePrefs(),
        WorkoutRepository.activeWorkoutKey: jsonEncode(active),
      },
    );

    await tester.tap(find.text('Arena'));
    await tester.pumpAndSettle();
    expect(find.text('SESSION IN PROGRESS'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Plank'), findsOneWidget);

    // Discard the session from the workout menu.
    await tester.tap(find.byTooltip('Workout options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();

    expect(find.text('ARENA'), findsOneWidget);
    expect(find.text('SESSION IN PROGRESS'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(WorkoutRepository.activeWorkoutKey), isNull);
  });
}
