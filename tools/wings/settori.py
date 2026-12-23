# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""Settori di Servizio: bolted steel masonry, its fittings, and what moves on the plates.
Most animations are cut from the plate itself and shifted by whole texels, so frame 0
is the painting and nothing shows where the strip lies. Run from the repo root."""

import math

from PIL import ImageDraw, ImageFilter

from wing_art import *

# Steel, dark to light. Bluer than the plates: the game's ambient light pulls towards green.
S = [(17, 22, 28), (28, 36, 44), (38, 49, 58), (46, 59, 69), (54, 69, 80), (64, 81, 92), (82, 101, 111), (104, 123, 131)]
LIP = [(31, 39, 47), (64, 79, 90), (83, 100, 110), (98, 116, 125), (122, 140, 147), (154, 169, 173)]
RUST = [(52, 43, 44), (68, 52, 48), (84, 62, 52)]
OCHRE = [(74, 70, 58), (98, 90, 66)]  # worn hazard paint: pale and dirty, never gold
PAINT = (70, 84, 92)
PAPER = [(74, 84, 90), (104, 115, 119), (128, 138, 140)]
CABLE = [(14, 18, 25), (28, 35, 45), (47, 58, 71)]


class Cv:
    """Hard-pixel drawing on an RGBA cell."""

    def __init__(self, w: int, h: int, a: np.ndarray | None = None):
        self.im = Image.fromarray(a, "RGBA") if a is not None else Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)
        self.d.fontmode = "1"

    def box(self, x, y, w, h, c):
        if w > 0 and h > 0:
            self.d.rectangle((x, y, x + w - 1, y + h - 1), fill=tuple(c) + (255,))

    def px(self, pts, c):
        self.d.point(pts, fill=tuple(c) + (255,))

    def line(self, pts, c, w=1):
        self.d.line(pts, fill=tuple(c) + (255,), width=w)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=tuple(c) + (255,))

    def disc(self, x, y, r, c):
        self.d.ellipse((x - r, y - r, x + r, y + r), fill=tuple(c) + (255,))

    def arr(self) -> np.ndarray:
        return np.array(self.im)


def bolt(c: Cv, x: int, y: int, k: int = 0) -> None:
    """4x4 rivet lit from above."""
    c.box(x, y, 4, 4, S[1])
    c.box(x, y, 3, 3, S[5 + k])
    c.px([(x, y), (x + 1, y)], S[7])
    c.px([(x + 2, y + 2)], S[3])


def plate(c: Cv, x, y, w, h, fill, k=0) -> None:
    """A raised sheet: light on top and left, dark under and right."""
    c.box(x - 1, y - 1, w + 2, h + 2, S[0])
    c.box(x, y, w, h, fill)
    c.box(x, y, w, 1, S[6 + k])
    c.box(x, y + 1, 1, h - 1, S[5 + k])
    c.box(x + 1, y + h - 1, w - 1, 1, S[1])
    c.box(x + w - 1, y + 1, 1, h - 1, S[2])


GLYPHS = {"S": "01110 10001 10000 01110 00001 10001 01110", "E": "11111 10000 10000 11110 10000 10000 11111",
    "T": "11111 00100 00100 00100 00100 00100 00100", "0": "01110 10001 10001 10001 10001 10001 01110",
    "4": "00110 01010 10010 11111 00010 00010 00010", "-": "00000 00000 00000 01110 00000 00000 00000",
    "2": "01110 10001 00001 00110 01000 10000 11111"}


def stencil(c: Cv, x, y, text, color, rng, worn=0.18) -> None:
    for ch in text:
        for r, row in enumerate(GLYPHS[ch].split()):
            for q, bit in enumerate(row):
                if bit == "1" and rng.random() > worn:
                    c.px([(x + q, y + r)], color)
        x += 6


# --- Masonry ------------------------------------------------------------------
W, H = BRICKS[2], BRICKS[3]
SEAM = 23  # the course line while drawing; bricks() then rolls it onto the repeat's last row,
#            the only place where sheets with different joints can meet


def steel() -> np.ndarray:
    """Brushed steel, no seams: vertical streaks of close tones, periodic, darker downwards."""
    rng = np.random.default_rng(12)
    a = np.zeros((H, W, 4), np.uint8)
    a[..., :3], a[..., 3] = S[3], 255
    x = 0
    while x < W:
        w = min(int(rng.integers(2, 10)), W - x)
        light, dark = int(rng.integers(-6, 15)), int(rng.integers(-4, 12))  # rows from each end
        for q in range(x, x + w):
            if light > 0:
                a[:light + q % 2, q, :3] = S[4]
            if dark > 0:
                a[H - dark - q % 2:, q, :3] = S[2]
        x += w
    return np.roll(a, SEAM + 1, axis=0)


def course(c: Cv) -> None:
    c.box(0, SEAM - 1, W, 1, S[1])
    c.box(0, SEAM, W, 1, S[0])
    c.box(0, SEAM + 1, W, 1, S[6])


def upright(c: Cv, x: int, bolts=True) -> None:
    """A vertical joint between two sheets with its rivets."""
    c.box(x, 0, 1, H, S[0])
    c.box(x + 1, 0, 1, H, S[5])
    c.px([(x + 1, SEAM), (x + 1, SEAM - 1)], S[0])
    if bolts:
        for y in (SEAM + 4, 14):
            bolt(c, x - 7, y)
            bolt(c, x + 5, y)


def streak(c: Cv, x, y, n, tones) -> None:
    for i in range(n):
        w = 2 if i < n * 0.55 else 1
        c.box(x, y + i, w, 1, tones[0] if i > n * 0.6 else tones[1])


def bricks(kind: int) -> np.ndarray:
    rng = np.random.default_rng(40 + kind)
    c = Cv(W, H, steel())
    if kind == 0:
        upright(c, 31), upright(c, 94)
    elif kind == 1:  # one long sheet, scratched, with rust weeping from its rivets
        upright(c, 94)
        for x in (12, 44, 68):
            bolt(c, x, 27)
        streak(c, 45, 0, 13, RUST), streak(c, 13, 0, 8, RUST)
        c.line([(56, 14), (66, 6)], S[6]), c.line([(57, 14), (67, 6)], S[1])
        c.line([(62, 16), (67, 12)], S[6])
    elif kind == 2:  # a cable run in an open tray
        upright(c, 31, False), upright(c, 94, False)
        c.box(10, 3, 106, 13, S[0])
        c.box(10, 16, 106, 1, S[6]), c.box(11, 4, 104, 11, S[1])
        for i, (y, t) in enumerate([(5, S[5]), (8, S[4]), (11, RUST[0])]):
            for x in range(11, 115):
                yy = y + round(0.9 * math.sin(x / 19 + i * 2))
                c.box(x, yy, 1, 2, t)
                c.px([(x, yy + 2)], S[0])
        for x in (20, 60, 110):
            c.box(x - 1, 1, 7, 17, S[0]), c.box(x, 2, 5, 15, S[4]), c.box(x, 2, 5, 1, S[7])
            c.px([(x + 2, 4), (x + 2, 14)], S[1])
    elif kind == 3:  # narrow sheets, one of them a louvre
        for x in (31, 62, 94):
            upright(c, x, x == 94)
        for y in range(1, 19, 4):
            c.box(37, y, 20, 2, S[0]), c.box(37, y + 2, 20, 1, S[6])
        bolt(c, 66, 27), bolt(c, 5, 14), bolt(c, 22, 14), bolt(c, 5, 27)
    elif kind == 4:  # a replaced sheet screwed over the old one
        upright(c, 31)
        plate(c, 58, 2, 46, 17, (44, 57, 66))
        for x, y in ((60, 4), (99, 4), (60, 14), (99, 14)):
            c.box(x, y, 3, 3, S[1]), c.px([(x, y), (x + 1, y + 1)], S[6])
        streak(c, 86, 5, 11, RUST)
        c.line([(70, 13), (78, 8)], S[6])
        bolt(c, 114, 27)
    else:  # worn stencil and a dirty scrap of hazard paint
        upright(c, 94), bolt(c, 6, 14), bolt(c, 6, 27)
        stencil(c, 28, 8, "S-04", PAINT, rng, 0.06)
        for x in range(56, 80):
            for y in range(9, 14):
                if rng.random() > 0.22:
                    c.px([(x, y)], OCHRE[0] if (x + y) // 4 % 2 else S[1])
    course(c)
    return np.roll(c.arr(), -SEAM - 1, axis=0)


def lip(c: Cv, x0: int, x1: int, y: int, kind: int) -> None:
    """The floor's edge: a rolled steel plate, bright on top, its joints every half repeat."""
    for x in range(x0, x1):
        q = (x - BRICKS[0]) % W
        for r, t in enumerate([5, 4, 3, 3, 2, 2, 3, 2, 2, 1, 1]):
            c.px([(x, y + r)], LIP[t])
        if q % 25 in (6, 7, 8) or q % 25 in (18, 19, 20):  # tread pattern
            r = 4 + (q % 25 if q % 25 < 12 else 26 - q % 25) - 6
            c.px([(x, y + r)], LIP[4]), c.px([(x, y + r + 1)], LIP[1])
        c.box(x, y + 11, 1, 1, LIP[0]), c.box(x, y + 12, 1, 2, S[0]), c.box(x, y + 14, 1, 2, S[1])
        if q in (31, 94):
            c.box(x, y + 1, 1, 11, LIP[0])
        elif q in (32, 95):
            c.box(x, y + 1, 1, 9, LIP[4])
        if kind == 1 and 50 <= q < 74 and (q * 7) % 5 < 3:  # worn bright where people walk
            c.px([(x, y + 1)], LIP[5])
        if kind == 4 and 60 <= q < 63:
            c.box(x, y + 5, 1, 7 - 2 * (q % 3), RUST[1])
        if kind == 3 and q in (45, 46, 47, 78, 79, 80):
            c.box(x, y + 5, 1, 3, LIP[1 if q % 3 else 4])


