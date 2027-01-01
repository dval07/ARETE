# ARETE Design System

This document is the single source of truth for the ARETE visual identity. It records the design rules that are implemented in the code today. When the design system changes, change this document in the same commit.

How to read it:

- **FIXED RULES** describe what the code already does. Keep new screens consistent with them unless you decide to change them.
- **DESIGN DECISIONS — USER INPUT REQUIRED** marks open choices. Each one has a `[USER DECISION REQUIRED]` block that the project owner can fill in. The agent does not choose these silently.

Last updated: Development Loop 02 (Ascension), version `0.3.0+3`.

## Principles

- **Premium and minimal.** Few elements. Strong hierarchy. Nothing competes with the next set.
- **Fast first.** Workout logging stays clean, high-contrast, and easy to use with one hand.
- **Restrained ornament.** Bronze lines, small diamonds, pixel emblems, and classic display type. No busy patterns and no gold everywhere.
- **Honest UI.** Show real data or a clear empty state. Never fill space with fake statistics.
- **Retro fantasy, not a toy.** Pixel art and display type give the identity. Workout data stays plain and readable.

---

# FIXED RULES

## Colour system

Core palette in `lib/app/theme/arete_colors.dart`:

| Name | Token | Hex | Role |
| --- | --- | --- | --- |
| Obsidian Black | `AreteColors.obsidian` | `#171512` | App background, dark surfaces, text on gold |
| Imperial Gold | `AreteColors.imperialGold` | `#C5A15C` | Primary actions, active tab, focus, rank accents, small labels |
| Marble Ivory | `AreteColors.marbleIvory` | `#E7DFCE` | Main text, icons, content on crimson |
| Dark Bronze | `AreteColors.darkBronze` | `#51432D` | Borders, rings, dividers, quiet structure, selected chips |
| War Crimson | `AreteColors.warCrimson` | `#682D2A` | Warning and error fills, destructive emphasis |

Derived tints (same file):

| Name | Token | Hex | Role |
| --- | --- | --- | --- |
| Raised surface | `AreteColors.raisedSurface` | `#201D18` | Cards, dialogs, sheets, panel gradient start |
| High surface | `AreteColors.highSurface` | `#28231C` | Snack bars, inset icon tiles, active set backgrounds |
| Bronze line | `AreteColors.bronzeLine` | `#3A3124` | Hairline borders and dividers on black |
| Muted marble | `AreteColors.mutedMarble` | `#A9A293` | Secondary text, inactive navigation labels, helper text |

Theme `ColorScheme.dark` mapping in `lib/app/theme/arete_theme.dart`:

| Scheme role | Colour |
| --- | --- |
| `primary` / `onPrimary` | Imperial Gold / Obsidian Black |
| `secondary` / `onSecondary` | Marble Ivory / Obsidian Black |
| `error` / `onError` | War Crimson / Marble Ivory |
| `surface` / `onSurface` | Obsidian Black / Marble Ivory |
| `primaryContainer` / `onPrimaryContainer` | Dark Bronze / Marble Ivory |
| `secondaryContainer` / `onSecondaryContainer` | Raised surface / Marble Ivory |
| `surfaceContainerHighest` | High surface |
| `outline` / `outlineVariant` | Dark Bronze / Bronze line |

### Gradients

Defined in `lib/app/theme/arete_tokens.dart`:

| Token | Value | Used by |
| --- | --- | --- |
| `panelGradient` | Linear, top-left to bottom-right, `#201D18` → `#171512` | Next-chapter cards, rank hero, Pantheon rank card |
| `goldGradient` | Linear, top-left to bottom-right, `#D8B877` → `#C5A15C` | Token reserved for gold accents; not used by a screen yet |
| Rank-up dialog background | Linear, top to bottom, `#28231C` → `#171512` | `RankUpCelebration` panel |

### Rank accent colours

Each rank has an accent colour in `lib/features/ascension/domain/rank.dart`:

| Rank | Accent | Hex |
| --- | --- | --- |
| Mortal | Muted marble | `#A9A293` |
| Acolyte | Dark Bronze | `#51432D` |
| Spartan | Marble Ivory | `#E7DFCE` |
| Gladiator | Imperial Gold | `#C5A15C` |
| Centurion | Light gold | `#D8B877` |
| Demigod | Pale gold | `#E6C98A` |
| Olympian | Ivory gold | `#F0DDA8` |
| Titan | Warm ivory | `#F7E7BE` |

