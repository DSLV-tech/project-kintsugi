# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""The Centralino's masonry, decals and backdrop animations: small enamelled tiles edged in
steel, cable trays under the ceilings, bakelite and dull brown trim.
uv run -q tools/wings/centralino.py   (from the repo root)"""

import math

from PIL import ImageDraw

from wing_art import *

rng = np.random.default_rng(1931)

# --- Palette ------------------------------------------------------------------
INK, GROUT = (13, 19, 21), (21, 29, 32)
TILE = [(33, 45, 50), (37, 50, 55), (41, 55, 60), (46, 61, 65)]  # enamel, dark to light
GLAZE, GLINT = (58, 75, 79), (78, 97, 99)
STEEL = [(44, 55, 57), (62, 76, 77), (84, 101, 99), (108, 127, 122), (134, 152, 144)]
BROWN = [(30, 25, 23), (43, 35, 31), (58, 47, 40), (76, 62, 52), (98, 82, 68)]  # bakelite, old brass
MORTAR = [(24, 27, 27), (34, 37, 36), (45, 48, 45), (58, 61, 56)]
RUST = [(44, 32, 28), (62, 41, 33), (82, 53, 40)]
BONE = [(96, 96, 84), (124, 122, 105), (150, 147, 126)]
WIRES = [((58, 34, 32), (88, 50, 44)), ((32, 52, 54), (56, 84, 84)), ((56, 52, 42), (92, 86, 68))]


def cell(w, h):
    return np.zeros((h, w, 4), np.uint8)


def px(a, x, y, c, alpha=255):
    if 0 <= y < a.shape[0] and 0 <= x < a.shape[1]:
        a[y, x] = (*c, alpha) if a.shape[2] == 4 else c


def rect(a, x, y, w, h, c):
    for j in range(max(0, y), min(a.shape[0], y + h)):
        for i in range(max(0, x), min(a.shape[1], x + w)):
            px(a, i, j, c)


def line(a, pts, c):
    """One-texel polyline."""
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        for k in range(int(n) + 1):
            px(a, round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n), c)


def cable(a, pts, dark, light, width=3):
    """A round cable along dense points: ink outline, body, lit on its upper left."""
    pts = [(round(x), round(y)) for x, y in pts]
    r = width // 2
    for x, y in pts:
        rect(a, x - r - 1, y - r - 1 + (width == 2), width + 2, width + 2 - (width == 2), INK)
    for x, y in pts:
        rect(a, x - r, y - r, width, width, dark)
    for x, y in pts:
        px(a, x - (r > 0), y - (r > 0), light)


def sag(x0, y0, x1, y1, depth, n=80):
    return [(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + depth * 4 * t * (1 - t))
            for t in (k / n for k in range(n + 1))]


# --- Masonry: small enamelled tiles, 10 x 3 in a repeat of 125 x 32 ------------
W, H = BRICKS[2], BRICKS[3]
XS = [round(i * 12.5) for i in range(11)]
YS = [0, 11, 22, 32]


def enamel(a, i, j, tones, glaze, glint=False):
    x0, x1, y0, y1 = XS[i], XS[i + 1] - 1, YS[j], YS[j + 1] - 1
    rect(a, x0, y0, x1 - x0, y1 - y0, tones[1])
    rect(a, x0, y1 - 3, x1 - x0, 2, tones[0])
    rect(a, x0 + 1, y0 + 1, x1 - x0 - 3, 3, tones[2])
    rect(a, x0, y0, x1 - x0 - 1, 1, glaze)  # the rounded edge catches the light
    rect(a, x0, y0 + 1, 1, y1 - y0 - 3, tones[2])
    rect(a, x0, y1 - 1, x1 - x0, 1, tuple(int(c * 0.8) for c in tones[0]))
    for x, y in ((x0, y0), (x1 - 1, y0), (x0, y1 - 1), (x1 - 1, y1 - 1)):
        px(a, x, y, GROUT)
    if glint:
        line(a, [(x0 + 2, y0 + 4), (x0 + 4, y0 + 2)], GLINT)


def plain():
    p = np.zeros((H, W, 3), np.uint8)
    p[:] = GROUT
    r = np.random.default_rng(4)
    for j in range(3):
        for i in range(10):
            s = int(r.choice([0, 0, 1]))
            enamel(p, i, j, TILE[s:s + 3], GLAZE, r.random() < 0.13)
    return p


def lost(p, tiles):
    """Fallen tiles: the mortar bed with the comb's ridges, in the shadow of what is above."""
    for i, j in tiles:
        x0, x1, y0, y1 = XS[i], XS[i + 1] - 1, YS[j], YS[j + 1] - 1
        rect(p, x0, y0, x1 - x0, y1 - y0, MORTAR[1])
        for y in range(y0 + 2, y1, 3):
            for x in range(x0, x1):
                if rng.random() < 0.8:
                    px(p, x, y, MORTAR[2])
                if rng.random() < 0.5:
                    px(p, x, y + 1, MORTAR[0])
        if (i, j - 1) not in tiles:
            rect(p, x0, y0, x1 - x0, 2, INK)
        if (i - 1, j) not in tiles:
            rect(p, x0, y0, 1, y1 - y0, INK)
        if (i, j + 1) not in tiles:
            rect(p, x0 + 1, y1 - 1, x1 - x0 - 2, 1, MORTAR[3])


