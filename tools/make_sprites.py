# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14"]
# ///
"""Generate Project Kintsugi's pixel-art sprites into assets/sprites/.

Run from the project root:  uv run tools/make_sprites.py

Everything is authored here as pixel maps or deterministic drawing code using
the colours of scripts/palette.gd, so the set stays coherent and can be
regenerated after any tweak. Each sprite gets a 1px dark outline computed from
its silhouette. The frame layouts and draw offsets are mirrored in
scripts/sprites.gd: change both together.
"""

from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"


def hexc(h: str, a: int = 255) -> tuple[int, int, int, int]:
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


# scripts/palette.gd, plus a few shades derived for sprite detail.
C = {
    "k": hexc("0d1211"),  # outline
    "h": hexc("1e2321"),  # hair
    "s": hexc("9aa59c"),  # SKIN
    "S": hexc("7b847d"),  # skin shadow
    "E": hexc("161d1b"),  # eye
    "j": hexc("2a2f33"),  # JACKET
    "J": hexc("3b4247"),  # JACKET_HI
    "l": hexc("4a535a"),  # jacket light (front arm)
    "p": hexc("50553f"),  # PANTS
    "P": hexc("3e4232"),  # PANTS_DARK
    "b": hexc("2d3533"),  # boots / CONCRETE_EDGE
    "B": hexc("4a5551"),  # boot toe
    "u": hexc("6b4a1a"),  # under-crack (dark amber, seen when the glow dims)
    "M": hexc("3e4845"),  # scrap plate
    "m": hexc("586560"),  # scrap plate highlight
    "n": hexc("2d3533"),  # scrap shadow
    "f": hexc("5b3b36"),  # grown tissue
    "F": hexc("7a4e46"),  # tissue highlight
    "q": hexc("3f2926"),  # tissue shadow
    "t": hexc("5d6763"),  # METAL
    "T": hexc("7d8783"),  # metal highlight
    "c": hexc("47524e"),  # drone shell
    "C": hexc("5f6b66"),  # drone shell highlight
    "x": hexc("313d39"),  # PIPE_HI
    "w": hexc("26302d"),  # PIPE
    "o": hexc("4a5551"),  # CONCRETE
    "O": hexc("6d7c70"),  # CONCRETE_TOP
    "a": hexc("c98a2e"),  # AMBER
    "g": hexc("f2b84b"),  # GOLD
    "G": hexc("ffe2a1"),  # GOLD_HOT
    "e": hexc("2f3836"),  # console body
    "r": hexc("6b4a3a"),  # rust
}
CLEAR = (0, 0, 0, 0)


