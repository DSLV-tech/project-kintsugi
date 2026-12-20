# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14", "numpy>=1.26"]
# ///
"""Pixel-art tiles at the painted art's density (2 texels per world pixel).

Run from the project root:  uv run tools/make_tiles.py

Writes to assets/art/ (read by scripts/room.gd through Art.tex):
  tiles.png    16 columns x 3 rows of 32x32 cells. Column = open-side mask of the
               block (up 1, right 2, down 4, left 8), row = variant.
  catwalk.png  three 32x28 cells (left end, middle, right end): a grated deck with
               a truss hanging under it. Only the top 16 world px collide; the truss
               is decoration that hangs into the tile below.
Colours are sampled from the room paintings' concrete and rust so the tiles sit in them.
"""

from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "art"
T = 32

# Concrete ramp, darkest to lightest, plus rust and moss accents.
C = [np.array(c, np.uint8) for c in [
    (14, 18, 18), (24, 30, 29), (34, 41, 39), (45, 53, 50), (58, 67, 63), (76, 86, 80), (98, 108, 98)]]
RUST = [np.array(c, np.uint8) for c in [(46, 28, 20), (78, 46, 30), (112, 68, 40), (146, 94, 54)]]
MOSS = np.array((52, 66, 44), np.uint8)


def block(mask: int, variant: int) -> np.ndarray:
    rng = np.random.default_rng(1000 + variant * 31)
    img = np.zeros((T, T, 4), np.uint8)
    img[:, :, 3] = 255
    img[:, :, :3] = C[2]
    # Slabs: rows of 16 texels, joints offset on alternate rows.
    for y in range(T):
        row = y // 16
        off = 8 * ((row + variant) % 2)
        for x in range(T):
            lx, ly = (x + off) % 16, y % 16
            shade = 2 + (1 if (x + off) // 16 % 2 == variant % 2 else 0)
            col = C[shade]
            if ly == 0 or lx == 0:
                col = C[1]  # joint
            elif ly == 1 or lx == 1:
                col = C[shade + 1]  # lit edge of the slab
            elif ly == 15 or lx == 15:
                col = C[shade - 1]
            img[y, x, :3] = col
    # Speckle and a crack or two.
    for _ in range(26):
        x, y = rng.integers(0, T, 2)
        img[y, x, :3] = C[int(rng.integers(1, 4))]
    for _ in range(int(rng.integers(1, 3))):
        x, y = int(rng.integers(3, T - 3)), int(rng.integers(3, T - 3))
        for _ in range(int(rng.integers(4, 9))):
            img[y, x, :3] = C[0]
            x = int(np.clip(x + rng.integers(-1, 2), 0, T - 1))
            y = int(np.clip(y + 1, 0, T - 1))
    # Open sides.
    if mask & 8:  # left
        img[:, 0:2, :3] = C[1]
        img[:, 2:3, :3] = C[4]
    if mask & 2:  # right
        img[:, T - 3:T - 1, :3] = C[1]
        img[:, T - 1:, :3] = C[0]
    if mask & 4:  # bottom: shadowed underside with drips of rust
        img[T - 4:, :, :3] = C[1]
        img[T - 2:, :, :3] = C[0]
        for x in range(1, T, 5):
            if rng.random() < 0.5:
                img[T - 4:T - 1, x, :3] = RUST[0]
    if mask & 1:  # top: a thick worn ledge you can read as floor
        img[0:2, :, :3] = C[6]
        img[2:4, :, :3] = C[5]
        img[4:7, :, :3] = C[4]
        img[7:8, :, :3] = C[1]
        for x in range(T):
            r = rng.random()
            if r < 0.18:
                img[0, x, :3] = C[5]
            elif r < 0.26:
                img[1:3, x, :3] = RUST[2]
            elif r < 0.32:
                img[2:4, x, :3] = MOSS
        if mask & 8:
            img[0:8, 0:2, :3] = C[3]
        if mask & 2:
            img[0:8, T - 2:, :3] = C[2]
    return img


def catwalk(part: int) -> np.ndarray:
    """part 0 = left end, 1 = middle, 2 = right end."""
    h = 28
    img = np.zeros((h, T, 4), np.uint8)

    def px(x, y, col):
        if 0 <= x < T and 0 <= y < h:
            img[y, x, :3] = col
            img[y, x, 3] = 255

    # Deck: top rail, grating with square holes, bottom flange.
    for x in range(T):
        px(x, 0, RUST[3])
        px(x, 1, RUST[2])
        for y in range(2, 7):
            hole = (x % 4 in (1, 2)) and (y in (3, 4))
            if hole:
                img[y, x] = (0, 0, 0, 0)
            else:
                px(x, y, RUST[1])
        px(x, 7, RUST[2])
        px(x, 8, RUST[0])
    # Truss under the deck: two chords and X bracing, one bay per tile.
    for x in range(T):
        px(x, 24, RUST[1])
        px(x, 25, RUST[0])
    for i in range(16):
        y = 9 + i
        px(i, y, RUST[1])
        px(T - 1 - i, y, RUST[1])
        px(i + 1, y, RUST[0])
        px(T - 2 - i, y, RUST[0])
    for y in range(9, 26):
        px(0, y, RUST[2])
        px(1, y, RUST[0])
    # Rivets on the deck edge.
    for x in range(3, T, 8):
        px(x, 7, RUST[3])
    # End posts with a rail stub.
    if part == 0:
        for y in range(0, 26):
            px(0, y, RUST[3]); px(1, y, RUST[2]); px(2, y, RUST[0])
    if part == 2:
        for y in range(0, 26):
            px(T - 3, y, RUST[2]); px(T - 2, y, RUST[2]); px(T - 1, y, RUST[0])
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sheet = np.zeros((T * 3, T * 16, 4), np.uint8)
    for v in range(3):
        for m in range(16):
            sheet[v * T:(v + 1) * T, m * T:(m + 1) * T] = block(m, v)
    Image.fromarray(sheet, "RGBA").save(OUT / "tiles.png")
    cw = np.concatenate([catwalk(p) for p in range(3)], axis=1)
    Image.fromarray(cw, "RGBA").save(OUT / "catwalk.png")
    print("ok tiles.png", sheet.shape[1::-1], "catwalk.png", cw.shape[1::-1])


if __name__ == "__main__":
    main()