def chip(p, i, j, corner):
    """A corner broken off a tile."""
    x = XS[i] if corner[0] < 0 else XS[i + 1] - 2
    y = YS[j] if corner[1] < 0 else YS[j + 1] - 2
    for d in range(5):
        for k in range(5 - d):
            px(p, x - corner[0] * k, y - corner[1] * d, MORTAR[1] if k < 4 - d else INK)


def crack(p, pts):
    line(p, [(x + 1, y + 1) for x, y in pts], GLAZE)
    line(p, pts, INK)


def stain(p, x, y, n, w=3):
    for k in range(w):
        m = int(n * (0.5 + rng.random() * 0.5)) if k != w // 2 else n
        for d in range(m):
            if y + d < p.shape[0]:
                c = np.array(p[y + d, x + k, :3], float)
                t = 0.6 * (1 - d / n) + 0.15
                p[y + d, x + k, :3] = (c * (1 - t) + np.array(RUST[1 + (d < 3)]) * t).astype(np.uint8)


def lip():
    """The floor's edge, first row outermost: a bullnose course, then a dull brown listel."""
    a = np.zeros((16, W, 3), np.uint8)
    rows = [STEEL[4], STEEL[4], STEEL[3], STEEL[3], STEEL[2], STEEL[2], STEEL[2], STEEL[1], STEEL[1],
            STEEL[0], INK, BROWN[3], BROWN[2], BROWN[1], INK, GROUT]
    a[:] = np.array(rows)[:, None]
    for x in range(12, W, 25):
        rect(a, x, 0, 1, 10, STEEL[0])
        rect(a, x, 2, 1, 8, INK)
        rect(a, x + 1, 1, 1, 6, STEEL[4])
        rect(a, x - 1, 2, 1, 7, STEEL[1])
    r = np.random.default_rng(8)
    for _ in range(26):  # wear on the glaze
        x, y = int(r.integers(3, W - 6)), int(r.integers(2, 8))
        rect(a, x, y, int(r.integers(2, 5)), 1, STEEL[int(r.integers(1, 4))])
    for x in range(24, W, 50):  # pins of the listel
        px(a, x, 12, BROWN[4])
        px(a, x, 13, BROWN[0])
    return a


def underside():
    """A perforated cable tray along the ceiling, a cable slung below it; last row outermost."""
    a = np.zeros((16, W, 3), np.uint8)
    rows = [GROUT, INK, STEEL[2], STEEL[1], STEEL[0], STEEL[0], STEEL[0], STEEL[0], (34, 43, 45), INK,
            BROWN[2], BROWN[3], BROWN[2], BROWN[1], BROWN[0], INK]
    a[:] = np.array(rows)[:, None]
    for x in XS[:-1]:
        rect(a, x + 3, 5, 6, 2, INK)
        rect(a, x + 3, 7, 6, 1, STEEL[1])
    for x in (31, 93):  # straps holding the cable
        rect(a, x - 1, 3, 5, 13, INK)
        rect(a, x, 3, 3, 12, STEEL[1])
        rect(a, x, 3, 1, 12, STEEL[2])
    return a


def pillar():
    """A steel corner guard over the tiles' cut edge; first column outermost."""
    a = np.zeros((H, 16, 3), np.uint8)
    cols = [INK, STEEL[2], STEEL[3], STEEL[2], STEEL[1], STEEL[1], STEEL[0], INK]
    a[:, :8] = np.array(cols)[None]
    a[:, 8:] = GROUT
    for j in range(3):
        y0, y1 = YS[j], YS[j + 1] - 1
        rect(a, 8, y0, 7, y1 - y0, TILE[1])
        rect(a, 8, y0, 7, 1, GLAZE)
        rect(a, 8, y1 - 2, 7, 2, TILE[0])
    rect(a, 3, 15, 3, 3, INK)  # a screw
    rect(a, 3, 15, 2, 2, STEEL[3])
    r = np.random.default_rng(5)
    for _ in range(9):
        rect(a, int(r.integers(1, 5)), int(r.integers(2, 28)), 1, int(r.integers(2, 4)), STEEL[int(r.integers(1, 4))])
    return a


def chunk(p, l, u, s):
    """The whole sheet from one repeat of each part, everything wrapped to fill the chunk."""
    h, w = CHUNK
    a = np.zeros((h, w, 4), np.uint8)
    bx, by = BRICKS[:2]
    ys, xs = (np.arange(h) - by) % H, (np.arange(w) - bx) % W
    a[..., :3] = p[ys][:, xs]
    a[:, LEFT_COLS[0]:LEFT_COLS[1], :3] = s[ys]
    a[:, RIGHT_COLS[0]:RIGHT_COLS[1], :3] = (s[ys][:, ::-1] * 0.9).astype(np.uint8)
    a[LIP_ROWS[0]:LIP_ROWS[1], :, :3] = l[:, xs]
    a[UNDER_ROWS[0]:UNDER_ROWS[1], :, :3] = u[:, xs]
    a[LIP_ROWS[0]:UNDER_ROWS[1], LEFT_COLS[0]:RIGHT_COLS[1], 3] = 255
    return a


