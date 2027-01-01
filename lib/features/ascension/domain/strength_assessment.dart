import 'one_rep_max.dart';
import 'strength_standard.dart';

/// One self-reported lift from the initial strength assessment.
class AssessmentLift {
  const AssessmentLift({
    required this.exerciseId,
    required this.weightKg,
    required this.reps,
    this.isVerifiedPr = false,
  });

  final String exerciseId;
  final double weightKg;
  final int reps;

  /// True when the user says this set was a verified personal record.
  final bool isVerifiedPr;

  double? get estimatedOneRepMax =>
      estimateOneRepMax(weightKg: weightKg, reps: reps);

  LiftStandard? get standard => benchmarkLiftFor(exerciseId);

  factory AssessmentLift.fromJson(Map<String, dynamic> json) {
    return AssessmentLift(
      exerciseId: json['exerciseId'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      isVerifiedPr: json['isVerifiedPr'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'weightKg': weightKg,
      'reps': reps,
      'isVerifiedPr': isVerifiedPr,
    };
  }
}

/// The first strength profile a user reports during onboarding.
///
/// The values are self-reported. They do not need to be true one-rep maximums.
class StrengthAssessment {
  const StrengthAssessment({
    required this.bodyWeightKg,
    required this.experience,
    required this.lifts,
    required this.completedAt,
  });

  final double bodyWeightKg;
  final String experience;
  final List<AssessmentLift> lifts;
  final DateTime completedAt;

  factory StrengthAssessment.fromJson(Map<String, dynamic> json) {
    final rawLifts = json['lifts'] as List<dynamic>? ?? const [];
    return StrengthAssessment(
      bodyWeightKg: (json['bodyWeightKg'] as num?)?.toDouble() ?? 0,
      experience: json['experience'] as String? ?? '',
      lifts: rawLifts
          .map((item) => AssessmentLift.fromJson(item as Map<String, dynamic>))
          .where((lift) => lift.estimatedOneRepMax != null)
          .toList(),
      completedAt:
          DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bodyWeightKg': bodyWeightKg,
      'experience': experience,
      'lifts': lifts.map((lift) => lift.toJson()).toList(),
      'completedAt': completedAt.toIso8601String(),
    };
  }
}
