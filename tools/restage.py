# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14", "numpy>=1.26", "opencv-python-headless>=4.9"]
# ///
"""Puts the things painted on the backdrops back in scale with Elia (82 plate texels tall).

Run from the project root:  uv run tools/restage.py [room ...]  (no names: all of SPEC)

Gemini painted phones as tall as a man and posters as wide as a door. Each room in SPEC
lists such things: they are cut from the plate as painted (assets/source/plates/, written by
process_gemini.py), the wall behind them is rebuilt from the rest of the wall, and they are
laid back smaller, in the plate's own 64 colours. The result goes to assets/art/.
The strips the wing scripts cut from a shrunk thing ("anims") shrink with it; the script
prints the "at" each one needs in scripts/rooms_data.gd.
"""

from __future__ import annotations

import sys
from multiprocessing import Pool
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

from restage_spec import AVOID, DONORS, JOINTS, PLAIN, SPEC, UNLIT

ROOT = Path(__file__).resolve().parent.parent
PLATES = ROOT / "assets" / "source" / "plates"
OUT = ROOT / "assets" / "art"
W, H = 1280, 720


def mask_of(shapes) -> np.ndarray:
    m = np.zeros((H, W), np.uint8)
    for kind, d in shapes:
        if kind == "poly":
            cv2.fillPoly(m, [np.array(d, np.int32)], 1)
        elif kind == "line":
            cv2.polylines(m, [np.array(d[1], np.int32)], False, 1, d[0])
        else:
            cv2.circle(m, (int(d[0]), int(d[1])), int(d[2]), 1, -1)
    return m.astype(bool)


def spread(m: np.ndarray, wall) -> np.ndarray:
    l, t, r, b = wall
    k = np.ones((t + b + 1, l + r + 1), np.uint8)
    return cv2.dilate(m.astype(np.uint8), k, anchor=(r, b)).astype(bool)


def low(a: np.ndarray, sigma: float) -> np.ndarray:
    return cv2.GaussianBlur(a.astype(np.float32), (0, 0), sigma)


def light(img: np.ndarray, skip: np.ndarray, sigma: float) -> np.ndarray:
    """The light on the wall alone: a blur that does not see what hangs on it."""
    k = (~skip).astype(np.float32)
    for wide in (sigma, 4 * sigma):  # the wide one where nothing near is wall
        far = low(k, wide)[..., None]
        blur = low(img * k[..., None], wide) / np.maximum(far, 1e-3)
        out = blur if wide == sigma else np.where(near > 0.02, out, blur)
        near = far if wide == sigma else near
    return out


def rebuild(img: np.ndarray, gone: np.ndarray, off: np.ndarray, dark: np.ndarray, donors, loose=False) -> np.ndarray:
    """The plate with `gone` filled by pieces of the rest, or of a plate painted on the same wall
    (donors: plate, what not to take), a block at a time, each from about the same height: walls
    are painted in bands."""
    lit = light(img, dark, 30)
    out = np.where(gone[..., None], np.clip(light(img, dark, 12), 0, 255).astype(np.uint8), img)
    walls = [(img.astype(np.float32), gone | off, 24)]
    for d, skip, unlit in donors:
        walls.append((np.clip(d + lit - light(d, unlit, 30), 0, 255).astype(np.float32), skip, 140 if loose else 8))
    if loose:  # bare plaster: any height will do, and mirrored too
        walls += [(w[:, ::-1].copy(), b[:, ::-1].copy(), r) for w, b, r in walls[1:]]
    todo = gone.copy()
    bad = [cv2.integral(w[1].astype(np.uint8)) for w in walls]
    used = [np.zeros((H, W), np.uint8) for w in walls]
    edge, bw, bh = 14, 72, 96
    for cx in range(0, W, bw):
        for cy in range(0, H, bh):
            hole = np.zeros_like(gone)
            hole[cy:cy + bh, cx:cx + bw] = todo[cy:cy + bh, cx:cx + bw]
            if not hole.any():
                continue
            ys, xs = np.nonzero(hole)
            x0, x1 = max(xs.min() - edge, 0), min(xs.max() + edge + 1, W)
            y0, y1 = max(ys.min() - edge, 0), min(ys.max() + edge + 1, H)
            w, h = x1 - x0, y1 - y0
            weight = np.where(todo[y0:y1, x0:x1], 0.04, 1.0).astype(np.float32)
            best = None
            for k, (wall, _, reach) in enumerate(walls):
                t0, t1 = max(y0 - reach, 0), min(y1 + reach, H)
                d = cv2.matchTemplate(wall[t0:t1], out[y0:y1, x0:x1].astype(np.float32),
                                      cv2.TM_SQDIFF, mask=np.dstack([weight] * 3))
                yy, xx = np.mgrid[t0:t0 + d.shape[0], 0:d.shape[1]]
                over = lambda t: t[yy + h, xx + w] - t[yy, xx + w] - t[yy + h, xx] + t[yy, xx]
                # never from under a thing; from the same place twice only if nothing else fits
                d = d + over(bad[k]) * 1e7 + over(cv2.integral(used[k])) * 1200.0 + np.abs(yy - y0) * w * 6.0
                sy, sx = np.unravel_index(np.argmin(d), d.shape)
                if best is None or d[sy, sx] < best[0]:
                    best = (d[sy, sx], k, sy + t0, sx)
            _, k, sy, sx = best
            part = walls[k][0][sy:sy + h, sx:sx + w]
            used[k][sy:sy + h, sx:sx + w] = 1
            # the light follows the place, the painting the piece
            piece = np.clip(part + low(out[y0:y1, x0:x1], 12) - low(part, 12), 0, 255)
            on = hole[y0:y1, x0:x1]
            out[y0:y1, x0:x1][on] = piece[on].astype(np.uint8)
            todo[y0:y1, x0:x1] &= ~on
    return out


