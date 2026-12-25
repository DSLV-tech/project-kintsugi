"""What the wing scripts (tools/wings/<slug>.py) share: the terrain chunk's measures,
seamless variants, and checked output. The measures mirror scripts/room.gd."""

from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets" / "art"
PLATES = ROOT / "assets" / "source" / "plates"
CHUNK = (127, 275)  # rows, columns of terrain.png
BRICKS = (63, 27, 125, 32)  # x, y, w, h: the only bricks room.gd samples, one repeat
LIP_ROWS = (3, 19)  # the floor's lip; its columns are the bricks' (63..188)
UNDER_ROWS = (110, 126)  # the underside, same columns
LEFT_COLS = (2, 18)  # the pillars; their rows are the bricks' (27..59)
RIGHT_COLS = (257, 273)
FACE, HANG, TUFT = (64, 64), (32, 48), (32, 16)  # decal cells, w x h


def base() -> np.ndarray:
    """The shared terrain chunk, RGBA uint8, a fresh copy to repaint."""
    a = np.array(Image.open(OUT / "terrain.png").convert("RGBA"))
    assert a.shape[:2] == CHUNK, a.shape
    return a


def _path(name: str) -> Path:
    """What tools/restage.py puts back in scale is kept as painted in PLATES: it is read and
    written there, and restage.py makes the game's copy."""
    return PLATES / f"{name}.png" if (PLATES / f"{name}.png").exists() else OUT / f"{name}.png"


def load(name: str) -> np.ndarray:
    return np.array(Image.open(_path(name)).convert("RGBA"))


def ramp(a: np.ndarray, colors: list[tuple[int, int, int]]) -> np.ndarray:
    """Repaints by brightness: darkest pixels take colors[0], brightest colors[-1]."""
    out = a.copy()
    lum = a[..., :3] @ np.array([0.299, 0.587, 0.114])
    lo, hi = np.percentile(lum[a[..., 3] > 0], [1, 99])
    k = np.clip((lum - lo) / (hi - lo) * len(colors), 0, len(colors) - 1).astype(int)
    out[..., :3] = np.array(colors, np.uint8)[k]
    return out


def _edges(a: np.ndarray) -> list[np.ndarray]:
    """Every row or column of texels that can end up beside another variant's."""
    x, y, w, h = BRICKS
    out = [a[y, x:x + w], a[y + h - 1, x:x + w], a[y:y + h, x], a[y:y + h, x + w - 1]]
    for r0, r1 in (LIP_ROWS, UNDER_ROWS):
        out += [a[r0:r1, x], a[r0:r1, x + w - 1]]
    for c0, c1 in (LEFT_COLS, RIGHT_COLS):
        out += [a[y, c0:c1], a[y + h - 1, c0:c1]]
    return out


def save_terrain(slug: str, chunks: list[np.ndarray]) -> None:
    """Chunks stacked downwards. They must all match chunks[0] on the repeat's edges, or
    seams would show where two variants meet: keep a variant's changes inside them."""
    for i, c in enumerate(chunks):
        assert c.shape[:2] == CHUNK, (i, c.shape)
        for k, (p, q) in enumerate(zip(_edges(chunks[0]), _edges(c))):
            assert np.array_equal(p, q), f"variant {i} breaks edge {k}: a seam would show"
    _save(f"terrain_{slug}", np.vstack(chunks))


def save_strip(name: str, cells: list[np.ndarray], size: tuple[int, int] | None = None) -> None:
    """Equal RGBA cells side by side: decals (pass FACE, HANG or TUFT) or animation frames."""
    want = (size[1], size[0]) if size else cells[0].shape[:2]
    assert all(c.shape[:2] == want for c in cells), [c.shape for c in cells]
    _save(name, np.hstack(cells))


def _save(name: str, a: np.ndarray) -> None:
    Image.fromarray(a.astype(np.uint8), "RGBA").save(_path(name), optimize=True)
    print(name, a.shape[1], "x", a.shape[0])
