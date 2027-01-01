import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/arete_colors.dart';
import '../../../app/theme/arete_tokens.dart';
import '../../../core/widgets/ornamental_divider.dart';
import '../../../core/widgets/pixel_art.dart';
import '../../arena/domain/last_performance.dart';
import '../../onboarding/application/profile_controller.dart';
import '../application/ascension_controller.dart';
import '../domain/ascension_summary.dart';
import '../domain/rank.dart';
import '../domain/strength_record.dart';
import 'widgets/rank_up_celebration.dart';
import 'widgets/strength_record_dialog.dart';

/// Rank progression screen for ASCENSION.
class AscensionScreen extends ConsumerStatefulWidget {
  const AscensionScreen({super.key, this.promotion});

  /// Optional promotion to celebrate when this screen opens (for example
  /// right after a workout that moved the user up a rank).
  final RankPromotion? promotion;

  @override
  ConsumerState<AscensionScreen> createState() => _AscensionScreenState();
}

class _AscensionScreenState extends ConsumerState<AscensionScreen> {
  @override
  void initState() {
    super.initState();
    final promotion = widget.promotion;
    if (promotion != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showRankUpCelebration(context, promotion);
      });
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addRecord() async {
    final record = await showStrengthRecordDialog(context);
    if (record == null || !mounted) return;
    try {
      final promotion = await ref
          .read(ascensionProvider.notifier)
          .addRecord(
            exerciseId: record.exerciseId,
            weightKg: record.weightKg,
            reps: record.reps,
            isVerifiedPr: record.isVerifiedPr,
          );
      if (!mounted) return;
      if (promotion != null) await showRankUpCelebration(context, promotion);
      if (mounted) _snack('Lift record saved.');
    } on StrengthEntryException catch (error) {
      if (mounted) _snack(error.message);
    }
  }

  Future<void> _editRecord(StrengthRecord record) async {
    final edited = await showStrengthRecordDialog(context, initial: record);
    if (edited == null || !mounted) return;
    try {
      final promotion = await ref
          .read(ascensionProvider.notifier)
          .updateRecord(edited);
      if (!mounted) return;
      if (promotion != null) await showRankUpCelebration(context, promotion);
      if (mounted) _snack('Lift record updated.');
    } on StrengthEntryException catch (error) {
      if (mounted) _snack(error.message);
    }
  }

