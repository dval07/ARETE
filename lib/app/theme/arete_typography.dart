import 'package:material_ui/material_ui.dart';

import 'arete_colors.dart';

/// ARETE type scale.
///
/// Cinzel carries the classical display voice. Inter carries functional text.
/// Both are bundled variable fonts, so they work without a network.
abstract final class AreteTypography {
  static const String displayFamily = 'Cinzel';
  static const String bodyFamily = 'Inter';

  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: _display(
        44,
        FontWeight.w600,
        600,
        height: 1.08,
        letterSpacing: 1.2,
      ),
      displayMedium: _display(
        36,
        FontWeight.w600,
        600,
        height: 1.1,
        letterSpacing: 1.0,
      ),
      displaySmall: _display(
        30,
        FontWeight.w600,
        600,
        height: 1.14,
        letterSpacing: 0.8,
      ),
      headlineLarge: _display(
        28,
        FontWeight.w600,
        600,
        height: 1.16,
        letterSpacing: 0.7,
      ),
      headlineMedium: _display(
        24,
        FontWeight.w600,
        600,
        height: 1.2,
        letterSpacing: 0.6,
      ),
      headlineSmall: _display(
        21,
        FontWeight.w600,
        600,
        height: 1.22,
        letterSpacing: 0.5,
      ),
      titleLarge: _display(
        18,
        FontWeight.w600,
        600,
        height: 1.25,
        letterSpacing: 0.4,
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
      height: height,
      letterSpacing: letterSpacing,
      color: AreteColors.marbleIvory,
    );
  }
}
