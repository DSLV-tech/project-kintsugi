# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14"]
# ///
"""Writes the game's two pixel typefaces (AngelCode text .fnt + .png, imported by
Godot as bitmap FontFiles):

  assets/fonts/pixel.fnt    Kintsugi Pixel: proportional 5x7 capitals, real lowercase
                            with descenders, Italian accents, 1px drop shadow.
                            Dialogue, HUD, prompts. After them the gamepads' buttons
                            (PADS), at U+E000 on, written by scripts/ui/keys.gd.
  assets/fonts/display.fnt  Kintsugi Display: the same capitals in bold with a dark
                            outline, for titles and room names (lowercase maps to caps).

Both are drawn only at whole multiples of their native size (scripts/ui/fonts.gd)
so every font pixel stays a square block. Run:  uv run tools/make_font.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "fonts"

# Capitals and symbols: 7 rows, the bottom row sits on the baseline.
CAPS = {
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".####"],
    "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "I": ["###", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
    "J": ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
    "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
    "N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
    "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "#.#.#", ".#.#."],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
    "1": [".#.", "##.", ".#.", ".#.", ".#.", ".#.", "###"],
    "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": [".###.", "#....", "#....", "####.", "#...#", "#...#", ".###."],
    "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    "9": [".###.", "#...#", "#...#", ".####", "....#", "....#", ".###."],
    ".": [".", ".", ".", ".", ".", ".", "#"],
    ",": ["..", "..", "..", "..", "..", ".#", ".#", "#."],
    ":": [".", ".", "#", ".", ".", "#", "."],
    ";": ["..", "..", ".#", "..", "..", ".#", ".#", "#."],
    "-": ["....", "....", "....", "####", "....", "....", "...."],
    "·": [".", ".", ".", "#", ".", ".", "."],
    "/": ["....#", "...#.", "...#.", "..#..", ".#...", ".#...", "#...."],
    "[": ["##", "#.", "#.", "#.", "#.", "#.", "##"],
    "]": ["##", ".#", ".#", ".#", ".#", ".#", "##"],
    "(": [".#", "#.", "#.", "#.", "#.", "#.", ".#"],
    ")": ["#.", ".#", ".#", ".#", ".#", ".#", "#."],
    "!": ["#", "#", "#", "#", "#", ".", "#"],
    "?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
    "'": ["#", "#", ".", ".", ".", ".", "."],
    '"': ["#.#", "#.#", "...", "...", "...", "...", "..."],
    "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
    "=": ["....", "....", "####", "....", "####", "....", "...."],
    "%": ["##..#", "##..#", "...#.", "..#..", ".#...", "#..##", "#..##"],
    "×": [".....", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "....."],
    "↑": ["..#..", ".###.", "#.#.#", "..#..", "..#..", "..#..", "..#.."],
    "…": [".....", ".....", ".....", ".....", ".....", ".....", "#.#.#"],
    "—": ["......"] * 3 + ["######"] + ["......"] * 3,
    "−": ["....."] * 3 + ["#####"] + ["....."] * 3,
    "«": ["....", "....", ".#.#", "#.#.", ".#.#", "....", "...."],
    "»": ["....", "....", "#.#.", ".#.#", "#.#.", "....", "...."],
    "<": ["...#", "..#.", ".#..", "#...", ".#..", "..#.", "...#"],
    ">": ["#...", ".#..", "..#.", "...#", "..#.", ".#..", "#..."],
}
# Lowercase: 5-row x-height under 2 ascender rows; rows 7-8 are descenders.
LOWER = {
    "a": ["....", "....", ".###", "...#", ".###", "#..#", ".###"],
    "b": ["#...", "#...", "###.", "#..#", "#..#", "#..#", "###."],
    "c": ["....", "....", ".###", "#...", "#...", "#...", ".###"],
    "d": ["...#", "...#", ".###", "#..#", "#..#", "#..#", ".###"],
    "e": ["....", "....", ".##.", "#..#", "####", "#...", ".###"],
    "f": ["..##", ".#..", "####", ".#..", ".#..", ".#..", ".#.."],
    "g": ["....", "....", ".###", "#..#", "#..#", "#..#", ".###", "...#", "###."],
    "h": ["#...", "#...", "###.", "#..#", "#..#", "#..#", "#..#"],
    "i": ["#", ".", "#", "#", "#", "#", "#"],
    "j": ["..#", "...", "..#", "..#", "..#", "..#", "..#", "..#", "##."],
    "k": ["#...", "#...", "#..#", "#.#.", "##..", "#.#.", "#..#"],
    "l": ["#.", "#.", "#.", "#.", "#.", "#.", ".#"],
    "m": [".....", ".....", "##.#.", "#.#.#", "#.#.#", "#.#.#", "#.#.#"],
    "n": ["....", "....", "###.", "#..#", "#..#", "#..#", "#..#"],
    "o": ["....", "....", ".##.", "#..#", "#..#", "#..#", ".##."],
    "p": ["....", "....", "###.", "#..#", "#..#", "#..#", "###.", "#...", "#..."],
    "q": ["....", "....", ".###", "#..#", "#..#", "#..#", ".###", "...#", "...#"],
    "r": ["...", "...", "#.#", "##.", "#..", "#..", "#.."],
    "s": ["....", "....", ".###", "#...", ".##.", "...#", "###."],
    "t": [".#..", ".#..", "####", ".#..", ".#..", ".#..", "..##"],
    "u": ["....", "....", "#..#", "#..#", "#..#", "#..#", ".###"],
    "v": [".....", ".....", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    "w": [".....", ".....", "#...#", "#...#", "#.#.#", "#.#.#", ".#.#."],
    "x": ["....", "....", "#..#", "#..#", ".##.", "#..#", "#..#"],
    "y": ["....", "....", "#..#", "#..#", "#..#", "#..#", ".###", "...#", "###."],
    "z": ["....", "....", "####", "...#", ".##.", "#...", "####"],
}
# Accented letters: (base, mark). Capitals get the mark in the row above the cap
# height; lowercase gets it in the ascender row.
ACCENTS = {"À": ("A", ".#..."), "È": ("E", ".#..."), "É": ("E", "...#."), "Ì": ("I", "#.."),
           "Ò": ("O", ".#..."), "Ù": ("U", ".#..."),
           "à": ("a", ".#.."), "è": ("e", ".#.."), "é": ("e", "..#."), "ì": ("i", "#"),
           "ò": ("o", ".#.."), "ù": ("u", ".#..")}


# The gamepads' buttons: 9 rows, centred on the capitals. Each is a shape with what is
# written on it cut out, so one colour is enough. One row of buttons per make, in the
# order of Keys.PAD_NAMES; Keys.glyph counts on it (16 codes per make).
PAD_CODE = 0xE000
MINI = {
    "A": [".#.", "#.#", "###", "#.#", "#.#"],
    "B": ["##.", "#.#", "##.", "#.#", "##."],
    "X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
    "Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
    "L": ["#..", "#..", "#..", "#..", "###"],
    "R": ["##.", "#.#", "##.", "#.#", "#.#"],
    "T": ["###", ".#.", ".#.", ".#.", ".#."],
    "Z": ["###", "..#", ".#.", "#..", "###"],
    "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["##.", "..#", ".#.", "#..", "###"],
    "3": ["##.", "..#", ".#.", "..#", "##."],
    "cross": ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
    "circle": [".###.", "#...#", "#...#", "#...#", ".###."],
    "square": ["#####", "#...#", "#...#", "#...#", "#####"],
    "triangle": ["..#..", ".#.#.", ".#.#.", "#...#", "#####"],
    "plus": ["..#..", "..#..", "#####", "..#..", "..#.."],
    "minus": [".....", ".....", "#####", ".....", "....."],
    "lines": ["#####", ".....", "#####", ".....", "#####"],
    "windows": ["####.", "#..#.", "#.###", "###.#", "..###"],
    "rays": [".....", "..#..", "#.#.#", "#.#.#", "....."],
}
DPAD = ["...###...", "...###...", "...###...", "#########", "####.####", "#########", "...###...", "...###...", "...###..."]


def button(shape: str, *marks: str) -> list[str]:
    """A disc (face button), tab (bumper), trigger, pill (menu) or ring (stick)."""
    mark = [".".join(MINI[m][y] for m in marks) for y in range(5)]
    w = max(len(mark[0]) + (6 if shape == "ring" else 4), 9)
    inset = {"disc": [2, 1, 0, 0, 0, 0, 0, 1, 2], "ring": [2, 1, 0, 0, 0, 0, 0, 1, 2],
             "tab": [None, 2, 0, 0, 0, 0, 0, 1, None], "trigger": [3, 1, 0, 0, 0, 0, 0, 0, 1],
             "pill": [None, 1, 0, 0, 0, 0, 0, 1, None]}[shape]
    grid = [[i is not None and i <= x < w - i for x in range(w)] for i in inset]
    if shape == "ring":
        solid = grid
        grid = [[solid[y][x] and not all(0 <= y + b < 9 and 0 <= x + a < w and solid[y + b][x + a]
                 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))) for x in range(w)] for y in range(9)]
    x0 = (w - len(mark[0])) // 2
    for y, r in enumerate(mark):
        for x, c in enumerate(r):
            if c == "#":
                grid[y + 2][x0 + x] = shape == "ring"
    return ["".join("#" if on else "." for on in r) for r in grid]


#        A, B, X, Y (by where they are: down, right, left, up), LB, RB, LT, RT, L3, R3, Start, Back, D-pad, Levetta
PADS = [
    [button("disc", "A"), button("disc", "B"), button("disc", "X"), button("disc", "Y"),
     button("tab", "L", "B"), button("tab", "R", "B"), button("trigger", "L", "T"), button("trigger", "R", "T"),
     button("ring", "L", "3"), button("ring", "R", "3"), button("disc", "lines"), button("disc", "windows"),
     DPAD, button("ring", "L")],
    [button("disc", "cross"), button("disc", "circle"), button("disc", "square"), button("disc", "triangle"),
     button("tab", "L", "1"), button("tab", "R", "1"), button("trigger", "L", "2"), button("trigger", "R", "2"),
     button("ring", "L", "3"), button("ring", "R", "3"), button("pill", "lines"), button("pill", "rays"),
     DPAD, button("ring", "L")],
    [button("disc", "B"), button("disc", "A"), button("disc", "Y"), button("disc", "X"),
     button("tab", "L"), button("tab", "R"), button("trigger", "Z", "L"), button("trigger", "Z", "R"),
     button("ring", "L", "3"), button("ring", "R", "3"), button("disc", "plus"), button("disc", "minus"),
     DPAD, button("ring", "L")],
]
PAD_GLYPHS = {chr(PAD_CODE + make * 16 + i): rows for make, row in enumerate(PADS) for i, rows in enumerate(row)}


def glyph(ch: str) -> tuple[list[str], str | None]:
    """(rows on the 9-row grid: cap top = row 0, baseline = row 6; cap accent mark)."""
    if ch in ACCENTS:
        base, mark = ACCENTS[ch]
        rows, _ = glyph(base)
        if base.isupper():
            return rows, mark
        rows = list(rows)
        rows[0] = mark
        if base == "i":
            rows[1] = "."
        return rows, None
    g = LOWER.get(ch) or CAPS[ch]
    return g + ["." * len(g[0])] * (9 - len(g)), None


def build(name: str, face: str, chars: list[str], bold: bool, outline: bool) -> None:
    pad = 1 if outline else 0
    cell_h = 1 + 9 + 1 + 2 * pad  # accent row + glyph + shadow/outline
    glyphs = []
    for ch in chars:
        src = ch
        if bold and ch.upper() != ch and (ch.upper() in CAPS or ch.upper() in ACCENTS):
            src = ch.upper()  # the display face is all capitals
        top = 0 if ch in PAD_GLYPHS else 1  # the buttons start on the accents' row
        rows, mark = (PAD_GLYPHS[ch], None) if ch in PAD_GLYPHS else glyph(src)
        extra = 1 if bold else 0
        ink = set()
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                if c == "#":
                    ink.add((x, y + top))
                    if bold:
                        ink.add((x + 1, y + top))
        if mark:
            for x, c in enumerate(mark):
                if c == "#":
                    ink.add((x + extra, 0))
        glyphs.append((ch, len(rows[0]) + extra, ink))
    cols = 16
    cw = max(g[1] for g in glyphs) + 1 + 2 * pad
    nrows = (len(glyphs) + cols - 1) // cols
    img = Image.new("RGBA", (cols * cw, nrows * cell_h), (0, 0, 0, 0))
    dark = (10, 12, 12, 255)
    lines = [
        f'info face="{face}" size={cell_h} bold={int(bold)} italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0',
        f"common lineHeight={cell_h + 1} base={8 + pad} scaleW={img.width} scaleH={img.height} pages=1 packed=0",
        f'page id=0 file="{name}.png"',
        f"chars count={len(glyphs) + 1}",
        f"char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance={5 if bold else 4} page=0 chnl=15",
    ]
    for i, (ch, w, ink) in enumerate(glyphs):
        cx, cy = (i % cols) * cw, (i // cols) * cell_h
        x0, y0 = cx + pad, cy + pad
        if outline:
            for (x, y) in ink:
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        img.putpixel((x0 + x + dx, y0 + y + dy), dark)
                img.putpixel((x0 + x, y0 + y + 1 + (1 if y + 2 < cell_h - pad else 0)), dark)
        else:
            for (x, y) in ink:
                img.putpixel((x0 + x + 1, y0 + y + 1), (8, 10, 10, 210))
        for (x, y) in ink:
            img.putpixel((x0 + x, y0 + y), (255, 255, 255, 255))
        lines.append(f"char id={ord(ch)} x={cx} y={cy} width={cw} height={cell_h} "
                     f"xoffset={-pad} yoffset=0 xadvance={w + 1} page=0 chnl=15")
    img.save(OUT / f"{name}.png")
    (OUT / f"{name}.fnt").write_text("\n".join(lines) + "\n")
    print(f"{name}: {len(glyphs)} glyphs, size {cell_h}")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    chars = list(CAPS) + list(LOWER) + list(ACCENTS)
    build("pixel", "Kintsugi Pixel", chars + list(PAD_GLYPHS), bold=False, outline=False)
    build("display", "Kintsugi Display", chars, bold=False, outline=True)


if __name__ == "__main__":
    main()
