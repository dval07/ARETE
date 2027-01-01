import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/arena/domain/routine.dart';
import '../features/arena/presentation/active_workout_screen.dart';
import '../features/arena/presentation/arena_screen.dart';
import '../features/arena/presentation/routine_editor_screen.dart';
import '../features/ascension/domain/ascension_summary.dart';
import '../features/ascension/presentation/ascension_screen.dart';
import '../features/ascension/presentation/strength_assessment_screen.dart';
import '../features/armory/presentation/armory_screen.dart';
import '../features/chronicles/presentation/chronicles_screen.dart';
import '../features/legacy/presentation/legacy_screen.dart';
import '../features/pantheon/presentation/pantheon_screen.dart';
import 'navigation/arete_shell.dart';

/// Route paths for the five primary ARETE sections.
abstract final class AreteRoutes {
  static const String pantheon = '/pantheon';
  static const String arena = '/arena';
  static const String armory = '/armory';
  static const String chronicles = '/chronicles';
  static const String legacy = '/legacy';

  /// Full-screen route above the shell for creating or editing a routine.
  static const String routineEditor = '/arena/routine';

  /// Full-screen route above the shell for the active workout.
  static const String activeWorkout = '/arena/workout';

  /// Full-screen rank progression screen for ASCENSION.
  static const String ascension = '/ascension';

  /// Full-screen editor for the strength assessment.
  static const String ascensionAssessment = '/ascension/assessment';
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final router = createAreteRouter();
  ref.onDispose(router.dispose);
  return router;
});

/// Builds the app router. Tests can pass a different starting location.
GoRouter createAreteRouter({String initialLocation = AreteRoutes.pantheon}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      if (state.uri.path == '/') {
        return AreteRoutes.pantheon;
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AreteShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AreteRoutes.pantheon,
                builder: (_, _) => const PantheonScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AreteRoutes.arena,
                builder: (_, _) => const ArenaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AreteRoutes.armory,
                builder: (_, _) => const ArmoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AreteRoutes.chronicles,
                builder: (_, _) => const ChroniclesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AreteRoutes.legacy,
                builder: (_, _) => const LegacyScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AreteRoutes.routineEditor,
        builder: (_, state) =>
            RoutineEditorScreen(routine: state.extra as Routine?),
      ),
      GoRoute(
        path: AreteRoutes.activeWorkout,
        builder: (_, _) => const ActiveWorkoutScreen(),
      ),
      GoRoute(
        path: AreteRoutes.ascension,
        builder: (_, state) => AscensionScreen(
          promotion: state.extra is RankPromotion
              ? state.extra as RankPromotion
              : null,
        ),
      ),
      GoRoute(
        path: AreteRoutes.ascensionAssessment,
        builder: (_, _) => const StrengthAssessmentScreen(),
      ),
    ],
  );
}
