# /// script
# dependencies = ["Pillow>=10,<14", "numpy>=1.26", "scipy>=1.11"]
# ///
"""The pieces of the depth layers (scripts/depth_layer.gd), cut from Gemini's depth_* sheets: for
each wing a column and, for some, something that hangs. Where they stand is in rooms_data.gd
("depth"). The Serra's column is the pipe the game already has (pipe_pour). The sheets also hold a
dark tuft for the foreground: not used, over the ceiling's bricks it looked like a mistake.
Run: uv run tools/depth_layers.py, then godot --headless --import"""

from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

from process_gemini import SRC, crop_alpha, key_background, scale_to, shared_palette, split_columns

ART = Path(__file__).resolve().parent.parent / "assets" / "art"
DARK = (16, 20, 20)
MID = ((0.62, 0.68, 0.70), 0.25, DARK)  # tint, how flat, towards which tone
# wing: sizes in texels (2 to a world pixel): the column's width, the height of what hangs and of
# the tuft (it counts for the palette the three share). Small on purpose: the first were too bulky.
WINGS = {
    "risveglio": (50, 200, 90),
    "serbatoi": (44, 200, 90),
    "centralino": (52, 210, 110),
    "rianimazione": (54, 170, 100),
    "settori": (44, 190, 84),
    "bianco": (46, 170, 84),
}
# The bright wings: with the others' look a column would pass for one of the room's own dark walls.
LOOKS = {
    "settori": ((0.86, 0.92, 0.95), 0.35, (84, 98, 106)),
    "bianco": ((0.8, 0.86, 0.9), 0.25, (128, 142, 154)),
}
HANG = ("serbatoi", "centralino", "settori", "bianco")  # the wings whose rooms use what hangs


def attached(a: np.ndarray) -> np.ndarray:
    """Threads thinner than a texel come apart when scaled: only the main shape stays."""
    lab, _ = nd.label(a[..., 3], np.ones((3, 3)))
    a[lab != 1 + np.argmax(np.bincount(lab.flat)[1:])] = 0
    return a


def cut(sheet: str) -> list[np.ndarray]:
    a = key_background(Image.open(next(SRC.glob(f"depth_{sheet}.*"))))
    return [crop_alpha(a[:, x0:x1]) for x0, x1 in split_columns(a, 3)]


def scaled(pieces: list[np.ndarray], factors: list[float]) -> list[np.ndarray]:
    return [attached(np.array(im)) for im in
            shared_palette([scale_to(p, f) for p, f in zip(pieces, factors)])]


def pipe() -> np.ndarray:
    """A length of pipe_pour from the middle of one flange to the middle of the next."""
    p = np.array(Image.open(ART / "pipe_pour.png").convert("RGBA"))
    body, flange = p[20:44], p[44:55]
    return np.concatenate([flange[5:], body[::-1], body, body[::-1], body, flange[:6]])


def save(a: np.ndarray, name: str, look: tuple) -> None:
    tint, flat, tone = look
    out = a.astype(float)
    out[..., :3] = (out[..., :3] * (1 - flat) + np.array(tone) * flat) * tint
    out[out[..., 3] == 0] = 0
    Image.fromarray(out.round().astype(np.uint8), "RGBA").save(ART / f"depth_{name}.png", optimize=True)
    print(name, a.shape[1::-1])


def main() -> None:
    save(pipe(), "col_serra", MID)
    save(scaled(cut("roots"), [0.25] * 3)[1][:, ::-1], "hang_serra", MID)
    for wing, (width, hang, tuft) in WINGS.items():
        c, h, f = cut(wing)
        c, h, _ = scaled([c, h, f], [width / c.shape[1], hang / h.shape[0], tuft / f.shape[0]])
        look = LOOKS.get(wing, MID)
        save(c, f"col_{wing}", look)
        if wing in HANG:
            save(h, f"hang_{wing}", look)


main()
