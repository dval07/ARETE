import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/arete_colors.dart';
import '../../../app/theme/arete_tokens.dart';
import '../../../core/widgets/arete_brand_header.dart';
import '../../../core/widgets/ornamental_divider.dart';
import '../../../core/widgets/pixel_art.dart';
import '../../ascension/application/ascension_controller.dart';
import '../../ascension/domain/ascension_summary.dart';
import '../../onboarding/application/profile_controller.dart';

class PantheonScreen extends ConsumerWidget {
  const PantheonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ascension =
        ref.watch(ascensionProvider).value ?? const AscensionState();
    final profile = ref.watch(profileProvider).value;
    final summary = AscensionSummary.from(
      assessment: ascension.assessment,
      records: ascension.records,
      history: ascension.history,
      bodyWeightKg:
          profile?.weightKg ?? ascension.assessment?.bodyWeightKg ?? 0,
      config: AscensionController.config,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
          children: [
            const AreteBrandHeader(),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: const PixelArt(
                asset: 'assets/images/pixel_art/pantheon_temple.png',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                semanticLabel: 'Marble temple above the clouds at golden hour',
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'PANTHEON',
              style: text.labelMedium?.copyWith(
                color: AreteColors.imperialGold,
                letterSpacing: 2.4,
              ),
            ),
            const SizedBox(height: 8),
            Text('Command centre', style: text.headlineLarge),
            const SizedBox(height: 16),
            const OrnamentalDivider(),
            const SizedBox(height: 16),
            Text(
              'Your rank, weekly progress, streak, and records meet here. '
              'For now, the temple is quiet.',
              style: text.bodyMedium?.copyWith(
                color: AreteColors.mutedMarble,
              ),
            ),
            const SizedBox(height: 24),
            _RankCard(
              summary: summary,
              onOpen: () => context.push(AreteRoutes.ascension),
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                'BECOME MORE THAN YOU WERE.',
                textAlign: TextAlign.center,
                style: text.labelSmall?.copyWith(
                  color: AreteColors.mutedMarble,
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.summary, required this.onOpen});

  final AscensionSummary summary;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final tokens = theme.extension<AreteTokens>() ?? AreteTokens.standard;
    final rank = summary.currentRank;
    final next = summary.nextRank;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: tokens.panelGradient,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        border: Border.all(color: AreteColors.darkBronze),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AreteColors.obsidian,
                  border: Border.all(
                    color: rank.accentColor.withValues(alpha: 0.6),
                  ),
                ),
                child: PixelArt(
                  asset: rank.emblemAsset,
                  height: 64,
                  width: 64,
                  semanticLabel: '${rank.displayName} rank emblem',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT RANK',
                      style: text.labelSmall?.copyWith(
                        color: AreteColors.imperialGold,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rank.displayName.toUpperCase(),
                      style: text.headlineSmall?.copyWith(
                        color: rank.accentColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Strength score ${summary.currentScore.toStringAsFixed(1)}'
                      '${next == null ? ' · Highest rank' : ' · ${summary.pointsToNext.toStringAsFixed(1)} to ${next.displayName}'}',
                      style: text.bodySmall?.copyWith(
                        color: AreteColors.mutedMarble,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.military_tech_outlined, size: 18),
            label: const Text('Open Ascension'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}
