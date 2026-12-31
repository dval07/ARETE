import 'package:arete/core/widgets/arete_page.dart';
import 'package:material_ui/material_ui.dart';

class ArenaScreen extends StatelessWidget {
  const ArenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AretePage(
      eyebrow: 'ARENA',
      title: 'Forge your session',
      description:
          'Routine builder and focused, one-handed workout logging will live '
          'here. No noise. Just the next set.',
      milestone: 'MILESTONE 02',
      milestoneTitle: 'The training floor opens next.',
      milestoneDescription: 'Build routines, start a workout, and log sets, reps, weight, and RPE.',
      symbol: Icons.fitness_center_outlined,
    );
  }
}
