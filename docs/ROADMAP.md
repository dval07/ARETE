# ARETE Development Roadmap

ARETE is built one milestone at a time. A milestone is complete only when its features work and its checks pass. Do not build several milestones at the same time.

Current version: `0.1.0+1` (pre-release).

## Status

| Milestone | Name | Status |
| --- | --- | --- |
| 01 | Foundation | Complete |
| 02 | First Blood | Next |
| 03 | Memory | Planned |
| 04 | Progression | Planned |
| 05 | Ascension | Planned |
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
- Create the GitHub repository and push the first commits.
- Add release signing, store assets, app icon, and splash screen (Milestone 08).
- Run the app on a real device or emulator for a visual review. The authoring VM had no Android SDK.

## Milestone 02 - First Blood (next)

Scope:

- Local-first onboarding: name, age, height, body weight, experience, goal, frequency, equipment, split, preferences, and exercises to avoid.
- Exercise library with search, muscle-group and equipment filters, favourites, recent exercises, and custom exercises.
- Custom routines and training splits.
- Active workout screen: exercises, target muscles, instructions, previous performance, sets, reps, weight, RPE, warm-up and working sets, supersets, and a rest timer.
- Move useful parts of the prototype into the new architecture.
- Local persistence for the current session so a sudden app close does not lose data.

Not in this milestone: cloud sync, full analytics, XP and ranks, AI.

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
- Eight ranks from Mortal to Titan, with emblems and descriptions.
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
