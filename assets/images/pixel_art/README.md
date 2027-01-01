# ARETE pixel-art assets

Original art for ARETE. Released under the project MIT licence (Copyright (c) 2026 ARETE contributors). No third-party art is included.

## Provenance

Created on 2027-01-01 for Development Loop 02 (Ascension).

| Files | Method |
| --- | --- |
| `rank_gladiator.png`, `rank_centurion.png`, `rank_demigod.png` | AI image generation from ARETE prompts, then background keying, crop, palette quantisation (28 colours), and nearest-neighbour downscale to 128 x 128 by `tool/pixel_art/process_ai_assets.py`. Raw generations were not kept. |
| `rank_mortal.png`, `rank_acolyte.png`, `rank_spartan.png`, `rank_olympian.png`, `rank_titan.png`, `pantheon_temple.png`, `arena_environment.png`, `achievement_laurel.png`, `achievement_thunderbolt.png`, `achievement_gladius.png`, `empty_personal_records.png`, `empty_workout_history.png`, `empty_challenges.png`, `empty_new_user.png` | Drawn procedurally by `tool/pixel_art/generate_pixel_art.py` on a small logical canvas with the ARETE palette and shared 1 px outline, then scaled x2 with nearest-neighbour sampling. |

## Rules

- Logical grid: 64 x 64 (emblems, achievements, empty states) or 192 x 80 (environments), exported at x2.
- 1 px Obsidian `#171512` outline, hard edges, no anti-aliasing.
- Render with `PixelArt` and `FilterQuality.none` only.
- Filenames and palette are recorded in `docs/DESIGN_SYSTEM.md`.

## Regenerate

```bash
# Needs Pillow.
python tool/pixel_art/generate_pixel_art.py assets/images/pixel_art
```