### Colour rules

- Gold is an accent, not a background. Do not cover whole screens with gold.
- Dark Bronze and War Crimson are too dark for small text on Obsidian. Put Marble Ivory text on a crimson fill instead.
- Use colour and one more signal for state, such as an icon, a label, or a shape.
- Do not write raw hex values in feature screens. Add or use a token. (The rank accent table and pixel-art palette are the recorded exceptions.)
- Semantic error uses the theme error colour. There is no success or warning colour token yet. See open decisions.

## Typography

Type is defined in `lib/app/theme/arete_typography.dart` and exposed through `ThemeData.textTheme`.

| Voice | Family | Asset | Licence |
| --- | --- | --- | --- |
| Display | **Pixelify Sans** (variable, weight 400–700) | `assets/fonts/PixelifySans-Variable.ttf` | SIL Open Font License 1.1 (`OFL-PixelifySans.txt`) |
| Body, labels, data | **Inter** (variable, weight 400–700) | `assets/fonts/Inter-Variable.ttf` | SIL Open Font License 1.1 (`OFL-Inter.txt`) |

Change log for this loop: Cinzel was the Milestone 01 display font. It was replaced by Pixelify Sans to match the pixel-art references and the retro-fantasy direction. Inter was retained for body text and workout data because it is highly readable at small sizes. Inter styles now use tabular figures (`FontFeature.tabularFigures`) so weights and reps do not shift while they change. Fonts stay bundled and are never loaded from the network.

### Type scale

| Style | Font | Size | Weight | Line height | Tracking | Use |
| --- | --- | --- | --- | --- | --- | --- |
| `displayLarge` | Pixelify Sans | 40 | 700 | 1.12 | 0.6 | Major hero titles |
| `displayMedium` | Pixelify Sans | 34 | 700 | 1.14 | 0.5 | Large section moments |
| `displaySmall` | Pixelify Sans | 28 | 700 | 1.16 | 0.4 | Wide-layout screen titles |
| `headlineLarge` | Pixelify Sans | 26 | 600 | 1.18 | 0.4 | Page title (for example `The climb`, `Command centre`) |
| `headlineMedium` | Pixelify Sans | 22 | 600 | 1.20 | 0.3 | Group titles |
| `headlineSmall` | Pixelify Sans | 19 | 600 | 1.22 | 0.3 | Card titles (rank name on Pantheon) |
| `titleLarge` | Pixelify Sans | 17 | 600 | 1.25 | 0.2 | Panel title, app bar title, wordmark base (16, tracking 2.4) |
| `titleMedium` | Inter | 16 | 600 | 1.30 | 0 | Row and exercise titles |
| `titleSmall` | Inter | 14 | 600 | 1.30 | 0 | Compact titles, record rows |
| `bodyLarge` | Inter | 16 | 400 | 1.55 | 0 | Main reading text |
| `bodyMedium` | Inter | 14 | 400 | 1.50 | 0 | Default body text |
| `bodySmall` | Inter | 12 | 400 | 1.45 | 0 | Supporting text |
| `labelLarge` | Inter | 13 | 600 | 1.20 | 0.6 | Buttons |
| `labelMedium` | Inter | 12 | 600 | 1.20 | 0.5 | Small section labels, kickers (screens use 2.4 tracking for eyebrows) |
| `labelSmall` | Inter | 11 | 500 | 1.20 | 0.4 | Captions, kickers (screens use 1.8 tracking for section labels) |

Text colour defaults to Marble Ivory. Muted secondary text uses `AreteColors.mutedMarble`. Do not go below 11 px for functional text.

### Typography rules

- Display text uses Pixelify Sans at weight 600–700 only. Do not use it for long paragraphs or for weights and reps.
- Functional text, numbers, buttons, and inputs use Inter.
- Keep headings short. Prefer sentence case. Use full uppercase only for short labels and eyebrows with tracking (for example `ASCENSION`, `STRONGEST LIFTS`).
- The wordmark `ARETE` is Pixelify Sans, 16 px, Imperial Gold, tracking 2.4. Its tagline is Inter 11 px, Muted marble, tracking 1.1.

