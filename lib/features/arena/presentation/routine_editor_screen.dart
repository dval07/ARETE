import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/arete_colors.dart';
import '../../../core/utils/ids.dart';
import '../../armory/application/exercise_library_controller.dart';
import '../../armory/domain/exercise.dart';
import '../../armory/presentation/widgets/exercise_picker_sheet.dart';
import '../application/routines_controller.dart';
import '../domain/routine.dart';
import '../domain/training_split.dart';
import 'widgets/split_picker_sheet.dart';

/// Creates or edits a routine. Pass [routine] to edit an existing one.
class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({super.key, this.routine});

  final Routine? routine;

  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  late final TextEditingController _nameController;
  late String? _splitId;
  late String? _dayName;
  late List<RoutineExercise> _exercises;
  late final bool _isNew;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final routine = widget.routine;
    _isNew = routine == null;
    _nameController = TextEditingController(text: routine?.name ?? '');
    _splitId = routine?.splitId;
    _dayName = routine?.dayName;
    _exercises = [...?routine?.exercises];
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickSplit() async {
    final selection = await showSplitPicker(context);
    if (selection == null || !mounted) return;
    setState(() {
      _splitId = selection.split?.id;
      _dayName = selection.day?.name;
    });
  }

  Future<void> _addExercise() async {
    final exercise = await showExercisePicker(context);
    if (exercise == null || !mounted) return;
    if (_exercises.any((item) => item.exerciseId == exercise.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${exercise.name} is already in this routine.')),
      );
      return;
    }
    setState(() {
      _exercises.add(RoutineExercise(exerciseId: exercise.id));
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a name for this routine.')),
      );
      return;
    }
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one exercise.')),
      );
      return;
    }
    setState(() => _saving = true);
    final routine = Routine(
      id: widget.routine?.id ?? newId('routine'),
      name: name,
      splitId: _splitId,
      dayName: _dayName,
      exercises: List.unmodifiable(_exercises),
    );
    await ref.read(routinesProvider.notifier).saveRoutine(routine);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final library = ref.watch(exerciseLibraryProvider).value;
    final split = splitById(_splitId);
    final day = splitDayByName(split, _dayName);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New routine' : 'Edit routine'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Routine name',
                  hintText: 'e.g. Push day',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 24),
              _SectionLabel('TRAINING SPLIT'),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.calendar_view_week),
                  title: Text(splitLabel(_splitId, _dayName)),
                  subtitle: Text(
                    day != null
                        ? 'Focus: ${day.muscleGroups.join(', ')}'
                        : (split != null
                              ? split.description
                              : 'Tap to pick a split and day'),
                    style: text.bodySmall?.copyWith(
                      color: AreteColors.mutedMarble,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickSplit,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _SectionLabel('EXERCISES')),
                  Text(
                    '${_exercises.length} added',
                    style: text.bodySmall?.copyWith(
                      color: AreteColors.mutedMarble,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_exercises.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Text(
                    'No exercises yet. Tap "Add exercise" to build this '
                    'routine.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: AreteColors.mutedMarble,
                    ),
                  ),
                )
              else
                for (var i = 0; i < _exercises.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RoutineExerciseCard(
                      key: ValueKey('${_exercises[i].exerciseId}-$i'),
                      entry: _exercises[i],
                      exercise: library?.byId(_exercises[i].exerciseId),
                      onChangedSets: (value) => setState(() {
                        _exercises[i] = _exercises[i].copyWith(sets: value);
                      }),
                      onChangedReps: (value) => setState(() {
                        _exercises[i] = _exercises[i].copyWith(reps: value);
                      }),
                      onRemove: () => setState(() => _exercises.removeAt(i)),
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
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(_isNew ? 'Save routine' : 'Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: AreteColors.imperialGold, letterSpacing: 1.8),
    );
  }
}

class _RoutineExerciseCard extends StatelessWidget {
  const _RoutineExerciseCard({
    super.key,
    required this.entry,
    required this.exercise,
    required this.onChangedSets,
    required this.onChangedReps,
    required this.onRemove,
  });

  final RoutineExercise entry;
  final Exercise? exercise;
  final ValueChanged<int> onChangedSets;
  final ValueChanged<int> onChangedReps;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = exercise?.name ?? 'Unknown exercise';
    final meta = exercise == null
        ? 'Unknown'
        : '${exercise!.muscleGroup} · ${exercise!.equipment}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 10),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        style: text.bodySmall?.copyWith(
                          color: AreteColors.mutedMarble,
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
                      onChanged: onChangedSets,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Counter(
                      label: 'Reps',
                      value: entry.reps,
                      min: 1,
                      max: 100,
                      onChanged: onChangedReps,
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

/// Small stepper for sets and reps.
class _Counter extends StatelessWidget {
  const _Counter({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: AreteColors.highSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(label, style: text.labelLarge),
          const Spacer(),
          IconButton(
            tooltip: 'Decrease ${label.toLowerCase()}',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: text.titleSmall,
            ),
          ),
          IconButton(
            tooltip: 'Increase ${label.toLowerCase()}',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
