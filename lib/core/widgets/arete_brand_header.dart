import 'package:material_ui/material_ui.dart';

import '../../app/theme/arete_colors.dart';
import 'arete_emblem.dart';

/// Emblem and wordmark shown at the top of ARETE section screens.
class AreteBrandHeader extends StatelessWidget {
  const AreteBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        const AreteEmblem(size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ARETE',
                style: text.titleLarge?.copyWith(
                  color: AreteColors.imperialGold,
                  fontSize: 16,
                  letterSpacing: 2.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'THE PURSUIT OF EXCELLENCE',
                style: text.labelSmall?.copyWith(
                  color: AreteColors.mutedMarble,
                  letterSpacing: 1.1,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
