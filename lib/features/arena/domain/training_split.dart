class SplitDay {
  const SplitDay({required this.name, required this.muscleGroups});

  final String name;
  final List<String> muscleGroups;
}

class TrainingSplit {
  const TrainingSplit({
    required this.id,
    required this.name,
    required this.description,
    required this.days,
  });

  final String id;
  final String name;
  final String description;
  final List<SplitDay> days;
}

const List<TrainingSplit> workoutSplits = [
  TrainingSplit(
    id: 'split-full-body',
    name: 'Full Body',
    description: '2 to 3 days a week. Train the whole body each session.',
    days: [
      SplitDay(
        name: 'Full Body A',
        muscleGroups: ['Quads', 'Chest', 'Back', 'Core'],
      ),
      SplitDay(
        name: 'Full Body B',
        muscleGroups: ['Hamstrings', 'Shoulders', 'Back', 'Core'],
      ),
    ],
  ),
  TrainingSplit(
    id: 'split-upper-lower',
    name: 'Upper / Lower',
    description: '4 days a week. Two upper days and two lower days.',
    days: [
      SplitDay(
        name: 'Upper A',
        muscleGroups: ['Chest', 'Back', 'Shoulders', 'Triceps'],
      ),
      SplitDay(
        name: 'Lower A',
        muscleGroups: ['Quads', 'Hamstrings', 'Glutes', 'Calves'],
      ),
      SplitDay(
        name: 'Upper B',
        muscleGroups: ['Back', 'Chest', 'Shoulders', 'Biceps'],
      ),
      SplitDay(
        name: 'Lower B',
        muscleGroups: ['Hamstrings', 'Quads', 'Glutes', 'Core'],
      ),
    ],
  ),
  TrainingSplit(
    id: 'split-push-pull-legs',
    name: 'Push / Pull / Legs',
    description: '3 to 6 days a week. Push, pull, then legs.',
    days: [
      SplitDay(name: 'Push', muscleGroups: ['Chest', 'Shoulders', 'Triceps']),
      SplitDay(name: 'Pull', muscleGroups: ['Back', 'Biceps']),
      SplitDay(
        name: 'Legs',
        muscleGroups: ['Quads', 'Hamstrings', 'Glutes', 'Calves'],
      ),
    ],
  ),
  TrainingSplit(
    id: 'split-bro',
    name: 'Body Part Split',
    description: '5 days a week. One or two muscle groups each day.',
    days: [
      SplitDay(name: 'Chest Day', muscleGroups: ['Chest']),
      SplitDay(name: 'Back Day', muscleGroups: ['Back']),
      SplitDay(name: 'Shoulder Day', muscleGroups: ['Shoulders']),
      SplitDay(name: 'Arm Day', muscleGroups: ['Biceps', 'Triceps']),
      SplitDay(
        name: 'Leg Day',
        muscleGroups: ['Quads', 'Hamstrings', 'Glutes', 'Calves'],
      ),
    ],
  ),
  TrainingSplit(
    id: 'split-arnold',
    name: 'Arnold Split',
    description:
        '6 days a week. Chest and back, shoulders and arms, then legs.',
    days: [
      SplitDay(name: 'Chest & Back', muscleGroups: ['Chest', 'Back']),
      SplitDay(
        name: 'Shoulders & Arms',
        muscleGroups: ['Shoulders', 'Biceps', 'Triceps'],
      ),
      SplitDay(
        name: 'Legs & Core',
        muscleGroups: ['Quads', 'Hamstrings', 'Glutes', 'Calves', 'Core'],
      ),
    ],
  ),
];

TrainingSplit? splitById(String? id) {
  if (id == null) return null;
  for (final split in workoutSplits) {
    if (split.id == id) return split;
  }
  return null;
}

SplitDay? splitDayByName(TrainingSplit? split, String? dayName) {
  if (split == null || dayName == null) return null;
  for (final day in split.days) {
    if (day.name == dayName) return day;
  }
  return null;
}

/// Short text for a routine or session, for example "Push / Pull / Legs · Push".
String splitLabel(String? splitId, String? dayName) {
  final split = splitById(splitId);
  if (split == null) return 'No split';
  if (dayName == null || dayName.isEmpty) return split.name;
  return '${split.name} · $dayName';
}
