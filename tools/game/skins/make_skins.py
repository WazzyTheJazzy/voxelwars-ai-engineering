"""VoxelWars character skins, look overlays, team band, debug atlas, item recolours and look icons
(experience-designer, fidelity build 1, 2026-10-29; architecture-fidelity rev 2 sections A, C and E).

Aiden chose (2026-10-29) to reuse the mc_pack as is, IP risk accepted. This script reads only PNG pixels from the pack
(textures/Character_Steve.png and textures/Item_*.png); it runs nothing from the pack.

    python -P make_skins.py --pack <mc_pack dir> --out <art/skins> --icons <art/icons>

Atlas layout (the pack's): 128x128 art, 8x8 cells of 16 px, one cell per body-part face.
  cell index = partIndex * 6 + faceIndex, cx = idx % 8, cy = idx // 8
  parts: Torso 0, Head 1, RightArm 2, LeftArm 3, RightLeg 4, LeftLeg 5
  faces (Blender): +X, -X, +Y, -Y, +Z, -Z  ->  Roblox NormalId: Left, Right, Back, Front, Top, Bottom

Roblox orientation. A Roblox Texture shows its image unmirrored seen from outside the face, image up = +Y on the four
side faces. The pack's UVs (build_pack.py) put u along +y on -X faces and along -y on +X faces, which works out
mirrored for both X faces seen from outside, and correct on the +-Y faces. So the Roblox-oriented copy flips the
+-X cells (Roblox Left/Right) horizontally and keeps the others (TRANSFORMS below). Top/Bottom: assumed image up =
-Z (toward the Front) on Top and +Z on Bottom; the default art there is uniform, so it cannot show wrong.
Skin_Debug.png (Roblox-oriented by construction: every cell reads upright in Roblox's convention, a red corner marks
its top-left) is uploaded to prove the table; fix TRANSFORMS and re-run if a face reads mirrored or rotated.

Outputs (under --out):
  art/<Name>.png                 the 128-px (skins), 96x16 (hair strip) and 16x16 (eyes) art sources
  upload/Skin_<Tone>.png         512x512 (art x4), Roblox-oriented skin atlases, 6
  upload/Hair_<Style>.png        384x64 (6-cell head strip x4), Roblox-oriented, alpha outside the hair, 7
  upload/Eyes_<Colour>.png       128x128 (front cell x8), alpha outside the eyes, 5
  upload/TeamBand.png            512x512 (16 art x32), white band, tinted by Texture.Color3, 1
  upload/Skin_Debug.png          512x512, Studio only, 1
  upload/items/<ItemId>.png      128x128 (16 art x8), tier recolours of the pack item sprites, 6
  preview/*.png                  board renders (3/4 views, paper dolls, items, debug)
  manifest.json                  every upload: file, size, carrier path, row id, fallback colours
and under --icons: 16/Cos_<RowId>.png, atlas-v3.png and icons-v3.json (v2 cells kept, looks in free cells).
"""
import argparse
import json
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw

ap = argparse.ArgumentParser()
ap.add_argument('--pack', required=True)
ap.add_argument('--out', required=True)
ap.add_argument('--icons', required=True)
ARGS = ap.parse_args()

PARTS = ['Torso', 'Head', 'RightArm', 'LeftArm', 'RightLeg', 'LeftLeg']
BFACES = ['+X', '-X', '+Y', '-Y', '+Z', '-Z']
B2R = {'+X': 'Left', '-X': 'Right', '+Y': 'Back', '-Y': 'Front', '+Z': 'Top', '-Z': 'Bottom'}
R2B = {v: k for k, v in B2R.items()}
TRANSFORMS = {'+X': 'flip_x', '-X': 'flip_x', '+Y': None, '-Y': None, '+Z': None, '-Z': None}
# face sizes in skin px (Roblox axes: X width, Y height, Z depth)
SIZE_PX = {'Torso': (8, 12, 4), 'Head': (8, 8, 8), 'RightArm': (4, 12, 4), 'LeftArm': (4, 12, 4), 'RightLeg': (4, 12, 4),
           'LeftLeg': (4, 12, 4)}
CENTER_PX = {'Torso': (0, 18, 0), 'Head': (0, 28, 0), 'RightArm': (6, 18, 0), 'LeftArm': (-6, 18, 0), 'RightLeg': (2, 6, 0),
             'LeftLeg': (-2, 6, 0)}
HIDDEN = {('Head', 'Bottom'), ('Torso', 'Top'), ('Torso', 'Bottom'), ('RightArm', 'Bottom'), ('LeftArm', 'Bottom'), ('RightLeg', 'Top'),
          ('LeftLeg', 'Top')}  # arm Bottoms: R2-S10-HANDEND (the pack cell carries the sleeve rows)

# pack constants (build_pack.py face_pixels)
SKIN, HAIR, SHIRT, PANTS, SHOE = 'c69680', '3b2a1a', '00a8a8', '3a3a9c', '4a4a4a'
NOSE, MOUTH, IRIS, WHITE = '9a6248', '6a3d2c', '4b3b9b', 'ffffff'


