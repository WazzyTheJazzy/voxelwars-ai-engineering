"""VoxelWars voxel models: every item, chest, hat and cape as a blocky mesh on one shared palette texture.

Run headless (no Blender MCP, no Meshy):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/models/make_voxels.py

Output (contract: ui/CONTRACT-voxel3d.md section 1):
  art/models/voxel_palette.png            one 1024 px texture, 32 px cells: a padded face with a soft edge, and a stud variant
  art/models/batch-<n>.fbx                about 30 meshes per import; every FBX object is named exactly its key
  art/models/manifest.json                per mesh { key, batch, kind, voxels, sizeStuds, centre, tris, parent?, part?, points? }
  art/models/contact-sheet[-n].png        every model at a three-quarter angle, labelled with its key
  art/models/hero-chests.png              both chests large, closed and open
  world/41_file_models.luau               generated filing chunk (run in Studio after each import)

Environment switches:
  VW_VOX_NO_RENDER=1   skip the sheets (regenerates palette, FBX, manifest and the filing chunk only)
  VW_VOX_DEBUG=<dir>   also write close-ups of the chests, and a small-icon sheet at full and at 256 px palette, into <dir>
  VW_VOX_REPORT=<file> also write a JSON summary: colours, triangle counts, how each model was made and why

Axes. Authored grids use x = viewer's right, y = depth away from the viewer, z = up, and every model's front is at low y.
Meshes are written in an "export pose" (authored turned 180 degrees about z) so the FBX can use the plain Y-up, -Z-forward
settings with baked transforms: in Roblox a model's front faces -Z (its LookVector), +Y is up. Manifest numbers are Roblox axes.

Three sources of models:
  auto    the 16x16 icon with its black outline dropped; each pixel gets depth from its distance to the silhouette edge,
          mirrored front and back (slim blades stay slim, a coin or a heart comes out plump)
  redraw  a new front-on pixel drawing through the same inflate, for icons whose art does not survive inflating
  hand    a voxel grid built in code, for anything that is really a 3D shape or is drawn at a fake three-quarter angle

Everything is deterministic: re-running gives the same meshes and the same palette, unless the models themselves change.

The palette is append-only. Imported meshes keep their UVs for good, so an uploaded cell can never move or change: art/models/frozen.json
holds the cell table, and every run checks those cells against art/models/voxel_palette_v1.png and each imported mesh against its digest,
and stops if either differs. New colours go in new cells at the end, so a new colour needs the palette uploaded again.
"""
import ast
import hashlib
import json
import math
import os
import random
import re
import tempfile

import bpy
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
ART = os.path.join(GAME, "art")
OUT = os.path.join(ART, "models")
TEX16 = os.path.join(ART, "textures", "16")
ICON_JSON = os.path.join(ART, "icons", "icons-v3.json")
ICON_ATLAS = os.path.join(ART, "icons", "atlas-v3.png")
ICON_ITEMS = os.path.join(ART, "icons", "items")
META = os.path.join(GAME, "src-mirror", "ReplicatedStorage", "Shared", "MetaConfig.luau")
FILE_CHUNK = os.path.join(GAME, "world", "41_file_models.luau")
UPLOADED = os.path.join(ART, "uploaded-voxel.json")
FROZEN = os.path.join(OUT, "frozen.json")
PALETTE_V1 = os.path.join(OUT, "voxel_palette_v1.png")

VOX = 0.2  # studs per voxel on the items and the chests
RIG = 0.1875  # studs per voxel on the hats and the cape: one pixel of the 6-stud character
PLACE_GUARD = "assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)"

CELL = 32  # palette cell, pixels
PAD = 2  # padding on each side of a cell; UVs never leave the inner square
PAL = 1024

MAX_TRIS_AUTO = 3000
MAX_TRIS_CHEST = 8000

CHEST_W, CHEST_D, CHEST_SEAM, CHEST_TOP = 30, 20, 13, 23  # voxels: 6 x 4 x 4.6 studs, lid seam at 2.6


def load_colourways():
    """COLOURWAYS is read from make_chest.py so the voxel chest and the 2D chest art can never drift apart."""
    path = os.path.join(GAME, "tools", "ui-art", "make_chest.py")
    tree = ast.parse(open(path, encoding="utf-8").read())
    for node in tree.body:
        if isinstance(node, ast.Assign) and getattr(node.targets[0], "id", "") == "COLOURWAYS":
            return ast.literal_eval(node.value)
    raise RuntimeError("COLOURWAYS not found in make_chest.py")


COLOURWAYS = load_colourways()


# ─── Colour helpers ──────────────────────────────────────────────────────────


def hx(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def clamp8(v):
    return max(0, min(255, int(round(v))))


def shade(c, f):
    return (clamp8(c[0] * f), clamp8(c[1] * f), clamp8(c[2] * f))


def mix(a, b, t):
    return (clamp8(a[0] + (b[0] - a[0]) * t), clamp8(a[1] + (b[1] - a[1]) * t), clamp8(a[2] + (b[2] - a[2]) * t))


def col(c):
    return hx(c) if isinstance(c, str) else c


def tint(level):
    """A cell with no colour of its own: black at this percent alpha, so MeshPart.Color shows through and tints it."""
    return (-1, level, 0)


def is_tint(c):
    return c[0] < 0


GOLD, GEMC, XP = hx("#f5c033"), hx("#2fcf72"), hx("#5fd35a")
WHITE, IRON, WOOD, DWOOD = hx("#f4f5fa"), hx("#d8d8d8"), hx("#a8743f"), hx("#6e4527")
BRIGHT_IRON, DIAMOND, STONE = hx("#e6e6ee"), hx("#5ae6e6"), hx("#9a9aa2")
RED = hx("#e0433a")
RAR = {
    "Common": hx("#b8b8b8"), "Uncommon": hx("#7fdc6a"), "Rare": hx("#4ea3ff"),
    "Epic": hx("#b26cff"), "Legendary": hx("#ffb02e"), "Mythic": hx("#ff5a8a"),
}


# ─── Grid and faces ──────────────────────────────────────────────────────────

DIRS = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
UP, DOWN = 4, 5
FACE = [
    [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)],
    [(0, 1, 0), (0, 0, 0), (0, 0, 1), (0, 1, 1)],
    [(1, 1, 0), (0, 1, 0), (0, 1, 1), (1, 1, 1)],
    [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)],
    [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)],
    [(0, 1, 0), (1, 1, 0), (1, 0, 0), (0, 0, 0)],
]


class Grid:
    def __init__(self, stud=False, merge=None):
        self.v = {}
        self.face = {}  # (x, y, z, dir) -> colour, when one face of a voxel differs
        self.stud = stud  # False, True or f(x, y, z, colour) -> bool: up faces that carry a stud
        self.merge = merge  # f(x, y, z, dir, colour) -> bool: faces merged into flat quads (hidden or plain surfaces)

    def set(self, x, y, z, c):
        self.v[(x, y, z)] = col(c)

    def box(self, x0, x1, y0, y1, z0, z1, c):
        fn = c if callable(c) else None
        c = None if fn else col(c)
        for x in range(x0, x1):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    self.v[(x, y, z)] = col(fn(x, y, z)) if fn else c

    def clear(self, x0, x1, y0, y1, z0, z1):
        for x in range(x0, x1):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    self.v.pop((x, y, z), None)

    def add(self, other, dx=0, dy=0, dz=0):
        for (x, y, z), c in other.v.items():
            self.v[(x + dx, y + dy, z + dz)] = c
        for (x, y, z, d), c in other.face.items():
            self.face[(x + dx, y + dy, z + dz, d)] = c
        return self


def greedy(cells):
    """Merge a dict {(u, v): colour} into rectangles of one colour."""
    out, used = [], set()
    for (u, v) in sorted(cells):
        if (u, v) in used:
            continue
        c = cells[(u, v)]
        w = 1
        while (u + w, v) in cells and (u + w, v) not in used and cells[(u + w, v)] == c:
            w += 1
        h = 1
        while all((u + i, v + h) in cells and (u + i, v + h) not in used and cells[(u + i, v + h)] == c for i in range(w)):
            h += 1
        for i in range(w):
            for j in range(h):
                used.add((u + i, v + j))
        out.append((u, v, w, h, c))
    return out


def faces_of(g):
    """Exposed faces only: [(corners, colour, kind)], kind is plain, stud or flat (a merged quad using a cell's flat centre)."""
    faces = []
    merged = {}
    for (x, y, z), c0 in g.v.items():
        for di, d in enumerate(DIRS):
            if (x + d[0], y + d[1], z + d[2]) in g.v:
                continue
            c = g.face.get((x, y, z, di), c0)
            if g.merge and g.merge(x, y, z, di, c):
                axis = 0 if d[0] else (1 if d[1] else 2)
                other = [a for a in (0, 1, 2) if a != axis]
                p = (x, y, z)
                merged.setdefault((di, p[axis]), {})[(p[other[0]], p[other[1]])] = c
                continue
            corners = [(x + o[0], y + o[1], z + o[2]) for o in FACE[di]]
            stud = di == UP and g.stud and (g.stud is True or g.stud(x, y, z, c))
            faces.append((corners, c, "stud" if stud else "plain"))
    for (di, plane), cells in merged.items():
        d = DIRS[di]
        axis = 0 if d[0] else (1 if d[1] else 2)
        a, b = [i for i in (0, 1, 2) if i != axis]
        for (u, v, w, h, c) in greedy(cells):
            corners = []
            for o in FACE[di]:
                p = [0, 0, 0]
                p[axis] = plane + o[axis]
                p[a] = u + o[a] * w
                p[b] = v + o[b] * h
                corners.append(tuple(p))
            faces.append((corners, c, "flat"))
    return faces


# ─── Source art ──────────────────────────────────────────────────────────────


def load_image(path):
    img = bpy.data.images.load(path, check_existing=False)
    img.alpha_mode = "STRAIGHT"
    img.colorspace_settings.name = "sRGB"
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    arr = np.round(buf.reshape(h, w, 4)[::-1] * 255).astype(np.int32)  # row 0 at the top
    return arr


