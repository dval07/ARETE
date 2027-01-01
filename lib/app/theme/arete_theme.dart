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
    const inputRadius = BorderRadius.all(Radius.circular(8));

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
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AreteColors.imperialGold,
        linearTrackColor: AreteColors.bronzeLine,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: AreteColors.mutedMarble,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: AreteColors.imperialGold,
          letterSpacing: 0.4,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: AreteColors.mutedMarble,
        ),
        border: const OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: AreteColors.bronzeLine),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: AreteColors.bronzeLine),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: AreteColors.imperialGold, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AreteColors.raisedSurface,
        selectedColor: AreteColors.darkBronze,
        checkmarkColor: AreteColors.imperialGold,
        side: const BorderSide(color: AreteColors.bronzeLine),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: textTheme.bodySmall,
        secondaryLabelStyle: textTheme.bodySmall,
      ),
      cardTheme: CardThemeData(
        color: AreteColors.raisedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AreteColors.bronzeLine),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AreteColors.raisedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AreteColors.raisedSurface,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AreteColors.highSurface,
        contentTextStyle: TextStyle(color: AreteColors.marbleIvory),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
