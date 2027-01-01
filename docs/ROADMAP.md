# ARETE Development Roadmap

ARETE is built one milestone at a time. A milestone is complete only when its features work and its checks pass. Do not build several milestones at the same time.

Current version: `0.3.0+3` (pre-release).

## Status

| Milestone | Name | Status |
| --- | --- | --- |
| 01 | Foundation | Complete |
| 02 | First Blood | Complete |
| Loop 02 | Ascension: ranks, design system, visual identity | Complete |
| 03 | Memory | Next |
| 04 | Progression | Planned |
| 05 | Ascension (achievements, trials, Pantheon data) | Planned, partly delivered early in Loop 02 |
| 06 | The Oracle | Planned |
| 07 | The Empire | Planned |
| 08 | Release | Planned |

## Milestone 01 - Foundation (complete)

Built:

- Flutter project and feature-first structure.
- Riverpod at the app root and a router provider.
- GoRouter with a `StatefulShellRoute` and a persistent custom bottom bar.
- Five primary sections: Pantheon, Arena, Armory, Chronicles, Legacy.
- ARETE dark Material 3 theme with brand colours, bundled Cinzel and Inter fonts, spacing and radius tokens, gradients, emblem, and divider.
- Honest placeholder screens that name the next milestone. No fake data.
- Tests for theme roles and tokens, navigation, small-phone layout, root redirect, and the old prototype flow.
- README, MIT licence, contributing guide, changelog, architecture, design system, roadmap, environment example, issue templates, pull request template, and CI workflow.
- CI runs `flutter analyze`, `flutter test`, builds a debug APK, and uploads it as an artifact.
- Old local-only planner kept in `lib/prototype/` as a reference.

Decisions:

- Dart package name: `arete`.
- Android application ID: still `com.example.workout_planner` until a permanent ID is chosen.
- Licence: MIT, copyright ARETE contributors.
- Repository: `https://github.com/dval07/arete` (to be published).

Outstanding before a public release:

- Choose and set the permanent Android application ID.
- Add release signing, store assets, app icon, and splash screen (Milestone 08).
- Run the app on a real device or emulator for a visual review. The authoring VM had no Android SDK.

## Milestone 02 - First Blood (complete)

Built:

- Local-first onboarding with name, age, height, weight, experience, goal, days per week, equipment access, split, exercises to avoid, and notes. The profile is saved on the device and offered once on first launch.
- Armory exercise library: 41 built-in exercises with target muscle, equipment, and form cues. Search, muscle-group and equipment filters, favourites, recent exercises, and custom exercises.
- Arena routines with training split and day, planned sets and reps, edit and delete.
- Active workout logger: exercises, muscles, instructions, last performance, warm-up and working sets, weight, reps, RPE, supersets, rest timer with extra time and skip, add exercises mid-session, finish, and discard.
- Local session persistence after every change, with a resume card on Arena after an app restart. Finishing saves the best working set per exercise as last performance.
- Tests for the domain models, onboarding, library, routines, active workout, rest timer, recovery, and the prototype.
- Version bumped to `0.2.0+2`.

Decisions:

- Local data for this milestone uses `shared_preferences` JSON under `arete.*` keys through repository classes. Drift replaces this storage in Milestone 03 without changing screens.
- The old prototype in `lib/prototype/` stays untouched as a reference and is not imported by the app.

Not in this milestone: cloud sync, full analytics, XP and ranks, AI.

Outstanding after Milestone 02:

- Run the new screens on a real device or emulator. The authoring VM used a web build only.

## Development Loop 02 - Ascension (complete)

Built:

