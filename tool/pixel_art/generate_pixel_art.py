"""Generates the ARETE pixel-art set that was not made by the AI image tool.

Usage: python tool/pixel_art/generate_pixel_art.py <out_dir>

Every asset is drawn on a small logical canvas (64x64 or 192x80) with the
ARETE palette, given a 1-pixel obsidian outline, then scaled with
nearest-neighbour sampling (x2) so pixel edges stay hard.
"""

import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

# ARETE palette plus a few scene tints derived from it.
INK = (23, 21, 18, 255)
OBS = (23, 21, 18, 255)
OBS2 = (32, 29, 24, 255)
GOLD = (197, 161, 92, 255)
GOLD_L = (230, 201, 138, 255)
GOLD_LL = (247, 231, 190, 255)
GOLD_D = (138, 108, 58, 255)
GOLD_DD = (92, 72, 39, 255)
BRONZE = (81, 67, 45, 255)
BRONZE_L = (122, 101, 71, 255)
BRONZE_D = (46, 39, 29, 255)
IVORY = (231, 223, 206, 255)
MARBLE = (169, 162, 147, 255)
MARBLE_D = (120, 114, 104, 255)
CRIMSON = (104, 45, 42, 255)
CRIMSON_L = (156, 63, 58, 255)
CRIMSON_D = (68, 29, 28, 255)
AMBER = (226, 166, 90, 255)
ORANGE = (181, 89, 59, 255)
NIGHT = (31, 34, 51, 255)
NIGHT2 = (47, 43, 66, 255)
DUSK1 = (58, 41, 58, 255)
DUSK2 = (120, 62, 58, 255)
DUST = (90, 80, 72, 255)
SAND = (150, 120, 86, 255)
SAND_D = (104, 80, 60, 255)
CLEAR = (0, 0, 0, 0)


def new(w=64, h=64):
    return Image.new('RGBA', (w, h), CLEAR)


def rect(im, x0, y0, x1, y1, fill):
    ImageDraw.Draw(im).rectangle([x0, y0, x1, y1], fill=fill)


def ell(im, cx, cy, rx, ry, fill):
    ImageDraw.Draw(im).ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=fill)


def poly(im, pts, fill):
    ImageDraw.Draw(im).polygon([(round(x), round(y)) for x, y in pts], fill=fill)


def line(im, pts, fill, width=1):
    ImageDraw.Draw(im).line(
        [(round(x), round(y)) for x, y in pts], fill=fill, width=width
    )


def add_outline(im):
    alpha = im.getchannel('A')
    grown = alpha.filter(ImageFilter.MaxFilter(3))
    outline = Image.new('RGBA', im.size, CLEAR)
    outline.putdata(
        [
            INK if (g > 0 and a == 0) else (0, 0, 0, 0)
            for g, a in zip(grown.getdata(), alpha.getdata())
        ]
    )
    return Image.alpha_composite(outline, im)


def save(im, name, out_dir, scale=2, outline=True):
    if outline:
        im = add_outline(im)
    w, h = im.size
    big = im.resize((w * scale, h * scale), Image.Resampling.NEAREST)
    path = os.path.join(out_dir, name)
    big.save(path, optimize=True)
    print('wrote', path, os.path.getsize(path))


def leaf(im, cx, cy, angle, length, width, fill, fill_hi=None):
    ca, sa = math.cos(angle), math.sin(angle)
    tip = (cx + ca * length / 2, cy + sa * length / 2)
    tail = (cx - ca * length / 2, cy - sa * length / 2)
    s1 = (cx - sa * width / 2, cy + ca * width / 2)
    s2 = (cx + sa * width / 2, cy - ca * width / 2)
    poly(im, [tip, s1, tail, s2], fill)
    if fill_hi is not None:
        mid = (cx + ca * length * 0.05 + sa * width * 0.12, cy + sa * length * 0.05 - ca * width * 0.12)
        poly(
            im,
            [
                (tip[0] * 0.7 + mid[0] * 0.3, tip[1] * 0.7 + mid[1] * 0.3),
                (mid[0] - sa * 0.6, mid[1] + ca * 0.6),
                (mid[0] + ca * length * 0.15, mid[1] + sa * length * 0.15),
                (mid[0] + sa * 0.6, mid[1] - ca * 0.6),
            ],
            fill_hi,
        )