def hx(h):
    h = h.lstrip('#')
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def shade(h, f):
    return tuple(int(min(255, int(h[i:i + 2], 16) * f)) for i in (0, 2, 4))


def cell_xy(part, bface):
    idx = PARTS.index(part) * 6 + BFACES.index(bface)
    return idx % 8, idx // 8


# ── 1. read the pack skin (1024 -> 128 art) ─────────────────────────────────────────────────
src = Image.open(os.path.join(ARGS.pack, 'textures', 'Character_Steve.png')).convert('RGBA')
assert src.size == (1024, 1024), src.size
sp = src.load()
ART = np.zeros((128, 128, 4), dtype=np.uint8)
for y in range(128):
    for x in range(128):
        c = sp[x * 8 + 4, y * 8 + 4]
        assert sp[x * 8, y * 8] == c and sp[x * 8 + 7, y * 8 + 7] == c, ('not a clean x8 upscale', x, y)
        ART[y, x] = c
SKIN_FAMILY = {hx(SKIN), shade(SKIN, .95), hx(NOSE), hx(MOUTH)}
KNOWN = SKIN_FAMILY | {hx(HAIR), shade(HAIR, 1.15), hx(SHIRT), shade(SHIRT, .92), hx(PANTS), shade(PANTS, .9), hx(SHOE),
                       shade(SHOE, 1.1), hx(IRIS), hx(WHITE)}
used = set()
for (cx, cy) in [cell_xy(p, f) for p in PARTS for f in BFACES]:
    for row in ART[cy * 16:(cy + 1) * 16, cx * 16:(cx + 1) * 16]:
        for c in row:
            used.add(tuple(int(v) for v in c[:3]))
unknown = used - KNOWN
assert not unknown, ('unexpected colours in the pack skin', unknown)


def to_roblox(atlas):
    """Pack-oriented 128x128 atlas -> Roblox-oriented copy (cell transforms baked)."""
    out = atlas.copy()
    for p in PARTS:
        for f in BFACES:
            t = TRANSFORMS[f]
            if not t:
                continue
            cx, cy = cell_xy(p, f)
            cell = atlas[cy * 16:(cy + 1) * 16, cx * 16:(cx + 1) * 16]
            if t == 'flip_x':
                cell = cell[:, ::-1]
            elif t == 'flip_y':
                cell = cell[::-1, :]
            elif t == 'rot180':
                cell = cell[::-1, ::-1]
            out[cy * 16:(cy + 1) * 16, cx * 16:(cx + 1) * 16] = cell
    return out


# ── 2. skins: default + 5 tones ─────────────────────────────────────────────────────────────
TONES = {'Skin_Default': SKIN, 'Skin_Peach': 'e0b394', 'Skin_Tan': 'b07a5a', 'Skin_Brown': '8a5a3c', 'Skin_Deep': '5e3b26',
         'Skin_Fair': 'f2d0b8'}
NAMES = {'Skin_Default': 'Classic', 'Skin_Peach': 'Peach', 'Skin_Tan': 'Tan', 'Skin_Brown': 'Brown', 'Skin_Deep': 'Deep',
         'Skin_Fair': 'Fair'}


def retone(atlas, tone):
    if tone == SKIN:
        return atlas.copy()
    base = np.array(hx(SKIN), dtype=np.float32)
    new = np.array(hx(tone), dtype=np.float32)
    out = atlas.copy()
    rgb = atlas[..., :3]
    mask = np.zeros(rgb.shape[:2], dtype=bool)
    for c in SKIN_FAMILY:
        mask |= np.all(rgb == np.array(c, dtype=np.uint8), axis=-1)
    ratio = rgb.astype(np.float32) / base
    out[..., :3] = np.where(mask[..., None], np.clip(new * ratio + 0.5, 0, 255).astype(np.uint8), rgb)
    return out


SKINS_PACK = {k: retone(ART, t) for k, t in TONES.items()}  # pack-oriented (previews use Roblox copies)
SKINS = {k: to_roblox(v) for k, v in SKINS_PACK.items()}


