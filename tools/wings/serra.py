# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""Serra dei Tessuti: glazed greenhouse tiles invaded by roots, moss and tissue in the
joints, plus the room animations, most of them warped out of the painted plates themselves.
Run from the repo:  uv run -q tools/wings/serra.py"""

import math

from wing_art import *

TILE = [(25, 33, 33), (35, 46, 45), (43, 56, 54), (50, 65, 61), (57, 73, 68), (72, 90, 82), (92, 110, 99)]
GROUT = (21, 26, 27)
CONCRETE = [(20, 23, 24), (28, 31, 31), (37, 39, 37), (46, 47, 43), (57, 56, 50)]
STONE = [(24, 28, 27), (38, 44, 41), (54, 62, 57), (70, 79, 71), (87, 97, 86), (108, 118, 103), (136, 145, 125)]
FLESH = [(24, 20, 22), (52, 38, 38), (73, 54, 51), (96, 72, 66), (122, 95, 85)]  # outline .. light
MOSS = [(23, 32, 28), (32, 44, 35), (44, 58, 43), (58, 73, 51), (76, 90, 63)]
METAL = [(16, 21, 23), (33, 42, 43), (49, 61, 60), (67, 81, 77), (93, 108, 99)]
RUST = [(43, 32, 28), (62, 43, 34), (84, 57, 42)]


def put(a, x, y, c):
    x, y = int(x), int(y)
    if 0 <= y < a.shape[0] and 0 <= x < a.shape[1]:
        a[y, x, :3] = c
        a[y, x, 3] = 255


def rect(a, x, y, w, h, c):
    a[max(y, 0):y + h, max(x, 0):x + w, :3] = c
    a[max(y, 0):y + h, max(x, 0):x + w, 3] = 255


def curve(points, step=0.25):
    """Points of a Catmull-Rom curve, with how far along each is (0..1)."""
    p = [np.array(q, float) for q in points]
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]
    out, n = [], len(p) - 3
    for i in range(n):
        a, b, c, d = p[i:i + 4]
        m = max(2, int(np.hypot(*(c - b)) / step))
        for j in range(m):
            t = j / m
            q = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2 + (3 * b - a - 3 * c + d) * t**3)
            out.append((q[0], q[1], (i + t) / n))
    return out


def root(a, points, w0, w1=0.5, pal=FLESH, outline=True, both=False):
    """A tapering root lit from above left: outline, then body, then its light side.
    With "both" it is thin at its start too, as if it surfaced there."""
    pts = curve(points)

    def radius(t):
        return (w0 + (w1 - w0) * t) / 2 * (min(1, 0.2 + t * 4) if both else 1)
    for grow, layer in ((1.0, 0), (0.0, 1)):
        if layer == 0 and not outline:
            continue
        for x, y, t in pts:
            r = radius(t) + grow
            for yy in range(math.floor(y - r), math.ceil(y + r) + 1):
                for xx in range(math.floor(x - r), math.ceil(x + r) + 1):
                    if (xx - x) ** 2 + (yy - y) ** 2 <= max(r * r, 0.3):
                        put(a, xx, yy, pal[0] if layer == 0 else pal[1])
    for x, y, t in pts:
        r = radius(t)
        for f, c in ((0.0, 2), (0.45, 3)):
            if r > 0.7 or f == 0.0:
                put(a, x - r * f, y - r * f, pal[c])
        if r > 1.6 and int(t * 40) % 5 < 3:
            put(a, x - r * 0.7, y - r * 0.7, pal[4])


def moss(a, x, y, w, h, rng, down=True):
    """A clump: a lit crown and ragged strands."""
    ph = rng.uniform(0, 6.28)
    for i in range(w):
        k = math.sin(math.pi * (i + 0.5) / w) ** 0.6 * (0.62 + 0.38 * math.sin(i * 0.9 + ph))
        n = round(h * k * rng.uniform(0.7, 1.15))
        for j in range(n):
            tone = 3 - round(3 * j / max(n, 1)) if down else 1 + round(2 * j / n)
            if rng.random() < 0.12:
                tone += 1
            put(a, x + i, y + j if down else y - j, MOSS[min(max(tone, 0), 4)])


# --- Terrain -------------------------------------------------------------------

BX, BY, BW, BH = BRICKS
COLS = [0, 16, 31, 47, 62, 78, 94, 109, 125]  # eight tiles in 125 texels
PLATE = load("bg_camera_stagna")


def paint(x, y, w, h):
    """The brushwork of a patch of the airlock's plate, as -1..1 around its mean."""
    p = PLATE[y:y + h, x:x + w, :3] @ np.array([0.299, 0.587, 0.114])
    p = p - p.mean()
    return np.clip(p / max(2 * p.std(), 1e-3), -1, 1)


