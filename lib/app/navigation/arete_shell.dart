import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/arete_colors.dart';
import 'arete_bottom_bar.dart';

/// The persistent frame around the five primary ARETE sections.
class AreteShell extends StatelessWidget {
  const AreteShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _selectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AreteColors.obsidian,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AreteColors.obsidian,
        body: navigationShell,
        bottomNavigationBar: AreteBottomBar(
          currentIndex: navigationShell.currentIndex,
          onSelected: _selectTab,
        ),
      ),
    );
  }
}