# ── 3. hair overlays: 6-cell head strip (cells = Head faces in pack face order), Roblox-oriented ──
# Authored at head-pixel resolution (8x8 per face), Roblox orientation: seen from outside, row 0 at the top;
# Left face: column 7 is the back of the head; Right face: column 0 is the back; Top: row 0 is the front edge.
STRIP_ORDER = [B2R[f] for f in BFACES]  # Left, Right, Back, Front, Top, Bottom
# every style covers at least the default hair (top, back, sides rows 0-1, front rows 0-1, sideburns row 2)
STYLES = {
    'Hair_ShortBlack': dict(name='Short Black', tones=('1e1b20', '2d2930', '141216'), front=[2] * 8, burns=3,
                            side=[2, 2, 3, 3, 4, 4, 5, 5], pattern='noise'),
    'Hair_Ginger': dict(name='Messy Ginger', tones=('c65a22', 'e0763a', '9c4418'), front=[3, 2, 3, 3, 2, 3, 2, 3], burns=3,
                        side=[3, 3, 4, 3, 4, 5, 5, 6], pattern='noise'),
    'Hair_Blonde': dict(name='Long Blonde', tones=('e6c463', 'f3d886', 'c4a043'), front=[2] * 8, burns=8, frame=8,
                        side=[8] * 8, pattern='streak'),
    'Hair_BuzzDark': dict(name='Buzz Dark', tones=('2a241f', '3d342d', '1c1814'), front=[2] * 8, burns=3,
                          side=[2] * 8, pattern='speckle'),
    'Hair_LongBrown': dict(name='Long Brown', tones=('6a4228', '835233', '52321e'), front=[2] * 8, burns=8, frame=8,
                           side=[8] * 8, pattern='streak'),
    'Hair_CurlyBlack': dict(name='Curly Black', tones=('1c1616', '34282a', '0e0a0a'), front=[3, 2, 3, 2, 3, 2, 3, 2], burns=4,
                            side=[3, 4, 3, 4, 4, 5, 4, 5], pattern='curl'),
    'Hair_Auburn': dict(name='Auburn Bob', tones=('8c3a20', 'a84b2c', '6a2a16'), front=[2] * 8, burns=6, frame=6,
                        side=[4, 5, 6, 6, 6, 6, 6, 6], pattern='noise'),
}


def hair_faces(style, seed):
    rng = random.Random(seed)
    t0, t1, t2 = (hx(t) for t in style['tones'])

    def colour(x, y, face):
        p = style['pattern']
        if p == 'curl':
            return t1 if (x + y) % 2 == 0 else (t2 if rng.random() < 0.3 else t0)
        if p == 'streak':  # long hair: column-wise tone with noise, so it falls in strands
            return cols[face][x] if rng.random() < 0.7 else rng.choice([t0, t1])
        if p == 'speckle':
            return t1 if rng.random() < 0.35 else t0
        return rng.choice([t0, t0, t1, t2])

    cols = {face: [rng.choice([t0, t0, t1, t2]) for _ in range(8)] for face in STRIP_ORDER}
    faces = {}
    for face in STRIP_ORDER:
        g = [[None] * 8 for _ in range(8)]
        for y in range(8):
            for x in range(8):
                on = False
                if face in ('Top', 'Back'):
                    on = True
                elif face == 'Front':
                    depth = style['front'][x]
                    if x in (0, 7):
                        depth = max(depth, style.get('frame', 0), style['burns'])
                    on = y < depth
                elif face in ('Left', 'Right'):
                    f = x if face == 'Left' else 7 - x  # 0 = front column
                    on = y < style['side'][f]
                if on and face != 'Bottom':
                    g[y][x] = colour(x, y, face)
        faces[face] = g
    return faces


def faces_to_strip(faces):
    strip = np.zeros((16, 96, 4), dtype=np.uint8)
    for i, face in enumerate(STRIP_ORDER):
        for y in range(8):
            for x in range(8):
                c = faces[face][y][x]
                if c:
                    strip[y * 2:y * 2 + 2, i * 16 + x * 2:i * 16 + x * 2 + 2] = (*c, 255)
    return strip


HAIRS = {k: faces_to_strip(hair_faces(s, k)) for k, s in STYLES.items()}

# ── 4. eyes overlays: the Front cell, alpha outside the eyes ────────────────────────────────
EYES = {'Eyes_Brown': ('Brown', '5b3a1f'), 'Eyes_Green': ('Green', '2f8f4a'), 'Eyes_Grey': ('Grey', '7d8590'),
        'Eyes_Hazel': ('Hazel', '8c6d2c'), 'Eyes_Amber': ('Amber', 'c88a1c')}


def eyes_cell(iris):
    cell = np.zeros((16, 16, 4), dtype=np.uint8)
    for (x, c) in ((2, WHITE), (3, WHITE), (4, iris), (5, iris), (10, iris), (11, iris), (12, WHITE), (13, WHITE)):
        for y in (8, 9):
            cell[y, x] = (*hx(c), 255)
    return cell


EYE_CELLS = {k: eyes_cell(c) for k, (_n, c) in EYES.items()}

# ── 5. team band (white, tinted by Texture.Color3) ──────────────────────────────────────────
BAND = np.zeros((16, 16, 4), dtype=np.uint8)
for x in range(16):  # rows 4-10 of the 16-row torso face = chest height, 7 art rows so teams read at range
    BAND[4, x] = (200, 200, 200, 255)
    for y in (5, 6, 8, 9):
        BAND[y, x] = (255, 255, 255, 255)
    BAND[7, x] = (236, 236, 236, 255) if x % 3 == 1 else (255, 255, 255, 255)  # stitch row
    BAND[10, x] = (184, 184, 184, 255)

