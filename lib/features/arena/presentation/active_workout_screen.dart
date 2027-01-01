import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/arete_colors.dart';
import '../../ascension/application/ascension_controller.dart';
import '../../armory/application/exercise_library_controller.dart';
import '../../armory/presentation/widgets/exercise_details_sheet.dart';
import '../../armory/presentation/widgets/exercise_picker_sheet.dart';
import '../application/active_workout_controller.dart';
import '../application/last_performance_controller.dart';
import '../application/rest_timer_controller.dart';
import '../domain/active_workout.dart';
import '../domain/last_performance.dart';
import '../domain/training_split.dart';

enum _ExerciseMenuAction { addWorkingSet, addWarmUpSet, toggleSuperset, remove }

/// Full-screen workout logger. Lives above the shell and keeps the active
/// workout saved after every change.
class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  late final RestTimerController _restTimer;

  @override
  void initState() {
    super.initState();
    _restTimer = ref.read(restTimerProvider.notifier);
  }

  Future<void> _finish(ActiveWorkout workout) async {
    if (!workout.hasCompletedSet) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete at least one set before you finish.'),
        ),
      );
      return;
    }
    final candidates = await ref
        .read(ascensionProvider.notifier)
        .previewWorkoutRecords(workout);
    if (!mounted) return;
    final text = Theme.of(context).textTheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Finish workout?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${workout.doneSetCount} '
                '${workout.doneSetCount == 1 ? 'set' : 'sets'} done. Your best '
                'working set for each exercise becomes your last performance.',
              ),
              if (candidates.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'NEW STRENGTH RECORDS',
                  style: text.labelSmall?.copyWith(
                    color: AreteColors.imperialGold,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 6),
                for (final candidate in candidates)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${candidate.standard.name}: '
                      '${formatWeight(candidate.weightKg)} kg × '
                      '${candidate.reps} → e1RM '
                      '${candidate.estimatedOneRepMaxKg.toStringAsFixed(1)} kg',
                      style: text.bodySmall,
                    ),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Finish'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _restTimer.stop();
    final result = await ref.read(activeWorkoutProvider.notifier).finish();
    if (!mounted || !result.finished) return;
    if (result.promotion != null) {
      context.pushReplacement(
        AreteRoutes.ascension,
        extra: result.promotion,
      );
    } else {
      _leaveScreen();
    }
  }

  Future<void> _discard() async {
    final confirmed = await showDialog<bool>(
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
    if (confirmed != true || !mounted) return;
    _restTimer.stop();
    await ref.read(activeWorkoutProvider.notifier).discard();
    if (!mounted) return;
    _leaveScreen();
  }

  void _leaveScreen() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AreteRoutes.arena);
    }
  }

  Future<void> _addExercise() async {
    final exercise = await showExercisePicker(context);
    if (exercise == null || !mounted) return;
    await ref.read(activeWorkoutProvider.notifier).addExercise(exercise);
  }

  Future<void> _removeExercise(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove exercise?'),
        content: const Text('Its sets in this workout will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(activeWorkoutProvider.notifier).removeExercise(index);
  }

  void _handleMenu(int index, _ExerciseMenuAction action) {
    final controller = ref.read(activeWorkoutProvider.notifier);
    switch (action) {
      case _ExerciseMenuAction.addWorkingSet:
        controller.addSet(index);
      case _ExerciseMenuAction.addWarmUpSet:
        controller.addSet(index, warmUp: true);
      case _ExerciseMenuAction.toggleSuperset:
        controller.toggleSupersetWithNext(index);
      case _ExerciseMenuAction.remove:
        _removeExercise(index);
    }
  }

  void _toggleSetDone(int exerciseIndex, WorkoutSet set) {
    final next = !set.isDone;
    ref
        .read(activeWorkoutProvider.notifier)
        .updateSet(exerciseIndex, set.id, isDone: next);
    if (next) {
      _restTimer.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final workoutAsync = ref.watch(activeWorkoutProvider);
    final rest = ref.watch(restTimerProvider);
    final library = ref.watch(exerciseLibraryProvider).value;
    final lastPerformance =
        ref.watch(lastPerformanceProvider).value ?? const {};

    return workoutAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            'Could not load the active workout.',
            style: text.bodyLarge,
          ),
        ),
      ),
      data: (workout) {
        if (workout == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Workout')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('No active workout.', style: text.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Start one from the Arena.',
                      style: text.bodyMedium?.copyWith(
                        color: AreteColors.mutedMarble,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _leaveScreen,
                      child: const Text('Back to Arena'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final groupIds = <int>[];
        for (final exercise in workout.exercises) {
          final group = exercise.supersetGroup;
          if (group != null && !groupIds.contains(group)) groupIds.add(group);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(workout.name, overflow: TextOverflow.ellipsis),
            actions: [
              TextButton(
                onPressed: () => _finish(workout),
                child: const Text('Finish'),
              ),
              PopupMenuButton<String>(
                tooltip: 'Workout options',
                onSelected: (value) {
                  if (value == 'discard') _discard();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'discard',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Discard workout'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                '${splitLabel(workout.splitId, workout.dayName)} · '
                '${workout.doneSetCount} '
                '${workout.doneSetCount == 1 ? 'set' : 'sets'} done',
                style: text.labelMedium?.copyWith(
                  color: AreteColors.mutedMarble,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 16),
              if (workout.exercises.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Text(
                    'No exercises yet. Add your first exercise to start '
                    'logging sets.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: AreteColors.mutedMarble,
                    ),
                  ),
                )
              else
                for (var index = 0; index < workout.exercises.length; index++)
                  _buildExerciseCard(
                    context,
                    workout: workout,
                    index: index,
                    groupIds: groupIds,
                    library: library,
                    previous:
                        lastPerformance[workout.exercises[index].exerciseId],
                  ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _addExercise,
                icon: const Icon(Icons.add),
                label: const Text('Add exercise'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
          bottomNavigationBar: rest > 0
              ? _RestBar(
                  remaining: rest,
                  onAddTime: _restTimer.addTime,
                  onSkip: _restTimer.stop,
                )
              : null,
        );
      },
    );
  }

  Widget _buildExerciseCard(
    BuildContext context, {
    required ActiveWorkout workout,
    required int index,
    required List<int> groupIds,
    required ExerciseLibraryState? library,
    required LastPerformance? previous,
  }) {
    final activeExercise = workout.exercises[index];
    final exercise = library?.byId(activeExercise.exerciseId);
    final group = activeExercise.supersetGroup;

    String? supersetTag;
    var linkedWithNext = false;
    if (group != null && index + 1 < workout.exercises.length) {
      linkedWithNext = workout.exercises[index + 1].supersetGroup == group;
    }
    if (group != null) {
      final letter = String.fromCharCode(65 + groupIds.indexOf(group));
      final members = <int>[];
      for (var i = 0; i < workout.exercises.length; i++) {
        if (workout.exercises[i].supersetGroup == group) members.add(i);
      }
      final position = members.indexOf(index) + 1;
      supersetTag = 'SUPERSET $letter · $letter$position';
    }

    var warmUpNumber = 0;
    var workingNumber = 0;
    final labels = <String>[];
    for (final set in activeExercise.sets) {
      labels.add(set.isWarmUp ? 'W${++warmUpNumber}' : '${++workingNumber}');
    }

    final controller = ref.read(activeWorkoutProvider.notifier);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (supersetTag != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AreteColors.highSurface,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AreteColors.darkBronze),
                            ),
                            child: Text(
                              supersetTag,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AreteColors.imperialGold,
                                    letterSpacing: 1.2,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          exercise?.name ?? 'Unknown exercise',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          exercise == null
                              ? 'Not in your library'
                              : '${exercise.muscleGroup} · ${exercise.equipment}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AreteColors.mutedMarble),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          previous == null
                              ? 'No previous session yet'
                              : 'Last time: ${previous.summary} · '
                                    '${previous.shortDate}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: previous == null
                                    ? AreteColors.mutedMarble
                                    : AreteColors.imperialGold,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (exercise != null)
                    IconButton(
                      tooltip: 'How to',
                      onPressed: () =>
                          showExerciseDetailsSheet(context, exercise),
                      icon: const Icon(Icons.info_outline, size: 20),
                    ),
                  PopupMenuButton<_ExerciseMenuAction>(
                    tooltip: 'Exercise options',
                    onSelected: (action) => _handleMenu(index, action),
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: _ExerciseMenuAction.addWorkingSet,
                        child: ListTile(
                          leading: Icon(Icons.add),
                          title: Text('Add set'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: _ExerciseMenuAction.addWarmUpSet,
                        child: ListTile(
                          leading: Icon(Icons.local_fire_department_outlined),
                          title: Text('Add warm-up set'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      if (index + 1 < workout.exercises.length)
                        PopupMenuItem(
                          value: _ExerciseMenuAction.toggleSuperset,
                          child: ListTile(
                            leading: const Icon(Icons.compare_arrows),
                            title: Text(
                              linkedWithNext
                                  ? 'Break superset with next'
                                  : 'Superset with next',
                            ),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      const PopupMenuItem(
                        value: _ExerciseMenuAction.remove,
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('Remove exercise'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (activeExercise.sets.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4, right: 8),
                  child: Text(
                    'No sets yet. Use the menu to add a set.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AreteColors.mutedMarble),
                  ),
                )
              else
                for (var i = 0; i < activeExercise.sets.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 6),
                    child: _SetRow(
                      key: ValueKey(activeExercise.sets[i].id),
                      set: activeExercise.sets[i],
                      label: labels[i],
                      onWeightChanged: (value) => controller.updateSet(
                        index,
                        activeExercise.sets[i].id,
                        weight: value,
                      ),
                      onRepsChanged: (value) => controller.updateSet(
                        index,
                        activeExercise.sets[i].id,
                        reps: value,
                      ),
                      onRpeChanged: (value) => controller.updateSet(
                        index,
                        activeExercise.sets[i].id,
                        rpe: value,
                        clearRpe: value == null,
                      ),
                      onToggleDone: () =>
                          _toggleSetDone(index, activeExercise.sets[i]),
                      onRemove: () => controller.removeSet(
                        index,
                        activeExercise.sets[i].id,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    super.key,
    required this.set,
    required this.label,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onRpeChanged,
    required this.onToggleDone,
    required this.onRemove,
  });

  final WorkoutSet set;
  final String label;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onRepsChanged;
  final ValueChanged<double?> onRpeChanged;
  final VoidCallback onToggleDone;
  final VoidCallback onRemove;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late final TextEditingController _weightController = TextEditingController(
    text: widget.set.weight > 0 ? formatWeight(widget.set.weight) : '',
  );
  late final TextEditingController _repsController = TextEditingController(
    text: '${widget.set.reps}',
  );
  late final TextEditingController _rpeController = TextEditingController(
    text: widget.set.rpe == null ? '' : formatWeight(widget.set.rpe!),
  );

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _rpeController.dispose();
    super.dispose();
  }

  double? _parse(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required bool digitsOnly,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !digitsOnly),
      inputFormatters: [
        digitsOnly
            ? FilteringTextInputFormatter.digitsOnly
            : FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      onChanged: onChanged,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 10,
          letterSpacing: 0.6,
          color: AreteColors.mutedMarble,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AreteColors.bronzeLine),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final set = widget.set;
    final labelColor = set.isDone
        ? AreteColors.imperialGold
        : (set.isWarmUp ? AreteColors.mutedMarble : AreteColors.marbleIvory);
    return Dismissible(
      key: ValueKey('dismiss-${set.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AreteColors.warCrimson,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Remove',
          style: TextStyle(color: AreteColors.marbleIvory),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: labelColor, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            flex: 3,
            child: _field(
              controller: _weightController,
              label: 'KG',
              digitsOnly: false,
              onChanged: (value) => widget.onWeightChanged(_parse(value) ?? 0),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: _field(
              controller: _repsController,
              label: 'REPS',
              digitsOnly: true,
              onChanged: (value) =>
                  widget.onRepsChanged(int.tryParse(value) ?? 0),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: _field(
              controller: _rpeController,
              label: 'RPE',
              digitsOnly: false,
              onChanged: (value) => widget.onRpeChanged(_parse(value)),
            ),
          ),
          const SizedBox(width: 2),
          SizedBox(
            width: 40,
            height: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: set.isDone ? 'Mark set not done' : 'Mark set done',
              onPressed: widget.onToggleDone,
              icon: Icon(
                set.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                color: set.isDone
                    ? AreteColors.imperialGold
                    : AreteColors.mutedMarble,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestBar extends StatelessWidget {
  const _RestBar({
    required this.remaining,
    required this.onAddTime,
    required this.onSkip,
  });

  final int remaining;
  final VoidCallback onAddTime;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AreteColors.raisedSurface,
        border: Border(top: BorderSide(color: AreteColors.bronzeLine)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              const Icon(
                Icons.timer_outlined,
                color: AreteColors.imperialGold,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Rest ${formatRestTime(remaining)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Spacer(),
              TextButton(onPressed: onAddTime, child: const Text('+15s')),
              TextButton(onPressed: onSkip, child: const Text('Skip')),
            ],
          ),
        ),
      ),
    );
  }
}
