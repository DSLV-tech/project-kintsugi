# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow", "numpy"]
# ///
"""Serbatoi della Piena: big ashlar blocks edged in riveted iron, like a lock's walls, and
the moving pieces of its backdrops, cut from the plates themselves so they fit to the texel.
Run from the repository: uv run -q tools/wings/serbatoi.py"""

from math import cos, hypot, pi, radians, sin

from wing_art import *

J = (19, 25, 30)  # joints
S = [(31, 40, 45), (39, 50, 55), (46, 58, 63), (54, 67, 71), (68, 82, 84), (88, 102, 101)]  # stone
I = [(20, 24, 27), (36, 42, 45), (50, 57, 60), (66, 74, 76), (98, 108, 106), (138, 149, 142)]  # iron
ALGA = [(28, 41, 39), (36, 52, 44), (45, 63, 49), (60, 77, 57)]
LIME = [(66, 76, 74), (88, 97, 92), (114, 121, 112)]
RUST = [(45, 38, 36), (62, 46, 38), (84, 58, 43)]
BX, BY, BW, BH = BRICKS


def noise(rng, w: int, h: int, cx: int, cy: int) -> np.ndarray:
    """Smooth value noise 0..1 that wraps on both axes."""
    g = rng.random((h // cy, max(1, round(w / cx))))
    ys, xs = np.arange(h) / h * g.shape[0], np.arange(w) / w * g.shape[1]
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = (ys - y0)[:, None], (xs - x0)[None]
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    y1, x1 = (y0 + 1) % g.shape[0], (x0 + 1) % g.shape[1]
    top = g[np.ix_(y0, x0)] * (1 - fx) + g[np.ix_(y0, x1)] * fx
    low = g[np.ix_(y1, x0)] * (1 - fx) + g[np.ix_(y1, x1)] * fx
    return top * (1 - fy) + low * fy


R0 = np.random.default_rng(41)
ROUGH = noise(R0, BW, BH, 9, 4) * 0.65 + noise(R0, BW, BH, 4, 2) * 0.35  # one field for all variants
STAIN = noise(R0, BW, BH, 14, 8)


# --- Masonry --------------------------------------------------------------------

def stones(joints: list[int]) -> np.ndarray:
    """One course of rusticated blocks, 32 high; `joints` are the upright ones."""
    a = np.zeros((BH, BW, 3), np.uint8)
    a[:] = J
    n = len(joints)
    for k in range(n):
        x0 = joints[k] + 1
        w = (joints[(k + 1) % n] - joints[k]) % BW or BW
        w -= 2
        for y in range(1, BH - 1):
            for i in range(w):
                x = (x0 + i) % BW
                e = min(i, w - 1 - i)  # from the block's sides
                v = min(y - 1, BH - 2 - y)
                if e + v < 2:  # worn corners
                    continue
                t = 2
                if 4 <= i < w - 4 and 5 <= y <= 25:  # the raised, rough face
                    t = 2 + (ROUGH[y, x] > 0.56) - (ROUGH[y, x] < 0.4)
                    if y == 5 or i == 4:
                        t = 4 if ROUGH[y, x] > 0.42 else 3
                    elif y == 25 or i == w - 5:
                        t = 0
                elif y > 25:
                    t = 1
                if y == 1:
                    t = 4 if ROUGH[y, x] > 0.36 else 3
                elif y == BH - 2 or i == w - 1:
                    t = 0
                elif i == 0:
                    t = 3
                a[y, x] = S[t]
    return a


def put(a, x, y, c):
    if 0 <= y < a.shape[0] and 0 <= x < a.shape[1]:
        a[y, x, :3] = c
        if a.shape[2] == 4:
            a[y, x, 3] = 255


def run(a, rng, x, y, length, tones, width=1):
    """A stain running down, narrowing, brightest at its source."""
    for k in range(length):
        w = max(1, round(width * (1 - k / length)))
        for d in range(w):
            if k < length * 0.6 or rng.random() < 0.7:
                put(a, x - w // 2 + d, y + k, tones[max(0, len(tones) - 1 - int(k / length * len(tones)))])
        if rng.random() < 0.14:
            x += rng.choice([-1, 1])


def crack(a, rng, pts):
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for k in range(n + 1):
            x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
            put(a, x, y, J)
            if k % 5 < 3:
                put(a, x, y + 1, S[4])  # the lower edge catches the light


def rivet(a, x, y, tones=I):
    """3 x 3, lit from above, with its shadow."""
    for dx in (-1, 0, 1):
        put(a, x + dx, y + 2, tones[0])
        for dy in (-1, 0, 1):
            put(a, x + dx, y + dy, tones[2])
    put(a, x - 1, y - 1, tones[4])
    put(a, x, y - 1, tones[4])
    put(a, x - 1, y, tones[3])
    put(a, x + 1, y + 1, tones[1])


def plate(a, x0, y0, x1, y1, rng, step=11):
    """An iron plate bolted over the stone."""
    for y in range(y0, y1):
        for x in range(x0, x1):
            q = ROUGH[y % BH, (x * 2) % BW]
            t = 2 if q > 0.42 else 1
            put(a, x, y, RUST[0] if STAIN[y % BH, x % BW] > 0.68 else I[t])
    for x in range(x0, x1):
        put(a, x, y0, I[4] if rng.random() < 0.7 else I[3])
        put(a, x, y1 - 1, I[0])
        put(a, x, y1, J)
    for y in range(y0, y1):
        put(a, x0, y, I[3])
        put(a, x1 - 1, y, I[0])
    for x in range(x0 + 4, x1 - 2, step):
        rivet(a, x, y0 + 4)
        rivet(a, x, y1 - 5)


def algae(a, rng, x0, x1, y1, tall):
    """A mat growing up from a joint."""
    for x in range(x0, x1):
        k = min(1, 3 * sin((x - x0) / (x1 - x0) * pi)) * (0.25 + 1.1 * ROUGH[9, (x * 2) % BW] ** 1.5)
        for d in range(int(k * tall)):
            if rng.random() < 0.88:
                put(a, x, y1 - d, ALGA[min(3, max(0, 2 - d // 3 + (rng.random() < 0.25)))])


def iron_band(w: int, light: list[int], rng_seed: int, rust: float) -> np.ndarray:
    """16 rows of riveted edging, `light` a tone for each row; it wraps on 125 columns."""
    rng = np.random.default_rng(rng_seed)
    wear = noise(rng, BW, 16, 6, 4)
    out = np.zeros((16, w, 3), np.uint8)
    for y in range(16):
        for x in range(w):
            u = x % BW
            t = light[y]
            if t == 5 and wear[y, u] < 0.3:
                t = 4
            elif t in (2, 3) and y > 5:
                t = t - (wear[y, u] < 0.36)
            out[y, x] = I[t]
            if y > 5 and t in (1, 2) and wear[(y + 5) % 16, u] > rust:
                out[y, x] = RUST[1 if wear[(y + 5) % 16, u] > rust + 0.08 else 0]
    return out


LIP = [0, 5, 5, 4, 3, 1, 0, 2, 3, 2, 2, 2, 2, 3, 1, 0]
UNDER = [0, 3, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0]


def chunk(brick: np.ndarray, seed: int, extra: str = "") -> np.ndarray:
    a = np.zeros((*CHUNK, 4), np.uint8)
    a[3:126, 2:273, 3] = 255
    for y in range(19, 110):  # only one repeat is used: the rest is there to look at the sheet
        for x in range(2, 273):
            a[y, x, :3] = brick[(y - BY) % BH, (x - BX) % BW]
    rng = np.random.default_rng(seed)
    cols = (np.arange(2, 273) - BX) % BW
    lip, und = iron_band(BW, LIP, 5, 0.76), iron_band(BW, UNDER, 6, 0.74)
    for x in range(12, BW, 25):
        rivet(lip, x, 10)
        rivet(und, x, 8, I[:4] + [I[3]])
    if extra == "seam":  # two lengths of edging meet
        for b in (lip, und):
            b[1:15, 62] = I[0]
            b[1:15, 63] = np.maximum(b[1:15, 63], I[3])
        for d in (-5, 5):
            rivet(lip, 62 + d, 10)
    if extra == "rust":
        for x, n in ((38, 9), (43, 6), (88, 8)):
            run(lip, rng, x, 6, n, RUST, 4)
        run(und, rng, 70, 3, 11, RUST, 5)
    if extra == "lime":
        for x, n in ((30, 8), (52, 9), (97, 7)):
            run(lip, rng, x, 5, n, LIME[:2], 3)
        for x in (24, 55, 60, 101):
            run(und, rng, x, 2, 13, LIME[:2], 4)
    if extra == "algae":
        for x0, x1 in ((18, 48), (70, 92)):
            algae(lip, rng, x0, x1, 14, 7)
            algae(und, rng, x0 + 8, x1 + 8, 14, 9)
    a[3:19, 2:273, :3] = lip[:, cols]
    a[110:126, 2:273, :3] = und[:, cols]
    # Pillars: the same edging, upright; the light comes from above, so both are duller.
    for left in (True, False):
        p = iron_band(BW, [0, 4, 3, 3, 2, 1, 0, 2, 2, 2, 2, 2, 2, 2, 1, 0], 8, 0.7)[:, :BH].transpose(1, 0, 2).copy()
        p[0], p[-1] = p[1], p[-2]
        p[:, 7:14][p[:, 7:14].sum(2) > 170] = I[2]
        rivet(p, 10, 15)
        if extra == "rust":
            run(p, rng, 10, 18, 11, RUST, 4)
        if extra in ("lime", "seam"):
            run(p, rng, 8, 4, 22, LIME[:2], 3)
        if extra == "algae":
            for y in range(4, 28):
                for x in range(1, 2 + int(9 * sin((y - 4) / 24 * pi) * (0.5 + STAIN[y, 9]))):
                    if rng.random() < 0.8:
                        put(p, x, y, ALGA[2 if x < 5 else 1])
        if not left:
            p = p[:, ::-1].copy()
        c0 = LEFT_COLS[0] if left else RIGHT_COLS[0]
        for y in range(19, 110):
            a[y, c0:c0 + 16, :3] = p[(y - BY) % BH]
        for y0, h in ((3, 16), (110, 16)):  # outer corners: the edging turns
            x = c0 if left else c0 + 15
            a[y0:y0 + h, x, :3] = I[0]
            a[y0 + 2:y0 + h - 1, x + (1 if left else -1), :3] = I[4 if y0 == 3 else 2]
    return a


def terrain() -> None:
    rng = np.random.default_rng(12)
    first = stones([31, 93])
    out = [chunk(first, 1)]

    long = stones([66])
    crack(long, rng, [(18, 2), (21, 9), (17, 15), (24, 22), (22, 29)])
    crack(long, rng, [(21, 9), (30, 12), (34, 11)])
    run(long, rng, 100, 6, 20, LIME[:2], 3)
    out.append(chunk(long, 2, "seam"))

    cramps = stones([31, 93])
    for x in (31, 93):  # iron staples let into the stone, holding the blocks together
        run(cramps, rng, x - 7, 14, 14, RUST, 3)
        run(cramps, rng, x + 7, 14, 15, RUST, 3)
        for d in range(-9, 10):
            put(cramps, x + d, 10, I[4])
            put(cramps, x + d, 11, I[3])
            put(cramps, x + d, 12, I[1])
            put(cramps, x + d, 13, J)
        for d in (-9, -8, 8, 9):
            for y in range(10, 16):
                put(cramps, x + d, y, I[3] if d in (-9, 8) else I[1])
    out.append(chunk(cramps, 3, "rust"))

    wet = stones([22, 60, 101])
    for x, n in ((60, 27), (57, 17), (64, 21), (22, 18)):
        run(wet, rng, x, 2, n, LIME, 3)
    algae(wet, rng, 30, 58, 29, 12)
    algae(wet, rng, 70, 112, 29, 9)
    out.append(chunk(wet, 4, "algae"))

    gone = stones([44, 88])  # a block has fallen out: rubble core, and water seeps through
    for y in range(3, 29):
        for x in range(47, 87):
            edge = min(x - 47, 86 - x, y - 3, 28 - y) + 5 * (ROUGH[y, x] - 0.5)
            if edge > 0.5:
                q = ROUGH[(y * 2) % BH, (x * 2) % BW]
                c = J if edge < 3 or y < 8 else S[0] if q > 0.44 else (24, 31, 36)
                put(gone, x, y, c)
                if q > 0.6 and edge > 4:
                    put(gone, x, y, S[1])
    for x in range(52, 83):
        if ROUGH[27, x] > 0.4:
            put(gone, x, 27, S[3])
    for x, n in ((64, 20), (67, 14), (74, 11)):
        run(gone, rng, x, 6, n, LIME[:1], 4)
    algae(gone, rng, 50, 72, 28, 6)
    out.append(chunk(gone, 5, "lime"))

    patched = stones([12, 104])
    plate(patched, 26, 3, 92, 28, rng, 14)
    for x in (44, 72):
        run(patched, rng, x, 20, 9, RUST, 3)
    out.append(chunk(patched, 6, "rust"))

    x, y, w, h = BRICKS
    for c in out[1:]:  # same field everywhere: the repeat's edge is the first chunk's
        c[[y, y + h - 1], x:x + w] = out[0][[y, y + h - 1], x:x + w]
        c[y:y + h, [x, x + w - 1]] = out[0][y:y + h, [x, x + w - 1]]
        for c0, c1 in (LEFT_COLS, RIGHT_COLS):
            c[[y, y + h - 1], c0:c1] = out[0][[y, y + h - 1], c0:c1]
    save_terrain("serbatoi", out)


# --- Decals ---------------------------------------------------------------------

def cell(size) -> np.ndarray:
    return np.zeros((size[1], size[0], 4), np.uint8)


def disc(a, cx, cy, r, fn):
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            d = hypot(x - cx, y - cy)
            if d <= r:
                c = fn(d, x - cx, y - cy)
                if c is not None:
                    put(a, x, y, c)


def faces() -> None:
    rng = np.random.default_rng(23)
    out = []

    a = cell(FACE)  # a drain, barred, that weeps
    for x, n in ((25, 13), (31, 17), (37, 11)):
        run(a, rng, x, 41, n, LIME, 4)
    for y in range(20, 43):
        for x in range(16, 48):
            e = min(x - 16, 47 - x, y - 20, 42 - y)
            c = I[3] if e < 3 else (10, 14, 17)
            if y == 20 or x == 16:
                c = I[4]
            elif y == 42 or x == 47 or (e == 3 and (y == 23 or x == 19)):
                c = I[0]
            elif e >= 3 and (x - 19) % 5 < 2:
                c = I[3] if (x - 19) % 5 == 0 else I[1]
            elif e >= 3 and y > 34:
                c = (17, 31, 35) if (x + y) % 5 else (38, 66, 68)
            put(a, x, y, c)
    for x, y in ((18, 22), (45, 22), (18, 40), (45, 40)):
        put(a, x, y, RUST[2])
    out.append(a)

    a = cell(FACE)  # a blanked-off pipe
    run(a, rng, 29, 42, 15, RUST, 5)
    run(a, rng, 36, 42, 10, RUST, 3)

    def flange(d, dx, dy):
        if d > 15:
            return I[0]
        if d > 13.8:
            return I[4] if dy < -3 else I[1]
        if d > 9:
            return I[2] if dy < 4 else I[1]
        if d > 7.8:
            return I[0] if dy < 0 else I[3]
        return RUST[1] if ROUGH[int(dy) + 9, int(dx) + 60] > 0.6 else I[2 if dy < 2 else 1]
    disc(a, 32, 31, 16, flange)
    for k in range(8):
        rivet(a, round(32 + 11.4 * cos(k * pi / 4 + 0.39)), round(31 + 11.4 * sin(k * pi / 4 + 0.39)))
    out.append(a)

    a = cell(FACE)  # an enamelled level staff, no numbers left on it
    run(a, rng, 29, 49, 8, RUST, 3)
    for y in range(13, 50):
        for x in range(27, 38):
            c = (92, 102, 98) if ROUGH[y % BH, x] < 0.6 else (78, 88, 86)
            if x == 27 or y == 13:
                c = I[4] if y < 40 else I[2]
            elif x == 37 or y == 49:
                c = I[0]
            elif (y - 15) % 4 == 0 and x > (30 if (y - 15) % 16 == 0 else 33):
                c = (30, 38, 42)
            elif y > 38 and ROUGH[y % BH, x * 3] > 0.45:
                c = ALGA[1]  # the usual high water
            elif STAIN[y % BH, x * 3] > 0.66:
                c = RUST[1]
            put(a, x, y, c)
    for y in (16, 46):
        put(a, 29, y, RUST[2])
    out.append(a)

    a = cell(FACE)  # broken face, bars laid bare
    for y in range(14, 50):
        for x in range(12, 52):
            d = hypot((x - 32) / 19, (y - 32) / 15) + (ROUGH[y % BH, x] - 0.5) * 0.75
            if d < 0.95:
                q = ROUGH[(y * 2) % BH, (x * 2 + 30) % BW]
                c = (23, 30, 34) if q < 0.5 else S[0]
                if d < 0.7 and q > 0.62:
                    c = S[1]
                if d > 0.84:
                    c = J if y < 32 else S[4]
                put(a, x, y, c)
    for x in (24, 33, 41):
        for y in range(17, 48):
            if a[y, x, 3]:
                put(a, x, y, RUST[2] if y % 4 else RUST[1])
                put(a, x + 1, y, RUST[0])
                put(a, x + 2, y, J)
    for x in range(14, 50):
        if a[33, x, 3]:
            put(a, x, 33, RUST[2] if x % 4 else RUST[1])
            put(a, x, 34, RUST[0])
            put(a, x, 35, J)
    out.append(a)

    a = cell(FACE)  # an overflow mouth with its tongue of limescale
    for x, n, w in ((32, 22, 11), (28, 14, 5), (37, 17, 5)):
        run(a, rng, x, 34, n, LIME, w)
    disc(a, 32, 27, 11, lambda d, dx, dy: I[0] if d > 10 else (I[3] if dy < 2 else I[1]) if d > 7.4
         else (9, 13, 16) if dy < 4 or d > 6.6 else (28, 50, 53))
    algae(a, rng, 24, 41, 38, 4)
    out.append(a)
    save_strip("face_serbatoi", out, FACE)


def hangs() -> None:
    rng = np.random.default_rng(31)
    out = []
    for strands, tones in (([(8, 20), (12, 31), (15, 14), (19, 25)], ALGA[:3]),
                           ([(6, 5), (11, 10), (14, 4), (22, 7)], LIME),
                           ([(14, 36), (17, 24), (21, 11)], ALGA[:3]),
                           ([(9, 4), (16, 12), (18, 6), (25, 3)], LIME)):
        a = cell(HANG)
        for x, n in strands:
            if tones is LIME:  # stalactites
                for y in range(n):
                    w = max(1, round(4 * (1 - y / n)))
                    for d in range(w):
                        put(a, x - w // 2 + d, y, LIME[1] if d == 0 else LIME[0] if d < w - 1 or w == 1 else S[1])
                put(a, x, n - 1, LIME[1])
            else:
                px = x
                for y in range(n):
                    px = x + round(1.6 * sin(y / 6 + x))
                    put(a, px, y, tones[2 if y % 7 < 2 else 1])
                    if y < n * 0.7:
                        put(a, px + 1, y, tones[0])
                    if y % 5 == 3 and y > 3:
                        put(a, px + (2 if y % 2 else -1), y, tones[1])
        out.append(a)
    save_strip("hang_serbatoi", out, HANG)


def tufts() -> None:
    rng = np.random.default_rng(37)
    out = []
    for kind in range(5):
        a = cell(TUFT)
        if kind < 3:  # waterweed left by the last flood
            for x in range(5 + kind * 2, 27 - kind * 3, 2):
                n = int(rng.integers(2, 8 - (kind == 2) * 3))
                lean = int(rng.integers(-1, 2))
                for y in range(n):
                    put(a, x + (lean if y > n // 2 else 0), 15 - y, ALGA[min(3, 1 + (y > n // 2) + (rng.random() < 0.2))])
                put(a, x + 1, 15, ALGA[0])
        else:  # shells and lime crust
            for x0, w in (((6, 5), (12, 4), (20, 6)) if kind == 3 else ((9, 7), (18, 4))):
                for x in range(w):  # low and round: nothing that could pass for a spike
                    put(a, x0 + x, 15, S[2])
                    if 0 < x < w - 1:
                        put(a, x0 + x, 14, LIME[1] if x < w // 2 else LIME[0])
        out.append(a)
    save_strip("tuft_serbatoi", out, TUFT)


# --- Moving pieces of the plates ------------------------------------------------

def cut(room: str, x0: int, y0: int, w: int, h: int) -> np.ndarray:
    """A piece of the plate. The node's centre is rounded to a world px (2 texels)."""
    assert not (x0 + w // 2) % 2 and not (y0 + h // 2) % 2 and not w % 2 and not h % 2
    print(f'{room}: "at": [{x0 + w // 2}.0 / 1280, {y0 + h // 2}.0 / 720]')
    return load(f"bg_{room}")[y0:y0 + h, x0:x0 + w].copy()


def save_anim(what: str, plate_cut: np.ndarray, frames: list[np.ndarray]) -> None:
    """Keeps only the texels that some frame changes."""
    moving = np.any([np.any(f[..., :3] != plate_cut[..., :3], axis=2) for f in frames], axis=0)
    for f in frames:
        f[..., 3] = np.where(moving, 255, 0)
    save_strip(f"anim_serbatoi_{what}", frames)


def weep(what, room, box, streaks, n=8, gap=24, tint=(158, 180, 174), k=0.7) -> None:
    """Water creeping down a painted stain: short glints, `streaks` are [x, y0, y1] on the plate."""
    x0, y0, w, h = box
    src = cut(room, *box)
    frames = []
    for f in range(n):
        a = src.copy()
        for i, (x, top, end) in enumerate(streaks):
            px = x
            for y in range(top, end):
                px = x + round(1.4 * sin(y / 9 + x))
                phase = (y - f * gap / n + i * 9) % gap
                if phase < 8:
                    q = k * (1 if phase > 4 else 0.5) * min(1, (end - y) / 20)
                    p = a[y - y0, px - x0, :3].astype(float)
                    a[y - y0, px - x0, :3] = p + (np.array(tint) - p) * q
        frames.append(a)
    save_anim(what, src, frames)


def grate_water() -> None:
    """Sfioratore: the black behind the bars is the canal, and it is nearly full."""
    for part, x0 in (("a", 504), ("b", 636)):
        w, y0, h = 136, 180, 48
        src = cut("sfioratore", x0, y0, w, h)
        dark = src[..., :3].max(2) < 30
        frames = []
        for f in range(6):
            a = src.copy()
            for y in range(6, h):
                lam = 14 + y * 1.1  # ripples widen towards the wall
                for x in range(w):
                    if not dark[y, x]:
                        continue
                    gx = x + x0
                    c = (11, 20, 25) if y < 10 else (13, 27, 32)
                    v = sin(2 * pi * (gx / lam + f / 6) + y * 2.4) + 0.7 * sin(2 * pi * (gx / 37 - f / 6) + y * 1.1)
                    if y % 3 == 0 and v > 1.15:
                        c = (62, 104, 105) if v > 1.5 else (34, 66, 70)
                    elif y == 6:
                        c = (30, 56, 60)
                    elif y % 3 == 1 and v > 0.8:
                        c = (19, 40, 45)
                    a[y, x, :3] = c
            frames.append(a)
        save_anim(f"canale_{part}", src, frames)


def eyes() -> None:
    """Vasca: something lives in one of the outlets. Most of the time it isn't looking."""
    out = []
    for opened, dx in ((0, 0), (1, 0), (2, 0), (2, 0), (2, 0), (2, 0), (0, 0), (2, 0), (2, 2), (2, 2), (2, 2),
                       (2, 0), (2, 0), (1, 0), (0, 0)):
        a = np.zeros((8, 24, 4), np.uint8)
        for x in (6, 15):
            for i in range(3):
                if opened:
                    put(a, x + dx + i, 4, (92, 122, 112))
                if opened == 2:
                    put(a, x + dx + i, 3, (58, 80, 76) if i != 1 else (134, 162, 146))
        out.append(a)
    save_strip("anim_serbatoi_occhi", out)


def gauges() -> None:
    """Pompe: the needles tremble with the pressure."""
    sweeps = {463: [0, 2, -3, 1, 4, -2, 0, 3, -4, 1, -1, 2],
              741: [0, 6, 14, 24, 33, 38, 34, 39, 33, 24, 13, 5],
              1023: [0, -3, 3, -5, 2, 0, -14, -20, -17, -8, 3, -2]}
    for i, (cx, sweep) in enumerate(sweeps.items()):
        x0, y0 = (cx - 20) // 2 * 2, 142
        src = cut("pompe", x0, y0, 40, 40)
        hx, hy = cx - 1 - x0, 166 - y0
        face = np.median(src[hy - 2:hy + 8, hx - 6:hx + 6, :3].reshape(-1, 3), axis=0)
        ink = src[hy - 12:hy + 3, hx - 3:hx + 12, :3].reshape(-1, 3)
        ink = ink[ink.sum(1).argmin()]
        clean = src.copy()
        for y in range(40):
            for x in range(40):
                along = ((x - hx) - (y - hy)) / 2  # the painted needle points up and right
                across = abs((x - hx) + (y - hy))
                if -4 <= along <= 12 and across <= 4 and clean[y, x, :3].sum() < face.sum() - 24:
                    clean[y, x, :3] = face
        frames = []
        for turn in sweep:
            a = clean.copy()
            t = radians(-45 + turn)
            for k in range(-6, 27):
                put(a, round(hx + cos(t) * k / 2), round(hy + sin(t) * k / 2), ink)
            for d in ((0, 0), (1, 0), (0, 1), (-1, 0), (0, -1)):
                put(a, hx + d[0], hy + d[1], ink)
            frames.append(a)
        save_anim(f"ago_{i + 1}", src, frames)


def wheel() -> None:
    """Pompe: the middle handwheel creeps round a quarter turn, by itself."""
    x0, y0 = 634, 186
    src = cut("pompe", x0, y0, 64, 64)
    cx, cy, rim = 665.5 - x0, 218 - y0, 23.5
    pic = src[..., :3].astype(int)
    clean = src.copy()

    def spoke(x, y, turn):
        t = radians(45 + turn)
        u, v = (x - cx) * cos(t) + (y - cy) * sin(t), (y - cy) * cos(t) - (x - cx) * sin(t)
        return min(abs(u), abs(v))
    inside = [(x, y) for y in range(64) for x in range(64) if 6 < hypot(x - cx, y - cy) < rim]
    behind = {(x, y) for x, y in inside if spoke(x, y, 0) > 4.5}
    for x, y in inside:
        if (x, y) not in behind:  # what the painted spokes hide: the nearest texel of the pipe
            nx, ny = min(behind, key=lambda p: abs(p[0] - x) + 3 * abs(p[1] - y))
            clean[y, x] = src[ny, nx]
    reds = sorted((tuple(pic[y, x]) for x, y in inside if spoke(x, y, 0) < 2), key=sum)
    dark, mid, light = (reds[int(len(reds) * q)] for q in (0.06, 0.5, 0.85))
    frames = []
    for f in range(12):
        a = clean.copy() if f else src.copy()
        for x, y in inside if f else []:
            d = spoke(x, y, f * 7.5)
            if d < 2.7:
                up = spoke(x, y + 1, f * 7.5) < d  # facing up: lit
                put(a, x, y, dark if d > 1.7 else light if up and d > 0.9 else mid)
        frames.append(a)
    save_anim("volano", src, frames)


def hook() -> None:
    """Calata: the hoist's hook, still swinging a little."""
    x0, w, h = 612, 56, 416
    src = cut("calata", x0, 0, w, h)
    clean = src.copy()
    part = np.zeros((h, w), bool)
    part[:356, 635 - x0:645 - x0] = True
    part[354:408, 627 - x0:653 - x0] = True
    for y in range(h):
        for x in range(w):
            if part[y, x]:
                clean[y, x] = src[y, x - 13 if y < 354 else (x - 26 if x >= 26 else x + 26)]
    lum = src[..., :3].astype(int).sum(2)
    solid = part.copy()
    for y in range(354, h):  # round the hook keep the drawing, not the wall
        for x in range(w):
            if solid[y, x] and abs(lum[y, x] - lum[y, 2:12].mean()) < 45 and abs(x - 28) > 3:
                solid[y, x] = False
    solid[:354, :636 - x0] = False
    solid[:354, 644 - x0:] = False
    frames = []
    for f in range(12):
        a = clean.copy()
        for y in range(h):
            d = round(3.4 * sin(2 * pi * f / 12) * y / 400)
            for x in np.nonzero(solid[y])[0]:
                a[y, x + d] = src[y, x]
        frames.append(a)
    save_anim("gancio", src, frames)


def pod_light() -> None:
    """Calata: the empty shell still signals."""
    src = cut("calata", 700, 488, 16, 20)
    off = src.copy()
    for y in range(20):
        for x in range(16):
            if hypot((x - 8.5) / 3.2, (y - 10) / 5.5) < 1:
                off[y, x, :3] = src[y, x, :3] * np.array([0.5, 0.42, 0.42])
    save_anim("spia", src, [src.copy(), src.copy(), off.copy(), off.copy(), off.copy()])


def levels() -> None:
    """Galleria: the level glasses breathe, and now and then a bubble climbs."""
    for i, (gx, m, bubble) in enumerate(((300, 367, 1), (729, 450, 0), (1156, 403, 1))):
        x0, y0, w, h = gx // 2 * 2, m // 2 * 2 - 10, 16, 104 if bubble else 20
        x0 += (x0 + w // 2) % 2
        y0 += (y0 + h // 2) % 2
        src = cut("galleria", x0, y0, w, h)
        mid = m - y0
        frames = []
        for f in range(12):
            a = src.copy()
            d = round(2.4 * sin(2 * pi * f / 12))
            for y in range(mid - 5, mid + 7):
                k = y - (mid - d)
                a[y, 1:15] = src[mid - 5 if k < 0 else mid + k if k < 2 else mid + 7, 1:15]
            if bubble:
                y = h - 6 - f * (h - mid - 14) // 11
                x = 9 + (f % 4 > 1)
                put(a, x, y, (96, 122, 120))
                put(a, x + 1, y, (62, 84, 84))
                put(a, x, y + 1, (62, 84, 84))
            frames.append(a)
        save_anim(f"livello_{i + 1}", src, frames)


def sight_glasses() -> None:
    """Bonifica: what is left in the tanks slops about."""
    for i, cx in enumerate((476, 904)):
        x0, y0 = cx - 18, 378
        src = cut("bonifica", x0, y0, 36, 36)
        c, line = 18, 396 - y0
        frames = []
        for f in range(8):
            a = src.copy()
            tilt = 2.6 * sin(2 * pi * f / 8)
            for x in range(36):
                for y in range(line - 5, line + 7):
                    if hypot(x - c, y - line) < 13.5:
                        k = y - line - round(tilt * (x - c) / 13)
                        a[y, x] = src[line - 5 if k < 0 else line + k if k < 2 else line + 7, x]
            frames.append(a)
        save_anim(f"oblo_{i + 1}", src, frames)


if __name__ == "__main__":
    terrain()
    faces()
    hangs()
    tufts()
    grate_water()
    weep("calcare", "sfioratore", (548, 244, 80, 112), [[572, 246, 330], [581, 246, 352], [592, 246, 300], [606, 246, 286]])
    eyes()
    weep("scolo", "vasca", (500, 198, 40, 140), [[513, 200, 260], [520, 200, 334], [527, 200, 280]])
    gauges()
    wheel()
    hook()
    pod_light()
    levels()
    sight_glasses()
    weep("bocca", "bonifica", (616, 144, 48, 140), [[634, 146, 230], [640, 146, 282], [648, 146, 214]], tint=(150, 158, 104))
    weep("pilastro", "cisterna", (604, 212, 48, 64), [[617, 216, 246], [625, 216, 272], [636, 216, 240]])