# ── 6. debug atlas (Roblox-oriented by construction) ────────────────────────────────────────
FONT = {'T': ['###', '.#.', '.#.', '.#.', '.#.'], 'O': ['###', '#.#', '#.#', '#.#', '###'], 'H': ['#.#', '#.#', '###', '#.#', '#.#'],
        'D': ['##.', '#.#', '#.#', '#.#', '##.'], 'R': ['##.', '#.#', '##.', '#.#', '#.#'], 'A': ['.#.', '#.#', '###', '#.#', '#.#'],
        'L': ['#..', '#..', '#..', '#..', '###'], 'F': ['###', '#..', '##.', '#..', '#..'], 'B': ['##.', '#.#', '##.', '#.#', '##.'],
        'K': ['#.#', '#.#', '##.', '#.#', '#.#'], 'U': ['#.#', '#.#', '#.#', '#.#', '###'], 'P': ['##.', '#.#', '##.', '#..', '#..'],
        'N': ['#.#', '###', '###', '###', '#.#']}
PCODE = {'Torso': 'TO', 'Head': 'HD', 'RightArm': 'RA', 'LeftArm': 'LA', 'RightLeg': 'RL', 'LeftLeg': 'LL'}
FCODE = {'Left': 'LF', 'Right': 'RT', 'Back': 'BK', 'Front': 'FR', 'Top': 'UP', 'Bottom': 'DN'}
PCOL = {'Torso': 'f2c94c', 'Head': 'f2994a', 'RightArm': '6fcf97', 'LeftArm': '56ccf2', 'RightLeg': 'bb6bd9', 'LeftLeg': 'eb5757'}
DEBUG = np.zeros((128, 128, 4), dtype=np.uint8)
DEBUG[..., 3] = 255
for p in PARTS:
    for f in BFACES:
        cx, cy = cell_xy(p, f)
        x0, y0 = cx * 16, cy * 16
        DEBUG[y0:y0 + 16, x0:x0 + 16] = (*hx(PCOL[p]), 255)
        DEBUG[y0:y0 + 2, x0:x0 + 2] = (220, 20, 20, 255)  # top-left marker
        DEBUG[y0 + 15, x0:x0 + 16] = (40, 40, 40, 255)  # bottom edge line
        for line, text in enumerate((PCODE[p], FCODE[B2R[f]])):
            for k, ch in enumerate(text):
                for yy, row in enumerate(FONT[ch]):
                    for xx, v in enumerate(row):
                        if v == '#':
                            DEBUG[y0 + 2 + line * 6 + yy, x0 + 4 + k * 4 + xx] = (20, 20, 30, 255)

# ── 7. item tier recolours (pack sprites, palette keys d / D / e) ───────────────────────────
DIAMOND = {'d': '2fd6c7', 'D': '8ff5ea', 'e': '1a9c8f'}
TIERS = {'Wood': ('8a6a3a', 'b08850', '6e5530'), 'Stone': ('8e9097', 'b0b2b8', '6e7076'), 'Iron': ('d8d8d8', 'ffffff', 'a8a8a8')}
ITEM_OUT = {  # ItemId (Items.luau) -> (pack sprite, recolour)
    'WoodSword': ('DiamondSword', 'Wood'), 'StoneSword': ('DiamondSword', 'Stone'), 'IronSword': ('DiamondSword', 'Iron'),
    'WoodPickaxe': ('DiamondPickaxe', 'Wood'), 'IronPickaxe': ('DiamondPickaxe', 'Iron'), 'Gun': ('Bow', 'Detective'),
}
BOW_DETECTIVE = {'5c3d1e': '2c4a8a', '7a5530': '3f63b8', 'dddddd': '9fd0ff'}


def recolour_item(sprite, tier):
    im = np.array(Image.open(os.path.join(ARGS.pack, 'textures', f'Item_{sprite}.png')).convert('RGBA'))
    assert im.shape[:2] == (128, 128), (sprite, im.shape)
    if tier == 'Detective':
        mapping = BOW_DETECTIVE
    else:
        mapping = {DIAMOND[k]: TIERS[tier][i] for i, k in enumerate('dDe')}
    out = im.copy()
    hits = 0
    for a, b in mapping.items():
        m = np.all(im[..., :3] == np.array(hx(a), dtype=np.uint8), axis=-1) & (im[..., 3] > 0)
        hits += int(m.sum())
        out[m, :3] = hx(b)
    assert hits > 0, (sprite, tier, 'no palette pixels found')
    return out


ITEMS = {k: recolour_item(s, t) for k, (s, t) in ITEM_OUT.items()}