def under(c: Cv, x0: int, x1: int, y: int, kind: int) -> None:
    """The ceiling's edge: a beam's flange. The last row is the open face."""
    for x in range(x0, x1):
        q = (x - BRICKS[0]) % W
        for r, t in enumerate([1, 0, 0, 5, 4, 3, 3, 3, 3, 2, 2, 1, 5, 4, 2, 0]):
            c.px([(x, y + r)], S[t])
        if q in (31, 94):
            c.box(x, y + 3, 1, 9, S[0])
        if kind in (1, 4) and 77 <= q < 79:
            c.box(x, y + 10, 1, 5 - 2 * (q % 2), RUST[1])
        if kind == 2 and 40 <= q < 84:  # a cable clipped along the flange
            c.box(x, y + 6 + round(1.2 * math.sin(q / 7)), 1, 2, CABLE[1 if q % 11 else 2])
    for x in range(x0, x1):
        if (x - BRICKS[0]) % W in (12, 50, 76, 112) and x + 4 <= x1:
            bolt(c, x, y + 6, -1)


def pillar(c: Cv, x: int, side: int, y0: int, y1: int, kind: int) -> None:
    """A wall's edge: a channel section 16 wide; side -1 has its open face on the left."""
    tones = [6, 7, 5, 5, 4, 4, 4, 3, 3, 3, 4, 2, 0, 0, 1, 1]
    for y in range(y0, y1):
        q = (y - BRICKS[1]) % H
        for i, t in enumerate(tones):
            c.px([(x + (i if side < 0 else 15 - i), y)], S[max(t - (1 if side > 0 and t > 3 else 0), 0)])
        if q == H - 1:
            c.box(x + (1 if side < 0 else 4), y, 11, 1, S[0])
        if kind in (1, 4) and 6 <= q < 17:
            c.box(x + (6 if side < 0 else 8), y, 2 if q < 12 else 1, 1, RUST[1 if q < 11 else 0])
        if kind == 3 and 5 <= q < 15 and q % 3 != 1:
            c.box(x + (4 if side < 0 else 7), y, 5, 1, S[0 if q % 3 == 2 else 1])
    for y in range(y0, y1):
        if (y - BRICKS[1]) % H in ((4, 23) if kind != 3 else (20, 26)) and y + 4 <= y1:
            bolt(c, x + (5 if side < 0 else 7), y)


