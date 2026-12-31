import 'package:material_ui/material_ui.dart';

import 'arete_colors.dart';
import 'arete_tokens.dart';
import 'arete_typography.dart';

/// The ARETE dark Material 3 theme.
abstract final class AreteTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AreteColors.imperialGold,
      onPrimary: AreteColors.obsidian,
      secondary: AreteColors.marbleIvory,
      onSecondary: AreteColors.obsidian,
      error: AreteColors.warCrimson,
      onError: AreteColors.marbleIvory,
      surface: AreteColors.obsidian,
      onSurface: AreteColors.marbleIvory,
      primaryContainer: AreteColors.darkBronze,
      onPrimaryContainer: AreteColors.marbleIvory,
      secondaryContainer: AreteColors.raisedSurface,
      onSecondaryContainer: AreteColors.marbleIvory,
      surfaceContainerHighest: AreteColors.highSurface,
      outline: AreteColors.darkBronze,
      outlineVariant: AreteColors.bronzeLine,
    );

    final textTheme = AreteTypography.textTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AreteColors.obsidian,
      canvasColor: AreteColors.obsidian,
      fontFamily: AreteTypography.bodyFamily,
      textTheme: textTheme,
      extensions: const [AreteTokens.standard],
      dividerTheme: const DividerThemeData(
        color: AreteColors.bronzeLine,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AreteColors.obsidian,
        foregroundColor: AreteColors.marbleIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      iconTheme: const IconThemeData(color: AreteColors.marbleIvory),
    );
  }
}
