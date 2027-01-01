import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/arete_colors.dart';
import '../../../core/widgets/arete_brand_header.dart';
import '../../../core/widgets/ornamental_divider.dart';
import '../../../core/widgets/pixel_art.dart';
import '../../arena/domain/training_split.dart';
import '../../ascension/application/ascension_controller.dart';
import '../../ascension/domain/strength_assessment.dart';
import '../../ascension/presentation/widgets/strength_assessment_form.dart';
import '../../armory/domain/exercise_library.dart';
import '../application/profile_controller.dart';
import '../domain/user_profile.dart';

/// Local-only onboarding. Shown once, when no profile exists on the device.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _stepCount = 4;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final GlobalKey<StrengthAssessmentFormState> _strengthFormKey =
      GlobalKey<StrengthAssessmentFormState>();

  int _step = 0;
  String _experience = UserProfile.experienceLevels.first;
  String _goal = UserProfile.goals.first;
  int _daysPerWeek = 3;
  String _equipmentAccess = UserProfile.equipmentOptions.first;
  String? _splitId;
  final Set<String> _avoidExerciseIds = {};
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? _parseDouble(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  Future<void> _chooseAvoidExercises() async {
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AvoidExercisesSheet(initial: _avoidExerciseIds),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _avoidExerciseIds
        ..clear()
        ..addAll(selected);
    });
  }

  Future<void> _next() async {
    if (_step == 0) {
      final form = _formKey.currentState;
      if (form == null || !form.validate()) return;
    }
    if (_step == 3) {
      if (!(_strengthFormKey.currentState?.validate() ?? false)) return;
    }
    if (_step < _stepCount - 1) {
      setState(() => _step += 1);
      return;
    }
    await _finish();
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final weightKg = _parseDouble(_weightController.text) ?? 0;
    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      heightCm: _parseDouble(_heightController.text) ?? 0,
      weightKg: weightKg,
      experience: _experience,
      goal: _goal,
      daysPerWeek: _daysPerWeek,
      equipmentAccess: _equipmentAccess,
      splitId: _splitId,
      avoidExerciseIds: _avoidExerciseIds.toList(),
      notes: _notesController.text.trim(),
      createdAt: DateTime.now(),
    );
    final lifts =
        _strengthFormKey.currentState?.lifts ?? const <AssessmentLift>[];
    await ref
        .read(ascensionProvider.notifier)
        .saveAssessment(
          bodyWeightKg: weightKg,
          experience: _experience,
          lifts: lifts,
        );
    await ref.read(profileProvider.notifier).save(profile);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AreteBrandHeader(),
                  if (_step == 0) ...[
                    const SizedBox(height: 20),
                    const Center(
                      child: PixelArt(
                        asset: 'assets/images/pixel_art/empty_new_user.png',
                        height: 108,
                        width: 108,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  Text(
                    'INITIATION',
                    style: text.labelMedium?.copyWith(
                      color: AreteColors.imperialGold,
                      letterSpacing: 2.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Become more than you were.', style: text.headlineLarge),
                  const SizedBox(height: 16),
                  const OrnamentalDivider(),
                  const SizedBox(height: 16),
                  Text(
                    'Set up your training profile. It stays on this device.',
                    style: text.bodyMedium?.copyWith(
                      color: AreteColors.mutedMarble,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _StepIndicator(step: _step, count: _stepCount),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: switch (_step) {
                      0 => _buildVesselStep(),
                      1 => _buildPathStep(),
                      2 => _buildDisciplineStep(),
                      _ => _buildProvingStep(),
                    },
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      if (_step > 0) ...[
                        OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => setState(() => _step -= 1),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(96, 52),
                          ),
                          child: const Text('Back'),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: _saving ? null : _next,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: Text(
                            _step == _stepCount - 1
                                ? 'Enter the arena'
                                : 'Continue',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVesselStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THE VESSEL',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AreteColors.imperialGold, letterSpacing: 1.8),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Enter your name.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  suffixText: 'years',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');
                  if (age == null || age < 13 || age > 100) {
                    return 'Enter an age from 13 to 100.';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _heightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Height',
                  suffixText: 'cm',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final height = _parseDouble(value ?? '');
                  if (height == null ||
                      !height.isFinite ||
                      height < 100 ||
                      height > 250) {
                    return 'Enter 100 to 250 cm.';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Weight',
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final weight = _parseDouble(value ?? '');
                  if (weight == null ||
                      !weight.isFinite ||
                      weight < 30 ||
                      weight > 300) {
                    return 'Enter 30 to 300 kg.';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPathStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ChipGroup(
          label: 'EXPERIENCE',
          options: UserProfile.experienceLevels,
          selected: _experience,
          onSelected: (value) => setState(() => _experience = value),
        ),
        const SizedBox(height: 20),
        _ChipGroup(
          label: 'GOAL',
          options: UserProfile.goals,
          selected: _goal,
          onSelected: (value) => setState(() => _goal = value),
        ),
        const SizedBox(height: 20),
        _ChipGroup(
          label: 'DAYS PER WEEK',
          options: const ['2', '3', '4', '5', '6'],
          selected: '$_daysPerWeek',
          onSelected: (value) =>
              setState(() => _daysPerWeek = int.parse(value)),
        ),
        const SizedBox(height: 20),
        _ChipGroup(
          label: 'EQUIPMENT ACCESS',
          options: UserProfile.equipmentOptions,
          selected: _equipmentAccess,
          onSelected: (value) => setState(() => _equipmentAccess = value),
        ),
      ],
    );
  }

  Widget _buildProvingStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THE PROVING',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AreteColors.imperialGold, letterSpacing: 1.8),
        ),
        const SizedBox(height: 12),
        StrengthAssessmentForm(key: _strengthFormKey),
      ],
    );
  }

  Widget _buildDisciplineStep() {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRAINING SPLIT',
          style: text.labelSmall?.copyWith(
            color: AreteColors.imperialGold,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Decide later'),
              selected: _splitId == null,
              onSelected: (_) => setState(() => _splitId = null),
            ),
            for (final split in workoutSplits)
              ChoiceChip(
                label: Text(split.name),
                selected: _splitId == split.id,
                onSelected: (_) => setState(() => _splitId = split.id),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'EXERCISES TO AVOID',
          style: text.labelSmall?.copyWith(
            color: AreteColors.imperialGold,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _chooseAvoidExercises,
          icon: const Icon(Icons.block),
          label: Text(
            _avoidExerciseIds.isEmpty
                ? 'Choose exercises (optional)'
                : '${_avoidExerciseIds.length} selected',
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'ANYTHING ELSE',
          style: text.labelSmall?.copyWith(
            color: AreteColors.imperialGold,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesController,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Preferences, injuries, or training notes. Optional.',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.count});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STEP ${step + 1} OF $count',
          style: theme.textTheme.labelSmall?.copyWith(
            color: AreteColors.mutedMarble,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: i <= step
                        ? AreteColors.imperialGold
                        : AreteColors.bronzeLine,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AreteColors.imperialGold, letterSpacing: 1.8),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(option),
                selected: selected == option,
                onSelected: (_) => onSelected(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _AvoidExercisesSheet extends StatefulWidget {
  const _AvoidExercisesSheet({required this.initial});

  final Set<String> initial;

  @override
  State<_AvoidExercisesSheet> createState() => _AvoidExercisesSheetState();
}

class _AvoidExercisesSheetState extends State<_AvoidExercisesSheet> {
  late final Set<String> _selected = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Exercises to avoid', style: text.titleLarge),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tap any exercise you want ARETE to skip in suggestions.',
                style: text.bodySmall?.copyWith(color: AreteColors.mutedMarble),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: presetExercises.length,
              itemBuilder: (context, index) {
                final exercise = presetExercises[index];
                return CheckboxListTile(
                  value: _selected.contains(exercise.id),
                  title: Text(exercise.name),
                  subtitle: Text(exercise.muscleGroup),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selected.add(exercise.id);
                      } else {
                        _selected.remove(exercise.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}