def wreath(im, cx, cy, rx, ry, fill=GOLD, fill_hi=GOLD_L, stem=GOLD_D, open_top=True):
    """Laurel wreath with leaves along left and right arcs."""
    start, end = (105, 255) if open_top else (80, 280)
    for side in (0, 1):
        for i in range(11):
            t = i / 10
            deg = start + (end - start) * t
            if side == 1:
                deg = 180 - deg
            a = math.radians(deg)
            px = cx + math.cos(a) * rx
            py = cy + math.sin(a) * ry * 0.92 + (2 if side == 0 else 2)
            tangent = a + math.pi / 2
            if side == 1:
                tangent = math.pi - (a + math.pi / 2)
            leaf(im, px, py, tangent, 9, 5.5, fill if i % 2 == 0 else fill_hi, fill_hi)


def grounded_shading(im, cy, rx):
    pass


# ---------------------------------------------------------------- emblems

def rank_mortal():
    im = new()
    ell(im, 32, 32, 25, 25, BRONZE)
    ell(im, 32, 32, 22, 22, BRONZE_D)
    ell(im, 32, 32, 20, 20, BRONZE)
    ell(im, 32, 32, 17, 17, OBS2)
    # Worn inner ring.
    for a in range(0, 360, 12):
        r = math.radians(a)
        ell(im, 32 + math.cos(r) * 15, 32 + math.sin(r) * 15, 1, 1, BRONZE_L)
    # Diamond.
    poly(im, [(32, 20), (42, 32), (32, 44), (22, 32)], GOLD_D)
    poly(im, [(32, 23), (39, 32), (32, 41), (25, 32)], GOLD)
    poly(im, [(32, 27), (35, 32), (32, 37), (29, 32)], OBS)
    # Cracks and wear.
    line(im, [(18, 22), (22, 25), (21, 29)], BRONZE_D)
    line(im, [(45, 41), (42, 44), (44, 47)], BRONZE_D)
    # One small sprig.
    leaf(im, 45, 47, math.radians(-50), 8, 4.5, BRONZE_L)
    leaf(im, 47, 41, math.radians(-80), 7, 4, GOLD_D)
    return im


def rank_acolyte():
    im = new()
    wreath(im, 32, 32, 25, 25, GOLD_D, GOLD, GOLD_DD, open_top=True)
    # Oil lamp.
    ell(im, 32, 42, 13, 4, BRONZE_D)
    ell(im, 32, 40, 11, 4, BRONZE)
    ell(im, 32, 37, 10, 6, GOLD)
    ell(im, 29, 35, 5, 2, GOLD_L)
    poly(im, [(22, 36), (12, 31), (13, 36), (21, 41)], GOLD)
    poly(im, [(14, 32), (12, 31), (13, 36)], GOLD_L)
    line(im, [(42, 35), (48, 33), (49, 37), (43, 40)], GOLD_D, 2)
    # Flame.
    poly(im, [(32, 17), (38, 27), (34, 34), (30, 34), (26, 27)], ORANGE)
    poly(im, [(32, 20), (36, 28), (33, 33), (30, 33), (28, 28)], AMBER)
    poly(im, [(32, 24), (34, 29), (32, 32), (30, 29)], GOLD_LL)
    rect(im, 30, 33, 34, 35, BRONZE_D)
    # Crimson accent on base.
    rect(im, 26, 45, 38, 46, CRIMSON)
    return im


def rank_spartan():
    im = new()
    # Crest.
    poly(im, [(20, 28), (22, 14), (30, 6), (38, 8), (44, 18), (45, 28)], CRIMSON)
    poly(im, [(24, 22), (28, 11), (36, 9), (41, 18)], CRIMSON_L)
    for x in range(24, 44, 4):
        line(im, [(x, 12), (x - 2, 27)], CRIMSON_D)
    rect(im, 21, 27, 44, 30, BRONZE_D)
    # Helmet dome.
    ell(im, 32, 28, 14, 14, GOLD)
    poly(im, [(18, 28), (46, 28), (44, 42), (40, 50), (36, 44), (35, 36), (29, 36), (28, 44), (24, 50), (20, 42)], GOLD)
    ell(im, 28, 22, 6, 4, GOLD_L)
    # Face opening (T shape).
    rect(im, 24, 33, 29, 36, OBS)
    rect(im, 35, 33, 40, 36, OBS)
    rect(im, 31, 33, 33, 49, OBS)
    rect(im, 29, 36, 35, 41, BRONZE_D)
    # Shading.
    line(im, [(19, 33), (20, 42), (24, 49)], GOLD_D)
    line(im, [(45, 33), (44, 42), (40, 49)], GOLD_D)
    rect(im, 21, 28, 43, 30, GOLD_D)
    # Laurel base.
    leaf(im, 24, 54, math.radians(200), 9, 4.5, GOLD)
    leaf(im, 40, 54, math.radians(-20), 9, 4.5, GOLD)
    leaf(im, 32, 56, math.radians(90), 8, 4.5, GOLD_D)
    return im


