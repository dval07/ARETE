# ARETE Architecture

This document records the current architecture and the decisions behind it. It describes Milestones 01 and 02 and Development Loop 02 (Ascension) as built, and marks later parts as planned.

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
      arete_typography.dart  Pixelify Sans display and Inter body text styles
      arete_theme.dart       Dark Material 3 ThemeData
  core/
    providers.dart           sharedPreferencesProvider override point
    utils/ids.dart           Device-side ID generator
    widgets/
      arete_brand_header.dart
      arete_emblem.dart      Code-drawn coin and laurel emblem
      ornamental_divider.dart
      arete_page.dart        Shared header, empty-state card, tagline
      pixel_art.dart         Nearest-neighbour asset image widget
  features/
    onboarding/
      domain/                UserProfile model
      application/           profileProvider (load, first-run gate, save)
      presentation/          Three-step onboarding screen
    armory/
      domain/                Exercise model, 41 presets, filter helper
      data/                  Custom exercises, favourites, recent list
      application/           exerciseLibraryProvider
      presentation/          Armory library, picker, details, custom dialog
    arena/
      domain/                Splits, Routine, ActiveWorkout, LastPerformance
      data/                  Routines, active session, last performance
      application/           Routines, active workout, rest timer providers
      presentation/          Arena, routine editor, active workout, split picker
    ascension/
      domain/                Epley 1RM, lift standards, scores, ranks, records
      data/                  Assessment, strength records, rank history
      application/           ascensionProvider and rank progression
      presentation/          Ascension screen, assessment editor, widgets
    pantheon/presentation/   Rank card and Ascension entry point
    chronicles/presentation/
    legacy/presentation/
  prototype/                 Old local-only workout planner (reference)
assets/fonts/                Pixelify Sans, Inter, and their OFL licence files
assets/images/pixel_art/     Emblems, scenes, achievements, empty states
tool/pixel_art/              Scripts that draw or process pixel-art assets
supabase/migrations/         Staged SQL and RLS (not applied yet)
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

Local data is JSON in `shared_preferences` under `arete.*` keys. Repository classes in each feature own the keys, and Riverpod controllers own the in-memory state. Screens do not read preferences directly. Ascension added new keys and left all Milestone 02 keys unchanged, so existing routines, active workouts, and last performance keep working.

Development Loop 02 also staged `supabase/migrations/20270101000000_ascension.sql` with four tables, indexes, and Row Level Security. No Supabase client or key is in the app yet, and the migration is not applied because no Supabase project is linked. When Milestone 07 adds sync, the migration will be applied and the app will call Supabase. The staged tables do not store current rank or score: those are derived from records and `AscensionConfig`.

Planned sync rules for Milestone 07:

- Generate record IDs on the device so an offline session has a stable identity.
- Give every syncable row `created_at`, `updated_at`, and a deletion marker.
- Upsert by ID, so a retried upload does not create a duplicate.
- Keep access tokens and sync state outside widget state.
- Keep privileged operations in Supabase Edge Functions.

None of the database or sync code exists yet.

### ADR-005: Bundled fonts, drawn ornaments, pixel art

Pixelify Sans (display) and Inter (body) are bundled as variable font files with their OFL licence files. The app does not fetch fonts at runtime. Ornaments are drawn with `CustomPainter`. Pixel-art emblems, scenes, achievements, and empty states are bundled in `assets/images/pixel_art/` and shown through `PixelArt` with `FilterQuality.none`. This keeps the app fully offline and keeps the visual identity consistent.

### ADR-006: Keep the prototype isolated

The first local-only planner is in `lib/prototype/`. It uses the old `shared_preferences` JSON storage and its own `PlannerStore`. ARETE does not import it. Milestone 02 moved the useful exercise, split, routine, and logging ideas into Armory and Arena with the new architecture. The prototype tests remain in `test/prototype/` until the folder is deleted in a later cleanup.

### ADR-007: Onboarding gate at the app root

`AreteApp` watches `profileProvider`. While the profile loads it shows a small startup screen. When no profile exists it shows onboarding. When a profile exists it shows the GoRouter app. This keeps first-run logic out of the router and avoids fake data in the shell.

### ADR-008: Session persistence and rest timer

The active workout is saved on every change, and the rest timer runs in its own provider that is disposed when the workout screen closes. This keeps a sudden app close from losing logged sets without keeping a timer alive in the background.

### ADR-009: Derived ranks from strength records

ASCENSION stores an assessment, strength records, and rank events. Current rank and current score are always recalculated by `AscensionSummary` from the records, body weight, and `AscensionConfig`; they are never stored. Scores compare estimated one-rep max with body weight, using the Epley formula and provisional lift ratios. The formulas are documented as a game mechanic, not an official classification.

Only completed working sets with 1–12 reps and 1–500 kg count, and only for the five benchmark lifts. The finish dialog previews new strength records before saving, and records can be edited or deleted on the Ascension screen. This guards against accidental promotions and lets users correct mistakes. Rank thresholds live in `AscensionConfig.defaultThresholds` for easy retuning.

### ADR-010: Design document is the source of truth

`docs/DESIGN_SYSTEM.md` records the fixed design rules and separates them from open `[USER DECISION REQUIRED]` choices. A design change updates the code and the document in the same commit. Pixel-art provenance is recorded there and in `assets/images/pixel_art/README.md`.

### ADR-011: Pixel-art pipeline

Rank emblems, scenes, achievement symbols, and empty states are generated by two scripts in `tool/pixel_art/`. Three emblems come from AI image generation, cropped and keyed onto transparency; the rest are drawn procedurally with the shared ARETE palette, logical grid, 1 px outline, and x2 nearest-neighbour export. The Flutter widget uses `Image.asset` with `FilterQuality.none`.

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

## Database tables

Staged in `supabase/migrations/20270101000000_ascension.sql` (not applied yet):

`strength_assessments`, `strength_assessment_lifts`, `strength_records`, `rank_history`. Each has a primary key, `user_id` referencing `auth.users`, timestamps, indexes, and Row Level Security limited to `auth.uid() = user_id`. Estimated one-rep max is a stored generated column. Current rank and score are not stored.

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
- Design choices listed as `[USER DECISION REQUIRED]` in `docs/DESIGN_SYSTEM.md`.
- Final local database schema and sync conflict policy (Milestone 03 and 07).
- AI provider and function contract (Milestone 06).
- Social privacy model (Milestone 07).
