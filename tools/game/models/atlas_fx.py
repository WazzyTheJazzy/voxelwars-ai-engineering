"""atlas-v7: atlas-v6 byte for byte plus 21 Cos_<id> cells for the Slice 11 effect rows (Release 2 Slice 12, decision 10
"Atlas-v7 cells" and Build Order step 2 of reports/v1/roblox-architect-slice12-loot.md). Pure Python (numpy and Pillow),
no Blender. make_atlas.py runs it when started by plain Python with one of the flags below:

  python tools/models/make_atlas.py --fx      writes art/icons/atlas-v7.png and icons-v7.json, then the contact sheet,
                                              then runs --check
  python tools/models/make_atlas.py --check   proves the written files (read only)
  python tools/models/make_atlas.py --sheet   rebuilds only the contact sheet from the written atlas-v7.png

Inputs (read only; atlas-v6.png and icons-v6.json are never written):
  art/icons/atlas-v6.png, icons-v6.json        the start. Its RGBA pixel sha1 must be uploaded-wear.json IconAtlasV6's
                                               (the uploaded atlas), and every target cell must be empty (alpha 0) in it
  src-mirror/.../Shared/MetaConfig.luau        the SLICE11_FX block: the 21 effect rows in Cosmetics.List order
  world/43f_file_fx.luau                       the 21 templates: each emitter's texture, first colour, flipbook and Card
  art/kit/fx/uploaded-fx.json                  the approved look-B textures: each file's sha1 must be its record's
                                               (and 43f's texture ids the records' ids)

The cells (the contract luau-scripter writes IconRects.FX_CELLS against): the 21 keys in Cosmetics.List order at
x = 768..960 on y = 704 (keys 1-4), x = 0..960 on y = 768 (keys 5-20) and x = 0 on y = 832 (key 21), 64 x 64 each.

A cell is drawn only from its own template, on a transparent ground like every atlas-v6 cell (the UI's dark icon well
is the plate it sits on):
  DropTrail                  the left 128 x 128 of the trail texture (CosFx.CardImage's region), box-filtered to 64
  KillFx, Aura, WinFx        the Card emitter's frame 0 in that emitter's first colour (CosFx.CardImage's picture),
                             composed with more frames and emitters of the same template where frame 0 alone collides
                             with another card or does not read at 64 px (bug R2-S12-CARDS). Every layer names one of the
                             template's emitters by its attachment name and takes that emitter's texture and colour;
                             the tool refuses a layer that is not in the template, and a composed cell that leaves out
                             the Card emitter's frame 0.
Drawn at 4x in premultiplied float, box-filtered to 64 px, RGB zeroed where alpha rounds to 0. No randomness.

The freeze: once the Game Master records art/kit/fx/uploaded-fx.json IconAtlasV7 { id, sha1 = RGBA pixel sha1 }, a
--fx run whose pixels differ stops (exit 2), and one whose pixels match writes no atlas (only the sheet).

Exit codes: 0 done / PASS, 1 a check failed, 2 a stop before writing (a contract gap: a target cell not empty in v6, a
row or template not as expected, a texture not the uploaded one, the freeze), 3 an unexpected error. Writes are staged
as .part files and replaced only after every check passed: icons-v7.json first, atlas-v7.png last.
"""
from __future__ import annotations

import hashlib
import html
import json
import math
import os
import re
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
ICONS = os.path.join(GAME, "art", "icons")
FX_DIR = os.path.join(GAME, "art", "kit", "fx")
V6_PNG = os.path.join(ICONS, "atlas-v6.png")
V6_JSON = os.path.join(ICONS, "icons-v6.json")
V7_NAME, V7_JSON_NAME = "atlas-v7.png", "icons-v7.json"
V7_PNG = os.path.join(ICONS, V7_NAME)
V7_JSON = os.path.join(ICONS, V7_JSON_NAME)
UPLOADED_FX = os.path.join(FX_DIR, "uploaded-fx.json")
UPLOADED_WEAR = os.path.join(GAME, "art", "kit", "wear", "uploaded-wear.json")
META = os.path.join(GAME, "src-mirror", "ReplicatedStorage", "Shared", "MetaConfig.luau")
CHUNK = os.path.join(GAME, "world", "43f_file_fx.luau")
SHEET_DIR = os.path.join(GAME, "reports", "v1", "wardrobe-art", "s12-atlas-v7")

CELL = 64
SS = 4  # drawn at 4x, box-filtered down (atlas-v4..v6's rule)
TRAIL_PIXELS = 128  # Theme.Fx.Cos.Card.TrailPixels: a trail card is the texture's left 128 x 128
GRIDS = {"Grid4x4": 4, "Grid2x2": 2, "None": 1}
TEMPLATE_PREFIX = "Fx_"  # Theme.Fx.Cos.TemplatePrefix
CARD_SLOTS = ("KillFx", "Aura", "WinFx")

# The contract: the SLICE11_FX rows in Cosmetics.List order. The tool stops if MetaConfig says otherwise.
CONTRACT = [
    "Trail_Bubbles", "Trail_Snow", "Trail_Petals", "Trail_Starlight", "Trail_Storm",
    "KillFx_Poof", "KillFx_Confetti", "KillFx_Leaves", "KillFx_Pumpkin", "KillFx_Thunder", "KillFx_Star",
    "Aura_Fireflies", "Aura_Leaves", "Aura_Frost", "Aura_Ember", "Aura_Void",
    "WinFx_Confetti", "WinFx_Fireworks", "WinFx_Gold", "WinFx_Beam", "WinFx_Starfall",
]
CELLS = [(768 + 64 * i, 704) for i in range(4)] + [(64 * i, 768) for i in range(16)] + [(0, 832)]

# Distinctness gate: the mean absolute difference of two cells' RGBA bytes (0-255 scale, straight alpha, RGB 0 under
# alpha 0), between every two of the 21 and between each of the 21 and every atlas-v6 Cos_ cell. The two collisions
# this fixes scored 0.00. The floor sits above two "same picture" references the check measures every run: one puff
# frame in two mild tints (today's Poof and Pumpkin Pop cards, 16.96) and one cell against itself moved 2 px (Fireflies,
# 17.40). It is a guard against copies, nudges and mild retints, not a measure of taste: the contact sheet is the eye
# check. (atlas-v6 itself ships the Eyes cells at 0.28 apart; the gate judges only the 21 new cells.)
MIN_MAD = 20.0
# The same on the icon well (each cell over WELL, RGB only): what a player sees on the Locker card. Floor: above the
# 2-px nudge on the well (11.30).
MIN_MAD_WELL = 12.0
WELL = (0x0F, 0x2A, 0x3A)  # Theme Pill #0F2A3A: the Locker card's icon well (sampled #122D3E in the Slice 11 stills)

SLOT_NAMES = {"DropTrail": "Drop Trail", "KillFx": "Kill Effect", "Aura": "Aura", "WinFx": "Win Effect"}
RARITY_COLOURS = {"Common": "#B8B8B8", "Uncommon": "#7FDC6A", "Rare": "#5AA9FF", "Epic": "#C07BFF",
                  "Legendary": "#FFB02E", "Mythic": "#FF5A8A"}  # Meta.Rarities
# The cards bug R2-S12-CARDS names (two pairs collide, two read weakly), shown before and after on the sheet.
BUG_CARDS = ["KillFx_Confetti", "WinFx_Confetti", "KillFx_Leaves", "Aura_Leaves", "Aura_Fireflies", "KillFx_Poof"]


class Stop(Exception):
    """A contract gap or a freeze: nothing is written (exit 2)."""


# ─── inputs ───────────────────────────────────────────────────────────────────

def sha1_file(path):
    with open(path, "rb") as f:
        return hashlib.sha1(f.read()).hexdigest()


def pixel_sha(rgba):
    return hashlib.sha1(np.ascontiguousarray(rgba, dtype=np.uint8).tobytes()).hexdigest()


