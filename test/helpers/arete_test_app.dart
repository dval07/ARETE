import 'dart:convert';

import 'package:arete/app/app.dart';
import 'package:arete/core/providers.dart';
import 'package:arete/features/onboarding/application/profile_controller.dart';
import 'package:arete/features/onboarding/domain/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final UserProfile testProfile = UserProfile(
  name: 'Test Athlete',
  age: 28,
  heightCm: 180,
  weightKg: 80,
  experience: 'Intermediate',
  goal: 'Build strength',
  daysPerWeek: 4,
  equipmentAccess: 'Full gym',
  splitId: 'split-upper-lower',
  createdAt: DateTime.utc(2026, 1, 1),
);

Map<String, Object> profilePrefs() {
  return {ProfileController.key: jsonEncode(testProfile.toJson())};
}

Future<SharedPreferences> mockPrefs([Map<String, Object>? values]) async {
  SharedPreferences.setMockInitialValues(values ?? profilePrefs());
  return SharedPreferences.getInstance();
}

Future<void> pumpArete(
  WidgetTester tester, {
  Map<String, Object>? prefsValues,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final prefs = await mockPrefs(prefsValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const AreteApp(),
    ),
  );
  await tester.pumpAndSettle();
}
