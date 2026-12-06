"""Textured isometric close-ups for the hub board (experience-designer, 2026-10-29).

The shared voxel renderer (shared-assets/voxel/tools/render_iso.py) flat-shades colours; this one maps the 16 px block
textures onto every visible face, one block = one texture, to show what the MaterialVariants will look like.

    python render_textured.py <textures/16 dir> <out dir>

Scenes are built here in block units (1 block = 3 studs in game): a hub corner and a Bed Wars home island.
Faces drawn: top (+Y), west (-X) and south (-Z), seen from the south-west, shaded 1.0 / 0.82 / 0.66.
"""
import os
import sys

from PIL import Image, ImageDraw

TEXDIR, OUT = sys.argv[1], sys.argv[2]
_cache = {}


def tex(name):
    # 'VW_Wool*#d23c34' = the light texture multiplied by a Part.Color, as Roblox tints a MaterialVariant
    if name not in _cache:
        base, _, tint = name.partition('*')
        im = Image.open(os.path.join(TEXDIR, base + '.png')).convert('RGB')
        if tint:
            t = [int(tint[i:i + 2], 16) / 255 for i in (1, 3, 5)]
            im = Image.merge('RGB', [ch.point(lambda v, k=k: int(v * k)) for ch, k in zip(im.split(), t)])
        _cache[name] = im
    return _cache[name]


def shade(im, f):
    return im.point(lambda v: int(v * f))


# block kinds: name -> (side, top, bottom)
KIND = {
    'grass': ('VW_Grass', 'GrassTop', 'VW_Dirt'), 'dirt': ('VW_Dirt',) * 3, 'stone': ('VW_Stone',) * 3, 'bricks': ('StoneBricks',) * 3,
    'cobble': ('VW_Cobble',) * 3, 'oaklog': ('VW_Log', 'OakLogEnd', 'OakLogEnd'), 'maplelog': ('MapleLogSide', 'MapleLogEnd', 'MapleLogEnd'),
    'oak': ('VW_Wood',) * 3, 'maple': ('MaplePlanks',) * 3, 'birchlog': ('BirchLogSide', 'BirchLogEnd', 'BirchLogEnd'),
    'lo': ('VW_Leaves*#e8742a',) * 3, 'ly': ('VW_Leaves*#f5b82e',) * 3, 'lr': ('VW_Leaves*#d4502e',) * 3, 'lamp': ('Lamp',) * 3,
    'shelf': ('Bookshelf', 'VW_Wood', 'VW_Wood'), 'counter': ('CounterSide', 'CounterTop', 'VW_Wood'),
    'wr': ('VW_Wool*#d23c34',) * 3, 'ww': ('VW_Wool',) * 3, 'wb': ('VW_Wool*#3f63d8',) * 3, 'end': ('VW_EndStone',) * 3,
    'obs': ('VW_Obsidian',) * 3, 'glass': ('GlassClear',) * 3, 'bed': ('VW_Bed*#d23c34',) * 3,
    'gen': ('VW_Cobble', 'IronGenerator', 'VW_Cobble'), 'gold': ('GoldOre',) * 3, 'tnt': ('TntSide', 'TntTop', 'TntTop'),
    'chest': ('VW_Chest', 'VW_Wood', 'VW_Wood'), 'sand': ('VW_Sand',) * 3, 'diamond': ('DiamondOre',) * 3,
}


def render(blocks, out, S=36, pad=24):
    occ = {(x, y, z): k for (x, y, z, k) in blocks}

    def proj(x, y, z):
        return ((x - z) * S * 0.866, -(y * S) - (x + z) * S * 0.5)

    pts = [proj(x + dx, y + dy, z + dz) for (x, y, z) in occ for dx in (0, 1) for dy in (0, 1) for dz in (0, 1)]
    minx, maxx = min(p[0] for p in pts), max(p[0] for p in pts)
    miny, maxy = min(p[1] for p in pts), max(p[1] for p in pts)
    W, H = int(maxx - minx) + 2 * pad, int(maxy - miny) + 2 * pad
    canvas = Image.new('RGBA', (W, H), (0, 0, 0, 0))

    def scr(x, y, z):
        px, py = proj(x, y, z)
        return (px - minx + pad, py - miny + pad)

    def face(img, o, u, v):
        # paste texture so that texel (0,0) sits at screen o, +16 texels along u and v
        quad = [o, (o[0] + u[0], o[1] + u[1]), (o[0] + u[0] + v[0], o[1] + u[1] + v[1]), (o[0] + v[0], o[1] + v[1])]
        bx0, by0 = int(min(p[0] for p in quad)) - 1, int(min(p[1] for p in quad)) - 1
        bx1, by1 = int(max(p[0] for p in quad)) + 2, int(max(p[1] for p in quad)) + 2
        det = u[0] * v[1] - u[1] * v[0]
        ia, ib = v[1] / det, -v[0] / det
        ic, id_ = -u[1] / det, u[0] / det
        # output (X,Y) relative to bbox -> screen (X+bx0, Y+by0) -> texel 16*inv(M)*(p - o)
        ox, oy = bx0 - o[0], by0 - o[1]
        a, b = 16 * ia, 16 * ib
        c = 16 * (ia * ox + ib * oy)
        d, e = 16 * ic, 16 * id_
        f = 16 * (ic * ox + id_ * oy)
        w, h = bx1 - bx0, by1 - by0
        patch = img.transform((w, h), Image.AFFINE, (a, b, c, d, e, f), resample=Image.NEAREST)
        mask = Image.new('L', (w, h), 0)
        ImageDraw.Draw(mask).polygon([(p[0] - bx0, p[1] - by0) for p in quad], fill=255, outline=255)
        canvas.paste(patch, (bx0, by0), mask)

    order = sorted(occ, key=lambda p: (-(p[0] + p[2]), p[1]))
    for (x, y, z) in order:
        side, top, _ = KIND[occ[(x, y, z)]]
        if (x, y + 1, z) not in occ:
            face(tex(top), scr(x, y + 1, z + 1), (S * 0.866, S * 0.5), (S * 0.866, -S * 0.5))
            # top: origin at the north-west corner, u east (+x), v south (-z)
            pass
        if (x - 1, y, z) not in occ:
            o = scr(x, y + 1, z + 1)
            face(shade(tex(side), 0.82), o, (S * 0.866, S * 0.5), (0, S))
        if (x, y, z - 1) not in occ:
            o = scr(x, y + 1, z)
            face(shade(tex(side), 0.66), o, (S * 0.866, -S * 0.5), (0, S))
    canvas.save(out)
    print(out, canvas.size, len(occ), 'blocks')


