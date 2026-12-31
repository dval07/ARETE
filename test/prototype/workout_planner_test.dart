import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arete/prototype/services/storage.dart';
import 'package:arete/prototype/state/planner_store.dart';
import 'package:arete/prototype/workout_planner_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<PlannerStore> loadStore() async {
    final store = PlannerStore(Storage());
    await store.load();
    return store;
  }

  testWidgets('shows the empty workout list', (tester) async {
    final store = await loadStore();
    await tester.pumpWidget(WorkoutPlannerApp(store: store));

    expect(find.text('My workouts'), findsOneWidget);
    expect(find.text('No workouts yet'), findsOneWidget);
  });

  testWidgets('creates a workout with a split and an exercise, then saves it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = await loadStore();
    await tester.pumpWidget(WorkoutPlannerApp(store: store));

    await tester.tap(find.text('Create a workout'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Push day');

    // Pick a split and a day.
    await tester.tap(find.text('No split'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push / Pull / Legs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push').last);
    await tester.pumpAndSettle();
    expect(find.text('Push / Pull / Legs · Push'), findsOneWidget);

    // Add an exercise from the library.
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('1 added'), findsOneWidget);

    // Save and check the list.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Push day'), findsOneWidget);
    expect(find.text('Push / Pull / Legs · Push'), findsOneWidget);
    expect(find.text('1 exercise · 3 sets'), findsOneWidget);

    // Check that the workout was written to local storage.
    final reloaded = await loadStore();
    expect(reloaded.workouts, hasLength(1));
    expect(reloaded.workouts.first.name, 'Push day');
    expect(reloaded.workouts.first.splitId, 'split-push-pull-legs');
    expect(reloaded.workouts.first.dayName, 'Push');
    expect(reloaded.workouts.first.exercises, hasLength(1));
    expect(
      reloaded.workouts.first.exercises.first.exerciseId,
      'ex-bench-press',
    );
  });
}
