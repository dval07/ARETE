import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/arete_colors.dart';
import '../../../core/widgets/arete_brand_header.dart';
import '../../../core/widgets/ornamental_divider.dart';
import '../../../core/widgets/pixel_art.dart';
import '../application/active_workout_controller.dart';
import '../application/routines_controller.dart';
import '../domain/routine.dart';
import '../domain/training_split.dart';

class ArenaScreen extends ConsumerWidget {
  const ArenaScreen({super.key});

  Future<void> _startRoutine(
    BuildContext context,
    WidgetRef ref,
    Routine routine,
  ) async {
    if (ref.read(activeWorkoutProvider).value != null) {
      _showActiveWorkoutNotice(context);
      return;
    }
    await ref.read(activeWorkoutProvider.notifier).startFromRoutine(routine);
    if (!context.mounted) return;
    context.push(AreteRoutes.activeWorkout);
  }

  Future<void> _startEmpty(BuildContext context, WidgetRef ref) async {
    if (ref.read(activeWorkoutProvider).value != null) {
      _showActiveWorkoutNotice(context);
      return;
    }
    await ref.read(activeWorkoutProvider.notifier).startEmpty();
    if (!context.mounted) return;
    context.push(AreteRoutes.activeWorkout);
  }

  void _showActiveWorkoutNotice(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Finish or discard your active workout first.'),
      ),
    );
  }

  Future<void> _discardActive(BuildContext context, WidgetRef ref) async {
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard workout?'),
        content: const Text(
          'Logged sets from this session will be lost. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (shouldDiscard == true) {
      await ref.read(activeWorkoutProvider.notifier).discard();
    }
  }

  Future<void> _deleteRoutine(
    BuildContext context,
    WidgetRef ref,
    Routine routine,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete routine?'),
        content: Text('"${routine.name}" will be removed from this device.'),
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
      await ref.read(routinesProvider.notifier).deleteRoutine(routine.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final routinesAsync = ref.watch(routinesProvider);
    final active = ref.watch(activeWorkoutProvider).value;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: routinesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Text('Could not load your routines.', style: text.bodyLarge),
          ),
          data: (routines) => ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
            children: [
              const AreteBrandHeader(),
              const SizedBox(height: 32),
              Text(
                'ARENA',
                style: text.labelMedium?.copyWith(
                  color: AreteColors.imperialGold,
                  letterSpacing: 2.4,
                ),
              ),
              const SizedBox(height: 8),
              Text('Forge your session', style: text.headlineLarge),
              const SizedBox(height: 16),
              const OrnamentalDivider(),
              const SizedBox(height: 16),
              Text(
                'Build routines, then log each set, rep, weight, and RPE.',
                style: text.bodyMedium?.copyWith(
                  color: AreteColors.mutedMarble,
                ),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: const PixelArt(
                  asset: 'assets/images/pixel_art/arena_environment.png',
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  semanticLabel: 'Stone arena lit by torches',
                ),
              ),
              const SizedBox(height: 24),
              if (active != null) ...[
                _ActiveWorkoutCard(
                  name: active.name,
                  detail:
                      '${splitLabel(active.splitId, active.dayName)} · '
                      '${active.doneSetCount} '
                      '${active.doneSetCount == 1 ? 'set' : 'sets'} done',
                  onResume: () => context.push(AreteRoutes.activeWorkout),
                  onDiscard: () => _discardActive(context, ref),
                ),
                const SizedBox(height: 24),
              ],
              FilledButton.icon(
                onPressed: () => _startEmpty(context, ref),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start empty workout'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'ROUTINES',
                      style: text.labelSmall?.copyWith(
                        color: AreteColors.imperialGold,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push(AreteRoutes.routineEditor),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New routine'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (routines.isEmpty)
                _EmptyRoutines(
                  onCreate: () => context.push(AreteRoutes.routineEditor),
                )
              else
                for (final routine in routines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RoutineCard(
                      routine: routine,
                      onStart: () => _startRoutine(context, ref, routine),
                      onEdit: () => context.push(
                        AreteRoutes.routineEditor,
                        extra: routine,
                      ),
                      onDelete: () => _deleteRoutine(context, ref, routine),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveWorkoutCard extends StatelessWidget {
  const _ActiveWorkoutCard({
    required this.name,
    required this.detail,
    required this.onResume,
    required this.onDiscard,
  });

  final String name;
  final String detail;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AreteColors.raisedSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AreteColors.imperialGold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SESSION IN PROGRESS',
            style: text.labelSmall?.copyWith(
              color: AreteColors.imperialGold,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(name, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            detail,
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton.icon(
                onPressed: onResume,
                icon: const Icon(Icons.play_arrow, size: 18),
                label: const Text('Resume'),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: onDiscard, child: const Text('Discard')),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyRoutines extends StatelessWidget {
  const _EmptyRoutines({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center,
            size: 40,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text('No routines yet', style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Save a routine once, then start it with one tap. Or start an '
            'empty workout and add exercises as you go.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Create a routine'),
          ),
        ],
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  final Routine routine;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final exerciseCount = routine.exercises.length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AreteColors.highSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.fitness_center,
                color: AreteColors.imperialGold,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(routine.name, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    splitLabel(routine.splitId, routine.dayName),
                    style: text.bodySmall?.copyWith(
                      color: AreteColors.imperialGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$exerciseCount '
                    '${exerciseCount == 1 ? 'exercise' : 'exercises'} · '
                    '${routine.totalSets} sets',
                    style: text.bodySmall?.copyWith(
                      color: AreteColors.mutedMarble,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Start routine',
              onPressed: onStart,
              icon: const Icon(
                Icons.play_circle_outline,
                color: AreteColors.imperialGold,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Routine options',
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
    );
  }
}
