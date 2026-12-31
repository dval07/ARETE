import 'dart:math' show pi;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/arete_colors.dart';

/// A thin bronze rule with a small gold diamond in the centre.
class OrnamentalDivider extends StatelessWidget {
  const OrnamentalDivider({super.key, this.width = 72});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 10,
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: AreteColors.darkBronze)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AreteColors.imperialGold,
                  border: Border.all(color: AreteColors.darkBronze),
                ),
              ),
            ),
          ),
          Expanded(child: Container(height: 1, color: AreteColors.darkBronze)),
        ],
      ),
    );
  }
}
