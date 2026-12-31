import 'package:arete/core/widgets/arete_page.dart';
import 'package:material_ui/material_ui.dart';

class ChroniclesScreen extends StatelessWidget {
  const ChroniclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AretePage(
      eyebrow: 'CHRONICLES',
      title: 'Proof of progress',
      description:
          'Charts and records will show how your strength changes over time.',
      milestone: 'MILESTONE 04',
      milestoneTitle: 'Your effort becomes a record.',
      milestoneDescription:
          'Track estimated one-rep max, training volume, frequency, and body '
          'weight across 7, 30, 90 days, and all time.',
      symbol: Icons.insights_outlined,
    );
  }
}