def variant(edit):
    parts = [plain(), lip(), underside(), pillar()]
    keep = [q.copy() for q in parts]
    edit(*parts)
    p, l, u, s = parts
    p[0], p[-1], p[:, 0], p[:, -1] = keep[0][0], keep[0][-1], keep[0][:, 0], keep[0][:, -1]
    for q, k in ((l, keep[1]), (u, keep[2])):
        q[:, 0], q[:, -1] = k[:, 0], k[:, -1]
    s[0], s[-1] = keep[3][0], keep[3][-1]
    return chunk(*parts)


def v_cracked(p, l, u, s):
    crack(p, [(28, 2), (33, 8), (31, 13), (38, 19), (36, 25), (41, 29)])
    crack(p, [(38, 19), (45, 21), (49, 18)])
    chip(p, 6, 1, (1, -1))
    chip(p, 8, 2, (-1, 1))
    line(l, [(52, 1), (54, 4), (53, 9)], INK)
    line(l, [(53, 1), (55, 4), (54, 9)], STEEL[4])
    rect(s, 2, 8, 2, 3, STEEL[1])


def v_fallen(p, l, u, s):
    lost(p, [(4, 0), (4, 1), (5, 1)])
    chip(p, 3, 1, (1, 1))
    chip(p, 6, 1, (-1, -1))
    crack(p, [(74, 14), (80, 17), (84, 15)])
    rect(l, 78, 0, 5, 2, STEEL[0])  # the edge is broken here
    rect(l, 79, 2, 3, 1, INK)
    rect(u, 60, 12, 8, 2, BROWN[1])
    stain(s, 9, 6, 16, 4)


def v_rust(p, l, u, s):
    stain(p, 21, 1, 24, 3)
    stain(p, 27, 1, 14, 2)
    stain(p, 96, 11, 18, 4)
    stain(l, 20, 1, 12, 4)
    stain(l, 97, 1, 9, 3)
    for x in (45, 82):
        rect(u, x, 3, 7, 3, RUST[1])
        rect(u, x + 2, 3, 3, 6, RUST[0])
    stain(s, 2, 18, 13, 3)


def v_patched(p, l, u, s):
    """Tiles from another batch put in where the first ones fell."""
    other = [(43, 47, 45), (50, 55, 52), (57, 62, 58)]
    enamel(p, 2, 1, other, (74, 80, 74))
    enamel(p, 7, 0, other, (74, 80, 74))
    enamel(p, 7, 1, [(38, 34, 32), (45, 40, 37), (53, 47, 42)], (66, 58, 51))
    lost(p, [(3, 2)])
    chip(p, 2, 1, (1, 1))
    rect(l, 88, 0, 24, 10, STEEL[0])  # a steel strap over a broken length of edge
    rect(l, 88, 0, 24, 2, STEEL[4])
    rect(l, 89, 2, 22, 5, STEEL[2])
    for x in (91, 107):
        rect(l, x, 3, 2, 2, INK)
    rect(s, 3, 15, 3, 3, INK)  # the screw is gone


def v_crazed(p, l, u, s):
    crack(p, [(64, 3), (70, 9), (78, 11), (86, 17), (94, 18), (101, 24), (109, 26)])
    crack(p, [(78, 11), (80, 5), (85, 2)])
    crack(p, [(94, 18), (92, 24), (95, 29)])
    lost(p, [(8, 1)])
    enamel(p, 1, 2, [(28, 38, 42), (31, 42, 46), (35, 47, 51)], TILE[3])
    line(l, [(35, 0), (33, 3), (36, 6), (35, 9)], INK)
    rect(s, 1, 22, 2, 4, STEEL[0])


# --- Things set into the blocks ------------------------------------------------
def shadowed(a, x, y, w, h):
    """The dark a mounted thing throws below and to its right."""
    rect(a, x + 1, y + 1, w + 1, h + 1, INK)


def screw(a, x, y):
    rect(a, x, y, 2, 2, STEEL[2])
    px(a, x + 1, y + 1, INK)


def f_vent():
    a = cell(*FACE)
    shadowed(a, 16, 19, 32, 26)
    rect(a, 16, 19, 32, 26, STEEL[0])
    rect(a, 16, 19, 32, 1, STEEL[2])
    rect(a, 16, 20, 1, 24, STEEL[1])
    rect(a, 19, 22, 26, 20, INK)
    for y in range(23, 41, 4):
        rect(a, 20, y, 24, 1, STEEL[1])
        rect(a, 20, y + 1, 24, 1, (34, 43, 45))
    rect(a, 31, 28, 9, 1, INK)  # a bent louver
    line(a, [(31, 27), (36, 29), (40, 30)], STEEL[1])
    for x, y in ((17, 20), (45, 20), (17, 42), (45, 42)):
        px(a, x, y, INK)
    stain4(a, 41, 44, 8)
    return a


