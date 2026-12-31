# Changelog

All notable changes to ARETE are recorded here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
The project follows [Semantic Versioning](https://semver.org/) once releases begin.

## [Unreleased]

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