def rank_olympian():
    im = new()
    ell(im, 32, 32, 29, 29, GOLD_DD)
    ell(im, 32, 32, 27, 27, OBS2)
    ell(im, 32, 33, 19, 19, GOLD_D)
    ell(im, 32, 33, 16, 16, GOLD)
    # Rays.
    for a in range(0, 360, 30):
        r = math.radians(a)
        line(im, [(32 + math.cos(r) * 17, 33 + math.sin(r) * 17), (32 + math.cos(r) * 23, 33 + math.sin(r) * 23)], GOLD_L, 2)
    # Temple.
    poly(im, [(17, 33), (47, 33), (32, 20)], IVORY)
    poly(im, [(21, 31), (43, 31), (32, 22)], MARBLE)
    poly(im, [(32, 25), (36, 31), (28, 31)], OBS2)
    for x in (21, 26, 31, 36, 41):
        rect(im, x, 34, x + 3, 46, IVORY)
        rect(im, x + 2, 34, x + 3, 46, MARBLE)
    rect(im, 17, 46, 47, 48, MARBLE)
    rect(im, 15, 48, 49, 50, IVORY)
    rect(im, 20, 32, 44, 33, GOLD_L)
    # Full wreath on top.
    wreath(im, 32, 32, 26, 26, GOLD_L, GOLD_LL, GOLD, open_top=False)
    ell(im, 32, 12, 3, 3, CRIMSON)
    return im


def rank_titan():
    im = new()
    ell(im, 32, 32, 27, 27, BRONZE_D)
    ell(im, 32, 32, 24, 24, OBS2)
    ell(im, 32, 36, 20, 20, CRIMSON_D)
    ell(im, 32, 36, 17, 17, ORANGE)
    ell(im, 32, 36, 13, 13, GOLD)
    ell(im, 32, 36, 10, 10, GOLD_L)
    # Broad shoulders with a crimson cloak.
    poly(im, [(9, 60), (12, 46), (21, 39), (26, 45), (38, 45), (43, 39), (52, 46), (55, 60)], BRONZE_D)
    poly(im, [(12, 46), (21, 39), (26, 45), (19, 52)], BRONZE)
    poly(im, [(52, 46), (43, 39), (38, 45), (45, 52)], BRONZE)
    poly(im, [(9, 60), (12, 50), (17, 55), (16, 60)], CRIMSON)
    poly(im, [(55, 60), (52, 50), (47, 55), (48, 60)], CRIMSON)
    rect(im, 28, 40, 36, 47, BRONZE_D)
    # Dark helmet with a gold war mask and glowing eyes.
    ell(im, 32, 31, 9, 10, BRONZE_D)
    rect(im, 24, 30, 40, 43, BRONZE_D)
    poly(im, [(26, 32), (38, 32), (37, 40), (32, 45), (27, 40)], GOLD)
    poly(im, [(26, 32), (32, 32), (32, 45), (27, 40)], GOLD_D)
    rect(im, 28, 35, 31, 37, OBS)
    rect(im, 33, 35, 36, 37, OBS)
    rect(im, 29, 35, 30, 36, GOLD_LL)
    rect(im, 34, 35, 35, 36, GOLD_LL)
    rect(im, 31, 37, 33, 43, BRONZE_D)
    # Tall crown spikes.
    for x, tip_y in ((23, 20), (27, 12), (32, 7), (37, 12), (41, 20)):
        poly(im, [(x - 3, 26), (x, tip_y), (x + 3, 26)], GOLD)
        poly(im, [(x - 1, 25), (x, tip_y + 3), (x + 1, 25)], GOLD_LL)
    rect(im, 22, 24, 42, 27, GOLD_D)
    rect(im, 30, 25, 34, 26, CRIMSON)
    # Small laurel sprigs at the bottom sides.
    leaf(im, 13, 58, math.radians(200), 8, 4.5, GOLD_D)
    leaf(im, 51, 58, math.radians(-20), 8, 4.5, GOLD_D)
    return im