def load_rgba(path):
    with Image.open(path) as im:
        if im.mode != "RGBA":
            raise Stop("%s is %s, not RGBA" % (path, im.mode))
        return np.array(im)


def read_rows():
    """The SLICE11_FX rows from MetaConfig, in order: [{Id, Slot, Name, Rarity, Set}]."""
    text = open(META, encoding="utf-8").read()
    start = text.index("local SLICE11_FX")
    block = text[start:text.index("\n\t\t}\n", start)]
    rows = []
    for m in re.finditer(r'effectRow\("(\w+)", "(\w+)", "([^"]+)", "(\w+)"(?:, "(\w+)")?\)', block):
        rows.append({"Id": m.group(1), "Slot": m.group(2), "Name": m.group(3), "Rarity": m.group(4), "Set": m.group(5)})
    ids = [r["Id"] for r in rows]
    if ids != CONTRACT:
        raise Stop("MetaConfig SLICE11_FX is not the contract's 21 rows in order: %s" % ids)
    return rows


def _words(text):
    return dict(w.split("=", 1) for w in text.split())


def read_templates():
    """world/43f's templates by Key: {slot, emitters: {attachment name: {tex, colour, book, card}}, trail, beam}, and
    its texture ids."""
    text = open(CHUNK, encoding="utf-8").read()
    ids = {k: int(v) for k, v in re.findall(r"^\t(\w+) = (\d+),$", text[text.index("local IDS = {"):text.index("}", text.index("local IDS = {"))], re.M)}
    body = text[text.index("local TEMPLATES = {"):text.index('-- "a=b c=d')]
    out, cur, holder = {}, None, None
    for line in body.split("\n"):
        m = re.search(r'H = "([^"]+)"', line)
        if m:
            h = _words(m.group(1))
            cur = {"slot": h["Slot"], "emitters": {}, "trail": None, "beam": None}
            out[h["Key"]] = cur
            holder = None
            continue
        if cur is None:
            continue
        m = re.search(r'^\t+"(N=[^"]+)",?$', line)
        if m:
            holder = _words(m.group(1).split("|")[0])["N"]
            continue
        m = re.search(r'^\t+"(T=[^"]+)",?$', line)
        if m:
            before, _, after = m.group(1).partition("|")
            f, attrs = _words(before), _words(after)
            col = f.get("Color", "#FFFFFF")
            if not col.startswith("#"):
                col = col.split(",")[0].split(":")[1]  # a sequence: its first keypoint (CosFx.CardImage's Keypoints[1])
            name = holder
            if name in cur["emitters"]:  # an item template's second emitter on one attachment (none in a row's)
                name = "%s/%s" % (holder, f["T"])
                cur["shared"] = True
            cur["emitters"][name] = {"tex": f["T"], "colour": col, "book": f.get("Book", "Grid4x4"),
                                       "card": attrs.get("Card") == "true"}
            continue
        m = re.search(r'(Trail|Beam) = "T=(\w+)', line)
        if m:
            cur[m.group(1).lower()] = m.group(2)
    return out, ids


def read_textures(tex_ids):
    """The approved look-B textures by key, each checked against its uploaded record (file sha1 and id)."""
    up = json.load(open(UPLOADED_FX, encoding="utf-8"))
    out = {}
    for key, rec in up["textures"].items():
        path = os.path.join(FX_DIR, rec["file"])
        got = sha1_file(path)
        if got != rec["fileSha1"]:
            raise Stop("%s is not the uploaded file (sha1 %s, record %s)" % (path, got, rec["fileSha1"]))
        if key in tex_ids and tex_ids[key] != rec["id"]:
            raise Stop("43f's id for %s (%s) is not uploaded-fx.json's (%s)" % (key, tex_ids[key], rec["id"]))
        out[key] = {"path": path, "rel": "art/kit/fx/" + rec["file"], "id": rec["id"]}
    return out


def v6_record():
    """uploaded-wear.json's IconAtlasV6 (or its newest retired entry): the uploaded v6's pixel sha1."""
    up = json.load(open(UPLOADED_WEAR, encoding="utf-8"))
    top = up.get("IconAtlasV6")
    if top is None:
        hist = (up.get("retired") or {}).get("IconAtlasV6") or []
        top = hist[-1] if hist else None
    if not top or not top.get("sha1"):
        raise Stop("uploaded-wear.json has no IconAtlasV6 sha1: the uploaded atlas-v6 cannot be named")
    return top


def v7_freeze():
    up = json.load(open(UPLOADED_FX, encoding="utf-8"))
    top = up.get("IconAtlasV7")
    if top is not None and not (isinstance(top, dict) and top.get("sha1")):
        raise Stop("uploaded-fx.json IconAtlasV7 has no sha1: the freeze cannot be verified")
    return top


# ─── drawing ──────────────────────────────────────────────────────────────────

class Kit:
    """One run's inputs: rows, templates, textures (decoded once)."""

    def __init__(self):
        self.rows = read_rows()
        self.templates, tex_ids = read_templates()
        self.textures = read_textures(tex_ids)
        self._img = {}
        for r in self.rows:
            t = self.templates.get(TEMPLATE_PREFIX + r["Id"])
            if t is None or t["slot"] != r["Slot"]:
                raise Stop("no %s template with slot %s in 43f" % (TEMPLATE_PREFIX + r["Id"], r["Slot"]))
            if t.get("shared"):
                raise Stop("%s has two emitters on one attachment: a layer could not name one" % r["Id"])
            if r["Slot"] == "DropTrail":
                if not t["trail"] or t["trail"] not in self.textures:
                    raise Stop("%s has no uploaded trail texture" % r["Id"])
            elif sum(e["card"] for e in t["emitters"].values()) != 1:
                raise Stop("%s has not exactly one Card emitter" % r["Id"])

    def template(self, rid):
        return self.templates[TEMPLATE_PREFIX + rid]

    def image(self, key):
        if key not in self.textures:
            raise Stop("texture %s is not an uploaded look-B texture" % key)
        if key not in self._img:
            self._img[key] = load_rgba(self.textures[key]["path"]).astype(np.float32) / 255
        return self._img[key]

    def card_emitter(self, rid):
        return next(n for n, e in self.template(rid)["emitters"].items() if e["card"])

    def frame(self, rid, emitter, index):
        """One flipbook frame of a template emitter, in the emitter's first colour (straight RGBA float)."""
        t = self.template(rid)
        if emitter == "Beam":
            if not t["beam"]:
                raise Stop("%s has no beam" % rid)
            return self.image(t["beam"]).copy()
        if emitter not in t["emitters"]:
            raise Stop("%s has no emitter %s" % (rid, emitter))
        e = t["emitters"][emitter]
        img = self.image(e["tex"])
        n = GRIDS[e["book"]]
        if not 0 <= index < n * n:
            raise Stop("%s %s has no frame %d" % (rid, emitter, index))
        h, w = img.shape[0] // n, img.shape[1] // n
        r, c = divmod(index, n)
        out = img[r * h:(r + 1) * h, c * w:(c + 1) * w].copy()
        out[..., :3] *= np.array(hex_rgb(e["colour"]), dtype=np.float32) / 255
        return out


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def L(em, fr, x, y, s, r=0.0, a=1.0, sq=1.0, fl=False):
    """A layer: emitter (attachment name, or "Beam"), frame, centre x and y and size (the frame's longer side) in
    64-px cell units, rotation (degrees, counter-clockwise), opacity, vertical squash, mirrored."""
    return {"em": em, "fr": fr, "x": x, "y": y, "s": s, "r": r, "a": a, "sq": sq, "fl": fl}


