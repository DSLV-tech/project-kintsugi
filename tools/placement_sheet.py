# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14"]
# ///
"""Labels the crops tests/placement_check.tscn saved (one per enemy at its spawn)
and lays them out in one sheet.  uv run tools/placement_sheet.py <dir> <out.png>"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

src, out = Path(sys.argv[1]), Path(sys.argv[2])
files = sorted(src.glob("*__*.png"))
w, h = Image.open(files[0]).size
cols, label = 6, 14
sheet = Image.new("RGB", (cols * w, ((len(files) + cols - 1) // cols) * (h + label)), (12, 12, 14))
d = ImageDraw.Draw(sheet)
for i, f in enumerate(files):
    room, _, name = f.stem.split("__")
    x, y = i % cols * w, i // cols * (h + label)
    sheet.paste(Image.open(f).convert("RGB"), (x, y + label))
    d.text((x + 3, y + 1), f"{room}  {name}", fill=(235, 200, 90))
    d.rectangle([x, y, x + w - 1, y + h + label - 1], outline=(40, 40, 46))
sheet.save(out)
print(out, len(files))
