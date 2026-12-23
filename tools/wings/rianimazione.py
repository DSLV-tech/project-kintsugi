# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""Ala di Rianimazione: old glazed hospital tiles with a bottle-green dado along every edge,
and what still moves in the ward. uv run -q tools/wings/rianimazione.py"""

from PIL import ImageDraw

from wing_art import *

# The game sets a strip's centre on whole world px, two texels: cells are cut from the
# plates so that their centre falls on even texels.

GROUT = (25, 33, 32)
TILE = [(41, 52, 49), (51, 64, 59), (58, 72, 66), (66, 81, 74), (84, 100, 91)]
SLAB = [(58, 69, 64), (88, 101, 92), (104, 118, 107), (118, 132, 120), (152, 165, 150)]
DADO = [(22, 43, 39), (29, 58, 52), (37, 71, 63), (58, 96, 85)]
MORTAR = [(27, 29, 27), (40, 41, 37), (51, 50, 45), (62, 60, 53)]
RUST = [(48, 40, 33), (68, 50, 38), (88, 62, 44)]
STEEL = [(24, 31, 31), (43, 53, 52), (63, 75, 72), (86, 99, 94), (122, 136, 128)]
RUBBER = [(20, 25, 25), (31, 38, 37), (43, 51, 49), (60, 69, 65)]


def blot(h: int, w: int, cell: int, seed: int) -> np.ndarray:
    """Smooth value noise 0..1: broad patches, not grain."""
    g = np.random.default_rng(seed).random((h // cell + 2, w // cell + 2))
    y, x = np.arange(h) / cell, np.arange(w) / cell
    yi, xi = y.astype(int), x.astype(int)
    fy, fx = (y - yi)[:, None], (x - xi)[None, :]
    a = g[yi][:, xi] * (1 - fx) + g[yi][:, xi + 1] * fx
    b = g[yi + 1][:, xi] * (1 - fx) + g[yi + 1][:, xi + 1] * fx
    return a * (1 - fy) + b * fy


def clear(size: tuple[int, int]) -> np.ndarray:
    return np.zeros((size[1], size[0], 4), np.uint8)


def put(a: np.ndarray, x: int, y: int, c: tuple, alpha: int = 255) -> None:
    if 0 <= y < a.shape[0] and 0 <= x < a.shape[1]:
        a[y, x] = (*c[:3], alpha)


def rect(a: np.ndarray, x0: int, y0: int, x1: int, y1: int, c: tuple) -> None:
    a[y0:y1, x0:x1] = (*c, 255)


# --- Masonry -------------------------------------------------------------------

BX, BY, BW, BH = BRICKS
COLS = [round(BW * i / 8) for i in range(9)]  # tile joints inside a repeat


def tile_face(h: int, w: int, seed: int) -> np.ndarray:
    """One glazed tile: worn face, light on the upper left edges, shade on the others."""
    n = blot(h, w, 6, seed)
    shift = np.random.default_rng(seed).choice([-0.12, 0.0, 0.0, 0.12])
    k = np.clip(((n + shift) * 3).astype(int), 0, 2) + 1
    k[0, :], k[-1, :], k[:, -1] = 3, 0, 0
    k[1:-1, 0] = 3
    k[0, 2:w // 2] = 4
    return np.array(TILE, np.uint8)[k]


def wall() -> np.ndarray:
    a = clear((CHUNK[1], CHUNK[0]))
    a[..., :3], a[..., 3] = GROUT, 255
    rep = np.full((BH, BW, 3), GROUT, np.uint8)
    for r in range(2):
        for c in range(8):
            x0, x1 = COLS[c] + 1, COLS[c + 1]
            rep[r * 16 + 1:r * 16 + 16, x0:x1] = tile_face(15, x1 - x0, 40 + r * 8 + c)
    for y in range(CHUNK[0]):
        for x in range(CHUNK[1]):
            a[y, x, :3] = rep[(y - BY) % BH, (x - BX) % BW]
    # The edges, by depth from the air: a worn slab, then the dado, the same all round so
    # that lip and pillars meet at the corners.
    grain = blot(CHUNK[0], CHUNK[1], 9, 5)

    def edge(y: int, x: int, d: int, along: int, joint: int, dim: int) -> None:
        if d == 0:
            c = SLAB[4 - dim]
        elif d <= 9:
            k = 2 + (grain[y, x] > 0.6) - (grain[y, x] < 0.35) - dim
            if d == 1:
                k += 1
            if d == 9:
                k = 0
            j = along % joint
            if j == 0:
                k = 0
            elif j == 1 and d < 8:
                k += 1
            c = SLAB[max(0, min(k, 4))]
        elif d == 10 or d == 15:
            c = GROUT
        else:
            j = along % (joint // 2)
            c = DADO[0 if j == 0 else 3 - dim if d == 11 else 1 if d == 14 else 2]
        a[y, x, :3] = c

    for y in range(3, 126):
        for d in range(16):
            edge(y, 2 + d, d, (y - BY) % 32, 32, 0)
            edge(y, 272 - d, d, (y - BY) % 32, 32, 1)
    for x in range(2, 273):
        along = (x - BX) % BW
        for d in range(16):
            j = min(along - c for c in COLS[:8:2] if along >= c)  # joints on the tiles'
            edge(3 + d, x, d, j, 32, 0)
            edge(125 - d, x, d, j, 32, 1)
    return a


def lose_tile(a: np.ndarray, c: int, r: int, seed: int, ragged: bool = False) -> None:
    """A tile gone: the ribbed bed of mortar it was set in, a shard left in a corner."""
    y0, x0, x1 = BY + r * 16 + 1, BX + COLS[c] + 1, BX + COLS[c + 1]
    n = blot(15, x1 - x0, 4, seed)
    for y in range(15):
        for x in range(x1 - x0):
            k = 1 + (n[y, x] > 0.5) + ((y + int(n[y, x] * 3)) % 4 == 0)
            if y < 2 or x < 1:
                k = 0
            if ragged and x + (14 - y) < 6 + int(n[y, x] * 4):
                continue
            if y == 14 and r == 1:
                continue  # the repeat's edge
            a[y0 + y, x0 + x, :3] = MORTAR[min(k, 3)]


def chip(a: np.ndarray, c: int, r: int, corner: str, size: int) -> None:
    y0, x0, x1 = BY + r * 16 + 1, BX + COLS[c] + 1, BX + COLS[c + 1]
    for i in range(size):
        for j in range(size - i + (i % 2)):
            y = y0 + i if "t" in corner else y0 + 13 - i
            x = x0 + j if "l" in corner else x1 - 1 - j
            edge = j >= size - i - 1 + (i % 2)
            a[y, x, :3] = TILE[4] if edge and "t" not in corner else TILE[0] if edge else MORTAR[1 + (i + j) % 2]


def crack(a: np.ndarray, pts: list[tuple[int, int]]) -> None:
    """A dark line with the lit lip of the glaze under it, through points of the repeat."""
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(n):
            x, y = BX + round(x0 + (x1 - x0) * i / n), BY + round(y0 + (y1 - y0) * i / n)
            if y + 1 < BY + BH - 1 and a[y + 1, x, 0] > GROUT[0]:
                a[y + 1, x, :3] = TILE[4]
            a[y, x, :3] = (20, 27, 26)


def stain(a: np.ndarray, x: int, y: int, length: int, width: int) -> None:
    """Rust that ran down the glaze, thinner as it goes."""
    for i in range(length):
        w = max(1, round(width * (1 - i / length)))
        for j in range(w):
            yy, xx = BY + y + i, BX + x + j - w // 2
            if yy < BY + BH - 1 and a[yy, xx, 0] > GROUT[0] + 4 and (i + j * 3) % 5:
                a[yy, xx, :3] = RUST[1 if j == w // 2 and i < length * 0.6 else 0]


def green_tile(a: np.ndarray, c: int, r: int) -> None:
    """One replaced with what was in the store room: dado green."""
    y0, x0, x1 = BY + r * 16 + 1, BX + COLS[c] + 1, BX + COLS[c + 1]
    p = a[y0:y0 + 14, x0:x1]  # its last row can be the repeat's edge
    for t, g in zip(TILE, [DADO[0], DADO[1], DADO[1], DADO[2], DADO[3]]):
        p[(p[..., :3] == t).all(-1), :3] = g


def worn_lip(a: np.ndarray, x: int, w: int, seed: int) -> None:
    """The slab's front chipped, and the dado below it scraped to the mortar."""
    n = blot(8, w, 3, seed)
    for i in range(w):
        depth = int(3 * n[0, i] * np.sin(np.pi * (i + 0.5) / w) * 1.8)
        for d in range(depth):
            a[3 + 9 - d, BX + x + i, :3] = SLAB[0] if d < depth - 1 else SLAB[1]


