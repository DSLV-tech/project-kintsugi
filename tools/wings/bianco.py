# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""Reparto Bianco: ceramic panels, and what stirs in the immaculate wall.
Run from the repo: uv run -q tools/wings/bianco.py"""

import math

from PIL import ImageDraw

from wing_art import *

# Cold ceramic, dark to light. The panels stay under the plate's own value, so floor and
# characters still separate from the bright wall behind; only the lip comes near it.
C = [(33, 42, 48), (57, 69, 76), (83, 97, 104), (103, 118, 124), (118, 133, 138),
     (131, 146, 150), (148, 163, 166), (176, 190, 193), (212, 224, 226)]
JOINT, DEEP, EDGE, LOW, BODY, HIGH, BEVEL, LIP, CREST = range(9)
STAIN = [(97, 109, 107), (107, 120, 118)]
GLOW = [(124, 152, 160), (150, 182, 189), (184, 212, 217)]
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
X, Y, W, H = BRICKS


def put(a, x, y, c):
    a[y, x, :3] = C[c] if isinstance(c, int) else c
    a[y, x, 3] = 255


def panel(a, x0, y0, x1, y1):
    """A slab with a lit upper edge, a shaded lower one and a soft falloff between."""
    for y in range(y0, y1):
        for x in range(x0, x1):
            k = (y - y0) / max(1, y1 - y0 - 1)
            c = LOW if k + (BAYER[y % 4, x % 4] - 0.5) * 0.3 > 0.7 else BODY
            if y == y0:
                c = BEVEL
            elif y == y1 - 1:
                c = EDGE
            elif x == x0:
                c = HIGH
            elif x == x1 - 1:
                c = EDGE
            put(a, x, y, c)
    for x, y in ((x0, y0), (x1 - 1, y0), (x0, y1 - 1), (x1 - 1, y1 - 1)):
        put(a, x, y, EDGE)  # softened corners


def wall(a, cuts, course=None):
    """The brick repeat: joints all round it (every chunk has the same), panels inside."""
    a[Y:Y + H, X:X + W] = (*C[DEEP], 255)
    a[Y + H - 1, X:X + W, :3] = C[EDGE]
    xs = [0, *cuts, W - 1]
    for i in range(len(xs) - 1):
        rows = [(1, H - 1)] if course is None or i not in course else [(1, 15), (16, H - 1)]
        for r0, r1 in rows:
            panel(a, X + xs[i] + 1, Y + r0, X + xs[i + 1], Y + r1)


LIP_TONES = [JOINT, CREST, CREST, LIP, LIP, BEVEL, BEVEL, BEVEL, HIGH, HIGH, HIGH, BODY, LOW, EDGE, DEEP, JOINT]
UNDER_TONES = [JOINT, DEEP, LOW, LOW, LOW, LOW, EDGE, EDGE, EDGE, EDGE, EDGE, DEEP, DEEP, DEEP, DEEP, JOINT]
SIDE_TONES = [JOINT, BEVEL, HIGH, BODY, BODY, BODY, BODY, LOW, LOW, LOW, LOW, EDGE, EDGE, DEEP, DEEP, JOINT]


def lip(a, seams):
    y0 = LIP_ROWS[0]
    for r, t in enumerate(LIP_TONES):
        a[y0 + r, X:X + W] = (*C[t], 255)
    for s in (0, *seams):  # thin joints between the slabs, the crest runs on over them
        a[y0 + 3:y0 + 14, X + s, :3] = C[EDGE]
        if s:
            a[y0 + 4:y0 + 12, X + s + 1, :3] = C[LIP]


def under(a, seams):
    y0 = UNDER_ROWS[0]
    for r, t in enumerate(UNDER_TONES):
        a[y0 + r, X:X + W] = (*C[t], 255)
    for s in (0, *seams):
        a[y0 + 2:y0 + 14, X + s, :3] = C[DEEP]


def pillars(a, notch=None):
    for c, t in enumerate(SIDE_TONES):
        a[Y:Y + H, LEFT_COLS[0] + c] = (*C[t], 255)
        a[Y:Y + H, RIGHT_COLS[1] - 1 - c] = (*C[t], 255)
    for c0, c1 in (LEFT_COLS, RIGHT_COLS):
        a[Y, c0 + 1:c1 - 1, :3] = C[DEEP]  # one joint each repeat, in line with the panels'
        a[Y + 1, c0 + 1:c1 - 1, :3] = C[BEVEL]
        if notch:
            a[Y + notch, c0 + 3:c1 - 3, :3] = C[DEEP]
            a[Y + notch + 1, c0 + 3:c1 - 3, :3] = C[HIGH]


def chunk(cuts, course=None, lips=(), unders=(), notch=None):
    a = np.zeros((*CHUNK, 4), np.uint8)
    wall(a, cuts, course)
    lip(a, lips)
    under(a, unders)
    pillars(a, notch)
    return a


def screw(a, x, y):
    put(a, x, y, DEEP)
    put(a, x + 1, y, EDGE)
    put(a, x, y + 1, EDGE)
    put(a, x + 1, y + 1, HIGH)


def slot(a, x0, y, x1):
    """A flush vent slit: dark, with light catching its lower edge."""
    a[y, x0:x1, :3] = C[DEEP]
    a[y + 1, x0:x1, :3] = C[JOINT]
    a[y + 2, x0:x1, :3] = C[BEVEL]


def crack(a, pts, fine=2):
    """One hairline: a dark thread, a lit chip here and there along its lower side."""
    im = Image.fromarray(a)
    ImageDraw.Draw(im).line(pts, fill=(*C[DEEP], 255))
    b = np.array(im)
    ys, xs = np.nonzero((b != a).any(-1))
    for i, (y, x) in enumerate(zip(ys, xs)):
        if i % fine == 0 and y + 1 < a.shape[0] and (b[y + 1, x] == a[y + 1, x]).all() and a[y + 1, x, 3]:
            b[y + 1, x, :3] = C[HIGH]
    a[:] = b


def terrain():
    plain = chunk([62], lips=[62], unders=[62])
    for x in (4, 57, 66, 119):
        screw(plain, X + x, Y + 4)
        screw(plain, X + x, Y + 26)

    wide = chunk([], unders=[40, 84], lips=[31, 93])  # one uninterrupted slab

    seam = chunk([40, 86], course=[0, 2], lips=[62], notch=16)

    light = chunk([28], lips=[28])  # a recessed strip of light, tired
    a, y = light, Y + 14
    a[y - 1, X + 42:X + 112, :3] = C[DEEP]
    a[y, X + 42:X + 112, :3] = C[JOINT]
    a[y + 1, X + 43:X + 111, :3] = GLOW[1]
    a[y + 2, X + 43:X + 111, :3] = GLOW[0]
    a[y + 1, X + 52:X + 98, :3] = GLOW[2]
    a[y + 3, X + 42:X + 112, :3] = C[BEVEL]
    a[y + 4, X + 46:X + 108:2, :3] = C[HIGH]
    a[y + 5, X + 53:X + 101:4, :3] = C[HIGH]

    split = chunk([50, 96], course=[1], lips=[50, 96], unders=[62])
    for x in (4, 45):
        screw(split, X + x, Y + 4)

    flaw = chunk([62], lips=[62], unders=[62])  # what spoils the perfection
    crack(flaw, [(X + 71, Y + 1), (X + 75, Y + 7), (X + 74, Y + 11), (X + 81, Y + 17), (X + 83, Y + 24), (X + 88, Y + 28)])
    crack(flaw, [(X + 81, Y + 17), (X + 87, Y + 19), (X + 90, Y + 18)])
    crack(flaw, [(X + 78, LIP_ROWS[0] + 3), (X + 80, LIP_ROWS[0] + 8), (X + 79, LIP_ROWS[0] + 12)])
    for x, n in ((20, 9), (21, 19), (22, 24), (23, 15), (24, 21), (25, 11), (31, 6), (32, 13), (33, 8)):
        for y in range(2, 2 + n):  # damp has run down from the joint
            if BAYER[y % 4, x % 4] > y / (n + 2) - 0.25:
                flaw[Y + y, X + x, :3] = STAIN[1 if y < n * 0.6 else 0]
    save_terrain("bianco", [plain, wide, seam, light, split, flaw])


def cell(size):
    return np.zeros((size[1], size[0], 4), np.uint8)


def plate(a, x0, y0, x1, y1):
    """A cover let into the panel: shadow gap round it, then the slab."""
    a[y0 + 1:y1 - 1, x0:x1] = (*C[DEEP], 255)
    a[y0:y1, x0 + 1:x1 - 1] = (*C[DEEP], 255)
    panel(a, x0 + 1, y0 + 1, x1 - 1, y1 - 1)


def faces():
    out = []
    a = cell(FACE)  # air grille
    plate(a, 16, 20, 48, 44)
    for y in (24, 28, 32, 36):
        slot(a, 21, y, 43)
    out.append(a)

    a = cell(FACE)  # service hatch with its flush handle
    plate(a, 18, 18, 46, 46)
    for x, y in ((21, 21), (41, 21), (21, 41), (41, 41)):
        screw(a, x, y)
    a[29:34, 26:38, :3] = C[DEEP]
    a[30:33, 27:37, :3] = C[JOINT]
    a[33, 27:37, :3] = C[BEVEL]
    a[30, 30:34, :3] = C[LOW]
    a[31, 30:34, :3] = C[EDGE]
    out.append(a)

    a = cell(FACE)  # the ward's hexagon, stamped into a tile of its own
    plate(a, 13, 13, 51, 51)
    for y in range(64):
        for x in range(64):
            px, py = x - 31.5, y - 31.5
            d = max(abs(px), abs(px) * 0.5 + abs(py) * 0.866)
            for r in (13.5, 5.5):
                if abs(d - r) < 1.0:
                    put(a, x, y, DEEP if py < 0 or (abs(py) < 6 and px < 0) else BEVEL)
            if 6.5 < d < 12.5 and abs(px) < 0.9:
                put(a, x, y, EDGE)
    out.append(a)

    a = cell(FACE)  # pressure port
    plate(a, 18, 18, 46, 46)
    for y in range(64):
        for x in range(64):
            px, py = x - 31.5, y - 31.5
            d = math.hypot(px, py)
            if d < 10:
                lit = -(py + px * 0.4) / 10
                c = DEEP if d > 9 else (BEVEL if lit > 0.35 else HIGH if lit > -0.2 else LOW) if d > 6 else JOINT if d > 5 or py < -2 else DEEP
                put(a, x, y, c)
    put(a, 33, 33, BEVEL)
    put(a, 34, 33, HIGH)
    out.append(a)

    a = cell(FACE)  # a chipped tile, the dark substrate showing
    im = Image.fromarray(a)
    d = ImageDraw.Draw(im)
    d.polygon([(24, 27), (30, 22), (37, 24), (41, 30), (38, 36), (33, 35), (29, 40), (25, 35)], fill=(*C[JOINT], 255))
    d.line([(24, 27), (30, 22), (37, 24), (41, 30)], fill=(*C[EDGE], 255))
    d.line([(41, 31), (38, 36), (33, 35), (29, 40), (25, 35)], fill=(*C[BEVEL], 255))
    d.line([(28, 28), (33, 27), (36, 30)], fill=(*C[DEEP], 255))
    d.line([(29, 32), (32, 31)], fill=(*C[DEEP], 255))
    d.line([(41, 29), (45, 26), (46, 21)], fill=(*C[DEEP], 255))
    d.line([(29, 40), (30, 44), (28, 47)], fill=(*C[DEEP], 255))
    out.append(np.array(im))
    save_strip("face_bianco", out, FACE)


# --- On the plates ------------------------------------------------------------

DARK = [(38, 52, 61), (55, 73, 84), (79, 100, 111), (112, 135, 146), (150, 172, 181), (214, 230, 234)]


def eye(size, center, r_open, look, spin, inside):
    """An iris of six blades in the wall. r_open 0: shut, only its seams show."""
    out = cell(size)
    w, h = size
    normals = [(math.cos(spin + k * math.pi / 3), math.sin(spin + k * math.pi / 3)) for k in range(6)]
    for y in range(h):
        for x in range(w):
            px, py = x - center[0], y - center[1]
            if not inside(px, py):
                continue
            hs = [px * nx + py * ny for nx, ny in normals]
            if max(hs) < r_open:
                d = math.hypot(px - look, py)
                edge = max(hs) > r_open - 1.3
                c = 1 if edge and py < 0 else 0 if d < r_open * 0.36 else 3 if d < r_open * 0.36 + 1.2 else 2 if d < r_open * 0.8 else 1
                put(out, x, y, DARK[c])
                continue
            for (nx, ny), v in zip(normals, hs):  # the blades' edges run on past the opening
                if abs(v - r_open) < 0.55 and -px * ny + py * nx > r_open * 0.5:
                    put(out, x, y, (176, 194, 201))
    if r_open > 3:
        gx, gy = round(center[0] + look - r_open * 0.25), round(center[1] - r_open * 0.3)
        put(out, gx, gy, DARK[5])
        if r_open > 8:
            put(out, gx + 1, gy, DARK[5])
            put(out, gx, gy + 1, DARK[4])
    return out


def eyes():
    hexa = lambda x, y: max(abs(x), abs(x) * 0.5 + abs(y) * 0.866) < 22
    steps = [(0, 0), (3, 0), (7, 0), (11, 0), (13, 0), (13, 0), (13, -3), (13, -4), (13, -4), (13, -1), (13, 3), (13, 4), (13, 4), (13, 0), (8, 0), (3, 0), (0, 0)]
    save_strip("anim_bianco_occhio", [cell((48, 52))] + [
        eye((48, 52), (23.5, 25.5), r, look, 0.2 + r * 0.06, hexa) for r, look in steps])

    disc = lambda x, y: math.hypot(x, y) < 8.2
    steps = [(1, 0), (3.5, 0), (5.6, 0), (5.6, 0), (5.6, -2), (5.6, -2), (5.6, -2), (5.6, 0), (5.6, 2), (5.6, 2), (3.5, 0), (1, 0)]
    save_strip("anim_bianco_lente", [cell((20, 20))] + [
        eye((20, 20), (9.5, 9.5), r, look, r * 0.12, disc) for r, look in steps])


def camera():
    """The lens by the door turns to one side, waits, then to the other."""
    p = load("bg_atrio_bianco")
    cx, cy, n = 405, 390, 11
    src = p[cy - n:cy + n + 1, cx - n:cx + n + 1].copy()
    frames = []
    for dx in (0, -1, -2, -3, -3, -3, -3, -2, 0, 1, 2, 3, 3, 3, 3, 2, 1):
        f = cell((23, 23))
        if dx:
            for y in range(23):
                for x in range(23):
                    if math.hypot(x - n, y - n) < 8.4:
                        put(f, x, y, (112, 129, 141) if y < n else (134, 152, 163))  # the socket
            for y in range(23):
                for x in range(23):
                    if math.hypot(x - n, y - n) < 5.6 and 0 <= x + dx < 23:
                        f[y, x + dx] = src[y, x]
        frames.append(f)
    save_strip("anim_bianco_camera", frames)


def fill_wall(p, mask):
    """The bare wall under a mask: colours spread in from its pale surroundings."""
    a = p[..., :3].astype(float)
    known = ~mask & (a.sum(-1) > 600)
    a[~known] = a[known].mean(0)
    for _ in range(500):
        m = (np.roll(a, 1, 0) + np.roll(a, -1, 0) + np.roll(a, 1, 1) + np.roll(a, -1, 1)) / 4
        a[~known] = m[~known]
    return a


def arm(name, box, poly, pivot, line_at=None):
    """The scalpel hand twitches on its wrist; the rest of the arm stays painted."""
    x0, y0, x1, y1 = box
    p = load("bg_sala_operatoria")[y0:y1, x0:x1]
    im = Image.new("L", (x1 - x0, y1 - y0))
    ImageDraw.Draw(im).polygon([(x - x0, y - y0) for x, y in poly], fill=1)
    mask = np.array(im) > 0
    bare = fill_wall(p, mask)
    if line_at:  # the panel's joint that passes behind it
        for y in range(line_at[1] - y0, line_at[2] - y0):
            bare[y, :] = p[y, line_at[0] - x0, :3]
    frames = []
    for deg in (0, 3, 8, 7, 8, 7.5, 8, 5, 2, -2, -1, 1):
        f = cell((x1 - x0, y1 - y0))
        if deg:
            f[mask, :3] = bare[mask]
            f[mask, 3] = 255
            c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
            for y in range(f.shape[0]):
                for x in range(f.shape[1]):
                    dx, dy = x + x0 - pivot[0], y + y0 - pivot[1]
                    sx, sy = round(pivot[0] + dx * c + dy * s - x0), round(pivot[1] - dx * s + dy * c - y0)
                    if 0 <= sx < f.shape[1] and 0 <= sy < f.shape[0] and mask[sy, sx]:
                        if not mask[y, x] and p[sy, sx, :3].astype(int).sum() > 640:
                            continue  # wall carried along: leave the plate's
                        f[y, x] = p[sy, sx]
        frames.append(f)
    save_strip(name, frames)


def monitor():
    """The flat line; now and then three beats and a pause go by."""
    p = load("bg_sala_operatoria")
    x0, x1, y0, y1 = 330, 430, 344, 384
    line = p[367, 380, :3]
    dark = p[375, 380, :3]
    beat = {0: 0, 1: -3, 2: 0, 3: 4, 4: -15, 5: -6, 6: 9, 7: 2, 8: 0}
    wave = np.zeros(300, int)
    for b in range(3):
        for k, v in beat.items():
            wave[20 + b * 24 + k] = v
    frames = []
    n = 24
    for i in range(n):
        f = cell((x1 - x0, y1 - y0))
        if i:
            head = int(i * (190 / n))  # the sweep's front, texels
            for x in range(x1 - x0):
                age = head - x
                if not 0 <= age < 90:
                    continue
                v, u = wave[x], wave[x - 1] if x else 0
                lo, hi = sorted((v, u))
                if v == 0 and u == 0:
                    continue
                f[367 - y0 - 1:367 - y0 + 2, x] = (*dark, 255)  # off the resting line
                k = 1.0 if age < 45 else 0.6
                f[367 - y0 + lo:367 - y0 + hi + 1, x] = (*(line * k + dark * (1 - k)).astype(np.uint8), 255)
        frames.append(f)
    # two rows would be neater, but the strip must stay under 1024 px: keep the beats' part
    frames = [f[:, 16:88] for f in frames]
    save_strip("anim_bianco_battito", frames[::2])


terrain()
faces()
eyes()
camera()
arm("anim_bianco_braccio_a", (212, 312, 290, 432),
    [(227, 322), (232, 318), (243, 317), (250, 322), (257, 344), (263, 362), (269, 366), (269, 374), (278, 416),
     (274, 417), (262, 396), (255, 379), (246, 379), (240, 362), (233, 361), (227, 340)], (232, 370))
arm("anim_bianco_braccio_b", (980, 326, 1054, 436),
    [(1010, 346), (1021, 344), (1025, 336), (1034, 334), (1041, 338), (1043, 350), (1042, 360), (1033, 362),
     (1030, 392), (1017, 394), (1012, 401), (996, 425), (990, 426), (990, 419), (1000, 398), (1003, 384)],
    (1041, 370), (996, 358, 364))
monitor()
