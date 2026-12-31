# ARETE Design System

ARETE should feel like a modern training instrument with the weight of an ancient inscription. Mythology shapes the identity. It never slows down a workout.

## Principles

- **Premium and minimal.** Few elements. Strong hierarchy. Nothing competes with the next set.
- **Fast first.** Workout logging screens stay clean, high-contrast, and easy to use with one hand.
- **Restrained ornament.** Bronze lines, small diamonds, a coin emblem, and classical display type. No cartoon gods, no busy patterns, no gold everywhere.
- **Honest UI.** Show real data or a clear empty state. Never fill space with fake statistics.

## Colour

| Name | Hex | Role |
| --- | --- | --- |
| Obsidian Black | `#171512` | App background, dark surfaces, text on gold |
| Imperial Gold | `#C5A15C` | Primary actions, active tab, focus, rank accents, small labels |
| Marble Ivory | `#E7DFCE` | Main text, icons, content on crimson |
| Dark Bronze | `#51432D` | Borders, rings, dividers, quiet structure |
| War Crimson | `#682D2A` | Warning and error fills, destructive emphasis |

Derived tints in `lib/app/theme/arete_colors.dart`:

| Name | Hex | Role |
| --- | --- | --- |
| Raised surface | `#201D18` | Panel gradient start, secondary surfaces |
| High surface | `#28231C` | Selected or inset neutral surfaces |
| Bronze line | `#3A3124` | Hairline borders and dividers on black |
| Muted marble | `#A9A293` | Secondary text, inactive navigation labels |

### Colour rules

- Gold is an accent, not a background. Do not cover whole screens with gold.
- Dark Bronze and War Crimson are too dark for small text on Obsidian. Put Marble Ivory text on a crimson fill instead.
- Use colour and one more signal for state, such as an icon, a label, or an underline.
- Do not write raw hex values in feature screens. Add or use a token.

## Typography

- **Cinzel** is the display voice. It is based on classical Roman inscriptional capitals. Use it for page titles, section titles, and the wordmark.
- **Inter** is the functional voice. Use it for body text, labels, buttons, numbers, and data.
- Both are bundled variable fonts in `assets/fonts/`, under the SIL Open Font License. Licence files are `OFL-Cinzel.txt` and `OFL-Inter.txt`.
- Do not load fonts from the network at runtime.

### Type scale

| Style | Font | Size | Use |
| --- | --- | --- | --- |
| `displayLarge` | Cinzel SemiBold | 44 | Major hero titles |
| `displayMedium` | Cinzel SemiBold | 36 | Large section moments |
| `displaySmall` | Cinzel SemiBold | 30 | Screen titles on wide layouts |
| `headlineLarge` | Cinzel SemiBold | 28 | Page title |
| `headlineMedium` | Cinzel SemiBold | 24 | Group title |
| `headlineSmall` | Cinzel SemiBold | 21 | Card title |
| `titleLarge` | Cinzel SemiBold | 18 | Panel title, app bar |
| `titleMedium` | Inter SemiBold | 16 | Row title |
| `titleSmall` | Inter SemiBold | 14 | Compact title |
| `bodyLarge` | Inter Regular | 16 | Main reading text |
| `bodyMedium` | Inter Regular | 14 | Default body text |
| `bodySmall` | Inter Regular | 12 | Supporting text |
| `labelLarge` | Inter SemiBold | 13 | Buttons, wordmark |
| `labelMedium` | Inter SemiBold | 12 | Tabs, small section labels |
| `labelSmall` | Inter Medium | 11 | Captions, kickers |

Keep headings short. Prefer sentence case. Use uppercase only with wide tracking for short labels and the wordmark.

## Spacing and shape

`AreteTokens` provides a 4-point spacing scale:

| Token | Value |
| --- | --- |
| `space1` | 4 |
| `space2` | 8 |
| `space3` | 12 |
| `space4` | 16 |
| `space5` | 24 |
| `space6` | 32 |
| `space7` | 48 |

Radii are small and architectural: `radiusSmall` 4, `radiusMedium` 8, `radiusLarge` 12. Most panels use 12. Hairlines are 1 logical pixel in Bronze Line.

Use generous space between groups and tight space inside a group. Screens scroll; never squeeze content to fit.

## Ornament

- `AreteEmblem` is a code-drawn coin: bronze ring, gold diamond, and two laurel branches.
- `OrnamentalDivider` is a thin bronze rule with a small gold diamond.
- New ornaments stay small and meaningful. They frame content; they do not replace it.
- For future icon artwork, prefer simple line work and a single gold or bronze accent.

## Motion

- `AreteMotion.fast` is 140 ms. It is used for bottom-bar state changes and small control feedback.
- `AreteMotion.medium` is 220 ms. Reserve it for a panel or page transition.
- Motion must explain a change. Avoid looping decoration and long entrance animations.
- Respect the system "reduce motion" setting. New animations must check `MediaQuery.disableAnimations`.

## Components in Milestone 01

- **App shell:** Obsidian background, persistent bottom bar, hairline top border.
- **Bottom bar:** Five equal targets, each at least 48 dp tall. Active state uses a short gold line, a gold icon, and a gold label. Inactive state uses muted marble.
- **Page header:** Emblem and wordmark, gold eyebrow, Cinzel title, ornamental divider, muted description.
- **Next-chapter card:** Raised gradient panel, bronze hairline, circular icon frame, kicker, title, and description. It names the milestone that will fill the section.
- **Tagline:** `BECOME MORE THAN YOU WERE.` in small tracked capitals at the end of the page.

Future components will cover primary and secondary buttons, inputs, workout set rows, rest timer, rank shield, and chart panels.

## Accessibility

- Body and label text must reach at least 4.5:1 contrast on its background. Large display text must reach at least 3:1.
- Touch targets are at least 48 dp. Keep spacing between destructive and normal actions.
- Do not disable system text scaling. Layouts must scroll and wrap.
- Give icons that carry meaning a semantic label. Hide purely decorative marks from screen readers.
- Never use colour alone to show state, rank, or a personal record.
- Keep primary workout actions inside the easy one-handed thumb area.
- Test at a small phone width such as 320 logical pixels and at a large text scale.

## Do not

- Do not use generic purple Material defaults or stock elevated cards.
- Do not add gradients or gold to every surface.
- Do not use War Crimson as small text on Obsidian.
- Do not add illustrations of gods or comic-style characters.
- Do not animate numbers just to add motion.
- Do not place ornament inside the active set-logging row where it slows the user.