def tile(a, c, r, rng, tone=None):
    x0, x1, y0 = BX + COLS[c] + 1, BX + COLS[c + 1], BY + r * 16 + 1
    w, h = x1 - x0, 15
    tone = rng.choice([2.3, 2.7, 3.0, 3.3]) if tone is None else tone
    p = paint(int(rng.integers(860, 1180)), int(rng.integers(400, 480)), w, h)
    for j in range(h):
        for i in range(w):
            k = tone + 0.75 * p[j, i] - 0.5 * (j / h)
            if j == 0:
                k = tone + 1.3
            elif i == 0:
                k = tone + 0.6
            if j == h - 1 or i == w - 1:
                k = 1  # one shared dark bevel: any two variants meet on it
            if (i, j) in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
                k = 0
            put(a, x0 + i, y0 + j, TILE[int(np.clip(round(k), 0, 5))])
    return x0, y0, w, h


def hole(a, c, r, rng):
    """A fallen tile: the mortar bed behind it, in the shadow of its neighbours."""
    x0, x1, y0 = BX + COLS[c] + 1, BX + COLS[c + 1], BY + r * 16 + 1
    w = x1 - x0
    p = paint(int(rng.integers(340, 460)), int(rng.integers(60, 150)), w, 15)
    for j in range(14):
        for i in range(w - 1):
            k = 1.9 + 1.2 * p[j, i]
            if j < 2 or i < 1:
                k = 0
            elif j == 2:
                k -= 1
            elif (j % 4 == 0) and 2 < i < w - 3:
                k += 1  # the trowel's combing
            put(a, x0 + i, y0 + j, CONCRETE[int(np.clip(round(k), 0, 4))])


def crack(a, pts):
    for x, y, _ in curve(pts, 0.5):
        put(a, BX + x, BY + y, TILE[0])
        q = a[BY + int(y) + 1, BX + int(x), :3]
        if tuple(q) != TILE[0]:
            put(a, BX + x, BY + y + 1, TILE[4])