def box(L, x0, y0, z0, x1, y1, z1, k):
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            for z in range(z0, z1 + 1):
                L.append((x, y, z, k))


def tree(L, x, y, z, log='oaklog'):
    box(L, x, y, z, x, y + 3, z, log)
    for (dy, r, k) in ((4, 2, 'lr'), (5, 2, 'lo'), (6, 1, 'ly'), (7, 0, 'ly')):
        for dx in range(-r, r + 1):
            for dz in range(-r, r + 1):
                if abs(dx) == r and abs(dz) == r and r > 0:
                    continue
                L.append((x + dx, y + dy, z + dz, k))
    L.append((x - 1, y + 5, z - 2, 'ly'))


def dedupe(L):
    d = {}
    for (x, y, z, k) in L:
        d[(x, y, z)] = k
    return [(x, y, z, k) for (x, y, z), k in d.items()]


# ── scene 1: hub corner ─────────────────────────────────────────────────────────────────────
L = []
box(L, 0, -2, 0, 11, -2, 9, 'stone')
box(L, 0, -1, 0, 11, -1, 9, 'dirt')
box(L, 0, 0, 0, 11, 0, 9, 'grass')
box(L, 4, 0, 0, 6, 0, 9, 'bricks')  # path
box(L, 7, 0, 5, 11, 0, 9, 'oak')  # stall floor
box(L, 8, 1, 6, 11, 1, 6, 'counter')
box(L, 8, 1, 9, 11, 2, 9, 'shelf')
for (x, z) in ((7, 9), (7, 5)):
    box(L, x, 1, z, x, 4, z, 'maplelog')
box(L, 7, 5, 5, 11, 5, 9, 'wr')
for x in range(7, 12, 2):
    box(L, x, 5, 5, x, 5, 9, 'ww')
box(L, 3, 1, 2, 3, 2, 2, 'oaklog')
L.append((3, 3, 2, 'lamp'))
tree(L, 1, 1, 7)
L.append((2, 1, 1, 'chest'))
render(dedupe(L), os.path.join(OUT, 'Textured_HubCorner.png'))

# ── scene 2: Bed Wars home island ───────────────────────────────────────────────────────────
L = []
for y, r in ((-3, 2), (-2, 3), (-1, 4)):
    box(L, 5 - r, y, 5 - r, 5 + r, y, 5 + r, 'stone' if y < -1 else 'dirt')
L.append((3, -2, 4, 'gold'))
L.append((6, -3, 5, 'diamond'))
box(L, 1, 0, 1, 9, 0, 9, 'grass')
# bed with a defence: end stone shell, wool, glass
box(L, 3, 1, 4, 7, 2, 6, 'end')
box(L, 4, 1, 4, 6, 1, 6, 'ww')
box(L, 4, 1, 5, 5, 1, 5, 'bed')
box(L, 4, 2, 5, 5, 2, 5, 'glass')
box(L, 3, 3, 4, 7, 3, 6, 'obs')
box(L, 3, 1, 1, 4, 1, 2, 'gen')
L.append((8, 1, 2, 'tnt'))
box(L, 0, 0, 5, 0, 0, 5, 'wr')
box(L, -4, 0, 5, -1, 0, 5, 'wr')  # wool bridge heading west
L.append((-3, 1, 5, 'wb'))
tree(L, 8, 1, 8, 'birchlog')
render(dedupe(L), os.path.join(OUT, 'Textured_BedWarsIsland.png'))