def lost_dado(a: np.ndarray, c: int) -> None:
    x0 = BX + COLS[c] + 1
    for x in range(x0, BX + COLS[c + 1]):
        for d in range(11, 15):
            a[3 + d, x, :3] = MORTAR[0 if d == 11 else 1 + (x + d) % 2]
            a[125 - d, x, :3] = MORTAR[0 if d == 14 else 1]


def guard(a: np.ndarray) -> None:
    """A steel corner guard screwed over the pillars' edge."""
    for y in range(BY + 5, BY + 27):
        for d in range(7):
            k = 3 if d == 0 else 1 if d == 6 else 2
            if y == BY + 5:
                k = 3
            if y == BY + 26:
                k = 0
            a[y, 2 + d, :3], a[y, 272 - d, :3] = STEEL[k + (d == 0)], STEEL[max(k - 1, 0)]
    for y in (BY + 8, BY + 23):
        a[y, 5, :3], a[y, 269, :3] = STEEL[0], STEEL[0]


def terrain() -> None:
    plain = wall()
    out = [plain]
    a = plain.copy()  # chipped, one tile gone
    lose_tile(a, 2, 0, 11)
    chip(a, 5, 1, "bl", 5)
    chip(a, 3, 0, "bl", 4)
    worn_lip(a, 18, 22, 1)
    out.append(a)
    a = plain.copy()  # a crack across three tiles
    crack(a, [(49, 3), (54, 9), (60, 12), (67, 19), (75, 22), (81, 28)])
    crack(a, [(60, 12), (58, 20), (61, 27)])
    chip(a, 1, 0, "tr", 4)
    guard(a)
    out.append(a)
    a = plain.copy()  # rust from a lost fitting
    stain(a, 24, 3, 25, 5)
    stain(a, 29, 5, 14, 3)
    stain(a, 101, 2, 20, 4)
    lost_dado(a, 5)
    out.append(a)
    a = plain.copy()  # patched
    green_tile(a, 4, 0)
    green_tile(a, 2, 1)
    chip(a, 6, 1, "tr", 5)
    worn_lip(a, 74, 26, 4)
    out.append(a)
    a = plain.copy()  # two gone together
    lose_tile(a, 5, 0, 21)
    lose_tile(a, 5, 1, 22, True)
    lose_tile(a, 6, 0, 23, True)
    crack(a, [(78, 13), (72, 17), (66, 18), (58, 25)])
    lost_dado(a, 2)
    out.append(a)
    save_terrain("rianimazione", out)


