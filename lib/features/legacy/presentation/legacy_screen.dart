import 'package:arete/core/widgets/arete_page.dart';
import 'package:material_ui/material_ui.dart';

class LegacyScreen extends StatelessWidget {
  const LegacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AretePage(
      eyebrow: 'LEGACY',
      title: 'The name you build',
      description:
          'Rank, achievements, and the story of your training will live here.',
      milestone: 'MILESTONE 05',
      milestoneTitle: 'Ascend through the ranks.',
      milestoneDescription:
          'Earn XP, complete Divine Deeds, and climb from Mortal to Titan. '
          'Friends and leaderboards arrive later.',
      symbol: Icons.military_tech_outlined,
    );
  }
}