class Canvas:
    def __init__(self, w: int, h: int) -> None:
        self.w, self.h = w, h
        self.px: list[list[tuple[int, int, int, int]]] = [[CLEAR] * w for _ in range(h)]

    def put(self, x: int, y: int, col: str | tuple) -> None:
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y][x] = C[col] if isinstance(col, str) else col

    def rect(self, x: int, y: int, w: int, h: int, col: str) -> None:
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.put(xx, yy, col)

    def stamp(self, x: int, y: int, rows: list[str]) -> None:
        """Paste a pixel map; '.' is transparent."""
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != ".":
                    self.put(x + i, y + j, ch)

    def filled(self, x: int, y: int) -> bool:
        return 0 <= x < self.w and 0 <= y < self.h and self.px[y][x][3] > 0

    def outline(self, col: str = "k", floor_row: int | None = None) -> None:
        """Add a 1px outline around the silhouette. Nothing is added below floor_row."""
        add = []
        for y in range(self.h):
            if floor_row is not None and y > floor_row:
                continue
            for x in range(self.w):
                if self.filled(x, y):
                    continue
                if any(self.filled(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    add.append((x, y))
        for x, y in add:
            self.put(x, y, col)

    def paste_into(self, img: Image.Image, ox: int, oy: int) -> None:
        for y in range(self.h):
            for x in range(self.w):
                if self.px[y][x][3]:
                    img.putpixel((ox + x, oy + y), self.px[y][x])


def strip(frames: list[Canvas]) -> Image.Image:
    w, h = frames[0].w, frames[0].h
    img = Image.new("RGBA", (w * len(frames), h), CLEAR)
    for i, f in enumerate(frames):
        f.paste_into(img, i * w, 0)
    return img


def line_pts(x0: float, y0: float, x1: float, y1: float) -> list[tuple[int, int]]:
    n = max(abs(round(x1) - round(x0)), abs(round(y1) - round(y0)), 1)
    return [(round(x0 + (x1 - x0) * t / n), round(y0 + (y1 - y0) * t / n)) for t in range(n + 1)]


# ---------------------------------------------------------------- player ---
# Content 16x32, feet on row 31, facing right; frame = content + 1px pad (18x34).
# Frames: 0-1 idle, 2-7 run, 8 jump, 9 fall, 10 attack, 11 attack down, 12 dash.

HEAD = [
    ".hhhh.",
    "hhhhhh",
    "hhssss",
    "hsssEs",
    "hssssS",
    "hSssss",
    ".SSss.",
]
HEAD_CRACK = [(2, 2), (2, 3), (3, 4), (3, 5)]

TORSO = [
    ".JJjjjj.",
    "JJjjjjjj",
    "Jjjjjjjj",
    "Jjjjjjjj",
    "Jjjjjjjj",
    "Jjjjjjjj",
    "Jjjjjjjj",
    "JjjjjjjJ",
    "JJJJJJJJ",
    ".jjjjjj.",
]
TORSO_CRACK = [(6, 1), (5, 2), (5, 3), (4, 4), (5, 5), (6, 6), (6, 7)]


def draw_leg(body: Canvas, cracks: list, hip_x: int, hip_y: int, foot_dx: int, lift: int,
             col: str, knee_fwd: int = 0, foot_y: int = 31, crack: bool = False) -> None:
    ankle = (hip_x + foot_dx, foot_y - 2 - lift)
    knee = ((hip_x + ankle[0]) / 2 + knee_fwd, (hip_y + ankle[1]) / 2)
    for a, b in (((hip_x, hip_y), knee), (knee, ankle)):
        for x, y in line_pts(*a, *b):
            body.rect(x, y, 3, 1, col)
    bx, by = ankle
    body.rect(bx, by + 1, 3, 2, "b")
    body.put(bx + 3, by + 2, "B")
    if crack:
        mx, my = round(knee[0]), round(knee[1])
        cracks += [(mx + 1, my - 1), (mx + 2, my), (mx + 1, my + 1)]


def player_frame(kind: str, i: int = 0) -> tuple[Canvas, Canvas]:
    body = Canvas(16, 32)
    cracks: list[tuple[int, int]] = []
    bob, lean = 0, 0
    back_leg = dict(foot_dx=-1, lift=0, knee_fwd=0)
    front_leg = dict(foot_dx=0, lift=0, knee_fwd=0)
    back_arm, front_arm = 0, 0
    arm_pose = "down"

    if kind == "idle":
        bob = i  # 1px breath
    elif kind == "run":
        ph = 2 * math.pi * i / 6
        bob = -1 if i % 3 else 0
        front_leg = dict(foot_dx=round(3 * math.cos(ph)), lift=max(0, round(2 * math.sin(ph))), knee_fwd=1)
        back_leg = dict(foot_dx=round(3 * math.cos(ph + math.pi)) - 1,
                        lift=max(0, round(2 * math.sin(ph + math.pi))), knee_fwd=1)
        front_arm = -round(2 * math.cos(ph))
        back_arm = -front_arm
    elif kind == "jump":
        bob = -1
        back_leg = dict(foot_dx=-2, lift=3, knee_fwd=1)
        front_leg = dict(foot_dx=1, lift=4, knee_fwd=2)
        arm_pose = "up"
    elif kind == "fall":
        back_leg = dict(foot_dx=-3, lift=0, knee_fwd=0)
        front_leg = dict(foot_dx=2, lift=1, knee_fwd=1)
        arm_pose = "out"
    elif kind == "attack":
        front_leg = dict(foot_dx=2, lift=0, knee_fwd=1)
        back_leg = dict(foot_dx=-3, lift=0, knee_fwd=0)
        arm_pose = "strike"
        lean = 1
    elif kind == "attack_down":
        back_leg = dict(foot_dx=-1, lift=3, knee_fwd=1)
        front_leg = dict(foot_dx=1, lift=4, knee_fwd=1)
        arm_pose = "strike_down"
    elif kind == "dash":
        lean = 2
        back_leg = dict(foot_dx=-5, lift=2, knee_fwd=0)
        front_leg = dict(foot_dx=-1, lift=3, knee_fwd=2)
        arm_pose = "back"

    ty = 13 + bob  # torso top
    # Back arm (behind the torso).
    if arm_pose in ("down", "out", "strike", "strike_down"):
        body.rect(4 + lean + back_arm, ty + 1, 2, 6, "j")
        body.rect(4 + lean + back_arm, ty + 7, 2, 1, "S")
    # Legs: back first, then front.
    draw_leg(body, cracks, 5, 22 + min(bob, 0), col="P", **back_leg)
    draw_leg(body, cracks, 8, 22 + min(bob, 0), col="p", crack=True, **front_leg)
    # Torso, neck, head.
    body.stamp(4 + lean, ty, TORSO)
    cracks += [(4 + lean + x, ty + y) for x, y in TORSO_CRACK]
    body.rect(7 + lean, ty - 1, 2, 1, "S")
    cracks.append((7 + lean, ty - 1))
    hx, hy = 5 + lean + (1 if lean > 1 else 0), ty - 8
    body.stamp(hx, hy, HEAD)
    cracks += [(hx + x, hy + y) for x, y in HEAD_CRACK]
    # Front arm.
    ax = 9 + lean
    if arm_pose == "down":
        body.rect(ax + front_arm, ty + 1, 2, 6, "l")
        body.rect(ax + front_arm, ty + 7, 2, 2, "s")
    elif arm_pose == "up":
        body.rect(ax, ty - 3, 2, 5, "l")
        body.rect(ax, ty - 5, 2, 2, "s")
    elif arm_pose == "out":
        for x, y in line_pts(ax, ty + 1, ax + 3, ty - 2):
            body.rect(x, y, 2, 2, "l")
        body.rect(ax + 4, ty - 3, 2, 2, "s")
    elif arm_pose == "strike":
        body.rect(ax, ty + 2, 5, 2, "l")
        body.rect(ax + 5, ty + 2, 2, 2, "s")
    elif arm_pose == "strike_down":
        body.rect(ax, ty + 2, 2, 7, "l")
        body.rect(ax, ty + 9, 2, 2, "s")
    elif arm_pose == "back":
        for x, y in line_pts(ax - 1, ty + 2, ax - 5, ty + 5):
            body.rect(x, y, 2, 2, "l")
        body.rect(ax - 7, ty + 5, 2, 2, "s")

    # Crack layer: white where the body exists; body shows dark amber under it.
    glow = Canvas(16, 32)
    for x, y in cracks:
        if body.filled(x, y):
            body.put(x, y, "u")
            glow.put(x, y, (255, 255, 255, 255))
    return body, glow


def padded(c: Canvas, pad: int = 1) -> Canvas:
    out = Canvas(c.w + 2 * pad, c.h + 2 * pad)
    for y in range(c.h):
        for x in range(c.w):
            out.px[y + pad][x + pad] = c.px[y][x]
    return out


def make_player() -> None:
    seq = [("idle", 0), ("idle", 1)] + [("run", i) for i in range(6)] + [
        ("jump", 0), ("fall", 0), ("attack", 0), ("attack_down", 0), ("dash", 0)]
    bodies, glows = [], []
    for kind, i in seq:
        b, g = player_frame(kind, i)
        b, g = padded(b), padded(g)
        b.outline(floor_row=32)
        bodies.append(b)
        glows.append(g)
    strip(bodies).save(OUT / "player.png")
    strip(glows).save(OUT / "player_cracks.png")


# --------------------------------------------------------------- crawler ---
# Content 16x12, origin at content (8, 6), facing right. 4 walk frames.

CRAWLER = [
    "................",
    ".....nMMMMn.....",
    "...nMMmmmmMMn...",
    "..nMmmMMMMmmMn..",
    ".nMmMfFqMMffMMn.",
    ".MMffFFfqMfFfMM.",
    "nMffFffffrfffMMn",
    "nMqfffqfMMffqfMn",
    ".nMMMMMMMMMMMMn.",
]


def make_crawler() -> None:
    frames = []
    for i in range(4):
        c = Canvas(16, 12)
        c.stamp(0, 0, CRAWLER)
        for leg in range(4):
            lx = 2 + leg * 4
            o = round(1.5 * math.sin(i * math.pi / 2 + leg * 2.0))
            for x, y in line_pts(lx, 9, lx + o, 11):
                c.put(x, y, "n")
            c.put(lx + o, 11, "M")
        p = padded(c)
        p.outline()
        frames.append(p)
    strip(frames).save(OUT / "crawler.png")


# ----------------------------------------------------------------- drone ---
# Content 16x18, origin (sphere centre) at content (8, 10). 2 rotor frames.

def make_drone() -> None:
    frames = []
    for i in range(2):
        c = Canvas(16, 18)
        r = 6.4
        for y in range(18):
            for x in range(16):
                dx, dy = x - 7.5, y - 9.5
                d = math.hypot(dx, dy)
                if d <= r:
                    col = "c"
                    if dx + dy < -4:
                        col = "C"
                    if dx + dy > 5 or d > r - 1 and dy > 0:
                        col = "n"
                    c.put(x, y, col)
        c.rect(3, 9, 10, 1, "n")  # seam
        c.rect(4, 5, 2, 1, "T")  # glint
        c.rect(5, 12, 6, 2, "M")  # lens housing (eye drawn by code)
        c.rect(7, 1, 2, 4, "t")  # mast
        span = (1, 14) if i == 0 else (4, 11)
        c.rect(span[0], 0, span[1] - span[0] + 1, 1, "T")
        c.rect(1, 14, 2, 4, "t")  # feet
        c.rect(13, 14, 2, 4, "t")
        c.put(1, 17, "T")
        c.put(14, 17, "T")
        p = padded(c)
        p.outline()
        frames.append(p)
    strip(frames).save(OUT / "drone.png")


# ---------------------------------------------------------------- pickup ---
# Content 8x12, origin at content (4, 6). 4 spin frames.

def make_pickup() -> None:
    frames = []
    for w in (3, 2, 0, 2):
        c = Canvas(8, 12)
        for y in range(12):
            half = round(w * (1 - abs(y - 5.5) / 6))
            c.rect(4 - half - 1 if w else 3, y, (2 * half + 2) if w else 2, 1, "a")
        for y in range(1, 11):
            c.put(4 if w else 3, y, "G" if w else "g")
        if w >= 2:
            c.put(3, 4, "g")
            c.put(2, 5, "g")
        p = padded(c)
        p.outline()
        frames.append(p)
    strip(frames).save(OUT / "pickup.png")


# ------------------------------------------------------------- terminal ----
# Content 16x24, origin (feet) at content (8, 24). Screen is drawn by code
# over the dark recess at x -4..4, y -21..-14.

TERMINAL = [
    "...xxxxxxxxxx...",
    "...xOOOOOOOOx...",
    "...xeEEEEEEEe...",
    "...xeEEEEEEEe...",
    "...xeEEEEEEEe...",
    "...xeEEEEEEEe...",
    "...xeEEEEEEEe...",
    "...xeEEEEEEEe...",
    "...xeEEEEEEEe...",
    "...xeeeeeeeee...",
    "...xeeTeeaeee...",
    "...xebbbbbbee...",
    "...xeeeeeeeee...",
    "...xeeeeeeeee...",
    "...xexexexexe...",
    "...xeeeeeeeee...",
    "...xeeeeeeeee...",
    "...xeeeeeeeee...",
    "..wxeeeeeeeeew..",
    "..w.xeeeeeeex.w.",
    ".ww.xeeeeeeex.ww",
    "tTTTTTTTTTTTTTTt",
    "tttttttttttttttt",
    "nnnnnnnnnnnnnnnn",
]


def make_static(name: str, rows: list[str]) -> None:
    c = Canvas(len(rows[0]), len(rows))
    c.stamp(0, 0, rows)
    p = padded(c)
    p.outline(floor_row=len(rows))
    strip([p]).save(OUT / f"{name}.png")


# ---------------------------------------------------------------- altar ----
# Content 18x14, origin (feet) at content (9, 14). The graft hovering above is code.

ALTAR = [
    "......aGGGa.......",
    ".OOOOOOOOOOOOOOOO.",
    "OOooooooooooooooOO",
    ".nnnnnnnnnnnnnnnn.",
    "..ooooonbbnooooo..",
    "..oOoooonbbnoooo..",
    "..ooooonbgbnoooo..",
    "..oooooonbbnoooo..",
    "..ooooonbbnooooo..",
    "..oooooonbgbnooo..",
    "..ooooooonbbnooo..",
    ".OOOOOOOOOOOOOOOO.",
    "oooooooooooooooooo",
    "nnnnnnnnnnnnnnnnnn",
]

# --------------------------------------------------------------- cradle ----
# Content 32x24, origin (feet) at content (16, 24). Resin surface is code.

CRADLE = [
    ".tTTTTt..................tTTTTt.",
    ".tttttt..................tttttt.",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xTw......................wTx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xTw......................wTx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "..xxw......................wxx..",
    "TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
    "tnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnt",
    "tnwwwwwwwwwwwwwwwwwwwwwwwwwwwwnt",
    "tnwwwwwwwwwwwwwwwwwwwwwwwwwwwwnt",
    "tnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnt",
    "tttttttttttttttttttttttttttttttt",
    "ttTttttttttttTttttttttttttTttttt",
    "tttttttttttttttttttttttttttttttt",
    "nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn",
]


# ---------------------------------------------------------------- tiles ----
# tiles.png: 16 columns (open-side mask: up=1 right=2 down=4 left=8) x 3 rows
# (variants). catwalk.png: one 16x16 tile, walkable surface on its top 3 rows.

def concrete_tile(mask: int, variant: int) -> Canvas:
    rnd = random.Random(mask * 31 + variant * 977)
    c = Canvas(16, 16)
    exposed = mask != 0
    base = "o" if exposed else "x"
    speck = ("O", "n") if exposed else ("o", "w")
    c.rect(0, 0, 16, 16, base)
    for _ in range(10 if exposed else 5):
        c.put(rnd.randrange(16), rnd.randrange(16), speck[rnd.random() < 0.6])
    # Formwork seam and a crack per variant.
    if variant == 1:
        c.rect(0, 8, 16, 1, "n" if exposed else "w")
    if variant == 2:
        x, y = rnd.randrange(3, 10), 3
        for _ in range(7):
            c.put(x, y, "n" if exposed else "w")
            x += rnd.choice((0, 1, 1))
            y += 1
    if mask & 1:  # open above: worn top lip
        c.rect(0, 0, 16, 2, "O")
        c.rect(0, 2, 16, 1, "n")
        for x in range(16):
            if rnd.random() < 0.18:
                c.put(x, 2, "o")
        if variant == 0:  # biopunk growth creeping over the lip
            gx = rnd.randrange(2, 11)
            c.rect(gx, 0, 4, 1, "f")
            c.rect(gx + 1, 1, 2, 1, "q")
    if mask & 4:  # open below: dark underside, drip
        c.rect(0, 14, 16, 2, "n")
        c.put(rnd.randrange(2, 14), 13, "n")
    if mask & 8:
        c.rect(0, 0, 1, 16, "n")
        c.rect(1, 0, 1, 16, "O" if not mask & 1 else "o")
    if mask & 2:
        c.rect(15, 0, 1, 16, "n")
    if mask & 1:
        c.rect(1 if mask & 8 else 0, 0, 16, 1, "O")
    return c


def make_tiles() -> None:
    img = Image.new("RGBA", (16 * 16, 16 * 3), CLEAR)
    for v in range(3):
        for mask in range(16):
            concrete_tile(mask, v).paste_into(img, mask * 16, v * 16)
    img.save(OUT / "tiles.png")

    cw = Canvas(16, 16)
    cw.rect(0, 0, 16, 3, "t")
    cw.rect(0, 0, 16, 1, "T")
    for x in range(1, 16, 3):
        cw.put(x, 1, "n")
    cw.rect(0, 3, 16, 1, "n")
    for a, b in (((1, 4), (7, 9)), ((14, 4), (8, 9))):
        for x, y in line_pts(*a, *b):
            cw.put(x, y, "x")
    cw.rect(7, 9, 2, 1, "x")
    strip([cw]).save(OUT / "catwalk.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    make_player()
    make_crawler()
    make_drone()
    make_pickup()
    make_static("terminal", TERMINAL)
    make_static("altar", ALTAR)
    make_static("cradle", CRADLE)
    make_tiles()
    for p in sorted(OUT.glob("*.png")):
        w, h = Image.open(p).size
        print(f"{p.name:20s} {w}x{h}")


if __name__ == "__main__":
    main()
