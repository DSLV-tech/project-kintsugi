# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""Ala di Risveglio: the oldest wing, a flooded clinic basement. The shared stone kept
recognisable but damp, with lost bricks, clinic tiles, rust and rebar; and animations cut
from the painted plates themselves, so they match them texel for texel.
Run from the repo root: uv run -q tools/wings/risveglio.py"""

from wing_art import *

rng = np.random.default_rng(1908)
INK = (15, 20, 21)
CERAMIC = [(44, 53, 52), (66, 77, 74), (83, 95, 90), (97, 109, 102), (117, 128, 118)]
RUST = [(34, 27, 25), (50, 36, 31), (69, 47, 38), (90, 62, 49)]
CLAY = [(36, 28, 26), (50, 37, 33), (61, 44, 38), (76, 56, 47)]
MOSS = [(30, 42, 33), (43, 58, 42), (58, 75, 51), (77, 94, 62)]
STONE = [(22, 28, 29), (36, 45, 46), (52, 63, 63), (70, 82, 80), (92, 105, 100)]


# --- Small tools --------------------------------------------------------------

def put(a, x, y, c):
    if 0 <= y < a.shape[0] and 0 <= x < a.shape[1]:
        a[y, x, :3] = c
        if a.shape[2] == 4:
            a[y, x, 3] = 255


def rect(a, x, y, w, h, c):
    for j in range(y, y + h):
        for i in range(x, x + w):
            put(a, i, j, c)


def glaze(a, x, y, c, k):
    """Stains a texel that is already painted."""
    if 0 <= y < a.shape[0] and 0 <= x < a.shape[1] and a[y, x, 3]:
        a[y, x, :3] = a[y, x, :3] * (1 - k) + np.array(c) * k


def streak(a, x, y, n, ramp_=RUST, w=2, k=0.65):
    """A stain running down from (x, y), thinning out in steps."""
    for j in range(n):
        half = max(1, round(w * (1 - j / n)))
        f = k * (1 - 0.7 * (j // 3 * 3) / n)
        for i in range(half):
            glaze(a, x + i, y + j, ramp_[1 if (i + j) % 5 else 2], f)


def crack(a, pts):
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(n + 1):
            x, y = round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)
            glaze(a, x + 1, y + 1, STONE[4], 0.35)
            put(a, x, y, INK)


def ceramic(a, x, y, w, h, chip=None, broken=False, tone=0):
    """One glazed tile, nine years under water: lit upper edge, grime in from the joints,
    crazed glaze, here and there a sheen or a lost corner. Each differs by its place."""
    c = CERAMIC
    r = np.random.default_rng(x * 131 + y * 17 + w)
    gy, gx = np.mgrid[:h, :w]
    grime = np.zeros((h, w), bool)  # a couple of soft-edged blotches
    for _ in range(int(r.integers(1, 3))):
        bx, by, bw = r.uniform(2, w - 2), r.uniform(2, h - 2), r.uniform(1.5, 4)
        grime |= np.hypot((gx - bx) / bw, (gy - by) / (bw * .7)) < 1
    dirty, sheen = r.integers(4), r.random() < .3
    for j in range(h):
        for i in range(w):
            if chip is not None:
                cx, cy = (i if chip in (0, 2) else w - 1 - i), (j if chip in (0, 1) else h - 1 - j)
                e = cx + cy + (cx * 3 + cy) % 3 * .8
                if e < 6:
                    if e > 3.5:
                        glaze(a, x + i, y + j, INK, .45)
                    continue
            k = 2 - tone
            if grime[j, i]:
                k -= 1
            near = (j if dirty < 2 else h - 1 - j) + (i if dirty % 2 else w - 1 - i)
            if near < 5 + (i * 7 + j * 3) % 4:
                k = min(k, 1)
            if j == 0 and not grime[0, i]:
                k += 1
            if j == h - 1 or i == w - 1:
                k = min(k, 1)
            if sheen and (i + j) in (w - 3, w - 2) and 2 < j < h - 4:
                k += 1
            if (i, j) in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
                k = 0
            put(a, x + i, y + j, c[int(np.clip(k, 0, 4))])
    for i in range(w):
        glaze(a, x + i, y + h, INK, 0.6)  # its shadow on what is below
    if broken:
        crack(a, [(x + 2, y + h - 2), (x + w // 2, y + h // 2), (x + w // 2 + 1, y + 3), (x + w - 2, y + 1)])


def rebar(a, x, y, n, vertical=False):
    """A ribbed rusty rod."""
    for i in range(n):
        for k, t in enumerate((3, 2, 0)):
            px, py = (x + k, y + i) if vertical else (x + i, y + k)
            put(a, px, py, RUST[max(0, t - (1 if i % 4 == 0 else 0))])


def hole(a, x, y, w, h, seed=0, shallow=False):
    """A lost brick: a ragged mouth, black under the upper edge, dim mortar behind, lit sill."""
    r = np.random.default_rng(seed)

    def ragged(n):
        q = np.clip(np.cumsum(r.integers(-1, 2, n)), 0, 2)
        q[[0, -1]] = 3; q[[1, -2]] = np.maximum(q[[1, -2]], 1)
        return q
    up, down, left, right = ragged(w), ragged(w), ragged(h), ragged(h)
    for j in range(h):
        for i in range(w):
            if j < up[i] or j >= h - down[i] or i < left[j] or i >= w - right[j]:
                continue
            deep = j - up[i]
            c = (12, 16, 17) if deep < 5 or i - left[j] < 3 else (18, 24, 25) if deep < 8 else (25, 33, 33)
            if shallow:  # only the face has come away
                c = STONE[0] if deep < 2 else STONE[1] if deep < 5 else (43, 53, 53)
            if deep >= 5 and (i * 5 + j * 11) % 13 == 0:
                c = (30, 39, 39)
            if j + 1 >= h - down[i]:
                c = STONE[3] if i % 9 else STONE[2]
            elif i + 1 >= w - right[j]:
                c = STONE[2]
            put(a, x + i, y + j, c)
    for _ in range(w // 9):  # crumbs left on the sill
        i = int(r.integers(4, w - 6))
        rect(a, x + i, y + h - 5, 3, 2, STONE[1]); rect(a, x + i, y + h - 5, 2, 1, STONE[2])


def moss_drape(a, x, y, w, seed):
    r = np.random.default_rng(seed)
    n = 2
    for i in range(w):
        n = int(np.clip(n + r.integers(-1, 2), 1, 6))
        if i in (0, w - 1):
            n = 1
        for j in range(n):
            put(a, x + i, y + j, MOSS[2 if j == 0 else 0 if j == n - 1 else 1])


# --- Masonry ------------------------------------------------------------------

def chunks():
    plain = base()
    a = plain.astype(float)
    # Damp: the stone turns greener and each brick gets a tone of its own.
    a[..., :3] *= (0.97, 1.0, 0.96)
    A = [(63, 76), (77, 107), (109, 138), (139, 169), (170, 188)]  # the middle course, rows 33-48
    B = [(63, 91), (92, 122), (123, 153), (154, 183), (184, 188)]  # the course cut by the repeat
    for (x0, x1), m in zip(A, [(1, 1, 1), (1.05, 1.0, .95), (.88, .9, .92), (1.0, 1.03, .98), (1, 1, 1)]):
        a[33:49, x0:x1, :3] *= m
    for (x0, x1), m in zip(B, [(.93, .96, .97), (1.01, 1.0, .97), (.95, .98, .95), (1.05, 1.02, .97), (.93, .96, .97)]):
        a[49:59, x0:x1, :3] *= m
        a[27:33, x0:x1, :3] *= m
    c0 = np.clip(a, 0, 255).astype(np.uint8)
    # Mould creeping along two joints.
    for x0, x1, y in ((80, 104, 47), (128, 150, 57), (142, 165, 32)):
        for x in range(x0, x1):
            glaze(c0, x, y, MOSS[1], 0.6)
            if (x * 5) % 7 < 4:
                glaze(c0, x, y - 1, MOSS[1], 0.45)
    moss_drape(c0, 128, 4, 15, 3)
    out = [c0]

    v = c0.copy()  # 1: lost bricks, a rod showing
    hole(v, 109, 34, 28, 14, 1)
    rebar(v, 109, 39, 28)
    hole(v, 78, 34, 12, 14, 2, True)
    streak(v, 121, 48, 9, w=3)
    hole(v, 95, 10, 19, 9, 3, True)  # the lip broken away under its edge
    rebar(v, 97, 13, 14)
    hole(v, 120, 113, 24, 10, 5, True); rebar(v, 120, 116, 24)
    out.append(v)

    v = c0.copy()  # 2: a stretch of the clinic's old tiling
    for r, row in enumerate(("..####.", ".####x#")):
        for i, t in enumerate(row):
            if t != ".":
                ceramic(v, 69 + i * 15, 29 + r * 14, 14, 13, chip=(i + r) % 4 if (i * 3 + r) % 4 == 0 else None,
                    broken=t == "x", tone=int((i, r) in ((3, 0), (2, 1))))
    streak(v, 118, 31, 22, w=2, k=.5)
    for i in range(8):  # glazed edging along the lip
        if i != 5:
            ceramic(v, 72 + i * 13, 8, 12, 9, chip={0: 0, 4: 3, 6: 2}.get(i), tone=i % 3 == 1)
    out.append(v)

    v = c0.copy()  # 3: rust weeping, one brick replaced with clay
    brick = v[34:48, 140:168, :3].astype(float)  # the stone's own shading, in clay
    g = np.searchsorted(np.percentile(lum(brick), (9, 40, 88)), lum(brick))
    v[34:48, 140:168, :3] = np.array(CLAY)[g]
    for x, y, n, w in ((84, 28, 26, 4), (98, 34, 18, 2), (154, 29, 10, 3), (120, 28, 20, 3)):
        streak(v, x, y, n, w=w)
    for x, n in ((82, 10), (108, 12), (150, 9), (166, 12)):
        streak(v, x, 6, n, w=4, k=.75)
    for x in (90, 140):
        streak(v, x, 111, 13, w=5, k=.8)
    out.append(v)

    v = c0.copy()  # 4: settled and split, mould in the crack
    crack(v, [(100, 29), (104, 36), (112, 38), (117, 46), (127, 49), (131, 56)])
    crack(v, [(117, 46), (110, 52), (108, 56)])
    crack(v, [(127, 49), (140, 45), (149, 47)])
    for x, y in ((103, 37), (113, 40), (119, 48), (128, 52), (111, 53)):
        for i, j in ((0, 0), (1, 0), (-1, 1), (0, 1), (2, 1), (1, 2)):
            glaze(v, x + i, y + j, MOSS[2], .55)
    crack(v, [(126, 4), (124, 9), (129, 13), (127, 18)])
    moss_drape(v, 84, 4, 26, 8); moss_drape(v, 150, 4, 18, 9)
    crack(v, [(104, 112), (112, 118), (110, 124)])
    out.append(v)

    v = c0.copy()  # 5: the last few tiles, and the glue marks of the others
    for i, r in ((0, 0), (1, 1), (4, 0), (5, 0)):
        ceramic(v, 78 + i * 15, 30 + r * 14, 14, 13, chip=(i + 1) % 4 if i != 5 else None, broken=i == 4, tone=i % 2)
    for i, r in ((1, 0), (2, 1), (5, 1)):
        for k in range(13):
            for x, y in ((k, 0), (0, k), (k, 12), (13, k)):
                if (x * 3 + y) % 5:
                    glaze(v, 78 + i * 15 + x, 30 + r * 14 + y, STONE[4], .3)
    ceramic(v, 128, 8, 12, 9, chip=2); ceramic(v, 141, 8, 12, 9, chip=1); moss_drape(v, 74, 4, 12, 12)
    out.append(v)

    # The pillars: rows 28-57 of both side bands.
    for n, v in enumerate(out):
        for x in (4, 259):
            if n == 1:
                hole(v, x + 1, 38, 11, 13, 4, True); rebar(v, x + 5, 38, 13, True)
            elif n in (2, 5):
                for j in range(2 if n == 2 else 1):
                    ceramic(v, x, 30 + j * 13, 12, 12, chip=3 if j else None, tone=1)
            elif n == 3:
                streak(v, x + 3, 29, 26, w=4, k=.7); streak(v, x + 9, 36, 14, w=2)
            elif n == 4:
                crack(v, [(x + 2, 31), (x + 6, 38), (x + 5, 46), (x + 10, 54)])
    for v in out:  # nothing sticks out of the chunk's own outline, and the edges stay plain
        v[..., 3] = plain[..., 3]
        v[plain[..., 3] == 0] = plain[plain[..., 3] == 0]
    save_terrain("risveglio", out)


# --- Decals -------------------------------------------------------------------

def blank(size):
    return np.zeros((size[1], size[0], 4), np.uint8)


def broken_patch(a, cx, cy, rx, ry, seed):
    """A ragged hole through the facing: lit lower rim, shadow under the upper one."""
    r = np.random.default_rng(seed)
    n = 11
    rad = np.interp(np.linspace(0, n, 360), range(n + 1), (lambda q: np.append(q, q[0]))(r.uniform(.72, 1.05, n)))
    ins = np.zeros(a.shape[:2], bool)
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            ins[y, x] = np.hypot(dx, dy) < rad[int(np.degrees(np.arctan2(dy, dx))) % 360]
    for y, x in zip(*np.nonzero(ins)):
        up = next((k for k in range(1, 6) if not ins[y - k, x]), 6)
        c = INK if up < 2 else (20, 26, 27) if up < 5 else (28, 35, 36)
        if not ins[y + 1, x]:
            c = STONE[4]
        elif not ins[y + 2, x] or not ins[y, x + 1]:
            c = STONE[2]
        put(a, x, y, c)
    return ins


def faces():
    cells = []
    a = blank(FACE)  # vent
    rect(a, 15, 19, 34, 26, INK); rect(a, 16, 20, 32, 24, STONE[2])
    rect(a, 16, 20, 32, 1, STONE[4]); rect(a, 16, 20, 1, 24, STONE[3]); rect(a, 16, 43, 32, 1, STONE[1])
    rect(a, 20, 24, 24, 16, (9, 12, 13))
    for j in range(4):
        y = 25 + j * 4
        rect(a, 20, y, 24, 1, STONE[3]); rect(a, 20, y + 1, 24, 1, STONE[1])
    rect(a, 33, 29, 6, 2, (9, 12, 13)); rect(a, 33, 31, 5, 1, STONE[2])  # a bent slat
    for x, y in ((18, 22), (45, 22), (18, 41), (45, 41)):
        put(a, x, y, STONE[4]); put(a, x, y + 1, INK)
    streak(a, 18, 24, 19, w=3); streak(a, 43, 23, 18, w=3); streak(a, 28, 20, 5, w=5)
    for x, n in ((19, 7), (30, 4), (44, 9)):
        for j in range(n):
            a[45 + j, x] = (*RUST[1], 150 - j * 14)
    cells.append(a)

    a = blank(FACE)  # broken facing with rebar
    ins = broken_patch(a, 32, 32, 18, 15, 4)
    b = blank(FACE)
    for y in (26, 36):
        rebar(b, 12, y, 40)
    for x in (24, 38):
        rebar(b, x, 14, 38, True)
    sel = ins & (b[..., 3] > 0) & np.roll(ins, 3, 0) & np.roll(ins, -2, 0)
    a[sel] = b[sel]
    cells.append(a)

    a = blank(FACE)  # clinic tiles
    for r, row in enumerate((".##", "###", "x#.")):
        for i, t in enumerate(row):
            if t != ".":
                ceramic(a, 14 + i * 12, 14 + r * 12, 11, 11, chip={(1, 0): 0, (2, 1): 3, (1, 2): 3, (0, 1): 0}.get((i, r)),
                    broken=t == "x", tone=int((i + r * 2) % 4 == 1))
    streak(a, 34, 15, 26, w=2, k=.55)
    cells.append(a)

    a = blank(FACE)  # drain mouth with a long stain
    yy, xx = np.mgrid[:64, :64]
    d = np.hypot(xx - 31.5, yy - 27.5)
    for lo, hi, c in ((0, 14, INK), (0, 13, RUST[2]), (0, 10, RUST[0]), (0, 9, (8, 11, 12))):
        a[(d >= lo) & (d < hi)] = (*c, 255)
    a[(d >= 11) & (d < 13) & (xx + yy < 54)] = (*RUST[3], 255)
    for x in (27, 32, 37):
        for y in range(18, 38):
            if d[y, x] < 9.5:
                put(a, x, y, RUST[2]); put(a, x + 1, y, RUST[0])
    for x, n in ((26, 9), (29, 15), (30, 18), (31, 20), (32, 16), (35, 10)):
        for j in range(n):
            a[41 + j, x] = (*MOSS[0 if x % 2 else 1], max(0, 190 - j * 8))
    cells.append(a)

    a = blank(FACE)  # enamel sign, half eaten by rust
    rect(a, 14, 23, 36, 18, INK); rect(a, 15, 24, 34, 16, CERAMIC[2]); rect(a, 15, 24, 34, 1, CERAMIC[4])
    rect(a, 15, 39, 34, 1, CERAMIC[0]); rect(a, 17, 26, 30, 1, CERAMIC[0]); rect(a, 17, 37, 30, 1, CERAMIC[0])
    for i in range(18):  # a worn arrow: the way to the tanks, once
        if i not in (5, 6, 11):
            rect(a, 22 + i, 31, 1, 2, CERAMIC[0])
    for i in range(4):
        rect(a, 22 + i, 31 - i, 1, 2 + 2 * i, CERAMIC[0])
    for x, y in ((16, 25), (47, 25), (16, 38), (47, 38)):
        put(a, x, y, RUST[2])
    streak(a, 16, 25, 14, w=3, k=.8); streak(a, 45, 25, 12, w=4, k=.8)
    for x, y in ((46, 39), (47, 38), (48, 39), (48, 38), (48, 37), (47, 39), (15, 39)):
        a[y, x, 3] = 0
    cells.append(a)

    a = blank(FACE)  # clamped conduit stub, cut
    rect(a, 28, 14, 9, 26, INK)
    for x, c in zip(range(29, 36), (1, 3, 3, 2, 2, 1, 0)):
        rect(a, x, 14, 1, 25, RUST[c])
    for y in (19, 32):
        rect(a, 25, y, 15, 4, INK); rect(a, 26, y, 13, 3, STONE[3]); rect(a, 26, y + 2, 13, 1, STONE[1])
        put(a, 27, y + 1, INK); put(a, 37, y + 1, INK)
    a[14:18, 28:37, 3] = np.array([60, 120, 180, 230], np.uint8)[:, None]
    rect(a, 30, 38, 5, 2, INK)
    for x, n, dx in ((30, 9, -1), (32, 12, 0), (34, 8, 1)):  # the wires inside
        for j in range(n):
            put(a, x + dx * (j // 4), 39 + j, STONE[1] if j < n - 2 else RUST[3])
    cells.append(a)
    save_strip("face_risveglio", cells, FACE)

    cells = []
    a = blank(HANG)  # two cut cables
    for x0, n, s in ((12, 34, 1), (18, 22, -1)):
        for j in range(n):
            x = x0 + round(s * 2.2 * np.sin(j / 9))
            put(a, x, j, STONE[1]); put(a, x + 1, j, STONE[0]); put(a, x + 2, j, INK)
            if j > n - 4:
                put(a, x, j, RUST[3]); a[j, x + 2, 3] = 0
    cells.append(a)
    a = blank(HANG)  # roots
    for x0, n, f in ((13, 30, 5), (16, 40, 8), (20, 19, 4), (9, 13, 6)):
        for j in range(n):
            x = x0 + round(1.8 * np.sin(j / f + x0))
            put(a, x, j, (46, 36, 31) if j < n * .7 else (34, 28, 26))
            if j < n * .4:
                put(a, x + 1, j, (28, 22, 21))
    cells.append(a)
    a = blank(HANG)  # lime dripping through
    for x, n in ((11, 4), (12, 8), (13, 14), (14, 9), (15, 5), (18, 4), (19, 9), (20, 5)):
        for j in range(n):
            put(a, x, j, CERAMIC[2] if j < 2 and x % 2 else CERAMIC[1] if x in (12, 13, 19) else CERAMIC[0])
    cells.append(a)
    a = blank(HANG)  # bent rebar
    for j in range(20):
        x = 15 + max(0, j - 11) // 2
        for k, t in enumerate((3, 2, 0)):
            put(a, x + k, j, RUST[max(0, t - (j % 4 == 0))])
    cells.append(a)
    save_strip("hang_risveglio", cells, HANG)

    cells = []
    a = blank(TUFT)  # moss with a few blades
    for x, h in ((6, 2), (7, 3), (8, 3), (9, 5), (10, 3), (11, 4), (12, 3), (13, 7), (14, 3), (15, 4), (16, 3), (17, 5), (18, 3), (19, 3), (20, 2), (21, 1)):
        for j in range(h):
            put(a, x + (j > 4), 15 - j, MOSS[min(2, 0 if j < 1 else 1 + (j >= h - 1))])
    cells.append(a)
    a = blank(TUFT)  # fallen tile shards
    for x, w, h, t in ((5, 6, 3, 2), (12, 4, 2, 1), (17, 7, 4, 2), (26, 3, 2, 1)):
        for j in range(h):
            rect(a, x + j // 2, 15 - j, max(1, w - j), 1, CERAMIC[t + (j == h - 1) - (j == 0)])
    cells.append(a)
    a = blank(TUFT)  # crumbled brick
    for x, w, h in ((8, 9, 5), (18, 5, 3), (5, 3, 2), (24, 3, 1)):
        rect(a, x, 16 - h, w, h, CLAY[1]); rect(a, x, 16 - h, w - 1, 1, CLAY[3]); rect(a, x, 15, w, 1, CLAY[0])
    cells.append(a)
    a = blank(TUFT)  # thin grass
    for x, h, d in ((8, 5, -1), (10, 8, 0), (12, 6, 1), (19, 6, -1), (20, 4, 1)):
        for j in range(h):
            put(a, x + d * (j // 3), 15 - j, MOSS[0 if j < 2 else 1 if j < h - 2 else 2])
    cells.append(a)
    save_strip("tuft_risveglio", cells, TUFT)


# --- Animations cut from the plates -------------------------------------------

UV = []  # what to write in rooms_data.gd


def cut(name, plate, box, frames, note=""):
    """Frames are whole copies of the box: keep only the texels that differ from the plate."""
    x0, y0, x1, y1 = box
    # The node sits on a whole world px, two texels: an odd centre would shift it by one.
    assert (x0 + x1) % 4 == 0 and (y0 + y1) % 4 == 0, (name, box)
    src = plate[y0:y1, x0:x1]
    cells = []
    for f in frames:
        f = f.astype(np.uint8).copy()
        f[(f[..., :3] == src[..., :3]).all(-1)] = 0
        cells.append(f)
    save_strip(f"anim_risveglio_{name}", cells)
    UV.append((name, len(cells), (x0 + x1) / 2 / 1280, (y0 + y1) / 2 / 720, note))


SWING = [0, 2, 3, 2, 0, -2, -3, -2]


def sway(name, plate, box, core, top, offsets, power=1.0):
    """Swings what hangs in columns `core` of the box; the plain wall beside it takes up the slack."""
    x0, y0, x1, y1 = box
    p = plate[y0:y1, x0:x1]
    h, w = p.shape[:2]
    xs = np.arange(w)
    b = np.interp(xs + x0, [x0, core[0], core[1], x1 - 1], [0, 1, 1, 0])
    frames = []
    for o in offsets:
        f = p.copy()
        for j in range(h):
            d = round(o * max(0.0, (j + y0 - top) / (y1 - top)) ** power) if o >= 0 else \
                -round(-o * max(0.0, (j + y0 - top) / (y1 - top)) ** power)
            f[j] = p[j, np.clip(np.round(xs - d * b).astype(int), 0, w - 1)]
        frames.append(f)
    cut(name, plate, box, frames)


def lum(a):
    return a[..., :3].astype(float) @ np.array([.299, .587, .114])


def lab():
    p = load("bg_lab")
    # The long loop of cable: lifted off the wall along its traced curve, then swung.
    x0, y0, x1, y1 = box = (868, 0, 984, 184)
    r = p[y0:y1, x0:x1].copy()
    t = np.linspace(0, 1, 500)
    cx = np.interp(t, [0, .2, .35, .45, .5, .55, .62, .72, .84, 1], [885, 888, 898, 912, 926, 939, 950, 960, 966, 969])
    cy = np.interp(t, [0, .2, .35, .45, .5, .55, .62, .72, .84, 1], [0, 75, 128, 158, 166, 158, 138, 105, 70, 0])
    yy, xx = np.mgrid[y0:y1, x0:x1]
    mask = np.zeros(xx.shape, bool)
    for a_, b_ in zip(cx, cy):
        mask |= np.hypot(xx - a_, yy - b_) < 6.5
    mask &= yy > 92  # above, it runs behind the other loop
    h, w = mask.shape
    frames = []
    for o in (0, 1, 2, 3, 3, 2, 1, 0):
        f = r.copy()
        for j in range(92, h):
            d = round(o * ((j - 92) / 80) ** .8)
            left = 0
            for i in range(w):  # what it uncovers, a texel or two, takes the wall on its left
                if not mask[j, i]:
                    left = i
                elif i - left <= d:
                    f[j, i] = r[j, left]
            for i in range(w - d):
                if mask[j, i]:
                    f[j, i + d] = r[j, i]
        frames.append(f)
    cut("cavo", p, box, frames)

    x0, y0, x1, y1 = box = (592, 274, 692, 306)  # the tank's surface
    r = p[y0:y1, x0:x1]
    frames = []
    for n in range(8):
        f = r.copy()
        for i in range(4, x1 - x0 - 4):
            d = round(1.6 * np.sin(i / 14 + n * np.pi / 4))
            for j in range(4, y1 - y0 - 4):
                f[j, i] = r[j - (d if 6 <= j <= 22 else 0), i]
        frames.append(f)
    cut("pelo", p, box, frames, "tank surface")

    cells = []  # moths around the lamp
    for n in range(14):
        f = np.zeros((60, 72, 4), np.uint8)
        for k, (rx, ry, ph, s) in enumerate(((26, 15, 0, 1), (17, 21, 2.2, -1), (30, 10, 4.1, 1))):
            a_ = ph + s * n * 2 * np.pi / 14
            x, y = round(36 + rx * np.cos(a_)), round(30 + ry * np.sin(a_ * 2 + ph))
            put(f, x, y, (58, 52, 40)); put(f, x + 1, y, (58, 52, 40))
            wing = (150, 140, 104)
            for q in (-1, 2):
                put(f, x + q, y - 1 if (n + k) % 2 else y, wing)
        cells.append(f)
    save_strip("anim_risveglio_falene", cells)
    UV.append(("falene", 14, 252 / 1280, 150 / 720, "moths"))


def ducts():
    p = load("bg_ducts")
    x0, y0, x1, y1 = box = (364, 256, 428, 324)  # the plate at 368..424 becomes a fan's housing
    r = p[y0:y1, x0:x1]
    yy, xx = np.mgrid[:y1 - y0, :x1 - x0]
    cx, cy = 32.0, 34.0
    d = np.hypot(xx - cx, yy - cy)
    ang = np.arctan2(yy - cy, xx - cx)
    frames = []
    for n in range(8):
        f = r.copy()
        f[d < 23.5, :3] = INK
        f[(d < 22.5), :3] = (13, 18, 19)
        q = (ang - n * np.pi / 16 + d / 60) % (np.pi / 2)
        lit = np.where(np.sin(ang) < -.2, 1, 0)  # blades catch the light from above
        for lo, hi, k in ((0, .16, 3), (.16, .5, 2), (.5, .78, 1)):
            s = (d > 5) & (d < 21) & (q >= lo) & (q < hi)
            f[s, :3] = np.array(STONE)[np.maximum(0, k - 1 + lit[s])]
        f[(d < 23.5) & (d >= 22) & (ang > 0), :3] = RUST[3]
        f[(d < 6), :3] = INK
        f[(d < 5), :3] = RUST[1]
        f[(d < 5) & (xx + yy < cx + cy - 2), :3] = RUST[3]
        for y in (18, 26, 34, 42, 50):  # the guard's wires
            s = (yy == y) & (d < 23); f[s, :3] = (106, 98, 78)
            s = (yy == y + 1) & (d < 23); f[s, :3] = INK
        s = (xx == 32) & (d < 23); f[s, :3] = (106, 98, 78)
        s = (xx == 33) & (d < 23); f[s, :3] = INK
        frames.append(f)
    cut("ventola", p, box, frames)

    cells = []  # a rat looking out of the missing brick at 444..472 x 413..421
    for s in "012223220122100":
        f = np.zeros((8, 28, 4), np.uint8)
        k = int(s)
        if k:
            x = 11 + (1 if k == 3 else 0)
            for q in (0, 5):
                put(f, x + q, 3, (74, 80, 58) if k == 1 else (158, 164, 118))
                if k > 1:
                    put(f, x + q + 1, 3, (74, 80, 58))
        cells.append(f)
    save_strip("anim_risveglio_topo", cells)
    UV.append(("topo", len(cells), 458 / 1280, 417 / 720, "rat"))


def contain():
    p = load("bg_contain")
    dark = lum(p) < 40
    # Someone behind the second window: comes up out of the dark, stands, goes back.
    x0, y0, x1, y1 = box = (588, 266, 692, 422)
    r = p[y0:y1, x0:x1]
    yy, xx = np.mgrid[y0:y1, x0:x1]
    free = dark[y0:y1, x0:x1].copy()
    for a_, b_ in ((601, 617), (631, 647), (661, 676)):
        free &= ~((xx >= a_) & (xx < b_))
    free &= (xx > 590) & (xx < 688)
    frames = []
    for k, dx in ((0, 0), (1, 0), (2, 1), (3, 1), (3, 2), (3, 1), (2, 0), (1, 0), (0, 0)):
        f = r.copy()
        if k:
            hx, hy = 638 + dx, 312  # the bar hides the nose: one eye on each side of it
            ux, uy = xx - hx, yy - hy
            skull = np.hypot(ux / 19, uy / 23) < 1
            jaw = (np.abs(ux) < 13 - np.maximum(0, uy - 22) * .7) & (uy > 0) & (uy < 33)
            neck = (np.abs(ux) < 7) & (uy >= 28) & (uy < 46)
            sh = (uy >= 42) & (np.abs(ux) < 12 + np.minimum(32, (uy - 42) * 2.4))
            head = skull | jaw
            v = np.zeros(xx.shape, int)
            v[head | neck | sh] = 1
            v[head & (np.hypot((ux + 6) / 16, (uy + 4) / 22) < 1)] = 2
            v[skull & (uy < -7) & (np.hypot((ux + 7) / 11, (uy + 14) / 7) < 1)] = 3
            for side in (-1, 1):
                v[np.hypot((ux - side * 11) / 6, uy / 5) < 1] = 0  # sockets
                v[head & (np.hypot((ux - side * 11) / 5, (uy - 9) / 2) < 1)] = 3 if side < 0 else 2  # cheekbones
                v[head & (np.hypot((ux - side * 11) / 3.5, (uy - 17) / 6) < 1)] = 1 if side < 0 else 0
            v[(uy == 24) & (np.abs(ux) < 7)] = 0
            v[neck & (np.abs(ux + 4) < 1.5)] = 2
            v[sh & (np.abs(uy - 50 - np.abs(ux) * .12) < 1.6) & (np.abs(ux) > 4)] = 3  # collarbones
            v[sh & (np.abs(uy - 53 - np.abs(ux) * .12) < 1.6) & (np.abs(ux) > 4)] = 0
            for q in range(4):  # ribs
                b = np.abs(uy - 66 - q * 9 - ux ** 2 * .012)
                v[sh & (b < 1.6) & (np.abs(ux) > 2) & (np.abs(ux) < 22)] = 2 if q < 3 else 1
                v[sh & (b >= 1.6) & (b < 3.5) & (np.abs(ux) < 22)] = 0
            body = v > 0
            tone = np.array([(9, 14, 16), (24, 32, 34), (38, 48, 47), (54, 65, 61)])
            tone = tone[0] + (tone - tone[0]) * (0, .35, .7, 1)[k]
            s = free & (body)
            f[s, :3] = tone[v[s]]
            if k > 1:
                for ex in (hx - 12, hx + 11):
                    s = free & (yy >= hy) & (yy < hy + 2) & (xx >= ex) & (xx < ex + 2)
                    f[s, :3] = (112, 138, 126) if k == 3 else (52, 68, 64)
        frames.append(f)
    cut("figura", p, box, frames, "figure behind bars")

    # The root that grips the second window: a slow beat runs out along it.
    x0, y0, x1, y1 = box = (676, 194, 780, 470)
    r = p[y0:y1, x0:x1].astype(int)
    red = (r[..., 0] > r[..., 1] + 16) & (r[..., 0] > r[..., 2] + 14) & (lum(r) < 95)
    yy, xx = np.mgrid[y0:y1, x0:x1]
    red &= ~((yy > 255) & (yy < 309) & (xx > 703))  # the painted stripes
    dist = np.full(red.shape, -1)
    front = np.zeros_like(red); front[333 - y0:338 - y0, 694 - x0:700 - x0] = True
    front &= red
    n = 0
    while front.any():
        dist[front] = n
        g = front.copy()
        for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            g |= np.roll(front, s, ax)
        front = g & red & (dist < 0)
        n += 1
    print("root", (dist >= 0).sum(), "texels, reach", n)
    frames = []
    for k in range(9):
        f = r.copy()
        if k:
            c = (k - 1) * 17
            for lo, hi, m in ((-16, 14, 1.18), (-8, 7, 1.42)):
                s = (dist >= 0) & (dist >= c + lo) & (dist < c + hi)
                f[s, :3] = np.clip(r[s, :3] * np.array([m, 1 + (m - 1) * .35, 1 + (m - 1) * .35]), 0, 255)
        frames.append(f)
    cut("radice", p, box, frames, "root pulse")


def workshop():
    p = load("bg_workshop")
    sway("gancio", p, (348, 0, 412, 252), (358, 402), 0, SWING)
    sway("gancio2", p, (424, 60, 480, 184), (434, 470), 0, [round(o * .8) for o in SWING])
    x0, y0, x1, y1 = box = (776, 158, 804, 174)  # the meter's last drum turns
    r = p[y0:y1, x0:x1]
    frames = []
    for n in range(8):
        f = r.copy()
        f[4:12, 18:24] = np.roll(r[4:12, 18:24], -n, 0)
        frames.append(f)
    cut("contatore", p, box, frames)


SCREENS = [(1016, 312, 1047, 339), (1077, 305, 1112, 338), (996, 366, 1023, 387), (1045, 366, 1092, 402), (1112, 365, 1136, 383)]


def archive():
    p = load("bg_archive")
    x0, y0, x1, y1 = box = (992, 300, 1140, 420)
    r = p[y0:y1, x0:x1]
    r_ = np.random.default_rng(5)
    frames = [r.copy() for _ in range(6)]
    for n, (a_, b_, c_, d_) in enumerate(SCREENS):
        sx, sy, w, h = a_ - x0, b_ - y0, c_ - a_, d_ - b_
        s = r[sy:sy + h, sx:sx + w]
        flat = np.sort(s[..., :3].reshape(-1, 3), 0)
        glass, ink = flat[len(flat) // 3], flat[int(len(flat) * .985)]
        rows = h // 4
        lines = [[int(q) for q in r_.integers(0, max(2, w // 2), 2)] for _ in range(rows + 6)]
        for k in range(1, 6):
            f = frames[k]
            for j in range(h):
                f[sy + j, sx:sx + w, :3] = glass * (1.0 if j % 2 else .9)
            for q in range(rows):
                ind, gap = lines[q + k][0] // 3, lines[q + k][1]
                if (q + k) % 5 == 3:
                    continue  # an empty line
                y = sy + 1 + q * 4
                for i in range(2 + ind, w - 3 - gap // 2):
                    if (i * 5 + q * 3 + k * 3) % 11 not in (0, 4):
                        f[y, sx + i, :3] = ink * .85
            if n == 4:  # this one follows a heartbeat instead
                for j in range(h):
                    f[sy + j, sx:sx + w, :3] = glass * (1.0 if j % 2 else .9)
                prev = 0
                for i in range(1, w - 1):
                    u = (i + k * 4) % 20
                    y = {9: -4, 10: 5, 11: -1}.get(u, 0)
                    for j in range(min(y, prev), max(y, prev) + 1):
                        f[sy + h // 2 + j, sx + i, :3] = ink * .9
                    prev = y
            c = s[1:4, 2:9, :3]  # the reflection stays on the glass
            f[sy + 1:sy + 4, sx + 2:sx + 9, :3] = np.maximum(f[sy + 1:sy + 4, sx + 2:sx + 9, :3], c)
    cut("schermi", p, box, frames)

    x0, y0, x1, y1 = box = (716, 336, 764, 396)  # a sheet lifting in the draught
    r = p[y0:y1, x0:x1]
    sheet = r[6:48, 7:39].copy()
    paper = np.zeros(sheet.shape[:2], bool)
    paper[1:36, :30] = True
    paper[36:40, :30] = lum(sheet[36:40, :30]) > 118  # the torn foot
    frames = []
    for o in (0, 1, 2, 3, 2, 3, 1, 0):
        f = r.copy()
        if o:
            for j in range(10, 46):
                wall = r[min(6 + j, 44), 41:47]
                for i in range(35):
                    f[6 + j, 6 + i] = wall[(i + j) % 6]
            for shade in (True, False):
                for j in range(10, 42):
                    t_ = (j - 10) / 31
                    d, up = round(o * t_ ** 1.6), round(o * .8 * t_)
                    for i in range(32):
                        if paper[j, i] and shade:
                            f[7 + j - up, 8 + i + d, :3] = (58, 52, 46)
                        elif paper[j, i]:
                            f[6 + j - up, 7 + i + d] = sheet[j, i]
        frames.append(f)
    cut("foglio", p, box, frames)


def scarti():
    p = load("bg_scarti")
    sway("busto", p, (396, 168, 512, 404), (408, 506), 0, SWING)
    sway("busto2", p, (782, 148, 902, 384), (792, 894), 0, SWING)
    x0, y0, x1, y1 = box = (186, 302, 238, 358)  # the hand hanging off the shelf
    r = p[y0:y1, x0:x1]
    frames = []
    for o in (0, 1, 2, 3, 3, 1, 0, 2, 0):
        f = r.copy()
        for i in range(6, 24):
            for j in range(20, 50):  # the fingers curl: their lower half shortens
                f[j, i] = r[min(j + round(o * (j - 20) / 22 * (1 if i < 17 else .6)), y1 - y0 - 1), i]
        frames.append(f)
    cut("dita", p, box, frames)


if __name__ == "__main__":
    chunks()
    faces()
    for room in (lab, ducts, contain, workshop, archive, scarti):
        room()
    for n, f, u, v, note in UV:
        print(f'{{"type": "anim", "tex": "anim_risveglio_{n}", "at": [{u:.5f}, {v:.5f}], "frames": {f}}}  # {note}')
