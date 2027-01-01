import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/workout_repository.dart';
import '../domain/last_performance.dart';

final lastPerformanceProvider =
    AsyncNotifierProvider<
      LastPerformanceController,
      Map<String, LastPerformance>
    >(LastPerformanceController.new);

class LastPerformanceController
    extends AsyncNotifier<Map<String, LastPerformance>> {
  WorkoutRepository get _repository =>
      WorkoutRepository(ref.read(sharedPreferencesProvider));

  @override
  Future<Map<String, LastPerformance>> build() async {
    return WorkoutRepository(ref.watch(sharedPreferencesProvider))
        .loadLastPerformance();
  }

  LastPerformance? forExercise(String exerciseId) => state.value?[exerciseId];

  Future<void> recordSession(Map<String, LastPerformance> updates) async {
    if (updates.isEmpty) return;
    final merged = {...?state.value, ...updates};
    state = AsyncData(merged);
    await _repository.saveLastPerformance(merged);
  }
}