  Future<void> _deleteRecord(StrengthRecord record) async {
    final lift = record.standard?.name ?? 'this lift';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text(
          'The $lift record will be removed and your rank will be '
          'recalculated.',
        ),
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
    if (confirmed != true || !mounted) return;
    await ref.read(ascensionProvider.notifier).deleteRecord(record.id);
    if (mounted) _snack('Lift record deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final ascensionAsync = ref.watch(ascensionProvider);
    final profile = ref.watch(profileProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Ascension')),
      body: SafeArea(
        top: false,
        child: ascensionAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Could not load your strength records.',
                style: text.bodyLarge,
              ),
            ),
          ),
          data: (state) {
            final summary = AscensionSummary.from(
              assessment: state.assessment,
              records: state.records,
              history: state.history,
              bodyWeightKg:
                  profile?.weightKg ?? state.assessment?.bodyWeightKg ?? 0,
              config: AscensionController.config,
            );
            return _buildContent(context, state, summary);
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AscensionState state,
    AscensionSummary summary,
  ) {
    final text = Theme.of(context).textTheme;
    final records = [...state.records]
      ..sort((a, b) => b.achievedAt.compareTo(a.achievedAt));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
      children: [
        Text(
          'ASCENSION',
          style: text.labelMedium?.copyWith(
            color: AreteColors.imperialGold,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 8),
        Text('The climb', style: text.headlineLarge),
        const SizedBox(height: 16),
        const OrnamentalDivider(),
        const SizedBox(height: 16),
        Text(
          'Your rank reflects strength, not hours in the app. Scores compare '
          'your estimated one-rep max with your body weight.',
          style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
        ),
        const SizedBox(height: 20),
        _RankHero(summary: summary),
        const SizedBox(height: 16),
        if (!summary.hasRecords) ...[
          _EmptyStrengthCard(onAddRecord: _addRecord),
          const SizedBox(height: 16),
        ],
        FilledButton.icon(
          onPressed: _addRecord,
          icon: const Icon(Icons.add),
          label: const Text('Add lift record'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => context.push(AreteRoutes.ascensionAssessment),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Update strength assessment'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        const SizedBox(height: 28),
        const _SectionTitle('STRONGEST LIFTS'),
        if (summary.strongest.isEmpty)
          const _MutedText('Record a benchmark lift to see your strongest.')
        else
          for (final lift in summary.strongest.take(3))
            _LiftScoreRow(lift: lift),
        const SizedBox(height: 20),
        const _SectionTitle('NEEDS IMPROVEMENT'),
        if (summary.weakest.isNotEmpty)
          for (final lift in summary.weakest.take(2))
            _LiftScoreRow(lift: lift),
        if (summary.weakest.isEmpty)
          const _MutedText('Record at least one lift to find your weak area.'),
        if (summary.missingLifts.isNotEmpty) ...[
          const SizedBox(height: 8),
          _MutedText(
            'Not recorded yet: '
            '${summary.missingLifts.map((lift) => lift.standard.name).join(', ')}. '
            'Each lift adds its share to your strength score.',
          ),
        ],
        const SizedBox(height: 20),
        const _SectionTitle('RECENT IMPROVEMENTS'),
        if (summary.recentImprovements.isEmpty)
          const _MutedText(
            'A new personal best in any benchmark lift will appear here.',
          )
        else
          for (final improvement in summary.recentImprovements.take(5))
            _ImprovementRow(improvement: improvement),
        const SizedBox(height: 20),
        const _SectionTitle('ALL BENCHMARK LIFTS'),
        for (final lift in summary.lifts) _LiftScoreRow(lift: lift),
        const SizedBox(height: 20),
        const _SectionTitle('RANK PATH'),
        _RankPath(summary: summary),
        const SizedBox(height: 20),
        const _SectionTitle('RANK HISTORY'),
        if (summary.history.isEmpty)
          const _MutedText('No rank events yet.')
        else
          for (final event in summary.history.take(8))
            _HistoryRow(event: event),
        const SizedBox(height: 20),
        const _SectionTitle('LIFT RECORDS'),
        if (records.isEmpty)
          const _MutedText('No records yet.')
        else ...[
          for (final record in records.take(12))
            _RecordRow(
              record: record,
              onEdit: () => _editRecord(record),
              onDelete: () => _deleteRecord(record),
            ),
          if (records.length > 12)
            _MutedText(
              'Showing the 12 newest of ${records.length} records.',
            ),
        ],
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AreteColors.bronzeLine),
          ),
          child: Text(
            'ASCENSION is a provisional game mechanic. Scores use self-reported '
            'lifts, the Epley one-rep max formula, and provisional '
            'body-weight strength ratios. It is not an official strength '
            'classification, and estimates are not tested maximums.',
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
        ),
      ],
    );
  }
}

class _RankHero extends StatelessWidget {
  const _RankHero({required this.summary});

  final AscensionSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final tokens = theme.extension<AreteTokens>() ?? AreteTokens.standard;
    final rank = summary.currentRank;
    final next = summary.nextRank;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        gradient: tokens.panelGradient,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        border: Border.all(color: AreteColors.darkBronze),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AreteColors.obsidian,
              border: Border.all(
                color: rank.accentColor.withValues(alpha: 0.6),
                width: 1.5,
              ),
            ),
            child: PixelArt(
              asset: rank.emblemAsset,
              height: 112,
              width: 112,
              semanticLabel: '${rank.displayName} rank emblem',
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'CURRENT RANK',
            style: text.labelSmall?.copyWith(
              color: AreteColors.imperialGold,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            rank.displayName.toUpperCase(),
            textAlign: TextAlign.center,
            style: text.headlineLarge?.copyWith(color: rank.accentColor),
          ),
          const SizedBox(height: 6),
          Text(
            'Strength score ${summary.currentScore.toStringAsFixed(1)} / 100',
            style: text.titleSmall?.copyWith(color: AreteColors.imperialGold),
          ),
          const SizedBox(height: 10),
          Text(
            rank.description,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: summary.progressToNext,
              minHeight: 8,
              backgroundColor: AreteColors.bronzeLine,
              color: AreteColors.imperialGold,
              semanticsLabel: 'Progress to next rank',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            next == null
                ? 'The highest rank. Hold the summit.'
                : '${summary.pointsToNext.toStringAsFixed(1)} points to '
                      '${next.displayName} '
                      '(at ${summary.config.thresholdFor(next).toStringAsFixed(0)})',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
        ],
      ),
    );
  }
}

class _EmptyStrengthCard extends StatelessWidget {
  const _EmptyStrengthCard({required this.onAddRecord});

