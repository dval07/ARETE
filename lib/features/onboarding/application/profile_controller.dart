import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/user_profile.dart';

final profileProvider = AsyncNotifierProvider<ProfileController, UserProfile?>(
  ProfileController.new,
);

class ProfileController extends AsyncNotifier<UserProfile?> {
  static const String key = 'arete.profile.v1';

  @override
  Future<UserProfile?> build() async {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(UserProfile profile) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(key, jsonEncode(profile.toJson()));
    state = AsyncData(profile);
  }
}
