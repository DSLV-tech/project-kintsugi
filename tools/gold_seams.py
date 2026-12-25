# /// script
# dependencies = ["pillow", "numpy"]
# ///
"""The gold in Elia's body, traced on the title and intro paintings, for the heartbeat
that runs along it (scripts/ui/gold_seams.gd).

    uv run tools/gold_seams.py

Reads assets/art/<name>.png, writes assets/art/<name>_seams.png, same size: red is how
much a texel is gold (a seam, or the faint halo round it), green how far it lies from the
heart along the seams, in texels / 2. Colour alone cannot tell the gold from skin and
pillow, so the seams are traced by hand; if a painting is redone, trace them again.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ART = Path(__file__).resolve().parent.parent / "assets" / "art"
HALO = 4  # texels round a seam


def skin(line):
    """A seam on bare skin: thin, and only its lightest texels, or the skin would light up."""
    return ("skin", line)


# Per painting: lines of (x, y) texels. Each starts where it leaves an earlier one, or, as
# (distance, line), that far from the heart. The first starts at the heart.
LINES = {
    "title": [
        [(990, 335), (990, 326), (980, 312), (976, 301)],
        [(990, 326), (1003, 315)],
        [(990, 335), (978, 344), (974, 352), (969, 358)],
        [(978, 344), (970, 341)],
        [(990, 335), (996, 348), (1002, 356), (996, 368), (987, 381), (978, 390)],
        (150, [(921, 447), (912, 434), (906, 426)]),  # the current round his hands
        (150, [(1072, 450), (1082, 442), (1094, 437), (1100, 416)]),
        (165, [(1094, 437), (1080, 430)]),
        (230, [(950, 542), (958, 550), (966, 547)]),  # knees
        (230, [(1035, 550), (1046, 551), (1054, 544)]),
    ],
    "intro": [
        [(540, 300), (540, 284), (540, 266), (545, 250), (555, 238), (570, 222), (579, 206), (584, 185), (585, 158)],
        [(574, 214), (571, 200), (567, 185), (565, 168), (565, 146)],
        [(574, 214), (577, 232), (576, 250), (570, 268)],
        [(540, 299), (528, 292), (515, 293), (500, 293), (482, 290), (470, 291), (458, 284)],
        [(500, 293), (483, 283)],
        [(515, 293), (496, 298)],
        [(540, 299), (552, 300), (572, 301), (590, 305)],
        [(570, 301), (580, 312), (588, 322)],
        [(540, 300), (541, 320), (546, 332), (543, 345), (547, 358), (546, 376)],
        [(540, 311), (525, 322), (519, 335), (519, 346), (508, 357)],
        [(546, 331), (576, 331)],
        # Neck and face.
        skin([(458, 284), (463, 278), (463, 266), (456, 258), (452, 252), (451, 233), (452, 221), (460, 210), (458, 196)]),
        skin([(463, 266), (479, 276)]),
        skin([(451, 233), (443, 233), (434, 226)]),
        skin([(451, 233), (462, 243), (468, 251)]),
        # The cables: neck, temple, jaw.
        [(463, 270), (430, 270), (410, 278), (390, 284), (370, 283), (350, 276), (335, 262), (322, 243), (313, 222),
         (306, 200), (302, 170), (301, 138)],
        [(434, 226), (420, 228), (405, 240), (392, 246), (375, 247), (360, 240), (348, 225), (343, 205), (344, 180),
         (347, 155), (347, 138)],
        [(468, 251), (498, 251), (510, 240), (520, 222), (524, 200), (522, 175), (519, 140), (518, 88)],
        # The near arm, and the cable at its wrist.
        skin([(508, 357), (480, 350), (471, 346), (474, 377)]),
        [(546, 376), (537, 386), (522, 392), (512, 410), (503, 430), (495, 455), (483, 480), (468, 498), (448, 508),
         (430, 503), (412, 485), (400, 460), (392, 430), (390, 400), (393, 370), (402, 350), (415, 341)],
        skin([(537, 386), (560, 390), (570, 400), (577, 412)]),
        skin([(570, 400), (600, 400), (609, 418)]),
    ],
}


def points(line):
    """The line's texels, half a texel apart, and how far along it each is."""
    out, run = [], 0.0
    for (x0, y0), (x1, y1) in zip(line, line[1:]):
        d = float(np.hypot(x1 - x0, y1 - y0))
        n = max(1, int(d * 2))
        out += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n, run + d * i / n) for i in range(n)]
        run += d
    return np.array(out + [(*line[-1], run)])


def trace(name):
    art = np.asarray(Image.open(ART / f"{name}.png").convert("RGB")).astype(float) / 255
    h, w = art.shape[:2]
    light = art.max(axis=2)
    warm = art[..., 0] - art[..., 2]
    near = np.full((h, w), 99.0)
    bare = np.zeros((h, w), bool)
    far = np.zeros((h, w))
    placed = None
    for entry in LINES[name]:
        start, line = entry if isinstance(entry, tuple) else (None, entry)
        on_skin = start == "skin"
        start = None if on_skin else start
        p = points(line)
        if start is None:
            start = 0.0
            if placed is not None:
                gap = np.hypot(placed[:, 0] - line[0][0], placed[:, 1] - line[0][1])
                start = placed[gap.argmin(), 2] + gap.min()
        p[:, 2] += start
        p = np.column_stack([p, np.full(len(p), on_skin)])
        placed = p if placed is None else np.concatenate([placed, p])
    r = HALO + 3
    for x, y, d, on_skin in placed:
        x0, y0 = max(0, int(x) - r), max(0, int(y) - r)
        yy, xx = np.mgrid[y0:min(h, y0 + 2 * r + 1), x0:min(w, x0 + 2 * r + 1)]
        q = np.hypot(xx - x, yy - y)
        closer = q < near[yy, xx]
        near[yy, xx] = np.where(closer, q, near[yy, xx])
        far[yy, xx] = np.where(closer, d, far[yy, xx])
        bare[yy, xx] = np.where(closer, on_skin > 0, bare[yy, xx])
    seam = np.where(bare, (near <= 0.8) | ((near <= 2) & (light > 0.8)), (near <= 3.2) & (light > 0.55) & (warm > 0.1))
    halo = np.where(bare, 0.0, np.clip(1 - near / (HALO + 2), 0, 1) * 0.3)
    red = np.where(seam, light, halo)
    out = np.zeros((h, w, 3), np.uint8)
    out[..., 0] = np.round(red * 255)
    out[..., 1] = np.clip(np.round(far / 2), 0, 255) * (red > 0)
    Image.fromarray(out).save(ART / f"{name}_seams.png", optimize=True)
    print(f"{name}_seams.png: {int(seam.sum())} gold texels, farthest {far.max():.0f}")


for name in LINES:
    trace(name)