### Theme component typography (fixed)

- `filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme` use `labelLarge` as the button text style.
- `inputDecorationTheme`: resting label is Inter 14 Muted marble; floating label is Inter 12 Imperial Gold; helper text is Inter 12 Muted marble. Input fields inside the active set row override this with compact 10 px uppercase labels.
- `appBarTheme.titleTextStyle` is `titleLarge` (Pixelify Sans 17).
- `chipTheme.labelStyle` is Inter 12 Marble Ivory.

## Layout

### Spacing scale

`AreteTokens` provides a 4-point scale:

| Token | Value |
| --- | --- |
| `space1` | 4 |
| `space2` | 8 |
| `space3` | 12 |
| `space4` | 16 |
| `space5` | 24 |
| `space6` | 32 |
| `space7` | 48 |

### Screen padding

| Screen type | Padding |
| --- | --- |
| Main tabs (Pantheon, Arena, Armory) | `EdgeInsets.fromLTRB(24, 24, 24, 112)` inside a `SafeArea(bottom: false)`; the 112 bottom space clears the bottom bar |
| Onboarding | `fromLTRB(24, 24, 24, 40)` in a scroll view, content capped at `maxWidth: 640` |
| Full-screen detail routes (Ascension, assessment, active workout, routine editor) | Horizontal 20 or 16; top 8; bottom 40–48; below `AppBar` |
| Bottom sheet content | Horizontal 24 for headers, 16 for action bars |

### Shape and radii

| Token / component | Radius |
| --- | --- |
| `radiusSmall` | 4 |
| `radiusMedium` | 8 |
| `radiusLarge` | 12 |
| Cards | 12 |
| Input fields (theme and active set row) | 8 |
| Chips (theme) | 8 |
| Bottom sheets | 12 on the top corners |
| Icon tile in a routine card | 10 |
| Rank-up celebration panel | 16 |
| Buttons | Material 3 default shape (no custom shape set) |
| Hairline | 1 px, Bronze line |

### Component dimensions (as implemented)

- Bottom navigation bar: 64 px content height plus bottom safe area; 1 px top border.
- Primary and secondary buttons: most full-width actions set `minimumSize: Size.fromHeight(48)` or `52`; compact dialog buttons use Material 3 defaults.
- Onboarding step indicator: 3 px tall bars, 2 px radius, 6 px gap.
- Active workout set row: label column 28 px; weight/reps/RPE fields flex 3/2/2; set-done icon button 40 × 40; field padding 6 × 10; swipe-to-remove background radius 8.
- Exercise tile: `ListTile` with a 36 px `CircleAvatar` (radius 18).
- Routine card icon tile: 44 × 44, radius 10.
- Pantheon rank emblem: 64 × 64 inside a padded circle. Ascension hero emblem: 112 × 112. Rank-up emblem: 132 × 132. Rank path emblems: 44 × 44. History emblems: 28 × 28.
- Environment art: Pantheon 150 px tall, Arena 110 px tall, both full width, `BoxFit.cover`.
- Settings sheet drag handle: 40 × 4 px, radius 2.

### Layout rules

- Screens scroll. Never squeeze content to fit.
- Use generous space between groups (`space5`–`space6`) and tight space inside a group (`space1`–`space3`).
- Cap wide content at 640 px where the screen is centred (onboarding, placeholder pages).
- Layouts must work at 320 logical pixels wide.

## Components

Only the styles that exist in code are listed. Where a widget uses Material 3 defaults, that is stated.

### Buttons

- **Filled button:** primary action, Imperial Gold fill with Obsidian Black label (`labelLarge`), e.g. `Continue`, `Enter the arena`, `Start empty workout`, `Finish`, `Save`, `Add lift record`. Most full-width actions are 48–52 px tall.
- **Outlined button:** secondary action, thin outline, Marble Ivory label, e.g. `Back`, `Add exercise`, `Create a routine`, `Open Ascension`, `Update strength assessment`. Often 48 px tall, sometimes with a leading icon.
- **Text button:** low-emphasis action, e.g. `Cancel`, `+15s`, `Skip`, `New routine`, `Discard`. Uses labelLarge and theme primary colour.
- **Floating action button:** Armory only. `FloatingActionButton.extended` with an add icon and the label `Custom`. Uses Material 3 defaults with ARETE scheme colours (Dark Bronze container, Marble Ivory content).
- **Icon button:** 20–24 px icons, tooltips on every icon-only action. Example: favourite star, edit/delete record.

