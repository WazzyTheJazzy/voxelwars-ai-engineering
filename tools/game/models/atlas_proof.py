"""Labelled proof sheet for art/icons/atlas-v4.png: every cell at 2x on mid grey, its key under it, the v3 cell beside it for
comparison, with cells that stayed as they were marked. A key v3 never had shows its old pixel icon there, if it has one.
Run after make_atlas.py: python tools/models/atlas_proof.py"""
import json
import os

from PIL import Image, ImageDraw, ImageFont

GAME = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
ICONS = os.path.join(GAME, "art", "icons")
meta = json.load(open(os.path.join(ICONS, "icons-v4.json"), encoding="utf-8"))
v4 = Image.open(os.path.join(ICONS, "atlas-v4.png")).convert("RGBA")
v3 = Image.open(os.path.join(ICONS, "atlas-v3.png")).convert("RGBA")
try:
    font = ImageFont.truetype("arial.ttf", 11)
except OSError:
    font = ImageFont.load_default()
BG, TEXT, KEPT = (92, 92, 96, 255), (255, 255, 255, 255), (255, 214, 120, 255)
COLS = 11
CW, CH = 176, 150
keys = list(meta["icons"])
rows = (len(keys) + COLS - 1) // COLS
sheet = Image.new("RGBA", (COLS * CW, rows * CH), BG)
d = ImageDraw.Draw(sheet)
for i, key in enumerate(keys):
    r = meta["icons"][key]
    a = r["atlas"]
    box = (a["x"], a["y"], a["x"] + a["w"], a["y"] + a["h"])
    x, y = (i % COLS) * CW, (i // COLS) * CH
    new = v4.crop(box).resize((128, 128), Image.LANCZOS)
    pixel = os.path.join(ICONS, "items", key + ".png")
    if a["y"] >= 448 and a["x"] >= 704 or a["y"] >= 512:
        old = (Image.open(pixel).convert("RGBA") if os.path.exists(pixel) else Image.new("RGBA", (32, 32))).resize((32, 32), Image.NEAREST)
    else:
        old = v3.crop(box).resize((32, 32), Image.NEAREST)
    sheet.alpha_composite(new, (x + 6, y + 2))
    kept = r["source"].startswith("kept")
    if not kept:
        sheet.alpha_composite(old, (x + 136, y + 4))
    d.text((x + 6, y + 132), key + ("  (kept)" if kept else ""), fill=KEPT if kept else TEXT, font=font)
sheet.save(os.path.join(ICONS, "atlas-v4-proof.png"))
print("wrote atlas-v4-proof.png", sheet.size)