def place(canvas, src, lay):
    pre = src.copy()
    if lay["fl"]:
        pre = pre[:, ::-1]
    pre[..., :3] *= pre[..., 3:4]
    pre *= lay["a"]
    h, w = pre.shape[:2]
    scale = lay["s"] * SS / max(w, h)
    tw, th = max(1, round(w * scale)), max(1, round(h * scale * lay["sq"]))
    chans = [Image.fromarray(np.ascontiguousarray(pre[..., k]), "F").resize((tw, th), Image.LANCZOS) for k in range(4)]
    if lay["r"]:
        chans = [c.rotate(lay["r"], resample=Image.BICUBIC, expand=True) for c in chans]
    arr = np.stack([np.asarray(c, dtype=np.float32) for c in chans], -1)
    arr = np.clip(arr, 0, 1)
    arr[..., :3] = np.minimum(arr[..., :3], arr[..., 3:4])
    H, W = arr.shape[:2]
    x0, y0 = int(round(lay["x"] * SS - W / 2)), int(round(lay["y"] * SS - H / 2))
    size = canvas.shape[0]
    cx0, cy0, cx1, cy1 = max(0, x0), max(0, y0), min(size, x0 + W), min(size, y0 + H)
    if cx1 <= cx0 or cy1 <= cy0:
        return
    part = arr[cy0 - y0:cy1 - y0, cx0 - x0:cx1 - x0]
    dst = canvas[cy0:cy1, cx0:cx1]
    canvas[cy0:cy1, cx0:cx1] = part + dst * (1 - part[..., 3:4])


def finish(pre, size=CELL):
    """Premultiplied float (size*k square) -> box-filtered straight uint8 RGBA, RGB 0 under alpha 0."""
    k = pre.shape[0] // size
    small = pre.reshape(size, k, size, k, 4).mean(axis=(1, 3))
    a = small[..., 3:4]
    rgb = np.where(a > 0, small[..., :3] / np.maximum(a, 1e-8), 0)
    out = np.concatenate([np.clip(rgb, 0, 1), np.clip(a, 0, 1)], -1)
    out = np.round(out * 255).astype(np.uint8)
    out[out[..., 3] == 0, :3] = 0
    return out


# ─── the recipes (bug R2-S12-CARDS: each cell reads as its own effect) ────────

def _ring(cx, cy, n, rad, sq=1.0, start=-90.0):
    for i in range(n):
        t = math.radians(start + 360.0 * i / n)
        yield i, cx + rad * math.cos(t), cy + rad * math.sin(t) * sq, math.degrees(t)


def r_poof():
    """A cloud of puffs bursting from one spot, a ground ring and sparks (Ring_1, Puff_2, Spark_3, all white)."""
    lay = [L("Ring_1", 4, 32, 50, 62, sq=0.32, a=0.8)]
    for f, x, y, s in ((2, 11, 31, 15), (1, 53, 27, 14), (1, 21, 40, 30), (2, 44, 40, 30), (3, 32, 44, 28), (0, 32, 27, 34)):
        lay.append(L("Puff_2", f, x, y, s))
    for f, x, y, s, r in ((5, 9, 12, 14, 0), (6, 55, 9, 13, 20), (4, 56, 47, 10, 10), (7, 7, 50, 9, 0), (5, 33, 7, 10, 30)):
        lay.append(L("Spark_3", f, x, y, s, r))
    return lay


def r_confetti_pop():
    """Pop: one burst. Pieces in the three emitters' colours fly out at uneven reach from a white flash (Confetti_2-4,
    Spark_5)."""
    lay = []
    ems = ["Confetti_2", "Confetti_3", "Confetti_4"]
    outer = [0, 13, 6, 1, 14, 9, 2, 15, 7]
    reach = [25, 20, 27, 22, 26, 19, 25, 21, 27]
    for i, _x, _y, ang in _ring(32, 33, 9, 1, start=-80):
        t = math.radians(ang)
        lay.append(L(ems[i % 3], outer[i], 32 + reach[i] * math.cos(t), 33 + reach[i] * math.sin(t),
                     15 if reach[i] > 23 else 12, r=-ang + (i % 2) * 35))
    lay.append(L("Spark_5", 5, 32, 33, 24))
    return lay


