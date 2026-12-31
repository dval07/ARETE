import 'package:arete/app/app.dart';
import 'package:arete/app/navigation/arete_bottom_bar.dart';
import 'package:arete/app/router.dart';
import 'package:arete/app/theme/arete_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpArete(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: AreteApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on Pantheon with five primary tabs', (tester) async {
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

    const sections = [
      (label: 'Arena', eyebrow: 'ARENA', title: 'Forge your session'),
      (label: 'Armory', eyebrow: 'ARMORY', title: 'The exercise library'),
      (label: 'Chronicles', eyebrow: 'CHRONICLES', title: 'Proof of progress'),
      (label: 'Legacy', eyebrow: 'LEGACY', title: 'The name you build'),
      (label: 'Pantheon', eyebrow: 'PANTHEON', title: 'Command centre'),
    ];

    for (final section in sections) {
      await tester.tap(find.text(section.label));
      await tester.pumpAndSettle();

      expect(find.text(section.eyebrow), findsOneWidget);
      expect(find.text(section.title), findsOneWidget);
    }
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

    await tester.pumpWidget(
      MaterialApp.router(theme: AreteTheme.dark(), routerConfig: router),
    );
    await tester.pumpAndSettle();

    router.go('/');
    await tester.pumpAndSettle();

    expect(find.text('PANTHEON'), findsOneWidget);
    expect(find.text('Command centre'), findsOneWidget);
  });
}
