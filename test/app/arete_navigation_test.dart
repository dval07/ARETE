import 'package:arete/app/navigation/arete_bottom_bar.dart';
import 'package:arete/app/router.dart';
import 'package:arete/app/theme/arete_theme.dart';
import 'package:arete/core/providers.dart';
import 'package:arete/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/arete_test_app.dart';

void main() {
  testWidgets('shows onboarding first when no profile exists', (tester) async {
    await pumpArete(tester, prefsValues: {});

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('INITIATION'), findsOneWidget);
    expect(find.text('Become more than you were.'), findsOneWidget);
  });

  testWidgets('starts on Pantheon with five primary tabs after onboarding', (
    tester,
  ) async {
    await pumpArete(tester);

    expect(find.text('PANTHEON'), findsOneWidget);
    expect(find.text('Command centre'), findsOneWidget);
    expect(areteDestinations, hasLength(5));

    for (final destination in areteDestinations) {
      expect(find.text(destination.label), findsOneWidget);
    }
  });

  testWidgets('opens every primary section from the bottom bar', (
    tester,
  ) async {
    await pumpArete(tester);

    await tester.tap(find.text('Arena'));
    await tester.pumpAndSettle();
    expect(find.text('ARENA'), findsOneWidget);
    expect(find.text('Forge your session'), findsOneWidget);

    await tester.tap(find.text('Armory'));
    await tester.pumpAndSettle();
    expect(find.text('ARMORY'), findsOneWidget);
    expect(find.text('The exercise library'), findsOneWidget);

    await tester.tap(find.text('Chronicles'));
    await tester.pumpAndSettle();
    expect(find.text('CHRONICLES'), findsOneWidget);
    expect(find.text('Proof of progress'), findsOneWidget);

    await tester.tap(find.text('Legacy'));
    await tester.pumpAndSettle();
    expect(find.text('LEGACY'), findsOneWidget);
    expect(find.text('The name you build'), findsOneWidget);

    await tester.tap(find.text('Pantheon'));
    await tester.pumpAndSettle();
    expect(find.text('PANTHEON'), findsOneWidget);
    expect(find.text('Command centre'), findsOneWidget);
  });

  testWidgets('keeps the layout usable on a small phone', (tester) async {
    await pumpArete(tester, size: const Size(320, 568));

    for (final destination in areteDestinations) {
      await tester.tap(find.text(destination.label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('redirects the root path to Pantheon', (tester) async {
    final router = createAreteRouter();
    addTearDown(router.dispose);

    final prefs = await mockPrefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(
          theme: AreteTheme.dark(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/');
    await tester.pumpAndSettle();

    expect(find.text('PANTHEON'), findsOneWidget);
    expect(find.text('Command centre'), findsOneWidget);
  });
}
