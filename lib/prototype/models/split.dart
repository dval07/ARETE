class SplitDay {
  final String name;
  final List<String> muscleGroups;

  const SplitDay({required this.name, required this.muscleGroups});
}

class TrainingSplit {
  final String id;
  final String name;
  final String description;
  final List<SplitDay> days;

  const TrainingSplit({
    required this.id,
    required this.name,
    required this.description,
    required this.days,
  });
}
