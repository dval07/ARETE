# Contributing to ARETE

Thank you for your interest. ARETE is a learning-friendly, open-source project. Clear code and clear communication matter more than clever code.

## Before you start

1. Read [README.md](README.md) for setup.
2. Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md).
3. Check [docs/ROADMAP.md](docs/ROADMAP.md) and the open issues.
4. Open an issue before a large change. This avoids wasted work.

## Local setup

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Use Flutter 3.50.3 stable or newer. Android builds need JDK 17 or newer and Android SDK Platform 36.

## Workflow

1. Fork the repository, or create a branch if you have write access.
2. Branch from `main`:
   - `feat/short-name` for a feature
   - `fix/short-name` for a bug
   - `docs/short-name` for documentation
   - `refactor/short-name` for internal changes
3. Keep one pull request focused on one topic.
4. Add or update tests for logic and UI changes.
5. Update the docs when behaviour or setup changes.
6. Run the checks before you push.

## Checks

```bash
flutter analyze
flutter test
```

For Android work, also build a debug APK:

```bash
flutter build apk --debug
```

GitHub Actions runs analysis, tests, and a debug APK build for every push and pull request.

## Commit messages

Use conventional commits:

```text
feat: add workout set logging
fix: stop duplicate offline sessions
docs: update Android setup steps
refactor: split workout state from storage
test: cover one-rep max estimation
chore: update Flutter dependencies
```

Write the subject in the imperative mood. Add a short body when the reason is not obvious.

## Code style

- Run `dart format .` on Dart files.
- Keep `flutter analyze` clean. Do not add lint ignores unless there is a clear reason.
- Follow the existing feature-first folder layout.
- Keep business logic out of widgets.
- Use Riverpod providers for shared state and dependencies.
- Use the ARETE theme tokens and colours. Do not add raw hex values in screens.
- Use `package:arete/...` imports when a file crosses feature boundaries.
- Keep the old files in `lib/prototype/` untouched unless the task is the Milestone 02 migration.
- Use `package:material_ui/material_ui.dart` for Flutter UI imports.

## Design and assets

- Use the five core ARETE colours and the tokens in `lib/app/theme/`.
- Do not use new fonts without a licence file and a design discussion.
- New ornaments should be drawn in code or added as small SVG assets with a clear source and licence.
- Keep workout screens fast and free of decoration that slows logging.
- Check text contrast, large text sizes, and small phone widths.

## Secrets and private data

Never commit:

- API keys, tokens, or passwords.
- Supabase service-role or secret keys.
- `.env` files.
- Android keystores, `key.properties`, or signing passwords.
- Personal user data or real workout exports.

Only the Supabase project URL and publishable key may reach the client, and only after Row Level Security is in place. Privileged work belongs in Supabase Edge Functions with secrets stored in the Supabase dashboard.

## Pull requests

Use the pull request template. Include:

- What changed and why.
- How you tested it.
- Screenshots for UI changes, on a phone-sized viewport.
- Known limits or follow-up work.

Keep pull requests small. Do not mix unrelated refactors with a feature.

## Reporting bugs

Use the bug report template. Include the exact steps, the device and Android version, and the error text or screenshot. Remove private data from logs.

## Licence

By contributing, you agree that your work is released under the [MIT License](LICENSE).