# --- Set into the blocks ---------------------------------------------------------

def plate(a: np.ndarray, x0: int, y0: int, x1: int, y1: int, pal: list) -> None:
    """A bevelled plate with a dark outline and its shadow on the wall."""
    rect(a, x0 + 1, y1, x1 + 1, y1 + 1, (17, 23, 22))
    rect(a, x0, y0, x1, y1, pal[0])
    rect(a, x0 + 1, y0 + 1, x1 - 1, y1 - 1, pal[2])
    rect(a, x0 + 1, y0 + 1, x1 - 1, y0 + 2, pal[3])
    rect(a, x0 + 1, y1 - 2, x1 - 1, y1 - 1, pal[1])
    rect(a, x1 - 2, y0 + 2, x1 - 1, y1 - 1, pal[1])


FONT = {"O": "111101101101111", "2": "111001111100111"}


def word(a: np.ndarray, x: int, y: int, text: str, c: tuple) -> None:
    for i, ch in enumerate(text):
        for k, on in enumerate(FONT[ch]):
            if on == "1":
                put(a, x + i * 4 + k % 3, y + k // 3, c)


def faces() -> None:
    cells = []
    a = clear(FACE)  # oxygen outlets
    plate(a, 14, 22, 50, 42, STEEL)
    for cx, col in ((23, DADO), (41, STEEL)):
        for y in range(-6, 7):
            for x in range(-6, 7):
                r = (x * x + y * y) ** 0.5
                if r < 6.4:
                    k = 0 if r > 5.4 else 3 if r > 3.6 and x + y < 0 else 1 if r > 3.6 else 2 if r > 2 else 0
                    put(a, cx + x, 32 + y, col[k])
    word(a, 29, 30, "O2", STEEL[4])
    cells.append(a)

    a = clear(FACE)  # air grille
    plate(a, 17, 20, 47, 44, STEEL)
    for y in range(24, 41, 4):
        rect(a, 20, y, 44, y + 2, (14, 19, 19))
        rect(a, 20, y + 2, 44, y + 3, STEEL[3])
    rect(a, 35, 28, 39, 31, (14, 19, 19))  # a broken louvre
    for x, y in ((18, 21), (45, 21), (18, 42), (45, 42)):
        put(a, x, y, STEEL[0])
    cells.append(a)

    a = clear(FACE)  # a length of bumper, for the trolleys
    for x in range(8, 56):
        for y in range(9):
            k = [0, 3, 2, 2, 1, 1, 1, 1, 0][y]
            if x in (8, 55):
                k = 0
            if 30 <= x <= 37 and 2 <= y <= 5 and (x * 5 + y * 3) % 4 < 2:
                k = 0
            put(a, x, 28 + y, RUBBER[k])
        put(a, x + 1, 37, (17, 23, 22))
    for x in (12, 51):
        rect(a, x - 1, 26, x + 2, 39, STEEL[1])
        rect(a, x - 1, 26, x, 39, STEEL[3])
        put(a, x, 32, STEEL[0])
    cells.append(a)

    a = clear(FACE)  # the glaze fallen off in a patch, brick behind it
    n = blot(64, 64, 7, 77)
    m = np.zeros((66, 66), bool)
    yy, xx = np.mgrid[0:64, 0:64]
    m[:64, :64] = ((xx - 32) / 17) ** 2 + ((yy - 33) / 12) ** 2 + (n - 0.5) * 1.3 < 0.9
    for y in range(64):
        for x in range(64):
            if not m[y, x]:
                continue
            row = y // 6
            if not m[y - 1, x] or not m[y - 2, x]:
                c = (15, 19, 18)
            elif not m[y + 1, x]:
                c = TILE[4]
            elif not m[y, x - 1]:
                c = MORTAR[0]
            elif not m[y, x + 1]:
                c = TILE[3]
            elif y % 6 == 0 or (x + row % 2 * 6) % 12 == 0:
                c = MORTAR[0]
            else:
                c = [(52, 43, 38), (63, 50, 43), (74, 58, 48)][(y % 6 == 1) + int(n[y, x] > 0.5)]
            put(a, x, y, c)
    cells.append(a)

    a = clear(FACE)  # enamel sign, a green cross
    plate(a, 21, 22, 43, 43, [SLAB[0], SLAB[0], SLAB[1], SLAB[2], SLAB[3]])
    rect(a, 30, 26, 34, 39, DADO[2])
    rect(a, 26, 30, 38, 35, DADO[2])
    rect(a, 30, 26, 34, 27, DADO[3])
    rect(a, 26, 30, 30, 31, DADO[3])
    rect(a, 34, 30, 38, 31, DADO[3])
    for x, y in ((22, 40), (23, 41), (22, 41), (24, 41), (41, 24), (41, 25), (40, 24), (36, 33), (37, 34)):
        put(a, x, y, RUST[1])
    cells.append(a)

    a = clear(FACE)  # a gas pipe that comes out and goes back in, with its valve
    for x in range(13, 51):
        for y, k in enumerate((0, 3, 2, 1, 0)):
            put(a, x, 30 + y, STEEL[k])
        put(a, x, 35, (17, 23, 22))
    for x in (12, 47):
        plate(a, x, 27, x + 5, 38, STEEL)
    plate(a, 28, 27, 36, 38, [DADO[0], DADO[0], DADO[2], DADO[3], DADO[3]])
    rect(a, 31, 21, 33, 27, STEEL[1])
    rect(a, 26, 19, 38, 22, STEEL[0])
    rect(a, 27, 19, 37, 20, STEEL[3])
    for y in range(38, 45):
        put(a, 14 + (y % 3 == 0), y, RUST[1])
    cells.append(a)
    save_strip("face_rianimazione", cells, FACE)


# --- Hanging and lying about --------------------------------------------------------

WIRE = [(16, 21, 21), (34, 42, 41), (54, 65, 62)]
TUBE = [(38, 50, 47), (72, 90, 83), (108, 128, 118)]


def cord(a: np.ndarray, pts: list[tuple[float, float]], pal: list, thick: int = 2) -> None:
    """A curve through the points, two texels thick, lit from the left."""
    p = np.array(pts, float)
    t = np.linspace(0, len(p) - 1, 400)
    i = np.minimum(t.astype(int), len(p) - 2)
    f = (t - i)[:, None]
    q = np.vstack([p[0], p, p[-1]])
    p0, p1, p2, p3 = q[i], q[i + 1], q[i + 2], q[i + 3]
    c = 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f**2 + (3 * p1 - p0 - 3 * p2 + p3) * f**3)
    xy = np.round(c).astype(int)
    for x, y in xy:
        for d in range(thick):
            put(a, x + d, y, pal[0] if d else pal[1])
    for x, y in xy[::23]:
        put(a, x, y, pal[2])


