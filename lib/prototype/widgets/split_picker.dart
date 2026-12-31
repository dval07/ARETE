import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../models/split.dart';

class SplitSelection {
  final TrainingSplit? split;
  final SplitDay? day;

  const SplitSelection({this.split, this.day});
}

/// Bottom sheet that lets the user pick a training split and one of its days.
class SplitPicker extends StatelessWidget {
  const SplitPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Choose a training split',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.block),
                      title: const Text('No split'),
                      subtitle: const Text('Just build the workout by hand'),
                      onTap: () {
                        Navigator.of(context).pop(const SplitSelection());
                      },
                    ),
                  ),
                  for (final split in workoutSplits)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        leading: const Icon(Icons.calendar_view_week),
                        title: Text(split.name),
                        subtitle: Text(split.description),
                        children: [
                          for (final day in split.days)
                            ListTile(
                              contentPadding: const EdgeInsets.only(
                                left: 24,
                                right: 16,
                              ),
                              title: Text(day.name),
                              subtitle: Text(day.muscleGroups.join(' · ')),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(
                                  context,
                                ).pop(SplitSelection(split: split, day: day));
                              },
                            ),
                        ],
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

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
