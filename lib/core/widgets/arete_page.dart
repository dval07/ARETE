import 'package:material_ui/material_ui.dart';

import '../../app/theme/arete_colors.dart';
import '../../app/theme/arete_tokens.dart';
import 'arete_brand_header.dart';
import 'ornamental_divider.dart';

/// Shared layout for the five primary ARETE sections.
///
/// Milestone 01 screens are honest empty states. They show what will live
/// here and which milestone will build it. They never show fake user data.
class AretePage extends StatelessWidget {
  const AretePage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.milestone,
    required this.milestoneTitle,
    required this.milestoneDescription,
    required this.symbol,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String milestone;
  final String milestoneTitle;
  final String milestoneDescription;
  final IconData symbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final tokens = theme.extension<AreteTokens>() ?? AreteTokens.standard;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          tokens.space5,
          tokens.space5,
          tokens.space5,
          tokens.space7,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AreteBrandHeader(),
                SizedBox(height: tokens.space7),
                Text(
                  eyebrow,
                  style: text.labelMedium?.copyWith(
                    color: AreteColors.imperialGold,
                    letterSpacing: 2.4,
                  ),
                ),
                SizedBox(height: tokens.space2),
                Text(title, style: text.headlineLarge),
                SizedBox(height: tokens.space4),
                const OrnamentalDivider(),
                SizedBox(height: tokens.space4),
                Text(
                  description,
                  style: text.bodyLarge?.copyWith(
                    color: AreteColors.mutedMarble,
                  ),
                ),
                SizedBox(height: tokens.space6),
                _NextChapterCard(
                  milestone: milestone,
                  title: milestoneTitle,
                  description: milestoneDescription,
                  symbol: symbol,
                ),
                SizedBox(height: tokens.space7),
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
        ),
      ),
    );
  }
}

class _NextChapterCard extends StatelessWidget {
  const _NextChapterCard({
    required this.milestone,
    required this.title,
    required this.description,
    required this.symbol,
  });

  final String milestone;
  final String title;
  final String description;
  final IconData symbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final tokens = theme.extension<AreteTokens>() ?? AreteTokens.standard;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(tokens.space5),
      decoration: BoxDecoration(
        gradient: tokens.panelGradient,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        border: Border.all(
          color: AreteColors.bronzeLine,
          width: tokens.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AreteColors.obsidian,
                  border: Border.all(
                    color: AreteColors.darkBronze,
                    width: tokens.hairline,
                  ),
                ),
                child: Icon(symbol, color: AreteColors.imperialGold, size: 22),
              ),
              SizedBox(width: tokens.space4),
              Expanded(
                child: Text(
                  'NEXT CHAPTER · $milestone',
                  style: text.labelSmall?.copyWith(
                    color: AreteColors.imperialGold,
                    letterSpacing: 1.8,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.space5),
          Text(title, style: text.titleLarge),
          SizedBox(height: tokens.space2),
          Text(
            description,
            style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
          ),
        ],
      ),
    );
  }
}
