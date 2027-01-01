import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/arete_colors.dart';
import '../../domain/training_split.dart';

class SplitSelection {
  const SplitSelection({this.split, this.day});

  final TrainingSplit? split;
  final SplitDay? day;
}

/// Bottom sheet to pick a training split and one of its days.
Future<SplitSelection?> showSplitPicker(BuildContext context) {
  return showModalBottomSheet<SplitSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const SplitPickerSheet(),
  );
}

class SplitPickerSheet extends StatelessWidget {
  const SplitPickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return SizedBox(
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
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Choose a training split',
                    style: text.titleLarge,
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
                    subtitle: const Text('Build the routine by hand'),
                    onTap: () {
                      Navigator.of(context).pop(const SplitSelection());
                    },
                  ),
                ),
                for (final split in workoutSplits)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Card(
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
                              subtitle: Text(
                                day.muscleGroups.join(' · '),
                                style: text.bodySmall?.copyWith(
                                  color: AreteColors.mutedMarble,
                                ),
                              ),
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
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
