import 'package:material_ui/material_ui.dart';

import 'arete_colors.dart';

/// ARETE type scale.
///
/// Pixelify Sans carries the retro-fantasy display voice. Inter carries
/// functional text and numbers. Both are bundled variable fonts, so they work
/// without a network. Inter body styles use tabular figures so weights and reps
/// do not jump while they change.
abstract final class AreteTypography {
  static const String displayFamily = 'Pixelify Sans';
  static const String bodyFamily = 'Inter';

  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: _display(
        40,
        FontWeight.w700,
        700,
        height: 1.12,
        letterSpacing: 0.6,
      ),
      displayMedium: _display(
        34,
        FontWeight.w700,
        700,
        height: 1.14,
        letterSpacing: 0.5,
      ),
      displaySmall: _display(
        28,
        FontWeight.w700,
        700,
        height: 1.16,
        letterSpacing: 0.4,
      ),
      headlineLarge: _display(
        26,
        FontWeight.w600,
        600,
        height: 1.18,
        letterSpacing: 0.4,
      ),
      headlineMedium: _display(
        22,
        FontWeight.w600,
        600,
        height: 1.2,
        letterSpacing: 0.3,
      ),
      headlineSmall: _display(
        19,
        FontWeight.w600,
        600,
        height: 1.22,
        letterSpacing: 0.3,
      ),
      titleLarge: _display(
        17,
        FontWeight.w600,
        600,
        height: 1.25,
        letterSpacing: 0.2,
      ),
      titleMedium: _body(16, FontWeight.w600, 600, height: 1.3),
      titleSmall: _body(14, FontWeight.w600, 600, height: 1.3),
      bodyLarge: _body(16, FontWeight.w400, 400, height: 1.55),
      bodyMedium: _body(14, FontWeight.w400, 400, height: 1.5),
      bodySmall: _body(12, FontWeight.w400, 400, height: 1.45),
      labelLarge: _body(
        13,
        FontWeight.w600,
        600,
        height: 1.2,
        letterSpacing: 0.6,
      ),
      labelMedium: _body(
        12,
        FontWeight.w600,
        600,
        height: 1.2,
        letterSpacing: 0.5,
      ),
      labelSmall: _body(
        11,
        FontWeight.w500,
        500,
        height: 1.2,
        letterSpacing: 0.4,
      ),
    );
  }

  static TextStyle _display(
    double size,
    FontWeight weight,
    double wght, {
    required double height,
    required double letterSpacing,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', wght)],
      height: height,
      letterSpacing: letterSpacing,
      color: AreteColors.marbleIvory,
    );
  }

  static TextStyle _body(
    double size,
    FontWeight weight,
    double wght, {
    required double height,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [
        FontVariation('wght', wght),
        const FontVariation('opsz', 14),
      ],
      fontFeatures: const [FontFeature.tabularFigures()],
      height: height,
      letterSpacing: letterSpacing,
      color: AreteColors.marbleIvory,
    );
  }
}