# ── 8. renderer for previews (z-buffered boxes, nearest sampling) ───────────────────────────
# face frames in Roblox space: outward normal, image right, image up (Top/Bottom per the assumption above)
FRAME = {'Front': ((0, 0, -1), (-1, 0, 0), (0, 1, 0)), 'Back': ((0, 0, 1), (1, 0, 0), (0, 1, 0)),
         'Right': ((1, 0, 0), (0, 0, -1), (0, 1, 0)), 'Left': ((-1, 0, 0), (0, 0, 1), (0, 1, 0)),
         'Top': ((0, 1, 0), (1, 0, 0), (0, 0, -1)), 'Bottom': ((0, -1, 0), (1, 0, 0), (0, 0, 1))}
LIGHT = {'Front': 0.92, 'Back': 0.8, 'Right': 0.72, 'Left': 0.72, 'Top': 1.06, 'Bottom': 0.5}


def face_image(atlas, part, rface, hair=None, eyes=None, band=None):
    cx, cy = cell_xy(part, R2B[rface])
    cell = atlas[cy * 16:(cy + 1) * 16, cx * 16:(cx + 1) * 16].astype(np.float32)
    layers = []
    if part == 'Head' and hair is not None and rface != 'Bottom':
        i = STRIP_ORDER.index(rface)
        layers.append(hair[:, i * 16:(i + 1) * 16])
    if part == 'Head' and eyes is not None and rface == 'Front':
        layers.append(eyes)
    if part == 'Torso' and band is not None and rface in ('Front', 'Back', 'Left', 'Right'):
        tint = np.array(band, dtype=np.float32) / 255
        b = BAND.astype(np.float32).copy()
        b[..., :3] = b[..., :3] * tint
        layers.append(b)
    for lay in layers:
        a = lay[..., 3:4].astype(np.float32) / 255
        cell[..., :3] = cell[..., :3] * (1 - a) + lay[..., :3].astype(np.float32) * a
    return cell[..., :3]


def render_rig(atlas, cam=(0.75, 0.55, -1.0), scale=46, hair=None, eyes=None, band=None, parts=PARTS, bg=(0, 0, 0, 0)):
    c = np.array(cam, dtype=np.float64)
    c /= np.linalg.norm(c)
    fwd = -c
    r = np.cross(fwd, [0, 1, 0])
    r /= np.linalg.norm(r)
    u = np.cross(r, fwd)
    px = 0.1875
    boxes = []
    for p in parts:
        sz = np.array(SIZE_PX[p]) * px
        ctr = np.array(CENTER_PX[p]) * px
        boxes.append((p, ctr, sz))
    allpts = [ctr + sz / 2 * np.array([sx, sy, sz_]) for (_p, ctr, sz) in boxes for sx in (-1, 1) for sy in (-1, 1)
              for sz_ in (-1, 1)]
    xs = [pt @ r for pt in allpts]
    ys = [-(pt @ u) for pt in allpts]
    W = int((max(xs) - min(xs)) * scale) + 8
    H = int((max(ys) - min(ys)) * scale) + 8
    ox, oy = -min(xs) * scale + 4, -min(ys) * scale + 4
    img = np.zeros((H, W, 4), dtype=np.float32)
    img[...] = np.array(bg, dtype=np.float32) / 255
    zbuf = np.full((H, W), -1e9)
    gy, gx = np.mgrid[0:H, 0:W].astype(np.float64) + 0.5
    for (p, ctr, sz) in boxes:
        for rface, (n, fr, fu) in FRAME.items():
            n, fr, fu = np.array(n, float), np.array(fr, float), np.array(fu, float)
            if n @ c <= 1e-6:
                continue
            half = sz / 2
            hw, hh, hn = abs(fr @ half), abs(fu @ half), abs(n @ half)
            tl = ctr + n * hn - fr * hw + fu * hh
            a = np.array([fr @ r, -(fr @ u)]) * scale * 2 * hw
            b = np.array([-fu @ r, (fu @ u)]) * scale * 2 * hh
            o = np.array([tl @ r * scale + ox, -(tl @ u) * scale + oy])
            M = np.array([[a[0], b[0]], [a[1], b[1]]])
            Mi = np.linalg.inv(M)
            dx, dy = gx - o[0], gy - o[1]
            s = Mi[0, 0] * dx + Mi[0, 1] * dy
            t = Mi[1, 0] * dx + Mi[1, 1] * dy
            m = (s >= 0) & (s < 1) & (t >= 0) & (t < 1)
            depth = (tl + fr * (2 * hw) * s[..., None] - fu * (2 * hh) * t[..., None]) @ c
            m &= depth > zbuf
            tex = face_image(atlas, p, rface, hair, eyes, band) / 255
            iu = np.clip((s * 16).astype(int), 0, 15)
            iv = np.clip((t * 16).astype(int), 0, 15)
            col = tex[iv, iu] * LIGHT[rface]
            img[m, :3] = col[m]
            img[m, 3] = 1
            zbuf[m] = depth[m]
    return Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8), 'RGBA')


def up(arr, k):
    return np.repeat(np.repeat(arr, k, axis=0), k, axis=1)


def save(arr, path, k=1):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    a = up(arr, k) if k > 1 else arr
    mode = 'RGBA' if a.shape[2] == 4 else 'RGB'
    Image.fromarray(a.astype(np.uint8), mode).save(path, optimize=True)