def hangs() -> None:
    cells = []
    a = clear(HANG)  # a cut lead, its strands open
    cord(a, [(15, 0), (16, 9), (14, 19), (16, 27)], WIRE)
    for x, y in ((15, 28), (15, 29), (14, 30), (17, 28), (18, 29), (18, 30), (16, 29), (16, 31)):
        put(a, x, y, RUST[2])
    cells.append(a)
    a = clear(HANG)  # two leads looped up together
    cord(a, [(8, 0), (9, 12), (15, 19), (21, 12), (23, 0)], WIRE)
    cord(a, [(11, 0), (12, 7), (16, 11), (19, 7), (20, 0)], WIRE)
    cells.append(a)
    a = clear(HANG)  # an infusion line and its clamp
    cord(a, [(16, 0), (15, 12), (17, 24), (15, 38)], TUBE)
    rect(a, 14, 17, 19, 23, STEEL[0])
    rect(a, 15, 18, 18, 22, TUBE[1])
    put(a, 15, 18, TUBE[2])
    cells.append(a)
    a = clear(HANG)  # an electrode still on its wire
    cord(a, [(17, 0), (15, 10), (17, 22)], WIRE)
    rect(a, 15, 22, 21, 26, STEEL[0])
    rect(a, 16, 23, 20, 25, SLAB[1])
    put(a, 16, 23, SLAB[3])
    cells.append(a)
    save_strip("hang_rianimazione", cells, HANG)