def flesh_joint(a, c0, c1, r, rng):
    """Tissue swelling out of a horizontal joint: thin, dim, uneven."""
    y = BY + r * 16
    x0, x1 = BX + COLS[c0] + 3, BX + COLS[c1] - 3
    for x in range(x0, x1):
        k = math.sin(math.pi * (x - x0 + 0.5) / (x1 - x0))
        h = 1 + round(k * (2.2 + 1.6 * math.sin(x * 0.42 + c0) + rng.uniform(-0.3, 0.3)))
        for j in range(-(h // 2), h - h // 2 + 1):
            put(a, x, y + j, FLESH[1] if j == h - h // 2 else FLESH[2])
        if h > 1:
            put(a, x, y - h // 2, FLESH[3])
    return x0, x1


def lip_moss(a, x, w, h, rng):
    moss(a, BX + x, LIP_ROWS[0] + 3, w, h, rng)


def base_chunk():
    a = ramp(base(), STONE)
    rng = np.random.default_rng(3)
    rect(a, BX, BY, BW, BH, GROUT)
    for r in range(2):
        for c in range(8):
            tile(a, c, r, rng)
    # Underside and pillars a step darker than the lip, so the floor stays the lightest.
    for y0, y1, x0, x1 in ((*UNDER_ROWS, BX, BX + BW), (BY, BY + BH, *LEFT_COLS), (BY, BY + BH, *RIGHT_COLS)):
        a[y0:y1, x0:x1, :3] = (a[y0:y1, x0:x1, :3] * 0.8).astype(np.uint8)
    return a


def terrain():
    plain = base_chunk()
    out = [plain]

    # 1: a fallen tile, roots coming out of it; moss on the lip.
    a, rng = plain.copy(), np.random.default_rng(11)
    hole(a, 2, 0, rng)
    root(a, [(BX + 35, BY + 11), (BX + 42, BY + 9), (BX + 48, BY + 14), (BX + 58, BY + 15), (BX + 70, BY + 20)], 2.4, 0.5)
    root(a, [(BX + 38, BY + 10), (BX + 41, BY + 17), (BX + 39, BY + 25)], 1.6, 0.5)
    tile(a, 6, 1, rng, 1.8)
    lip_moss(a, 30, 26, 6, rng)
    lip_moss(a, 92, 12, 4, rng)
    moss(a, BX + 60, UNDER_ROWS[0] + 11, 18, 4, rng)
    moss(a, 9, BY + 12, 8, 7, rng)
    out.append(a)

    # 2: tissue in the joints.
    a, rng = plain.copy(), np.random.default_rng(12)
    flesh_joint(a, 3, 6, 1, rng)
    for y in range(BY + 17, BY + 26):  # and a little way down an upright one
        put(a, BX + 78, y, FLESH[2 if y < BY + 22 else 1])
    crack(a, [(12, 3), (17, 8), (18, 13)])
    tile(a, 0, 1, rng, 3.6)
    lip_moss(a, 72, 14, 5, rng)
    moss(a, 260, BY + 16, 7, 6, rng)
    out.append(a)

    # 3: cracked and stained tiles, one gone.
    a, rng = plain.copy(), np.random.default_rng(13)
    hole(a, 5, 1, rng)
    hole(a, 6, 1, rng)
    tile(a, 1, 0, rng, 1.8)
    tile(a, 4, 0, rng, 3.6)
    crack(a, [(63, 4), (70, 9), (77, 12), (86, 14)])
    crack(a, [(20, 18), (25, 23), (24, 29)])
    for x, n in ((99, 11), (100, 14), (101, 7), (35, 9), (36, 5)):  # condensation has run here
        for j in range(n):
            put(a, BX + x, BY + 1 + j, TILE[1] if j < n - 2 else TILE[2])
    lip_moss(a, 8, 16, 4, rng)
    moss(a, 3, BY + 8, 7, 8, rng)
    out.append(a)

    # 4: moss up from the joints, damp.
    a, rng = plain.copy(), np.random.default_rng(14)
    for x, y, w, h in ((18, 16, 20, 7), (52, 1, 12, 5), (84, 16, 14, 8), (104, 1, 10, 4)):
        moss(a, BX + x, BY + y, w, h, rng)
    tile(a, 7, 0, rng, 3.5)
    lip_moss(a, 56, 34, 8, rng)
    lip_moss(a, 104, 10, 4, rng)
    moss(a, BX + 20, UNDER_ROWS[0] + 10, 24, 5, rng)
    moss(a, 260, BY + 10, 8, 9, rng)
    out.append(a)

    # 5: one long root over the tiles.
    a, rng = plain.copy(), np.random.default_rng(15)
    root(a, [(BX + 8, BY + 16), (BX + 24, BY + 11), (BX + 42, BY + 17), (BX + 62, BY + 15),
             (BX + 82, BY + 22), (BX + 104, BY + 19)], 3, 0.5, both=True)
    root(a, [(BX + 44, BY + 17), (BX + 53, BY + 23), (BX + 56, BY + 28)], 2, 0.6)
    root(a, [(BX + 66, BY + 15), (BX + 75, BY + 9), (BX + 87, BY + 6)], 2, 0.6)
    tile(a, 7, 1, rng, 2.0)
    out.append(a)
    save_terrain("serra", out)


# --- Decals --------------------------------------------------------------------

def cell(size):
    return np.zeros((size[1], size[0], 4), np.uint8)


def broken(a, rng, cx=32, cy=32, rx=15, ry=13):
    """An irregular hole in the tiling, down to the mortar; returns its mask."""
    ph = rng.uniform(0, 6.28, 3)
    m = np.zeros(a.shape[:2], bool)
    p = paint(int(rng.integers(340, 400)), 60, a.shape[1], a.shape[0])
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            t = math.atan2(y - cy, x - cx)
            r = 1 + 0.14 * math.sin(3 * t + ph[0]) + 0.1 * math.sin(5 * t + ph[1]) + 0.05 * math.sin(11 * t + ph[2])
            m[y, x] = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < r * r
    for y, x in zip(*np.nonzero(m)):
        up, left = m[y - 1, x] and m[y - 2, x], m[y, x - 1]
        k = 1.7 + 1.3 * p[y, x]
        if not up:
            k = 0
        elif not left:
            k = 0.4
        put(a, x, y, CONCRETE[int(np.clip(round(k), 0, 4))])
    for y, x in zip(*np.nonzero(m)):  # the broken glaze catches light on the lower rim
        if not m[y + 1, x]:
            put(a, x, y + 1, TILE[5])
        if not m[y, x + 1]:
            put(a, x + 1, y, TILE[4])
        if not m[y - 1, x]:
            put(a, x, y - 1, TILE[1])
    return m


def plate_box(a, x, y, w, h):
    rect(a, x - 1, y - 1, w + 2, h + 3, METAL[0])
    rect(a, x, y, w, h, METAL[2])
    rect(a, x, y, w, 1, METAL[4])
    rect(a, x, y + 1, 1, h - 1, METAL[3])
    rect(a, x, y + h - 1, w, 1, METAL[1])


FONT = {"S": "111100111001111", "E": "111100110100111", "R": "110101110101101", "A": "010101111101101",
        "3": "111001011001111", "U": "101101101101111", "M": "101111111101101", "I": "111010010010111",
        "D": "110101101101110", "O": "111101101101111", "T": "111010010010010", "À": "010101111101101"}


def text(a, x, y, s, c):
    for ch in s:
        for i, b in enumerate(FONT.get(ch, "0" * 15)):
            if b == "1":
                put(a, x + i % 3, y + i // 3, c)
        x += 4


def faces():
    out = []
    # A vent with roots pushing through the slats.
    a = cell(FACE)
    plate_box(a, 18, 20, 28, 24)
    rect(a, 21, 23, 22, 18, METAL[0])
    for j in range(5):
        rect(a, 21, 24 + j * 4, 22, 1, METAL[3])
        rect(a, 21, 25 + j * 4, 22, 1, METAL[1])
    for x, y in ((19, 21), (44, 21), (19, 42), (44, 42)):
        put(a, x, y, METAL[0])
    root(a, [(29, 32), (24, 37), (25, 44), (20, 50)], 2.6, 0.6)
    root(a, [(34, 28), (39, 34), (37, 41), (42, 48)], 2.6, 0.6)
    root(a, [(31, 36), (33, 43), (30, 51)], 1.8, 0.5)
    out.append(a)
    # Broken patch with the reinforcing mesh.
    a = cell(FACE)
    m = broken(a, np.random.default_rng(21))
    for x in (25, 33, 40):
        for y in range(64):
            if m[y, x] and m[y - 2, x]:
                put(a, x, y, RUST[1])
                put(a, x + 1, y, CONCRETE[0])
    for y in (28, 36):
        for x in range(64):
            if m[y, x] and m[y - 2, x]:
                put(a, x, y, RUST[2])
                put(a, x, y + 1, CONCRETE[0])
    out.append(a)
    # Broken patch where tissue has grown over the mortar.
    a = cell(FACE)
    m = broken(a, np.random.default_rng(29), rx=14, ry=11)
    for cx, cy, r in ((27, 34, 5.2), (35, 35, 6.2), (31, 30, 4.0), (40, 32, 3.4)):
        for y in range(64):
            for x in range(64):
                d = math.hypot(x - cx, (y - cy) * 1.25) / r
                if d < 1 and m[y, x]:
                    lit = d * 0.6 + ((x - cx) + 1.4 * (y - cy)) / (2.4 * r)
                    put(a, x, y, FLESH[3] if lit < -0.15 else FLESH[2] if lit < 0.62 else FLESH[1])
    root(a, [(36, 40), (39, 46), (37, 53)], 2, 0.5)
    root(a, [(26, 38), (22, 43), (23, 49)], 1.6, 0.5)
    out.append(a)
    # Enamel plaque.
    a = cell(FACE)
    rect(a, 17, 23, 31, 18, METAL[0])
    rect(a, 18, 24, 29, 15, (78, 88, 78))
    rect(a, 18, 24, 29, 1, (108, 117, 101))
    rect(a, 18, 38, 29, 1, (54, 63, 58))
    text(a, 19, 29, "SERRA 3", (28, 36, 36))
    for x, y in ((19, 25), (45, 25), (19, 37), (45, 37)):
        put(a, x, y, RUST[1])
    for x, n in ((20, 6), (44, 8), (45, 4)):
        for j in range(n):
            put(a, x, 38 + j, RUST[0 if j > 2 else 1])
    moss(a, 26, 36, 14, 5, np.random.default_rng(5))
    out.append(a)
    # Roots out of a crack.
    a = cell(FACE)
    for x, y, t in curve([(20, 25), (27, 29), (33, 28), (40, 33), (45, 32)]):
        for j in range(-1, 2 if 0.15 < t < 0.85 else 0):
            put(a, x, y + j, CONCRETE[0])
    root(a, [(28, 29), (26, 36), (30, 42), (27, 50)], 3, 0.6)
    root(a, [(35, 30), (39, 37), (36, 43), (40, 49)], 2.6, 0.6)
    root(a, [(29, 38), (22, 41), (19, 47)], 1.6, 0.5)
    out.append(a)
    # An irrigation nozzle: a stub of pipe, its flange, the damp under it.
    a = cell(FACE)
    moss(a, 25, 38, 14, 12, np.random.default_rng(8))
    for y in range(64):
        for x in range(64):
            d = math.hypot(x - 31.5, y - 30.5)
            if d < 10:
                k = 0 if d > 9 else 2 + (1 if (x - 31.5) + (y - 30.5) < -5 else -1 if (x - 31.5) + (y - 30.5) > 6 else 0)
                if d < 5.5:
                    k = 4 if d > 4.5 and y > 31 else 0
                put(a, x, y, METAL[k])
    for x, y in ((24, 30), (38, 30), (31, 23), (31, 37)):
        rect(a, x, y, 2, 2, METAL[4])
        put(a, x + 1, y + 1, METAL[0])
    out.append(a)
    save_strip("face_serra", out, FACE)


def hangs():
    out = []
    a = cell(HANG)  # a wisp of rootlets
    root(a, [(15, -2), (16, 10), (15, 22), (16, 34), (15, 43)], 1.8, 0.4)
    root(a, [(12, -2), (11, 8), (12, 17), (11, 24)], 1, 0.4, outline=False)
    root(a, [(19, -2), (20, 7), (20, 15)], 1, 0.4, outline=False)
    root(a, [(16, 14), (19, 21), (19, 30)], 1, 0.4, outline=False)
    out.append(a)
    a = cell(HANG)
    root(a, [(9, -2), (10, 6), (9, 14)], 1, 0.4, outline=False)
    root(a, [(20, -2), (19, 9), (20, 19), (19, 27)], 1.6, 0.4)
    root(a, [(23, -2), (24, 6), (23, 11)], 1, 0.4, outline=False)
    out.append(a)
    a = cell(HANG)
    moss(a, 6, 0, 20, 13, np.random.default_rng(31))
    out.append(a)
    a = cell(HANG)
    root(a, [(17, -2), (16, 7), (17, 14), (16, 20)], 1.2, 0.4)
    moss(a, 9, 0, 13, 6, np.random.default_rng(32))
    out.append(a)
    save_strip("hang_serra", out, HANG)


def tufts():
    out = []
    for seed, clumps, sprouts in ((41, [(6, 14, 4)], []), (42, [(9, 9, 3)], [(12, 8, -1), (16, 6, 1)]),
                                  (43, [(3, 8, 3), (17, 11, 4)], []), (44, [(12, 10, 3)], [(17, 9, 1)])):
        a, rng = cell(TUFT), np.random.default_rng(seed)
        for x, h, s in sprouts:
            for j in range(h):
                put(a, x + round(s * (j / h) ** 2 * 2), 15 - j, MOSS[1 if j < h // 2 else 2])
            tx, ty = x + s * 2, 15 - h
            for i in range(1, 4):  # two small leaves
                put(a, tx + i, ty - (i == 2), MOSS[3 if i < 3 else 2])
                put(a, tx - i, ty + 1 - (i == 1), MOSS[2])
        for x, w, h in clumps:
            moss(a, x, 15, w, h, rng, down=False)
        out.append(a)
    save_strip("tuft_serra", out, TUFT)


# --- Animations ----------------------------------------------------------------

def where(name, x, y, w, h):
    assert w % 2 == 0 and h % 2 == 0 and (x + w // 2) % 2 == 0 and (y + h // 2) % 2 == 0, (name, "off the grid")
    print(f"    {name}: at [{(x + w / 2) / 1280:.5f}, {(y + h / 2) / 720:.5f}]")


def crop(plate, x, y, w, h):
    return load(plate)[y:y + h, x:x + w].copy()


def grow_mask(m, n=1):
    for _ in range(n):
        p = np.pad(m, 1)
        m = p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    return m


def warm(a, t):
    c = a[..., :3].astype(int)
    return c[..., 0] - c[..., 2] > t


def heal(a, m):
    """The wall behind a mask: each hole takes the nearest wall texels of its row."""
    out = a.copy()
    for y in range(a.shape[0]):
        free = np.nonzero(~m[y])[0]
        for x in np.nonzero(m[y])[0]:
            if len(free):
                near = free[np.argsort(np.abs(free - x))[:4]]
                out[y, x] = a[y, near[(x * 5 + y * 3) % len(near)]]
    return out


def moved(a, m, wall, dx, dy):
    """The masked drawing displaced by whole texels over the healed wall. Texels that end
    up as painted are left transparent."""
    h, w = m.shape
    out = wall.copy()
    yy, xx = np.mgrid[0:h, 0:w]
    sx = np.clip(xx - np.round(dx).astype(int), 0, w - 1)
    sy = np.clip(yy - np.round(dy).astype(int), 0, h - 1)
    hit = m[sy, sx]
    out[hit] = a[sy, sx][hit]
    out[..., 3] = 255
    out[(out[..., :3] == a[..., :3]).all(-1) | ~(m | hit), 3] = 0
    if not (np.round(dx).any() or np.round(dy).any()):
        out[..., 3] = 0
    return out


def sway(name, plate, box, pivot, amp, levels, warm_at=14, power=1.6, keep=None):
    """Something hanging or standing that leans: still at the pivot, most at the far end."""
    x, y, w, h = box
    a = crop(plate, *box)
    m = warm(a, warm_at)
    if keep is not None:
        m &= keep(*np.mgrid[y:y + h, x:x + w])
    m = grow_mask(m, 2)  # with its dark outline
    m[0] = m[-1] = False
    m[:, 0] = m[:, -1] = False
    wall = heal(a, grow_mask(m))
    yy, xx = np.mgrid[y:y + h, x:x + w]
    d = np.hypot(xx - pivot[0], yy - pivot[1])
    k = (d / d[m].max()) ** power
    save_strip(name, [moved(a, m, wall, amp[0] * s * k, amp[1] * s * k) for s in levels])
    where(name, *box)


def breathe(name, plate, box, foot, amp, levels, warm_at, keep=None):
    """Tissue that swells upwards from its foot line. It only grows, so nothing to heal."""
    x, y, w, h = box
    a = crop(plate, *box)
    yy, xx = np.mgrid[y:y + h, x:x + w]
    m = warm(a, warm_at) & (yy < foot)
    if keep is not None:
        m &= keep(yy, xx)
    side = np.sin(np.pi * np.clip((xx - x) / w, 0, 1))
    k = np.clip((foot - yy) / (foot - y), 0, 1) ** 0.6 * side
    save_strip(name, [moved(a, m, a, 0 * k, -amp * s * k) for s in levels])
    where(name, *box)


def needles():
    """The two gauges of the airlock: the dial is repainted without its needle."""
    for name, (cx, cy), angles in (
            ("anim_serra_ago_a", (505, 278), [-45, -45, -40, -45, -52, -45, -42, -47]),
            ("anim_serra_ago_b", (763, 253), [-45, -38, -28, -14, -20, -10, -24, -36])):
        x, y, w, h = cx - 13, cy - 14, 26, 28
        x -= (x + w // 2) % 2
        y -= (y + h // 2) % 2
        a = crop("bg_camera_stagna", x, y, w, h)
        yy, xx = np.mgrid[y:y + h, x:x + w]
        d = np.hypot(xx - cx, yy - cy)
        off = np.abs((xx - cx) + (yy - cy)) / math.sqrt(2)  # from the painted needle, at 45 degrees
        dial = heal(a, (d < 10) & ((off < 1.6) | (d < 3.6)))
        cells = []
        for g in angles:
            f = dial.copy()
            t = math.radians(g)
            for r in np.arange(-5, 9.2, 0.4):
                put(f, round(cx - x + math.cos(t) * r), round(cy - y + math.sin(t) * r), (30, 30, 28))
            rect(f, cx - x - 1, cy - y - 1, 3, 3, (24, 24, 24))
            f[d > 9.4, 3] = 0
            cells.append(f)
        save_strip(name, cells)
        where(name, x, y, w, h)


def seep():
    """The greenhouse is pushing out under the airlock's hatch; it breathes, barely."""
    box = (576, 446, 128, 84)
    cells = []
    for s in (0, 1, 2, 3, 3, 2, 1):
        a = cell((box[2], box[3]))
        g = s * 0.28
        root(a, [(54, 8), (44, 24), (47, 36), (36, 47), (33, 62)], 4 + g, 0.7)
        root(a, [(46, 33), (55, 43), (53, 55)], 2.4 + g / 2, 0.6)
        root(a, [(65, 8), (70, 27), (64, 39), (70, 53), (66, 72)], 5 + g, 0.7)
        root(a, [(67, 33), (79, 41), (84, 53), (93, 59)], 3 + g / 2, 0.6)
        root(a, [(80, 6), (90, 19), (103, 22), (112, 34)], 3.2 + g, 0.7)
        root(a, [(38, 4), (28, 16), (21, 24), (10, 28)], 3 + g, 0.7)
        root(a, [(74, 8), (77, 22), (75, 31)], 2 + g, 0.6)
        yy, xx = np.mgrid[box[1]:box[1] + box[3], box[0]:box[0] + box[2]]
        behind = np.hypot(xx - 640, yy - 359) < 109  # the hatch's flange
        shade = np.roll(a[..., 3] > 0, (3, 2), (0, 1)) & (a[..., 3] == 0)
        a[shade] = (12, 18, 20, 110)
        a[behind, 3] = 0
        cells.append(a)
    save_strip("anim_serra_soglia", cells)
    where("anim_serra_soglia", *box)


def tube():
    """The dead tube over the middle shelf tries to start."""
    box = (574, 236, 132, 28)
    cells = []
    for s in (0, 1, 0, 2, 1, 3, 0):
        a = cell((box[2], box[3]))
        if s:
            c = [(104, 134, 134), (140, 172, 168), (196, 216, 206)][s - 1]
            x0, x1 = (14, 40) if s == 1 else (14, 118)
            rect(a, x0, 14, x1 - x0, 2, c)
            rect(a, x0, 16, x1 - x0, 1, tuple(int(v * 0.8) for v in c))
            for j in range(3):  # three hard steps of light on the wall below
                rect(a, x0 - j, 19 + j * 3, x1 - x0 + 2 * j, 3, c)
                a[19 + j * 3:22 + j * 3, x0 - j:x1 + j, 3] = (14 * s) // (j + 1)
        cells.append(a)
    save_strip("anim_serra_neon", cells)
    where("anim_serra_neon", *box)


def bubbles():
    """One jar's worth: three bubbles rising past the culture, swaying."""
    n, w, h = 12, 28, 32
    cells = []
    for i in range(n):
        a = cell((w, h))
        for x, lag, big in ((7, 0.0, 1), (20, 0.4, 0), (22, 0.75, 1)):
            t = (i / n + lag) % 1
            y = 30 - t * 25
            xx = x + round(math.sin(t * 9 + x))
            put(a, xx, y, (176, 186, 150))
            if big and t > 0.25:
                put(a, xx + 1, y, (134, 148, 122))
                put(a, xx, y + 1, (134, 148, 122))
        cells.append(a)
    save_strip("anim_serra_bolle", cells)


def porthole():
    """Something turns over behind the fogged glass of the incubator."""
    cx, cy, box = 394, 357, (372, 334, 44, 44)
    x, y, w, h = box
    a = crop("bg_colture", *box)
    yy, xx = np.mgrid[y:y + h, x:x + w]
    glass = np.hypot(xx - cx, yy - cy) < 21.5
    cells = []
    for i in range(9):
        t = i / 8
        px, py = cx - 34 + 68 * t, cy + 8 - 7 * math.sin(math.pi * t)
        d = np.hypot((xx - px) / 11, (yy - py) / 15)
        f = a.copy().astype(float)
        for r, k in ((1.0, 0.86), (0.75, 0.74), (0.45, 0.66)):
            f[d < r, :3] = a[d < r, :3] * k
        f = f.astype(np.uint8)
        f[..., 3] = np.where(glass & (d < 1), 255, 0)
        cells.append(f)
    save_strip("anim_serra_oblo", cells)
    where("anim_serra_oblo", *box)


def animations():
    needles()
    seep()
    slow = (0, 0.5, 1, 1, 0.5)
    cream = 28
    breathe("anim_serra_tessuto_a", "bg_vivaio", (346, 160, 88, 36), 190, 3, slow, cream)
    breathe("anim_serra_tessuto_b", "bg_vivaio", (570, 312, 72, 36), 340, 3, slow, cream)
    breathe("anim_serra_tessuto_c", "bg_vivaio", (1026, 312, 80, 36), 340, 3, slow, cream)
    tube()
    bubbles()
    porthole()
    lean = (0, 0.4, 1, 0.6, 0, -0.5, -0.8, -0.3)
    sway("anim_serra_radice_a", "bg_pozzo", (572, 470, 64, 144), (580, 470), (5, -1), lean, 12)
    sway("anim_serra_radice_b", "bg_pozzo", (1076, 310, 80, 108), (1080, 310), (4, -1), lean, 12)
    breathe("anim_serra_condotto", "bg_pozzo", (756, 272, 152, 44), 312, 2, slow, 12)
    gust = (0, 0.5, 1, 0.6, 0, -0.4)
    sway("anim_serra_palma_a", "bg_recinto", (350, 246, 168, 132), (433, 336), (3, 1), gust, 34,
         keep=lambda y, x: (y > 252) & ((y < 334) | (x < 384) | (x > 482)))
    sway("anim_serra_palma_b", "bg_recinto", (796, 264, 152, 116), (872, 336), (3, 1), gust, 24,
         keep=lambda y, x: (y < 334) | (x < 822) | (x > 922))


if __name__ == "__main__":
    terrain()
    faces()
    hangs()
    tufts()
    animations()
