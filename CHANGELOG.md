# Changelog

All notable changes to ARETE are recorded here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
The project follows [Semantic Versioning](https://semver.org/) once releases begin.

## [Unreleased]

## [0.3.0] - 2027-01-01

### Added

- ASCENSION strength ranking: eight ranks from Mortal to Titan, each with a description, emblem, accent colour, and score threshold.
- Epley one-rep max estimate (`weight × (1 + reps / 30)`, single rep returns the weight) with validation for weight and rep limits.
- Body-weight-relative lift scores for bench press, back squat, deadlift, overhead press, and barbell row, plus a weighted overall 0–100 strength score. Scoring is configurable through `AscensionConfig`.
- Optional strength assessment as the fourth onboarding step, with self-reported weight, reps, optional verified PR flag, and skip. New users start as Mortal.
- Ascension screen with current rank, score, progress to the next rank, strongest lifts, weak areas, recent improvements, rank path, rank history, and editable lift records.
- Rank promotion from finished workouts and manual records, with validation, invalid-entry filtering, a new-record preview in the finish dialog, record editing and deletion, and a rank-up celebration dialog.
- Pantheon rank card with the current emblem, score, progress bar, and an entry point to Ascension. Temple scene in the Pantheon header and arena scene in the Arena header.
- Row Level Security migration for Ascension in `supabase/migrations/20270101000000_ascension.sql` (staged, not applied).
- Original pixel-art set in `assets/images/pixel_art/`: eight rank emblems, two scenes, three achievement symbols, four empty-state illustrations, a provenance README, and generation scripts in `tool/pixel_art/`.
- Tests for Epley estimates, strength scoring, rank assignment and hierarchy, progression, correction, invalid entries, workout record filtering, old data compatibility, onboarding with and without lifts, Pantheon rank card, Ascension screen, and the rank-up celebration.

### Changed

- Replaced the Cinzel display font with bundled Pixelify Sans. Inter stays as the body and data font and now uses tabular figures.
- Added theme styles for buttons, inputs, chips, and progress indicators.
- Rewrote `docs/DESIGN_SYSTEM.md` to record fixed rules, pixel-art rules and provenance, and open design decisions marked `[USER DECISION REQUIRED]`.
- Wordmark in the brand header uses the display font.
- Bumped version to `0.3.0+3`.
- Updated README, architecture, and roadmap documents.

## [0.2.0] - 2027-01-01

### Added

- Local-only onboarding with name, age, height, weight, experience, goal, days per week, equipment access, split, exercises to avoid, and notes. Shown once on first launch and saved on the device.
- Armory exercise library: 41 built-in exercises with target muscle, equipment, and form cues; search; muscle-group and equipment filters; favourites; recent exercises; details sheet; and custom exercises.
- Arena routines with training split, day, planned sets and reps, edit, and delete.
- Active workout logger with warm-up and working sets, weight, reps, RPE, supersets, rest timer with `+15s` and skip, previous performance, adding exercises during a session, finish, and discard.
- Session recovery: the active workout is saved after every change and shown as a resume card in Arena after an app restart.
- Last performance per exercise, saved from the best completed working set when a workout finishes.
- Tests for domain models, onboarding, exercise library, routines, active workout, rest timer, session recovery, navigation, theme, and the prototype.

### Changed

- The app root now watches the local profile and opens onboarding on first launch.
- Moved the useful exercise, split, routine, and logging ideas from the prototype into the new feature-first architecture. The prototype stays as a reference only.
- Bumped version to `0.2.0+2`.

## [0.1.0] - 2026-12-31

### Added

- The first local-only workout planner prototype: workout list, workout editor, exercise picker, split picker, custom exercises, and JSON storage with `shared_preferences`.
- The ARETE design system: Obsidian, Gold, Marble, Bronze, and Crimson colour roles; bundled Cinzel and Inter fonts; spacing, radius, gradient, and motion tokens; code-drawn emblem and divider.
- The app shell with five primary tabs: Pantheon, Arena, Armory, Chronicles, and Legacy.
- Riverpod at the app root and a provider for the GoRouter instance.
- GoRouter `StatefulShellRoute` with a persistent custom bottom navigation bar and a root redirect to Pantheon.
- Honest placeholder screens that state the milestone for each section and show no fake data.
- Unit and widget tests for theme tokens, colour roles, navigation, small-phone layout, root redirect, and the old prototype flow.
- Open-source project documents: README, MIT licence, contributing guide, changelog, environment example, architecture, design system, and roadmap.
- GitHub issue templates, pull request template, and a CI workflow that runs analysis, tests, and a debug APK build.
- Bundled font licence files for Cinzel and Inter under the SIL Open Font License.

### Changed

- Renamed the Dart package from `workout_planner` to `arete` and the visible app label to ARETE.
- Moved the local-only planner into `lib/prototype/` as a reference for Milestone 02.
- Kept the Android application ID as `com.example.workout_planner` until a permanent ID is chosen.
