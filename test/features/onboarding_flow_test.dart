import 'dart:convert';

import 'package:arete/features/ascension/data/strength_repository.dart';
import 'package:arete/features/onboarding/application/profile_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/arete_test_app.dart';

void main() {
  testWidgets('validates the first onboarding step', (tester) async {
    await pumpArete(tester, prefsValues: {});

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsOneWidget);
  });

  testWidgets('completes onboarding and saves profile and strength assessment', (
    tester,
  ) async {
    await pumpArete(tester, prefsValues: {});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Leonidas');
    await tester.enterText(fields.at(1), '32');
    await tester.enterText(fields.at(2), '178');
    await tester.enterText(fields.at(3), '84.5');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('STEP 2 OF 4'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Build muscle'));
    await tester.tap(find.widgetWithText(ChoiceChip, '5'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Home gym'));
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('STEP 3 OF 4'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Push / Pull / Legs'));
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    // Step 4: optional strength assessment. Enter one lift only.
    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    expect(find.text('THE PROVING'), findsOneWidget);
    final liftFields = find.byType(TextFormField);
    await tester.enterText(liftFields.at(0), '100');
    await tester.enterText(liftFields.at(1), '5');
    await tester.tap(find.widgetWithText(FilledButton, 'Enter the arena'));
    await tester.pumpAndSettle();

    expect(find.text('PANTHEON'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ProfileController.key);
    expect(raw, isNotNull);
    final saved = jsonDecode(raw!) as Map<String, dynamic>;
    expect(saved['name'], 'Leonidas');
    expect(saved['age'], 32);
    expect(saved['heightCm'], 178);
    expect(saved['weightKg'], 84.5);
    expect(saved['goal'], 'Build muscle');
    expect(saved['daysPerWeek'], 5);
    expect(saved['equipmentAccess'], 'Home gym');
    expect(saved['splitId'], 'split-push-pull-legs');

    final assessmentRaw = prefs.getString(StrengthRepository.assessmentKey);
    expect(assessmentRaw, isNotNull);
    final assessment = jsonDecode(assessmentRaw!) as Map<String, dynamic>;
    expect(assessment['bodyWeightKg'], 84.5);
    final lifts = assessment['lifts'] as List<dynamic>;
    expect(lifts, hasLength(1));
    expect((lifts.single as Map<String, dynamic>)['exerciseId'], 'ex-bench-press');

    final historyRaw = prefs.getString(StrengthRepository.historyKey);
    expect(historyRaw, isNotNull);
    final history = jsonDecode(historyRaw!) as List<dynamic>;
    expect(history, hasLength(1));
    final event = history.single as Map<String, dynamic>;
    expect(event['reason'], 'initial_assessment');
    // 100 kg x 5 -> e1RM 116.7 kg at 84.5 kg body weight scores about 20.3
    // overall, which is inside the Acolyte band.
    expect(event['rank'], 'acolyte');
  });

  testWidgets('allows a new user to skip every lift and start as Mortal', (
    tester,
  ) async {
    await pumpArete(tester, prefsValues: {});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Nova');
    await tester.enterText(fields.at(1), '22');
    await tester.enterText(fields.at(2), '170');
    await tester.enterText(fields.at(3), '65');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 4 OF 4'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Enter the arena'));
    await tester.pumpAndSettle();

    expect(find.text('PANTHEON'), findsOneWidget);
    expect(find.text('MORTAL'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    final history = jsonDecode(
      prefs.getString(StrengthRepository.historyKey)!,
    ) as List<dynamic>;
    expect((history.single as Map<String, dynamic>)['rank'], 'mortal');
    final records = prefs.getString(StrengthRepository.recordsKey);
    expect(records == null || records == '[]', isTrue);
  });
}
