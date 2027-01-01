# ARETE

**THE PURSUIT OF EXCELLENCE.**

ARETE is a premium, open-source strength training and fitness tracker for Android. It combines serious workout tracking, strength progression, performance analytics, and a competitive rank system inspired by ancient Greek and Roman ideas of excellence.

> **BECOME MORE THAN YOU WERE.**

## Project status

ARETE is in early development. **Milestone 02 - First Blood and Development Loop 02 - Ascension are complete** (version `0.3.0+3`). The app tracks workouts on the device, and now gives a strength-based rank from Mortal to Titan.

| Area | Status |
| --- | --- |
| Local-only workout planner prototype | Kept as a reference in `lib/prototype/` |
| Milestone 01 - Foundation | Complete: design system, navigation, Riverpod, GoRouter, docs, CI |
| Milestone 02 - First Blood | Complete: onboarding, exercise library, routines, active workout |
| Development Loop 02 - Ascension | Complete: strength ranking, design system document, typography, pixel art |
| Milestone 03 - Memory | Next: Drift database, workout history |
| Milestones 04-08 | Planned |

### What works now

- ARETE opens with a four-step local onboarding: body details, training goal and experience, split, exercises to avoid, and an optional strength assessment. The profile and assessment stay on the device.
- **Armory** holds 41 built-in exercises with target muscles, equipment, and short form cues. Search, filter by muscle group and equipment, save favourites, see recent exercises, and add custom exercises.
- **Arena** lets you create routines with a training split and planned sets and reps. Start an empty workout or start from a routine.
- The **active workout** logs warm-up and working sets with weight, reps, and RPE. It supports supersets, a rest timer, previous performance, and adding exercises during the session. Every change is saved, so a closed app can resume the workout.
- **Ascension** turns real strength into a rank from Mortal to Acolyte, Spartan, Gladiator, Centurion, Demigod, Olympian, and Titan. It uses body-weight-relative strength, the Epley one-rep max estimate, and five benchmark lifts (bench press, back squat, deadlift, overhead press, barbell row). The assessment is self-reported and optional.
- The **Ascension screen** shows the current rank and score, progress to the next rank, strongest lifts, weak areas, recent improvements, rank history, and editable lift records. Finishing a workout with a heavier valid benchmark lift offers a new strength record and shows a rank-up celebration when the rank rises. Invalid entries are ignored, and records can be corrected or deleted.
- The five primary tabs (Pantheon, Arena, Armory, Chronicles, Legacy) keep their state through GoRouter branches. Pantheon shows the current rank card and a link to Ascension.
- The dark design system applies the ARETE colours, Pixelify Sans display type, Inter body type, spacing tokens, and code-drawn ornaments. Pixel-art emblems, scenes, and empty states are bundled in `assets/images/pixel_art/`.
- `docs/DESIGN_SYSTEM.md` records the fixed design rules, the pixel-art rules and provenance, and the open design decisions that need owner input.
- `flutter analyze` and the test suite cover the theme, navigation, onboarding, library, routines, active workout, Ascension scoring, Epley estimates, rank progression, invalid entries, old data compatibility, and the old prototype.
- GitHub Actions runs analysis, tests, and a debug APK build.

### Not built yet

Accounts and cloud sync, the Drift local database, full workout history, charts, achievements and challenges, The Oracle AI coach, and live Supabase sync. The ASCENSION SQL migration is staged in `supabase/migrations/` but is not applied because no Supabase project is linked yet. Chronicles and Legacy still show honest empty states with the milestone that will fill them.

The old prototype in `lib/prototype/` is kept as a reference. The app does not import it. Its useful parts now live in Armory and Arena with the new architecture.

## Design identity

| Token | Colour |
| --- | --- |
| Obsidian Black | `#171512` |
| Imperial Gold | `#C5A15C` |
| Marble Ivory | `#E7DFCE` |
| Dark Bronze | `#51432D` |
| War Crimson | `#682D2A` |

Pixelify Sans is used for display headings. Inter is used for functional text and workout numbers. Both fonts are bundled under the SIL Open Font License; licence files are in `assets/fonts/`. Pixel-art emblems, scenes, and empty states are in `assets/images/pixel_art/`.

Read [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) for colour roles, type, spacing, components, motion, pixel-art rules, provenance, and the design decisions that still need owner input.

## Architecture

ARETE uses a feature-first layout, Riverpod for state, GoRouter for navigation, and Material 3 with a custom ARETE theme.

```text
lib/
  main.dart                 App entry point and ProviderScope
  app/                      App widget, router, shell, and design system
  core/                     Shared providers, ID helper, widgets, ornaments
  features/
    onboarding/             Local profile and first-run flow
    armory/                 Exercise library, custom exercises, favourites
    arena/                  Routines, active workout, rest timer
    ascension/              Strength assessment, scores, ranks, rank history
    pantheon/               Rank card and rank entry point
    chronicles/, legacy/    Placeholder sections
  prototype/                Old local-only planner, kept as reference
assets/
  fonts/                    Pixelify Sans, Inter, and their OFL licences
  images/pixel_art/         Emblems, scenes, achievements, empty states
supabase/migrations/        Staged SQL and RLS (not applied yet)
tool/pixel_art/             Scripts that process or draw the pixel art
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

Do not put private API keys, Supabase service-role keys, passwords, or keystores in the Flutter app or in Git. AI and privileged backend work will run through Supabase Edge Functions. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). The staged ASCENSION tables in `supabase/migrations/` enable Row Level Security on every table; they are not applied until a Supabase project is linked.

## Licence

ARETE is open source under the [MIT License](LICENSE). Copyright (c) 2026 ARETE contributors.

## Disclaimer

ARETE is a fitness tracking tool, not a medical device. Training suggestions and AI output are general suggestions, not medical advice. Consult a qualified professional before you start a new training program.

---

**ARETE - THE PURSUIT OF EXCELLENCE.**