def chunk(kind: int) -> np.ndarray:
    rows, cols = CHUNK
    bx, by = BRICKS[:2]
    b = bricks(kind)
    a = np.zeros((rows, cols, 4), np.uint8)
    yy, xx = np.mgrid[TERRAIN_IN[1]:TERRAIN_IN[3], TERRAIN_IN[0]:TERRAIN_IN[2]]
    a[yy, xx] = b[(yy - by) % H, (xx - bx) % W]
    c = Cv(0, 0, a)
    pillar(c, LEFT_COLS[0], -1, 3, 126, kind)
    pillar(c, RIGHT_COLS[0], 1, 3, 126, kind)
    under(c, LEFT_COLS[0], RIGHT_COLS[1], UNDER_ROWS[0], kind)
    lip(c, LEFT_COLS[0], RIGHT_COLS[1], LIP_ROWS[0], kind)
    # corners: the open face runs down the ends of the lip and of the flange
    for x, t in ((LEFT_COLS[0], 5), (RIGHT_COLS[1] - 1, 4)):
        c.box(x, 4, 1, 11, LIP[t - 1])
        c.box(x, 113, 1, 12, S[6 if t == 5 else 4])
    return c.arr()


TERRAIN_IN = (LEFT_COLS[0], LIP_ROWS[0], RIGHT_COLS[1], UNDER_ROWS[1])


