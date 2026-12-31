import '../models/exercise.dart';
import '../models/split.dart';

const List<String> muscleGroups = [
  'Chest',
  'Back',
  'Shoulders',
  'Biceps',
  'Triceps',
  'Quads',
  'Hamstrings',
  'Glutes',
  'Calves',
  'Core',
  'Cardio',
];

const List<Exercise> presetExercises = [
  // Chest
  Exercise(id: 'ex-bench-press', name: 'Bench Press', muscleGroup: 'Chest'),
  Exercise(
    id: 'ex-incline-db-press',
    name: 'Incline Dumbbell Press',
    muscleGroup: 'Chest',
  ),
  Exercise(id: 'ex-cable-fly', name: 'Cable Fly', muscleGroup: 'Chest'),
  Exercise(id: 'ex-push-up', name: 'Push-Up', muscleGroup: 'Chest'),
  // Back
  Exercise(id: 'ex-pull-up', name: 'Pull-Up', muscleGroup: 'Back'),
  Exercise(id: 'ex-lat-pulldown', name: 'Lat Pulldown', muscleGroup: 'Back'),
  Exercise(id: 'ex-barbell-row', name: 'Barbell Row', muscleGroup: 'Back'),
  Exercise(
    id: 'ex-seated-cable-row',
    name: 'Seated Cable Row',
    muscleGroup: 'Back',
  ),
  Exercise(id: 'ex-deadlift', name: 'Deadlift', muscleGroup: 'Back'),
  // Shoulders
  Exercise(
    id: 'ex-overhead-press',
    name: 'Overhead Press',
    muscleGroup: 'Shoulders',
  ),
  Exercise(
    id: 'ex-lateral-raise',
    name: 'Lateral Raise',
    muscleGroup: 'Shoulders',
  ),
  Exercise(
    id: 'ex-rear-delt-fly',
    name: 'Rear Delt Fly',
    muscleGroup: 'Shoulders',
  ),
  Exercise(
    id: 'ex-arnold-press',
    name: 'Arnold Press',
    muscleGroup: 'Shoulders',
  ),
  // Biceps
  Exercise(id: 'ex-barbell-curl', name: 'Barbell Curl', muscleGroup: 'Biceps'),
  Exercise(id: 'ex-hammer-curl', name: 'Hammer Curl', muscleGroup: 'Biceps'),
  Exercise(
    id: 'ex-preacher-curl',
    name: 'Preacher Curl',
    muscleGroup: 'Biceps',
  ),
  // Triceps
  Exercise(
    id: 'ex-tricep-pushdown',
    name: 'Tricep Pushdown',
    muscleGroup: 'Triceps',
  ),
  Exercise(
    id: 'ex-skull-crusher',
    name: 'Skull Crusher',
    muscleGroup: 'Triceps',
  ),
  Exercise(
    id: 'ex-overhead-tricep-extension',
    name: 'Overhead Tricep Extension',
    muscleGroup: 'Triceps',
  ),
  Exercise(id: 'ex-dips', name: 'Dips', muscleGroup: 'Triceps'),
  // Quads
  Exercise(id: 'ex-back-squat', name: 'Back Squat', muscleGroup: 'Quads'),
  Exercise(id: 'ex-leg-press', name: 'Leg Press', muscleGroup: 'Quads'),
  Exercise(
    id: 'ex-bulgarian-split-squat',
    name: 'Bulgarian Split Squat',
    muscleGroup: 'Quads',
  ),
  Exercise(id: 'ex-leg-extension', name: 'Leg Extension', muscleGroup: 'Quads'),
  Exercise(id: 'ex-lunge', name: 'Lunge', muscleGroup: 'Quads'),
  // Hamstrings
  Exercise(
    id: 'ex-romanian-deadlift',
    name: 'Romanian Deadlift',
    muscleGroup: 'Hamstrings',
  ),
  Exercise(id: 'ex-leg-curl', name: 'Leg Curl', muscleGroup: 'Hamstrings'),
  Exercise(
    id: 'ex-good-morning',
    name: 'Good Morning',
    muscleGroup: 'Hamstrings',
  ),
  // Glutes
  Exercise(id: 'ex-hip-thrust', name: 'Hip Thrust', muscleGroup: 'Glutes'),
  Exercise(id: 'ex-glute-bridge', name: 'Glute Bridge', muscleGroup: 'Glutes'),
  Exercise(
    id: 'ex-cable-kickback',
    name: 'Cable Kickback',
    muscleGroup: 'Glutes',
  ),
  // Calves
  Exercise(
    id: 'ex-standing-calf-raise',
    name: 'Standing Calf Raise',
    muscleGroup: 'Calves',
  ),
  Exercise(
    id: 'ex-seated-calf-raise',
    name: 'Seated Calf Raise',
    muscleGroup: 'Calves',
  ),
  // Core
  Exercise(id: 'ex-plank', name: 'Plank', muscleGroup: 'Core'),
  Exercise(
    id: 'ex-hanging-leg-raise',
    name: 'Hanging Leg Raise',
    muscleGroup: 'Core',
  ),
  Exercise(id: 'ex-cable-crunch', name: 'Cable Crunch', muscleGroup: 'Core'),
  Exercise(id: 'ex-russian-twist', name: 'Russian Twist', muscleGroup: 'Core'),
  // Cardio
  Exercise(
    id: 'ex-treadmill-run',
    name: 'Treadmill Run',
    muscleGroup: 'Cardio',
  ),
  Exercise(
    id: 'ex-rowing-machine',
    name: 'Rowing Machine',
    muscleGroup: 'Cardio',
  ),
  Exercise(id: 'ex-jump-rope', name: 'Jump Rope', muscleGroup: 'Cardio'),
  Exercise(
    id: 'ex-stair-climber',
    name: 'Stair Climber',
    muscleGroup: 'Cardio',
  ),
];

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

/// Short text for a workout's split, for example "Push / Pull / Legs · Push".
String splitLabel(String? splitId, String? dayName) {
  final split = splitById(splitId);
  if (split == null) return 'No split';
  if (dayName == null || dayName.isEmpty) return split.name;
  return '${split.name} · $dayName';
}
