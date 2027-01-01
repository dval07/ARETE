/// A movement in the exercise library.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.instructions,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String instructions;
  final bool isCustom;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      muscleGroup: json['muscleGroup'] as String? ?? 'Core',
      equipment: json['equipment'] as String? ?? 'Other',
      instructions: json['instructions'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      'instructions': instructions,
      'isCustom': isCustom,
    };
  }
}