def tiles(img: np.ndarray, plate: np.ndarray, gone: np.ndarray, off: np.ndarray, dark: np.ndarray, xs, ys) -> np.ndarray:
    """`plate` with `gone` filled by the plainest whole tiles of the wall, joint on joint, in the light of the place."""
    lit = light(img, dark, 20)
    flat = img - light(img, dark, 12)
    tw, th = int(np.diff(xs).max()) + 1, int(np.diff(ys).max()) + 1
    spots = [(x, y) for y in ys[:-1] for x in xs[:-1]]
    plain = []
    for x, y in spots:
        if x < 0 or x + tw > W or y + th > H or (gone | off)[y:y + th, x:x + tw].any():
            continue
        t = flat[y:y + th, x:x + tw]
        plain.append((np.abs(t[5:-5, 5:-5]).mean(), x, y))  # stains, cracks and bricks are far from the wall's tone
    plain = sorted(plain)[:14]
    out, last = plate.copy(), []
    rng = np.random.default_rng(3)
    for x, y in spots:
        x0, x1, y1 = max(x, 0), min(x + tw, W), y + th
        on = gone[y:y1, x0:x1]
        if not on.any():
            continue
        fresh = [p for p in plain if p[1:] not in last]
        _, sx, sy = fresh[rng.integers(len(fresh))]
        last = (last + [(sx, sy)])[-6:]
        t = flat[sy:sy + th, sx + x0 - x:sx + x1 - x]
        out[y:y1, x0:x1][on] = np.clip(lit[y:y1, x0:x1] + t, 0, 255)[on].astype(np.uint8)
    return out


def snap(rgb: np.ndarray, pal: np.ndarray) -> np.ndarray:
    lab = lambda a: cv2.cvtColor(a.reshape(1, -1, 3).astype(np.uint8), cv2.COLOR_RGB2Lab)[0].astype(float)
    p, q = lab(pal), lab(rgb)
    out = np.empty(len(q), int)
    for i in range(0, len(q), 20000):
        out[i:i + 20000] = ((q[i:i + 20000, None] - p[None]) ** 2).sum(-1).argmin(1)
    return pal[out].reshape(rgb.shape).astype(np.uint8)


