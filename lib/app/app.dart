import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/arete_theme.dart';

class AreteApp extends ConsumerWidget {
  const AreteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'ARETE',
      debugShowCheckedModeBanner: false,
      theme: AreteTheme.dark(),
      routerConfig: router,
    );
  }
}
