import 'package:material_ui/material_ui.dart';

/// Core ARETE colours and a small set of derived tints.
///
/// The five core colours are the brand palette. The derived colours are
/// tints of those five and exist only for surfaces, borders, and calm text.
abstract final class AreteColors {
  // Core palette.
  static const Color obsidian = Color(0xFF171512);
  static const Color imperialGold = Color(0xFFC5A15C);
  static const Color marbleIvory = Color(0xFFE7DFCE);
  static const Color darkBronze = Color(0xFF51432D);
  static const Color warCrimson = Color(0xFF682D2A);

  // Derived tints for layers and secondary text.
  static const Color raisedSurface = Color(0xFF201D18);
  static const Color highSurface = Color(0xFF28231C);
  static const Color bronzeLine = Color(0xFF3A3124);
  static const Color mutedMarble = Color(0xFFA9A293);
}
