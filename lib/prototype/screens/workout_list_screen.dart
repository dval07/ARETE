import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../models/workout.dart';
import '../state/planner_store.dart';
import 'workout_editor_screen.dart';

class WorkoutListScreen extends StatelessWidget {
  final PlannerStore store;

  const WorkoutListScreen({super.key, required this.store});

  void _openEditor(BuildContext context, Workout? workout) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutEditorScreen(store: store, workout: workout),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Workout workout) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text('"${workout.name}" will be removed from this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      await store.deleteWorkout(workout.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final workouts = store.workouts;
        return Scaffold(
          appBar: AppBar(title: const Text('My workouts')),
          floatingActionButton: store.isLoaded
              ? FloatingActionButton.extended(
                  onPressed: () => _openEditor(context, null),
                  icon: const Icon(Icons.add),
                  label: const Text('New workout'),
                )
              : null,
          body: !store.isLoaded
              ? const Center(child: CircularProgressIndicator())
              : workouts.isEmpty
              ? _EmptyState(onCreate: () => _openEditor(context, null))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  itemCount: workouts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final workout = workouts[index];
                    return _WorkoutCard(
                      workout: workout,
                      onTap: () => _openEditor(context, workout),
                      onEdit: () => _openEditor(context, workout),
                      onDelete: () => _confirmDelete(context, workout),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final Workout workout;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WorkoutCard({
    required this.workout,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final split = splitById(workout.splitId);
    final day = splitDayByName(split, workout.dayName);
    final splitText = splitLabel(workout.splitId, workout.dayName);
    final dayMuscles = day?.muscleGroups.join(', ');

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(workout.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      splitText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (dayMuscles != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        dayMuscles,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '${workout.exercises.length} '
                      '${workout.exercises.length == 1 ? 'exercise' : 'exercises'}'
                      ' · ${workout.totalSets} sets',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Workout options',
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreate;

  const _EmptyState({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text('No workouts yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Create your first workout, pick a training split and add exercises.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Create a workout'),
            ),
          ],
        ),
      ),
    );
  }
}