class Art:
    atlas = None
    rects = None
    tex = {}

    @classmethod
    def icon(cls, key):
        """16x16 rows, top down, of (r, g, b, a)."""
        path = os.path.join(ICON_ITEMS, key + ".png")
        if cls.atlas is None:
            cls.atlas = load_image(ICON_ATLAS)
            cls.rects = json.load(open(ICON_JSON, encoding="utf-8"))["icons"]
        if key in cls.rects:
            r = cls.rects[key]["atlas"]
            sub = cls.atlas[r["y"] : r["y"] + r["h"], r["x"] : r["x"] + r["w"]]
        elif os.path.exists(path):
            sub = load_image(path)
        else:
            raise KeyError("no source art for " + key)
        step = sub.shape[0] // 16
        return [[tuple(int(v) for v in sub[y * step + step // 2, x * step + step // 2]) for x in range(16)] for y in range(16)]

    @classmethod
    def block(cls, name):
        """16x16 rows, top down, of (r, g, b), from art/textures/16."""
        if name not in cls.tex:
            a = load_image(os.path.join(TEX16, name + ".png"))
            cls.tex[name] = [[tuple(int(v) for v in a[y, x, :3]) for x in range(16)] for y in range(16)]
        return cls.tex[name]


def strip_outline(px, holes=False):
    """Remove the black sticker outline: outline-coloured pixels reached from the transparent outside. Interior detail stays.
    With holes=True every outline-coloured pixel goes, for art whose enclosed counters were filled black (the letters)."""
    n = len(px)

    def is_line(c):
        return c[3] > 0 and abs(c[0] - 12) <= 3 and abs(c[1] - 14) <= 3 and abs(c[2] - 20) <= 3

    stack, seen = [], set()
    for y in range(n):
        for x in range(n):
            if px[y][x][3] == 0 or ((x in (0, n - 1) or y in (0, n - 1)) and is_line(px[y][x])):
                stack.append((x, y))
                seen.add((x, y))
    while stack:
        x, y = stack.pop()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < n and 0 <= ny < n and (nx, ny) not in seen and is_line(px[ny][nx]):
                seen.add((nx, ny))
                stack.append((nx, ny))
    return [[(0, 0, 0, 0) if ((x, y) in seen or (holes and is_line(px[y][x]))) else px[y][x] for x in range(n)] for y in range(n)]


def rows_to_px(rows, legend):
    """A pixel drawing: rows of characters, '.' empty, the legend gives the colours."""
    w = max(len(r) for r in rows)
    px = []
    for row in rows:
        out = []
        for i in range(w):
            ch = row[i] if i < len(row) else "."
            if ch == ".":
                out.append((0, 0, 0, 0))
            else:
                c = col(legend[ch])
                out.append((c[0], c[1], c[2], 255))
        px.append(out)
    return px


def edge_distance(px):
    """Distance of every opaque pixel to the nearest pixel that is not (the grid's outside counts as empty)."""
    h, w = len(px), len(px[0])
    empty = [(x, y) for y in range(-1, h + 1) for x in range(-1, w + 1) if not (0 <= x < w and 0 <= y < h and px[y][x][3] > 0)]
    dist = {}
    for y in range(h):
        for x in range(w):
            if px[y][x][3] > 0:
                dist[(x, y)] = min(math.hypot(x - ex, y - ey) for ex, ey in empty)
    return dist


def inflate(px, a=1.2, hmax=4, hmin=1, into=None, x0=0, z0=0, yc=0, half_of=None, row_shade=0.0):
    """Give each pixel a half-thickness from its distance to the silhouette edge, mirrored front and back."""
    g = into if into is not None else Grid()
    h = len(px)
    dist = edge_distance(px)
    for (x, y), d in dist.items():
        half = max(hmin, min(hmax, int(round(a * math.sqrt(d)))))
        c = px[y][x][:3]
        if half_of:
            half = half_of(x, y, c, half)
        if row_shade:
            c = shade(c, 1 + row_shade * (0.5 - y / max(1, h - 1)) * 2)
        for t in range(-half, max(half, 1)):
            g.set(x0 + x, yc + t, z0 + (h - 1 - y), c)
    return g


def emboss(g, rows, x0, ztop, colour, both=True):
    """Lay a pixel drawing on the model's surface, one voxel proud, following its contour; mirrored on the back."""
    columns = {}
    for (x, y, z) in g.v:
        lo, hi = columns.get((x, z), (y, y))
        columns[(x, z)] = (min(lo, y), max(hi, y))
    all_y = [y for (_, y, _) in g.v]
    lo_all, hi_all = min(all_y), max(all_y)
    c = col(colour)
    for r, row in enumerate(rows):
        for k, ch in enumerate(row):
            if ch != "#":
                continue
            x, z = x0 + k, ztop - r
            lo, hi = columns.get((x, z), (lo_all + 1, hi_all - 1))
            g.set(x, lo - 1, z, c)
            if both:
                g.set(x, hi + 1, z, c)
    return g


def stamp(g, rows, legend, x0, ztop, y0=0, thick=2):
    """Flat pixel drawing standing in the x-z plane, `thick` voxels deep from y0."""
    for r, row in enumerate(rows):
        for c, ch in enumerate(row):
            if ch in ". ":
                continue
            colour = col(legend[ch])
            for t in range(thick):
                g.set(x0 + c, y0 + t, ztop - r, colour)
    return g


def ball(g, cx, cy, cz, r, fn, squash=1.0):
    for x in range(int(cx - r - 1), int(cx + r + 2)):
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for z in range(int(cz - r - 1), int(cz + r + 2)):
                dx, dy, dz = x + 0.5 - cx, y + 0.5 - cy, (z + 0.5 - cz) / squash
                if dx * dx + dy * dy + dz * dz <= r * r:
                    g.set(x, y, z, fn(dx / r, dy / r, dz / r, x, y, z))
    return g


# ─── Blocks and block-like shapes ────────────────────────────────────────────


def sample_tex(tex, u, v):
    """u, v in 0..1, v from the top."""
    if callable(tex):
        return col(tex(u, v))
    return tex[min(15, int(v * 16))][min(15, int(u * 16))]


def cube(side, top=None, bottom=None, n=14, stud=True, grid=None, at=(0, 0, 0)):
    """A real block: only the surface voxels, each face sampling its own texture."""
    top = top or side
    bottom = bottom or top
    g = grid if grid is not None else Grid(stud=stud, merge=lambda x, y, z, di, c: di == DOWN)
    ox, oy, oz = at
    for x in range(n):
        for y in range(n):
            for z in range(n):
                k = (ox + x, oy + y, oz + z)
                if not (x in (0, n - 1) or y in (0, n - 1) or z in (0, n - 1)):
                    g.v[k] = (128, 128, 128)  # solid inside: its faces are all hidden and removed
                    continue
                fu, fv = (x + 0.5) / n, 1 - (z + 0.5) / n
                ry = (y + 0.5) / n
                base = None
                if x == n - 1:
                    base = sample_tex(side, ry, fv)
                    g.face[k + (0,)] = base
                if x == 0:
                    base = sample_tex(side, 1 - ry, fv)
                    g.face[k + (1,)] = base
                if y == n - 1:
                    base = sample_tex(side, 1 - fu, fv)
                    g.face[k + (2,)] = base
                if y == 0:
                    base = sample_tex(side, fu, fv)
                    g.face[k + (3,)] = base
                if z == n - 1:
                    base = sample_tex(top, fu, 1 - ry)
                    g.face[k + (4,)] = base
                if z == 0:
                    base = sample_tex(bottom, fu, 1 - ry)
                    g.face[k + (5,)] = base
                g.v[k] = base
    return g


def block_key(name, **kw):
    t = Art.block(name)
    return lambda: cube(t, **kw)


def glass_face(u, v):
    edge = u < 0.09 or u > 0.91 or v < 0.09 or v > 0.91
    if edge:
        return "#8fc4e8"
    s = (u + v) * 8
    if 5.0 < s < 6.2 or 8.6 < s < 9.2:
        return "#ffffff"
    return "#c8e6ff"


def ingot(g, ox, oy, oz, L, W, H, c):
    """A cast bar: long flat top, ends sloping more than the sides. Each layer a touch brighter toward the top."""
    insets_x = [0, 0, 1, 1, 2, 2]
    insets_y = [0, 0, 0, 1, 1, 1]
    for h in range(H):
        ix, iy = insets_x[h], insets_y[h]
        f = 0.72 + 0.46 * h / max(1, H - 1)
        g.box(ox + ix, ox + L - ix, oy + iy, oy + W - iy, oz + h, oz + h + 1, shade(c, f))
    # A bright stroke along the top, the one thing that says metal rather than a brick.
    h = H - 1
    ix, iy = insets_x[h], insets_y[h]
    g.box(ox + ix + 1, ox + L - ix - 2, oy + iy, oy + iy + 1, oz + h, oz + h + 1, shade(c, 1.42))
    return g


def res_ingot(c):
    def build():
        g = Grid()
        ingot(g, 0, 0, 0, 14, 7, 5, c)
        return g
    return build


def m_gem(c):
    """The classic side-on cut: flat table, girdle, a point at the bottom, thick in the middle. The silhouette says gem."""
    def build():
        base = col(c)
        light, table, dark, deep = mix(base, hx("#ffffff"), 0.62), mix(base, hx("#ffffff"), 0.3), shade(base, 0.8), shade(base, 0.62)
        rows = [
            "...TTTTTTTTTT...",
            "..TLLTTTTTTTDT..",
            ".TLLLTTTTTTDDDT.",
            "TLLLLTTTTTTDDDDT",
            "BBBBBBBBBBBBBBBB",
            ".MMLLLLMMMMXXXX.",
            "..MMLLLMMMMXXX..",
            "...MMLLMMMXXX...",
            "....MMLMMMXX....",
            ".....MMMMXX.....",
            "......MMXX......",
            ".......MX.......",
        ]
        legend = {"T": table, "L": light, "D": base, "B": dark, "M": base, "X": deep}
        g = inflate(rows_to_px(rows, legend), a=1.4, hmax=3)
        return g
    return build


PLUS = ["..##..", "..##..", "######", "######", "..##..", "..##.."]
UP_ARROW = ["...#...", "..###..", ".#####.", "#######", "..###..", "..###..", "..###..", "..###.."]


def m_steak():
    """Meat on the bone, the icon's own idea, redrawn: a plump seared cut with marbling and a bone stub."""
    rows = [
        "....DDDDDD......",
        "..DDRRRRRRDD....",
        ".DRRRLLRRRRRD...",
        ".DRRLLLRRRrRRD..",
        "DRRRLLRRRRrrRRD.",
        "DRRRRRRRRRRrRRD.",
        "DRRrRRRRRRRRRRD.",
        "DRRrrRRRRRLRRD..",
        ".DRRrRRRRRRRD...",
        ".DRRRRRRRRRD....",
        "..DDRRRRRDDbB...",
        "....DDDDD.bBBB..",
        "..........bBBBB.",
        "...........bBBB.",
        "............BB..",
    ]
    legend = {"D": "#7e2e1e", "R": "#b3452f", "r": "#8e3222", "L": "#e08a6a", "B": "#f4eedf", "b": "#d8cdb4"}

    def half(x, y, c, h):
        return min(h, 1) if c in (hx("#f4eedf"), hx("#d8cdb4")) else h

    return inflate(rows_to_px(rows, legend), a=1.5, hmax=4, half_of=half)


APPLE_SHINE = ((3, 10), (4, 10), (3, 11), (4, 11), (5, 11))


def m_golden_apple():
    g = Grid()
    gold_lo, gold_dk = hx("#dc9f20"), hx("#b97a10")
    cx, cy, cz, r = 7.0, 7.0, 6.5, 6.7
    for x in range(14):
        for y in range(14):
            for z in range(14):
                dx, dy, dz = x + 0.5 - cx, y + 0.5 - cy, z + 0.5 - cz
                # Wider shoulders, a narrower base: an apple rather than an orange.
                rr = r * (1 - 0.16 * max(0.0, -dz / r) ** 1.5)
                if dx * dx + dy * dy + dz * dz > rr * rr:
                    continue
                c = GOLD
                if dz < -4.6:
                    c = gold_dk
                elif dz < -1.6:
                    c = gold_lo
                g.set(x, y, z, c)
    # One clean highlight: a few voxels on the front shoulder, in one colour. The old soft-edged spot broke up across the voxel steps into a pale scribble.
    for x, z in APPLE_SHINE:
        y = min(y for (a, y, b) in g.v if a == x and b == z)
        g.set(x, y, z, hx("#fff8d8"))
    # Dimple at the top, stem and leaf.
    g.clear(5, 9, 5, 9, 13, 14)
    g.box(6, 8, 6, 8, 13, 16, DWOOD)
    g.box(8, 11, 6, 8, 15, 16, XP)
    g.box(9, 12, 6, 8, 14, 15, shade(XP, 0.82))
    return g


def m_boots():
    g = Grid()
    leather, dark, sole, cuff, lace = WOOD, shade(WOOD, 0.8), DWOOD, hx("#c9945a"), hx("#f0e0c0")

    def boot(ox):
        # Foot: rounded toe toward the viewer.
        g.box(ox, ox + 6, 0, 11, 0, 1, sole)
        g.box(ox, ox + 6, 0, 11, 1, 3, leather)
        g.box(ox + 1, ox + 5, 0, 1, 3, 4, dark)
        g.box(ox, ox + 6, 1, 11, 3, 4, leather)
        g.clear(ox, ox + 1, 0, 1, 1, 4)
        g.clear(ox + 5, ox + 6, 0, 1, 1, 4)
        # Shaft.
        g.box(ox, ox + 6, 5, 11, 4, 11, leather)
        g.box(ox, ox + 6, 5, 11, 11, 13, cuff)
        for z in (5, 7, 9):
            g.box(ox + 2, ox + 4, 4, 5, z, z + 1, lace)
        g.box(ox, ox + 6, 10, 11, 4, 10, dark)

    boot(0)
    boot(8)
    return g


CHEST_PLATE = [
    "................",
    "..HHHH....HHHH..",
    ".HSSSSH..HSSSSD.",
    ".HSSSSSHHSSSSSD.",
    ".HSSSSSSSSSSSSD.",
    ".DDDHSSSSSSDDDD.",
    "....HSSSSSSD....",
    "....HLLLLLLD....",
    "....HSSSSSSD....",
    "....HSSSSSSD....",
    "....HLLLLLLD....",
    "....HSSSSSSD....",
    "....DDDDDDDD....",
]


def m_armor(base, hi=None, lo=None, line=None, chain=False):
    def build():
        h, l, ln = hi or shade(base, 1.2), lo or shade(base, 0.72), line or shade(base, 0.62)
        px = rows_to_px(CHEST_PLATE, {"S": base, "H": h, "D": l, "L": ln})
        if chain:
            for y in range(len(px)):
                for x in range(16):
                    if px[y][x][3] and (x + y) % 2 == 0 and 2 < y < 12:
                        c = shade(px[y][x][:3], 0.68)
                        px[y][x] = (c[0], c[1], c[2], 255)
        return inflate(px, a=1.15, hmax=3)
    return build


def m_pouch():
    """A tied sack: ruffle above the tie, a fat belly, and the golden apple on the front that says what is inside."""
    rows = [
        "......llll......",
        ".....lBBBBl.....",
        "......TTTT......",
        "....bBBBBBBb....",
        "...bBBBssBVVb...",
        "..bBlBBssVVBBb..",
        "..BBlGGGGGGBBB..",
        ".bBBGgGGGGGGBBb.",
        ".BBBGgGGGGGGBBB.",
        ".BBBGGGGGGGdBBB.",
        ".bBBBGGGGGdBBBb.",
        "..bBBBGGGdBBBb..",
        "...bBBBBBBBBb...",
        ".....bbbbbb.....",
    ]
    legend = {
        "T": DWOOD, "b": hx("#8a5c30"), "B": WOOD, "l": hx("#c9945a"), "G": GOLD, "g": hx("#ffe98a"),
        "d": hx("#d99a1c"), "V": XP, "s": DWOOD,
    }
    return inflate(rows_to_px(rows, legend), a=1.5, hmax=4)


def m_start_blocks():
    g = Grid(stud=True, merge=lambda x, y, z, di, c: di == DOWN)
    wool, wood, gold = Art.block("VW_Wool"), Art.block("VW_Wood"), Art.block("WoolYellow")
    cube(wool, n=7, grid=g, at=(0, 0, 0))
    cube(wood, n=7, grid=g, at=(7, 0, 0))
    cube(wood, n=7, grid=g, at=(3, 7, 0))
    cube(gold, n=7, grid=g, at=(3, 3, 7))
    return g


def m_start_iron():
    g = Grid()
    ingot(g, 0, 0, 0, 14, 7, 5, IRON)
    stamp(g, PLUS, {"#": XP}, 8, 10, y0=3, thick=2)
    return g


def m_gold_rush():
    g = Grid()
    gold = hx("#ffc828")
    ingot(g, 0, 0, 0, 11, 5, 3, gold)
    ingot(g, 0, 6, 0, 11, 5, 3, gold)
    ingot(g, 1, 3, 3, 9, 5, 3, gold)
    stamp(g, UP_ARROW, {"#": XP}, 2, 13, y0=4, thick=2)
    return g


def m_sharp_start():
    """The stone sword with two glints on the blade, so it is not mistaken for the plain item."""
    g = inflate(strip_outline(Art.icon("Upgrade_SharpStart")), a=1.0, hmax=1)
    white = hx("#ffffff")
    stamp(g, [".#.", "###", ".#."], {"#": white}, 13, 15, y0=-1, thick=2)
    stamp(g, [".#.", "###", ".#."], {"#": white}, 3, 12, y0=-1, thick=2)
    return g


def m_tough_skin():
    rows = [
        "..RRRR....RRRR..",
        ".RRRRRR..RRRRRR.",
        "RRLLRRRRRRRRRRRR",
        "RRLRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRD",
        "RRRRRRRRRRRRRRRD",
        ".RRRRRRRRRRRRRD.",
        "..RRRRRRRRRRRD..",
        "...RRRRRRRRRD...",
        "....RRRRRRRD....",
        ".....RRRRRD.....",
        "......RRRD......",
        ".......RD.......",
    ]
    g = inflate(rows_to_px(rows, {"R": RED, "L": hx("#ff9a8a"), "D": shade(RED, 0.8)}), a=1.5, hmax=4)
    emboss(g, ["..##..", "..##..", "######", "######", "..##..", "..##.."], 5, 9, WHITE)
    return g


def m_duels():
    """Two real swords crossed, one in front of the other, instead of a flat X."""
    a = strip_outline(Art.icon("Item_IronSword"))
    b = [list(reversed(row)) for row in a]
    g = inflate(a, a=1.0, hmax=1, yc=-1)
    inflate(b, a=1.0, hmax=1, yc=1, into=g)
    return g


def m_shears():
    px = strip_outline(Art.icon("Item_Shears"))
    for x, y in ((3, 12), (12, 12)):
        px[y][x] = (0, 0, 0, 0)
    dark = (90, 90, 100, 255)
    for x, y in ((7, 7), (8, 7), (7, 8), (8, 8)):
        px[y][x] = dark
    return inflate(px, a=1.0, hmax=1)


def m_pickaxe(head, hi, lo):
    def build():
        rows = [
            "................",
            "....iHHHHHHi....",
            "...iHHHHHHHHHi..",
            "..iHHL....LHHHH.",
            "..HL.......LHHH.",
            "..........WLHHHH",
            ".........WW.LHHH",
            "........WW...LHH",
            ".......WW....LHH",
            "......WW......LH",
            ".....WW.......LH",
            "....WW..........",
            "...WW...........",
            "..WW............",
            ".WW.............",
        ]
        return inflate(rows_to_px(rows, {"H": head, "i": hi, "L": lo, "W": DWOOD}), a=1.0, hmax=1)
    return build


def m_shovel():
    """A proper spade: broad shoulders tapering to a point, a dished blade, a steel neck, a shaft and a T-grip."""
    rows = [
        "..............HH",
        "...........iiHHH",
        ".........iiHHHHH",
        "........iHHHHcHH",
        "........iHHHcHHD",
        ".........HHcHHDD",
        ".........LcHHDD.",
        "........WWLHDD..",
        ".......WW.......",
        "......WW........",
        ".....WW.........",
        "....WW..........",
        "T..WW...........",
        "TTWW............",
        ".TTT............",
        "...TT...........",
    ]
    legend = {"H": DIAMOND, "i": hx("#c8ffff"), "D": hx("#2fa8c0"), "c": hx("#2fc4cc"), "L": hx("#a8a8b2"), "W": DWOOD, "T": shade(DWOOD, 0.78)}
    return inflate(rows_to_px(rows, legend), a=1.0, hmax=1)


def m_axe():
    rows = [
        "...........ii...",
        "..........iHHi..",
        ".........LHHHHi.",
        "........LLHHHHHi",
        "........WLLHHHHi",
        ".......WWLLHHHHi",
        ".......WW..LHHi.",
        "......WW....Li..",
        ".....WW.........",
        "....WW..........",
        "...WW...........",
        "..WW............",
        ".WW.............",
    ]
    return inflate(rows_to_px(rows, {"H": hx("#c4c4ce"), "i": hx("#f6f6fa"), "L": hx("#8e8e9a"), "W": DWOOD}), a=1.0, hmax=1)


def m_bow():
    """The Gun row's art is a bow: a clean D with a thin string and a nocked arrow."""
    rows = [
        "....BB..........",
        "....SBBB........",
        "....S..BBB......",
        "....S....BB.....",
        "....S.....BB....",
        "....S......BB..T",
        "....S......BB.TT",
        "FFAAAAAAAAAAAATT",
        "....S......BB.TT",
        "....S......BB..T",
        "....S.....BB....",
        "....S....BB.....",
        "....S..BBB......",
        "....SBBB........",
        "....BB..........",
    ]
    string = hx("#e8e8e8")
    shaft = hx("#c9945a")

    def half(x, y, c, h):
        return 0 if c in (string, shaft) else h

    return inflate(rows_to_px(rows, {"B": DWOOD, "S": string, "A": shaft, "T": BRIGHT_IRON, "F": RED}), a=1.0, hmax=1, half_of=half)


# ─── The bow in the hand: batch 7. The string and the nocked arrow are parts the client builds, so the string can pull back ───

BOW_ARROW_SHAFT = hx("#c9945a")  # m_bow's shaft
BOW_ARROW_VOXELS = 16  # m_bow's arrow row


def m_bow_stave():
    """m_bow's rows with no arrow and no string: the belly closes where the arrow crossed it."""
    rows = [
        "....BB..........",
        ".....BBB........",
        ".......BBB......",
        ".........BB.....",
        "..........BB....",
        "...........BB...",
        "...........BB...",
        "...........BB...",
        "...........BB...",
        "...........BB...",
        "..........BB....",
        ".........BB.....",
        ".......BBB......",
        ".....BBB........",
        "....BB..........",
    ]
    return inflate(rows_to_px(rows, {"B": DWOOD}), a=1.0, hmax=1)


def m_bow_arrow():
    """m_bow's arrow row, FFAAAAAAAAAAAATT, along x with the iron end at high x: one voxel thick, a cross of feathers at the tail and a barb behind the point, so it reads from any side."""
    g = Grid()
    for x in range(BOW_ARROW_VOXELS):
        g.set(x, 0, 0, RED if x < 2 else (BRIGHT_IRON if x >= BOW_ARROW_VOXELS - 2 else BOW_ARROW_SHAFT))
    around = ((1, 0), (-1, 0), (0, 1), (0, -1))
    for dy, dz in around:
        for x in (0, 1):
            g.set(x, dy, dz, RED)
        g.set(BOW_ARROW_VOXELS - 2, dy, dz, BRIGHT_IRON)
    return g


def m_bed():
    g = Grid(stud=lambda x, y, z, c: z >= 4 and c != WOOD)
    frame, dark, blanket, fold, pillow = WOOD, DWOOD, RED, shade(RED, 1.25), WHITE
    for x, y in ((0, 0), (0, 7), (15, 0), (15, 7)):
        g.box(x, x + 2, y, y + 2, 0, 2, dark)
    g.box(0, 17, 0, 9, 2, 4, frame)
    g.box(1, 16, 0, 9, 4, 6, blanket)
    g.box(5, 8, 0, 9, 4, 6, shade(blanket, 0.82))
    g.box(5, 7, 0, 9, 6, 7, fold)
    g.box(1, 5, 1, 8, 4, 7, pillow)
    g.box(0, 1, 0, 9, 4, 9, frame)
    g.box(0, 1, 0, 9, 9, 10, dark)
    g.box(16, 17, 0, 9, 4, 6, frame)
    return g


def m_island():
    g = Grid(stud=lambda x, y, z, c: z >= 8)
    dirt = Art.block("VW_Dirt")
    rng = random.Random("island")
    radii = {0: 2.2, 1: 3.4, 2: 4.6, 3: 5.4, 4: 6.2, 5: 6.8, 6: 7.3, 7: 7.5}
    for z, r in radii.items():
        for x in range(-8, 8):
            for y in range(-8, 8):
                wob = r + rng.uniform(-0.45, 0.45)
                if math.hypot(x + 0.5, y + 0.5) <= wob:
                    if z >= 7:
                        c = rng.choice([hx("#62b83c"), hx("#58aa34"), hx("#6fc444")])
                    else:
                        c = dirt[rng.randrange(16)][rng.randrange(16)]
                    g.set(x, y, z, c)
    for x in range(-8, 8):
        for y in range(-8, 8):
            if math.hypot(x + 0.5, y + 0.5) <= 7.5:
                g.set(x, y, 8, rng.choice([hx("#62b83c"), hx("#58aa34"), hx("#6fc444")]))
    # The chest every sky island starts with.
    g.box(-3, 3, -2, 2, 9, 11, WOOD)
    g.box(-3, 3, -2, 2, 11, 13, hx("#c9945a"))
    g.box(-3, 3, -2, 2, 11, 11, GOLD)
    g.box(-1, 1, -3, -2, 10, 12, GOLD)
    return g


def m_spleef():
    g = Grid(stud=lambda x, y, z, c: z == 9, merge=lambda x, y, z, di, c: di == DOWN and z == 0)
    cube(Art.block("VW_Snow"), n=10, grid=g, at=(0, 0, 0))
    # A shovel planted in front of the block, T-grip up: a blade on top read as a paddle, and behind the block it hid.
    x0 = 3
    blade = ["iHHHHL", "iHHHHL", "iHHHHL", "iHHHHL", ".iHHL.", "..HL.."]
    stamp(g, blade, {"H": hx("#7e8a9a"), "i": hx("#aab4c2"), "L": hx("#5a6472")}, x0, 5, y0=-3, thick=2)
    g.box(x0 + 2, x0 + 4, -3, -1, 6, 15, DWOOD)
    g.box(x0 + 1, x0 + 5, -3, -1, 15, 17, shade(DWOOD, 0.8))
    return g


def m_tnt():
    side, top = Art.block("TntSide"), Art.block("TntTop")
    letters = ["###.#..#.###", ".#..##.#..#.", ".#..#.##..#.", ".#..#..#..#.", ".#..#..#..#."]

    def face(u, v):
        x, y = min(15, int(u * 16)), min(15, int(v * 16))
        if 5 <= y <= 10:
            r, c = y - 5, x - 2
            if 0 <= r < 5 and 0 <= c < 12 and letters[r][c] == "#":
                return hx("#2a2422")
            return hx("#efe8d8")
        return side[y][x]

    return cube(face, top=top, n=16)


# ─── Titles, bubbles, frames, trails, capes ──────────────────────────────────

EMBLEMS = {
    "chevron": ["..##..", ".####.", "##..##", "#....#"],
    "bridge": ["######", "##..##", "#....#", "#....#"],
    "bed": ["###.....", "###.....", "########", "########", "#......#"],
    "shield": ["######", "######", ".####.", ".####.", "..##.."],
    "star": ["..##..", "######", ".####.", ".####.", "##..##"],
    "gem": [".####.", "######", ".####.", "..##.."],
    "check": [".....#", "....##", "#..##.", "####..", ".##..."],
    "lines": ["######", "......", "######"],
}


def banner(base, emblem, emblem_col="#ffffff"):
    """A ribbon: bowed panel in front, tails folded behind it and running out past each end, V cut in their tips."""
    def build():
        g = Grid()
        hi, mid, lo, dk = shade(base, 1.18), base, shade(base, 0.8), shade(base, 0.58)
        n = 20
        for side in (0, 1):
            for i in range(6):  # i = 0 at the outer tip
                x = i if side == 0 else n - 1 - i
                for z in range(0, 6):
                    if i == 0 and 2 <= z <= 3:
                        continue  # the V
                    c = dk if i >= 4 else lo
                    if z == 5 and i < 4:
                        c = mid
                    g.box(x, x + 1, 3, 5, z, z + 1, c)
        # The fold joining tail to panel, the darkest thing on the ribbon.
        for x in (3, 4, n - 5, n - 4):
            g.box(x, x + 1, 2, 3, 2, 6, dk)
        for x in range(3, n - 3):
            y0 = 0 if 6 <= x <= n - 7 else 1
            for z in range(3, 11):
                c = hi if z == 10 else (lo if z == 3 else mid)
                g.box(x, x + 1, y0, y0 + 2, z, z + 1, c)
        rows = EMBLEMS[emblem]
        top = 9
        ec = col(emblem_col)
        for r, row in enumerate(rows):
            for k, ch in enumerate(row):
                if ch == "#":
                    g.set((n - len(rows[0])) // 2 + k, -1, top - r, ec)
        return g
    return build


BUBBLE_EMBLEMS = {
    "lines": ["########", "........", "######.."],
    "bonk": ["...##...", ".#.##.#.", "..####..", ".#.##.#.", "...##..."],
    "yeet": ["...#####", ".....###", "....####", "...###.#", "..###...", ".###...."],
    "leaf": [".....###", "...#####", "..#####.", ".#####..", ".###....", "#......."],
    "pie": [".......#", ".....###", "...#####", ".#######"],
    "bolt": ["....###.", "...###..", "..####..", "....##..", "...##...", "..#....."],
}


def bubble(c, emblem, emblem_col="#ffffff", under=None):
    """under: (rows, colour), a second emblem layer drawn below the first (the pie's crust)."""
    def build():
        base = col(c)
        ec = col(emblem_col)
        hi = shade(base, 1.14)
        rows = [
            "..BBBBBBBBBBBB..",
            ".BBBBBBBBBBBBBB.",
            "BBBBBBBBBBBBBBBB",
            "BBBBBBBBBBBBBBBB",
            "BBBBBBBBBBBBBBBB",
            "BBBBBBBBBBBBBBBB",
            "BBBBBBBBBBBBBBBB",
            "BBBBBBBBBBBBBBBB",
            "BBBBBBBBBBBBBBBB",
            ".BBBBBBBBBBBBBB.",
            "..BBBBBBBBBBBB..",
            "...BBBB.........",
            "...BBB..........",
            "...BB...........",
            "...B............",
        ]
        px = rows_to_px(rows, {"B": base})
        for x in range(2, 14):
            px[1][x] = hi + (255,)
        em = BUBBLE_EMBLEMS[emblem]
        top = 1 + (9 - len(em)) // 2 + 1
        g = inflate(px, a=1.05, hmax=2)
        # The emblem stands proud of the bubble, front and back.
        emboss(g, em, 4, len(px) - 1 - top, ec)
        if under:
            emboss(g, under[0], 4, len(px) - 1 - top - len(em), under[1])
        return g
    return build


def frame(style):
    def build():
        g = Grid()
        n = 14
        rng = random.Random("frame" + style)
        table = {
            "Oak": ("#a8743f", "#c9945a", "#6e4527", "#ffc83d"),
            "Iron": ("#d8d8d8", "#f2f2f6", "#8a8a92", "#5e5e66"),
            "Diamond": ("#5ae6e6", "#c8ffff", "#2fa8c0", "#ffffff"),
            "Ember": ("#ff7a2e", "#ffc83d", "#c9442a", "#fff0a0"),
        }
        base, hi, lo, acc = [hx(c) for c in table[style]]
        for x in range(n):
            for z in range(n):
                if 4 <= x < 10 and 4 <= z < 10:
                    continue
                r = min(x, n - 1 - x, z, n - 1 - z)
                half = 2 if r in (1, 2) else 1
                c = base
                if r == 0:
                    c = lo if z == 0 or x == n - 1 else base
                elif r == 3:
                    c = lo
                elif r == 1 and (z == n - 2 or x == 1):
                    c = hi
                corner = (x < 3 or x >= n - 3) and (z < 3 or z >= n - 3)
                if style == "Oak":
                    if rng.random() < 0.2 and r in (1, 2):
                        c = mix(base, lo, 0.35)
                    if corner:
                        c = acc if (x in (1, n - 2) and z in (1, n - 2)) else lo
                elif style == "Iron":
                    if x in (1, n - 2) and z in (1, n - 2):
                        c = acc
                    if (x + z) % 7 == 0 and r == 2:
                        c = mix(base, hi, 0.6)
                elif style == "Diamond":
                    if r in (1, 2) and (x + z) % 4 == 0:
                        c = hi
                    if corner and x in (1, n - 2) and z in (1, n - 2):
                        c = acc
                elif style == "Ember":
                    t = z / (n - 1)
                    c = mix(hx("#ffc83d"), hx("#c9442a"), t)
                    if r == 3:
                        c = shade(c, 0.8)
                for y in range(-half, half):
                    g.set(x, y, z, c)
        if style == "Ember":
            # Flames licking off the top edge.
            for x, h in ((1, 2), (3, 1), (5, 3), (7, 1), (9, 2), (11, 3), (12, 1)):
                for k in range(h):
                    c = mix(hx("#ff7a2e"), hx("#fff0a0"), (k + 1) / 3)
                    g.box(x, x + 1, -1, 1, n + k, n + k + 1, c)
        return g
    return build


def trail(c1, c2, head):
    def build():
        g = Grid()
        a, b = col(c1), col(c2)
        hi = mix(a, hx("#ffffff"), 0.55)
        # Tail: pieces shrinking toward the lower left on a gentle curve.
        tail = [(0, 0, 2, b, 3), (2, 3, 2, a, 2), (5, 5, 3, b, 3), (8, 7, 3, a, 2)]
        if head == "leaf":
            small = ["a..", "aa.", ".aa"]
            for (x, z, _, c, y) in tail:
                stamp(g, small, {"a": c}, x, z + 2, y0=y, thick=1)
            rows = [".....OOO", "...OOOOO", "..OOOYOO", ".OOOYOOO", ".OOYOOO.", "OOYOOO..", "OYOOO...", "Y......."]
            px = rows_to_px(rows, {"O": a, "Y": b})
            inflate(px, a=0.9, hmax=2, into=g, x0=9, z0=8, yc=4)
        elif head == "spark":
            rows = ["....Y....", "....Y....", "...YWY...", "...YWY...", "YYYWWWYYY", "...YWY...", "...YWY...", "....Y....", "....Y...."]
            px = rows_to_px(rows, {"W": hx("#ffffff"), "Y": a})
            for (x, z, s, c, y) in tail:
                g.box(x, x + s, y, y + s, z, z + s, c)
            inflate(px, a=1.2, hmax=2, into=g, x0=9, z0=8, yc=4)
        elif head == "gem":
            for (x, z, s, c, y) in tail:
                g.box(x, x + s, y, y + s, z, z + s, c)
            rows = [".LLLLLL.", "LLGGGGGD", "BBBBBBBB", ".GGGGGD.", "..GGGD..", "...GD..."]
            px = rows_to_px(rows, {"G": a, "L": hi, "D": shade(a, 0.8), "B": shade(a, 0.86)})
            inflate(px, a=1.1, hmax=2, into=g, x0=9, z0=9, yc=4)
        elif head == "flame":
            rows = ["...R....", "...RR...", "..RRR...", ".RRORR..", ".ROOOR.R", "RROYOORR", "RROYYORR", "RROYYORR", ".RROORR.", "..RRRR.."]
            px = rows_to_px(rows, {"R": b, "O": a, "Y": hx("#ffe08a")})
            for (x, z, s, c, y) in tail:
                g.box(x, x + s, y, y + s, z, z + s, c)
            inflate(px, a=1.3, hmax=3, into=g, x0=9, z0=8, yc=4)
        elif head == "orb":
            for (x, z, s, c, y) in tail:
                g.box(x, x + s, y, y + s, z, z + s, c)

            def skin(dx, dy, dz, *_):
                if abs(dz + dx * 0.5) < 0.2:
                    return a
                if (dx + 0.4) ** 2 + (dy + 0.5) ** 2 + (dz - 0.5) ** 2 < 0.08:
                    return mix(a, hx("#ffffff"), 0.4)
                return b

            ball(g, 13, 4, 12, 4.2, skin)
        else:
            for (x, z, s, c, y) in tail:
                g.box(x, x + s, y, y + s, z, z + s, c)

            def skin(dx, dy, dz, *_):
                if (dx + 0.45) ** 2 + (dy + 0.6) ** 2 + (dz - 0.5) ** 2 < 0.06:
                    return hx("#ffffff")
                return a if dz > -0.35 else shade(a, 0.8)

            ball(g, 13, 4, 12, 4.2, skin)
        return g
    return build


def cape_grid(main, ridge, valley, trim, collar):
    """10 x 16 x 2 pixels: folds as columns one voxel proud on the back, a hem and a collar. Front plane at y = 0."""
    g = Grid()
    folds = [1, 1, 0, 1, 1, 0, 1, 1, 0, 1]
    hem = [0, 0, 1, 0, 0, 1, 0, 0, 1, 0]
    for x in range(10):
        for z in range(16):
            if z == 0 and hem[x]:
                continue
            if z >= 11 and x in (0, 9):
                continue  # the cape flares from the shoulders down
            c = valley if not folds[x] else (ridge if x in (1, 4, 7) else main)
            if z <= 2:
                c = trim
            if z >= 14:
                c = collar
            g.set(x - 5, 0, z - 8, c)
            if folds[x] or z >= 14 or z <= 2:
                g.set(x - 5, 1, z - 8, c)
    return g


def m_slot_cape():
    red = hx("#c9462c")
    g = cape_grid(red, shade(red, 1.14), shade(red, 0.76), shade(red, 0.62), GOLD)
    return g


def cape_tone(c, x):
    """Folds without shading the texture away: ridges brighter, valleys darker."""
    ridge = x in (1, 4, 7)
    valley = x in (2, 5, 8)
    return shade(c, 1.14) if ridge else (shade(c, 0.76) if valley else c)


def cape_from(paint):
    """Cape_Voxel's exact shape (10 x 16 x 2, the same size and centre) with an opaque colour per pixel, seen from the back when worn."""
    g = Grid()
    folds = [1, 1, 0, 1, 1, 0, 1, 1, 0, 1]
    hem = [0, 0, 1, 0, 0, 1, 0, 0, 1, 0]
    for x in range(10):
        for z in range(16):
            if z == 0 and hem[x]:
                continue
            if z >= 11 and x in (0, 9):
                continue
            c = col(paint(x, z))
            g.set(x - 5, 0, z - 8, c)
            if folds[x] or z >= 14 or z <= 2:
                g.set(x - 5, 1, z - 8, c)
    return g


def cape_red(color):
    deep = shade(color, 0.62)

    def paint(x, z):
        if z >= 14:
            return GOLD if z == 15 or x not in (4, 5) else hx("#e0a820")
        if z <= 2:
            return deep
        return cape_tone(color, x)

    return lambda: cape_from(paint)


def cape_autumn(color):
    amber, rust = hx("#e8b13a"), hx("#a8441c")
    leaves = {
        (2, 10): amber, (3, 11): amber, (6, 12): rust, (7, 11): rust, (4, 7): amber, (5, 8): amber,
        (1, 6): rust, (2, 7): rust, (7, 6): amber, (8, 7): amber, (3, 4): rust, (6, 4): amber,
    }

    def paint(x, z):
        if z >= 14:
            return DWOOD if z == 15 or x in (1, 8) else hx("#8a5c30")
        if z <= 2:
            return amber if z == 2 else hx("#c9861e")
        return leaves.get((x, z), cape_tone(color, x))

    return lambda: cape_from(paint)


def cape_knight(color):
    steel, dark, shadow = hx("#d8d8d8"), hx("#3a3a42"), hx("#a4a4b0")

    def paint(x, z):
        if z >= 14:
            return dark if x % 2 == 0 and z == 14 else steel
        if z <= 1:
            return steel
        if z == 2:
            return shadow
        # A white cross of arms down the back.
        if x in (4, 5) and 4 <= z <= 12:
            return steel if x == 4 else shadow
        if z in (9, 10) and 2 <= x <= 7:
            return steel if z == 10 else shadow
        return cape_tone(color, x)

    return lambda: cape_from(paint)


def cape_emerald(color):
    light, deep, gem = hx("#8ff0ae"), hx("#1e7a44"), hx("#e8fff0")

    def paint(x, z):
        if z >= 14:
            if x in (4, 5):
                return gem if z == 15 else light
            return GOLD if z == 15 else hx("#d99a1c")
        if z <= 2:
            return deep if z < 2 else GOLD
        # Scales in staggered rows: a bright lip and a dark shadow under it.
        row = z // 2
        k = (x + row * 2) % 4
        if z % 2 == 1 and k == 0:
            return light
        if z % 2 == 0 and k == 0:
            return deep
        return cape_tone(color, x)

    return lambda: cape_from(paint)


def cape_phoenix(color):
    stops = [(0.0, hx("#fff0a0")), (0.18, hx("#ffc83d")), (0.42, col(color)), (0.7, hx("#d9421c")), (1.0, hx("#8e1f12"))]
    flame = [0, 2, 1, 3, 0, 2, 1, 3, 0, 2]

    def fire(t):
        for (a, ca), (b, cb) in zip(stops, stops[1:]):
            if t <= b:
                return mix(ca, cb, (t - a) / (b - a))
        return stops[-1][1]

    def paint(x, z):
        if z >= 14:
            return GOLD if x in (4, 5) else hx("#5e150c")
        # Fire climbing in tongues, each column offset, with darker feather lines through it.
        t = max(0.0, min(1.0, (z - flame[x]) / 13))
        c = fire(t)
        if (z + flame[x]) % 5 == 0 and z > 2:
            c = shade(c, 0.8)
        return shade(c, 0.86) if x in (2, 5, 8) else c

    return lambda: cape_from(paint)


def cape_starfall(color):
    star, pale, violet = hx("#f6f2ff"), hx("#cdb4ff"), hx("#b26cff")
    sky = {
        (2, 12): star, (8, 12): pale, (1, 8): pale, (8, 8): star, (3, 4): star, (7, 4): pale, (5, 3): pale, (1, 4): pale,
        # A shooting star falling across the back.
        (7, 12): star, (6, 11): hx("#e6d5ff"), (5, 10): violet, (4, 9): hx("#8a50d8"), (3, 8): hx("#6a3cb8"), (2, 7): hx("#4a2c90"),
    }

    def paint(x, z):
        if z >= 14:
            return GOLD if x in (4, 5) and z == 15 else hx("#1a1a3a")
        if z <= 1:
            return violet
        if z == 2:
            return hx("#4a3a8a")
        return sky.get((x, z), cape_tone(color, x))

    return lambda: cape_from(paint)


def cape_starter(color):
    pale, deep, gem, gem_hi = hx("#fff1c4"), hx("#c97f00"), hx("#e23df2"), hx("#ffa8ff")

    def paint(x, z):
        if z >= 14:
            if x in (4, 5):
                return gem_hi if z == 15 and x == 4 else gem
            return deep
        if z <= 2:
            return deep
        if z in (3, 4):
            return pale
        return cape_tone(color, x)

    return lambda: cape_from(paint)


CAPE_STYLES = {
    "Red": cape_red, "Autumn": cape_autumn, "Knight": cape_knight, "Emerald": cape_emerald,
    "Phoenix": cape_phoenix, "Starfall": cape_starfall, "Starter": cape_starter,
}


def m_cape_voxel():
    return cape_grid(tint(6), tint(0), tint(26), tint(42), tint(52))


# ─── The chests ──────────────────────────────────────────────────────────────


def build_chest(way):
    """Three grids sharing one space: x across (30), y front to back (20), z up (23), lid seam at z = 13.

    Layers by distance from the footprint's edge: 0 gold bands, 1 planks (one voxel behind the bands), 2 liner,
    then the hollow. The gold-band layer is what makes the chest 30 x 20; planks sit back so the bands read as bands.
    """
    T = COLOURWAYS[way]
    P, A = [hx(c) for c in T["plank"]], [hx(c) for c in T["plank_alt"]]
    GAP = hx(T["gap"][1])
    G = [hx(c) for c in T["trim"]]
    L = [hx(c) for c in T["liner"]]
    K = [hx(c) for c in T["lock"]]
    U = [hx(c) for c in T["under"]]
    gems = T["gem"] is not None
    GM = [hx(c) for c in T["gem"]] if gems else None
    GA = [hx(c) for c in T["gem_alt"]] if gems else None
    NX, NY, SEAM = CHEST_W, CHEST_D, CHEST_SEAM
    FLOOR = 8  # top layer of the solid body: the glow sits just under the rim, where every camera can see it
    POST = 3  # corner bands, voxels along each face

    strips = {}

    def strip(tag, length, family=None):
        """Colours along one plank: several boards end to end, a dark joint between them, and a little grain."""
        key = (tag, length)
        if key in strips:
            return strips[key]
        r = random.Random(f"{way}-{tag}")
        out = []
        first = True
        while len(out) < length:
            seg = r.randint(9, 15) - (r.randint(0, 6) if first else 0)
            first = False
            pick = family if family is not None else r.randrange(3)
            base = (P[1], A[1], mix(P[1], A[1], 0.5))[pick]
            for _ in range(seg):
                t = r.random()
                c = base
                if t < 0.14:
                    c = mix(base, P[0], 0.26)
                elif t < 0.24:
                    c = mix(base, P[2], 0.30)
                out.append(c)
            out[-1] = mix(base, GAP, 0.62)
        strips[key] = out[:length]
        return strips[key]

    def post(x, y):
        return (x < POST or x >= NX - POST) and (y < POST or y >= NY - POST)

    PLANK_ROW = {3: ("a", 0), 4: ("a", 1), 6: ("b", 0), 7: ("b", 1), 9: ("c", 0), 10: ("c", 1), 11: ("c", 1)}
    GAPZ = {5, 8}

    def plank_at(x, y, z):
        row, up = PLANK_ROW[z]
        if y == 1:
            c = strip("front" + row, NX)[x]
        elif y == NY - 2:
            c = strip("back" + row, NX)[x]
        elif x == 1:
            c = strip("left" + row, NY)[y]
        else:
            c = strip("right" + row, NY)[y]
        return mix(c, P[2], 0.18) if up else mix(c, P[0], 0.14)

    def post_colour(x, y, z):
        if x in (0, NX - 1) and y in (0, NY - 1):
            return G[2]
        if x in (POST - 1, NX - POST) or y in (POST - 1, NY - POST):
            c = mix(G[1], G[0], 0.42)
        else:
            c = G[1]
        return G[2] if (z in (4, 9) and d_rivet(x, y)) else c

    def d_rivet(x, y):
        return (y in (0, NY - 1) and x in (1, NX - 2)) or (x in (0, NX - 1) and y in (1, NY - 2))

    # ── Body ─────────────────────────────────────────────────────────────
    def body_stud(x, y, z, c):
        return z == SEAM - 1

    def body_merge(x, y, z, di, c):
        if di == DOWN:
            return True
        return di == UP and z == FLOOR and 3 <= x < NX - 3 and 3 <= y < NY - 3

    body = Grid(stud=body_stud, merge=body_merge)
    for z in range(SEAM):
        for y in range(NY):
            for x in range(NX):
                d = min(x, NX - 1 - x, y, NY - 1 - y)
                if d >= 3 and z <= FLOOR:
                    if z == FLOOR:
                        # The floor: a warm glow in stepped rings, neutral in both colourways.
                        q = math.hypot((x + 0.5 - NX / 2) / 12, (y + 0.5 - NY / 2) / 7)
                        c = hx("#FFFFFF") if q < 0.36 else (hx("#FFF2A6") if q < 0.6 else (hx("#FFD24A") if q < 0.82 else hx("#FFA226")))
                    else:
                        c = GAP  # solid and hidden
                elif d >= 3:
                    continue
                elif z == 0:
                    if post(x, y) and d <= 1:
                        c = G[0]
                    elif d >= 1:
                        c = mix(P[0], GAP, 0.6)
                    else:
                        continue
                elif z <= 2:
                    if post(x, y) and d <= 1:
                        c = post_colour(x, y, z)
                    else:
                        c = G[1] if z == 1 else mix(G[1], G[2], 0.35)
                elif z == SEAM - 1:
                    c = G[0] if d == 2 else mix(G[1], G[2], 0.22)
                else:
                    if post(x, y) and d <= 1:
                        c = post_colour(x, y, z)
                    elif d == 0:
                        continue
                    elif d == 1:
                        if z in GAPZ:
                            continue
                        c = plank_at(x, y, z)
                    else:
                        if z in GAPZ:
                            c = GAP
                        else:
                            # What the open chest shows above the floor: dark liner boards.
                            c = L[1] if z % 2 else mix(L[1], L[0], 0.5)
                body.set(x, y, z, c)
    # The seat the lock sits on, with the keyhole behind the padlock.
    for x in range(12, 18):
        for z in range(3, 11):
            body.set(x, 1, z, mix(G[1], G[0], 0.3) if x in (12, 17) or z in (3, 10) else G[1])
    for x, z in ((14, 8), (15, 8), (14, 7), (15, 7), (14, 6), (15, 6)):
        body.set(x, 1, z, GAP)
    # Hinge leaves on the back, in line with the lid's straps.
    for x0 in (8, 19):
        body.box(x0, x0 + 3, NY - 1, NY, 8, SEAM - 1, G[1])
    if gems:
        # Cyan set into the corner bands, big pink ones set into the planks each side of the lock.
        for x0 in (0, NX - 2):
            for y in (0, NY - 1):
                for z, (a, b) in ((6, (GA[1], GA[0])), (7, (GA[2], GA[1]))):
                    body.set(x0 + (0 if x0 == 0 else 0), y, z, a)
                    body.set(x0 + 1, y, z, b)
        for y0 in (0, NY - 2):
            for x in (0, NX - 1):
                for z, (a, b) in ((6, (GA[1], GA[0])), (7, (GA[2], GA[1]))):
                    body.set(x, y0, z, a)
                    body.set(x, y0 + 1, z, b)
        hi_pink = mix(GM[1], GM[2], 0.5)
        for x0 in (4, NX - 10):
            setting = mix(G[1], G[2], 0.2)
            rows = {9: (None, setting, setting, setting, setting, None),
                    8: (setting, hi_pink, GM[2], GM[1], GM[1], setting),
                    7: (setting, hi_pink, GM[1], GM[1], GM[0], setting),
                    6: (setting, GM[1], GM[1], GM[1], GM[0], setting),
                    5: (setting, GM[1], GM[1], GM[0], GM[0], setting),
                    4: (None, setting, setting, setting, setting, None)}
            for z, row in rows.items():
                for i, c in enumerate(row):
                    if c:
                        body.set(x0 + i, 1, z, c)

    # ── Lid: a real shell, stepped barrel curve in y-z ───────────────────
    lid = Grid(stud=True)
    STEP = math.pi / 5

    def gold_arc(th):
        f = math.sin(th)
        c = mix(G[1], G[2], 0.42 * f * f)
        return mix(c, G[0], 0.34 * (1 - f) ** 2)

    def rim_colour(x, y):
        d = min(x, NX - 1 - x, y, NY - 1 - y)
        return G[0] if d == 2 else mix(G[1], G[2], 0.42)

    STRAP_MID = {9, 20}
    RIVET_TH = (math.pi * 0.25, math.pi * 0.5, math.pi * 0.75)
    CAP_RING = 8.4
    for h in range(CHEST_TOP - SEAM):
        z = SEAM + h
        for y in range(NY):
            for x in range(NX):
                dy, dz = y + 0.5 - NY / 2, h + 0.5
                r = math.hypot(dy, dz)
                if r > 10.0:
                    continue
                th = math.atan2(dz, dy)
                cap = x < 3 or x >= NX - 3
                if h == 0:
                    if not cap and r < 7.0:
                        continue
                    c = rim_colour(x, y)
                elif x in (0, NX - 1):
                    if r <= CAP_RING:
                        continue
                    c = gold_arc(th)
                elif cap:
                    if r > CAP_RING:
                        c = gold_arc(th)
                    else:
                        ring = (P[1], A[1])[(h // 2) % 2]
                        c = mix(ring, P[0], 0.2) if (h + y) % 5 == 0 else ring
                        if x in (2, NX - 3) and r < 7.0:
                            lid.face[(x, y, z, 0 if x == 2 else 1)] = U[1]
                elif r < 7.0:
                    continue
                else:
                    band = 8 <= x < 11 or 19 <= x < 22 or (13 <= x < 17 and y < NY / 2 and h <= 3)
                    k = min(4, int(th / STEP))
                    tk = th - k * STEP
                    gapline = (k > 0 and tk * r < 0.5) or (k < 4 and (STEP - tk) * r < 0.5)
                    if r > 8.1:
                        if band:
                            c = gold_arc(th)
                            if x in STRAP_MID and r > 9.1 and min(abs(th - t) * r for t in RIVET_TH) < 0.7:
                                c = G[2]
                        else:
                            if r > 9.1 or gapline:
                                continue
                            c = strip(f"lid{k}", NX, family=k % 2)[x]
                            # Light from above: each board a touch brighter toward the top of the barrel.
                            c = mix(c, P[2], 0.26 * math.sin(th) ** 2)
                    else:
                        # What the open lid shows: boards stepped in tone, brightest beside the hinge.
                        c = GAP if gapline else U[min(3, max(0, 3 - k))]
                lid.set(x, y, z, c)
    if gems:
        for x0 in (9, 20):
            for gem_th in (math.pi * 0.8, math.pi * 0.54):
                for (x, y, z) in list(lid.v):
                    if abs(x - x0) > 1:
                        continue
                    h = z - SEAM
                    dy, dz = y + 0.5 - NY / 2, h + 0.5
                    r = math.hypot(dy, dz)
                    if r <= 9.1 or h == 0:
                        continue
                    d = abs(math.atan2(dz, dy) - gem_th) * r
                    w = abs(x - x0)
                    if d + w < 0.75:
                        lid.set(x, y, z, GA[2])
                    elif d + w < 1.7:
                        lid.set(x, y, z, GA[1])
        for x in (1, NX - 2):
            for (dx, dz_, c) in ((0, 0, GM[2]), (1, 0, GM[1]), (-1, 0, GM[1]), (0, 1, GM[1]), (0, -1, GM[0])):
                lid.set(x, NY // 2 + dx, SEAM + 4 + dz_, c)

    # ── Lock: its own mesh, it flies off at LockPop ──────────────────────
    lock = Grid()
    for x in range(11, 19):
        for z in range(3, 11):
            if x in (11, 18) and z in (3, 10):
                continue
            lock.set(x, 0, z, K[0])
            if 12 <= x < 18 and 4 <= z < 10:
                lock.set(x, -1, z, mix(K[1], K[2], 0.5) if z == 9 else K[1])
    # Shackle: short and chunky, over the rim and into the hasp on the lid.
    shackle = mix(K[0], K[1], 0.45)
    for x in (12, 13, 16, 17):
        lock.box(x, x + 1, -1, 0, 10, 14, shackle)
    lock.box(12, 18, -1, 0, 14, 16, lambda x, y, z: K[1] if z == 15 else shackle)
    if gems:
        # A big pink stone fills the lock's face.
        hi_pink = mix(GM[1], GM[2], 0.5)
        rows = {9: (None, GM[1], GM[1], GM[1], GM[1], None),
                8: (GM[1], hi_pink, GM[2], hi_pink, GM[1], GM[0]),
                7: (GM[1], hi_pink, hi_pink, GM[1], GM[1], GM[0]),
                6: (GM[1], GM[1], GM[1], GM[1], GM[1], GM[0]),
                5: (GM[1], GM[1], GM[1], GM[1], GM[0], GM[0]),
                4: (None, GM[0], GM[0], GM[0], GM[0], None)}
        for z, row in rows.items():
            for i, c in enumerate(row):
                if c:
                    lock.set(12 + i, -1, z, c)
    else:
        # A keyhole: round head, narrow neck, flared foot.
        for (x, z) in (
            (14, 9), (15, 9),
            (13, 8), (14, 8), (15, 8), (16, 8),
            (13, 7), (14, 7), (15, 7), (16, 7),
            (14, 6), (15, 6),
            (14, 5), (15, 5),
            (13, 4), (14, 4), (15, 4), (16, 4),
        ):
            lock.set(x, -1, z, GAP)

    return body, lid, lock


# ─── Hats, on the character's own pixel grid ─────────────────────────────────


def round_box(g, x0, x1, y0, y1, z0, z1, fn, cut=1):
    """A box with its vertical corners cut, which is what makes a block read as round from any side."""
    for x in range(x0, x1):
        for y in range(y0, y1):
            if (x < x0 + cut or x >= x1 - cut) and (y < y0 + cut or y >= y1 - cut):
                continue
            for z in range(z0, z1):
                g.set(x, y, z, fn(x, y, z))


def m_pumpkin_hat():
    g = Grid()
    light, dark = hx("#e88a3a"), hx("#c9621f")

    def skin(x, y, z):
        a = math.atan2(y + 0.5, x + 0.5)
        k = int((a + math.pi) / (2 * math.pi) * 12) % 2
        c = light if k else hx("#e07a2e")
        if z == 0:
            c = dark
        return c

    round_box(g, -5, 5, -5, 5, 0, 5, skin, cut=2)
    round_box(g, -4, 4, -4, 4, 1, 4, skin, cut=1)
    round_box(g, -4, 4, -4, 4, 5, 6, lambda x, y, z: dark, cut=1)
    # A friendly face on the front: round eyes and a wide smile. Nothing to scare anyone.
    brown = hx("#6b2f0b")
    for x, z in ((-2, 3), (1, 3)):
        g.set(x, -5, z, brown)
    for x in range(-2, 2):
        g.set(x, -5, 1, brown)
    g.set(-3, -5, 2, brown)
    g.set(2, -5, 2, brown)
    # The small round nose the old hat's bump became.
    g.box(-1, 1, -6, -5, 2, 3, dark)
    # Stem and a curling leaf.
    g.box(-1, 1, -1, 1, 6, 8, hx("#4a6b2a"))
    g.set(1, 0, 6, hx("#6f9a3a"))
    g.set(2, 0, 6, hx("#6f9a3a"))
    g.set(2, 0, 7, hx("#8ab84a"))
    return g


def m_beanie(wool_a="#c9462c", wool_b="#b33c25", pom="#e8b13a", pom_hi="#ffd86a"):
    def build():
        g = Grid()
        cuff_a, cuff_b = hx("#efe3c8"), hx("#d8cbac")
        a, b, p, ph = hx(wool_a), hx(wool_b), hx(pom), hx(pom_hi)
        round_box(g, -5, 5, -5, 5, 0, 2, lambda x, y, z: cuff_a if (x + y) % 2 == 0 else cuff_b, cut=1)
        round_box(g, -5, 5, -5, 5, 2, 4, lambda x, y, z: a if (x + y) % 2 == 0 else b, cut=2)
        round_box(g, -4, 4, -4, 4, 4, 5, lambda x, y, z: a if (x + y) % 2 == 0 else b, cut=1)
        round_box(g, -2, 2, -2, 2, 5, 6, lambda x, y, z: p, cut=1)
        round_box(g, -2, 2, -2, 2, 6, 7, lambda x, y, z: p, cut=0)
        round_box(g, -2, 2, -2, 2, 7, 8, lambda x, y, z: ph, cut=1)
        return g
    return build


def m_knight_helm():
    """A crusader's great helm: a flat-topped bucket of dark steel with one bright cross of straps on its face. The eye slit runs along
    the cross's arm, framed by the straps above and below it, with breath holes in the cheeks and riveted bands round the bucket.
    Rejected on the way here: a white dome with a comb and a nose guard (a chicken), pale cheek panels (owl eyes), bright rivets (noise),
    holes at the plate's edge (it broke into pieces). The cross is the only bright thing on it, on purpose."""
    g = Grid()
    steel, band, strap = hx("#8a8a92"), hx("#b0b0ba"), hx("#d8d8d8")
    rim, slit, rivet = hx("#5e5e66"), hx("#2e2e38"), hx("#3a3a42")

    def barrel(x, y, z):
        if z == 0:
            return rim
        if z in (1, 7):
            return band
        return steel

    round_box(g, -5, 5, -5, 5, 0, 9, barrel, cut=1)
    # The flat top, a step in from the rim.
    round_box(g, -4, 4, -4, 4, 9, 10, lambda x, y, z: band, cut=0)
    # The face plate, the same steel as the bucket, carrying the same two bands.
    g.box(-4, 4, -6, -5, 0, 9, barrel)
    # The cross: the upright top to bottom, the arm a strap either side of the eye slit.
    g.box(-1, 1, -6, -5, 1, 9, strap)
    g.box(-4, 4, -6, -5, 5, 6, strap)
    g.box(-4, 4, -6, -5, 7, 8, strap)
    # The eye slit and the breath holes, cut through the plate and dark behind it. The plate's outer columns stay whole.
    for x, z in ((-3, 6), (-2, 6), (1, 6), (2, 6), (-3, 4), (-3, 2), (2, 4), (2, 2)):
        g.v.pop((x, -6, z), None)
        g.set(x, -5, z, slit)
    # Rivets: dark on the ends of the arm, softer on the bands all the way round.
    for x, z in ((-4, 7), (3, 7), (-4, 5), (3, 5)):
        g.set(x, -6, z, rivet)
    for x in (-4, 3):
        g.set(x, -6, 1, rim)
    for z in (1, 7):
        for y in (-3, 0, 3):
            g.set(-5, y, z, rim)
            g.set(4, y, z, rim)
        for x in (-3, 2):
            g.set(x, 4, z, rim)
    return g


def m_crown():
    g = Grid()
    gold, hi, lo = hx("#ffc83d"), hx("#ffe670"), hx("#d99a1c")
    velvet = hx("#b3233a")
    for x in range(-5, 5):
        for y in range(-5, 5):
            d = min(x + 5, 4 - x, y + 5, 4 - y)
            if d == 0:
                g.box(x, x + 1, y, y + 1, 0, 2, lambda _x, _y, z: hi if z == 1 else lo)
            elif d == 1:
                g.box(x, x + 1, y, y + 1, 0, 2, gold)
            else:
                g.set(x, y, 0, velvet)
    # Points: tall at the corners and the middle of each side, stepped down between them.
    def tip(x, y, h):
        g.box(x, x + 2, y, y + 2, 2, 2 + h, lambda _x, _y, z: hi if z == 1 + h else gold)

    for x, y in ((-5, -5), (3, -5), (-5, 3), (3, 3)):
        tip(x, y, 3)
    for x, y in ((-1, -5), (-1, 3), (-5, -1), (3, -1)):
        tip(x, y, 2)
    for x, y in ((-3, -5), (1, -5), (-3, 4), (1, 4)):
        g.box(x, x + 2, y, y + 1, 2, 3, gold)
    for x, y in ((-5, -3), (-5, 1), (4, -3), (4, 1)):
        g.box(x, x + 1, y, y + 2, 2, 3, gold)
    # Jewels set into the band and on the points.
    g.box(-1, 1, -5, -4, 0, 2, hx("#b26cff"))
    g.set(-1, -5, 1, hx("#d9b0ff"))
    for x, y, c in ((-5, -1, "#2bc4ff"), (4, -1, "#2bc4ff"), (-1, 4, "#e0433a")):
        g.set(x, y, 1, c)
        g.set(x, y + (0 if x in (-1,) else 1), 0, shade(hx(c), 0.8))
    return g


def m_flame_halo():
    """A ring on fire: tongues rise and fall smoothly round the ring, deep orange at the root, pale only at the very tip."""
    g = Grid()
    grad = [hx("#ff5a1e"), hx("#ff7a2e"), hx("#ffa92e"), hx("#ffc83d"), hx("#fff0a0")]
    for x in range(-6, 6):
        for y in range(-5, 5):
            px_, py_ = x + 0.5, y + 0.5
            outer = math.hypot(px_ / 6, py_ / 5)
            inner = math.hypot(px_ / 4.0, py_ / 3.0)
            if outer > 1.0 or inner < 1.0:
                continue
            a = math.atan2(py_, px_)
            h = 1 + int(round(4 * abs(math.sin(a * 3.5 + 0.6)) ** 1.6))
            if inner < 1.28:
                h = max(1, h - 1)  # the inner edge burns a little lower, so the tongues have a back and a front
            for z in range(h):
                g.set(x, y, z, grad[min(4, z)])
    return g


# ─── Keeper props: batch 6. Authored at the rig's own pixel, with the origin on the grip ───────

def m_prop_hammer():
    """A stubby smith's hammer, authored upright: the handle along z, the head along y, the striking face at low y."""
    g = Grid()
    wood, wood_dk, wood_hi = hx("#a8743f"), hx("#6e4527"), hx("#c9945a")
    steel, hi, dark, band = hx("#8a8a92"), hx("#d8d8d8"), hx("#5e5e66"), hx("#b0b0ba")
    g.box(-1, 1, -1, 1, -3, 7, lambda x, y, z: wood_dk if z in (-3, 1) else (wood_hi if x == -1 and y == -1 else wood))
    g.box(-2, 2, -2, 2, 7, 11, lambda x, y, z: dark if z == 7 else (band if z == 10 else steel))
    g.box(-2, 2, -3, -2, 7, 11, hi)  # the bright striking face
    g.box(-2, 2, -2, -1, 7, 11, dark)  # the collar behind it
    g.box(-1, 1, 2, 3, 8, 10, dark)  # the peen, smaller
    return g


def m_prop_rag():
    """A small cloth, authored as it sits on a hanging fist: a cap over the end of the fist, one side falling up the palm, a corner flopping off the back."""
    g = Grid()
    cloth, fold, stripe = hx("#f4eedf"), hx("#d8cdb4"), hx("#c9462c")
    g.box(-3, 3, -3, 3, -1, 0, lambda x, y, z: fold if x + y == 1 else cloth)
    g.box(-3, 3, 3, 4, -1, 3, lambda x, y, z: stripe if z == 1 else (fold if x == 1 else cloth))
    g.box(-1, 2, 3, 4, 3, 4, cloth)
    g.box(-3, -1, -4, -3, -2, 0, fold)
    return g


def m_prop_coin():
    """One chunky gold coin, flat in x and y: an octagon two pixels thick with a raised rim and a bright centre."""
    g = Grid()
    rim, face, hi = hx("#b97a10"), hx("#f5c033"), hx("#fff8d8")
    for x in range(-3, 3):
        for y in range(-3, 3):
            if abs(x + 0.5) + abs(y + 0.5) > 4.5:
                continue
            edge = abs(x + 0.5) > 2 or abs(y + 0.5) > 2 or abs(x + 0.5) + abs(y + 0.5) > 3.5
            for z in (0, 1):
                g.set(x, y, z, rim if edge else face)
    for z in (0, 1):
        g.set(-1, 0, z, hi)
        g.set(0, 1, z, hi)
    return g


# ─── Registry ────────────────────────────────────────────────────────────────


class Model:
    def __init__(self, key, grid, kind, why=None, pitch=VOX, origin=None, parent=None, part=None):
        self.key, self.grid, self.kind, self.why = key, grid, kind, why
        self.pitch, self.origin, self.parent, self.part = pitch, origin, parent, part
        self.batch = None
        self.faces = faces_of(grid)
        self.tris = 2 * len(self.faces)
        xs = [p[0] for f in self.faces for p in f[0]]
        ys = [p[1] for f in self.faces for p in f[0]]
        zs = [p[2] for f in self.faces for p in f[0]]
        self.min = (min(xs), min(ys), min(zs))
        self.max = (max(xs), max(ys), max(zs))
        if self.origin is None:
            self.origin = tuple((a + b) / 2 for a, b in zip(self.min, self.max))
        self.points = None
        self.obj = None
        self.back_view = False  # a cape's outside is its back: sheets and icons look at that

    def stud_pos(self, p):
        """Voxel coordinates to authored model space, in studs."""
        return tuple((p[i] - self.origin[i]) * self.pitch for i in range(3))

    def roblox_size(self):
        d = [(self.max[i] - self.min[i]) * self.pitch for i in range(3)]
        return [round(d[0], 4), round(d[2], 4), round(d[1], 4)]

    def roblox_voxels(self):
        d = [self.max[i] - self.min[i] for i in range(3)]
        return [d[0], d[2], d[1]]

    def roblox_point(self, p):
        """A point in voxel coordinates, in the manifest's axes: studs from the model's origin."""
        q = self.stud_pos(p)
        return [round(-q[0], 4) + 0.0, round(q[2], 4), round(q[1], 4)]

    def roblox_centre(self):
        a, b = self.stud_pos(self.min), self.stud_pos(self.max)
        c = [(a[i] + b[i]) / 2 for i in range(3)]
        return [round(-c[0], 4) + 0.0, round(c[2], 4), round(c[1], 4)]

    def export_bounds(self):
        a, b = self.stud_pos(self.min), self.stud_pos(self.max)
        ex = sorted((-a[0], -b[0]))
        ey = sorted((-a[1], -b[1]))
        return (Vector((ex[0], ey[0], a[2])), Vector((ex[1], ey[1], b[2])))


AUTO_WHY = "automatic: icon inflated, outline dropped"
SLIM = dict(a=1.0, hmax=1)
TOOL = dict(a=1.0, hmax=2)
PLUMP = dict(a=1.5, hmax=4)

# Keys built by the automatic path, with their inflate settings.
AUTO = {
    "Item_WoodSword": SLIM, "Item_StoneSword": SLIM, "Item_IronSword": SLIM, "Item_DiamondSword": SLIM,
    "Item_Knife": SLIM,
    "Mode_MurderMystery": TOOL,
}

# The "Aa" keys: automatic, but with the letters' counters opened up (the outline filled them black).
LETTERS = ("Slot_NameColor", "Cos_Name_Leaf", "Cos_Name_Sky", "Cos_Name_Ruby", "Cos_Name_Emerald", "Cos_Name_Gold")

WHY_TOOL = "the icon's head is a one-sided wedge that read as a hook; redrawn with a proper head, then inflated"
REDRAW = {
    "Item_WoodPickaxe": (m_pickaxe(hx("#c9945a"), hx("#e0b47c"), hx("#8a5c30")), WHY_TOOL),
    "Item_IronPickaxe": (m_pickaxe(BRIGHT_IRON, hx("#ffffff"), hx("#a8a8b2")), WHY_TOOL),
    "Item_DiamondPickaxe": (m_pickaxe(DIAMOND, hx("#c8ffff"), hx("#2fa8c0")), WHY_TOOL),
    "Item_IronAxe": (m_axe, "the icon's head was a white blob on a stick; redrawn with a curved blade and bright edge"),
    "Item_DiamondShovel": (m_shovel, "automatic read as a paddle; redrawn as a spade with shoulders, a dish, a neck and a T-grip"),
    "Item_Gun": (m_bow, "the icon's bow inflated into a tangle; redrawn as a clean bow with a thin string and an arrow"),
    "Item_Shears": (m_shears, "automatic, with the finger loops opened and a pivot added"),
    "Upgrade_SharpStart": (m_sharp_start, "automatic stone sword, plus two glints so it differs from the item"),
    "Upgrade_ToughSkin": (m_tough_skin, "the icon's plus merged into the heart when inflated; plump heart with the plus embossed on it"),
    "Mode_Duels": (m_duels, "the icon's X had no guards and inflated flat; two real swords crossed in depth"),
    "Item_Steak": (m_steak, "the icon read as a red ball; redrawn as a T-bone with fat rim, then inflated"),
    "Item_ChainArmor": (m_armor(hx("#a0a0a8"), chain=True), "the icon's plain rectangle inflated to a pillow; redrawn with shoulders, waist and neck"),
    "Item_IronArmor": (m_armor(IRON), "the icon's plain rectangle inflated to a pillow; redrawn with shoulders, waist and neck"),
    "Item_DiamondArmor": (m_armor(DIAMOND, hi=hx("#c8ffff"), lo=hx("#2fa8c0")), "the icon's plain rectangle inflated to a pillow; redrawn with shoulders, waist and neck"),
    "Upgrade_ApplePouch": (m_pouch, "the icon's gold circle read as a coin; redrawn with a golden apple and a leaf on the pouch"),
    "Slot_KillMessage": (bubble(WHITE, "lines", "#6a6a74"), "redrawn bubble with rounded corners and a tail, proud text lines"),
    "Cos_Kill_Bonk": (bubble(RAR["Common"], "bonk", "#3a3a42"), "every kill message was the same bubble in a new colour; each now carries its own emblem"),
    "Cos_Kill_Yeet": (bubble(RAR["Uncommon"], "yeet"), "every kill message was the same bubble in a new colour; each now carries its own emblem"),
    "Cos_Kill_Leaves": (bubble(RAR["Rare"], "leaf"), "every kill message was the same bubble in a new colour; each now carries its own emblem"),
    "Cos_Kill_Pie": (bubble(RAR["Epic"], "pie", "#ff9a2e", under=(["########"], "#f0d9a8")), "every kill message was the same bubble in a new colour; each now carries its own emblem"),
    "Cos_Kill_Thunder": (bubble(RAR["Legendary"], "bolt", "#fff8d8"), "every kill message was the same bubble in a new colour; each now carries its own emblem"),
}

WHY_BLOCK = "the icon is a fake isometric cube and inflates to mush; built as a real cube from the world block's own texture, stud on top"
WHY_BANNER = "the icon's ribbon inflated to a table with legs; built as a bowed panel with folded tails and its own emblem"
WHY_TRAIL = "the icon read as a key or a golf club; built as a head with a tail of floating cubes"
WHY_FRAME = "automatic gave a plain ring; built with bevels and material detail per frame"

WHY_GEM = "the icon's facets inflate to a blob; built as a real cut stone standing on its point"
HAND = {
    "Res_Emerald": (m_gem("#3cdc64"), WHY_GEM),
    "Res_Diamond": (m_gem(DIAMOND), WHY_GEM),
    "Slot_Head": (m_beanie("#e07a2e", "#c9621f", "#f4f5fa", "#ffffff"), "the icon's beanie inflated with odd rings; the same real beanie as the hat, in the slot's orange"),
    "Item_Wool": (block_key("VW_Wool"), WHY_BLOCK),
    "Item_Wood": (block_key("VW_Wood"), WHY_BLOCK),
    "Item_Clay": (block_key("VW_Clay"), WHY_BLOCK),
    "Item_Glass": (lambda: cube(glass_face), WHY_BLOCK),
    "Item_EndStone": (block_key("VW_EndStone"), WHY_BLOCK),
    "Item_Obsidian": (block_key("VW_Obsidian"), WHY_BLOCK),
    "Item_Cobble": (block_key("VW_Cobble"), WHY_BLOCK),
    "Item_Boots": (m_boots, "the icon is two side-on shapes in different browns; built as a real pair of boots"),
    "Item_GoldenApple": (m_golden_apple, "a true sphere with a dimple, stem and leaf is plumper than any inflated circle"),
    "Res_Iron": (res_ingot(IRON), "the icon's ingot is drawn side-on at a fake angle; built as a real tapered bar"),
    "Res_Gold": (res_ingot(hx("#ffc828")), "the icon's ingot is drawn side-on at a fake angle; built as a real tapered bar"),
    "Upgrade_StartBlocks": (m_start_blocks, "flat squares in the icon; built as a real pile of world blocks"),
    "Upgrade_StartIron": (m_start_iron, "the ingot is a fake angle in the icon; real bar with a floating plus"),
    "Upgrade_GoldRush": (m_gold_rush, "flat stripes in the icon; real stacked bars with an up arrow"),
    "Mode_BedWars": (m_bed, "the icon's side-on bed inflates into a sausage; built as a real bed"),
    "Mode_SkyWars": (m_island, "flat in the icon; built as a real floating island with its chest"),
    "Mode_TNTRun": (m_tnt, "the icon is flat; built as a real block from the world's TNT texture"),
    "Mode_Spleef": (m_spleef, "the icon is a fake isometric cube; real snow block with a shovel leaning on it"),
    "Slot_Title": (banner(GOLD, "lines", "#8a5a12"), WHY_BANNER),
    "Cos_Title_Rookie": (banner(RAR["Common"], "chevron"), WHY_BANNER),
    "Cos_Title_Bridger": (banner(RAR["Uncommon"], "bridge"), WHY_BANNER),
    "Cos_Title_BedBreaker": (banner(RAR["Rare"], "bed"), WHY_BANNER),
    "Cos_Title_Untouchable": (banner(RAR["Epic"], "shield"), WHY_BANNER),
    "Cos_Title_Legend": (banner(RAR["Legendary"], "star"), WHY_BANNER),
    "Cos_Title_Mythic": (banner(RAR["Mythic"], "gem"), WHY_BANNER),
    "Cos_Title_Completionist": (banner(RAR["Legendary"], "check"), WHY_BANNER),
    "Cos_Title_Starter": (banner(RAR["Epic"], "star", "#ffd24a"), WHY_BANNER),
    "Slot_Frame": (frame("Oak"), WHY_FRAME),
    "Cos_Frame_Oak": (frame("Oak"), WHY_FRAME),
    "Cos_Frame_Iron": (frame("Iron"), WHY_FRAME),
    "Cos_Frame_Diamond": (frame("Diamond"), WHY_FRAME),
    "Cos_Frame_Ember": (frame("Ember"), WHY_FRAME),
    "Slot_DropTrail": (trail(GOLD, WHITE, "ball"), WHY_TRAIL),
    "Cos_Trail_Leaves": (trail("#e07a2e", "#e8b13a", "leaf"), WHY_TRAIL),
    "Cos_Trail_Sparks": (trail("#ffe08a", "#ff7a2e", "spark"), WHY_TRAIL),
    "Cos_Trail_Emerald": (trail("#3ccb6a", "#b8f5c8", "gem"), WHY_TRAIL),
    "Cos_Trail_Ember": (trail("#ff7a2e", "#c9462c", "flame"), WHY_TRAIL),
    "Cos_Trail_Void": (trail("#7a4fd0", "#1d1030", "orb"), WHY_TRAIL),
    "Slot_Cape": (m_slot_cape, "the icon's cape inflated to a pillow; built with folds, hem and collar, same shape as Cape_Voxel"),
}

HEADS = {
    "Head_PumpkinHat": (m_pumpkin_hat, (1.875, 1.5, 2.0625)),
    "Head_Beanie": (m_beanie(), (1.875, 1.5, 1.875)),
    "Head_KnightHelm": (m_knight_helm, (1.875, 1.875, 2.0625)),
    "Head_Crown": (m_crown, (1.875, 0.9375, 1.875)),
    "Head_FlameHalo": (m_flame_halo, (2.25, 0.9375, 1.875)),
}


# at = where the prop's origin sits on the hanging arm, in rig px (x, y back, z up). rx, then ry = its turns about the rig's X and Y axes, degrees.
# c0 = the weld as filed, when it was worked out from a clip instead (MetaConfig.KeeperProps, ui/CONTRACT-polish.md); it wins over at, rx and ry for the manifest.
PROPS = {
    "Prop_Hammer": (m_prop_hammer, "for Keeper_Hammer", {"arm": "Right Arm", "at": (-6, 0, 13.5), "rx": 180, "ry": -55, "c0": (-0.1302, -1.4959, -0.3468, 0.9848, -0.1736, 0.0, -0.1533, -0.8695, 0.4695, -0.0815, -0.4623, -0.8829)}),
    "Prop_Rag": (m_prop_rag, "for Keeper_Polish", {"arm": "Right Arm", "at": (-6, 0, 12), "rx": 0}),
    "Prop_Coin": (m_prop_coin, "for Keeper_CountCoins", {"arm": "Right Arm", "at": (-6, -1, 10.5), "rx": 125}),
}


def grip_cframe(m, grip, arm=None):
    """The weld for a prop: prop.CFrame = Arm.CFrame * this. Twelve numbers for CFrame.new. Arm part centre in the rig is (-6, 0, 18) px, or (6, 0, 18) for the left."""
    if "c0" in grip:
        return list(grip["c0"])
    arm = arm or grip["arm"]
    c = Vector((-6 if arm == "Right Arm" else 6, 0, 18))
    at = Vector(grip["at"])
    ra = Matrix.Rotation(math.radians(grip.get("ry", 0)), 3, "Y") @ Matrix.Rotation(math.radians(grip["rx"]), 3, "X")
    to_roblox = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))  # the rig's axes to Roblox's: x = -x, y = z, z = y
    mesh_to_authored = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # a filed mesh's own axes are (x, z, -y)
    box = Vector(tuple((a + b) / 2 for a, b in zip(m.min, m.max)))
    pos = to_roblox @ ((at - c) + ra @ box) * RIG
    rot = to_roblox @ ra @ mesh_to_authored
    return [round(v + 0.0, 4) for v in (pos.x, pos.y, pos.z, *rot[0], *rot[1], *rot[2])]


# Filed as Attachments of these names on the mesh. The stave's are in the art's plane, y = 0: each limb tip where the string ties on, the string's middle at rest, and where the arrow rests on the belly.
# An arrow's Head is the iron point and its Tail the end that sits on the string, so its long axis runs Tail to Head. x in the manifest, with Head at -x.
BOW_PARTS = {
    "Bow_Stave": (m_bow_stave, "the bow alone, for the hand; Item_Gun stays for the hotbar icon", {
        "LimbTop": (4.5, 0, 14.5), "LimbBottom": (4.5, 0, 0.5), "Nock": (4.5, 0, 7.5), "ArrowRest": (12, 0, 7.5),
    }, None),
    "Bow_Arrow": (m_bow_arrow, "a flying arrow, and the nocked one", {
        "Head": (BOW_ARROW_VOXELS, 0.5, 0.5), "Tail": (0, 0.5, 0.5),
    }, "x"),
}


def wanted_keys():
    """Which keys must have a model: read from the icon list and MetaConfig, so a new row cannot be missed silently."""
    rects = json.load(open(ICON_JSON, encoding="utf-8"))["icons"]
    meta = open(META, encoding="utf-8").read()
    keys = [k for k in rects if k.startswith(("Item_", "Res_", "Upgrade_", "Mode_", "Slot_"))]
    keys += [f[:-4] for f in sorted(os.listdir(ICON_ITEMS)) if f.startswith("Item_") and f[:-4] not in keys]
    slots = {"NameColor", "Title", "KillMessage", "DropTrail", "Frame"}
    for m in re.finditer(r'Id\s*=\s*"([A-Za-z_]+)",\s*Slot\s*=\s*"([A-Za-z]+)"', meta):
        if m.group(2) in slots and "Cos_" + m.group(1) not in keys:
            keys.append("Cos_" + m.group(1))
    kit = []
    for m in re.finditer(r"Kit\s*=\s*\{([^}]*)\}", meta):
        for name in re.findall(r'"([A-Za-z]+)"', m.group(1)):
            if "Item_" + name not in kit:
                kit.append("Item_" + name)
    return keys, kit


def build_models():
    keys, kit = wanted_keys()
    models = {}
    missing = []
    for key in keys:
        if key in AUTO:
            px = strip_outline(Art.icon(key))
            models[key] = Model(key, inflate(px, **AUTO[key]), "auto", AUTO_WHY)
        elif key in LETTERS:
            px = strip_outline(Art.icon(key), holes=True)
            models[key] = Model(key, inflate(px, a=1.0, hmax=1, row_shade=0.14), "auto", AUTO_WHY)
        elif key in REDRAW:
            fn, why = REDRAW[key]
            models[key] = Model(key, fn(), "redraw", why)
        elif key in HAND:
            fn, why = HAND[key]
            models[key] = Model(key, fn(), "hand", why)
        else:
            missing.append(key)
    if missing:
        raise RuntimeError("no builder for: " + ", ".join(missing))
    for way in COLOURWAYS:
        parent = "Chest_" + way
        body, lid, lock = build_chest(way)
        origin = (CHEST_W / 2, CHEST_D / 2, 0)
        why = "the hero of the cutscene; layered grid"
        for part, grid in (("Body", body), ("Lid", lid), ("Lock", lock)):
            key = f"{parent}_{part}"
            models[key] = Model(key, grid, "chest", why, origin=origin, parent=parent, part=part)
        models[parent + "_Body"].points = {
            "Hinge": [0, CHEST_SEAM * VOX, CHEST_D / 2 * VOX],
            "Mouth": [0, CHEST_SEAM * VOX, 0],
            "LockSeat": [0, 9.5 * VOX, -CHEST_D / 2 * VOX],
        }
    for key, (fn, size) in HEADS.items():
        g = fn()
        m = Model(key, g, "head", "replaces the saved union; same bounding box", pitch=RIG, origin=(0, 0, 0))
        got = m.roblox_size()
        want = [size[0], size[1], size[2]]
        if any(abs(a - b) > 1e-3 for a, b in zip(got, want)):
            raise RuntimeError(f"{key}: size {got}, contract wants {want}")
        models[key] = m
    models["Cape_Voxel"] = Model(
        "Cape_Voxel", m_cape_voxel(), "cape", "tinted by MeshPart.Color: cells carry shade only, in alpha",
        pitch=RIG, origin=(0, 0.5, 0),
    )
    # One opaque mesh per Cape_ row: a tint on a textured MeshPart renders black in Roblox (checked 2026-11-03).
    meta = open(META, encoding="utf-8").read()
    rows = re.findall(r'Id = "Cape_(\w+)",\s*Slot = "Cape",.*?Color = hex\("(#[0-9A-Fa-f]{6})"\)', meta, re.S)
    if sorted(i for i, _ in rows) != sorted(CAPE_STYLES):
        raise RuntimeError(f"Cape_ rows in MetaConfig differ from CAPE_STYLES: {rows}")
    for cape_id, colour in rows:
        key = "CapeMesh_" + cape_id
        m = Model(key, CAPE_STYLES[cape_id](hx(colour))(), "capemesh", "opaque, one per Cape_ row", pitch=RIG, origin=(0, 0.5, 0))
        m.back_view = True
        models[key] = m
    for key, (fn, why, grip) in PROPS.items():
        m = Model(key, fn(), "prop", why, pitch=RIG, origin=(0, 0, 0))
        m.grip = dict(grip, cframe=grip_cframe(m, grip))
        models[key] = m
    for key, (fn, why, points, axis) in BOW_PARTS.items():
        m = Model(key, fn(), "bowpart", why)
        m.points = {name: m.roblox_point(p) for name, p in points.items()}
        m.axis = axis
        models[key] = m
    assign_batches(models, keys, kit)
    return models, keys, kit


# Batch 4 and on: meshes new or rebuilt since the first three were imported. A rebuilt key replaces its old mesh when filed.
REBUILT = {"Item_DiamondShovel": 4, "Head_KnightHelm": 5, "Item_GoldenApple": 6, "Prop_Hammer": 6, "Prop_Rag": 6, "Prop_Coin": 6, "Bow_Stave": 7, "Bow_Arrow": 7}


def assign_batches(models, keys, kit):
    for k in models:
        if k in REBUILT:
            models[k].batch = REBUILT[k]
        elif models[k].kind == "capemesh":
            models[k].batch = 4
    first = [k for k in models if models[k].kind == "chest"]
    first += [k for k in keys if k.startswith("Upgrade_")]
    first += [k for k in kit if k in models]
    first = [k for k in first if k not in REBUILT]
    for k in first:
        models[k].batch = 1
    second = [k for k in keys if models[k].batch is None and k.startswith(("Item_", "Res_", "Mode_", "Slot_"))]
    for k in second:
        models[k].batch = 2
    for k in models:
        if models[k].batch is None:
            models[k].batch = 3


def check_budget(models):
    over = []
    for m in models.values():
        limit = MAX_TRIS_CHEST if m.kind == "chest" else MAX_TRIS_AUTO
        if m.tris > limit:
            over.append(f"{m.key} {m.tris} > {limit}")
    if over:
        print("OVER BUDGET:", "; ".join(over))
    return over


# ─── Palette ─────────────────────────────────────────────────────────────────


class Palette:
    """Cell table: frozen.json's uploaded cells in their places, then this run's new colours after them."""

    def __init__(self, models):
        frozen = json.load(open(FROZEN, encoding="utf-8"))
        self.uploaded = frozen.get("cells_uploaded", frozen["cells_v1"])
        self.cells = {}
        for i, (c0, c1, c2, kind) in enumerate(frozen["cells"][: self.uploaded]):
            self.cells[((c0, c1, c2), kind)] = i
        use = set()
        for m in models.values():
            for _, c, kind in m.faces:
                use.add((c, "plain" if kind == "flat" else kind))
        new = sorted((k for k in use if k not in self.cells), key=lambda k: (self.sort_key(k[0]), k[1]))
        i = len(self.cells)
        for key in new:
            self.cells[key] = i
            i += 1
        self.new = len(new)
        self.count = i
        self.colours = len({c for c, _ in self.cells})
        grid = PAL // CELL
        if i > grid * grid:
            raise RuntimeError(f"palette overflow: {i} cells, {grid * grid} fit. Quantise the colours.")
        table = [None] * i
        for (c, kind), n in self.cells.items():
            table[n] = [c[0], c[1], c[2], kind]
        if table != frozen["cells"]:
            frozen["cells"] = table
            with open(FROZEN, "w", encoding="utf-8", newline="\n") as f:
                json.dump(frozen, f, separators=(",", ":"))

    @staticmethod
    def sort_key(c):
        """Neighbours in the texture are similar colours, so the smallest mips bleed into something close."""
        if is_tint(c):
            return (99, 0, c[1])
        r, g, b = [v / 255 for v in c]
        mx, mn = max(r, g, b), min(r, g, b)
        luma = 0.3 * r + 0.59 * g + 0.11 * b
        if mx - mn < 0.08:
            return (98, 0, luma)
        if mx == r:
            h = ((g - b) / (mx - mn)) % 6
        elif mx == g:
            h = (b - r) / (mx - mn) + 2
        else:
            h = (r - g) / (mx - mn) + 4
        return (int(h * 2), 0, luma)

    def origin_px(self, i):
        grid = PAL // CELL
        return (i % grid) * CELL, (i // grid) * CELL

    def rect(self, c, kind):
        """(u0, v0, u1, v1) for a face. flat = the even centre of the plain cell."""
        i = self.cells[(c, "plain" if kind == "flat" else kind)]
        px, py = self.origin_px(i)
        if kind == "flat":
            a, b = CELL / 2 - 1.5, CELL / 2 + 1.5
        else:
            a, b = PAD + 0.5, CELL - PAD - 0.5
        return ((px + a) / PAL, (py + a) / PAL, (px + b) / PAL, (py + b) / PAL)

    def image(self):
        arr = np.zeros((PAL, PAL, 4), dtype=np.float32)
        arr[..., :3] = 0.5
        arr[..., 3] = 1.0
        ys, xs = np.mgrid[0:CELL, 0:CELL].astype(np.float32)
        xs += 0.5
        ys += 0.5
        lo, hi = float(PAD), float(CELL - PAD)
        d = np.minimum.reduce([xs - lo, hi - xs, ys - lo, hi - ys])
        d = np.clip(d, 0, None)
        edge = (1 - np.clip(d / 4.5, 0, 1)) ** 2
        cx, cy = CELL / 2, CELL / 2
        dx, dy = xs - cx, ys - cy
        r = np.hypot(dx, dy)
        safe = np.maximum(r, 1e-3)

        def smooth(a, b, v):
            t = np.clip((v - a) / (b - a), 0, 1)
            return t * t * (3 - 2 * t)

        disc = 1 - smooth(7.0, 8.2, r)
        shadow = (1 - smooth(8.2, 10.2, np.hypot(dx - 1.4, dy + 1.4))) * (1 - disc)
        ring = smooth(4.6, 6.6, r) * disc
        lit = np.clip((-dx + dy) / (safe * 1.414), 0, 1)
        dim = np.clip((dx - dy) / (safe * 1.414), 0, 1)
        for (c, kind), i in self.cells.items():
            px, py = self.origin_px(i)
            if is_tint(c):
                alpha = np.clip(c[1] / 100 + edge * 0.16, 0, 1)
                rgb = np.zeros((CELL, CELL, 3), dtype=np.float32)
                arr[py : py + CELL, px : px + CELL, :3] = rgb
                arr[py : py + CELL, px : px + CELL, 3] = alpha
                continue
            base = np.array(c, dtype=np.float32) / 255
            luma = float(0.3 * base[0] + 0.59 * base[1] + 0.11 * base[2])
            rgb = np.tile(base, (CELL, CELL, 1))
            if luma < 0.14:
                # On near-black a dark edge disappears, so these edges catch a little light instead.
                rgb = rgb + (1 - rgb) * (edge[..., None] * 0.10)
            else:
                rgb = rgb * (1 - edge[..., None] * 0.17)
            if kind == "stud":
                rgb = rgb * (1 - shadow[..., None] * 0.28)
                rgb = rgb * (1 + disc[..., None] * 0.07)
                rgb = rgb + (1 - rgb) * (ring * lit)[..., None] * 0.42
                rgb = rgb * (1 - (ring * dim)[..., None] * 0.24)
            arr[py : py + CELL, px : px + CELL, :3] = np.clip(rgb, 0, 1)
        return arr


def mesh_digest(m, pal):
    verts, uvs = [], []
    for corners, c, kind in m.faces:
        for p in corners:
            q = m.stud_pos(p)
            verts.extend((round(-q[0], 6), round(-q[1], 6), round(q[2], 6)))
        uvs.extend(round(v, 8) for v in pal.rect(c, kind))
    return hashlib.sha1(repr((verts, uvs)).encode()).hexdigest()


def check_frozen(pal, models, palette_path):
    """Stops the run if anything imported would change: every v1 cell's pixels, every batch 1-3 mesh's vertices and UVs."""
    frozen = json.load(open(FROZEN, encoding="utf-8"))
    now, old = load_image(palette_path), load_image(PALETTE_V1)
    grid = PAL // CELL
    bad_cells = []
    for i in range(frozen["cells_v1"]):
        px, py = (i % grid) * CELL, (i // grid) * CELL
        row = PAL - py - CELL  # load_image is top down, cells count from the bottom
        if not (now[row : row + CELL, px : px + CELL] == old[row : row + CELL, px : px + CELL]).all():
            bad_cells.append(i)
    held = [k for k in models if k in frozen["meshes"]]
    bad_meshes = [k for k in held if mesh_digest(models[k], pal) != frozen["meshes"][k]]
    print(f"FROZEN CHECK: {frozen['cells_v1']} v1 cells, {len(bad_cells)} differ; {len(held)} imported meshes, {len(bad_meshes)} differ; {pal.new} new cells")
    if bad_cells or bad_meshes:
        raise RuntimeError(f"palette or imported mesh changed: cells {bad_cells[:10]}, meshes {bad_meshes[:10]}")


def save_png(arr, path):
    h, w = arr.shape[:2]
    img = bpy.data.images.new("save", w, h, alpha=True, float_buffer=False)
    img.alpha_mode = "STRAIGHT"
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(arr.reshape(-1).astype(np.float32))
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


# ─── Meshes and materials ────────────────────────────────────────────────────


def export_material():
    mat = bpy.data.materials.new("VoxelPalette")
    mat.use_nodes = False
    return mat


def render_material(path):
    """What Roblox draws: the palette over the part's Color, through the palette's alpha."""
    img = bpy.data.images.load(path, check_existing=False)
    img.colorspace_settings.name = "sRGB"
    img.alpha_mode = "STRAIGHT"
    mat = bpy.data.materials.new("VoxelPaletteRender")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    diff.inputs["Roughness"].default_value = 1.0
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    info = nt.nodes.new("ShaderNodeObjectInfo")
    m = nt.nodes.new("ShaderNodeMix")
    m.data_type = "RGBA"
    nt.links.new(tex.outputs["Alpha"], m.inputs[0])
    nt.links.new(info.outputs["Color"], m.inputs[6])
    nt.links.new(tex.outputs["Color"], m.inputs[7])
    nt.links.new(m.outputs[2], diff.inputs["Color"])
    nt.links.new(diff.outputs[0], out.inputs[0])
    return mat


def build_mesh(m, pal, material, scene):
    verts, faces, uvs = [], [], []
    for corners, c, kind in m.faces:
        a = len(verts)
        for p in corners:
            s = m.stud_pos(p)
            verts.append((-s[0], -s[1], s[2]))
        faces.append((a, a + 1, a + 2, a + 3))
        u0, v0, u1, v1 = pal.rect(c, kind)
        uvs.extend((u0, v0, u1, v0, u1, v1, u0, v1))
    me = bpy.data.meshes.new(m.key)
    me.from_pydata(verts, [], faces)
    me.update()
    layer = me.uv_layers.new(name="UVMap")
    layer.data.foreach_set("uv", uvs)
    me.materials.append(material)
    ob = bpy.data.objects.new(m.key, me)
    scene.collection.objects.link(ob)
    m.obj = ob
    return ob


def export_fbx(models):
    written = {}
    for batch in sorted({m.batch for m in models.values()}):
        path = os.path.join(OUT, f"batch-{batch}.fbx")
        members = [m for m in models.values() if m.batch == batch]
        bpy.ops.object.select_all(action="DESELECT")
        for m in members:
            m.obj.select_set(True)
        bpy.context.view_layer.objects.active = members[0].obj
        bpy.ops.export_scene.fbx(
            filepath=path, use_selection=True, object_types={"MESH"},
            apply_unit_scale=True, global_scale=1.0, apply_scale_options="FBX_SCALE_ALL",
            axis_forward="-Z", axis_up="Y", bake_space_transform=True,
            mesh_smooth_type="FACE", use_triangles=True, use_mesh_modifiers=False,
            add_leaf_bones=False, bake_anim=False, path_mode="STRIP", embed_textures=False,
        )
        written[batch] = (path, len(members))
        print(f"batch-{batch}.fbx: {len(members)} meshes, {sum(m.tris for m in members)} tris")
    bpy.ops.object.select_all(action="DESELECT")
    return written


# ─── Manifest and the filing chunk ───────────────────────────────────────────


def uploaded_palette(sha):
    if not os.path.exists(UPLOADED):
        return None
    data = json.load(open(UPLOADED, encoding="utf-8"))
    for row in data.get("rows", []):
        if row.get("asset") == "VoxelPalette":
            if row.get("sha1") != sha:
                print("WARNING: art/models/voxel_palette.png changed since it was uploaded. Upload it again and record the new id.")
            return row.get("id")
    return None


def write_manifest(models, sha):
    rows = []
    for m in models.values():
        row = {
            "key": m.key, "batch": m.batch, "kind": m.kind, "voxels": m.roblox_voxels(),
            "sizeStuds": m.roblox_size(), "centre": m.roblox_centre(), "tris": m.tris,
        }
        if m.parent:
            row["parent"], row["part"] = m.parent, m.part
        if m.points:
            row["points"] = {name: [round(v, 4) for v in p] for name, p in m.points.items()}
        if getattr(m, "axis", None):
            row["longAxis"] = m.axis
        if getattr(m, "grip", None):
            row["grip"] = {"arm": m.grip["arm"], "cframe": m.grip["cframe"]}
        rows.append(row)
    rows.sort(key=lambda r: (r["batch"], r["key"]))
    data = {
        "version": 1, "front": "-Z", "up": "+Y", "voxelStuds": VOX, "rigVoxelStuds": RIG, "palette": "voxel_palette.png",
        "paletteSha1": sha,
        "note": "Axes are Roblox axes. centre = the mesh's bounding-box centre in the model's own space, in studs. Chest origin = base centre; hat origin = where the head axis meets the hat's base; every other mesh is centred on its origin.",
        "meshes": rows,
    }
    with open(os.path.join(OUT, "manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, indent=1)
    return rows


def lua_vec(v):
    return "{ " + ", ".join(("%.6g" % x) for x in v) + " }"


def write_filing_chunk(rows, palette_id):
    lines = []
    lines.append("-- 41_file_models.luau (VoxelWars voxel 3D round). GENERATED by tools/models/make_voxels.py from art/models/manifest.json: do not edit by hand.")
    lines.append("-- execute_luau, Edit, after each File > Import 3D of art/models/batch-<n>.fbx. Idempotent, and a batch not imported yet only shows as missing.")
    lines.append("-- Finds each imported MeshPart by its key wherever the importer put it, moves it to ReplicatedStorage.Assets.Models, sets Size from the manifest,")
    lines.append("-- TextureID from Theme.Art.VoxelPalette (or the id below until Theme has it), and the flags in contract section 1. Chest parts become a Model")
    lines.append("-- Chest_<Way> with PrimaryPart Body, pivot at the base centre, Attachments Hinge, Mouth and LockSeat on Body.")
    lines.append(PLACE_GUARD)
    lines.append('local RS = game:GetService("ReplicatedStorage")')
    lines.append("")
    lines.append("local PALETTE_ID = " + (f'"rbxassetid://{palette_id}"' if palette_id else '""') + " -- art/uploaded-voxel.json")
    lines.append("local NEWEST_PALETTE = PALETTE_ID")
    lines.append("local themeOk, theme = pcall(function()")
    lines.append('\treturn require(RS:WaitForChild("Shared", 1):WaitForChild("Theme", 1))')
    lines.append("end)")
    lines.append("if themeOk and type(theme) == \"table\" and type(theme.Art) == \"table\" and theme.Art.VoxelPalette then")
    lines.append("\tlocal id = theme.Art.VoxelPalette")
    lines.append('\tPALETTE_ID = type(id) == "number" and ("rbxassetid://" .. id) or tostring(id)')
    lines.append("end")
    lines.append("")
    lines.append("local MESHES = {")
    for r in rows:
        extra = ""
        if r.get("parent"):
            extra = f', parent = "{r["parent"]}", part = "{r["part"]}"'
        lines.append(f'\t{{ key = "{r["key"]}", batch = {r["batch"]}, kind = "{r["kind"]}", size = {lua_vec(r["sizeStuds"])}, centre = {lua_vec(r["centre"])}{extra} }},')
    lines.append("}")
    lines.append("local POINTS = {")
    for r in rows:
        if r.get("points") and r.get("parent"):
            p = r["points"]
            lines.append(f'\t{r["parent"]} = {{ Hinge = {lua_vec(p["Hinge"])}, Mouth = {lua_vec(p["Mouth"])}, LockSeat = {lua_vec(p["LockSeat"])} }},')
    lines.append("}")
    lines.append("-- Attachments on a mesh with no parent model, in the manifest's axes.")
    lines.append("local MESH_POINTS = {")
    for r in rows:
        if r.get("points") and not r.get("parent"):
            cells = ", ".join(f"{name} = {lua_vec(v)}" for name, v in sorted(r["points"].items()))
            lines.append(f'\t{r["key"]} = {{ {cells} }},')
    lines.append("}")
    lines.append(LUA_BODY)
    with open(FILE_CHUNK, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))


LUA_BODY = r'''
local function child(parent, name, class)
	local c = parent:FindFirstChild(name)
	if not c then
		c = Instance.new(class)
		c.Name = name
		c.Parent = parent
	end
	return c
end
local assets = child(RS, "Assets", "Folder")
local models = child(assets, "Models", "Folder")

local byKey = {}
local keys = {}
for _, row in ipairs(MESHES) do
	byKey[row.key] = row
	keys[#keys + 1] = row.key
end
table.sort(keys, function(a, b)
	return #a > #b
end)

-- A name matches a key exactly, or as the key plus a non-alphanumeric suffix ("Item_Wool.001", "Item_Wool_Mesh").
local function matchKey(name)
	if byKey[name] then
		return name
	end
	for _, k in ipairs(keys) do
		if name:sub(1, #k) == k and not name:sub(#k + 1, #k + 1):match("%w") then
			return k
		end
	end
	return nil
end

-- Look everywhere the importer may have put a mesh, except what is already filed.
local found = {}
local touched = {}
local SEARCH = { "Workspace", "ReplicatedStorage", "ServerStorage", "ReplicatedFirst", "StarterPack", "Lighting", "ServerScriptService" }
for _, serviceName in ipairs(SEARCH) do
	local ok, service = pcall(function()
		return game:GetService(serviceName)
	end)
	if ok and service then
		for _, d in ipairs(service:GetDescendants()) do
			if d:IsA("MeshPart") and not d:IsDescendantOf(models) then
				local k = matchKey(d.Name)
				if not k and d.Parent and d.Parent:IsA("Model") then
					local meshes = 0
					for _, s in ipairs(d.Parent:GetChildren()) do
						if s:IsA("MeshPart") then
							meshes += 1
						end
					end
					if meshes == 1 then
						k = matchKey(d.Parent.Name)
					end
				end
				if k and not found[k] then
					found[k] = d
				end
			end
		end
	end
end

local warnings = {}
local importScale = 1
local function warnOnce(text)
	warnings[#warnings + 1] = text
end
if NEWEST_PALETTE ~= "" and PALETTE_ID ~= NEWEST_PALETTE then
	warnOnce("Theme.Art.VoxelPalette is " .. PALETTE_ID .. " but the newest palette is " .. NEWEST_PALETTE .. ": meshes using newer cells will show the wrong colours until Theme has it")
end

local function apply(part, row)
	local want = Vector3.new(row.size[1], row.size[2], row.size[3])
	local had = part.Size
	if had.Y > 0 then
		local rx, rz = (had.X / had.Y) / (want.X / want.Y), (had.Z / had.Y) / (want.Z / want.Y)
		if math.abs(rx - 1) > 0.05 or math.abs(rz - 1) > 0.05 then
			warnOnce(row.key .. ": mesh axes look swapped, imported Size " .. tostring(had) .. " against " .. tostring(want))
		end
		importScale = had.X / want.X
	end
	if part.CFrame.Rotation ~= CFrame.new() then
		local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = part.CFrame:GetComponents()
		-- A filed mesh already carries the half turn below; any other rotation came from the importer.
		if math.abs(math.abs(r00) - 1) + math.abs(r11 - 1) + math.abs(r22 - r00) + math.abs(r01) + math.abs(r02) + math.abs(r10) + math.abs(r12) + math.abs(r20) + math.abs(r21) > 1e-3 then
			warnOnce(row.key .. ": imported with a rotation; check the first import before filing the rest")
		end
	end
	part.Anchored = true
	part.Size = want
	-- The importer puts the model's front on +Z (first import, 2026-11-03), so every mesh files with a half turn about Y: its front faces -Z.
	part.CFrame = CFrame.new(row.centre[1], row.centre[2], row.centre[3]) * CFrame.Angles(0, math.pi, 0)
	part.PivotOffset = part.CFrame:Inverse()
	if PALETTE_ID ~= "" then
		part.TextureID = PALETTE_ID
	end
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.MaterialVariant = ""
	part.Color = Color3.new(1, 1, 1)
	part.Transparency = 0
	pcall(function()
		part.RenderFidelity = Enum.RenderFidelity.Precise
	end)
	pcall(function()
		part.CollisionFidelity = Enum.CollisionFidelity.Box
	end)
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("SurfaceAppearance") then
			c:Destroy()
		end
	end
end

local filedNew, filedOld, missing = 0, 0, {}
for _, row in ipairs(MESHES) do
	local home = models
	local finalName = row.key
	if row.parent then
		local m = models:FindFirstChild(row.parent)
		if not m then
			m = Instance.new("Model")
			m.Name = row.parent
			m.Parent = models
		end
		home = m
		finalName = row.part
	end
	local existing = home:FindFirstChild(finalName)
	local incoming = found[row.key]
	if incoming then
		local p = incoming.Parent
		while p and p:IsA("Model") do
			touched[p] = true
			p = p.Parent
		end
		if existing and existing ~= incoming then
			existing:Destroy()
		end
		incoming.Name = finalName
		incoming.Parent = home
		apply(incoming, row)
		filedNew += 1
	elseif existing and existing:IsA("MeshPart") then
		apply(existing, row)
		filedOld += 1
	else
		missing[#missing + 1] = row.key
	end
end

-- Chest models: PrimaryPart, Attachments.
local chestsDone = {}
for parentName, points in pairs(POINTS) do
	local m = models:FindFirstChild(parentName)
	local body = m and m:FindFirstChild("Body")
	if body and body:IsA("MeshPart") then
		m.PrimaryPart = body
		for attachmentName, p in pairs(points) do
			local a = child(body, attachmentName, "Attachment")
			a.CFrame = body.CFrame:ToObjectSpace(CFrame.new(p[1], p[2], p[3]))
			a.Visible = false
		end
		chestsDone[#chestsDone + 1] = parentName
	end
end
for key, points in pairs(MESH_POINTS) do
	local part = models:FindFirstChild(key)
	if part and part:IsA("MeshPart") then
		for attachmentName, p in pairs(points) do
			local a = child(part, attachmentName, "Attachment")
			a.CFrame = part.CFrame:ToObjectSpace(CFrame.new(p[1], p[2], p[3]))
			a.Visible = false
		end
	end
end
for _, m in ipairs(models:GetChildren()) do
	if m:IsA("Model") and #m:GetChildren() == 0 then
		m:Destroy()
	end
end

-- Remove import containers left empty by the moves above; anything still holding a part stays.
local removed = 0
for container in pairs(touched) do
	if container.Parent and container ~= models and not container:IsDescendantOf(models) then
		local holdsPart = false
		for _, d in ipairs(container:GetDescendants()) do
			if d:IsA("BasePart") then
				holdsPart = true
				break
			end
		end
		if not holdsPart then
			container:Destroy()
			removed += 1
		end
	end
end

return string.format(
	"filed new=%d existing=%d of %d, missing=%d, chests=%s, containers removed=%d, palette=%s, last import scale x%.3f\n%s%s",
	filedNew,
	filedOld,
	#MESHES,
	#missing,
	table.concat(chestsDone, ","),
	removed,
	PALETTE_ID == "" and "NONE" or PALETTE_ID,
	importScale,
	#missing > 0 and ("missing: " .. table.concat(missing, ", ") .. "\n") or "",
	#warnings > 0 and ("warnings:\n" .. table.concat(warnings, "\n")) or ""
)
'''


# ─── Renders ─────────────────────────────────────────────────────────────────


def setup_render(scene, w, h, bg=0.216):
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        if name in engines:
            scene.render.engine = name
            break
    scene.render.resolution_x = w
    scene.render.resolution_y = h
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16
    world = scene.world or bpy.data.worlds.new("World")
    world.use_nodes = True
    node = world.node_tree.nodes.get("Background")
    node.inputs[0].default_value = (bg, bg, bg, 1)
    node.inputs[1].default_value = 1.0
    scene.world = world


def add_sun(scene, name, direction, energy, angle=20, colour=(1, 1, 1), shadow=True):
    sun = bpy.data.lights.get(name) or bpy.data.lights.new(name, "SUN")
    sun.energy = energy
    sun.angle = math.radians(angle)
    sun.color = colour
    sun.use_shadow = shadow
    ob = bpy.data.objects.get(name)
    if not ob:
        ob = bpy.data.objects.new(name, sun)
        scene.collection.objects.link(ob)
    ob.rotation_euler = Vector(direction).normalized().to_track_quat("Z", "Y").to_euler()
    return ob


def view_axes(az_deg, el_deg):
    """az: from the model's front toward the viewer's left. Returned in export pose, where the front is +Y."""
    a, e = math.radians(az_deg), math.radians(el_deg)
    d = Vector((math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), math.sin(e)))
    q = d.to_track_quat("Z", "Y")
    right = q @ Vector((1, 0, 0))
    up = q @ Vector((0, 1, 0))
    return d, q, right, up


def get_camera(scene, ortho_scale, d, q, target):
    cam = bpy.data.cameras.get("SheetCam") or bpy.data.cameras.new("SheetCam")
    cam.type = "ORTHO"
    cam.ortho_scale = ortho_scale
    cam.clip_end = 2000
    ob = bpy.data.objects.get("SheetCam")
    if not ob:
        ob = bpy.data.objects.new("SheetCam", cam)
        scene.collection.objects.link(ob)
    ob.location = target + d * 200
    ob.rotation_euler = q.to_euler()
    scene.camera = ob
    return ob


def label_material():
    mat = bpy.data.materials.get("Label")
    if mat:
        return mat
    mat = bpy.data.materials.new("Label")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    emit.inputs[0].default_value = (1, 1, 1, 1)
    nt.links.new(emit.outputs[0], out.inputs[0])
    return mat


def make_label(scene, text, location, q, size, tag):
    curve = bpy.data.curves.new("L" + tag, "FONT")
    curve.body = text
    curve.size = size
    curve.align_x = "CENTER"
    curve.materials.append(label_material())
    ob = bpy.data.objects.new("L" + tag, curve)
    scene.collection.objects.link(ob)
    ob.location = location
    ob.rotation_euler = q.to_euler()
    return ob


def group_of(models, key):
    """A sheet entry is one key, or a chest with its three parts."""
    if key in models:
        return [models[key]]
    return [models[f"{key}_{p}"] for p in ("Body", "Lid", "Lock")]


def group_bounds(members):
    lows, highs = [], []
    for m in members:
        lo, hi = m.export_bounds()
        if m.back_view:
            lo, hi = Vector((-hi.x, -hi.y, lo.z)), Vector((-lo.x, -lo.y, hi.z))
        lows.append(lo)
        highs.append(hi)
    lo = Vector((min(v.x for v in lows), min(v.y for v in lows), min(v.z for v in lows)))
    hi = Vector((max(v.x for v in highs), max(v.y for v in highs), max(v.z for v in highs)))
    return lo, hi


def hide_all(models):
    for m in models.values():
        m.obj.hide_render = True
        m.obj.hide_viewport = True
        m.obj.location = (0, 0, 0)
        m.obj.scale = (1, 1, 1)
        m.obj.rotation_euler = (0, 0, 0)


def render_sheet(scene, models, entries, path, cols, cell_px=300, az=32, el=26):
    rows = math.ceil(len(entries) / cols)
    C = 1.0
    setup_render(scene, cols * cell_px, rows * cell_px)
    hide_all(models)
    d, q, right, up = view_axes(az, el)
    target = Vector((0, 0, 0))
    get_camera(scene, max(cols, rows) * C, d, q, target)
    add_sun(scene, "Key", d + right * -0.7 + up * 0.8, 2.6, angle=24)
    add_sun(scene, "Fill", d + right * 1.1 + up * -0.2, 0.55, angle=40, shadow=False)
    labels = []
    for i, key in enumerate(entries):
        c, r = i % cols, i // cols
        members = group_of(models, key)
        lo, hi = group_bounds(members)
        corners = [Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)]
        us = [v.dot(right) for v in corners]
        vs = [v.dot(up) for v in corners]
        w, h = max(us) - min(us), max(vs) - min(vs)
        s = min(0.84 * C / w, 0.70 * C / h)
        mid_u, mid_v = (max(us) + min(us)) / 2, (max(vs) + min(vs)) / 2
        cx = (c + 0.5 - cols / 2) * C
        cy = (rows / 2 - r - 0.5) * C
        spot = right * cx + up * (cy + 0.06 * C)
        loc = spot - (right * mid_u + up * mid_v) * s
        tris = sum(m.tris for m in members)
        for m in members:
            m.obj.hide_render = False
            m.obj.hide_viewport = False
            m.obj.scale = (s, s, s)
            m.obj.location = loc
            if m.back_view:
                m.obj.rotation_euler = (0, 0, math.pi)
        labels.append(make_label(scene, key, right * cx + up * (cy - 0.41 * C) + d * 5, q, 0.056 * C, f"{i}a"))
        labels.append(make_label(scene, f"{tris} tris", right * cx + up * (cy - 0.47 * C) + d * 5, q, 0.04 * C, f"{i}b"))
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    for ob in labels:
        data = ob.data
        bpy.data.objects.remove(ob)
        bpy.data.curves.remove(data)
    print("wrote", path)


def hinge_matrix(angle_deg):
    """Open the lid: about the hinge line, in export pose (the back edge is at -y there)."""
    hy = -CHEST_D / 2 * VOX
    hz = CHEST_SEAM * VOX
    return Matrix.Translation((0, hy, hz)) @ Matrix.Rotation(math.radians(angle_deg), 4, "X") @ Matrix.Translation((0, -hy, -hz))


def render_hero(scene, models, path, cell_w=1200, cell_h=900):
    """Both chests large, closed on the top row and open below, each in its own frame on a soft floor."""
    az, el = 28, 24
    d, q, right, up = view_axes(az, el)
    plane = bpy.data.meshes.new("HeroFloor")
    S = 200
    plane.from_pydata([(-S, -S, -0.001), (S, -S, -0.001), (S, S, -0.001), (-S, S, -0.001)], [], [(0, 1, 2, 3)])
    plane.update()
    floor_mat = bpy.data.materials.new("HeroFloor")
    floor_mat.use_nodes = True
    nt = floor_mat.node_tree
    nt.nodes.clear()
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    df = nt.nodes.new("ShaderNodeBsdfDiffuse")
    df.inputs[0].default_value = (0.22, 0.22, 0.22, 1)
    nt.links.new(df.outputs[0], o.inputs[0])
    plane.materials.append(floor_mat)
    floor = bpy.data.objects.new("HeroFloor", plane)
    scene.collection.objects.link(floor)
    sheet = np.zeros((cell_h * 2, cell_w * 2, 4), dtype=np.float32)
    tmp = tempfile.mkdtemp(prefix="vw_hero_")
    for col_i, way in enumerate(COLOURWAYS):
        for row_i, opened in enumerate((False, True)):
            setup_render(scene, cell_w, cell_h)
            hide_all(models)
            for part in ("Body", "Lid", "Lock"):
                m = models[f"Chest_{way}_{part}"]
                if opened and part == "Lock":
                    continue
                m.obj.hide_render = False
                m.obj.hide_viewport = False
                if opened and part == "Lid":
                    m.obj.matrix_world = hinge_matrix(106)
            corners = []
            for part in ("Body", "Lid", "Lock"):
                if opened and part == "Lock":
                    continue
                lo, hi = models[f"Chest_{way}_{part}"].export_bounds()
                mat = hinge_matrix(106) if (opened and part == "Lid") else Matrix.Identity(4)
                corners += [mat @ Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)]
            us = [v.dot(right) for v in corners]
            vs = [v.dot(up) for v in corners]
            target = right * ((max(us) + min(us)) / 2) + up * ((max(vs) + min(vs)) / 2)
            scale = max(max(us) - min(us), (max(vs) - min(vs)) * cell_w / cell_h) * 1.12
            get_camera(scene, scale, d, q, target)
            add_sun(scene, "Key", d + right * -0.9 + up * 0.9, 2.8, angle=14, colour=(1.0, 0.96, 0.88))
            add_sun(scene, "Fill", d + right * 1.2 + up * -0.1, 0.5, angle=40, colour=(0.85, 0.9, 1.0), shadow=False)
            raw = os.path.join(tmp, f"{way}_{row_i}.png")
            scene.render.filepath = raw
            bpy.ops.render.render(write_still=True)
            a = load_image(raw).astype(np.float32) / 255.0  # top down
            y0, x0 = row_i * cell_h, col_i * cell_w
            sheet[y0 : y0 + cell_h, x0 : x0 + cell_w] = a
            for part in ("Body", "Lid", "Lock"):
                models[f"Chest_{way}_{part}"].obj.matrix_world = Matrix.Identity(4)
    sheet[..., 3] = 1.0
    save_png(sheet[::-1], path)
    bpy.data.objects.remove(floor)
    bpy.data.meshes.remove(plane)
    print("wrote", path)


def low_quality_palette(render_mat):
    """The palette as a low-end device gets it: 256 px, box filtered. Shows whether cells bleed into each other."""
    tex = next(n for n in render_mat.node_tree.nodes if n.type == "TEX_IMAGE")
    img = tex.image
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    a = buf.reshape(h, w, 4)
    f = w // 256
    small = a.reshape(h // f, f, w // f, f, 4).mean(axis=(1, 3))
    big = np.repeat(np.repeat(small, f, axis=0), f, axis=1)
    img.pixels.foreach_set(big.reshape(-1))
    img.update()
    return buf


def render_debug(scene, models, folder, entries=None, render_mat=None):
    os.makedirs(folder, exist_ok=True)
    if entries and render_mat:
        render_sheet(scene, models, entries, os.path.join(folder, "small_icons.png"), 10, cell_px=96)
        original = low_quality_palette(render_mat)
        render_sheet(scene, models, entries, os.path.join(folder, "small_icons_palette256.png"), 10, cell_px=96)
        tex = next(n for n in render_mat.node_tree.nodes if n.type == "TEX_IMAGE")
        tex.image.pixels.foreach_set(original)
        tex.image.update()
    for way in COLOURWAYS:
        key = "Chest_" + way
        for name, az, el, opened in (("front", 0, 12, False), ("side", 90, 12, False), ("back", 180, 20, False), ("top", 25, 62, True), ("under", 25, -35, False), ("closeup", 25, 22, False)):
            setup_render(scene, 1200, 900)
            hide_all(models)
            d, q, right, up = view_axes(az, el)
            members = group_of(models, key)
            for m in members:
                if opened and m.part == "Lock":
                    continue
                m.obj.hide_render = False
                m.obj.hide_viewport = False
                if opened and m.part == "Lid":
                    m.obj.matrix_world = hinge_matrix(106)
            get_camera(scene, 3.4 if name == "closeup" else 8.0, d, q, Vector((-1.0, 2.0, 2.6)) if name == "closeup" else Vector((0, 0, 2.3)))
            add_sun(scene, "Key", d + right * -0.9 + up * 0.9, 2.8, angle=14, colour=(1.0, 0.96, 0.88))
            add_sun(scene, "Fill", d + right * 1.2 + up * -0.1, 0.5, angle=40, shadow=False)
            scene.render.filepath = os.path.join(folder, f"{key}_{name}.png")
            bpy.ops.render.render(write_still=True)
    for m in models.values():
        m.obj.matrix_world = Matrix.Identity(4)


# ─── Main ────────────────────────────────────────────────────────────────────


def main():
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    try:
        bpy.ops.export_scene.fbx.get_rna_type()
    except Exception:
        import addon_utils

        addon_utils.enable("io_scene_fbx")

    models, keys, kit = build_models()
    over = check_budget(models)
    pal = Palette(models)
    print(f"palette: {pal.colours} colours, {pal.count} cells of {(PAL // CELL) ** 2}, {pal.new} new since the last upload")
    arr = pal.image()
    palette_path = os.path.join(OUT, "voxel_palette.png")
    save_png(arr, palette_path)
    sha = hashlib.sha1((arr * 255).round().astype(np.uint8).tobytes()).hexdigest()
    check_frozen(pal, models, palette_path)

    plain = export_material()
    for m in models.values():
        build_mesh(m, pal, plain, scene)
    bpy.context.view_layer.update()
    written = export_fbx(models)
    rows = write_manifest(models, sha)
    write_filing_chunk(rows, uploaded_palette(sha))
    print("filing chunk:", FILE_CHUNK)

    report = {
        "palette": {"colours": pal.colours, "cells": pal.count, "sha1": sha},
        "batches": {str(b): {"meshes": n, "tris": sum(m.tris for m in models.values() if m.batch == b)} for b, (_, n) in written.items()},
        "kinds": {k: sum(1 for m in models.values() if m.kind == k) for k in sorted({m.kind for m in models.values()})},
        "max_auto_tris": max(m.tris for m in models.values() if m.kind != "chest"),
        "chest_tris": {m.key: m.tris for m in models.values() if m.kind == "chest"},
        "over": over,
        "why": {m.key: [m.kind, m.why, m.tris] for m in models.values()},
    }
    report_path = os.environ.get("VW_VOX_REPORT")
    if report_path:
        with open(report_path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(report, f, indent=1)

    if os.environ.get("VW_VOX_NO_RENDER"):
        print("renders skipped")
        return
    render_mat = render_material(palette_path)
    for m in models.values():
        m.obj.data.materials[0] = render_mat
    # Cape_Voxel carries shade only: preview it with a row colour, as the game will.
    models["Cape_Voxel"].obj.color = (0.58, 0.06, 0.03, 1)

    first = ["Chest_Wood", "Chest_Gem"] + [k for k in keys if k.startswith("Upgrade_")] + [k for k in kit if k in models and models[k].batch == 1]
    second = [k for k in keys if models[k].batch == 2]
    third = [k for k in models if models[k].batch == 3]
    render_sheet(scene, models, first, os.path.join(OUT, "contact-sheet.png"), 6, cell_px=320)
    render_sheet(scene, models, second, os.path.join(OUT, "contact-sheet-2.png"), 7, cell_px=280)
    render_sheet(scene, models, third, os.path.join(OUT, "contact-sheet-3.png"), 7, cell_px=280)
    fourth = [k for k in models if models[k].batch == 4]
    render_sheet(scene, models, fourth, os.path.join(OUT, "contact-sheet-4.png"), 4, cell_px=320)
    # contact-sheet-5.png comes from render_batch5_sheet.py, which also shows the helm worn. contact-sheet-6.png from render_batch6_sheet.py.
    render_hero(scene, models, os.path.join(OUT, "hero-chests.png"))
    debug = os.environ.get("VW_VOX_DEBUG")
    if debug:
        render_debug(scene, models, debug, first, render_mat)


if __name__ == "__main__":
    main()