### Cards

- Theme card: Raised surface fill, 12 px radius, 1 px Bronze line border, zero elevation, zero margin.
- Content cards add their own inner padding, for example routine card `fromLTRB(16, 12, 4, 12)`, active exercise card `fromLTRB(14, 12, 6, 14)`, lift score card `fromLTRB(14, 10, 14, 10)`.
- Large panels (next-chapter card, Ascension rank hero, Pantheon rank card, active workout resume card) are `Container`s with `10`–`12` radius and either `panelGradient` with a Dark Bronze border (rank panels), a Bronze line border (next chapter), or an Imperial Gold border (active session).
- Empty-state panels use a transparent fill, 12 px radius, 1 px Bronze line or outlineVariant border.

### Input fields

- Standard fields (onboarding, search, strength assessment, record dialog): `OutlineInputBorder`, 8 px radius, Bronze line enabled border, Imperial Gold 1.5 px focus border, dense where space matters. Labels use the theme input styles; numerical fields use number keyboards and show units as `suffixText` (`kg`, `cm`, `years`).
- Search field in Armory: `OutlineInputBorder`, dense, leading search icon, clear suffix icon while text exists.
- Active set row fields: compact dense `TextField`, radius 8, centered text at 14 px, 10 px uppercase labels in Muted marble, enabled border Bronze line; input formatters restrict to digits for reps and `0-9 . ,` for decimal fields.
- Choice chips are used for single-select options, filter chips for multi/toggle filters. Chip background Raised surface, selected fill Dark Bronze, checkmark Imperial Gold, border Bronze line, 8 px radius.

### Dialogs

- `AlertDialog` on Raised surface with no surface tint. Used for confirmations (finish/discard workout, delete routine/record, remove exercise) and for the add/edit lift record form.
- Destructive confirmations use a filled button with the action label (`Discard`, `Delete`, `Remove`) and a text `Cancel`.
- The strength record dialog contains a dropdown for the lift, two numeric fields, a checkbox for `Verified personal record`, and `Cancel` / `Save` actions, wrapped in a scroll view for small screens.
- The rank-up celebration is a non-dismissible custom dialog: dark barrier (black 82%), animated panel, Pixelify Sans rank name, emblem pixel art, and a single `Continue` filled button.

### Bottom navigation

- Five equal destinations: Pantheon, Arena, Armory, Chronicles, Legacy.
- Obsidian background, 1 px Bronze line top border, soft black upward shadow (blur 18, alpha 0.35).
- Active destination: 2 × 28 px Imperial Gold line at the top, Imperial Gold icon and label, weight 600. Inactive: Muted marble icon and label, weight 500.
- Icons: 22 px, outlined inactive and filled active. Labels are Inter 10 px, max one line with ellipsis.
- Each item is at least 48 px tall and exposes a semantic label (`<name> tab`).

### Progress indicators

- Global `ProgressIndicatorTheme`: Imperial Gold indicator, Bronze line linear track.
- Circular progress: used for loading states (startup, loading routines, library, ascension, active workout).
- Linear progress: Pantheon rank card and Ascension rank hero, 8 px tall, clipped to 4 px radius, Imperial Gold on Bronze line.
- Onboarding step indicator: three-part bar row, 3 px tall, 2 px radius; completed and current steps are Imperial Gold, future steps Bronze line.
- Lift score rows show a 0–100 number with the label `score`, not a bar.

### Exercise tiles

- Card with `ListTile`: leading 36 px `CircleAvatar` on High surface with the exercise initial in Imperial Gold (`titleSmall`), title `titleMedium`, subtitle `{muscle} · {equipment}` in `bodySmall` Muted marble, trailing favourite star icon button (Imperial Gold when saved, Muted marble when not).
- Insets: 8 px bottom margin between tiles.

### Workout cards

