import 'dart:convert';

import 'package:arete/features/ascension/data/strength_repository.dart';
import 'package:arete/features/ascension/domain/strength_assessment.dart';
import 'package:arete/features/ascension/domain/strength_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/arete_test_app.dart';

void main() {
  testWidgets('shows the current rank on Pantheon and opens Ascension', (
    tester,
  ) async {
    final assessment = StrengthAssessment(
      bodyWeightKg: 80,
      experience: 'Intermediate',
      lifts: const [
        AssessmentLift(exerciseId: 'ex-bench-press', weightKg: 80, reps: 1),
        AssessmentLift(exerciseId: 'ex-back-squat', weightKg: 112, reps: 1),
        AssessmentLift(exerciseId: 'ex-deadlift', weightKg: 140, reps: 1),
        AssessmentLift(exerciseId: 'ex-overhead-press', weightKg: 56, reps: 1),
        AssessmentLift(exerciseId: 'ex-barbell-row', weightKg: 68, reps: 1),
      ],
      completedAt: DateTime.utc(2026, 1, 1),
    );
    final records = [
      for (final lift in assessment.lifts)
        StrengthRecord(
          id: 'rec-${lift.exerciseId}',
          exerciseId: lift.exerciseId,
          weightKg: lift.weightKg,
          reps: lift.reps,
          source: StrengthRecordSource.assessment,
          achievedAt: DateTime.utc(2026, 1, 1),
        ),
    ];

    await pumpArete(
      tester,
      size: const Size(800, 1600),
      prefsValues: {
        ...profilePrefs(),
        StrengthRepository.assessmentKey: jsonEncode(assessment.toJson()),
        StrengthRepository.recordsKey: jsonEncode(
          records.map((record) => record.toJson()).toList(),
        ),
        StrengthRepository.historyKey: jsonEncode([
          RankEvent(
            rank: 'centurion',
            score: 60,
            achievedAt: DateTime.utc(2026, 1, 1),
            reason: 'initial_assessment',
          ).toJson(),
        ]),
      },
    );

    expect(find.text('CENTURION'), findsOneWidget);
    expect(find.textContaining('Strength score 60.0'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Open Ascension'));
    await tester.pumpAndSettle();

    expect(find.text('The climb'), findsOneWidget);
    expect(find.text('CURRENT RANK'), findsOneWidget);
    expect(find.text('CENTURION'), findsOneWidget);
    final list = find.byType(ListView);
    for (final label in [
      'STRONGEST LIFTS',
      'NEEDS IMPROVEMENT',
      'RANK PATH',
      'RANK HISTORY',
      'Initial assessment · 1 Jan 2026 · score 60.0',
    ]) {
      await tester.dragUntilVisible(
        find.text(label),
        list,
        const Offset(0, -250),
      );
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('adds a lift record and shows the rank-up celebration', (
    tester,
  ) async {
    final assessment = StrengthAssessment(
      bodyWeightKg: 80,
      experience: 'Beginner',
      lifts: const [],
      completedAt: DateTime.utc(2026, 1, 1),
    );
    await pumpArete(
      tester,
      size: const Size(800, 1600),
      prefsValues: {
        ...profilePrefs(),
        StrengthRepository.assessmentKey: jsonEncode(assessment.toJson()),
        StrengthRepository.historyKey: jsonEncode([
          RankEvent(
            rank: 'mortal',
            score: 0,
            achievedAt: DateTime.utc(2026, 1, 1),
            reason: 'initial_assessment',
          ).toJson(),
        ]),
      },
    );

    expect(find.text('MORTAL'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Open Ascension'));
    await tester.pumpAndSettle();
    expect(find.text('No strength records yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Add lift record'));
    await tester.pumpAndSettle();
    expect(find.text('Add lift record'), findsWidgets);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '100');
    await tester.enterText(fields.at(1), '5');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    // 100 kg x 5 at 80 kg scores about 21 overall -> Acolyte.
    expect(find.text('RANK UP'), findsOneWidget);
    expect(find.text('Mortal → Acolyte'), findsOneWidget);
    expect(find.text('ACOLYTE'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('RANK UP'), findsNothing);
    expect(find.text('Lift record saved.'), findsOneWidget);
    expect(find.text('No strength records yet'), findsNothing);
  });
}