- Strength assessment as the optional fourth onboarding step: bench press, back squat, deadlift, overhead press, and barbell row with weight, reps, optional verified personal record flag, and skip. New users can start with no lifts as Mortal.
- ASCENSION domain: Epley one-rep max estimate (`weight × (1 + reps / 30)`, with a single rep returning the weight itself), body-weight-relative lift scores, weighted overall strength score, and eight ranks from Mortal to Titan.
- Provisional scoring documented as a game mechanic, not an official classification. Thresholds and lift standards live in `AscensionConfig` and `LiftStandard`, so they can be retuned later.
- Rank progression from finished workouts and manual records. Only valid completed working sets (1–12 reps, 1–500 kg, not warm-up) count. The finish dialog lists new strength records before saving. Records can be edited or deleted, and rank is recalculated.
- Ascension screen with current rank, score, progress to next rank, strongest lifts, areas to improve, recent improvements, rank path, rank history, lift records, and empty state.
- Rank-up celebration dialog with pixel-art emblem and reduced-motion support. Pantheon shows the current rank card and opens Ascension.
- Local persistence under new `arete.*` keys, with Milestone 02 keys unchanged. No derived rank or score is stored.
- Staged Supabase migration `supabase/migrations/20270101000000_ascension.sql` with four tables, indexes, and Row Level Security. Not applied: no Supabase project is linked yet.
- `docs/DESIGN_SYSTEM.md` rewritten to record the fixed design rules and the `[USER DECISION REQUIRED]` items. Typography changed to Pixelify Sans display and Inter body with tabular figures. Button, input, chip, and progress theme styles added.
- Original pixel-art set in `assets/images/pixel_art/`: eight rank emblems (three AI-generated and processed, five drawn procedurally), temple and arena scenes, three achievement symbols, and four empty-state illustrations. Provenance is in the asset README and design document.
- Tests for Epley estimates, invalid entries, strength scoring, rank assignment and hierarchy, rank progression and correction, workout strength filtering, old data compatibility, onboarding with and without lifts, Pantheon rank card, Ascension screen, and rank-up celebration.
- Version bumped to `0.3.0+3`.

Decisions:

- Rank and score are always derived from records and `AscensionConfig`; only records and rank events are persisted.
- The finish dialog lists new strength records before they are saved, so an accidental entry does not silently promote the user.
- Training experience is not part of the score. It is self-reported and should not inflate physical strength.
- No Supabase client is added yet. The SQL migration is staged until Milestone 07 links a project.

Open decisions for the owner:

- Answers to the twelve design decision blocks in `docs/DESIGN_SYSTEM.md` (heading and body fonts, decoration level, emblem consistency, illustration coverage, animation intensity, textures, Greek versus Roman lean, semantic colours).
- Regenerate the five hand-drawn rank emblems with AI for consistency, or keep the mix.

## Milestone 03 - Memory

- Drift local database with migrations.
- Set logging, workout history, previous performance.
- Reliable offline persistence and session recovery.
- Repository and unit tests for local data.

## Milestone 04 - Progression

- Personal records and estimated one-rep max with documented formulas.
- Exercise strength scores and progression.
- FL Chart analytics for 7, 30, 90 days and all time.
- Weekly and monthly volume, frequency, muscle-group distribution, body weight, and measurements.

## Milestone 05 - Ascension

- XP and levels based on real training effort.
- Eight ranks from Mortal to Titan, with emblems and descriptions (delivered early in Development Loop 02; achievements and trials remain here).
- Divine Deeds achievements, daily trials, weekly challenges, streaks, and milestone celebrations.
- Pantheon dashboard and Legacy profile filled with real data.

## Milestone 06 - The Oracle

- AI workout generation through Supabase Edge Functions.
- Progressive overload suggestions and stalled-lift detection.
- Recovery and equipment-substitute suggestions.
- Clear "suggestion, not medical advice" language. No AI keys in the app.

## Milestone 07 - The Empire

- Supabase authentication and optional account linking.
- PostgreSQL schema with migrations, indexes, constraints, and Row Level Security.
- Cloud sync with device-generated IDs and no duplicate sessions.
- Profiles, friends, followers, shared summaries, leaderboards, challenges, and privacy controls.
- No mock social data.

## Milestone 08 - Release

- Bug fixes, performance, and UI polish.
- Full unit, widget, and integration test pass.
- Android release signing, AAB build, app icon, store listing, and privacy policy.
- Public GitHub release.

## How to update this document

At the end of each milestone:

1. Move the milestone to complete and list what was actually built.
2. Record decisions and known limits.
3. Set the next milestone and its scope.
4. Update `README.md` and `CHANGELOG.md`.