- **Routine card:** card with a 44 px High surface icon tile (gold fitness icon), title `titleMedium`, split/day line in Imperial Gold `bodySmall` weight 600, exercise and set count in Muted marble `bodySmall`, start icon button, and an overflow menu (Edit, Delete).
- **Active workout exercise card:** card with exercise name `titleMedium`, muscle/equipment line, `Last time` line (Imperial Gold when present, Muted marble when empty), optional superset tag (gold label in a High surface box with Dark Bronze border, radius 4), info button, overflow menu, and set rows.
- **Active session resume card (Arena):** Raised surface panel with a 1 px Imperial Gold border, kicker `SESSION IN PROGRESS` in gold tracked caps, workout name `titleLarge`, detail line, `Resume` filled button and `Discard` text button.
- **Records, lift score rows, history rows (Ascension):** compact cards or rows with 8 px gaps, lift name `titleMedium`/`titleSmall`, detail lines in Muted marble, and gold score numbers.

### Empty states

- Honest text plus, where an asset exists, pixel art above the message.
- Main tabs use `AretePage` placeholder: brand header, gold eyebrow, Pixelify Sans title, ornamental divider, muted description, next-chapter panel, and the tagline `BECOME MORE THAN YOU WERE.` in tracked capitals.
- Section empty states use a bordered panel (no fill), a title in `titleLarge`, and a muted description. Example: `No routines yet` on Arena, and `No strength records yet` on Ascension with `empty_personal_records.png`.

## Animation

Motion tokens in `lib/app/theme/arete_tokens.dart`:

| Token | Value |
| --- | --- |
| `AreteMotion.fast` | 140 ms |
| `AreteMotion.medium` | 220 ms (reserved; not used by a screen yet) |

Animations currently implemented:

| Where | What | Duration / curve |
| --- | --- | --- |
| Bottom bar | Active line width, colour, label weight (`AnimatedContainer`, `AnimatedDefaultTextStyle`) | 140 ms, `easeOutCubic` |
| Rank-up celebration | Dialog fade and scale 0.9 → 1.0 (`FadeTransition`, `ScaleTransition`) | 320 ms, `easeOut` |
| Rank-up celebration | Emblem scale 0.6 → 1.0 (`TweenAnimationBuilder`) | 650 ms, `easeOutBack` |
| Route changes | GoRouter default `MaterialPage` transitions | Framework defaults |
| Loading | `CircularProgressIndicator` | Framework default |
| Interaction | Material ink ripple on buttons, chips, list tiles, nav items | Framework defaults |

Rules:

- Motion explains a change. Avoid looping decoration and long entrance animations.
- Respect `MediaQuery.disableAnimations`. The bottom bar and rank-up celebration already do; new animations must as well.
- Rest timer updates once per second through a `Timer`, not an animation curve. The rest bar appears and disappears without a custom transition.

## Iconography

- Icon library: Material Icons (`uses-material-design: true`). No custom icon font or icon pack.
- Sizes: 18 px for inline button/leading accents, 20 px for list actions and info/edit/delete controls, 22 px in the bottom bar and placeholder symbol, 40 px for the empty-routine icon. Default 24 px for app-bar actions.
- Colours: Marble Ivory default; Imperial Gold for active, primary, or selected marks; Muted marble for inactive or disabled marks; Obsidian Black on gold fills.
- Every icon-only button has a tooltip. Decorative marks (emblem, pixel art without a meaning) are excluded from semantics; meaningful art gets a short semantic label.
- Decorative motifs:
  - `AreteEmblem`: code-drawn coin with Bronze ring, gold diamonds, and two laurel branches. 36 px in brand headers.
  - `OrnamentalDivider`: 72 px wide, 1 px Dark Bronze rule with a 6 px rotated Imperial Gold diamond in the centre.
  - Pixel-art emblems, temple, arena, achievement, and empty-state art (see below).

## Pixel art

### Style rules

- Logical pixel grids: 64 × 64 for emblems, achievements, and empty states; 192 × 80 for environments.
- Files are exported at ×2 with nearest-neighbour sampling: 128 × 128 and 384 × 160 PNG.
- 1 px Obsidian Black (`#171512`) outline on emblems and objects; chunky hard edges; no anti-aliasing and no blur.
- Limited palette: the five core ARETE colours, their tints, plus a few recorded scene tints (see palette below).
- Emblems are transparent PNGs. Environments are opaque scenes.
- No text, letters, logos, watermarks, or borders inside an asset.
- Avoid childish, bright, rainbow, or cartoonish art. Keep the mood ancient, bronze, marble, and dusky gold.

