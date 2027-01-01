import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/ids.dart';
import '../../domain/one_rep_max.dart';
import '../../domain/strength_record.dart';
import '../../domain/strength_standard.dart';

/// Opens the add or edit dialog for a strength record.
///
/// Returns the edited record, or `null` when the user cancels.
Future<StrengthRecord?> showStrengthRecordDialog(
  BuildContext context, {
  StrengthRecord? initial,
}) {
  return showDialog<StrengthRecord>(
    context: context,
    builder: (_) => _StrengthRecordDialog(initial: initial),
  );
}

class _StrengthRecordDialog extends StatefulWidget {
  const _StrengthRecordDialog({this.initial});

  final StrengthRecord? initial;

  @override
  State<_StrengthRecordDialog> createState() => _StrengthRecordDialogState();
}

class _StrengthRecordDialogState extends State<_StrengthRecordDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late String _exerciseId;
  late final TextEditingController _weightController;
  late final TextEditingController _repsController;
  late bool _verified;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _exerciseId = initial?.exerciseId ?? benchmarkLifts.first.exerciseId;
    _weightController = TextEditingController(
      text: initial == null ? '' : _formatNumber(initial.weightKg),
    );
    _repsController = TextEditingController(
      text: initial == null ? '' : '${initial.reps}',
    );
    _verified = initial?.isVerifiedPr ?? false;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(1);
  }

  double? _parseDouble(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final weight = _parseDouble(_weightController.text)!;
    final reps = int.parse(_repsController.text.trim());
    final initial = widget.initial;
    final record = initial == null
        ? StrengthRecord(
            id: newId('strength'),
            exerciseId: _exerciseId,
            weightKg: weight,
            reps: reps,
            isVerifiedPr: _verified,
            source: StrengthRecordSource.manual,
            achievedAt: DateTime.now(),
          )
        : initial.copyWith(
            weightKg: weight,
            reps: reps,
            isVerifiedPr: _verified,
          );
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(_isEdit ? 'Edit lift record' : 'Add lift record'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Use a completed working set. ARETE estimates your one-rep max '
                'with the Epley formula.',
                style: text.bodySmall?.copyWith(color: const Color(0xFFA9A293)),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _exerciseId,
                decoration: const InputDecoration(
                  labelText: 'Lift',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  for (final lift in benchmarkLifts)
                    DropdownMenuItem(
                      value: lift.exerciseId,
                      child: Text(lift.name),
                    ),
                ],
                onChanged: _isEdit
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _exerciseId = value);
                        }
                      },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Weight',
                        suffixText: 'kg',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (value) {
                        final weight = _parseDouble(value ?? '');
                        if (weight == null || !weight.isFinite) {
                          return 'Enter a weight.';
                        }
                        if (weight < minEntryWeightKg ||
                            weight > maxEntryWeightKg) {
                          return 'Use 1 to 500 kg.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _repsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reps',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (value) {
                        final reps = int.tryParse((value ?? '').trim());
                        if (reps == null || reps < 1) return 'Enter reps.';
                        if (reps > maxEstimateReps) {
                          return 'Use 1 to $maxEstimateReps.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: Checkbox(
                      value: _verified,
                      onChanged: (value) =>
                          setState(() => _verified = value ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Verified personal record',
                      style: text.bodySmall?.copyWith(
                        color: const Color(0xFFA9A293),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
