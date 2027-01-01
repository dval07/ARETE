import 'package:material_ui/material_ui.dart';

import '../../../app/theme/arete_colors.dart';
import 'strength_standard.dart';

/// The eight ASCENSION ranks, from Mortal to Titan.
///
/// Rank order follows the declaration order. Each rank has its own emblem
/// image, accent colour, and description.
enum AscensionRank {
  mortal(
    displayName: 'Mortal',
    description:
        'Every legend starts as flesh and will. The climb has not begun yet, '
        'or it has only just started.',
    emblemAsset: 'assets/images/pixel_art/rank_mortal.png',
    accentColor: AreteColors.mutedMarble,
  ),
  acolyte(
    displayName: 'Acolyte',
    description:
        'You have stepped onto the path. The first honest lifts are taking '
        'root.',
    emblemAsset: 'assets/images/pixel_art/rank_acolyte.png',
    accentColor: AreteColors.darkBronze,
  ),
  spartan(
    displayName: 'Spartan',
    description:
        'You train with resolve. Your body answers the call, and the iron '
        'starts to feel familiar.',
    emblemAsset: 'assets/images/pixel_art/rank_spartan.png',
    accentColor: AreteColors.marbleIvory,
  ),
  gladiator(
    displayName: 'Gladiator',
    description:
        'You fight for every rep. Strength now shows in your frame and in '
        'your numbers.',
    emblemAsset: 'assets/images/pixel_art/rank_gladiator.png',
    accentColor: AreteColors.imperialGold,
  ),
  centurion(
    displayName: 'Centurion',
    description:
        'You command the iron. Balanced strength across the core lifts marks '
        'a seasoned lifter.',
    emblemAsset: 'assets/images/pixel_art/rank_centurion.png',
    accentColor: Color(0xFFD8B877),
  ),
  demigod(
    displayName: 'Demigod',
    description:
        'You stand beyond most. The old stories begin to fit, and the temple '
        'doors open wider.',
    emblemAsset: 'assets/images/pixel_art/rank_demigod.png',
    accentColor: Color(0xFFE6C98A),
  ),
  olympian(
    displayName: 'Olympian',
    description:
        'You move among the great. Few reach this height, and fewer hold it.',
    emblemAsset: 'assets/images/pixel_art/rank_olympian.png',
    accentColor: Color(0xFFF0DDA8),
  ),
  titan(
    displayName: 'Titan',
    description:
        'You carry the weight of ages. This is the summit of mortal strength.',
    emblemAsset: 'assets/images/pixel_art/rank_titan.png',
    accentColor: Color(0xFFF7E7BE),
  );

  const AscensionRank({
    required this.displayName,
    required this.description,
    required this.emblemAsset,
    required this.accentColor,
  });

  final String displayName;
  final String description;
  final String emblemAsset;
  final Color accentColor;

  /// Roman numeral shown with the emblem in the rank path.
  String get numeral => const [
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
  ][index];

  AscensionRank? get next =>
      index + 1 < AscensionRank.values.length
          ? AscensionRank.values[index + 1]
          : null;

  AscensionRank? get previous => index > 0 ? AscensionRank.values[index - 1] : null;

  bool isHigherThan(AscensionRank other) => index > other.index;
}

/// Configurable inputs for ASCENSION scoring.
///
/// Change [thresholds] to retune rank difficulty without editing UI code.
class AscensionConfig {
  const AscensionConfig({
    this.thresholds = defaultThresholds,
    this.lifts = benchmarkLifts,
  });

  static const Map<AscensionRank, double> defaultThresholds = {
    AscensionRank.mortal: 0,
    AscensionRank.acolyte: 10,
    AscensionRank.spartan: 24,
    AscensionRank.gladiator: 40,
    AscensionRank.centurion: 56,
    AscensionRank.demigod: 70,
    AscensionRank.olympian: 82,
    AscensionRank.titan: 91,
  };

  static const AscensionConfig standard = AscensionConfig();

  /// Minimum overall strength score for each rank.
  final Map<AscensionRank, double> thresholds;
  final List<LiftStandard> lifts;

  double thresholdFor(AscensionRank rank) => thresholds[rank] ?? 0;

  AscensionRank rankForScore(double score) {
    var current = AscensionRank.mortal;
    for (final rank in AscensionRank.values) {
      if (score >= thresholdFor(rank)) current = rank;
    }
    return current;
  }

  /// Progress from the current rank towards the next rank, 0 to 1.
  double progressToNext(double score) {
    final current = rankForScore(score);
    final next = current.next;
    if (next == null) return 1;
    final low = thresholdFor(current);
    final high = thresholdFor(next);
    if (high <= low) return 0;
    return ((score - low) / (high - low)).clamp(0, 1).toDouble();
  }
}