def outline(img: np.ndarray, m: np.ndarray) -> np.ndarray:
    """The thing inside a loose shape, by its colours against the wall around it."""
    ys, xs = np.nonzero(spread(m, (40, 40, 40, 40)))
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    g = np.where(m[y0:y1, x0:x1], cv2.GC_PR_FGD, cv2.GC_BGD).astype(np.uint8)
    cv2.setRNGSeed(1)
    cv2.grabCut(img[y0:y1, x0:x1][..., ::-1].copy(), g, None, np.zeros((1, 65)), np.zeros((1, 65)), 6, cv2.GC_INIT_WITH_MASK)
    a = np.isin(g, (cv2.GC_FGD, cv2.GC_PR_FGD)).astype(np.uint8)
    a = cv2.morphologyEx(a, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(a)
    out = np.zeros_like(m)
    out[y0:y1, x0:x1] = np.isin(lab, [i for i in range(1, n) if st[i, 4] > 60])
    return out if out.sum() > 0.2 * m.sum() else m  # too like the wall to tell apart


def peel(img: np.ndarray, m: np.ndarray, wall: np.ndarray) -> np.ndarray:
    """A loose shape without the wall along its edge: eaten from outside up to the thing's outline."""
    lab = lambda a: cv2.cvtColor(np.clip(a, 0, 255).astype(np.uint8), cv2.COLOR_RGB2Lab).astype(int)
    like = (np.abs(lab(cv2.blur(img, (3, 3))) - lab(wall)).max(-1) < 16) & m
    seed = (cv2.dilate((~m).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & like
    n, blobs = cv2.connectedComponents(like.astype(np.uint8), connectivity=4)
    out = m & ~np.isin(blobs, np.unique(blobs[seed])) | (m & ~like)
    n, blobs, st, _ = cv2.connectedComponentsWithStats(out.astype(np.uint8))
    return np.isin(blobs, [i for i in range(1, n) if st[i, 4] > 30])


def shrunk(layer: np.ndarray, s: float, at, to, box) -> np.ndarray:
    """What falls in `box` (x, y, w, h) of a layer scaled by s so that `at` lands on `to`, each
    texel the mean of what it covers."""
    n = 4  # samples a side
    x, y, w, h = box
    big = cv2.warpAffine(layer.astype(np.float32), np.float32([
        [s * n, 0, (to[0] - x - at[0] * s) * n], [0, s * n, (to[1] - y - at[1] * s) * n]]), (w * n, h * n),
        flags=cv2.INTER_LINEAR)
    return cv2.resize(big, (w, h), interpolation=cv2.INTER_AREA)


def lay(plate: np.ndarray, img: np.ndarray, m: np.ndarray, t: dict, to, pal) -> None:
    s, at = t["s"], t["at"]
    ys, xs = np.nonzero(m)
    x0, x1 = (int(to[0] + (v - at[0]) * s) + d for v, d in ((xs.min(), -2), (xs.max(), 8)))
    y0, y1 = (int(to[1] + (v - at[1]) * s) + d for v, d in ((ys.min(), -2), (ys.max(), 8)))
    x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, W), min(y1, H)
    box = (x0, y0, x1 - x0, y1 - y0)
    a = shrunk(m, s, at, to, box)
    here = plate[y0:y1, x0:x1]
    if t["shade"]:
        sh = np.roll(a > 0.5, (4, 3), (0, 1)) & (a <= 0.5)
        here[sh] = snap((here[sh] * 0.68).astype(np.uint8), pal)
    rgb = shrunk(img * m[..., None], s, at, to, box) / np.maximum(a, 1e-3)[..., None]
    soft = cv2.GaussianBlur(rgb, (0, 0), 1.0)
    rgb = np.clip(rgb + 0.45 * (rgb - soft), 0, 255)
    if t["flat"]:  # many copies of a block, each lit like the place it lands on
        rgb = np.clip(rgb - low(rgb, 30) + low(img, 45)[y0:y1, x0:x1], 0, 255)
    on = a > 0.5
    here[on] = snap(rgb[on].astype(np.uint8), pal)


def strips(img: np.ndarray, t: dict, pal: np.ndarray) -> list[str]:
    said = []
    for name, u, v, n, *alpha in t["anims"]:
        src = np.array(Image.open(PLATES / f"{name}.png").convert("RGBA"))
        cells = np.split(src, n, 1)
        h, w = cells[0].shape[:2]
        x0, y0 = round(u * W - w / 2), round(v * H - h / 2)
        ends = []
        for to in t["to"]:
            c = (to[0] + (u * W - t["at"][0]) * t["s"], to[1] + (v * H - t["at"][1]) * t["s"])
            ends.append(c)
        cx, cy = ends[0]
        nw, nh = (int(np.ceil(d * t["s"] / 4)) * 4 + 4 for d in (w, h))
        bx, by = (round((c - d / 2) / 2) * 2 for c, d in ((cx, nw), (cy, nh)))
        glow = bool(alpha) or any(((c[..., 3] > 0) & (c[..., 3] < 255)).any() for c in cells)
        rest, out = None, []
        extra = np.unique(np.vstack([pal, src[src[..., 3] > 0][:, :3]]), axis=0)
        blank = np.array([not c[..., 3].any() for c in cells])
        for c in [None, *cells]:
            full = np.zeros((H, W, 4), np.float32)
            if glow:
                if c is None:
                    continue
                al = c[..., 3:] / 255.0
                full[y0:y0 + h, x0:x0 + w] = np.dstack([c[..., :3] * al, al * 255])
                f = shrunk(full, t["s"], t["at"], t["to"][0], (bx, by, nw, nh))
                al = f[..., 3:] / 255
                o = np.dstack([np.clip(f[..., :3] / np.maximum(al, 1e-3), 0, 255), f[..., 3]]).astype(np.uint8)
                if alpha:  # opaque things laid on the wall
                    o[..., 3] = (o[..., 3] > 127) * 255
                o[o[..., 3] < 12] = 0
                out.append(o)
                continue
            pic = img.copy()
            if c is not None:
                on = c[..., 3] > 0
                pic[y0:y0 + h, x0:x0 + w][on] = c[..., :3][on]
            f = shrunk(pic, t["s"], t["at"], t["to"][0], (bx, by, nw, nh))
            if c is None:
                rest = f
                continue
            on = np.abs(f - rest).max(-1) > 10
            o = np.zeros((nh, nw, 4), np.uint8)
            if on.any():
                o[on, :3] = snap(f[on].astype(np.uint8), extra)
                o[on, 3] = 255
            out.append(o)
        assert any(blank) or any(o[..., 3].any() for o in out), name
        Image.fromarray(np.hstack(out)).save(OUT / f"{name}.png", optimize=True)
        for (ex, ey) in ends:
            dx, dy = ex - cx, ey - cy
            said.append("   %s at [%.5f, %.5f]  %dx%d" % (name, (bx + nw / 2 + round(dx / 2) * 2) / W, (by + nh / 2 + round(dy / 2) * 2) / H, nw, nh))
    return said


def taken(room: str) -> tuple[np.ndarray, np.ndarray]:
    """What the spec takes off the wall, and what it must not copy from."""
    gone, off = np.zeros((H, W), bool), mask_of(AVOID.get(room, ()))
    for t in SPEC.get(room, ()):
        if "s" in t:
            m = mask_of(t["shapes"]) | mask_of(t["sure"])
            if t["keep"]:
                off |= m
            else:
                gone |= spread(m, t["wall"])
        elif "erase" in t:
            gone |= spread(mask_of(t["erase"]), t["wall"])
    return gone, off


def painted(room: str) -> np.ndarray:
    return np.array(Image.open(PLATES / f"bg_{room}.png").convert("RGB"))


def rows(img: np.ndarray, gone: np.ndarray) -> np.ndarray:
    """A plain wall of level bands: each row goes on from one side of the hole to the other."""
    out = img.astype(np.float32)
    for y in np.flatnonzero(gone.any(1)):
        x = np.flatnonzero(gone[y])
        for run in np.split(x, np.flatnonzero(np.diff(x) > 1) + 1):
            a, b = run[0], run[-1] + 1
            left, right = out[y, max(a - 6, 0):a].mean(0), out[y, b:b + 6].mean(0)
            out[y, a:b] = left + (right - left) * np.linspace(0, 1, b - a)[:, None]
    return np.clip(out, 0, 255).astype(np.uint8)


def donor(room: str) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    gone, off = taken(room)
    return painted(room), gone | off, gone | mask_of(UNLIT.get(room, ()))


def restage(room: str) -> list[str]:
    said = [room]
    img = painted(room)
    pal = np.unique(img.reshape(-1, 3), axis=0)
    ops = SPEC[room]
    gone, off = taken(room)
    dark = gone | mask_of(UNLIT.get(room, ()))
    wall = light(img, dark, 20)
    plate = rows(img, gone) if room in PLAIN else \
        rebuild(img, gone, off, dark, [donor(d) for d in DONORS.get(room, ())], room == "scarti")
    if room in JOINTS:
        plate = tiles(img, plate, gone, off, dark, *JOINTS[room])
    plate = np.where(gone[..., None], snap(plate, pal), img)
    for t in ops:
        if "borrow" in t:  # what stood behind, as painted in another room
            (x0, y0, x1, y1), k = t["borrow"], gone
            k = k[y0:y1, x0:x1]
            plate[y0:y1, x0:x1][k] = snap(painted(t["room"])[y0:y1, x0:x1], pal)[k]
        if "stripes" in t:
            (x0, y0, x1, y1), period, edge, width, *picks = t["stripes"]
            yy, xx = np.mgrid[y0:y1, x0:x1]
            rng = np.random.default_rng(1)
            a, b = (img[r[1]:r[3], r[0]:r[2]].reshape(-1, 3) for r in picks)
            bright = (xx + yy - y0 - edge) % period >= period - width
            plate[y0:y1, x0:x1] = np.where(bright[..., None], a[rng.integers(len(a), size=xx.shape)], b[rng.integers(len(b), size=xx.shape)])
        if "pipe" in t:
            (a, b, c, d), (x0, y0, x1, y1) = t["pipe"]
            tile = img[b:d, a:c]
            if x1 - x0 == c - a:
                plate[y0:y1, x0:x1] = tile[np.arange(y1 - y0) % (d - b)]
            else:
                plate[y0:y1, x0:x1] = tile[:, np.arange(x1 - x0) % (c - a)]
    for t in ops:
        if "s" in t:
            m = mask_of(t["shapes"])
            m = (outline(img, m) if t["cut"] else peel(img, m, wall) if t["peel"] else m) | mask_of(t["sure"])
            for to in t["to"]:
                lay(plate, img, m, t, to, pal)
            said += strips(img, t, pal)
    Image.fromarray(plate).save(OUT / f"bg_{room}.png", optimize=True)
    return said


if __name__ == "__main__":
    cv2.setNumThreads(2)
    with Pool(4) as pool:
        for lines in pool.imap(restage, sys.argv[1:] or SPEC):
            print(*lines, sep="\n")