def stain4(a, x, y, n):
    for k in range(3):
        for d in range(n - abs(k - 1) * 3):
            px(a, x + k, y + d, RUST[0 if d > n // 2 else 1], 150)


def f_junction():
    """A bakelite junction box, its conduit going into the wall above and below."""
    a = cell(*FACE)
    for y0, y1 in ((12, 22), (42, 53)):
        rect(a, 27, y0, 7, y1 - y0, INK)
        rect(a, 28, y0, 5, y1 - y0, STEEL[0])
        rect(a, 29, y0, 1, y1 - y0, STEEL[2])
    for y in (11, 53):  # where the conduit enters the wall
        rect(a, 26, y, 9, 2, INK)
    shadowed(a, 19, 21, 24, 22)
    rect(a, 19, 21, 24, 22, BROWN[2])
    rect(a, 20, 21, 22, 1, BROWN[4])
    rect(a, 19, 22, 1, 20, BROWN[3])
    rect(a, 20, 40, 22, 3, BROWN[1])
    rect(a, 23, 25, 16, 14, BROWN[1])
    rect(a, 23, 25, 16, 1, BROWN[0])
    rect(a, 24, 26, 14, 12, BROWN[2])
    rect(a, 25, 27, 7, 1, BROWN[4])
    rect(a, 25, 28, 2, 1, BROWN[3])
    for x, y in ((20, 23), (40, 23), (20, 39), (40, 39)):
        px(a, x, y, BROWN[0])
        px(a, x + 1, y, BROWN[3])
    return a


FONT = {"C": "0111 1000 1000 1000 1000 0111", "A": "0110 1001 1001 1111 1001 1001",
        "V": "1001 1001 1001 1001 0110 0110", "I": "1 1 1 1 1 1"}


def f_plaque():
    """An enamelled plate: CAVI."""
    a = cell(*FACE)
    shadowed(a, 16, 23, 32, 16)
    rect(a, 16, 23, 32, 16, BONE[0])
    rect(a, 16, 23, 32, 1, BONE[2])
    rect(a, 17, 24, 30, 14, STEEL[0])
    rect(a, 18, 25, 28, 12, BONE[0])
    rect(a, 18, 25, 28, 3, BONE[1])
    x = 22
    for ch in "CAVI":
        rows = FONT[ch].split()
        for j, r in enumerate(rows):
            for i, b in enumerate(r):
                if b == "1":
                    px(a, x + i, 28 + j, INK)
        x += len(rows[0]) + 2
    for x, y, w, h in ((16, 35, 4, 4), (43, 23, 5, 3), (38, 36, 3, 2)):  # enamel gone to rust
        rect(a, x, y, w, h, RUST[1])
        rect(a, x, y + h - 1, w - 1, 1, RUST[0])
    stain4(a, 17, 39, 9)
    return a


def breach(tiles, runs):
    """Tiles fallen in a patch (cells of a 12 x 11 grid), cables running down behind them."""
    a = cell(*FACE)
    for i, j in tiles:
        rect(a, 14 + i * 12, 15 + j * 11, 13, 12, INK)
    for i, j in tiles:
        x, y = 15 + i * 12, 16 + j * 11
        rect(a, x, y, 11 + ((i + 1, j) in tiles), 10 + ((i, j + 1) in tiles), MORTAR[0])
        for y1 in range(y + 1, y + 10, 3):
            for x1 in range(x, x + 11):
                if rng.random() < 0.7:
                    px(a, x1, y1, MORTAR[1])
        if (i, j + 1) not in tiles:
            rect(a, x, y + 10, 10, 1, MORTAR[3])
    hole = a.copy()
    for x0, x1, k in runs:
        cable(a, [(x0 + (x1 - x0) * (0.5 - 0.5 * math.cos(t / 40 * math.pi)), 10 + t) for t in range(44)], *WIRES[k], 2)
    a[hole[..., 3] == 0] = 0  # only what the hole shows
    for i, j in tiles:  # and the shadow of the edge above
        if (i, j - 1) not in tiles:
            rect(a, 15 + i * 12, 15 + j * 11, 12, 3, INK)
    return a


def f_breach():
    return breach({(1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (2, 2)}, [(30, 34, 0), (35, 41, 1), (25, 29, 2)])


def f_breach_small():
    return breach({(1, 0), (1, 1), (0, 1)}, [(29, 31, 2), (34, 34, 1)])


def f_slot():
    """A narrow louver, half choked with dirt."""
    a = cell(*FACE)
    shadowed(a, 25, 17, 14, 30)
    rect(a, 25, 17, 14, 30, STEEL[0])
    rect(a, 25, 17, 14, 1, STEEL[2])
    rect(a, 25, 18, 1, 28, STEEL[1])
    for y in range(20, 45, 4):
        rect(a, 28, y, 8, 2, INK)
        rect(a, 28, y + 2, 8, 1, STEEL[1])
    rect(a, 28, 40, 8, 2, MORTAR[1])
    stain4(a, 30, 47, 7)
    return a


def f_terminals():
    """A block of telephone terminals: rows of pins in bakelite."""
    a = cell(*FACE)
    shadowed(a, 18, 17, 27, 30)
    rect(a, 18, 17, 27, 30, STEEL[0])
    rect(a, 18, 17, 27, 1, STEEL[2])
    for k in range(3):
        x = 20 + k * 8
        rect(a, x, 20, 7, 24, BROWN[1])
        rect(a, x, 20, 7, 1, BROWN[3])
        for y in range(22, 43, 3):
            px(a, x + 1, y, BONE[0])
            px(a, x + 4, y, BONE[0] if (y + k) % 4 else BROWN[0])
            rect(a, x + 1, y + 1, 5, 1, BROWN[0])
    cable(a, sag(23, 38, 34, 29, 9, 40), *WIRES[0], 1)
    cable(a, sag(29, 26, 41, 36, 8, 40), *WIRES[1], 1)
    return a


def f_cover():
    """A blind steel cover over an old opening, one corner sprung."""
    a = cell(*FACE)
    shadowed(a, 17, 18, 30, 27)
    rect(a, 17, 18, 30, 27, STEEL[0])
    rect(a, 18, 19, 28, 12, (50, 62, 64))
    rect(a, 17, 18, 30, 1, STEEL[2])
    rect(a, 17, 19, 1, 25, STEEL[1])
    rect(a, 17, 44, 30, 1, (32, 40, 42))
    line(a, [(24, 26), (30, 23), (38, 24)], STEEL[1])
    line(a, [(28, 38), (36, 35)], (38, 47, 49))
    for x, y in ((19, 20), (43, 20), (19, 41)):
        screw(a, x, y)
    for d in range(6):
        rect(a, 46 - d, 39 + d, d + 1, 1, INK)
    line(a, [(40, 44), (46, 38)], STEEL[2])
    stain4(a, 19, 45, 8)
    stain4(a, 43, 23, 11)
    return a


# --- Hanging from the ceilings, standing on the floors -------------------------
def h_loops():
    a = cell(*HANG)
    cable(a, sag(3, 0, 27, 0, 26), *WIRES[2], 1)
    cable(a, sag(8, 0, 23, 0, 15), *WIRES[1], 1)
    return a


def h_bare():
    a = cell(*HANG)
    cable(a, [(15 + 2.2 * math.sin(y / 9), y) for y in range(0, 31)], (36, 42, 42), (60, 68, 66), 2)
    for dx, n in ((-3, 6), (0, 9), (3, 5)):
        line(a, [(15, 32), (15 + dx, 32 + n)], BROWN[4])
    return a


def h_conduit():
    a = cell(*HANG)
    rect(a, 11, 0, 7, 15, INK)
    rect(a, 12, 0, 5, 14, STEEL[0])
    rect(a, 13, 0, 1, 14, STEEL[1])
    rect(a, 10, 4, 9, 4, INK)
    rect(a, 11, 5, 7, 2, STEEL[1])
    for k, (dx, n) in enumerate(((-4, 14), (0, 20), (3, 11))):
        line(a, [(14, 14), (14 + dx // 2, 14 + n // 2), (14 + dx, 14 + n)], WIRES[k][1])
    return a


def h_single():
    a = cell(*HANG)
    cable(a, [(16 + 3 * math.sin(y / 6 + 1), y) for y in range(0, 20)], *WIRES[0], 1)
    return a


def t_shards():
    a = cell(*TUFT)
    for x, w, h in ((5, 6, 2), (13, 4, 3), (21, 5, 1)):
        rect(a, x, 15 - h, w, h + 1, INK)
        rect(a, x, 15 - h, w - 1, 1, GLAZE)
        rect(a, x, 16 - h, w - 1, h, TILE[2])
    line(a, [(8, 12), (12, 10)], GLAZE)
    line(a, [(8, 13), (12, 11)], TILE[1])
    return a


def t_cable():
    """A length of cable left on the floor in a flat coil."""
    a = cell(*TUFT)
    cable(a, [(14 + 8 * math.cos(t / 60 * math.tau), 11.5 + 2.4 * math.sin(t / 60 * math.tau)) for t in range(60)], *WIRES[2], 1)
    cable(a, [(x, 14) for x in range(15, 28)], *WIRES[2], 1)
    line(a, [(28, 14), (30, 13)], BROWN[4])
    return a


def t_tape():
    """A strip of punched paper tape lying flat, one end curled up."""
    a = cell(*TUFT)
    rect(a, 4, 13, 22, 3, INK)
    rect(a, 4, 14, 22, 1, BONE[0])
    for x in range(5, 25, 3):
        px(a, x, 14, INK)
    rect(a, 23, 9, 6, 6, INK)
    rect(a, 24, 10, 4, 4, BONE[0])
    rect(a, 25, 11, 2, 2, INK)
    for x, y in ((23, 9), (28, 9), (28, 14), (24, 10), (27, 10)):  # rounded
        a[y, x] = 0 if x in (23, 28) else (*INK, 255)
    return a


def t_dust():
    a = cell(*TUFT)
    for x in range(3, 29):
        h = round(2.4 * math.sin((x - 3) / 25 * math.pi) + rng.random())
        rect(a, x, 16 - h, 1, h, MORTAR[1])
        if h:
            px(a, x, 16 - h, MORTAR[2])
    return a


# --- Backdrop pieces, cut from the plates or drawn over them --------------------
def plate(room):
    return np.array(Image.open(OUT / f"bg_{room}.png").convert("RGB"))


def poly(shape, *polys, minus=()):
    im = Image.new("1", (shape[1], shape[0]))
    d = ImageDraw.Draw(im)
    for p in polys:
        d.polygon(p, fill=1)
    for p in minus:
        d.polygon(p, fill=0)
    return np.array(im)


def behind(img, mask):
    """The plate with the masked thing taken away, filled in from its surroundings."""
    out, todo = img.copy(), mask.copy()
    while todo.any():
        done = todo.copy()
        for dy, dx in ((0, -1), (0, 1), (1, 0), (-1, 0)):
            src = np.roll(todo, (dy, dx), (0, 1))
            take = done & ~src
            out[take] = np.roll(out, (dy, dx), (0, 1))[take]
            done &= src
        todo = done
    return out


def moved(room, box, mask, steps):
    """Frames of a painted thing moving over what is behind it. Each step maps the frame's
    pixel (x, y) back to where it was. Only the pixels that change are kept, so frame 0,
    at rest, is the plate itself."""
    img = plate(room)
    x, y, w, h = box
    empty = behind(img, mask)
    gy, gx = np.mgrid[y:y + h, x:x + w]
    out = []
    for back in steps:
        sx, sy = back(gx.astype(float), gy.astype(float))
        sx = np.clip(np.rint(sx).astype(int), 0, img.shape[1] - 1)
        sy = np.clip(np.rint(sy).astype(int), 0, img.shape[0] - 1)
        there = mask[sy, sx]
        rgb = np.where(there[..., None], img[sy, sx], empty[gy, gx])
        a = np.zeros((h, w, 4), np.uint8)
        a[..., :3] = rgb
        a[..., 3] = (there | mask[gy, gx]) * 255
        a[(rgb == img[gy, gx]).all(-1), 3] = 0
        out.append(a)
    return out


def shear(top, length, amp):
    """Hung at `top`, swaying by amp texels `length` below it."""
    return lambda x, y: (x - np.rint(amp * np.clip((y - top) / length, 0, 1) ** 1.3), y)


def swing(cx, cy, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return lambda x, y: (cx + (x - cx) * c + (y - cy) * s, cy - (x - cx) * s + (y - cy) * c)


def at(box):
    """Prints the fx "at". Backdrop pieces sit on whole world pixels, two texels: a piece
    cut from the plate lines up only if its box starts even and is 4n x 4m."""
    assert box[0] % 2 == box[1] % 2 == box[2] % 4 == box[3] % 4 == 0, box
    print("   at [%.5f, %.5f]" % ((box[0] + box[2] / 2) / 1280, (box[1] + box[3] / 2) / 720))


SWAY = [0, 1, 2, 2, 1, 0, -1, -2, -2, -1]


def a_clock():
    """The second hand: it climbs a few seconds, sticks, trembles and falls back."""
    seconds = [20, 21, 22, 23, 24, 25, 25, 26, 25, 26, 25, 26, 26, 25, 23, 21]
    box = (872, 80, 60, 76)
    out = []
    for s in seconds:
        a = cell(box[2], box[3])
        t = math.radians(s * 6 - 90)
        cx, cy = 908 - box[0], 117 - box[1]
        tip = (cx + 33 * math.cos(t), cy + 33 * math.sin(t))
        tail = (cx - 8 * math.cos(t), cy - 8 * math.sin(t))
        line(a, [tail, tip], (112, 44, 38))
        rect(a, cx - 1, cy - 1, 3, 3, (74, 32, 29))
        out.append(a)
    save_strip("anim_centralino_lancetta", out)
    at(box)


def a_tube():
    """The broken end of the fluorescent tube loses its light and catches again."""
    img = plate("smistamento")
    box = (420, 50, 120, 36)
    x, y, w, h = box
    src = img[y:y + h, x:x + w].astype(float)
    hot = src @ [0.299, 0.587, 0.114] > 150
    out = []
    for k in (0, 0.8, 0.3, 1, 1, 0.5, 0.9, 0.2):
        a = cell(w, h)
        for i in range(w):  # the light dies towards the break
            d = k * min(1, 0.25 * (1 + i // 9))
            a[:, i, :3] = src[:, i] * (1 - d * np.where(hot[:, i], 0.6, 0.3))[:, None]
        a[..., 3] = 255 if k else 0
        out.append(a)
    save_strip("anim_centralino_tubo", out)
    at(box)


def a_frame():
    """Valli's diploma, hung crooked, stirs on its nail."""
    m = poly((720, 1280), [(805, 203), (941, 188), (953, 294), (817, 311)])
    img = plate("studio_valli")
    string = poly((720, 1280), [(867, 169), (880, 169), (912, 192), (836, 203)])
    m |= string & (img @ [0.299, 0.587, 0.114] < 75)
    box = (800, 166, 156, 152)
    save_strip("anim_centralino_diploma", moved("studio_valli", box, m,
        [swing(874, 172, d) for d in (0, 0.7, 1.2, 0.4, -0.5, -0.2)]))
    at(box)


def a_handset():
    """The handset off its hook, turning on its cord."""
    m = poly((720, 1280), [(1042, 501), (1052, 494), (1062, 495), (1068, 504), (1067, 515), (1061, 520),
        (1052, 521), (1051, 535), (1054, 552), (1062, 555), (1069, 562), (1073, 572), (1071, 580), (1064, 583),
        (1053, 583), (1046, 570), (1041, 552), (1039, 530), (1039, 512)])
    box = (1032, 490, 48, 100)
    save_strip("anim_centralino_cornetta", moved("studio_valli", box, m, [shear(494, 88, s * 1.5) for s in SWAY]))
    at(box)


def a_moth():
    """A moth about the wall lamp."""
    n, box = 16, (1054, 218, 60, 44)
    out = []
    for k in range(n):
        a = cell(60, 44)
        t = k / n * math.tau
        x = round(30 + 20 * math.sin(t) + 4 * math.sin(3 * t))
        y = round(24 + 9 * math.sin(2 * t + 0.6))
        up = k % 2
        for s in (-1, 1):
            rect(a, x + (s * 2 if s > 0 else -3), y - 2 if up else y, 2, 2, (74, 62, 46))
            px(a, x + s, y - 1 if up else y, (104, 88, 64))
        rect(a, x, y - 1, 1, 3, (40, 33, 26))
        out.append(a)
    save_strip("anim_centralino_falena", out)
    at(box)


def a_headset():
    """The coiled cord of the operator's headset."""
    m = poly((720, 1280), [(620, 519), (659, 519), (659, 550), (656, 563), (649, 574), (640, 578), (631, 575),
        (624, 566), (620, 552)], minus=[[(630, 519), (649, 519), (649, 550), (646, 560), (640, 565), (634, 561), (630, 550)]])
    box = (612, 514, 56, 68)
    save_strip("anim_centralino_cuffia", moved("centralino", box, m, [shear(518, 60, s * 1.5) for s in SWAY]))
    at(box)


def receiver(name, pts, cord, box):
    img = plate("linee")
    m = poly((720, 1280), pts)
    x0, y0, x1, y1 = cord
    dark = img @ [0.299, 0.587, 0.114] < 62
    m[y0:y1, x0:x1] |= dark[y0:y1, x0:x1]
    save_strip(name, moved("linee", box, m, [shear(y0, box[1] + box[3] - y0, s * 1.8) for s in SWAY]))
    at(box)


def a_receivers():
    a = [(300, 510), (305, 508), (311, 510), (313, 516), (313, 530), (312, 540), (308, 547), (303, 549), (298, 547),
         (297, 541), (300, 537), (305, 536), (306, 530), (306, 521), (301, 519)]
    receiver("anim_centralino_ricevitore_a", a, (301, 462, 309, 510), (286, 460, 40, 96))
    b = [(423, 503), (427, 501), (433, 503), (436, 510), (436, 528), (434, 536), (428, 540), (421, 539), (419, 534),
         (423, 528), (428, 528), (429, 520), (428, 513), (423, 512)]
    receiver("anim_centralino_ricevitore_b", b, (424, 462, 432, 503), (408, 460, 40, 88))


def lit_lamp():
    """The light of the one painted lit, as laid over a lamp that is off: [36 x 36]."""
    img = plate("linee")
    a = cell(36, 36)
    a[..., :3] = img[400:436, 284:320]
    yy, xx = np.mgrid[0:36, 0:36]
    inside = (xx - 17) ** 2 + (yy - 13) ** 2 < 15 ** 2
    cold = a[..., 2].astype(int) - a[..., 0] > 6  # its blue halo, not the box around it
    a[..., 3] = (inside & (yy > 4) & cold) * 255
    return a


def a_call():
    """A call coming in: the lamp flashes and the receiver trembles on its hook."""
    box = (340, 400, 48, 120)
    m = poly((720, 1280), [(347, 471), (356, 468), (360, 473), (359, 479), (353, 481), (352, 494), (356, 495), (361, 503),
        (361, 508), (354, 511), (347, 505), (345, 495), (344, 480)])
    shake = [0, 1, -1, 1, -1, 0, 0, 0, 1, -1, 1, -1, 0, 0]
    frames = moved("linee", box, m, [lambda x, y, s=s: (x - s, y) for s in shake])
    lamp = lit_lamp()
    for k, s in enumerate(shake):
        if s:
            spot = frames[k][:36, 5:41]
            on = lamp[..., 3] > 0
            spot[on] = lamp[on]
    save_strip("anim_centralino_chiamata", frames)
    at(box)
    blank = cell(36, 36)
    save_strip("anim_centralino_spia", [blank, lamp, lamp, blank, blank, lamp, lamp, lamp])


def a_gauges():
    """Two needles that twitch: the face wiped of the painted needle, then a new one."""
    img = plate("quadro")
    for name, (px0, py0), angles in (("a", (290, 283), (-52, -52, -30, -44, -18, -36, -48, -50)),
                                     ("b", (321, 316), (-48, -44, -48, 10, 24, 6, -20, -40))):
        x, y, w, h = (px0 - 12) // 2 * 2, (py0 - 14) // 2 * 2, 24, 16
        cx, cy = px0 - x, py0 - y - 1
        src = img[y:y + h, x:x + w]
        lum = src @ np.array([0.299, 0.587, 0.114])
        cream = np.median(src[lum > 140], axis=0).astype(np.uint8)
        yy, xx = np.mgrid[0:h, 0:w]
        r = np.hypot(xx - cx, yy - cy - 1)
        wipe = (r < 10) & (r > 2.5) & (lum < 150)
        out = []
        for d in angles:
            a = cell(w, h)
            a[wipe, :3], a[wipe, 3] = cream, 255
            t = math.radians(d - 90)
            line(a, [(cx, cy), (cx + 9 * math.cos(t), cy + 9 * math.sin(t))], (62, 38, 34))
            out.append(a)
        save_strip(f"anim_centralino_lancia_{name}", out)
        at((x, y, w, h))


def a_banks():
    """Exchange lamps on their painted bulbs, first column at (6, 6): only the lit ones are
    drawn. Each changes a few times in the loop, never all together."""
    r = np.random.default_rng(22)
    for name, xs, step, big in (("quadro", [round(i * 14.2) for i in range(6)], 14, 0),
                                ("spie", [round(i * 14.7) for i in range(5)], 14, 1)):
        n = 11
        on = np.zeros((n, 2, len(xs)), bool)
        for j in range(2):
            for i in range(len(xs)):
                if r.random() < 0.7:
                    start, long = int(r.integers(0, n)), int(r.integers(2, 7))
                    for k in range(long):
                        on[(start + k) % n, j, i] = True
        out = []
        for k in range(n):
            a = cell(84 if not big else 76, 28)
            for j in range(2):
                for i, x in enumerate(xs):
                    if not on[k, j, i]:
                        continue
                    red = j == 1 if not big else (i + j) % 4 == 3
                    halo, body, core = ((60, 28, 25), (112, 48, 40), (150, 80, 66)) if red else \
                        ((54, 78, 80), (128, 162, 162), (190, 216, 212))
                    cx, cy = 6 + x, 6 + j * step
                    for dy in range(-5, 6):
                        for dx in range(-5, 6):
                            d = math.hypot(dx, dy)
                            if d < 2.5:
                                px(a, cx + dx, cy + dy, core if d < 1.5 or (dx < 0 and dy < 0) else body)
                            elif d < 5:
                                px(a, cx + dx, cy + dy, halo, 150 if d < 4 else 70)
            out.append(a)
        save_strip(f"anim_centralino_lampade_{name}", out)


def a_spark():
    """A short discharge from a bare cable's end, blown down and out."""
    r = np.random.default_rng(12)
    out = [cell(40, 40)]
    for k in range(6):
        a = cell(40, 40)
        if k not in (2,):
            for _ in range(2 if k < 4 else 1):
                x, y, ang = 20.0, 14.0, r.uniform(0.3, 2.8)
                pts = [(x, y)]
                for _ in range(5 - k // 2):
                    x += 4 * math.cos(ang) + r.integers(-2, 3)
                    y += 4 * math.sin(ang) + r.integers(-1, 2)
                    pts.append((x, y))
                line(a, [(p + 1, q) for p, q in pts], (74, 112, 128))
                line(a, pts, (196, 224, 230))
        out.append(a)
    save_strip("anim_centralino_scintilla", out)


def a_cable():
    """A cut cable hanging from the tray, stirred by a draught."""
    out = []
    n = 12
    for k in range(n):
        a = cell(48, 140)
        s = math.sin(k / n * math.tau)
        lag = math.sin((k - 1.5) / n * math.tau)  # the end follows late

        def x(y):
            t = y / 122
            return 24 + 2.5 * math.sin(t * 4) + (s * (1 - t) + lag * t) * 7 * t ** 1.6
        cable(a, [(x(y), y) for y in range(4, 123)], (62, 57, 49), (108, 100, 84), 3)
        for y in range(6, 120):
            px(a, round(x(y)) + 1, y, (38, 37, 34))
        for dx, m in ((-4, 7), (-1, 11), (3, 8)):
            line(a, [(x(122), 123), (x(122) + dx, 123 + m)], (128, 96, 72) if dx else (90, 104, 100))
        rect(a, 19, 0, 11, 9, INK)  # the clamp that still holds it
        rect(a, 20, 1, 9, 7, STEEL[1])
        rect(a, 20, 1, 9, 2, STEEL[2])
        rect(a, 20, 7, 9, 1, STEEL[0])
        out.append(a)
    save_strip("anim_centralino_cavo", out)


def a_tails():
    """The loose wires under the open box."""
    m = poly((720, 1280), [(627, 467), (637, 467), (637, 499), (619, 499), (622, 482)],
             [(646, 467), (655, 467), (659, 495), (644, 499)])
    box = (612, 464, 56, 40)
    save_strip("anim_centralino_fili", moved("dorsale", box, m, [shear(467, 34, s * 1.2) for s in SWAY]))
    at(box)


if __name__ == "__main__":
    save_terrain("centralino", [variant(e) for e in
        (lambda *_: None, v_cracked, v_fallen, v_rust, v_patched, v_crazed)])
    save_strip("face_centralino", [f_vent(), f_junction(), f_plaque(), f_breach(), f_terminals(), f_cover(), f_breach_small(), f_slot()], FACE)
    save_strip("hang_centralino", [h_loops(), h_bare(), h_conduit(), h_single()], HANG)
    save_strip("tuft_centralino", [t_shards(), t_cable(), t_tape(), t_dust()], TUFT)
    for f in (a_clock, a_tube, a_frame, a_handset, a_moth, a_headset, a_receivers, a_call, a_gauges, a_spark,
              a_cable, a_tails, a_banks):
        f()