def shard(a: np.ndarray, x: int, w: int, h: int, lean: int) -> None:
    for y in range(h):
        x0, x1 = x + (y * lean) // h, x + w - (h - 1 - y if lean == 0 else y // 2)
        for i in range(x0, x1):
            put(a, i, 15 - (h - 1 - y), TILE[4] if y == 0 else TILE[1] if i == x1 - 1 or y == h - 1 else TILE[3])


def tufts() -> None:
    cells = []
    a = clear(TUFT)  # tiles off the wall
    shard(a, 6, 8, 3, 0)
    shard(a, 11, 7, 5, 2)
    shard(a, 21, 4, 2, 0)
    cells.append(a)
    a = clear(TUFT)
    shard(a, 14, 9, 3, 1)
    for x in (9, 12, 25):
        put(a, x, 15, TILE[2])
    cells.append(a)
    a = clear(TUFT)  # a gauze somebody dropped
    for x, h in enumerate((1, 2, 3, 3, 2, 3, 4, 4, 3, 2, 2, 1)):
        for y in range(h):
            put(a, 9 + x, 15 - y, SLAB[3] if y == h - 1 else SLAB[1] if (x + y) % 3 else SLAB[0])
    for x in (13, 14, 16):
        put(a, x, 14, RUST[1])
    cells.append(a)
    a = clear(TUFT)  # a coil of line
    cord(a, [(5, 14), (11, 14), (16, 10), (21, 13), (15, 14), (12, 11), (18, 9), (26, 14)], TUBE, 1)
    cells.append(a)
    save_strip("tuft_rianimazione", cells, TUFT)


# --- What moves ----------------------------------------------------------------------

def monitors() -> None:
    """Static cut from the painted screens, rolling; and somebody walking through one."""
    bg = load("bg_varco")[..., :3]
    x0, y0, w, h = 568, 114, 56, 44  # inside of the first screen; the others are 78 and 66 on
    src = bg[y0:y0 + h, x0:x0 + w].copy()
    src[37:40] = src[32:35]  # drop its painted line
    src[src.mean(-1) < 92] = np.median(src[20:30, 20:36], (0, 1))  # and what is bezel, not picture
    yy, xx = np.mgrid[0:h, 0:w]
    ex = 2.0 * ((yy - h / 2) / (h / 2)) ** 4 + 1
    mask = (xx >= ex) & (xx < w - ex) & (yy >= 1 + 2 * ((xx - w / 2) / (w / 2)) ** 4)
    mask &= yy < h - 1 - 2 * ((xx - w / 2) / (w / 2)) ** 4
    mask &= ~((xx < 23) & (yy < 14))  # its reflection stays painted
    rng = np.random.default_rng(3)
    cells = []
    for f in range(14):
        jy = np.clip(yy + rng.integers(-3, 4, (h, w)), 14, h - 3)
        jx = np.clip(xx + rng.integers(-3, 4, (h, w)), 3, w - 4)
        a = clear((w, h))
        a[..., :3], a[..., 3] = src[jy, jx], mask * 255
        band = f * h // 14
        for d, up in ((0, 34), (1, 40), (2, 20), (19, 16)):
            r = (band + d) % h
            a[r, :, :3] = np.minimum(a[r, :, :3].astype(int) * 0.6 + np.array([66, 82, 82]) + up * 0.3, 190)
        r = (band - 3) % h
        a[r, :, :3] = np.roll(a[r, :, :3], 6, 0) * 0.8  # the line tears behind it
        cells.append(a)
    save_strip("anim_rianimazione_neve", cells)

    cells = [clear((w, h))]
    for f in range(17):
        a = clear((w, h))
        cx, bob = -9 + f * 4.6, f % 4 == 1
        im = Image.new("L", (w, h))
        d = ImageDraw.Draw(im)
        t = 9 + bob
        d.ellipse((cx - 4, t, cx + 4, t + 11), fill=255)
        d.rectangle((cx - 2, t + 9, cx + 1, t + 13), fill=255)
        d.polygon([(cx - 9, t + 15), (cx - 6, t + 13), (cx + 6, t + 13), (cx + 9, t + 15), (cx + 9, t + 27),
                   (cx + 6, t + 27), (cx + 6, h), (cx - 6, h), (cx - 6, t + 27), (cx - 9, t + 27)], fill=255)
        m = np.array(im) > 128
        for y in range(h):  # the signal slips sideways every few lines
            m[y] = np.roll(m[y], [0, 0, 1, 0, 0, 0, -1, 0, 0, 2, 0][(y + f * 3) % 11])
        m &= mask & (rng.random((h, w)) > 0.2) & ((yy + f) % 9 != 0)
        a[m] = (*(66, 90, 90), 255)
        a[m & (yy % 3 == 0)] = (*(82, 108, 107), 255)
        cells.append(a)
    save_strip("anim_rianimazione_sagoma", cells)


