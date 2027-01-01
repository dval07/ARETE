import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/exercise_library_controller.dart';
import '../../domain/exercise_library.dart';

/// Creates a custom exercise and returns it when the user saves.
class CustomExerciseDialog extends ConsumerStatefulWidget {
  const CustomExerciseDialog({super.key});

  @override
  ConsumerState<CustomExerciseDialog> createState() =>
      _CustomExerciseDialogState();
}

class _CustomExerciseDialogState extends ConsumerState<CustomExerciseDialog> {
  final TextEditingController _nameController = TextEditingController();
  String _group = muscleGroups.first;
  String _equipment = equipmentTypes.first;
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
    final exercise = await ref
        .read(exerciseLibraryProvider.notifier)
        .addCustomExercise(
          name: name,
          muscleGroup: _group,
          equipment: _equipment,
        );
    if (!mounted) return;
    Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New exercise'),
      content: SingleChildScrollView(
        child: Column(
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
            DropdownButtonFormField<String>(
              initialValue: _group,
              decoration: const InputDecoration(labelText: 'Muscle group'),
              items: [
                for (final group in muscleGroups)
                  DropdownMenuItem(value: group, child: Text(group)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _group = value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _equipment,
              decoration: const InputDecoration(labelText: 'Equipment'),
              items: [
                for (final item in equipmentTypes)
                  DropdownMenuItem(value: item, child: Text(item)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _equipment = value);
              },
            ),
          ],
        ),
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