def r_confetti_shower():
    """Shower: a wide fall of pieces from the top edge down onto a ring (Confetti_1-3, Ring_4)."""
    lay = [L("Ring_4", 4, 32, 57, 58, sq=0.3, a=0.7)]
    ems = ["Confetti_1", "Confetti_2", "Confetti_3"]
    spots = [(8, 5, 0, 15), (24, 3, 13, 40), (41, 6, 6, -20), (57, 4, 2, 35),
             (15, 19, 9, -30), (33, 18, 1, 10), (50, 20, 14, -45), (6, 33, 7, 60),
             (24, 33, 12, -10), (42, 34, 3, 25), (58, 36, 10, -60), (14, 47, 15, 30),
             (33, 48, 5, -35), (51, 49, 0, 5)]
    for i, (x, y, f, r) in enumerate(spots):
        lay.append(L(ems[(i + i // 4) % 3], f, x, y, 13, r=r))
    return lay


def r_leaf_pile():
    """Pile: a heap of leaves in the two emitters' colours on a dust puff, two leaves tossed off (Leaf_2/3, Puff_4,
    Ring_1)."""
    lay = [L("Ring_1", 4, 32, 54, 62, sq=0.3, a=0.6), L("Puff_4", 1, 32, 52, 50, sq=0.45, a=0.75)]
    heap = [(13, 50, 0, -10), (27, 51, 15, 8), (41, 51, 8, -6), (54, 50, 1, 12),
            (20, 43, 7, 14), (34, 43, 0, -12), (47, 43, 14, 6),
            (26, 35, 9, -16), (40, 35, 0, 10), (33, 28, 0, 4)]
    for i, (x, y, f, r) in enumerate(heap):
        lay.append(L("Leaf_2" if i % 2 == 0 else "Leaf_3", f, x, y, 20, r=r))
    lay.append(L("Leaf_3", 5, 11, 22, 14, r=30))
    lay.append(L("Leaf_2", 2, 53, 18, 14, r=-20))
    return lay


def r_pumpkin_pop():
    """An orange puff burst crowned by the green leaves, gold sparks around (Puff_2, Leaf_4, Spark_3, Ring_1)."""
    lay = [L("Ring_1", 4, 32, 52, 62, sq=0.32, a=0.85)]
    for f, x, y, s in ((1, 20, 38, 30), (2, 44, 38, 30), (3, 32, 42, 30), (0, 32, 33, 34)):
        lay.append(L("Puff_2", f, x, y, s))
    lay.append(L("Leaf_4", 12, 30, 15, 18, r=10))
    lay.append(L("Leaf_4", 14, 40, 17, 15, r=-30))
    for f, x, y, s, r in ((5, 9, 18, 14, 0), (6, 55, 22, 15, 15), (4, 50, 6, 10, 0), (7, 10, 52, 10, 0), (5, 56, 52, 9, 20)):
        lay.append(L("Spark_3", f, x, y, s, r))
    return lay


def r_thunder():
    """The bolt striking a ring of storm dust with sparks (Bolt_1 frame 0, Ring_2, Puff_4, Spark_3)."""
    return [L("Puff_4", 1, 32, 54, 52, sq=0.45, a=0.85), L("Ring_2", 4, 32, 54, 62, sq=0.32, a=0.9),
            L("Bolt_1", 0, 32, 28, 60), L("Spark_3", 5, 16, 50, 13), L("Spark_3", 6, 49, 48, 15, r=20),
            L("Spark_3", 4, 9, 40, 9), L("Spark_3", 4, 57, 38, 9, r=15)]


def r_starburst():
    """One big gold star bursting into small stars inside a gold ring wave (Star_3 frame 0, Ring_2, Spark_4)."""
    lay = [L("Ring_2", 8, 32, 32, 64, a=0.75)]
    reach = [25, 21, 26, 20, 25, 22, 26]
    for i, _x, _y, ang in _ring(32, 32, 7, 1, start=-90):
        t = math.radians(ang)
        lay.append(L("Star_3", (3, 7, 10, 13)[i % 4], 32 + reach[i] * math.cos(t), 32 + reach[i] * math.sin(t),
                     12 if reach[i] > 23 else 9, r=ang))
    for i, x, y, _ang in _ring(32, 32, 4, 17, start=-45):
        lay.append(L("Spark_4", 5, x, y, 9))
    lay.append(L("Star_3", 0, 32, 32, 26))
    return lay


def r_fireflies():
    """Several glows floating over a faint ring (Mote_2 frames 0-6, AuraRing_1 at its rest transparency)."""
    lay = [L("AuraRing_1", 0, 32, 52, 62, sq=0.3, a=0.6)]
    for f, x, y, s in ((2, 12, 34, 20), (5, 53, 40, 19), (3, 46, 13, 21), (6, 17, 10, 16), (4, 57, 25, 15),
                       (1, 7, 52, 13), (3, 31, 50, 15), (0, 31, 27, 26)):
        lay.append(L("Mote_2", f, x, y, s))
    return lay


def r_leaf_swirl():
    """Leaves rising in a spiral round a ring (Leaf_2 frames along the spiral, AuraRing_1 in #C9862E)."""
    lay = [L("AuraRing_1", 0, 32, 53, 62, sq=0.3, a=0.85)]

    def at(t):  # the spiral: 1.6 turns rising from the ring, narrowing, seen a little from above
        th = math.radians(90 + 576 * t)
        rad = 26 - 14 * t
        return 32 + rad * math.cos(th), 50 - 40 * t + rad * math.sin(th) * 0.3, math.sin(th)

    n = 11
    pts = []
    for i in range(n):
        t = i / (n - 1)
        x, y, depth = at(t)
        x2, y2, _ = at(min(1.0, t + 0.02))
        x1, y1, _ = at(max(0.0, t - 0.02))
        heading = math.degrees(math.atan2(-(y2 - y1), x2 - x1))  # along the path, counter-clockwise from +x
        pts.append((depth, i, x, y, heading))
    for depth, i, x, y, heading in sorted(pts):
        frame = 0 if i == 0 else (0, 1, 15, 14, 8, 9, 7, 0, 1, 15, 14)[i]
        s = (20 - 8 * i / (n - 1)) * (1.0 if depth >= 0 else 0.8)
        lay.append(L("Leaf_2", frame, x, y, s, r=heading, a=1.0 if depth >= 0 else 0.7))
    return lay


def r_frost():
    """Frame 0 of the Card emitter as it is: the snowflake (Snow_2)."""
    return [L("Snow_2", 0, 32, 32, 64)]


def r_hearth():
    """The ring (frame 0, as today's card) with embers rising inside it (Spark_2 in #FFB347)."""
    lay = [L("AuraRing_1", 0, 32, 32, 64)]
    for f, x, y, s in ((5, 26, 40, 12), (6, 38, 33, 13), (4, 30, 22, 10), (7, 41, 46, 9), (5, 22, 28, 8)):
        lay.append(L("Spark_2", f, x, y, s))
    return lay


def r_void():
    """The ring (frame 0, as today's card) with its pale stars inside (Star_2 in #E8DCFF)."""
    lay = [L("AuraRing_1", 0, 32, 32, 64)]
    for f, x, y, s, r in ((0, 27, 26, 13, 10), (5, 40, 37, 11, -15), (10, 24, 41, 9, 30), (2, 40, 22, 8, 0)):
        lay.append(L("Star_2", f, x, y, s, r))
    return lay


def r_fireworks():
    """Three bursts in the three burst emitters' colours over their rising sparks (Spark_1-6)."""
    lay = []
    for x, y0, y1 in ((12, 62, 34), (52, 62, 36)):
        for k in range(4):
            t = k / 3
            lay.append(L("Spark_1", 3, x, y0 + (y1 - y0) * t, 5 + 3 * t, a=0.45 + 0.55 * t))
    for em, cx, cy, rad in (("Spark_4", 16, 16, 12), ("Spark_5", 48, 18, 12), ("Spark_6", 32, 46, 10)):
        for i, x, y, _ang in _ring(cx, cy, 10, rad, start=-90):
            lay.append(L(em, 5, x, y, 7))
        lay.append(L(em, 0, cx, cy, 11))
    return lay


def r_gold_rush():
    """A fountain of spinning coins over a gold ring, gold sparks (Coin_1 frames 0-15, Ring_3, Spark_2)."""
    lay = [L("Ring_3", 4, 32, 55, 62, sq=0.3, a=0.85)]
    for f, x, y, s in ((3, 12, 11, 15), (6, 30, 6, 15), (13, 51, 12, 15), (2, 7, 30, 15), (14, 57, 31, 15),
                       (9, 20, 24, 17), (10, 44, 23, 17), (5, 18, 44, 18), (15, 46, 44, 18), (0, 32, 38, 22)):
        lay.append(L("Coin_1", f, x, y, s))
    for x, y, s in ((32, 20, 11), (8, 52, 9), (57, 51, 9)):
        lay.append(L("Spark_2", 5, x, y, s))
    return lay


def r_beam():
    """The light beam rising from its ring, the white stars (Card frame 0) and gold sparks round its top (Beam, Ring_1,
    Star_3, Spark_2)."""
    return [L("Ring_1", 4, 32, 55, 56, sq=0.32, a=0.9), L("Beam", 0, 32, 27, 58, r=90, sq=1.5, a=0.85),
            L("Beam", 0, 32, 27, 58, r=90, sq=0.7), L("Ring_1", 3, 32, 55, 36, sq=0.32),
            L("Spark_2", 5, 15, 48, 11), L("Spark_2", 6, 50, 42, 11), L("Spark_2", 4, 13, 31, 8),
            L("Star_3", 0, 13, 13, 15, r=10), L("Star_3", 6, 51, 9, 13, r=-15), L("Star_3", 11, 52, 26, 10)]


def r_starfall():
    """The crown of stars (frame 0, smaller and high) with gold stars falling from it (StarRing_1, Star_2,
    Spark_3)."""
    lay = [L("StarRing_1", 0, 32, 21, 42)]
    for f, x, y, s, r in ((0, 15, 51, 12, 10), (6, 32, 58, 12, -20), (11, 49, 50, 12, 25), (3, 24, 44, 8, 0),
                          (9, 41, 43, 8, 15)):
        lay.append(L("Star_2", f, x, y, s, r))
    for x, y in ((8, 40), (56, 39), (32, 47)):
        lay.append(L("Spark_3", 4, x, y, 7))
    return lay


RECIPES = {
    "KillFx_Poof": r_poof, "KillFx_Confetti": r_confetti_pop, "KillFx_Leaves": r_leaf_pile,
    "KillFx_Pumpkin": r_pumpkin_pop, "KillFx_Thunder": r_thunder, "KillFx_Star": r_starburst,
    "Aura_Fireflies": r_fireflies, "Aura_Leaves": r_leaf_swirl, "Aura_Frost": r_frost, "Aura_Ember": r_hearth,
    "Aura_Void": r_void, "WinFx_Confetti": r_confetti_shower, "WinFx_Fireworks": r_fireworks,
    "WinFx_Gold": r_gold_rush, "WinFx_Beam": r_beam, "WinFx_Starfall": r_starfall,
}


def trail_square(kit, rid):
    """CosFx.CardImage's trail region: the texture's left 128 x 128, box-filtered to 64 px (no tint: the ribbon's
    Color is #FFFFFF)."""
    img = kit.image(kit.template(rid)["trail"])[:TRAIL_PIXELS, :TRAIL_PIXELS].copy()
    img[..., :3] *= img[..., 3:4]
    return finish(img)


def card_frame0(kit, rid):
    """Today's card (CosFx.CardImage) at 64 px: the trail square, or the Card emitter's frame 0 in its colour."""
    if kit.template(rid)["slot"] == "DropTrail":
        return trail_square(kit, rid)
    img = kit.frame(rid, kit.card_emitter(rid), 0)
    img[..., :3] *= img[..., 3:4]
    side = CELL * SS
    chans = [np.asarray(Image.fromarray(np.ascontiguousarray(img[..., k]), "F").resize((side, side), Image.LANCZOS))
             for k in range(4)]
    pre = np.clip(np.stack(chans, -1), 0, 1)
    pre[..., :3] = np.minimum(pre[..., :3], pre[..., 3:4])
    return finish(pre)


def render(kit, rid):
    """(64 x 64 uint8 RGBA, the source note for icons-v7.json)."""
    t = kit.template(rid)
    if t["slot"] == "DropTrail":
        rec = kit.textures[t["trail"]]
        return trail_square(kit, rid), "fx trail: the left %d x %d of %s (id %d), box-filtered to 64 px, untinted" % (
            TRAIL_PIXELS, TRAIL_PIXELS, rec["rel"], rec["id"])
    layers = RECIPES[rid]()
    card = kit.card_emitter(rid)
    if not any(l["em"] == card and l["fr"] == 0 for l in layers):
        raise Stop("%s's recipe leaves out the Card emitter's frame 0 (%s)" % (rid, card))
    canvas = np.zeros((CELL * SS, CELL * SS, 4), dtype=np.float32)
    used = {}
    for lay in layers:
        place(canvas, kit.frame(rid, lay["em"], lay["fr"]), lay)
        used.setdefault(lay["em"], set()).add(lay["fr"])
    parts = []
    for em, frames in used.items():
        if em == "Beam":
            parts.append("Beam (%s)" % t["beam"])
        else:
            e = t["emitters"][em]
            fr = "frame %d" % min(frames) if len(frames) == 1 else "frames %s" % ",".join(str(f) for f in sorted(frames))
            parts.append("%s (%s %s, %s)" % (em, e["tex"], e["colour"].upper(), fr))
    only_card = len(layers) == 1
    note = ("fx card: frame 0 of %s's Card emitter %s, as CosFx.CardImage" % (TEMPLATE_PREFIX + rid, card) if only_card else
            "fx card: %s composed from its own emitters %s; includes the Card emitter %s frame 0; look-B textures "
            "(art/kit/fx/uploaded-fx.json); drawn at 4x, box-filtered" % (TEMPLATE_PREFIX + rid, "; ".join(parts), card))
    return finish(canvas), note


def render_all(kit):
    cells, notes = {}, {}
    for r in kit.rows:
        cells[r["Id"]], notes[r["Id"]] = render(kit, r["Id"])
        if cells[r["Id"]][..., 3].max() == 0:
            raise Stop("%s drew an empty cell" % r["Id"])
    return cells, notes


# ─── checks ───────────────────────────────────────────────────────────────────

def mad(a, b):
    return float(np.abs(a.astype(np.int16) - b.astype(np.int16)).mean())


def on_well(c):
    a = c[..., 3:4].astype(np.float32) / 255
    return c[..., :3].astype(np.float32) * a + np.array(WELL, dtype=np.float32) * (1 - a)


def mad_well(a, b):
    return float(np.abs(on_well(a) - on_well(b)).mean())


def distinctness(cells, v6, meta6):
    """Every pair among the 21 and every (new, v6 Cos_) pair: (score, score on the well, a, b), lowest first."""
    keys = list(cells)
    v6cos = {k: v6[r["atlas"]["y"]:r["atlas"]["y"] + CELL, r["atlas"]["x"]:r["atlas"]["x"] + CELL]
             for k, r in meta6["icons"].items() if k.startswith("Cos_")}
    new_new, new_old = [], []
    for i, a in enumerate(keys):
        for b in keys[i + 1:]:
            new_new.append((mad(cells[a], cells[b]), mad_well(cells[a], cells[b]), "Cos_" + a, "Cos_" + b))
        for k, c in v6cos.items():
            new_old.append((mad(cells[a], c), mad_well(cells[a], c), "Cos_" + a, k))
    ks = sorted(v6cos)
    old_old = sorted((mad(v6cos[a], v6cos[b]), mad_well(v6cos[a], v6cos[b]), a, b) for i, a in enumerate(ks) for b in ks[i + 1:])
    return sorted(new_new), sorted(new_old), old_old


def cell_of(atlas, xy):
    x, y = xy
    return atlas[y:y + CELL, x:x + CELL]


def outside_mask():
    m = np.ones((1024, 1024), dtype=bool)
    for x, y in CELLS:
        m[y:y + CELL, x:x + CELL] = False
    return m


def run_check(kit=None, quiet=False):
    """The proof, read only. Returns (ok, lines)."""
    lines, ok = [], True

    def line(passed, text):
        nonlocal ok
        ok = ok and passed
        lines.append("%s  %s" % ("PASS" if passed else "FAIL", text))

    kit = kit or Kit()
    rec6 = v6_record()
    v6 = load_rgba(V6_PNG)
    meta6 = json.load(open(V6_JSON, encoding="utf-8"))
    line(pixel_sha(v6) == rec6["sha1"], "atlas-v6.png pixel sha1 %s = uploaded IconAtlasV6 %s (id %s)" % (
        pixel_sha(v6)[:12], rec6["sha1"][:12], rec6.get("id")))
    if not (os.path.exists(V7_PNG) and os.path.exists(V7_JSON)):
        line(False, "atlas-v7.png and icons-v7.json exist (run --fx first)")
        lines.append("CHECK FAIL")
        if not quiet:
            print("\n".join(lines), flush=True)
        return ok, lines
    v7 = load_rgba(V7_PNG)
    meta7 = json.load(open(V7_JSON, encoding="utf-8"))
    line(v7.shape == v6.shape == (1024, 1024, 4), "atlas-v7.png is 1024 x 1024 RGBA like atlas-v6.png")
    mask = outside_mask()
    diff = np.any(v7 != v6, axis=2) & mask
    line(not diff.any(), "outside the 21 cells atlas-v7 equals atlas-v6 byte for byte: %d of %d pixels differ "
         "(RGBA bytes compared, %d bytes)" % (int(diff.sum()), int(mask.sum()), int(mask.sum()) * 4))
    empty6 = [k for k, xy in zip(CONTRACT, CELLS) if cell_of(v6, xy)[..., 3].any()]
    line(not empty6, "the 21 target cells are empty (alpha 0) in atlas-v6%s" % ("" if not empty6 else ": not " + ", ".join(empty6)))
    blank7 = [k for k, xy in zip(CONTRACT, CELLS) if not cell_of(v7, xy)[..., 3].any()]
    line(not blank7, "the 21 cells are drawn in atlas-v7%s" % ("" if not blank7 else ": blank " + ", ".join(blank7)))
    cells, _notes = render_all(kit)
    redo = [k for k, xy in zip(CONTRACT, CELLS) if not np.array_equal(cell_of(v7, xy), cells[k])]
    line(not redo, "the 21 cells equal a fresh render of the recipes%s" % ("" if not redo else ": differ " + ", ".join(redo)))
    # icons-v7.json
    head_ok = (meta7.get("atlas") == V7_NAME and meta7.get("version") == 7 and meta7.get("cell") == meta6["cell"]
               and meta7.get("cols") == meta6["cols"] and meta7.get("size") == meta6["size"])
    line(head_ok, "icons-v7.json header: atlas %s, version %s, cell %s, cols %s, size %s" % (
        meta7.get("atlas"), meta7.get("version"), meta7.get("cell"), meta7.get("cols"), meta7.get("size")))
    changed = [k for k, v in meta6["icons"].items() if meta7["icons"].get(k) != v]
    line(not changed, "icons-v7.json keeps all %d icons-v6.json entries unchanged%s" % (
        len(meta6["icons"]), "" if not changed else ": changed " + ", ".join(changed[:8])))
    order_ok = list(meta7["icons"])[:len(meta6["icons"])] == list(meta6["icons"])
    line(order_ok, "icons-v7.json lists the v6 entries first, in v6 order")
    extra = [k for k in meta7["icons"] if k not in meta6["icons"]]
    want = ["Cos_" + k for k in CONTRACT]
    cells_ok = extra == want and all(
        meta7["icons"]["Cos_" + k]["atlas"] == {"x": x, "y": y, "w": CELL, "h": CELL}
        and meta7["icons"]["Cos_" + k]["source"].startswith("fx ") for k, (x, y) in zip(CONTRACT, CELLS))
    line(cells_ok, "icons-v7.json adds exactly the 21 Cos_ entries, in contract order, at the contract cells, each with a source note")
    taken = {(r["atlas"]["x"], r["atlas"]["y"]) for r in meta6["icons"].values()}
    line(not (taken & set(CELLS)), "no v6 entry sits on a target cell")
    # distinctness
    nn, no, oo = distinctness(cells, v6, meta6)
    low = sorted(nn + no)
    ident = [p for p in low if p[0] == 0.0]
    line(not ident, "no pair is identical (%d pairs among the 21, %d against the %d v6 Cos_ cells)" % (
        len(nn), len(no), len({p[3] for p in no})))
    line(low[0][0] >= MIN_MAD, "every pair's mean absolute RGBA difference >= %.1f (lowest %.2f, %s vs %s)" % (
        MIN_MAD, low[0][0], low[0][2], low[0][3]))
    wlow = min(low, key=lambda p: p[1])
    line(wlow[1] >= MIN_MAD_WELL, "every pair's difference on the icon well >= %.1f (lowest %.2f, %s vs %s)" % (
        MIN_MAD_WELL, wlow[1], wlow[2], wlow[3]))
    lines.append("      lowest five pairs overall (RGBA | on the well):")
    for s, w, a, b in low[:5]:
        lines.append("        %6.2f | %6.2f  %s vs %s" % (s, w, a, b))
    lines.append("      lowest five among the 21:")
    for s, w, a, b in nn[:5]:
        lines.append("        %6.2f | %6.2f  %s vs %s" % (s, w, a, b))
    before = {r["Id"]: card_frame0(kit, r["Id"]) for r in kit.rows}
    nudge = np.roll(cells["Aura_Fireflies"], 2, axis=1)
    lines.append("      the floor's references: one puff in two tints (today's Poof vs Pumpkin Pop cards) %.2f | %.2f; "
                 "Fireflies vs itself moved 2 px %.2f | %.2f" % (
                     mad(before["KillFx_Poof"], before["KillFx_Pumpkin"]), mad_well(before["KillFx_Poof"], before["KillFx_Pumpkin"]),
                     mad(cells["Aura_Fireflies"], nudge), mad_well(cells["Aura_Fireflies"], nudge)))
    lines.append("      for scale, atlas-v6's own closest Cos_ pair: %.2f | %.2f  %s vs %s (not gated)" % oo[0])
    for a, b in (("KillFx_Confetti", "WinFx_Confetti"), ("KillFx_Leaves", "Aura_Leaves")):
        lines.append("      bug pair %s vs %s: today's cards %.2f | %.2f, atlas-v7 %.2f | %.2f" % (
            a, b, mad(before[a], before[b]), mad_well(before[a], before[b]), mad(cells[a], cells[b]),
            mad_well(cells[a], cells[b])))
    frozen = v7_freeze()
    if frozen:
        line(pixel_sha(v7) == frozen["sha1"], "atlas-v7.png pixels = the frozen IconAtlasV7 %s" % frozen["sha1"][:12])
    lines.append("atlas-v7.png pixel sha1 %s, file sha1 %s; icons-v7.json sha1 %s" % (
        pixel_sha(v7), sha1_file(V7_PNG), sha1_file(V7_JSON)))
    lines.append("CHECK %s" % ("PASS" if ok else "FAIL"))
    if not quiet:
        print("\n".join(lines), flush=True)
    return ok, lines


# ─── writing ──────────────────────────────────────────────────────────────────

def run_fx():
    v6_sha_before, j6_sha_before = sha1_file(V6_PNG), sha1_file(V6_JSON)
    kit = Kit()
    rec6 = v6_record()
    v6 = load_rgba(V6_PNG)
    if pixel_sha(v6) != rec6["sha1"]:
        raise Stop("atlas-v6.png's pixels (%s) are not the uploaded IconAtlasV6 (%s)" % (pixel_sha(v6), rec6["sha1"]))
    meta6 = json.load(open(V6_JSON, encoding="utf-8"))
    if v6.shape != (1024, 1024, 4) or meta6.get("version") != 6:
        raise Stop("atlas-v6 is not the 1024 x 1024 version 6 atlas")
    full = [k for k, xy in zip(CONTRACT, CELLS) if cell_of(v6, xy)[..., 3].any()]
    if full:
        raise Stop("CONTRACT GAP: target cells not empty in atlas-v6: %s (no cell moved; nothing written)" % ", ".join(
            "%s at %s" % (k, CELLS[CONTRACT.index(k)]) for k in full))
    taken = {(r["atlas"]["x"], r["atlas"]["y"]): k for k, r in meta6["icons"].items()}
    clash = [(taken[xy], xy) for xy in CELLS if xy in taken]
    if clash:
        raise Stop("CONTRACT GAP: icons-v6.json already names target cells: %s" % clash)
    dup = [k for k in CONTRACT if "Cos_" + k in meta6["icons"]]
    if dup:
        raise Stop("CONTRACT GAP: icons-v6.json already has %s" % dup)
    cells, notes = render_all(kit)
    v7 = v6.copy()
    for k, (x, y) in zip(CONTRACT, CELLS):
        v7[y:y + CELL, x:x + CELL] = cells[k]
    mask = outside_mask()
    if np.any(np.any(v7 != v6, axis=2) & mask):
        raise Stop("a pixel outside the 21 cells changed (nothing written)")
    meta7 = json.loads(json.dumps(meta6))
    meta7["atlas"], meta7["version"] = V7_NAME, 7
    for k, (x, y) in zip(CONTRACT, CELLS):
        meta7["icons"]["Cos_" + k] = {"atlas": {"x": x, "y": y, "w": CELL, "h": CELL}, "source": notes[k]}
    frozen = v7_freeze()
    write_atlas = True
    if frozen:
        if pixel_sha(v7) != frozen["sha1"]:
            raise Stop("IconAtlasV7 is frozen at %s (uploaded) and this run's pixels are %s; move the entry under "
                       "retired before a redo; nothing written" % (frozen["sha1"], pixel_sha(v7)))
        write_atlas = False
        print("FROZEN: atlas-v7 pixels equal the uploaded IconAtlasV7; the atlas and json are left as they are", flush=True)
    if write_atlas:
        jpart, ppart = V7_JSON + ".part", V7_PNG + ".part"
        with open(jpart, "w", encoding="utf-8", newline="\n") as f:
            json.dump(meta7, f, indent=1)
        Image.fromarray(v7, "RGBA").save(ppart, format="PNG", optimize=True)
        back = load_rgba(ppart)
        if not np.array_equal(back, v7):
            os.remove(ppart)
            os.remove(jpart)
            raise Stop("atlas-v7.png did not read back equal (nothing written)")
        os.replace(jpart, V7_JSON)
        os.replace(ppart, V7_PNG)
        print("WROTE %s (pixel sha1 %s) and %s" % (V7_PNG, pixel_sha(v7), V7_JSON), flush=True)
    if sha1_file(V6_PNG) != v6_sha_before or sha1_file(V6_JSON) != j6_sha_before:
        raise RuntimeError("atlas-v6.png or icons-v6.json changed during the run")
    write_sheet(kit)
    ok, _ = run_check(kit)
    return 0 if ok else 1


# ─── the contact sheet ────────────────────────────────────────────────────────

def _font(size, bold=True):
    for name in (("segoeuib.ttf", "arialbd.ttf") if bold else ("segoeui.ttf", "arial.ttf")):
        p = os.path.join(os.environ.get("WINDIR", r"C:\Windows"), "Fonts", name)
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def _on(c, scale, bg=WELL, pad=0):
    """A cell over a solid ground, nearest-neighbour scaled (true pixels), as an RGB PIL image."""
    big = np.kron(c, np.ones((scale, scale, 1), dtype=np.uint8)) if scale > 1 else c
    a = big[..., 3:4].astype(np.float32) / 255
    rgb = big[..., :3].astype(np.float32) * a + np.array(bg, dtype=np.float32) * (1 - a)
    im = Image.fromarray(np.round(rgb).astype(np.uint8), "RGB")
    if pad:
        out = Image.new("RGB", (im.width + 2 * pad, im.height + 2 * pad), bg)
        out.paste(im, (pad, pad))
        return out
    return im


def _rounded(draw, box, r, fill):
    draw.rounded_rectangle(box, radius=r, fill=fill)


def write_sheet(kit=None):
    """reports/v1/wardrobe-art/s12-atlas-v7/: contact.png, index.html and img/ (the cells as written in atlas-v7.png)."""
    kit = kit or Kit()
    v7 = load_rgba(V7_PNG)
    cells = {k: cell_of(v7, xy).copy() for k, xy in zip(CONTRACT, CELLS)}
    before = {r["Id"]: card_frame0(kit, r["Id"]) for r in kit.rows}
    rows = {r["Id"]: r for r in kit.rows}
    changed = [k for k in CONTRACT if not np.array_equal(before[k], cells[k])]
    others = [k for k in changed if k not in BUG_CARDS]
    same = [k for k in CONTRACT if k not in changed]
    img_dir = os.path.join(SHEET_DIR, "img")
    os.makedirs(img_dir, exist_ok=True)
    for k in CONTRACT:
        Image.fromarray(cells[k], "RGBA").save(os.path.join(img_dir, "%s.png" % k), optimize=True)
        if k in changed:
            Image.fromarray(before[k], "RGBA").save(os.path.join(img_dir, "today-%s.png" % k), optimize=True)
    rows_crop = v7[640:896]
    Image.fromarray(rows_crop, "RGBA").save(os.path.join(img_dir, "atlas-v7-y640-895.png"), optimize=True)

    # contact.png: 760 px wide (a phone shows it at about half size, so labels are drawn 22-30 px)
    W = 760
    bg, ink, muted, panel = (21, 26, 33), (238, 241, 245), (160, 170, 182), (31, 38, 48)
    f_title, f_name, f_sub, f_small, f_head = _font(32), _font(23), _font(19, False), _font(16, False), _font(25)
    entry_h = 192 + 16 + 30 + 26 + 18
    grid_h = 11 * (entry_h + 14)
    ba_h = 192 + 16 + 40
    other_h = -(-len(others) // 2) * (128 + 70)
    H = 150 + grid_h + 70 + len(BUG_CARDS) * (ba_h + 12) + 80 + other_h + 90
    sheet = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(sheet)
    d.text((24, 20), "Atlas-v7: 21 new effect icons", font=f_title, fill=(255, 214, 102))
    d.text((24, 66), "Each at game size (64 px) and at 3x, true pixels,", font=f_sub, fill=muted)
    d.text((24, 92), "on the Locker card's dark icon well.", font=f_sub, fill=muted)
    y = 140
    for i, k in enumerate(CONTRACT):
        col, rw = i % 2, i // 2
        x0, y0 = 16 + col * 372, y + rw * (entry_h + 14)
        _rounded(d, (x0, y0, x0 + 360, y0 + entry_h), 14, panel)
        sheet.paste(_on(cells[k], 1, pad=8), (x0 + 14, y0 + 14))
        sheet.paste(_on(cells[k], 3), (x0 + 156, y0 + 10))
        r = rows[k]
        d.text((x0 + 14, y0 + 212), r["Name"], font=f_name, fill=ink)
        d.text((x0 + 14, y0 + 242), "%s  ·  " % SLOT_NAMES[r["Slot"]], font=f_sub, fill=muted)
        tw = d.textlength("%s  ·  " % SLOT_NAMES[r["Slot"]], font=f_sub)
        d.text((x0 + 14 + tw, y0 + 242), r["Rarity"], font=f_sub, fill=hex_rgb(RARITY_COLOURS[r["Rarity"]]))
        d.text((x0 + 14, y0 + 100), "64 px", font=f_small, fill=muted)
        d.text((x0 + 14, y0 + 122), "cell %d,%d" % CELLS[i], font=f_small, fill=muted)
        d.text((x0 + 14, y0 + 144), "#%d" % (i + 1), font=f_small, fill=muted)
    y += grid_h + 20
    d.text((24, y), "Fixed: these cards were the same or hard to read", font=f_head, fill=(255, 214, 102))
    y += 40
    d.text((24, y), "Today (left) is the effect's first frame; the new icon is on the right.", font=f_small, fill=muted)
    y += 30
    for k in BUG_CARDS:
        _rounded(d, (16, y, W - 16, y + ba_h), 14, panel)
        r = rows[k]
        d.text((32, y + 14), r["Name"], font=f_name, fill=ink)
        d.text((32, y + 44), SLOT_NAMES[r["Slot"]], font=f_sub, fill=muted)
        note = {"KillFx_Confetti": "was the same as Confetti Shower", "WinFx_Confetti": "was the same as Confetti Pop",
                "KillFx_Leaves": "was the same as Leaf Swirl", "Aura_Leaves": "was the same as Leaf Pile",
                "Aura_Fireflies": "was a single dot", "KillFx_Poof": "was a white blob"}[k]
        d.text((32, y + 72), note, font=f_small, fill=(255, 170, 120))
        sheet.paste(_on(before[k], 3), (W - 16 - 16 - 192 - 46 - 192, y + 14))
        d.text((W - 16 - 16 - 192 - 46 - 192, y + 212), "today", font=f_small, fill=muted)
        ax = W - 16 - 16 - 192 - 38
        d.polygon([(ax, y + 100), (ax + 26, y + 110), (ax, y + 120)], fill=(255, 214, 102))
        sheet.paste(_on(cells[k], 3), (W - 16 - 16 - 192, y + 14))
        d.text((W - 16 - 16 - 192, y + 212), "atlas-v7", font=f_small, fill=muted)
        y += ba_h + 12
    y += 20
    d.text((24, y), "Also redrawn so they read at 64 px", font=f_head, fill=(255, 214, 102))
    y += 44
    for i, k in enumerate(others):
        col, rw = i % 2, i // 2
        x0, y0 = 16 + col * 372, y + rw * (128 + 70)
        _rounded(d, (x0, y0, x0 + 360, y0 + 128 + 58), 14, panel)
        sheet.paste(_on(before[k], 2), (x0 + 12, y0 + 10))
        d.polygon([(x0 + 152, y0 + 64), (x0 + 172, y0 + 74), (x0 + 152, y0 + 84)], fill=(255, 214, 102))
        sheet.paste(_on(cells[k], 2), (x0 + 220, y0 + 10))
        d.text((x0 + 12, y0 + 144), "%s (today, then v7)" % rows[k]["Name"], font=f_small, fill=ink)
    y += other_h + 10
    d.text((24, y), "Unchanged from today's card: %s." % ", ".join(rows[k]["Name"] for k in same), font=f_small, fill=muted)
    sheet = sheet.crop((0, 0, W, y + 50))
    sheet.save(os.path.join(SHEET_DIR, "contact.png"), optimize=True)
    write_html(kit, rows, changed, others, same)
    print("WROTE %s (contact.png, index.html, img/)" % SHEET_DIR, flush=True)


def write_html(kit, rows, changed, others, same):
    def e(s):
        return html.escape(str(s), quote=True)

    def card(k, i):
        r = rows[k]
        return ('<figure class="cell"><div class="pics"><span class="well s1"><img src="img/%s.png" width="64" height="64" '
                'alt="%s icon at 64 px"></span><span class="well s3"><img src="img/%s.png" width="192" height="192" '
                'alt="%s icon at 3x"></span></div><figcaption><b>%s</b><span>%s · <em style="--r:%s">%s</em></span>'
                '<small>#%d · cell %d,%d · Cos_%s</small></figcaption></figure>') % (
            k, e(r["Name"]), k, e(r["Name"]), e(r["Name"]), e(SLOT_NAMES[r["Slot"]]), RARITY_COLOURS[r["Rarity"]],
            e(r["Rarity"]), i + 1, CELLS[i][0], CELLS[i][1], k)

    notes = {"KillFx_Confetti": "Was the same picture as Confetti Shower (one red piece). Now a burst from one point.",
             "WinFx_Confetti": "Was the same picture as Confetti Pop. Now pieces falling across the whole icon.",
             "KillFx_Leaves": "Was the same picture as Leaf Swirl (one orange leaf). Now a heap of leaves.",
             "Aura_Leaves": "Was the same picture as Leaf Pile. Now leaves rising in a spiral round the ring.",
             "Aura_Fireflies": "Was a single dot. Now several glows over the aura ring.",
             "KillFx_Poof": "Was a white blob. Now a cloud of puffs with sparks and a ground ring."}

    def before_after(k):
        r = rows[k]
        return ('<div class="ba"><div class="ba-text"><b>%s</b><span>%s</span><p>%s</p></div><div class="ba-pics">'
                '<figure><span class="well s3"><img src="img/today-%s.png" width="192" height="192" alt="today"></span>'
                '<figcaption>today</figcaption></figure><span class="arrow" aria-hidden="true">&#8594;</span><figure>'
                '<span class="well s3"><img src="img/%s.png" width="192" height="192" alt="atlas-v7"></span>'
                '<figcaption>atlas-v7</figcaption></figure></div></div>') % (
            e(r["Name"]), e(SLOT_NAMES[r["Slot"]]), e(notes[k]), k, k)

    def small_ba(k):
        r = rows[k]
        return ('<figure class="sba"><div><span class="well s2"><img src="img/today-%s.png" width="128" height="128" '
                'alt="today"></span><span class="arrow" aria-hidden="true">&#8594;</span><span class="well s2"><img '
                'src="img/%s.png" width="128" height="128" alt="atlas-v7"></span></div><figcaption><b>%s</b> %s'
                '</figcaption></figure>') % (k, k, e(r["Name"]), e(SLOT_NAMES[r["Slot"]]))

    page = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Atlas-v7 icons</title>
<style>
:root{--bg:#eef1f4;--panel:#ffffff;--ink:#1a1f27;--muted:#5b6573;--line:#d6dbe2;--accent:#9a5a00;--well:#0f2a3a}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--bg:#14181e;--panel:#1d232b;--ink:#e8ebef;
--muted:#9ea7b3;--line:#2f3640;--accent:#ffd666;--well:#0f2a3a}}
:root[data-theme="dark"]{--bg:#14181e;--panel:#1d232b;--ink:#e8ebef;--muted:#9ea7b3;--line:#2f3640;--accent:#ffd666;--well:#0f2a3a}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.45 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
main{max-width:980px;margin:0 auto;padding:20px 16px 48px}
h1{font-size:1.6rem;margin:0 0 6px}
h2{font-size:1.2rem;margin:34px 0 6px;color:var(--accent)}
p.lead{color:var(--muted);margin:0 0 14px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:12px}
.cell{margin:0;background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:12px}
.pics{display:flex;align-items:flex-start;gap:12px}
.well{display:inline-block;background:var(--well);border-radius:10px;line-height:0}
.well.s1{padding:8px}
.well img{image-rendering:pixelated;image-rendering:crisp-edges;display:block}
.well.s3 img{width:192px;height:192px}
.well.s2 img{width:128px;height:128px}
figcaption{margin-top:8px;display:flex;flex-direction:column;gap:2px}
figcaption b{font-size:1.05rem}
figcaption em{font-style:normal;font-weight:600;color:var(--r)}
@media (prefers-color-scheme:light){figcaption em{filter:brightness(.72)}}
:root[data-theme="light"] figcaption em{filter:brightness(.72)}
small{color:var(--muted)}
.ba{background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:12px;margin:0 0 12px;
display:flex;flex-wrap:wrap;gap:12px;align-items:center;justify-content:space-between}
.ba-text{display:flex;flex-direction:column;min-width:200px;flex:1}
.ba-text span{color:var(--muted)}
.ba-text p{margin:6px 0 0}
.ba-pics{display:flex;align-items:center;gap:8px}
.ba-pics figure{margin:0;text-align:center}
.ba-pics figcaption{align-items:center;color:var(--muted);font-size:.85rem}
.arrow{font-size:1.6rem;color:var(--accent)}
.sgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:12px}
.sba{margin:0;background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:12px}
.sba>div{display:flex;align-items:center;gap:8px}
.atlas{background:var(--well);border-radius:12px;padding:8px;overflow-x:auto}
.atlas img{display:block;max-width:100%;height:auto;image-rendering:pixelated}
@media (max-width:420px){.well.s3 img{width:150px;height:150px}.ba-pics .well.s3 img{width:120px;height:120px}}
</style>
</head>
<body>
<main>
<h1>Atlas-v7: 21 new effect icons</h1>
<p class="lead">The icon sheet for the kill effects, auras, win effects and new trails. Each icon is shown at game size
(64 px) and at 3x with its true pixels, on the Locker card's dark icon well. They are made only from the effect
textures you approved; atlas-v6 is unchanged around them. Nothing is uploaded until you say so (ask 72).</p>
<p class="lead"><a href="contact.png">Open the same sheet as one picture (contact.png)</a></p>
<div class="grid">
{{GRID}}
</div>
<h2>Fixed: these cards were the same or hard to read</h2>
<p class="lead">Today a card shows the effect's first frame. Two pairs had the same picture, and two did not say what
the effect does.</p>
{{FIXED}}
<h2>Also redrawn so they read at 64 px</h2>
<p class="lead">Today's card on the left, the new icon on the right.</p>
<div class="sgrid">
{{OTHERS}}
</div>
<p class="lead" style="margin-top:14px">Unchanged from today's card: {{SAME}}.</p>
<h2>Where they sit in the sheet</h2>
<p class="lead">The bottom of atlas-v7 at 1x (y 640 to 895): the last atlas-v6 cells (outfits and Kit titles), then the 21 new icons from x 768 on y 704.</p>
<div class="atlas"><img src="img/atlas-v7-y640-895.png" width="1024" height="256" alt="atlas-v7, y 640 to 895"></div>
</main>
</body>
</html>
"""
    for token, value in (("{{GRID}}", "\n".join(card(k, i) for i, k in enumerate(CONTRACT))),
                         ("{{FIXED}}", "\n".join(before_after(k) for k in BUG_CARDS)),
                         ("{{OTHERS}}", "\n".join(small_ba(k) for k in others)),
                         ("{{SAME}}", e(", ".join(rows[k]["Name"] for k in same)))):
        page = page.replace(token, value)
    with open(os.path.join(SHEET_DIR, "index.html"), "w", encoding="utf-8", newline="\n") as f:
        f.write(page)


# ─── entry ────────────────────────────────────────────────────────────────────

USAGE = ("usage: python tools/models/make_atlas.py --fx | --check | --sheet  (the Blender modes run under Blender; see "
         "make_atlas.py's docstring)")


def main(argv):
    flags = [a for a in argv if a.startswith("--")]
    if len(flags) != 1 or flags[0] not in ("--fx", "--check", "--sheet") or len(argv) != 1:
        print(USAGE, flush=True)
        return 2
    try:
        if flags[0] == "--fx":
            return run_fx()
        if flags[0] == "--sheet":
            write_sheet()
            return 0
        ok, _ = run_check()
        return 0 if ok else 1
    except Stop as e:
        print("STOPPED: %s" % e, flush=True)
        return 2
    except BaseException:  # noqa: BLE001 (any other failure is exit 3, as make_atlas.py's modes)
        import traceback

        traceback.print_exc()
        print("STOPPED: unexpected error (exit 3); see the traceback", flush=True)
        return 3
