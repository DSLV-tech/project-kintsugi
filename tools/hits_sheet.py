# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14"]
# ///
"""Lays out the blows tests/hits_capture.tscn saved: per blow the impact and the
knockback a few frames on, labelled.  uv run tools/hits_sheet.py <dir> <out_prefix>
Writes <out_prefix>_nemici.png (minor foes) and <out_prefix>_boss.png."""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

NAMES = {
    "Crawler": "Rigetto", "Crawler(R)": "Rigetto corazzato", "Drone": "Drone",
    "Hound": "Cane da traccia", "WardCat(feral)": "Gatto dal firmware rotto",
    "Washer": "Lavandaio", "Custode": "Custode", "Gorilla": "Gorilla Kintsugi",
    "Cantore": "Centralino / Cantore", "LavandaioCapo": "Capo dei Lavandai",
    "Archivista": "Archivista del Consenso", "UltimoModello": "Ultimo modello", "Moretti": "Ettore Moretti",
    "ModelloUno": "Androide Modello 1",
    "Valli": "Valli, Soggetto Zero", "EcoZero": "Eco-0",
}
KINDS = {
    "contact": "contatto", "Bolt": "dardo", "Glob": "palla d'acido", "Puddle": "pozza d'acido",
    "SWOOP": "picchiata", "SLAM": "schianto", "Shockwave": "onda d'urto", "LEAP": "salto",
    "WALK": "contatto", "Column": "colonna di corrente", "Mouth": "bocca del coro",
    "SPRAY": "getto", "AcidWave": "onda d'acido", "CONE": "cono rosso", "STAMP": "timbro",
    "BAR": "barra", "PUNCH": "pugno", "DASH": "scatto", "COUNTER": "contrattacco",
    "ResinGlob": "resina", "LUNGE": "affondo", "SWEEP": "spazzata",
    "Drop": "goccia di resina", "punch": "il tuo colpo, ripetuto",
}
MINOR = {"Crawler", "Crawler(R)", "Drone", "Hound", "WardCat(feral)", "Washer"}

src, out = Path(sys.argv[1]), sys.argv[2]
blows = sorted({f.name.rsplit("__", 1)[0] for f in src.glob("*__a.png")})
first = Image.open(src / f"{blows[0]}__a.png")
w, h = first.width // 2, first.height // 2
label, per_row = 16, 2
for part, keep in (("nemici", True), ("boss", False)):
    mine = [b for b in blows if (b.split("__")[1] in MINOR) == keep]
    rows = (len(mine) + per_row - 1) // per_row
    sheet = Image.new("RGB", (per_row * 2 * w + (per_row - 1) * 8, rows * (h + label)), (12, 12, 14))
    d = ImageDraw.Draw(sheet)
    for i, b in enumerate(mine):
        _, who, kind, snd = b.split("__")
        x, y = i % per_row * (2 * w + 8), i // per_row * (h + label)
        for j, s in enumerate("ab"):
            im = Image.open(src / f"{b}__{s}.png").convert("RGB").resize((w, h), Image.NEAREST)
            sheet.paste(im, (x + j * w, y + label))
        text = f"{NAMES.get(who, who)}: {KINDS.get(kind, kind)}"
        if snd:
            text += f"   [suoni: {snd.replace('+', ', ')}]"
        d.text((x + 3, y + 2), text, fill=(235, 200, 90))
    sheet.save(f"{out}_{part}.png")
    print(f"{out}_{part}.png", len(mine))