# --- Fittings -----------------------------------------------------------------
def faces() -> list[np.ndarray]:
    out = []
    # louvred vent
    c = Cv(*FACE)
    plate(c, 15, 18, 34, 27, S[4])
    c.box(19, 23, 26, 17, S[0])
    for y in range(23, 40, 4):
        c.box(19, y, 26, 2, S[5]), c.box(19, y, 26, 1, S[6])
    for x, y in ((16, 19), (45, 19), (16, 41), (45, 41)):
        c.box(x, y, 2, 2, S[7])
    streak(c, 41, 45, 6, RUST)
    out.append(c.arr())
    # a pipe that comes out of the wall and goes back in
    c = Cv(*FACE)
    for x in (18, 40):
        c.disc(x + 3, 22, 6, S[0]), c.disc(x + 3, 21, 5, S[5]), c.disc(x + 3, 22, 4, S[3])
    c.box(17, 22, 30, 21, S[0]), c.box(24, 22, 16, 14, S[3]), c.box(24, 35, 16, 1, S[1])
    for x in (18, 40):
        c.box(x, 22, 6, 18, S[4]), c.box(x + 1, 22, 1, 17, S[6]), c.box(x + 5, 22, 1, 18, S[2])
    c.box(18, 36, 28, 6, S[4]), c.box(19, 36, 26, 1, S[6]), c.box(18, 41, 28, 1, S[2])
    c.box(29, 34, 6, 10, S[0]), c.box(30, 35, 4, 8, S[5]), c.box(30, 35, 4, 1, S[7])
    streak(c, 32, 44, 5, RUST)
    out.append(c.arr())
    # two rows of ventilation holes
    c = Cv(*FACE)
    for y in (26, 32, 38):
        for x in range(17, 47, 6):
            c.box(x, y, 4, 3, S[0]), c.box(x, y + 3, 4, 1, S[6])
    out.append(c.arr())
    # sheet missing: the cables behind
    c = Cv(*FACE)
    c.poly([(16, 17), (47, 17), (47, 44), (40, 47), (16, 46)], S[0])
    c.poly([(18, 19), (45, 19), (45, 43), (39, 45), (18, 44)], S[1])
    for x, t in ((20, S[3]), (32, S[3]), (43, S[2])):  # studs
        c.box(x, 19, 2, 25, t)
    for i, t in enumerate([S[5], RUST[1], S[4]]):
        for x in range(18, 46):
            y = 25 + i * 6 + round(2.2 * math.sin(x / 7 + i))
            c.box(x, y, 1, 2, t), c.px([(x, y + 2)], S[0]), c.px([(x, y)], S[6] if i != 1 else RUST[2])
    c.line([(16, 47), (39, 48), (47, 45)], S[6])
    for x, y in ((17, 13), (43, 13)):
        bolt(c, x, y)
    out.append(c.arr())
    # sector plaque
    c = Cv(*FACE)
    plate(c, 14, 22, 36, 19, (45, 58, 70))
    rng = np.random.default_rng(3)
    stencil(c, 18, 28, "SET-2", (112, 126, 134), rng, 0.05)
    for x in (16, 46):
        c.box(x, 24, 2, 2, S[7]), c.box(x, 37, 2, 2, S[6])
    out.append(c.arr())
    # junction box between two conduits
    c = Cv(*FACE)
    for y in (27, 33):
        c.box(12, y, 40, 3, S[5]), c.box(12, y, 40, 1, S[7]), c.box(12, y + 3, 40, 1, S[0])
    plate(c, 22, 20, 20, 24, S[4], 1)
    c.box(25, 24, 14, 13, S[2]), c.box(25, 24, 14, 1, S[0])
    c.box(36, 28, 2, 6, S[7])
    c.box(27, 39, 3, 2, (96, 58, 56)), c.box(32, 39, 3, 2, S[2])
    for x in (13, 48):
        c.box(x, 25, 3, 13, S[1]), c.box(x, 25, 2, 12, S[5])
    out.append(c.arr())
    # round inspection cover
    c = Cv(*FACE)
    c.disc(32, 32, 15, S[0]), c.disc(32, 32, 14, S[6]), c.disc(32, 33, 13, S[4]), c.disc(32, 32, 10, S[1])
    c.disc(32, 32, 9, S[3]), c.disc(32, 31, 7, S[4])
    c.box(26, 31, 13, 3, S[0]), c.box(26, 30, 13, 2, S[6])
    for i in range(6):
        t = i / 6 * math.tau + 0.5
        x, y = round(32 + 11.6 * math.cos(t)), round(32 + 11.6 * math.sin(t))
        c.box(x - 1, y - 1, 2, 2, S[7]), c.px([(x, y + 1)], S[0])
    out.append(c.arr())
    # hatch with a strip of worn hazard paint
    c = Cv(*FACE)
    plate(c, 18, 16, 28, 32, S[3])
    for x in range(21, 43):
        for y in range(19, 24):
            if rng.random() > 0.15:
                c.px([(x, y)], OCHRE[1 if y == 19 else 0] if (x + y) // 4 % 2 else S[1])
    c.box(22, 28, 20, 16, S[1]), c.box(23, 29, 19, 15, S[4]), c.box(23, 29, 19, 1, S[5])
    c.box(37, 34, 3, 6, S[0]), c.box(37, 34, 2, 5, S[7])
    c.box(18, 29, 3, 4, S[6]), c.box(18, 39, 3, 4, S[6])
    out.append(c.arr())
    return out


def hangs() -> list[np.ndarray]:
    out = []
    # a slack loop of cable between two clips
    c = Cv(*HANG)
    for x in range(5, 27):
        y = round(15 * (1 - ((x - 15.5) / 11) ** 2))
        y1 = round(15 * (1 - ((min(x + 1, 26) - 15.5) / 11) ** 2)) if x < 15 else round(15 * (1 - ((max(x - 1, 5) - 15.5) / 11) ** 2))
        lo, hi = min(y, y1), max(y, y1)
        c.box(x, lo, 1, hi - lo + 2, CABLE[1]), c.px([(x, lo)], CABLE[2])
    c.box(3, 0, 5, 3, S[4]), c.box(24, 0, 5, 3, S[4]), c.box(3, 0, 5, 1, S[2]), c.box(24, 0, 5, 1, S[2])
    out.append(c.arr())
    # a cut cable, its end bare
    c = Cv(*HANG)
    c.box(13, 0, 6, 4, S[3]), c.box(13, 3, 6, 1, S[1])
    for y in range(4, 30):
        x = 15 + round(1.6 * math.sin(y / 8))
        c.box(x, y, 2, 1, CABLE[1]), c.px([(x, y)], CABLE[2])
    c.px([(13, 30), (13, 31), (15, 30), (15, 31), (15, 32), (17, 30), (18, 31)], S[6])
    out.append(c.arr())
    # a stub of conduit with a maintenance tag on a wire
    c = Cv(*HANG)
    c.box(11, 0, 5, 9, S[4]), c.box(11, 0, 1, 9, S[6]), c.box(15, 0, 1, 9, S[1]), c.box(10, 8, 7, 3, S[3]), c.box(10, 8, 7, 1, S[5])
    c.box(13, 11, 1, 8, CABLE[1])
    c.box(10, 19, 7, 10, S[0]), c.box(10, 19, 6, 9, PAPER[0]), c.box(10, 19, 6, 1, PAPER[1]), c.box(12, 20, 2, 1, S[0])
    c.box(11, 23, 4, 1, S[3]), c.box(11, 25, 3, 1, S[3])
    out.append(c.arr())
    # the bracket of something taken away
    c = Cv(*HANG)
    c.box(9, 0, 14, 3, S[3]), c.box(9, 2, 14, 1, S[1]), c.box(12, 3, 2, 5, S[4]), c.box(18, 3, 2, 3, S[4])
    out.append(c.arr())
    out += [Cv(*HANG).arr()] * 2  # mostly in order: nothing hangs there
    return out


def tufts() -> list[np.ndarray]:
    out = []
    # nuts and a bolt left behind
    c = Cv(*TUFT)
    c.box(7, 13, 4, 3, S[1]), c.box(7, 13, 3, 2, S[5]), c.box(14, 14, 6, 2, S[3]), c.box(14, 13, 2, 3, S[5]), c.box(23, 14, 2, 2, S[4])
    out.append(c.arr())
    # sheets of paper
    c = Cv(*TUFT)
    c.poly([(5, 15), (9, 13), (18, 13), (15, 15)], PAPER[0]), c.line([(9, 13), (18, 13)], PAPER[1])
    c.poly([(16, 15), (18, 14), (26, 14), (25, 15)], PAPER[0])
    out.append(c.arr())
    # an offcut of cable
    c = Cv(*TUFT)
    c.box(6, 14, 16, 2, CABLE[1]), c.box(6, 14, 16, 1, CABLE[2])
    c.box(20, 12, 5, 2, CABLE[1]), c.px([(25, 11), (26, 11), (5, 15), (4, 14)], S[6])
    out.append(c.arr())
    out.append(Cv(*TUFT).arr())  # swept clean: this sector is still looked after
    return out


# --- Animations ---------------------------------------------------------------
PLATE = (1280, 720)


def lum(a: np.ndarray) -> np.ndarray:
    return a[..., :3] @ np.array([0.299, 0.587, 0.114])


def strip(name: str, cells: list[np.ndarray], x: int, y: int) -> None:
    """Saves the strip and says where its cell goes: "at" is the cell's centre."""
    h, w = cells[0].shape[:2]
    assert w * len(cells) < 1024, (name, w * len(cells))
    save_strip(f"anim_settori_{name}", cells)
    print(f'    "frames": {len(cells)}, "at": [{(x + w / 2) / PLATE[0]:.4f}, {(y + h / 2) / PLATE[1]:.4f}]')


def poly_mask(w: int, h: int, pts) -> np.ndarray:
    m = Image.new("1", (w, h))
    ImageDraw.Draw(m).polygon(pts, fill=1)
    return np.array(m)


def only_changes(frames: list[np.ndarray], still: np.ndarray) -> list[np.ndarray]:
    """Texels equal to the plate become transparent."""
    out = []
    for f in frames:
        f = f.copy()
        f[(f == still).all(axis=2)] = 0
        out.append(f)
    return out


def camera(bg: str, name: str, mirrored: bool) -> None:
    """The painted camera tilts and turns towards us, waits, and goes back."""
    a = load(bg)
    if mirrored:
        a = a[:, ::-1]
    x0, y0, w, h = (136, 140, 60, 46) if not mirrored else (1280 - 1305 + 136 - 1 + 0, 140, 60, 46)
    still = a[y0:y0 + h, x0:x0 + w].copy()
    head = poly_mask(w, h, [(4, 11), (9, 5), (26, 5), (55, 16), (55, 27), (48, 38), (31, 38), (24, 33), (4, 25)])
    fill = np.array(Image.fromarray(head).convert("L").filter(ImageFilter.MaxFilter(3))) > 0
    fill[33:, :24] = False  # not over the bracket
    clean = still.copy()
    for y in range(h):  # the wall behind it, row by row from both sides
        xs = np.where(fill[y])[0]
        if len(xs):
            l, r = max(xs[0] - 2, 0), min(xs[-1] + 2, w - 1)
            mix = np.linspace(0, 1, r - l + 1)[:, None]
            row = still[y, l] * (1 - mix) + still[y, r] * mix
            clean[y, l:r + 1] = np.where(fill[y, l:r + 1, None], (row // 6 * 6).astype(np.uint8), still[y, l:r + 1])
    clean[..., 3] = 255
    frames = []
    for k, s in [(0, 1), (0.04, 0.97), (0.09, 0.92), (0.13, 0.86), (0.13, 0.84), (0.13, 0.84), (0.13, 0.84), (0.13, 0.84),
            (0.13, 0.84), (0.13, 0.86), (0.08, 0.92), (0.04, 0.97), (-0.05, 1), (-0.05, 1), (-0.05, 1)]:
        f = clean.copy()
        for x in range(w):
            sx = round(21 + (x - 21) / s)
            if 0 <= sx < w:
                dy = round((x - 21) * k)
                for y in np.where(head[:, sx])[0]:
                    if 0 <= y + dy < h:
                        f[y + dy, x] = still[y, sx]
        frames.append(f if k or s != 1 else still)
    frames = only_changes(frames, still)
    if mirrored:
        frames = [f[:, ::-1] for f in frames]
        x0 = 1280 - x0 - w
    strip(name, frames, x0, y0)


GLASS = [(26, 40, 49), (43, 62, 72), (54, 75, 85), (80, 104, 113)]  # figures seen through dark glass


def android(c: Cv, x: int, y: int, d: int, step: int = 0, eyes=False) -> None:
    """Head and trunk of a service android walking towards d, centred on x, head top at y."""
    def bx(dx, dy, w, h, t):
        c.box(x + dx if d > 0 else x - dx - w + 1, y + dy, w, h, t)
    def shape(pts, t):
        c.poly([(x + (q if d > 0 else -q), y + r) for q, r in pts], t)

    g = GLASS
    shape([(-3, 16), (4, 16), (5, 25), (-4, 25)], g[0])  # neck
    c.line([(x - 2 * d, y + 17), (x - 2 * d, y + 23)], g[2])
    shape([(-14, 29), (-10, 24), (-3, 22), (6, 22), (11, 25), (13, 30), (12, 80), (-13, 80)], g[1])  # trunk
    c.line([(x + q * d, y + r) for q, r in ((-13, 28), (-10, 24), (-3, 22), (6, 22), (11, 25))], g[3])
    shape([(4, 30), (11, 31), (11, 41), (5, 43)], g[2])  # chest plate
    bx(4, 36, 7, 1, g[0]), bx(4, 46, 8, 1, g[0]), bx(4, 52, 8, 1, g[0])
    shape([(-9, 5), (-6, 1), (4, 0), (7, 3), (8, 9), (7, 15), (3, 18), (-4, 18), (-8, 13)], g[1])  # skull
    c.line([(x + q * d, y + r) for q, r in ((-9, 5), (-6, 1), (4, 0), (7, 3))], g[3])
    c.line([(x + q * d, y + r) for q, r in ((-7, 4), (-5, 2), (4, 2))], g[2])
    shape([(3, 6), (8, 6), (8, 11), (4, 11)], g[0])  # visor
    bx(-5, 7, 4, 4, g[0]), bx(-4, 7, 2, 3, g[2])
    bx(5, 8, 2, 2, (128, 168, 174) if not eyes else (168, 208, 210))
    a = [-5, -2, 2, 5, 2, -2][step % 6]
    c.disc(x - 5 * d, y + 31, 5, g[2]), c.line([(x - 9, y + 29), (x - 6, y + 27), (x - 3, y + 27)] if d > 0 else [(x + 9, y + 29), (x + 6, y + 27), (x + 3, y + 27)], g[3])
    c.poly([(x - 8 * d, y + 34), (x - 2 * d, y + 34), (x - 1 * d + a, y + 80), (x - 8 * d + a, y + 80)], g[2])  # arm
    c.line([(x - 1 * d, y + 34), (x + a, y + 80)], g[0]), c.line([(x - 9 * d, y + 35), (x - 9 * d + a, y + 80)], g[0])


def behind_glass(bg: str, x: int, y: int, w: int, h: int, cells: list[Cv], limit: float, cut=5) -> list[np.ndarray]:
    """Keeps a figure only where the plate shows dark glass: reflections and frame stay in front."""
    p = load(bg)[y:y + h, x:x + w]
    ok = (lum(p) < limit) & poly_mask(w, h, [(cut, 0), (w - 1 - cut, 0), (w - 1, cut), (w - 1, h - 1 - cut),
        (w - 1 - cut, h - 1), (cut, h - 1), (0, h - 1 - cut), (0, cut)])
    out = []
    for c in cells:
        a = c.arr()
        a[~ok] = 0
        out.append(a)
    return out


def passers() -> None:
    x, y, w, h = 507, 248, 94, 66
    for name, dx, d in (("passo_a", 0, 1), ("passo_b", 355, -1)):
        cells = [Cv(w, h)]
        for i in range(9):
            c = Cv(w, h)
            k = -4 + i * 13
            android(c, k if d > 0 else w - k, 13 + (i % 2), d, i)
            cells.append(c)
        strip(name, behind_glass("bg_settori", x + dx, y, w, h, cells, 47), x + dx, y)
    # one that stands there, and now and then looks out
    dx, cells = 533, []
    for i in range(8):
        c = Cv(w, h)
        android(c, 45, 14, -1 if i < 2 or i > 5 else 1, 1, 2 < i < 5)
        cells.append(c)
    strip("sosta", behind_glass("bg_settori", x + dx, y, w, h, cells, 47), x + dx, y)


def tv() -> None:
    """The monitor loses its picture for a moment: rows slip, a bright line rolls down."""
    x, y, w, h = 374, 249, 72, 58
    still = load("bg_settori")[y:y + h, x:x + w]
    rng = np.random.default_rng(9)
    frames = [still]
    for i in range(1, 12):
        f = still.copy()
        band = i * 6 - 6
        for r in range(h):
            if band <= r < band + 9:
                f[r, 3:-3] = np.roll(still[r, 3:-3], int(rng.integers(-4, 5)), axis=0)
            if r in (band + 3, band + 4):
                f[r, 3:-3, :3] = np.minimum(f[r, 3:-3, :3].astype(int) + 34, 225)
        frames.append(f)
    strip("video", only_changes(frames, still), x, y)


def cloth() -> None:
    """A breath of air under the hung cloth: its folds slide and the hem dips."""
    x, y, w, h = 892, 180, 250, 214
    a = load("bg_avamposto")[y:y + h, x:x + w]
    hem = np.zeros(w, int)
    rgb = a[..., :3].astype(int)
    warm = rgb[..., 2] - rgb[..., 0] < 16  # the cloth is greyer than the wall
    for q in range(w):
        ys = np.where(warm[:, q] | (lum(a)[:, q] < 38))[0]
        ys = ys[ys < 207]
        hem[q] = ys[-1] if len(ys) else 190
    hem = np.array([int(np.median(hem[max(0, q - 2):q + 3])) for q in range(w)])
    frames = [a]
    for amp, ph in ((0.6, 0.0), (1.0, 1.5), (0.6, 3.0)):
        f = a.copy()
        for q in range(w):
            side = min(1.0, q / 30, (w - 1 - q) / 30)
            wave = 0.5 + 0.5 * math.sin(q / 21 - ph)
            for r in range(h):
                depth = r / h
                dy = round(4 * amp * wave * depth * side)
                dx = round(3 * amp * math.sin(r / 26 - ph + q / 60) * depth * side)
                if r <= hem[q] + dy:
                    f[r, q] = a[max(min(r - dy, hem[q]), 0), min(max(q - dx, 0), w - 1)]
        frames.append(f)
    strip("telo", only_changes(frames, a), x, y)


def moth() -> None:
    """A moth around the caged lamp."""
    cells = []
    for i in range(16):
        t = i / 16 * math.tau
        x = round(30 + 23 * math.cos(t) + 4 * math.sin(3 * t))
        y = round(24 + 13 * math.sin(2 * t) + 4 * math.cos(3 * t))
        c = Cv(60, 48)
        c.box(x, y, 2, 2, (46, 46, 46))
        if i % 2:
            c.px([(x - 2, y - 1), (x - 1, y), (x + 2, y), (x + 3, y - 1)], (150, 146, 130))
        else:
            c.px([(x - 1, y + 1), (x + 2, y + 1), (x - 1, y + 2), (x + 2, y + 2)], (112, 110, 102))
        cells.append(c.arr())
    strip("falena", cells, 760 - 30, 442 - 24)


def drawers() -> None:
    """A drawer that slides open by itself, and shuts. The open one is the plate's own."""
    a = load("bg_sala_moduli")
    ox, oy = 288, 246  # the painted open drawer; its closed slot starts at (292, 257)
    w, h = 58, 60
    src = a[oy:oy + h, ox:ox + w]
    for name, sx, sy in (("cassetto_a", 705, 257), ("cassetto_b", 1118, 417)):
        x, y = sx - 4, sy - 11
        still = a[y:y + h, x:x + w].copy()
        k = lum(still[20:50, 10:40]).mean() / lum(src[24:54, 10:40]).mean()
        full = still.copy()
        gain = np.minimum(src[..., :3] * k, 255).astype(np.uint8)
        m = poly_mask(w, h, [(2, 58), (2, 11), (8, 1), (32, 1), (52, 10), (56, 10), (56, 58)])
        full[m, :3] = gain[m]
        part = []
        for n in (3, 6):
            f = still.copy()
            f[11 + n:58, 4:55] = still[11:58 - n, 4:55]
            f[12:11 + n, 5:54, :3] = (20, 31, 39)
            f[11 + n - 1, 4:55, :3] = (120, 146, 153)
            f[56:58, 4:55] = still[56:58, 4:55]
            part.append(f)
        order = [still, part[0], part[0], part[1], full, full, full, full, full, full, part[1], part[0], still]
        strip(name, only_changes(order, still), x, y)


def floors() -> None:
    """The lift's floor lights: one at a time, running along the row."""
    x, y, w, h = 571, 159, 138, 24
    still = load("bg_ascensore")[y:y + h, x:x + w]
    on = lum(still) > 120
    cols = np.where(on.sum(axis=0) > 5)[0]
    groups = np.split(cols, np.where(np.diff(cols) > 1)[0] + 1)
    groups = [g for g in groups if len(g) > 6]
    print("    floor lights:", len(groups))
    frames = []
    for i in range(len(groups)):
        f = still.copy()
        for j, g in enumerate(groups):
            if i != j:
                s = (slice(3, h - 3), slice(g[0] - 1, g[-1] + 2))
                f[s][..., :3] = (f[s][..., :3] * np.array([0.42, 0.36, 0.38])).astype(np.uint8)
        frames.append(f)
    strip("piani", only_changes(frames, still), x, y)


def fans() -> None:
    """Blades turning behind the slots of the round vents: only the dark gaps change."""
    a = load("bg_ascensore")
    for name, cx, cy in (("ventola_a", 1131, 243), ("ventola_b", 419, 478)):
        n = 32
        x, y = cx - n // 2, cy - n // 2
        gap = lum(a[y:y + n, x:x + n]) < 52
        frames = []
        for i in range(4):
            f = np.zeros((n, n, 4), np.uint8)
            for q in range(n):
                for p in range(n):
                    r = math.hypot(p - 15.5, q - 15.5)
                    if gap[q, p] and 2.5 < r < 12.5:
                        t = (math.atan2(q - 15.5, p - 15.5) - i * math.tau / 12 - r * 0.05) % (math.tau / 3)
                        if t < 0.95:
                            f[q, p] = (82, 105, 113, 255) if t < 0.3 else (56, 76, 85, 255)
            frames.append(f)
        strip(name, frames, x, y)


def loose_cable() -> None:
    """The cable into the lift's cabinet trembles when the car moves."""
    x, y, w, h = 392, 134, 30, 100
    a = load("bg_ascensore")[y:y + h, x:x + w]
    frames = [a]
    dark = lum(a)
    for amp in (1, 2, -1, -2, 1, -1, 1):
        f = a.copy()
        for r in range(h):
            dx = round(amp * math.sin(math.pi * r / (h - 1)))
            if not dx:
                continue
            m = np.where(dark[r, 5:27] < dark[r, [2, 28]].min() - 14)[0] + 5
            if len(m):
                lo, hi = m[0], m[-1]
                f[r, lo:hi + 1] = a[r, hi + 2] if dx < 0 else a[r, lo - 2]
                f[r, lo + dx:hi + 1 + dx] = a[r, lo:hi + 1]
        frames.append(f)
    strip("cavo", only_changes(frames, a), x, y)


def person(c: Cv, x: int, y: int, look: int = 0, arm: int | None = None, lean: int = 0) -> None:
    """An observer in a coat, seen from the front; look -2..2 turns the head."""
    g = GLASS
    c.poly([(x - 20, 110), (x - 19, y + 30), (x - 13, y + 24), (x + 13, y + 24), (x + 19, y + 30), (x + 20, 110)], g[1])
    c.line([(x - 18, y + 28), (x - 12, y + 23), (x - 5, y + 21)], g[3]), c.line([(x + 18, y + 28), (x + 12, y + 23), (x + 5, y + 21)], g[2])
    c.poly([(x - 5, y + 22), (x + 5, y + 22), (x, y + 42)], g[0])  # collar
    c.line([(x - 6, y + 23), (x, y + 43)], g[2]), c.line([(x + 6, y + 23), (x, y + 43)], g[2])
    c.line([(x - 13, y + 36), (x - 13, 110)], g[0]), c.line([(x + 13, y + 36), (x + 13, 110)], g[0])
    hx = x + lean
    c.box(hx - 3, y + 15, 6, 8, g[0])
    c.poly([(hx - 6, y + 3), (hx - 3, y), (hx + 3, y), (hx + 6, y + 3), (hx + 6, y + 11), (hx + 3, y + 17), (hx - 3, y + 17), (hx - 6, y + 11)], g[1])
    c.poly([(hx - 7, y + 8), (hx - 7, y + 2), (hx - 3, y - 1), (hx + 4, y - 1), (hx + 7, y + 2), (hx + 7, y + 8), (hx + 5, y + 4), (hx - 4, y + 5)], g[0])  # hair
    c.line([(hx - 6, y + 1), (hx - 3, y - 1), (hx + 3, y - 1)], g[2])
    c.box(hx - 4 + look, y + 8, 3, 2, g[3]), c.box(hx + 1 + look, y + 8, 3, 2, g[3])  # glasses
    if arm is not None:
        c.poly([(x - 9, y + 44), (x + 8, y + 41), (x + 9, y + 54), (x - 8, y + 57)], g[3])
        c.box(x - 6, y + 47, 10, 1, g[1]), c.box(x - 6, y + 50, 8, 1, g[1])
        c.box(x + 5 + arm, y + 44 + arm % 2, 5, 5, g[2]), c.line([(x + 3 + arm, y + 48), (x + 6 + arm, y + 43)], g[0])


def observers() -> None:
    y, h, w = 129, 107, 60
    for name, x, top, poses in (
        ("osserva_a", 566, 38, [(0, None, 0)] * 1 + [(1, None, 0), (2, None, 1), (2, None, 1), (2, None, 1), (1, None, 0), (-1, None, 0), (0, None, 0)]),
        ("osserva_b", 624, 33, [(0, 0, 0), (0, 1, 0), (0, 2, 0), (0, 1, 0), (0, 3, 0), (0, 2, 0), (-1, 0, 0), (-1, 0, 0)]),
        ("osserva_c", 686, 41, [(-1, None, 0), (-1, None, -1), (-2, None, -2), (-2, None, -2), (-2, None, -2), (-2, None, -1), (-1, None, 0)]),
    ):
        cells = []
        for look, arm, lean in poses:
            c = Cv(w, h)
            person(c, 30, top, look, arm, lean)
            cells.append(c)
        strip(name, behind_glass("bg_collaudo", x, y, w, h, cells, 52, 0), x, y)


if __name__ == "__main__":
    save_terrain("settori", [chunk(i) for i in range(6)])
    save_strip("face_settori", faces(), FACE)
    save_strip("hang_settori", hangs(), HANG)
    save_strip("tuft_settori", tufts(), TUFT)
    camera("bg_settori", "camera_a", False)
    camera("bg_settori", "camera_b", True)
    camera("bg_sala_moduli", "camera_c", True)
    passers(), tv(), cloth(), moth(), drawers(), floors(), fans(), loose_cable(), observers()