def cable_spark() -> None:
    """The torn cable in the varco, still live."""
    hot, blue, dim = (226, 244, 244), (132, 196, 206), (62, 104, 116)
    cells = []
    bits = [(0.0, 1.6), (-1.4, 0.4), (1.7, -0.6), (0.8, 2.0)]
    for f in range(11):
        a = clear((48, 64))
        cx, cy = 24, 16
        if f in (1, 2, 4):
            for x, y in {1: [(0, 0), (1, 0), (0, 1), (-1, 0), (0, -1), (3, -2), (-3, 1)],
                         2: [(0, 0), (1, 1), (2, 2), (3, 2), (4, 4), (-1, 1), (-2, 3)],
                         4: [(0, 0), (1, 0), (0, 1), (-2, -2), (-3, -3)]}[f]:
                put(a, cx + x, cy + y, hot if abs(x) + abs(y) < 3 else blue)
        if f >= 2:
            t = f - 1
            for i, (vx, vy) in enumerate(bits):
                if t <= 5 + i:
                    x, y = round(cx + vx * t * 1.3), round(cy + vy * t + 0.42 * t * t)
                    put(a, x, y, hot if t < 3 else blue if t < 6 else dim)
                    put(a, x, y - 1, blue if t < 4 else dim)
        cells.append(a)
    cells[0] = clear((48, 64))
    save_strip("anim_rianimazione_scintilla", cells)


STROKES = {"R": [[(0, 14), (0, 0), (6, 0), (8, 2), (8, 5), (6, 7), (0, 7)], [(4, 7), (8, 14)]],
           "I": [[(0, 0), (0, 14)]], "A": [[(0, 14), (0, 3), (3, 0), (5, 0), (8, 3), (8, 14)], [(0, 8), (8, 8)]],
           "N": [[(0, 14), (0, 0), (8, 14), (8, 0)]], "M": [[(0, 14), (0, 0), (5, 8), (10, 0), (10, 14)]],
           "Z": [[(0, 0), (8, 0), (0, 14), (8, 14)]],
           "O": [[(2, 0), (6, 0), (8, 2), (8, 12), (6, 14), (2, 14), (0, 12), (0, 2), (2, 0)]],
           "E": [[(8, 0), (0, 0), (0, 14), (8, 14)], [(0, 7), (6, 7)]]}