# ------------------------------------------------------------ environments

def pantheon_temple():
    w, h = 192, 80
    im = new(w, h)
    # Sky bands.
    rect(im, 0, 0, w, 12, NIGHT)
    rect(im, 0, 12, w, 22, NIGHT2)
    rect(im, 0, 22, w, 30, DUSK1)
    rect(im, 0, 30, w, 36, DUSK2)
    rect(im, 0, 36, w, 42, ORANGE)
    rect(im, 0, 42, w, 48, AMBER)
    # Stars.
    for x, y in ((10, 4), (24, 7), (46, 3), (70, 8), (110, 5), (132, 9), (158, 4), (180, 7), (94, 3), (144, 2)):
        rect(im, x, y, x, y, GOLD_L)
    # Sun.
    ell(im, 96, 40, 26, 26, GOLD_D)
    ell(im, 96, 40, 23, 23, GOLD)
    ell(im, 96, 40, 19, 19, GOLD_L)
    # Thin clouds.
    for x, y, ww in ((20, 18, 26), (146, 20, 30), (58, 14, 20), (116, 26, 22)):
        rect(im, x, y, x + ww, y + 1, DUSK2)
        rect(im, x + 4, y - 1, x + ww - 6, y - 1, ORANGE)
    # Distant mountains.
    poly(im, [(0, 48), (20, 34), (38, 42), (54, 30), (74, 48)], DUSK1)
    poly(im, [(118, 48), (138, 32), (154, 42), (172, 30), (192, 48)], DUSK1)
    # Hill and temple steps.
    poly(im, [(40, 80), (60, 58), (132, 58), (152, 80)], BRONZE_D)
    for i in range(5):
        y = 60 + i * 3
        x0 = 74 - i * 5
        x1 = 118 + i * 5
        rect(im, x0, y, x1, y + 2, IVORY if i % 2 == 0 else MARBLE)
        rect(im, x0, y + 2, x1, y + 2, MARBLE_D)
    # Temple body.
    rect(im, 68, 36, 124, 60, MARBLE_D)
    rect(im, 70, 38, 122, 60, MARBLE)
    # Pediment.
    poly(im, [(62, 36), (130, 36), (96, 18)], IVORY)
    poly(im, [(70, 34), (122, 34), (96, 21)], MARBLE)
    poly(im, [(62, 36), (130, 36), (130, 37), (62, 37)], GOLD_D)
    ell(im, 96, 30, 4, 4, GOLD)
    # Columns.
    for x in (72, 82, 92, 102, 112, 120):
        rect(im, x, 38, x + 4, 60, IVORY)
        rect(im, x + 3, 38, x + 4, 60, MARBLE)
        rect(im, x - 1, 37, x + 5, 38, GOLD_L)
        rect(im, x - 1, 59, x + 5, 60, MARBLE_D)
    # Dark door and shadow inside the cella.
    rect(im, 95, 46, 103, 60, OBS2)
    rect(im, 96, 47, 102, 59, OBS)
    # Foreground columns left and right.
    for x in (4, 16, 170, 182):
        rect(im, x, 30, x + 8, 80, BRONZE_D)
        rect(im, x + 1, 30, x + 4, 80, BRONZE)
        rect(im, x - 1, 28, x + 9, 30, GOLD_D)
        rect(im, x + 1, 30, x + 2, 80, BRONZE_L)
    # Cypress silhouettes.
    for x, top in ((30, 44), (154, 46)):
        poly(im, [(x, top), (x + 5, 58), (x - 5, 58)], OBS2)
        rect(im, x - 1, 56, x + 1, 66, OBS2)
    # Ground.
    rect(im, 0, 66, w, 80, OBS2)
    rect(im, 0, 66, w, 68, DUST)
    for x in range(0, w, 18):
        rect(im, x, 72, x + 10, 73, OBS)
    # Tiny figures on the steps.
    for x, y in ((84, 68), (108, 68), (70, 73), (120, 74)):
        rect(im, x, y - 4, x + 1, y, CRIMSON_D)
        rect(im, x, y - 6, x + 1, y - 5, GOLD_D)
    return im


