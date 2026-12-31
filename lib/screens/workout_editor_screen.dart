import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../state/planner_store.dart';
import '../widgets/exercise_picker.dart';
import '../widgets/split_picker.dart';

class WorkoutEditorScreen extends StatefulWidget {
  final PlannerStore store;
  final Workout? workout;

  const WorkoutEditorScreen({super.key, required this.store, this.workout});

  @override
  State<WorkoutEditorScreen> createState() => _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends State<WorkoutEditorScreen> {
  late final TextEditingController _nameController;
  late final Workout _workout;
  late final bool _isNew;

  @override
  void initState() {
    super.initState();
    _isNew = widget.workout == null;
    _workout = widget.workout?.copy() ??
        Workout(id: widget.store.newId('workout'), name: '');
    _nameController = TextEditingController(text: _workout.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickSplit() async {
    final selection = await showModalBottomSheet<SplitSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SplitPicker(),
    );
    if (selection == null) return;
    setState(() {
      _workout.splitId = selection.split?.id;
      _workout.dayName = selection.day?.name;
    });
  }

  Future<void> _addExercise() async {
    final exercise = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ExercisePicker(store: widget.store),
    );
    if (exercise == null) return;
    setState(() {
      _workout.exercises.add(
        WorkoutExercise(exerciseId: exercise.id, sets: 3, reps: 8),
      );
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a name for this workout.')),
      );
      return;
    }
    _workout.name = name;
    await widget.store.saveWorkout(_workout);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final split = splitById(_workout.splitId);
    final day = splitDayByName(split, _workout.dayName);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New workout' : 'Edit workout'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Workout name',
              hintText: 'e.g. Push day',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 24),
          Text('Training split', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.calendar_view_week),
              title: Text(splitLabel(_workout.splitId, _workout.dayName)),
              subtitle: Text(
                day != null
                    ? 'Focus: ${day.muscleGroups.join(', ')}'
                    : (split != null
                        ? split.description
                        : 'Tap to pick a split and day'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickSplit,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Exercises', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                '${_workout.exercises.length} added',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_workout.exercises.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Text(
                'No exercises yet. Tap "Add exercise" to build this workout.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < _workout.exercises.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ExerciseCard(
                  key: ValueKey(
                    '${_workout.exercises[i].exerciseId}-$i',
                  ),
                  entry: _workout.exercises[i],
                  exercise: widget.store.exerciseById(
                    _workout.exercises[i].exerciseId,
                  ),
                  onRemove: () {
                    setState(() => _workout.exercises.removeAt(i));
                  },
                ),
              ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(_isNew ? 'Save workout' : 'Save changes'),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final WorkoutExercise entry;
  final Exercise? exercise;
  final VoidCallback onRemove;

  const _ExerciseCard({
    super.key,
    required this.entry,
    required this.exercise,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = exercise?.name ?? 'Unknown exercise';
    final group = exercise?.muscleGroup ?? 'Unknown';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        group,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _Counter(
                      label: 'Sets',
                      value: entry.sets,
                      min: 1,
                      max: 20,
                      onChanged: (value) => entry.sets = value,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Counter(
                      label: 'Reps',
                      value: entry.reps,
                      min: 1,
                      max: 100,
                      onChanged: (value) => entry.reps = value,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small stepper for sets and reps. Rebuilds itself when the value changes.
class _Counter extends StatefulWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _Counter({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  void _change(int next) {
    final clamped = next.clamp(widget.min, widget.max);
    if (clamped == widget.value) return;
    setState(() => widget.onChanged(clamped));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(widget.label, style: theme.textTheme.labelLarge),
          const Spacer(),
          IconButton(
            tooltip: 'Decrease ${widget.label.toLowerCase()}',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
            onPressed: widget.value > widget.min
                ? () => _change(widget.value - 1)
                : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '${widget.value}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          ),
          IconButton(
            tooltip: 'Increase ${widget.label.toLowerCase()}',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
            onPressed: widget.value < widget.max
                ? () => _change(widget.value + 1)
                : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