def stencil() -> None:
    """RIANIMAZIONE and an arrow to the left door, stencilled on the varco's lower panels."""
    bg = load("bg_varco")
    x0, y0, w, h = 850, 552, 232, 40
    im = Image.new("L", (w, h))
    d = ImageDraw.Draw(im)
    d.line([(8, 20), (32, 20)], fill=255, width=4)
    d.line([(17, 11), (8, 20), (17, 29)], fill=255, width=4)
    x = 46
    for ch in "RIANIMAZIONE":
        wide = max(p[0] for s in STROKES[ch] for p in s)
        for s in STROKES[ch]:
            d.line([(x + px, 13 + py) for px, py in s], fill=255, width=3)
        if wide:  # the bridges of the stencil
            d.line([(x + wide // 2, 10), (x + wide // 2, 30)], fill=0, width=1)
        x += wide + 7
    m = np.array(im) > 128
    m &= blot(h, w, 5, 9) + blot(h, w, 2, 10) * 0.5 < 1.12  # what the damp has taken
    part = bg[y0:y0 + h, x0:x0 + w].astype(int)
    a = clear((w, h))
    a[..., :3] = np.clip(part[..., :3] * 1.05 + [34, 41, 38], 0, 255)
    a[..., 3] = m * 255
    save_strip("anim_rianimazione_scritta", [a])


def curtain(name: str, x0: int, x1: int, amp: float, k: float) -> None:
    """The painted curtain stirred by a draught: cut out of the corsia's plate, over the bare
    wall that the ward's own plate has in the same place."""
    y0, y1, pad = 164, 664, 8
    cor, bare = load("bg_corsia")[y0:y1].astype(int), load("bg_rianimazione")[y0:y1].astype(int)
    diff = np.abs(cor[..., :3] - bare[..., :3]).max(-1)
    frames = 14
    w = x1 - x0 + 2 * pad
    left, right = x0 - pad, x1 + pad
    back = cor[:, left:right].copy()
    spans = []
    for y in range(y1 - y0):
        on = np.flatnonzero(diff[y, x0:x1] > 22)
        a, b = (x0 + on[0], x0 + on[-1] + 1) if len(on) else (x0, x0)
        spans.append((a, b))
        if b > a:
            # The wall behind, as dark as the shadow beside it on each side.
            for x in range(a, b):
                side = slice(a - 6, a) if x - a < b - x else slice(b, b + 6)
                r = (cor[y, side, :3].mean() + 1) / (bare[y, side, :3].mean() + 1)
                back[y, x - left, :3] = np.clip(bare[y, x, :3] * min(r, 1.1), 0, 255)
    cells = []
    for f in range(frames):
        t = f / frames
        out = clear((w, y1 - y0))
        for y, (a, b) in enumerate(spans):
            v = y / (y1 - y0)
            push = amp * v**1.4 * np.sin(np.pi * t) * (0.55 + 0.45 * np.sin(2 * np.pi * (t * 2 - v * k)))
            dx = int(round(push))
            if dx == 0 or b <= a:
                continue
            lo, hi = min(a, a + dx), max(b, b + dx)
            row = back[y, lo - left:hi - left].copy()
            row[a + dx - lo:b + dx - lo] = cor[y, a:b]
            out[y, lo - left:hi - left] = row
            out[y, lo - left:hi - left, 3] = 255
        cells.append(out)
    save_strip(f"anim_rianimazione_{name}", cells)
    print("  at", (left + w / 2) / 1280, (y0 + y1) / 2 / 720)


def tube() -> None:
    """The dead tubes of the corsia trying to strike: only one end still can."""
    x0, y0, w, h = 684, 52, 108, 28
    bg = load("bg_corsia")[y0:y0 + h, x0:x0 + w].astype(int)
    lum = bg[..., :3].mean(-1)
    glass = np.zeros((h, w), bool)
    glass[5:10, 5:], glass[18:24, 8:] = True, True
    glass &= lum > 62
    yy, xx = np.mgrid[0:h, 0:w]
    cells = []
    for level in (0, 0.5, 0, 0.35, 1.0, 0.7, 0, 0.3, 0):
        a = clear((w, h))
        if level:
            reach = 14 + 90 * max(0, level - 0.4)
            f = np.clip(1 - xx / reach, 0, 1) * level
            k = np.ceil(f * 9) / 9
            for lamp, g in ((slice(0, 13), 0.55), (slice(13, 28), 1.0)):
                kk = k[lamp] * g
                m = glass[lamp] & (kk > 0)
                a[lamp][m, :3] = np.clip(bg[lamp][m, :3] * 0.85 + kk[m][:, None] * [96, 122, 124], 0, 235)
                a[lamp][m, 3] = 255
        cells.append(a)
    save_strip("anim_rianimazione_tubo", cells)


def ecg() -> None:
    """The painted trace, taken off the screen: a flat line being swept, and the same beat
    coming back once in a long while."""
    bg = load("bg_rianimazione")
    x0, y0, w, h = 709, 284, 46, 52
    part = bg[y0:y0 + h, x0:x0 + w].astype(int)
    yy, xx = np.mgrid[0:h, 0:w]
    ref = np.median(part[..., 1], axis=1)[:, None]
    beat = (part[..., 1] > np.minimum(ref, 78) + 14) & ~((xx < 17) & (yy < 17)) & (xx > 1) & (yy < 47)
    fat = beat.copy()
    for s in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        fat |= np.roll(beat, s, (0, 1))
    clean = part.copy()
    side = bg[y0:y0 + h, 758:772].astype(int)  # bare screen just to the right, on the same scan lines
    side[26:28] = side[24:26]  # but for the trace that crosses it
    for x in range(w):
        bare = ~fat[:, x] & (yy[:, x] > 32) & (yy[:, x] < 47)
        dim = (part[bare, x].mean(0) + 1) / (side[bare].mean((0, 1)) + 1) if bare.sum() > 3 else dim
        clean[fat[:, x], x] = np.clip(side[fat[:, x], (x * 5) % 14] * np.minimum(dim, 1.0), 0, 255)
    line = bg[y0:y0 + h, 800].astype(int)
    rows = [y for y in range(20, 34) if line[y, 1] > 100]
    flat = clean.copy()
    for y in rows:
        flat[y, 3:] = line[y]
    out = clear((w, h))
    m = fat | (np.isin(yy, rows) & (xx >= 3))
    out[m] = flat[m]
    save_strip("anim_rianimazione_piatta", [out])
    print("  line rows", [y0 + r for r in rows])

    cells = [clear((w, h))]
    for f in range(18):
        a = clear((w, h))
        head = min(w, (f + 1) * 6)
        fade = max(0.0, (f - 8) / 9)
        zone = xx < head
        lit = beat & zone
        a[fat & zone] = clean[fat & zone]  # the beat stands in for the flat line under it
        k = np.ceil(fade * 5) / 5
        a[lit] = part[lit] * (1 - k) + clean[lit] * k
        base = np.isin(yy, rows) & (xx >= 3) & zone & (fade > 0)
        a[base] = np.maximum(a[base], flat[base] * k + clean[base] * (1 - k))
        a[..., 3] = np.where(a[..., 3] > 0, 255, 0)
        if f < 8:
            col = np.flatnonzero(beat[:, min(head, w) - 1])
            for y in col:
                a[y, min(head, w) - 1] = (214, 248, 224, 255)
        cells.append(a)
    save_strip("anim_rianimazione_battito", cells)

    a = clear((22, len(rows) + 3))  # the sweep: a bright point, the line wiped ahead of it
    dark = bg[y0 + rows[0] - 4, 770:792]
    a[1:-2] = dark
    a[1:-2, :3, 3] = 0
    a[1:-2, 3:6] = (150, 214, 178, 255)
    a[1:-2, 6:8] = (214, 248, 224, 255)
    a[0, 6], a[-2, 6] = (96, 160, 124, 255), (96, 160, 124, 255)
    a[0, 7], a[-2, 7] = (96, 160, 124, 255), (96, 160, 124, 255)
    save_strip("anim_rianimazione_spazzola", [a])


def infusion() -> None:
    """A bag forgotten on the hook of the curtain rail, with a little left in it."""
    w, h = 40, 330
    base_ = clear((w, h))
    cx = 20
    line = [(cx, 62), (cx + 1, 110), (cx - 3, 170), (cx + 2, 230), (cx - 2, 290), (cx, 324)]
    cord(base_, line, TUBE)
    shade = [(36, 47, 44), (62, 78, 71), (80, 98, 89), (100, 119, 108), (136, 154, 142)]
    for y in range(3, 45):  # the bag
        half = 4 + min(y - 3, 5) if y < 9 else 10 if y < 38 else 10 - (y - 37)
        for x in range(-half, half + 1):
            k = 0 if abs(x) == half or y in (3, 44) else 3 if x < -half + 3 else 1 if x > half - 3 else 2
            if k and y > 30:
                k = max(1, k - 1)  # what is left of the fluid
            if y == 30 and k:
                k = 4
            put(base_, cx + x, y, shade[k])
    for y in range(12, 27):  # its label, unreadable
        for x in range(-5, 6):
            put(base_, cx + x, y, SLAB[1] if y in (15, 18, 21, 23) and x < 4 - y % 4 else SLAB[3])
    rect(base_, cx - 1, 0, cx + 2, 4, shade[0])
    put(base_, cx, 1, shade[3])
    rect(base_, cx - 1, 44, cx + 2, 49, shade[1])
    rect(base_, cx - 4, 48, cx + 5, 64, shade[0])  # drip chamber
    rect(base_, cx - 3, 49, cx + 4, 63, shade[1])
    rect(base_, cx - 3, 49, cx - 2, 63, shade[3])
    rect(base_, cx - 3, 59, cx + 4, 63, shade[2])
    rect(base_, cx - 3, 146, cx + 3, 156, STEEL[0])  # roller clamp
    rect(base_, cx - 2, 147, cx + 2, 155, STEEL[2])
    rect(base_, cx - 2, 149, cx + 1, 152, STEEL[3])
    # its shadow on the wall, down and to the right, away from the lit tube
    m = base_[..., 3] > 0
    sh = np.zeros_like(m)
    sh[4:, 5:] = m[:-4, :-5]
    base_[sh & ~m] = (12, 18, 17, 96)
    cells = []
    for drop in (50, 50, 51, 53, 56, 59, None, None):
        a = base_.copy()
        if drop:
            put(a, cx, drop, (176, 200, 190))
            put(a, cx, drop - 1, (124, 148, 138))
        else:
            rect(a, cx - 2, 59, cx + 3, 60, shade[4])
        cells.append(a)
    save_strip("anim_rianimazione_flebo", cells)


terrain()
faces()
hangs()
tufts()
monitors()
cable_spark()
stencil()
curtain("tenda_a", 218, 274, 6.0, 0.9)
curtain("tenda_b", 1008, 1064, 5.0, 0.7)
tube()
ecg()
infusion()
