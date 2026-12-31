# ARETE

**THE PURSUIT OF EXCELLENCE.**

ARETE is a premium, open-source strength training and fitness tracker for Android. It combines serious workout tracking, strength progression, performance analytics, and a competitive rank system inspired by ancient Greek and Roman ideas of excellence.

> **BECOME MORE THAN YOU WERE.**

## Project status

ARETE is in early development. **Milestone 01 - Foundation is complete.** The app has its visual language, five-tab navigation shell, and project infrastructure. It does **not** track workouts yet.

| Area | Status |
| --- | --- |
| Local-only workout planner prototype | Kept as a reference in `lib/prototype/` |
| Milestone 01 - Foundation | Complete: design system, navigation, Riverpod, GoRouter, docs, CI |
| Milestone 02 - First Blood | Next: onboarding, exercise library, routines, active workout |
| Milestones 03-08 | Planned |

### What works now

- ARETE launches with five primary tabs: Pantheon, Arena, Armory, Chronicles, and Legacy.
- The bottom bar keeps its state and uses GoRouter branches.
- The dark design system applies the ARETE colours, Cinzel and Inter fonts, spacing tokens, and code-drawn ornaments.
- `flutter analyze` and the test suite cover the theme, routing, navigation, and the old prototype.
- GitHub Actions runs analysis, tests, and a debug APK build.

### Not built yet

Onboarding and accounts, workout logging, the exercise database, the local Drift database, charts, XP and ranks, The Oracle AI coach, and Supabase sync. The five tabs show honest empty states with the milestone that will fill them.

The old prototype is not reachable from ARETE navigation. It stays as a working reference until its useful parts move into Arena and Armory in Milestone 02.

## Design identity

| Token | Colour |
| --- | --- |
| Obsidian Black | `#171512` |
| Imperial Gold | `#C5A15C` |
| Marble Ivory | `#E7DFCE` |
| Dark Bronze | `#51432D` |
| War Crimson | `#682D2A` |

Cinzel is used for display headings. Inter is used for functional text. Both fonts are bundled under the SIL Open Font License; licence files are in `assets/fonts/`.

Read [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) for colour roles, type, spacing, motion, and accessibility rules.

## Architecture

ARETE uses a feature-first layout, Riverpod for state, GoRouter for navigation, and Material 3 with a custom ARETE theme.

```text
lib/
  main.dart                 App entry point and ProviderScope
  app/                      App widget, router, shell, and design system
  core/widgets/             Shared ARETE widgets and ornaments
  features/                 One folder per primary section
  prototype/                Old local-only planner, kept as reference
```

Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for decisions and planned data flow.

## Getting started

### Requirements

- Flutter 3.50.3 stable or newer, with Dart 3.14.3 or newer.
- JDK 17 or newer.
- Android Studio with Android SDK Platform 36, Build-Tools, Command-line Tools, and Platform-Tools.
- An Android phone with USB debugging, or an Android emulator.
- Git.

Follow the [Flutter Android setup guide](https://docs.flutter.dev/platform-integration/android/setup) if `flutter doctor -v` shows Android toolchain problems.

### Run locally

```bash
git clone https://github.com/dval07/arete.git
cd arete
flutter pub get
flutter run
```

### Build an APK

```bash
flutter build apk --release
```

The APK is written to:

```text
build/app/outputs/flutter-apk/app-release.apk
```

The application ID is still the template value `com.example.workout_planner`. It must change before any public store release. Release builds also still use debug signing; proper signing is planned for Milestone 08.

### Web preview

The app also builds for the browser. Use this for quick review only; the main target is Android.

```bash
flutter run -d chrome
```

To make a release web build:

```bash
flutter build web --release
```

The output is in `build/web/`. Serve that folder with any static web server to open it in a browser.

### Checks

```bash
flutter analyze
flutter test
```

The CI workflow also builds a debug APK and uploads it as the `arete-debug-apk` artifact. That APK is for testing, not for store release.

## Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md) for the milestone plan and current status.

## Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

- Use conventional commits.
- Run `flutter analyze` and `flutter test` before you open a pull request.
- Never commit secrets, signing keys, or personal user data.
- Keep pull requests focused on one change.

## Security

Do not put private API keys, Supabase service-role keys, passwords, or keystores in the Flutter app or in Git. AI and privileged backend work will run through Supabase Edge Functions. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Licence

ARETE is open source under the [MIT License](LICENSE). Copyright (c) 2026 ARETE contributors.

## Disclaimer

ARETE is a fitness tracking tool, not a medical device. Training suggestions and AI output are general suggestions, not medical advice. Consult a qualified professional before you start a new training program.

---

**ARETE - THE PURSUIT OF EXCELLENCE.**
