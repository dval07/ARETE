import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/arete_colors.dart';
import '../../onboarding/application/profile_controller.dart';
import '../application/ascension_controller.dart';
import '../domain/strength_assessment.dart';
import 'widgets/rank_up_celebration.dart';
import 'widgets/strength_assessment_form.dart';

/// Full-screen editor for the strength assessment. Uses the same form as
/// onboarding.
class StrengthAssessmentScreen extends ConsumerStatefulWidget {
  const StrengthAssessmentScreen({super.key});

  @override
  ConsumerState<StrengthAssessmentScreen> createState() =>
      _StrengthAssessmentScreenState();
}

class _StrengthAssessmentScreenState
    extends ConsumerState<StrengthAssessmentScreen> {
  final GlobalKey<StrengthAssessmentFormState> _formKey =
      GlobalKey<StrengthAssessmentFormState>();
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    setState(() => _saving = true);
    final ascension = ref.read(ascensionProvider).value;
    final profile = ref.read(profileProvider).value;
    final bodyWeightKg =
        profile?.weightKg ?? ascension?.assessment?.bodyWeightKg ?? 0;
    try {
      final promotion = await ref
          .read(ascensionProvider.notifier)
          .saveAssessment(
            bodyWeightKg: bodyWeightKg,
            experience: profile?.experience ?? '',
            lifts: form.lifts,
          );
      if (!mounted) return;
      if (promotion != null) {
        await showRankUpCelebration(context, promotion);
        if (!mounted) return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Strength assessment saved.')));
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ascension = ref.watch(ascensionProvider).value;
    final initial = <String, AssessmentLift>{
      for (final lift in ascension?.assessment?.lifts ?? const <AssessmentLift>[])
        lift.exerciseId: lift,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Strength assessment')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            Text(
              'THE PROVING',
              style: text.labelMedium?.copyWith(
                color: AreteColors.imperialGold,
                letterSpacing: 2.4,
              ),
            ),
            const SizedBox(height: 8),
            Text('Your current lifts', style: text.headlineLarge),
            const SizedBox(height: 12),
            Text(
              'Update your assessment when your lifts change. Empty fields are '
              'skipped. Your rank and score are recalculated when you save.',
              style: text.bodyMedium?.copyWith(color: AreteColors.mutedMarble),
            ),
            const SizedBox(height: 20),
            StrengthAssessmentForm(key: _formKey, initial: initial),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Save assessment'),
            ),
          ],
        ),
      ),
    );
  }
}
