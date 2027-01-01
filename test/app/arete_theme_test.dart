import 'package:arete/app/theme/arete_colors.dart';
import 'package:arete/app/theme/arete_theme.dart';
import 'package:arete/app/theme/arete_tokens.dart';
import 'package:arete/app/theme/arete_typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ARETE design system', () {
    test('keeps the five core brand colours', () {
      expect(AreteColors.obsidian, const Color(0xFF171512));
      expect(AreteColors.imperialGold, const Color(0xFFC5A15C));
      expect(AreteColors.marbleIvory, const Color(0xFFE7DFCE));
      expect(AreteColors.darkBronze, const Color(0xFF51432D));
      expect(AreteColors.warCrimson, const Color(0xFF682D2A));
    });

    test('builds a dark theme with ARETE colour roles', () {
      final theme = AreteTheme.dark();

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AreteColors.obsidian);
      expect(theme.colorScheme.primary, AreteColors.imperialGold);
      expect(theme.colorScheme.onPrimary, AreteColors.obsidian);
      expect(theme.colorScheme.surface, AreteColors.obsidian);
      expect(theme.colorScheme.onSurface, AreteColors.marbleIvory);
      expect(theme.colorScheme.secondary, AreteColors.marbleIvory);
    });

    test('registers spacing, shape, and gradient tokens', () {
      final tokens = AreteTheme.dark().extension<AreteTokens>();

      expect(tokens, isNotNull);
      expect(tokens!.space1, 4);
      expect(tokens.space4, 16);
      expect(tokens.space7, 48);
      expect(tokens.radiusSmall, 4);
      expect(tokens.radiusMedium, 8);
      expect(tokens.radiusLarge, 12);
      expect(tokens.hairline, 1);
      expect(tokens.panelGradient.colors, hasLength(2));
      expect(tokens.goldGradient.colors, hasLength(2));
    });

    test('uses Pixelify Sans for display text and Inter for body text', () {
      final text = AreteTheme.dark().textTheme;

      expect(text.displayLarge?.fontFamily, AreteTypography.displayFamily);
      expect(text.headlineLarge?.fontFamily, AreteTypography.displayFamily);
      expect(text.titleLarge?.fontFamily, AreteTypography.displayFamily);
      expect(text.bodyLarge?.fontFamily, AreteTypography.bodyFamily);
      expect(text.bodyMedium?.fontFamily, AreteTypography.bodyFamily);
      expect(text.labelLarge?.fontFamily, AreteTypography.bodyFamily);
    });
  });
}
