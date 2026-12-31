import 'package:material_ui/material_ui.dart';

import 'screens/workout_list_screen.dart';
import 'services/storage.dart';
import 'state/planner_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PlannerStore(Storage());
  await store.load();
  runApp(WorkoutPlannerApp(store: store));
}

class WorkoutPlannerApp extends StatelessWidget {
  final PlannerStore store;

  const WorkoutPlannerApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: WorkoutListScreen(store: store),
    );
  }
}