  final VoidCallback onAddRecord;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AreteColors.bronzeLine),
      ),
      child: Column(
        children: [
          const PixelArt(
            asset: 'assets/images/pixel_art/empty_personal_records.png',
            height: 112,
            width: 112,
          ),
          const SizedBox(height: 12),
          Text(
            'No strength records yet',
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Add your current lifts, or finish a workout with a benchmark '
            'lift. Your rank starts at Mortal and grows with real strength.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AreteColors.imperialGold,
          letterSpacing: 1.8,
        ),
      ),
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AreteColors.mutedMarble),
      ),
    );
  }
}

class _LiftScoreRow extends StatelessWidget {
  const _LiftScoreRow({required this.lift});

  final LiftStrength lift;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lift.standard.name, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      lift.hasRecord
                          ? '${lift.standard.area} · '
                                '${formatWeight(lift.estimatedOneRepMaxKg)} kg '
                                'e1RM'
                          : '${lift.standard.area} · Not recorded',
                      style: text.bodySmall?.copyWith(
                        color: AreteColors.mutedMarble,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    lift.hasRecord
                        ? lift.score.toStringAsFixed(0)
                        : '—',
                    style: text.titleMedium?.copyWith(
                      color: lift.hasRecord
                          ? AreteColors.imperialGold
                          : AreteColors.mutedMarble,
                    ),
                  ),
                  Text(
                    'score',
                    style: text.labelSmall?.copyWith(
                      color: AreteColors.mutedMarble,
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

class _ImprovementRow extends StatelessWidget {
  const _ImprovementRow({required this.improvement});

  final StrengthImprovement improvement;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.trending_up,
              size: 18,
              color: AreteColors.imperialGold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(improvement.standard.name, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${formatWeight(improvement.previousBestKg)} → '
                  '${formatWeight(improvement.newBestKg)} kg e1RM · '
                  '${_formatDate(improvement.achievedAt)}',
                  style: text.bodySmall?.copyWith(
                    color: AreteColors.mutedMarble,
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

class _RankPath extends StatelessWidget {
  const _RankPath({required this.summary});

  final AscensionSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: 8,
      runSpacing: 12,
      children: [
        for (final rank in AscensionRank.values)
          SizedBox(
            width: 68,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AreteColors.raisedSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: rank == summary.currentRank
                          ? AreteColors.imperialGold
                          : AreteColors.bronzeLine,
                    ),
                  ),
                  child: Opacity(
                    opacity: rank.index <= summary.currentRank.index ? 1 : 0.4,
                    child: PixelArt(
                      asset: rank.emblemAsset,
                      height: 44,
                      width: 44,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rank.displayName,
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(
                    color: rank.index <= summary.currentRank.index
                        ? AreteColors.marbleIvory
                        : AreteColors.mutedMarble,
                  ),
                ),
                Text(
                  '${summary.config.thresholdFor(rank).toStringAsFixed(0)}+',
                  style: text.labelSmall?.copyWith(
                    color: AreteColors.mutedMarble,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.event});

  final RankEvent event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rank = AscensionRank.values.firstWhere(
      (item) => item.name == event.rank,
      orElse: () => AscensionRank.mortal,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          PixelArt(asset: rank.emblemAsset, height: 28, width: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rank.displayName, style: text.titleSmall),
                Text(
                  '${_historyReason(event.reason)} · '
                  '${_formatDate(event.achievedAt)} · '
                  'score ${event.score.toStringAsFixed(1)}',
                  style: text.bodySmall?.copyWith(
                    color: AreteColors.mutedMarble,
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

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  final StrengthRecord record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lift = record.standard;
    final estimate = record.estimatedOneRepMax;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lift?.name ?? 'Unknown lift', style: text.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${formatWeight(record.weightKg)} kg × ${record.reps} '
                      'reps'
                      '${estimate == null ? '' : ' · e1RM ${formatWeight(estimate)} kg'}'
                      '${record.isVerifiedPr ? ' · Verified PR' : ''}',
                      style: text.bodySmall,
                    ),
                    Text(
                      '${_sourceLabel(record.source)} · '
                      '${_formatDate(record.achievedAt)}',
                      style: text.labelSmall?.copyWith(
                        color: AreteColors.mutedMarble,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit record',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'Delete record',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _historyReason(String reason) {
  switch (reason) {
    case 'initial_assessment':
      return 'Initial assessment';
    case 'promotion':
      return 'Promoted';
    case 'correction':
      return 'Corrected';
    case 'record':
      return 'Lift record';
    case 'workout':
      return 'Workout';
    default:
      return 'Rank change';
  }
}

String _sourceLabel(StrengthRecordSource source) {
  switch (source) {
    case StrengthRecordSource.assessment:
      return 'Assessment';
    case StrengthRecordSource.workout:
      return 'Workout';
    case StrengthRecordSource.manual:
      return 'Manual';
  }
}
