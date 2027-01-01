/// Local training profile collected during onboarding.
///
/// The profile stays on the device. Cloud sync arrives in Milestone 07.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.experience,
    required this.goal,
    required this.daysPerWeek,
    required this.equipmentAccess,
    this.splitId,
    this.avoidExerciseIds = const [],
    this.notes = '',
    required this.createdAt,
  });

  static const List<String> experienceLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  static const List<String> goals = [
    'Build strength',
    'Build muscle',
    'Lose fat',
    'General fitness',
  ];

  static const List<String> equipmentOptions = [
    'Full gym',
    'Home gym',
    'Bodyweight only',
  ];

  final String name;
  final int age;
  final double heightCm;
  final double weightKg;
  final String experience;
  final String goal;
  final int daysPerWeek;
  final String equipmentAccess;
  final String? splitId;
  final List<String> avoidExerciseIds;
  final String notes;
  final DateTime createdAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      experience: json['experience'] as String? ?? experienceLevels.first,
      goal: json['goal'] as String? ?? goals.first,
      daysPerWeek: (json['daysPerWeek'] as num?)?.toInt() ?? 3,
      equipmentAccess:
          json['equipmentAccess'] as String? ?? equipmentOptions.first,
      splitId: json['splitId'] as String?,
      avoidExerciseIds: (json['avoidExerciseIds'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(),
      notes: json['notes'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'experience': experience,
      'goal': goal,
      'daysPerWeek': daysPerWeek,
      'equipmentAccess': equipmentAccess,
      'splitId': splitId,
      'avoidExerciseIds': avoidExerciseIds,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