### Asset palette

Core and derived colours used by assets: `#171512`, `#201D18`, `#C5A15C`, `#E7DFCE`, `#51432D`, `#682D2A`.
Additional fixed asset tints:

| Name | Hex | Use |
| --- | --- | --- |
| Gold light | `#E6C98A` | Highlights |
| Gold pale | `#F7E7BE` | Brightest glints, flames |
| Gold dark | `#8A6C3A` | Gold shadow |
| Gold deep | `#5C4827` | Deep gold shadow |
| Bronze light | `#7A6547` | Bronze highlight |
| Bronze dark | `#2E271D` | Bronze shadow |
| Marble dark | `#787268` | Marble shadow |
| Crimson light | `#9C3F3A` | Crimson highlight |
| Crimson dark | `#441D1C` | Crimson shadow |
| Amber `#E2A65A`, orange `#B5593B` | | Fire, sunset |
| Night `#1F2233`, night 2 `#2F2B42`, dusk 1 `#3A293A`, dusk 2 `#783E3A` | | Environment skies and mountains |
| Dust `#5A5048`, sand `#967856`, sand dark `#68503C` | | Arena floor, stone shadow |

### Filenames and locations

All files live in `assets/images/pixel_art/` and are declared as one asset directory in `pubspec.yaml`.

| File | Size | Purpose | Source |
| --- | --- | --- | --- |
| `rank_mortal.png` | 128 × 128 | Mortal emblem | Procedural |
| `rank_acolyte.png` | 128 × 128 | Acolyte emblem | Procedural |
| `rank_spartan.png` | 128 × 128 | Spartan emblem | Procedural |
| `rank_gladiator.png` | 128 × 128 | Gladiator emblem | AI image, processed |
| `rank_centurion.png` | 128 × 128 | Centurion emblem | AI image, processed |
| `rank_demigod.png` | 128 × 128 | Demigod emblem | AI image, processed |
| `rank_olympian.png` | 128 × 128 | Olympian emblem | Procedural |
| `rank_titan.png` | 128 × 128 | Titan emblem | Procedural |
| `pantheon_temple.png` | 384 × 160 | Pantheon header scene | Procedural |
| `arena_environment.png` | 384 × 160 | Arena header scene | Procedural |
| `achievement_laurel.png` | 128 × 128 | Achievement symbol: laurel wreath | Procedural |
| `achievement_thunderbolt.png` | 128 × 128 | Achievement symbol: thunderbolt | Procedural |
| `achievement_gladius.png` | 128 × 128 | Achievement symbol: gladius and shield | Procedural |
| `empty_personal_records.png` | 128 × 128 | Empty state: no personal records | Procedural |
| `empty_workout_history.png` | 128 × 128 | Empty state: no workout history | Procedural |
| `empty_challenges.png` | 128 × 128 | Empty state: no completed challenges | Procedural |
| `empty_new_user.png` | 128 × 128 | New user welcome | Procedural |

Naming rules: `rank_<lowercase rank name>.png`, `pantheon_<subject>.png`, `arena_<subject>.png`, `achievement_<subject>.png`, `empty_<state>.png`. Use lower-case snake case only.

### Usage rules

- Always render through `PixelArt` (`lib/core/widgets/pixel_art.dart`) with `FilterQuality.none`. Never scale pixel art with default smoothing.
- Keep decorative art out of functional controls. Pixel art appears in headers, rank panels, celebrations, and empty states, not inside set-logging rows.
- Do not tint, recolour, or overlay gradients on assets.
- Current use:
  - All eight rank emblems: Ascension hero, rank path, rank history, rank-up dialog, Pantheon rank card.
  - `pantheon_temple.png`: Pantheon header.
  - `arena_environment.png`: Arena header.
  - `empty_personal_records.png`: Ascension empty state.
  - `empty_new_user.png`: onboarding welcome step.
  - Achievement art and `empty_workout_history.png`, `empty_challenges.png`: bundled and reserved for the achievements, history, and challenges screens (Milestone 04–05). They are not shown yet because those screens are still honest placeholders.
