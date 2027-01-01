import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/arete_colors.dart';
import '../../domain/one_rep_max.dart';
import '../../domain/strength_assessment.dart';
import '../../domain/strength_score.dart';
import '../../domain/strength_standard.dart';

/// Form for entering the five benchmark lifts.
///
/// Used by onboarding and by the assessment editor. A lift with empty weight
/// and reps is skipped. Invalid entries show an inline error.
class StrengthAssessmentForm extends StatefulWidget {
  const StrengthAssessmentForm({super.key, this.initial = const {}});

  /// Existing entries keyed by exercise ID.
  final Map<String, AssessmentLift> initial;

  @override
  StrengthAssessmentFormState createState() => StrengthAssessmentFormState();
}

class StrengthAssessmentFormState extends State<StrengthAssessmentForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _weightControllers = {};
  final Map<String, TextEditingController> _repsControllers = {};
  final Map<String, bool> _verified = {};

  @override
  void initState() {
    super.initState();
    for (final lift in benchmarkLifts) {
      final entry = widget.initial[lift.exerciseId];
      _weightControllers[lift.exerciseId] = TextEditingController(
        text: entry == null ? '' : _formatNumber(entry.weightKg),
      );
      _repsControllers[lift.exerciseId] = TextEditingController(
        text: entry == null ? '' : '${entry.reps}',
      );
      _verified[lift.exerciseId] = entry?.isVerifiedPr ?? false;
    }
  }

  @override
  void dispose() {
    for (final controller in _weightControllers.values) {
      controller.dispose();
    }
    for (final controller in _repsControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Validates every non-empty row. Returns true when all rows are valid.
  bool validate() => _formKey.currentState?.validate() ?? false;

  /// Returns only the valid, non-empty entries.
  List<AssessmentLift> get lifts {
    final result = <AssessmentLift>[];
    for (final lift in benchmarkLifts) {
      final weightText = _weightControllers[lift.exerciseId]!.text.trim();
      final repsText = _repsControllers[lift.exerciseId]!.text.trim();
      if (weightText.isEmpty && repsText.isEmpty) continue;
      final weight = _parseDouble(weightText);
      final reps = int.tryParse(repsText);
      if (validateStrengthEntry(weightKg: weight, reps: reps) != null) continue;
      result.add(
        AssessmentLift(
          exerciseId: lift.exerciseId,
          weightKg: weight!,
          reps: reps!,
          isVerifiedPr: _verified[lift.exerciseId] ?? false,
        ),
      );
    }
    return result;
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(1);
  }

  static double? _parseDouble(String value) {
    return double.tryParse(value.replaceAll(',', '.'));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SELF-REPORTED LIFTS',
            style: text.labelSmall?.copyWith(
              color: AreteColors.imperialGold,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your current lifting performance. These are self-reported '
            'sets, not a tested one-rep max. ARETE estimates your one-rep max '
            'with the Epley formula: weight × (1 + reps ÷ 30). Use 1 to '
            '$maxEstimateReps reps. Leave a lift blank if you do not perform '
            'it.',
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
          const SizedBox(height: 16),
          for (final lift in benchmarkLifts) ...[
            _LiftInputCard(
              lift: lift,
              weightController: _weightControllers[lift.exerciseId]!,
              repsController: _repsControllers[lift.exerciseId]!,
              verified: _verified[lift.exerciseId] ?? false,
              onVerifiedChanged: (value) =>
                  setState(() => _verified[lift.exerciseId] = value),
              weightValidator: (value) =>
                  _validateWeight(lift.exerciseId, value),
              repsValidator: (value) => _validateReps(lift.exerciseId, value),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'New to training? Leave every lift blank. You start as Mortal, and '
            'your rank grows from the workouts you log.',
            style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
          ),
        ],
      ),
    );
  }

  String? _validateWeight(String exerciseId, String? value) {
    final weightText = (value ?? '').trim();
    final repsText = _repsControllers[exerciseId]!.text.trim();
    if (weightText.isEmpty && repsText.isEmpty) return null;
    final weight = _parseDouble(weightText);
    if (weight == null || !weight.isFinite) return 'Enter kg.';
    if (weight < minEntryWeightKg || weight > maxEntryWeightKg) {
      return 'Use 1 to 500 kg.';
    }
    return null;
  }

  String? _validateReps(String exerciseId, String? value) {
    final repsText = (value ?? '').trim();
    final weightText = _weightControllers[exerciseId]!.text.trim();
    if (weightText.isEmpty && repsText.isEmpty) return null;
    final reps = int.tryParse(repsText);
    if (reps == null || reps < 1) return 'Enter reps.';
    if (reps > maxEstimateReps) return 'Use 1 to $maxEstimateReps.';
    return null;
  }
}

class _LiftInputCard extends StatelessWidget {
  const _LiftInputCard({
    required this.lift,
    required this.weightController,
    required this.repsController,
    required this.verified,
    required this.onVerifiedChanged,
    required this.weightValidator,
    required this.repsValidator,
  });

  final LiftStandard lift;
  final TextEditingController weightController;
  final TextEditingController repsController;
  final bool verified;
  final ValueChanged<bool> onVerifiedChanged;
  final FormFieldValidator<String> weightValidator;
  final FormFieldValidator<String> repsValidator;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lift.name, style: text.titleMedium),
            const SizedBox(height: 2),
            Text(
              '${lift.area} · intermediate ${lift.intermediateRatio}× body weight',
              style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Weight',
                      suffixText: 'kg',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: weightValidator,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: repsController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Reps',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: repsValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => onVerifiedChanged(!verified),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: Checkbox(
                        value: verified,
                        onChanged: (value) => onVerifiedChanged(value ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Verified personal record (optional)',
                        style: text.bodySmall?.copyWith(
                          color: AreteColors.mutedMarble,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