# ── 9. write uploads ────────────────────────────────────────────────────────────────────────
OUT = ARGS.out
manifest = {'note': 'experience-designer fidelity build 1 (2026-10-29). Pack art reused as is (Aiden 2026-10-29). '
                    'Carriers: ReplicatedStorage.Assets.Character.{Skins,Hair,Eyes,Band}.<RowId> and '
                    'ReplicatedStorage.Assets.ItemSkins.<ItemId> (Decal; .Texture holds the id).',
            'transforms': {B2R[f]: (TRANSFORMS[f] or 'none') for f in BFACES},
            'layout': {'atlas': '128x128 art, 8x8 cells of 16', 'cell': 'partIndex*6+faceIndex', 'parts': PARTS,
                       'facesBlender': BFACES, 'facesRoblox': [B2R[f] for f in BFACES], 'hairStripCells': STRIP_ORDER,
                       'NX_NY': {'Skins': [8, 8], 'Hair': [6, 1], 'Eyes': [1, 1], 'Band': [1, 1]},
                       'hiddenFaces': sorted(f'{p}.{f}' for p, f in HIDDEN)},
            'uploads': []}


def add(kind, row, path, size, display=None, fallback=None, carrier=None):
    manifest['uploads'].append({'kind': kind, 'row': row, 'display': display, 'file': os.path.relpath(path, OUT).replace('\\', '/'),
                                'size': size, 'carrier': carrier, 'fallback': fallback})


for k, atlas in SKINS.items():
    save(atlas, os.path.join(OUT, 'art', k + '.png'))
    path = os.path.join(OUT, 'upload', k + '.png')
    save(atlas, path, 4)
    tone = '#' + TONES[k].upper()
    add('Skin', k, path, '512x512', NAMES[k], {'Head': tone, 'Arms': tone, 'Torso': '#00A8A8', 'Legs': '#3A3A9C'},
        f'ReplicatedStorage.Assets.Character.Skins.{k}')
for k, strip in HAIRS.items():
    save(strip, os.path.join(OUT, 'art', k + '.png'))
    path = os.path.join(OUT, 'upload', k + '.png')
    save(strip, path, 4)
    add('Hair', k, path, '384x64', STYLES[k]['name'], {'Color': '#' + STYLES[k]['tones'][0].upper()},
        f'ReplicatedStorage.Assets.Character.Hair.{k}')
for k, cell in EYE_CELLS.items():
    save(cell, os.path.join(OUT, 'art', k + '.png'))
    path = os.path.join(OUT, 'upload', k + '.png')
    save(cell, path, 8)
    add('Eyes', k, path, '128x128', EYES[k][0], {'Color': '#' + EYES[k][1].upper()}, f'ReplicatedStorage.Assets.Character.Eyes.{k}')
save(BAND, os.path.join(OUT, 'art', 'TeamBand.png'))
path = os.path.join(OUT, 'upload', 'TeamBand.png')
save(BAND, path, 32)
add('Band', 'TeamBand', path, '512x512', None, None, 'ReplicatedStorage.Assets.Character.Band.TeamBand')
save(DEBUG, os.path.join(OUT, 'art', 'Skin_Debug.png'))
path = os.path.join(OUT, 'upload', 'Skin_Debug.png')
save(DEBUG, path, 4)
add('Debug', 'Skin_Debug', path, '512x512', None, None, 'ReplicatedStorage.Assets.Character.Debug.Skin_Debug (Studio only, not in Config rows)')
for k, im in ITEMS.items():
    path = os.path.join(OUT, 'upload', 'items', k + '.png')
    save(im, path)
    add('ItemSkin', k, path, '128x128', None, None, f'ReplicatedStorage.Assets.ItemSkins.{k}')
manifest['defaultRows'] = {'Skin': 'Skin_Default', 'Hair': 'Hair_Default (baked, no overlay, no carrier)',
                           'Eyes': 'Eyes_Default (baked, no overlay, no carrier)'}
manifest['defaultFallback'] = {'Head': '#C69680', 'Arms': '#C69680', 'Torso': '#00A8A8', 'Legs': '#3A3A9C', 'Hair': '#3B2A1A'}
with open(os.path.join(OUT, 'manifest.json'), 'w', encoding='utf-8', newline='\n') as f:
    json.dump(manifest, f, indent=1)

# ── 10. previews for the board ──────────────────────────────────────────────────────────────
PV = os.path.join(OUT, 'preview')
os.makedirs(PV, exist_ok=True)
BG = (30, 33, 44)