- Approximate size: the full set is about 63 KB of PNG (largest file 12 KB), so APK impact is small.

### Provenance and licensing

- All assets were created for ARETE on 2027-01-01 and are released under the project MIT licence. No third-party art is included.
- `rank_gladiator.png`, `rank_centurion.png`, and `rank_demigod.png` were generated with the Freebuff AI image generator from ARETE prompts, then cropped, background-keyed, quantised, and downscaled by `tool/pixel_art/process_ai_assets.py`. The raw generations were discarded.
- The remaining emblem, environment, achievement, and empty-state files were drawn by `tool/pixel_art/generate_pixel_art.py` with the ARETE palette, shared 1 px outline, and shared pixel density.
- Because the two sources share palette and outline but not stroke style, the eight emblems are not perfectly uniform. See open decisions.

---

# DESIGN DECISIONS — USER INPUT REQUIRED

The items below are subjective or not yet implemented. Fill in your choice in the block. Until then, the current FIXED RULES above stay in force.

## 1. Heading font

Current: Pixelify Sans (pixel display, weight 600–700).
`[USER DECISION REQUIRED]` Keep Pixelify Sans, return to Cinzel, or try another display font: ______________________________

## 2. Body font

Current: Inter (with tabular figures for numbers).
`[USER DECISION REQUIRED]` Keep Inter or replace: ______________________________

## 3. Typography hierarchy

Current sizes are in the type scale table (26 px page titles, 17–22 px panel titles, 13–16 px body).
`[USER DECISION REQUIRED]` Are the heading sizes and weights right on a phone? Any sizes to change: ______________________________

## 4. Mythology decoration level

Current: restrained. Gold eyebrows, thin dividers, coin emblem, pixel art in headers, rank panels, and celebrations.
`[USER DECISION REQUIRED]` More, the same, or less decoration: ______________________________

## 5. Pixel-art style and emblem consistency

Current: three AI emblems (Gladiator, Centurion, Demigod) plus five hand-drawn emblems. Palette and outline match; stroke feel differs slightly. Image generation was rate-limited during this loop.
`[USER DECISION REQUIRED]` Regenerate the five hand-drawn emblems with AI to match, redraw the three AI emblems procedurally, or accept the mix: ______________________________

## 6. Rank emblem motif

Current: coin, oil lamp, Spartan helmet, gladiator helmet and shield, centurion helmet and eagle, thunderbolt and laurel, temple in laurel, crowned titan.
`[USER DECISION REQUIRED]` Preferred emblem motif or symbols per rank: ______________________________

## 7. Where illustrations appear

Current: onboarding welcome, Pantheon header, Arena header, Ascension empty state and rank panels. Chronicles and Legacy still use text placeholders.
`[USER DECISION REQUIRED]` Should every primary tab have a pixel-art scene, or only selected screens? ______________________________

## 8. Animation intensity

Current: bottom-bar 140 ms transitions and one rank-up ceremony (dialog fade/scale plus 650 ms emblem scale). Loading uses the default spinner.
`[USER DECISION REQUIRED]` More motion, the same, or less: ______________________________

## 9. Textures and backgrounds

Current: flat Obsidian background with a raised-surface panel gradient on rank and next-chapter panels. No marble texture or noise overlays.
`[USER DECISION REQUIRED]` Add marble, stone, or parchment textures, or keep surfaces clean: ______________________________

## 10. Greek or Roman lean

Current: mixed. Greek temple, Spartan helmet, and laurel; Roman centurion helmet, eagle, and arena arches.
`[USER DECISION REQUIRED]` Lean more Greek, more Roman, or keep the balance: ______________________________

## 11. Semantic colours

Current: War Crimson is the only semantic colour (error and destructive fills). No success or warning token exists.
`[USER DECISION REQUIRED]` Add success and warning colours? Preferred hex values: ______________________________

## 12. Other

`[USER DECISION REQUIRED]` Any other visual rules to record here: ______________________________

---

## How to update this document

1. Change the code first (theme, tokens, components, or assets).
2. Update the matching FIXED RULES section in this file in the same commit.
3. Move any answered open decision into FIXED RULES and clear its block.
4. If the pixel-art set changes, update the asset table and provenance section, and update `assets/images/pixel_art/README.md`.
