import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/arete_colors.dart';
import '../../application/exercise_library_controller.dart';
import '../../domain/exercise.dart';
import '../../domain/exercise_library.dart';
import 'custom_exercise_dialog.dart';

/// Opens the exercise picker and returns the chosen exercise.
Future<Exercise?> showExercisePicker(BuildContext context) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const ExercisePickerSheet(),
  );
}

/// Bottom sheet to search, filter, pick, or create an exercise.
class ExercisePickerSheet extends ConsumerStatefulWidget {
  const ExercisePickerSheet({super.key});

  @override
  ConsumerState<ExercisePickerSheet> createState() =>
      _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<ExercisePickerSheet> {
  String _query = '';
  String _group = 'All';

  Future<void> _createCustom() async {
    final created = await showDialog<Exercise>(
      context: context,
      builder: (_) => const CustomExerciseDialog(),
    );
    if (created == null || !mounted) return;
    await ref.read(exerciseLibraryProvider.notifier).recordRecent(created.id);
    if (!mounted) return;
    Navigator.of(context).pop(created);
  }

  void _choose(Exercise exercise) {
    ref.read(exerciseLibraryProvider.notifier).recordRecent(exercise.id);
    Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final library = ref.watch(exerciseLibraryProvider).value;
    final exercises = library == null
        ? const <Exercise>[]
        : filterExercises(
            library.allExercises,
            query: _query,
            muscleGroup: _group,
          );
    final groups = ['All', ...muscleGroups];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Choose an exercise', style: text.titleLarge),
                  ),
                  TextButton.icon(
                    onPressed: _createCustom,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Custom'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search exercises',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: groups.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final group = groups[index];
                  return ChoiceChip(
                    label: Text(group),
                    selected: _group == group,
                    onSelected: (_) => setState(() => _group = group),
                  );
                },
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: exercises.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No exercises match your search.\n'
                          'Tap "Custom" to add your own.',
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(
                            color: AreteColors.mutedMarble,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: exercises.length,
                      itemBuilder: (context, index) {
                        final exercise = exercises[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: AreteColors.highSurface,
                            child: Text(
                              exercise.name.isEmpty
                                  ? '?'
                                  : exercise.name[0].toUpperCase(),
                              style: text.titleSmall?.copyWith(
                                color: AreteColors.imperialGold,
                              ),
                            ),
                          ),
                          title: Text(exercise.name),
                          subtitle: Text(
                            '${exercise.muscleGroup} · ${exercise.equipment}'
                            '${exercise.isCustom ? ' · Custom' : ''}',
                          ),
                          onTap: () => _choose(exercise),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