def arena_environment():
    w, h = 192, 80
    im = new(w, h)
    rect(im, 0, 0, w, h, NIGHT)
    # Wall bands.
    rect(im, 0, 4, w, 62, DUST)
    rect(im, 0, 4, w, 8, BRONZE_L)
    # Three tiers of arches.
    for tier, (y0, y1) in enumerate(((10, 24), (28, 42), (46, 60))):
        rect(im, 0, y0 - 3, w, y0 - 1, BRONZE_D)
        for x in range(-4, w, 24):
            left = x + tier * 4
            # Arch opening: dark rounded top.
            rect(im, left, y0 + 5, left + 14, y1, OBS2)
            ell(im, left + 7, y0 + 5, 7, 7, OBS2)
            rect(im, left + 2, y0 + 5, left + 12, y0 + 6, OBS2)
            # Stone arch frame.
            line(im, [(left - 1, y1), (left - 1, y0 + 5)], INK, 1)
            line(im, [(left + 15, y1), (left + 15, y0 + 5)], INK, 1)
            ell(im, left + 7, y0 + 5, 8, 8, DUST)
            ell(im, left + 7, y0 + 5, 7, 7, OBS2)
            rect(im, left, y0 + 6, left + 14, y1, DUST)
            rect(im, left, y0 + 6, left + 14, y1, OBS2)
            # Light inside a few arches.
            if (x // 24 + tier) % 3 == 0:
                rect(im, left + 4, y0 + 10, left + 10, y1, BRONZE_D)
        rect(im, 0, y1, w, y1 + 2, BRONZE_L)
        rect(im, 0, y1 + 2, w, y1 + 3, BRONZE_D)
    # Torches.
    for x, y in ((28, 36), (92, 36), (156, 36), (60, 54), (132, 54)):
        rect(im, x - 1, y, x + 1, y + 6, BRONZE_D)
        ell(im, x, y - 2, 3, 4, ORANGE)
        ell(im, x, y - 3, 2, 3, AMBER)
        ell(im, x, y - 2, 1, 2, GOLD_LL)
    # Crimson banners.
    for x in (46, 76, 108, 140, 170):
        rect(im, x, 9, x + 5, 26, CRIMSON)
        poly(im, [(x, 26), (x + 2, 29), (x + 5, 26)], CRIMSON)
        rect(im, x, 12, x + 5, 13, GOLD_D)
        rect(im, x + 2, 15, x + 3, 20, GOLD)
    # Arena floor.
    rect(im, 0, 60, w, h, SAND_D)
    rect(im, 0, 60, w, 62, DUST)
    for y in (66, 72, 78):
        rect(im, 0, y, w, y + 1, SAND)
    rect(im, 0, 63, w, 64, SAND)
    # Gate arch at bottom centre.
    rect(im, 84, 58, 108, 80, OBS)
    ell(im, 96, 58, 12, 12, OBS)
    rect(im, 84, 58, 108, 80, OBS)
    line(im, [(84, 80), (84, 58)], GOLD_D, 1)
    line(im, [(108, 80), (108, 58)], GOLD_D, 1)
    # Sand glow from torches.
    for x, y in ((28, 68), (92, 68), (156, 68)):
        rect(im, x - 6, y, x + 6, y + 1, SAND)
    # Tiny gladiator silhouettes.
    for x, y in ((40, 70), (74, 74), (124, 73), (150, 69)):
        rect(im, x, y - 6, x + 2, y, OBS2)
        rect(im, x, y - 8, x + 2, y - 7, GOLD_D)
        rect(im, x - 2, y - 5, x - 1, y - 3, CRIMSON_D)
    return im


# ----------------------------------------------------------- achievements

def achievement_laurel():
    im = new()
    wreath(im, 32, 30, 24, 24, GOLD, GOLD_L, GOLD_D, open_top=False)
    poly(im, [(22, 50), (32, 46), (42, 50), (38, 56), (32, 52), (26, 56)], CRIMSON)
    poly(im, [(22, 50), (32, 46), (32, 52), (26, 56)], CRIMSON_L)
    ell(im, 32, 30, 3, 3, GOLD_LL)
    return im


def achievement_thunderbolt():
    im = new()
    ell(im, 32, 32, 27, 27, BRONZE_D)
    ell(im, 32, 32, 24, 24, OBS2)
    ell(im, 32, 32, 21, 21, BRONZE_D)
    ell(im, 32, 32, 18, 18, OBS)
    # Bolt.
    poly(im, [(36, 10), (20, 34), (30, 34), (26, 54), (44, 28), (33, 28)], GOLD)
    poly(im, [(35, 14), (24, 32), (32, 32), (29, 46)], GOLD_L)
    # Sparks.
    for x, y in ((14, 18), (48, 44), (46, 16), (16, 46)):
        rect(im, x, y, x + 1, y + 1, GOLD_LL)
    return im


def achievement_gladius():
    im = new()
    ell(im, 32, 34, 24, 24, BRONZE)
    ell(im, 32, 34, 21, 21, BRONZE_D)
    ell(im, 32, 34, 18, 18, BRONZE)
    ell(im, 32, 34, 15, 15, GOLD_D)
    ell(im, 32, 34, 12, 12, BRONZE_D)
    # Sword.
    poly(im, [(32, 6), (37, 28), (35, 36), (29, 36), (27, 28)], IVORY)
    poly(im, [(32, 6), (34, 28), (33, 36), (32, 36)], MARBLE)
    rect(im, 23, 36, 41, 40, GOLD)
    rect(im, 23, 38, 41, 39, GOLD_D)
    rect(im, 30, 40, 34, 50, CRIMSON)
    for y in range(42, 50, 3):
        rect(im, 30, y, 34, y, CRIMSON_D)
    ell(im, 32, 52, 4, 4, GOLD)
    ell(im, 31, 51, 2, 2, GOLD_L)
    return im


# -------------------------------------------------------------- empty art

def empty_personal_records():
    im = new()
    # Pedestal.
    rect(im, 18, 50, 46, 55, MARBLE)
    rect(im, 22, 44, 42, 50, IVORY)
    rect(im, 25, 34, 39, 44, MARBLE)
    rect(im, 25, 34, 29, 44, IVORY)
    rect(im, 23, 32, 41, 34, IVORY)
    # Cold brazier.
    poly(im, [(19, 24), (45, 24), (40, 32), (24, 32)], BRONZE)
    rect(im, 18, 22, 46, 24, BRONZE_L)
    rect(im, 21, 23, 43, 24, BRONZE_D)
    for x in (26, 31, 37):
        ell(im, x, 23, 2, 1, OBS)
    rect(im, 28, 32, 36, 34, BRONZE_D)
    # Fallen leaf and dust.
    leaf(im, 50, 53, math.radians(-20), 9, 4.5, GOLD_D)
    leaf(im, 12, 48, math.radians(40), 7, 4, BRONZE_L)
    return im


def empty_workout_history():
    im = new()
    # Floor.
    rect(im, 4, 46, 60, 54, OBS2)
    rect(im, 4, 44, 60, 46, DUST)
    for x in range(8, 60, 12):
        rect(im, x, 50, x + 6, 51, OBS)
    # Barbell.
    rect(im, 8, 33, 56, 36, GOLD_D)
    rect(im, 8, 34, 56, 35, GOLD)
    for x in (18, 24):
        ell(im, x, 34, 7, 11, BRONZE_D)
        ell(im, x, 34, 5, 9, BRONZE)
        ell(im, x, 34, 2, 4, GOLD_D)
    for x in (46, 40):
        ell(im, x, 34, 7, 11, BRONZE_D)
        ell(im, x, 34, 5, 9, BRONZE)
        ell(im, x, 34, 2, 4, GOLD_D)
    rect(im, 10, 31, 13, 38, GOLD_D)
    rect(im, 51, 31, 54, 38, GOLD_D)
    # Dust specks.
    for x, y in ((14, 42), (30, 40), (48, 41), (36, 44)):
        rect(im, x, y, x, y, DUST)
    return im


def empty_challenges():
    im = new()
    # Scroll.
    rect(im, 14, 20, 46, 50, IVORY)
    rect(im, 14, 20, 46, 22, MARBLE)
    ell(im, 14, 22, 5, 5, GOLD_D)
    ell(im, 14, 22, 3, 3, GOLD)
    ell(im, 46, 22, 5, 5, GOLD_D)
    ell(im, 46, 22, 3, 3, GOLD)
    rect(im, 14, 48, 46, 50, MARBLE_D)
    # Lines of writing.
    for y, x1 in ((28, 40), (33, 42), (38, 36)):
        rect(im, 20, y, x1, y + 1, MARBLE_D)
    # Wax seal.
    ell(im, 36, 44, 4, 4, CRIMSON)
    ell(im, 35, 43, 2, 2, CRIMSON_L)
    # Hourglass hint.
    poly(im, [(50, 24), (58, 24), (54, 30)], GOLD_D)
    poly(im, [(50, 38), (58, 38), (54, 32)], GOLD_D)
    rect(im, 49, 22, 59, 24, GOLD)
    rect(im, 49, 38, 59, 40, GOLD)
    return im


def empty_new_user():
    im = new()
    # Sunrise.
    ell(im, 32, 34, 24, 24, GOLD_D)
    ell(im, 32, 34, 20, 20, GOLD)
    ell(im, 32, 34, 15, 15, GOLD_L)
    for a in range(200, 341, 20):
        r = math.radians(a)
        line(im, [(32 + math.cos(r) * 22, 34 + math.sin(r) * 22), (32 + math.cos(r) * 28, 34 + math.sin(r) * 28)], GOLD_D, 2)
    # Temple steps rising to the centre.
    for i, y in enumerate((56, 50, 44)):
        x0, x1 = 10 + i * 5, 54 - i * 5
        rect(im, x0, y, x1, y + 5, IVORY if i % 2 == 0 else MARBLE)
        rect(im, x0, y + 4, x1, y + 5, MARBLE_D)
    # Temple door.
    rect(im, 24, 28, 40, 44, MARBLE)
    rect(im, 27, 31, 37, 44, OBS)
    ell(im, 32, 31, 5, 5, OBS)
    poly(im, [(20, 28), (44, 28), (32, 18)], IVORY)
    poly(im, [(25, 26), (39, 26), (32, 20)], MARBLE)
    # Cypress on the sides.
    for x in (6, 58):
        poly(im, [(x, 30), (x + 4, 54), (x - 4, 54)], OBS2)
        rect(im, x - 1, 52, x + 1, 62, OBS2)
    # Hooded initiate seen from behind.
    rect(im, 29, 42, 35, 60, IVORY)
    ell(im, 32, 39, 5, 5, MARBLE)
    rect(im, 28, 40, 36, 43, IVORY)
    rect(im, 29, 50, 35, 52, GOLD_D)
    rect(im, 30, 52, 31, 62, BRONZE_D)
    rect(im, 33, 52, 34, 62, BRONZE_D)
    # Staff.
    rect(im, 39, 36, 40, 62, GOLD_D)
    ell(im, 39, 35, 2, 2, GOLD)
    return im


def main():
    out_dir = sys.argv[1]
    os.makedirs(out_dir, exist_ok=True)
    emblems = {
        'rank_mortal.png': rank_mortal,
        'rank_acolyte.png': rank_acolyte,
        'rank_spartan.png': rank_spartan,
        'rank_olympian.png': rank_olympian,
        'rank_titan.png': rank_titan,
    }
    for name, fn in emblems.items():
        save(fn(), name, out_dir, scale=2)
    save(pantheon_temple(), 'pantheon_temple.png', out_dir, scale=2, outline=False)
    save(arena_environment(), 'arena_environment.png', out_dir, scale=2, outline=False)
    small = {
        'achievement_laurel.png': achievement_laurel,
        'achievement_thunderbolt.png': achievement_thunderbolt,
        'achievement_gladius.png': achievement_gladius,
        'empty_personal_records.png': empty_personal_records,
        'empty_workout_history.png': empty_workout_history,
        'empty_challenges.png': empty_challenges,
        'empty_new_user.png': empty_new_user,
    }
    for name, fn in small.items():
        save(fn(), name, out_dir, scale=2)


if __name__ == '__main__':
    main()
