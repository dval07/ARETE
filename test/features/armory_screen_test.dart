import 'dart:convert';

import 'package:arete/features/armory/data/exercise_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/arete_test_app.dart';

void main() {
  testWidgets('searches, filters, favourites, and adds a custom exercise', (
    tester,
  ) async {
    await pumpArete(tester, size: const Size(800, 1400));

    await tester.tap(find.text('Armory'));
    await tester.pumpAndSettle();
    expect(find.text('The exercise library'), findsOneWidget);

    // Search narrows the list.
    await tester.enterText(find.byType(TextField).first, 'bench');
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Push-Up'), findsNothing);
    expect(find.text('1 RESULT'), findsOneWidget);

    // Open details and read the instructions.
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('HOW TO'), findsOneWidget);
    expect(find.textContaining('Lower the bar to mid-chest'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Close'));
    await tester.pumpAndSettle();

    // Favourite the exercise.
    await tester.tap(find.byTooltip('Add to favourites').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);

    // Favourites only shows the starred exercise.
    await tester.tap(find.widgetWithText(FilterChip, 'Favourites only'));
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);

    // Clear search and filters, then filter by equipment.
    await tester.tap(find.widgetWithText(FilterChip, 'Favourites only'));
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dumbbell'));
    await tester.pumpAndSettle();
    expect(find.text('Incline Dumbbell Press'), findsOneWidget);
    expect(find.text('Bench Press'), findsNothing);

    // Add a custom exercise.
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Custom'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Exercise name'),
      'Cable pull-through',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(
      find.text('Added "Cable pull-through" to your library.'),
      findsOneWidget,
    );

    final prefs = await SharedPreferences.getInstance();
    final custom = jsonDecode(
      prefs.getString(ExerciseRepository.customKey)!,
    ) as List<dynamic>;
    expect(custom, hasLength(1));
    expect(
      (custom.first as Map<String, dynamic>)['name'],
      'Cable pull-through',
    );
    expect(
      prefs.getStringList(ExerciseRepository.favouritesKey),
      contains('ex-bench-press'),
    );
  });
}
