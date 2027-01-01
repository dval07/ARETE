import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/arete_colors.dart';
import '../../../../core/widgets/ornamental_divider.dart';
import '../../domain/exercise.dart';

/// Shows an exercise with its target muscle, equipment, and form cues.
Future<void> showExerciseDetailsSheet(BuildContext context, Exercise exercise) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final text = theme.textTheme;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              '${exercise.muscleGroup.toUpperCase()} · ${exercise.equipment.toUpperCase()}'
              '${exercise.isCustom ? ' · CUSTOM' : ''}',
              style: text.labelSmall?.copyWith(
                color: AreteColors.imperialGold,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(exercise.name, style: text.headlineSmall),
            const SizedBox(height: 16),
            const OrnamentalDivider(),
            const SizedBox(height: 20),
            Text(
              'HOW TO',
              style: text.labelSmall?.copyWith(
                color: AreteColors.mutedMarble,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              exercise.instructions,
              style: text.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    },
  );
}
