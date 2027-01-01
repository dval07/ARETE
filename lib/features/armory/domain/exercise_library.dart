import 'exercise.dart';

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

const List<String> equipmentTypes = [
  'Barbell',
  'Dumbbell',
  'Cable',
  'Machine',
  'Bodyweight',
  'Other',
];

/// Exercises that ship with ARETE.
///
/// All movements are available offline. Instructions are short form cues.
const List<Exercise> presetExercises = [
  // Chest
  Exercise(
    id: 'ex-bench-press',
    name: 'Bench Press',
    muscleGroup: 'Chest',
    equipment: 'Barbell',
    instructions:
        'Lie flat with feet planted. Lower the bar to mid-chest, then press up '
        'in a slight arc. Keep shoulder blades tight.',
  ),
  Exercise(
    id: 'ex-incline-db-press',
    name: 'Incline Dumbbell Press',
    muscleGroup: 'Chest',
    equipment: 'Dumbbell',
    instructions:
        'Set the bench to a low incline. Press the dumbbells up and slightly '
        'in. Lower until you feel a stretch in the upper chest.',
  ),
  Exercise(
    id: 'ex-cable-fly',
    name: 'Cable Fly',
    muscleGroup: 'Chest',
    equipment: 'Cable',
    instructions:
        'Stand between the pulleys with a slight elbow bend. Bring the handles '
        'together in front of your chest. Squeeze, then return slowly.',
  ),
  Exercise(
    id: 'ex-push-up',
    name: 'Push-Up',
    muscleGroup: 'Chest',
    equipment: 'Bodyweight',
    instructions:
        'Keep a straight line from head to heels. Lower your chest near the '
        'floor, then press up without letting the hips sag.',
  ),
  // Back
  Exercise(
    id: 'ex-pull-up',
    name: 'Pull-Up',
    muscleGroup: 'Back',
    equipment: 'Bodyweight',
    instructions:
        'Hang from the bar with hands outside shoulder width. Pull your chest '
        'toward the bar, then lower with control.',
  ),
  Exercise(
    id: 'ex-lat-pulldown',
    name: 'Lat Pulldown',
    muscleGroup: 'Back',
    equipment: 'Cable',
    instructions:
        'Sit tall and hold the bar wide. Pull the bar to your upper chest. '
        'Keep the elbows down and back, then return slowly.',
  ),
  Exercise(
    id: 'ex-barbell-row',
    name: 'Barbell Row',
    muscleGroup: 'Back',
    equipment: 'Barbell',
    instructions:
        'Hinge until the torso is near 45 degrees. Pull the bar to your lower '
        'ribs and keep the back flat.',
  ),
  Exercise(
    id: 'ex-seated-cable-row',
    name: 'Seated Cable Row',
    muscleGroup: 'Back',
    equipment: 'Cable',
    instructions:
        'Sit with a tall spine and slight knee bend. Pull the handle to your '
        'stomach, squeeze the shoulder blades, then extend slowly.',
  ),
  Exercise(
    id: 'ex-deadlift',
    name: 'Deadlift',
    muscleGroup: 'Back',
    equipment: 'Barbell',
    instructions:
        'Stand over the bar with the bar close to your shins. Brace, push with '
        'the legs, and stand tall. Keep the bar close on the way down.',
  ),
  // Shoulders
  Exercise(
    id: 'ex-overhead-press',
    name: 'Overhead Press',
    muscleGroup: 'Shoulders',
    equipment: 'Barbell',
    instructions:
        'Hold the bar at shoulder height. Brace the core and press straight up '
        'until the arms lock. Lower to the shoulders.',
  ),
  Exercise(
    id: 'ex-lateral-raise',
    name: 'Lateral Raise',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    instructions:
        'Raise the dumbbells out to the sides to shoulder height. Use a slight '
        'elbow bend and lower slowly.',
  ),
  Exercise(
    id: 'ex-rear-delt-fly',
    name: 'Rear Delt Fly',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    instructions:
        'Hinge forward with a flat back. Raise the dumbbells out and back, '
        'leading with the elbows. Lower with control.',
  ),
  Exercise(
    id: 'ex-arnold-press',
    name: 'Arnold Press',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    instructions:
        'Start with palms toward you at shoulder height. Press up while '
        'rotating the palms outward. Reverse the path down.',
  ),
  // Biceps
  Exercise(
    id: 'ex-barbell-curl',
    name: 'Barbell Curl',
    muscleGroup: 'Biceps',
    equipment: 'Barbell',
    instructions:
        'Stand tall with elbows close to your sides. Curl the bar up without '
        'swinging. Lower until the arms are straight.',
  ),
  Exercise(
    id: 'ex-hammer-curl',
    name: 'Hammer Curl',
    muscleGroup: 'Biceps',
    equipment: 'Dumbbell',
    instructions:
        'Hold the dumbbells with palms facing in. Curl up and keep the elbows '
        'still. Lower slowly.',
  ),
  Exercise(
    id: 'ex-preacher-curl',
    name: 'Preacher Curl',
    muscleGroup: 'Biceps',
    equipment: 'Machine',
    instructions:
        'Rest the upper arms on the pad. Curl up without lifting the elbows. '
        'Lower until the arms are almost straight.',
  ),
  // Triceps
  Exercise(
    id: 'ex-tricep-pushdown',
    name: 'Tricep Pushdown',
    muscleGroup: 'Triceps',
    equipment: 'Cable',
    instructions:
        'Pin the elbows to your sides. Push the handle down until the arms are '
        'straight. Release slowly.',
  ),
  Exercise(
    id: 'ex-skull-crusher',
    name: 'Skull Crusher',
    muscleGroup: 'Triceps',
    equipment: 'Barbell',
    instructions:
        'Lie on a bench with the bar over your chest. Bend only at the elbows '
        'to lower the bar near your forehead. Press back up.',
  ),
  Exercise(
    id: 'ex-overhead-tricep-extension',
    name: 'Overhead Tricep Extension',
    muscleGroup: 'Triceps',
    equipment: 'Dumbbell',
    instructions:
        'Hold one dumbbell overhead with both hands. Lower it behind your head '
        'by bending the elbows. Extend back up.',
  ),
  Exercise(
    id: 'ex-dips',
    name: 'Dips',
    muscleGroup: 'Triceps',
    equipment: 'Bodyweight',
    instructions:
        'Support yourself on the bars. Lower until the upper arms are near '
        'parallel with the floor. Press up with control.',
  ),
  // Quads
  Exercise(
    id: 'ex-back-squat',
    name: 'Back Squat',
    muscleGroup: 'Quads',
    equipment: 'Barbell',
    instructions:
        'Rest the bar on your upper back. Brace and sit down between your feet. '
        'Push through the whole foot to stand.',
  ),
  Exercise(
    id: 'ex-leg-press',
    name: 'Leg Press',
    muscleGroup: 'Quads',
    equipment: 'Machine',
    instructions:
        'Plant your feet on the sled. Lower until the knees are near 90 '
        'degrees, then press without locking the knees hard.',
  ),
  Exercise(
    id: 'ex-bulgarian-split-squat',
    name: 'Bulgarian Split Squat',
    muscleGroup: 'Quads',
    equipment: 'Dumbbell',
    instructions:
        'Place the rear foot on a bench. Lower straight down on the front leg. '
        'Drive through the front foot to stand.',
  ),
  Exercise(
    id: 'ex-leg-extension',
    name: 'Leg Extension',
    muscleGroup: 'Quads',
    equipment: 'Machine',
    instructions:
        'Sit with the pad on your ankles. Extend the knees until the legs are '
        'straight. Squeeze, then lower slowly.',
  ),
  Exercise(
    id: 'ex-lunge',
    name: 'Lunge',
    muscleGroup: 'Quads',
    equipment: 'Dumbbell',
    instructions:
        'Step forward and lower until both knees are near 90 degrees. Push off '
        'the front foot to return.',
  ),
  // Hamstrings
  Exercise(
    id: 'ex-romanian-deadlift',
    name: 'Romanian Deadlift',
    muscleGroup: 'Hamstrings',
    equipment: 'Barbell',
    instructions:
        'Hold the bar in front of your thighs. Hinge back with soft knees until '
        'you feel a hamstring stretch. Stand tall.',
  ),
  Exercise(
    id: 'ex-leg-curl',
    name: 'Leg Curl',
    muscleGroup: 'Hamstrings',
    equipment: 'Machine',
    instructions:
        'Set the pad just above the heels. Curl the pad toward your glutes. '
        'Squeeze, then release slowly.',
  ),
  Exercise(
    id: 'ex-good-morning',
    name: 'Good Morning',
    muscleGroup: 'Hamstrings',
    equipment: 'Barbell',
    instructions:
        'Rest the bar on your upper back. Hinge at the hips with a flat back. '
        'Stop at a comfortable stretch, then stand.',
  ),
  // Glutes
  Exercise(
    id: 'ex-hip-thrust',
    name: 'Hip Thrust',
    muscleGroup: 'Glutes',
    equipment: 'Barbell',
    instructions:
        'Rest your upper back on a bench with the bar over your hips. Drive the '
        'hips up and squeeze the glutes. Lower with control.',
  ),
  Exercise(
    id: 'ex-glute-bridge',
    name: 'Glute Bridge',
    muscleGroup: 'Glutes',
    equipment: 'Bodyweight',
    instructions:
        'Lie on your back with knees bent. Press through the heels to lift the '
        'hips. Squeeze at the top, then lower.',
  ),
  Exercise(
    id: 'ex-cable-kickback',
    name: 'Cable Kickback',
    muscleGroup: 'Glutes',
    equipment: 'Cable',
    instructions:
        'Attach the strap at the ankle and face the machine. Kick the leg back '
        'without arching the lower back. Return slowly.',
  ),
  // Calves
  Exercise(
    id: 'ex-standing-calf-raise',
    name: 'Standing Calf Raise',
    muscleGroup: 'Calves',
    equipment: 'Machine',
    instructions:
        'Stand with the balls of your feet on the platform. Rise onto the toes '
        'as high as you can, pause, then lower slowly.',
  ),
  Exercise(
    id: 'ex-seated-calf-raise',
    name: 'Seated Calf Raise',
    muscleGroup: 'Calves',
    equipment: 'Machine',
    instructions:
        'Sit with the pad on your knees. Press through the toes to lift the '
        'heels. Pause at the top, then lower slowly.',
  ),
  // Core
  Exercise(
    id: 'ex-plank',
    name: 'Plank',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions:
        'Support yourself on your forearms and toes. Keep the body in a '
        'straight line and brace the core. Hold for time.',
  ),
  Exercise(
    id: 'ex-hanging-leg-raise',
    name: 'Hanging Leg Raise',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions:
        'Hang from a bar with straight arms. Lift the legs until they are near '
        'hip height. Lower slowly without swinging.',
  ),
  Exercise(
    id: 'ex-cable-crunch',
    name: 'Cable Crunch',
    muscleGroup: 'Core',
    equipment: 'Cable',
    instructions:
        'Kneel below the pulley and hold the rope near your head. Crunch down '
        'by rounding the spine. Return with control.',
  ),
  Exercise(
    id: 'ex-russian-twist',
    name: 'Russian Twist',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions:
        'Sit with knees bent and lean back slightly. Rotate the torso from side '
        'to side. Keep the chest tall.',
  ),
  // Cardio
  Exercise(
    id: 'ex-treadmill-run',
    name: 'Treadmill Run',
    muscleGroup: 'Cardio',
    equipment: 'Machine',
    instructions:
        'Start at a walk and build to your target pace. Run tall with relaxed '
        'shoulders. Cool down at the end.',
  ),
  Exercise(
    id: 'ex-rowing-machine',
    name: 'Rowing Machine',
    muscleGroup: 'Cardio',
    equipment: 'Machine',
    instructions:
        'Drive with the legs, then lean back and pull the handle to the ribs. '
        'Return in reverse order: arms, torso, legs.',
  ),
  Exercise(
    id: 'ex-jump-rope',
    name: 'Jump Rope',
    muscleGroup: 'Cardio',
    equipment: 'Other',
    instructions:
        'Turn the rope with the wrists and jump just high enough to clear it. '
        'Stay light on the balls of your feet.',
  ),
  Exercise(
    id: 'ex-stair-climber',
    name: 'Stair Climber',
    muscleGroup: 'Cardio',
    equipment: 'Machine',
    instructions:
        'Stand tall and hold the rails lightly. Step at a steady pace and keep '
        'the full foot on each step.',
  ),
];

/// Filters the exercise list for the library and picker.
List<Exercise> filterExercises(
  List<Exercise> exercises, {
  String query = '',
  String muscleGroup = 'All',
  String equipment = 'All',
  bool favouritesOnly = false,
  Set<String> favouriteIds = const {},
}) {
  final needle = query.trim().toLowerCase();
  return exercises.where((exercise) {
    final matchesMuscle =
        muscleGroup == 'All' || exercise.muscleGroup == muscleGroup;
    final matchesEquipment =
        equipment == 'All' || exercise.equipment == equipment;
    final matchesFavourite =
        !favouritesOnly || favouriteIds.contains(exercise.id);
    final matchesQuery =
        needle.isEmpty ||
        exercise.name.toLowerCase().contains(needle) ||
        exercise.muscleGroup.toLowerCase().contains(needle);
    return matchesMuscle &&
        matchesEquipment &&
        matchesFavourite &&
        matchesQuery;
  }).toList();
}
