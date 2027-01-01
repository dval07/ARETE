import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/onboarding/application/profile_controller.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import 'router.dart';
import 'theme/arete_theme.dart';

class AreteApp extends ConsumerWidget {
  const AreteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final theme = AreteTheme.dark();

    return profileAsync.when(
      loading: () => MaterialApp(
        title: 'ARETE',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: const _StartupScreen(),
      ),
      error: (_, _) => MaterialApp(
        title: 'ARETE',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: _StartupScreen(
          message: 'ARETE could not load your local data.',
          onRetry: () => ref.invalidate(profileProvider),
        ),
      ),
      data: (profile) {
        if (profile == null) {
          return MaterialApp(
            title: 'ARETE',
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: const OnboardingScreen(),
          );
        }
        final router = ref.watch(goRouterProvider);
        return MaterialApp.router(
          title: 'ARETE',
          debugShowCheckedModeBanner: false,
          theme: theme,
          routerConfig: router,
        );
      },
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen({this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: message == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    if (onRetry != null)
                      OutlinedButton(
                        onPressed: onRetry,
                        child: const Text('Try again'),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
