import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ids.dart';
import '../data/exercise_repository.dart';
import '../domain/exercise.dart';
import '../domain/exercise_library.dart';

@immutable
class ExerciseLibraryState {
  const ExerciseLibraryState({
    this.customExercises = const [],
    this.favouriteIds = const {},
    this.recentIds = const [],
  });

  final List<Exercise> customExercises;
  final Set<String> favouriteIds;
  final List<String> recentIds;

  List<Exercise> get allExercises => [...presetExercises, ...customExercises];

  Exercise? byId(String id) {
    for (final exercise in allExercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  List<Exercise> get recentExercises {
    final result = <Exercise>[];
    for (final id in recentIds) {
      final exercise = byId(id);
      if (exercise != null) result.add(exercise);
    }
    return result;
  }

  List<Exercise> get favouriteExercises => allExercises
      .where((exercise) => favouriteIds.contains(exercise.id))
      .toList();

  ExerciseLibraryState copyWith({
    List<Exercise>? customExercises,
    Set<String>? favouriteIds,
    List<String>? recentIds,
  }) {
    return ExerciseLibraryState(
      customExercises: customExercises ?? this.customExercises,
      favouriteIds: favouriteIds ?? this.favouriteIds,
      recentIds: recentIds ?? this.recentIds,
    );
  }
}

final exerciseLibraryProvider =
    AsyncNotifierProvider<ExerciseLibraryController, ExerciseLibraryState>(
      ExerciseLibraryController.new,
    );

class ExerciseLibraryController extends AsyncNotifier<ExerciseLibraryState> {
  static const int recentLimit = 8;

  ExerciseRepository get _repository =>
      ExerciseRepository(ref.read(sharedPreferencesProvider));

  @override
  Future<ExerciseLibraryState> build() async {
    final repository = ExerciseRepository(ref.watch(sharedPreferencesProvider));
    return ExerciseLibraryState(
      customExercises: repository.loadCustom(),
      favouriteIds: repository.loadFavourites(),
      recentIds: repository.loadRecent(),
    );
  }

  Future<void> toggleFavourite(String exerciseId) async {
    final current = state.value;
    if (current == null) return;
    final favourites = {...current.favouriteIds};
    if (!favourites.remove(exerciseId)) {
      favourites.add(exerciseId);
    }
    state = AsyncData(current.copyWith(favouriteIds: favourites));
    await _repository.saveFavourites(favourites);
  }

  Future<void> recordRecent(String exerciseId) async {
    final current = state.value;
    if (current == null) return;
    final recent = [
      exerciseId,
      ...current.recentIds.where((id) => id != exerciseId),
    ].take(recentLimit).toList();
    state = AsyncData(current.copyWith(recentIds: recent));
    await _repository.saveRecent(recent);
  }

  Future<Exercise> addCustomExercise({
    required String name,
    required String muscleGroup,
    required String equipment,
  }) async {
    final current = state.value ?? const ExerciseLibraryState();
    final exercise = Exercise(
      id: newId('custom'),
      name: name.trim(),
      muscleGroup: muscleGroup,
      equipment: equipment,
      instructions: 'Custom exercise. Follow your own form cues.',
      isCustom: true,
    );
    final custom = [...current.customExercises, exercise];
    state = AsyncData(current.copyWith(customExercises: custom));
    await _repository.saveCustom(custom);
    return exercise;
  }
}