def sheet(images, labels, path, cols, title):
    w = max(im.size[0] for im in images)
    h = max(im.size[1] for im in images)
    rows = math.ceil(len(images) / cols)
    S = Image.new('RGB', (cols * (w + 20) + 20, rows * (h + 36) + 50), BG)
    d = ImageDraw.Draw(S)
    d.text((20, 16), title, fill=(235, 230, 220))
    for i, (im, lab) in enumerate(zip(images, labels)):
        x = 20 + (i % cols) * (w + 20) + (w - im.size[0]) // 2
        y = 46 + (i // cols) * (h + 36) + (h - im.size[1])
        S.paste(im, (x, y), im)
        d.text((20 + (i % cols) * (w + 20), 46 + (i // cols) * (h + 36) + h + 6), lab, fill=(255, 200, 90))
    S.save(path, optimize=True)


ims, labs = [], []
for k in SKINS:
    ims.append(render_rig(SKINS[k]))
    labs.append(f'{k} ("{NAMES[k]}")')
sheet(ims, labs, os.path.join(PV, 'skins.png'), 6, 'Skins: the pack skin as is ("Classic") plus 5 skin tones; clothes unchanged')
ims, labs = [render_rig(SKINS['Skin_Default'], parts=['Head', 'Torso'], scale=70)], ['Hair_Default (baked)']
for k in HAIRS:
    ims.append(render_rig(SKINS['Skin_Default'], parts=['Head', 'Torso'], scale=70, hair=HAIRS[k]))
    labs.append(k)
ims.append(render_rig(SKINS['Skin_Default'], cam=(-0.6, 0.35, 1.0), parts=['Head', 'Torso'], scale=70, hair=HAIRS['Hair_Blonde']))
labs.append('Hair_Blonde from behind')
sheet(ims, labs, os.path.join(PV, 'hair.png'), 5, 'Hair overlays on the Classic skin (5 head-face Textures, ZIndex 2)')
ims, labs = [], []
for k, cell in [('Eyes_Default', None)] + list(EYE_CELLS.items()):
    fimg = face_image(SKINS['Skin_Default'], 'Head', 'Front', eyes=cell)
    ims.append(Image.fromarray(up(fimg.astype(np.uint8), 10), 'RGB').convert('RGBA'))
    labs.append(k)
sheet(ims, labs, os.path.join(PV, 'eyes.png'), 6, 'Eyes overlays (Head Front, ZIndex 3)')
ims, labs = [], []
for team, col in (('Red', (210, 60, 52)), ('Blue', (63, 99, 216)), ('Green', (79, 166, 58)), ('Yellow', (242, 197, 49))):
    ims.append(render_rig(SKINS['Skin_Tan'], hair=HAIRS['Hair_ShortBlack'], band=col))
    labs.append(f'TeamBand {team}')
ims.append(render_rig(SKINS['Skin_Deep'], hair=HAIRS['Hair_CurlyBlack'], eyes=EYE_CELLS['Eyes_Amber']))
labs.append('Deep + Curly + Amber')
ims.append(render_rig(SKINS['Skin_Fair'], hair=HAIRS['Hair_Ginger'], eyes=EYE_CELLS['Eyes_Green']))
labs.append('Fair + Ginger + Green')
sheet(ims, labs, os.path.join(PV, 'band-and-combos.png'), 6, 'Team band (Texture.Color3 tint) and look combos')
ims = [render_rig(DEBUG, cam=cam, scale=60) for cam in ((0.75, 0.55, -1.0), (-0.75, 0.55, 1.0), (-0.75, 0.55, -1.0))]
sheet(ims, ['front-right', 'back-left', 'front-left'], os.path.join(PV, 'debug.png'), 3,
      'Skin_Debug as this renderer assumes Roblox maps it: every label must read upright and unmirrored in Studio too')
ims, labs = [], []
for k in ['DiamondSword', 'DiamondPickaxe', 'Bow']:
    ims.append(Image.open(os.path.join(ARGS.pack, 'textures', f'Item_{k}.png')).convert('RGBA'))
    labs.append(f'{k} (pack, as is)')
for k, im in ITEMS.items():
    ims.append(Image.fromarray(im, 'RGBA'))
    labs.append(k)
sheet(ims, labs, os.path.join(PV, 'items.png'), 5, 'Held items: pack sprites and tier recolours (ItemSkins carriers)')

# ── 11. look icons -> atlas v3 ──────────────────────────────────────────────────────────────
OUTLINE = (12, 14, 20, 255)


def outline(im):
    src_ = im.copy().load()
    px = im.load()
    for y in range(16):
        for x in range(16):
            if src_[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < 16 and 0 <= ny < 16 and src_[nx, ny][3] > 0 and src_[nx, ny] != OUTLINE:
                        px[x, y] = OUTLINE
                        break
    return im


def head_px(atlas, rface, hair=None, eyes=None):
    """8x8 head-pixel face (cell is 16 = 2 per head pixel)."""
    f = face_image(atlas, 'Head', rface, hair, eyes)
    return f[::2, ::2]


def icon_head(atlas, hair=None, eyes=None):
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
    px = im.load()
    front = head_px(atlas, 'Front', hair, eyes)
    side = head_px(atlas, 'Left', hair, eyes)  # the character's left shows on the viewer's right
    top = head_px(atlas, 'Top', hair, eyes)

    def put(x, y, c, f):
        px[x, y] = tuple(int(min(255, v * f)) for v in c) + (255,)

    for y in range(8):
        for x in range(8):
            put(2 + x, 6 + y, front[y][x], 1.0)
    for d in range(4):
        for y in range(8):
            put(10 + d, 5 - d + y, side[y][2 * d], 0.76)  # Left face: column 0 = front
        for x in range(8):
            put(3 + d + x, 5 - d, top[2 * d][7 - x], 1.1)  # Top: row 0 = front edge; +X (char right) on the left
    return outline(im)


def icon_bust(atlas):
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
    px = im.load()
    head = head_px(atlas, 'Front')
    torso = face_image(atlas, 'Torso', 'Front')
    ra = face_image(atlas, 'RightArm', 'Front')
    la = face_image(atlas, 'LeftArm', 'Front')
    for y in range(8):
        for x in range(8):
            px[4 + x, 1 + y] = tuple(int(v) for v in head[y][x]) + (255,)
    for y in range(6):
        sy = int(y * 16 / 12)  # torso face: 12 px tall in 16 rows
        for x in range(8):
            px[4 + x, 9 + y] = tuple(int(v) for v in torso[sy][x * 2]) + (255,)
        for x in range(2):
            px[2 + x, 9 + y] = tuple(int(v * 0.9) for v in ra[sy][x * 8 + 4]) + (255,)
            px[12 + x, 9 + y] = tuple(int(v * 0.9) for v in la[sy][x * 8 + 4]) + (255,)
    return outline(im)


def icon_eyes(atlas, eyes):
    f = face_image(atlas, 'Head', 'Front', eyes=eyes)
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
    px = im.load()
    for y in range(1, 15):
        for x in range(1, 15):
            px[x, y] = tuple(int(v) for v in f[y][x]) + (255,)
    return outline(im)


ICONS = {}
for k in SKINS:
    ICONS['Cos_' + k] = icon_bust(SKINS[k])
ICONS['Cos_Hair_Default'] = icon_head(SKINS['Skin_Default'])
for k in HAIRS:
    ICONS['Cos_' + k] = icon_head(SKINS['Skin_Default'], hair=HAIRS[k])
ICONS['Cos_Eyes_Default'] = icon_eyes(SKINS['Skin_Default'], None)
for k in EYE_CELLS:
    ICONS['Cos_' + k] = icon_eyes(SKINS['Skin_Default'], EYE_CELLS[k])

IC = ARGS.icons
meta = json.load(open(os.path.join(IC, 'icons.json'), encoding='utf-8'))
atlas_v2 = Image.open(os.path.join(IC, 'atlas.png')).convert('RGBA')
cell, cols = meta['cell'], meta['cols']
taken = {(v['atlas']['x'] // cell, v['atlas']['y'] // cell) for v in meta['icons'].values()}
free = []
i = 0
while len(free) < len(ICONS):
    cxy = (i % cols, i // cols)
    if cxy not in taken:
        free.append(cxy)
    i += 1
rows_needed = max(meta['size'][1] // cell, max(y for _x, y in free) + 1)
atlas_v3 = Image.new('RGBA', (cols * cell, rows_needed * cell), (0, 0, 0, 0))
atlas_v3.paste(atlas_v2, (0, 0))
os.makedirs(os.path.join(IC, '16'), exist_ok=True)
os.makedirs(os.path.join(IC, '64'), exist_ok=True)
for (k, im), (cx, cy) in zip(ICONS.items(), free):
    im.save(os.path.join(IC, '16', k + '.png'))
    big = im.resize((cell, cell), Image.NEAREST)
    big.save(os.path.join(IC, '64', k + '.png'))
    atlas_v3.paste(big, (cx * cell, cy * cell))
    meta['icons'][k] = {'file': '64/' + k + '.png', 'atlas': {'x': cx * cell, 'y': cy * cell, 'w': cell, 'h': cell}}
meta['atlas'] = 'atlas-v3.png'
meta['size'] = [atlas_v3.size[0], atlas_v3.size[1]]
meta['version'] = 3
atlas_v3.save(os.path.join(IC, 'atlas-v3.png'), optimize=True)
with open(os.path.join(IC, 'icons-v3.json'), 'w', encoding='utf-8', newline='\n') as f:
    json.dump(meta, f, indent=1)
iconsheet = Image.new('RGBA', (len(ICONS) * 72, 72), BG + (255,))
for n, im in enumerate(ICONS.values()):
    iconsheet.paste(im.resize((64, 64), Image.NEAREST), (n * 72 + 4, 4))
iconsheet.save(os.path.join(PV, 'look-icons.png'))
print('skins', len(SKINS), 'hair', len(HAIRS), 'eyes', len(EYE_CELLS), 'items', len(ITEMS), 'icons', len(ICONS),
      'atlas v3', atlas_v3.size, 'uploads', len(manifest['uploads']))
