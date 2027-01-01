"""Crops, keys out the magenta background, and downsizes AI pixel art.

Usage: python tool/pixel_art/process_ai_assets.py <raw_dir> <out_dir>

The raw files are 1024x1024 AI images drawn on a pure #FF00FF background.
Each file is cropped to the emblem, resized with nearest-neighbour sampling,
and quantised to a small palette so files stay small and pixel edges stay hard.
"""

import os
import sys

from PIL import Image

MAPPING = {
    'gladiator.jpg': 'rank_gladiator.png',
    'centurion.jpg': 'rank_centurion.png',
    'demigod.jpg': 'rank_demigod.png',
}


def key_magenta(src, dst, size=128, colors=28):
    im = Image.open(src).convert('RGB')
    px = im.load()
    w, h = im.size
    # The dominant background colour is read from the image corners. The
    # generator does not always hit pure #FF00FF, so match by distance.
    corners = [px[2, 2], px[w - 3, 2], px[2, h - 3], px[w - 3, h - 3]]
    bg = tuple(sum(c[i] for c in corners) // len(corners) for i in range(3))
    out = Image.new('RGBA', (w, h))
    op = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            distance = ((r - bg[0]) ** 2 + (g - bg[1]) ** 2 + (b - bg[2]) ** 2) ** 0.5
            if distance < 100:
                op[x, y] = (0, 0, 0, 0)
            else:
                op[x, y] = (r, g, b, 255)
    bbox = out.getbbox()
    out = out.crop(bbox)
    w2, h2 = out.size
    side = int(max(w2, h2) * 1.08)
    canvas = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    canvas.paste(out, ((side - w2) // 2, (side - h2) // 2), out)
    small = canvas.resize((size, size), Image.Resampling.NEAREST)
    alpha = small.getchannel('A').point(lambda a: 255 if a > 128 else 0)
    quant = (
        small.convert('RGB')
        .quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
        .convert('RGBA')
    )
    quant.putalpha(alpha)
    quant.save(dst, optimize=True)
    print('wrote', dst, os.path.getsize(dst))


def main():
    raw_dir, out_dir = sys.argv[1], sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    for src_name, dst_name in MAPPING.items():
        src = os.path.join(raw_dir, src_name)
        if os.path.exists(src):
            key_magenta(src, os.path.join(out_dir, dst_name))


if __name__ == '__main__':
    main()
