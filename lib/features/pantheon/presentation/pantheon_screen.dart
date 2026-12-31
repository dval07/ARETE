import 'package:arete/core/widgets/arete_page.dart';
import 'package:material_ui/material_ui.dart';

class PantheonScreen extends StatelessWidget {
  const PantheonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AretePage(
      eyebrow: 'PANTHEON',
      title: 'Command centre',
      description:
          'Your rank, weekly progress, streak, and records will meet you here. '
          'For now, the temple is quiet.',
      milestone: 'MILESTONES 03-05',
      milestoneTitle: 'Data starts with your first logged workout.',
      milestoneDescription:
          'Training history, strength scores, and achievements will fill this '
          'place as the core tracker is built.',
      symbol: Icons.account_balance_outlined,
    );
  }
}
