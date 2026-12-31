import 'package:material_ui/material_ui.dart';

import 'arete_colors.dart';

/// Motion timings for small, purposeful transitions.
abstract final class AreteMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration medium = Duration(milliseconds: 220);
}

/// Spacing, shape, and gradient tokens shared by every ARETE screen.
@immutable
class AreteTokens extends ThemeExtension<AreteTokens> {
  const AreteTokens({
    this.space1 = 4,
    this.space2 = 8,
    this.space3 = 12,
    this.space4 = 16,
    this.space5 = 24,
    this.space6 = 32,
    this.space7 = 48,
    this.radiusSmall = 4,
    this.radiusMedium = 8,
    this.radiusLarge = 12,
    this.hairline = 1,
    this.panelGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AreteColors.raisedSurface, AreteColors.obsidian],
    ),
    this.goldGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD8B877), AreteColors.imperialGold],
    ),
  });

  static const AreteTokens standard = AreteTokens();

  /// Spacing scale: 4, 8, 12, 16, 24, 32, 48.
  final double space1;
  final double space2;
  final double space3;
  final double space4;
  final double space5;
  final double space6;
  final double space7;

  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;
  final double hairline;

  final LinearGradient panelGradient;
  final LinearGradient goldGradient;

  @override
  AreteTokens copyWith({
    double? space1,
    double? space2,
    double? space3,
    double? space4,
    double? space5,
    double? space6,
    double? space7,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    double? hairline,
    LinearGradient? panelGradient,
    LinearGradient? goldGradient,
  }) {
    return AreteTokens(
      space1: space1 ?? this.space1,
      space2: space2 ?? this.space2,
      space3: space3 ?? this.space3,
      space4: space4 ?? this.space4,
      space5: space5 ?? this.space5,
      space6: space6 ?? this.space6,
      space7: space7 ?? this.space7,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
      hairline: hairline ?? this.hairline,
      panelGradient: panelGradient ?? this.panelGradient,
      goldGradient: goldGradient ?? this.goldGradient,
    );
  }

  @override
  AreteTokens lerp(covariant AreteTokens? other, double t) {
    if (other == null) return this;

    return AreteTokens(
      space1: _lerp(space1, other.space1, t),
      space2: _lerp(space2, other.space2, t),
      space3: _lerp(space3, other.space3, t),
      space4: _lerp(space4, other.space4, t),
      space5: _lerp(space5, other.space5, t),
      space6: _lerp(space6, other.space6, t),
      space7: _lerp(space7, other.space7, t),
      radiusSmall: _lerp(radiusSmall, other.radiusSmall, t),
      radiusMedium: _lerp(radiusMedium, other.radiusMedium, t),
      radiusLarge: _lerp(radiusLarge, other.radiusLarge, t),
      hairline: _lerp(hairline, other.hairline, t),
      panelGradient: LinearGradient.lerp(
        panelGradient,
        other.panelGradient,
        t,
      )!,
      goldGradient: LinearGradient.lerp(goldGradient, other.goldGradient, t)!,
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
