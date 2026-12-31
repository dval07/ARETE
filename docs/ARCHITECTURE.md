# ARETE Architecture

This document records the current architecture and the decisions behind it. It describes Milestone 01 as built, and marks later parts as planned.

## Goals

ARETE must be:

- **Local-first.** Core workout tracking must work without an account or a network.
- **Fast in the gym.** Logging a set must take very few taps.
- **Clear to contribute to.** A new Flutter developer should find a feature in one place.
- **Safe by default.** Secrets stay off the client. Cloud rows are protected by Row Level Security.
- **Honest about progress.** A milestone is complete only when its behaviour is built and tested.

## Current structure

```text
lib/
  main.dart                  ProviderScope and the AreteApp entry point
  app/
    app.dart                 MaterialApp.router with the ARETE theme
    router.dart              Route paths, GoRouter provider, shell branches
    navigation/
      arete_shell.dart       Scaffold frame around the five branches
      arete_bottom_bar.dart  Custom bottom bar and destination list
    theme/
      arete_colors.dart      Five core colours and derived tints
      arete_tokens.dart      Spacing, radius, gradient, and motion tokens
      arete_typography.dart  Cinzel and Inter text styles
      arete_theme.dart       Dark Material 3 ThemeData
  core/
    widgets/
      arete_emblem.dart      Code-drawn coin and laurel emblem
      ornamental_divider.dart
      arete_page.dart        Shared header, empty-state card, tagline
  features/
    pantheon/presentation/
    arena/presentation/
    armory/presentation/
    chronicles/presentation/
    legacy/presentation/
  prototype/                 Old local-only workout planner (reference)
assets/fonts/                Cinzel, Inter, and their OFL licence files
docs/                        Architecture, design system, roadmap
```

Each feature starts with `presentation/`. When a feature gains real behaviour, it adds `domain/` for rules and models, and `data/` for repositories and local or remote sources. Do not create empty layer folders before they are needed.

## Decisions

### ADR-001: Feature-first layout

Screens, state, and data for one product area live together under `features/<name>/`. Shared visual pieces live in `core/widgets/` and `app/`. This keeps a feature easy to find and remove.

### ADR-002: Riverpod for state and dependencies

`ProviderScope` wraps the app in `lib/main.dart`. Shared objects are exposed through providers. `goRouterProvider` owns the router and disposes it. Screens read state through `ConsumerWidget` or `ConsumerStatefulWidget` when they need it.

Riverpod was chosen over a global singleton or `setState` alone because later features need shared workout state, database streams, and test overrides.

### ADR-003: GoRouter with a stateful shell

The five primary sections are branches of one `StatefulShellRoute.indexedStack`. This gives ARETE:

- One persistent bottom bar.
- One route path per section.
- Preserved screen state when a user changes tabs.
- A place for detail routes that later open above the shell.

The root path `/` redirects to `/pantheon`.

The destination list in `arete_bottom_bar.dart` and the branch list in `router.dart` must stay in the same order.

### ADR-004: Local-first, cloud later

Milestone 03 will add a local SQLite database with Drift. The local database will be the source of truth for the device. Screens will read from local data. Cloud sync will be a background process, not a requirement for logging a workout.

Planned sync rules for Milestone 07:

- Generate record IDs on the device so an offline session has a stable identity.
- Give every syncable row `created_at`, `updated_at`, and a deletion marker.
- Upsert by ID, so a retried upload does not create a duplicate.
- Keep access tokens and sync state outside widget state.
- Keep privileged operations in Supabase Edge Functions.

None of the database or sync code exists yet.

### ADR-005: Bundled fonts, drawn ornaments

Cinzel and Inter are bundled as variable font files with their OFL licence files. The app does not fetch fonts at runtime. Ornaments are drawn with `CustomPainter`. This keeps the app fully offline and keeps the visual identity consistent.

### ADR-006: Keep the prototype isolated

The first local-only planner is in `lib/prototype/`. It uses the old `shared_preferences` JSON storage and its own `PlannerStore`. ARETE does not import it yet. Milestone 02 will move the useful exercise and routine ideas into Armory and Arena with the new architecture. The prototype tests remain in `test/prototype/`.

## Planned backend boundary

The Flutter client may hold:

- The Supabase project URL.
- The Supabase publishable key, with Row Level Security enabled on every exposed table.

The Flutter client must never hold:

- A Supabase service-role or secret key.
- AI provider API keys.
- Database passwords.
- Signing secrets.

The Oracle (Milestone 06) will call a Supabase Edge Function. The function holds the AI provider key, checks the user, builds the prompt, and returns a structured suggestion. The app shows that output as a suggestion, not medical advice.

## Planned database tables

Milestone 07 will add migrations for:

`profiles`, `exercises`, `custom_exercises`, `workout_routines`, `routine_exercises`, `workout_sessions`, `workout_sets`, `personal_records`, `user_statistics`, `achievements`, `user_achievements`, `challenges`, `user_challenges`, and `friendships`.

Each table will have a primary key, foreign keys where needed, timestamps, useful indexes, and Row Level Security where it holds user data. Exercises that ship with the app will be readable by all users and writable only by admins. User rows will be limited to their owner, with separate policies for shared or social data.

## Quality gates

Every milestone must pass:

```bash
flutter analyze
flutter test
```

Android changes must also build a debug APK. CI does this on every push and pull request. Release signing, store assets, and release builds belong to Milestone 08.

## Open decisions

- Permanent Android application ID and store identity. The current ID is `com.example.workout_planner`.
- Final local database schema and sync conflict policy (Milestone 03 and 07).
- AI provider and function contract (Milestone 06).
- Social privacy model (Milestone 07).
