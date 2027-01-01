import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/workout_repository.dart';
import '../domain/routine.dart';

final routinesProvider =
    AsyncNotifierProvider<RoutinesController, List<Routine>>(
      RoutinesController.new,
    );

class RoutinesController extends AsyncNotifier<List<Routine>> {
  WorkoutRepository get _repository =>
      WorkoutRepository(ref.read(sharedPreferencesProvider));

  @override
  Future<List<Routine>> build() async {
    return WorkoutRepository(ref.watch(sharedPreferencesProvider))
        .loadRoutines();
  }

  Routine? byId(String id) {
    for (final routine in state.value ?? const <Routine>[]) {
      if (routine.id == id) return routine;
    }
    return null;
  }

  Future<void> saveRoutine(Routine routine) async {
    final current = state.value ?? const <Routine>[];
    final index = current.indexWhere((item) => item.id == routine.id);
    final updated = [...current];
    if (index == -1) {
      updated.add(routine);
    } else {
      updated[index] = routine;
    }
    state = AsyncData(updated);
    await _repository.saveRoutines(updated);
  }

  Future<void> deleteRoutine(String id) async {
    final current = state.value ?? const <Routine>[];
    final updated = current.where((item) => item.id != id).toList();
    state = AsyncData(updated);
    await _repository.saveRoutines(updated);
  }
}
