import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/arete_colors.dart';
import '../../../../core/widgets/ornamental_divider.dart';
import '../../../../core/widgets/pixel_art.dart';
import '../../domain/ascension_summary.dart';

/// Shows the rank-up ceremony. The emblem scales in when animation is allowed.
Future<void> showRankUpCelebration(
  BuildContext context,
  RankPromotion promotion,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Rank up',
    barrierColor: Colors.black.withValues(alpha: 0.82),
    transitionDuration: MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => _RankUpCelebration(promotion: promotion),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _RankUpCelebration extends StatelessWidget {
  const _RankUpCelebration({required this.promotion});

  final RankPromotion promotion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final rank = promotion.to;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF28231C), AreteColors.obsidian],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AreteColors.imperialGold),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ASCENSION',
                  style: text.labelSmall?.copyWith(
                    color: AreteColors.imperialGold,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 12),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 650),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) =>
                      Transform.scale(scale: value, child: child),
                  child: PixelArt(
                    asset: rank.emblemAsset,
                    height: 132,
                    width: 132,
                    semanticLabel: '${rank.displayName} rank emblem',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'RANK UP',
                  style: text.labelMedium?.copyWith(
                    color: AreteColors.imperialGold,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rank.displayName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: text.headlineLarge?.copyWith(color: rank.accentColor),
                ),
                const SizedBox(height: 12),
                const OrnamentalDivider(),
                const SizedBox(height: 12),
                Text(
                  '${promotion.from.displayName} → ${rank.displayName}',
                  style: text.labelLarge?.copyWith(
                    color: AreteColors.mutedMarble,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  rank.description,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: AreteColors.marbleIvory,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Strength score ${promotion.score.toStringAsFixed(1)}',
                  style: text.titleSmall?.copyWith(
                    color: AreteColors.imperialGold,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
