"""Proves a new art/icons/atlas-v4.png against a saved one: every cell the saved icons JSON lists has the same RGBA pixels at the same position, and only new cells hold anything else.
  python tools/models/atlas_diff.py <saved atlas-v4.png> <saved icons-v4.json>
"""
import json
import os
import sys

import numpy as np
from PIL import Image

GAME = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
ICONS = os.path.join(GAME, "art", "icons")
CELL = 64

old = np.array(Image.open(sys.argv[1]).convert("RGBA"))
new = np.array(Image.open(os.path.join(ICONS, "atlas-v4.png")).convert("RGBA"))
old_rows = json.load(open(sys.argv[2], encoding="utf-8"))["icons"]
new_rows = json.load(open(os.path.join(ICONS, "icons-v4.json"), encoding="utf-8"))["icons"]
print("sizes: saved", old.shape[1], "x", old.shape[0], ", now", new.shape[1], "x", new.shape[0])

moved = [k for k, r in old_rows.items() if new_rows.get(k, {}).get("atlas") != r["atlas"]]
print("rows that moved or vanished in the JSON:", moved)

differ = []
for k, r in old_rows.items():
    a = r["atlas"]
    if not np.array_equal(old[a["y"] : a["y"] + CELL, a["x"] : a["x"] + CELL], new[a["y"] : a["y"] + CELL, a["x"] : a["x"] + CELL]):
        differ.append(k)
print(f"saved cells: {len(old_rows)}, pixel-identical at the same position: {len(old_rows) - len(differ)}, differ: {differ}")

added = {k: r["atlas"] for k, r in new_rows.items() if k not in old_rows}
print("new cells:", len(added))
mask = np.zeros(new.shape[:2], dtype=bool)
for a in added.values():
    mask[a["y"] : a["y"] + CELL, a["x"] : a["x"] + CELL] = True
overlap = [k for k, a in added.items() if any((r["atlas"]["x"], r["atlas"]["y"]) == (a["x"], a["y"]) for r in old_rows.values())]
print("new cells on top of a saved cell:", overlap)

# Everything outside the new cells: the old file's pixels, padded with nothing.
padded = np.zeros_like(new)
padded[: old.shape[0], : old.shape[1]] = old
outside = np.any(padded != new, axis=2) & ~mask
print("pixels outside the new cells that differ from the saved file:", int(outside.sum()))
empty = [k for k, a in added.items() if new[a["y"] : a["y"] + CELL, a["x"] : a["x"] + CELL, 3].max() == 0]
print("new cells with nothing in them:", empty)
stray = (new[..., 3] > 0) & ~mask & ~(padded[..., 3] > 0)
print("stray pixels below or beside the cells:", int(stray.sum()))
