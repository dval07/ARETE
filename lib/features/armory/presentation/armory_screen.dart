import 'package:arete/core/widgets/arete_page.dart';
import 'package:material_ui/material_ui.dart';

class ArmoryScreen extends StatelessWidget {
  const ArmoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AretePage(
      eyebrow: 'ARMORY',
      title: 'The exercise library',
      description:
          'Every movement, its muscles, and its purpose will be kept here.',
      milestone: 'MILESTONE 02',
      milestoneTitle: 'Search, filter, and choose.',
      milestoneDescription:
          'Browse exercises by muscle group and equipment. Save favourites '
          'and add your own.',
      symbol: Icons.shield_outlined,
    );
  }
}
