import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../models/exercise.dart';
import '../state/planner_store.dart';

/// Bottom sheet that lets the user search, filter and pick an exercise.
/// The user can also create a custom exercise here.
class ExercisePicker extends StatefulWidget {
  final PlannerStore store;

  const ExercisePicker({super.key, required this.store});

  @override
  State<ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<ExercisePicker> {
  String _query = '';
  String _group = 'All';

  List<Exercise> get _filtered {
    final query = _query.trim().toLowerCase();
    return widget.store.allExercises.where((exercise) {
      final matchesGroup = _group == 'All' || exercise.muscleGroup == _group;
      final matchesQuery =
          query.isEmpty || exercise.name.toLowerCase().contains(query);
      return matchesGroup && matchesQuery;
    }).toList();
  }

  Future<void> _createCustom() async {
    final created = await showDialog<Exercise>(
      context: context,
      builder: (_) => _CustomExerciseDialog(store: widget.store),
    );
    if (created != null && mounted) {
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercises = _filtered;
    final groups = ['All', ...muscleGroups];

    return SafeArea(
      child: Padding(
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
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Choose an exercise',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _createCustom,
                      icon: const Icon(Icons.add),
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
                            style: theme.textTheme.bodyMedium,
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
                              child: Text(
                                exercise.name.isEmpty
                                    ? '?'
                                    : exercise.name[0].toUpperCase(),
                              ),
                            ),
                            title: Text(exercise.name),
                            subtitle: Text(
                              exercise.isCustom
                                  ? '${exercise.muscleGroup} · Custom'
                                  : exercise.muscleGroup,
                            ),
                            onTap: () => Navigator.of(context).pop(exercise),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomExerciseDialog extends StatefulWidget {
  final PlannerStore store;

  const _CustomExerciseDialog({required this.store});

  @override
  State<_CustomExerciseDialog> createState() => _CustomExerciseDialogState();
}

class _CustomExerciseDialogState extends State<_CustomExerciseDialog> {
  final TextEditingController _nameController = TextEditingController();
  String _group = muscleGroups.first;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name for the exercise.');
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final exercise = await widget.store.addCustomExercise(
      name: name,
      muscleGroup: _group,
    );
    if (!mounted) return;
    Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New exercise'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Exercise name',
              hintText: 'e.g. Cable pull-through',
              errorText: _error,
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Muscle group',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _group,
                isExpanded: true,
                items: [
                  for (final group in muscleGroups)
                    DropdownMenuItem(value: group, child: Text(group)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _group = value);
                },
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
