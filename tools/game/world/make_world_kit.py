"""VoxelWars world kit: hand-modelled, smooth autumn pieces on one shared painted atlas (slice 5: 30 pieces for the Gate B
sample, then 43 more for the rest of the hub, the mode statues and the island's underside).

Run headless:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/world/make_world_kit.py
Run in the open Blender (Blender MCP, execute_blender_code):
  p = r"<repo>/T-Interactive/games/voxelwars/tools/world/make_world_kit.py"
  exec(compile(open(p, encoding="utf-8").read(), p, "exec"), {"__name__": "__main__", "__file__": p})

Output:
  art/world/world_atlas.png       one painted atlas (1024), every colour on every piece except the Neon panes and coals
  art/world/batch-<n>.fbx         1 buildings, 2 light, words and blocks, 3 nature (the Gate B kit); 4 words, 5 mode statues,
                                  6 library and hall, 7 garden, shop and upgrades, 8 stage, yard and paths, 9 island
                                  underside. Every object is named exactly its key. A batch is written only when one of its
                                  meshes is new or changed: batch-1 and batch-2 are never rewritten (FROZEN_DIGESTS).
  art/world/fix-t40.fbx           Tree_Small_Yellow_CanopyLow alone (T40), so the one changed mesh imports by itself
  art/world/manifest.json         per mesh { key, piece, role, main, batch, tris, sizeStuds, centre, front, castShadow,
                                  collide, boxes, neonColour, light, points, digest }, in the filed model's frame (below);
                                  plus the cell rects
  art/world/sky/<face>.png        a 6-face dusk sky box, 1024 a face (Bk, Dn, Ft, Lf, Rt, Up, as Roblox's Sky names them);
                                  uploaded, so the run only checks it still matches and never rewrites it
  art/world/contact-sheet-2.png   every phase-two piece at true scale beside the blocky character, labelled by key
  art/world/statues-still-1.png   the six mode statues in a row on the plaza floor at dusk, eye level, about 25 studs
  art/world/contact-sheet-1.png, kit-still-1.png, kit_still.blend   the Gate B record, made again only on request
  world/49_file_worldkit.luau     the filing chunk (Studio, Edit), written only once art/uploaded-world.json holds the
                                  uploaded id of this exact atlas (same sha1); until then the run says why it did not.
                                  Town-kit rows (batch 10+) join it only once a WorldAtlas2 row holds world_atlas_2.png's id
  Town kit v2 (slice 5 phase three, Gate S):
  art/world/world_atlas_2.png     the second painted sheet (1024) the town kit maps to; world_atlas.png never changes again
  art/world/batch-10.fbx          building kit v2 (walls, corners, floor, ceiling, roof, gable, chimney, dormer); 11 the
                                  Forge's props; 12 the green tree
  art/world/forge-placement.json  the Forge placed from the kit at the greybox's coordinates, with its triangle total
                                  (the run stops over FORGE_TRIS_CAP)
  art/world/gate-s-1-forge-outside.png, gate-s-2-forge-inside.png, gate-s-3-trees.png, contact-sheet-town-1.png
  Town kit run 1 (everything outside the rooms; batches 1-12 must keep their digests, check_town_frozen):
  art/world/world_atlas_3.png     the third painted sheet (1024): floors, river, outdoor stone, canopies, the green far tree
  art/world/batch-13.fbx          the rest of the building kit (door 12, attic, turrets, gate tower, spires, boards,
                                  canopies); 14 the plaza, terrace, portal, Hall of Fame, yard and lookout; 15 the river
                                  and bridges; 16 nature and the island's rim and underside
  art/world/<library|classes|locker|shop|vault>-placement.json   each building's outside at the greybox's numbers
  art/world/town-placement.json   the town's outside by MapTown zone, with what each piece replaces in the greybox
  art/world/town-kit-1-plaza.png, town-kit-2-classes.png, contact-sheet-town-2.png (batch 13), contact-sheet-town-3.png
  Town kit run 2 (the five rooms; batches 1-16, all 219 meshes, must keep their digests, check_town_frozen):
  art/world/world_atlas_3.png     gains 12 cells in its free space (paintings, rug, runner, globe, mirror, goods, coins,
                                  vault steel, gems); prove_sheet3 shows no run-1 cell moved or changed a pixel
  art/world/batch-17.fbx          the shared room kit (plank floor, the Vault's ceiling well, table, chair, stool, barrel
                                  cradle, paintings, rug, runner); 18 the Shop and the Vault; 19 the Locker and the Library
  art/world/<library|classes|locker|shop|vault>-placement.json   gain the room's rows (interior: true), with the Glow
                                  count, the room's totals against what run 1 left, and greyboxRoom (what the room replaces)
  art/world/town-room-1-shop.png .. town-room-5-library.png, contact-sheet-town-4.png (batches 17-19)
  T64 (2026-11-06; all 256 meshes of batches 1-19 must keep their digests but the three re-cut ceiling pieces):
  art/world/fix-ceiling.fbx       Ceiling_Panel_8x16, Ceiling_Beam_40 and Ceiling_Oculus_16 re-cut with hard faces (no
                                  position shared across a hard edge, so Roblox's weld cannot round them), same boxes,
                                  centres, triangles and cells; batch-10.fbx and batch-17.fbx are not rewritten
  art/world/town-fix-ceiling.png  the Vault's ceiling from below, every mesh shaded as Roblox will (weld_normals)
  T66 (2026-11-06; all 256 meshes must keep their digests but the 17 re-cut pieces, RECUT):
  art/world/fix-flat.fbx          Sign_Board_18/_21/_25/_28/_Carved, Door_Hood_12, Vault_Door_Round and the seven Kerb_*
                                  re-cut with hard faces (FLAT_FIX), same boxes, centres, collision boxes, triangles and
                                  cells; batch-11, -13, -15 and -18.fbx are not rewritten
  art/world/town-fix-flat.png     four weld-shaded panels: the Library's and the Forge's fronts, the north river's
                                  kerbs, the Vault's door (FLAT_SHOTS)
  The premium Vault (architecture-vault.md section 1, 2026-11-06; batches 1-19 and the fix files keep their digests):
  art/world/world_atlas_4.png     the fourth painted sheet (1024): the showpieces' own hand-laid maps (CELLS4, ISLES4),
                                  4 px gutters; sheets 1-3 never change
  art/world/batch-20.fbx          Chest_Vault_Wood and Chest_Vault_Gem (Body, Lid, Lock, Crest, Spill_Pane meshes; the
                                  filing names them by their part), Coin_Spill_Plinth, Gem_Spill_Plinth
  art/world/fx_vault_shaft.png    the WellShaft Beam's texture, 64 x 256 RGBA (its own upload)
  art/world/vault-placement.json  gains the four pieces and the room's fx Parts (kind fx: Vault_Well_Light with its Glow,
                                  ShaftTop / ShaftBottom and Beam WellShaft, FxAnchor_WellDust, FxGlint_PileN / _PileS)
  art/world/vault-chests-1-room.png, -2-closeup.png, -3-side-by-side.png, strip-vault-chests.png   Gate V (VW_WORLD_ONLY=vault)
  The match-map decor (architecture-arenas.md sections 1a, 4 and 5, REVISION 2 of 2026-11-07; batches 1-20 and the fix
  files keep their digests):
  art/world/world_atlas_5.png     the fifth painted sheet (512): CELLS5 as REVISION 2 gives them (the seven batch-22 cells
                                  at their revision-1 pixel sizes), islands per cell (ISLES5), 4 px gutters; sheets 1-4
                                  never change; nothing on it files before its WorldAtlas5 id
  art/world/batch-21.fbx          retired (REVISION 2): the island bodies are block isles, Parts in the blocks' own look,
                                  never meshes; the file is in T-Interactive/_archive/2026-11-07/voxelwars-batch-21/
  art/world/batch-22.fbx          Shrine_Ring, Shrine_Drip (+ _Pane), Ruin_Arch, Stand_Tiers_24, Pine_Snow, Shelf_Wall_MM,
                                  Skin_Table_2x1, Skin_Bookcase_5x2; TARGET5 stops the run on a triangle target, a size
                                  more than 2% off or an origin off its rule, check_weld5 on a flat face bent
  art/world/arena-look-<mode>.png (bedwars, skywars, duels, tntrun, spleef, murdermystery, training),
  art/world/arena-pieces-contact.png and art/world/arena-isles-contact.png   Gate M (VW_WORLD_ONLY=arenas): each map
                                  rebuilt from its Build formulas as cubes, its block isles as cubes of the same blocks
                                  (section 1a's shapes and themes), dressed at section 4's rows (the Seat rule checked),
                                  from section 5's camera, two closer looks under it

Environment switches:
  VW_WORLD_NO_RENDER=1            skip every render
  VW_WORLD_ONLY=room1,room2,room3,room4,room5,sheet4   make only these images (the default); plaza,classes,sheet2,
                                  sheet3 remake run 1's record, outside,inside,trees,sheet the Gate S record,
                                  fixceiling the T64 still (town-fix-ceiling.png) and fixflat the T66 still; vault the
                                  premium Vault's Gate V stills and motion strip (VW_WORLD_VAULT=room,close,pair,strip
                                  picks among them); arenas Gate M's seven stills and two contact sheets
                                  (VW_WORLD_ARENAS=BedWars,...,contact,isles picks among them, VW_WORLD_ARENA_OUT=<dir>
                                  writes them elsewhere)
  VW_WORLD_FIX_LOOK="name:x,y,z:ax,ay,az|..."   framing aid: weld-shaded drafts of the Vault into VW_WORLD_LOOK_DIR
  VW_WORLD_FLAT_LOOK="name:room:x,y,z:ax,ay,az|..."   framing aid: one weld-shaded draft sheet of up to four panels
                                  (room "-" outdoors) into VW_WORLD_LOOK_DIR
  VW_WORLD_ROOM_LOOK="Room:name:x,y,z:ax,ay,az|..."   framing aid: draft room views into VW_WORLD_LOOK_DIR
  VW_WORLD_DRAFT=1                stills at half size and 16 samples, for framing
  VW_WORLD_RENDER_PHASE2=1        also make statues-still-1 and contact-sheet-2 again (the phase-two record; off by default)
  VW_WORLD_FILING_PREVIEW2=<file> write the filing chunk as it will be with the town kit, with id 0 (refuses to run)
  VW_WORLD_RENDER_OLD=1           with VW_WORLD_RENDER_PHASE2, also the Gate B sheet, still and .blend (the record)
  VW_WORLD_BUDGET_SCALE=<f>       multiply every budget by f (proves the stop: 0.1 must stop the run)
  VW_WORLD_FILING_PREVIEW=<file>  with no uploaded atlas, write the filing chunk there anyway, with an id that makes it
                                  refuse to run (for review only)

The filed frame (T39, Studio 2026-11-05). Import 3D gives each MeshPart a PivotOffset at the file's origin, and the
filing's half turn about Y leaves that pivot at the origin turned half about Y, so a filed model's pivot faces the other
way from its stored parts (Model.WorldPivot is ignored once a PrimaryPart is set). PivotTo therefore places every piece
turned half: at an identity pivot a piece's front, and a word's readable face, points +Z, and its right-hand side (seen
from the front) is +X. The manifest gives centre, boxes and points in that frame. The filing chunk keeps the stored
(pre-turn) numbers its formula has always used, so filing again rebuilds today's models exactly.

Roblox welds vertices that share a position and averages their normals (Import 3D test, 2026-11-05: the letters came
out pillowy). So a flat face that meets a bevel gets a support loop SUPPORT studs inside its edge, which takes the bend,
and the two sides of a cloth or a blade sit BACK_GAP apart so they can never be welded together. Custom normals are
still written; nothing relies on them.

Rules this script keeps, because the pieces end up as Roblox MeshParts:
  One albedo texture, smooth shading from the mesh normals, nothing else. No normal maps, no displacement, no
  procedural shader at render time. The render material is a plain diffuse of the atlas with distance fog.
  A pane is its own mesh with no texture, because Neon cannot take one. Every face is single-sided, as in Roblox,
  and the render culls backfaces, so a flipped face shows up in the still.

Axes. Pieces are authored with x = viewer's right, y = depth away from the viewer, z = up, front at low y, origin on
the ground at the piece's centre, 1 unit = 1 stud (Cliff_Hanging_* and Roots_Hanging hang from their origin instead).
Meshes are written in an "export pose" (authored turned 180 degrees about z), the same as tools/models/make_voxels.py,
so the FBX can use plain Y-up, -Z-forward with baked transforms: a stored part's front faces -Z and +Y is up, and the
filed model's pivot turns that to +Z (above). Manifest numbers are Roblox axes in the pivot's frame: authored (x, y, z)
is (x, z, -y) there.

Atlas. CELLS holds pixel rects measured from the top left. Imported meshes keep their UVs for good, so once the atlas
has been uploaded a cell can be added but never moved. Timber and stone are trim sheets: TRIM names the rows for the
four faces and four bevels of a bevelled beam, so one painted strip dresses every member.

Adding a piece: write a function that returns its MeshB list and decorate it with @piece(key, kind, batch). Its budget
comes from BUDGET by kind; a mesh whose key ends in _Pane is not counted. The run stops if any piece is over.

Everything is deterministic: same script, same atlas and meshes (the manifest digests prove it), in the open Blender
and headless. Every random number comes from a generator seeded by the name of the cell or piece.
"""
import hashlib
import json
import math
import os
import random
import sys
import zlib

import bpy
import numpy as np
from mathutils import Matrix, Vector, geometry

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
ART = os.path.join(GAME, "art")
OUT = os.path.join(ART, "world")
ATLAS_PATH = os.path.join(OUT, "world_atlas.png")
RIG_BLEND = os.path.join(ART, "blender", "vw_mc_rig.blend")
SKIN_PNG = os.path.join(ART, "skins", "upload", "Skin_Default.png")
ITEM_FBX = os.path.join(ART, "models", "batch-2.fbx")
ITEM_PALETTE = os.path.join(ART, "models", "voxel_palette.png")

ATLAS_PX = 1024
GUTTER = 8  # pixels of edge colour around each cell, so mip maps do not bleed a neighbour in

# Triangles per piece. A pane is not counted. The FBX is triangulated, so these are the numbers Roblox sees.
BUDGET = {
    "tree": 2200, "tree_small": 1500, "tree_far": 360, "rock": 240, "plant": 200, "prop": 320, "building": 560, "light": 500, "word": 1500, "block": 400,
    "statue": 2200, "cliff": 700,  # phase two: a mode statue with its plinth; a rocky mass under or on the island's rim
    "room": 800, "furniture": 400,  # town kit v2: a wall, floor, ceiling or roof module with both faces; a piece of furniture
    # town kit run 1 (batches 13-16): a tower storey (four framed faces in one mesh) or a spire; a paved slab cut to its
    # greybox rectangle; a long kerb; a bridge (deck and both parapets); a water surface or fall; a one-off landmark
    # (fountain, portal lintel, outcrop); the island's whole underside
    "tower": 1600, "paving": 1200, "kerb": 400, "bridge": 1200, "water": 600, "landmark": 2000, "island": 3000,
    # the premium Vault (batch 20): a display chest the prompt's camera sees from 16-20 studs (architecture-vault section 1)
    "showpiece": 3000,
}
TOWN_TRIS_CAP = 350000  # architecture-town section 8: the whole town as placed
FORGE_TRIS_CAP = 30000  # the whole Forge as placed (shell, upper storey, roof, interior, courtyard), panes included

PANE_COLOUR = "#FFB352"  # Neon pane colour (MeshPart.Color); not in the atlas, because Neon takes no texture


# ─── Colour helpers ──────────────────────────────────────────────────────────


def hx(h):
    h = h.lstrip("#")
    return np.array([int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)], dtype=np.float64)


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def blend(a, b, t):
    """Mix two colours (or colour arrays) by a mask."""
    t = np.asarray(t)
    if t.ndim == 2:
        t = t[..., None]
    return a + (b - a) * t


def ramp(stops, t):
    """Piecewise colour ramp: stops = [(position, "#hex"), ...]."""
    pos = [p for p, _ in stops]
    cols = np.array([hx(c) for _, c in stops])
    return np.stack([np.interp(t, pos, cols[:, ch]) for ch in range(3)], axis=-1)


def srgb_to_linear(c):
    c = np.asarray(c)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


# ─── Noise ───────────────────────────────────────────────────────────────────


def grid(w, h):
    """s and t arrays, 0..1. Row 0 is the bottom of the cell (t = 0), as in UV space."""
    s = np.linspace(0.0, 1.0, w)
    t = np.linspace(0.0, 1.0, h)
    return np.meshgrid(s, t)


def vnoise(rng, w, h, cx, cy, wrap_x=False):
    g = rng.random((cy + 1, cx + 1))
    if wrap_x:
        g[:, -1] = g[:, 0]
    xs = np.linspace(0.0, cx, w)
    ys = np.linspace(0.0, cy, h)
    xi = np.minimum(xs.astype(int), cx - 1)
    yi = np.minimum(ys.astype(int), cy - 1)
    fx = xs - xi
    fy = ys - yi
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    a, b = g[np.ix_(yi, xi)], g[np.ix_(yi, xi + 1)]
    c, d = g[np.ix_(yi + 1, xi)], g[np.ix_(yi + 1, xi + 1)]
    return (a * (1 - fx) + b * fx) * (1 - fy)[:, None] + (c * (1 - fx) + d * fx) * fy[:, None]


def fbm(rng, w, h, cx, cy, octaves=4, wrap_x=False):
    out = np.zeros((h, w))
    amp, total = 1.0, 0.0
    for i in range(octaves):
        out += amp * vnoise(rng, w, h, cx << i, cy << i, wrap_x)
        total += amp
        amp *= 0.5
    return norm(out / total)


def norm(a):
    return (a - a.min()) / max(a.max() - a.min(), 1e-9)


def seeded(name):
    """A generator pair seeded by a name, so adding a cell or a piece never disturbs another."""
    seed = zlib.crc32(name.encode("utf-8"))
    return np.random.default_rng(seed), random.Random(seed)


# ─── Atlas: cell layout ──────────────────────────────────────────────────────

# Cells as (name, width, height) in pixels, packed left to right into shelves in this order (the Gate B layout).
# Sizes aim at TEXEL pixels a stud on the piece that uses the cell most. The Gate B atlas was uploaded on 2026-11-05
# (art/uploaded-world.json), so FROZEN_CELLS holds its rects for good: imported meshes keep their UVs, a frozen cell
# never moves and keeps its exact pixels. Painting only the frozen cells must give FROZEN_ATLAS_SHA1, or the run stops.
CELL_SIZES = [
    ("bark", 240, 288), ("plaster", 288, 240), ("shingle", 288, 208),
    ("rock", 160, 160), ("leaf_orange", 256, 144), ("leaf_red", 256, 144), ("leaf_yellow", 256, 144),
    ("gold_face", 160, 144), ("gold_edge", 128, 144), ("cloth", 192, 144), ("crate_side", 128, 128), ("crate_top", 128, 128), ("block_stone", 128, 128),
    ("timber", 384, 120), ("stone", 288, 120), ("pumpkin", 144, 96),
    ("awning", 288, 96), ("iron", 64, 96), ("hay", 120, 72), ("grass", 64, 64), ("endgrain", 48, 48), ("petals", 64, 32),
]
FROZEN_CELLS = {
    "bark": (16, 16, 240, 288), "plaster": (272, 16, 288, 240), "shingle": (576, 16, 288, 208), "rock": (16, 320, 160, 160),
    "leaf_orange": (192, 320, 256, 144), "leaf_red": (464, 320, 256, 144), "leaf_yellow": (736, 320, 256, 144),
    "gold_face": (16, 496, 160, 144), "gold_edge": (192, 496, 128, 144), "cloth": (336, 496, 192, 144),
    "crate_side": (544, 496, 128, 128), "crate_top": (688, 496, 128, 128), "block_stone": (832, 496, 128, 128),
    "timber": (16, 656, 384, 120), "stone": (416, 656, 288, 120), "pumpkin": (720, 656, 144, 96), "awning": (16, 792, 288, 96),
    "iron": (320, 792, 64, 96), "hay": (400, 792, 120, 72), "grass": (536, 792, 64, 64), "endgrain": (616, 792, 48, 48),
    "petals": (680, 792, 64, 32),
}
FROZEN_ATLAS_SHA1 = "da7ffdcbebc98142f26e695568405dd867c66f9d"  # the uploaded atlas, rbxassetid 102998474751872
# Every atlas id a filed mesh may still point at; the filing chunk repoints them (it leaves out the id it files with, so
# the phase-two id below changes nothing until world_atlas.png is uploaded a third time).
OLD_ATLAS_IDS = [102998474751872, 98156772186859]

# Phase two cells: explicit rects in the free area only (about 30% of the sheet: the right ends of shelves 1, 3, 4 and 5,
# the strips under the plaster and the shingle, under the petals, and the bottom strip). Each keeps the 16 px gap, so
# its 8 px gutter never touches a frozen cell's gutter (checked: check_cells).
NEW_CELLS = {
    "cloth_blue": (880, 16, 128, 120), "cloth_green": (880, 152, 128, 120), "cloth_gold": (880, 656, 128, 120),
    "steel": (576, 240, 64, 64), "snow": (656, 240, 64, 64), "burlap": (736, 240, 64, 64), "shield": (816, 240, 48, 48),
    "glass": (272, 272, 32, 32), "water": (320, 272, 32, 32), "paper": (368, 272, 64, 32), "linen": (448, 272, 64, 32),
    "felt": (528, 272, 32, 32), "wax": (976, 496, 32, 128), "turf": (680, 840, 64, 48), "books": (760, 792, 128, 96),
    "leaf_olive": (904, 792, 112, 96), "velvet": (16, 904, 128, 112), "target": (160, 904, 96, 96), "tnt": (272, 904, 128, 64),
    "cliff": (416, 904, 320, 112), "ashlar": (752, 904, 128, 96),
}
TEXEL = 24.0


def pack_cells(sizes, size=ATLAS_PX, gap=16):
    cells, x, y, row_h = {}, gap, gap, 0
    for name, w, h in sizes:
        if x + w + gap > size:
            x, y, row_h = gap, y + row_h + gap, 0
        cells[name] = (x, y, w, h)
        x += w + gap
        row_h = max(row_h, h)
    if y + row_h + gap > size:
        raise RuntimeError("atlas full: the cells need more than %d px" % size)
    return cells


def check_cells(frozen, new, size=ATLAS_PX):
    """Stops if the frozen rects are not the Gate B packing, or if any cell's gutter-padded rect leaves the sheet or
    touches another's (rects as x, y, w, h from the top left)."""
    if frozen != pack_cells(CELL_SIZES):
        raise RuntimeError("FROZEN_CELLS differ from the Gate B packing of CELL_SIZES")
    pads = {}
    for name, (x, y, w, h) in list(frozen.items()) + list(new.items()):
        if name in pads:
            raise RuntimeError("cell named twice: " + name)
        x0, y0, x1, y1 = x - GUTTER, y - GUTTER, x + w + GUTTER, y + h + GUTTER
        if x0 < 0 or y0 < 0 or x1 > size or y1 > size:
            raise RuntimeError("cell %s leaves the atlas" % name)
        for other, (a0, b0, a1, b1) in pads.items():
            if x0 < a1 and a0 < x1 and y0 < b1 and b0 < y1:
                raise RuntimeError("cells %s and %s overlap (gutters included)" % (name, other))
        pads[name] = (x0, y0, x1, y1)
    return pads


check_cells(FROZEN_CELLS, NEW_CELLS)
CELLS = dict(FROZEN_CELLS)
CELLS.update(NEW_CELLS)

# Town kit v2 (batches KIT2_SINCE and later: the walk-in buildings, their rooms and props, the green tree) paints on a
# second 1024 sheet, world_atlas_2.png, so world_atlas.png (uploaded twice, 91% full) never changes again. A mesh takes
# its texture from exactly one sheet: uv() tags every corner with its sheet, MeshB records the sheets a mesh used, and
# the run stops on a mesh that mixes them. A piece may still have meshes on different sheets (Tree_Large_Green: its trunk
# is the autumn trunk's bark on sheet 1, its canopy on sheet 2). Rects are explicit and checked like NEW_CELLS. The sheet
# was uploaded on 2026-11-06 (art/uploaded-world.json, WorldAtlas2), so UPLOADED_CELLS2 holds its rects for good: a new
# cell goes in free space only, and the run stops if an uploaded rect moves or goes.
ATLAS2_PATH = os.path.join(OUT, "world_atlas_2.png")
KIT2_SINCE = 10
TEXEL2 = 24.0
CELLS2 = {
    "plaster_out": (16, 16, 320, 384), "slate": (352, 16, 192, 384), "plaster_in": (560, 16, 256, 256), "shields": (560, 288, 256, 64),
    "leather": (832, 16, 128, 96), "wax2": (976, 16, 32, 96), "coal": (832, 128, 96, 96), "iron2": (944, 128, 64, 96),
    "glass_window": (832, 240, 64, 96), "brass2": (912, 240, 64, 64), "endgrain2": (912, 320, 48, 48), "water2": (832, 352, 48, 48),
    "masonry": (16, 416, 256, 256), "planks": (288, 416, 256, 256), "leaf_green": (560, 416, 256, 144), "leaf_amber": (560, 576, 256, 144),
    "shutters": (832, 416, 128, 64), "timber2": (16, 688, 512, 120), "roof_tile": (16, 824, 256, 128), "canopy": (288, 824, 256, 128),
    "plinth": (560, 736, 384, 96), "signboard": (560, 848, 320, 80),
    "shutters2": (832, 496, 128, 64),  # town kit run 1: blue (s < 0.5) and ochre shutters, in the free right-hand column
}
# Studs one whole cell covers where a face maps a window of it (rect_uv); the rest map TEXEL2 pixels a stud.
CELL2_STUDS = {"plaster_out": (16.0, 19.2), "plaster_in": (12.8, 12.8), "slate": (8.0, 16.0), "planks": (8.0, 8.0), "masonry": (10.6, 10.6), "plinth": (16.0, 4.0)}


def check_rects(cells, size=ATLAS_PX, gutter=GUTTER):
    """Stops if a gutter-padded rect leaves the sheet or touches another's (rects as x, y, w, h from the top left)."""
    pads = {}
    for name, (x, y, w, h) in cells.items():
        x0, y0, x1, y1 = x - gutter, y - gutter, x + w + gutter, y + h + gutter
        if x0 < 0 or y0 < 0 or x1 > size or y1 > size:
            raise RuntimeError("cell %s leaves the atlas" % name)
        for other, (a0, b0, a1, b1) in pads.items():
            if x0 < a1 and a0 < x1 and y0 < b1 and b0 < y1:
                raise RuntimeError("cells %s and %s overlap (gutters included)" % (name, other))
        pads[name] = (x0, y0, x1, y1)
    return pads


check_rects(CELLS2)
if set(CELLS2) & set(CELLS):
    raise RuntimeError("a cell name is on both sheets: " + ", ".join(sorted(set(CELLS2) & set(CELLS))))
UPLOADED_CELLS2 = {
    "plaster_out": (16, 16, 320, 384), "slate": (352, 16, 192, 384), "plaster_in": (560, 16, 256, 256), "shields": (560, 288, 256, 64),
    "leather": (832, 16, 128, 96), "wax2": (976, 16, 32, 96), "coal": (832, 128, 96, 96), "iron2": (944, 128, 64, 96),
    "glass_window": (832, 240, 64, 96), "brass2": (912, 240, 64, 64), "endgrain2": (912, 320, 48, 48), "water2": (832, 352, 48, 48),
    "masonry": (16, 416, 256, 256), "planks": (288, 416, 256, 256), "leaf_green": (560, 416, 256, 144), "leaf_amber": (560, 576, 256, 144),
    "shutters": (832, 416, 128, 64), "timber2": (16, 688, 512, 120), "roof_tile": (16, 824, 256, 128), "canopy": (288, 824, 256, 128),
    "plinth": (560, 736, 384, 96), "signboard": (560, 848, 320, 80), "shutters2": (832, 496, 128, 64),
}
if any(CELLS2.get(name) != rect for name, rect in UPLOADED_CELLS2.items()):
    raise RuntimeError("a world_atlas_2.png cell uploaded on 2026-11-06 moved or went: " + ", ".join(
        sorted(name for name, rect in UPLOADED_CELLS2.items() if CELLS2.get(name) != rect)))

# Town kit run 1 (batches KIT3_SINCE and later: the plaza, terrace, portal, river, bridges, canopies and the green far
# tree) paints on a third 1024 sheet, world_atlas_3.png. Why a third 1024 and not a 2048 re-pack of sheet 2: sheet 2 has
# about 10% free (it gains only shutters2), 1024 uploads are proven twice while a 2048 one is not (Roblox may serve it
# at 1024), and sheet 2's Forge rects stay exactly where Gate S rendered them. The outdoor pieces keep their own stone,
# timber and iron cells here (a mesh takes one sheet), painted by the same hands with their own seeds. Uploaded with
# run 2's cells on 2026-11-06 (WorldAtlas3), so UPLOADED_CELLS3 holds all 28 rects for good, as UPLOADED_CELLS2 does.
ATLAS3_PATH = os.path.join(OUT, "world_atlas_3.png")
KIT3_SINCE = 13
CELLS3 = {
    "paving": (16, 16, 320, 320), "stone3": (352, 16, 256, 256), "river": (624, 16, 256, 256),
    "iron3": (896, 16, 64, 96), "endgrain3": (896, 128, 48, 48), "brass3": (960, 128, 48, 48), "soil3": (896, 192, 112, 64),
    "coping": (352, 288, 256, 96), "timber3": (624, 288, 256, 120), "bark3": (896, 272, 96, 128),
    "setts": (16, 352, 192, 192), "waterfall": (224, 352, 112, 256), "canopy_green": (352, 400, 256, 128),
    "leaf_green3": (624, 424, 256, 144), "canopy_blue": (352, 544, 256, 128), "medallion": (16, 560, 192, 192),
}
# Studs one whole cell covers where a piece maps by position (paving tiles, kerbs, walls); others map TEXEL2 a stud.
CELL3_STUDS = {"paving": (10.0, 10.0), "setts": (6.0, 6.0), "river": (16.0, 16.0), "stone3": (10.6, 10.6), "coping": (8.0, 2.0)}
# Town kit run 2 (the rooms) adds cells to sheet 3 only, in its free space (below bark3, leaf_green3, canopy_blue, the
# waterfall and the medallion): four original paintings, a rug, a runner, a globe's map, a mirror's silvering, shop goods,
# coins, a vault door's steel face and gem studs. No run-1 rect moves (prove_sheet3 checks every run-1 cell's pixels).
CELLS3_RUN1 = dict(CELLS3)
CELLS3.update({
    "mirror3": (896, 416, 64, 96), "gems3": (976, 416, 32, 64), "painting_portrait": (896, 528, 96, 128), "runner3": (896, 672, 96, 192),
    "goods3": (624, 584, 256, 192), "vault3": (624, 792, 160, 160), "coins3": (800, 792, 80, 96),
    "painting_hills": (352, 688, 160, 120), "painting_ship": (352, 824, 160, 120), "rug3": (224, 624, 112, 112),
    "painting_peaks": (16, 768, 160, 120), "globe3": (16, 904, 128, 64),
})
check_rects(CELLS3)
if set(CELLS3) & (set(CELLS) | set(CELLS2)):
    raise RuntimeError("a cell name is on two sheets: " + ", ".join(sorted(set(CELLS3) & (set(CELLS) | set(CELLS2)))))
UPLOADED_CELLS3 = {
    "paving": (16, 16, 320, 320), "stone3": (352, 16, 256, 256), "river": (624, 16, 256, 256),
    "iron3": (896, 16, 64, 96), "endgrain3": (896, 128, 48, 48), "brass3": (960, 128, 48, 48), "soil3": (896, 192, 112, 64),
    "coping": (352, 288, 256, 96), "timber3": (624, 288, 256, 120), "bark3": (896, 272, 96, 128),
    "setts": (16, 352, 192, 192), "waterfall": (224, 352, 112, 256), "canopy_green": (352, 400, 256, 128),
    "leaf_green3": (624, 424, 256, 144), "canopy_blue": (352, 544, 256, 128), "medallion": (16, 560, 192, 192),
    "mirror3": (896, 416, 64, 96), "gems3": (976, 416, 32, 64), "painting_portrait": (896, 528, 96, 128), "runner3": (896, 672, 96, 192),
    "goods3": (624, 584, 256, 192), "vault3": (624, 792, 160, 160), "coins3": (800, 792, 80, 96),
    "painting_hills": (352, 688, 160, 120), "painting_ship": (352, 824, 160, 120), "rug3": (224, 624, 112, 112),
    "painting_peaks": (16, 768, 160, 120), "globe3": (16, 904, 128, 64),
}
if any(CELLS3.get(name) != rect for name, rect in UPLOADED_CELLS3.items()):
    raise RuntimeError("a world_atlas_3.png cell uploaded on 2026-11-06 moved or went: " + ", ".join(
        sorted(name for name, rect in UPLOADED_CELLS3.items() if CELLS3.get(name) != rect)))

# The premium Vault (architecture-vault.md section 1, batch 20): the room's showpieces paint on a dedicated fourth 1024
# sheet, world_atlas_4.png, at about 50 px a stud on the chests (2-3x the kit's furniture), so sheets 1-3 never change.
# Each cell is a hand-laid map of one model (islands, ISLES4) rather than a trim, so light and wear are painted where they
# fall on that model. Slots are 512 or 256 px with 4 px gutters (GUTTER4): a cell's rect sits 4 px inside its slot. The
# Game Master froze these rects at upload on 2026-11-07 (WorldAtlas4), so UPLOADED_CELLS4 holds all 5 for good.
ATLAS4_PATH = os.path.join(OUT, "world_atlas_4.png")
KIT4_SINCE = 20
GUTTER4 = 4
CELLS4 = {
    "chest_wood": (4, 4, 504, 504), "chest_gem": (516, 4, 504, 504),
    "crest_gem": (4, 516, 248, 248), "spill_coins": (260, 516, 248, 248), "spill_gems": (516, 516, 248, 248),
}
UPLOADED_CELLS4 = {
    "chest_wood": (4, 4, 504, 504), "chest_gem": (516, 4, 504, 504),
    "crest_gem": (4, 516, 248, 248), "spill_coins": (260, 516, 248, 248), "spill_gems": (516, 516, 248, 248),
}
check_rects(CELLS4, gutter=GUTTER4)
if set(CELLS4) &(set(CELLS) | set(CELLS2) | set(CELLS3)):
    raise RuntimeError("a cell name is on two sheets: " + ", ".join(sorted(set(CELLS4) & (set(CELLS) | set(CELLS2) | set(CELLS3)))))
if any(CELLS4.get(name) != rect for name, rect in UPLOADED_CELLS4.items()):
    raise RuntimeError("a world_atlas_4.png cell frozen at upload moved or went")

# Rows of a trim sheet, in pixels from the cell's bottom: face, bevel, face, bevel, ... around a beam. 24 px faces
# and 6 px bevels give about TEXEL on a 1-stud beam.
TRIM = [0, 24, 30, 54, 60, 84, 90, 114, 120]
SHINGLE_ROWS = 5
SHINGLE_COLS = 8
MODULE = 12.0  # studs: the building module, and the width the shingle cell covers


class _UV1(tuple):
    """A UV on world_atlas.png (a plain pair to everything else)."""

    __slots__ = ()
    atlas = 1


class _UV2(tuple):
    """A UV on world_atlas_2.png."""

    __slots__ = ()
    atlas = 2


class _UV3(tuple):
    """A UV on world_atlas_3.png."""

    __slots__ = ()
    atlas = 3


class _UV4(tuple):
    """A UV on world_atlas_4.png (the Vault's showpieces)."""

    __slots__ = ()
    atlas = 4


def uv(cell, s, t):
    """Atlas UV of cell coordinates s, t (0..1, t = 0 at the cell's bottom). Stays inside the painted area. The pair
    carries the sheet it belongs to (.atlas), so a mesh knows which texture it needs."""
    if cell in CELLS2:
        x, y, w, h = CELLS2[cell]
        kind = _UV2
    elif cell in CELLS3:
        x, y, w, h = CELLS3[cell]
        kind = _UV3
    elif cell in CELLS4:
        x, y, w, h = CELLS4[cell]
        kind = _UV4
    else:
        x, y, w, h = CELLS[cell]
        kind = _UV1
    s, t = min(max(s, 0.0), 1.0), min(max(t, 0.0), 1.0)
    yb = ATLAS_PX - (y + h)
    return kind(((x + 0.5 + s * (w - 1)) / ATLAS_PX, (yb + 0.5 + t * (h - 1)) / ATLAS_PX))


# ─── Atlas: painters ─────────────────────────────────────────────────────────
# Each painter returns an (h, w, 3) sRGB array with row 0 at the cell's bottom. Painted, not photographic: broad value
# shapes first, then strokes, so a piece still reads when Roblox serves a lower mip.


def bands(T, h):
    """(row px, list of (lo, hi) face rows, list of (lo, hi) bevel rows) of a trim sheet."""
    py = T * TRIM[-1]
    faces = [(TRIM[i], TRIM[i + 1]) for i in range(0, 8, 2)]
    bevels = [(TRIM[i], TRIM[i + 1]) for i in range(1, 8, 2)]
    return py, faces, bevels


def paint_timber(w, h, rng, pyr):
    S, T = grid(w, h)
    warp = fbm(rng, w, h, 5, 6, 3)
    rings = np.sin(T * h / 3.3 + warp * 12.0)
    fine = fbm(rng, w, h, 8, 70, 3)
    broad = fbm(rng, w, h, 4, 7, 3)
    tone = norm(0.55 * broad + 0.45 * fine)
    col = ramp([(0.0, "#3A2213"), (0.45, "#5B381E"), (0.8, "#7B5230"), (1.0, "#98703F")], tone)
    col = col * (1.0 - 0.36 * smooth(0.62, 0.98, rings))[..., None]
    for _ in range(10):  # knots
        cx, cy = pyr.uniform(0.04, 0.96) * w, pyr.uniform(0.05, 0.95) * h
        rx, ry = pyr.uniform(7, 13), pyr.uniform(3, 6)
        d = np.sqrt(((S * w - cx) / rx) ** 2 + ((T * h - cy) / ry) ** 2)
        col = blend(col, hx("#27160C"), (1 - smooth(0.45, 1.0, d)) * 0.8)
        col = col * (1 - 0.2 * ((d > 1.0) & (d < 1.5)))[..., None]
    py, faces, bevels = bands(T, h)
    wear = fbm(rng, w, h, 40, 6, 2)
    for lo, hi in faces:  # a face is a little darker where it meets the worn edges, and the sun-side tone varies
        f = np.clip((py - lo) / (hi - lo), 0.0, 1.0)
        edge = 1.0 - 0.18 * (1 - smooth(0.0, 0.14, f)) - 0.18 * smooth(0.86, 1.0, f)
        col = np.where(((py >= lo) & (py < hi))[..., None], col * edge[..., None], col)
    for lo, hi in bevels:  # bevels catch the eye: lighter, chipped, hand-worn
        mask = ((py >= lo - 0.5) & (py < hi + 0.5))
        worn = blend(col, hx("#A97F4E"), 0.22 + 0.38 * wear)
        col = np.where(mask[..., None], worn, col)
    for lo, hi in bevels:  # a hard painted highlight down every bevel, so the edge reads crisp at any distance
        col = np.where((np.abs(py - (lo + hi) / 2.0) < 0.9)[..., None], blend(col, hx("#E2B87C"), 0.8), col)
    return col


def paint_endgrain(w, h, rng, pyr):
    S, T = grid(w, h)
    warp = fbm(rng, w, h, 3, 3, 2)
    d = np.sqrt((S - 0.46) ** 2 + (T - 0.54) ** 2) + 0.05 * warp
    rings = 0.5 + 0.5 * np.sin(d * 58.0)
    col = ramp([(0.0, "#6B4728"), (1.0, "#A87F4E")], rings)
    col = blend(col, hx("#3A2213"), smooth(0.40, 0.72, d))
    return col


def paint_iron(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 3, 6, 3)
    scratch = smooth(0.72, 0.9, fbm(rng, w, h, 18, 3, 2))
    col = ramp([(0.0, "#1F1E25"), (0.6, "#30303A"), (1.0, "#464652")], 0.7 * T + 0.3 * n)
    return blend(col, hx("#6E5A48"), scratch * 0.4)


def paint_gold_face(w, h, rng, pyr):
    """Clean cartoon gold: deep at the foot, bright near the top, one crisp painted highlight. Letters map t to their height."""
    S, T = grid(w, h)
    brush = fbm(rng, w, h, 3, 34, 2)
    col = ramp(
        [
            (0.00, "#B86F12"),
            (0.30, "#DB8F1A"),
            (0.58, "#F4B62B"),
            (0.735, "#FFCF4A"),
            (0.75, "#FFF0AE"),
            (0.81, "#FFF0AE"),
            (0.825, "#FFD24E"),
            (1.00, "#F2B02B"),
        ],
        T,
    )
    return col * (0.975 + 0.05 * brush)[..., None]


def paint_gold_edge(w, h, rng, pyr):
    """s = 0 the dark bronze side, s = 1 the bevel's lip against the gold face."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 5, 12, 3)
    col = ramp([(0.0, "#3E2109"), (0.25, "#5C350E"), (0.6, "#8C5614"), (1.0, "#B9791D")], S)
    col = col * (0.72 + 0.34 * T)[..., None] * (0.92 + 0.16 * n)[..., None]
    return np.where((np.abs(S - 0.62) < 0.02)[..., None], blend(col, hx("#F6CF6A"), 0.8), col)  # a hard light line on the bevel


def paint_shingle(w, h, rng, pyr):
    S, T = grid(w, h)
    rows, cols = SHINGLE_ROWS, SHINGLE_COLS
    rr = np.minimum((T * rows).astype(int), rows - 1)
    tr = T * rows - rr  # 0 at the row's bottom edge, 1 at its top
    cc = S * cols + (rr % 2) * 0.5
    ci = np.floor(cc).astype(int)
    sr = cc - ci
    ci = ci % cols
    table = rng.random((rows, cols))
    base = ramp([(0.0, "#5F2B20"), (0.5, "#74362A"), (1.0, "#88452F")], table[rr, ci])
    grain = fbm(rng, w, h, 40, 4, 3, wrap_x=True)
    tip = 0.15 * (2 * sr - 1) ** 2  # rounded bottom of each shingle
    inside = tr >= tip
    shade = 1.16 - 0.62 * smooth(0.25, 1.0, tr)  # lighter at the tip, dark where the next row overlaps
    seam = 0.55 + 0.45 * smooth(0.0, 0.06, np.minimum(sr, 1 - sr))
    col = base * (shade * seam * (0.86 + 0.28 * grain))[..., None]
    lip = (1 - smooth(0.0, 0.07, tr - tip)) * inside
    col = blend(col, hx("#B8724C"), lip * 0.45)
    below = ramp([(0.0, "#5F2B20"), (0.5, "#74362A"), (1.0, "#88452F")], table[(rr - 1) % rows, (np.floor(S * cols + ((rr - 1) % 2) * 0.5).astype(int)) % cols])
    return np.where(inside[..., None], col, below * 0.5)


def paint_bark(w, h, rng, pyr):
    S, T = grid(w, h)
    ridges = fbm(rng, w, h, 14, 2, 3, wrap_x=True)
    warp = fbm(rng, w, h, 5, 4, 2, wrap_x=True)
    stripes = 0.5 + 0.5 * np.sin(S * 2 * math.pi * 9 + warp * 7.0)
    tone = norm(0.6 * ridges + 0.4 * stripes)
    col = ramp([(0.0, "#21130C"), (0.4, "#4A2E1E"), (0.75, "#6F4C32"), (1.0, "#967355")], tone)
    cracks = smooth(0.72, 0.86, fbm(rng, w, h, 20, 26, 2, wrap_x=True))
    col = col * (1 - 0.3 * cracks)[..., None]
    return col * (0.62 + 0.38 * smooth(0.0, 0.3, T))[..., None]


def paint_plaster(w, h, rng, pyr):
    S, T = grid(w, h)
    broad = fbm(rng, w, h, 4, 4, 4)
    trowel = fbm(rng, w, h, 5, 30, 3)
    tone = 0.65 * broad + 0.35 * trowel
    col = ramp([(0.0, "#BCA681"), (0.5, "#D9C8A4"), (1.0, "#EADDC0")], tone)
    patches = smooth(0.70, 0.80, fbm(rng, w, h, 7, 7, 3))  # worn patches where the wattle shows
    col = blend(col, hx("#B39A75"), patches * 0.55)
    edge = np.minimum(np.minimum(S, 1 - S) * w, np.minimum(T, 1 - T) * h)
    return col * (0.66 + 0.34 * smooth(0.0, 34.0, edge))[..., None]


def paint_stone(w, h, rng, pyr):
    S, T = grid(w, h)
    py, faces, bevels = bands(T, h)
    n = fbm(rng, w, h, 18, 8, 3, wrap_x=True)
    col = ramp([(0.0, "#6A5F54"), (1.0, "#8E8373")], n)
    blocks = 6
    table = rng.random((8, blocks))
    for i, (lo, hi) in enumerate(faces):
        mask = (py >= lo) & (py < hi)
        fy = np.clip((py - lo) / (hi - lo), 0.0, 1.0)
        fxx = S * blocks + (i % 2) * 0.5
        ids = np.floor(fxx).astype(int)
        fx = fxx - ids
        ids = ids % blocks
        ex = np.minimum(fx, 1 - fx) * (w / blocks)
        ey = np.minimum(fy, 1 - fy) * (hi - lo)
        e = np.minimum(ex, ey)
        block = ramp([(0.0, "#675C50"), (0.5, "#85796A"), (1.0, "#A29584")], 0.6 * table[i, ids] + 0.4 * n)
        block = block * (0.84 + 0.26 * fy)[..., None]
        face = blend(hx("#2E2721") * np.ones_like(block), block, smooth(0.5, 3.5, e))
        col = np.where(mask[..., None], face, col)
    for lo, hi in bevels:
        col = np.where(((py >= lo - 0.5) & (py < hi + 0.5))[..., None], blend(col, hx("#B0A491"), 0.6), col)
        col = np.where((np.abs(py - (lo + hi) / 2.0) < 0.9)[..., None], hx("#CFC3AE"), col)
    return col


LEAF_RAMPS = {
    "leaf_orange": [(0.00, "#3F140F"), (0.22, "#7A2612"), (0.46, "#BE4E16"), (0.68, "#E77F1F"), (0.86, "#F5A52F"), (1.00, "#FBC652")],
    "leaf_red": [(0.00, "#3A0F0E"), (0.22, "#6E1A14"), (0.46, "#A62B1C"), (0.68, "#CC4424"), (0.86, "#E2683A"), (1.00, "#F09058")],
    "leaf_yellow": [(0.00, "#4A2A0C"), (0.22, "#835414"), (0.46, "#C1901F"), (0.68, "#E3BA36"), (0.86, "#F3D45A"), (1.00, "#FBE88E")],
}


def paint_leaf_cell(name):
    """Dark under each cluster, gold on top, covered in hard-edged painted leaves. Clusters map t from their own base
    to their top at about TEXEL a stud, so the leaves are painted round."""
    stops_def = LEAF_RAMPS[name]

    def paint(w, h, rng, pyr):
        S, T = grid(w, h)
        cloud = fbm(rng, w, h, 6, 3, 3)
        col = ramp(stops_def, np.clip(T * 0.92 + (cloud - 0.5) * 0.18, 0.0, 1.0))
        stops = [p for p, _ in stops_def]
        table = np.array([hx(c) for _, c in stops_def])
        count = int(w * h / 26)
        dabs = sorted((pyr.random() for _ in range(count)))
        for i, t0 in enumerate(dabs):
            x, y = pyr.uniform(0, w - 1), t0 * (h - 1)
            a, b = pyr.uniform(5.0, 8.0), pyr.uniform(2.3, 3.5)
            angle = pyr.uniform(0, math.tau)
            lift = 0.14 if (t0 > 0.62 and pyr.random() < 0.16) else 0.0  # a few bright leaves catch the light up top
            tone = min(max(t0 + pyr.uniform(-0.08, 0.07) + lift, 0.0), 1.0)
            c = np.array([np.interp(tone, stops, table[:, ch]) for ch in range(3)])
            x0, x1 = max(int(x - a - 1), 0), min(int(x + a + 2), w)
            y0, y1 = max(int(y - a - 1), 0), min(int(y + a + 2), h)
            if x0 >= x1 or y0 >= y1:
                continue
            yy, xx = np.mgrid[y0:y1, x0:x1]
            ux, uy = xx - x, yy - y
            dx = ux * math.cos(angle) + uy * math.sin(angle)
            dy = -ux * math.sin(angle) + uy * math.cos(angle)
            q = (dx / a) ** 2 + (np.abs(dy) / (b * (1.0 - 0.45 * np.clip(np.abs(dx) / a, 0, 1)))) ** 2
            mask = 1 - smooth(0.84, 1.0, q)  # a crisp edge: reads as a painted leaf, not a blur
            col[y0:y1, x0:x1] = col[y0:y1, x0:x1] + (c - col[y0:y1, x0:x1]) * mask[..., None]
        return col

    return paint


def paint_cloth(w, h, rng, pyr):
    """Banner and carpet cloth: deep red weave, a gold border and a gold lozenge, our own device."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 4, 4, 3)
    weave = 0.5 + 0.5 * np.sin(S * w * 2.1) * np.sin(T * h * 2.1)
    col = ramp([(0.0, "#5E1712"), (0.5, "#88241C"), (1.0, "#A83426")], 0.7 * n + 0.3 * weave)
    d = np.minimum(np.minimum(S * w, (1 - S) * w), np.minimum(T * h, (1 - T) * h))
    gold = ramp([(0.0, "#9C6A1C"), (0.5, "#E0A838"), (1.0, "#F6D46A")], T)
    band = (d > 5) & (d < 15)
    col = np.where(band[..., None], gold, col)
    edge = (np.abs(d - 5.0) < 1.0) | (np.abs(d - 15.0) < 1.0)
    col = np.where(edge[..., None], col * 0.55, col)
    loz = np.abs(S - 0.5) / 0.2 + np.abs(T - 0.5) / 0.26
    col = np.where((loz < 1.0)[..., None], gold, col)
    col = np.where(((loz < 0.62) & (loz > 0.5))[..., None], hx("#5E1712"), col)
    return col


def paint_awning(w, h, rng, pyr):
    """Awning cloth: cream and rust stripes, 8 to a 12-stud bay, a darker hem with gold piping at t = 0 (the front)."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 6, 3, 3, wrap_x=True)
    stripe = (np.floor(S * 8) % 2).astype(float)
    cream = ramp([(0.0, "#CDBB94"), (1.0, "#EADBB8")], n)
    rust = ramp([(0.0, "#83291F"), (1.0, "#A63C2C")], n)
    col = blend(cream, rust, stripe)
    col = col * (0.82 + 0.18 * (1 - T))[..., None]  # darker towards the wall, under the roof
    hem = T < 0.2
    col = np.where(hem[..., None], col * 0.78, col)
    col = np.where((np.abs(T - 0.2) < 0.018)[..., None], hx("#E2AE45"), col)
    return col


def paint_hay(w, h, rng, pyr):
    S, T = grid(w, h)
    straw = fbm(rng, w, h, 3, 36, 3)
    col = ramp([(0.0, "#9C7630"), (0.5, "#CFA850"), (1.0, "#EED088")], straw)
    for c in (0.3, 0.7):
        col = np.where((np.abs(S - c) < 0.035)[..., None], hx("#6A4422") * (0.85 + 0.3 * straw)[..., None], col)
    return col


def paint_pumpkin(w, h, rng, pyr):
    """s runs across one rib (dark seams at both edges), t from the bottom to the top of the pumpkin."""
    S, T = grid(w, h)
    rib = 1 - (2 * S - 1) ** 2
    streak = fbm(rng, w, h, 10, 3, 3)
    col = ramp([(0.0, "#6E2A0C"), (0.4, "#C2561A"), (0.8, "#EC8A26"), (1.0, "#F8AE50")], np.clip(rib * 0.85 + 0.15 * streak, 0, 1))
    return col * (0.7 + 0.3 * smooth(0.0, 0.45, T))[..., None]


def paint_rock(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 5, 5, 4)
    col = ramp([(0.0, "#4E4A45"), (0.5, "#77716A"), (1.0, "#A29B8E")], n)
    lichen = smooth(0.66, 0.72, fbm(rng, w, h, 12, 12, 3))
    col = blend(col, hx("#9A955E"), lichen * 0.7)
    return col * (0.72 + 0.32 * T)[..., None]


def paint_grass(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 8, 2, 2)
    return ramp([(0.0, "#2C3118"), (0.35, "#5F6526"), (0.7, "#A39A44"), (1.0, "#DCC976")], np.clip(T + (n - 0.5) * 0.15, 0, 1))


def paint_petals(w, h, rng, pyr):
    """Four flower colours side by side; t = 1 is the flower's centre."""
    S, T = grid(w, h)
    colours = ["#EFE2C4", "#E8A83A", "#8E62B0", "#C24E2E"]
    idx = np.minimum((S * 4).astype(int), 3)
    table = np.array([hx(c) for c in colours])
    col = table[idx] * (0.78 + 0.22 * T)[..., None]
    return np.where((T > 0.82)[..., None], hx("#B9862A"), col)


def pixel_cell(art, w, h):
    """16 x 16 pixel art, blown up with hard pixels: one art pixel = 3/16 stud on a 3-stud block, like the character."""
    ys = (np.arange(h) * 16 // h)
    xs = (np.arange(w) * 16 // w)
    return art[np.ix_(ys, xs)]


def art_crate_side(rng, pyr):
    a = np.zeros((16, 16, 3))
    for y in range(16):
        plank = (y // 4) % 2
        for x in range(16):
            c = hx("#A3733E") if plank else hx("#8E6232")
            if y % 4 == 0:
                c = hx("#6A4424")
            a[y, x] = c * (0.93 + 0.14 * rng.random())
    for y in range(16):
        for x in range(16):
            if abs(x - y) <= 1 and 1 < x < 14:
                a[y, x] = hx("#6E4826") * (0.95 + 0.1 * rng.random())
            if x in (0, 1, 14, 15) or y in (0, 1, 14, 15):
                a[y, x] = hx("#563619") * (0.92 + 0.12 * rng.random())
    for x, y in ((2, 2), (13, 2), (2, 13), (13, 13)):
        a[y, x] = hx("#D6CDBC")
    return a


def art_crate_top(rng, pyr):
    a = np.zeros((16, 16, 3))
    for y in range(16):
        for x in range(16):
            plank = (x // 4) % 2
            c = hx("#A97A44") if plank else hx("#946836")
            if x % 4 == 0:
                c = hx("#6A4424")
            if x in (0, 1, 14, 15) or y in (0, 1, 14, 15):
                c = hx("#563619")
            a[y, x] = c * (0.93 + 0.14 * rng.random())
    for x, y in ((2, 2), (13, 2), (2, 13), (13, 13)):
        a[y, x] = hx("#D6CDBC")
    return a


def art_block_stone(rng, pyr):
    a = np.zeros((16, 16, 3))
    tones = rng.random((4, 3))
    for y in range(16):
        row = y // 4
        for x in range(16):
            xx = x + (4 if row % 2 else 0)
            brick = (xx // 8) % 2
            c = ramp([(0.0, "#6F685E"), (1.0, "#9A9284")], np.array(tones[row, brick] * 0.8 + 0.1)).reshape(3)
            if y % 4 == 3:
                c = c * 1.12  # lit top edge of each brick
            if y % 4 == 0 or xx % 8 == 0:
                c = hx("#4A443C")
            a[y, x] = c * (0.92 + 0.16 * rng.random())
    return a


PAINTERS = {
    "timber": paint_timber, "endgrain": paint_endgrain, "iron": paint_iron, "gold_face": paint_gold_face, "gold_edge": paint_gold_edge,
    "shingle": paint_shingle, "bark": paint_bark, "plaster": paint_plaster, "stone": paint_stone,
    "leaf_orange": paint_leaf_cell("leaf_orange"), "leaf_red": paint_leaf_cell("leaf_red"), "leaf_yellow": paint_leaf_cell("leaf_yellow"),
    "cloth": paint_cloth, "awning": paint_awning, "hay": paint_hay, "pumpkin": paint_pumpkin, "rock": paint_rock, "grass": paint_grass, "petals": paint_petals,
    "crate_side": lambda w, h, rng, pyr: pixel_cell(art_crate_side(rng, pyr), w, h),
    "crate_top": lambda w, h, rng, pyr: pixel_cell(art_crate_top(rng, pyr), w, h),
    "block_stone": lambda w, h, rng, pyr: pixel_cell(art_block_stone(rng, pyr), w, h),
}


# ─── Atlas: phase-two painters (new cells only; every frozen cell keeps its painter and its seed) ─────────────


def paint_banner_cell(field, trim):
    """A banner cloth like the red one, in other colours: a woven field, a trim border and our lozenge device."""

    def paint(w, h, rng, pyr):
        S, T = grid(w, h)
        n = fbm(rng, w, h, 4, 4, 3)
        weave = 0.5 + 0.5 * np.sin(S * w * 2.1) * np.sin(T * h * 2.1)
        col = ramp(field, 0.7 * n + 0.3 * weave)
        d = np.minimum(np.minimum(S * w, (1 - S) * w), np.minimum(T * h, (1 - T) * h))
        trim_col = ramp(trim, T)
        col = np.where(((d > 4) & (d < 11))[..., None], trim_col, col)
        col = np.where(((np.abs(d - 4.0) < 0.8) | (np.abs(d - 11.0) < 0.8))[..., None], col * 0.55, col)
        loz = np.abs(S - 0.5) / 0.2 + np.abs(T - 0.5) / 0.26
        col = np.where((loz < 1.0)[..., None], trim_col, col)
        return np.where(((loz < 0.62) & (loz > 0.5))[..., None], ramp(field, np.full_like(S, 0.15)), col)

    return paint


def paint_books(w, h, rng, pyr):
    """Book spines side by side for a shelf front: s across the shelf, t up a book. Gold bands, never letters."""
    S, T = grid(w, h)
    col = np.ones((h, w, 3)) * hx("#22150D")  # the shelf's shadowed back above the books
    colours = ["#7A2A20", "#2E5A36", "#2C4870", "#6B4527", "#A97A2E", "#5A3050", "#8C3A22", "#3E6A5E"]
    grain = fbm(rng, w, h, 3, 20, 2)
    x = 0
    while x < w:
        bw = pyr.randint(5, 10)
        x1 = min(x + bw, w)
        top = pyr.uniform(0.74, 0.98)
        c = hx(colours[pyr.randrange(len(colours))]) * pyr.uniform(0.85, 1.12)
        span = np.linspace(0.0, math.pi, x1 - x)
        shade = 0.7 + 0.3 * np.sin(span)  # a round spine
        sub_t = T[:, x:x1]
        book = c[None, None, :] * shade[None, :, None] * (0.92 + 0.12 * grain[:, x:x1])[..., None]
        bands = (np.abs(sub_t - 0.14) < 0.022) | (np.abs(sub_t - (top - 0.12)) < 0.018)
        book = np.where(bands[..., None], hx("#C9A040") * shade[None, :, None], book)
        col[:, x:x1] = np.where((sub_t <= top)[..., None], book, col[:, x:x1])
        col[:, x] = col[:, x] * 0.6  # a dark line between books
        x = x1 + (1 if pyr.random() < 0.3 else 0)
    return col


def paint_paper(w, h, rng, pyr):
    """Cream pages with faint ruled strokes (no writing), darker at the gutter (s = 0.5)."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 4, 3, 3)
    col = ramp([(0.0, "#D9C9A4"), (1.0, "#F2E8CC")], 0.6 + 0.4 * n)
    lines = (np.abs(((T * h) % 4.0) - 2.0) < 0.5) & (np.abs(S - 0.5) < 0.42) & (np.abs(S - 0.5) > 0.06)
    wiggle = fbm(rng, w, h, 24, 6, 2)
    col = np.where((lines & (wiggle > 0.35))[..., None], blend(col, hx("#8A7A62"), 0.5), col)
    return col * (1.0 - 0.25 * (1.0 - smooth(0.0, 0.12, np.abs(S - 0.5))))[..., None]


def paint_wax(w, h, rng, pyr):
    """Candle wax: ivory, lighter near the top (t = 1), with soft drips."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 3, 8, 3, wrap_x=True)
    col = ramp([(0.0, "#CDBB98"), (0.6, "#EADFC6"), (1.0, "#F8F1E0")], 0.5 * T + 0.5 * n)
    drips = smooth(0.62, 0.8, fbm(rng, w, h, 6, 2, 2, wrap_x=True)) * smooth(0.5, 0.95, T)
    return blend(col, hx("#FFF8EA"), drips * 0.6)


def paint_velvet(w, h, rng, pyr):
    """Stage velvet: red folds along s, a gold fringe at the hem (t < 0.12), a gold line at the top."""
    S, T = grid(w, h)
    folds = 0.5 + 0.5 * np.sin(S * math.tau * 4 + 0.8 * np.sin(T * 3.0))
    n = fbm(rng, w, h, 6, 4, 3, wrap_x=True)
    col = ramp([(0.0, "#4E0E0C"), (0.45, "#8A1C16"), (0.8, "#C0302A"), (1.0, "#D8483A")], np.clip(0.75 * folds + 0.25 * n, 0.0, 1.0))
    tassel = (0.8 + 0.2 * (np.sin(S * w * 1.7) > 0))[..., None]
    gold = ramp([(0.0, "#8A5A16"), (1.0, "#F0C04A")], np.clip(T / 0.12, 0.0, 1.0)) * tassel
    col = np.where((T < 0.12)[..., None], gold, col)
    col = np.where((np.abs(T - 0.125) < 0.012)[..., None], hx("#5A3008"), col)
    return np.where((np.abs(T - 0.97) < 0.012)[..., None], hx("#E8B43E"), col)


def paint_linen(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 4, 3, 3)
    weave = 0.5 + 0.5 * np.sin(S * w * 2.4) * np.sin(T * h * 2.4)
    return ramp([(0.0, "#C9C6BE"), (0.6, "#ECEAE4"), (1.0, "#FFFFFF")], 0.6 * n + 0.25 * weave + 0.15)


def paint_turf(w, h, rng, pyr):
    """Green turf for the Sky Wars island's top, as on the mode's icon."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 6, 5, 3, wrap_x=True)
    tufts = smooth(0.55, 0.75, fbm(rng, w, h, 18, 14, 2, wrap_x=True))
    return ramp([(0.0, "#3E6E22"), (0.5, "#5C9A32"), (1.0, "#86C64E")], 0.7 * n + 0.3 * tufts)


def paint_steel(w, h, rng, pyr):
    """Bright steel across a blade: s = 0 and 1 are the edges, 0.5 the ridge with a hard highlight."""
    S, T = grid(w, h)
    brushed = fbm(rng, w, h, 2, 40, 2)
    col = ramp([(0.0, "#7E8794"), (0.42, "#C4CBD4"), (0.5, "#F4F7FA"), (0.58, "#C4CBD4"), (1.0, "#8D96A2")], S)
    return col * (0.92 + 0.12 * brushed)[..., None]


def paint_felt(w, h, rng, pyr):
    """A detective's felt hat: t 0..0.12 the brim, 0.12..0.3 the dark band, above it the crown."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 4, 4, 3, wrap_x=True)
    col = ramp([(0.0, "#3E2A1C"), (0.5, "#5E4230"), (1.0, "#7A5A40")], 0.5 * n + 0.5 * T)
    return np.where(((T > 0.12) & (T < 0.3))[..., None], hx("#24181A") * (0.9 + 0.2 * n)[..., None], col)


def paint_glass(w, h, rng, pyr):
    """A lens, as on the Murder Mystery icon: pale blue, darker at the rim, a soft white glint upper left."""
    S, T = grid(w, h)
    r = np.sqrt((S - 0.5) ** 2 + (T - 0.5) ** 2) * 2.0
    col = ramp([(0.0, "#B8DCF8"), (0.7, "#9CCBF3"), (1.0, "#6FA4D6")], np.clip(r, 0.0, 1.0))
    glint = np.exp(-(((S - 0.34) / 0.1) ** 2 + ((T - 0.66) / 0.06) ** 2))
    return blend(col, hx("#FFFFFF"), np.clip(glint * 1.2, 0.0, 1.0))


def paint_water(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 3, 3, 3)
    rip = 0.5 + 0.5 * np.sin(np.sqrt((S - 0.5) ** 2 + (T - 0.5) ** 2) * 40.0 + n * 4.0)
    return ramp([(0.0, "#14303C"), (0.6, "#24505E"), (1.0, "#5A8A96")], 0.6 * n + 0.24 * rip)


def paint_burlap(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 4, 4, 3, wrap_x=True)
    weave = (np.sin(S * w * 1.6) * np.sin(T * h * 1.6) > 0).astype(float)
    return ramp([(0.0, "#7E6038"), (0.5, "#A8875A"), (1.0, "#CDB080")], 0.6 * n + 0.25 * weave + 0.1)


def paint_target(w, h, rng, pyr):
    """An archery face from the centre out: gold, red, blue, white, a black ring, then straw at the edge."""
    S, T = grid(w, h)
    r = np.sqrt((S - 0.5) ** 2 + (T - 0.5) ** 2) * 2.0
    n = fbm(rng, w, h, 5, 5, 3)
    col = np.ones((h, w, 3)) * hx("#C9A35A")
    for hi, c in ((0.9, "#2A2420"), (0.76, "#F0EADA"), (0.56, "#3E6EB8"), (0.36, "#D8483A"), (0.17, "#F2C232")):
        col = np.where((r < hi)[..., None], hx(c), col)
    for edge in (0.17, 0.36, 0.56, 0.76):
        col = np.where((np.abs(r - edge) < 0.012)[..., None], col * 0.6, col)
    return col * (0.92 + 0.12 * n)[..., None]


def paint_cliff(w, h, rng, pyr):
    """The island's underside: earth with roots at the top (t = 1), then strata of the autumn palette, darker towards the
    tip (t = 0). s wraps round a hanging mass, so the noise wraps too."""
    S, T = grid(w, h)
    warp = fbm(rng, w, h, 6, 3, 3, wrap_x=True)
    d = T + (warp - 0.5) * 0.08
    stops = [0.12, 0.24, 0.36, 0.5, 0.62, 0.74, 0.84, 0.9]
    table = np.array([hx(c) for c in ("#4A4038", "#6E5A48", "#8A5A3A", "#A07850", "#7A6A5C", "#B08C62", "#8E5E3E", "#5C4630", "#3A2618")])
    idx = np.digitize(d, stops)
    col = table[np.clip(idx, 0, len(table) - 1)]
    lo = np.array([0.0] + stops)[np.clip(idx, 0, len(stops))]
    hi = np.array(stops + [1.0])[np.clip(idx, 0, len(stops))]
    f = np.clip((d - lo) / np.maximum(hi - lo, 1e-6), 0.0, 1.0)
    col = col * (0.8 + 0.3 * smooth(0.6, 1.0, f))[..., None]  # each stratum lit along its upper lip
    grain = fbm(rng, w, h, 30, 10, 3, wrap_x=True)
    col = col * (0.82 + 0.3 * grain)[..., None]
    roots = smooth(0.7, 0.85, fbm(rng, w, h, 40, 4, 2, wrap_x=True)) * smooth(0.86, 0.95, T)
    col = blend(col, hx("#1E140C"), roots * 0.7)
    return col * (0.6 + 0.4 * smooth(0.0, 0.5, T))[..., None]


def paint_ashlar(w, h, rng, pyr):
    """Dressed stone for plinths and the hearth: three courses of staggered blocks, light warm stone, dark joints."""
    S, T = grid(w, h)
    rows = 3
    py = T * rows
    ri = np.minimum(py.astype(int), rows - 1)
    fy = py - ri
    fxx = S * 3.0 + (ri % 2) * 0.5
    ci = np.floor(fxx).astype(int)
    fx = fxx - ci
    table = rng.random((rows, 5))
    n = fbm(rng, w, h, 10, 8, 3)
    stone = ramp([(0.0, "#8E8170"), (0.5, "#A89A86"), (1.0, "#C2B49E")], 0.55 * table[ri, ci % 5] + 0.45 * n)
    stone = stone * (0.88 + 0.16 * fy)[..., None]
    e = np.minimum(np.minimum(fx, 1 - fx) * (w / 3.0), np.minimum(fy, 1 - fy) * (h / rows))
    col = blend(hx("#3E362E") * np.ones_like(stone), stone, smooth(0.6, 2.6, e))
    return np.where(((fy > 0.86) & (e > 1.5))[..., None], blend(col, hx("#D8CCB6"), 0.35), col)


def paint_shield(w, h, rng, pyr):
    """The Duels shield's face, planar: a blue field, a gold ring and a gold boss."""
    S, T = grid(w, h)
    r = np.sqrt((S - 0.5) ** 2 + (T - 0.5) ** 2) * 2.0
    n = fbm(rng, w, h, 4, 4, 3)
    col = ramp([(0.0, "#2E5A9C"), (1.0, "#3E74BC")], 0.5 * n + 0.5 * (1.0 - np.clip(r, 0, 1)))
    gold = ramp([(0.0, "#B07A1C"), (1.0, "#F2C04A")], T)
    col = np.where(((r > 0.62) & (r < 0.78))[..., None], gold, col)
    return np.where((r < 0.22)[..., None], gold, col)


def art_snow(rng, pyr):
    a = np.zeros((16, 16, 3))
    for y in range(16):
        for x in range(16):
            v = rng.random()
            a[y, x] = hx("#F4F7FB") if v > 0.35 else (hx("#DCE8F3") if v > 0.1 else hx("#C5D7EA"))
    return a


def art_tnt_side(rng, pyr):
    """Red sticks, a white band (rows 6..9 from the bottom) with three dark marks, as on the TNT Run icon. No letters."""
    a = np.zeros((16, 16, 3))
    for y in range(16):
        for x in range(16):
            a[y, x] = (hx("#B8342A") if (x % 4) in (0, 3) else hx("#D8483A")) * (0.93 + 0.12 * rng.random())
    for y in (6, 7, 8, 9):
        for x in range(16):
            a[y, x] = hx("#F4F5FA") * (0.95 + 0.05 * rng.random())
    for x0 in (3, 7, 11):
        for y in (7, 8):
            for x in (x0, x0 + 1):
                a[y, x] = hx("#1A1C22")
    return a


def art_tnt_top(rng, pyr):
    a = np.zeros((16, 16, 3))
    for y in range(16):
        for x in range(16):
            edge = x in (0, 15) or y in (0, 15)
            a[y, x] = (hx("#9E2C24") if edge else (hx("#C23E32") if (x + y) % 5 else hx("#D8483A"))) * (0.93 + 0.12 * rng.random())
    for x, y in ((7, 7), (8, 7), (7, 8), (8, 8)):
        a[y, x] = hx("#2A1A12")
    return a


def paint_tnt(w, h, rng, pyr):
    """Two pixel-art faces side by side: s 0..0.5 the TNT block's side, s 0.5..1 its top."""
    half = w // 2
    return np.concatenate([pixel_cell(art_tnt_side(rng, pyr), half, h), pixel_cell(art_tnt_top(rng, pyr), w - half, h)], axis=1)


LEAF_RAMPS["leaf_olive"] = [(0.00, "#1E2A12"), (0.22, "#34461C"), (0.46, "#556B26"), (0.68, "#7E8A34"), (0.86, "#A8A246"), (1.00, "#C8B85E")]
PAINTERS.update({
    "cloth_blue": paint_banner_cell([(0.0, "#16284E"), (0.5, "#24417A"), (1.0, "#33599E")], [(0.0, "#9C6A1C"), (0.5, "#E0A838"), (1.0, "#F6D46A")]),
    "cloth_green": paint_banner_cell([(0.0, "#163A1E"), (0.5, "#24582E"), (1.0, "#357A40")], [(0.0, "#9C6A1C"), (0.5, "#E0A838"), (1.0, "#F6D46A")]),
    "cloth_gold": paint_banner_cell([(0.0, "#A87418"), (0.5, "#D9A22E"), (1.0, "#F2C454")], [(0.0, "#5E1712"), (0.5, "#88241C"), (1.0, "#A83426")]),
    "books": paint_books, "paper": paint_paper, "wax": paint_wax, "velvet": paint_velvet, "linen": paint_linen, "turf": paint_turf,
    "steel": paint_steel, "felt": paint_felt, "glass": paint_glass, "water": paint_water, "burlap": paint_burlap, "target": paint_target,
    "cliff": paint_cliff, "ashlar": paint_ashlar, "shield": paint_shield, "tnt": paint_tnt,
    "snow": lambda w, h, rng, pyr: pixel_cell(art_snow(rng, pyr), w, h),
    "leaf_olive": paint_leaf_cell("leaf_olive"),
})


# ─── Atlas 2: painters for the town kit (world_atlas_2.png) ─────────────────
# Same hand: broad value shapes, then strokes, a hard highlight on edges. Read in daylight now, so the values sit a
# little lighter than the dusk sheet's. Cells a face maps a window of (rect_uv) carry no vignette, so any window reads.


def paint_plaster2(stops, patch, amount):
    def paint(w, h, rng, pyr):
        S, T = grid(w, h)
        broad = fbm(rng, w, h, 5, 6, 4)
        trowel = fbm(rng, w, h, 7, 34, 3)
        col = ramp(stops, 0.62 * broad + 0.38 * trowel)
        patches = smooth(0.72, 0.8, fbm(rng, w, h, 8, 9, 3))  # worn patches where the wattle shows
        col = blend(col, hx(patch), patches * amount)
        strokes = smooth(0.55, 0.9, fbm(rng, w, h, 3, 22, 2))  # long trowel strokes catch the light
        col = blend(col, hx(stops[-1][1]), strokes * 0.25)
        speck = smooth(0.86, 0.95, fbm(rng, w, h, 60, 60, 1))
        return col * (1.0 - 0.07 * speck)[..., None]

    return paint


def paint_masonry(rows, cols, stops, mortar="#463E36"):
    """Dressed stone in courses, tileable both ways (an even number of courses; the noise wraps across)."""

    def paint(w, h, rng, pyr):
        S, T = grid(w, h)
        py = T * rows
        ri = np.minimum(py.astype(int), rows - 1)
        fy = py - ri
        fxx = S * cols + (ri % 2) * 0.5
        ci = np.floor(fxx).astype(int)
        fx = fxx - ci
        table = rng.random((rows, cols))
        n = fbm(rng, w, h, 10, 8, 3, wrap_x=True)
        stone = ramp(stops, 0.55 * table[ri, ci % cols] + 0.45 * n)
        stone = stone * (0.86 + 0.18 * fy)[..., None]
        e = np.minimum(np.minimum(fx, 1 - fx) * (w / cols), np.minimum(fy, 1 - fy) * (h / rows))
        col = blend(hx(mortar) * np.ones_like(stone), stone, smooth(0.8, 2.8, e))
        lip = (fy > 1.0 - 2.5 / (h / rows)) & (e > 1.2)
        return np.where(lip[..., None], blend(col, hx(stops[-1][1]), 0.45), col)

    return paint


def paint_slate(w, h, rng, pyr):
    """Slate flagstones for an 8 x 16 stud floor tile: courses 2 to 3 studs, stones 2 to 4 long, a grout line on every
    cell edge so tiles meet on a joint. Cool blue-grey stones, a few warmer, a bevel light on each top-left edge."""
    px = w / 8.0
    palette = [hx(c) for c in ("#5C616C", "#676B77", "#727481", "#5A6068", "#6F6A72", "#636B73", "#7A7A84")]
    col = np.zeros((h, w, 3))
    grain = fbm(rng, w, h, 8, 16, 3)
    fine = fbm(rng, w, h, 40, 80, 2)
    y = 0.0
    while y < 16.0 - 1e-6:
        rh = pyr.choice([2.0, 2.5, 3.0, 2.0])
        if 16.0 - (y + rh) < 1.75:
            rh = 16.0 - y
        x = 0.0
        while x < 8.0 - 1e-6:
            sw = pyr.choice([2.0, 2.5, 3.0, 3.5, 4.0])
            if 8.0 - (x + sw) < 1.75:
                sw = 8.0 - x
            x0, x1, y0, y1 = int(round(x * px)), int(round((x + sw) * px)), int(round(y * px)), int(round((y + rh) * px))
            sub = np.s_[y0:y1, x0:x1]
            yy, xx = np.mgrid[y0:y1, x0:x1]
            e = np.minimum(np.minimum(xx - x0 + 0.5, x1 - 0.5 - xx), np.minimum(yy - y0 + 0.5, y1 - 0.5 - yy))
            base = palette[pyr.randrange(len(palette))] * pyr.uniform(0.93, 1.07)
            tilt = 0.94 + 0.12 * ((yy - y0) / max(y1 - y0, 1))  # each stone a little uneven: lighter towards its top
            stone = base[None, None, :] * (tilt * (0.9 + 0.2 * grain[sub]) * (0.95 + 0.1 * fine[sub]))[..., None]
            stone = np.where(((e > 1.4) & (e < 3.2) & ((xx - x0 < 3.5) | (y1 - yy < 3.5)))[..., None], stone * 1.14, stone)
            stone = np.where(((e > 1.4) & (e < 3.0) & ((x1 - xx < 3.0) | (yy - y0 < 3.0)))[..., None], stone * 0.84, stone)
            col[sub] = np.where((e < 1.4)[..., None], hx("#2C2D33"), stone)
            x += sw
        y += rh
    return col


def paint_roof_tile(w, h, rng, pyr):
    """One course of clay pan tiles across 6 studs (four tiles): t = 0 the rounded lower edge, t = 1 the part the next
    course covers. Warm terracotta, each pan lighter down its middle, a light lip, dark seams."""
    S, T = grid(w, h)
    tiles = 4
    cc = S * tiles
    ci = np.minimum(np.floor(cc).astype(int), tiles - 1)
    sr = cc - ci
    table = rng.random(tiles)
    base = ramp([(0.0, "#8C3826"), (0.5, "#A9482F"), (1.0, "#C25E3C")], table[ci])
    grain = fbm(rng, w, h, 30, 4, 3, wrap_x=True)
    tip = 0.16 * (2 * sr - 1) ** 2
    inside = T >= tip
    shade = 1.14 - 0.5 * smooth(0.35, 1.0, T)
    pan = 0.82 + 0.28 * np.sin(np.pi * sr)
    col = base * (shade * pan * (0.9 + 0.2 * grain))[..., None]
    lip = (1 - smooth(0.0, 0.09, T - tip)) * inside
    col = blend(col, hx("#E59365"), lip * 0.55)
    seam = smooth(0.0, 0.05, np.minimum(sr, 1 - sr))
    col = col * (0.55 + 0.45 * seam)[..., None]
    return np.where(inside[..., None], col, hx("#3A1810") * np.ones_like(col))


def paint_planks(w, h, rng, pyr):
    """Eight boards a cell (one a stud), grain along s, dark seams between them, a few butt joints with nail heads."""
    S, T = grid(w, h)
    boards = 8
    bi = np.minimum((T * boards).astype(int), boards - 1)
    bt = T * boards - bi
    tone = rng.random(boards)
    warp = fbm(rng, w, h, 4, 8, 3)
    rings = 0.5 + 0.5 * np.sin(T * h / 2.3 + warp * 11.0)
    fine = fbm(rng, w, h, 3, 90, 2)
    col = ramp([(0.0, "#6A4127"), (0.5, "#8C5A34"), (1.0, "#A97446")], np.clip(0.5 * tone[bi] + 0.5 * fine, 0, 1))
    col = col * (1.0 - 0.2 * smooth(0.62, 0.95, rings))[..., None]
    col = col * (0.88 + 0.14 * smooth(0.0, 0.25, bt) * (1 - smooth(0.75, 1.0, bt)))[..., None]
    col = np.where(((bt < 0.07) | (bt > 0.95))[..., None], hx("#2E1C10"), col)
    for b in range(boards):
        sj = pyr.uniform(0.15, 0.85)
        band = (bi == b) & (np.abs(S - sj) < 0.006)
        col = np.where(band[..., None], hx("#2E1C10"), col)
        for dt in (0.3, 0.7):
            for ds in (-0.025, 0.025):
                nail = (bi == b) & (np.abs(S - (sj + ds)) < 0.008) & (np.abs(bt - dt) < 0.07)
                col = np.where(nail[..., None], hx("#3A3A40"), col)
    return col


def paint_canopy(w, h, rng, pyr):
    """The forge canopy: ten red and cream stripes across 16 studs, darker at the hem (t < 0.16) with gold piping."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 6, 3, 3, wrap_x=True)
    stripe = (np.floor(S * 10) % 2).astype(float)
    cream = ramp([(0.0, "#D9C9A2"), (1.0, "#F2E6C8")], n)
    red = ramp([(0.0, "#94281F"), (1.0, "#BE3A2C")], n)
    col = blend(cream, red, stripe)
    col = col * (0.84 + 0.16 * (1 - T))[..., None]
    col = np.where((T < 0.16)[..., None], col * 0.8, col)
    return np.where((np.abs(T - 0.16) < 0.016)[..., None], hx("#E2AE45"), col)


def paint_signboard(w, h, rng, pyr):
    """The right half of a carved sign board (s = 0 its middle, s = 1 its end): dark walnut, grain along s, a raised and
    lit border band, a darker sunk field for the word."""
    S, T = grid(w, h)
    warp = fbm(rng, w, h, 4, 3, 3)
    rings = 0.5 + 0.5 * np.sin(T * h / 3.0 + warp * 9.0)
    fine = fbm(rng, w, h, 3, 40, 2)
    col = ramp([(0.0, "#3A2214"), (0.5, "#53321C"), (1.0, "#6B4426")], fine)
    col = col * (1.0 - 0.18 * smooth(0.6, 0.95, rings))[..., None]
    d = np.minimum((1 - S) * w, np.minimum(T, 1 - T) * h)  # pixels to the board's end, top or bottom edge
    band = (d > 4) & (d < 12)
    col = np.where(band[..., None], blend(col, hx("#9A6838"), 0.55), col)
    col = np.where((np.abs(d - 4.5) < 0.9)[..., None], hx("#D8A866"), col)  # lit outer lip
    col = np.where((np.abs(d - 12.0) < 1.0)[..., None], hx("#1E120A"), col)  # carved shadow line
    return np.where((d >= 13)[..., None], col * 0.82, col)


def paint_leather(w, h, rng, pyr):
    """Bellows leather: tan to rust, pleats across t (the folds of the bag), soft creases."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 5, 4, 3, wrap_x=True)
    folds = 0.5 + 0.5 * np.cos(T * math.tau * 2.0)
    col = ramp([(0.0, "#5E2A12"), (0.45, "#9A4A1E"), (0.8, "#C26A2C"), (1.0, "#D88A44")], np.clip(0.6 * folds + 0.4 * n, 0, 1))
    crease = smooth(0.7, 0.8, fbm(rng, w, h, 14, 6, 2, wrap_x=True))
    return col * (1.0 - 0.18 * crease)[..., None]


def paint_shutters(w, h, rng, pyr):
    """Painted board shutters, boards upright (along t): s 0..0.5 forge red, 0.5..1 green, worn to the wood at edges."""
    S, T = grid(w, h)
    boards = (np.floor(S * 8) % 4)
    n = fbm(rng, w, h, 6, 10, 3)
    red = ramp([(0.0, "#7E271F"), (1.0, "#B23A2C")], 0.6 * n + 0.1 * boards / 3)
    green = ramp([(0.0, "#2C5034"), (1.0, "#46784E")], 0.6 * n + 0.1 * boards / 3)
    col = np.where((S < 0.5)[..., None], red, green)
    wood = ramp([(0.0, "#6A4127"), (1.0, "#9A6A40")], n)
    worn = smooth(0.7, 0.78, fbm(rng, w, h, 10, 10, 3))
    col = blend(col, wood, worn * 0.8)
    seam = np.abs(((S * 8) % 1.0) - 0.5) > 0.46
    return np.where(seam[..., None], col * 0.55, col)


def paint_coal(w, h, rng, pyr):
    """Coal and charcoal lumps: dark cells with a lit top edge and a faint sheen."""
    S, T = grid(w, h)
    pts = rng.random((40, 2))
    X, Y = S * w, T * h
    d1 = np.full((h, w), 1e9)
    d2 = np.full((h, w), 1e9)
    which = np.zeros((h, w), int)
    for i, (px_, py_) in enumerate(pts):
        for ox in (-1, 0, 1):
            for oy in (-1, 0, 1):
                d = np.hypot(X - (px_ + ox) * w, Y - (py_ + oy) * h)
                closer = d < d1
                d2 = np.where(closer, d1, np.minimum(d2, d))
                which = np.where(closer, i, which)
                d1 = np.where(closer, d, d1)
    tone = rng.random(40)[which]
    edge = d2 - d1
    col = ramp([(0.0, "#141418"), (0.6, "#26262C"), (1.0, "#3E3E46")], tone)
    col = col * (0.6 + 0.4 * smooth(0.0, 6.0, edge))[..., None]
    return blend(col, hx("#6E6E7A"), (smooth(0.5, 0.0, edge - 3.0) * (tone > 0.6)) * 0.3)


def paint_glass_window(w, h, rng, pyr):
    """Leaded glass for the upper windows: blue-grey panes holding a sky reflection (lighter at the top), diamond lead
    lines, one soft highlight streak."""
    S, T = grid(w, h)
    col = ramp([(0.0, "#38495A"), (0.55, "#5E7C96"), (1.0, "#A9C6DC")], np.clip(T * 0.9 + 0.1 * fbm(rng, w, h, 3, 4, 2), 0, 1))
    u, v = S * 4.0 + T * 3.0, S * 4.0 - T * 3.0
    lead = (np.abs((u % 1.0) - 0.5) > 0.44) | (np.abs((v % 1.0) - 0.5) > 0.44)
    col = np.where(lead[..., None], hx("#24242A"), col)
    streak = np.exp(-(((S - T * 0.7 - 0.05) / 0.06) ** 2)) * (T > 0.25)
    col = blend(col, hx("#E6F0F6"), np.clip(streak * 0.45, 0, 1) * (~lead))
    return np.where(((S < 0.04) | (S > 0.96) | (T < 0.03) | (T > 0.97))[..., None], hx("#24242A"), col)


def paint_shields(w, h, rng, pyr):
    """Four painted shield faces side by side (s quarters): red with a gold ring and boss; blue with a white band;
    green with a gold chevron; gold with red quarters. Planar: a shield maps its outline into one quarter."""
    out = np.zeros((h, w, 3))
    q = w // 4
    for i in range(4):
        S, T = grid(q, h)
        n = fbm(rng, q, h, 4, 4, 3)
        r = np.sqrt((S - 0.5) ** 2 + (T - 0.5) ** 2) * 2.0
        gold = ramp([(0.0, "#A8741C"), (1.0, "#F2C04A")], T)
        if i == 0:
            col = ramp([(0.0, "#8E2620"), (1.0, "#C23A2E")], 0.5 * n + 0.5 * (1 - np.clip(r, 0, 1)))
            col = np.where(((r > 0.6) & (r < 0.74))[..., None], gold, col)
            col = np.where((r < 0.2)[..., None], gold, col)
        elif i == 1:
            col = ramp([(0.0, "#22427A"), (1.0, "#3466AE")], 0.5 * n + 0.5 * T)
            col = np.where((np.abs(S - T) < 0.13)[..., None], ramp([(0.0, "#D8D8D0"), (1.0, "#F6F4EE")], n), col)
        elif i == 2:
            col = ramp([(0.0, "#1E4A2A"), (1.0, "#357A44")], 0.5 * n + 0.5 * T)
            chev = np.abs(T - (0.62 - 0.9 * np.abs(S - 0.5))) < 0.09
            col = np.where(chev[..., None], gold, col)
        else:
            col = gold * (0.95 + 0.1 * n)[..., None]
            quarter = (S < 0.5) == (T > 0.5)
            col = np.where(quarter[..., None], ramp([(0.0, "#8E2620"), (1.0, "#BE3A2E")], n), col)
        rim = (S < 0.05) | (S > 0.95) | (T < 0.05) | (T > 0.95) | ((r > 0.92) & (i < 2))
        out[:, i * q : (i + 1) * q] = np.where(rim[..., None], hx("#5A4A3A"), col)
    return out


LEAF_RAMPS["leaf_green"] = [(0.00, "#12230E"), (0.22, "#1E3E17"), (0.46, "#346622"), (0.68, "#538E2E"), (0.86, "#7CAF40"), (1.00, "#AACF62")]
LEAF_RAMPS["leaf_amber"] = [(0.00, "#4A1E0C"), (0.22, "#86360F"), (0.46, "#C2621A"), (0.68, "#E6922A"), (0.86, "#F4B848"), (1.00, "#FAD47A")]
PAINTERS.update({
    "plaster_out": paint_plaster2([(0.0, "#CDBB96"), (0.5, "#E4D6B4"), (1.0, "#F2E9D0")], "#BFA67E", 0.22),
    "plaster_in": paint_plaster2([(0.0, "#C48A48"), (0.5, "#DBA45E"), (1.0, "#EBC07C")], "#AE7438", 0.25),
    "masonry": paint_masonry(6, 3, [(0.0, "#857A6C"), (0.5, "#A09482"), (1.0, "#BCB09C")]),
    "plinth": paint_masonry(2, 6, [(0.0, "#7A6F62"), (0.5, "#948877"), (1.0, "#ADA08C")], mortar="#3E362E"),
    "slate": paint_slate, "roof_tile": paint_roof_tile, "planks": paint_planks, "canopy": paint_canopy, "signboard": paint_signboard,
    "leather": paint_leather, "shutters": paint_shutters, "coal": paint_coal, "glass_window": paint_glass_window, "shields": paint_shields,
    "leaf_green": paint_leaf_cell("leaf_green"), "leaf_amber": paint_leaf_cell("leaf_amber"),
    "timber2": paint_timber, "iron2": paint_iron, "wax2": paint_wax, "brass2": paint_gold_edge, "endgrain2": paint_endgrain, "water2": paint_water,
})


# ─── Atlas 3 (world_atlas_3.png) and shutters2: painters for the town kit's outside ─────
# Daylight values. Floors tile: every flagstone and sett cell has a joint on all four edges, so a mesh can repeat it by
# world position and turn alternate tiles over without a seam.


def paint_shutters2(w, h, rng, pyr):
    """Painted board shutters like paint_shutters: s 0..0.5 a soft blue (the Library), 0.5..1 ochre (the Locker)."""
    S, T = grid(w, h)
    boards = (np.floor(S * 8) % 4)
    n = fbm(rng, w, h, 6, 10, 3)
    blue = ramp([(0.0, "#2C4E7A"), (1.0, "#4A78AE")], 0.6 * n + 0.1 * boards / 3)
    ochre = ramp([(0.0, "#A8741C"), (1.0, "#D9A23A")], 0.6 * n + 0.1 * boards / 3)
    col = np.where((S < 0.5)[..., None], blue, ochre)
    wood = ramp([(0.0, "#6A4127"), (1.0, "#9A6A40")], n)
    worn = smooth(0.7, 0.78, fbm(rng, w, h, 10, 10, 3))
    col = blend(col, wood, worn * 0.8)
    seam = np.abs(((S * 8) % 1.0) - 0.5) > 0.46
    return np.where(seam[..., None], col * 0.55, col)


def paint_flags(stud_w, stud_h, palette, joint, rows, lens, light=1.12, dark=0.86, min_len=1.75, wear=0.0):
    """Stone floor courses on a stud grid (the slate painter's method): rows of heights from rows, stones of lengths
    from lens, a joint on every cell edge so a tiled floor meets on joints; each stone lit on its top-left lip."""

    def paint(w, h, rng, pyr):
        px = w / stud_w
        col = np.zeros((h, w, 3))
        grain = fbm(rng, w, h, 8, 8, 3)
        fine = fbm(rng, w, h, 40, 40, 2)
        stain = fbm(rng, w, h, 5, 5, 3)
        y = 0.0
        while y < stud_h - 1e-6:
            rh = pyr.choice(rows)
            if stud_h - (y + rh) < min(rows) * 0.9:
                rh = stud_h - y
            x = 0.0 if pyr.random() < 0.5 else -pyr.choice(lens) * 0.5
            while x < stud_w - 1e-6:
                sw = pyr.choice(lens)
                if stud_w - (x + sw) < min_len * 0.6:
                    sw = stud_w - x
                xa, xb = max(x, 0.0), x + sw
                x0, x1, y0, y1 = int(round(xa * px)), int(round(xb * px)), int(round(y * px)), int(round((y + rh) * px))
                if x1 > x0 and y1 > y0:
                    sub = np.s_[y0:y1, x0:x1]
                    yy, xx = np.mgrid[y0:y1, x0:x1]
                    e = np.minimum(np.minimum(xx - x0 + 0.5, x1 - 0.5 - xx), np.minimum(yy - y0 + 0.5, y1 - 0.5 - yy))
                    base = palette[pyr.randrange(len(palette))] * pyr.uniform(0.95, 1.05)
                    tilt = 0.95 + 0.1 * ((yy - y0) / max(y1 - y0, 1))
                    stone = base[None, None, :] * (tilt * (0.92 + 0.16 * grain[sub]) * (0.96 + 0.08 * fine[sub]))[..., None]
                    stone = stone * (1.0 - wear * smooth(0.6, 0.9, stain[sub]))[..., None]
                    stone = np.where(((e > 1.4) & (e < 3.2) & ((xx - x0 < 3.5) | (y1 - yy < 3.5)))[..., None], stone * light, stone)
                    stone = np.where(((e > 1.4) & (e < 3.0) & ((x1 - xx < 3.0) | (yy - y0 < 3.0)))[..., None], stone * dark, stone)
                    col[sub] = np.where((e < 1.4)[..., None], hx(joint), stone)
                x += sw
            y += rh
        return col

    return paint


def paint_river(w, h, rng, pyr):
    """A shallow river in daylight, tileable both ways (whole sine periods): a clear mid blue, darker troughs, light
    ripple lines and a few sun glints. Flat and readable from the bank and the bridges."""
    S, T = grid(w, h)
    S2, T2 = S * (w - 1) / w, T * (h - 1) / h  # period over the cell, not one pixel short
    field = np.zeros_like(S)
    for kx, ky, amp in ((1, 2, 0.5), (2, -1, 0.35), (3, 1, 0.25), (1, -3, 0.2), (5, 2, 0.12), (4, -5, 0.1)):
        ph = pyr.uniform(0.0, math.tau)
        field += amp * np.sin(math.tau * (kx * S2 + ky * T2) + ph)
    field = norm(field)
    ripple = 0.5 + 0.5 * np.sin(math.tau * (6 * S2 + 3 * T2) + field * 6.0)
    col = ramp([(0.0, "#2A6FA6"), (0.45, "#3E8FC9"), (0.8, "#5AA7DA"), (1.0, "#8CC6E8")], np.clip(0.75 * field + 0.25 * ripple, 0, 1))
    lines = smooth(0.82, 0.9, ripple) * smooth(0.45, 0.7, field)
    col = blend(col, hx("#CFEAF7"), lines * 0.55)
    glint = smooth(0.93, 0.97, 0.5 + 0.5 * np.sin(math.tau * (9 * S2 - 4 * T2) + field * 9.0)) * smooth(0.7, 0.9, field)
    return blend(col, hx("#F4FBFF"), glint * 0.8)


def paint_waterfall(w, h, rng, pyr):
    """Falling water, s across the fall (wraps), t up it: streaks of white and pale blue, foam at the lip (t > 0.92),
    spray brightening to white at the foot (t < 0.18)."""
    S, T = grid(w, h)
    streak = fbm(rng, w, h, 18, 2, 3, wrap_x=True)
    fine = fbm(rng, w, h, 40, 6, 2, wrap_x=True)
    col = ramp([(0.0, "#4E93C4"), (0.5, "#8CC4E6"), (0.8, "#CBE6F4"), (1.0, "#F4FAFD")], np.clip(0.7 * streak + 0.3 * fine, 0, 1))
    col = blend(col, hx("#F6FBFE"), smooth(0.9, 0.98, T) * 0.85)
    return blend(col, hx("#EEF6FA"), (1 - smooth(0.02, 0.2, T)) * 0.9)


def paint_soil(w, h, rng, pyr):
    S, T = grid(w, h)
    n = fbm(rng, w, h, 8, 5, 3)
    col = ramp([(0.0, "#2A1A10"), (0.6, "#3E2817"), (1.0, "#5A3C22")], n)
    peb = smooth(0.8, 0.86, fbm(rng, w, h, 30, 18, 2))
    return blend(col, hx("#7A6A58"), peb * 0.6)


def paint_medallion(w, h, rng, pyr):
    """The spawn's inlay on the terrace, planar: a pale stone disc, a slate ring, an eight-point star of ochre and cream
    stone with a slate hub, a thin brass rim. No letters."""
    S, T = grid(w, h)
    X, Y = S * 2 - 1, T * 2 - 1
    r = np.sqrt(X ** 2 + Y ** 2)
    a = np.arctan2(Y, X)
    n = fbm(rng, w, h, 6, 6, 3)
    col = ramp([(0.0, "#BDB4A2"), (1.0, "#D6CEBC")], n)
    star_r = 0.78 * (0.42 + 0.58 * np.abs(np.cos(4 * a)) ** 6)  # eight long points and eight short ones between
    star = r < np.maximum(star_r, 0.36 * (0.5 + 0.5 * np.abs(np.cos(4 * a + math.pi / 4)) ** 4) + 0.12)
    half = np.cos(4 * a) * np.sin(8 * a) > 0  # each point split light and dark down its middle
    col = np.where(star[..., None], np.where(half[..., None], ramp([(0, "#B07A2E"), (1, "#D9A447")], n), ramp([(0, "#E2D6BC"), (1, "#F2E9D4")], n)), col)
    col = np.where((r < 0.14)[..., None], ramp([(0, "#4E535C"), (1, "#666B76")], n), col)
    ring = (r > 0.8) & (r < 0.9)
    col = np.where(ring[..., None], ramp([(0, "#4E535C"), (1, "#666B76")], n), col)
    edge = np.abs(r - 0.97) < 0.03
    col = np.where(edge[..., None], ramp([(0, "#9C7428"), (1, "#E2B652")], T), col)
    for rr in (0.8, 0.9, 0.14):
        col = np.where((np.abs(r - rr) < 0.012)[..., None], hx("#C99A3A"), col)
    return np.where((r > 1.0)[..., None], hx("#BDB4A2"), col)


def paint_canopy2(red_stops):
    """paint_canopy's stripes with another colour against the cream."""

    def paint(w, h, rng, pyr):
        S, T = grid(w, h)
        n = fbm(rng, w, h, 6, 3, 3, wrap_x=True)
        stripe = (np.floor(S * 10) % 2).astype(float)
        cream = ramp([(0.0, "#D9C9A2"), (1.0, "#F2E6C8")], n)
        col = blend(cream, ramp(red_stops, n), stripe)
        col = col * (0.84 + 0.16 * (1 - T))[..., None]
        col = np.where((T < 0.16)[..., None], col * 0.8, col)
        return np.where((np.abs(T - 0.16) < 0.016)[..., None], hx("#E2AE45"), col)

    return paint


LEAF_RAMPS["leaf_green3"] = LEAF_RAMPS["leaf_green"]
PAINTERS.update({
    "shutters2": paint_shutters2,
    "paving": paint_flags(10.0, 10.0, [hx(c) for c in ("#BDB6A8", "#C8C1B2", "#B1AA9C", "#CCC4B2", "#B9AF9C", "#ADA79B", "#D2CAB9", "#C2B6A0")], "#7E776A", [1.5, 2.0, 2.5, 2.0], [2.0, 2.5, 3.0, 3.5, 4.0], wear=0.08),
    "setts": paint_flags(6.0, 6.0, [hx(c) for c in ("#8E8A84", "#9B968E", "#86827C", "#A39C90", "#807C76", "#968F84", "#9E907C")], "#4E4A44", [0.75], [1.0, 1.25, 1.5], light=1.16, dark=0.82, min_len=1.0),
    "river": paint_river, "waterfall": paint_waterfall, "soil3": paint_soil, "medallion": paint_medallion,
    "stone3": paint_masonry(6, 3, [(0.0, "#8C8274"), (0.5, "#A89E8B"), (1.0, "#C4B9A4")]),
    "coping": paint_masonry(2, 4, [(0.0, "#A2998B"), (0.5, "#BAB09E"), (1.0, "#D1C7B2")], mortar="#5E564C"),
    "timber3": paint_timber, "iron3": paint_iron, "brass3": paint_gold_edge, "endgrain3": paint_endgrain, "bark3": paint_bark,
    "canopy_green": paint_canopy2([(0.0, "#24582E"), (1.0, "#3C8248")]), "canopy_blue": paint_canopy2([(0.0, "#22427A"), (1.0, "#3666AE")]),
    "leaf_green3": paint_leaf_cell("leaf_green3"),
})


# ─── Atlas 3, run 2: painters for the rooms (paintings, rug, runner, globe, mirror, goods, coins, vault steel, gems) ─────
# The four paintings are original: simple shapes in the kit's palette (no real painting, place or person is copied). Like
# the books, nothing carries letters.


def _wobble(rng, n, octaves=3, base=3):
    """A 1-D noise line of n samples, 0..1 (a ridge or a shore)."""
    xs = np.linspace(0.0, 1.0, n)
    out, amp, tot = np.zeros(n), 1.0, 0.0
    for o in range(octaves):
        k = base * (2 ** o)
        out += amp * np.interp(xs * k, np.arange(k + 1), rng.random(k + 1))
        tot += amp
        amp *= 0.5
    return out / tot


def _canvas(col, rng, w, h, edge=0.22):
    """A painted canvas finish: brush grain, a soft vignette, a dark line where the frame's rebate meets it."""
    S, T = grid(w, h)
    grain = fbm(rng, w, h, 30, 22, 2)
    col = col * (0.95 + 0.09 * grain)[..., None]
    d = np.minimum(np.minimum(S, 1 - S) * w, np.minimum(T, 1 - T) * h)
    col = col * (1.0 - edge * (1.0 - smooth(0.0, 9.0, d)))[..., None]
    return np.where((d < 1.2)[..., None], col * 0.45, col)


def _disc(col, X, Y, cx, cy, r, colour, soft=0.8):
    m = np.clip((r - np.hypot(X - cx, Y - cy)) / soft, 0.0, 1.0)
    return blend(col, hx(colour) if isinstance(colour, str) else colour, m)


def paint_painting_hills(w, h, rng, pyr):
    """Rolling green hills under a summer sky: blue far hills, a river winding down the middle, a windmill on the right
    hill, a few round trees and a meadow of red and yellow flowers in front."""
    S, T = grid(w, h)
    X, Y = S * w, T * h
    n = fbm(rng, w, h, 4, 3, 3)
    col = ramp([(0.0, "#F2E4BE"), (0.45, "#C4DCEB"), (1.0, "#6EA2D2")], np.clip((T - 0.5) / 0.5, 0.0, 1.0))
    cl = smooth(0.56, 0.72, fbm(rng, w, h, 5, 2, 3)) * smooth(0.62, 0.86, T)
    col = blend(col, hx("#FFFDF6"), cl * 0.85)
    far = 0.55 + 0.08 * _wobble(rng, w)[None, :]
    col = np.where((T < far)[..., None], ramp([(0.0, "#7C9AB0"), (1.0, "#A2BACA")], n), col)
    midl = 0.43 + 0.054 * np.sin(S[0] * 5.0 + 2.3)[None, :] + 0.04 * _wobble(rng, w)[None, :]
    col = np.where((T < midl)[..., None], ramp([(0.0, "#55803A"), (1.0, "#8AB45A")], 0.5 * n + 0.5 * np.clip((T - 0.25) / 0.2, 0, 1)), col)
    near = 0.24 + 0.07 * np.sin(S[0] * 3.1 + 0.6)[None, :] + 0.03 * _wobble(rng, w)[None, :]
    col = np.where((T < near)[..., None], ramp([(0.0, "#2E5A26"), (1.0, "#4E7E34")], n), col)
    rx = 0.47 + 0.11 * np.sin(T * 9.0 + 0.8) * (1.0 - T)
    rw = 0.11 * np.clip(1.0 - T / 0.44, 0.0, 1.0)
    river = (np.abs(S - rx) < rw / 2) & (T < midl)
    col = np.where(river[..., None], ramp([(0.0, "#4E8EC2"), (1.0, "#A6D2EE")], np.clip(0.4 + 0.6 * np.sin(Y * 1.3 + X * 0.2) * 0.5 + n * 0.3, 0, 1)), col)
    mx = int(0.75 * w)
    hm = float(midl[0, mx]) * h
    tower = (Y > hm - 2) & (Y < hm + 20) & (np.abs(X - mx) < 3.2 - 1.2 * np.clip((Y - hm) / 20, 0, 1))
    col = np.where(tower[..., None], ramp([(0.0, "#BFAF92"), (1.0, "#EDE2C8")], np.clip(0.5 + (mx - X) / 6, 0, 1)), col)
    cap = (Y >= hm + 20) & (Y < hm + 24) & (np.abs(X - mx) < 3.0 - 0.75 * (Y - hm - 20))
    col = np.where(cap[..., None], hx("#8C3A26"), col)
    hx_, hy_ = mx, hm + 19.0
    for a in (0.35, 1.92, 3.49, 5.06):
        dx, dy = math.cos(a), math.sin(a)
        along = (X - hx_) * dx + (Y - hy_) * dy
        across = np.abs(-(X - hx_) * dy + (Y - hy_) * dx)
        blade = (along > 0.5) & (along < 14.0) & (across < 1.6)
        col = np.where(blade[..., None], hx("#6A4A30"), col)
        col = np.where(((along > 3.0) & (along < 13.5) & (across < 1.2))[..., None], hx("#F4EEDF"), col)
    for tx, tr_ in ((0.16, 3.2), (0.26, 2.6), (0.61, 3.0), (0.9, 3.6)):
        cx = tx * w
        top = float(midl[0, int(cx)]) * h if tx > 0.5 else float(near[0, int(cx)]) * h + 6
        col = _disc(col, X, Y, cx, top + tr_ * 0.6, tr_, ramp([(0, "#244A1E"), (1, "#3E6E2C")], n))
    fl = (T < near - 0.04) & (fbm(rng, w, h, 70, 50, 1) > 0.87)
    pick = fbm(rng, w, h, 20, 20, 1)
    col = np.where((fl & (pick > 0.5))[..., None], hx("#D8483A"), col)
    col = np.where((fl & (pick <= 0.5))[..., None], hx("#F2C232"), col)
    return _canvas(col, rng, w, h)


def paint_painting_peaks(w, h, rng, pyr):
    """Snowy peaks over a still lake: a pale blue sky, grey-blue mountains lit from the left with snow on their tops, a
    dark pine shore and the mountains again, dimmer, in the water."""
    S, T = grid(w, h)
    X, Y = S * w, T * h
    n = fbm(rng, w, h, 5, 4, 3)
    col = ramp([(0.0, "#DCE8F0"), (1.0, "#7DA9D4")], np.clip((T - 0.4) / 0.6, 0.0, 1.0))
    col = blend(col, hx("#FFFFFF"), smooth(0.6, 0.75, fbm(rng, w, h, 4, 2, 3)) * smooth(0.75, 0.95, T) * 0.7)
    base = 0.42
    peaks = [(0.18, 0.28, 0.17), (0.47, 0.42, 0.22), (0.74, 0.31, 0.16), (0.97, 0.22, 0.13)]
    ridge = np.full(w, base)
    slope = np.zeros(w)
    s1 = np.linspace(0, 1, w)
    for c, hh, wd in peaks:
        v = hh * np.clip(1 - np.abs(s1 - c) / wd, 0, 1)
        better = v + base > ridge
        slope = np.where(better, np.sign(c - s1), slope)
        ridge = np.maximum(ridge, base + v)
    ridge = ridge + 0.015 * (_wobble(rng, w, 4, 6) - 0.5)
    R, SL = ridge[None, :], slope[None, :]
    mount = (T < R) & (T > base - 0.02)
    rock = ramp([(0.0, "#4C5A6E"), (1.0, "#8A98AA")], 0.5 * n + 0.5 * (SL > 0))
    col = np.where(mount[..., None], rock, col)
    snow = mount & (T > base + 0.6 * (R - base) + 0.02 * (n - 0.5)) & (R > base + 0.1)
    col = np.where(snow[..., None], ramp([(0.0, "#B8C6D8"), (1.0, "#F6F9FC")], np.clip(0.5 + 0.5 * SL + 0.2 * n, 0, 1)), col)
    shore = 0.40 + 0.012 * np.sin(X * 0.9) * (np.sin(X * 0.33) > 0)
    pines = (T < shore + 0.04 * np.abs(np.sin(X * 0.95)) ** 2) & (T > 0.35)
    col = np.where(pines[..., None], ramp([(0.0, "#16301C"), (1.0, "#2E5232")], n), col)
    lake = (T <= 0.35) & (T > 0.15)
    mirror_t = 0.70 - T
    refl = mirror_t < R
    lake_col = ramp([(0.0, "#3E6A8E"), (1.0, "#7AA6C8")], np.clip((T - 0.15) / 0.2, 0, 1))
    lake_col = np.where(refl[..., None], blend(lake_col, rock * 0.75, 0.55), lake_col)
    lake_col = blend(lake_col, hx("#CFE2F0"), (np.abs(np.sin(Y * 2.2 + X * 0.05)) > 0.96) * 0.5)
    col = np.where(lake[..., None], lake_col, col)
    col = np.where((T <= 0.15)[..., None], ramp([(0.0, "#4A5E2C"), (1.0, "#7A8A44")], n), col)
    for rx_, ry_, rr in ((0.2, 0.08, 4.0), (0.33, 0.05, 2.6), (0.8, 0.07, 3.4)):
        col = _disc(col, X, Y, rx_ * w, ry_ * h, rr, ramp([(0, "#6E6A64"), (1, "#A8A39A")], n))
    return _canvas(col, rng, w, h)


def paint_painting_ship(w, h, rng, pyr):
    """A three-masted ship under full white sail on a blue sea at evening: a peach sky, a low sun on the right with its
    glitter path, gulls, and the hull's red stripe and gold rail."""
    S, T = grid(w, h)
    X, Y = S * w, T * h
    n = fbm(rng, w, h, 4, 3, 3)
    col = ramp([(0.0, "#F6C79A"), (0.25, "#F2D2B0"), (0.6, "#A9C4DC"), (1.0, "#5E8CC0")], np.clip((T - 0.42) / 0.58, 0, 1))
    col = blend(col, hx("#FFF1DE"), smooth(0.58, 0.72, fbm(rng, w, h, 6, 2, 3)) * smooth(0.55, 0.9, T) * 0.6)
    sx, sy = 0.8 * w, 0.5 * h
    glow = np.exp(-((X - sx) ** 2 + (Y - sy) ** 2) / 260.0)
    col = blend(col, hx("#FFF4C8"), np.clip(glow * 1.3, 0, 1))
    sea = T < 0.42
    waves = 0.5 + 0.5 * np.sin(Y * 1.6 + 2.5 * np.sin(X * 0.11) + n * 3.0)
    sea_col = ramp([(0.0, "#1E3E66"), (0.6, "#2E5E8E"), (1.0, "#4E86B2")], np.clip(0.3 + 0.7 * T / 0.42 * 0.8 + 0.2 * waves, 0, 1))
    sea_col = blend(sea_col, hx("#E6F0F6"), (waves > 0.93) * 0.55)
    path = np.exp(-((X - sx) ** 2) / np.maximum(40.0 + 300.0 * (0.42 - T), 20.0)) * (waves > 0.7)
    sea_col = blend(sea_col, hx("#FFE9B8"), np.clip(path * 0.9, 0, 1))
    col = np.where(sea[..., None], sea_col, col)
    x0, x1 = 0.22 * w, 0.64 * w
    xm, hw_ = (x0 + x1) / 2, (x1 - x0) / 2
    bottom = 0.29 * h + 3.5 * ((X - xm) / hw_) ** 2
    top = 0.37 * h + np.where(X < x0 + 10, 4.0, 0.0) + np.where(X > x1 - 4, 2.0, 0.0)
    hull = (X > x0) & (X < x1 + 3) & (Y > bottom) & (Y < top) & (X < x1 + 3 - np.maximum(0, (bottom - 0.29 * h)) * 0.0)
    col = np.where(hull[..., None], ramp([(0.0, "#2A1A10"), (1.0, "#5A3820")], np.clip((Y - bottom) / 8.0, 0, 1)), col)
    col = np.where((hull & (np.abs(Y - (top - 2.5)) < 0.9))[..., None], hx("#9E2A20"), col)
    col = np.where((hull & (np.abs(Y - (top - 0.6)) < 0.6))[..., None], hx("#D8A848"), col)
    refl = sea & (X > x0) & (X < x1) & (Y > 0.21 * h) & (Y < bottom) & (waves > 0.35)
    col = np.where(refl[..., None], col * 0.7, col)
    for mxf, mtop, sails in ((0.33, 0.83, ((0.47, 0.6), (0.62, 0.76))), (0.43, 0.88, ((0.45, 0.6), (0.62, 0.8))), (0.53, 0.8, ((0.47, 0.6), (0.62, 0.74)))):
        mx_ = mxf * w
        col = np.where(((np.abs(X - mx_) < 0.6) & (Y > 0.36 * h) & (Y < mtop * h))[..., None], hx("#3A2616"), col)
        for b0, b1 in sails:
            ya, yb = b0 * h, b1 * h
            f = np.clip((Y - ya) / (yb - ya), 0, 1)
            half = 6.0 + 1.2 * np.sin(math.pi * f)
            sail = (Y > ya) & (Y < yb) & (np.abs(X - mx_ - 1.2 * np.sin(math.pi * f)) < half)
            col = np.where(sail[..., None], ramp([(0.0, "#C8BCA4"), (1.0, "#FBF6EA")], np.clip(0.4 + (X - mx_ + 6) / 14 * 0.6, 0, 1)), col)
        col = np.where(((np.abs(Y - mtop * h) < 1.2) & (X > mx_) & (X < mx_ + 4))[..., None], hx("#C23A2E"), col)
    jib = (Y > 0.4 * h) & (Y < 0.74 * h) & (X > 0.55 * w) & (X < 0.55 * w + (0.74 * h - Y) * 0.45 + 2)
    col = np.where(jib[..., None], hx("#EFE7D6"), col)
    for gx, gy in ((0.18, 0.78), (0.25, 0.84), (0.7, 0.72)):
        for sgn in (-1, 1):
            g = (np.abs(Y - (gy * h + np.abs(X - gx * w) * 0.5)) < 0.6) & (np.abs(X - gx * w) < 3) & (np.sign(X - gx * w) == sgn)
            col = np.where(g[..., None], hx("#3A3A44"), col)
    return _canvas(col, rng, w, h)


def paint_painting_portrait(w, h, rng, pyr):
    """The town's founder, a blocky elder in our own style: a square head with a grey beard and kind eyes, a felt hat
    with a gold band, a navy coat with gold buttons and a white cravat, on a deep green ground."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 4, 4, 3)
    r = np.hypot((S - 0.5) * 1.1, T - 0.6)
    col = ramp([(0.0, "#4E6E42"), (0.5, "#2E4A2C"), (1.0, "#16261A")], np.clip(r * 1.5 + 0.2 * n, 0, 1))
    coat = (T < 0.34) & (np.abs(S - 0.5) < 0.44 - 0.5 * np.clip(T - 0.2, 0, 1) ** 1.2)
    col = np.where(coat[..., None], ramp([(0.0, "#1A2646"), (1.0, "#34508A")], np.clip(0.4 + 0.6 * (0.5 - S) + 0.3 * n, 0, 1)), col)
    lapel = coat & (np.abs(S - 0.5) < 0.16 - 0.6 * (0.32 - T)) & (T > 0.12)
    col = np.where(lapel[..., None], hx("#2A3C6E"), col)
    cravat = (T > 0.2) & (T < 0.33) & (np.abs(S - 0.5) < 0.08 * np.clip((T - 0.2) / 0.13, 0, 1) + 0.01)
    col = np.where(cravat[..., None], ramp([(0, "#D8D2C4"), (1, "#FAF6EC")], n), col)
    for by in (0.05, 0.12, 0.19):
        col = np.where((np.hypot((S - 0.5) * w, (T - by) * h) < 1.8)[..., None], hx("#E8B84A"), col)
    skin = ramp([(0.0, "#B07A54"), (1.0, "#E2B48C")], np.clip(0.75 - 0.6 * (S - 0.28) / 0.44 + 0.15 * n, 0, 1))
    neck = (S > 0.42) & (S < 0.58) & (T > 0.3) & (T < 0.37)
    col = np.where(neck[..., None], skin * 0.8, col)
    head = (S > 0.28) & (S < 0.72) & (T > 0.36) & (T < 0.69)
    col = np.where(head[..., None], skin, col)
    grey = ramp([(0.0, "#9E9A92"), (1.0, "#E6E2DA")], np.clip(0.6 - 0.5 * (S - 0.3) + 0.3 * n, 0, 1))
    hair = head & ((T > 0.63) | ((S < 0.33) & (T > 0.5)) | ((S > 0.67) & (T > 0.5)))
    beard = head & (T < 0.45)
    col = np.where((hair | beard)[..., None], grey, col)
    col = np.where((head & (T > 0.448) & (T < 0.472) & (np.abs(S - 0.5) < 0.1))[..., None], grey * 0.92, col)
    col = np.where((head & (T > 0.403) & (T < 0.418) & (np.abs(S - 0.5) < 0.06))[..., None], hx("#5A2E22"), col)
    for ex in (0.4, 0.6):
        eye = (np.abs(S - ex) < 0.035) & (T > 0.53) & (T < 0.57)
        col = np.where(eye[..., None], hx("#F4F0E8"), col)
        pupil = (S > ex - 0.005) & (S < ex + 0.035) & (T > 0.53) & (T < 0.565)
        col = np.where(pupil[..., None], hx("#2A3A6A"), col)
        col = np.where(((np.abs(S - ex) < 0.045) & (T > 0.585) & (T < 0.6))[..., None], grey * 0.85, col)
    nose = (np.abs(S - 0.5) < 0.025) & (T > 0.47) & (T < 0.53)
    col = np.where(nose[..., None], skin * 0.86, col)
    brim = (T > 0.685) & (T < 0.71) & (np.abs(S - 0.5) < 0.31)
    crown = (T >= 0.71) & (T < 0.8) & (np.abs(S - 0.5) < 0.23 - 0.3 * np.clip(T - 0.76, 0, 1))
    felt = ramp([(0.0, "#1E1612"), (1.0, "#4A3628")], np.clip(0.6 - 0.6 * (S - 0.3) + 0.3 * n, 0, 1))
    col = np.where((brim | crown)[..., None], felt, col)
    col = np.where((crown & (T < 0.735))[..., None], hx("#D8A848"), col)
    return _canvas(col, rng, w, h, edge=0.3)


def paint_rug3(w, h, rng, pyr):
    """A woven rug, 10 x 10 studs: an indigo field with a stepped red, cream and ochre medallion, a madder border with
    an ochre lozenge chain, guard stripes and cream fringe at two ends."""
    S, T = grid(w, h)
    X, Y = S * w, T * h
    n = fbm(rng, w, h, 6, 6, 3)
    weave = 0.5 + 0.5 * np.sin(X * 2.6) * np.sin(Y * 2.6)
    col = ramp([(0.0, "#16244A"), (1.0, "#2A3E72")], 0.6 * n + 0.3 * weave)
    d = np.minimum(np.minimum(X, w - 1 - X), np.minimum(Y, h - 1 - Y))
    border = (d >= 6) & (d < 17)
    col = np.where(border[..., None], ramp([(0.0, "#6E1E18"), (1.0, "#A03426")], 0.6 * n + 0.3 * weave), col)
    along = np.where(np.minimum(Y, h - 1 - Y) <= np.minimum(X, w - 1 - X), X, Y)
    loz = (np.abs((along % 11.0) - 5.5) + np.abs(d - 11.5)) < 3.6
    col = np.where((border & loz)[..., None], ramp([(0.0, "#B8862E"), (1.0, "#E2B04E")], n), col)
    col = np.where(((d >= 3.5) & (d < 6))[..., None], ramp([(0.0, "#CDBF9E"), (1.0, "#EDE3CA")], n), col)
    col = np.where(((d >= 17) & (d < 19))[..., None], hx("#C99A3A"), col)
    m = np.abs(S - 0.5) + np.abs(T - 0.5)
    for lim, c in ((0.3, "#9A2C22"), (0.24, "#E6DABE"), (0.17, "#C99A3A"), (0.1, "#9A2C22"), (0.045, "#E6DABE")):
        col = np.where((m < lim)[..., None], hx(c) * (0.9 + 0.15 * weave)[..., None], col)
    for cx, cy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        q = np.abs(S - cx) + np.abs(T - cy)
        col = np.where(((q < 0.36) & (q > 0.3) & (d >= 19))[..., None], hx("#C99A3A"), col)
    fringe = (Y < 3.5) | (Y > h - 4.5)
    col = np.where(fringe[..., None], ramp([(0.0, "#BDAE8C"), (1.0, "#F2E8D0")], 0.5 + 0.5 * np.sin(X * 3.1)), col)
    return col


def paint_runner3(w, h, rng, pyr):
    """A long hall runner, 6 studs across (s) and 12 along (t): t 0..1/6 the end band and fringe, t 1/6..1 the field,
    which tiles along t (two gold-edged lozenges a period, so a runner repeats it without a seam)."""
    S, T = grid(w, h)
    X, Y = S * w, T * h
    n = fbm(rng, w, h, 4, 8, 3, wrap_x=False)
    weave = 0.5 + 0.5 * np.sin(X * 2.4) * np.sin(Y * 2.4)
    col = ramp([(0.0, "#7A1E16"), (1.0, "#B03424")], 0.55 * n + 0.35 * weave)
    edge = np.minimum(S, 1 - S)
    col = np.where((edge < 0.12)[..., None], ramp([(0.0, "#B07A22"), (1.0, "#E8B444")], 0.5 * n + 0.4 * weave), col)
    col = np.where(((edge > 0.045) & (edge < 0.065))[..., None], hx("#F0E2C0"), col)
    col = np.where(((edge >= 0.12) & (edge < 0.145))[..., None], hx("#4A120E"), col)
    end = 1.0 / 6.0
    u = np.clip((T - end) / (1.0 - end), 0.0, 1.0)
    v = (u * 2.0) % 1.0
    loz = np.abs(S - 0.5) / 0.27 + np.abs(v - 0.5) / 0.42
    field = T >= end
    col = np.where((field & (loz < 1.0) & (loz > 0.78))[..., None], hx("#E2B04E"), col)
    col = np.where((field & (loz <= 0.78) & (loz > 0.5))[..., None], hx("#5A1610") * (0.9 + 0.2 * weave)[..., None], col)
    col = np.where((field & (loz <= 0.32))[..., None], hx("#E2B04E"), col)
    band = (T < end) & (T > 0.06)
    col = np.where((band & (np.abs(T - 0.115) < 0.03))[..., None], ramp([(0.0, "#B07A22"), (1.0, "#E8B444")], n), col)
    col = np.where((T <= 0.04)[..., None], ramp([(0.0, "#BDAE8C"), (1.0, "#F2E8D0")], 0.5 + 0.5 * np.sin(X * 3.0)), col)
    return col


def paint_globe3(w, h, rng, pyr):
    """An old globe's map, wrapped round in s: teal seas tinted toward parchment, invented green and ochre lands with
    darker coasts, white poles and faint brown lines of longitude and latitude."""
    S, T = grid(w, h)
    sea_n = fbm(rng, w, h, 4, 2, 3, wrap_x=True)
    col = ramp([(0.0, "#2E6A86"), (1.0, "#5E9CB4")], sea_n)
    col = blend(col, hx("#C9B98A"), 0.22)
    land_n = fbm(rng, w, h, 5, 3, 4, wrap_x=True)
    lat = np.abs(T - 0.5) * 2.0
    land = land_n > 0.58 + 0.08 * lat
    coast = (land_n > 0.55 + 0.08 * lat) & ~land
    lc = ramp([(0.0, "#5E8040"), (0.5, "#8E9A52"), (1.0, "#C2A262")], np.clip(fbm(rng, w, h, 6, 4, 2, wrap_x=True) * 0.7 + lat * 0.4, 0, 1))
    col = np.where(land[..., None], lc, col)
    col = np.where(coast[..., None], col * 0.8, col)
    col = np.where((lat > 0.84)[..., None], ramp([(0.0, "#D8DCE0"), (1.0, "#F6F6F2")], sea_n), col)
    grid_l = (((S * 12.0) % 1.0) < 0.06) | (((T * 6.0) % 1.0) < 0.06)
    return np.where(grid_l[..., None], blend(col, hx("#6A4A2A"), 0.45), col)


def paint_mirror3(w, h, rng, pyr):
    """Silvered glass (Roblox has no real mirror): a cool silver gradient holding a soft, blurred reflection of a warm
    room (an ochre wall band, two dark posts, a bright window) and two diagonal glints."""
    S, T = grid(w, h)
    n = fbm(rng, w, h, 3, 4, 3)
    col = ramp([(0.0, "#A2ACB6"), (1.0, "#DDE3E9")], np.clip(T * 0.8 + 0.2 * n, 0, 1))
    wall = smooth(0.2, 0.3, T) * (1 - smooth(0.66, 0.76, T))
    col = blend(col, hx("#C99A62"), wall * 0.38)
    for c in (0.27, 0.73):
        col = blend(col, hx("#3A2A20"), np.exp(-((S - c) / 0.035) ** 2) * wall * 0.45)
    win = smooth(0.0, 0.05, 0.08 - np.abs(S - 0.48)) * smooth(0.0, 0.05, 0.1 - np.abs(T - 0.62))
    col = blend(col, hx("#F2F6FA"), win * 0.55)
    glint = np.exp(-(((S + 0.55 * T) % 1.0 - 0.55) / 0.035) ** 2) + 0.6 * np.exp(-(((S + 0.55 * T) % 1.0 - 0.66) / 0.02) ** 2)
    col = blend(col, hx("#FFFFFF"), np.clip(glint * 0.4, 0, 1))
    d = np.minimum(np.minimum(S * w, (1 - S) * w), np.minimum(T * h, (1 - T) * h))
    col = blend(col, hx("#F0F4F8"), (d < 3.0) * 0.4)
    return np.where((d < 1.0)[..., None], hx("#5A6068"), col)


def paint_goods3(w, h, rng, pyr):
    """A shop shelf's front, four rows (t quarters, bottom up): jars of jam, honey and pickles with cloth caps and blank
    labels; potion bottles with corks; boxes and tins in muted colours; folded cloth. The dark shelf back shows above
    them. No letters anywhere."""
    col = np.ones((h, w, 3)) * hx("#22150D")
    S, T = grid(w, h)
    col = col * (0.85 + 0.3 * T)[..., None] ** 0.5
    rows = h // 4
    grain = fbm(rng, w, h, 12, 24, 2)

    def rect(x0, x1, y0, y1, c, shade=True):
        x0, x1, y0, y1 = int(max(x0, 0)), int(min(x1, w)), int(max(y0, 0)), int(min(y1, h))
        if x1 <= x0 or y1 <= y0:
            return
        span = np.linspace(0.0, math.pi, x1 - x0)
        sh = (0.68 + 0.32 * np.sin(span))[None, :, None] if shade else 1.0
        col[y0:y1, x0:x1] = c[None, None, :] * sh * (0.92 + 0.12 * grain[y0:y1, x0:x1])[..., None]

    for b in range(4):
        y0 = b * rows + 1
        x = 1
        while x < w - 4:
            if b == 0:  # jars
                iw = pyr.randint(13, 19)
                ih = int(rows * pyr.uniform(0.6, 0.8))
                c = hx(pyr.choice(["#9A2420", "#C8862A", "#5E7A2E", "#6A2A4E", "#C24A2A", "#D8A84A"]))
                rect(x, x + iw, y0, y0 + ih, c * 0.95)
                rect(x + 1, x + iw - 1, y0 + int(ih * 0.32), y0 + int(ih * 0.55), hx("#E6DCC4"))
                cap = hx(pyr.choice(["#B8862E", "#C23A2E", "#E6DCC4", "#2E5A36"]))
                rect(x - 1, x + iw + 1, y0 + ih, y0 + ih + 4, cap)
                col[y0 + 2 : y0 + ih - 2, x + 3 : x + 5] = blend(col[y0 + 2 : y0 + ih - 2, x + 3 : x + 5], hx("#FFFFFF"), 0.35)
                x += iw + pyr.randint(2, 4)
            elif b == 1:  # bottles
                iw = pyr.randint(7, 11)
                ih = int(rows * pyr.uniform(0.45, 0.6))
                c = hx(pyr.choice(["#2A58A8", "#2E8A4E", "#B02A2E", "#C88A22", "#6A3AA0", "#2A8A8A"]))
                rect(x, x + iw, y0, y0 + ih, c)
                nk = max(2, iw // 3)
                nx = x + (iw - nk) // 2
                rect(nx, nx + nk, y0 + ih, y0 + ih + int(rows * 0.18), c * 0.85, shade=False)
                rect(nx - 1, nx + nk + 1, y0 + ih + int(rows * 0.18), y0 + ih + int(rows * 0.18) + 3, hx("#9A6A40"), shade=False)
                col[y0 + 3 : y0 + ih - 3, x + 2 : x + 3] = blend(col[y0 + 3 : y0 + ih - 3, x + 2 : x + 3], hx("#FFFFFF"), 0.5)
                x += iw + pyr.randint(2, 5)
            elif b == 2:  # boxes and tins
                iw = pyr.randint(15, 25)
                ih = int(rows * pyr.uniform(0.4, 0.8))
                c = hx(pyr.choice(["#7A5A3A", "#3E5A7A", "#8A3A2A", "#5A6A3A", "#A88A5A", "#4A4A5A", "#B07A3A"]))
                rect(x, x + iw, y0, y0 + ih, c)
                rect(x, x + iw, y0 + int(ih * 0.62), y0 + int(ih * 0.72), hx("#E2CC9A"))
                if pyr.random() < 0.5 and ih < rows * 0.6:
                    jw = iw - pyr.randint(3, 6)
                    rect(x + 2, x + 2 + jw, y0 + ih, y0 + ih + int(rows * 0.25), hx(pyr.choice(["#C24A2A", "#2E5A7A", "#D8B04A"])))
                x += iw + pyr.randint(1, 3)
            else:  # folded cloth
                iw = pyr.randint(18, 26)
                layers = pyr.randint(3, 6)
                yy = y0
                for _ in range(layers):
                    lh = pyr.randint(4, 6)
                    c = hx(pyr.choice(["#E6DCC4", "#2E4A82", "#9A2A20", "#2E6A3A", "#C8A040", "#6A3A6A", "#D8C8A8"]))
                    rect(x, x + iw, yy, yy + lh, c)
                    col[yy + lh - 1 : yy + lh, x : x + iw] = c * 1.15
                    yy += lh
                x += iw + pyr.randint(2, 4)
    return np.clip(col, 0.0, 1.0)


def paint_coins3(w, h, rng, pyr):
    """A heap of gold coins seen from above: overlapping discs lit from the top left, darker rims, a few sparkles and
    three small gems."""
    col = np.ones((h, w, 3)) * hx("#7A5410")
    S, T = grid(w, h)
    X, Y = S * w, T * h
    for _ in range(170):
        cx, cy, r = pyr.uniform(-3, w + 3), pyr.uniform(-3, h + 3), pyr.uniform(3.2, 6.0)
        d = np.hypot(X - cx, Y - cy)
        inside = d < r
        lit = np.clip(0.55 + 0.45 * (-(X - cx) + (Y - cy)) / (r * 1.4), 0, 1)
        face = ramp([(0.0, "#A87418"), (0.6, "#E6B23A"), (1.0, "#FBE08A")], lit)
        face = np.where((d > r - 1.0)[..., None], face * 0.72, face)
        face = np.where((np.abs(d - r * 0.55) < 0.45)[..., None], face * 0.85, face)
        col = np.where(inside[..., None], face, col)
    for _ in range(26):
        cx, cy = pyr.uniform(0, w), pyr.uniform(0, h)
        col = blend(col, hx("#FFFFFF"), np.exp(-((X - cx) ** 2 + (Y - cy) ** 2) / 1.2) * 0.9)
    for c in ("#C0182E", "#1E9A4E", "#2050C0"):
        cx, cy = pyr.uniform(8, w - 8), pyr.uniform(8, h - 8)
        gem = np.abs(X - cx) + np.abs(Y - cy) < 3.4
        col = np.where(gem[..., None], hx(c) * (0.8 + 0.4 * ((X - cx) < 0))[..., None], col)
    return col


def paint_vault3(w, h, rng, pyr):
    """A round vault door's face, planar (the door maps the whole cell): brushed steel turned in rings, lit from the top
    left, a dark bevelled rim, a ring of twenty rivets, eight locking-bar slots, two grooves and a polished middle."""
    S, T = grid(w, h)
    X, Y = S * 2 - 1, T * 2 - 1
    r = np.hypot(X, Y)
    a = np.arctan2(Y, X)
    n = fbm(rng, w, h, 3, 3, 3)
    lit = np.clip(0.5 + 0.35 * (-X + Y) / 1.4 + 0.15 * n, 0, 1)
    col = ramp([(0.0, "#4E5660"), (0.5, "#8C96A0"), (1.0, "#C8D0D8")], lit)
    col = col * (0.95 + 0.06 * np.sin(r * 140.0))[..., None]
    rim = r > 0.92
    col = np.where(rim[..., None], ramp([(0.0, "#2E343C"), (1.0, "#8E98A2")], np.clip(0.5 + 0.5 * (-X + Y) / 1.4, 0, 1)), col)
    for g0, g1 in ((0.58, 0.62), (0.19, 0.215)):
        col = np.where(((r > g0) & (r < g1))[..., None], col * 0.45, col)
    for k in range(8):
        ang = math.tau * k / 8 + math.pi / 8
        u = X * math.cos(ang) + Y * math.sin(ang)
        v = -X * math.sin(ang) + Y * math.cos(ang)
        slot = (u > 0.66) & (u < 0.82) & (np.abs(v) < 0.045)
        col = np.where(slot[..., None], col * 0.4, col)
        col = np.where((slot & (v > 0.025))[..., None], hx("#D8DEE4"), col)
    for k in range(20):
        ang = math.tau * k / 20
        cx, cy = 0.86 * math.cos(ang), 0.86 * math.sin(ang)
        d = np.hypot(X - cx, Y - cy)
        col = np.where((d < 0.038)[..., None], ramp([(0, "#5A626C"), (1, "#E2E8EE")], np.clip(0.5 + ((cx - X) + (Y - cy)) * 12, 0, 1)), col)
    col = np.where((r < 0.19)[..., None], ramp([(0, "#9AA4AE"), (1, "#E8EEF2")], lit), col)
    return col


def paint_gems3(w, h, rng, pyr):
    """Four cut gems (t quarters, bottom up): ruby, emerald, sapphire, amethyst, each with light and dark facets and a
    white glint, for studs on the gem plinth and a goblet."""
    S, T = grid(w, h)
    col = np.zeros((h, w, 3))
    for i, c in enumerate(("#B8142A", "#18904A", "#1E4CB8", "#7E34AE")):
        v = T * 4 - i
        band = (v >= 0) & (v < 1)
        fs = ((S * 3 + v * 2) % 1.0 > 0.5).astype(float) * 0.25 + ((S * 2 - v * 3) % 1.0 > 0.5).astype(float) * 0.2
        g = hx(c) * (0.6 + fs + 0.15 * (1 - np.abs(v - 0.5) * 2))[..., None]
        glint = np.exp(-(((S - 0.3) / 0.12) ** 2 + ((v - 0.7) / 0.1) ** 2))
        g = blend(g, hx("#FFFFFF"), np.clip(glint, 0, 1) * 0.8)
        col = np.where(band[..., None], g, col)
    return np.clip(col, 0, 1)


PAINTERS.update({
    "painting_hills": paint_painting_hills, "painting_peaks": paint_painting_peaks, "painting_ship": paint_painting_ship,
    "painting_portrait": paint_painting_portrait, "rug3": paint_rug3, "runner3": paint_runner3, "globe3": paint_globe3,
    "mirror3": paint_mirror3, "goods3": paint_goods3, "coins3": paint_coins3, "vault3": paint_vault3, "gems3": paint_gems3,
})


def paint_atlas(cells=None, gutter=GUTTER):
    atlas = np.ones((ATLAS_PX, ATLAS_PX, 3)) * hx("#6B5A48")
    for name, (x, y, w, h) in (cells or CELLS).items():
        rng, pyr = seeded("cell:" + name)
        cell = np.clip(PAINTERS[name](w, h, rng, pyr), 0.0, 1.0)
        yb = ATLAS_PX - (y + h)
        # Gutter: repeat the edge pixels outward so lower mips never pick up a neighbour.
        rows = np.clip(np.arange(-gutter, h + gutter), 0, h - 1)
        colsx = np.clip(np.arange(-gutter, w + gutter), 0, w - 1)
        pad = cell[np.ix_(rows, colsx)]
        atlas[yb - gutter : yb + h + gutter, x - gutter : x + w + gutter] = pad
    return atlas


def save_atlas(atlas, path=ATLAS_PATH):
    h, w = atlas.shape[:2]
    rgba = np.concatenate([atlas, np.ones((h, w, 1))], axis=-1).astype(np.float32)
    img = bpy.data.images.new("WorldAtlasWrite", w, h, alpha=True, float_buffer=False)
    img.alpha_mode = "STRAIGHT"
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(rgba.reshape(-1))
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)
    return hashlib.sha1((atlas * 255).round().astype(np.uint8).tobytes()).hexdigest()


# ─── Mesh builder ────────────────────────────────────────────────────────────


class MeshB:
    """One object under construction: authored-space vertices, faces, and a UV per face corner."""

    def __init__(self, key, role="main"):
        self.key = key
        self.role = role
        self.v = []
        self.f = []
        self.uv = []
        self.normal_fn = None  # optional f(position, smooth normal) -> shading normal
        self.neon = False
        self.neon_colour = PANE_COLOUR
        self.boxes = []  # collision boxes, authored axes: ((centre), (size))
        self.points = {}  # attachments, authored axes: name -> position
        self.light = None  # suggested PointLight on a glowing mesh
        self.shadow = None  # None: decided by size
        self.main = False
        self.atlases = set()  # the sheets its UVs came from (1 to 5); a mesh may use one
        self.part = None  # the MeshPart's name in its model when it is not the key (batch 20: Body, Lid, Lock, Crest, Spill_Pane)
        self.pivot_self = False  # file the MeshPart with PivotOffset identity (its pivot on its own centre: the Gem's Crest)
        self.box_names = []  # names for self.boxes, by index (default Collision_<n>)

    def vert(self, p):
        self.v.append(Vector(p))
        return len(self.v) - 1

    def face(self, idx, uvs):
        self.f.append(tuple(idx))
        self.uv.append(tuple(uvs))
        for c in uvs:
            sheet_no = getattr(c, "atlas", 0)
            if sheet_no:
                self.atlases.add(sheet_no)

    @property
    def atlas(self):
        return 5 if 5 in self.atlases else (4 if 4 in self.atlases else (3 if 3 in self.atlases else (2 if 2 in self.atlases else 1)))

    @property
    def tris(self):
        return sum(len(f) - 2 for f in self.f)


def vertex_normals(mb):
    """Area-and-angle weighted smooth normals, so a big flat face stays flat and its bevel takes the curve."""
    acc = [Vector((0.0, 0.0, 0.0)) for _ in mb.v]
    for f in mb.f:
        n = Vector((0.0, 0.0, 0.0))
        p0 = mb.v[f[0]]
        for i in range(1, len(f) - 1):
            n += (mb.v[f[i]] - p0).cross(mb.v[f[i + 1]] - p0)
        m = len(f)
        for i in range(m):
            a = mb.v[f[i - 1]] - mb.v[f[i]]
            b = mb.v[f[(i + 1) % m]] - mb.v[f[i]]
            if a.length > 1e-7 and b.length > 1e-7:
                acc[f[i]] += n * a.angle(b)
    out = []
    for i, a in enumerate(acc):
        n = a.normalized() if a.length > 1e-9 else Vector((0.0, 0.0, 1.0))
        if mb.normal_fn:
            n = mb.normal_fn(mb.v[i], n)
        out.append(n)
    return out


def weld_normals(mb, eps=1e-4):
    """Normals as Roblox shades an imported mesh (Import 3D tests, 2026-11-05 and T64): every vertex at the same
    position (within eps) is merged, and takes the average of the unit normals of every face touching that position,
    each weighted by the face's angle there. For stills that must show what Roblox will show (town-fix-ceiling)."""
    from mathutils import kdtree

    n = len(mb.v)
    tree = kdtree.KDTree(n)
    for i, p in enumerate(mb.v):
        tree.insert(p, i)
    tree.balance()
    parent = list(range(n))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for i, p in enumerate(mb.v):
        for _co, j, _dist in tree.find_range(p, eps):
            ra, rb = find(i), find(j)
            if ra != rb:
                parent[ra] = rb
    acc = {}
    for f in mb.f:
        p0 = mb.v[f[0]]
        fn = Vector((0.0, 0.0, 0.0))
        for i in range(1, len(f) - 1):
            fn += (mb.v[f[i]] - p0).cross(mb.v[f[i + 1]] - p0)
        if fn.length < 1e-12:
            continue
        fn.normalize()
        m = len(f)
        for i in range(m):
            a = mb.v[f[i - 1]] - mb.v[f[i]]
            b = mb.v[f[(i + 1) % m]] - mb.v[f[i]]
            if a.length > 1e-7 and b.length > 1e-7:
                r = find(f[i])
                acc[r] = acc.get(r, Vector((0.0, 0.0, 0.0))) + fn * a.angle(b)
    out = []
    for i in range(n):
        a = acc.get(find(i))
        out.append(a.normalized() if a is not None and a.length > 1e-9 else Vector((0.0, 0.0, 1.0)))
    return out


def member_u(rng_py, length, studs_per_cell):
    span = min(length / studs_per_cell, 1.0)
    return rng_py.uniform(0.0, 1.0 - span), span


def frame_of(d, up):
    """R, U for a member running along d: R x U = d."""
    up = Vector(up)
    u = up - d * up.dot(d)
    if u.length < 1e-4:
        u = Vector((0, 1, 0)) - d * d.y
    u.normalize()
    return u.cross(d).normalized(), u


SUPPORT = 0.05  # studs: how close a support loop runs to a hard edge


def beam(mb, pyr, a, b, w, h, up=(0, 0, 1), bevel=0.14, cell="timber", caps=(False, False), sections=1, taper=1.0, u0=None, studs_per_cell=16.0, cap_cell="endgrain", support=True):
    """A bevelled timber on the trim sheet. Roblox welds coincident vertices and averages their normals (import test,
    2026-11-05), so a flat face that shares its corners with a bevel shades like a pillow. support adds a loop just
    inside each face edge: the averaging bends only that strip, and the face stays flat. bevel = 0 makes a cheap
    four-sided member that is meant to look rounded."""
    a, b = Vector(a), Vector(b)
    length = (b - a).length
    d = (b - a).normalized()
    R, U = frame_of(d, up)
    hw, hh = w / 2.0, h / 2.0
    if bevel > 0:
        be = min(bevel, hw * 0.8, hh * 0.8)
        corners = [(hw, -hh + be), (hw, hh - be), (hw - be, hh), (-hw + be, hh), (-hw, hh - be), (-hw, -hh + be), (-hw + be, -hh), (hw - be, -hh)]
        rows8 = [t / float(TRIM[-1]) for t in TRIM]
        prof, rows = [], []
        for k in range(8):
            p0, p1 = Vector(corners[k]), Vector(corners[(k + 1) % 8])
            prof.append(tuple(p0))
            rows.append(rows8[k])
            if support and k % 2 == 0:  # faces are the even segments; bevels the odd ones
                seg = (p1 - p0).length
                e = min(SUPPORT, 0.2 * seg)
                f = e / seg
                for g in (f, 1.0 - f):
                    prof.append(tuple(p0.lerp(p1, g)))
                    rows.append(rows8[k] + (rows8[k + 1] - rows8[k]) * g)
        rows.append(1.0)
        cap_prof = corners
    else:
        prof = [(hw, -hh), (hw, hh), (-hw, hh), (-hw, -hh)]
        rows = [0.0, 0.25, 0.5, 0.75, 1.0]
        cap_prof = prof
    n = len(prof)
    if u0 is None:
        u0, span = member_u(pyr, length, studs_per_cell)
    else:
        span = min(length / studs_per_cell, 1.0 - u0)
    rings = []
    for i in range(sections + 1):
        f = i / float(sections)
        sc = 1.0 + (taper - 1.0) * f
        c = a + (b - a) * f
        rings.append([mb.vert(c + R * (x * sc) + U * (y * sc)) for x, y in prof])
    for i in range(sections):
        ua, ub = u0 + span * i / sections, u0 + span * (i + 1) / sections
        for k in range(n):
            k2 = (k + 1) % n
            mb.face(
                (rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]),
                (uv(cell, ua, rows[k]), uv(cell, ua, rows[k + 1]), uv(cell, ub, rows[k + 1]), uv(cell, ub, rows[k])),
            )
    for end, on in enumerate(caps):
        if not on:
            continue
        f = float(end)
        sc = 1.0 + (taper - 1.0) * f
        c = a + (b - a) * f
        m = max(hw, hh)
        pts = [c + R * (x * sc) + U * (y * sc) for x, y in cap_prof]
        inner = [c + R * (x * sc * (1 - SUPPORT / m)) + U * (y * sc * (1 - SUPPORT / m)) for x, y in cap_prof]
        cuv = [uv(cap_cell, 0.5 + 0.46 * x / m, 0.5 + 0.46 * y / m) for x, y in cap_prof]
        iuv = [uv(cap_cell, 0.5 + 0.44 * x / m, 0.5 + 0.44 * y / m) for x, y in cap_prof]
        outer_ids = [mb.vert(p) for p in pts]
        k_n = len(cap_prof)
        order = list(reversed(range(k_n))) if end == 0 else list(range(k_n))
        if not support or bevel <= 0:
            mb.face([outer_ids[k] for k in order], [cuv[k] for k in order])
            continue
        inner_ids = [mb.vert(p) for p in inner]
        mb.face([inner_ids[k] for k in order], [iuv[k] for k in order])
        for j in range(k_n):
            k, k2 = order[j], order[(j + 1) % k_n]
            mb.face((outer_ids[k], outer_ids[k2], inner_ids[k2], inner_ids[k]), (cuv[k], cuv[k2], iuv[k2], iuv[k]))


def quad_flat(mb, p0, p1, p2, p3, cell, s0=0.0, t0=0.0, s1=1.0, t1=1.0, inset_by=SUPPORT):
    """A quad that stays flat in Roblox: a centre quad and a thin support strip round it, so a welded corner can only
    bend the strip. Counter-clockwise seen from the side it faces."""
    P = [Vector(p0), Vector(p1), Vector(p2), Vector(p3)]
    S = [(s0, t0), (s1, t0), (s1, t1), (s0, t1)]
    inner, iS = [], []
    for i in range(4):
        e1 = P[(i + 1) % 4] - P[i]
        e2 = P[i - 1] - P[i]
        d1, d2 = min(inset_by, e1.length * 0.2), min(inset_by, e2.length * 0.2)
        inner.append(P[i] + e1.normalized() * d1 + e2.normalized() * d2)
        fs, ft = d1 / e1.length, d2 / e2.length
        # in this quad's own s, t: corner i moves towards its neighbours
        ds = (S[(i + 1) % 4][0] - S[i][0]) * fs + (S[i - 1][0] - S[i][0]) * ft
        dt = (S[(i + 1) % 4][1] - S[i][1]) * fs + (S[i - 1][1] - S[i][1]) * ft
        iS.append((S[i][0] + ds, S[i][1] + dt))
    o = [mb.vert(p) for p in P]
    n = [mb.vert(p) for p in inner]
    mb.face(n, [uv(cell, *q) for q in iS])
    for i in range(4):
        j = (i + 1) % 4
        mb.face((o[i], o[j], n[j], n[i]), (uv(cell, *S[i]), uv(cell, *S[j]), uv(cell, *iS[j]), uv(cell, *iS[i])))


def tube(mb, centres, radii, n=8, cell="bark", s_span=1.0, s0=0.0, t_range=(0.0, 1.0), up=(1, 0, 0), phase=0.0, cap_end=False, shape=None):
    """A smooth ring-to-ring tube. radii is a list; shape(theta, ring index) optionally scales a ring vertex."""
    centres = [Vector(c) for c in centres]
    rings = []
    R = None
    for i, c in enumerate(centres):
        t = (centres[min(i + 1, len(centres) - 1)] - centres[max(i - 1, 0)]).normalized()
        if R is None:
            R = Vector(up) - t * Vector(up).dot(t)
            if R.length < 1e-4:
                R = Vector((0, 1, 0)) - t * t.y
        else:
            R = R - t * R.dot(t)
        R.normalize()
        U = t.cross(R)
        ring = []
        for k in range(n):
            th = phase + math.tau * k / n
            r = radii[i] * (shape(th, i) if shape else 1.0)
            ring.append(mb.vert(c + R * (math.cos(th) * r) + U * (math.sin(th) * r)))
        rings.append(ring)
    ts = [t_range[0] + (t_range[1] - t_range[0]) * i / (len(centres) - 1) for i in range(len(centres))]
    for i in range(len(centres) - 1):
        for k in range(n):
            k2 = (k + 1) % n
            s1, s2 = s0 + s_span * k / n, s0 + s_span * (k + 1) / n
            mb.face(
                (rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]),
                (uv(cell, s1, ts[i]), uv(cell, s2, ts[i]), uv(cell, s2, ts[i + 1]), uv(cell, s1, ts[i + 1])),
            )
    if cap_end:
        mb.face(rings[-1], [uv(cell, s0 + s_span * (0.5 + 0.45 * math.cos(math.tau * k / n)), ts[-1]) for k in range(n)])


# ─── Leaf canopies ───────────────────────────────────────────────────────────

_GEO = {}


def geodesic(freq):
    """A unit geodesic sphere of 20 * freq * freq triangles, wound outward. Even triangles everywhere, so the budget
    goes to silhouette rather than to the poles."""
    if freq in _GEO:
        return _GEO[freq]
    t = (1 + 5**0.5) / 2
    vs = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
    base = [Vector(v).normalized() for v in vs]
    tris = [
        (0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
        (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1),
    ]
    verts, index, faces = [], {}, []

    def at(a, b, c, i, j):
        p = (a * (freq - i - j) + b * i + c * j).normalized()
        key = (round(p.x, 5), round(p.y, 5), round(p.z, 5))
        if key not in index:
            index[key] = len(verts)
            verts.append(p)
        return index[key]

    for ia, ib, ic in tris:
        a, b, c = base[ia], base[ib], base[ic]
        for i in range(freq):
            for j in range(freq - i):
                faces.append((at(a, b, c, i, j), at(a, b, c, i + 1, j), at(a, b, c, i, j + 1)))
                if i + j < freq - 1:
                    faces.append((at(a, b, c, i + 1, j), at(a, b, c, i + 1, j + 1), at(a, b, c, i, j + 1)))
    _GEO[freq] = (verts, faces)
    return _GEO[freq]


def fold(theta):
    """0..1..0 around a circle: a texture coordinate with no seam."""
    return abs(((theta / math.pi) % 2.0) - 1.0)


def lobed_canopy(mb, pyr, centre, lobes, freq=8, flat_under=0.3, soften=0.18, sharp=48.0, cell="leaf_orange", min_z=None, local_w=0.68):
    """One closed, smooth canopy shrink-wrapped over round leaf clusters (a soft union of spheres seen from the centre).
    Paint does the layering: each cluster is dark at its own base and gold on top, and the creases between clusters
    are painted darker, which is what an AO bake would give and Roblox cannot compute."""
    C = Vector(centre)
    L = [(Vector(c) - C, r) for c, r in lobes]
    tones = [pyr.uniform(-0.09, 0.09) for _ in L]  # some clusters riper than others, so each one reads on its own
    bv, bf = geodesic(freq)
    zb = min(c.z - r for c, r in L)
    zt = max(c.z + r for c, r in L)
    pos, tv = [], []
    for d in bv:
        hits = []
        for c, r in L:
            b = d.dot(c)
            disc = r * r - c.length_squared + b * b
            hits.append((b + math.sqrt(disc)) if disc > 0 else 0.05)
        order = sorted(range(len(hits)), key=lambda i: -hits[i])
        top, second = hits[order[0]], hits[order[1]]
        powers = [h**sharp for h in hits]
        total = sum(powers)
        rr = total ** (1.0 / sharp)
        if d.z < 0:
            rr *= 1.0 - flat_under * (-d.z)
        p = d * rr
        local = sum(w * ((p.z - (c.z - r * 0.8)) / (r * 1.8) + tone) for w, (c, r), tone in zip(powers, L, tones)) / total
        whole = (p.z - zb) / (zt - zb)
        crease = 1.0 - smooth(0.0, 1.1, top - second)
        t = local_w * local + (1.0 - local_w) * whole - 0.36 * float(crease)
        rho = math.hypot(p.x, p.y)
        pos.append(C + p)
        tv.append((min(max(t, 0.02), 1.0), math.atan2(p.y, p.x), rho))
    rho_max = max(q[2] for q in tv)
    ids = [mb.vert(p) for p in pos]
    s0 = pyr.uniform(0.0, 0.08)
    for a, b, c in bf:
        corners = [uv(cell, s0 + 0.9 * fold(tv[q][1]) * min(1.0, 0.25 + tv[q][2] / rho_max), tv[q][0]) for q in (a, b, c)]
        mb.face((ids[a], ids[b], ids[c]), corners)
    mid = C + Vector((0.0, 0.0, -0.6))

    def soften_normal(p, n):
        if min_z is not None and p.z < min_z:
            return n
        return (n * (1.0 - soften) + (p - mid).normalized() * soften).normalized()

    mb.normal_fn = soften_normal


# ─── More shapes ─────────────────────────────────────────────────────────────


def fix_winding(mb, start, centre):
    """Turn every face added since start to face away from centre (for closed, roughly round shapes)."""
    c = Vector(centre)
    for i in range(start, len(mb.f)):
        f = mb.f[i]
        p0 = mb.v[f[0]]
        n = Vector((0.0, 0.0, 0.0))
        for k in range(1, len(f) - 1):
            n += (mb.v[f[k]] - p0).cross(mb.v[f[k + 1]] - p0)
        mid = sum((mb.v[q] for q in f), Vector((0.0, 0.0, 0.0))) / len(f)
        if n.dot(mid - c) < 0:
            mb.f[i] = tuple(reversed(f))
            mb.uv[i] = tuple(reversed(mb.uv[i]))


def mirror_x(mb):
    """Mirror a mesh left to right (a Roblox part cannot be scaled negative, so a mirrored piece is its own mesh)."""
    for p in mb.v:
        p.x = -p.x
    mb.f = [tuple(reversed(f)) for f in mb.f]
    mb.uv = [tuple(reversed(u)) for u in mb.uv]


def quad(mb, p0, p1, p2, p3, cell, s0=0.0, t0=0.0, s1=1.0, t1=1.0):
    """A hard-edged quad, counter-clockwise seen from the side it faces, with its own corners."""
    ids = [mb.vert(p) for p in (p0, p1, p2, p3)]
    mb.face(ids, (uv(cell, s0, t0), uv(cell, s1, t0), uv(cell, s1, t1), uv(cell, s0, t1)))


def voxels(mb, blocks, size, offset=(0.0, 0.0, 0.0)):
    quad = quad_flat
    """Blocks as in the voxel game: hard-edged cubes, a whole pixel-art cell on each face. Faces two blocks share are
    dropped, and so is the bottom of the ground row. blocks = {(i, j, k): (side cell, top cell)}."""
    ox, oy, oz = offset
    for (i, j, k), (side, top) in sorted(blocks.items()):
        x0, y0, z0 = ox + i * size, oy + j * size, oz + k * size
        x1, y1, z1 = x0 + size, y0 + size, z0 + size
        if (i, j - 1, k) not in blocks:
            quad(mb, (x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1), side)
        if (i, j + 1, k) not in blocks:
            quad(mb, (x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1), side)
        if (i + 1, j, k) not in blocks:
            quad(mb, (x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1), side)
        if (i - 1, j, k) not in blocks:
            quad(mb, (x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1), side)
        if (i, j, k + 1) not in blocks:
            quad(mb, (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1), top)
        if (i, j, k - 1) not in blocks and k > 0:
            quad(mb, (x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0), top)


BACK_GAP = 0.03  # studs between the two sides of a cloth or a blade: apart, so Roblox cannot weld them


def sheet(mb, pts, uvs, cell):
    """Cloth: a grid of points (rows of columns) drawn on both sides, each side with its own vertices. The front is the
    side the rows-then-columns order winds counter-clockwise on."""
    P = [[Vector(p) for p in row] for row in pts]
    R, C = len(P), len(P[0])

    def normal(i, j):
        du = P[i][min(j + 1, C - 1)] - P[i][max(j - 1, 0)]
        dv = P[min(i + 1, R - 1)][j] - P[max(i - 1, 0)][j]
        n = du.cross(dv)
        return n.normalized() if n.length > 1e-9 else Vector((0.0, 0.0, 1.0))

    for side in (0, 1):
        ids = [[mb.vert(P[i][j] - (normal(i, j) * BACK_GAP if side else Vector())) for j in range(C)] for i in range(R)]
        for i in range(len(pts) - 1):
            for j in range(len(pts[0]) - 1):
                q = ((i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j))
                if side:
                    q = tuple(reversed(q))
                mb.face([ids[r][c] for r, c in q], [uv(cell, *uvs[r][c]) for r, c in q])


def blade(mb, base, lean, height, width, s, cell="grass"):
    """A tapered grass blade, both sides: a quad and a tip."""
    b, l = Vector(base), Vector(lean)
    side = Vector((-l.y, l.x, 0.0))
    side = side.normalized() if side.length > 1e-6 else Vector((1.0, 0.0, 0.0))
    mid = b + Vector((0.0, 0.0, height * 0.55)) + l * (height * 0.25)
    tip = b + Vector((0.0, 0.0, height)) + l * (height * 0.7)
    pts = [b - side * (width / 2), b + side * (width / 2), mid + side * (width * 0.35), mid - side * (width * 0.35), tip]
    uvs = [(s, 0.02), (s + 0.05, 0.02), (s + 0.045, 0.55), (s + 0.005, 0.55), (s + 0.025, 0.98)]
    fn = (pts[1] - pts[0]).cross(pts[4] - pts[0])
    fn = fn.normalized() if fn.length > 1e-9 else Vector((0.0, 1.0, 0.0))
    for back in (False, True):
        ids = [mb.vert(p - fn * BACK_GAP if back else p) for p in pts]
        U = [uv(cell, *q) for q in uvs]
        faces = [((0, 1, 2, 3)), ((3, 2, 4))]
        for f in faces:
            f = tuple(reversed(f)) if back else f
            mb.face([ids[i] for i in f], [U[i] for i in f])


def ribbed(mb, pyr, centre, R, H, ribs=8, per_rib=2, rings=6, depth=0.13, cell="pumpkin"):
    """A ribbed, slightly squat ball (a pumpkin) with sunken poles. Each rib maps the cell's width once."""
    start = len(mb.f)
    c = Vector(centre)
    n = ribs * per_rib
    rows = []
    for i in range(1, rings):
        phi = math.pi * i / rings
        row = []
        for k in range(n):
            th = math.tau * k / n
            bulge = math.sin(math.pi * (k % per_rib) / per_rib)
            r = R * math.sin(phi) * (1.0 - depth * (1.0 - bulge))
            z = (H / 2) * math.cos(phi) * (0.92 if i in (1, rings - 1) else 1.0)
            row.append(mb.vert(c + Vector((math.cos(th) * r, math.sin(th) * r, z))))
        rows.append(row)
    top = mb.vert(c + Vector((0.0, 0.0, H * 0.36)))
    bot = mb.vert(c + Vector((0.0, 0.0, -H * 0.42)))
    zmin, zmax = c.z - H / 2, c.z + H / 2

    def cuv(vid, k, k_rib):
        s = (k - k_rib) / float(per_rib)
        return uv(cell, s, (mb.v[vid].z - zmin) / (zmax - zmin))

    for i in range(len(rows) - 1):
        for k in range(n):
            k_rib = (k // per_rib) * per_rib
            k2 = k + 1
            a, b2, cc, d = rows[i + 1][k], rows[i + 1][k2 % n], rows[i][k2 % n], rows[i][k]
            mb.face((a, b2, cc, d), (cuv(a, k, k_rib), cuv(b2, k2, k_rib), cuv(cc, k2, k_rib), cuv(d, k, k_rib)))
    for k in range(n):
        k_rib = (k // per_rib) * per_rib
        k2 = k + 1
        mb.face((top, rows[0][k], rows[0][k2 % n]), (uv(cell, 0.5, 0.98), cuv(rows[0][k], k, k_rib), cuv(rows[0][k2 % n], k2, k_rib)))
        mb.face((bot, rows[-1][k2 % n], rows[-1][k]), (uv(cell, 0.5, 0.02), cuv(rows[-1][k2 % n], k2, k_rib), cuv(rows[-1][k], k, k_rib)))
    fix_winding(mb, start, c)
    return top


def rock(mb, pyr, size, freq=2, cell="rock", flat=0.2, sink=0.2, offset=(0.0, 0.0, 0.0), keep_below=True):
    """A lumpy, softly rounded stone, flattened where it meets the ground and sunk a little into it."""
    start = len(mb.f)
    bv, bf = geodesic(freq)
    ph = [pyr.uniform(0, 6.3) for _ in range(4)]
    pts = []
    for d in bv:
        n = 1.0 + 0.17 * math.sin(2.3 * d.x + ph[0]) * math.cos(1.9 * d.y + ph[1]) + 0.12 * math.sin(3.7 * d.z + 2.2 * d.x + ph[2]) + 0.06 * math.sin(5.1 * d.y + ph[3])
        p = Vector((d.x * size[0] / 2 * n, d.y * size[1] / 2 * n, d.z * size[2] / 2 * n))
        floor = -size[2] * flat
        if p.z < floor:
            p.z = floor + (p.z - floor) * 0.15
        pts.append(p)
    zmin = min(p.z for p in pts)
    zmax = max(p.z for p in pts)
    lift = Vector((offset[0], offset[1], offset[2] - zmin - sink))
    ids = [mb.vert(p + lift) for p in pts]
    s0 = pyr.uniform(0.0, 0.05)
    for tri in bf:
        if not keep_below and all(pts[q].z < 0.0 for q in tri):
            continue
        mb.face([ids[q] for q in tri], [uv(cell, s0 + 0.9 * fold(math.atan2(pts[q].y, pts[q].x)), (pts[q].z - zmin) / (zmax - zmin)) for q in tri])
    fix_winding(mb, start, Vector((offset[0], offset[1], offset[2] + (zmax - zmin) / 2 - sink)))


class Puff:
    """A leaf cluster: an ellipsoid flatter underneath than on top, with a lumpy surface."""

    def __init__(self, c, r, rz_up, rz_down, ph, core=False):
        self.c, self.r, self.up, self.down, self.ph, self.core = Vector(c), r, rz_up, rz_down, ph, core

    def point(self, d):
        lump = 1.0 + 0.08 * math.sin(3.1 * d.x + self.ph) * math.cos(2.7 * d.y + self.ph * 1.3) + 0.055 * math.sin(4.3 * d.z + 2.1 * d.x + self.ph * 0.7)
        rz = self.up if d.z >= 0 else self.down
        return self.c + Vector((d.x * self.r, d.y * self.r, d.z * rz)) * lump

    def inside(self, p, margin):
        q = p - self.c
        rz = self.up if q.z >= 0 else self.down
        return (q.x / self.r) ** 2 + (q.y / self.r) ** 2 + (q.z / rz) ** 2 < margin * margin


def cluster_canopy(mb, pyr, puffs, core, cell, freq=3, lean=0.15, core_band=None, set_normals=True):
    """Separate, overlapping leaf clusters over a dark core, all one mesh. Faces inside another cluster or the core are
    dropped. Each cluster is painted dark at its own base and bright on top, and lower clusters sit a little darker.
    core_band (t0, t1): paint the core as shaded leaves in that band of the cell instead of one dark texel (T40: on the
    small yellow tree the flat core read as a brown patch). set_normals False leaves mb.normal_fn alone."""
    zb = min(p.c.z - p.down for p in puffs)
    zt = max(p.c.z + p.up for p in puffs)
    centre = Vector((0.0, 0.0, zb + 0.45 * (zt - zb)))
    for p in puffs + [core]:
        bv, bf = geodesic(2 if p.core else freq)
        pts = [p.point(d) for d in bv]
        others = puffs if p.core else [o for o in puffs + [core] if o is not p]
        keep = []
        for tri in bf:
            if p.core:
                hidden = all(any(o.inside(pts[q], 1.0) for o in puffs) for q in tri)
            else:
                hidden = any(all(o.inside(pts[q], 0.97) for q in tri) for o in others)
            if not hidden:
                keep.append(tri)
        used = {}
        for tri in keep:
            for q in tri:
                if q not in used:
                    used[q] = mb.vert(pts[q])
        s0 = pyr.uniform(0.0, 0.06)
        tier = 0.2 * ((p.c.z - zb) / (zt - zb) - 0.5)
        pc = getattr(p, "cell", None) or cell  # a cluster may carry its own leaf cell (Tree_Large_Green's autumn accents)
        for tri in keep:
            corners = []
            for q in tri:
                w = pts[q]
                if p.core and core_band is None:
                    corners.append(uv(pc, 0.5, 0.1))
                    continue
                if p.core:
                    local = (w.z - (p.c.z - p.down)) / (p.up + p.down)
                    s = s0 + 0.9 * fold(math.atan2(w.y - p.c.y, w.x - p.c.x))
                    corners.append(uv(pc, s, core_band[0] + (core_band[1] - core_band[0]) * local))
                    continue
                local = (w.z - (p.c.z - p.down)) / (p.up + p.down)
                rho = math.hypot(w.x - p.c.x, w.y - p.c.y)
                s = s0 + 0.9 * fold(math.atan2(w.y - p.c.y, w.x - p.c.x)) * min(1.0, 0.3 + rho / p.r)
                corners.append(uv(pc, s, 0.05 + 0.86 * local + tier))
            mb.face([used[q] for q in tri], corners)

    def lean_out(pos, n):
        return (n * (1.0 - lean) + (pos - centre).normalized() * lean).normalized()

    if set_normals:
        mb.normal_fn = lean_out
    return centre


# ─── Lettering ───────────────────────────────────────────────────────────────


def rounded(points, scale=1.0):
    """A polygon from (x, y, corner radius) rows on an 8-stud cap height, scaled: each corner is a small Bezier arc.
    Our own outlines, no font file. A corner that would be under 0.2 studs stays sharp."""
    out = []
    n = len(points)
    for i in range(n):
        px, py, _ = points[i - 1]
        cx, cy, r = points[i]
        nx, ny, _ = points[(i + 1) % n]
        c = Vector((cx, cy)) * scale
        a, b = Vector((px, py)) * scale - c, Vector((nx, ny)) * scale - c
        rs = r * scale
        if rs < 0.2:
            out.append(c)
            continue
        ra, rb = min(rs, a.length * 0.45), min(rs, b.length * 0.45)
        t1, t2 = c + a.normalized() * ra, c + b.normalized() * rb
        segs = 1 if rs < 0.34 else (2 if rs < 0.9 else 3)
        for k in range(segs + 1):
            f = k / float(segs)
            out.append(t1 * (1 - f) ** 2 + c * 2 * f * (1 - f) + t2 * f * f)
    return out


def signed_area(pts):
    return sum(pts[i - 1].x * pts[i].y - pts[i].x * pts[i - 1].y for i in range(len(pts))) / 2.0


def inset(pts, d):
    """Move a polygon's outline d into the material: outer outlines run counter-clockwise, holes clockwise."""
    out = []
    n = len(pts)
    for i in range(n):
        e1 = (pts[i] - pts[i - 1]).normalized()
        e2 = (pts[(i + 1) % n] - pts[i]).normalized()
        n1, n2 = Vector((-e1.y, e1.x)), Vector((-e2.y, e2.x))
        m = (n1 + n2)
        m = m.normalized() if m.length > 1e-6 else n1
        out.append(pts[i] + m * (d / max(m.dot(n1), 0.5)))
    return out


# Outlines on an 8-stud cap height: heavy stems, small flared feet, fat bowls. Rows are x, y, corner radius.
FOOT_L = [(-0.25, 7.28, 0.28), (0.35, 7.0, 0.4), (0.35, 1.0, 0.4), (-0.25, 0.72, 0.28)]
LETTERS = {
    "P": {
        "outer": [(-0.25, 0, 0.3), (3.65, 0, 0.3), (3.65, 0.72, 0.28), (3.05, 1.0, 0.4), (3.05, 2.7, 0.3), (6.55, 2.7, 2.5), (6.55, 8, 2.5), (-0.25, 8, 0.3)] + FOOT_L,
        "holes": [[(3.05, 4.4, 0.12), (4.05, 4.4, 0.75), (4.05, 6.3, 0.75), (3.05, 6.3, 0.12)]],
    },
    "L": {
        "outer": [(-0.25, 0, 0.3), (5.65, 0, 0.35), (6.0, 3.0, 0.35), (5.25, 3.0, 0.28), (4.6, 2.2, 0.8), (3.05, 2.2, 0.35), (3.05, 7.0, 0.4), (3.65, 7.28, 0.28), (3.65, 8, 0.3), (-0.25, 8, 0.3)] + FOOT_L,
        "holes": [],
    },
    "A": {
        "outer": [
            (-0.25, 0, 0.3), (2.85, 0, 0.3), (2.85, 0.72, 0.28), (2.4, 1.0, 0.25), (2.7, 2.0, 0.25), (5.2, 2.0, 0.25), (5.5, 1.0, 0.25), (5.05, 0.72, 0.28),
            (5.05, 0, 0.3), (8.15, 0, 0.3), (8.15, 0.72, 0.28), (7.55, 1.0, 0.36), (5.1, 8, 0.45), (2.8, 8, 0.45), (0.35, 1.0, 0.36), (-0.25, 0.72, 0.28),
        ],
        "holes": [[(3.25, 3.4, 0.25), (4.65, 3.4, 0.25), (3.95, 5.75, 0.3)]],
    },
    "Y": {
        "outer": [
            (2.25, 0, 0.3), (5.35, 0, 0.3), (5.35, 0.72, 0.28), (4.85, 1.0, 0.36), (4.85, 3.2, 0.36), (7.2, 7.0, 0.36), (7.8, 7.28, 0.28), (7.8, 8, 0.3),
            (4.75, 8, 0.3), (4.75, 7.28, 0.28), (5.05, 7.0, 0.28), (3.8, 4.95, 0.3), (2.55, 7.0, 0.28), (2.85, 7.28, 0.28), (2.85, 8, 0.3), (-0.2, 8, 0.3),
            (-0.2, 7.28, 0.28), (0.4, 7.0, 0.36), (2.75, 3.2, 0.36), (2.75, 1.0, 0.36), (2.25, 0.72, 0.28),
        ],
        "holes": [],
    },
    "O": {
        "outer": [(0.0, 0.0, 3.1), (6.6, 0.0, 3.1), (6.6, 8.0, 3.1), (0.0, 8.0, 3.1)],
        "holes": [[(2.55, 2.35, 1.25), (4.05, 2.35, 1.25), (4.05, 5.65, 1.25), (2.55, 5.65, 1.25)]],
    },
    "C": {
        "outer": [
            (0.0, 0.0, 3.1), (6.6, 0.0, 2.6), (6.8, 2.9, 0.25), (4.35, 2.9, 0.35), (4.2, 2.35, 0.9), (2.6, 2.35, 1.2), (2.6, 5.65, 1.2), (4.2, 5.65, 0.9),
            (4.35, 5.1, 0.35), (6.8, 5.1, 0.25), (6.6, 8.0, 2.6), (0.0, 8.0, 3.1),
        ],
        "holes": [],
    },
    "K": {
        "outer": [
            (-0.25, 0, 0.3), (3.6, 0, 0.3), (3.6, 0.72, 0.28), (3.05, 1.0, 0.35), (3.05, 3.1, 0.25), (5.0, 1.0, 0.3), (4.6, 0.72, 0.25), (4.6, 0, 0.3),
            (7.7, 0, 0.3), (7.7, 0.72, 0.28), (7.15, 1.0, 0.3), (4.35, 4.45, 0.3), (6.75, 7.0, 0.3), (7.3, 7.28, 0.28), (7.3, 8, 0.3), (4.3, 8, 0.3),
            (4.3, 7.28, 0.28), (4.75, 7.0, 0.3), (3.05, 5.15, 0.25), (3.05, 7.0, 0.35), (3.65, 7.28, 0.28), (3.65, 8, 0.3), (-0.25, 8, 0.3),
        ] + FOOT_L,
        "holes": [],
    },
    "E": {
        "outer": [
            (-0.25, 0, 0.3), (6.0, 0, 0.35), (6.3, 2.8, 0.3), (5.6, 2.8, 0.25), (5.0, 2.1, 0.7), (3.05, 2.1, 0.3), (3.05, 3.45, 0.2), (4.9, 3.45, 0.25),
            (4.9, 4.75, 0.25), (3.05, 4.75, 0.2), (3.05, 5.9, 0.3), (4.95, 5.9, 0.7), (5.55, 5.25, 0.25), (6.2, 5.25, 0.3), (6.0, 8, 0.35), (-0.25, 8, 0.3),
        ] + FOOT_L,
        "holes": [],
    },
    "R": {
        "outer": [
            (-0.25, 0, 0.3), (3.65, 0, 0.3), (3.65, 0.72, 0.28), (3.05, 1.0, 0.4), (3.05, 3.2, 0.3), (3.9, 3.2, 0.3), (5.3, 1.0, 0.3), (4.85, 0.72, 0.28),
            (4.85, 0, 0.3), (7.6, 0, 0.3), (7.6, 0.72, 0.28), (7.1, 1.0, 0.3), (5.95, 3.3, 0.4), (6.75, 4.0, 1.2), (6.75, 8, 2.4), (-0.25, 8, 0.3),
        ] + FOOT_L,
        "holes": [[(3.05, 4.6, 0.12), (4.1, 4.6, 0.7), (4.1, 6.35, 0.7), (3.05, 6.35, 0.12)]],
    },
}


# Phase two letters, same lettering: heavy stems, small flared feet, fat bowls. The S keeps the E's thin middle stroke so
# its two counters stay open at small sizes; the T's arms end in the E's little drops.
LETTERS.update({
    "I": {
        "outer": [(-0.25, 0, 0.3), (3.65, 0, 0.3), (3.65, 0.72, 0.28), (3.05, 1.0, 0.4), (3.05, 7.0, 0.4), (3.65, 7.28, 0.28), (3.65, 8, 0.3), (-0.25, 8, 0.3)] + FOOT_L,
        "holes": [],
    },
    "H": {
        "outer": [
            (-0.25, 0, 0.3), (3.65, 0, 0.3), (3.65, 0.72, 0.28), (3.05, 1.0, 0.4), (3.05, 3.3, 0.25), (4.75, 3.3, 0.25), (4.75, 1.0, 0.4), (4.15, 0.72, 0.28),
            (4.15, 0, 0.3), (8.05, 0, 0.3), (8.05, 0.72, 0.28), (7.45, 1.0, 0.4), (7.45, 7.0, 0.4), (8.05, 7.28, 0.28), (8.05, 8, 0.3), (4.15, 8, 0.3),
            (4.15, 7.28, 0.28), (4.75, 7.0, 0.4), (4.75, 4.75, 0.25), (3.05, 4.75, 0.25), (3.05, 7.0, 0.4), (3.65, 7.28, 0.28), (3.65, 8, 0.3), (-0.25, 8, 0.3),
        ] + FOOT_L,
        "holes": [],
    },
    "N": {
        "outer": [
            (-0.25, 0, 0.3), (3.3, 0, 0.3), (3.3, 0.72, 0.28), (2.75, 1.0, 0.35), (2.75, 3.6, 0.2), (5.15, 0, 0.3), (7.45, 0, 0.3), (7.45, 7.0, 0.4),
            (8.05, 7.28, 0.28), (8.05, 8, 0.3), (4.15, 8, 0.3), (4.15, 7.28, 0.28), (4.75, 7.0, 0.35), (4.75, 4.4, 0.2), (2.35, 8, 0.3), (-0.25, 8, 0.3),
        ] + FOOT_L,
        "holes": [],
    },
    "D": {
        "outer": [(-0.25, 0, 0.3), (7.0, 0, 3.4), (7.0, 8, 3.4), (-0.25, 8, 0.3)] + FOOT_L,
        "holes": [[(3.05, 2.35, 0.12), (4.3, 2.35, 1.2), (4.3, 5.65, 1.2), (3.05, 5.65, 0.12)]],
    },
    "U": {
        "outer": [
            (0.35, 0, 3.0), (7.45, 0, 3.0), (7.45, 7.0, 0.4), (8.05, 7.28, 0.28), (8.05, 8, 0.3), (4.15, 8, 0.3), (4.15, 7.28, 0.28), (4.75, 7.0, 0.4),
            (4.75, 2.9, 0.9), (3.05, 2.9, 0.9), (3.05, 7.0, 0.4), (3.65, 7.28, 0.28), (3.65, 8, 0.3), (-0.25, 8, 0.3), (-0.25, 7.28, 0.28), (0.35, 7.0, 0.4),
        ],
        "holes": [],
    },
    "G": {
        "outer": [
            (0.0, 0.0, 3.1), (6.7, 0.0, 1.6), (6.9, 4.5, 0.25), (3.7, 4.5, 0.25), (3.7, 3.4, 0.2), (4.3, 3.4, 0.2), (4.3, 2.35, 0.9), (2.6, 2.35, 1.2),
            (2.6, 5.65, 1.2), (4.2, 5.65, 0.9), (4.35, 5.2, 0.35), (6.8, 5.2, 0.25), (6.6, 8.0, 2.6), (0.0, 8.0, 3.1),
        ],
        "holes": [],
    },
    "S": {
        "outer": [
            (0.0, 0.0, 0.6), (6.8, 0.0, 2.2), (6.8, 4.65, 1.9), (2.6, 4.65, 0.35), (2.6, 5.85, 0.35), (4.4, 5.85, 0.2), (4.4, 5.3, 0.25), (6.7, 5.3, 0.25),
            (6.7, 8.0, 0.6), (0.0, 8.0, 2.2), (0.0, 3.35, 1.9), (4.2, 3.35, 0.35), (4.2, 2.15, 0.35), (2.4, 2.15, 0.2), (2.4, 2.7, 0.25), (0.0, 2.7, 0.25),
        ],
        "holes": [],
    },
    "T": {
        "outer": [
            (2.25, 0, 0.3), (5.35, 0, 0.3), (5.35, 0.72, 0.28), (4.85, 1.0, 0.36), (4.85, 5.9, 0.3), (6.55, 5.9, 0.7), (7.15, 5.25, 0.25), (7.8, 5.25, 0.3),
            (7.6, 8, 0.35), (0.0, 8, 0.35), (-0.2, 5.25, 0.3), (0.45, 5.25, 0.25), (1.05, 5.9, 0.7), (2.75, 5.9, 0.3), (2.75, 1.0, 0.36), (2.25, 0.72, 0.28),
        ],
        "holes": [],
    },
    "X": {
        "outer": [
            (-0.25, 0, 0.3), (3.0, 0, 0.3), (3.0, 0.72, 0.28), (2.7, 1.0, 0.25), (3.95, 2.9, 0.25), (5.2, 1.0, 0.25), (4.9, 0.72, 0.28), (4.9, 0, 0.3),
            (8.15, 0, 0.3), (8.15, 0.72, 0.28), (7.55, 1.0, 0.3), (5.45, 4.0, 0.3), (7.55, 7.0, 0.3), (8.15, 7.28, 0.28), (8.15, 8, 0.3), (4.9, 8, 0.3),
            (4.9, 7.28, 0.28), (5.2, 7.0, 0.25), (3.95, 5.1, 0.25), (2.7, 7.0, 0.25), (3.0, 7.28, 0.28), (3.0, 8, 0.3), (-0.25, 8, 0.3), (-0.25, 7.28, 0.28),
            (0.35, 7.0, 0.3), (2.45, 4.0, 0.3), (0.35, 1.0, 0.3), (-0.25, 0.72, 0.28),
        ],
        "holes": [],
    },
})


def letter_outline(ch, scale):
    spec = LETTERS[ch]
    outer = rounded(spec["outer"], scale)
    if signed_area(outer) < 0:
        outer.reverse()
    holes = []
    for h in spec["holes"]:
        pts = rounded(h, scale)
        if signed_area(pts) > 0:
            pts.reverse()
        holes.append(pts)
    return outer, holes


def inset_safe(pts, d):
    """inset(), with every edge the offset turns backwards collapsed to its midpoint. At small sizes the flared feet and
    the arms' drops are narrower than the bevel plus the support loop, and plain inset() folds the loop over itself
    there, which turns a strip of faces inside out (Word_CHESTS's T showed one in the weld check). Phase-two words use
    this; PLAY and LOCKER keep plain inset() so they stay as uploaded."""
    out = inset(pts, d)
    n = len(pts)
    for _ in range(n):
        changed = False
        for i in range(n):
            j = (i + 1) % n
            e0, e1 = pts[j] - pts[i], out[j] - out[i]
            if e0.length > 1e-9 and e1.length > 1e-9 and e1.dot(e0) < 0.0:
                m = (out[i] + out[j]) / 2.0
                out[i], out[j] = m.copy(), m.copy()
                changed = True
        if not changed:
            break
    return out


def letter(mb, ch, x_off, z_off, tilt_deg, depth, scale, steps=2, back=True, robust=False):
    """One letter: flat gold face with a crisp edge, a darker rounded bevel, bronze sides and back. Front faces -y.
    robust: fold-safe insets (inset_safe), for the phase-two words."""
    ins_fn = inset_safe if robust else inset
    outer, holes = letter_outline(ch, scale)
    cap = 8.0 * scale
    xs = [p.x for p in outer]
    xmin, xmax = min(xs), max(xs)
    ca, sa = math.cos(math.radians(tilt_deg)), math.sin(math.radians(tilt_deg))
    mid = (xmin + xmax) / 2

    def to3(p, y):
        qx, qz = p.x - mid, p.y - cap / 2
        return (x_off + qx * ca - qz * sa, y, z_off + cap / 2 + qx * sa + qz * ca)

    front, rear = -depth / 2, depth / 2
    b2 = 0.05 * cap  # the bevel's full inset
    if steps == 2:
        rings = [(0.0, 0.85 * b2, 0.14), (0.33 * b2, 0.25 * b2, 0.58), (b2, 0.0, 1.0)]  # (inset, distance behind the face, cell s)
    else:
        rings = [(0.0, 0.8 * b2, 0.14), (b2, 0.0, 1.0)]

    def face_uv(p):
        return uv("gold_face", 0.04 + 0.92 * (p.x - xmin) / (xmax - xmin), p.y / cap)

    def edge_uv(s, p):
        return uv("gold_edge", s, p.y / cap)

    loops = []
    for loop in [outer] + holes:
        verts = [[mb.vert(to3(p, rear)) for p in loop]]
        shapes = [loop]
        for ins, behind, _ in rings:
            pts = ins_fn(loop, ins) if ins > 0 else loop
            shapes.append(pts)
            verts.append([mb.vert(to3(p, front + behind)) for p in pts])
        ss = [0.0] + [s for _, _, s in rings]
        n = len(loop)
        for r in range(len(verts) - 1):
            va, vc, ra, rc = verts[r], verts[r + 1], shapes[r], shapes[r + 1]
            for k in range(n):
                k2 = (k + 1) % n
                mb.face((va[k], va[k2], vc[k2], vc[k]), (edge_uv(ss[r], ra[k]), edge_uv(ss[r], ra[k2]), edge_uv(ss[r + 1], rc[k2]), edge_uv(ss[r + 1], rc[k])))
        # Support loops just inside the face and the back: Roblox averages normals across welded corners, and the strip
        # takes that bend so the gold face stays flat and crisp (import test, 2026-11-05).
        face_pts = ins_fn(shapes[-1], SUPPORT)
        face_ids = [mb.vert(to3(p, front)) for p in face_pts]
        back_pts = loop  # the back keeps its plain edge: only seen from behind, it can take Roblox's averaging
        back_ids = [mb.vert(to3(p, rear)) for p in back_pts] if back else []
        for k in range(n):
            k2 = (k + 1) % n
            fo, fi = verts[-1], face_ids
            mb.face((fo[k], fo[k2], fi[k2], fi[k]), (face_uv(shapes[-1][k]), face_uv(shapes[-1][k2]), face_uv(face_pts[k2]), face_uv(face_pts[k])))
        loops.append((face_pts, face_ids, back_pts, back_ids))

    flat_pts = [p for pts, _, _, _ in loops for p in pts]
    flat_ids = [i for _, ids, _, _ in loops for i in ids]
    tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in pts] for pts, _, _, _ in loops])
    for a, b, c in tris:
        pa, pb, pc = flat_pts[a], flat_pts[b], flat_pts[c]
        if (pb - pa).cross(pc - pa) < 0:
            b, c = c, b
            pb, pc = pc, pb
        mb.face((flat_ids[a], flat_ids[b], flat_ids[c]), (face_uv(pa), face_uv(pb), face_uv(pc)))
    if back:
        bpts = [p for _, _, pts, _ in loops for p in pts]
        bids = [i for _, _, _, ids in loops for i in ids]
        back_tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in pts] for _, _, pts, _ in loops])
        for a, b, c in back_tris:
            pa, pb, pc = bpts[a], bpts[b], bpts[c]
            if (pb - pa).cross(pc - pa) > 0:
                b, c = c, b
                pb, pc = pc, pb
            mb.face((bids[a], bids[b], bids[c]), (edge_uv(0.0, pa), edge_uv(0.0, pb), edge_uv(0.0, pc)))
    return xmax - xmin


def word(mb, text, cap, depth, steps=2, back=True, gap=0.55, tilts=None, rises=None, robust=False):
    """A word as one mesh, centred on x = 0, base at z = 0. Letters sit a little off the line, as if put up by hand."""
    scale = cap / 8.0
    widths = []
    for ch in text:
        outer, _ = letter_outline(ch, scale)
        widths.append(max(p.x for p in outer) - min(p.x for p in outer))
    g = gap * scale
    total = sum(widths) + g * (len(text) - 1)
    tilts = tilts or [(-2.0, 1.4, -1.0, 2.2, -1.6, 1.0)[i % 6] for i in range(len(text))]
    rises = rises or [(0.0, 0.1, 0.0, 0.15, 0.05, 0.12)[i % 6] * scale for i in range(len(text))]
    x = -total / 2
    for ch, w, tilt, rise in zip(text, widths, tilts, rises):
        letter(mb, ch, x + w / 2, rise + 0.1 * scale, tilt, depth, scale, steps, back, robust)
        x += w + g
    return total


# ─── The pieces ──────────────────────────────────────────────────────────────
# Batches: 1 buildings, 2 light, words and blocks, 3 nature. Every piece's origin is on the ground at its middle.

PIECES = {}


def piece(key, kind, batch=1, front="+Z"):  # front in the filed model's (pivot) frame
    def wrap(fn):
        PIECES[key] = {"fn": fn, "kind": kind, "batch": batch, "front": front}
        return fn

    return wrap


def trunk_with_limbs(mb, pyr, height, base_r, limbs, scale=1.0):
    """A chunky trunk with root lobes and a few limbs reaching up into the canopy."""
    ph = pyr.uniform(0, math.tau)

    def root_lobes(th, i):
        amp = (0.55, 0.36, 0.14, 0.04, 0.02, 0.0, 0.0)[i]
        return 1.0 + amp * max(0.0, math.cos(5 * th + ph)) ** 1.5

    zs = [-0.25, 0.45 * scale, 1.4 * scale, 3.2 * scale, 5.6 * scale, 8.0 * scale, height]
    centres = [(0.34 * scale * math.sin(z * 0.33 / scale), 0.24 * scale * math.sin(z * 0.27 / scale + 1.0), z) for z in zs]
    radii = [r * base_r for r in (1.0, 0.84, 0.69, 0.6, 0.55, 0.49, 0.39)]
    tube(mb, centres, radii, n=10, cell="bark", t_range=(0.0, 1.0), shape=root_lobes)
    for az, z, reach, rise in limbs:
        dx, dy = math.cos(az), math.sin(az)
        a = (dx * 0.5 * scale, dy * 0.5 * scale, z)
        m = (dx * reach * 0.55, dy * reach * 0.55, z + rise * 0.45)
        e = (dx * reach, dy * reach, z + rise)
        tube(mb, [a, m, e], [0.66 * scale, 0.44 * scale, 0.22 * scale], n=6, cell="bark", s_span=0.5, s0=pyr.uniform(0, 0.5), t_range=(0.55, 1.0))


def tiered_puffs(pyr, tiers):
    """Clusters ring by ring; each ring is turned half a step from the one below, so the clusters overlap like shingles."""
    puffs = []
    p0 = pyr.uniform(0, math.tau)
    for n_tier, (z, ring, r, count) in enumerate(tiers):
        for k in range(count):
            a = p0 + (k + 0.5 * (n_tier % 2)) * math.tau / count + pyr.uniform(-0.12, 0.12)
            rad = ring * pyr.uniform(0.93, 1.06)
            rr = r * pyr.uniform(0.9, 1.1)
            puffs.append(Puff((math.cos(a) * rad, math.sin(a) * rad, z + pyr.uniform(-0.4, 0.4)), rr, rr * 0.9, rr * 0.62, pyr.uniform(0, 6.3)))
    return puffs


HERO_TIERS = [(10.6, 6.5, 3.9, 5), (13.7, 6.0, 4.1, 5), (16.7, 3.4, 3.9, 3), (19.1, 0.6, 3.4, 1)]
SMALL_TIERS = [(7.9, 4.3, 3.0, 4), (10.3, 3.4, 3.2, 3), (12.6, 0.5, 2.8, 1)]
HERO_LIMBS = [(0.5, 6.4, 5.2, 4.8), (1.8, 7.6, 4.8, 4.6), (3.1, 6.9, 5.0, 4.4), (4.3, 8.0, 4.4, 4.8), (5.5, 7.2, 4.6, 4.2)]
SMALL_LIMBS = [(0.9, 4.8, 3.4, 3.4), (3.0, 5.4, 3.2, 3.0), (5.0, 5.0, 3.3, 3.2)]


def autumn_tree(key, pyr, size, cell, core_band=None):
    trunk = MeshB(key)
    canopy = MeshB(key + "_CanopyLow", role="canopy")
    if size == "large":
        trunk_with_limbs(trunk, pyr, 11.5, 2.05, HERO_LIMBS)
        puffs = tiered_puffs(pyr, HERO_TIERS)
        core = Puff((0, 0, 13.4), 6.2, 5.4, 3.6, 1.0, core=True)
        trunk.boxes = [((0, 0, 5.0), (2.8, 2.8, 10.0))]
    else:
        trunk_with_limbs(trunk, pyr, 8.2, 1.45, SMALL_LIMBS, scale=0.72)
        puffs = tiered_puffs(pyr, SMALL_TIERS)
        core = Puff((0, 0, 10.0), 4.2, 3.6, 2.6, 1.0, core=True)
        trunk.boxes = [((0, 0, 3.6), (2.0, 2.0, 7.2))]
    cluster_canopy(canopy, pyr, puffs, core, cell, core_band=core_band)
    return [trunk, canopy]


@piece("Tree_Large_Orange", "tree", batch=3, front="any")
def tree_large_orange(key, rng, pyr):
    """Hero tree, about 21 studs: 14 overlapping orange clusters in four rings over a chunky trunk."""
    return autumn_tree(key, pyr, "large", "leaf_orange")


@piece("Tree_Large_Red", "tree", batch=3, front="any")
def tree_large_red(key, rng, pyr):
    """The same build as the orange hero, its own random layout, in red."""
    return autumn_tree(key, pyr, "large", "leaf_red")


@piece("Tree_Small_Yellow", "tree_small", batch=3, front="any")
def tree_small_yellow(key, rng, pyr):
    """A smaller tree, about 15 studs: 8 yellow clusters. T40: its core is painted as shaded gold leaves (t 0.3..0.55),
    because with only 8 clusters it shows through and the flat dark texel read as a brown patch. Only this mesh's UVs
    changed (Tree_Small_Yellow_CanopyLow); its shape, the trunk and both large trees are as uploaded."""
    return autumn_tree(key, pyr, "small", "leaf_yellow", core_band=(0.3, 0.55))


@piece("Tree_Far", "tree_far", batch=3, front="any")
def tree_far(key, rng, pyr):
    """A 344-triangle stand-in for trees seen from far off (past about 120 studs): one closed canopy, no _CanopyLow, so
    HubFx never drops leaves from it."""
    mb = MeshB(key)
    tube(mb, [(0, 0, -0.2), (0.2, 0.1, 4.5), (0.1, 0.0, 9.5)], [1.6, 1.0, 0.7], n=6, cell="bark")
    lobes = []
    for n_tier, (z, ring, r, count) in enumerate([(11.0, 5.6, 3.8, 5), (14.4, 4.6, 3.9, 4), (17.4, 1.0, 3.4, 1)]):
        for k in range(count):
            a = (k + 0.5 * n_tier) * math.tau / count
            lobes.append(((math.cos(a) * ring, math.sin(a) * ring, z), r))
    lobed_canopy(mb, pyr, (0.0, 0.0, 14.0), lobes, freq=4, cell="leaf_orange", min_z=8.0, local_w=0.25)
    mb.shadow = False
    return [mb]


def roof_point(t):
    """The roof line from eave (t = 0) to back (t = 1), as (y, z), with a slight bell-cast sag."""
    y = -3.5 + 7.9 * t
    z = 9.35 + 5.75 * t - 0.5 * math.sin(math.pi * t)
    return y, z


def roof_normal(t):
    a, b = roof_point(max(t - 0.01, 0.0)), roof_point(min(t + 0.01, 1.0))
    dy, dz = b[0] - a[0], b[1] - a[1]
    m = math.hypot(dy, dz)
    return -dz / m, dy / m


def shingled_roof(mb, pyr):
    """A slope 12 studs wide that tiles: rows of shakes stepping up from a scalloped eave. Stays exactly in the module."""
    R = SHINGLE_ROWS
    lift = 0.2

    def wob(x, i):
        return 0.055 * math.sin(math.tau * (x + 6.0) / MODULE * 2 + i * 1.7)

    def pt(x, t, off):
        y, z = roof_point(t)
        ny, nz = roof_normal(t)
        return (x, y + ny * off, z + nz * off)

    prev_top = None
    for i in range(R):
        t0, t1 = i / R, (i + 1) / R
        rt0, rt1 = i / float(R), (i + 1) / float(R)
        if i == 0:  # the eave row: one rounded tip per painted shake
            cols = SHINGLE_COLS * 2
            xs = [-6.0 + MODULE * j / cols for j in range(cols + 1)]
            tips = [0.2 if j % 2 else -0.12 for j in range(cols + 1)]
        else:
            cols = 3
            xs = [-6.0 + MODULE * j / cols for j in range(cols + 1)]
            tips = [0.0] * (cols + 1)
        low, high, under = [], [], []
        for j, x in enumerate(xs):
            w = wob(x, i)
            yt, zt = roof_point(t0)
            tang = (roof_point(t0 + 0.01)[0] - yt, roof_point(t0 + 0.01)[1] - zt)
            tm = math.hypot(*tang)
            ex = -tips[j] * tang[0] / tm
            ez = -tips[j] * tang[1] / tm
            p = pt(x, t0, lift + w)
            low.append(mb.vert((p[0], p[1] + ex, p[2] + ez)))
            high.append(mb.vert(pt(x, min(t1 + 0.018, 1.0), w * 0.5)))
            u = pt(x, t0, -0.06)
            under.append(mb.vert((u[0], u[1] + (ex if i == 0 else 0.0) * 0.4 + (0.12 if i == 0 else 0.0), u[2] + (ez if i == 0 else 0.0) * 0.4)))
        for j in range(cols):
            s1, s2 = j / float(cols), (j + 1) / float(cols)
            mb.face(
                (low[j], low[j + 1], high[j + 1], high[j]),
                (uv("shingle", s1, rt0 + 0.002), uv("shingle", s2, rt0 + 0.002), uv("shingle", s2, rt1 - 0.002), uv("shingle", s1, rt1 - 0.002)),
            )
            mb.face(
                (under[j], under[j + 1], low[j + 1], low[j]),
                (uv("shingle", s1, rt0 + 0.05), uv("shingle", s2, rt0 + 0.05), uv("shingle", s2, rt0 + 0.012), uv("shingle", s1, rt0 + 0.012)),
            )
    # Underside (soffit), both ends, and the fascia that gives the eave its dark line.
    soffit_drop = 0.42
    ax, bx = -6.0, 6.0
    y0, z0 = roof_point(0.0)
    y1, z1 = roof_point(1.0)
    yw, zw = 0.4, roof_point((0.4 + 3.5) / 7.9)[1] - soffit_drop
    corners = [(ax, y0 + 0.1, z0 - soffit_drop * 0.55), (bx, y0 + 0.1, z0 - soffit_drop * 0.55), (bx, yw, zw), (ax, yw, zw), (ax, y1, z1 - soffit_drop), (bx, y1, z1 - soffit_drop)]
    a, b, c, d, e, f = [mb.vert(p) for p in corners]
    dark = lambda s, t: uv("timber", 0.02 + 0.5 * s, (TRIM[4] + 6 + 28 * t) / TRIM[-1])
    mb.face((a, d, c, b), (dark(0, 0), dark(0, 1), dark(1, 1), dark(1, 0)))
    mb.face((d, e, f, c), (dark(0, 0), dark(0, 1), dark(1, 1), dark(1, 0)))
    for x, flip in ((ax, False), (bx, True)):
        loop = [(y0 + 0.1, z0 - soffit_drop * 0.55)]
        for i in range(R):
            y, z = roof_point(i / float(R))
            ny, nz = roof_normal(i / float(R))
            loop.append((y, z))
            loop.append((y + ny * lift, z + nz * lift))
        loop.append(roof_point(1.0))
        loop.append((y1, z1 - soffit_drop))
        loop.append((yw, zw))  # the soffit bends at the wall line; without this point the outline crosses the sagging slope
        xe = x + 0.03 if x < 0 else x - 0.03  # just inside the slope's end: no vertex shared with it, so Roblox cannot weld them
        idx = [mb.vert((xe, y, z)) for y, z in loop]
        us = [dark(q / float(len(loop)), 0.5) for q in range(len(loop))]
        if flip:
            idx.reverse()
            us.reverse()
        mb.face(idx, us)
    beam(mb, pyr, (-6, y0 + 0.2, z0 - 0.22), (6, y0 + 0.2, z0 - 0.22), 0.5, 0.42, up=(0, -0.4, 1), bevel=0.1, u0=0.03, support=False)
    for x in (-4.0, 0.0, 4.0):  # rafter tails under the eave, on a 4-stud pitch so neighbours keep the rhythm
        beam(mb, pyr, (x, yw, zw - 0.2), (x, y0 + 0.5, z0 - 0.5), 0.62, 0.55, up=(0, -0.6, 1), bevel=0, caps=(False, True))
    y, z = roof_point(1.0)
    beam(mb, pyr, (-6, y - 0.2, z + 0.1), (6, y - 0.2, z + 0.1), 0.7, 0.6, bevel=0.12, u0=0.05, support=False)


def arched_outline(hw, z0, spring):
    """Window outline, counter-clockwise from bottom left, in (x, z): straight sides and a round top."""
    pts = [Vector((-hw, z0)), Vector((hw, z0))]
    steps = 6
    for k in range(steps + 1):
        a = math.pi * k / steps
        pts.append(Vector((math.cos(a) * hw, spring + math.sin(a) * hw)))
    return pts


@piece("Building_Timber_A", "building")
def building_timber_a(key, rng, pyr):
    """One 12-stud bay: stone footing, bevelled frame, plaster, arched window, shingled slope overhanging the front.
    Neighbouring bays share a post at the 12-stud line (identical geometry, so they overlap without flicker)."""
    mb = MeshB(key)
    post_u = 0.2
    beam(mb, pyr, (-6, 0, 0.72), (6, 0, 0.72), 1.5, 1.44, bevel=0.2, cell="stone", u0=0.0, studs_per_cell=MODULE, support=False)
    for x in (-6.0, 6.0):
        beam(mb, pyr, (x, 0, 1.3), (x, 0, 10.3), 1.3, 1.3, up=(0, 1, 0), bevel=0.18, u0=post_u)
    beam(mb, pyr, (-6, 0, 1.85), (6, 0, 1.85), 0.95, 0.85, bevel=0.14)
    beam(mb, pyr, (-6, 0, 3.5), (6, 0, 3.5), 0.72, 0.68, bevel=0.12, support=False)
    beam(mb, pyr, (-6, 0, 9.55), (6, 0, 9.55), 1.05, 1.0, bevel=0.15)
    beam(mb, pyr, (-5.6, -0.02, 6.1), (-3.25, -0.02, 9.25), 0.62, 0.7, up=(0, 1, 0), bevel=0.1, support=False)
    beam(mb, pyr, (5.6, -0.02, 6.1), (3.25, -0.02, 9.25), 0.62, 0.7, up=(0, 1, 0), bevel=0.1, support=False)

    # Plaster, front and back, with the window cut out of it.
    hw, z0, spring = 2.2, 3.9, 6.2
    outline = arched_outline(hw, z0, spring)
    hole = list(reversed(inset(list(reversed(outline)), 0.18)))  # a little larger than the opening, hidden by the frame
    rect = [Vector((-6, 1.6)), Vector((6, 1.6)), Vector((6, 11.3)), Vector((-6, 11.3))]
    all_pts = rect + list(reversed(hole))
    tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0)) for p in rect], [Vector((p.x, p.y, 0)) for p in reversed(hole)]])

    def pl_uv(p):
        return uv("plaster", (p.x + 6) / 12.0, (p.y - 1.6) / 9.7)

    for y, sign in ((0.08, 1), (0.5, -1)):
        ids = {}
        for a, b, c in tris:
            pa, pb, pc = all_pts[a], all_pts[b], all_pts[c]
            if ((pb - pa).cross(pc - pa) < 0) == (sign > 0):
                b, c = c, b
                pb, pc = pc, pb
            tri = []
            for q, pq in ((a, pa), (b, pb), (c, pc)):
                if q not in ids:
                    ids[q] = mb.vert((pq.x, y, pq.y))
                tri.append(ids[q])
            mb.face(tri, (pl_uv(pa), pl_uv(pb), pl_uv(pc)))

    # Window frame: an arched ring with an outer bevel, a front and an inner reveal.
    rings = [(0.46, 0.14), (0.4, -0.22), (0.08, -0.22), (0.0, 0.34)]
    verts = []
    for off, y in rings:
        loop = list(reversed(inset(list(reversed(outline)), off)))  # outward from the opening
        verts.append([mb.vert((p.x, y, p.y)) for p in loop])
    perim = len(outline)
    for r in range(3):
        v0, v1 = TRIM[r * 2] / TRIM[-1], TRIM[r * 2 + 1] / TRIM[-1]
        u0, _ = member_u(pyr, 12, 16.0)
        for k in range(perim):
            k2 = (k + 1) % perim
            ua, ub = u0 + 0.92 * k / perim, u0 + 0.92 * (k + 1) / perim
            mb.face(
                (verts[r][k], verts[r][k2], verts[r + 1][k2], verts[r + 1][k]),
                (uv("timber", ua, v0), uv("timber", ub, v0), uv("timber", ub, v1), uv("timber", ua, v1)),
            )
    beam(mb, pyr, (0, -0.02, z0), (0, -0.02, spring + hw), 0.26, 0.26, up=(0, 1, 0), bevel=0)
    beam(mb, pyr, (-hw, -0.02, spring), (hw, -0.02, spring), 0.26, 0.26, bevel=0)
    beam(mb, pyr, (-hw - 0.75, -0.42, z0 - 0.22), (hw + 0.75, -0.42, z0 - 0.22), 1.25, 0.44, bevel=0.12, caps=(True, True), support=False)

    shingled_roof(mb, pyr)
    mb.boxes = [((0, 0.25, 5.65), (12.0, 1.3, 11.3))]

    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    ptri = geometry.tessellate_polygon([[Vector((p.x, p.y, 0)) for p in outline]])
    for y, sign in ((0.22, 1), (0.28, -1)):
        ids = [pane.vert((p.x, y, p.y)) for p in outline]
        for a, b, c in ptri:
            pa, pb, pc = outline[a], outline[b], outline[c]
            if ((pb - pa).cross(pc - pa) < 0) == (sign > 0):
                b, c = c, b
            pane.face((ids[a], ids[b], ids[c]), ((0, 0), (0, 0), (0, 0)))
    pane.light = {"range": 14, "brightness": 1.5, "color": PANE_COLOUR}
    return [mb, pane]


@piece("Lantern_Post_A", "light", batch=2, front="any")
def lantern_post_a(key, rng, pyr):
    """Stone foot, tapered timber post, brass collar, a six-ribbed iron cage flaring to a round cap with a brass finial."""
    mb = MeshB(key)
    tube(mb, [(0, 0, -0.1), (0, 0, 0.42), (0, 0, 0.62), (0, 0, 0.92), (0, 0, 1.15)], [1.4, 1.4, 1.02, 0.96, 0.7], n=8, cell="stone", s_span=0.09, s0=0.37, t_range=(0.035, 0.175), phase=math.pi / 8)
    beam(mb, pyr, (0, 0, 0.8), (0, 0, 6.0), 1.0, 1.0, up=(0, 1, 0), bevel=0.14, sections=1, taper=0.68, u0=0.42, studs_per_cell=13.0)
    tube(mb, [(0, 0, 5.75), (0, 0, 5.98), (0, 0, 6.2), (0, 0, 6.45), (0, 0, 6.6)], [0.52, 0.64, 0.56, 0.86, 1.1], n=8, cell="gold_edge", s_span=0.32, s0=0.62, t_range=(0.4, 0.95), phase=math.pi / 8)
    base_r, top_r = 0.92, 1.2
    z_base, z_top = 6.62, 8.05
    # Floor of the cage and the six ribs, one at each corner of the pane.
    tube(mb, [(0, 0, 6.5), (0, 0, 6.72)], [1.16, 1.1], n=6, cell="iron", t_range=(0.1, 0.5), cap_end=True)
    for k in range(6):
        a = math.tau * k / 6
        ca, sa = math.cos(a), math.sin(a)
        beam(mb, pyr, (ca * base_r, sa * base_r, z_base), (ca * top_r, sa * top_r, z_top), 0.2, 0.2, up=(ca, sa, 0), bevel=0, cell="iron", u0=0.05, studs_per_cell=2.0)
    # Cap: a round lid with a generous lip, closed underneath.
    tube(mb, [(0, 0, 7.92), (0, 0, 8.0), (0, 0, 8.28), (0, 0, 8.62), (0, 0, 8.96)], [1.0, 1.72, 1.34, 0.86, 0.34], n=10, cell="iron", t_range=(0.1, 1.0), phase=0.1)
    under = [mb.vert((math.cos(math.tau * k / 10 + 0.1) * 1.0, math.sin(math.tau * k / 10 + 0.1) * 1.0, 7.92)) for k in range(10)]
    mb.face(list(reversed(under)), [uv("iron", 0.5, 0.1)] * 10)
    # Finial
    tube(mb, [(0, 0, 8.9), (0, 0, 9.08), (0, 0, 9.3), (0, 0, 9.5)], [0.2, 0.34, 0.3, 0.08], n=6, cell="gold_edge", s_span=0.32, s0=0.66, t_range=(0.5, 1.0), cap_end=True)

    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    r0, r1 = base_r - 0.02, top_r - 0.02
    lo = [pane.vert((math.cos(math.tau * k / 6) * r0, math.sin(math.tau * k / 6) * r0, 6.72)) for k in range(6)]
    hi = [pane.vert((math.cos(math.tau * k / 6) * r1, math.sin(math.tau * k / 6) * r1, 7.95)) for k in range(6)]
    zero = (0, 0)
    for k in range(6):
        k2 = (k + 1) % 6
        pane.face((lo[k], lo[k2], hi[k2], hi[k]), (zero, zero, zero, zero))
    pane.light = {"range": 14, "brightness": 1.6, "color": PANE_COLOUR}
    mb.boxes = [((0, 0, 3.4), (1.2, 1.2, 6.8))]
    return [mb, pane]


def end_wall(mb, pyr):
    """The right-hand end of a run, in the bay's own frame: a cheek wall on the x = 6 post line under the roof slope,
    a back post, and a verge board that covers the roof's cut end."""
    x = 6.0
    y_back = 4.4
    y0, z0 = roof_point(0.0)
    under = lambda y: roof_point((y + 3.5) / 7.9)[1] - 0.42  # the soffit's height above a point y on the wall line
    beam(mb, pyr, (x, 0.0, 0.72), (x, y_back, 0.72), 1.5, 1.44, up=(0, 0, 1), bevel=0.2, cell="stone", studs_per_cell=MODULE)
    beam(mb, pyr, (x, y_back, 1.3), (x, y_back, under(y_back) + 0.1), 1.3, 1.3, up=(1, 0, 0), bevel=0.18)
    beam(mb, pyr, (x, 0.3, 1.85), (x, y_back - 0.4, 1.85), 0.95, 0.85, bevel=0.14)
    beam(mb, pyr, (x, 0.3, under(0.3) - 0.35), (x, y_back - 0.4, under(y_back - 0.4) - 0.35), 0.9, 0.8, bevel=0.14)
    beam(mb, pyr, (x, 0.6, 2.4), (x, y_back - 0.6, under(y_back - 0.6) - 0.9), 0.62, 0.7, up=(1, 0, 0), bevel=0.1)
    # Plaster both sides, its top following the roof line.
    ys = [0.0, 1.5, 3.0, y_back]
    outline = [(0.0, 1.6), (y_back, 1.6)] + [(y, under(y)) for y in reversed(ys)]
    for xx, outward in ((x + 0.22, True), (x - 0.22, False)):
        idx = [mb.vert((xx, y, z)) for y, z in outline]
        us = [uv("plaster", y / 12.0 + 0.3, (z - 1.6) / 9.7) for y, z in outline]
        if not outward:
            idx.reverse()
            us.reverse()
        # outline runs y up then back along the top: seen from +x that is counter-clockwise
        mb.face(idx, us)
    # Verge board along the roof edge, eave to ridge, just outside the slope's end.
    pts = []
    for i in range(5):
        t = i / 4.0
        y, z = roof_point(t)
        ny, nz = roof_normal(t)
        pts.append((x + 0.35, y + ny * 0.12, z + nz * 0.12))
    for a, b in zip(pts, pts[1:]):
        beam(mb, pyr, a, b, 0.36, 0.72, up=(0, -0.6, 1), bevel=0.1)
    mb.boxes = [((x, y_back / 2, 5.5), (1.0, y_back + 1.2, 11.0))]


@piece("Building_Timber_End_R", "building")
def building_timber_end_r(key, rng, pyr):
    """Closes the right end of a run of bays. Place it with the last bay's CFrame: it lives in the bay's frame."""
    mb = MeshB(key)
    end_wall(mb, pyr)
    return [mb]


@piece("Building_Timber_End_L", "building")
def building_timber_end_l(key, rng, pyr):
    """The left end: the right end mirrored (a part cannot be scaled negative, so it is its own mesh)."""
    mb = MeshB(key)
    end_wall(mb, pyr)
    mirror_x(mb)
    mb.boxes = [((-c[0], c[1], c[2]), s) for c, s in mb.boxes]
    return [mb]


@piece("Building_Timber_Corner", "building", front="any")
def building_timber_corner(key, rng, pyr):
    """A heavy corner post where two runs meet at a right angle: stone foot, post, carved cap."""
    mb = MeshB(key)
    beam(mb, pyr, (0, 0, 0.0), (0, 0, 1.6), 2.3, 2.3, up=(0, 1, 0), bevel=0.3, cell="stone", caps=(False, True), studs_per_cell=MODULE)
    beam(mb, pyr, (0, 0, 1.6), (0, 0, 10.2), 1.7, 1.7, up=(0, 1, 0), bevel=0.24, taper=0.92)
    beam(mb, pyr, (0, 0, 10.2), (0, 0, 10.9), 2.1, 2.1, up=(0, 1, 0), bevel=0.24, caps=(True, True))
    mb.boxes = [((0, 0, 5.45), (2.3, 2.3, 10.9))]
    return [mb]


@piece("Stairs_Timber", "building")
def stairs_timber(key, rng, pyr):
    """Three steps, 6 studs wide, 1 stud a step, climbing away from the viewer (+y), on two stringers."""
    mb = MeshB(key)
    for i in range(3):
        y = -1.4 + 1.4 * i
        z = 1.0 * (i + 1)
        beam(mb, pyr, (-3.0, y, z - 0.19), (3.0, y, z - 0.19), 1.55, 0.38, bevel=0.1, caps=(True, True))
        beam(mb, pyr, (-2.8, y - 0.62, z - 0.7), (2.8, y - 0.62, z - 0.7), 0.24, 0.62, bevel=0.06)
    for x in (-3.15, 3.15):
        beam(mb, pyr, (x, -2.4, 0.2), (x, 2.0, 3.25), 0.4, 0.95, up=(0, -0.6, 1), bevel=0.1, caps=(True, True))
    mb.boxes = [((0, -1.4, 0.5), (6.6, 1.4, 1.0)), ((0, 0.0, 1.0), (6.6, 1.4, 2.0)), ((0, 1.4, 1.5), (6.6, 1.4, 3.0))]
    return [mb]


@piece("Fence_Timber", "building")
def fence_timber(key, rng, pyr):
    """An 8-stud fence section: posts on the 8-stud lines (neighbours share them), two sagging rails."""
    mb = MeshB(key)
    for x in (-4.0, 4.0):
        beam(mb, pyr, (x, 0, -0.2), (x, 0, 3.3), 0.75, 0.75, up=(0, 1, 0), bevel=0.12, u0=0.3)
        top = [mb.vert((x + dx * 0.375, dy * 0.375, 3.3)) for dx, dy in ((1, -1), (1, 1), (-1, 1), (-1, -1))]
        tip = mb.vert((x, 0, 3.85))
        for k in range(4):
            mb.face((top[k], top[(k + 1) % 4], tip), (uv("timber", 0.3, 0.1), uv("timber", 0.32, 0.1), uv("timber", 0.31, 0.2)))
    for z in (1.25, 2.6):
        beam(mb, pyr, (-4.0, -0.05, z), (0.0, -0.05, z - 0.09), 0.36, 0.5, bevel=0.08)
        beam(mb, pyr, (0.0, -0.05, z - 0.09), (4.0, -0.05, z), 0.36, 0.5, bevel=0.08)
    mb.boxes = [((0, 0, 1.8), (8.75, 0.75, 3.6))]
    return [mb]


@piece("Awning_Striped", "building")
def awning_striped(key, rng, pyr):
    """A striped cloth awning for a 12-stud bay, in the bay's frame: from the wall at 7.6 studs out 4.2 with a sag,
    a scalloped hem, and a front rod on two iron struts."""
    mb = MeshB(key, role="cloth")
    cols, rows = 13, 4
    pts, uvs = [], []
    for i in range(rows):
        f = i / (rows - 1.0)
        row, urow = [], []
        for j in range(cols):
            x = -6.0 + 12.0 * j / (cols - 1)
            sag = 0.22 * math.sin(math.pi * f) + 0.06 * math.sin(math.pi * (x + 6.0) / 6.0) ** 2
            row.append((x, -4.2 * f, 7.6 - 1.2 * f - sag))
            urow.append(((x + 6.0) / 12.0, 1.0 - 0.8 * f))
        pts.append(row)
        uvs.append(urow)
    hem_pts, hem_uvs = [], []
    for j in range(cols * 2 - 1):
        x = -6.0 + 12.0 * j / (cols * 2 - 2)
        lobe = abs(math.sin(math.pi * (x + 6.0) / 1.5))
        hem_pts.append((x, -4.2, 6.4 - 0.25 - 0.45 * lobe))
        hem_uvs.append(((x + 6.0) / 12.0, 0.02))
    top_row = [(x, -4.2, 6.4 - 0.06 * math.sin(math.pi * (x + 6.0) / 6.0) ** 2) for x in (-6.0 + 12.0 * j / (cols * 2 - 2) for j in range(cols * 2 - 1))]
    sheet(mb, pts[::-1], uvs[::-1], "awning")
    sheet(mb, [hem_pts, top_row], [hem_uvs, [(u, 0.19) for u, _ in hem_uvs]], "awning")
    beam(mb, pyr, (-6.0, -4.25, 6.33), (6.0, -4.25, 6.33), 0.22, 0.22, bevel=0, cell="iron", u0=0.1, studs_per_cell=2.0)
    for x in (-5.4, 5.4):
        beam(mb, pyr, (x, 0.0, 5.0), (x, -4.15, 6.3), 0.18, 0.18, up=(1, 0, 0), bevel=0, cell="iron", u0=0.1, studs_per_cell=2.0)
    mb.shadow = True
    return [mb]


@piece("Banner_Red", "building")
def banner_red(key, rng, pyr):
    """A wall banner: an iron rod on two brackets, and the cloth as its own mesh hanging from the rod, so it can sway
    about its Hinge (the rod line)."""
    return banner_build(key, pyr, "cloth")


def banner_build(key, pyr, cell):
    """Banner_Red's build with any cloth cell (Banner_Blue, Banner_Green, Banner_Gold): the same rod, brackets, cloth
    shape, Hinge and UVs, so every banner sways the same and only the colours differ."""
    rod = MeshB(key)
    z = 9.2
    beam(rod, pyr, (-1.75, -0.6, z), (1.75, -0.6, z), 0.2, 0.2, bevel=0, cell="iron", u0=0.1, studs_per_cell=2.0)
    for x in (-1.3, 1.3):
        beam(rod, pyr, (x, 0.0, z + 0.1), (x, -0.62, z + 0.1), 0.2, 0.25, bevel=0, cell="iron", u0=0.1, studs_per_cell=2.0)
    for x in (-1.82, 1.82):
        tube(rod, [(x, -0.6, z - 0.2), (x, -0.6, z), (x, -0.6, z + 0.2)], [0.1, 0.24, 0.08], n=6, cell="gold_edge", s_span=0.3, s0=0.6, t_range=(0.5, 0.9))
    cloth = MeshB(key + "_Cloth", role="cloth")
    w, top, bottom = 2.8, z - 0.15, z - 6.2
    rows, cols = 7, 4
    pts, uvs = [], []
    for i in range(rows):
        f = i / (rows - 1.0)
        row, urow = [], []
        for j in range(cols):
            g = j / (cols - 1.0)
            x = -w / 2 + w * g
            tail = 0.9 * (1.0 - abs(2 * g - 1.0)) * f ** 3  # the swallowtail notch opens at the bottom
            zz = top + (bottom - top) * f + tail
            y = -0.66 - 0.12 * math.sin(math.pi * f) - 0.05 * math.sin(math.pi * g)
            row.append((x, y, zz))
            urow.append((g, 1.0 - f * 0.97 - tail / 6.0))
        pts.append(row)
        uvs.append(urow)
    sheet(cloth, pts, uvs, cell)
    cloth.points = {"Hinge": (0.0, -0.6, z)}
    cloth.shadow = True
    return [rod, cloth]


@piece("Carpet_Gold", "building")
def carpet_gold(key, rng, pyr):
    """A 6 x 10 runner with a gold border, 0.12 thick, lying on the floor (y runs along its length)."""
    mb = MeshB(key)
    x0, x1, y0, y1, h = -3.0, 3.0, -5.0, 5.0, 0.12
    quad_flat(mb, (x0, y0, h), (x1, y0, h), (x1, y1, h), (x0, y1, h), "cloth", inset_by=0.08)
    quad(mb, (x0, y0, 0), (x1, y0, 0), (x1, y0, h), (x0, y0, h), "cloth", 0.0, 0.0, 1.0, 0.06)
    quad(mb, (x1, y1, 0), (x0, y1, 0), (x0, y1, h), (x1, y1, h), "cloth", 0.0, 0.94, 1.0, 1.0)
    quad(mb, (x1, y0, 0), (x1, y1, 0), (x1, y1, h), (x1, y0, h), "cloth", 0.94, 0.0, 1.0, 1.0)
    quad(mb, (x0, y1, 0), (x0, y0, 0), (x0, y0, h), (x0, y1, h), "cloth", 0.0, 0.0, 0.06, 1.0)
    mb.shadow = False
    return [mb]


@piece("Lantern_Hanging_A", "light", batch=2)
def lantern_hanging_a(key, rng, pyr):
    """A wall lantern: iron plate, a scrolled arm reaching 2.4 studs out, a short chain, and a small six-ribbed lantern.
    Its origin is the foot of the wall under the plate, so it sits on a post or wall like the bay."""
    mb = MeshB(key)
    beam(mb, pyr, (0, -0.1, 7.6), (0, -0.1, 9.4), 0.7, 0.2, bevel=0, cell="iron", u0=0.1, studs_per_cell=2.0, caps=(True, True))
    arm = [(0, -0.15, 9.0), (0, -0.9, 9.2), (0, -1.7, 9.25), (0, -2.4, 9.0), (0, -2.55, 8.55)]
    tube(mb, arm, [0.12, 0.13, 0.13, 0.12, 0.1], n=6, cell="iron", t_range=(0.2, 0.9), up=(1, 0, 0))
    scroll = [(0, -0.2, 8.0), (0, -0.7, 8.3), (0, -1.2, 8.75), (0, -1.5, 9.15)]
    tube(mb, scroll, [0.09, 0.1, 0.1, 0.09], n=6, cell="iron", t_range=(0.2, 0.9), up=(1, 0, 0))
    for z0, z1 in ((8.5, 8.15), (8.15, 7.85)):
        beam(mb, pyr, (0, -2.4, z0), (0, -2.4, z1), 0.08, 0.2, up=(1, 0, 0), bevel=0, cell="iron", u0=0.2, studs_per_cell=2.0)
    cx, cy = 0.0, -2.4
    base_r, top_r, zb, zt = 0.6, 0.78, 6.55, 7.55
    tube(mb, [(cx, cy, 6.35), (cx, cy, 6.55)], [0.75, 0.7], n=6, cell="iron", t_range=(0.1, 0.5), cap_end=True)
    under = [mb.vert((cx + math.cos(math.tau * k / 6) * 0.75, cy + math.sin(math.tau * k / 6) * 0.75, 6.35)) for k in range(6)]
    mb.face(list(reversed(under)), [uv("iron", 0.5, 0.1)] * 6)
    for k in range(6):
        a = math.tau * k / 6
        ca, sa = math.cos(a), math.sin(a)
        beam(mb, pyr, (cx + ca * base_r, cy + sa * base_r, zb), (cx + ca * top_r, cy + sa * top_r, zt), 0.14, 0.14, up=(ca, sa, 0), bevel=0, cell="iron", u0=0.05, studs_per_cell=2.0)
    tube(mb, [(cx, cy, 7.5), (cx, cy, 7.58), (cx, cy, 7.78), (cx, cy, 7.9)], [0.66, 1.08, 0.7, 0.2], n=8, cell="iron", t_range=(0.1, 1.0))
    lid = [mb.vert((cx + math.cos(math.tau * k / 8) * 0.66, cy + math.sin(math.tau * k / 8) * 0.66, 7.5)) for k in range(8)]
    mb.face(list(reversed(lid)), [uv("iron", 0.5, 0.1)] * 8)
    tube(mb, [(cx, cy, 6.35), (cx, cy, 6.15), (cx, cy, 5.95)], [0.3, 0.2, 0.05], n=6, cell="gold_edge", s_span=0.3, s0=0.62, t_range=(0.4, 0.9))
    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    lo = [pane.vert((cx + math.cos(math.tau * k / 6) * (base_r - 0.02), cy + math.sin(math.tau * k / 6) * (base_r - 0.02), 6.55)) for k in range(6)]
    hi = [pane.vert((cx + math.cos(math.tau * k / 6) * (top_r - 0.02), cy + math.sin(math.tau * k / 6) * (top_r - 0.02), 7.52)) for k in range(6)]
    for k in range(6):
        k2 = (k + 1) % 6
        pane.face((lo[k], lo[k2], hi[k2], hi[k]), ((0, 0),) * 4)
    pane.light = {"range": 12, "brightness": 1.4, "color": PANE_COLOUR}
    return [mb, pane]


@piece("Brazier_A", "light", batch=2, front="any")
def brazier_a(key, rng, pyr):
    """An iron fire bowl on three curved legs. The coals are a separate Neon mesh, and the Fire attachment sits at the
    bowl's mouth for the flame and ember emitters (tag the model AudioFire for its crackle)."""
    mb = MeshB(key)
    rings = [(0.45, 2.15), (1.05, 2.35), (1.6, 2.75), (1.86, 3.22), (1.8, 3.48), (1.5, 3.5), (1.36, 3.2)]
    tube(mb, [(0, 0, z) for _, z in rings], [r for r, _ in rings], n=12, cell="rock", t_range=(0.15, 0.95))
    tube(mb, [(0, 0, 2.62), (0, 0, 2.78)], [1.47, 1.47], n=12, cell="gold_edge", s_span=0.3, s0=0.62, t_range=(0.4, 0.8))
    for k in range(3):
        a = math.tau * k / 3 + 0.3
        ca, sa = math.cos(a), math.sin(a)
        leg = [(ca * 0.6, sa * 0.6, 2.3), (ca * 1.15, sa * 1.15, 1.2), (ca * 1.25, sa * 1.25, 0.3), (ca * 1.55, sa * 1.55, 0.0)]
        tube(mb, leg, [0.16, 0.17, 0.15, 0.2], n=6, cell="iron", t_range=(0.1, 0.8), up=(0, 0, 1))
    coals = MeshB(key + "_Coals", role="pane")
    coals.neon = True
    coals.neon_colour = "#FF7A2E"
    ring = [coals.vert((math.cos(math.tau * k / 12) * 1.36, math.sin(math.tau * k / 12) * 1.36, 3.18)) for k in range(12)]
    top = coals.vert((0, 0, 3.78))
    for k in range(12):
        coals.face((top, ring[k], ring[(k + 1) % 12]), ((0, 0),) * 3)
    coals.light = {"range": 16, "brightness": 2.0, "color": "#FF9448"}
    mb.points = {"Fire": (0.0, 0.0, 3.6)}
    mb.boxes = [((0, 0, 1.7), (3.2, 3.2, 3.4))]
    return [mb, coals]


@piece("Word_PLAY", "word", batch=2)
def word_play(key, rng, pyr):
    """PLAY for the arena portal: 6-stud capitals, 2 deep, about 23 studs wide: over the 16-stud lintel it reaches past
    both pillars, and from the spawn 40 studs away it is about 8 degrees tall."""
    mb = MeshB(key)
    word(mb, "PLAY", cap=6.0, depth=2.0, steps=2, back=True)
    return [mb]


@piece("Word_LOCKER", "word", batch=2)
def word_locker(key, rng, pyr):
    """LOCKER for the stall: 3.6-stud capitals, 1.2 deep, about 20 studs wide (most of the 32-stud stall front). Smaller
    letters, so one bevel step instead of two; it keeps its back for anyone walking behind it."""
    mb = MeshB(key)
    word(mb, "LOCKER", cap=3.6, depth=1.2, steps=1, back=True)
    return [mb]


@piece("Block_Crate", "block", batch=2, front="any")
def block_crate(key, rng, pyr):
    """One 3-stud crate in the voxel game's own terms: a cube, pixel-art faces at 3/16 stud a pixel, like the character."""
    mb = MeshB(key)
    voxels(mb, {(0, 0, 0): ("crate_side", "crate_top")}, 3.0, (-1.5, -1.5, 0.0))
    mb.boxes = [((0, 0, 1.5), (3.0, 3.0, 3.0))]
    return [mb]


@piece("Block_CrateStack", "block", batch=2)
def block_crate_stack(key, rng, pyr):
    """Two crates side by side and one on top, as one mesh with the faces between them dropped."""
    mb = MeshB(key)
    c = ("crate_side", "crate_top")
    voxels(mb, {(0, 0, 0): c, (1, 0, 0): c, (0, 0, 1): c}, 3.0, (-3.0, -1.5, 0.0))
    mb.boxes = [((0, 0, 1.5), (6.0, 3.0, 3.0)), ((-1.5, 0, 4.5), (3.0, 3.0, 3.0))]
    return [mb]


@piece("Block_SignBase", "block", batch=2)
def block_sign_base(key, rng, pyr):
    """A block-built base for a gold word: nine 3-stud stone blocks (the game's own block size) with a pillar block at
    each end. 27 wide, 3 deep, 3 tall; the 21 studs between the pillars take LOCKER."""
    mb = MeshB(key)
    s = ("block_stone", "block_stone")
    blocks = {(i, 0, 0): s for i in range(9)}
    blocks[(0, 0, 1)] = s
    blocks[(8, 0, 1)] = s
    voxels(mb, blocks, 3.0, (-13.5, -1.5, 0.0))
    mb.boxes = [((0, 0, 1.5), (27.0, 3.0, 3.0)), ((-12.0, 0, 4.5), (3.0, 3.0, 3.0)), ((12.0, 0, 4.5), (3.0, 3.0, 3.0))]
    return [mb]


@piece("Rock_Small", "rock", batch=3, front="any")
def rock_small(key, rng, pyr):
    mb = MeshB(key)
    rock(mb, pyr, (2.2, 1.8, 1.3), freq=2)
    mb.shadow = False
    return [mb]


@piece("Rock_Medium", "rock", batch=3, front="any")
def rock_medium(key, rng, pyr):
    mb = MeshB(key)
    rock(mb, pyr, (4.0, 3.2, 2.6), freq=3)
    mb.boxes = [((0, 0, 1.0), (3.4, 2.7, 2.0))]
    return [mb]


@piece("Rock_Boulder", "rock", batch=3, front="any")
def rock_boulder(key, rng, pyr):
    mb = MeshB(key)
    rock(mb, pyr, (6.4, 5.2, 4.4), freq=3)
    mb.boxes = [((0, 0, 1.8), (5.4, 4.4, 3.6))]
    return [mb]


@piece("Grass_Tuft", "plant", batch=3, front="any")
def grass_tuft(key, rng, pyr):
    """Eleven dry autumn blades, both sides of each, about 2 studs tall."""
    mb = MeshB(key)
    for i in range(11):
        a = math.tau * i / 11 + pyr.uniform(-0.25, 0.25)
        r = pyr.uniform(0.05, 0.55)
        base = (math.cos(a) * r, math.sin(a) * r, -0.05)
        lean = (math.cos(a) * pyr.uniform(0.25, 0.5), math.sin(a) * pyr.uniform(0.25, 0.5), 0.0)
        blade(mb, base, lean, pyr.uniform(1.2, 2.1), pyr.uniform(0.28, 0.4), pyr.uniform(0.0, 0.9))
    mb.shadow = False
    return [mb]


@piece("Flowers_Asters", "plant", batch=3, front="any")
def flowers_asters(key, rng, pyr):
    """Six late-summer asters in four colours on grass-green stems, about 1.8 studs tall."""
    mb = MeshB(key)
    for i in range(6):
        a = math.tau * i / 6 + pyr.uniform(-0.3, 0.3)
        r = pyr.uniform(0.2, 0.75)
        bx, by = math.cos(a) * r, math.sin(a) * r
        h = pyr.uniform(1.2, 1.9)
        lean = (math.cos(a) * 0.12, math.sin(a) * 0.12, 0.0)
        blade(mb, (bx, by, -0.05), lean, h, 0.12, pyr.uniform(0.0, 0.3))
        hx_, hy_, hz = bx + lean[0] * h * 0.7, by + lean[1] * h * 0.7, h
        col = (i % 4) / 4.0
        rad = pyr.uniform(0.36, 0.48)
        tilt = Vector((math.cos(a), math.sin(a), 0.0)) * 0.45  # heads lean out and up
        up = (Vector((0.0, 0.0, 1.0)) + tilt).normalized()
        side = up.cross(Vector((1.0, 0.0, 0.0)) if abs(up.x) < 0.9 else Vector((0.0, 1.0, 0.0))).normalized()
        fwd = up.cross(side)
        c0 = Vector((hx_, hy_, hz))
        star = []
        for k in range(12):
            r = rad if k % 2 == 0 else rad * 0.55
            th = math.tau * k / 12
            star.append(c0 + side * (math.cos(th) * r) + fwd * (math.sin(th) * r))
        ring = [mb.vert(p) for p in star]
        top = mb.vert(c0 + up * 0.12)
        for k in range(12):
            mb.face((top, ring[k], ring[(k + 1) % 12]), (uv("petals", col + 0.125, 0.95), uv("petals", col + 0.04, 0.2), uv("petals", col + 0.21, 0.2)))
        under = [mb.vert(p - up * BACK_GAP) for p in star]
        mid = mb.vert(c0 - up * 0.1)
        for k in range(12):
            mb.face((mid, under[(k + 1) % 12], under[k]), (uv("grass", 0.3, 0.3), uv("grass", 0.35, 0.45), uv("grass", 0.25, 0.45)))
    mb.shadow = False
    return [mb]


@piece("Pumpkin_Large", "prop", batch=3, front="any")
def pumpkin_large(key, rng, pyr):
    """A plain harvest pumpkin, no face: 2.8 across, eight ribs, a curled stem."""
    mb = MeshB(key)
    top = ribbed(mb, pyr, (0, 0, 1.0), 1.4, 2.0, ribs=8, per_rib=2, rings=6)
    t = mb.v[top]
    tube(mb, [(t.x, t.y, t.z - 0.05), (t.x + 0.05, t.y, t.z + 0.3), (t.x + 0.25, t.y + 0.05, t.z + 0.5)], [0.17, 0.13, 0.09], n=5, cell="bark", t_range=(0.6, 0.95), cap_end=True)
    mb.boxes = [((0, 0, 1.0), (2.6, 2.6, 2.0))]
    return [mb]


@piece("Pumpkin_Small", "prop", batch=3, front="any")
def pumpkin_small(key, rng, pyr):
    mb = MeshB(key)
    top = ribbed(mb, pyr, (0, 0, 0.62), 0.85, 1.24, ribs=8, per_rib=2, rings=5)
    t = mb.v[top]
    tube(mb, [(t.x, t.y, t.z - 0.03), (t.x + 0.04, t.y, t.z + 0.22), (t.x + 0.16, t.y, t.z + 0.34)], [0.11, 0.08, 0.06], n=5, cell="bark", t_range=(0.6, 0.95), cap_end=True)
    mb.shadow = False
    return [mb]


@piece("Hay_Bale", "prop", batch=3)
def hay_bale(key, rng, pyr):
    """A rounded 4 x 2.4 x 2.4 bale with two twine bands."""
    mb = MeshB(key)
    beam(mb, pyr, (-2.0, 0, 1.15), (2.0, 0, 1.15), 2.4, 2.3, bevel=0.45, cell="hay", caps=(True, True), cap_cell="hay", u0=0.0, studs_per_cell=4.0, support=False)
    mb.boxes = [((0, 0, 1.15), (4.0, 2.4, 2.3))]
    return [mb]


@piece("Leaves_Pile", "plant", batch=3, front="any")
def leaves_pile(key, rng, pyr):
    """A low drift of fallen orange leaves, 3.6 across, for path edges and tree feet."""
    mb = MeshB(key)
    rock(mb, pyr, (3.6, 3.0, 1.5), freq=3, cell="leaf_orange", flat=0.0, sink=0.12, keep_below=False)
    mb.shadow = False
    return [mb]


# ─── Phase two: the rest of the hub (2026-11-05) ─────────────────────────────
# Batches 4 words, 5 mode statues, 6 library and classes hall, 7 garden, shop and upgrades, 8 chest stage, yard and
# walkways, 9 the island's underside and rim. No piece or child is named PortalFace, SpawnLocation, Beam, Coals, Bays,
# Pedestal, Plate, Screen, Statue or BoardGui, ends in PromptAnchor or starts with Board_ or Bay_ (HubDress keeps those).


def tr(px):
    """A trim-sheet row in pixels from the cell's bottom, as a cell t."""
    return px / float(TRIM[-1])


def box(mb, pyr, x0, x1, y0, y1, z0, z1, cell="timber", bevel=0.1, caps=(False, True), support=False, u0=None, studs_per_cell=16.0):
    """An upright bevelled block on a trim sheet (a vertical beam): x across, y deep, the grain running up."""
    cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
    beam(mb, pyr, (cx, cy, z0), (cx, cy, z1), x1 - x0, y1 - y0, up=(0, 1, 0), bevel=bevel, cell=cell, caps=caps, support=support, u0=u0, studs_per_cell=studs_per_cell)


def crisp_box(mb, x0, x1, y0, y1, z0, z1, cell, s=(0.0, 1.0), t=(0.0, 1.0), sides="FBLRT", top_st=None, inset_by=SUPPORT):
    """A hard-edged block of flat faces, each with a support strip (quad_flat), one cell region on every side face.
    sides: F front (-y), B back, L left (-x), R right, T top, D bottom. top_st = (s0, t0, s1, t1) for the top."""
    s0, s1 = s
    t0, t1 = t
    if "F" in sides:
        quad_flat(mb, (x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1), cell, s0, t0, s1, t1, inset_by)
    if "B" in sides:
        quad_flat(mb, (x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1), cell, s0, t0, s1, t1, inset_by)
    if "R" in sides:
        quad_flat(mb, (x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1), cell, s0, t0, s1, t1, inset_by)
    if "L" in sides:
        quad_flat(mb, (x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1), cell, s0, t0, s1, t1, inset_by)
    if "T" in sides:
        a0, b0, a1, b1 = top_st or (s0, t0, s1, t1)
        quad_flat(mb, (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1), cell, a0, b0, a1, b1, inset_by)
    if "D" in sides:
        quad_flat(mb, (x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0), cell, s0, t0, s1, t1, inset_by)


def xform(mb, start, m):
    """Move every vertex added since index start by the 4x4 matrix m (a rotation keeps every face's winding)."""
    for i in range(start, len(mb.v)):
        mb.v[i] = m @ mb.v[i]


def lathe(mb, profile, n=12, cell="stone", s=(0.0, 1.0), t=None, phase=0.0, shape=None, centre=(0.0, 0.0), ellipse=(1.0, 1.0), uvmode=None):
    """Rings about a vertical axis from profile [(r, z), ...]. Listed bottom to top the skin faces out; a run that turns
    inward faces up; one that runs down faces the axis. A ring of radius 0 is one apex. t: a cell t per ring (even 0..1
    by default); shape(theta, i) scales ring i at angle theta. uvmode ("planar", R) maps x, y on the cell instead, the
    cell's centre on the axis and R studs to its edge (discs, lids, faces). Returns the rings' vertex ids."""
    cx, cy = centre
    m = len(profile)
    ts = t if t is not None else [i / (m - 1.0) for i in range(m)]
    rings, pos = [], []
    for i, (r, z) in enumerate(profile):
        if r <= 1e-6:
            v = mb.vert((cx, cy, z))
            rings.append([v] * n)
            pos.append([(0.0, 0.0)] * n)
            continue
        ring, pr = [], []
        for k in range(n):
            th = phase + math.tau * k / n
            rr = r * (shape(th, i) if shape else 1.0)
            dx, dy = math.cos(th) * rr * ellipse[0], math.sin(th) * rr * ellipse[1]
            ring.append(mb.vert((cx + dx, cy + dy, z)))
            pr.append((dx, dy))
        rings.append(ring)
        pos.append(pr)

    def corner(i, k, sk):
        if uvmode:
            R = uvmode[1]
            dx, dy = pos[i][k % n]
            if len(uvmode) > 2:  # ("planar", R, (s0, s1)): the disc maps into that band of the cell's width
                sa, sb = uvmode[2]
                return uv(cell, sa + (sb - sa) * (0.5 + 0.5 * dx / R), 0.5 + 0.5 * dy / R)
            return uv(cell, 0.5 + 0.5 * dx / R, 0.5 + 0.5 * dy / R)
        return uv(cell, s[0] + (s[1] - s[0]) * sk / n, ts[i])

    for i in range(m - 1):
        for k in range(n):
            k2 = (k + 1) % n
            a, b, c, d = rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]
            ua, ub, uc, ud = corner(i, k, k), corner(i, k2, k + 1), corner(i + 1, k2, k + 1), corner(i + 1, k, k)
            if a == b:
                mb.face((a, c, d), (ua, uc, ud))
            elif c == d:
                mb.face((a, b, c), (ua, ub, uc))
            else:
                mb.face((a, b, c, d), (ua, ub, uc, ud))
    return rings


def extrude(mb, outline, y0, y1, cell, uvf, rim_cell=None, rim_t=(0.0, 0.2), support=True):
    """A flat outline in (x, z) as a slab from y0 (the front, facing -y) to y1. uvf(x, z) -> (s, t) on both faces; the rim
    runs round the outline in rim_cell (s by distance, t from front to back). support adds a loop inside the front."""
    pts = [Vector((x, z)) for x, z in outline]
    if signed_area(pts) < 0:
        pts.reverse()
    n = len(pts)
    inner = inset(pts, SUPPORT) if support else pts
    tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in inner]])
    f_out = [mb.vert((p.x, y0, p.y)) for p in pts]
    f_in = [mb.vert((p.x, y0, p.y)) for p in inner] if support else f_out
    back = [mb.vert((p.x, y1, p.y)) for p in pts]
    for a, b, c in tris:
        if (inner[b] - inner[a]).cross(inner[c] - inner[a]) < 0:
            b, c = c, b
        mb.face((f_in[a], f_in[b], f_in[c]), tuple(uv(cell, *uvf(inner[q].x, inner[q].y)) for q in (a, b, c)))
        mb.face((back[a], back[c], back[b]), tuple(uv(cell, *uvf(pts[q].x, pts[q].y)) for q in (a, c, b)))
    if support:
        for k in range(n):
            k2 = (k + 1) % n
            mb.face((f_out[k], f_out[k2], f_in[k2], f_in[k]), tuple(uv(cell, *uvf(q.x, q.y)) for q in (pts[k], pts[k2], inner[k2], inner[k])))
    rc = rim_cell or cell
    total = sum((pts[(k + 1) % n] - pts[k]).length for k in range(n))
    run = 0.0
    for k in range(n):
        k2 = (k + 1) % n
        seg = (pts[k2] - pts[k]).length
        sa, sb = 0.05 + 0.9 * run / total, 0.05 + 0.9 * (run + seg) / total
        run += seg
        mb.face((f_out[k], back[k], back[k2], f_out[k2]), (uv(rc, sa, rim_t[0]), uv(rc, sa, rim_t[1]), uv(rc, sb, rim_t[1]), uv(rc, sb, rim_t[0])))


def orb(mb, centre, radius, cell, s=0.5, t=(0.3, 0.9), freq=1, squash=(1.0, 1.0, 1.0)):
    """A small ball (a knob, a pommel, a snowball): a geodesic sphere, t from its foot to its top."""
    bv, bf = geodesic(freq)
    c = Vector(centre)
    ids = [mb.vert(c + Vector((d.x * radius * squash[0], d.y * radius * squash[1], d.z * radius * squash[2]))) for d in bv]
    for tri in bf:
        mb.face([ids[q] for q in tri], [uv(cell, s + 0.08 * bv[q].x, t[0] + (t[1] - t[0]) * (bv[q].z + 1.0) / 2.0) for q in tri])


def aster_head(mb, c0, up, rad, col):
    """One aster as on Flowers_Asters: a twelve-point star of petals and a green underside a hair behind it."""
    side = up.cross(Vector((1.0, 0.0, 0.0)) if abs(up.x) < 0.9 else Vector((0.0, 1.0, 0.0))).normalized()
    fwd = up.cross(side)
    star = [c0 + side * (math.cos(math.tau * k / 12) * (rad if k % 2 == 0 else rad * 0.55)) + fwd * (math.sin(math.tau * k / 12) * (rad if k % 2 == 0 else rad * 0.55)) for k in range(12)]
    ring = [mb.vert(p) for p in star]
    top = mb.vert(c0 + up * 0.12)
    for k in range(12):
        mb.face((top, ring[k], ring[(k + 1) % 12]), (uv("petals", col + 0.125, 0.95), uv("petals", col + 0.04, 0.2), uv("petals", col + 0.21, 0.2)))
    under = [mb.vert(p - up * BACK_GAP) for p in star]
    mid = mb.vert(c0 - up * 0.1)
    for k in range(12):
        mb.face((mid, under[(k + 1) % 12], under[k]), (uv("grass", 0.3, 0.3), uv("grass", 0.35, 0.45), uv("grass", 0.25, 0.45)))


def region_lean(centre, radius, lean):
    """Shading normals that lean out from centre, only within radius of it (a small canopy inside a bigger mesh)."""
    c = Vector(centre)

    def fn(p, n):
        d = p - c
        if d.length > radius or d.length < 1e-6:
            return n
        return (n * (1.0 - lean) + d.normalized() * lean).normalized()

    return fn


# Words: the same lettering as PLAY and LOCKER, one bevel step, gold faces flat behind a support loop. Every hub word but
# PLAY shares LOCKER's 3.6-stud capitals and 1.2 depth, so the signs read as one set; the two eight-letter words drop to
# 3.2 so they stay about 24 studs wide on a 30-stud front.


def drop_degenerate(mb, eps=1e-6):
    """Remove faces of (almost) no area: collinear points along a straight stem give the tessellator slivers whose normal
    is arbitrary, and an angle-weighted average then flips the shading at that corner (Word_CHESTS's T in the weld
    check). Vertices stay; only the faces go."""
    keep_f, keep_uv, dropped = [], [], 0
    for f, u in zip(mb.f, mb.uv):
        p0 = mb.v[f[0]]
        n = Vector((0.0, 0.0, 0.0))
        for i in range(1, len(f) - 1):
            n += (mb.v[f[i]] - p0).cross(mb.v[f[i + 1]] - p0)
        if n.length * 0.5 < eps:
            dropped += 1
            continue
        keep_f.append(f)
        keep_uv.append(u)
    mb.f, mb.uv = keep_f, keep_uv
    return dropped


def word_piece(key, text, cap, back=True):
    mb = MeshB(key)
    word(mb, text, cap=cap, depth=1.2, steps=1, back=back, robust=True)
    drop_degenerate(mb)
    return [mb]


@piece("Word_CLASSES", "word", batch=4)
def word_classes(key, rng, pyr):
    """CLASSES over the hall door: 3.6-stud capitals, about 23 studs wide."""
    return word_piece(key, "CLASSES", 3.6)


@piece("Word_INDEX", "word", batch=4)
def word_index(key, rng, pyr):
    """INDEX on the library front: 3.6-stud capitals, about 16.5 studs wide."""
    return word_piece(key, "INDEX", 3.6)


@piece("Word_SHOP", "word", batch=4)
def word_shop(key, rng, pyr):
    """SHOP on its stall: 3.6-stud capitals, about 13.6 studs wide."""
    return word_piece(key, "SHOP", 3.6)


@piece("Word_UPGRADES", "word", batch=4)
def word_upgrades(key, rng, pyr):
    """UPGRADES on the forge's stall: 3.2-stud capitals, about 25 studs wide. Eight letters with round G, D and S go over
    the word budget with a back, so this one has none: mount it against a wall or a roof, never free-standing."""
    return word_piece(key, "UPGRADES", 3.2, back=False)


@piece("Word_CHESTS", "word", batch=4)
def word_chests(key, rng, pyr):
    """CHESTS over the chest stage: 3.6-stud capitals, about 20.7 studs wide."""
    return word_piece(key, "CHESTS", 3.6)


@piece("Word_TRAINING", "word", batch=4)
def word_training(key, rng, pyr):
    """TRAINING at the yard's gate: 3.2-stud capitals, about 23.8 studs wide."""
    return word_piece(key, "TRAINING", 3.2)


# Mode statues: one plinth for all six (dressed stone, a gold band, nothing written on it), each mode's icon on top in
# painted colour, as the game's own icons draw it (tools/icons/make_icons.py). Every statue is one mesh with a
# PromptPoint on the plinth's front and a LabelPoint 1.5 above its top; code adds the prompt and the live count.

PLINTH_TOP = 3.9
PLINTH_HALF = 2.2  # the plinth body's half width: its front face is at y = -2.2


def plinth(mb):
    """5.2 square at the foot, 3.9 tall: a dressed-stone step, the body, a gold band and a cap. Every face is flat with a
    support strip, so the edges stay crisp after Roblox's weld."""
    crisp_box(mb, -2.6, 2.6, -2.6, 2.6, 0.0, 0.6, "ashlar", s=(0.0, 1.0), t=(0.0, 0.2), sides="FBLRT", top_st=(0.05, 0.05, 0.95, 0.95))
    crisp_box(mb, -PLINTH_HALF, PLINTH_HALF, -PLINTH_HALF, PLINTH_HALF, 0.6, 3.2, "ashlar", s=(0.0, 1.0), t=(0.2, 1.0), sides="FBLR")
    crisp_box(mb, -2.34, 2.34, -2.34, 2.34, 3.2, 3.5, "gold_face", s=(0.1, 0.9), t=(0.56, 0.74), sides="FBLR")
    crisp_box(mb, -2.45, 2.45, -2.45, 2.45, 3.5, PLINTH_TOP, "ashlar", s=(0.0, 1.0), t=(0.0, 0.17), sides="FBLRT", top_st=(0.05, 0.05, 0.95, 0.95))


def statue(key, pyr, sculpt):
    mb = MeshB(key)
    plinth(mb)
    sculpt(mb, pyr)
    top = max(p.z for p in mb.v)
    mb.points = {"PromptPoint": (0.0, -(PLINTH_HALF + 0.6), 2.5), "LabelPoint": (0.0, 0.0, round(top + 1.5, 3))}
    mb.boxes = [((0.0, 0.0, PLINTH_TOP / 2.0), (5.2, 5.2, PLINTH_TOP))]
    return [mb]


def bed_sculpture(mb, pyr):
    """Bed Wars: the icon's red bed with its white pillow, tilted up 30 degrees on two gold rests so the cover faces the
    plaza, with a tall arched headboard and gold knobs for the silhouette."""
    start = len(mb.v)
    W, L = 3.3, 4.8
    hw, hl = W / 2.0, L / 2.0
    for x in (-hw + 0.22, hw - 0.22):
        for y in (-hl + 0.22, hl - 0.22):
            box(mb, pyr, x - 0.2, x + 0.2, y - 0.2, y + 0.2, 0.0, 0.75, bevel=0.05, caps=(True, False), u0=0.2)
    for x in (-hw + 0.18, hw - 0.18):
        beam(mb, pyr, (x, -hl, 0.62), (x, hl, 0.62), 0.36, 0.5, bevel=0.07, caps=(True, True))
    beam(mb, pyr, (-hw, -hl + 0.12, 1.0), (hw, -hl + 0.12, 1.0), 0.3, 1.0, bevel=0.08, caps=(True, True))
    arch = [(-hw + 0.1, 0.5), (hw - 0.1, 0.5), (hw - 0.1, 2.3)]
    arch += [(math.cos(math.pi * k / 6) * (hw - 0.1), 2.3 + math.sin(math.pi * k / 6) * 0.9) for k in range(1, 6)]
    arch += [(-hw + 0.1, 2.3)]
    extrude(mb, arch, hl - 0.05, hl + 0.25, "timber", lambda x, z: (0.2 + 0.5 * (x + hw) / W, tr(2 + 20 * min(max((z - 0.5) / 2.8, 0.0), 1.0))), rim_t=(tr(32), tr(52)))
    for x in (-hw - 0.05, hw + 0.05):
        box(mb, pyr, x - 0.22, x + 0.22, hl - 0.12, hl + 0.32, 0.0, 3.3, bevel=0.06, caps=(False, True), u0=0.5)
        lathe(mb, [(0.18, 3.3), (0.27, 3.42), (0.25, 3.6), (0.0, 3.74)], n=8, cell="gold_edge", s=(0.55, 0.75), t=[0.4, 0.7, 0.9, 1.0], centre=(x, hl + 0.1))
    prof = [(-hw - 0.06, 0.72), (-hw - 0.09, 1.12), (-hw + 0.04, 1.42), (-hw + 0.45, 1.56), (0.0, 1.62), (hw - 0.45, 1.56), (hw - 0.04, 1.42), (hw + 0.09, 1.12), (hw + 0.06, 0.72)]
    tk = [0.04, 0.14, 0.4, 0.7, 0.86, 0.7, 0.4, 0.14, 0.04]
    ys = [-hl - 0.08, -hl + 0.3, -hl + 1.2, -hl + 2.2, -hl + 3.2, hl - 0.4]
    rows = []
    for i, y in enumerate(ys):
        row = []
        for k, (x, z) in enumerate(prof):
            if i == 0:
                z = z - (0.55 if 0 < k < len(prof) - 1 else 0.1)  # the cover falls over the footboard
            elif i < len(ys) - 1:
                z += 0.04 * math.sin(i * 1.7 + k * 0.9)
            row.append(mb.vert((x, y, z)))
        rows.append(row)
    for i in range(len(ys) - 1):
        for k in range(len(prof) - 1):
            sa, sb = 0.1 + 0.7 * i / (len(ys) - 1), 0.1 + 0.7 * (i + 1) / (len(ys) - 1)
            mb.face((rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]), (uv("velvet", sa, tk[k]), uv("velvet", sa, tk[k + 1]), uv("velvet", sb, tk[k + 1]), uv("velvet", sb, tk[k])))
    pf = len(mb.f)
    orb(mb, (0.0, hl - 0.85, 1.86), 1.0, "linen", s=0.5, t=(0.1, 0.9), freq=2, squash=(1.25, 0.5, 0.3))
    fix_winding(mb, pf, (0.0, hl - 0.85, 1.86))
    m = Matrix.Translation((0.0, -hl, 0.0)) @ Matrix.Rotation(math.radians(30.0), 4, "X") @ Matrix.Translation((0.0, hl, 0.0))
    xform(mb, start, m)
    ys_ = [mb.v[i].y for i in range(start, len(mb.v))]
    zs_ = [mb.v[i].z for i in range(start, len(mb.v))]
    shift = Matrix.Translation((0.0, -(min(ys_) + max(ys_)) / 2.0, PLINTH_TOP - min(zs_) - 0.03))
    xform(mb, start, shift)
    for x in (-hw + 0.22, hw - 0.22):
        p = shift @ (m @ Vector((x, hl - 0.22, 0.0)))
        lathe(mb, [(0.36, PLINTH_TOP - 0.02), (0.38, PLINTH_TOP + 0.12), (0.2, PLINTH_TOP + 0.24), (0.17, p.z - 0.14), (0.27, p.z + 0.02), (0.0, p.z + 0.02)], n=8, cell="gold_edge", s=(0.5, 0.8), t=[0.2, 0.45, 0.6, 0.8, 0.95, 1.0], centre=(p.x, p.y))


def sky_island_sculpture(mb, pyr):
    """Sky Wars: a little island floating 0.4 above the plinth, green turf as on the icon over strata of earth and rock,
    an orange autumn tree and a chest with a gold band."""
    zt = PLINTH_TOP + 3.3
    R = 2.3
    ph = [pyr.uniform(0.0, math.tau) for _ in range(2)]

    def lumpy(th, i):
        return 1.0 + 0.09 * math.sin(3 * th + ph[0]) + 0.05 * math.sin(5 * th + ph[1])

    lathe(mb, [(0.0, zt - 2.9), (0.45, zt - 2.4), (1.05, zt - 1.75), (1.65, zt - 1.05), (2.1, zt - 0.5), (R, zt - 0.12), (R + 0.05, zt)], n=14, cell="cliff", t=[0.04, 0.2, 0.4, 0.58, 0.74, 0.88, 0.97], shape=lumpy)
    lathe(mb, [(R + 0.05, zt), (R - 0.25, zt + 0.17), (1.2, zt + 0.25), (0.0, zt + 0.29)], n=14, cell="turf", shape=lumpy, uvmode=("planar", R + 0.2))
    tx, ty = -0.55, 0.45
    tube(mb, [(tx, ty, zt + 0.1), (tx + 0.06, ty, zt + 1.1), (tx + 0.12, ty - 0.04, zt + 2.0)], [0.3, 0.22, 0.16], n=6, cell="bark", t_range=(0.3, 1.0))
    tube(mb, [(tx + 0.08, ty, zt + 1.3), (tx + 0.6, ty - 0.1, zt + 1.85), (tx + 0.85, ty - 0.12, zt + 2.2)], [0.13, 0.09, 0.05], n=5, cell="bark", t_range=(0.55, 1.0))
    cz = zt + 2.7
    puffs = [
        Puff((tx + 0.5, ty - 0.2, cz - 0.15), 0.95, 0.85, 0.6, pyr.uniform(0, 6.3)),
        Puff((tx - 0.5, ty + 0.1, cz - 0.1), 0.9, 0.8, 0.6, pyr.uniform(0, 6.3)),
        Puff((tx + 0.05, ty + 0.55, cz), 0.85, 0.8, 0.55, pyr.uniform(0, 6.3)),
        Puff((tx + 0.05, ty - 0.1, cz + 0.6), 0.85, 0.75, 0.55, pyr.uniform(0, 6.3)),
    ]
    core = Puff((tx, ty, cz), 0.9, 0.7, 0.5, 1.0, core=True)
    cluster_canopy(mb, pyr, puffs, core, "leaf_orange", freq=2, set_normals=False)
    mb.normal_fn = region_lean((tx, ty, cz), 2.2, 0.18)
    cs = len(mb.v)
    beam(mb, pyr, (-0.62, 0.0, 0.36), (0.62, 0.0, 0.36), 0.84, 0.72, bevel=0.06, caps=(True, True), u0=0.1)
    beam(mb, pyr, (-0.66, 0.0, 0.86), (0.66, 0.0, 0.86), 0.9, 0.34, bevel=0.12, caps=(True, True), u0=0.5)
    crisp_box(mb, -0.67, 0.67, -0.47, 0.47, 0.66, 0.74, "gold_face", s=(0.2, 0.8), t=(0.6, 0.72), sides="FBLR")
    crisp_box(mb, -0.14, 0.14, -0.5, -0.44, 0.44, 0.8, "gold_face", s=(0.3, 0.7), t=(0.5, 0.75), sides="F")
    xform(mb, cs, Matrix.Translation((0.95, -0.85, zt + 0.2)) @ Matrix.Rotation(math.radians(-20.0), 4, "Z"))


def sword(mb):
    """A sword standing on its pommel along +z, 6.4 long: gold pommel and guard, dark grip, a broad steel blade of
    diamond section with a bright ridge (broad, so it reads from 40 studs)."""
    orb(mb, (0.0, 0.0, 0.14), 0.22, "gold_face", s=0.5, t=(0.45, 0.8))
    tube(mb, [(0, 0, 0.28), (0, 0, 0.7), (0, 0, 1.12)], [0.14, 0.13, 0.15], n=6, cell="bark", t_range=(0.3, 0.9))
    beam(mb, None, (-1.0, 0.0, 1.2), (1.0, 0.0, 1.2), 0.32, 0.22, bevel=0.06, cell="gold_edge", caps=(True, True), u0=0.4, studs_per_cell=4.0)
    hw, ht = 0.34, 0.08
    z0, z1, tip = 1.3, 5.75, 6.4

    def ring(z, sc):
        return [mb.vert(p) for p in ((-hw * sc, 0.0, z), (0.0, -ht * sc, z), (hw * sc, 0.0, z), (0.0, ht * sc, z))]

    r0, r1 = ring(z0, 1.0), ring(z1, 0.9)
    apex = mb.vert((0.0, 0.0, tip))
    ss = [0.0, 0.5, 1.0, 0.5]
    for k in range(4):
        k2 = (k + 1) % 4
        mb.face((r0[k], r0[k2], r1[k2], r1[k]), (uv("steel", ss[k], 0.05), uv("steel", ss[k2], 0.05), uv("steel", ss[k2], 0.85), uv("steel", ss[k], 0.85)))
        mb.face((r1[k], r1[k2], apex), (uv("steel", ss[k], 0.85), uv("steel", ss[k2], 0.85), uv("steel", 0.5, 1.0)))


def duels_sculpture(mb, pyr):
    """Duels: the icon's two crossed swords, points up and hilts at the foot, crossed in front of a round blue shield with
    a gold ring and boss (tilted back 10 degrees), so the X reads against the shield from across the plaza."""
    for side, y in ((-1, -0.5), (1, -0.64)):
        s0 = len(mb.v)
        sword(mb)
        xform(mb, s0, Matrix.Translation((-side * 1.9, y, PLINTH_TOP + 0.14)) @ Matrix.Rotation(math.radians(side * 36.0), 4, "Y"))
    s0 = len(mb.v)
    R = 1.65
    lathe(mb, [(R, -0.15), (R, 0.15)], n=16, cell="iron", t=[0.2, 0.5])
    lathe(mb, [(R, 0.15), (R - 0.08, 0.23), (R - 0.3, 0.23), (R - 0.36, 0.15)], n=16, cell="iron", t=[0.5, 0.85, 0.95, 0.6])
    lathe(mb, [(R - 0.36, 0.15), (R - 0.41, 0.15), (0.53, 0.15), (0.48, 0.15)], n=16, cell="shield", uvmode=("planar", R - 0.36))
    lathe(mb, [(0.48, 0.15), (0.44, 0.2), (0.36, 0.36), (0.2, 0.46), (0.0, 0.5)], n=16, cell="gold_face", s=(0.3, 0.7), t=[0.45, 0.6, 0.72, 0.78, 0.8])
    lathe(mb, [(0.0, -0.15), (R, -0.15)], n=16, cell="timber", uvmode=("planar", R))
    xform(mb, s0, Matrix.Translation((0.0, 0.2, PLINTH_TOP + 2.6)) @ Matrix.Rotation(math.radians(80.0), 4, "X"))


def tnt_sculpture(mb, pyr):
    """TNT Run: the icon's red TNT block (white band, three dark marks, no letters) with its fuse, on a three-by-three
    floor of the game's stone blocks with one already fallen and one tipping."""
    tile, gap, th = 1.52, 0.07, 0.55
    h = tile / 2.0
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            if (i, j) == (1, -1):
                continue
            s0 = len(mb.v)
            crisp_box(mb, -h, h, -h, h, 0.0, th, "block_stone", s=(0.0, 0.5), t=(0.0, th / 3.0), sides="FBLRT", top_st=(0.0, 0.0, 0.5, 0.5))
            x, y = i * (tile + gap), j * (tile + gap)
            m = Matrix.Translation((x, y, PLINTH_TOP))
            if (i, j) == (-1, 1):
                m = Matrix.Translation((x, y, PLINTH_TOP - 0.28)) @ Matrix.Rotation(math.radians(14.0), 4, "X") @ Matrix.Rotation(math.radians(-9.0), 4, "Y")
            xform(mb, s0, m)
    s0 = len(mb.v)
    c = 1.8
    crisp_box(mb, -c, c, -c, c, 0.0, 2 * c, "tnt", s=(0.0, 0.5), t=(0.0, 1.0), sides="FBLRT", top_st=(0.5, 0.0, 1.0, 1.0))
    tube(mb, [(0.25, 0.2, 2 * c - 0.05), (0.32, 0.24, 2 * c + 0.45), (0.55, 0.3, 2 * c + 0.82)], [0.09, 0.08, 0.06], n=5, cell="bark", t_range=(0.4, 0.9))
    orb(mb, (0.58, 0.31, 2 * c + 0.9), 0.13, "gold_face", s=0.5, t=(0.7, 0.8))
    xform(mb, s0, Matrix.Translation((0.0, 0.05, PLINTH_TOP + th)) @ Matrix.Rotation(math.radians(14.0), 4, "Z"))


def spleef_sculpture(mb, pyr):
    """Spleef: the icon's shovel (dark handle, steel blade) stuck in a stack of the game's snow blocks, two snowballs."""
    s = ("snow", "snow")
    voxels(mb, {(0, 0, 0): s, (1, 0, 0): s, (0, 1, 0): s, (1, 1, 0): s, (1, 1, 1): s}, 2.1, (-2.1, -2.1, PLINTH_TOP))
    orb(mb, (-1.0, -1.0, PLINTH_TOP + 2.1 + 0.33), 0.38, "snow", s=0.5, t=(0.3, 0.7), freq=1)
    orb(mb, (-0.3, -1.5, PLINTH_TOP + 2.1 + 0.26), 0.3, "snow", s=0.4, t=(0.3, 0.7), freq=1)
    s0 = len(mb.v)
    blade = [(-0.6, 0.35), (0.6, 0.35), (0.64, -0.5), (0.0, -1.25), (-0.64, -0.5)]
    extrude(mb, blade, -0.05, 0.05, "steel", lambda x, z: (0.5 + 0.4 * x, 0.2 + 0.5 * (z + 1.25) / 1.6), rim_t=(0.1, 0.2), support=False)
    lathe(mb, [(0.2, 0.25), (0.19, 0.55)], n=6, cell="steel", t=[0.4, 0.6])
    tube(mb, [(0, 0, 0.45), (0, 0, 1.5), (0, 0, 2.55)], [0.16, 0.15, 0.16], n=6, cell="bark", t_range=(0.25, 0.95))
    beam(mb, None, (-0.45, 0.0, 2.64), (0.45, 0.0, 2.64), 0.26, 0.24, bevel=0.05, caps=(True, True), u0=0.6)
    xform(mb, s0, Matrix.Translation((0.95, 0.85, PLINTH_TOP + 4.2 + 0.55)) @ Matrix.Rotation(math.radians(16.0), 4, "X") @ Matrix.Rotation(math.radians(-20.0), 4, "Y"))


def magnifier_sculpture(mb, pyr):
    """Murder Mystery: the icon's magnifying glass (steel rim, pale blue lens with a glint, dark handle) standing on its
    handle and leaning back, with a detective's felt hat at its foot. No weapon."""
    s0 = len(mb.v)
    lathe(mb, [(0.0, -0.02), (0.2, 0.02), (0.23, 0.12), (0.19, 0.2)], n=8, cell="gold_edge", s=(0.5, 0.8), t=[0.4, 0.6, 0.8, 0.9])
    tube(mb, [(0, 0, 0.18), (0, 0, 1.2), (0, 0, 2.25)], [0.19, 0.16, 0.19], n=8, cell="bark", t_range=(0.2, 0.95))
    lathe(mb, [(0.19, 2.2), (0.27, 2.3), (0.27, 2.52), (0.21, 2.62)], n=8, cell="gold_edge", s=(0.5, 0.8), t=[0.5, 0.7, 0.9, 0.95])
    Rm, rr, M, N = 1.55, 0.21, 18, 6
    zc = 2.62 + Rm
    grid_ids = []
    for i in range(M):
        phi = math.tau * i / M
        nrm = Vector((math.sin(phi), 0.0, -math.cos(phi)))
        cc = Vector((0.0, 0.0, zc)) + nrm * Rm
        grid_ids.append([mb.vert(cc + (nrm * math.cos(math.tau * j / N) + Vector((0.0, 1.0, 0.0)) * math.sin(math.tau * j / N)) * rr) for j in range(N)])

    def ring_uv(i, j):
        psi = math.tau * j / N
        off = (psi - 1.5 * math.pi + math.pi) % math.tau - math.pi  # 0 on the front of the rim
        return uv("steel", 0.5 + 0.45 * abs(off) / math.pi, fold(math.tau * i / M))

    for i in range(M):
        i2 = (i + 1) % M
        for j in range(N):
            j2 = (j + 1) % N
            mb.face((grid_ids[i][j], grid_ids[i][j2], grid_ids[i2][j2], grid_ids[i2][j]), (ring_uv(i, j), ring_uv(i, j + 1), ring_uv(i + 1, j + 1), ring_uv(i + 1, j)))
    Rl = 1.4
    for side, yy in ((-1, -0.035), (1, 0.035)):
        cid = mb.vert((0.0, yy, zc))
        ring = [mb.vert((math.sin(math.tau * k / M) * Rl, yy, zc - math.cos(math.tau * k / M) * Rl)) for k in range(M)]
        g = [uv("glass", 0.5 + 0.5 * math.sin(math.tau * k / M), 0.5 - 0.5 * math.cos(math.tau * k / M)) for k in range(M)]
        gc = uv("glass", 0.5, 0.5)
        for k in range(M):
            k2 = (k + 1) % M
            if side < 0:
                mb.face((cid, ring[k], ring[k2]), (gc, g[k], g[k2]))
            else:
                mb.face((cid, ring[k2], ring[k]), (gc, g[k2], g[k]))
    xform(mb, s0, Matrix.Translation((0.55, 0.55, PLINTH_TOP)) @ Matrix.Rotation(math.radians(12.0), 4, "Z") @ Matrix.Rotation(math.radians(-8.0), 4, "X") @ Matrix.Rotation(math.radians(-9.0), 4, "Y"))
    s0 = len(mb.v)
    lathe(mb, [(0.82, 0.0), (1.12, 0.03), (1.27, 0.11), (1.28, 0.16), (1.12, 0.12), (0.84, 0.1)], n=14, cell="felt", t=[0.02, 0.05, 0.08, 0.1, 0.07, 0.04])
    lathe(mb, [(0.84, 0.1), (0.85, 0.38), (0.8, 0.7), (0.72, 0.92), (0.45, 1.0), (0.2, 0.93), (0.0, 0.91)], n=14, cell="felt", t=[0.13, 0.29, 0.45, 0.65, 0.85, 0.95, 1.0])
    xform(mb, s0, Matrix.Translation((-1.12, -1.02, PLINTH_TOP + 0.02)) @ Matrix.Rotation(math.radians(-25.0), 4, "Z") @ Matrix.Rotation(math.radians(6.0), 4, "Y"))


@piece("ModeStatue_BedWars", "statue", batch=5)
def mode_statue_bedwars(key, rng, pyr):
    return statue(key, pyr, bed_sculpture)


@piece("ModeStatue_SkyWars", "statue", batch=5)
def mode_statue_skywars(key, rng, pyr):
    return statue(key, pyr, sky_island_sculpture)


@piece("ModeStatue_Duels", "statue", batch=5)
def mode_statue_duels(key, rng, pyr):
    return statue(key, pyr, duels_sculpture)


@piece("ModeStatue_TNTRun", "statue", batch=5)
def mode_statue_tntrun(key, rng, pyr):
    return statue(key, pyr, tnt_sculpture)


@piece("ModeStatue_Spleef", "statue", batch=5)
def mode_statue_spleef(key, rng, pyr):
    return statue(key, pyr, spleef_sculpture)


@piece("ModeStatue_MurderMystery", "statue", batch=5)
def mode_statue_murdermystery(key, rng, pyr):
    return statue(key, pyr, magnifier_sculpture)


# Library and classes hall (batch 6).


@piece("Bookshelf_Tall", "building", batch=6)
def bookshelf_tall(key, rng, pyr):
    """A library shelf 6 wide, 1.6 deep and 9 tall: timber sides, crown and plinth, three shelves and four rows of book
    spines (painted: gold bands, no titles). Its back is open to a wall."""
    mb = MeshB(key)
    W, D, H = 6.0, 1.6, 9.0
    hw, hd = W / 2.0, D / 2.0
    for x in (-hw + 0.2, hw - 0.2):
        box(mb, pyr, x - 0.2, x + 0.2, -hd, hd, 0.5, H - 0.5, bevel=0.06, caps=(False, False))
    beam(mb, pyr, (-hw - 0.15, -0.05, H - 0.25), (hw + 0.15, -0.05, H - 0.25), D + 0.2, 0.5, bevel=0.1, caps=(True, True))
    beam(mb, pyr, (-hw - 0.05, 0.0, 0.25), (hw + 0.05, 0.0, 0.25), D + 0.1, 0.5, bevel=0.08, caps=(True, True))
    for z in (2.55, 4.7, 6.85):
        beam(mb, pyr, (-hw + 0.4, 0.0, z), (hw - 0.4, 0.0, z), D - 0.1, 0.18, bevel=0.0)
    yb, yf = hd - 0.06, -hd + 0.28
    x0, x1 = -hw + 0.4, hw - 0.4
    quad(mb, (x0, yb, 0.5), (x1, yb, 0.5), (x1, yb, H - 0.5), (x0, yb, H - 0.5), "books", 0.3, 0.985, 0.7, 0.995)
    for i, (z0, z1) in enumerate(((0.5, 2.46), (2.64, 4.61), (4.79, 6.76), (6.94, 8.5))):
        top = z0 + min(z1 - z0, 1.85)
        sa, sb = (0.0, 1.0) if i % 2 == 0 else (1.0, 0.0)
        quad(mb, (x0, yf, z0), (x1, yf, z0), (x1, yf, top), (x0, yf, top), "books", sa, 0.0, sb, 1.0)
        # the books' top starts a hair behind their front, so the two faces share no corner and Roblox cannot weld them
        quad(mb, (x0, yf + 0.03, top), (x1, yf + 0.03, top), (x1, yb - 0.02, top), (x0, yb - 0.02, top), "books", 0.3, 0.985, 0.7, 0.995)
    mb.boxes = [((0.0, 0.0, H / 2.0), (W + 0.3, D + 0.2, H))]
    return [mb]


@piece("Book_Stack", "prop", batch=6, front="any")
def book_stack(key, rng, pyr):
    """Four books lying a little askew, for lecterns, shelves and tables: coloured covers, a spine each, cream pages."""
    mb = MeshB(key)
    covers = [("velvet", 0.2, 0.45), ("cloth_blue", 0.13, 0.3), ("cloth_green", 0.13, 0.3), ("cloth_gold", 0.13, 0.3)]
    z = 0.0
    for i, (w, d, h, yaw) in enumerate(((1.7, 1.25, 0.32, 0.0), (1.55, 1.15, 0.28, 9.0), (1.6, 1.2, 0.34, -6.0), (1.35, 1.0, 0.26, 14.0))):
        s0 = len(mb.v)
        cell, cs, ct = covers[i]
        a, b = w / 2.0, d / 2.0
        quad(mb, (-a, -b, h), (a, -b, h), (a, b, h), (-a, b, h), cell, cs, ct, cs + 0.1, ct + 0.1)
        sb = 0.1 + 0.2 * i
        mb.face([mb.vert(p) for p in ((-a, -b, 0.0), (a, -b, 0.0), (a, -b, h), (-a, -b, h))], (uv("books", sb, 0.2), uv("books", sb, 0.7), uv("books", sb + 0.04, 0.7), uv("books", sb + 0.04, 0.2)))
        quad(mb, (a, b, 0.0), (-a, b, 0.0), (-a, b, h), (a, b, h), "paper", 0.1, 0.1, 0.9, 0.9)
        quad(mb, (a, -b, 0.0), (a, b, 0.0), (a, b, h), (a, -b, h), "paper", 0.1, 0.1, 0.9, 0.9)
        quad(mb, (-a, b, 0.0), (-a, -b, 0.0), (-a, -b, h), (-a, b, h), "paper", 0.1, 0.1, 0.9, 0.9)
        xform(mb, s0, Matrix.Translation((0.0, 0.0, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))
        z += h
    mb.shadow = False
    return [mb]


@piece("Lectern_Open", "prop", batch=6)
def lectern_open(key, rng, pyr):
    """A reading stand 3.9 tall for the library: crossed feet, a post, a sloped desk and an open book (ruled pages)."""
    mb = MeshB(key)
    beam(mb, pyr, (-1.1, 0.0, 0.17), (1.1, 0.0, 0.17), 0.36, 0.34, bevel=0.06, caps=(True, True))
    beam(mb, pyr, (0.0, -0.9, 0.17), (0.0, 0.9, 0.17), 0.36, 0.34, bevel=0.06, caps=(True, True))
    box(mb, pyr, -0.28, 0.28, -0.28, 0.28, 0.34, 3.3, bevel=0.08, caps=(False, False), u0=0.3)
    s0 = len(mb.v)
    beam(mb, pyr, (-1.1, 0.0, 0.0), (1.1, 0.0, 0.0), 1.5, 0.14, bevel=0.05, caps=(True, True))
    beam(mb, pyr, (-1.05, -0.78, 0.12), (1.05, -0.78, 0.12), 0.1, 0.16, bevel=0.0)
    quad(mb, (-1.0, -0.68, 0.075), (1.0, -0.68, 0.075), (1.0, 0.66, 0.075), (-1.0, 0.66, 0.075), "velvet", 0.2, 0.4, 0.3, 0.5)
    for side in (-1, 1):
        rows = []
        for r in range(3):
            f = r / 2.0
            y = -0.62 + 1.22 * f
            row = []
            for c in range(4):
                g = c / 3.0
                zz = 0.09 + 0.12 * math.sin(math.pi * g) ** 0.7 * (1.0 - 0.3 * g) + 0.02 * g
                row.append((mb.vert((side * (0.03 + 0.92 * g), y, zz)), uv("paper", 0.5 + side * 0.47 * g, 0.08 + 0.84 * f)))
            rows.append(row)
        for r in range(2):
            for c in range(3):
                q = [rows[r][c], rows[r][c + 1], rows[r + 1][c + 1], rows[r + 1][c]]
                if side < 0:
                    q = [q[0], q[3], q[2], q[1]]
                mb.face([v for v, _ in q], [u for _, u in q])
    xform(mb, s0, Matrix.Translation((0.0, 0.0, 3.55)) @ Matrix.Rotation(math.radians(26.0), 4, "X"))
    mb.boxes = [((0.0, 0.0, 1.8), (1.4, 1.4, 3.6))]
    return [mb]


@piece("Candle_Cluster", "light", batch=6, front="any")
def candle_cluster(key, rng, pyr):
    """Three ivory candles of three heights in a gold dish, 1.7 tall; the flames are one Neon mesh
    (Candle_Cluster_Pane) with a Glow light. Light only: no smoke or sparks."""
    mb = MeshB(key)
    lathe(mb, [(0.25, 0.0), (0.86, 0.04), (0.96, 0.16), (0.9, 0.24), (0.8, 0.2), (0.0, 0.2)], n=10, cell="gold_edge", s=(0.45, 0.85), t=[0.3, 0.5, 0.8, 0.95, 0.7, 0.5])
    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    pane.neon_colour = "#FFC46B"
    for x, y, h, r in ((0.0, 0.14, 1.25, 0.2), (0.44, -0.2, 0.95, 0.18), (-0.42, -0.14, 0.72, 0.19)):
        lathe(mb, [(r, 0.18), (r * 0.98, h - 0.12), (r * 1.06, h - 0.06), (r * 0.9, h), (r * 0.3, h - 0.03), (0.0, h - 0.04)], n=8, cell="wax", t=[0.05, 0.8, 0.88, 0.95, 0.98, 1.0], centre=(x, y))
        lo, hi = pane.vert((x, y, h + 0.04)), pane.vert((x, y, h + 0.5))
        ring = [pane.vert((x + math.cos(math.tau * k / 6) * 0.085, y + math.sin(math.tau * k / 6) * 0.085, h + 0.17)) for k in range(6)]
        for k in range(6):
            k2 = (k + 1) % 6
            pane.face((ring[k], ring[k2], hi), ((0, 0),) * 3)
            pane.face((ring[k2], ring[k], lo), ((0, 0),) * 3)
    pane.light = {"range": 8, "brightness": 1.2, "color": "#FFC46B"}
    mb.shadow = False
    return [mb, pane]


@piece("Pillar_Stone", "building", batch=6, front="any")
def pillar_stone(key, rng, pyr):
    """A dressed-stone pillar 11.8 tall for the classes hall's front: a square foot, a shaft of stone courses, a gold band
    under a two-step capital."""
    mb = MeshB(key)
    box(mb, pyr, -1.4, 1.4, -1.4, 1.4, 0.0, 0.9, cell="stone", bevel=0.15, caps=(False, True), u0=0.0, studs_per_cell=12.0)
    box(mb, pyr, -1.0, 1.0, -1.0, 1.0, 0.9, 10.6, cell="stone", bevel=0.18, caps=(False, False), support=True, u0=0.1, studs_per_cell=12.0)
    crisp_box(mb, -1.06, 1.06, -1.06, 1.06, 9.55, 9.9, "gold_face", s=(0.1, 0.9), t=(0.56, 0.74), sides="FBLR")
    box(mb, pyr, -1.35, 1.35, -1.35, 1.35, 10.6, 11.35, cell="stone", bevel=0.15, caps=(True, True), u0=0.5, studs_per_cell=12.0)
    box(mb, pyr, -1.5, 1.5, -1.5, 1.5, 11.35, 11.8, cell="stone", bevel=0.12, caps=(True, True), u0=0.7, studs_per_cell=12.0)
    mb.boxes = [((0.0, 0.0, 5.9), (2.8, 2.8, 11.8))]
    return [mb]


@piece("Arch_Timber", "building", batch=6)
def arch_timber(key, rng, pyr):
    """An entrance arch about 10.5 wide and 11.6 tall to frame a door or a stall: two posts on stone feet, a lintel with
    knee braces and a little shingled roof. The opening is 7.6 wide and 9.3 tall."""
    mb = MeshB(key)
    for x in (-4.4, 4.4):
        box(mb, pyr, x - 0.85, x + 0.85, -0.85, 0.85, 0.0, 0.9, cell="stone", bevel=0.15, caps=(False, True), u0=0.2, studs_per_cell=12.0)
        box(mb, pyr, x - 0.6, x + 0.6, -0.6, 0.6, 0.9, 9.4, bevel=0.16, caps=(False, False), support=True, u0=0.25)
        sgn = 1.0 if x > 0 else -1.0
        beam(mb, pyr, (x - sgn * 0.55, 0.0, 7.3), (x - sgn * 2.1, 0.0, 9.35), 0.5, 0.55, up=(0, 1, 0), bevel=0.08)
    beam(mb, pyr, (-5.6, 0.0, 9.95), (5.6, 0.0, 9.95), 1.1, 1.2, bevel=0.15, caps=(True, True), support=True, u0=0.05)
    xa, xb, ye, ze, zr = -5.9, 5.9, 1.3, 10.6, 11.45
    quad(mb, (xa, -ye, ze), (xb, -ye, ze), (xb, 0.0, zr), (xa, 0.0, zr), "shingle", 0.0, 0.004, 1.0, 0.4)
    quad(mb, (xb, ye, ze), (xa, ye, ze), (xa, 0.0, zr), (xb, 0.0, zr), "shingle", 0.0, 0.004, 1.0, 0.4)
    quad(mb, (xa, ye, ze - 0.02), (xb, ye, ze - 0.02), (xb, -ye, ze - 0.02), (xa, -ye, ze - 0.02), "timber", 0.1, tr(62), 0.6, tr(82))
    for x, flip in ((xa, False), (xb, True)):
        p = [(x, ye, ze), (x, -ye, ze), (x, 0.0, zr)]
        if flip:
            p = [p[1], p[0], p[2]]
        mb.face([mb.vert(q) for q in p], (uv("timber", 0.3, tr(62)), uv("timber", 0.4, tr(62)), uv("timber", 0.35, tr(80))))
    beam(mb, pyr, (xa - 0.1, 0.0, zr + 0.05), (xb + 0.1, 0.0, zr + 0.05), 0.36, 0.34, bevel=0.06, caps=(True, True))
    mb.boxes = [((-4.4, 0.0, 4.7), (1.7, 1.7, 9.4)), ((4.4, 0.0, 4.7), (1.7, 1.7, 9.4))]
    return [mb]


def wooden_sword(mb):
    """A practice sword of plain timber, 3.1 long, with a round blunt end: no edge, no point."""
    blade = [(-0.21, 0.55), (0.21, 0.55), (0.21, 2.9), (0.15, 3.04), (0.0, 3.1), (-0.15, 3.04), (-0.21, 2.9)]
    extrude(mb, blade, -0.06, 0.06, "timber", lambda x, z: (0.2 + 0.6 * z / 3.1, tr(2 + 20 * (x + 0.21) / 0.42)), rim_t=(tr(32), tr(52)), support=False)
    beam(mb, None, (-0.45, 0.0, 0.5), (0.45, 0.0, 0.5), 0.24, 0.16, bevel=0.0, caps=(True, True), u0=0.7)
    tube(mb, [(0, 0, 0.0), (0, 0, 0.45)], [0.09, 0.09], n=5, cell="bark", t_range=(0.4, 0.8))


@piece("Weapon_Rack", "prop", batch=6)
def weapon_rack(key, rng, pyr):
    """A training rack 4.9 wide: two wooden practice swords with round ends and two quarterstaffs. Nothing sharp."""
    mb = MeshB(key)
    for x in (-2.2, 2.2):
        box(mb, pyr, x - 0.22, x + 0.22, -0.3, 0.3, 0.3, 4.0, bevel=0.06, caps=(False, False), u0=0.2)
        beam(mb, pyr, (x, -0.65, 0.15), (x, 0.65, 0.15), 0.5, 0.3, bevel=0.0, caps=(True, True))
    beam(mb, pyr, (-2.0, 0.0, 3.55), (2.0, 0.0, 3.55), 0.5, 0.26, bevel=0.06)
    beam(mb, pyr, (-2.0, 0.05, 0.85), (2.0, 0.05, 0.85), 0.6, 0.22, bevel=0.06)
    for x, lean in ((-1.35, 7.0), (-0.55, -5.0)):
        s0 = len(mb.v)
        wooden_sword(mb)
        xform(mb, s0, Matrix.Translation((x, 0.05, 0.96)) @ Matrix.Rotation(math.radians(lean), 4, "Y") @ Matrix.Rotation(math.radians(-6.0), 4, "X"))
    for x, lean in ((0.65, 4.0), (1.45, -6.0)):
        s0 = len(mb.v)
        tube(mb, [(0, 0, 0.0), (0, 0, 2.0), (0, 0, 3.9)], [0.11, 0.12, 0.1], n=5, cell="bark", t_range=(0.3, 1.0), cap_end=True)
        xform(mb, s0, Matrix.Translation((x, 0.05, 0.96)) @ Matrix.Rotation(math.radians(lean), 4, "Y"))
    mb.boxes = [((0.0, 0.0, 2.0), (4.9, 1.4, 4.0))]
    return [mb]


@piece("Banner_Blue", "building", batch=6)
def banner_blue(key, rng, pyr):
    """Banner_Red's build in blue and gold; its cloth is Banner_Blue_Cloth, with the Hinge, so it sways like the red."""
    return banner_build(key, pyr, "cloth_blue")


@piece("Banner_Green", "building", batch=6)
def banner_green(key, rng, pyr):
    """Banner_Red's build in green and gold (Banner_Green_Cloth)."""
    return banner_build(key, pyr, "cloth_green")


@piece("Banner_Gold", "building", batch=6)
def banner_gold(key, rng, pyr):
    """Banner_Red's build in gold with a red border and device (Banner_Gold_Cloth)."""
    return banner_build(key, pyr, "cloth_gold")


# Garden, shop and upgrades (batch 7).


@piece("Bench_Wood", "prop", batch=7)
def bench_wood(key, rng, pyr):
    """A garden bench 5 wide: three seat planks at 1.6, trestle legs, a back of two planks leaning back a little."""
    mb = MeshB(key)
    for y in (-0.48, 0.0, 0.48):
        beam(mb, pyr, (-2.5, y, 1.52), (2.5, y, 1.52), 0.44, 0.16, bevel=0.05, caps=(True, True), support=False)
    for x in (-1.9, 1.9):
        for y0, y1 in ((-0.62, -0.5), (0.62, 0.5)):
            beam(mb, pyr, (x, y0, 0.0), (x, y1, 1.44), 0.3, 0.34, up=(0, 1, 0), bevel=0.0, caps=(False, True))
        beam(mb, pyr, (x, -0.6, 0.7), (x, 0.6, 0.7), 0.24, 0.2, bevel=0.0)
        beam(mb, pyr, (x, 0.62, 1.44), (x, 0.92, 3.1), 0.26, 0.26, up=(1, 0, 0), bevel=0.0, caps=(False, True))
    for z in (2.25, 2.85):
        y = 0.62 + (z - 1.44) * 0.3 / 1.66 + 0.18
        beam(mb, pyr, (-2.45, y, z), (2.45, y, z), 0.14, 0.36, bevel=0.04, caps=(True, True), support=False)
    mb.boxes = [((0.0, 0.0, 0.8), (5.0, 1.5, 1.6))]
    return [mb]


@piece("Well_Stone", "building", batch=7, front="any")
def well_stone(key, rng, pyr):
    """A round stone well 4.7 across: two courses of dressed stone and a rim, water inside, two timber posts with a
    winch and a bucket, and a small shingled roof (6.9 tall)."""
    mb = MeshB(key)
    lathe(mb, [(2.2, 0.0), (2.2, 1.2)], n=12, cell="stone", t=[tr(1), tr(23)])
    lathe(mb, [(2.2, 1.2), (2.2, 2.4)], n=12, cell="stone", t=[tr(31), tr(53)])
    lathe(mb, [(2.2, 2.4), (2.34, 2.47), (2.32, 2.64), (2.05, 2.72), (1.8, 2.66), (1.75, 2.5), (1.75, 1.5)], n=12, cell="stone", t=[tr(54), tr(56), tr(59), tr(70), tr(82), tr(88), tr(114)])
    lathe(mb, [(1.75, 1.5), (0.0, 1.5)], n=12, cell="water", uvmode=("planar", 1.75))
    for x in (-2.0, 2.0):
        box(mb, pyr, x - 0.22, x + 0.22, -0.22, 0.22, 2.55, 5.9, bevel=0.06, caps=(False, False), u0=0.3)
    tube(mb, [(-2.2, 0.0, 5.0), (2.3, 0.0, 5.0)], [0.12, 0.12], n=6, cell="iron", t_range=(0.2, 0.8))
    beam(mb, pyr, (2.36, 0.0, 5.05), (2.36, 0.0, 4.35), 0.12, 0.12, up=(0, 1, 0), bevel=0.0, cell="iron", u0=0.2, studs_per_cell=2.0)
    tube(mb, [(2.36, 0.0, 4.4), (2.8, 0.0, 4.4)], [0.07, 0.07], n=5, cell="bark", t_range=(0.4, 0.8), cap_end=True)
    tube(mb, [(0.0, 0.0, 4.9), (0.0, 0.0, 3.4)], [0.05, 0.05], n=4, cell="hay", t_range=(0.2, 0.8))
    lathe(mb, [(0.28, 2.95), (0.35, 3.38), (0.31, 3.4), (0.0, 3.3)], n=8, cell="timber", t=[tr(2), tr(22), tr(90), tr(100)])
    xa, xb, ye, ze, zr = -2.7, 2.7, 1.7, 5.75, 6.75
    quad(mb, (xa, -ye, ze), (xb, -ye, ze), (xb, 0.0, zr), (xa, 0.0, zr), "shingle", 0.0, 0.004, 0.45, 0.42)
    quad(mb, (xb, ye, ze), (xa, ye, ze), (xa, 0.0, zr), (xb, 0.0, zr), "shingle", 0.0, 0.004, 0.45, 0.42)
    quad(mb, (xa, 0.0, zr - 0.06), (xb, 0.0, zr - 0.06), (xb, -ye, ze - 0.06), (xa, -ye, ze - 0.06), "timber", 0.1, tr(62), 0.5, tr(82))
    quad(mb, (xb, 0.0, zr - 0.06), (xa, 0.0, zr - 0.06), (xa, ye, ze - 0.06), (xb, ye, ze - 0.06), "timber", 0.1, tr(62), 0.5, tr(82))
    beam(mb, pyr, (xa - 0.1, 0.0, zr + 0.05), (xb + 0.1, 0.0, zr + 0.05), 0.3, 0.3, bevel=0.05, caps=(True, True))
    mb.boxes = [((0.0, 0.0, 1.36), (4.7, 4.7, 2.72))]
    return [mb]


@piece("Planter_Box", "prop", batch=7)
def planter_box(key, rng, pyr):
    """A timber planter 4 by 1.6 with dark earth, four asters and a few blades of dry grass."""
    mb = MeshB(key)
    for y in (-0.68, 0.68):
        beam(mb, pyr, (-1.85, y, 0.5), (1.85, y, 0.5), 0.24, 0.9, bevel=0.05, support=False)
    for x in (-1.85, 1.85):
        beam(mb, pyr, (x, -0.56, 0.5), (x, 0.56, 0.5), 0.24, 0.9, bevel=0.05, support=False)
    for x in (-1.9, 1.9):
        for y in (-0.72, 0.72):
            box(mb, pyr, x - 0.16, x + 0.16, y - 0.16, y + 0.16, 0.0, 1.12, bevel=0.0, caps=(False, True), u0=0.4)
    quad(mb, (-1.75, -0.58, 0.86), (1.75, -0.58, 0.86), (1.75, 0.58, 0.86), (-1.75, 0.58, 0.86), "cliff", 0.1, 0.91, 0.9, 0.99)
    for i, x in enumerate((-1.25, -0.42, 0.45, 1.28)):
        y = pyr.uniform(-0.3, 0.3)
        h = pyr.uniform(0.7, 1.1)
        lean = (pyr.uniform(-0.1, 0.1), pyr.uniform(-0.1, 0.1), 0.0)
        blade(mb, (x, y, 0.84), lean, h, 0.12, pyr.uniform(0.0, 0.3))
        c0 = Vector((x + lean[0] * h * 0.7, y + lean[1] * h * 0.7, 0.84 + h))
        aster_head(mb, c0, (Vector((0.0, 0.0, 1.0)) + Vector((lean[0], lean[1], 0.0)) * 2.0).normalized(), pyr.uniform(0.32, 0.42), (i % 4) / 4.0)
    for i in range(5):
        a = pyr.uniform(0.0, math.tau)
        blade(mb, (pyr.uniform(-1.5, 1.5), pyr.uniform(-0.4, 0.4), 0.84), (math.cos(a) * 0.3, math.sin(a) * 0.3, 0.0), pyr.uniform(0.6, 1.0), 0.3, pyr.uniform(0.0, 0.9))
    mb.boxes = [((0.0, 0.0, 0.5), (4.0, 1.6, 1.0))]
    return [mb]


@piece("Bush_Round", "prop", batch=7, front="any")
def bush_round(key, rng, pyr):
    """A round garden bush 3.4 across and 2.3 tall: three overlapping clusters of olive and bronze autumn leaves."""
    mb = MeshB(key)
    puffs = [
        Puff((0.75, 0.25, 1.05), 1.15, 1.05, 1.0, pyr.uniform(0, 6.3)),
        Puff((-0.7, 0.35, 1.0), 1.1, 1.0, 1.0, pyr.uniform(0, 6.3)),
        Puff((0.05, -0.55, 1.15), 1.2, 1.1, 1.05, pyr.uniform(0, 6.3)),
    ]
    core = Puff((0.0, 0.05, 1.3), 1.0, 0.9, 0.9, 1.0, core=True)
    cluster_canopy(mb, pyr, puffs, core, "leaf_olive", freq=2, lean=0.2)
    mb.boxes = [((0.0, 0.0, 1.0), (2.8, 2.6, 2.0))]
    return [mb]


@piece("Hedge_Block", "prop", batch=7)
def hedge_block(key, rng, pyr):
    """A clipped hedge 6 long, 2 deep and 2.6 tall: a rounded box with a lumpy leafy skin. Steps by 6 along its length."""
    mb = MeshB(key)
    start = len(mb.f)
    bv, bf = geodesic(4)
    hx_, hy_, hz_ = 3.0, 1.0, 1.3
    ph = [pyr.uniform(0.0, 6.3) for _ in range(3)]
    pts = []
    for d in bv:
        q = [math.copysign(abs(c) ** 0.32, c) for c in (d.x, d.y, d.z)]
        p = Vector((q[0] * hx_, q[1] * hy_, q[2] * hz_))
        lump = 0.05 * math.sin(2.1 * p.x + ph[0]) * math.cos(2.7 * p.y + ph[1]) + 0.035 * math.sin(3.3 * p.z + 1.7 * p.x + ph[2])
        pts.append(Vector((p.x * (1.0 + lump * 0.4), p.y * (1.0 + lump), p.z * (1.0 + lump) + hz_)))
    ids = [mb.vert(p) for p in pts]
    for tri in bf:
        if all(pts[q].z < 0.06 for q in tri):
            continue
        mb.face([ids[q] for q in tri], [uv("leaf_olive", 0.04 + 0.92 * (pts[q].x + hx_) / (2 * hx_), 0.04 + 0.9 * min(max(pts[q].z / (2 * hz_), 0.0), 1.0)) for q in tri])
    fix_winding(mb, start, (0.0, 0.0, hz_))
    mb.boxes = [((0.0, 0.0, 1.25), (6.0, 2.0, 2.5))]
    return [mb]


@piece("Barrel", "prop", batch=7, front="any")
def barrel(key, rng, pyr):
    """An oak barrel 2.3 across and 2.8 tall: twelve staves (the trim sheet's face band each), three iron hoops, a lid."""
    mb = MeshB(key)
    n = 12
    zs = [0.0, 0.7, 1.4, 2.1, 2.8]
    rs = [0.98, 1.1, 1.15, 1.1, 0.98]
    rings = [[mb.vert((math.cos(math.tau * (k + 0.5) / n) * r, math.sin(math.tau * (k + 0.5) / n) * r, z)) for k in range(n)] for r, z in zip(rs, zs)]
    for k in range(n):
        k2 = (k + 1) % n
        u0 = (k * 0.137) % 0.5
        for i in range(len(zs) - 1):
            ua, ub = u0 + 0.12 * i, u0 + 0.12 * (i + 1)
            mb.face((rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]), (uv("timber", ua, tr(2)), uv("timber", ua, tr(22)), uv("timber", ub, tr(22)), uv("timber", ub, tr(2))))
    for z0, z1, r in ((0.3, 0.52, 1.09), (1.3, 1.5, 1.19), (2.28, 2.5, 1.09)):
        lathe(mb, [(r, z0), (r + 0.01, z1)], n=n, cell="iron", t=[0.2, 0.6], phase=math.pi / n)
    lathe(mb, [(0.98, 2.8), (0.92, 2.72)], n=n, cell="timber", t=[tr(26), tr(30)], phase=math.pi / n)
    lathe(mb, [(0.92, 2.72), (0.0, 2.72)], n=n, cell="endgrain", phase=math.pi / n, uvmode=("planar", 0.95))
    mb.boxes = [((0.0, 0.0, 1.4), (2.3, 2.3, 2.8))]
    return [mb]


@piece("Sack_Grain", "prop", batch=7, front="any")
def sack_grain(key, rng, pyr):
    """A burlap sack of grain 1.8 across and 2.1 tall, tied at the neck with twine."""
    mb = MeshB(key)
    ph = [pyr.uniform(0.0, 6.3) for _ in range(2)]

    def shape(th, i):
        return 1.0 + 0.07 * math.sin(2 * th + ph[0]) + 0.04 * math.sin(3 * th + ph[1])

    lathe(mb, [(0.62, 0.0), (0.86, 0.22), (0.92, 0.65), (0.8, 1.2), (0.46, 1.55), (0.2, 1.72)], n=10, cell="burlap", t=[0.0, 0.15, 0.4, 0.65, 0.85, 0.95], shape=shape)
    lathe(mb, [(0.2, 1.72), (0.24, 1.86), (0.36, 2.02), (0.3, 2.08), (0.0, 2.04)], n=10, cell="burlap", t=[0.95, 0.97, 0.99, 1.0, 1.0], shape=shape)
    lathe(mb, [(0.23, 1.69), (0.24, 1.81)], n=10, cell="hay", t=[0.3, 0.7], shape=shape)
    mb.boxes = [((0.0, 0.0, 0.9), (1.5, 1.5, 1.8))]
    return [mb]


@piece("Anvil", "prop", batch=7)
def anvil(key, rng, pyr):
    """An iron anvil on an oak stump, 3 tall, its horn pointing right (+X when filed)."""
    mb = MeshB(key)
    lathe(mb, [(0.9, 0.0), (0.84, 0.8), (0.82, 1.55)], n=10, cell="bark", t=[0.1, 0.6, 1.0])
    lathe(mb, [(0.82, 1.55), (0.0, 1.55)], n=10, cell="endgrain", uvmode=("planar", 0.86))
    beam(mb, pyr, (-0.85, 0.0, 1.72), (0.85, 0.0, 1.72), 1.0, 0.34, bevel=0.06, cell="iron", caps=(True, True), u0=0.1, studs_per_cell=2.0)
    box(mb, pyr, -0.42, 0.42, -0.3, 0.3, 1.89, 2.45, cell="iron", bevel=0.05, caps=(False, False), u0=0.2, studs_per_cell=2.0)
    beam(mb, pyr, (-0.95, 0.0, 2.7), (0.95, 0.0, 2.7), 0.84, 0.5, bevel=0.08, cell="iron", caps=(True, True), u0=0.0, studs_per_cell=2.0)
    tube(mb, [(0.95, 0.0, 2.75), (1.45, 0.0, 2.68), (2.05, 0.0, 2.6)], [0.3, 0.18, 0.03], n=6, cell="iron", up=(0, 0, 1))
    beam(mb, pyr, (-0.95, 0.0, 2.82), (-1.32, 0.0, 2.82), 0.5, 0.26, bevel=0.04, cell="iron", caps=(False, True), u0=0.3, studs_per_cell=2.0)
    mb.boxes = [((0.0, 0.0, 1.5), (2.0, 1.8, 3.0))]
    return [mb]


@piece("Grindstone", "prop", batch=7)
def grindstone(key, rng, pyr):
    """A grinding wheel on a timber A-frame with an iron axle and a crank, over a small trough; 2.9 tall."""
    mb = MeshB(key)
    s0 = len(mb.v)
    R, hw = 1.15, 0.22
    lathe(mb, [(R, -hw), (R, hw)], n=14, cell="rock", t=[0.3, 0.7])
    lathe(mb, [(R, hw), (R - 0.05, hw), (0.2, hw)], n=14, cell="rock", uvmode=("planar", R))
    lathe(mb, [(0.2, -hw), (R - 0.05, -hw), (R, -hw)], n=14, cell="rock", uvmode=("planar", R))
    xform(mb, s0, Matrix.Translation((0.0, 0.0, 1.75)) @ Matrix.Rotation(math.radians(90.0), 4, "Y"))
    for x in (-0.52, 0.52):
        for y0 in (-0.95, 0.95):
            beam(mb, pyr, (x, y0, 0.0), (x, y0 * 0.12, 1.85), 0.18, 0.2, up=(1, 0, 0), bevel=0.0, caps=(False, True))
        beam(mb, pyr, (x, -0.6, 0.75), (x, 0.6, 0.75), 0.16, 0.16, bevel=0.0)
    tube(mb, [(-0.85, 0.0, 1.75), (1.05, 0.0, 1.75)], [0.1, 0.1], n=6, cell="iron", t_range=(0.2, 0.8))
    beam(mb, pyr, (1.05, 0.0, 1.8), (1.05, 0.0, 1.2), 0.12, 0.12, up=(0, 1, 0), bevel=0.0, cell="iron", u0=0.2, studs_per_cell=2.0)
    tube(mb, [(1.05, 0.0, 1.22), (1.45, 0.0, 1.22)], [0.07, 0.07], n=5, cell="bark", t_range=(0.4, 0.8), cap_end=True)
    for (a, b) in (((-0.5, -0.8), (0.5, -0.8)), ((0.5, 0.8), (-0.5, 0.8))):
        beam(mb, pyr, (a[0], a[1], 0.3), (b[0], b[1], 0.3), 0.12, 0.6, bevel=0.0)
    for (a, b) in (((-0.5, 0.8), (-0.5, -0.8)), ((0.5, -0.8), (0.5, 0.8))):
        beam(mb, pyr, (a[0], a[1], 0.3), (b[0], b[1], 0.3), 0.12, 0.6, bevel=0.0)
    quad(mb, (-0.45, -0.75, 0.48), (0.45, -0.75, 0.48), (0.45, 0.75, 0.48), (-0.45, 0.75, 0.48), "water", 0.1, 0.1, 0.9, 0.9)
    mb.boxes = [((0.0, 0.0, 1.4), (2.6, 2.4, 2.8))]
    return [mb]


HEARTH_FLOOR = 2.0  # the pocket's floor above the hearth's origin: set the origin 2.0 below the kept Coals' base (y 203.5)


@piece("Forge_Hearth", "building", batch=7, front="any")
def forge_hearth(key, rng, pyr):
    """The upgrades forge, built round the Coals part the game keeps (5 x 1 x 5 Neon at (70, 204, 24)): an 8.4-square
    dressed-stone hearth whose 5.3-square pocket has its floor HEARTH_FLOOR above the origin, so the coals sit in it with
    their top 0.4 above the rim; four stone pillars, an iron hood and a chimney (14.1 tall). A thin Neon seam of embers
    round the coals (Forge_Hearth_Embers) carries the Glow light; Fire sits just above the coals' top."""
    mb = MeshB(key)
    o, i_, top, f = 4.2, 2.65, 2.6, HEARTH_FLOOR
    crisp_box(mb, -o, o, -o, o, 0.0, top, "ashlar", s=(0.0, 1.0), t=(0.0, 0.85), sides="FBLR")
    sf = lambda v: 0.05 + 0.9 * (v + o) / (2 * o)  # noqa: E731
    for x0, x1, y0, y1 in ((-o, o, -o, -i_), (-o, o, i_, o), (-o, -i_, -i_, i_), (i_, o, -i_, i_)):
        quad_flat(mb, (x0, y0, top), (x1, y0, top), (x1, y1, top), (x0, y1, top), "ashlar", sf(x0), sf(y0), sf(x1), sf(y1))
    quad(mb, (i_, -i_, f), (-i_, -i_, f), (-i_, -i_, top), (i_, -i_, top), "iron", 0.1, 0.1, 0.9, 0.3)
    quad(mb, (-i_, i_, f), (i_, i_, f), (i_, i_, top), (-i_, i_, top), "iron", 0.1, 0.1, 0.9, 0.3)
    quad(mb, (-i_, -i_, f), (-i_, i_, f), (-i_, i_, top), (-i_, -i_, top), "iron", 0.1, 0.1, 0.9, 0.3)
    quad(mb, (i_, i_, f), (i_, -i_, f), (i_, -i_, top), (i_, i_, top), "iron", 0.1, 0.1, 0.9, 0.3)
    quad(mb, (-i_, -i_, f), (i_, -i_, f), (i_, i_, f), (-i_, i_, f), "iron", 0.1, 0.05, 0.9, 0.2)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * 3.65, sy * 3.65
            box(mb, pyr, cx - 0.45, cx + 0.45, cy - 0.45, cy + 0.45, top, 6.9, cell="stone", bevel=0.1, caps=(False, False), u0=0.3, studs_per_cell=12.0)
    zb, zt, rb, rt, th = 6.9, 9.0, 4.3, 1.25, 0.08
    sq = lambda r, z: [Vector((-r, -r, z)), Vector((r, -r, z)), Vector((r, r, z)), Vector((-r, r, z))]  # noqa: E731
    ob, ot, ib, it = sq(rb, zb), sq(rt, zt), sq(rb - th, zb), sq(rt - th, zt - th)
    for k in range(4):
        k2 = (k + 1) % 4
        mb.face([mb.vert(p) for p in (ob[k], ob[k2], ot[k2], ot[k])], (uv("iron", 0.1, 0.2), uv("iron", 0.9, 0.2), uv("iron", 0.7, 0.9), uv("iron", 0.3, 0.9)))
        mb.face([mb.vert(p) for p in (it[k], it[k2], ib[k2], ib[k])], (uv("iron", 0.3, 0.6), uv("iron", 0.7, 0.6), uv("iron", 0.9, 0.1), uv("iron", 0.1, 0.1)))
        mb.face([mb.vert(p) for p in (ib[k], ib[k2], ob[k2], ob[k])], (uv("gold_edge", 0.5, 0.3), uv("gold_edge", 0.5, 0.6), uv("gold_edge", 0.9, 0.6), uv("gold_edge", 0.9, 0.3)))
    crisp_box(mb, -1.0, 1.0, -1.0, 1.0, zt - 0.1, 13.6, "ashlar", s=(0.0, 1.0), t=(0.0, 1.0), sides="FBLR")
    box(mb, pyr, -1.25, 1.25, -1.25, 1.25, 13.6, 14.1, cell="stone", bevel=0.1, caps=(False, True), u0=0.6, studs_per_cell=12.0)
    mb.points = {"Fire": (0.0, 0.0, f + 1.25)}
    mb.boxes = [((0.0, 0.0, top / 2.0), (2 * o, 2 * o, top))] + [((sx * 3.65, sy * 3.65, (top + 6.9) / 2.0), (0.9, 0.9, 6.9 - top)) for sx in (-1, 1) for sy in (-1, 1)]
    embers = MeshB(key + "_Embers", role="pane")
    embers.neon = True
    embers.neon_colour = "#FF7A2E"
    a, b, z = 2.5, i_ - 0.01, f + 0.08
    m = (a + b) / 2.0
    for r0, r1, z0, z1 in ((a, m, z, z + 0.1), (m, b, z + 0.1, z)):  # a low ridge round the coals (a flat mesh has no height)
        ring0 = [Vector((-r0, -r0, z0)), Vector((r0, -r0, z0)), Vector((r0, r0, z0)), Vector((-r0, r0, z0))]
        ring1 = [Vector((-r1, -r1, z1)), Vector((r1, -r1, z1)), Vector((r1, r1, z1)), Vector((-r1, r1, z1))]
        for k in range(4):
            k2 = (k + 1) % 4
            embers.face([embers.vert(p) for p in (ring1[k], ring1[k2], ring0[k2], ring0[k])], ((0, 0),) * 4)
    embers.light = {"range": 18, "brightness": 2.2, "color": "#FF9448"}
    return [mb, embers]


# Chest stage, training yard, walkways and spawn (batch 8).


@piece("Curtain_Drape", "building", batch=8)
def curtain_drape(key, rng, pyr):
    """A stage curtain for the chest stage, 11.4 wide and 10.6 tall: a scalloped valance and two red velvet panels gathered
    to the sides by gold tie-backs, on an iron rod with gold finials. Two-sided cloth; walk-through (no collision)."""
    mb = MeshB(key, role="cloth")
    zr = 10.4
    beam(mb, pyr, (-5.5, 0.0, zr), (5.5, 0.0, zr), 0.16, 0.16, bevel=0, cell="iron", u0=0.1, studs_per_cell=2.0)
    for x in (-5.62, 5.62):
        orb(mb, (x, 0.0, zr), 0.22, "gold_face", s=0.5, t=(0.5, 0.8))
    cols = 13
    vpts, vuvs = [], []
    for r in range(3):
        f = r / 2.0
        row, urow = [], []
        for c in range(cols):
            g = c / (cols - 1.0)
            scallop = 0.38 * abs(math.sin(math.pi * g * 6))
            row.append((-5.3 + 10.6 * g, -0.2 - 0.12 * math.sin(math.pi * g * 12) * f, zr - 0.05 - (1.0 + scallop) * f))
            urow.append((g, 1.0 - 0.9 * f))
        vpts.append(row)
        vuvs.append(urow)
    sheet(mb, vpts, vuvs, "velvet")
    zt_ = 3.6
    for side in (-1, 1):
        pts, uvs = [], []
        tie_in, tie_out = None, None
        for r in range(9):
            f = r / 8.0
            z = (zr - 0.1) * (1.0 - f) + 0.12 * f
            if z >= zt_:
                q = (z - zt_) / (zr - 0.1 - zt_)
                x_in, x_out = 4.3 - (4.3 - 1.5) * q ** 0.75, 5.0 + 0.35 * q
            else:
                q = (zt_ - z) / zt_
                x_in, x_out = 4.3 - (4.3 - 3.4) * q ** 0.8, 5.0 + 0.45 * q
            width = x_out - x_in
            row, urow = [], []
            for c in range(5):
                g = c / 4.0
                x = x_in + width * g
                y = -0.3 - min(width, 3.0) * 0.07 * math.sin(math.pi * g * 4 + 0.6)
                row.append((side * x, y, z))
                urow.append((0.05 + 0.9 * g, z / zr))
            pts.append(row if side > 0 else row[::-1])
            uvs.append(urow if side > 0 else urow[::-1])
        sheet(mb, pts, uvs, "velvet")
        cord = []
        for k in range(7):
            a = math.tau * k / 6
            cord.append((side * (4.65 + 0.52 * math.cos(a)), -0.3 + 0.36 * math.sin(a), zt_ + 0.05 * math.sin(2 * a)))
        tube(mb, cord, [0.07] * 7, n=4, cell="gold_edge", s_span=0.3, s0=0.6, t_range=(0.4, 0.9))
    mb.shadow = True
    return [mb]


@piece("Stanchion_Rope", "prop", batch=8)
def stanchion_rope(key, rng, pyr):
    """A pair of gold stanchions 4 apart with a red velvet rope sagging between them, 2.8 tall, for the chest stage's
    queue line."""
    mb = MeshB(key)
    for x in (-2.0, 2.0):
        prof = [(0.42, 0.0), (0.42, 0.1), (0.24, 0.18), (0.11, 0.3), (0.11, 2.42), (0.17, 2.5), (0.2, 2.62), (0.15, 2.76), (0.0, 2.82)]
        lathe(mb, prof, n=7, cell="gold_face", s=(0.1, 0.9), t=[0.4 + 0.45 * z / 2.82 for _, z in prof], centre=(x, 0.0))
    cs = [(-1.88 + 3.76 * k / 7.0, 0.0, 2.38 - 0.55 * math.sin(math.pi * k / 7.0)) for k in range(8)]
    tube(mb, cs, [0.09] * 8, n=5, cell="velvet", s_span=0.3, s0=0.3, t_range=(0.5, 0.6))
    mb.boxes = [((0.0, 0.0, 1.25), (4.4, 0.5, 2.5))]
    return [mb]


@piece("Target_Archery", "prop", batch=8)
def target_archery(key, rng, pyr):
    """An archery target for the training yard: a straw boss 3.1 across with a painted face (gold, red, blue, white),
    on a timber easel, tilted back 14 degrees; 4.3 tall."""
    mb = MeshB(key)
    s0 = len(mb.v)
    R = 1.55
    lathe(mb, [(R, -0.28), (R + 0.04, 0.0), (R, 0.28)], n=16, cell="hay", t=[0.1, 0.5, 0.9])
    lathe(mb, [(R, 0.28), (R - 0.05, 0.28), (0.0, 0.3)], n=16, cell="target", uvmode=("planar", R))
    lathe(mb, [(0.0, -0.28), (R, -0.28)], n=16, cell="hay", uvmode=("planar", R))
    xform(mb, s0, Matrix.Translation((0.0, -0.05, 2.75)) @ Matrix.Rotation(math.radians(76.0), 4, "X"))
    for x in (-1.0, 1.0):
        beam(mb, pyr, (x * 1.35, 0.1, 0.0), (x * 0.85, 0.58, 3.75), 0.2, 0.22, up=(0, 1, 0), bevel=0.0, caps=(False, True))
    beam(mb, pyr, (0.0, 1.6, 0.0), (0.0, 0.66, 3.5), 0.2, 0.22, up=(1, 0, 0), bevel=0.0, caps=(False, True))
    beam(mb, pyr, (-1.3, 0.05, 1.15), (1.3, 0.05, 1.15), 0.22, 0.18, bevel=0.0, caps=(True, True))
    mb.boxes = [((0.0, 0.4, 1.9), (3.0, 1.8, 3.8))]
    return [mb]


@piece("Training_Post", "prop", batch=8, front="any")
def training_post(key, rng, pyr):
    """A wooden pell for the training yard: a timber post 6 tall on a stone foot, two straw bands and two short arms."""
    mb = MeshB(key)
    lathe(mb, [(1.05, 0.0), (1.0, 0.32), (0.82, 0.46), (0.0, 0.46)], n=10, cell="stone", t=[tr(1), tr(22), tr(27), tr(28)])
    box(mb, pyr, -0.55, 0.55, -0.55, 0.55, 0.4, 6.0, bevel=0.12, caps=(False, True), u0=0.3)
    for z0, z1 in ((2.6, 3.35), (4.35, 4.95)):
        lathe(mb, [(0.7, z0), (0.78, z0 + 0.12), (0.78, z1 - 0.12), (0.7, z1)], n=8, cell="hay", t=[0.1, 0.3, 0.7, 0.9], phase=math.pi / 8)
    for sgn in (-1, 1):
        beam(mb, pyr, (sgn * 0.5, 0.0, 3.9), (sgn * 1.55, 0.0, 4.05), 0.3, 0.3, bevel=0.0, caps=(False, True))
    mb.boxes = [((0.0, 0.0, 3.0), (1.5, 1.5, 6.0))]
    return [mb]


@piece("Path_Stones", "prop", batch=8)
def path_stones(key, rng, pyr):
    """Six flat stepping stones along 9 studs of path (y), for walkways and the spawn: tops at most 0.13 above the floor,
    sides sunk below it, no collision. Steps by 9 along its length."""
    mb = MeshB(key)
    for k in range(6):
        cx = (0.55 if k % 2 else -0.5) + pyr.uniform(-0.15, 0.15)
        cy = -3.75 + 1.5 * k + pyr.uniform(-0.1, 0.1)
        rad = pyr.uniform(0.62, 0.8)
        ztop = 0.13 - pyr.uniform(0.0, 0.02)
        outer = []
        for i in range(8):
            a = math.tau * i / 8 + pyr.uniform(-0.15, 0.15)
            rr = rad * pyr.uniform(0.82, 1.08)
            outer.append((math.cos(a) * rr * 1.15, math.sin(a) * rr * 0.85))
        o_ids = [mb.vert((cx + x, cy + y, ztop)) for x, y in outer]
        i_ids = [mb.vert((cx + x * 0.9, cy + y * 0.9, ztop)) for x, y in outer]
        b_ids = [mb.vert((cx + x * 1.06, cy + y * 1.06, -0.15)) for x, y in outer]
        ou = [uv("rock", 0.5 + x / 2.6, 0.62 + y / 3.2) for x, y in outer]
        iu = [uv("rock", 0.5 + 0.9 * x / 2.6, 0.62 + 0.9 * y / 3.2) for x, y in outer]
        bu = [uv("rock", 0.5 + x / 2.6, 0.2) for x, y in outer]
        mb.face(i_ids, iu)
        for i in range(8):
            j = (i + 1) % 8
            mb.face((o_ids[i], o_ids[j], i_ids[j], i_ids[i]), (ou[i], ou[j], iu[j], iu[i]))
            mb.face((b_ids[i], b_ids[j], o_ids[j], o_ids[i]), (bu[i], bu[j], ou[j], ou[i]))
    mb.shadow = False
    return [mb]


@piece("Signpost", "prop", batch=8, front="any")
def signpost(key, rng, pyr):
    """A wooden signpost 6.6 tall with three blank arrow boards pointing three ways (no text) for the spawn and walkways."""
    mb = MeshB(key)
    box(mb, pyr, -0.28, 0.28, -0.28, 0.28, 0.0, 6.2, bevel=0.06, caps=(False, False), u0=0.4)
    tip = mb.vert((0.0, 0.0, 6.6))
    base = [mb.vert(p) for p in ((-0.28, -0.28, 6.2), (0.28, -0.28, 6.2), (0.28, 0.28, 6.2), (-0.28, 0.28, 6.2))]
    for k in range(4):
        mb.face((base[k], base[(k + 1) % 4], tip), (uv("timber", 0.4, tr(4)), uv("timber", 0.43, tr(4)), uv("timber", 0.415, tr(20))))
    for z, yaw in ((5.35, 25.0), (4.55, 155.0), (3.75, -70.0)):
        s0 = len(mb.v)
        arrow = [(0.2, -0.3), (2.25, -0.3), (2.7, 0.0), (2.25, 0.3), (0.2, 0.3)]
        extrude(mb, arrow, -0.07, 0.07, "timber", lambda x, zz: (0.1 + 0.3 * x / 2.7, tr(2 + 20 * (zz + 0.3) / 0.6)), rim_t=(tr(32), tr(52)), support=False)
        xform(mb, s0, Matrix.Translation((0.0, 0.0, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z"))
    mb.boxes = [((0.0, 0.0, 3.1), (0.6, 0.6, 6.2))]
    return [mb]


# The island's underside and rim (batch 9). The masses hang from their origin: set it on the island's stone underside
# (y 145) a stud or two up into the stone, so the join never shows. CastShadow off: they are far below every player.


def hanging_mass(mb, pyr, R0, H, ellipse=(1.0, 1.0), strata=7, n=14, centre=(0.0, 0.0), lobe=0.0):
    """A rocky mass hanging from z = 0 down to -H: lumpy rings tapering to a point, a lip and a step back at each
    stratum, the strata painted from earth at the top to dark rock at the tip."""
    ph = [pyr.uniform(0.0, math.tau) for _ in range(4)]

    def shape(th, i):
        s = 1.0 + 0.13 * math.sin(2 * th + ph[0]) + 0.08 * math.sin(3 * th + ph[1] + 0.25 * i) + 0.05 * math.sin(5 * th + ph[2] - 0.4 * i)
        if lobe:
            s *= 1.0 + lobe * max(0.0, math.cos(2.0 * (th - ph[3]))) ** 2
        return s

    cuts = sorted(min(0.93, (j + 0.6 + pyr.uniform(-0.25, 0.25)) / (strata + 0.5)) for j in range(strata))

    def base(f):
        return R0 * max(1.0 - f, 0.0) ** 0.72

    rings = [(0.0, -H), (base(0.965) * 1.3, -H * 0.965)]
    for f in reversed(cuts):
        rings.append((base(f + 0.025) * 0.92, -H * (f + 0.025)))
        rings.append((base(f) * 1.06, -H * f))
    rings.append((R0, 0.0))
    lathe(mb, rings, n=n, cell="cliff", t=[1.0 + z / H for _, z in rings], shape=shape, centre=centre, ellipse=ellipse)


@piece("Cliff_Hanging_A", "cliff", batch=9, front="any")
def cliff_hanging_a(key, rng, pyr):
    """The big one: 36 by 29 at the top, 30 deep, seven strata, with a 13-stud spur hanging beside it."""
    mb = MeshB(key)
    hanging_mass(mb, pyr, 18.0, 30.0, ellipse=(1.0, 0.8), strata=7, n=14)
    hanging_mass(mb, pyr, 6.5, 13.0, ellipse=(1.0, 0.9), strata=3, n=9, centre=(10.5, 3.0))
    mb.shadow = False
    return [mb]


@piece("Cliff_Hanging_B", "cliff", batch=9, front="any")
def cliff_hanging_b(key, rng, pyr):
    """A narrow spire 18 across and 40 deep, eight strata."""
    mb = MeshB(key)
    hanging_mass(mb, pyr, 9.0, 40.0, ellipse=(1.0, 0.9), strata=8, n=12)
    mb.shadow = False
    return [mb]


@piece("Cliff_Hanging_C", "cliff", batch=9, front="any")
def cliff_hanging_c(key, rng, pyr):
    """A wide, two-lobed mass 26 across and 22 deep, six strata."""
    mb = MeshB(key)
    hanging_mass(mb, pyr, 13.0, 22.0, ellipse=(1.0, 0.75), strata=6, n=14, lobe=0.35)
    mb.shadow = False
    return [mb]


@piece("Roots_Hanging", "plant", batch=9, front="any")
def roots_hanging(key, rng, pyr):
    """Roots dangling from the island's earth: six tapering strands 4 to 9 long and two short offshoots, hanging from the
    origin (set it in the earth layer's underside or a cliff's lip)."""
    mb = MeshB(key)
    for i in range(6):
        a = math.tau * i / 6 + pyr.uniform(-0.4, 0.4)
        r0 = pyr.uniform(0.3, 1.9)
        bx, by = math.cos(a) * r0, math.sin(a) * r0
        L = pyr.uniform(4.0, 9.0)
        b = a + pyr.uniform(-1.0, 1.0)
        dx, dy = math.cos(b) * L * 0.18, math.sin(b) * L * 0.18
        w = pyr.uniform(-0.4, 0.4)
        cs = [(bx, by, 0.3), (bx + dx * 0.4, by + dy * 0.4, -L * 0.35), (bx + dx * 0.8 + w, by + dy * 0.8 - w, -L * 0.7), (bx + dx, by + dy, -L)]
        tube(mb, cs, [0.34, 0.24, 0.13, 0.03], n=4, cell="bark", t_range=(0.9, 0.35))
        if i in (1, 4):
            m = Vector(cs[1])
            tube(mb, [tuple(m), (m.x + dy * 0.5, m.y - dx * 0.5, m.z - L * 0.15), (m.x + dy * 0.8, m.y - dx * 0.8, m.z - L * 0.32)], [0.12, 0.07, 0.02], n=4, cell="bark", t_range=(0.7, 0.35))
    mb.shadow = False
    return [mb]


@piece("Cliff_Edge_A", "cliff", batch=9)
def cliff_edge_a(key, rng, pyr):
    """Rim rocks for the island's edge outside the walkable area: an outcrop of three stones, 9.6 long and 3.4 tall.
    Turn its front (+Z when filed) to the void."""
    mb = MeshB(key)
    rock(mb, pyr, (6.2, 4.2, 3.6), freq=3)
    rock(mb, pyr, (3.6, 3.0, 2.4), freq=2, offset=(3.6, 0.6, 0.0))
    rock(mb, pyr, (2.8, 2.4, 1.8), freq=2, offset=(-3.7, -0.4, 0.0))
    mb.boxes = [((0.0, 0.0, 1.4), (8.6, 4.0, 2.8))]
    return [mb]


# ─── Town kit v2: the walk-in buildings (batch 10), the Forge's props (batch 11), the green tree (batch 12) ─────
# The greybox's numbers (architecture-town.md section 2) are the grid: walls fill 3-stud bands, the ground storey runs
# floor 201.5 to 222.5 (21), the upper storey 222.5 to 236.5 (14), the roof rises 30 degrees from eaves 2 studs out to a
# ridge 13.86 up. Wall modules are 6 or 8 long (2-stud steps), so every run of the six buildings closes: a 44 front with
# a 16 door is 6+8 | 16 | 8+6, a 38 side 8+8+8+8+6, a 44 back 6+8+8+8+8+6. A wall module's origin is the middle of its
# band at floor level (authored y = 0 is the band's centre line; the outer face, the front, is y = -1.5, the room's face
# y = +1.5), its length centred on x = 0. Both faces are finished. Wall modules carry no collision: the greybox's
# invisible full-band boxes (Building.Collision) stay. Neighbours share the post on their common line: both build it
# with the same numbers and the same trim offset, so the two copies coincide exactly.

STOREY_G = 21.0
STOREY_U = 14.0
HB = 1.5  # half the band
ROOF_RUN = 24.0
ROOF_RISE = ROOF_RUN * math.tan(math.radians(30.0))  # 13.856: eave to ridge
POST_U = 0.12  # the trim offset every shared post uses
T2 = 21.3  # studs one timber2 cell covers along the grain


def cell_studs(cell):
    if cell in CELL2_STUDS:
        return CELL2_STUDS[cell]
    x, y, w, h = CELLS2[cell]
    return w / TEXEL2, h / TEXEL2


def rect_uv(pyr, cell, w, h):
    """A window of the cell for a w x h stud face (s0, t0, s1, t1), placed at random so neighbours differ."""
    sw, sh = cell_studs(cell)
    fs, ft = min(w / sw, 1.0), min(h / sh, 1.0)
    s0 = pyr.uniform(0.0, 1.0 - fs) if fs < 0.999 else 0.0
    t0 = pyr.uniform(0.0, 1.0 - ft) if ft < 0.999 else 0.0
    return s0, t0, s0 + fs, t0 + ft


def face_y(mb, cell, x0, x1, z0, z1, y, outward, st, flat=False):
    """A flat face in the x-z plane at depth y facing -y (outward < 0) or +y, mapped to st = (s0, t0, s1, t1) by x and z.
    flat: a support strip round it (quad_flat), for a face whose edges meet other faces Roblox would weld to it."""
    s0, t0, s1, t1 = st
    q = quad_flat if flat else quad
    if outward < 0:
        q(mb, (x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1), cell, s0, t0, s1, t1)
    else:
        q(mb, (x1, y, z0), (x0, y, z0), (x0, y, z1), (x1, y, z1), cell, s1, t0, s0, t1)


def wall_face(mb, pyr, cell, x0, x1, z0, z1, y, outward, hole=None):
    """A plaster field, optionally round a rectangular hole (hx0, hx1, hz0, hz1): four quads sharing one window of the
    cell, so the paint runs on across them."""
    s0, t0, s1, t1 = rect_uv(pyr, cell, x1 - x0, z1 - z0)

    def sub(a0, a1, b0, b1):
        fa0, fa1 = (a0 - x0) / (x1 - x0), (a1 - x0) / (x1 - x0)
        fb0, fb1 = (b0 - z0) / (z1 - z0), (b1 - z0) / (z1 - z0)
        face_y(mb, cell, a0, a1, b0, b1, y, outward, (s0 + (s1 - s0) * fa0, t0 + (t1 - t0) * fb0, s0 + (s1 - s0) * fa1, t0 + (t1 - t0) * fb1))

    if hole is None:
        sub(x0, x1, z0, z1)
        return
    hx0, hx1, hz0, hz1 = hole
    sub(x0, x1, z0, hz0)
    sub(x0, x1, hz1, z1)
    sub(x0, hx0, hz0, hz1)
    sub(hx1, x1, hz0, hz1)


def post(mb, pyr, x, y, z0, z1, w=1.2, d=0.5, u0=POST_U, bevel=0.12):
    beam(mb, pyr, (x, y, z0), (x, y, z1), w, d, up=(0, 1, 0), bevel=bevel, cell="timber2", u0=u0, studs_per_cell=T2, support=False)


def rail(mb, pyr, x0, x1, y, z, h=0.8, d=0.5, bevel=0.1, support=False, caps=(False, False), cell="timber2"):
    beam(mb, pyr, (x0, y, z), (x1, y, z), d, h, up=(0, 0, 1), bevel=bevel, cell=cell, studs_per_cell=T2, support=support, caps=caps, cap_cell="endgrain2" if cell == "timber2" else cell)


def brace(mb, pyr, a, b, y, w=0.7, d=0.42):
    beam(mb, pyr, (a[0], y, a[1]), (b[0], y, b[1]), w, d, up=(0, 1, 0), bevel=0.08, cell="timber2", studs_per_cell=T2, support=False)


def reveal(mb, cell, x0, x1, z0, z1, y0, y1, sides="LRTB"):
    """The four faces lining a rectangular opening through a wall (x0..x1, z0..z1) from y0 to y1, facing into it. Each
    stops 0.01 short of the faces it meets (hidden by the frames), so Roblox's weld cannot round it into them."""
    e = 0.01
    y0, y1 = y0 + e, y1 - e
    xa, xb, za, zb = x0 + e, x1 - e, z0 + e, z1 - e
    if "L" in sides:  # the left jamb faces +x
        quad(mb, (x0, y0, za), (x0, y1, za), (x0, y1, zb), (x0, y0, zb), cell, 0.05, 0.05, 0.3, 0.95)
    if "R" in sides:
        quad(mb, (x1, y1, za), (x1, y0, za), (x1, y0, zb), (x1, y1, zb), cell, 0.35, 0.05, 0.6, 0.95)
    if "T" in sides:  # the head faces down
        quad(mb, (xa, y0, z1), (xa, y1, z1), (xb, y1, z1), (xb, y0, z1), cell, 0.05, 0.1, 0.95, 0.35)
    if "B" in sides:  # the sill faces up
        quad(mb, (xa, y1, z0), (xa, y0, z0), (xb, y0, z0), (xb, y1, z0), cell, 0.05, 0.6, 0.95, 0.9)


def clip_segment(p, d, box):
    """The part of the line p + t d inside box (x0, x1, z0, z1), as two (x, z) points, or None (Liang-Barsky)."""
    x0, x1, z0, z1 = box
    t0, t1 = -1e9, 1e9
    for pv, dv, lo, hi in ((p[0], d[0], x0, x1), (p[1], d[1], z0, z1)):
        if abs(dv) < 1e-9:
            if pv < lo or pv > hi:
                return None
            continue
        a, b = (lo - pv) / dv, (hi - pv) / dv
        t0, t1 = max(t0, min(a, b)), min(t1, max(a, b))
    if t1 - t0 < 0.3:
        return None
    return (p[0] + d[0] * t0, p[1] + d[1] * t0), (p[0] + d[0] * t1, p[1] + d[1] * t1)


def lattice(mb, pyr, box, y, pitch=1.25, slope=1.55):
    """Diamond window lattice of thin lead-black bars in the plane y, clipped to box (x0, x1, z0, z1), symmetric about
    the box's middle (one bar of each set passes through it)."""
    x0, x1, z0, z1 = box
    xm, zm = (x0 + x1) / 2.0, (z0 + z1) / 2.0
    run = (z1 - z0) / slope
    for sgn in (1.0, -1.0):
        d = (sgn, slope)
        c_mid = xm - sgn * (zm - z0) / slope  # where the bar through the middle crosses z0
        k = -int((x1 - x0 + run) / pitch) - 1
        while k <= int((x1 - x0 + run) / pitch) + 1:
            seg = clip_segment((c_mid + k * pitch, z0), d, box)
            if seg:
                (ax, az), (bx, bz) = seg
                beam(mb, pyr, (ax, y, az), (bx, y, bz), 0.13, 0.16, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
            k += 1


def plain_box(mb, x0, x1, y0, y1, z0, z1, cell, st=(0.1, 0.1, 0.9, 0.9), sides="FBLRT"):
    """A hard-edged block of single quads (small things: no support strips, which would have no width here)."""
    s0, t0, s1, t1 = st
    if "F" in sides:
        quad(mb, (x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1), cell, s0, t0, s1, t1)
    if "B" in sides:
        quad(mb, (x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1), cell, s0, t0, s1, t1)
    if "R" in sides:
        quad(mb, (x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1), cell, s0, t0, s1, t1)
    if "L" in sides:
        quad(mb, (x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1), cell, s0, t0, s1, t1)
    if "T" in sides:
        quad(mb, (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1), cell, s0, t0, s1, t1)
    if "D" in sides:
        quad(mb, (x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0), cell, s0, t0, s1, t1)


def face_toward(mb, pts, uvs, want):
    """One face through pts (with its uv corners), wound to face the direction want."""
    P = [Vector(p) for p in pts]
    n = Vector((0.0, 0.0, 0.0))
    for i in range(1, len(P) - 1):
        n += (P[i] - P[0]).cross(P[i + 1] - P[0])
    if n.dot(Vector(want)) < 0:
        P, uvs = list(reversed(P)), list(reversed(uvs))
    mb.face([mb.vert(p) for p in P], uvs)


def plinth_front(mb, pyr, x0, x1, y, outward, top=3.0, proud=0.25):
    """A stone footing course along a face: the face proud of the plaster and a chamfer back to it."""
    s0, t0, s1, t1 = rect_uv(pyr, "plinth", x1 - x0, top)
    yp = y + outward * proud
    tm = t0 + (t1 - t0) * 0.9
    zc = top - 0.3
    face_y(mb, "plinth", x0, x1, 0.0, zc, yp, outward, (s0, t0, s1, tm))
    yb = y - outward * 0.02  # the chamfer ends just behind the plaster's plane: no shared corner for Roblox to weld
    yc, zc2 = yp - outward * 0.006, zc + 0.006  # and starts a hair off the face's top edge, for the same reason
    if outward < 0:
        quad(mb, (x0, yc, zc2), (x1, yc, zc2), (x1, yb, top + 0.02), (x0, yb, top + 0.02), "plinth", s0, tm, s1, t1)
    else:
        quad(mb, (x1, yc, zc2), (x0, yc, zc2), (x0, yb, top + 0.02), (x1, yb, top + 0.02), "plinth", s1, tm, s0, t1)


def ground_wall(key, pyr, L, kind="plain"):
    """A ground-storey wall module, L long, 21 tall, 3 thick. Outside: a stone footing, a bevelled frame (posts, sill
    beam, rails, a top plate) over cream plaster, a pair of braces in the plain module's lower field. Inside: a low stone
    skirting, posts and rails over warm ochre plaster. kind "window": a 5 x 8 opening, sill at 6, with a diamond lattice
    in the wall's middle and frames on both faces."""
    mb = MeshB(key)
    h = L / 2.0
    yo, yi = -HB, HB
    win = (-2.5, 2.5, 6.5, 14.5) if kind in ("window", "barred") else None
    # Outside
    plinth_front(mb, pyr, -h, h, yo, -1)
    wall_face(mb, pyr, "plaster_out", -h, h, 3.0, STOREY_G, yo, -1, hole=win)
    yt = yo - 0.1
    for x in (-h, h):
        post(mb, pyr, x, yt, 3.0, 20.2)
    rail(mb, pyr, -h + 0.6, h - 0.6, yt, 3.4)
    rail(mb, pyr, -h, h, yo - 0.15, 20.6, h=0.8, d=0.6)
    if win is None:
        rail(mb, pyr, -h + 0.6, h - 0.6, yt, 10.0)
        rail(mb, pyr, -h + 0.6, h - 0.6, yt, 16.0)
        top = 9.6
        brace(mb, pyr, (-h + 0.6, 3.8), (-0.3, top), yt)
        brace(mb, pyr, (h - 0.6, 3.8), (0.3, top), yt)
    else:
        rail(mb, pyr, -h + 0.6, h - 0.6, yt, 16.0)
        rail(mb, pyr, -3.3, 3.3, yo - 0.3, 6.25, h=0.5, d=1.0, bevel=0.1, caps=(True, True))  # window sill board
        post(mb, pyr, -2.8, yt, 6.5, 14.5, w=0.6, d=0.6, u0=None, bevel=0.08)
        post(mb, pyr, 2.8, yt, 6.5, 14.5, w=0.6, d=0.6, u0=None, bevel=0.08)
        rail(mb, pyr, -3.1, 3.1, yt, 14.8, h=0.6, d=0.6)
        if kind == "barred":  # the Vault: square iron bars and two flat bands instead of the lattice
            for x in (-1.9, -0.95, 0.0, 0.95, 1.9):
                beam(mb, pyr, (x, -0.25, 6.45), (x, -0.25, 14.55), 0.22, 0.22, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
            for z in (9.1, 11.9):
                beam(mb, pyr, (-2.5, -0.42, z), (2.5, -0.42, z), 0.12, 0.42, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.2, studs_per_cell=2.0)
        else:
            rail(mb, pyr, -2.5, 2.5, 0.0, 11.4, h=0.35, d=0.35, bevel=0.05)  # transom, in the lattice's plane
            lattice(mb, pyr, (-2.5, 2.5, 6.5, 14.5), 0.0)
        reveal(mb, "planks", -2.5, 2.5, 6.5, 14.5, yo, yi)
    # Inside
    plinth_front(mb, pyr, -h, h, yi, 1, top=2.0, proud=0.2)
    if win is None:
        wall_face(mb, pyr, "plaster_in", -h, h, 2.0, 10.0, yi, 1)
        wall_face(mb, pyr, "plaster_in", -h, h, 10.0, STOREY_G, yi, 1)
    else:
        wall_face(mb, pyr, "plaster_in", -h, h, 2.0, STOREY_G, yi, 1, hole=win)
    ys = yi + 0.1
    for x in (-h, h):
        post(mb, pyr, x, ys, 2.0, 20.2, w=1.1)
    rail(mb, pyr, -h + 0.55, h - 0.55, ys, 2.4)
    rail(mb, pyr, -h, h, yi + 0.15, 20.6, h=0.8, d=0.6)
    if win is None:
        rail(mb, pyr, -h + 0.55, h - 0.55, ys, 10.0)
    else:
        rail(mb, pyr, -3.3, 3.3, yi + 0.3, 6.25, h=0.5, d=1.0, bevel=0.1, caps=(True, True))
        post(mb, pyr, -2.8, ys, 6.5, 14.5, w=0.6, d=0.6, u0=None, bevel=0.08)
        post(mb, pyr, 2.8, ys, 6.5, 14.5, w=0.6, d=0.6, u0=None, bevel=0.08)
        rail(mb, pyr, -3.1, 3.1, ys, 14.8, h=0.6, d=0.6)
    mb.shadow = True
    return [mb]


@piece("Wall_Ground_Plain_8", "room", batch=10)
def wall_ground_plain_8(key, rng, pyr):
    """Ground-storey wall, 8 long: stone footing, timber frame with a pair of braces, cream plaster outside, ochre inside."""
    return ground_wall(key, pyr, 8.0)


@piece("Wall_Ground_Plain_6", "room", batch=10)
def wall_ground_plain_6(key, rng, pyr):
    """Ground-storey wall, 6 long (closes a run of 8s: 14 = 6 + 8, 38 = 4 x 8 + 6, 44 = 4 x 8 + 2 x 6)."""
    return ground_wall(key, pyr, 6.0)


@piece("Wall_Ground_Window_8", "room", batch=10)
def wall_ground_window_8(key, rng, pyr):
    """Ground-storey wall, 8 long, with a 5 x 8 window (sill 6 over the floor): an open diamond lattice, so the sun
    reaches the floor in lattice-shaped patches and the room shows from outside."""
    return ground_wall(key, pyr, 8.0, "window")


@piece("Wall_Ground_Door_16", "room", batch=10)
def wall_ground_door_16(key, rng, pyr):
    """The Forge's doorway, 16 between the jamb centres: stone-footed jambs, a heavy lintel on two carved corbels, a
    raking pair of braces in the header, a stone threshold. The opening is 14.4 clear and 14 tall (an open arch: no door
    leaf), lined with boards through the wall."""
    mb = MeshB(key)
    h = 8.0
    yo, yi = -HB, HB
    ox, oz = 7.2, 14.0  # the opening's half width and height
    # Outside: jamb stones, jamb posts, lintel and corbels
    for sgn in (-1.0, 1.0):
        a, b = sorted((sgn * (ox - 0.05), sgn * (h + 0.85)))
        s0, t0, s1, t1 = rect_uv(pyr, "plinth", b - a, 3.0)
        face_y(mb, "plinth", a, b, 0.0, 3.0, yo - 0.35, -1, (s0, t0, s1, t1))
        xin = sgn * (ox - 0.05)
        if sgn < 0:
            quad(mb, (xin, yo - 0.35, 0.0), (xin, yo + 0.2, 0.0), (xin, yo + 0.2, 3.0), (xin, yo - 0.35, 3.0), "plinth", 0.1, 0.0, 0.2, 0.75)
        else:
            quad(mb, (xin, yo + 0.2, 0.0), (xin, yo - 0.35, 0.0), (xin, yo - 0.35, 3.0), (xin, yo + 0.2, 3.0), "plinth", 0.1, 0.0, 0.2, 0.75)
        quad(mb, (a, yo - 0.35, 3.0), (b, yo - 0.35, 3.0), (b, yo + 0.2, 3.0), (a, yo + 0.2, 3.0), "plinth", 0.2, 0.7, 0.4, 0.75)
        post(mb, pyr, sgn * h, yo - 0.15, 3.0, oz, w=1.6, d=0.7, u0=0.3, bevel=0.14)
        beam(mb, pyr, (sgn * (ox - 0.1), yo - 0.2, 11.4), (sgn * 5.2, yo - 0.2, oz), 0.75, 0.55, up=(0, 1, 0), bevel=0.1, cell="timber2", studs_per_cell=T2, support=False)
    beam(mb, pyr, (-9.3, yo - 0.25, oz + 0.7), (9.3, yo - 0.25, oz + 0.7), 0.95, 1.4, up=(0, 0, 1), bevel=0.15, cell="timber2", studs_per_cell=T2, support=True, caps=(True, True), cap_cell="endgrain2")
    wall_face(mb, pyr, "plaster_out", -h, h, oz + 1.4, STOREY_G, yo, -1)
    rail(mb, pyr, -h, h, yo - 0.15, 20.6, h=0.8, d=0.6)
    post(mb, pyr, 0.0, yo - 0.1, oz + 1.4, 20.2, w=0.9, u0=None)
    brace(mb, pyr, (-6.8, oz + 1.5), (-0.45, 19.9), yo - 0.1)
    brace(mb, pyr, (6.8, oz + 1.5), (0.45, 19.9), yo - 0.1)
    # Through the wall: boards lining the jambs and the head, a stone threshold flush with the floor
    reveal(mb, "planks", -ox, ox, 0.0, oz, yo, yi, sides="LRT")
    s0, t0, s1, t1 = rect_uv(pyr, "plinth", 2 * ox, 3.8)
    quad_flat(mb, (-ox, yo - 0.4, 0.06), (ox, yo - 0.4, 0.06), (ox, yi + 0.4, 0.06), (-ox, yi + 0.4, 0.06), "plinth", s0, t0, s1, t1)
    quad(mb, (-ox, yo - 0.4, -0.3), (ox, yo - 0.4, -0.3), (ox, yo - 0.4, 0.06), (-ox, yo - 0.4, 0.06), "plinth", s0, t0, s1, t0 + 0.05)
    # Inside
    for sgn in (-1.0, 1.0):
        post(mb, pyr, sgn * h, yi + 0.12, 0.0, oz, w=1.5, d=0.6, u0=0.3, bevel=0.12)
    beam(mb, pyr, (-8.8, yi + 0.2, oz + 0.6), (8.8, yi + 0.2, oz + 0.6), 0.75, 1.2, up=(0, 0, 1), bevel=0.12, cell="timber2", studs_per_cell=T2, support=False)
    wall_face(mb, pyr, "plaster_in", -h, h, oz + 1.2, STOREY_G, yi, 1)
    rail(mb, pyr, -h, h, yi + 0.15, 20.6, h=0.8, d=0.6)
    mb.shadow = True
    return [mb]


@piece("Corner_Post_Ground", "room", batch=10, front="any")
def corner_post_ground(key, rng, pyr):
    """The ground storey's corner, on the 3 x 3 square where two bands meet: a stone quoin base and a 3.2 timber post
    with a moulded cap under the top plates."""
    mb = MeshB(key)
    r = 1.8
    for k, (a, b) in enumerate((((-r, -r), (r, -r)), ((r, -r), (r, r)), ((r, r), (-r, r)), ((-r, r), (-r, -r)))):
        s0, t0, s1, t1 = rect_uv(pyr, "plinth", 2 * r, 3.0)
        quad_flat(mb, (a[0], a[1], 0.0), (b[0], b[1], 0.0), (b[0], b[1], 2.7), (a[0], a[1], 2.7), "plinth", s0, t0, s1, t0 + (t1 - t0) * 0.9)
    q = 1.62
    ring_lo = [(-r, -r), (r, -r), (r, r), (-r, r)]
    ring_hi = [(-q, -q), (q, -q), (q, q), (-q, q)]
    for k in range(4):
        k2 = (k + 1) % 4
        quad(mb, (*ring_lo[k], 2.7), (*ring_lo[k2], 2.7), (*ring_hi[k2], 3.05), (*ring_hi[k], 3.05), "plinth", 0.1, 0.8, 0.4, 0.98)
    beam(mb, pyr, (0, 0, 3.0), (0, 0, 19.6), 3.2, 3.2, up=(0, 1, 0), bevel=0.25, cell="timber2", u0=0.05, studs_per_cell=T2, support=True)
    beam(mb, pyr, (0, 0, 19.5), (0, 0, 21.0), 3.6, 3.6, up=(0, 1, 0), bevel=0.2, cell="timber2", u0=0.6, studs_per_cell=T2, support=False, caps=(True, False), cap_cell="endgrain2")
    mb.shadow = True
    return [mb]


def upper_wall(key, pyr, L, kind="plain", H=STOREY_U):
    """An upper-storey wall module, L long, H tall (14; the Classes hall's attic 12). Outside: a moulded string course
    along its foot (the storey line the hub references draw), a frame over cream plaster with a cross brace, or a glazed
    window with open shutters (kind "window" red, "green", "blue", "ochre") or an iron grille ("barred", the Vault).
    Inside: plain plaster (the upper storey is never entered; it fades away while you are indoors)."""
    mb = MeshB(key)
    h = L / 2.0
    yo, yi = -HB, HB
    dz = (STOREY_U - H) / 2.0  # a lower storey (the attic, 12) keeps the window centred in its height
    win = (-1.8, 1.8, 5.2 - dz, 10.8 - dz) if kind != "plain" else None
    rail(mb, pyr, -h, h, yo - 0.25, 0.4, h=0.8, d=1.4, bevel=0.15)
    rail(mb, pyr, -h, h, yo - 0.12, 1.0, h=0.5, d=1.0, bevel=0.1)
    wall_face(mb, pyr, "plaster_out", -h, h, 1.2, H, yo, -1, hole=win)
    yt = yo - 0.1
    for x in (-h, h):
        post(mb, pyr, x, yt, 1.25, H - 0.8, w=1.1)
    rail(mb, pyr, -h, h, yo - 0.15, H - 0.4, h=0.8, d=0.6)
    if win is None:
        rail(mb, pyr, -h + 0.55, h - 0.55, yt, 4.6 - dz)
        brace(mb, pyr, (-h + 0.55, 5.0 - dz), (h - 0.55, H - 1.2), yt, w=0.6)
        brace(mb, pyr, (h - 0.55, 5.0 - dz), (-h + 0.55, H - 1.2), yt - 0.02, w=0.6)
    else:
        z0, z1 = win[2], win[3]
        rail(mb, pyr, -h + 0.55, h - 0.55, yt, 4.6 - dz)
        rail(mb, pyr, -2.5, 2.5, yo - 0.35, z0 - 0.2, h=0.35, d=1.0, bevel=0.08, caps=(True, True))
        post(mb, pyr, -2.15, yt, z0, z1, w=0.6, d=0.6, u0=None, bevel=0.08)
        post(mb, pyr, 2.15, yt, z0, z1, w=0.6, d=0.6, u0=None, bevel=0.08)
        rail(mb, pyr, -2.6, 2.6, yt, z1 + 0.3, h=0.6, d=0.6)
        quad(mb, (-1.8, yo + 0.45, z0), (1.8, yo + 0.45, z0), (1.8, yo + 0.45, z1), (-1.8, yo + 0.45, z1), "glass_window", 0.0, 0.0, 1.0, 1.0)
        reveal(mb, "planks", -1.8, 1.8, z0, z1, yo, yo + 0.45)
        if kind == "barred":  # the Vault: an iron grille in the reveal, no shutters
            for x in (-0.9, 0.0, 0.9):
                beam(mb, pyr, (x, yo + 0.2, z0 - 0.05), (x, yo + 0.2, z1 + 0.05), 0.18, 0.18, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
            beam(mb, pyr, (-1.85, yo + 0.12, (z0 + z1) / 2), (1.85, yo + 0.12, (z0 + z1) / 2), 0.1, 0.36, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.2, studs_per_cell=2.0)
        else:
            cell, off = SHUTTER_KINDS[kind]
            for sgn in (-1.0, 1.0):  # open shutters, flat against the wall either side
                a, b = sorted((sgn * 2.5, sgn * 4.25))
                yf = yo - 0.62
                sa, sb = (0.02 + off, 0.24 + off) if sgn < 0 else (0.26 + off, 0.48 + off)
                face_y(mb, cell, a, b, z0 - 0.1, z1 + 0.1, yf, -1, (sa, 0.03, sb, 0.97), flat=True)
                for x in (a, b):
                    xs = 1 if x == b else -1
                    if xs > 0:
                        quad(mb, (x, yf, z0 - 0.1), (x, yo - 0.45, z0 - 0.1), (x, yo - 0.45, z1 + 0.1), (x, yf, z1 + 0.1), cell, 0.02 + off, 0.0, 0.04 + off, 1.0)
                    else:
                        quad(mb, (x, yo - 0.45, z0 - 0.1), (x, yf, z0 - 0.1), (x, yf, z1 + 0.1), (x, yo - 0.45, z1 + 0.1), cell, 0.02 + off, 0.0, 0.04 + off, 1.0)
                quad(mb, (a, yf, z1 + 0.1), (b, yf, z1 + 0.1), (b, yo - 0.45, z1 + 0.1), (a, yo - 0.45, z1 + 0.1), cell, 0.02 + off, 0.97, 0.2 + off, 1.0)
                quad(mb, (a, yo - 0.45, z0 - 0.1), (b, yo - 0.45, z0 - 0.1), (b, yf, z0 - 0.1), (a, yf, z0 - 0.1), cell, 0.02 + off, 0.0, 0.2 + off, 0.03)
    face_y(mb, "plaster_in", -h, h, 0.0, H, yi, 1, rect_uv(pyr, "plaster_in", L, 12.8))
    mb.shadow = True
    return [mb]


# Shutter colours by window kind: (cell, s offset of its half). One town palette; the shutters tell the stations apart.
SHUTTER_KINDS = {"window": ("shutters", 0.0), "green": ("shutters", 0.5), "blue": ("shutters2", 0.0), "ochre": ("shutters2", 0.5)}


@piece("Wall_Upper_Plain_8", "room", batch=10)
def wall_upper_plain_8(key, rng, pyr):
    """Upper-storey wall, 8 long: string course, frame with a cross brace, cream plaster."""
    return upper_wall(key, pyr, 8.0)


@piece("Wall_Upper_Plain_6", "room", batch=10)
def wall_upper_plain_6(key, rng, pyr):
    """Upper-storey wall, 6 long."""
    return upper_wall(key, pyr, 6.0)


@piece("Wall_Upper_Window_8", "room", batch=10)
def wall_upper_window_8(key, rng, pyr):
    """Upper-storey wall, 8 long, with a glazed 3.6 x 5.6 window (leaded glass holding a sky reflection) and open red
    shutters (the cell's other half is green, for another building)."""
    return upper_wall(key, pyr, 8.0, "window")


@piece("Corner_Post_Upper", "room", batch=10, front="any")
def corner_post_upper(key, rng, pyr):
    """The upper storey's corner: a collar that turns the string course round the corner, and the post to the eaves."""
    mb = MeshB(key)
    beam(mb, pyr, (0, 0, 0.0), (0, 0, 0.8), 4.9, 4.9, up=(0, 1, 0), bevel=0.15, cell="timber2", u0=0.4, studs_per_cell=T2, support=False, caps=(True, True), cap_cell="endgrain2")
    beam(mb, pyr, (0, 0, 0.75), (0, 0, 1.25), 4.25, 4.25, up=(0, 1, 0), bevel=0.1, cell="timber2", u0=0.5, studs_per_cell=T2, support=False, caps=(False, True), cap_cell="endgrain2")
    beam(mb, pyr, (0, 0, 1.2), (0, 0, STOREY_U), 3.2, 3.2, up=(0, 1, 0), bevel=0.25, cell="timber2", u0=0.05, studs_per_cell=T2, support=True)
    mb.shadow = True
    return [mb]


@piece("Floor_Slate_8x16", "room", batch=10)
def floor_slate_8x16(key, rng, pyr):
    """Slate flagstones, 8 x 16 (x by z when placed with yaw 0), painted with a grout line on every edge so tiles meet on
    a joint; turn alternate tiles half round. Its top is 0.03 over its origin, above the greybox Floor's top (make that
    part invisible; it stays the collision and keeps Slate footsteps). The Forge needs 15 inside (x 61..101, z -12..36)
    and 4 in its courtyard."""
    mb = MeshB(key)
    quad(mb, (-4.0, -8.0, 0.03), (4.0, -8.0, 0.03), (4.0, 8.0, 0.03), (-4.0, 8.0, 0.03), "slate", 0.0, 0.0, 1.0, 1.0)
    mb.shadow = False
    return [mb]


# T64 (Studio, 2026-11-06): Roblox welds equal positions and averages their normals, so a bevel-free square timber whose
# four faces share their corners shades as a round, shiny log, and a slab whose sides share the rim's corners pillows.
# hard_member and extrude_hard cut the same shapes so no position is shared across a hard edge, with beam()'s and
# extrude()'s exact profile, UVs and triangle count: every face (with its support strips) and every bevel gets its own
# vertices; a square member's two side faces sit WELD_GAP inside its top and bottom faces (so the sides' edges lie on
# those faces, not at their corners, and no slit opens); a bevel sits WELD_GAP inside the faces it joins and runs on
# to their planes. The ceiling pieces (Ceiling_Panel_8x16, Ceiling_Beam_40, Ceiling_Oculus_16) use them; Studio
# files them from art/world/fix-ceiling.fbx (CEILING_FIX).


def hard_member(mb, pyr, a, b, w, h, up=(0, 0, 1), bevel=0.0, cell="timber2", u0=None, studs_per_cell=16.0, support=True, side_ends=(0.0, 0.0), flat_ends=(0.0, 0.0)):
    """beam() (one section, no caps) with hard faces in Roblox. Same profile, UV rows, u window (member_u draws from pyr
    exactly as beam() does) and triangles. side_ends / flat_ends lengthen (+) or shorten (-) the side faces (along R) and
    the top and bottom faces and bevels at each end, so a member butting another meets its inset side face, or passes
    through it without lying on its faces; the u window moves with the end, so the grain stays put."""
    a, b = Vector(a), Vector(b)
    length = (b - a).length
    d = (b - a).normalized()
    R, U = frame_of(d, up)
    hw, hh = w / 2.0, h / 2.0
    g = WELD_GAP
    facets = []  # (profile points in R, U; their trim rows; "side" or "flat")
    if bevel > 0:
        be = min(bevel, hw * 0.8, hh * 0.8)
        corners = [Vector(c) for c in ((hw, -hh + be), (hw, hh - be), (hw - be, hh), (-hw + be, hh), (-hw, hh - be), (-hw, -hh + be), (-hw + be, -hh), (hw - be, -hh))]
        rows8 = [t / float(TRIM[-1]) for t in TRIM]
        ext = g * math.sqrt(2.0)
        for k in range(8):
            p0, p1 = corners[k], corners[(k + 1) % 8]
            if k % 2 == 0:  # a face, with beam()'s support strips (coplanar, so welding them changes nothing)
                pts, rows = [p0], [rows8[k]]
                if support:
                    seg = (p1 - p0).length
                    f = min(SUPPORT, 0.2 * seg) / seg
                    for gg in (f, 1.0 - f):
                        pts.append(p0.lerp(p1, gg))
                        rows.append(rows8[k] + (rows8[k + 1] - rows8[k]) * gg)
                pts.append(p1)
                rows.append(rows8[k + 1])
                facets.append((pts, rows, "side" if k in (0, 4) else "flat"))
            else:  # a bevel, WELD_GAP inside the faces it joins: its ends run on ext along them, on their planes
                q0 = p0 + (corners[k - 1] - p0).normalized() * ext
                q1 = p1 + (corners[(k + 2) % 8] - p1).normalized() * ext
                facets.append(([q0, q1], [rows8[k], rows8[k + 1]], "flat"))
    else:
        prof = [Vector(c) for c in ((hw, -hh), (hw, hh), (-hw, hh), (-hw, -hh))]
        for k in range(4):
            p0, p1 = prof[k], prof[(k + 1) % 4]
            if k % 2 == 0:  # the side faces (along R) sit WELD_GAP inside the top and bottom faces' edges
                s = 1.0 if p0.x > 0 else -1.0
                p0, p1 = Vector((p0.x - s * g, p0.y)), Vector((p1.x - s * g, p1.y))
            facets.append(([p0, p1], [0.25 * k, 0.25 * (k + 1)], "side" if k % 2 == 0 else "flat"))
    if u0 is None:
        u0, span = member_u(pyr, length, studs_per_cell)
    else:
        span = min(length / studs_per_cell, 1.0 - u0)
    for pts, rows, kind in facets:
        e0, e1 = side_ends if kind == "side" else flat_ends
        ca, cb = a - d * e0, b + d * e1
        ua, ub = u0 - span * e0 / length, u0 + span + span * e1 / length
        ra = [mb.vert(ca + R * p.x + U * p.y) for p in pts]
        rb = [mb.vert(cb + R * p.x + U * p.y) for p in pts]
        for k in range(len(pts) - 1):
            mb.face((ra[k], ra[k + 1], rb[k + 1], rb[k]), (uv(cell, ua, rows[k]), uv(cell, ua, rows[k + 1]), uv(cell, ub, rows[k + 1]), uv(cell, ub, rows[k])))


def extrude_hard(mb, outline, y0, y1, cell, uvf, rim_cell=None, rim_t=(0.0, 0.2), loose=()):
    """extrude() (no support loop) with hard edges in Roblox, same UVs and triangles. The front and back sit WELD_GAP
    inside the rim, so their corners lie on it. loose names rim segments by their outline points' indices, (i, j): each
    is cut free, with its own vertices, WELD_GAP short of both ends (for hidden faces that meet the rest at a hard
    corner: against a beam, into a wall). The other segments share their vertices, so a carved curve stays smooth."""
    pts = [Vector((x, z)) for x, z in outline]
    idx = list(range(len(pts)))
    if signed_area(pts) < 0:
        pts.reverse()
        idx.reverse()
    n = len(pts)
    loose = {frozenset(p) for p in loose}
    g = WELD_GAP
    tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in pts]])
    front = [mb.vert((p.x, y0 + g, p.y)) for p in pts]
    back = [mb.vert((p.x, y1 - g, p.y)) for p in pts]
    for a, b, c in tris:
        if (pts[b] - pts[a]).cross(pts[c] - pts[a]) < 0:
            b, c = c, b
        mb.face((front[a], front[b], front[c]), tuple(uv(cell, *uvf(pts[q].x, pts[q].y)) for q in (a, b, c)))
        mb.face((back[a], back[c], back[b]), tuple(uv(cell, *uvf(pts[q].x, pts[q].y)) for q in (a, c, b)))
    rc = rim_cell or cell
    shared = {}

    def rim_vert(k):  # one front and one back vertex per outline point, shared by the joined segments
        if k not in shared:
            shared[k] = (mb.vert((pts[k].x, y0, pts[k].y)), mb.vert((pts[k].x, y1, pts[k].y)))
        return shared[k]

    total = sum((pts[(k + 1) % n] - pts[k]).length for k in range(n))
    run = 0.0
    for k in range(n):
        k2 = (k + 1) % n
        seg = (pts[k2] - pts[k]).length
        sa, sb = 0.05 + 0.9 * run / total, 0.05 + 0.9 * (run + seg) / total
        run += seg
        if frozenset((idx[k], idx[k2])) in loose:
            f = g / seg
            pa, pb = pts[k].lerp(pts[k2], f), pts[k].lerp(pts[k2], 1.0 - f)
            sa, sb = sa + (sb - sa) * f, sa + (sb - sa) * (1.0 - f)
            fa, ba = mb.vert((pa.x, y0, pa.y)), mb.vert((pa.x, y1, pa.y))
            fb, bb = mb.vert((pb.x, y0, pb.y)), mb.vert((pb.x, y1, pb.y))
        else:
            fa, ba = rim_vert(k)
            fb, bb = rim_vert(k2)
        mb.face((fa, ba, bb, fb), (uv(rc, sa, rim_t[0]), uv(rc, sa, rim_t[1]), uv(rc, sb, rim_t[1]), uv(rc, sb, rim_t[0])))


# T66 (Studio, 2026-11-06): the same weld rounded the sign boards' backs and rims, the vault door's steel face (a lens),
# the door hood's console brackets and the river kerbs' tops (light to dark across each stone). hard_rim, crisp_extrude
# and hard_box cut them as T64 cut the ceiling: no position is shared across a hard edge, with the same quads, UVs and
# triangles. Studio files the 14 pieces from art/world/fix-flat.fbx (FLAT_FIX).


def _line_meet(p, d, q, e):
    """Where the 2D lines p + s d and q + t e cross (None when parallel)."""
    den = d.x * e.y - d.y * e.x
    if abs(den) < 1e-9:
        return None
    s = ((q.x - p.x) * e.y - (q.y - p.y) * e.x) / den
    return p + d * s


def hard_rim(mb, outline, y0, y1, rc, rim_t=(0.0, 0.2), smooth_deg=30.0):
    """extrude()'s rim round an outline in (x, z), from y0 to y1 (one quad a segment, the same UVs and triangles), with
    hard corners in Roblox. Where the outline turns by less than smooth_deg the sides share their vertices (a carved
    curve stays smooth). At a sharper convex corner one side, the secondary, sits WELD_GAP inside the material and stops
    on the other's plane, under it; the primary keeps the exact corner. Runs of sides between convex corners alternate,
    the longer total primary. At a concave corner (a notch) the incoming side runs to the other's plane and the outgoing
    one starts WELD_GAP behind it, inside the material. So no position is shared across a hard corner and no slit
    opens. Returns the secondary segments, by their outline points (for the report)."""
    pts = [Vector((x, z)) for x, z in outline]
    if signed_area(pts) < 0:
        pts.reverse()
    n = len(pts)
    g = WELD_GAP
    d = [(pts[(k + 1) % n] - pts[k]).normalized() for k in range(n)]  # segment k runs pts[k] -> pts[k + 1]
    inward = [Vector((-v.y, v.x)) for v in d]  # left of travel: into the material (counter-clockwise outline)
    turn = []  # at point k, from segment k - 1 to segment k, degrees (+ convex)
    for k in range(n):
        a, b = d[k - 1], d[k]
        turn.append(math.degrees(math.atan2(a.x * b.y - a.y * b.x, a.dot(b))))
    hard = [abs(t) >= smooth_deg for t in turn]
    off = [0.0] * n
    if any(hard):
        first = hard.index(True)
        runs, cur = [], []
        for i in range(n):
            k = (first + i) % n
            cur.append(k)
            if hard[(k + 1) % n]:
                runs.append(cur)
                cur = []
        m = len(runs)
        length = [sum((pts[(k + 1) % n] - pts[k]).length for k in r) for r in runs]
        convex = [turn[(runs[i][-1] + 1) % n] > 0 for i in range(m)]  # the corner after run i
        if all(convex):
            if m % 2:
                raise RuntimeError("hard_rim: an odd ring of %d convex corners cannot alternate" % m)
            chains = [list(range(m))]
        else:
            c0 = convex.index(False) + 1
            chains, cur = [], []
            for i in range(m):
                r = (c0 + i) % m
                cur.append(r)
                if not convex[r]:
                    chains.append(cur)
                    cur = []
        inset = [False] * m
        for chain in chains:
            even = sum(length[r] for j, r in enumerate(chain) if j % 2 == 0)
            odd = sum(length[r] for j, r in enumerate(chain) if j % 2 == 1)
            for j, r in enumerate(chain):
                inset[r] = (j % 2 == 1) if even >= odd else (j % 2 == 0)
        for i, r in enumerate(runs):
            for k in r:
                off[k] = g if inset[i] else 0.0
    base = [pts[k] + inward[k] * off[k] for k in range(n)]  # a point on each side's line
    start, end, shared = [None] * n, [None] * n, {}
    for v in range(n):
        A, B = (v - 1) % n, v
        X = _line_meet(base[A], d[A], base[B], d[B])
        if not hard[v]:
            P = X if X is not None else base[B]
            end[A], start[B] = P, P
            shared[v] = P
        elif turn[v] > 0:  # convex: the secondary stops on the primary's plane; the primary keeps the corner
            if off[A] > 0:
                end[A], start[B] = X, pts[v]
            else:
                end[A], start[B] = pts[v], X
        else:  # concave: the incoming side runs to the outgoing one's plane, which starts WELD_GAP behind it
            end[A], start[B] = X, X - d[B] * g
    total = sum((pts[(k + 1) % n] - pts[k]).length for k in range(n))
    verts = {}

    def vpair(vi, p):  # a smooth corner's two vertices are made once and shared by its sides
        if vi in shared:
            if vi not in verts:
                verts[vi] = (mb.vert((p.x, y0, p.y)), mb.vert((p.x, y1, p.y)))
            return verts[vi]
        return mb.vert((p.x, y0, p.y)), mb.vert((p.x, y1, p.y))

    run = 0.0
    for k in range(n):
        seg = (pts[(k + 1) % n] - pts[k]).length
        sa, sb = 0.05 + 0.9 * run / total, 0.05 + 0.9 * (run + seg) / total
        run += seg
        fa, ba = vpair(k, start[k])
        fb, bb = vpair((k + 1) % n, end[k])
        mb.face((fa, ba, bb, fb), (uv(rc, sa, rim_t[0]), uv(rc, sa, rim_t[1]), uv(rc, sb, rim_t[1]), uv(rc, sb, rim_t[0])))
    return [(tuple(pts[k]), tuple(pts[(k + 1) % n])) for k in range(n) if off[k] > 0]


def crisp_extrude(mb, outline, y0, y1, cell, uvf, rim_cell=None, rim_t=(0.0, 0.2), smooth_deg=30.0):
    """extrude() with support=False (the same front and back triangles and UVs) cut for Roblox: the front and back sit
    WELD_GAP inside the rim (their corners lie on it, as extrude_hard's), and the rim is hard_rim."""
    pts = [Vector((x, z)) for x, z in outline]
    if signed_area(pts) < 0:
        pts.reverse()
    g = WELD_GAP
    tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in pts]])
    front = [mb.vert((p.x, y0 + g, p.y)) for p in pts]
    back = [mb.vert((p.x, y1 - g, p.y)) for p in pts]
    for a, b, c in tris:
        if (pts[b] - pts[a]).cross(pts[c] - pts[a]) < 0:
            b, c = c, b
        mb.face((front[a], front[b], front[c]), tuple(uv(cell, *uvf(pts[q].x, pts[q].y)) for q in (a, b, c)))
        mb.face((back[a], back[c], back[b]), tuple(uv(cell, *uvf(pts[q].x, pts[q].y)) for q in (a, c, b)))
    return hard_rim(mb, [(p.x, p.y) for p in pts], y0, y1, rim_cell or cell, rim_t, smooth_deg)


def hard_box(mb, x0, x1, y0, y1, z0, z1, cell, st=(0.1, 0.1, 0.9, 0.9), sides="FBLRT", primary="T"):
    """plain_box() (the same quads and UVs) for Roblox: the primary face keeps its full rectangle; every other face sits
    WELD_GAP inside the box and runs to the primary's plane, under it. Of the two pairs beside the primary, the first
    (F/B beside T or D; T/D beside F or B; F/B beside L or R) spans the box's full width, the second sits between the
    first pair's planes, so no two faces share a corner and no slit opens."""
    s0, t0, s1, t1 = st
    g = WELD_GAP
    axis = {"F": 1, "B": 1, "L": 0, "R": 0, "T": 2, "D": 2}
    pa = axis[primary]
    lo = [x0, y0, z0]
    hi = [x1, y1, z1]
    first, second = {2: (1, 0), 1: (2, 0), 0: (1, 2)}[pa]
    has = {ax: any(axis[s] == ax for s in sides if s != primary) for ax in range(3)}

    def rng(face_axis, ax):
        """The face's extent along ax: full on the primary's axis up to its plane; inset on the second pair's
        neighbours' axis."""
        a, b = lo[ax], hi[ax]
        if ax == pa:
            return a, b
        if face_axis == second and ax == first and has[first]:
            return a + g, b - g
        return a, b

    def at(face_axis, side_hi):
        if face_axis == pa:
            return hi[pa] if side_hi else lo[pa]
        return hi[face_axis] - g if side_hi else lo[face_axis] + g

    def corners(face):
        ax = axis[face]
        side_hi = face in "BRT"
        c = at(ax, side_hi)
        o1, o2 = [a for a in range(3) if a != ax]
        (a0, a1), (b0, b1) = rng(ax, o1), rng(ax, o2)

        def P(u, v):
            p = [0.0, 0.0, 0.0]
            p[ax], p[o1], p[o2] = c, u, v
            return tuple(p)

        return P, (a0, a1), (b0, b1)

    for face in "FBRLTD":
        if face not in sides:
            continue
        P, (a0, a1), (b0, b1) = corners(face)
        ax = axis[face]
        # the same corner order (and so winding and UVs) as plain_box
        if face == "F":
            quad(mb, P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1), cell, s0, t0, s1, t1)
        elif face == "B":
            quad(mb, P(a1, b0), P(a0, b0), P(a0, b1), P(a1, b1), cell, s0, t0, s1, t1)
        elif face == "R":
            quad(mb, P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1), cell, s0, t0, s1, t1)
        elif face == "L":
            quad(mb, P(a1, b0), P(a0, b0), P(a0, b1), P(a1, b1), cell, s0, t0, s1, t1)
        elif face == "T":
            quad(mb, P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1), cell, s0, t0, s1, t1)
        elif face == "D":
            quad(mb, P(a0, b1), P(a1, b1), P(a1, b0), P(a0, b0), cell, s0, t0, s1, t1)


def hard_rail(mb, pyr, x0, x1, y, z, h=0.8, d=0.5, bevel=0.1, caps=(False, False), cell="timber2"):
    """rail() (support False) for Roblox: hard_member's faces and bevels (the same profile, UV rows, u window and
    triangles), and each cap WELD_GAP inside its end with its eight corners where the faces meet the inset bevels, so
    the cap's edges lie on them and share no position. The cap keeps beam()'s end-grain map and its six triangles."""
    a, b = Vector((x0, y, z)), Vector((x1, y, z))
    hard_member(mb, pyr, a, b, d, h, up=(0, 0, 1), bevel=bevel, cell=cell, studs_per_cell=T2, support=False)
    cap_cell = "endgrain2" if cell == "timber2" else cell
    dvec = (b - a).normalized()
    R, U = frame_of(dvec, (0, 0, 1))
    hw, hh = d / 2.0, h / 2.0
    be = min(bevel, hw * 0.8, hh * 0.8)
    corners = [Vector(c) for c in ((hw, -hh + be), (hw, hh - be), (hw - be, hh), (-hw + be, hh), (-hw, hh - be), (-hw, -hh + be), (-hw + be, -hh), (hw - be, -hh))]
    ext = WELD_GAP * math.sqrt(2.0)
    prof = []
    for k in (1, 3, 5, 7):  # each bevel's two ends, as hard_member places them: on the faces' planes
        prof.append(corners[k] + (corners[k - 1] - corners[k]).normalized() * ext)
        prof.append(corners[(k + 1) % 8] + (corners[(k + 2) % 8] - corners[(k + 1) % 8]).normalized() * ext)
    m = max(hw, hh)
    for end, on in enumerate(caps):
        if not on:
            continue
        c = (a + dvec * WELD_GAP) if end == 0 else (b - dvec * WELD_GAP)
        ids = [mb.vert(c + R * p.x + U * p.y) for p in prof]
        cuv = [uv(cap_cell, 0.5 + 0.46 * p.x / m, 0.5 + 0.46 * p.y / m) for p in prof]
        order = list(reversed(range(8))) if end == 0 else list(range(8))
        mb.face([ids[k] for k in order], [cuv[k] for k in order])


@piece("Ceiling_Panel_8x16", "room", batch=10)
def ceiling_panel_8x16(key, rng, pyr):
    """The ceiling seen from the room, 8 x 16: boards across, joists along the 16 every 4 studs (the two on its edges
    are shared with its neighbours). Origin on the boards' underside: place it at y 221.5, on the floor tiles' grid.
    T64: the joists are hard_members, so they shade as square timbers in Roblox (fix-ceiling.fbx)."""
    mb = MeshB(key)
    for y0, y1 in ((-8.0, 0.0), (0.0, 8.0)):
        s0, t0, s1, t1 = rect_uv(pyr, "planks", 8.0, 8.0)
        quad(mb, (4.0, y0, 0.0), (-4.0, y0, 0.0), (-4.0, y1, 0.0), (4.0, y1, 0.0), "planks", s0, t0, s1, t1)  # faces down, grain along x
    for x in (-4.0, 0.0, 4.0):
        u0 = 0.2 if abs(x) > 0 else None
        hard_member(mb, pyr, (x, -8.0, -0.45), (x, 8.0, -0.45), 0.8, 0.9, up=(0, 0, 1), cell="timber2", u0=u0, studs_per_cell=T2)
    mb.shadow = True
    return [mb]


@piece("Ceiling_Beam_40", "room", batch=10)
def ceiling_beam_40(key, rng, pyr):
    """A main tie beam across the room, 40 long (bearing 1 into each wall of a 38 room), 1.9 deep under the ceiling, on a
    carved corbel at each wall. Origin on its top at the middle: place it at y 221.5. Chandeliers hang from its
    underside (y 219.6). T64: hard faces and bevels (hard_member); each corbel's flat sides sit inside its rim, and its
    hidden top (against the beam) and back (in the wall) are cut free of the carved curve (extrude_hard)."""
    mb = MeshB(key)
    hard_member(mb, pyr, (-20.0, 0.0, -0.95), (20.0, 0.0, -0.95), 1.6, 1.9, up=(0, 0, 1), bevel=0.2, cell="timber2", studs_per_cell=T2, support=True)
    for sgn in (-1.0, 1.0):
        out = [(19.0, -1.9), (17.3, -1.9), (17.35, -2.5), (17.7, -3.3), (18.3, -4.0), (19.0, -4.5)]
        out = [(sgn * x, z) for x, z in out]
        extrude_hard(mb, out, -0.65, 0.65, "timber2", lambda x, z: (0.3 + 0.03 * abs(x), tr(2 + 20 * (z + 4.5) / 2.6)), rim_cell="timber2", rim_t=(tr(32), tr(52)), loose=((0, 1), (5, 0)))
    mb.shadow = True
    return [mb]


def roof_pt(x, y, off):
    """A point on the 30-degree roof plane (rising toward +y from the eave line, y = 0, z = 0), off along its normal."""
    s, c = math.sin(math.radians(30.0)), math.cos(math.radians(30.0))
    return (x, y - off * s, y * math.tan(math.radians(30.0)) + off * c)


@piece("Roof_Slope_18", "room", batch=10)
def roof_slope_18(key, rng, pyr):
    """A large roof module: one slope 18 along the ridge, from the eave (origin, 2 outside the wall line) up 24
    horizontally to the ridge line at 13.86, nine stepped courses of clay pan tiles, the first with rounded tile tips;
    a fascia, a boarded soffit back to the wall and rafter tails under the eave. The courses repeat every 18, so modules
    meet without a seam; Roof_Ridge_18 caps the ridge and Gable_End_44's barge boards close the gable ends."""
    mb = MeshB(key)
    rows, lift = 9, 0.32
    ys = [ROOF_RUN * i / rows for i in range(rows + 1)]

    def wob(x, i):
        return 0.05 * math.sin(math.tau * (x + 9.0) / 18.0 * 2 + i * 1.3)

    for i in range(rows):
        y0, y1 = ys[i], min(ys[i + 1] + 0.06, ROOF_RUN)
        segs = 24 if i == 0 else 3  # the eave course: two points a tile, its middle pushed out into a rounded tip
        xs = [-9.0 + 18.0 * j / segs for j in range(segs + 1)]
        low, high, under = [], [], []
        for j, x in enumerate(xs):
            tip = (0.22 if j % 2 else -0.06) if i == 0 and 0 < j < segs else 0.0
            p = roof_pt(x, y0 - tip, lift + wob(x, i))
            low.append(mb.vert(p))
            high.append(mb.vert(roof_pt(x, y1, 0.02 + 0.5 * wob(x, i))))
            under.append(mb.vert(roof_pt(x, y0 - tip * 0.6, -0.04 if i else -0.5)))
        for j in range(segs):
            if i == 0:
                s1 = (j % 8) * 0.125
                s2 = s1 + 0.125
            else:
                s1, s2 = 0.0, 1.0
            mb.face((low[j], low[j + 1], high[j + 1], high[j]), (uv("roof_tile", s1, 0.0), uv("roof_tile", s2, 0.0), uv("roof_tile", s2, 0.98), uv("roof_tile", s1, 0.98)))
            mb.face((under[j], under[j + 1], low[j + 1], low[j]), (uv("roof_tile", s1, 0.0), uv("roof_tile", s2, 0.0), uv("roof_tile", s2, 0.05), uv("roof_tile", s1, 0.05)))
    rail(mb, pyr, -9.0, 9.0, -0.25, -0.2, h=0.9, d=0.5, bevel=0.08)  # fascia along the eave
    s0, t0, s1, t1 = rect_uv(pyr, "planks", 18.0, 2.9)
    # Soffit: boards from the fascia back over the wall's top (the upper storey ends at z 0 here, 2 in from the eave)
    quad(mb, (-9.0, 0.0, 0.03), (-9.0, 2.9, 0.03), (9.0, 2.9, 0.03), (9.0, 0.0, 0.03), "planks", t0, s0, t1, s1)
    for x in (-6.75, -2.25, 2.25, 6.75):  # rafter-tail brackets under the soffit, in front of the wall
        beam(mb, pyr, (x, 1.55, -0.15), (x, -0.3, -0.45), 0.45, 0.4, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, True), cap_cell="endgrain2")
    mb.shadow = True
    return [mb]


@piece("Roof_Ridge_18", "room", batch=10)
def roof_ridge_18(key, rng, pyr):
    """Round ridge tiles over 18 of ridge, six rolls with a neck at each joint. Origin on the ridge line (where the two
    slopes' planes meet): place it at y 236.5 + 13.86, turned to run along the ridge."""
    mb = MeshB(key)
    prof = [(-1.3, -0.62), (-1.0, -0.12), (-0.55, 0.28), (0.0, 0.42), (0.55, 0.28), (1.0, -0.12), (1.3, -0.62)]
    xs, sc = [], []
    for k in range(6):
        x0 = -9.0 + 3.0 * k
        xs += [x0, x0 + 0.45]
        sc += [0.9, 1.0]
    xs.append(9.0)
    sc.append(0.9)
    rings = []
    for x, f in zip(xs, sc):
        rings.append([mb.vert((x, y * f, (z + 0.62) * f - 0.66)) for y, z in prof])
    for i in range(len(xs) - 1):
        ta, tb = (0.25, 0.7) if i % 2 == 0 else (0.7, 0.95)
        for j in range(len(prof) - 1):
            mb.face((rings[i][j + 1], rings[i][j], rings[i + 1][j], rings[i + 1][j + 1]), (uv("roof_tile", 0.3 + 0.07 * j, ta), uv("roof_tile", 0.3 + 0.07 * (j + 1), ta), uv("roof_tile", 0.3 + 0.07 * (j + 1), tb), uv("roof_tile", 0.3 + 0.07 * j, tb)))
    for ring, rev in ((rings[0], False), (rings[-1], True)):
        pts = list(ring) if not rev else list(reversed(ring))
        mb.face(pts, [uv("roof_tile", 0.5, 0.5)] * len(pts))
    fix_winding(mb, 0, (0.0, 0.0, -2.0))
    mb.shadow = True
    return [mb]


@piece("Gable_End_44", "room", batch=10)
def gable_end_44(key, rng, pyr):
    """A gable end for a 44-wide building, on its end band at the top of the upper storey (origin: the band's centre
    line, y 236.5): cream plaster under the roof line, a sill, rakes, a king post, a collar and posts at the quarters,
    two struts; barge boards 2 out on the roof's edge, the verge soffits under them, a turned finial at the apex."""
    mb = MeshB(key)
    yo = -HB
    tan = math.tan(math.radians(30.0))

    def zr(x):
        return (24.0 - abs(x)) * tan

    collar = 6.0
    xc = 24.0 - (collar + 0.25) / tan  # where the collar meets the roof line (13.17)
    apex = zr(0.0) - 0.25
    fields = [
        [(-22.0, 0.0), (-11.0, 0.0), (-11.0, collar), (-xc, collar), (-22.0, zr(22.0) - 0.25)],
        [(-11.0, 0.0), (0.0, 0.0), (0.0, collar), (-11.0, collar)],
        [(0.0, 0.0), (11.0, 0.0), (11.0, collar), (0.0, collar)],
        [(11.0, 0.0), (22.0, 0.0), (22.0, zr(22.0) - 0.25), (xc, collar), (11.0, collar)],
        [(-xc, collar), (0.0, collar), (0.0, apex)],
        [(0.0, collar), (xc, collar), (0.0, apex)],
    ]
    for poly in fields:
        xs_ = [p[0] for p in poly]
        zs_ = [p[1] for p in poly]
        w_, h_ = max(xs_) - min(xs_), max(zs_) - min(zs_)
        s0, t0, s1, t1 = rect_uv(pyr, "plaster_out", w_, h_)
        tris = geometry.tessellate_polygon([[Vector((p[0], p[1], 0.0)) for p in poly]])
        ids = [mb.vert((p[0], yo, p[1])) for p in poly]
        for a, b, c in tris:
            pa, pb, pc = poly[a], poly[b], poly[c]
            if (pb[0] - pa[0]) * (pc[1] - pa[1]) - (pb[1] - pa[1]) * (pc[0] - pa[0]) < 0:
                b, c = c, b
            mb.face((ids[a], ids[b], ids[c]), tuple(uv("plaster_out", s0 + (s1 - s0) * (poly[q][0] - min(xs_)) / w_, t0 + (t1 - t0) * (poly[q][1] - min(zs_)) / h_) for q in (a, b, c)))
    yt = yo - 0.1
    rail(mb, pyr, -22.0, 22.0, yo - 0.15, 0.4, h=0.8, d=0.6)
    for sgn in (-1.0, 1.0):
        beam(mb, pyr, (sgn * 22.0, yt, zr(22.0) - 0.7), (0.0, yt, apex - 0.45), 0.9, 0.5, up=(0, 1, 0), bevel=0.1, cell="timber2", studs_per_cell=T2, support=False)
        post(mb, pyr, sgn * 11.0, yt, 0.8, collar - 0.4, w=0.9, u0=None)
        brace(mb, pyr, (sgn * 0.4, collar + 0.5), (sgn * 7.5, apex - 4.5), yt, w=0.6)
    post(mb, pyr, 0.0, yt, 0.8, apex - 0.6, w=1.0, u0=None)
    rail(mb, pyr, -xc + 0.4, xc - 0.4, yt, collar, h=0.8, d=0.5)
    # Barge boards on the roof's edge (2 outside the gable face), the soffit under the overhang, a finial
    yb = yo - 2.0 - 0.2
    s, c = math.sin(math.radians(30.0)), math.cos(math.radians(30.0))
    for sgn in (-1.0, 1.0):
        n = Vector((sgn * s, 0.0, c))  # the slope's outward normal on this side (it falls toward sgn * x)
        e = Vector((sgn * 24.3, yb, -0.17))
        a = Vector((0.0, yb, ROOF_RISE))
        beam(mb, pyr, e - n * 0.3, a - n * 0.3, 0.4, 1.4, up=n, bevel=0.08, cell="timber2", studs_per_cell=T2, support=False, caps=(True, False), cap_cell="endgrain2")
        lo = [Vector((sgn * 24.0, yo - 0.02, -0.8)), Vector((sgn * 0.01, yo - 0.02, ROOF_RISE - 0.8))]
        hi = [Vector((sgn * 24.0, yb + 0.15, -0.8)), Vector((sgn * 0.01, yb + 0.15, ROOF_RISE - 0.8))]
        quad_pts = [lo[0], lo[1], hi[1], hi[0]] if sgn < 0 else [lo[1], lo[0], hi[0], hi[1]]
        sq = rect_uv(pyr, "planks", 8.0, 2.0)
        quad(mb, *quad_pts, "planks", *sq)
    lathe(mb, [(0.45, ROOF_RISE - 0.4), (0.4, ROOF_RISE + 0.6), (0.62, ROOF_RISE + 0.9), (0.3, ROOF_RISE + 1.4), (0.42, ROOF_RISE + 1.8), (0.0, ROOF_RISE + 2.5)], n=8, cell="timber2", t=[tr(2), tr(20), tr(26), tr(50), tr(56), tr(80)], centre=(0.0, yb))
    mb.shadow = True
    return [mb]


@piece("Chimney_Stack", "room", batch=10, front="any")
def chimney_stack(key, rng, pyr):
    """A 3 x 3 dressed-stone chimney stack, 10.6 tall; four stack from the hearth's top (y 215.6) to y 258."""
    mb = MeshB(key)
    r = 1.5
    sides = [((-r, -r), (r, -r)), ((r, -r), (r, r)), ((r, r), (-r, r)), ((-r, r), (-r, -r))]
    for k, (a, b) in enumerate(sides):
        s0 = 0.27 * k
        quad_flat(mb, (a[0], a[1], 0.0), (b[0], b[1], 0.0), (b[0], b[1], 10.6), (a[0], a[1], 10.6), "masonry", s0, 0.0, s0 + 3.0 / 10.6, 1.0)
    mb.shadow = True
    return [mb]


@piece("Chimney_Top", "room", batch=10, front="any")
def chimney_top(key, rng, pyr):
    """The chimney's crown on the last stack: a corbelled band, a cap slab and two clay pots."""
    mb = MeshB(key)
    for r0, z0, z1, cell, t in ((1.85, 0.0, 0.55, "masonry", (0.1, 0.16)), (2.1, 0.55, 0.95, "plinth", (0.5, 0.6))):
        pts = [(-r0, -r0), (r0, -r0), (r0, r0), (-r0, r0)]
        for k in range(4):
            a, b = pts[k], pts[(k + 1) % 4]
            quad(mb, (a[0], a[1], z0), (b[0], b[1], z0), (b[0], b[1], z1), (a[0], a[1], z1), cell, 0.1 + 0.2 * k, t[0], 0.3 + 0.2 * k, t[1])
        quad(mb, (-r0, -r0, z0), (-r0, r0, z0), (r0, r0, z0), (r0, -r0, z0), cell, 0.1, t[0], 0.3, t[1])
    quad(mb, (-2.1, -2.1, 0.95), (2.1, -2.1, 0.95), (2.1, 2.1, 0.95), (-2.1, 2.1, 0.95), "plinth", 0.3, 0.55, 0.6, 0.7)
    for x in (-0.8, 0.8):
        lathe(mb, [(0.5, 0.9), (0.46, 1.7), (0.6, 1.85), (0.58, 2.1), (0.38, 2.1), (0.38, 1.8)], n=8, cell="roof_tile", t=[0.3, 0.6, 0.9, 0.95, 0.4, 0.1], centre=(x, 0.0))
        lathe(mb, [(0.38, 1.8), (0.0, 1.8)], n=8, cell="iron2", t=[0.1, 0.1], centre=(x, 0.0))
    mb.shadow = True
    return [mb]


@piece("Dormer_A", "room", batch=10)
def dormer_a(key, rng, pyr):
    """A gabled dormer for the 30-degree roof: a framed face 6.4 wide with a glazed window, plaster cheeks down to the
    roof, a little tiled roof with barge boards. Origin: the roof surface at the foot of its face (the face is its front,
    the roof rises behind it)."""
    mb = MeshB(key)
    tan = math.tan(math.radians(30.0))
    w, top, apex = 3.2, 5.2, 7.4
    win = (-1.4, 1.4, 1.1, 4.2)
    wall_face(mb, pyr, "plaster_out", -w, w, -0.5, top, 0.0, -1, hole=win)
    quad(mb, (-1.4, 0.4, 1.1), (1.4, 0.4, 1.1), (1.4, 0.4, 4.2), (-1.4, 0.4, 4.2), "glass_window", 0.0, 0.0, 1.0, 1.0)
    reveal(mb, "planks", -1.4, 1.4, 1.1, 4.2, 0.0, 0.4)
    for x in (-w, w):
        post(mb, pyr, x, -0.12, -0.4, top, w=0.6, d=0.45, u0=None)
    rail(mb, pyr, -2.0, 2.0, -0.25, 0.95, h=0.3, d=0.8, bevel=0.06, caps=(True, True))
    rail(mb, pyr, -w - 0.3, w + 0.3, -0.15, top + 0.2, h=0.5, d=0.5)
    for x in (-1.6, 1.6):
        post(mb, pyr, x, -0.15, 1.1, 4.2, w=0.4, d=0.4, u0=None, bevel=0.05)
    rail(mb, pyr, -1.8, 1.8, -0.15, 4.4, h=0.4, d=0.45)
    # gable triangle over the face
    tri_ = [(-w, top + 0.45), (w, top + 0.45), (0.0, apex - 0.1)]
    ids = [mb.vert((x, 0.0, z)) for x, z in tri_]
    mb.face(ids, (uv("plaster_out", 0.1, 0.1), uv("plaster_out", 0.4, 0.1), uv("plaster_out", 0.25, 0.25)))
    # cheeks: from the face back to where the roof plane reaches the dormer's eave
    yb = top / tan
    for sgn in (-1.0, 1.0):
        pts = [(sgn * w, 0.01, -0.5), (sgn * w, yb, top), (sgn * w, 0.01, top)]
        if sgn < 0:
            pts = [pts[0], pts[2], pts[1]]
        mb.face([mb.vert(p) for p in pts], (uv("plaster_out", 0.5, 0.5), uv("plaster_out", 0.7, 0.6), uv("plaster_out", 0.5, 0.6)))
    # the little roof: two courses a side, from the face's overhang back to the main roof; a course maps one painted
    # course of tiles (t from its lower edge), its length along the dormer's ridge
    eave_z, ov = top - 0.1, -0.7
    for sgn in (-1.0, 1.0):
        up_side = (sgn * 0.5, 0.0, 0.87)
        for c in range(2):
            fa, fb = c / 2.0, (c + 1) / 2.0
            xa, xb = sgn * (w + 0.7) * (1 - fa), sgn * (w + 0.7) * (1 - fb)
            za, zb = eave_z + (apex - eave_z) * fa, eave_z + (apex - eave_z) * fb
            ya, yb2 = za / tan, zb / tan
            la, lb = 0.18, 0.02
            pts = [(xa, ov, za + la), (xb, ov, zb + lb), (xb, yb2, zb + lb), (xa, ya, za + la)]
            uvs = [uv("roof_tile", 0.0, 0.0), uv("roof_tile", 0.0, 0.98), uv("roof_tile", (yb2 - ov) / 14.0, 0.98), uv("roof_tile", (ya - ov) / 14.0, 0.0)]
            face_toward(mb, pts, uvs, up_side)
            zl = za - (0.2 if c == 0 else 0.0)  # the course's lower lip, down to the course below (or under the eave)
            lip = [(xa, ov, za + la), (xa, ya, za + la), (xa, ya, zl), (xa, ov, zl)]
            face_toward(mb, lip, [uv("roof_tile", 0.0, 0.0), uv("roof_tile", 0.6, 0.0), uv("roof_tile", 0.6, 0.04), uv("roof_tile", 0.0, 0.04)], (sgn, 0.0, -0.3))
        beam(mb, pyr, (sgn * (w + 0.75), ov - 0.05, eave_z - 0.2), (0.0, ov - 0.05, apex + 0.05), 0.3, 0.7, up=up_side, bevel=0.05, cell="timber2", studs_per_cell=T2, support=False)
        under = [(sgn * (w + 0.7), ov, eave_z - 0.08), (0.0, ov, apex - 0.08), (0.0, 0.0, apex - 0.08), (sgn * (w + 0.7), 0.0, eave_z - 0.08)]
        face_toward(mb, under, [uv("planks", 0.1, 0.1), uv("planks", 0.5, 0.1), uv("planks", 0.5, 0.2), uv("planks", 0.1, 0.2)], (-sgn * 0.5, 0.0, -0.87))
    mb.shadow = True
    return [mb]


# The Forge's props (batch 11). Wall-hung pieces (shields, the tool wall, the sign board) have their origin on the wall's
# face at their own middle, front -y into the room or the street; sconces keep Lantern_Hanging_A's rule (the floor
# under the plate) so they line up with the lanterns.


@piece("Counter_Forge", "furniture", batch=11)
def counter_forge(key, rng, pyr):
    """Bram's counter, 18 long, 3 deep, 4 tall (the greybox Counter, x 80..83, z 3..21): a stone footing, upright boards
    between four posts, an iron strap, a thick plank top with an ingot stack and a hammer on it. Front (the customer's
    side) -y; place it at (81.5, 201.5, 12), turned to face the door (-X)."""
    mb = MeshB(key)
    L, d = 9.0, 1.5
    for y, sgn in ((-d, -1), (d, 1)):
        face_y(mb, "plinth", -L, L, 0.0, 0.5, y + sgn * 0.08, sgn, (0.0, 0.0, 1.0, 0.12))
    for a, b in ((-L, -3.0), (-3.0, 3.0), (3.0, L)):
        s0, t0, s1, t1 = rect_uv(pyr, "planks", 6.0, 3.0)
        quad(mb, (b, -d, 0.5), (b, -d, 3.5), (a, -d, 3.5), (a, -d, 0.5), "planks", t0, s0, t1, s1)  # boards upright
        quad(mb, (a, d, 0.5), (a, d, 3.5), (b, d, 3.5), (b, d, 0.5), "planks", t0, s0, t1, s1)
    for x, sgn in ((-L, -1), (L, 1)):
        if sgn < 0:
            quad(mb, (x, d - 0.01, 0.0), (x, -d + 0.01, 0.0), (x, -d + 0.01, 3.5), (x, d - 0.01, 3.5), "planks", 0.1, 0.1, 0.5, 0.5)
        else:
            quad(mb, (x, -d + 0.01, 0.0), (x, d - 0.01, 0.0), (x, d - 0.01, 3.5), (x, -d + 0.01, 3.5), "planks", 0.1, 0.1, 0.5, 0.5)
    for x in (-L, -3.0, 3.0, L):
        post(mb, pyr, x, -d - 0.12, 0.45, 3.5, w=0.7, d=0.4, u0=None, bevel=0.08)
    rail(mb, pyr, -L, L, -d - 0.2, 2.6, h=0.22, d=0.12, bevel=0.0, cell="iron2")
    tx, ty = L + 0.35, d + 0.35
    s0, t0, s1, t1 = rect_uv(pyr, "planks", 6.0, 2 * ty)
    for a, b in ((-tx, -tx / 3), (-tx / 3, tx / 3), (tx / 3, tx)):
        quad_flat(mb, (a, -ty, 4.0), (b, -ty, 4.0), (b, ty, 4.0), (a, ty, 4.0), "planks", s0, t0, s1, t1)
        quad(mb, (a, -ty, 3.5), (b, -ty, 3.5), (b, -ty, 4.0), (a, -ty, 4.0), "planks", s0, t0, s1, t0 + 0.06)
        quad(mb, (b, ty, 3.5), (a, ty, 3.5), (a, ty, 4.0), (b, ty, 4.0), "planks", s0, t0, s1, t0 + 0.06)
    for x, sgn in ((-tx, -1), (tx, 1)):
        if sgn < 0:
            quad(mb, (x, ty, 3.5), (x, -ty, 3.5), (x, -ty, 4.0), (x, ty, 4.0), "endgrain2", 0.1, 0.4, 0.9, 0.6)
        else:
            quad(mb, (x, -ty, 3.5), (x, ty, 3.5), (x, ty, 4.0), (x, -ty, 4.0), "endgrain2", 0.1, 0.4, 0.9, 0.6)
    for i, (x, y, z, rot) in enumerate(((5.0, -0.2, 4.0, 0.0), (5.6, 0.3, 4.0, 0.0), (5.3, 0.05, 4.32, 1.0))):
        cell = "brass2" if i == 2 else "iron2"
        a = x - 0.55 if rot == 0 else x - 0.2
        plain_box(mb, a, a + 1.1, y - 0.22, y + 0.22, z, z + 0.32, cell, (0.2, 0.3, 0.8, 0.7), sides="FBLRT")
    beam(mb, pyr, (-5.5, -0.3, 4.12), (-3.2, 0.1, 4.12), 0.22, 0.22, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(True, True), cap_cell="endgrain2")
    beam(mb, pyr, (-3.25, -0.25, 4.25), (-2.95, 0.45, 4.25), 0.5, 0.5, up=(0, 0, 1), bevel=0.06, cell="iron2", studs_per_cell=2.0, caps=(True, True), cap_cell="iron2")
    mb.boxes = [((0.0, 0.0, 2.0), (18.0, 3.0, 4.0))]
    return [mb]


@piece("Chandelier_Iron", "light", batch=11, front="any")
def chandelier_iron(key, rng, pyr):
    """An iron ring chandelier, 5 across, eight candles, four chains to a boss; hangs from its origin (hang it from a
    Ceiling_Beam_40's underside, y 219.6, so the ring is at y 217.2 like the greybox chandelier). The flames are one
    Neon mesh (Chandelier_Iron_Pane) carrying the room's light: Range 24, Brightness 1.4, #FFD9A0 (the greybox's)."""
    mb = MeshB(key)
    R, zr_ = 2.4, -2.4
    lathe(mb, [(0.18, 0.0), (0.3, -0.15), (0.22, -0.4), (0.0, -0.45)], n=6, cell="iron2", t=[0.9, 0.7, 0.5, 0.3])
    for k in range(4):
        a = math.tau * (k + 0.5) / 4
        p = (math.cos(a) * R, math.sin(a) * R, zr_ + 0.1)
        beam(mb, pyr, (0.0, 0.0, -0.3), p, 0.08, 0.08, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
        beam(mb, pyr, (0.0, 0.0, zr_), (math.cos(a) * (R - 0.1), math.sin(a) * (R - 0.1), zr_), 0.16, 0.16, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
    lathe(mb, [(R + 0.15, zr_ - 0.12), (R + 0.15, zr_ + 0.1), (R - 0.15, zr_ + 0.1), (R - 0.15, zr_ - 0.12), (R + 0.15, zr_ - 0.12)], n=12, cell="iron2", t=[0.2, 0.5, 0.7, 0.4, 0.2])
    orb(mb, (0.0, 0.0, zr_ - 0.1), 0.35, "brass2", s=0.6, t=(0.3, 0.9))
    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    pane.neon_colour = "#FFC46B"
    for k in range(8):
        a = math.tau * k / 8
        x, y = math.cos(a) * R, math.sin(a) * R
        lathe(mb, [(0.17, zr_ + 0.1), (0.16, zr_ + 0.85), (0.08, zr_ + 0.9), (0.0, zr_ + 0.88)], n=5, cell="wax2", t=[0.1, 0.85, 0.95, 1.0], centre=(x, y))
        h = zr_ + 0.9
        lo, hi = pane.vert((x, y, h + 0.02)), pane.vert((x, y, h + 0.5))
        ring = [pane.vert((x + math.cos(math.tau * j / 5) * 0.09, y + math.sin(math.tau * j / 5) * 0.09, h + 0.16)) for j in range(5)]
        for j in range(5):
            j2 = (j + 1) % 5
            pane.face((ring[j], ring[j2], hi), ((0, 0),) * 3)
            pane.face((ring[j2], ring[j], lo), ((0, 0),) * 3)
    pane.light = {"range": 24, "brightness": 1.4, "color": "#FFD9A0"}
    mb.shadow = False
    return [mb, pane]


@piece("Sconce_Candle", "light", batch=11)
def sconce_candle(key, rng, pyr):
    """A wall candle sconce: an iron plate, a curled arm, a brass cup and a candle 9.6 over the floor; its flame is a Neon
    mesh with a small Glow (Range 10, Brightness 1, #FFC46B). Origin: the floor under the plate, front -y."""
    mb = MeshB(key)
    rail(mb, pyr, -0.3, 0.3, -0.06, 9.1, h=1.5, d=0.12, bevel=0.0, cell="iron2", caps=(True, True))
    tube(mb, [(0.0, -0.1, 8.7), (0.0, -0.6, 8.55), (0.0, -1.0, 8.8), (0.0, -1.15, 9.3)], [0.08, 0.09, 0.09, 0.08], n=5, cell="iron2", t_range=(0.2, 0.8), up=(1, 0, 0))
    lathe(mb, [(0.12, 9.25), (0.42, 9.35), (0.4, 9.5), (0.18, 9.45), (0.0, 9.45)], n=8, cell="brass2", t=[0.3, 0.6, 0.9, 0.7, 0.5], centre=(0.0, -1.15))
    lathe(mb, [(0.16, 9.45), (0.15, 10.2), (0.07, 10.26), (0.0, 10.25)], n=6, cell="wax2", t=[0.1, 0.85, 0.95, 1.0], centre=(0.0, -1.15))
    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    pane.neon_colour = "#FFC46B"
    x, y, h = 0.0, -1.15, 10.26
    lo, hi = pane.vert((x, y, h + 0.02)), pane.vert((x, y, h + 0.5))
    ring = [pane.vert((x + math.cos(math.tau * j / 5) * 0.09, y + math.sin(math.tau * j / 5) * 0.09, h + 0.16)) for j in range(5)]
    for j in range(5):
        j2 = (j + 1) % 5
        pane.face((ring[j], ring[j2], hi), ((0, 0),) * 3)
        pane.face((ring[j2], ring[j], lo), ((0, 0),) * 3)
    pane.light = {"range": 10, "brightness": 1.0, "color": "#FFC46B"}
    mb.shadow = False
    return [mb, pane]


@piece("Shield_Wall_Round", "prop", batch=11)
def shield_wall_round(key, rng, pyr):
    """A round painted shield to hang on a wall, 3.2 across: red field, gold ring and boss (the shields cell's first
    quarter), a domed face and a rolled rim. Origin on the wall at its middle, face -y."""
    mb = MeshB(key)
    s0 = len(mb.v)
    lathe(mb, [(1.5, -0.12), (1.62, 0.0), (1.45, 0.12), (1.2, 0.18), (0.6, 0.27), (0.0, 0.3)], n=14, cell="shields", uvmode=("planar", 1.62, (0.0, 0.25)))
    orb(mb, (0.0, 0.0, 0.42), 0.32, "brass2", s=0.6, t=(0.3, 0.9), squash=(1.0, 1.0, 0.6))
    xform(mb, s0, Matrix.Translation((0.0, -0.15, 0.0)) @ Matrix.Rotation(math.radians(90.0), 4, "X"))
    mb.shadow = False
    return [mb]


@piece("Shield_Wall_Heater", "prop", batch=11)
def shield_wall_heater(key, rng, pyr):
    """A heater shield to hang on a wall, 2.6 wide and 3.2 tall: blue with a white band (the shields cell's second
    quarter), a brass edge. Origin on the wall at its middle, face -y."""
    mb = MeshB(key)
    outline = [(-1.3, 1.5), (-1.3, 0.4), (-1.1, -0.5), (-0.65, -1.2), (0.0, -1.7), (0.65, -1.2), (1.1, -0.5), (1.3, 0.4), (1.3, 1.5), (0.0, 1.62)]
    extrude(mb, outline, -0.32, -0.02, "shields", lambda x, z: (0.25 + 0.25 * (x + 1.4) / 2.8, (z + 1.75) / 3.45), rim_cell="brass2", rim_t=(0.3, 0.8), support=True)
    mb.shadow = False
    return [mb]


@piece("Tool_Wall", "furniture", batch=11)
def tool_wall(key, rng, pyr):
    """A smith's tool board, 6 x 4, on two battens: two hammers, tongs, a horseshoe and a rasp hung on iron pegs. Origin
    on the wall at its middle, front -y."""
    mb = MeshB(key)
    s0, t0, s1, t1 = rect_uv(pyr, "planks", 6.0, 4.0)
    face_y(mb, "planks", -3.0, 3.0, -2.0, 2.0, -0.2, -1, (s0, t0, s1, t1), flat=True)
    quad(mb, (-3.0, -0.2, 2.0), (3.0, -0.2, 2.0), (3.0, 0.0, 2.0), (-3.0, 0.0, 2.0), "planks", s0, t1 - 0.03, s1, t1)
    quad(mb, (-3.0, 0.0, -2.0), (-3.0, -0.2, -2.0), (-3.0, -0.2, 2.0), (-3.0, 0.0, 2.0), "planks", s0, t0, s0 + 0.03, t1)
    quad(mb, (3.0, -0.2, -2.0), (3.0, 0.0, -2.0), (3.0, 0.0, 2.0), (3.0, -0.2, 2.0), "planks", s1 - 0.03, t0, s1, t1)
    for z in (-1.45, 1.45):
        rail(mb, pyr, -3.2, 3.2, -0.35, z, h=0.45, d=0.3, bevel=0.06, caps=(True, True))
    pegs = [-2.2, -0.9, 0.6, 2.2]
    for x in pegs:
        beam(mb, pyr, (x, -0.2, 1.1), (x, -0.75, 1.15), 0.12, 0.12, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
    for x, ln, head in ((-2.2, 2.4, 0.7), (-0.9, 2.9, 1.0)):
        beam(mb, pyr, (x, -0.5, 1.0), (x, -0.5, 1.0 - ln), 0.16, 0.16, up=(0, 1, 0), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, True), cap_cell="endgrain2")
        beam(mb, pyr, (x - head / 2, -0.5, 1.05), (x + head / 2, -0.5, 1.05), 0.36, 0.36, up=(0, 0, 1), bevel=0.05, cell="iron2", u0=0.2, studs_per_cell=2.0, caps=(True, True), cap_cell="iron2")
    for a, b in (((0.35, -1.6), (0.85, 1.0)), ((0.85, -1.6), (0.35, 1.0))):
        beam(mb, pyr, (a[0], -0.45, a[1]), (b[0], -0.45, b[1]), 0.1, 0.14, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.3, studs_per_cell=2.0)
    orb(mb, (0.6, -0.55, -0.55), 0.12, "iron2", s=0.5)
    shoe = [(1.75, 0.0), (1.7, 0.55), (1.9, 0.95), (2.2, 1.08), (2.5, 0.95), (2.7, 0.55), (2.65, 0.0)]
    for (ax, az), (bx, bz) in zip(shoe, shoe[1:]):
        beam(mb, pyr, (ax, -0.42, az), (bx, -0.42, bz), 0.18, 0.12, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.4, studs_per_cell=2.0)
    beam(mb, pyr, (2.2, -0.42, -0.4), (2.2, -0.42, -1.75), 0.3, 0.06, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.6, studs_per_cell=2.0)
    mb.shadow = False
    return [mb]


@piece("Bellows", "furniture", batch=11)
def bellows(key, rng, pyr):
    """A smith's bellows on a timber stand, 5.5 long with its nozzle: two teardrop boards and a pleated leather bag,
    an iron nozzle at the front (-y) to blow into the hearth's side, handles at the back. 3.6 tall."""
    mb = MeshB(key)
    for x in (-0.85, 0.85):
        for y in (-1.3, 1.3):
            beam(mb, pyr, (x, y, 0.0), (x * 0.9, y * 0.9, 2.3), 0.3, 0.3, up=(0, 1, 0), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, False))
        beam(mb, pyr, (x * 0.95, -1.4, 0.9), (x * 0.95, 1.4, 0.9), 0.24, 0.24, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(True, True), cap_cell="endgrain2")
    half = [(0.0, -2.4), (0.5, -1.85), (0.95, -0.7), (1.12, 0.5), (0.95, 1.45), (0.5, 1.95), (0.0, 2.05)]
    out = half + [(-x, y) for x, y in reversed(half[1:-1])]

    def board(z0, tilt):
        s0 = len(mb.v)
        extrude(mb, [(x, -y) for x, y in out], 0.0, 0.22, "planks", lambda x, z: (0.3 + 0.1 * x, 0.2 + 0.12 * z), rim_cell="timber2", rim_t=(tr(32), tr(52)), support=False)
        xform(mb, s0, Matrix.Translation((0.0, 0.0, z0)) @ Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Rotation(math.radians(90.0), 4, "X"))

    board(2.35, 0.0)
    board(3.3, 7.0)

    def ring_at(z, sc, tilt):
        m = Matrix.Translation((0.0, 0.0, z)) @ Matrix.Rotation(math.radians(tilt), 4, "X")
        return [m @ Vector((x * sc, y * sc, 0.0)) for x, y in out]

    loops = [ring_at(2.56, 0.95, 0.0), ring_at(2.95, 1.06, 3.5), ring_at(3.3, 0.95, 7.0)]
    n = len(out)
    st = len(mb.f)
    ids = [[mb.vert((p.x, p.y, p.z)) for p in loop] for loop in loops]
    for i in range(2):
        for k in range(n):
            k2 = (k + 1) % n
            mb.face((ids[i][k], ids[i][k2], ids[i + 1][k2], ids[i + 1][k]), (uv("leather", k / n, 0.5 * i), uv("leather", (k + 1) / n, 0.5 * i), uv("leather", (k + 1) / n, 0.5 * i + 0.5), uv("leather", k / n, 0.5 * i + 0.5)))
    fix_winding(mb, st, (0.0, 0.0, 2.95))
    tube(mb, [(0.0, -2.2, 2.62), (0.0, -2.9, 2.58), (0.0, -3.5, 2.5)], [0.32, 0.2, 0.13], n=6, cell="iron2", t_range=(0.2, 0.8), up=(1, 0, 0))
    lathe(mb, [(0.36, -0.1), (0.36, 0.15), (0.0, 0.15)], n=6, cell="brass2", t=[0.3, 0.7, 0.9], centre=(0.0, 0.0))
    xform(mb, len(mb.v) - 13, Matrix.Translation((0.0, -2.3, 2.62)) @ Matrix.Rotation(math.radians(90.0), 4, "X"))
    for z, tilt in ((2.45, 0.0), (3.42, 7.0)):
        m = Matrix.Translation((0.0, 0.0, z)) @ Matrix.Rotation(math.radians(tilt), 4, "X")
        a, b = m @ Vector((0.0, 1.9, 0.0)), m @ Vector((0.0, 3.1, 0.0))
        beam(mb, pyr, (a.x, a.y, a.z), (b.x, b.y, b.z), 0.3, 0.2, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, True), cap_cell="endgrain2")
    mb.boxes = [((0.0, 0.0, 1.5), (2.4, 4.2, 3.0))]
    return [mb]


@piece("Quench_Trough", "furniture", batch=11)
def quench_trough(key, rng, pyr):
    """A plank quench trough, 4.5 long, 2 wide, 2 tall, bound with iron, full of dark water; on two feet."""
    mb = MeshB(key)
    L, W, H = 2.25, 1.0, 2.0
    s0, t0, s1, t1 = rect_uv(pyr, "planks", 4.5, 2.0)
    face_y(mb, "planks", -L, L, 0.35, H, -W, -1, (s0, t0, s1, t1), flat=True)
    face_y(mb, "planks", -L, L, 0.35, H, W, 1, (s0, t0, s1, t1), flat=True)
    face_y(mb, "planks", -L + 0.2, L - 0.2, 0.9, H, W - 0.2, -1, (s0, t0, s1, t1))
    face_y(mb, "planks", -L + 0.2, L - 0.2, 0.9, H, -W + 0.2, 1, (s0, t0, s1, t1))
    for x, sgn in ((-L, -1), (L, 1)):
        if sgn < 0:
            quad(mb, (x, W, 0.35), (x, -W, 0.35), (x, -W, H), (x, W, H), "planks", t0, s0, t0 + 0.25, s0 + 0.25)
            quad(mb, (x + 0.2, -W + 0.2, 0.9), (x + 0.2, W - 0.2, 0.9), (x + 0.2, W - 0.2, H), (x + 0.2, -W + 0.2, H), "planks", t0, s0, t0 + 0.2, s0 + 0.2)
        else:
            quad(mb, (x, -W, 0.35), (x, W, 0.35), (x, W, H), (x, -W, H), "planks", t0, s0, t0 + 0.25, s0 + 0.25)
            quad(mb, (x - 0.2, W - 0.2, 0.9), (x - 0.2, -W + 0.2, 0.9), (x - 0.2, -W + 0.2, H), (x - 0.2, W - 0.2, H), "planks", t0, s0, t0 + 0.2, s0 + 0.2)
    quad(mb, (-L + 0.2, -W + 0.2, 1.62), (L - 0.2, -W + 0.2, 1.62), (L - 0.2, W - 0.2, 1.62), (-L + 0.2, W - 0.2, 1.62), "water2", 0.1, 0.1, 0.9, 0.9)
    for y in (-W + 0.1, W - 0.1):
        rail(mb, pyr, -L - 0.05, L + 0.05, y, H + 0.08, h=0.2, d=0.32, bevel=0.0, caps=(True, True))
    for x in (-L + 0.1, L - 0.1):
        beam(mb, pyr, (x, -W - 0.05, H + 0.08), (x, W + 0.05, H + 0.08), 0.32, 0.2, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(True, True), cap_cell="endgrain2")
    for x in (-1.2, 1.2):
        for y, sgn in ((-W - 0.03, -1), (W + 0.03, 1)):
            beam(mb, pyr, (x, y, 0.35), (x, y, H), 0.24, 0.06, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.2, studs_per_cell=2.0)
        beam(mb, pyr, (x, -W - 0.2, 0.17), (x, W + 0.2, 0.17), 0.4, 0.34, up=(0, 0, 1), bevel=0.04, cell="timber2", studs_per_cell=T2, caps=(True, True), cap_cell="endgrain2")
    quad(mb, (-L, -W, 0.35), (-L, W, 0.35), (L, W, 0.35), (L, -W, 0.35), "planks", s0, t0, s1, t0 + 0.2)
    mb.boxes = [((0.0, 0.0, 1.05), (4.5, 2.0, 2.1))]
    return [mb]


@piece("Coal_Pile", "furniture", batch=11)
def coal_pile(key, rng, pyr):
    """A heap of coal in a low three-sided plank bin, 4 wide, with a few lumps spilled and a shovel stuck in."""
    mb = MeshB(key)
    for (x0, x1, y0, y1) in ((-2.0, 2.0, 1.5, 1.75), (-2.0, -1.75, -1.4, 1.5), (1.75, 2.0, -1.4, 1.5)):
        plain_box(mb, x0, x1, y0, y1, 0.0, 1.3, "planks", (0.1, 0.2, 0.6, 0.36), sides="FBLRT")
    rock(mb, pyr, (3.5, 2.8, 1.9), freq=2, cell="coal", flat=0.12, sink=0.25, offset=(0.0, 0.1, 0.0))
    for (x, y, s) in ((-1.0, -1.9, 0.5), (0.6, -2.1, 0.4), (1.4, -1.7, 0.35)):
        rock(mb, pyr, (s, s * 0.9, s * 0.7), freq=1, cell="coal", flat=0.2, sink=0.05, offset=(x, y, 0.0))
    beam(mb, pyr, (0.5, 0.2, 1.0), (1.2, 0.6, 3.6), 0.14, 0.14, up=(0, 1, 0), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, True), cap_cell="endgrain2")
    plain_box(mb, 0.25, 0.85, 0.07, 0.33, 0.2, 1.1, "iron2", (0.2, 0.3, 0.8, 0.7), sides="FBLR")
    mb.boxes = [((0.0, 0.0, 0.7), (4.0, 3.4, 1.4))]
    return [mb]


SIGN_HALF, SIGN_H = 14.7, 3.2  # the board's half width and half height
SIGN_GROOVE, SIGN_STRIP = 0.7, 0.4  # the groove between the planks (z -0.7..0.7, the notches') and the planks' frame there


def sign_slab(mb, a, b):
    """The board of half width a and half height b, from y -1.4 (the front) to -0.8 (T66). Before T66 one extrude()
    mapped the cell as (|x| / a, z) over triangles that crossed x = 0, so the texture slid along them: the end border's
    column ran out along the board as bright bands with dark-to-brown ramps between, which read in Studio as two round
    logs (and at Gate S as the grooves). Now it is cut as it was painted: two planks, each framed by the cell's lit
    border (top, bottom, the notched end, and a strip of the frame along the groove: the Gate S lines, kept), a walnut
    groove between them with the end border running down it to the notch, and each half its own triangles so the cell
    maps flat. Front and back sit WELD_GAP inside a hard_rim. The same 92 triangles as before (15 per half a face, the
    rim 32)."""
    y0, y1 = -1.4, -0.8
    g = WELD_GAP
    gz, sz = SIGN_GROOVE, SIGN_GROOVE + SIGN_STRIP
    rows = 13.0 / 80.0  # the cell's frame: 13 of its 80 rows (edge, lit line, raised band, dark line)

    def rest(x, z):
        return (abs(x) / a, (z + b) / (2.0 * b))

    regions = [  # the right half, counter-clockwise from the front, with its (s, t) map
        ([(0.0, sz), (a, sz), (a, b - 0.8), (a - 0.9, b), (0.0, b)], rest),
        ([(0.0, gz), (a, gz), (a, sz), (0.0, sz)], lambda x, z: (abs(x) / a, rows * (z - gz) / SIGN_STRIP)),
        ([(0.0, -gz), (a - 0.9, -gz), (a - 0.9, gz), (0.0, gz)], lambda x, z: (abs(x) / a, 0.5 + 0.3 * z / gz)),
        ([(a - 0.9, -gz), (a, -gz), (a - 0.55, 0.0), (a, gz), (a - 0.9, gz)], lambda x, z: (abs(x) / a, 0.5 + 0.3 * z / gz)),
        ([(0.0, -sz), (a, -sz), (a, -gz), (0.0, -gz)], lambda x, z: (abs(x) / a, 1.0 - rows * (-gz - z) / SIGN_STRIP)),
        ([(0.0, -b), (a - 0.9, -b), (a, -b + 0.8), (a, -sz), (0.0, -sz)], rest),
    ]
    for sgn in (1.0, -1.0):
        for poly, fn in regions:
            pts = [Vector((sgn * x, z)) for x, z in poly]
            if sgn < 0:
                pts.reverse()
            tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in pts]])
            front = [mb.vert((p.x, y0 + g, p.y)) for p in pts]
            back = [mb.vert((p.x, y1 - g, p.y)) for p in pts]
            for i, j, k in tris:
                if (pts[j] - pts[i]).cross(pts[k] - pts[i]) < 0:
                    j, k = k, j
                mb.face((front[i], front[j], front[k]), tuple(uv("signboard", *fn(pts[q].x, pts[q].y)) for q in (i, j, k)))
                mb.face((back[i], back[k], back[j]), tuple(uv("signboard", *fn(pts[q].x, pts[q].y)) for q in (i, k, j)))
    half = [(0.0, -b), (a - 0.9, -b), (a, -b + 0.8), (a, -gz), (a - 0.55, 0.0), (a, gz), (a, b - 0.8), (a - 0.9, b), (0.0, b)]
    outline = half + [(-x, z) for x, z in reversed(half[1:-1])]
    return hard_rim(mb, outline, y0, y1, "timber2", (tr(32), tr(52)))


def sign_bracket(mb, pyr, x, b):
    """One iron bracket over the board at x (as before: arm, stay, hanger), its wall plate a hard_box (T66)."""
    beam(mb, pyr, (x, 0.0, b + 1.1), (x, -1.25, b + 1.1), 0.18, 0.18, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
    tube(mb, [(x, 0.0, b + 2.2), (x, -0.5, b + 1.9), (x, -0.95, b + 1.3)], [0.08, 0.09, 0.08], n=5, cell="iron2", t_range=(0.2, 0.8), up=(1, 0, 0))
    beam(mb, pyr, (x, -1.12, b + 1.05), (x, -1.12, b - 0.05), 0.1, 0.1, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.3, studs_per_cell=2.0)
    hard_box(mb, x - 0.35, x + 0.35, -0.08, 0.0, b + 0.9, b + 2.4, "iron2", (0.2, 0.3, 0.8, 0.7), sides="FLRT", primary="F")


@piece("Sign_Board_Carved", "building", batch=11)
def sign_board_carved(key, rng, pyr):
    """The big carved board the station's word stands on: 29.4 x 6.4 of dark walnut with a raised, lit border and
    notched ends, hung 0.8 off the wall on two iron brackets. Origin on the wall at the board's middle; its front face is
    1.4 out (y -1.4): set the word's back there, centred (Word_UPGRADES has no back of its own). T66: sign_slab."""
    mb = MeshB(key)
    a, b = SIGN_HALF, SIGN_H
    sign_slab(mb, a, b)
    for x in (-10.0, 10.0):
        sign_bracket(mb, pyr, x, b)
    mb.shadow = True
    return [mb]


@piece("Canopy_Striped_16", "building", batch=11)
def canopy_striped_16(key, rng, pyr):
    """The forge's striped canopy over its 16-wide door (the greybox's x 54..60, z 4..20): red and cream cloth from a
    batten just over the lintel, sloping 6 out with a sag, a scalloped valance, an iron front rod and two tie rods up to
    the wall. Two-sided cloth, no collision (the bots' walks pass under it). Origin: the wall face at the door's top
    middle (y 215.5), front -y."""
    mb = MeshB(key, role="cloth")
    cols, rows = 17, 4
    pts, uvs = [], []
    for i in range(rows):
        f = i / (rows - 1.0)
        row, urow = [], []
        for j in range(cols):
            x = -8.0 + 16.0 * j / (cols - 1)
            sag = 0.3 * math.sin(math.pi * f) + 0.08 * math.sin(math.pi * (x + 8.0) / 4.0) ** 2
            row.append((x, -0.15 - 5.85 * f, 1.85 - 2.45 * f - sag))
            urow.append(((x + 8.0) / 16.0, 1.0 - 0.82 * f))
        pts.append(row)
        uvs.append(urow)
    sheet(mb, pts[::-1], uvs[::-1], "canopy")
    hem_top, hem_bot, hem_uv_t, hem_uv_b = [], [], [], []
    for j in range(cols * 2 - 1):
        x = -8.0 + 16.0 * j / (cols * 2 - 2)
        lobe = abs(math.sin(math.pi * (x + 8.0) / 1.6))
        hem_top.append((x, -6.0, -0.6 - 0.08 * math.sin(math.pi * (x + 8.0) / 4.0) ** 2))
        hem_bot.append((x, -6.0, -0.95 - 0.5 * lobe))
        hem_uv_t.append(((x + 8.0) / 16.0, 0.17))
        hem_uv_b.append(((x + 8.0) / 16.0, 0.02))
    sheet(mb, [hem_bot, hem_top], [hem_uv_b, hem_uv_t], "canopy")
    rail(mb, pyr, -8.1, 8.1, -6.05, -0.66, h=0.2, d=0.2, bevel=0.0, cell="iron2")
    rail(mb, pyr, -8.2, 8.2, -0.3, 1.9, h=0.5, d=0.45, bevel=0.06, caps=(True, True))
    for x in (-7.8, 7.8):
        beam(mb, pyr, (x, -5.95, -0.6), (x, -0.05, 5.6), 0.12, 0.12, up=(1, 0, 0), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
        plain_box(mb, x - 0.3, x + 0.3, -0.08, 0.0, 5.2, 6.0, "iron2", (0.2, 0.3, 0.8, 0.7), sides="FLRT")
    mb.shadow = True
    return [mb]


@piece("Wall_Low_Stone_10", "prop", batch=11)
def wall_low_stone_10(key, rng, pyr):
    """A low courtyard wall of dressed stone, 10 long, 1 thick, 1.2 tall, under a coping (the greybox's two solid walls
    at x 50..60). Front +-y alike; origin at its middle on the ground."""
    mb = MeshB(key)
    for y, sgn in ((-0.5, -1), (0.5, 1)):
        face_y(mb, "masonry", -5.0, 5.0, 0.0, 1.0, y, sgn, rect_uv(pyr, "masonry", 10.0, 1.0), flat=True)
    for x, sgn in ((-5.0, -1), (5.0, 1)):
        if sgn < 0:
            quad(mb, (x, 0.5, 0.0), (x, -0.5, 0.0), (x, -0.5, 1.0), (x, 0.5, 1.0), "masonry", 0.1, 0.1, 0.2, 0.2)
        else:
            quad(mb, (x, -0.5, 0.0), (x, 0.5, 0.0), (x, 0.5, 1.0), (x, -0.5, 1.0), "masonry", 0.1, 0.1, 0.2, 0.2)
    beam(mb, pyr, (-5.15, 0.0, 1.1), (5.15, 0.0, 1.1), 1.3, 0.3, up=(0, 0, 1), bevel=0.08, cell="plinth", u0=0.2, studs_per_cell=16.0, caps=(True, True), cap_cell="plinth")
    mb.boxes = [((0.0, 0.0, 0.625), (10.0, 1.0, 1.25))]
    return [mb]


@piece("Tree_Large_Green", "tree", batch=12, front="any")
def tree_large_green(key, rng, pyr):
    """The hero tree in summer: the orange hero's build (its own random layout) with green clusters and three autumn
    accents up top, for a sunny-day town. The trunk is on world_atlas.png (the autumn trees' bark); the canopy,
    Tree_Large_Green_CanopyLow (HubFx drops leaves from it), on world_atlas_2.png."""
    trunk = MeshB(key)
    canopy = MeshB(key + "_CanopyLow", role="canopy")
    trunk_with_limbs(trunk, pyr, 11.5, 2.05, HERO_LIMBS)
    puffs = tiered_puffs(pyr, HERO_TIERS)
    order = sorted(range(len(puffs)), key=lambda i: -(puffs[i].c.z + 0.4 * puffs[i].c.x))
    for i in (order[1], order[4], order[8]):
        puffs[i].cell = "leaf_amber"
    core = Puff((0, 0, 13.4), 6.2, 5.4, 3.6, 1.0, core=True)
    trunk.boxes = [((0, 0, 5.0), (2.8, 2.8, 10.0))]
    cluster_canopy(canopy, pyr, puffs, core, "leaf_green")
    return [trunk, canopy]


# ─── Town kit, run 1 (batches 13 to 16): everything outside the rooms ────────
# 13 the rest of the building kit for the Library, Classes hall, Locker, Shop and Vault (sheet 2; the two striped
# canopies on sheet 3), 14 the plaza, terrace, portal, Hall of Fame, yard and lookout (sheet 3), 15 the river and its
# bridges (sheet 3), 16 nature and the island's rim and underside (sheets 1, 2 and 3). Every number is the greybox's
# (world/70_town_*.luau, architecture-town.md sections 1 and 2). A slab, kerb or bridge is cut to its greybox part's
# exact size, so each is its own mesh; a piece that must stay solid carries the greybox part's box (boxes), and floors
# stay collided by the greybox slab made invisible, as the Forge's floor does.

ATTIC = 12.0  # the Classes hall's attic storey, 236.5 to 248.5


def rail_c(mb, pyr, x0, x1, y, z, h=0.8, d=0.5, bevel=0.1, cell="timber3", caps=(False, False)):
    """rail() on any sheet's timber, its end grain from the same sheet."""
    cap = {"timber2": "endgrain2", "timber3": "endgrain3", "timber": "endgrain"}.get(cell, cell)
    beam(mb, pyr, (x0, y, z), (x1, y, z), d, h, up=(0, 0, 1), bevel=bevel, cell=cell, studs_per_cell=T2, support=False, caps=caps, cap_cell=cap)


def post_c(mb, pyr, x, y, z0, z1, w=1.2, d=0.5, u0=POST_U, bevel=0.12, cell="timber3"):
    beam(mb, pyr, (x, y, z0), (x, y, z1), w, d, up=(0, 1, 0), bevel=bevel, cell=cell, u0=u0, studs_per_cell=T2, support=False)


def split(lo, hi, step):
    """Break points from lo to hi at most step apart (equal parts)."""
    n = max(1, int(math.ceil((hi - lo) / step - 1e-6)))
    return [lo + (hi - lo) * i / n for i in range(n + 1)]


def grid_breaks(lo, hi, period):
    """lo, every multiple of period strictly between, hi: a world-anchored tile grid."""
    out = [lo]
    k = math.floor(lo / period + 1e-6) + 1
    while k * period < hi - 1e-6:
        if k * period > lo + 1e-6:
            out.append(k * period)
        k += 1
    out.append(hi)
    return out


def door_wall(key, pyr, h=6.0, ox=5.2, oz=14.0, stone=False):
    """A ground-storey doorway module 2h long between its jamb centres, the opening 2 ox clear and oz tall (an open arch,
    no leaf, inside the greybox's door gap), lined through the wall, a stone threshold flush with the floor. Timber: the
    Forge door's build at this width (stone-footed jambs, a lintel on knee braces, braces in the header). Stone: the
    Vault's (rusticated quoins up both jambs, a flat arch of voussoirs with a proud keystone, a stone-lined reveal)."""
    mb = MeshB(key)
    yo, yi = -HB, HB
    if not stone:
        for sgn in (-1.0, 1.0):
            a, b = sorted((sgn * (ox - 0.05), sgn * (h + 0.85)))
            s0, t0, s1, t1 = rect_uv(pyr, "plinth", b - a, 3.0)
            face_y(mb, "plinth", a, b, 0.0, 3.0, yo - 0.35, -1, (s0, t0, s1, t1))
            xin = sgn * (ox - 0.05)
            if sgn < 0:
                quad(mb, (xin, yo - 0.35, 0.0), (xin, yo + 0.2, 0.0), (xin, yo + 0.2, 3.0), (xin, yo - 0.35, 3.0), "plinth", 0.1, 0.0, 0.2, 0.75)
            else:
                quad(mb, (xin, yo + 0.2, 0.0), (xin, yo - 0.35, 0.0), (xin, yo - 0.35, 3.0), (xin, yo + 0.2, 3.0), "plinth", 0.1, 0.0, 0.2, 0.75)
            quad(mb, (a, yo - 0.35, 3.0), (b, yo - 0.35, 3.0), (b, yo + 0.2, 3.0), (a, yo + 0.2, 3.0), "plinth", 0.2, 0.7, 0.4, 0.75)
            post(mb, pyr, sgn * h, yo - 0.15, 3.0, oz, w=1.6, d=0.7, u0=0.3, bevel=0.14)
            beam(mb, pyr, (sgn * (ox - 0.1), yo - 0.2, oz - 2.6), (sgn * (ox - 2.0), yo - 0.2, oz), 0.75, 0.55, up=(0, 1, 0), bevel=0.1, cell="timber2", studs_per_cell=T2, support=False)
        beam(mb, pyr, (-(h + 1.3), yo - 0.25, oz + 0.7), (h + 1.3, yo - 0.25, oz + 0.7), 0.95, 1.4, up=(0, 0, 1), bevel=0.15, cell="timber2", studs_per_cell=T2, support=True, caps=(True, True), cap_cell="endgrain2")
        wall_face(mb, pyr, "plaster_out", -h, h, oz + 1.4, STOREY_G, yo, -1)
        rail(mb, pyr, -h, h, yo - 0.15, 20.6, h=0.8, d=0.6)
        post(mb, pyr, 0.0, yo - 0.1, oz + 1.4, 20.2, w=0.9, u0=None)
        brace(mb, pyr, (-(h - 1.2), oz + 1.5), (-0.45, 19.9), yo - 0.1)
        brace(mb, pyr, (h - 1.2, oz + 1.5), (0.45, 19.9), yo - 0.1)
        reveal(mb, "planks", -ox, ox, 0.0, oz, yo, yi, sides="LRT")
    else:
        z, k = 0.0, 0
        while z < oz - 1e-6:  # quoins: long and short blocks in turn, proud of the plaster, a joint between each
            hgt = min(2.0, oz - z)
            wide = 2.3 if k % 2 == 0 else 1.6
            for sgn in (-1.0, 1.0):
                xa, xb = sorted((sgn * ox, sgn * (ox + wide)))
                yf = yo - 0.42
                face_y(mb, "plinth", xa, xb, z + 0.04, z + hgt - 0.04, yf, -1, rect_uv(pyr, "plinth", xb - xa, hgt))
                xin, xout = sgn * ox, sgn * (ox + wide)
                for xx, toward in ((xin, -sgn), (xout, sgn)):
                    face_toward(mb, [(xx, yf, z + 0.04), (xx, yo, z + 0.04), (xx, yo, z + hgt - 0.04), (xx, yf, z + hgt - 0.04)],
                                [uv("plinth", 0.1, 0.1), uv("plinth", 0.14, 0.1), uv("plinth", 0.14, 0.4), uv("plinth", 0.1, 0.4)], (toward, 0, 0))
                face_toward(mb, [(xa, yf, z + hgt - 0.04), (xb, yf, z + hgt - 0.04), (xb, yo, z + hgt - 0.04), (xa, yo, z + hgt - 0.04)],
                            [uv("plinth", 0.2, 0.8), uv("plinth", 0.4, 0.8), uv("plinth", 0.4, 0.85), uv("plinth", 0.2, 0.85)], (0, 0, 1))
            z += hgt
            k += 1
        n, rise = 7, 2.4
        for i in range(n):  # a flat arch: voussoirs radiating from below, the middle one a proud keystone
            b0, b1 = -ox + 2 * ox * i / n + 0.04, -ox + 2 * ox * (i + 1) / n - 0.04
            t0_, t1_ = -(ox + 1.0) + 2 * (ox + 1.0) * i / n + 0.05, -(ox + 1.0) + 2 * (ox + 1.0) * (i + 1) / n - 0.05
            top = oz + rise + (0.6 if i == n // 2 else 0.0)
            front = yo - (0.6 if i == n // 2 else 0.45)
            outline = [(b0, oz), (b1, oz), (t1_, top), (t0_, top)]
            extrude(mb, outline, front, yo + 0.1, "plinth", lambda x, zz: (0.5 + 0.08 * x / ox, 0.15 + 0.7 * (zz - oz) / (rise + 0.6)), rim_cell="plinth", rim_t=(0.82, 0.9), support=False)
        wall_face(mb, pyr, "plaster_out", -h, h, oz, STOREY_G, yo, -1)
        rail(mb, pyr, -h, h, yo - 0.15, 20.6, h=0.8, d=0.6)
        reveal(mb, "masonry", -ox, ox, 0.0, oz, yo, yi, sides="LRT")
    s0, t0, s1, t1 = rect_uv(pyr, "plinth", 2 * ox, 3.8)
    quad_flat(mb, (-ox, yo - 0.4, 0.06), (ox, yo - 0.4, 0.06), (ox, yi + 0.4, 0.06), (-ox, yi + 0.4, 0.06), "plinth", s0, t0, s1, t1)
    quad(mb, (-ox, yo - 0.4, -0.3), (ox, yo - 0.4, -0.3), (ox, yo - 0.4, 0.06), (-ox, yo - 0.4, 0.06), "plinth", s0, t0, s1, t0 + 0.05)
    for sgn in (-1.0, 1.0):  # inside: posts, a lintel beam, ochre plaster over it
        post(mb, pyr, sgn * h, yi + 0.12, 0.0, oz, w=1.5, d=0.6, u0=0.3, bevel=0.12)
    beam(mb, pyr, (-(h + 0.8), yi + 0.2, oz + 0.6), (h + 0.8, yi + 0.2, oz + 0.6), 0.75, 1.2, up=(0, 0, 1), bevel=0.12, cell="timber2", studs_per_cell=T2, support=False)
    wall_face(mb, pyr, "plaster_in", -h, h, oz + 1.2, STOREY_G, yi, 1)
    rail(mb, pyr, -h, h, yi + 0.15, 20.6, h=0.8, d=0.6)
    mb.shadow = True
    return [mb]


@piece("Wall_Ground_Door_12", "room", batch=13)
def wall_ground_door_12(key, rng, pyr):
    """The town's doorway, 12 between the jamb centres (the greybox doors are 12 x 14): the Forge door's build, the
    opening 10.4 clear and 14 tall inside the 12-wide door gap (as the Forge's 14.4 sits in its 16)."""
    return door_wall(key, pyr)


@piece("Wall_Ground_Door_12_Stone", "room", batch=13)
def wall_ground_door_12_stone(key, rng, pyr):
    """The Vault's doorway, 12 between the jamb centres: rusticated stone quoins up both jambs, a flat arch of seven
    voussoirs with a proud keystone, a stone-lined reveal; inside as the timber door."""
    return door_wall(key, pyr, stone=True)


@piece("Wall_Ground_Plain_7", "room", batch=13)
def wall_ground_plain_7(key, rng, pyr):
    """Ground-storey wall, 7 long: closes the Classes hall's front (23 = 7 + 8 + 8 either side of its 12 door)."""
    return ground_wall(key, pyr, 7.0)


@piece("Wall_Ground_Window_8_Barred", "room", batch=13)
def wall_ground_window_8_barred(key, rng, pyr):
    """Wall_Ground_Window_8 with square iron bars and two flat bands in place of the lattice: the Vault's windows."""
    return ground_wall(key, pyr, 8.0, "barred")


@piece("Wall_Upper_Plain_7", "room", batch=13)
def wall_upper_plain_7(key, rng, pyr):
    """Upper-storey wall, 7 long: where a corner turret takes 7 of a run (37 = 7 + 6 + 8 + 8 + 8, 31 = 7 + 8 + 8 + 8)."""
    return upper_wall(key, pyr, 7.0)


@piece("Wall_Upper_Window_8_Green", "room", batch=13)
def wall_upper_window_8_green(key, rng, pyr):
    """Wall_Upper_Window_8 with green shutters (the Shop)."""
    return upper_wall(key, pyr, 8.0, "green")


@piece("Wall_Upper_Window_8_Blue", "room", batch=13)
def wall_upper_window_8_blue(key, rng, pyr):
    """Wall_Upper_Window_8 with blue shutters (the Library)."""
    return upper_wall(key, pyr, 8.0, "blue")


@piece("Wall_Upper_Window_8_Ochre", "room", batch=13)
def wall_upper_window_8_ochre(key, rng, pyr):
    """Wall_Upper_Window_8 with ochre shutters (the Locker)."""
    return upper_wall(key, pyr, 8.0, "ochre")


@piece("Wall_Upper_Window_8_Barred", "room", batch=13)
def wall_upper_window_8_barred(key, rng, pyr):
    """Wall_Upper_Window_8 with an iron grille in the reveal and no shutters (the Vault)."""
    return upper_wall(key, pyr, 8.0, "barred")


@piece("Wall_Attic_Plain_8", "room", batch=13)
def wall_attic_plain_8(key, rng, pyr):
    """The Classes hall's attic storey (236.5 to 248.5), 8 long: the upper storey's build 12 tall, its own string course
    jettied over the storey below."""
    return upper_wall(key, pyr, 8.0, H=ATTIC)


@piece("Wall_Attic_Plain_6", "room", batch=13)
def wall_attic_plain_6(key, rng, pyr):
    """Attic storey wall, 6 long."""
    return upper_wall(key, pyr, 6.0, H=ATTIC)


@piece("Wall_Attic_Window_8", "room", batch=13)
def wall_attic_window_8(key, rng, pyr):
    """Attic storey wall, 8 long, with a glazed window and red shutters."""
    return upper_wall(key, pyr, 8.0, "window", H=ATTIC)


@piece("Corner_Post_Attic", "room", batch=13, front="any")
def corner_post_attic(key, rng, pyr):
    """The attic storey's corner: Corner_Post_Upper's collar and post, 12 tall."""
    mb = MeshB(key)
    beam(mb, pyr, (0, 0, 0.0), (0, 0, 0.8), 4.9, 4.9, up=(0, 1, 0), bevel=0.15, cell="timber2", u0=0.4, studs_per_cell=T2, support=False, caps=(True, True), cap_cell="endgrain2")
    beam(mb, pyr, (0, 0, 0.75), (0, 0, 1.25), 4.25, 4.25, up=(0, 1, 0), bevel=0.1, cell="timber2", u0=0.5, studs_per_cell=T2, support=False, caps=(False, True), cap_cell="endgrain2")
    beam(mb, pyr, (0, 0, 1.2), (0, 0, ATTIC), 3.2, 3.2, up=(0, 1, 0), bevel=0.25, cell="timber2", u0=0.05, studs_per_cell=T2, support=True)
    mb.shadow = True
    return [mb]


def roof_courses(mb, pyr, L, tiles, run0=0.0):
    """Roof_Slope_18's pan-tile courses over L along the ridge (tiles across it; the cell holds four), from run0 (0: the
    eave, with the rounded tile tips) up to the ridge line. The courses keep the 18's grid and its wobble's end values,
    so modules of any length meet without a seam."""
    rows, lift = 9, 0.32
    ys = [ROOF_RUN * i / rows for i in range(rows + 1)]
    half = L / 2.0
    tile_w = L / tiles

    def wob(x, i):
        return 0.05 * math.sin(math.tau * (x + half) / L * 2 + i * 1.3)

    for i in range(rows):
        if ys[i + 1] <= run0 + 1e-6:
            continue
        y0, y1 = max(ys[i], run0), min(ys[i + 1] + 0.06, ROOF_RUN)
        eave = i == 0 and run0 <= 0.0
        if eave:
            segs = 2 * tiles
            xs = [-half + L * j / segs for j in range(segs + 1)]
            spans = [((j % 8) * 0.125, (j % 8) * 0.125 + 0.125) for j in range(segs)]
        else:
            xs, spans, done = [-half], [], 0
            while done < tiles:
                n = min(4, tiles - done)
                done += n
                xs.append(-half + tile_w * done)
                spans.append((0.0, n / 4.0))
        low, high, under = [], [], []
        for j, x in enumerate(xs):
            tip = (0.22 if j % 2 else -0.06) if eave and 0 < j < len(xs) - 1 else 0.0
            low.append(mb.vert(roof_pt(x, y0 - tip, lift + wob(x, i))))
            high.append(mb.vert(roof_pt(x, y1, 0.02 + 0.5 * wob(x, i))))
            under.append(mb.vert(roof_pt(x, y0 - tip * 0.6, -0.04 if i else -0.5)))
        for j in range(len(xs) - 1):
            s1, s2 = spans[j]
            mb.face((low[j], low[j + 1], high[j + 1], high[j]), (uv("roof_tile", s1, 0.0), uv("roof_tile", s2, 0.0), uv("roof_tile", s2, 0.98), uv("roof_tile", s1, 0.98)))
            mb.face((under[j], under[j + 1], low[j + 1], low[j]), (uv("roof_tile", s1, 0.0), uv("roof_tile", s2, 0.0), uv("roof_tile", s2, 0.05), uv("roof_tile", s1, 0.05)))


@piece("Roof_Slope_14", "room", batch=13)
def roof_slope_14(key, rng, pyr):
    """Roof_Slope_18's build 14 along the ridge (nine tiles a course): closes the Classes hall's 68-long roof
    (18 + 18 + 18 + 14) and the runs beside a turret (14 + 14 + 14 beside the 12 behind it)."""
    mb = MeshB(key)
    roof_courses(mb, pyr, 14.0, 9)
    rail(mb, pyr, -7.0, 7.0, -0.25, -0.2, h=0.9, d=0.5, bevel=0.08)
    s0, t0, s1, t1 = rect_uv(pyr, "planks", 14.0, 2.9)
    quad(mb, (-7.0, 0.0, 0.03), (-7.0, 2.9, 0.03), (7.0, 2.9, 0.03), (7.0, 0.0, 0.03), "planks", t0, s0, t1, s1)
    for x in (-5.25, -1.75, 1.75, 5.25):
        beam(mb, pyr, (x, 1.55, -0.15), (x, -0.3, -0.45), 0.45, 0.4, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, True), cap_cell="endgrain2")
    mb.shadow = True
    return [mb]


@piece("Roof_Slope_Upper_12", "room", batch=13)
def roof_slope_upper_12(key, rng, pyr):
    """The upper half of a roof slope, 12 along the ridge, from 12 up the run to the ridge line: the roof behind a tower
    that stands on the eave (the Classes gate tower, the Library and Vault turrets). Origin as Roof_Slope_18 (the eave
    line), so it places on the same numbers; its lower edge meets the tower's inner face."""
    mb = MeshB(key)
    roof_courses(mb, pyr, 12.0, 8, run0=12.0)
    mb.shadow = True
    return [mb]


@piece("Roof_Ridge_14", "room", batch=13)
def roof_ridge_14(key, rng, pyr):
    """Round ridge tiles over 14 of ridge, five rolls with a neck at each joint (Roof_Ridge_18's build)."""
    mb = MeshB(key)
    prof = [(-1.3, -0.62), (-1.0, -0.12), (-0.55, 0.28), (0.0, 0.42), (0.55, 0.28), (1.0, -0.12), (1.3, -0.62)]
    xs, sc = [], []
    for k in range(5):
        x0 = -7.0 + 2.8 * k
        xs += [x0, x0 + 0.42]
        sc += [0.9, 1.0]
    xs.append(7.0)
    sc.append(0.9)
    rings = [[mb.vert((x, y * f, (z + 0.62) * f - 0.66)) for y, z in prof] for x, f in zip(xs, sc)]
    for i in range(len(xs) - 1):
        ta, tb = (0.25, 0.7) if i % 2 == 0 else (0.7, 0.95)
        for j in range(len(prof) - 1):
            mb.face((rings[i][j + 1], rings[i][j], rings[i + 1][j], rings[i + 1][j + 1]), (uv("roof_tile", 0.3 + 0.07 * j, ta), uv("roof_tile", 0.3 + 0.07 * (j + 1), ta), uv("roof_tile", 0.3 + 0.07 * (j + 1), tb), uv("roof_tile", 0.3 + 0.07 * j, tb)))
    for ring, rev in ((rings[0], False), (rings[-1], True)):
        pts = list(ring) if not rev else list(reversed(ring))
        mb.face(pts, [uv("roof_tile", 0.5, 0.5)] * len(pts))
    fix_winding(mb, 0, (0.0, 0.0, -2.0))
    mb.shadow = True
    return [mb]


def gable_cut(key, pyr, cut=12.0):
    """Gable_End_44's build with its +x side stopped at x = cut, where a corner turret stands on the end wall: the plaster,
    sill, collar, rake and barge board end at the turret's inner face; the -x side is the full gable."""
    mb = MeshB(key)
    yo = -HB
    tan = math.tan(math.radians(30.0))

    def zr(x):
        return (24.0 - abs(x)) * tan

    collar = 6.0
    xc = 24.0 - (collar + 0.25) / tan
    apex = zr(0.0) - 0.25
    fields = [
        [(-22.0, 0.0), (-11.0, 0.0), (-11.0, collar), (-xc, collar), (-22.0, zr(22.0) - 0.25)],
        [(-11.0, 0.0), (0.0, 0.0), (0.0, collar), (-11.0, collar)],
        [(0.0, 0.0), (cut, 0.0), (cut, collar), (0.0, collar)],
        [(-xc, collar), (0.0, collar), (0.0, apex)],
        [(0.0, collar), (cut, collar), (cut, zr(cut) - 0.25), (0.0, apex)],
    ]
    for poly in fields:
        xs_ = [p[0] for p in poly]
        zs_ = [p[1] for p in poly]
        w_, h_ = max(xs_) - min(xs_), max(zs_) - min(zs_)
        s0, t0, s1, t1 = rect_uv(pyr, "plaster_out", w_, h_)
        tris = geometry.tessellate_polygon([[Vector((p[0], p[1], 0.0)) for p in poly]])
        ids = [mb.vert((p[0], yo, p[1])) for p in poly]
        for a, b, c in tris:
            pa, pb, pc = poly[a], poly[b], poly[c]
            if (pb[0] - pa[0]) * (pc[1] - pa[1]) - (pb[1] - pa[1]) * (pc[0] - pa[0]) < 0:
                b, c = c, b
            mb.face((ids[a], ids[b], ids[c]), tuple(uv("plaster_out", s0 + (s1 - s0) * (poly[q][0] - min(xs_)) / w_, t0 + (t1 - t0) * (poly[q][1] - min(zs_)) / h_) for q in (a, b, c)))
    yt = yo - 0.1
    rail(mb, pyr, -22.0, cut, yo - 0.15, 0.4, h=0.8, d=0.6)
    beam(mb, pyr, (-22.0, yt, zr(22.0) - 0.7), (0.0, yt, apex - 0.45), 0.9, 0.5, up=(0, 1, 0), bevel=0.1, cell="timber2", studs_per_cell=T2, support=False)
    beam(mb, pyr, (cut, yt, zr(cut) - 0.7), (0.0, yt, apex - 0.45), 0.9, 0.5, up=(0, 1, 0), bevel=0.1, cell="timber2", studs_per_cell=T2, support=False)
    for sgn in (-1.0, 1.0):
        post(mb, pyr, sgn * 11.0, yt, 0.8, collar - 0.4, w=0.9, u0=None)
        brace(mb, pyr, (sgn * 0.4, collar + 0.5), (sgn * 7.5, apex - 4.5), yt, w=0.6)
    post(mb, pyr, 0.0, yt, 0.8, apex - 0.6, w=1.0, u0=None)
    rail(mb, pyr, -xc + 0.4, cut - 0.4, yt, collar, h=0.8, d=0.5)
    yb = yo - 2.0 - 0.2
    s, c = math.sin(math.radians(30.0)), math.cos(math.radians(30.0))
    for sgn in (-1.0, 1.0):
        n = Vector((sgn * s, 0.0, c))
        e = Vector((sgn * 24.3, yb, -0.17))
        a = Vector((0.0, yb, ROOF_RISE))
        lo = [Vector((sgn * 24.0, yo - 0.02, -0.8)), Vector((sgn * 0.01, yo - 0.02, ROOF_RISE - 0.8))]
        hi = [Vector((sgn * 24.0, yb + 0.15, -0.8)), Vector((sgn * 0.01, yb + 0.15, ROOF_RISE - 0.8))]
        if sgn > 0:  # the cut side: the board and the verge soffit start at the turret's face
            e = e + (a - e) * ((24.3 - cut) / 24.3)
            f = (24.0 - cut) / (24.0 - 0.01)
            lo[0] = lo[0] + (lo[1] - lo[0]) * f
            hi[0] = hi[0] + (hi[1] - hi[0]) * f
        beam(mb, pyr, e - n * 0.3, a - n * 0.3, 0.4, 1.4, up=n, bevel=0.08, cell="timber2", studs_per_cell=T2, support=False, caps=(True, False), cap_cell="endgrain2")
        quad_pts = [lo[0], lo[1], hi[1], hi[0]] if sgn < 0 else [lo[1], lo[0], hi[0], hi[1]]
        sq = rect_uv(pyr, "planks", 8.0, 2.0)
        quad(mb, *quad_pts, "planks", *sq)
    lathe(mb, [(0.45, ROOF_RISE - 0.4), (0.4, ROOF_RISE + 0.6), (0.62, ROOF_RISE + 0.9), (0.3, ROOF_RISE + 1.4), (0.42, ROOF_RISE + 1.8), (0.0, ROOF_RISE + 2.5)], n=8, cell="timber2", t=[tr(2), tr(20), tr(26), tr(50), tr(56), tr(80)], centre=(0.0, yb))
    mb.shadow = True
    return mb


@piece("Gable_End_44_Turret_R", "room", batch=13)
def gable_end_44_turret_r(key, rng, pyr):
    """A 44 gable whose right-hand side (seen from outside) stops at 12 from the middle, where a 10 x 10 corner turret
    stands flush on the end wall (the Vault's south gable, yaw 0)."""
    return [gable_cut(key, pyr)]


@piece("Gable_End_44_Turret_L", "room", batch=13)
def gable_end_44_turret_l(key, rng, pyr):
    """Gable_End_44_Turret_R mirrored: the left-hand side stops at the turret (the Library's north gable, yaw 180)."""
    mb = gable_cut(key, pyr)
    mirror_x(mb)
    return [mb]


def tower_face(mb, pyr, s, z0, z1, win=None, foot=None, top=True, braced=False, inset=0.45):
    """One face of a square tower s wide, built as the front face (the plane y = -s/2, x from -s/2 to s/2) from z0 to
    z1; rotate it about z (xform) for the others. Cream plaster in a frame: a top plate, optional window (x0, x1, za, zb:
    leaded glass in a planked reveal, a sill board, posts, a head) or a cross brace. foot "string": the upper storey's
    string course; "drip": a moulding where a tower rises out of the roof. The plaster stops inset short of the corners
    (the corner posts cover it), so faces meeting at a corner share no vertex for Roblox's weld to bend."""
    hw = s / 2.0
    yo = -hw
    yt = yo - 0.1
    zb = z0
    if foot == "string":
        rail(mb, pyr, -hw, hw, yo - 0.25, z0 + 0.4, h=0.8, d=1.4, bevel=0.15)
        rail(mb, pyr, -hw, hw, yo - 0.12, z0 + 1.0, h=0.5, d=1.0, bevel=0.1)
        zb = z0 + 1.2
    elif foot == "drip":
        rail(mb, pyr, -hw, hw, yo - 0.2, z0 + 0.35, h=0.7, d=0.9, bevel=0.12)
        zb = z0 + 0.7
    wall_face(mb, pyr, "plaster_out", -hw + inset, hw - inset, zb, z1, yo, -1, hole=win)
    if top:
        rail(mb, pyr, -hw, hw, yo - 0.15, z1 - 0.4, h=0.8, d=0.6)
    if win:
        x0, x1, za, zz = win
        rail(mb, pyr, x0 - 0.7, x1 + 0.7, yo - 0.35, za - 0.2, h=0.35, d=1.0, bevel=0.08, caps=(True, True))
        post(mb, pyr, x0 - 0.35, yt, za, zz, w=0.6, d=0.6, u0=None, bevel=0.08)
        post(mb, pyr, x1 + 0.35, yt, za, zz, w=0.6, d=0.6, u0=None, bevel=0.08)
        rail(mb, pyr, x0 - 0.8, x1 + 0.8, yt, zz + 0.3, h=0.6, d=0.6)
        quad(mb, (x0, yo + 0.45, za), (x1, yo + 0.45, za), (x1, yo + 0.45, zz), (x0, yo + 0.45, zz), "glass_window", 0.0, 0.0, 1.0, 1.0)
        reveal(mb, "planks", x0, x1, za, zz, yo, yo + 0.45)
    elif braced:
        brace(mb, pyr, (-hw + 0.6, zb + 0.4), (hw - 0.6, z1 - 0.9), yt, w=0.6)
        brace(mb, pyr, (hw - 0.6, zb + 0.4), (-hw + 0.6, z1 - 0.9), yt - 0.02, w=0.6)


def turn(mb, start, degrees):
    xform(mb, start, Matrix.Rotation(math.radians(degrees), 4, "Z"))


def corner_collar(mb, pyr, x, y, H):
    """Corner_Post_Upper's collar and post at (x, y): the string course turned round a corner, the post to H."""
    beam(mb, pyr, (x, y, 0.0), (x, y, 0.8), 4.9, 4.9, up=(0, 1, 0), bevel=0.15, cell="timber2", u0=0.4, studs_per_cell=T2, support=False, caps=(True, True), cap_cell="endgrain2")
    beam(mb, pyr, (x, y, 0.75), (x, y, 1.25), 4.25, 4.25, up=(0, 1, 0), bevel=0.1, cell="timber2", u0=0.5, studs_per_cell=T2, support=False, caps=(False, True), cap_cell="endgrain2")
    beam(mb, pyr, (x, y, 1.2), (x, y, H), 3.2, 3.2, up=(0, 1, 0), bevel=0.25, cell="timber2", u0=0.05, studs_per_cell=T2, support=True)


@piece("Turret_Lower_10", "tower", batch=13)
def turret_lower_10(key, rng, pyr):
    """A 10 x 10 corner turret's first storey (the upper storey's level, 222.5 to 236.5), flush with the building's two
    end faces: its front (-y) and right-hand (+x) faces are the building's walls there, framed like the upper storey
    with a window each and its string course; the corner is the storey's corner post; the two faces inside the upper
    storey are left out. Origin: the turret square's middle at the top of the ground storey. The Vault places it yaw 0
    (front south, right east), the Library yaw 90 (front east, right north)."""
    mb = MeshB(key)
    for k in (0, 1):
        st = len(mb.v)
        tower_face(mb, pyr, 10.0, 0.0, STOREY_U, win=(-1.4, 1.4, 5.2, 10.8), foot="string")
        inner = -5.0 if k == 0 else 5.0  # where the face meets the main storey's walls: their shared post
        post(mb, pyr, inner, -5.1, 1.25, STOREY_U - 0.8, w=1.1)
        if k:
            turn(mb, st, 90.0)
    corner_collar(mb, pyr, 5.0, -5.0, STOREY_U)
    mb.shadow = True
    return [mb]


@piece("Turret_Upper_10", "tower", batch=13)
def turret_upper_10(key, rng, pyr):
    """The turret above the eaves (236.5 to 250), 13.5 tall, all four faces (it rises out of the roof): a drip moulding
    at its foot, a window on each face at 238 to 244 (the greybox's), a top plate, posts at the corners."""
    mb = MeshB(key)
    for k in range(4):
        st = len(mb.v)
        tower_face(mb, pyr, 10.0, 0.0, 13.5, win=(-1.4, 1.4, 1.5, 7.5), foot="drip")
        turn(mb, st, 90.0 * k)
    for x, y in ((5.0, -5.0), (5.0, 5.0), (-5.0, 5.0), (-5.0, -5.0)):
        beam(mb, pyr, (x, y, 0.0), (x, y, 13.5), 1.3, 1.3, up=(0, 1, 0), bevel=0.15, cell="timber2", u0=POST_U, studs_per_cell=T2, support=False)
    mb.shadow = True
    return [mb]


@piece("Turret_Frieze_10", "room", batch=13, front="any")
def turret_frieze_10(key, rng, pyr):
    """A 2-tall band under the Library turret's spire (250 to 252): plaster between two rails, three little corbels a
    face, so its spire stands at the greybox's 252 while the Vault's sits on its upper storey at 250."""
    mb = MeshB(key)
    for k in range(4):
        st = len(mb.v)
        wall_face(mb, pyr, "plaster_out", -5.0, 5.0, 0.0, 2.0, -5.0, -1)
        rail(mb, pyr, -5.2, 5.2, -5.15, 0.25, h=0.5, d=0.6)
        rail(mb, pyr, -5.4, 5.4, -5.3, 1.75, h=0.5, d=0.9)
        for x in (-2.8, 0.0, 2.8):
            plain_box(mb, x - 0.3, x + 0.3, -5.55, -5.0, 0.5, 1.5, "timber2", (0.2, tr(32), 0.3, tr(52)), sides="FLRD")
        turn(mb, st, 90.0 * k)
    mb.shadow = True
    return [mb]


def spire(mb, pyr, hw, H, courses=6):
    """A pyramid spire of pan tiles on a square tower hw from its middle to a face: the eaves 1 out with a bell-cast
    kick, courses up to the apex at H, round hip rolls, a fascia and a boarded soffit, an iron finial with a ball."""
    e = hw + 1.0
    zs = [0.0, 1.2] + [1.2 + (H - 1.2) * k / courses for k in range(1, courses + 1)]
    ws = [e, hw] + [hw * (1.0 - k / courses) for k in range(1, courses + 1)]
    for f in range(4):
        st = len(mb.v)
        for i in range(len(zs) - 1):
            z0, z1, w0, w1 = zs[i], zs[i + 1], ws[i], ws[i + 1]
            xs0 = [-w0, -w0 / 2, 0.0, w0 / 2, w0]
            xs1 = [-w1, -w1 / 2, 0.0, w1 / 2, w1]
            for j in range(4):
                a0, b0, a1, b1 = xs0[j], xs0[j + 1], xs1[j], xs1[j + 1]
                sw = (b0 - a0) / 6.0
                lo = 0.18
                pts = [(a0, -w0, z0 + lo), (b0, -w0, z0 + lo), (b1, -w1, z1 + 0.02), (a1, -w1, z1 + 0.02)]
                uvs = [uv("roof_tile", 0.0, 0.0), uv("roof_tile", sw, 0.0), uv("roof_tile", sw, 0.98), uv("roof_tile", 0.0, 0.98)]
                if w1 < 1e-6:
                    face_toward(mb, [pts[0], pts[1], pts[2]], uvs[:3], (0.0, -1.0, 0.6))
                else:
                    face_toward(mb, pts, uvs, (0.0, -1.0, 0.6))
                face_toward(mb, [(a0, -w0 + 0.05, z0 - 0.04), (b0, -w0 + 0.05, z0 - 0.04), (b0, -w0, z0 + lo), (a0, -w0, z0 + lo)],
                            [uv("roof_tile", 0.0, 0.0), uv("roof_tile", sw, 0.0), uv("roof_tile", sw, 0.05), uv("roof_tile", 0.0, 0.05)], (0.0, -1.0, -0.2))
        quad(mb, (e, -e, 0.02), (-e, -e, 0.02), (-hw, -hw, 0.02), (hw, -hw, 0.02), "planks", 0.1, 0.1, 0.9, 0.3)  # soffit, facing down
        rail(mb, pyr, -e, e, -e - 0.05, -0.15, h=0.45, d=0.3, bevel=0.05)
        turn(mb, st, 90.0 * f)
    for x, y in ((e, -e), (e, e), (-e, e), (-e, -e)):
        tube(mb, [(x, y, 0.3), (x * hw / e, y * hw / e, 1.45), (0.0, 0.0, H + 0.15)], [0.28, 0.26, 0.2], n=5, cell="roof_tile", s0=0.3, s_span=0.3, t_range=(0.3, 0.7))
    lathe(mb, [(0.45, H - 0.3), (0.32, H + 0.4), (0.12, H + 0.6), (0.12, H + 1.6)], n=6, cell="iron2", t=[0.2, 0.4, 0.6, 0.8])
    orb(mb, (0.0, 0.0, H + 1.9), 0.38, "brass2", s=0.7, t=(0.3, 0.95), freq=1)
    lathe(mb, [(0.06, H + 2.2), (0.06, H + 3.3), (0.0, H + 3.4)], n=4, cell="iron2", t=[0.2, 0.6, 0.9])


@piece("Turret_Spire_10", "tower", batch=13, front="any")
def turret_spire_10(key, rng, pyr):
    """The 10 x 10 turrets' spire, 10 tall to the apex (Library 252 to 262, Vault 250 to 260), terracotta like the
    roofs, eaves 1 out, an iron finial with a brass ball. Origin: the turret's middle at the top of its walls."""
    mb = MeshB(key)
    spire(mb, pyr, 5.0, 10.0)
    mb.shadow = True
    return [mb]


@piece("Spire_12", "tower", batch=13, front="any")
def spire_12(key, rng, pyr):
    """The Classes gate tower's spire on its 12 x 12 top, 12 tall (270 to 282)."""
    mb = MeshB(key)
    spire(mb, pyr, 6.0, 12.0, courses=7)
    mb.shadow = True
    return [mb]


def jetty_returns(mb, pyr, z0, z1, depth=2.0):
    """A gate tower's two side faces where it stands proud of the facade by depth: plaster from the front corner back
    to the facade (x = +-6, y -6 to -6 + depth), with a post where it meets the facade."""
    for sgn in (-1.0, 1.0):
        x = sgn * 6.0
        s0, t0, s1, t1 = rect_uv(pyr, "plaster_out", depth, z1 - z0)
        pts = [(x, -5.55, z0), (x, -6.0 + depth, z0), (x, -6.0 + depth, z1), (x, -5.55, z1)]  # short of the corner post
        face_toward(mb, pts, [uv("plaster_out", s0, t0), uv("plaster_out", s1, t0), uv("plaster_out", s1, t1), uv("plaster_out", s0, t1)], (sgn, 0.0, 0.0))
        beam(mb, pyr, (x + sgn * 0.1, -6.0 + depth - 0.35, z0), (x + sgn * 0.1, -6.0 + depth - 0.35, z1), 0.5, 0.7, up=(1, 0, 0), bevel=0.08, cell="timber2", u0=POST_U, studs_per_cell=T2, support=False)


def front_corners(mb, pyr, z0, z1):
    for x in (-6.0, 6.0):
        beam(mb, pyr, (x, -6.0, z0), (x, -6.0, z1), 1.4, 1.4, up=(0, 1, 0), bevel=0.15, cell="timber2", u0=POST_U, studs_per_cell=T2, support=False)


@piece("Gate_Tower_Lower_12", "tower", batch=13)
def gate_tower_lower_12(key, rng, pyr):
    """The Classes gate tower's first storey (222.5 to 236.5), jettied 2 over the door on a heavy bressummer and three
    carved brackets: its front carries the CLASSES board (Sign_Board_28, 222.6 to 229.4) with a pair of small windows
    over it; its sides return 2 to the facade; a boarded soffit under the jetty. Origin: the tower square's middle (x
    -64, z 12) at 222.5, front -y (yaw 90 faces it east to the lane)."""
    mb = MeshB(key)
    beam(mb, pyr, (-6.4, -6.15, 0.55), (6.4, -6.15, 0.55), 0.9, 1.1, up=(0, 0, 1), bevel=0.15, cell="timber2", studs_per_cell=T2, support=True, caps=(True, True), cap_cell="endgrain2")
    yo = -6.0
    rows = [(1.1, 8.0, [(-5.55, 5.55)]), (8.0, 12.5, [(-5.55, -3.4), (-0.6, 0.6), (3.4, 5.55)]), (12.5, 14.0, [(-5.55, 5.55)])]  # short of the corner posts
    for za, zb, spans in rows:
        for xa, xb in spans:
            face_y(mb, "plaster_out", xa, xb, za, zb, yo, -1, rect_uv(pyr, "plaster_out", xb - xa, zb - za))
    for x0, x1 in ((-3.2, -0.8), (0.8, 3.2)):
        quad(mb, (x0, yo + 0.4, 8.2), (x1, yo + 0.4, 8.2), (x1, yo + 0.4, 12.3), (x0, yo + 0.4, 12.3), "glass_window", 0.0, 0.0, 1.0, 1.0)
        reveal(mb, "planks", x0, x1, 8.2, 12.3, yo, yo + 0.4)
    for x in (-3.55, -0.45, 0.45, 3.55):
        post(mb, pyr, x, yo - 0.1, 8.2, 12.3, w=0.6, d=0.6, u0=None, bevel=0.08)
    rail(mb, pyr, -3.9, 3.9, yo - 0.35, 8.0, h=0.35, d=1.0, bevel=0.08, caps=(True, True))
    rail(mb, pyr, -3.9, 3.9, yo - 0.1, 12.6, h=0.6, d=0.6)
    rail(mb, pyr, -6.0, 6.0, yo - 0.15, 13.6, h=0.8, d=0.6)
    front_corners(mb, pyr, 0.0, 14.0)
    jetty_returns(mb, pyr, 1.1, 14.0)
    quad(mb, (6.0, -6.0, 0.0), (-6.0, -6.0, 0.0), (-6.0, -4.0, 0.0), (6.0, -4.0, 0.0), "planks", 0.1, 0.1, 0.9, 0.35)  # soffit, facing down
    for x in (-5.3, 0.0, 5.3):  # brackets from the facade's header up under the jetty
        beam(mb, pyr, (x, -4.05, -2.8), (x, -5.7, -0.1), 0.6, 0.55, up=(1, 0, 0), bevel=0.08, cell="timber2", studs_per_cell=T2, support=False, caps=(False, True), cap_cell="endgrain2")
        beam(mb, pyr, (x, -4.0, -0.3), (x, -6.0, -0.3), 0.55, 0.5, up=(0, 0, 1), bevel=0.06, cell="timber2", studs_per_cell=T2, support=False, caps=(False, True), cap_cell="endgrain2")
    mb.shadow = True
    return [mb]


@piece("Gate_Tower_Mid_12", "tower", batch=13)
def gate_tower_mid_12(key, rng, pyr):
    """The gate tower at the attic's level (236.5 to 248.5): its string course, two tall windows (240 to 248, the
    greybox's) with red shutters' frames, sides returning 2 to the facade."""
    mb = MeshB(key)
    yo = -6.0
    rail(mb, pyr, -6.0, 6.0, yo - 0.25, 0.4, h=0.8, d=1.4, bevel=0.15)
    rail(mb, pyr, -6.0, 6.0, yo - 0.12, 1.0, h=0.5, d=1.0, bevel=0.1)
    rows = [(1.2, 3.5, [(-5.55, 5.55)]), (3.5, 11.5, [(-5.55, -4.0), (-1.0, 1.0), (4.0, 5.55)]), (11.5, ATTIC, [(-5.55, 5.55)])]
    for za, zb, spans in rows:
        for xa, xb in spans:
            face_y(mb, "plaster_out", xa, xb, za, zb, yo, -1, rect_uv(pyr, "plaster_out", xb - xa, zb - za))
    for x0, x1 in ((-4.0, -1.0), (1.0, 4.0)):
        quad(mb, (x0, yo + 0.45, 3.5), (x1, yo + 0.45, 3.5), (x1, yo + 0.45, 11.5), (x0, yo + 0.45, 11.5), "glass_window", 0.0, 0.0, 1.0, 1.0)
        reveal(mb, "planks", x0, x1, 3.5, 11.5, yo, yo + 0.45)
        rail(mb, pyr, x0 - 0.5, x1 + 0.5, yo - 0.35, 3.3, h=0.35, d=1.0, bevel=0.08, caps=(True, True))
        rail(mb, pyr, x0 - 0.5, x1 + 0.5, yo - 0.1, 11.8, h=0.6, d=0.6)
        rail(mb, pyr, x0, x1, yo + 0.1, 7.5, h=0.3, d=0.3, bevel=0.04)  # transom
    for x in (-4.35, -0.65, 0.65, 4.35):
        post(mb, pyr, x, yo - 0.1, 3.5, 11.5, w=0.6, d=0.6, u0=None, bevel=0.08)
    rail(mb, pyr, -6.0, 6.0, yo - 0.15, ATTIC - 0.4, h=0.8, d=0.6)
    front_corners(mb, pyr, 0.0, ATTIC)
    jetty_returns(mb, pyr, 1.2, ATTIC)
    mb.shadow = True
    return [mb]


@piece("Gate_Tower_Top_12", "tower", batch=13)
def gate_tower_top_12(key, rng, pyr):
    """The gate tower above the eaves (248.5 to 270), four faces: a drip moulding where it leaves the roof, a mid rail,
    a round-headed louvred belfry opening on each face, a round window on the front, cornice brackets under the
    spire's eaves, corner posts."""
    mb = MeshB(key)
    H = 21.5
    for k in range(4):
        st = len(mb.v)
        tower_face(mb, pyr, 12.0, 0.0, H, foot="drip")
        yo = -6.0
        rail(mb, pyr, -6.0, 6.0, yo - 0.1, 7.6, h=0.6, d=0.5)
        cz, r = 15.6, 2.0  # the opening: x -2..2 from 9.6, a half-round head about z 15.6
        outline = [(-2.0, 9.6), (2.0, 9.6), (2.0, cz)] + [(r * math.cos(math.pi * i / 8), cz + r * math.sin(math.pi * i / 8)) for i in range(1, 8)] + [(-2.0, cz)]
        tris = geometry.tessellate_polygon([[Vector((p[0], p[1], 0.0)) for p in outline]])
        ids = [mb.vert((p[0], yo - 0.03, p[1])) for p in outline]
        for a, b, c in tris:
            pa, pb, pc = outline[a], outline[b], outline[c]
            if (pb[0] - pa[0]) * (pc[1] - pa[1]) - (pb[1] - pa[1]) * (pc[0] - pa[0]) < 0:
                b, c = c, b
            mb.face((ids[a], ids[b], ids[c]), (uv("iron2", 0.3, 0.15), uv("iron2", 0.5, 0.15), uv("iron2", 0.4, 0.25)))
        for sgn in (-1.0, 1.0):
            post(mb, pyr, sgn * 2.3, yo - 0.12, 9.4, cz, w=0.6, d=0.5, u0=None, bevel=0.06)
        arc = [(2.3 * math.cos(math.pi * i / 6), cz + 2.3 * math.sin(math.pi * i / 6)) for i in range(7)]
        for (ax, az), (bx, bz) in zip(arc, arc[1:]):
            beam(mb, pyr, (ax, yo - 0.12, az), (bx, yo - 0.12, bz), 0.5, 0.6, up=(0, 1, 0), bevel=0.06, cell="timber2", studs_per_cell=T2, support=False)
        for z in (10.6, 12.1, 13.6, 15.1):
            beam(mb, pyr, (-1.95, yo + 0.1, z), (1.95, yo + 0.1, z), 0.12, 0.7, up=(0, 0.6, 0.8), bevel=0.0, cell="timber2", u0=0.3, studs_per_cell=T2, support=False)
        rail(mb, pyr, -2.7, 2.7, yo - 0.3, 9.4, h=0.35, d=0.9, bevel=0.06, caps=(True, True))
        for x in (-4.2, 0.0, 4.2):
            beam(mb, pyr, (x, yo - 0.05, H - 2.2), (x, yo - 0.85, H - 0.85), 0.45, 0.4, up=(1, 0, 0), bevel=0.05, cell="timber2", studs_per_cell=T2, support=False, caps=(False, True), cap_cell="endgrain2")
        if k == 0:  # the round window on the front, under the mid rail
            ring = [(1.3 * math.cos(math.tau * i / 12), 4.2 + 1.3 * math.sin(math.tau * i / 12)) for i in range(12)]
            for i in range(12):
                x0_, z0_ = ring[i]
                x1_, z1_ = ring[(i + 1) % 12]
                face_toward(mb, [(0.0, yo - 0.02, 4.2), (x0_, yo - 0.02, z0_), (x1_, yo - 0.02, z1_)],
                            [uv("glass_window", 0.5, 0.5), uv("glass_window", 0.5 + 0.45 * x0_ / 1.3, 0.5 + 0.45 * (z0_ - 4.2) / 1.3), uv("glass_window", 0.5 + 0.45 * x1_ / 1.3, 0.5 + 0.45 * (z1_ - 4.2) / 1.3)], (0, -1, 0))
            tube(mb, [(x, yo - 0.12, z) for x, z in ring] + [(ring[0][0], yo - 0.12, ring[0][1])], [0.22] * 13, n=4, cell="timber2", up=(0, 1, 0), t_range=(tr(2), tr(22)))
        turn(mb, st, 90.0 * k)
    for x, y in ((6.0, -6.0), (6.0, 6.0), (-6.0, 6.0), (-6.0, -6.0)):
        beam(mb, pyr, (x, y, 0.0), (x, y, H), 1.4, 1.4, up=(0, 1, 0), bevel=0.15, cell="timber2", u0=POST_U, studs_per_cell=T2, support=False)
    mb.shadow = True
    return [mb]


def sign_board(key, pyr, a, b=SIGN_H, brackets=(-10.0, 10.0), stays=()):
    """Sign_Board_Carved's build at half width a: dark walnut with a raised, lit border and notched ends, 1.4 off the
    wall on iron brackets (origin on the wall at the board's middle, its front face at y -1.4: set the word's back
    there). stays: (x, depth) iron stays from the board's back up to a wall depth behind its own (the Classes board
    hangs on the gate tower and reaches back to the facade 2 behind it). T66: sign_slab, sign_bracket, hard_box."""
    mb = MeshB(key)
    sign_slab(mb, a, b)
    for x in brackets:
        sign_bracket(mb, pyr, x, b)
    for x, depth in stays:
        beam(mb, pyr, (x, -0.85, b - 0.5), (x, depth, b + 2.6), 0.14, 0.14, up=(1, 0, 0), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
        hard_box(mb, x - 0.35, x + 0.35, depth - 0.08, depth, b + 2.0, b + 3.2, "iron2", (0.2, 0.3, 0.8, 0.7), sides="FLRT", primary="F")
    mb.shadow = True
    return [mb]


@piece("Sign_Board_18", "building", batch=13)
def sign_board_18(key, rng, pyr):
    """The Shop's board, 18 x 6.4, for Word_SHOP (13.6 wide)."""
    return sign_board(key, pyr, 9.0, brackets=(-6.0, 6.0))


@piece("Sign_Board_21", "building", batch=13)
def sign_board_21(key, rng, pyr):
    """The Library's board, 21 x 6.4, for Word_INDEX (16.6 wide)."""
    return sign_board(key, pyr, 10.5, brackets=(-7.5, 7.5))


@piece("Sign_Board_25", "building", batch=13)
def sign_board_25(key, rng, pyr):
    """The Locker's and the Vault's board, 25 x 6.4, for Word_LOCKER (20.2) and Word_CHESTS (20.7)."""
    return sign_board(key, pyr, 12.5, brackets=(-9.0, 9.0))


@piece("Sign_Board_28", "building", batch=13)
def sign_board_28(key, rng, pyr):
    """The Classes board, 28 x 6.4, for Word_CLASSES at full scale (23.3): bolted to the gate tower's 12-wide face on two
    brackets and held at its ends by iron stays back to the facade 2 behind (it is wider than the tower)."""
    return sign_board(key, pyr, 14.0, brackets=(-4.6, 4.6), stays=((-12.0, 2.0), (12.0, 2.0)))


def canopy_12(key, pyr, cell):
    """Canopy_Striped_16's build over a 12 door (12.4 wide, 5 out), on sheet 3: cloth from a batten over the lintel with
    a sag, a scalloped valance, an iron front rod, two tie rods to the wall. No collision; the valance's foot is 13.2
    over the floor (the bots' 6-stud walk passes under). Origin: the wall face at the door's top middle (y 215.5)."""
    mb = MeshB(key, role="cloth")
    hw, out = 6.2, 5.0
    cols, rows = 13, 4
    pts, uvs = [], []
    for i in range(rows):
        f = i / (rows - 1.0)
        row, urow = [], []
        for j in range(cols):
            x = -hw + 2 * hw * j / (cols - 1)
            sag = 0.28 * math.sin(math.pi * f) + 0.08 * math.sin(math.pi * (x + hw) / 3.1) ** 2
            row.append((x, -0.15 - (out - 0.15) * f, 1.85 - 2.3 * f - sag))
            urow.append(((x + hw) / 16.0, 1.0 - 0.82 * f))
        pts.append(row)
        uvs.append(urow)
    sheet(mb, pts[::-1], uvs[::-1], cell)
    hem_top, hem_bot, ut, ub = [], [], [], []
    for j in range(cols * 2 - 1):
        x = -hw + 2 * hw * j / (cols * 2 - 2)
        lobe = abs(math.sin(math.pi * (x + hw) / 1.6))
        hem_top.append((x, -out, -0.45 - 0.08 * math.sin(math.pi * (x + hw) / 3.1) ** 2))
        hem_bot.append((x, -out, -0.8 - 0.5 * lobe))
        ut.append(((x + hw) / 16.0, 0.17))
        ub.append(((x + hw) / 16.0, 0.02))
    sheet(mb, [hem_bot, hem_top], [ub, ut], cell)
    beam(mb, pyr, (-hw - 0.1, -out - 0.05, -0.5), (hw + 0.1, -out - 0.05, -0.5), 0.2, 0.2, up=(0, 0, 1), bevel=0.0, cell="iron3", u0=0.1, studs_per_cell=2.0)
    rail_c(mb, pyr, -hw - 0.2, hw + 0.2, -0.3, 1.9, h=0.5, d=0.45, bevel=0.06, cell="timber3", caps=(True, True))
    for x in (-hw + 0.4, hw - 0.4):
        beam(mb, pyr, (x, -out + 0.05, -0.45), (x, -0.05, 5.2), 0.12, 0.12, up=(1, 0, 0), bevel=0.0, cell="iron3", u0=0.1, studs_per_cell=2.0)
        plain_box(mb, x - 0.3, x + 0.3, -0.08, 0.0, 4.8, 5.6, "iron3", (0.2, 0.3, 0.8, 0.7), sides="FLRT")
    mb.shadow = True
    return [mb]


@piece("Canopy_Striped_12_Green", "building", batch=13)
def canopy_striped_12_green(key, rng, pyr):
    """The Shop's canopy over its 12 door: green and cream stripes (sheet 3)."""
    return canopy_12(key, pyr, "canopy_green")


@piece("Canopy_Striped_12_Blue", "building", batch=13)
def canopy_striped_12_blue(key, rng, pyr):
    """The Locker's canopy over its 12 door: blue and cream stripes (sheet 3)."""
    return canopy_12(key, pyr, "canopy_blue")


@piece("Door_Hood_12", "building", batch=13)
def door_hood_12(key, rng, pyr):
    """The Library's door hood: a little pent roof of pan tiles 13.2 wide and 3.4 out over its 12 door, a fascia and a
    boarded soffit, on two carved console brackets standing on the jamb posts. Origin: the wall face at the door's top
    middle (y 215.5), front -y. T66: the batten and the fascia are hard_rails and the consoles crisp_extrudes (their
    carved curve stays smooth); the pantiles are as before (Studio showed them reading right)."""
    mb = MeshB(key)
    hw, out, zw, zf = 6.6, 3.4, 2.6, 1.0

    def roof_at(y):
        return zw + (zf - zw) * (-y) / out

    for c, (ya, yb) in enumerate(((-out - 0.25, -out / 2.0), (-out / 2.0, 0.0))):
        za, zb = roof_at(ya), roof_at(yb)
        for x0, x1 in zip(split(-hw, hw, 3.3), split(-hw, hw, 3.3)[1:]):
            sw = (x1 - x0) / 6.0
            face_toward(mb, [(x0, ya, za + 0.16), (x1, ya, za + 0.16), (x1, yb, zb + 0.02), (x0, yb, zb + 0.02)],
                        [uv("roof_tile", 0.0, 0.0), uv("roof_tile", sw, 0.0), uv("roof_tile", sw, 0.98), uv("roof_tile", 0.0, 0.98)], (0.0, -0.5, 0.86))
            face_toward(mb, [(x0, ya + 0.04, za - 0.05), (x1, ya + 0.04, za - 0.05), (x1, ya, za + 0.16), (x0, ya, za + 0.16)],
                        [uv("roof_tile", 0.0, 0.0), uv("roof_tile", sw, 0.0), uv("roof_tile", sw, 0.05), uv("roof_tile", 0.0, 0.05)], (0.0, -1.0, 0.0))
    hard_rail(mb, pyr, -hw - 0.1, hw + 0.1, 0.1, zw + 0.25, h=0.5, d=0.4, bevel=0.06, caps=(True, True))  # T66: was rail()
    hard_rail(mb, pyr, -hw, hw, -out + 0.05, zf - 0.3, h=0.55, d=0.3, bevel=0.06, caps=(True, True))
    s0, t0, s1, t1 = rect_uv(pyr, "planks", 2 * hw, out)
    face_toward(mb, [(-hw, 0.0, zw - 0.35), (hw, 0.0, zw - 0.35), (hw, -out, zf - 0.35), (-hw, -out, zf - 0.35)],
                [uv("planks", s0, t0), uv("planks", s1, t0), uv("planks", s1, t1), uv("planks", s0, t1)], (0.0, 0.0, -1.0))
    console = [(0.0, -2.6), (0.0, zw - 0.4), (out - 0.3, zf - 0.35), (out - 0.3, zf - 0.75), (out - 1.0, zf - 0.95), (1.9, -0.55), (1.05, -1.25), (0.55, -1.9), (0.4, -2.6)]
    for x in (-hw + 0.75, hw - 0.75):  # T66: crisp_extrude, so the flat sides no longer sheen into the rim; the curve stays smooth
        st = len(mb.v)
        crisp_extrude(mb, console, -0.28, 0.28, "timber2", lambda u, z: (0.2 + 0.1 * u, tr(4 + 18 * (z + 2.6) / (zw + 2.2))), rim_cell="timber2", rim_t=(tr(32), tr(52)))
        xform(mb, st, Matrix.Translation((x, 0.0, 0.0)) @ Matrix.Rotation(math.radians(-90.0), 4, "Z"))
    mb.shadow = True
    return [mb]


# The plaza and town (batch 14, sheet 3). Floors: one mesh per greybox slab, cut on each cell's world grid (flagstones
# every 10 studs, setts every 6), so slabs side by side meet on the same joints; their tops 0.03 over the slab's top, a
# stone skirt down its outer edges. The greybox slab stays as the collision, made invisible (as the Forge's floor).

PAVE_PERIOD = {"paving": 10.0, "setts": 6.0}
WELD_GAP = 0.015  # studs between a large flat face's edge and the face that turns from it (see the weld note at the top)


def pave(mb, slab, regions, top=0.03, skirt=0.53):
    """Paved regions (x0, x1, z0, z1, cell[, top]) over the slab (x0, x1, z0, z1, Roblox world studs); the mesh's origin
    is the slab's middle. Each tile is turned over by a hash of its world grid cell, so neighbours differ."""
    sx0, sx1, sz0, sz1 = slab
    ox, oz = (sx0 + sx1) / 2.0, (sz0 + sz1) / 2.0
    for reg in regions:
        x0, x1, z0, z1, cell = reg[:5]
        h = reg[5] if len(reg) > 5 else top
        P = PAVE_PERIOD[cell]
        xs, zs = grid_breaks(x0, x1, P), grid_breaks(z0, z1, P)
        for i in range(len(xs) - 1):
            for j in range(len(zs) - 1):
                a, b, c, d = xs[i], xs[i + 1], zs[j], zs[j + 1]
                tx, tz = math.floor((a + b) / 2.0 / P), math.floor((c + d) / 2.0 / P)
                hsh = (tx * 73856093) ^ (tz * 19349663)
                fs, ft = hsh & 1, (hsh >> 1) & 1

                def S(x, tx=tx, fs=fs):
                    s = (x - tx * P) / P
                    return 1.0 - s if fs else s

                def T(z, tz=tz, ft=ft):
                    t = (z - tz * P) / P
                    return 1.0 - t if ft else t

                ids = [mb.vert((a - ox, -(d - oz), h)), mb.vert((b - ox, -(d - oz), h)), mb.vert((b - ox, -(c - oz), h)), mb.vert((a - ox, -(c - oz), h))]
                mb.face(ids, (uv(cell, S(a), T(d)), uv(cell, S(b), T(d)), uv(cell, S(b), T(c)), uv(cell, S(a), T(c))))
    if skirt:
        edges = [((sx0, sz0), (sx1, sz0), (0, 1)), ((sx1, sz1), (sx0, sz1), (0, -1)), ((sx0, sz1), (sx0, sz0), (-1, 0)), ((sx1, sz0), (sx1, sz1), (1, 0))]
        for (ax, az), (bx, bz), (nx, nz) in edges:
            L = math.hypot(bx - ax, bz - az)
            for f0, f1 in zip(split(0.0, 1.0, 8.0 / L), split(0.0, 1.0, 8.0 / L)[1:]):
                p0 = (ax + (bx - ax) * f0 - ox, -(az + (bz - az) * f0 - oz))
                p1 = (ax + (bx - ax) * f1 - ox, -(az + (bz - az) * f1 - oz))
                sw = L * (f1 - f0) / 8.0
                st = top - WELD_GAP  # a hairline under the tiles' edge: no shared vertex, so Roblox's weld leaves the tiles flat
                face_toward(mb, [(p0[0], p0[1], st), (p1[0], p1[1], st), (p1[0], p1[1], top - skirt), (p0[0], p0[1], top - skirt)],
                            [uv("coping", 0.0, 0.48), uv("coping", sw, 0.48), uv("coping", sw, 0.25), uv("coping", 0.0, 0.25)], (nx, -nz, 0.0))


# key, the greybox slab (x0, x1, z0, z1), its regions (None: the whole slab in one cell), the cell, its zone, floor y.
SQUARE_REGIONS = [
    (-44, -14, -58, 50, "paving"), (14, 44, -58, 50, "paving"),
    (-14, -12, -58, -18, "paving"), (-14, -12, 10, 50, "paving"), (12, 14, -58, -18, "paving"), (12, 14, 10, 50, "paving"),
    (-12, 12, 10, 50, "setts"), (-14, 14, -18, 10, "setts"), (-12, 12, -58, -18, "setts"),
]
PAVE_SLABS = [
    ("Pave_Plaza_Square", (-44, 44, -58, 50), SQUARE_REGIONS, None, "Plaza", 201.5, "Paving_Square"),
    ("Pave_Plaza_West", (-60, -44, -80, 50), None, "paving", "Plaza", 201.5, "Paving_West"),
    ("Pave_Plaza_East_N", (44, 60, -80, -4), None, "paving", "Plaza", 201.5, "Paving_East_N"),
    ("Pave_Plaza_East_S", (44, 60, 28, 50), None, "paving", "Plaza", 201.5, "Paving_East_S"),
    ("Pave_Plaza_NorthW", (-44, -20, -80, -58), None, "paving", "Plaza", 201.5, "Paving_NorthW"),
    ("Pave_Plaza_NorthE", (20, 44, -80, -58), None, "paving", "Plaza", 201.5, "Paving_NorthE"),
    ("Pave_Plaza_StairW", (-30, -20, 50, 62), None, "paving", "Plaza", 201.5, "Paving_StairW"),
    ("Pave_Plaza_StairE", (20, 30, 50, 62), None, "paving", "Plaza", 201.5, "Paving_StairE"),
    ("Pave_Plaza_Court_W", (-60, -30, 50, 104), None, "paving", "Plaza", 201.5, "Paving_Court_W"),
    ("Pave_Plaza_Court_E", (30, 60, 50, 104), None, "paving", "Plaza", 201.5, "Paving_Court_E"),
    ("Pave_Promenade_S", (-118, 118, 104, 117), None, "paving", "Walkways", 201.5, "Promenade_South"),
    ("Pave_BackLane_W", (-114, -106, -80, 104), None, "setts", "Walkways", 201.5, "BackLane_West"),
    ("Pave_BackLane_E", (106, 114, -80, 104), None, "setts", "Walkways", 201.5, "BackLane_East"),
    ("Pave_Alley_WN", (-106, -60, -30, -20), None, "setts", "Walkways", 201.5, "Alley_West_North"),
    ("Pave_Alley_WS", (-106, -60, 44, 54), None, "setts", "Walkways", 201.5, "Alley_West_South"),
    ("Pave_Alley_EN", (60, 106, -30, -13), None, "setts", "Walkways", 201.5, "Alley_East_North"),
    ("Pave_Alley_ES", (60, 106, 37, 54), None, "setts", "Walkways", 201.5, "Alley_East_South"),
    ("Pave_Promenade_N", (-118, 118, -87, -80), None, "paving", "Spine", 201.5, "Promenade_North"),
    ("Pave_BridgeHead_NW", (-56, -40, -110, -101), None, "setts", "Spine", 201.5, "BridgeHead_NW"),
    ("Pave_BridgeHead_NE", (40, 56, -110, -101), None, "setts", "Spine", 201.5, "BridgeHead_NE"),
    ("Pave_Terrace", (-30, 30, 62, 104), None, "paving", "SpawnPad", 207.5, "Terrace_Top"),
    ("Pave_Hall", (-40, 40, -141, -101), None, "paving", "LeaderboardRow", 201.5, "HallOfFame_Paving"),
    ("Pave_Lookout", (-24, 24, 131, 144), None, "paving", "Decor", 201.5, "Lookout_Paving"),
    ("Pave_YardPath", (56, 80, -114, -106), None, "setts", "TrainingYard", 201.5, "YardPath"),
]


def _pave_piece(key, slab, regions, cell):
    def fn(k, rng, pyr):
        mb = MeshB(k)
        pave(mb, slab, regions or [(slab[0], slab[1], slab[2], slab[3], cell)])
        mb.shadow = False
        return [mb]

    fn.__doc__ = "Paving over the greybox slab x %g..%g, z %g..%g (origin its middle on the slab's top)." % slab
    piece(key, "paving", batch=14)(fn)


for _row in PAVE_SLABS:
    _pave_piece(_row[0], _row[1], _row[2], _row[3])


def stone_face(mb, pyr, x0, x1, z0, z1, y, outward, cell="stone3"):
    """A flat dressed-stone face in the plane y (outward -1 faces -y), one quad_flat a cell width, windows of the cell by
    stud size so courses run on."""
    su, sv = CELL3_STUDS[cell]
    xs = split(x0, x1, su * 0.98)
    t0 = pyr.uniform(0.0, max(0.0, 1.0 - (z1 - z0) / sv))
    for a, b in zip(xs, xs[1:]):
        s0 = pyr.uniform(0.0, max(0.0, 1.0 - (b - a) / su))
        face_y(mb, cell, a, b, z0, z1, y, outward, (s0, t0, s0 + (b - a) / su, t0 + min((z1 - z0) / sv, 1.0)), flat=True)


def coping_run(mb, pyr, x0, x1, y_out, y_in, z, h=0.3, over=0.3):
    """A coping along x on a wall whose outer face is y_out (toward -y) and inner edge y_in: a top face and a front
    lip that oversails by over."""
    for a, b in zip(split(x0, x1, 8.0), split(x0, x1, 8.0)[1:]):
        sw = (b - a) / 8.0
        s0 = pyr.uniform(0.0, max(0.0, 1.0 - sw))
        quad(mb, (a, y_out - over, z + h), (b, y_out - over, z + h), (b, y_in, z + h), (a, y_in, z + h), "coping", s0, 0.52, s0 + sw, 0.95)
        quad(mb, (a, y_out - over, z), (b, y_out - over, z), (b, y_out - over, z + h), (a, y_out - over, z + h), "coping", s0, 0.05, s0 + sw, 0.2)
        quad(mb, (a, y_out, z), (b, y_out, z), (b, y_out - over, z), (a, y_out - over, z), "coping", s0, 0.25, s0 + sw, 0.3)


def terrace_wall(key, pyr, L, H=6.0):
    """A retaining wall of dressed stone L long, from the plaza (0) to the terrace top (H = 6): a plinth course proud
    0.15, the face, a coping that oversails 0.3 and runs 0.7 onto the terrace under the balustrade. Origin: the wall's
    middle on its face line at the plaza's height, front -y (outward)."""
    mb = MeshB(key)
    hl = L / 2.0
    stone_face(mb, pyr, -hl, hl, 0.75, H, 0.0, -1)
    for a, b in zip(split(-hl, hl, 8.0), split(-hl, hl, 8.0)[1:]):
        sw = (b - a) / 8.0
        quad(mb, (a, -0.15, -0.05), (b, -0.15, -0.05), (b, -0.15, 0.75), (a, -0.15, 0.75), "coping", 0.0, 0.05, sw, 0.45)
        quad(mb, (a, -0.15, 0.75), (b, -0.15, 0.75), (b, 0.0, 0.85), (a, 0.0, 0.85), "coping", 0.0, 0.45, sw, 0.5)
    coping_run(mb, pyr, -hl - 0.3, hl + 0.3, 0.0, 0.7, H - 0.2, h=0.32)
    for x in (-hl - 0.3, hl + 0.3):  # coping ends
        sgn = 1.0 if x > 0 else -1.0
        face_toward(mb, [(x, -0.3, H - 0.2), (x, 0.7, H - 0.2), (x, 0.7, H + 0.12), (x, -0.3, H + 0.12)],
                    [uv("coping", 0.1, 0.1), uv("coping", 0.2, 0.1), uv("coping", 0.2, 0.2), uv("coping", 0.1, 0.2)], (sgn, 0, 0))
    mb.shadow = True
    return [mb]


@piece("Terrace_Wall_10", "building", batch=14)
def terrace_wall_10(key, rng, pyr):
    """The spawn terrace's retaining wall either side of the grand stairs (x -30..-20 and 20..30 at z 62), 6 tall."""
    return terrace_wall(key, pyr, 10.0)


@piece("Terrace_Wall_42", "building", batch=14)
def terrace_wall_42(key, rng, pyr):
    """The terrace's west and east walls (z 62..104 at x -30 and 30), behind the side stairs where they stand."""
    return terrace_wall(key, pyr, 42.0)


@piece("Terrace_Wall_60", "building", batch=14)
def terrace_wall_60(key, rng, pyr):
    """The terrace's south wall (x -30..30 at z 104), facing the south promenade."""
    return terrace_wall(key, pyr, 60.0)


def stair_flight(mb, pyr, W, n=12, rise=0.5, tread=1.0):
    """n steps W wide rising toward +y from the plaza (origin: the foot's middle at the plaza's height): stone treads in
    the coping cell's lower course, risers in its upper course, stepped stone ends."""
    hw = W / 2.0
    xs = split(-hw, hw, 8.0)
    for k in range(1, n + 1):
        y0, y1, top = (k - 1) * tread, k * tread, rise * k
        for a, b in zip(xs, xs[1:]):
            sw = (b - a) / 8.0
            s0 = pyr.uniform(0.0, max(0.0, 1.0 - sw))
            quad(mb, (a, y0 - 0.06, top), (b, y0 - 0.06, top), (b, y1, top), (a, y1, top), "coping", s0, 0.04, s0 + sw, 0.46)
            g = WELD_GAP  # the riser stops a hairline short of both treads, so neither is welded round
            quad(mb, (a, y0, top - rise + g), (b, y0, top - rise + g), (b, y0 - 0.06, top - g), (a, y0 - 0.06, top - g), "coping", s0, 0.55, s0 + sw, 0.72)
        for sgn in (-1.0, 1.0):  # each step's end stops short of the next one's (no coplanar overlap) and of its riser
            x = sgn * hw
            zt = top - WELD_GAP
            ya, yb = y0 - 0.06 + WELD_GAP, (y1 - 0.06 - WELD_GAP) if k < n else y1
            pts = [(x, ya, -0.5), (x, yb, -0.5), (x, yb, zt), (x, ya, zt)]
            face_toward(mb, pts, [uv("stone3", y0 / 10.6, 0.0), uv("stone3", y1 / 10.6, 0.0), uv("stone3", y1 / 10.6, (top + 0.5) / 10.6), uv("stone3", y0 / 10.6, (top + 0.5) / 10.6)], (sgn, 0.0, 0.0))


@piece("Stairs_Grand_40", "building", batch=14)
def stairs_grand_40(key, rng, pyr):
    """The grand stairs from the plaza up to the spawn terrace: 40 wide, 12 risers of 0.5 on 1-deep treads (the greybox
    steps, non-colliding; the invisible GrandStairs_Ramp stays the collision). Origin: the foot's middle (0, 201.5, 50);
    yaw 180 faces it to the plaza, rising toward the terrace."""
    mb = MeshB(key)
    stair_flight(mb, pyr, 40.0)
    mb.shadow = True
    return [mb]


@piece("Stairs_Side_12", "building", batch=14)
def stairs_side_12(key, rng, pyr):
    """The terrace's side stairs, 12 wide, 12 risers of 0.5 (x -42..-30 and 30..42, z 73..85). Origin: the foot's middle
    ((-42, 201.5, 79) yaw 270 for the west one, (42, 201.5, 79) yaw 90 for the east)."""
    mb = MeshB(key)
    stair_flight(mb, pyr, 12.0)
    mb.shadow = True
    return [mb]


def baluster(mb, x, y=0.0):
    lathe(mb, [(0.15, 0.33), (0.22, 1.15), (0.1, 2.15), (0.16, 2.55)], n=4, cell="coping", t=[0.08, 0.42, 0.78, 0.92], phase=math.pi / 4, centre=(x, y))


def balustrade_run(key, pyr, L):
    """A run of stone balustrade L long between two posts (0.6 deep, 3 tall, as the greybox's): a base course, turned
    square balusters about 0.9 apart, a handrail. Its box is the run's 0.6 x 3 band. Origin: the run's middle on the
    floor."""
    mb = MeshB(key)
    hl = L / 2.0
    sw = min(L / 8.0, 1.0)
    plain_box(mb, -hl, hl, -0.3, 0.3, 0.0, 0.35, "coping", (0.0, 0.05, sw, 0.45), sides="FBT")
    plain_box(mb, -hl, hl, -0.36, 0.36, 2.55, 2.97, "coping", (0.0, 0.55, sw, 0.95), sides="FBTD")
    n = max(int(round(L / 0.9)), 2)
    for i in range(n):
        baluster(mb, -hl + L * (i + 0.5) / n)
    mb.boxes = [((0.0, 0.0, 1.5), (L, 0.6, 3.0))]
    return [mb]


@piece("Balustrade_8", "building", batch=14)
def balustrade_8(key, rng, pyr):
    """Stone balustrade, 8 between posts: the terrace's north runs, the south run, the lookout's rail."""
    return balustrade_run(key, pyr, 8.0)


@piece("Balustrade_9", "building", batch=14)
def balustrade_9(key, rng, pyr):
    """Stone balustrade, 9 between posts (closes runs of 11, 48 and 60 with Balustrade_8)."""
    return balustrade_run(key, pyr, 9.0)


@piece("Balustrade_Post", "prop", batch=14, front="any")
def balustrade_post(key, rng, pyr):
    """A balustrade pedestal 1 x 1, 3.1 tall with a ball: at every corner, run end and joint. Box 1 x 3 x 1."""
    mb = MeshB(key)
    plain_box(mb, -0.55, 0.55, -0.55, 0.55, 0.0, 0.45, "coping", (0.1, 0.05, 0.25, 0.45), sides="FBLRT")
    plain_box(mb, -0.45, 0.45, -0.45, 0.45, 0.45, 2.75, "coping", (0.3, 0.05, 0.45, 0.95), sides="FBLR")
    plain_box(mb, -0.6, 0.6, -0.6, 0.6, 2.75, 3.1, "coping", (0.5, 0.55, 0.65, 0.95), sides="FBLRTD")
    orb(mb, (0.0, 0.0, 3.36), 0.27, "coping", s=0.7, t=(0.55, 0.95), freq=1)
    mb.boxes = [((0.0, 0.0, 1.5), (1.0, 1.0, 3.0))]
    return [mb]


@piece("Terrace_Medallion", "prop", batch=14, front="any")
def terrace_medallion(key, rng, pyr):
    """The spawn's inlay, 10 across, on the terrace top under the SpawnLocation (0, 207.5, 76): an eight-point star of
    ochre and cream stone in slate rings, a brass edge. In place of the greybox's gold SpawnTile; no letters."""
    mb = MeshB(key)
    lathe(mb, [(5.0, 0.06), (0.0, 0.06)], n=24, cell="medallion", uvmode=("planar", 5.0))
    mb.shadow = False
    return [mb]


OCT = math.tan(math.pi / 8.0)


def octagon_band(mb, pyr, a0, z0, a1, z1, cell, want, centre=(0.0, 0.0), flat=False):
    """Eight faces between apothem a0 at z0 and a1 at z1 round an octagon whose flats face the axes (walls, ledges,
    slopes). want: "out", "in", "up" or "down"; each face maps a window of the cell by stud size. flat: each face a
    quad_flat, so the flats stay flat where Roblox welds their shared corner edges (else the octagon shades round)."""
    su, sv = CELL3_STUDS.get(cell, (8.0, 8.0))
    cx, cy = centre
    for k in range(8):
        th = k * math.pi / 4.0
        c, s = math.cos(th), math.sin(th)

        def corner(a, z, sgn):
            t = sgn * a * OCT
            return (cx + a * c - t * s, cy + a * s + t * c, z)

        pts = [corner(a0, z0, -1), corner(a0, z0, 1), corner(a1, z1, 1), corner(a1, z1, -1)]
        w = 2.0 * max(a0, a1) * OCT
        ln = math.hypot(a1 - a0, z1 - z0)
        s0 = pyr.uniform(0.0, max(0.0, 1.0 - w / su))
        t0 = pyr.uniform(0.0, max(0.0, 1.0 - ln / sv))
        uvs = [uv(cell, s0, t0), uv(cell, s0 + w / su, t0), uv(cell, s0 + w / su, t0 + ln / sv), uv(cell, s0, t0 + ln / sv)]
        d = {"out": (c, s, 0.0), "in": (-c, -s, 0.0), "up": (0.0, 0.0, 1.0), "down": (0.0, 0.0, -1.0)}[want]
        P = [Vector(p) for p in pts]
        if flat and a1 > 1e-6 and (P[1] - P[0]).cross(P[3] - P[0]).dot(Vector(d)) > 0:
            quad_flat(mb, *pts, cell, s0, t0, s0 + w / su, t0 + ln / sv)
        elif a1 < 1e-6:
            face_toward(mb, pts[:3], uvs[:3], d)
        else:
            face_toward(mb, pts, uvs, d)


def octagon_fan(mb, a, z, cell, centre=(0.0, 0.0), uvr=None):
    """A flat octagon facing up (apothem a at z), planar on the cell."""
    cx, cy = centre
    R = a / math.cos(math.pi / 8.0)
    r = uvr or R
    ring = [(cx + R * math.cos(math.pi / 8.0 + k * math.pi / 4.0), cy + R * math.sin(math.pi / 8.0 + k * math.pi / 4.0)) for k in range(8)]
    for k in range(8):
        p, q = ring[k], ring[(k + 1) % 8]
        face_toward(mb, [(cx, cy, z), p + (z,), q + (z,)], [uv(cell, 0.5, 0.5), uv(cell, 0.5 + 0.5 * (p[0] - cx) / r, 0.5 + 0.5 * (p[1] - cy) / r), uv(cell, 0.5 + 0.5 * (q[0] - cx) / r, 0.5 + 0.5 * (q[1] - cy) / r)], (0, 0, 1))


@piece("Fountain_Town", "landmark", batch=14, front="any")
def fountain_town(key, rng, pyr):
    """The plaza fountain, an octagon 20 across its flats (the greybox basin x -10..10, z -14..6): a low step, the rim's
    dressed-stone wall to a moulded coping at 203.0, the basin, an octagonal column to 207.5, a round bowl to 208.5 and
    a finial to 211.6. Fountain_Town_Water: the basin's water at 202.3, the bowl's, and a curtain falling from the bowl's
    lip. Boxes: the greybox's four rim boxes and its column (an octagon's corners stand inside the square rim's boxes).
    Origin (0, 201.5, -4)."""
    mb = MeshB(key)
    water = MeshB(key + "_Water", role="water")
    octagon_band(mb, pyr, 11.0, -0.05, 11.0, 0.25, "coping", "out")
    octagon_band(mb, pyr, 11.0, 0.25, 10.0, 0.25, "coping", "up")
    g = WELD_GAP
    octagon_band(mb, pyr, 10.0, 0.25 + g, 10.0, 1.2 - g, "stone3", "out", flat=True)
    octagon_band(mb, pyr, 10.0, 1.2, 10.25, 1.2, "coping", "down")
    octagon_band(mb, pyr, 10.25, 1.2, 10.25, 1.5, "coping", "out")
    octagon_band(mb, pyr, 10.25, 1.5, 8.35, 1.5, "coping", "up")
    octagon_band(mb, pyr, 8.35, 1.5, 8.35, 0.1, "stone3", "in", flat=True)
    octagon_fan(mb, 8.35, 0.1, "setts", uvr=6.0)
    octagon_band(mb, pyr, 1.9, 0.1, 1.9, 0.75, "coping", "out")
    octagon_band(mb, pyr, 1.9, 0.75, 1.5, 0.75, "coping", "up")
    octagon_band(mb, pyr, 1.5, 0.75 + g, 1.5, 5.3 - g, "stone3", "out", flat=True)
    octagon_band(mb, pyr, 1.5, 5.3, 2.1, 6.0, "coping", "out")
    lathe(mb, [(1.7, 5.98), (2.7, 6.35), (3.8, 6.8), (4.1, 7.0), (4.0, 7.12), (3.65, 7.02)], n=12, cell="coping", t=[0.1, 0.3, 0.5, 0.7, 0.9, 0.95])
    lathe(mb, [(0.7, 6.9), (0.55, 7.4), (0.45, 8.6), (0.9, 8.9), (1.05, 9.15), (0.8, 9.25), (0.35, 9.3), (0.42, 9.6), (0.3, 9.95), (0.0, 10.1)], n=8, cell="coping", t=[0.1, 0.2, 0.4, 0.5, 0.6, 0.7, 0.75, 0.8, 0.9, 0.95])
    octagon_fan(water, 8.35, 0.8, "river", uvr=8.0)
    lathe(water, [(3.7, 6.95), (0.0, 6.95)], n=12, cell="river", uvmode=("planar", 8.0))
    for k in range(8):  # eight jets arcing off the bowl's lip into the basin (a full ring read as a glass drum)
        th = math.pi / 8.0 + k * math.pi / 4.0
        c, s = math.cos(th), math.sin(th)
        rows_, uvs_ = [], []
        for i in range(5):
            f = i / 4.0
            r = 4.05 + 1.7 * f
            z = 7.0 - 6.2 * f * f
            w = 0.32 + 0.3 * f
            rows_.append([(c * r - s * w * u, s * r + c * w * u, z) for u in (-1.0, 0.0, 1.0)])
            uvs_.append([(0.2 + 0.3 * (u + 1.0), 0.97 - 0.9 * f) for u in (-1.0, 0.0, 1.0)])
        sheet(water, rows_, uvs_, "waterfall")
    mb.boxes = [((0.0, 9.25, 0.75), (20.0, 1.5, 1.5)), ((0.0, -9.25, 0.75), (20.0, 1.5, 1.5)), ((-9.25, 0.0, 0.75), (1.5, 17.0, 1.5)), ((9.25, 0.0, 0.75), (1.5, 17.0, 1.5)), ((0.0, 0.0, 3.0), (3.0, 3.0, 6.0))]
    mb.shadow = True
    water.shadow = False
    return [mb, water]


@piece("Portal_Dais", "landmark", batch=14)
def portal_dais(key, rng, pyr):
    """The portal's dais, 40 x 18 to 203.0, with two steps (202.5, 202.0) down to the plaza at z -58: flagstone tops on
    the plaza's world grid, dressed-stone faces, coping risers. Boxes: the greybox's body and two steps. Origin (0, 201.5,
    -69), yaw 0 (its front, -y, faces the plaza)."""
    mb = MeshB(key)
    slab = (-20, 20, -80, -58)
    pave(mb, slab, [(-20, 20, -80, -62, "paving", 1.53), (-20, 20, -62, -60, "paving", 1.03), (-20, 20, -60, -58, "paving", 0.53)], skirt=0.0)
    oz = -69.0

    def Y(z):
        return -(z - oz)

    g = WELD_GAP  # every face that turns from a flagstone top stops a hairline short of it (no welded, bent tiles)
    for z, za, zb in ((-62.0, 1.03, 1.53), (-60.0, 0.53, 1.03), (-58.0, -0.05, 0.53)):  # risers face the plaza
        for a, b in zip(split(-20.0, 20.0, 8.0), split(-20.0, 20.0, 8.0)[1:]):
            sw = (b - a) / 8.0
            face_toward(mb, [(a, Y(z), za + g), (b, Y(z), za + g), (b, Y(z), zb - g), (a, Y(z), zb - g)], [uv("coping", 0.0, 0.55), uv("coping", sw, 0.55), uv("coping", sw, 0.8), uv("coping", 0.0, 0.8)], (0, -1, 0))
    stone_face(mb, pyr, -20.0, 20.0, -0.05, 1.53 - g, Y(-80.0), 1)
    for sgn in (-1.0, 1.0):
        x = sgn * 20.0
        for z0, z1, top in ((-80.0, -62.0, 1.53 - g), (-62.0, -60.0, 1.03 - g), (-60.0, -58.0, 0.53 - g)):
            face_toward(mb, [(x, Y(z0), -0.05), (x, Y(z1), -0.05), (x, Y(z1), top), (x, Y(z0), top)],
                        [uv("stone3", 0.0, 0.0), uv("stone3", (z1 - z0) / 10.6, 0.0), uv("stone3", (z1 - z0) / 10.6, (top + 0.05) / 10.6), uv("stone3", 0.0, (top + 0.05) / 10.6)], (sgn, 0, 0))
    mb.boxes = [((0.0, 2.0, 0.5), (40.0, 18.0, 2.0)), ((0.0, -8.0, 0.25), (40.0, 2.0, 1.5)), ((0.0, -10.0, 0.0), (40.0, 2.0, 1.0))]
    mb.shadow = True
    return [mb]


@piece("Portal_Pillar", "building", batch=14, front="any")
def portal_pillar(key, rng, pyr):
    """A portal gate pillar, 4 x 26 x 4 (y 203..229, the greybox's), of dressed stone: a moulded base, the shaft in
    courses with a brass band, a capital and abacus. Box 4 x 26 x 4. Origin: its foot's middle on the dais (y 203)."""
    mb = MeshB(key)
    crisp_box(mb, -2.35, 2.35, -2.35, 2.35, 0.0, 1.0, "coping", s=(0.0, 0.6), t=(0.05, 0.45), sides="FBLRT")
    crisp_box(mb, -2.15, 2.15, -2.15, 2.15, 1.0, 1.45, "coping", s=(0.2, 0.75), t=(0.55, 0.75), sides="FBLR")
    for y, sgn in ((-2.0, -1), (2.0, 1)):
        stone_face(mb, pyr, -2.0, 2.0, 1.45, 23.2, y, sgn)
    st = len(mb.v)
    for y, sgn in ((-2.0, -1), (2.0, 1)):
        stone_face(mb, pyr, -2.0, 2.0, 1.45, 23.2, y, sgn)
    turn(mb, st, 90.0)
    plain_box(mb, -2.06, 2.06, -2.06, 2.06, 4.0, 4.5, "brass3", (0.2, 0.2, 0.8, 0.8), sides="FBLR")
    plain_box(mb, -2.06, 2.06, -2.06, 2.06, 19.8, 20.3, "brass3", (0.2, 0.2, 0.8, 0.8), sides="FBLR")
    crisp_box(mb, -2.25, 2.25, -2.25, 2.25, 23.2, 24.4, "coping", s=(0.0, 0.6), t=(0.55, 0.95), sides="FBLRD")
    crisp_box(mb, -2.45, 2.45, -2.45, 2.45, 24.4, 26.0, "coping", s=(0.3, 0.9), t=(0.05, 0.45), sides="FBLRTD")
    mb.boxes = [((0.0, 0.0, 13.0), (4.0, 4.0, 26.0))]
    mb.shadow = True
    return [mb]


@piece("Portal_Lintel", "landmark", batch=14)
def portal_lintel(key, rng, pyr):
    """The portal's lintel and crown (24 x 4 x 4 at 229..233 and 12 x 3 x 3 above, the greybox's): an architrave, a frieze
    behind Word_PLAY, a cornice on dentils, and a pediment crest with a brass orb. Not solid (as the greybox). Origin:
    the lintel's underside middle (0, 229, -74), yaw 0 (its front, -y, faces the plaza)."""
    mb = MeshB(key)
    crisp_box(mb, -12.0, 12.0, -2.0, 2.0, 0.0, 1.2, "coping", s=(0.0, 1.0), t=(0.05, 0.45), sides="FBLRD")
    crisp_box(mb, -11.8, 11.8, -1.85, 1.85, 1.2, 3.1, "stone3", s=(0.0, 1.0), t=(0.1, 0.3), sides="FBLR")
    for x in [-11.2 + 1.6 * i for i in range(15)]:
        plain_box(mb, x - 0.3, x + 0.3, -2.15, -1.85, 2.75, 3.1, "coping", (0.2, 0.55, 0.3, 0.7), sides="FLRD")
    crisp_box(mb, -12.4, 12.4, -2.4, 2.4, 3.1, 3.6, "coping", s=(0.0, 1.0), t=(0.55, 0.95), sides="FBLRTD")
    crisp_box(mb, -12.2, 12.2, -2.2, 2.2, 3.6, 4.0, "coping", s=(0.0, 1.0), t=(0.05, 0.45), sides="FBLRT")
    tri = [(-6.0, 4.0), (6.0, 4.0), (0.0, 6.9)]
    for y, want in ((-1.5, -1.0), (1.5, 1.0)):
        face_toward(mb, [(x, y, z) for x, z in tri], [uv("stone3", 0.1, 0.1), uv("stone3", 0.9, 0.1), uv("stone3", 0.5, 0.35)], (0, want, 0))
    for sgn in (-1.0, 1.0):
        face_toward(mb, [(sgn * 6.3, -1.7, 3.9), (0.0, -1.7, 7.05), (0.0, 1.7, 7.05), (sgn * 6.3, 1.7, 3.9)],
                    [uv("coping", 0.0, 0.6), uv("coping", 0.8, 0.6), uv("coping", 0.8, 0.9), uv("coping", 0.0, 0.9)], (sgn * 0.5, 0, 0.86))
    lathe(mb, [(0.5, 6.95), (0.35, 7.25), (0.0, 7.3)], n=8, cell="coping", t=[0.6, 0.8, 0.9])
    orb(mb, (0.0, 0.0, 7.85), 0.6, "brass3", s=0.6, t=(0.2, 0.95), freq=2)
    mb.shadow = True
    return [mb]


@piece("Planter_Stone", "prop", batch=14, front="any")
def planter_stone(key, rng, pyr):
    """A stone planter 3 x 3 and 1.4 tall (the greybox's frontage planters) with a coping frame, dark earth and a round
    green shrub. Not solid, as the greybox."""
    mb = MeshB(key)
    plain_box(mb, -1.45, 1.45, -1.45, 1.45, 0.0, 1.1, "stone3", (0.1, 0.1, 0.35, 0.2), sides="FBLR")
    for a, b, c, d in ((-1.6, 1.6, -1.6, -1.2), (-1.6, 1.6, 1.2, 1.6), (-1.6, -1.2, -1.2, 1.2), (1.2, 1.6, -1.2, 1.2)):
        plain_box(mb, a, b, c, d, 1.1, 1.4, "coping", (0.1, 0.55, 0.4, 0.95), sides="FBLRT")
    quad(mb, (-1.2, -1.2, 1.25), (1.2, -1.2, 1.25), (1.2, 1.2, 1.25), (-1.2, 1.2, 1.25), "soil3", 0.1, 0.1, 0.9, 0.9)
    puffs = [Puff((0.45, 0.2, 2.05), 0.85, 0.8, 0.6, pyr.uniform(0, 6.3)), Puff((-0.45, 0.3, 2.0), 0.8, 0.75, 0.6, pyr.uniform(0, 6.3)), Puff((0.0, -0.45, 2.15), 0.85, 0.8, 0.6, pyr.uniform(0, 6.3))]
    core = Puff((0.0, 0.0, 2.1), 0.7, 0.6, 0.5, 1.0, core=True)
    cluster_canopy(mb, pyr, puffs, core, "leaf_green3", freq=2, lean=0.2, set_normals=False)
    mb.shadow = False
    return [mb]


@piece("Hall_Wall_80", "landmark", batch=14)
def hall_wall_80(key, rng, pyr):
    """The Hall of Fame's back wall (x -40..40, z -141..-139, 4 tall): dressed stone both faces, pilasters every 10 on
    the town side, a coping. Box 80 x 4 x 2. Origin (0, 201.5, -140), front -y faces the town at yaw 0."""
    mb = MeshB(key)
    stone_face(mb, pyr, -40.0, 40.0, -0.05, 3.7, -1.0, -1)
    stone_face(mb, pyr, -40.0, 40.0, -0.05, 3.7, 1.0, 1)
    for x in (-40.0, 40.0):
        sgn = 1.0 if x > 0 else -1.0
        face_toward(mb, [(x, -1.0, -0.05), (x, 1.0, -0.05), (x, 1.0, 3.7), (x, -1.0, 3.7)], [uv("stone3", 0.1, 0.1), uv("stone3", 0.29, 0.1), uv("stone3", 0.29, 0.45), uv("stone3", 0.1, 0.45)], (sgn, 0, 0))
    coping_run(mb, pyr, -40.3, 40.3, -1.0, 1.0, 3.7, h=0.3, over=0.3)
    for x in [-35.0 + 10.0 * i for i in range(8)]:
        plain_box(mb, x - 0.6, x + 0.6, -1.3, -1.0, 0.0, 3.7, "coping", (0.1, 0.05, 0.25, 0.95), sides="FLR")
    mb.boxes = [((0.0, 0.0, 2.0), (80.0, 2.0, 4.0))]
    mb.shadow = True
    return [mb]


@piece("Arch_Yard_Gate", "building", batch=14)
def arch_yard_gate(key, rng, pyr):
    """The Training yard's gate (x 80, z -117.4..-104.6, the greybox's): two timber posts on stone feet 2 x 2 with the
    gap's 8.8 clear between them, a lintel at 208..210 on knee braces, and a carved board on top for Word_TRAINING at
    0.7 scale (16.6 wide; its back on the board's face at y -0.3). Boxes: the two posts. Origin (80, 201.5, -111),
    front -y faces the path (yaw 270)."""
    mb = MeshB(key)
    for sgn in (-1.0, 1.0):
        x = sgn * 5.4
        plain_box(mb, x - 1.05, x + 1.05, -1.05, 1.05, 0.0, 0.9, "plinth", (0.1, 0.1, 0.3, 0.8), sides="FBLRT")
        box(mb, pyr, x - 0.8, x + 0.8, -0.8, 0.8, 0.9, 8.3, cell="timber2", bevel=0.14, caps=(False, False), support=True, u0=0.2, studs_per_cell=T2)
        beam(mb, pyr, (x - sgn * 0.75, 0.0, 5.2), (x - sgn * 2.6, 0.0, 7.0), 0.55, 0.6, up=(0, 1, 0), bevel=0.08, cell="timber2", studs_per_cell=T2, support=False)
    beam(mb, pyr, (-7.3, 0.0, 7.6), (7.3, 0.0, 7.6), 1.3, 1.4, up=(0, 0, 1), bevel=0.15, cell="timber2", studs_per_cell=T2, support=True, caps=(True, True), cap_cell="endgrain2")
    for x in (-4.0, 4.0):
        beam(mb, pyr, (x, 0.0, 8.25), (x, 0.0, 8.7), 0.5, 0.5, up=(0, 1, 0), bevel=0.05, cell="timber2", studs_per_cell=T2, support=False)
    a, b = 9.5, 1.95
    half = [(0.0, -b), (a - 0.7, -b), (a, -b + 0.6), (a, -0.5), (a - 0.45, 0.0), (a, 0.5), (a, b - 0.6), (a - 0.7, b), (0.0, b)]
    outline = [(x, z + 10.65) for x, z in half + [(-x, z) for x, z in reversed(half[1:-1])]]
    extrude(mb, outline, -0.3, 0.3, "signboard", lambda x, z: (min(abs(x) / a, 1.0), (z - 10.65 + b) / (2 * b)), rim_cell="timber2", rim_t=(tr(32), tr(52)), support=True)
    mb.boxes = [((-5.4, 0.0, 4.25), (2.0, 2.0, 8.5)), ((5.4, 0.0, 4.25), (2.0, 2.0, 8.5))]
    mb.shadow = True
    return [mb]


@piece("Fence_Timber_4", "building", batch=14)
def fence_timber_4(key, rng, pyr):
    """Fence_Timber's build 4 long (posts on its ends), to close the yard's 36-long east run (4 x 8 + 4). Box 4.75 x 3.6 x
    0.75 as the 8's."""
    mb = MeshB(key)
    for x in (-2.0, 2.0):
        beam(mb, pyr, (x, 0, -0.2), (x, 0, 3.3), 0.75, 0.75, up=(0, 1, 0), bevel=0.12, u0=0.3)
        top = [mb.vert((x + dx * 0.375, dy * 0.375, 3.3)) for dx, dy in ((1, -1), (1, 1), (-1, 1), (-1, -1))]
        tip = mb.vert((x, 0, 3.85))
        for k in range(4):
            mb.face((top[k], top[(k + 1) % 4], tip), (uv("timber", 0.3, 0.1), uv("timber", 0.32, 0.1), uv("timber", 0.31, 0.2)))
    for z in (1.25, 2.6):
        beam(mb, pyr, (-2.0, -0.05, z), (2.0, -0.05, z - 0.05), 0.36, 0.5, bevel=0.08)
    mb.boxes = [((0, 0, 1.8), (4.75, 0.75, 3.6))]
    return [mb]


@piece("Telescope_Brass", "prop", batch=14)
def telescope_brass(key, rng, pyr):
    """The lookout's telescope: a turned stone pedestal 2.2 tall, an iron yoke and a brass tube 4.3 long pointing out
    (front -y; yaw 0 points it south over the edge). Not solid, as the greybox. Origin (10, 201.5, 139)."""
    mb = MeshB(key)
    lathe(mb, [(0.7, 0.0), (0.7, 0.3), (0.45, 0.45), (0.35, 1.8), (0.5, 2.0), (0.55, 2.2), (0.0, 2.25)], n=8, cell="coping", t=[0.05, 0.2, 0.3, 0.6, 0.75, 0.85, 0.95])
    for x in (-0.3, 0.3):
        beam(mb, pyr, (x, 0.0, 2.2), (x, 0.0, 3.25), 0.1, 0.25, up=(0, 1, 0), bevel=0.0, cell="iron3", u0=0.1, studs_per_cell=2.0)
    tube(mb, [(0.0, 2.0, 2.95), (0.0, 0.0, 3.2), (0.0, -2.3, 3.5)], [0.2, 0.3, 0.42], n=8, cell="brass3", t_range=(0.2, 0.9), up=(1, 0, 0), cap_end=True)
    tube(mb, [(0.0, 2.45, 2.9), (0.0, 1.95, 2.95)], [0.1, 0.13], n=6, cell="iron3", t_range=(0.3, 0.6), up=(1, 0, 0))
    mb.shadow = False
    return [mb]


@piece("Flagpole_Pennant", "building", batch=14, front="any")
def flagpole_pennant(key, rng, pyr):
    """The lookout's flag: a 10.5 timber pole on a stone foot with a gold ball, a red swallow-tailed pennant 4.5 out on
    its own mesh (Flagpole_Pennant_Cloth, Hinge at the pole's top) so it sways like the banners. Origin (-19, 201.5,
    138.5); the cloth flies toward +x."""
    mb = MeshB(key)
    cloth = MeshB(key + "_Cloth", role="cloth")
    lathe(mb, [(0.55, 0.0), (0.55, 0.4), (0.35, 0.55), (0.0, 0.6)], n=6, cell="block_stone", t=[0.1, 0.5, 0.7, 0.9])
    tube(mb, [(0.0, 0.0, 0.5), (0.0, 0.0, 10.5)], [0.2, 0.13], n=6, cell="timber", t_range=(tr(4), tr(20)), up=(1, 0, 0))
    orb(mb, (0.0, 0.0, 10.75), 0.3, "gold_face", s=0.5, t=(0.3, 0.9), freq=1)
    pts, uvs = [], []
    for i in range(3):
        f = i / 2.0
        z = 10.2 - 3.0 * f
        row, urow = [], []
        for j in range(5):
            u = j / 4.0
            x = 0.25 + 4.3 * u - (0.9 * u if i == 1 else 0.0)
            row.append((x, 0.12 * math.sin(math.pi * u * 1.5), z - 0.25 * u * u))
            urow.append((0.05 + 0.9 * u, 0.95 - 0.9 * f))
        pts.append(row)
        uvs.append(urow)
    sheet(cloth, pts, uvs, "cloth")
    cloth.points = {"Hinge": (0.2, 0.0, 10.2)}
    mb.shadow = True
    cloth.shadow = False
    return [mb, cloth]


# The river and its bridges (batch 15, sheet 3).


def water_surface(mb, w, d, z=0.3, period=16.0):
    """A flat water surface w along x and d along y at z (origin: its middle on the plaza's height, 201.5), the river
    cell repeated every period studs (it tiles both ways)."""
    xs, ys = split(-w / 2.0, w / 2.0, period), split(-d / 2.0, d / 2.0, period)
    for a, b in zip(xs, xs[1:]):
        for c, e in zip(ys, ys[1:]):
            quad(mb, (a, c, z), (b, c, z), (b, e, z), (a, e, z), "river", 0.0, 0.0, (b - a) / period, (e - c) / period)


@piece("River_Water_262", "water", batch=15)
def river_water_262(key, rng, pyr):
    """The north and south reaches' water (x -131..131, 12 across), its surface at 201.8 (0.8 over the grass), flat and
    clear blue. Not solid, no query or touch (as the greybox's River_N/S). Origin: the reach's middle at 201.5."""
    mb = MeshB(key, role="water")
    water_surface(mb, 262.0, 12.0)
    mb.shadow = False
    return [mb]


@piece("River_Water_206", "water", batch=15)
def river_water_206(key, rng, pyr):
    """The west and east reaches' water (z -88..118, 12 across), along y (yaw 0 runs it along world z)."""
    mb = MeshB(key, role="water")
    water_surface(mb, 12.0, 206.0)
    mb.shadow = False
    return [mb]


def kerb(key, pyr, L):
    """A river kerb L long, 1 wide, from the bed (201.0) to 202.1 (the greybox's): coping stones along its top and both
    faces. Box: the greybox kerb. Origin: its middle at 201.5. T66: the top keeps its full width; the two faces sit
    WELD_GAP inside its edges and the ends WELD_GAP inside the faces' ends (as a hard_member's sides), so the top no
    longer shades from light to dark across each stone in Roblox. The same quads and UVs."""
    mb = MeshB(key)
    g = WELD_GAP
    xs = split(-L / 2.0, L / 2.0, 8.0)
    for a, b in zip(xs, xs[1:]):
        sw = (b - a) / 8.0
        s0 = pyr.uniform(0.0, max(0.0, 1.0 - sw))
        quad(mb, (a, -0.5, 0.6), (b, -0.5, 0.6), (b, 0.5, 0.6), (a, 0.5, 0.6), "coping", s0, 0.55, s0 + sw, 0.95)
        quad(mb, (a, -0.5 + g, -0.5), (b, -0.5 + g, -0.5), (b, -0.5 + g, 0.6), (a, -0.5 + g, 0.6), "coping", s0, 0.05, s0 + sw, 0.45)
        quad(mb, (b, 0.5 - g, -0.5), (a, 0.5 - g, -0.5), (a, 0.5 - g, 0.6), (b, 0.5 - g, 0.6), "coping", s0, 0.05, s0 + sw, 0.45)
    for x in (-L / 2.0 + g, L / 2.0 - g):
        sgn = 1.0 if x > 0 else -1.0
        face_toward(mb, [(x, -0.5 + g, -0.5), (x, 0.5 - g, -0.5), (x, 0.5 - g, 0.6), (x, -0.5 + g, 0.6)], [uv("coping", 0.1, 0.1), uv("coping", 0.22, 0.1), uv("coping", 0.22, 0.4), uv("coping", 0.1, 0.4)], (sgn, 0, 0))
    mb.boxes = [((0.0, 0.0, 0.05), (L, 1.0, 1.1))]
    mb.shadow = False
    return [mb]


KERB_LENGTHS = [64, 77, 82, 112, 125, 204, 230]


def _kerb_piece(L):
    def fn(k, rng, pyr):
        return kerb(k, pyr, float(L))

    fn.__doc__ = "A river kerb %d long (see kerb)." % L
    piece("Kerb_%d" % L, "kerb", batch=15)(fn)


for _L in KERB_LENGTHS:
    _kerb_piece(_L)


@piece("Bridge_Stone_12", "bridge", batch=15)
def bridge_stone_12(key, rng, pyr):
    """A river bridge 12 clear and 20 long (NW, NE and S, the greybox's): a flat deck of setts topping out at 201.9 (0.4
    over the paving, for the bots' walks), stone parapets 1 thick whose coping rises from 3 at the ends to 3.8 at the
    middle, and on their outer faces a segmental arch of voussoirs over the 14-wide channel with its shadow under it:
    the arch is drawn in the parapet, as the architecture decided. Boxes: the greybox deck and parapets. Origin: the
    deck's middle at 201.5, the length along y (yaw 0 runs it along world z)."""
    mb = MeshB(key)
    for a, b in zip(split(-6.0, 6.0, 6.0), split(-6.0, 6.0, 6.0)[1:]):
        for c, d in zip(split(-10.0, 10.0, 6.0), split(-10.0, 10.0, 6.0)[1:]):
            quad(mb, (a, c, 0.4), (b, c, 0.4), (b, d, 0.4), (a, d, 0.4), "setts", 0.0, 0.0, (b - a) / 6.0, (d - c) / 6.0)
    for y in (-10.0, 10.0):
        sgn = 1.0 if y > 0 else -1.0
        face_toward(mb, [(-6.0, y, -0.1), (6.0, y, -0.1), (6.0, y, 0.4 - WELD_GAP), (-6.0, y, 0.4 - WELD_GAP)], [uv("coping", 0.0, 0.55), uv("coping", 1.0, 0.55), uv("coping", 1.0, 0.75), uv("coping", 0.0, 0.75)], (0, sgn, 0))

    def ztop(y):
        return 3.0 + 0.8 * (1.0 - (y / 10.0) ** 2)

    ysteps = [-10.0 + 2.0 * i for i in range(11)]
    R, zc0 = 12.24, -10.34  # the arch: springing at y +-7 on the water, crown about 1.9
    th0 = math.asin(7.0 / R)
    for sgn in (-1.0, 1.0):
        xo, xi = sgn * 7.0, sgn * 6.0
        for half in ((-10.0, 0.0), (0.0, 10.0)):
            ys = [y for y in ysteps if half[0] - 1e-6 <= y <= half[1] + 1e-6]
            for x, zb, want in ((xo, -0.5, sgn), (xi, 0.4 + WELD_GAP, -sgn)):
                poly = [(ys[0], zb), (ys[-1], zb)] + [(y, ztop(y)) for y in reversed(ys)]
                tris = geometry.tessellate_polygon([[Vector((p[0], p[1], 0.0)) for p in poly]])
                for t in tris:
                    pts = [(x, poly[q][0], poly[q][1]) for q in t]
                    face_toward(mb, pts, [uv("stone3", (poly[q][0] - half[0]) / 10.6, (poly[q][1] + 0.5) / 10.6) for q in t], (want, 0, 0))
        for y0, y1 in zip(ysteps, ysteps[1:]):
            z0, z1 = ztop(y0), ztop(y1)
            sw = (y1 - y0) / 8.0
            lo, hi = min(xo, xi) - 0.25, max(xo, xi) + 0.25
            face_toward(mb, [(lo, y0, z0 + 0.3), (hi, y0, z0 + 0.3), (hi, y1, z1 + 0.3), (lo, y1, z1 + 0.3)], [uv("coping", 0.0, 0.55), uv("coping", 0.0, 0.95), uv("coping", sw, 0.95), uv("coping", sw, 0.55)], (0, 0, 1))
            for x, w_ in ((lo, -1.0), (hi, 1.0)):
                face_toward(mb, [(x, y0, z0 - 0.02), (x, y1, z1 - 0.02), (x, y1, z1 + 0.3), (x, y0, z0 + 0.3)], [uv("coping", 0.0, 0.05), uv("coping", sw, 0.05), uv("coping", sw, 0.2), uv("coping", 0.0, 0.2)], (w_, 0, 0))
        xf = xo + sgn * 0.02
        void = [(-7.0, -0.5)] + [(R * math.sin(th), zc0 + R * math.cos(th)) for th in [-th0 + 2 * th0 * i / 10 for i in range(11)]] + [(7.0, -0.5)]
        void = [(p[0], max(p[1], -0.5)) for p in void]
        tris = geometry.tessellate_polygon([[Vector((p[0], p[1], 0.0)) for p in void]])
        for t in tris:
            face_toward(mb, [(xf, void[q][0], void[q][1]) for q in t], [uv("iron3", 0.3, 0.2), uv("iron3", 0.5, 0.2), uv("iron3", 0.4, 0.3)], (sgn, 0, 0))
        n_v = 9
        for i in range(n_v):
            a0 = -th0 + 2 * th0 * i / n_v + 0.012
            a1 = -th0 + 2 * th0 * (i + 1) / n_v - 0.012
            xv = xo + sgn * (0.16 if i == n_v // 2 else 0.1)
            ext = 1.15 if i == n_v // 2 else 0.95
            pts = [(R * math.sin(a0), zc0 + R * math.cos(a0)), (R * math.sin(a1), zc0 + R * math.cos(a1)), ((R + ext) * math.sin(a1), zc0 + (R + ext) * math.cos(a1)), ((R + ext) * math.sin(a0), zc0 + (R + ext) * math.cos(a0))]
            face_toward(mb, [(xv, p[0], p[1]) for p in pts], [uv("coping", 0.1 + 0.08 * i, 0.08), uv("coping", 0.17 + 0.08 * i, 0.08), uv("coping", 0.17 + 0.08 * i, 0.42), uv("coping", 0.1 + 0.08 * i, 0.42)], (sgn, 0, 0))
            face_toward(mb, [(xo, pts[3][0], pts[3][1]), (xo, pts[2][0], pts[2][1]), (xv, pts[2][0], pts[2][1]), (xv, pts[3][0], pts[3][1])], [uv("coping", 0.3, 0.5), uv("coping", 0.35, 0.5), uv("coping", 0.35, 0.52), uv("coping", 0.3, 0.52)], (0, 0, 1))
        for y in (-9.3, 9.3):  # pedestals at the parapet's ends
            xa, xb = sorted((sgn * 5.8, sgn * 7.2))
            plain_box(mb, xa, xb, y - 0.7, y + 0.7, -0.5, 3.55, "stone3", (0.1, 0.1, 0.25, 0.48), sides="FBLR")
            plain_box(mb, xa - 0.15, xb + 0.15, y - 0.85, y + 0.85, 3.55, 3.95, "coping", (0.2, 0.55, 0.45, 0.95), sides="FBLRTD")
    mb.boxes = [((0.0, 0.0, 0.15), (12.0, 20.0, 0.5)), ((-6.5, 0.0, 1.5), (1.0, 20.0, 3.0)), ((6.5, 0.0, 1.5), (1.0, 20.0, 3.0))]
    mb.shadow = True
    return [mb]


@piece("Waterfall_Rim", "water", batch=15)
def waterfall_rim(key, rng, pyr):
    """A waterfall over the island's edge: a rill from a cleft 4 behind the lip (from 6.6 up) down to it, a foam roll on
    the lip, the fall bowing out and dropping 44 to a spray of mist (no texture alpha in Roblox, so it ends in white
    puffs). Both faces drawn. Not solid. Origin: the lip's middle on the edge at the grass (y 201), front -y over the
    void; two go on the NE outcrop (its north face (140, 201, -145) yaw 180, its east face (160, 201, -123) yaw 90)."""
    mb = MeshB(key, role="water")
    rows, cols = 9, 5
    pts, uvs = [], []
    for i in range(rows):
        f = i / (rows - 1.0)
        z = -44.0 * f ** 1.15
        out = -0.55 - 3.6 * f ** 0.6
        w = 3.4 - 1.1 * f
        pts.append([(-w + 2 * w * j / (cols - 1), out - 0.25 * math.sin(math.pi * j / (cols - 1)), z) for j in range(cols)])
        uvs.append([(j / (cols - 1.0), 0.98 - 0.96 * f) for j in range(cols)])
    sheet(mb, pts, uvs, "waterfall")
    src_rows = [(4.0, 6.6, 1.5), (1.6, 3.2, 2.2), (-0.55, 0.0, 3.4)]  # (y, z, half width): the rill widening to the lip
    src = [[(-w + 2 * w * j / 4.0, y, z + 0.1 * math.sin(math.pi * j / 4.0)) for j in range(5)] for y, z, w in src_rows]
    sheet(mb, src, [[(j / 4.0, 0.99 - 0.02 * r) for j in range(5)] for r in range(3)], "waterfall")
    tube(mb, [(-3.5, -0.6, 0.15), (3.5, -0.6, 0.15)], [0.35, 0.35], n=5, cell="waterfall", t_range=(0.95, 0.99), up=(0, 0, 1))
    for x, s_ in ((-1.6, 1.0), (0.6, 1.25), (2.0, 0.9)):
        orb(mb, (x, -4.6, -44.5), 2.2 * s_, "waterfall", s=0.5, t=(0.02, 0.1), freq=1, squash=(1.0, 0.8, 0.7))
    mb.shadow = False
    return [mb]


# Nature and the island (batch 16).


@piece("Tree_Small_Green", "tree_small", batch=16, front="any")
def tree_small_green(key, rng, pyr):
    """The smaller tree in summer, Tree_Large_Green's family: Tree_Small_Yellow's build (its own layout) with green
    clusters, two amber accents up top and the core painted as shaded leaves; the trunk on sheet 1's bark, the canopy
    (Tree_Small_Green_CanopyLow, HubFx drops leaves from it) on sheet 2."""
    trunk = MeshB(key)
    canopy = MeshB(key + "_CanopyLow", role="canopy")
    trunk_with_limbs(trunk, pyr, 8.2, 1.45, SMALL_LIMBS, scale=0.72)
    puffs = tiered_puffs(pyr, SMALL_TIERS)
    order = sorted(range(len(puffs)), key=lambda i: -(puffs[i].c.z + 0.4 * puffs[i].c.x))
    for i in (order[1], order[5]):
        puffs[i].cell = "leaf_amber"
    core = Puff((0, 0, 10.0), 4.2, 3.6, 2.6, 1.0, core=True)
    trunk.boxes = [((0, 0, 3.6), (2.0, 2.0, 7.2))]
    cluster_canopy(canopy, pyr, puffs, core, "leaf_green", core_band=(0.3, 0.55))
    return [trunk, canopy]


@piece("Tree_Far_Green", "tree_far", batch=16, front="any")
def tree_far_green(key, rng, pyr):
    """Tree_Far's 344-triangle stand-in for trees past about 120 studs, in the green family, one mesh on sheet 3 (its
    own bark and leaf cells); no _CanopyLow, so HubFx never drops leaves from it."""
    mb = MeshB(key)
    tube(mb, [(0, 0, -0.2), (0.2, 0.1, 4.5), (0.1, 0.0, 9.5)], [1.6, 1.0, 0.7], n=6, cell="bark3")
    lobes = []
    for n_tier, (z, ring, r, count) in enumerate([(11.0, 5.6, 3.8, 5), (14.4, 4.6, 3.9, 4), (17.4, 1.0, 3.4, 1)]):
        for k in range(count):
            a = (k + 0.5 * n_tier) * math.tau / count + 0.3
            lobes.append(((math.cos(a) * ring, math.sin(a) * ring, z), r))
    lobed_canopy(mb, pyr, (0.0, 0.0, 14.0), lobes, freq=4, cell="leaf_green3", min_z=8.0, local_w=0.25)
    mb.shadow = False
    return [mb]


@piece("Bush_Green", "prop", batch=16, front="any")
def bush_green(key, rng, pyr):
    """Bush_Round's build in summer green (sheet 2's leaf_green): three overlapping clusters, 3.4 across, 2.3 tall."""
    mb = MeshB(key)
    puffs = [
        Puff((0.75, 0.25, 1.05), 1.15, 1.05, 1.0, pyr.uniform(0, 6.3)),
        Puff((-0.7, 0.35, 1.0), 1.1, 1.0, 1.0, pyr.uniform(0, 6.3)),
        Puff((0.05, -0.55, 1.15), 1.2, 1.1, 1.05, pyr.uniform(0, 6.3)),
    ]
    core = Puff((0.0, 0.05, 1.3), 1.0, 0.9, 0.9, 1.0, core=True)
    cluster_canopy(mb, pyr, puffs, core, "leaf_green", freq=2, lean=0.2)
    mb.boxes = [((0.0, 0.0, 1.0), (2.8, 2.6, 2.0))]
    return [mb]


@piece("Hedge_Green_6", "prop", batch=16)
def hedge_green_6(key, rng, pyr):
    """Hedge_Block's clipped hedge (6 long, 2 deep, 2.6 tall; steps by 6) in summer green (sheet 2)."""
    mb = MeshB(key)
    start = len(mb.f)
    bv, bf = geodesic(4)
    hx_, hy_, hz_ = 3.0, 1.0, 1.3
    ph = [pyr.uniform(0.0, 6.3) for _ in range(3)]
    pts = []
    for d in bv:
        q = [math.copysign(abs(c) ** 0.32, c) for c in (d.x, d.y, d.z)]
        p = Vector((q[0] * hx_, q[1] * hy_, q[2] * hz_))
        lump = 0.05 * math.sin(2.1 * p.x + ph[0]) * math.cos(2.7 * p.y + ph[1]) + 0.035 * math.sin(3.3 * p.z + 1.7 * p.x + ph[2])
        pts.append(Vector((p.x * (1.0 + lump * 0.4), p.y * (1.0 + lump), p.z * (1.0 + lump) + hz_)))
    ids = [mb.vert(p) for p in pts]
    for tri in bf:
        if all(pts[q].z < 0.06 for q in tri):
            continue
        mb.face([ids[q] for q in tri], [uv("leaf_green", 0.04 + 0.92 * (pts[q].x + hx_) / (2 * hx_), 0.04 + 0.9 * min(max(pts[q].z / (2 * hz_), 0.0), 1.0)) for q in tri])
    fix_winding(mb, start, (0.0, 0.0, hz_))
    mb.boxes = [((0.0, 0.0, 1.25), (6.0, 2.0, 2.5))]
    return [mb]


@piece("Outcrop_Rock_NE", "landmark", batch=16)
def outcrop_rock_ne(key, rng, pyr):
    """The north-east outcrop (x 120..160, z -145..-101, the greybox's solid 7-tall mass): a displaced box of rock whose
    top rolls 0.3 to 4.9 over the box everywhere (no invisible floor above bare rock), its west face tucked up to 1 inside
    the box against the yard's fence, its south face within 0.4 of the box's (it meets the river's kerb), its north and
    east faces bulging up to 4 out over the edge with ledges and a flared foot, in the island rim's strata; sixteen
    boulders on its top, astride its edges and along its feet break the outline. Box: the greybox outcrop. Origin
    (140, 201, -123)."""
    mb = MeshB(key)
    X0, X1, Y0, Y1, H = -20.0, 20.0, -22.0, 22.0, 7.0
    ph = [pyr.uniform(0.0, 6.3) for _ in range(6)]

    def n2(x, y, z=0.0):
        v = 0.5 + 0.3 * math.sin(0.31 * x + ph[0]) * math.cos(0.27 * y + ph[1]) + 0.2 * math.sin(0.53 * (x + y) + 0.9 * z + ph[2])
        return min(max(v, 0.0), 1.0)

    def bump(x, y):
        """Mounds over the top, 0..1: four broad ones and a finer ripple."""
        v = 0.0
        for cx, cy, r, h in ((-8.0, -10.0, 12.0, 1.0), (8.0, 6.0, 13.0, 0.9), (-10.0, 13.0, 9.0, 0.7), (12.0, -14.0, 8.0, 0.6)):
            v = max(v, h * math.exp(-((x - cx) ** 2 + (y - cy) ** 2) / (r * r)))
        return min(1.0, 0.75 * v + 0.25 * n2(x * 1.7, y * 1.7, 5.0))

    def P(x, y, z):
        """The displaced point for a point on the box's surface (same input, same output, so faces meet): ledges by
        stratum, the foot flared out, the top rolling 0.3 to 3.5 over the box."""
        ox, oy, oz = x, y, z
        band = 0.45 * (int(z / 1.4) % 2)
        flare = 1.4 * (1.0 - z / H) ** 2
        if abs(x - X0) < 1e-6:
            ox = X0 + 1.0 * n2(y, z, 1.0)  # west: up to 1 inside, against the yard's fence
        if abs(x - X1) < 1e-6:
            ox = X1 + 0.4 + 2.4 * n2(y * 0.8, z, 2.0) + band + flare
        if abs(y - Y0) < 1e-6:
            oy = Y0 - (-0.4 + 1.4 * n2(x * 0.8, z, 3.0) * (1.0 if x > -8.0 else 0.6))  # south: 0.4 inside to 1.0 out (the kerb)
        if abs(y - Y1) < 1e-6:
            oy = Y1 + 0.4 + 2.4 * n2(x * 0.8, z, 4.0) + band + flare
        if abs(z - H) < 1e-6:
            oz = H + 0.3 + 4.6 * bump(x, y)
        if z < 1e-6:
            oz = -0.4
        return (ox, oy, oz)

    xs, ys, zs = split(X0, X1, 5.0), split(Y0, Y1, 5.0), [0.0, 1.4, 2.8, 4.2, 5.6, H]

    def top_uv(x, y):  # one window of the rock cell over the whole top, so no tile seams
        return uv("rock", 0.04 + 0.92 * (x - X0) / (X1 - X0), 0.3 + 0.65 * (y - Y0) / (Y1 - Y0))

    def side_uv(u, z):  # the cliff cell's strata (it wraps in s), one cell along each face, t by height
        return uv("cliff", u, 0.3 + 0.4 * z / H)

    for i in range(len(xs) - 1):
        for j in range(len(ys) - 1):
            pts = [(xs[i], ys[j], H), (xs[i + 1], ys[j], H), (xs[i + 1], ys[j + 1], H), (xs[i], ys[j + 1], H)]
            face_toward(mb, [P(*p) for p in pts], [top_uv(p[0], p[1]) for p in pts], (0, 0, 1))
    for k in range(len(zs) - 1):
        za, zb = zs[k], zs[k + 1]
        for i in range(len(xs) - 1):
            ua, ub = (xs[i] - X0) / (X1 - X0), (xs[i + 1] - X0) / (X1 - X0)
            for y, want in ((Y0, (0, -1, 0)), (Y1, (0, 1, 0))):
                pts = [(xs[i], y, za), (xs[i + 1], y, za), (xs[i + 1], y, zb), (xs[i], y, zb)]
                face_toward(mb, [P(*p) for p in pts], [side_uv(ua, za), side_uv(ub, za), side_uv(ub, zb), side_uv(ua, zb)], want)
        for j in range(len(ys) - 1):
            ua, ub = (ys[j] - Y0) / (Y1 - Y0), (ys[j + 1] - Y0) / (Y1 - Y0)
            for x, want in ((X0, (-1, 0, 0)), (X1, (1, 0, 0))):
                pts = [(x, ys[j], za), (x, ys[j + 1], za), (x, ys[j + 1], zb), (x, ys[j], zb)]
                face_toward(mb, [P(*p) for p in pts], [side_uv(ua, za), side_uv(ub, za), side_uv(ub, zb), side_uv(ua, zb)], want)
    boulders = [  # (x, y, size x, y, z, base): on the top, astride its north and east edges, and along the faces' feet
        (-8.0, -10.0, 6.5, 5.0, 3.0, H + 3.8), (8.0, 6.0, 7.5, 6.0, 3.4, H + 3.6), (-11.0, 13.0, 5.5, 4.5, 2.6, H + 2.6),
        (-1.0, -1.0, 9.0, 8.0, 4.5, H + 2.4), (12.0, 15.0, 8.0, 7.0, 4.0, H + 1.6), (-15.0, -1.0, 7.0, 8.0, 4.0, H + 1.4), (6.0, -16.0, 7.0, 6.0, 3.5, H + 1.6),
        (-13.0, 22.0, 7.0, 6.0, 6.0, 4.5), (2.0, 23.0, 8.0, 6.5, 6.5, 4.0), (20.5, 8.0, 6.5, 7.5, 6.0, 4.5), (21.0, -9.0, 6.0, 7.0, 5.5, 4.0),
        (19.5, 21.5, 8.0, 7.0, 7.5, 0.0), (19.5, -21.0, 6.5, 5.5, 5.0, 0.0), (-4.0, 25.0, 7.0, 5.0, 4.5, 0.0), (23.5, 0.0, 5.0, 7.0, 4.0, 0.0),
        (11.0, -23.5, 5.5, 3.6, 2.6, 0.0),
    ]
    for (x, y, sx, sy, sz, zb) in boulders:
        rock(mb, pyr, (sx, sy, sz), freq=2, offset=(x, y, zb))
    mb.boxes = [((0.0, 0.0, 3.5), (40.0, 44.0, 7.0))]
    mb.shadow = True
    return [mb]


@piece("Island_Underside", "island", batch=16, front="any")
def island_underside(key, rng, pyr):
    """The whole 320 x 290 island's underside as one rocky mass hanging 60 below the grass (the greybox's five stepped
    layers, 316 x 286 at the top to a tip at about 141): rounded-rectangle rings tucked just inside the rim, lumpy
    ledges at each stratum, the cliff cell's strata from earth at the top to dark rock at the tip. Not solid, no
    shadow. Origin (0, 201, 0)."""
    mb = MeshB(key)
    rings = [(158.5, 143.5, -1.0, 4.0), (157.5, 142.5, -6.0, 3.6), (155.0, 140.0, -11.0, 3.2), (149.0, 134.0, -16.0, 3.0), (138.0, 123.0, -22.0, 2.7),
             (120.0, 106.0, -28.0, 2.5), (98.0, 86.0, -35.0, 2.3), (74.0, 64.0, -42.0, 2.2), (50.0, 42.0, -48.0, 2.1), (28.0, 24.0, -54.0, 2.0), (12.0, 10.0, -58.0, 2.0)]
    N, k_cells = 56, 8
    ph = [pyr.uniform(0.0, 6.3) for _ in range(4)]
    ids = []
    for r, (a, b, z, p) in enumerate(rings):
        row = []
        for j in range(N):
            th = math.tau * j / N
            c, s = math.cos(th), math.sin(th)
            x = a * math.copysign(abs(c) ** (2.0 / p), c)
            y = b * math.copysign(abs(s) ** (2.0 / p), s)
            lump = 1.0 + (0.0 if r == 0 else 0.045 * math.sin(3 * th + ph[0] + r) + 0.03 * math.sin(7 * th + ph[1] - 0.6 * r))
            row.append((x * lump, y * lump, z + (0.0 if r == 0 else 1.2 * math.sin(5 * th + ph[2] + r))))
        ids.append(row)
    tip = (0.0, 0.0, -61.0)
    for r in range(len(rings) - 1):
        t0, t1 = 1.0 + rings[r][2] / 62.0, 1.0 + rings[r + 1][2] / 62.0
        for j in range(N):
            j2 = (j + 1) % N
            s0 = (j % (N // k_cells)) / (N // k_cells)
            s1 = s0 + 1.0 / (N // k_cells)
            face_toward(mb, [ids[r][j], ids[r][j2], ids[r + 1][j2], ids[r + 1][j]], [uv("cliff", s0, t0), uv("cliff", s1, t0), uv("cliff", s1, t1), uv("cliff", s0, t1)],
                        (math.cos(math.tau * (j + 0.5) / N), math.sin(math.tau * (j + 0.5) / N), -0.3))
    for j in range(N):
        j2 = (j + 1) % N
        s0 = (j % (N // k_cells)) / (N // k_cells)
        face_toward(mb, [ids[-1][j], ids[-1][j2], tip], [uv("cliff", s0, 0.07), uv("cliff", s0 + 1.0 / (N // k_cells), 0.07), uv("cliff", s0, 0.02)], (0, 0, -1))
    mb.shadow = False
    return [mb]


RIM_PROFILE = [(0.02, 0.0), (-0.6, 0.55), (-1.6, 0.35), (-3.2, 0.95), (-5.5, 1.6), (-8.0, 1.1), (-10.5, 0.6), (-13.0, -0.8), (-15.0, -4.5)]


def rim_noise(u, U, row):
    """Out-of-face wobble along a rim run of length U at parameter u; the same at both ends of every run, so runs and
    corners meet."""
    f = u / U
    return 0.35 * math.sin(math.tau * 3 * f + row) + 0.2 * math.sin(math.tau * 7 * f + 2 * row)


def rim_mesh(mb, path, U):
    """The island's rim along a path [(x, y, nx, ny, u)] (points on the edge line, the outward normal, arclength):
    an earthy, layered face from the grass's edge (flush with GrassTop, so its green meets the earth with no lip of
    another green) down 15, bulging out and tucking under, cliff strata by depth."""
    rows = len(RIM_PROFILE)
    grid = []
    for (x, y, nx, ny, u) in path:
        col = []
        for r, (z, out) in enumerate(RIM_PROFILE):
            o = out + (rim_noise(u, U, r) if 0 < r < rows - 1 else 0.0)
            col.append((x + nx * o, y + ny * o, z))
        grid.append(col)
    for i in range(len(path) - 1):
        ua, ub = path[i][4], path[i + 1][4]
        sa = (ua / 30.0) % 1.0
        sb = sa + (ub - ua) / 30.0
        if sb > 1.0 + 1e-6:
            sa, sb = 0.0, (ub - ua) / 30.0
        nx, ny = (path[i][2] + path[i + 1][2]) / 2, (path[i][3] + path[i + 1][3]) / 2
        for r in range(rows - 1):
            ta, tb = 1.0 + RIM_PROFILE[r][0] / 18.0, 1.0 + RIM_PROFILE[r + 1][0] / 18.0
            face_toward(mb, [grid[i][r], grid[i + 1][r], grid[i + 1][r + 1], grid[i][r + 1]], [uv("cliff", sa, min(ta, 0.99)), uv("cliff", sb, min(ta, 0.99)), uv("cliff", sb, tb), uv("cliff", sa, tb)], (nx, ny, -0.2 if r >= rows - 2 else 0.0))


def straight_rim(L, step=3.0):
    """A straight run along x from -L/2 to L/2, the void at -y."""
    return [(x, 0.0, 0.0, -1.0, x + L / 2.0) for x in split(-L / 2.0, L / 2.0, step)]


@piece("Cliff_Rim_60", "cliff", batch=16)
def cliff_rim_60(key, rng, pyr):
    """The island's rim, 60 along the edge: earth and rock strata from the grass's edge down 15, bulging up to 2 out
    and tucking under onto the underside. Ends match every rim piece's, so runs and corners meet. Not solid. Origin on
    the edge line at the grass (y 201), front -y over the void."""
    mb = MeshB(key)
    rim_mesh(mb, straight_rim(60.0), 60.0)
    mb.shadow = False
    return [mb]


@piece("Cliff_Rim_30", "cliff", batch=16)
def cliff_rim_30(key, rng, pyr):
    """The rim, 30 along the edge (closes the 270-long west and east runs: 4 x 60 + 30)."""
    mb = MeshB(key)
    rim_mesh(mb, straight_rim(30.0), 30.0)
    mb.shadow = False
    return [mb]


@piece("Cliff_Rim_Corner", "cliff", batch=16)
def cliff_rim_corner(key, rng, pyr):
    """The rim round a corner of the island: 10 along one edge (x -10..0, the void at -y), a quarter round of radius 3,
    10 along the other (y 0..10, the void at +x). Origin: the corner (yaw 0 is the south-east corner: front south, right
    east; 90 north-east, 180 north-west, 270 south-west)."""
    mb = MeshB(key)
    rc = 3.0
    path, u = [], 0.0
    for x in (-10.0, -7.0, -4.5, -rc):
        path.append([x, 0.0, 0.0, -1.0])
    for k in range(1, 4):
        a = -math.pi / 2 + (math.pi / 2) * k / 4
        path.append([-rc + rc * math.cos(a), rc + rc * math.sin(a), math.cos(a), math.sin(a)])
    for y in (rc, 4.5, 7.0, 10.0):
        path.append([0.0, y, 1.0, 0.0])
    out = []
    for i, p in enumerate(path):
        if i:
            u += math.hypot(p[0] - path[i - 1][0], p[1] - path[i - 1][1])
        out.append((p[0], p[1], p[2], p[3], u))
    rim_mesh(mb, out, u)
    mb.shadow = False
    return [mb]


# ─── Town kit, run 2 (batches 17 to 19): the five rooms ─────────────────────
# 17 the shared room kit (the plank floor, the Vault's ceiling well, a trestle table, a chair, a stool, a barrel on its
# cradle, four original paintings, a woven rug, the Classes hall's runner); 18 the Shop's and the Vault's pieces; 19 the
# Locker's and the Library's. The walls' inner faces are the run-1 wall modules' own (every ground module is finished on
# both faces), so no piece here lines a wall. A piece that replaces a greybox solid (counter, desk, shelf run, table,
# wardrobe, dressing panel, plinth) carries that solid's exact box; chairs and stools carry none; rugs lie flat.


def planks_down(mb, x0, x1, y0, y1, z=0.0):
    """Ceiling boards over x0..x1, y0..y1 facing down, cut on the 8-stud grid Ceiling_Panel_8x16 uses: each piece maps
    its window of the planks cell by position (s toward -x, as on the panel), so boards run on across a seam."""
    xs, ys = grid_breaks(x0, x1, 8.0), grid_breaks(y0, y1, 8.0)
    for xa, xb in zip(xs[:-1], xs[1:]):
        kx = 8.0 * math.floor((xa + 1e-6) / 8.0)
        for ya, yb in zip(ys[:-1], ys[1:]):
            ky = 8.0 * math.floor((ya + 1e-6) / 8.0)
            quad(mb, (xb, ya, z), (xa, ya, z), (xa, yb, z), (xb, yb, z), "planks", (kx + 8.0 - xb) / 8.0, (ya - ky) / 8.0, (kx + 8.0 - xa) / 8.0, (yb - ky) / 8.0)


def band4(mb, a, z0, z1, cell, st, flat=True, b=None):
    """The four sides of a block a (x) by b (y) half-widths from z0 to z1, each facing out, each mapped to st."""
    b = a if b is None else b
    s0, t0, s1, t1 = st
    q = quad_flat if flat else quad
    q(mb, (-a, -b, z0), (a, -b, z0), (a, -b, z1), (-a, -b, z1), cell, s0, t0, s1, t1)
    q(mb, (a, -b, z0), (a, b, z0), (a, b, z1), (a, -b, z1), cell, s0, t0, s1, t1)
    q(mb, (a, b, z0), (-a, b, z0), (-a, b, z1), (a, b, z1), cell, s0, t0, s1, t1)
    q(mb, (-a, b, z0), (-a, -b, z0), (-a, -b, z1), (-a, b, z1), cell, s0, t0, s1, t1)


def chamfer4(mb, a0, z0, a1, z1, cell, st):
    """A sloped ring between a square of half-width a0 at z0 and one of a1 at z1 (a moulding or a plinth's weathering)."""
    s0, t0, s1, t1 = st
    up = 1.0 if z1 > z0 else -1.0
    for dx, dy in ((0, -1), (1, 0), (0, 1), (-1, 0)):
        tx, ty = -dy, dx  # along the side
        pts = [(dx * a0 - tx * a0, dy * a0 - ty * a0, z0), (dx * a0 + tx * a0, dy * a0 + ty * a0, z0),
               (dx * a1 + tx * a1, dy * a1 + ty * a1, z1), (dx * a1 - tx * a1, dy * a1 - ty * a1, z1)]
        face_toward(mb, pts, [uv(cell, s0, t0), uv(cell, s1, t0), uv(cell, s1, t1), uv(cell, s0, t1)], (dx, dy, 0.6 * up if a1 < a0 else -0.6 * up))


def cyl(mb, r, length, n, cell, t=(0.1, 0.9), m=None, caps=True):
    """A closed cylinder along z from 0 to length (a roll, a bolt of cloth, a coin), then moved by the matrix m."""
    s0 = len(mb.v)
    prof = [(0.0, 0.0), (r, 0.0), (r, length), (0.0, length)] if caps else [(r, 0.0), (r, length)]
    ts = [t[0], t[0], t[1], t[1]] if caps else [t[0], t[1]]
    lathe(mb, prof, n=n, cell=cell, t=ts)
    if m is not None:
        xform(mb, s0, m)


@piece("Floor_Planks_8x16", "room", batch=17)
def floor_planks_8x16(key, rng, pyr):
    """Plank flooring, 8 x 16 (x by z when placed with yaw 0), for the four wood rooms: boards one stud wide running
    along x, two windows of the planks cell (the second turned over, so the joints do not repeat every 8). Its top is
    0.03 over its origin, as Floor_Slate_8x16's, above the greybox Floor (make that part invisible; it stays the
    collision and keeps Wood footsteps). Turn alternate tiles half round."""
    mb = MeshB(key)
    z = 0.03
    quad(mb, (-4.0, -8.0, z), (4.0, -8.0, z), (4.0, 0.0, z), (-4.0, 0.0, z), "planks", 0.0, 0.0, 1.0, 1.0)
    quad(mb, (-4.0, 0.0, z), (4.0, 0.0, z), (4.0, 8.0, z), (-4.0, 8.0, z), "planks", 1.0, 1.0, 0.0, 0.0)
    mb.shadow = False
    return [mb]


@piece("Ceiling_Oculus_16", "room", batch=17)
def ceiling_oculus_16(key, rng, pyr):
    """Two Ceiling_Panel_8x16s' worth (16 x 16) with a 5.2-stud square well round the Vault's kept Beam: the same boards
    and joists, the middle joist trimmed by two headers and a short trimmer, the well lined with boards. The well's
    middle is 1 stud right of the piece's (+x), where the Beam (2 x 2) rises. Origin on the boards' underside at the
    piece's middle: in the Vault place it at (85, 221.5, 79), yaw 0, in place of panels 81 and 89 of the middle row.
    While you are inside, the roof fades, so the well opens to the sky (and the big-roll Beam rises through it).
    T64: every timber is a hard_member, so it shades square in Roblox. Where one butts another, its sides run on to the
    other's inset side face (the middle joist's halves and the trimmer meet the headers); the headers pass through the
    joists either side, their sides flush with the joists' outer faces and their top and bottom stopping at the joists'
    inner faces, so no two faces lie on each other. The well's lining reaches WELD_GAP below the boards (no slit) and
    its x sides run WELD_GAP past the corners, so the four lining boards share no corner."""
    mb = MeshB(key)
    g = WELD_GAP  # the boards stop this short of the trimmer's and the joist's faces, so Roblox cannot weld them together
    hx0, hx1, hy0, hy1 = -1.6 + g, 3.6 - g, -2.6, 2.6
    planks_down(mb, -8.0, hx0, -8.0, 8.0)
    planks_down(mb, hx1, 8.0, -8.0, 8.0)
    planks_down(mb, hx0, hx1, -8.0, hy0)
    planks_down(mb, hx0, hx1, hy1, 8.0)
    timber = dict(up=(0, 0, 1), cell="timber2", studs_per_cell=T2)
    for x in (-8.0, -4.0, 4.0, 8.0):
        hard_member(mb, pyr, (x, -8.0, -0.45), (x, 8.0, -0.45), 0.8, 0.9, u0=0.2, **timber)
    for ya, yb, ends in ((-8.0, -3.4, (0.0, g)), (3.4, 8.0, (g, 0.0))):
        hard_member(mb, pyr, (0.0, ya, -0.45), (0.0, yb, -0.45), 0.8, 0.9, u0=0.35, side_ends=ends, **timber)
    for y in (-3.0, 3.0):
        hard_member(mb, pyr, (-4.4, y, -0.45), (4.4, y, -0.45), 0.8, 0.9, u0=0.5, side_ends=(-g, -g), flat_ends=(-0.8, -0.8), **timber)
    hard_member(mb, pyr, (-2.0, -2.6, -0.45), (-2.0, 2.6, -0.45), 0.8, 0.9, u0=0.6, side_ends=(g, g), **timber)
    for pts, want in ((((hx0, hy0 - g, -g), (hx0, hy1 + g, -g), (hx0, hy1 + g, 1.0), (hx0, hy0 - g, 1.0)), (1, 0, 0)),
                      (((hx1, hy0 - g, -g), (hx1, hy1 + g, -g), (hx1, hy1 + g, 1.0), (hx1, hy0 - g, 1.0)), (-1, 0, 0)),
                      (((hx0, hy0, -g), (hx1, hy0, -g), (hx1, hy0, 1.0), (hx0, hy0, 1.0)), (0, 1, 0)),
                      (((hx0, hy1, -g), (hx1, hy1, -g), (hx1, hy1, 1.0), (hx0, hy1, 1.0)), (0, -1, 0))):
        face_toward(mb, pts, [uv("planks", 0.1, 0.2), uv("planks", 0.75, 0.2), uv("planks", 0.75, 0.32), uv("planks", 0.1, 0.32)], want)
    mb.shadow = True
    return [mb]


@piece("Table_Trestle_5x3", "furniture", batch=17)
def table_trestle_5x3(key, rng, pyr):
    """A plank table on two trestles, 5 long, 3 deep, 3 tall (the greybox's display and reading tables): a thick board
    top, splayed legs on cleats and feet, a stretcher. Its box is the greybox table's exactly (5 x 3 x 3)."""
    mb = MeshB(key)
    L, W, top, th = 2.5, 1.5, 3.0, 0.32
    z0 = top - th
    quad_flat(mb, (-L, -W, top), (L, -W, top), (L, W, top), (-L, W, top), "planks", 0.05, 0.2, 0.05 + 5.0 / 8.0, 0.2 + 3.0 / 8.0)
    quad(mb, (-L, -W, z0), (L, -W, z0), (L, -W, top), (-L, -W, top), "planks", 0.05, 0.6, 0.67, 0.64)
    quad(mb, (L, W, z0), (-L, W, z0), (-L, W, top), (L, W, top), "planks", 0.05, 0.66, 0.67, 0.7)
    quad(mb, (L, -W, z0), (L, W, z0), (L, W, top), (L, -W, top), "endgrain2", 0.1, 0.4, 0.9, 0.6)
    quad(mb, (-L, W, z0), (-L, -W, z0), (-L, -W, top), (-L, W, top), "endgrain2", 0.1, 0.4, 0.9, 0.6)
    quad(mb, (-L, W, z0), (L, W, z0), (L, -W, z0), (-L, -W, z0), "planks", 0.1, 0.1, 0.7, 0.4)
    for x in (-1.85, 1.85):
        for y0_, y1_ in ((-1.15, -0.3), (1.15, 0.3)):
            beam(mb, pyr, (x, y0_, 0.1), (x, y1_, z0 - 0.25), 0.3, 0.3, up=(1, 0, 0), bevel=0.0, cell="timber2", studs_per_cell=T2)
        beam(mb, pyr, (x, -1.3, z0 - 0.15), (x, 1.3, z0 - 0.15), 0.42, 0.3, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(True, True), cap_cell="endgrain2")
        beam(mb, pyr, (x, -1.4, 0.15), (x, 1.4, 0.15), 0.42, 0.3, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(True, True), cap_cell="endgrain2")
    beam(mb, pyr, (-1.85, 0.0, 0.95), (1.85, 0.0, 0.95), 0.26, 0.3, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2)
    mb.boxes = [((0.0, 0.0, 1.5), (5.0, 3.0, 3.0))]
    return [mb]


@piece("Chair_Wood", "prop", batch=17)
def chair_wood(key, rng, pyr):
    """A plain timber chair (seat 1.6 high, back 3.6): a plank seat, four legs, side stretchers, two back rails. Front
    -y (the way a sitter faces). Decoration only: no collision box and no Seat."""
    mb = MeshB(key)
    a, b, zs = 0.75, 0.7, 1.6
    quad_flat(mb, (-a, -b, zs), (a, -b, zs), (a, b, zs), (-a, b, zs), "planks", 0.2, 0.2, 0.39, 0.38)
    band4(mb, a, zs - 0.16, zs, "planks", (0.2, 0.5, 0.39, 0.52), flat=False, b=b)
    for x in (-0.6, 0.6):
        beam(mb, pyr, (x, -0.56, 0.0), (x, -0.56, zs - 0.16), 0.2, 0.2, up=(0, 1, 0), bevel=0.0, cell="timber2", studs_per_cell=T2)
        beam(mb, pyr, (x, 0.56, 0.0), (x, 0.7, 3.6), 0.2, 0.22, up=(0, 1, 0), bevel=0.0, cell="timber2", studs_per_cell=T2, caps=(False, True), cap_cell="endgrain2")
        beam(mb, pyr, (x, -0.56, 0.45), (x, 0.56, 0.45), 0.12, 0.16, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2)
    for z in (2.45, 3.3):
        y = 0.56 + 0.14 * (z - zs) / (3.6 - zs)
        beam(mb, pyr, (-0.6, y, z), (0.6, y, z), 0.12, 0.34, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2)
    mb.shadow = False
    return [mb]


@piece("Stool_Wood", "prop", batch=17, front="any")
def stool_wood(key, rng, pyr):
    """A round three-legged stool, 1.8 high. Decoration only: no collision box and no Seat."""
    mb = MeshB(key)
    lathe(mb, [(0.0, 1.55), (0.7, 1.55), (0.72, 1.7), (0.62, 1.8), (0.0, 1.8)], n=8, cell="timber2", t=[tr(2), tr(4), tr(20), tr(24), tr(22)])
    for k in range(3):
        a = math.tau * k / 3 + 0.4
        c, s = math.cos(a), math.sin(a)
        beam(mb, pyr, (0.42 * c, 0.42 * s, 1.56), (0.66 * c, 0.66 * s, 0.0), 0.17, 0.17, up=(0, 0, 1), bevel=0.0, cell="timber2", studs_per_cell=T2)
    mb.shadow = False
    return [mb]


@piece("Barrel_Cradle", "furniture", batch=17)
def barrel_cradle(key, rng, pyr):
    """A barrel on its side on a timber cradle (the barrel's staves, hoops and heads, 2.8 long), with a brass tap at its
    +x head. 3 long, 2.5 deep, 2.6 high; one box."""
    mb = MeshB(key)
    s0 = len(mb.v)
    n = 10
    zs = [0.0, 0.7, 1.4, 2.1, 2.8]
    rs = [0.98, 1.1, 1.15, 1.1, 0.98]
    rings = [[mb.vert((math.cos(math.tau * (k + 0.5) / n) * r, math.sin(math.tau * (k + 0.5) / n) * r, z)) for k in range(n)] for r, z in zip(rs, zs)]
    for k in range(n):
        k2 = (k + 1) % n
        u0 = (k * 0.137) % 0.5
        for i in range(len(zs) - 1):
            ua, ub = u0 + 0.12 * i, u0 + 0.12 * (i + 1)
            mb.face((rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]), (uv("timber", ua, tr(2)), uv("timber", ua, tr(22)), uv("timber", ub, tr(22)), uv("timber", ub, tr(2))))
    for z0, z1, r in ((0.3, 0.52, 1.09), (2.28, 2.5, 1.09)):
        lathe(mb, [(r, z0), (r + 0.01, z1)], n=n, cell="iron", t=[0.2, 0.6], phase=math.pi / n)
    lathe(mb, [(0.98, 2.8), (0.92, 2.72), (0.0, 2.72)], n=n, cell="endgrain", t=[0.5, 0.5, 0.5], phase=math.pi / n, uvmode=("planar", 0.95))
    lathe(mb, [(0.0, 0.08), (0.92, 0.08), (0.98, 0.0)], n=n, cell="endgrain", t=[0.5, 0.5, 0.5], phase=math.pi / n, uvmode=("planar", 0.95))
    xform(mb, s0, Matrix.Translation((-1.4, 0.0, 1.47)) @ Matrix.Rotation(math.radians(90.0), 4, "Y"))
    tube(mb, [(1.38, 0.0, 0.95), (1.72, 0.0, 0.95), (1.8, 0.0, 0.78)], [0.08, 0.07, 0.06], n=5, cell="gold_edge", t_range=(0.4, 0.9), cap_end=True)
    beam(mb, pyr, (1.62, 0.0, 1.0), (1.62, 0.0, 1.25), 0.06, 0.18, up=(0, 1, 0), bevel=0.0, cell="gold_edge", u0=0.6, studs_per_cell=2.0)
    arc = [(y, 1.47 - math.sqrt(max(1.19 ** 2 - y * y, 0.0))) for y in (1.0, 0.6, 0.0, -0.6, -1.0)]
    outline = [(-1.25, 0.0), (1.25, 0.0), (1.25, 0.88)] + arc + [(-1.25, 0.88)]
    for x in (-0.85, 0.85):
        s1 = len(mb.v)
        extrude(mb, outline, -0.2, 0.2, "timber", lambda a, b: (0.3 + 0.15 * a, tr(4 + 16 * b)), rim_cell="timber", rim_t=(tr(32), tr(52)), support=False)
        xform(mb, s1, Matrix.Translation((x, 0.0, 0.0)) @ Matrix.Rotation(math.radians(90.0), 4, "Z"))
    for y in (-0.95, 0.95):
        beam(mb, pyr, (-1.3, y, 0.12), (1.3, y, 0.12), 0.3, 0.24, up=(0, 0, 1), bevel=0.0, cell="timber", caps=(True, True))
    mb.boxes = [((0.0, 0.0, 1.3), (3.0, 2.5, 2.6))]
    return [mb]


def painting(key, pyr, cell, W, H, frame="timber3", fw=0.34, depth=0.24):
    """A framed painting on a wall: a bevelled moulding fw wide and depth deep round a canvas set back in it. Origin on
    the wall at the painting's middle, front -y."""
    mb = MeshB(key)
    hw, hh = W / 2.0, H / 2.0
    yc = -depth / 2.0
    cap = {"timber3": "endgrain3"}.get(frame, frame)
    for z in (-hh + fw / 2.0, hh - fw / 2.0):
        beam(mb, pyr, (-hw, yc, z), (hw, yc, z), fw, depth, up=(0, -1, 0), bevel=0.06, cell=frame, studs_per_cell=T2, support=False, caps=(True, True), cap_cell=cap)
    for x in (-hw + fw / 2.0, hw - fw / 2.0):
        beam(mb, pyr, (x, yc, -hh + fw), (x, yc, hh - fw), fw, depth, up=(0, -1, 0), bevel=0.06, cell=frame, studs_per_cell=T2, support=False)
    iw, ih = hw - fw * 0.9, hh - fw * 0.9
    quad_flat(mb, (-iw, -depth * 0.35, -ih), (iw, -depth * 0.35, -ih), (iw, -depth * 0.35, ih), (-iw, -depth * 0.35, ih), cell, 0.0, 0.0, 1.0, 1.0, inset_by=0.04)
    mb.shadow = False
    return [mb]


@piece("Painting_Hills", "prop", batch=17)
def painting_hills(key, rng, pyr):
    """An original landscape, 4.8 x 3.7 in a dark timber frame: green hills, a winding river, a windmill."""
    return painting(key, pyr, "painting_hills", 4.8, 3.7)


@piece("Painting_Peaks", "prop", batch=17)
def painting_peaks(key, rng, pyr):
    """An original landscape, 4.8 x 3.7 in a dark timber frame: snowy peaks over a still lake with a pine shore."""
    return painting(key, pyr, "painting_peaks", 4.8, 3.7)


@piece("Painting_Ship", "prop", batch=17)
def painting_ship(key, rng, pyr):
    """An original sea piece, 4.8 x 3.7 in a gilt frame: a three-masted ship under sail at evening."""
    return painting(key, pyr, "painting_ship", 4.8, 3.7, frame="brass3")


@piece("Painting_Portrait", "prop", batch=17)
def painting_portrait(key, rng, pyr):
    """An original portrait, 3.0 x 3.9 in a gilt frame: the town's founder, a blocky elder in our own style."""
    return painting(key, pyr, "painting_portrait", 3.0, 3.9, frame="brass3")


@piece("Rug_Woven_10", "prop", batch=17)
def rug_woven_10(key, rng, pyr):
    """A woven rug, 10 x 10, 0.08 thick: an indigo field, a stepped medallion, a madder border, fringe at two ends. Flat
    on the floor (origin on the floor at its middle), no collision."""
    mb = MeshB(key)
    a, h = 5.0, 0.08
    quad_flat(mb, (-a, -a, h), (a, -a, h), (a, a, h), (-a, a, h), "rug3", inset_by=0.08)
    e = h - WELD_GAP
    quad(mb, (-a, -a, 0.0), (a, -a, 0.0), (a, -a, e), (-a, -a, e), "rug3", 0.0, 0.0, 1.0, 0.02)
    quad(mb, (a, a, 0.0), (-a, a, 0.0), (-a, a, e), (a, a, e), "rug3", 0.0, 0.98, 1.0, 1.0)
    quad(mb, (a, -a, 0.0), (a, a, 0.0), (a, a, e), (a, -a, e), "rug3", 0.98, 0.0, 1.0, 1.0)
    quad(mb, (-a, a, 0.0), (-a, -a, 0.0), (-a, -a, e), (-a, a, e), "rug3", 0.0, 0.0, 0.02, 1.0)
    mb.shadow = False
    return [mb]


@piece("Carpet_Runner_28", "prop", batch=17)
def carpet_runner_28(key, rng, pyr):
    """The Classes hall's runner, 6 wide and 28 long (the greybox Carpet, x -91..-63, z 9..15), 0.1 thick: a red field of
    gold-edged lozenges between gold borders, an end band and fringe at each end. Its length runs along +Z when filed
    (place it with yaw 90 to run along x). The field repeats every 10 studs without a seam. Flat, no collision."""
    mb = MeshB(key)
    a, h = 3.0, 0.1
    end = 1.0 / 6.0
    spans = [(-14.0, -12.0, 0.0, end), (-12.0, -2.0, end, 1.0), (-2.0, 8.0, end, 1.0), (8.0, 12.0, end, end + 0.4 * (1.0 - end)), (12.0, 14.0, end, 0.0)]
    for y0_, y1_, ta, tb in spans:
        quad(mb, (-a, y0_, h), (a, y0_, h), (a, y1_, h), (-a, y1_, h), "runner3", 0.0, ta, 1.0, tb)
    e = h - WELD_GAP
    quad(mb, (-a, -14.0, 0.0), (a, -14.0, 0.0), (a, -14.0, e), (-a, -14.0, e), "runner3", 0.0, 0.0, 1.0, 0.01)
    quad(mb, (a, 14.0, 0.0), (-a, 14.0, 0.0), (-a, 14.0, e), (a, 14.0, e), "runner3", 0.0, 0.0, 1.0, 0.01)
    quad(mb, (a, -14.0, 0.0), (a, 14.0, 0.0), (a, 14.0, e), (a, -14.0, e), "runner3", 0.985, 0.2, 1.0, 0.9)
    quad(mb, (-a, 14.0, 0.0), (-a, -14.0, 0.0), (-a, -14.0, e), (-a, 14.0, e), "runner3", 0.0, 0.2, 0.015, 0.9)
    mb.shadow = False
    return [mb]


# Batch 18: the Shop and the Vault.


def counter_front(mb, pyr, L, d, drawers=True):
    """A shop counter's carcass (front -y, the keeper's side +y), L half-long, d half-deep, 4 tall under a plank top:
    a plinth board, four posts, raised panels in three bays, a row of drawers under the top (or a moulded rail)."""
    for y, sgn in ((-d, -1), (d, 1)):
        face_y(mb, "planks", -L, L, 0.0, 0.42, y + sgn * 0.06, sgn, (0.0, 0.88, 1.0, 0.93))
    for a, b in ((-L, -3.0), (-3.0, 3.0), (3.0, L)):
        s0, t0, s1, t1 = (0.1, 0.1, 0.1 + 6.0 / 8.0, 0.1 + 3.0 / 8.0)
        quad(mb, (b, -d, 0.42), (b, -d, 3.5), (a, -d, 3.5), (a, -d, 0.42), "planks", t0, s0, t1, s1)
        quad(mb, (a, d, 0.42), (a, d, 3.5), (b, d, 3.5), (b, d, 0.42), "planks", t0, s0, t1, s1)
        xm = (a + b) / 2.0
        for x0, x1 in ((a + 0.55, xm - 0.2), (xm + 0.2, b - 0.55)):
            yp = -d - 0.07
            quad(mb, (x0, yp, 0.75), (x1, yp, 0.75), (x1, yp, 2.45), (x0, yp, 2.45), "planks", 0.3, 0.42, 0.3 + (x1 - x0) / 8.0, 0.42 + 1.7 / 8.0)
            plain_box(mb, x0 - 0.12, x1 + 0.12, yp - 0.0, -d, 2.45, 2.57, "timber2", (0.3, tr(2), 0.6, tr(22)), sides="FT")
            if drawers:
                quad(mb, (x0, yp, 2.8), (x1, yp, 2.8), (x1, yp, 3.35), (x0, yp, 3.35), "planks", 0.55, 0.7, 0.55 + (x1 - x0) / 8.0, 0.77)
                xk = (x0 + x1) / 2.0
                plain_box(mb, xk - 0.11, xk + 0.11, yp - 0.16, yp, 2.98, 3.17, "brass2", (0.2, 0.3, 0.8, 0.8), sides="FLRT")
    for x, sgn in ((-L, -1), (L, 1)):
        if sgn < 0:
            quad(mb, (x, d - 0.01, 0.0), (x, -d + 0.01, 0.0), (x, -d + 0.01, 3.5), (x, d - 0.01, 3.5), "planks", 0.1, 0.1, 0.5, 0.5)
        else:
            quad(mb, (x, -d + 0.01, 0.0), (x, d - 0.01, 0.0), (x, d - 0.01, 3.5), (x, -d + 0.01, 3.5), "planks", 0.1, 0.1, 0.5, 0.5)
    for x in (-L, -3.0, 3.0, L):
        post(mb, pyr, x, -d - 0.12, 0.42, 3.5, w=0.7, d=0.4, u0=None, bevel=0.08)


def counter_top(mb, pyr, L, d):
    tx, ty = L + 0.35, d + 0.35
    s0, t0, s1, t1 = (0.05, 0.1, 0.8, 0.1 + 2 * ty / 8.0)
    for a, b in ((-tx, -tx / 3), (-tx / 3, tx / 3), (tx / 3, tx)):
        quad_flat(mb, (a, -ty, 4.0), (b, -ty, 4.0), (b, ty, 4.0), (a, ty, 4.0), "planks", s0, t0, s1, t1)
        quad(mb, (a, -ty, 3.5), (b, -ty, 3.5), (b, -ty, 4.0), (a, -ty, 4.0), "planks", s0, t0, s1, t0 + 0.06)
        quad(mb, (b, ty, 3.5), (a, ty, 3.5), (a, ty, 4.0), (b, ty, 4.0), "planks", s0, t0, s1, t0 + 0.06)
    for x, sgn in ((-tx, -1), (tx, 1)):
        if sgn < 0:
            quad(mb, (x, ty, 3.5), (x, -ty, 3.5), (x, -ty, 4.0), (x, ty, 4.0), "endgrain2", 0.1, 0.4, 0.9, 0.6)
        else:
            quad(mb, (x, -ty, 3.5), (x, ty, 3.5), (x, ty, 4.0), (x, -ty, 4.0), "endgrain2", 0.1, 0.4, 0.9, 0.6)


@piece("Counter_Shop", "furniture", batch=18)
def counter_shop(key, rng, pyr):
    """Maple's counter, 18 long, 3 deep, 4 tall (the greybox Counter, x 80..83, z -64..-46): a plinth, four posts,
    raised panels in three bays and a row of six drawers with brass knobs under a thick plank top; on the top a closed
    ledger, a brass bell and an iron cash box (the scales are their own piece). Front (the customer's side) -y; place it
    at (81.5, 201.5, -55), turned to face the door (-X). Its box is the greybox Counter's exactly."""
    mb = MeshB(key)
    L, d = 9.0, 1.5
    counter_front(mb, pyr, L, d)
    counter_top(mb, pyr, L, d)
    plain_box(mb, -6.0, -4.4, -0.3, 0.8, 4.0, 4.16, "leather", (0.2, 0.2, 0.6, 0.6), sides="FBLRT")
    plain_box(mb, -5.95, -4.5, -0.25, 0.75, 4.16, 4.3, "wax2", (0.2, 0.3, 0.8, 0.7), sides="FBLR")
    plain_box(mb, -6.0, -4.4, -0.3, 0.8, 4.3, 4.4, "leather", (0.2, 0.2, 0.6, 0.6), sides="FBLRT")
    lathe(mb, [(0.34, 4.0), (0.32, 4.08), (0.2, 4.34), (0.07, 4.42), (0.0, 4.44)], n=8, cell="brass2", t=[0.2, 0.4, 0.7, 0.9, 1.0], centre=(4.6, 0.3))
    lathe(mb, [(0.06, 4.44), (0.06, 4.6), (0.0, 4.62)], n=5, cell="brass2", t=[0.5, 0.8, 1.0], centre=(4.6, 0.3))
    plain_box(mb, 6.3, 7.4, -0.1, 0.6, 4.0, 4.55, "iron2", (0.2, 0.3, 0.8, 0.7), sides="FBLRT")
    plain_box(mb, 6.75, 6.95, -0.13, -0.1, 4.2, 4.42, "brass2", (0.2, 0.3, 0.8, 0.8), sides="F")
    mb.boxes = [((0.0, 0.0, 2.0), (18.0, 3.0, 4.0))]
    return [mb]


@piece("Scales_Brass", "prop", batch=18)
def scales_brass(key, rng, pyr):
    """A shopkeeper's balance for the counter top, 2.4 wide and 2.0 tall: a round foot, a post and beam, two pans on
    chains, a pair of weights. Origin on the counter at its middle; no collision (the greybox Scales were not solid)."""
    mb = MeshB(key)
    lathe(mb, [(0.55, 0.0), (0.5, 0.12), (0.2, 0.2), (0.0, 0.2)], n=8, cell="brass2", t=[0.2, 0.5, 0.8, 0.9])
    beam(mb, pyr, (0.0, 0.0, 0.2), (0.0, 0.0, 1.95), 0.13, 0.13, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.2, studs_per_cell=2.0)
    beam(mb, pyr, (-1.0, 0.0, 1.85), (1.0, 0.0, 1.85), 0.1, 0.12, up=(0, 0, 1), bevel=0.0, cell="brass2", u0=0.3, studs_per_cell=2.0, caps=(True, True), cap_cell="brass2")
    for x in (-0.95, 0.95):
        lathe(mb, [(0.0, 0.93), (0.48, 0.96), (0.56, 1.1), (0.5, 1.1), (0.42, 1.0), (0.0, 0.98)], n=6, cell="brass2", t=[0.3, 0.5, 0.9, 0.8, 0.6, 0.5], centre=(x, 0.0))
        for k in range(3):
            a = math.tau * k / 3 + 0.5
            beam(mb, pyr, (x, 0.0, 1.84), (x + 0.5 * math.cos(a), 0.5 * math.sin(a), 1.1), 0.035, 0.035, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
    plain_box(mb, -1.12, -0.88, -0.12, 0.12, 0.98, 1.2, "brass2", (0.2, 0.3, 0.8, 0.8), sides="FBLRT")
    plain_box(mb, -0.86, -0.7, -0.08, 0.08, 0.98, 1.12, "brass2", (0.2, 0.3, 0.8, 0.8), sides="FBLRT")
    mb.shadow = False
    return [mb]


def shelf_goods(key, pyr, order, flip):
    """A shop's wall shelf, 11 wide, 9 tall and 3 deep (its box), the visible case 2.4 deep so the wall's posts and rails
    stand behind it: end panels, a crown, a plinth, three shelves and four rows of painted goods (goods3: jars,
    bottles, boxes, cloth; order picks the row for each shelf). Four of them tile the greybox Shelves_Back box exactly."""
    mb = MeshB(key)
    hw, H = 5.5, 9.0
    yf, yb = -1.5, 0.9
    ym, D = (yf + yb) / 2.0, yb - yf
    for x in (-hw + 0.17, hw - 0.17):
        box(mb, pyr, x - 0.17, x + 0.17, yf, yb, 0.0, H - 0.5, cell="timber3", bevel=0.05, caps=(False, False))
    beam(mb, pyr, (-hw, ym - 0.05, H - 0.25), (hw, ym - 0.05, H - 0.25), D + 0.1, 0.5, bevel=0.08, cell="timber3", caps=(True, True), cap_cell="endgrain3", studs_per_cell=T2)
    beam(mb, pyr, (-hw + 0.05, ym, 0.25), (hw - 0.05, ym, 0.25), D, 0.5, bevel=0.06, cell="timber3", caps=(True, True), cap_cell="endgrain3", studs_per_cell=T2)
    for z in (2.55, 4.7, 6.85):
        beam(mb, pyr, (-hw + 0.34, ym, z), (hw - 0.34, ym, z), D - 0.05, 0.16, bevel=0.0, cell="timber3", studs_per_cell=T2)
    x0, x1 = -hw + 0.34, hw - 0.34
    quad(mb, (x1, yb - 0.02, 0.5), (x0, yb - 0.02, 0.5), (x0, yb - 0.02, H - 0.5), (x1, yb - 0.02, H - 0.5), "goods3", 0.4, 0.99, 0.6, 0.995)
    for i, (z0, z1) in enumerate(((0.5, 2.47), (2.63, 4.62), (4.78, 6.77), (6.93, 8.5))):
        b = order[i]
        ta, tb = b / 4.0 + 0.004, (b + 1) / 4.0 - 0.004
        sa, sb = (1.0, 0.0) if (flip ^ (i % 2 == 1)) else (0.0, 1.0)
        yg = yf + 0.45
        quad(mb, (x0, yg, z0), (x1, yg, z0), (x1, yg, z1), (x0, yg, z1), "goods3", sa, ta, sb, tb)
    mb.boxes = [((0.0, 0.0, H / 2.0), (2 * hw, 3.0, H))]
    return [mb]


@piece("Shelf_Goods_11_A", "furniture", batch=18)
def shelf_goods_11_a(key, rng, pyr):
    """The Shop's back-wall shelf, first face: jars, bottles, boxes and cloth from the floor up."""
    return shelf_goods(key, pyr, (2, 1, 0, 3), False)


@piece("Shelf_Goods_11_B", "furniture", batch=18)
def shelf_goods_11_b(key, rng, pyr):
    """The Shop's back-wall shelf, second face (the rows in another order and turned over), to alternate with A."""
    return shelf_goods(key, pyr, (3, 0, 1, 2), True)


@piece("Display_Goods_A", "prop", batch=18)
def display_goods_a(key, rng, pyr):
    """Goods for a 5 x 3 display table top: a woven basket of small pumpkins, two glass bottles and a bolt of green
    cloth. Origin on the table top at its middle; no collision."""
    mb = MeshB(key)
    bx = -1.3
    lathe(mb, [(0.72, 0.0), (0.92, 0.55), (0.98, 0.62), (0.86, 0.6), (0.8, 0.45)], n=8, cell="hay", t=[0.1, 0.6, 0.75, 0.8, 0.9], centre=(bx, 0.0))
    for dx, dy, dz, r in ((-0.3, -0.2, 0.55, 0.36), (0.32, -0.1, 0.55, 0.34), (0.0, 0.32, 0.55, 0.35), (0.02, 0.0, 0.88, 0.32)):
        orb(mb, (bx + dx, dy, dz), r, "pumpkin", s=0.5, t=(0.2, 0.8), squash=(1.0, 1.0, 0.82))
    for x, y in ((0.5, -0.6), (0.95, -0.35)):
        lathe(mb, [(0.22, 0.0), (0.24, 0.55), (0.11, 0.74), (0.07, 0.96), (0.0, 0.98)], n=5, cell="glass", t=[0.3, 0.7, 0.8, 0.9, 1.0], centre=(x, y))
    cyl(mb, 0.3, 1.9, 6, "cloth_green", t=(0.2, 0.8), m=Matrix.Translation((0.55, 0.65, 0.3)) @ Matrix.Rotation(math.radians(90.0), 4, "Y"))
    mb.shadow = False
    return [mb]


@piece("Display_Goods_B", "prop", batch=18)
def display_goods_b(key, rng, pyr):
    """Goods for a 5 x 3 display table top: two stacks of folded cloth with gold-trimmed edges, two rolled bolts and a
    bundle of candles. Origin on the table top at its middle; no collision."""
    mb = MeshB(key)
    for (cx, cy, rot, cells) in ((-1.3, -0.2, 8.0, ("cloth_blue", "linen", "cloth_gold", "cloth")), (0.2, 0.25, -6.0, ("cloth_green", "cloth", "linen"))):
        z = 0.0
        for i, c in enumerate(cells):
            s0 = len(mb.v)
            plain_box(mb, -0.85, 0.85, -0.6, 0.6, z, z + 0.24, c, (0.08, 0.12, 0.3, 0.3), sides="FBLRT")
            xform(mb, s0, Matrix.Translation((cx, cy, 0.0)) @ Matrix.Rotation(math.radians(rot + 7.0 * (i % 2)), 4, "Z"))
            z += 0.24
    for y, c in ((-0.75, "velvet"), (0.85, "cloth_blue")):
        cyl(mb, 0.26, 1.6, 6, c, t=(0.2, 0.8), m=Matrix.Translation((1.05, y, 0.26)) @ Matrix.Rotation(math.radians(90.0), 4, "Y"))
    for x, y, hgt in ((1.75, -0.1, 0.95), (1.98, 0.08, 0.8), (1.72, 0.18, 0.7)):
        lathe(mb, [(0.11, 0.0), (0.11, hgt), (0.0, hgt + 0.02)], n=5, cell="wax", t=[0.1, 0.9, 1.0], centre=(x, y))
    mb.shadow = False
    return [mb]


def plinth_chest(key, pyr, gem):
    """A chest plinth for the Vault, 6 x 6 and 3.5 tall (the greybox Plinth_Wood / Plinth_Gem): a proud stone base, a
    dressed stone body set in, a moulded stone cap whose top (3.5 over its origin, y 205.0 placed) the kept chest stands
    on. Wood: iron straps up the corners. Gem: a gilt band under the cap and gem studs on every face."""
    mb = MeshB(key)
    a, H = 3.0, 3.5
    b = a - 0.2
    band4(mb, a + 0.08, 0.0, 0.45, "stone3", (0.05, 0.02, 0.6, 0.06))
    chamfer4(mb, a + 0.08, 0.45, b, 0.62, "stone3", (0.05, 0.06, 0.6, 0.08))
    band4(mb, b, 0.62, 2.9, "stone3", (0.12, 0.2, 0.12 + 5.6 / 10.6, 0.2 + 2.28 / 10.6))
    chamfer4(mb, b, 2.9, a, 3.05, "coping", (0.05, 0.1, 0.8, 0.2))
    band4(mb, a, 3.05, H, "coping", (0.05, 0.25, 0.8, 0.45))
    quad_flat(mb, (-a, -a, H), (a, -a, H), (a, a, H), (-a, a, H), "coping", 0.1, 0.5, 0.9, 0.98)
    if not gem:
        for sx in (-1, 1):
            for sy in (-1, 1):
                beam(mb, pyr, (sx * (b - 0.02), sy * (b - 0.02), 0.62), (sx * (b - 0.02), sy * (b - 0.02), 2.9), 0.42, 0.42, up=(0, 1, 0), bevel=0.0, cell="iron3", u0=0.1, studs_per_cell=2.0)
        for x in (-1.2, 1.2):
            beam(mb, pyr, (x, -b - 0.04, 0.62), (x, -b - 0.04, 2.9), 0.36, 0.08, up=(0, 1, 0), bevel=0.0, cell="iron3", u0=0.3, studs_per_cell=2.0)
    else:
        band4(mb, b + 0.04, 2.55, 2.9, "brass3", (0.2, 0.3, 0.8, 0.8), flat=False)
        for dx, dy in ((0, -1), (1, 0), (0, 1), (-1, 0)):
            tx, ty = -dy, dx
            for i, off in enumerate((-1.6, 0.0, 1.6)):
                cx, cy, cz = dx * (b + 0.01) + tx * off, dy * (b + 0.01) + ty * off, 1.75
                apex = (cx + dx * 0.22, cy + dy * 0.22, cz)
                r = 0.32
                quadpts = [(cx - tx * r, cy - ty * r, cz), (cx, cy, cz - r), (cx + tx * r, cy + ty * r, cz), (cx, cy, cz + r)]
                band = (i + (dx + 2 * dy)) % 4
                for k in range(4):
                    p, q = quadpts[k], quadpts[(k + 1) % 4]
                    face_toward(mb, [p, q, apex], [uv("gems3", 0.2, band / 4 + 0.03), uv("gems3", 0.8, band / 4 + 0.03), uv("gems3", 0.5, band / 4 + 0.22)], (dx, dy, 0.0))
    mb.boxes = [((0.0, 0.0, H / 2.0), (2 * a, 2 * a, H))]
    mb.shadow = True
    return [mb]


@piece("Plinth_Chest_Wood", "furniture", batch=18)
def plinth_chest_wood(key, rng, pyr):
    """The wood chest's plinth (the greybox Plinth_Wood at (86, 203.25, 73)): stone with iron corner straps."""
    return plinth_chest(key, pyr, False)


@piece("Plinth_Chest_Gem", "furniture", batch=18)
def plinth_chest_gem(key, rng, pyr):
    """The gem chest's plinth (the greybox Plinth_Gem at (86, 203.25, 85)): stone with a gilt band and gem studs."""
    return plinth_chest(key, pyr, True)


@piece("Vault_Door_Round", "building", batch=18)
def vault_door_round(key, rng, pyr):
    """The Vault's round door on its back wall, 11 across: a ring of sixteen dressed voussoirs, a steel leaf 8.9 across
    (vault3: turned rings, rivets, locking-bar slots), a brass hub, a six-spoked iron wheel and two hinge blocks. Shut
    and flat to the wall (0.6 proud, the wheel 1.8): no collision, as the greybox VaultDoor. Origin on the wall at the
    door's middle, front -y: place it at (101, 207.5, 79), yaw 270. T66: the leaf's face keeps its full disc and its
    turned side sits WELD_GAP inside the disc's rim, so the face no longer shades like a lens in Roblox; the side, the
    voussoirs, the hub and the wheel stay round. The hinge blocks are hard_boxes."""
    mb = MeshB(key)
    s0 = len(mb.v)
    prof = [(5.5, 0.0), (5.5, 0.4), (5.15, 0.62), (4.65, 0.62), (4.5, 0.38)]
    tv = [0.005, 0.035, 0.07, 0.13, 0.162]
    segs = 16
    for k in range(segs):
        a0, a1 = math.tau * k / segs, math.tau * (k + 1) / segs
        ring0 = [mb.vert((r * math.cos(a0), r * math.sin(a0), z)) for r, z in prof]
        ring1 = [mb.vert((r * math.cos(a1), r * math.sin(a1), z)) for r, z in prof]
        for i in range(len(prof) - 1):
            mb.face((ring0[i], ring1[i], ring1[i + 1], ring0[i + 1]), (uv("stone3", 0.01, tv[i]), uv("stone3", 0.32, tv[i]), uv("stone3", 0.32, tv[i + 1]), uv("stone3", 0.01, tv[i + 1])))
    lathe(mb, [(4.45 - WELD_GAP, 0.3), (4.45 - WELD_GAP, 0.82)], n=20, cell="vault3", uvmode=("planar", 4.45))
    lathe(mb, [(4.45, 0.82), (0.0, 0.82)], n=20, cell="vault3", uvmode=("planar", 4.45))
    lathe(mb, [(1.0, 0.82), (1.0, 1.1), (0.8, 1.28), (0.0, 1.28)], n=10, cell="brass3", t=[0.2, 0.5, 0.8, 0.95])
    beam(mb, pyr, (0.0, 0.0, 1.2), (0.0, 0.0, 1.75), 0.3, 0.3, up=(0, 1, 0), bevel=0.0, cell="iron3", u0=0.2, studs_per_cell=2.0)
    rim = []
    for k in range(6):
        a = math.tau * k / 6 + math.pi / 6
        c, s = math.cos(a), math.sin(a)
        beam(mb, pyr, (0.3 * c, 0.3 * s, 1.72), (1.85 * c, 1.85 * s, 1.72), 0.16, 0.16, up=(0, 0, 1), bevel=0.0, cell="iron3", u0=0.3, studs_per_cell=2.0)
        rim.append((1.95 * c, 1.95 * s, 1.72))
    for k in range(6):
        beam(mb, pyr, rim[k], rim[(k + 1) % 6], 0.2, 0.2, up=(0, 0, 1), bevel=0.0, cell="iron3", u0=0.5, studs_per_cell=2.0)
    for y in (-2.4, 2.4):
        hard_box(mb, -5.25, -4.25, y - 0.45, y + 0.45, 0.3, 1.0, "iron3", (0.2, 0.3, 0.8, 0.7), sides="FBLRT", primary="T")
    xform(mb, s0, Matrix.Rotation(math.radians(90.0), 4, "X"))
    mb.shadow = False
    return [mb]


@piece("Gold_Pile", "furniture", batch=18, front="any")
def gold_pile(key, rng, pyr):
    """A heap of gold coins about 5 across and 1.7 high (the greybox GoldPile boxes, x 96..101): a mound of coins
    (coins3), loose coins, a stack of ingots, a goblet and three gems. Walk-through, as the greybox piles were."""
    mb = MeshB(key)
    ph = [pyr.uniform(0.0, 6.3) for _ in range(2)]

    def shape(th, i):
        return 1.0 + 0.1 * math.sin(3 * th + ph[0]) + 0.05 * math.sin(5 * th + ph[1])

    lathe(mb, [(2.3, 0.0), (1.95, 0.45), (1.35, 1.0), (0.7, 1.45), (0.0, 1.72)], n=12, cell="coins3", uvmode=("planar", 2.5), shape=shape)
    for x, y, rot in ((2.2, 0.3, 0.0), (-1.45, -1.95, 0.3), (0.8, -2.15, 0.0), (-2.25, 0.8, 0.2)):
        cyl(mb, 0.3, 0.07, 6, "brass3", t=(0.3, 0.8), m=Matrix.Translation((x, y, 0.0)) @ Matrix.Rotation(rot, 4, "X"))
    for x0, y0, z0, rot in ((1.2, 1.6, 0.0, 20.0), (1.25, 1.6, 0.3, 25.0), (1.7, 1.3, 0.0, 110.0)):
        s0 = len(mb.v)
        plain_box(mb, -0.5, 0.5, -0.22, 0.22, 0.0, 0.3, "brass3", (0.2, 0.3, 0.8, 0.8), sides="FBLRT")
        xform(mb, s0, Matrix.Translation((x0, y0, z0)) @ Matrix.Rotation(math.radians(rot), 4, "Z"))
    lathe(mb, [(0.35, 0.0), (0.12, 0.08), (0.08, 0.5), (0.3, 0.62), (0.4, 1.05), (0.34, 1.05), (0.0, 0.92)], n=6, cell="brass3", t=[0.2, 0.4, 0.5, 0.6, 0.9, 0.8, 0.5], centre=(-1.3, 1.5))
    xform(mb, len(mb.v) - 37, Matrix.Translation((0.0, 0.0, 0.35)))
    for i, (x, y, z) in enumerate(((0.4, -0.6, 1.45), (-0.8, 0.5, 1.25), (1.5, -1.2, 0.85))):
        band = (i * 2 + 1) % 4
        r = 0.2
        pts = [(x + r, y, z), (x, y + r, z), (x - r, y, z), (x, y - r, z)]
        for top in ((x, y, z + r * 1.3), (x, y, z - r * 0.6)):
            for k in range(4):
                p, q = pts[k], pts[(k + 1) % 4]
                face_toward(mb, [p, q, top], [uv("gems3", 0.2, band / 4 + 0.03), uv("gems3", 0.8, band / 4 + 0.03), uv("gems3", 0.5, band / 4 + 0.2)], (p[0] + q[0] - 2 * x, p[1] + q[1] - 2 * y, top[2] - z))
    mb.shadow = False
    return [mb]


@piece("Strongbox_Iron", "prop", batch=18)
def strongbox_iron(key, rng, pyr):
    """An iron-bound strongbox, 3 wide, 1.9 deep, 1.8 high: plank body and lid, three iron straps over it, a brass hasp
    and padlock. One box."""
    mb = MeshB(key)
    a, b = 1.5, 0.9
    band4(mb, a, 0.0, 1.35, "planks", (0.1, 0.2, 0.1 + 3.0 / 8.0, 0.2 + 1.35 / 8.0), flat=True, b=b)
    band4(mb, a + 0.05, 1.35, 1.75, "planks", (0.5, 0.6, 0.5 + 3.1 / 8.0, 0.65), flat=True, b=b + 0.05)
    quad_flat(mb, (-a - 0.05, -b - 0.05, 1.75), (a + 0.05, -b - 0.05, 1.75), (a + 0.05, b + 0.05, 1.75), (-a - 0.05, b + 0.05, 1.75), "planks", 0.2, 0.3, 0.6, 0.55)
    for x in (-1.05, 0.0, 1.05):
        beam(mb, pyr, (x, -b - 0.07, 0.0), (x, -b - 0.07, 1.82), 0.26, 0.06, up=(0, 1, 0), bevel=0.0, cell="iron2", u0=0.1, studs_per_cell=2.0)
        beam(mb, pyr, (x, -b - 0.07, 1.8), (x, b + 0.07, 1.8), 0.26, 0.06, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.3, studs_per_cell=2.0)
    plain_box(mb, -0.22, 0.22, -b - 0.2, -b - 0.1, 0.9, 1.4, "brass2", (0.2, 0.3, 0.8, 0.8), sides="FLRT")
    lathe(mb, [(0.12, 1.4), (0.12, 1.55), (0.0, 1.6)], n=5, cell="brass2", t=[0.4, 0.8, 1.0], centre=(0.0, -b - 0.16))
    mb.boxes = [((0.0, 0.0, 0.9), (3.1, 1.9, 1.8))]
    return [mb]


# Batch 19: the Locker and the Library.


@piece("Counter_Tailor", "furniture", batch=19)
def counter_tailor(key, rng, pyr):
    """Juniper's counter, 18 long, 3 deep, 4 tall (the greybox Counter, x -83..-80, z 70..88): the shop counter's carcass
    with leather-faced panels and a moulded rail in place of drawers; on the plank top a leather cutting mat, shears, a
    coiled measuring tape and a pin cushion. Front -y; place it at (-81.5, 201.5, 79) facing the door (+X). Its box is
    the greybox Counter's exactly."""
    mb = MeshB(key)
    L, d = 9.0, 1.5
    counter_front(mb, pyr, L, d, drawers=False)
    for a, b in ((-L, -3.0), (-3.0, 3.0), (3.0, L)):
        rail(mb, pyr, a + 0.35, b - 0.35, -d - 0.1, 3.05, h=0.35, d=0.2, bevel=0.0)
        for x0, x1 in ((a + 0.6, (a + b) / 2 - 0.25), ((a + b) / 2 + 0.25, b - 0.6)):
            quad(mb, (x0, -d - 0.075, 0.9), (x1, -d - 0.075, 0.9), (x1, -d - 0.075, 2.3), (x0, -d - 0.075, 2.3), "leather", 0.1, 0.3, 0.9, 0.7)
    counter_top(mb, pyr, L, d)
    quad_flat(mb, (-6.2, -1.2, 4.02), (0.5, -1.2, 4.02), (0.5, 1.2, 4.02), (-6.2, 1.2, 4.02), "leather", 0.05, 0.1, 0.95, 0.45, inset_by=0.04)
    for ang in (-12.0, 14.0):
        s0 = len(mb.v)
        beam(mb, pyr, (-0.9, 0.0, 0.0), (0.9, 0.0, 0.0), 0.12, 0.05, up=(0, 0, 1), bevel=0.0, cell="iron2", u0=0.2, studs_per_cell=2.0)
        lathe(mb, [(0.2, -0.03), (0.2, 0.03)], n=6, cell="iron2", t=[0.3, 0.7], centre=(-1.05, 0.0))
        xform(mb, s0, Matrix.Translation((-2.4, 0.2, 4.07)) @ Matrix.Rotation(math.radians(ang), 4, "Z"))
    lathe(mb, [(0.0, 4.0), (0.36, 4.0), (0.36, 4.22), (0.0, 4.22)], n=8, cell="brass2", t=[0.3, 0.3, 0.8, 0.8], centre=(2.6, 0.1))
    quad(mb, (2.6, -0.26, 4.01), (4.2, -0.26, 4.01), (4.2, 0.06, 4.01), (2.6, 0.06, 4.01), "wax2", 0.2, 0.3, 0.8, 0.4)
    orb(mb, (5.6, 0.0, 4.2), 0.32, "leather", s=0.5, t=(0.3, 0.8), squash=(1.0, 1.0, 0.65))
    for dx, dy in ((0.0, 0.0), (0.12, -0.1), (-0.1, 0.12)):
        beam(mb, pyr, (5.6 + dx, dy, 4.3), (5.6 + dx * 1.6, dy * 1.6, 4.62), 0.04, 0.04, up=(0, 0, 1), bevel=0.0, cell="brass2", u0=0.3, studs_per_cell=2.0)
    mb.boxes = [((0.0, 0.0, 2.0), (18.0, 3.0, 4.0))]
    return [mb]


@piece("Cloth_Stack", "prop", batch=19, front="any")
def cloth_stack(key, rng, pyr):
    """Folded cloth for a counter top, about 1.7 x 1.2 and 1.2 high: four folds with gold-trimmed edges and a rolled
    bolt across the top. No collision."""
    mb = MeshB(key)
    z = 0.0
    for i, c in enumerate(("linen", "cloth_blue", "cloth_gold", "cloth")):
        s0 = len(mb.v)
        plain_box(mb, -0.85, 0.85, -0.6, 0.6, z, z + 0.22, c, (0.08, 0.12, 0.3, 0.3), sides="FBLRT")
        xform(mb, s0, Matrix.Rotation(math.radians(5.0 * (i % 2) - 3.0), 4, "Z"))
        z += 0.22
    cyl(mb, 0.24, 1.7, 6, "cloth_green", t=(0.2, 0.8), m=Matrix.Translation((-0.85, 0.0, z + 0.24)) @ Matrix.Rotation(math.radians(90.0), 4, "Y"))
    mb.shadow = False
    return [mb]


@piece("Wardrobe_8", "furniture", batch=19)
def wardrobe_8(key, rng, pyr):
    """A tall wardrobe for the Locker's back wall, 8 wide, 8 tall and 4 deep (its box; the case is 3.4 deep so the
    wall's posts and rails stand behind it): a plinth, two framed doors of planks with brass knobs, a muntin, a
    moulded cornice. Its box is the greybox Wardrobe's exactly (x 97..101 by 8)."""
    mb = MeshB(key)
    hw, H = 4.0, 8.0
    yf, yb = -2.0, 1.4
    ym, D = (yf + yb) / 2.0, yb - yf
    for x, sgn in ((-hw, -1), (hw, 1)):
        if sgn < 0:
            quad(mb, (x, yb, 0.4), (x, yf, 0.4), (x, yf, 7.4), (x, yb, 7.4), "planks", 0.1, 0.1, 0.1 + D / 8.0, 0.1 + 7.0 / 8.0)
        else:
            quad(mb, (x, yf, 0.4), (x, yb, 0.4), (x, yb, 7.4), (x, yf, 7.4), "planks", 0.1, 0.1, 0.1 + D / 8.0, 0.1 + 7.0 / 8.0)
    for x0, x1 in ((-hw + 0.1, -0.06), (0.06, hw - 0.1)):
        quad(mb, (x0, yf, 0.45), (x1, yf, 0.45), (x1, yf, 7.25), (x0, yf, 7.25), "planks", 0.2, 0.05, 0.2 + 6.8 / 8.0, 0.05 + 3.9 / 8.0)
        for x in (x0 + 0.22, x1 - 0.22):
            post(mb, pyr, x, yf - 0.08 - WELD_GAP, 0.45, 7.25, w=0.44, d=0.16, u0=None, bevel=0.0)
        for z in (0.67, 3.9, 7.03):
            rail(mb, pyr, x0 + 0.44, x1 - 0.44, yf - 0.08 - WELD_GAP, z, h=0.44, d=0.16, bevel=0.0)
    for x in (-0.5, 0.5):
        orb(mb, (x, yf - 0.22, 3.9), 0.13, "brass2", s=0.5, t=(0.3, 0.9))
    beam(mb, pyr, (-hw - 0.05, ym, 0.2), (hw + 0.05, ym, 0.2), D + 0.1, 0.4, bevel=0.06, cell="timber2", caps=(True, True), cap_cell="endgrain2", studs_per_cell=T2)
    beam(mb, pyr, (-hw - 0.15, ym - 0.1, 7.55), (hw + 0.15, ym - 0.1, 7.55), D + 0.3, 0.3, bevel=0.06, cell="timber2", caps=(True, True), cap_cell="endgrain2", studs_per_cell=T2)
    beam(mb, pyr, (-hw - 0.3, ym - 0.15, 7.85), (hw + 0.3, ym - 0.15, 7.85), D + 0.5, 0.3, bevel=0.08, cell="timber2", caps=(True, True), cap_cell="endgrain2", studs_per_cell=T2)
    mb.boxes = [((0.0, 0.0, H / 2.0), (2 * hw, 4.0, H))]
    mb.shadow = True
    return [mb]


@piece("Mirror_Wall", "prop", batch=19)
def mirror_wall(key, rng, pyr):
    """A tall dressing mirror for the Locker's north wall, 5.6 x 7.0: a gilt frame with a small crest round a pane of
    painted silvering (mirror3; Roblox has no real mirror). Origin on the wall at its middle, front -y; its frame stands
    0.6 off the wall so the wall's rails pass behind it."""
    mb = MeshB(key)
    W, H, fw, dep = 5.6, 7.0, 0.42, 0.6
    hw, hh = W / 2.0, H / 2.0
    yc = -dep / 2.0
    for z in (-hh + fw / 2.0, hh - fw / 2.0):
        beam(mb, pyr, (-hw, yc, z), (hw, yc, z), fw, dep, up=(0, -1, 0), bevel=0.08, cell="brass3", studs_per_cell=T2, support=False, caps=(True, True), cap_cell="brass3")
    for x in (-hw + fw / 2.0, hw - fw / 2.0):
        beam(mb, pyr, (x, yc, -hh + fw), (x, yc, hh - fw), fw, dep, up=(0, -1, 0), bevel=0.08, cell="brass3", studs_per_cell=T2, support=False)
    iw, ih = hw - fw * 0.9, hh - fw * 0.9
    quad_flat(mb, (-iw, -0.42, -ih), (iw, -0.42, -ih), (iw, -0.42, ih), (-iw, -0.42, ih), "mirror3", 0.0, 0.0, 1.0, 1.0, inset_by=0.04)
    crest = [(-1.0, 0.0), (1.0, 0.0), (0.7, 0.35), (0.25, 0.6), (0.0, 0.66), (-0.25, 0.6), (-0.7, 0.35)]
    s0 = len(mb.v)
    extrude(mb, crest, -0.5, -0.1, "brass3", lambda x, z: (0.5 + 0.3 * x, 0.3 + 0.8 * z), rim_cell="brass3", rim_t=(0.4, 0.8), support=False)
    xform(mb, s0, Matrix.Translation((0.0, 0.0, hh - 0.05)))
    mb.shadow = False
    return [mb]


def dress_form(key, pyr, cell):
    """A tailor's dress form on a tripod, 6.1 tall: a linen form with a sleeveless tunic over it (a banner cloth, so its
    lozenge is on the chest and its gold trim at the hem), a timber head knob. Front -y; no collision (the greybox
    mannequins were not solid)."""
    mb = MeshB(key)
    for k in range(3):
        a = math.tau * k / 3 + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        beam(mb, pyr, (0.12 * c, 0.12 * s, 1.3), (1.05 * c, 1.05 * s, 0.0), 0.16, 0.16, up=(0, 0, 1), bevel=0.0, cell="timber", u0=0.3)
    beam(mb, pyr, (0.0, 0.0, 0.9), (0.0, 0.0, 3.1), 0.2, 0.2, up=(0, 1, 0), bevel=0.0, cell="timber", u0=0.5)
    lathe(mb, [(0.0, 3.0), (1.15, 3.0)], n=10, cell="linen", t=[0.3, 0.3], ellipse=(1.0, 0.74))
    lathe(mb, [(1.15, 3.0), (1.05, 3.6), (0.82, 4.4), (0.97, 5.0), (0.9, 5.45), (0.72, 5.62), (0.45, 5.7)], n=10, cell=cell, t=[0.0, 0.18, 0.42, 0.6, 0.78, 0.92, 1.0], ellipse=(1.0, 0.74), phase=math.pi / 2)
    lathe(mb, [(0.5, 5.66), (0.24, 5.86), (0.21, 6.0), (0.0, 6.04)], n=8, cell="linen", t=[0.3, 0.5, 0.7, 0.9], ellipse=(1.0, 0.8))
    orb(mb, (0.0, 0.0, 6.22), 0.22, "timber", s=0.4, t=(0.2, 0.3))
    mb.shadow = False
    return [mb]


@piece("Dress_Form_Blue", "prop", batch=19)
def dress_form_blue(key, rng, pyr):
    """A dress form in a blue tunic with the gold lozenge (the Locker's mannequin at (-89, 96))."""
    return dress_form(key, pyr, "cloth_blue")


@piece("Dress_Form_Red", "prop", batch=19)
def dress_form_red(key, rng, pyr):
    """A dress form in a red tunic with the gold lozenge (the Locker's mannequin at (-95, 96))."""
    return dress_form(key, pyr, "cloth")


@piece("Dressing_Panel", "furniture", batch=19)
def dressing_panel(key, rng, pyr):
    """A three-leaf folding dressing panel, 6 tall, zig-zagged inside 4 x 2 (the greybox DressingPanel, x -100..-96,
    z 62..64; never named Screen): timber frames with gilt finials round red velvet panels, the fringe at their feet.
    Its box is the greybox's exactly (4 x 6 x 2)."""
    mb = MeshB(key)
    pts = [(-1.85, -0.35), (-0.62, 0.35), (0.62, -0.35), (1.85, 0.35)]
    for x, y in pts:
        beam(mb, pyr, (x, y, 0.0), (x, y, 6.0), 0.16, 0.16, up=(0, 1, 0), bevel=0.0, cell="timber", u0=0.2)
        orb(mb, (x, y, 6.12), 0.13, "gold_face", s=0.5, t=(0.5, 0.8))
    for i in range(3):
        (ax, ay), (bx_, by_) = pts[i], pts[i + 1]
        for z in (0.45, 5.85):
            beam(mb, pyr, (ax, ay, z), (bx_, by_, z), 0.12, 0.12, up=(0, 0, 1), bevel=0.0, cell="timber", u0=0.4)
        dx, dy = bx_ - ax, by_ - ay
        ln = math.hypot(dx, dy)
        ux, uy = dx / ln, dy / ln
        nx, ny = uy, -ux
        p0 = (ax + ux * 0.09, ay + uy * 0.09)
        p1 = (bx_ - ux * 0.09, by_ - uy * 0.09)
        for side in (1.0, -1.0):
            off = side * BACK_GAP / 2.0
            corners = [(p0[0] + nx * off, p0[1] + ny * off, 0.52), (p1[0] + nx * off, p1[1] + ny * off, 0.52), (p1[0] + nx * off, p1[1] + ny * off, 5.78), (p0[0] + nx * off, p0[1] + ny * off, 5.78)]
            face_toward(mb, corners, [uv("velvet", 0.1, 0.02), uv("velvet", 0.4, 0.02), uv("velvet", 0.4, 0.98), uv("velvet", 0.1, 0.98)], (nx * side, ny * side, 0.0))
    mb.boxes = [((0.0, 0.0, 3.0), (4.0, 2.0, 6.0))]
    mb.shadow = True
    return [mb]


@piece("Fabric_Rack", "furniture", batch=19)
def fabric_rack(key, rng, pyr):
    """A low timber rack of rolled fabric, 6 wide, 1.8 deep, 3.8 tall: two shelves of bolts lying front to back in the
    kit's cloths (red, blue, green, gold, velvet, linen, burlap). One box."""
    mb = MeshB(key)
    for x in (-2.85, 2.85):
        for y in (-0.72, 0.72):
            beam(mb, pyr, (x, y, 0.0), (x, y, 3.8), 0.24, 0.24, up=(0, 1, 0), bevel=0.0, cell="timber", u0=0.2, caps=(False, True))
    for z in (0.35, 1.95):
        beam(mb, pyr, (-2.95, 0.0, z), (2.95, 0.0, z), 1.7, 0.14, up=(0, 0, 1), bevel=0.0, cell="timber", u0=0.1, caps=(True, True))
    beam(mb, pyr, (-2.95, 0.72, 3.6), (2.95, 0.72, 3.6), 0.2, 0.22, up=(0, 0, 1), bevel=0.0, cell="timber", u0=0.5)
    cells = ["cloth", "cloth_blue", "cloth_green", "cloth_gold", "velvet", "linen", "burlap", "cloth_blue", "cloth", "linen", "cloth_gold", "cloth_green"]
    for j, z in enumerate((0.42, 2.02)):
        for i in range(6):
            x = -2.35 + 0.94 * i
            r = 0.36 if (i + j) % 3 else 0.32
            cyl(mb, r, 1.6, 6, cells[j * 6 + i], t=(0.2, 0.8), m=Matrix.Translation((x, -0.8, z + r)) @ Matrix.Rotation(math.radians(-90.0), 4, "X"))
    mb.boxes = [((0.0, 0.0, 1.9), (6.0, 1.8, 3.8))]
    return [mb]


@piece("Desk_Index", "furniture", batch=19)
def desk_index(key, rng, pyr):
    """The Index keeper's lectern desk, 10 long, 3 deep, 4 tall (the greybox Desk, x -83..-80, z -60..-50): panelled
    oak under a thick top, a sloped reading board with an open book on a velvet runner, two books, an inkwell with a
    quill, and a candle in a brass holder whose flame is Desk_Index_Pane (Neon, no light of its own: the Library keeps
    its Glow count). Front -y; place it at (-81.5, 201.5, -55) facing the door (+X). Its box is the greybox Desk's."""
    mb = MeshB(key)
    L, d = 5.0, 1.5
    for x in (-L, -1.67, 1.67, L):
        box(mb, pyr, x - 0.25, x + 0.25, -d - 0.12, -d + 0.3, 0.0, 3.6, bevel=0.06, caps=(False, False), u0=0.2)
    for a, b in ((-L, -1.67), (-1.67, 1.67), (1.67, L)):
        quad(mb, (a, -d, 0.0), (b, -d, 0.0), (b, -d, 3.6), (a, -d, 3.6), "timber", 0.2, tr(2), 0.2 + (b - a) / 16.0, tr(22))
        quad(mb, (b, d, 0.0), (a, d, 0.0), (a, d, 3.6), (b, d, 3.6), "timber", 0.4, tr(2), 0.4 + (b - a) / 16.0, tr(22))
        rail(mb, pyr, a + 0.4, b - 0.4, -d - 0.1, 2.0, h=0.2, d=0.16, bevel=0.0, cell="timber")
    e = d - WELD_GAP
    for x, sgn in ((-L, -1), (L, 1)):
        if sgn < 0:
            quad(mb, (x, e, 0.0), (x, -e, 0.0), (x, -e, 3.6), (x, e, 3.6), "timber", 0.6, tr(2), 0.8, tr(22))
        else:
            quad(mb, (x, -e, 0.0), (x, e, 0.0), (x, e, 3.6), (x, -e, 3.6), "timber", 0.6, tr(2), 0.8, tr(22))
    beam(mb, pyr, (-L - 0.2, 0.0, 3.8), (L + 0.2, 0.0, 3.8), 2 * d + 0.3, 0.4, up=(0, 0, 1), bevel=0.08, cell="timber", u0=0.1, caps=(True, True), support=True)
    s0 = len(mb.v)
    beam(mb, pyr, (-1.4, 0.0, 0.0), (1.4, 0.0, 0.0), 1.6, 0.14, up=(0, 0, 1), bevel=0.0, cell="timber", u0=0.6, caps=(True, True))
    quad(mb, (-1.25, -0.72, 0.075), (1.25, -0.72, 0.075), (1.25, 0.72, 0.075), (-1.25, 0.72, 0.075), "velvet", 0.2, 0.4, 0.4, 0.6)
    for side in (-1, 1):
        q = [(0.04 * side, -0.62, 0.09), (1.1 * side, -0.62, 0.12), (1.1 * side, 0.62, 0.12), (0.04 * side, 0.62, 0.09)]
        face_toward(mb, q, [uv("paper", 0.5, 0.1), uv("paper", 0.5 + 0.45 * side, 0.1), uv("paper", 0.5 + 0.45 * side, 0.9), uv("paper", 0.5, 0.9)], (0, 0, 1))
    beam(mb, pyr, (-1.4, 0.0, -0.35), (1.4, 0.0, -0.35), 1.0, 0.5, up=(0, 0, 1), bevel=0.0, cell="timber", u0=0.7, caps=(True, True))
    xform(mb, s0, Matrix.Translation((0.0, 0.25, 4.45)) @ Matrix.Rotation(math.radians(18.0), 4, "X"))  # rises toward the back: the book faces the visitor
    for i, (c, z0, h) in enumerate((("cloth_blue", 4.0, 0.34), ("velvet", 4.34, 0.3))):
        s0 = len(mb.v)
        plain_box(mb, -0.75, 0.75, -0.55, 0.55, z0, z0 + h, c, (0.1, 0.12, 0.3, 0.3), sides="FBLRT")
        xform(mb, s0, Matrix.Translation((3.4, 0.1, 0.0)) @ Matrix.Rotation(math.radians(8.0 - 14.0 * i), 4, "Z"))
    lathe(mb, [(0.18, 4.0), (0.21, 4.2), (0.09, 4.3), (0.09, 4.36), (0.0, 4.36)], n=6, cell="iron", t=[0.2, 0.5, 0.7, 0.8, 0.9], centre=(-2.8, -0.2))
    face_toward(mb, [(-2.78, -0.2, 4.3), (-2.55, -0.05, 5.3), (-2.4, 0.05, 5.25), (-2.72, -0.16, 4.3)], [uv("linen", 0.2, 0.1), uv("linen", 0.2, 0.9), uv("linen", 0.6, 0.9), uv("linen", 0.6, 0.1)], (0.6, -1.0, 0.0))
    face_toward(mb, [(-2.78, -0.2 + BACK_GAP, 4.3), (-2.55, -0.05 + BACK_GAP, 5.3), (-2.4, 0.05 + BACK_GAP, 5.25), (-2.72, -0.16 + BACK_GAP, 4.3)], [uv("linen", 0.2, 0.1), uv("linen", 0.2, 0.9), uv("linen", 0.6, 0.9), uv("linen", 0.6, 0.1)], (-0.6, 1.0, 0.0))
    lathe(mb, [(0.3, 4.0), (0.28, 4.06), (0.09, 4.1), (0.11, 4.3), (0.0, 4.3)], n=6, cell="gold_edge", t=[0.3, 0.5, 0.6, 0.8, 0.9], centre=(-4.2, 0.4))
    lathe(mb, [(0.1, 4.3), (0.1, 5.0), (0.0, 5.02)], n=5, cell="wax", t=[0.1, 0.9, 1.0], centre=(-4.2, 0.4))
    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    pane.neon_colour = "#FFC46B"
    x, y, h = -4.2, 0.4, 5.02
    lo, hi = pane.vert((x, y, h + 0.02)), pane.vert((x, y, h + 0.48))
    ring = [pane.vert((x + math.cos(math.tau * j / 5) * 0.08, y + math.sin(math.tau * j / 5) * 0.08, h + 0.15)) for j in range(5)]
    for j in range(5):
        j2 = (j + 1) % 5
        pane.face((ring[j], ring[j2], hi), ((0, 0),) * 3)
        pane.face((ring[j2], ring[j], lo), ((0, 0),) * 3)
    mb.boxes = [((0.0, 0.0, 2.0), (10.0, 3.0, 4.0))]
    return [mb, pane]


def bookcase_window(key, pyr, low=(0.6, 7.4)):
    """A built-in bookcase run for the Library's side walls, 24 long, 9 tall, 1.5 deep (its box: the greybox Shelves_North
    or Shelves_South exactly): tall shelves of books either side of a low window seat (a book row under a velvet
    cushion) that leaves the wall's window clear. The case's back stands 0.05 off the wall."""
    mb = MeshB(key)
    hw, H = 12.0, 9.0
    yf, yb = -0.75, 0.7
    ym, D = (yf + yb) / 2.0, yb - yf
    rows = ((0.5, 2.46), (2.64, 4.61), (4.79, 6.76), (6.94, 8.5))
    nbay = 0
    for x0, x1 in ((-hw, low[0]), (low[1], hw)):
        nb = max(1, int(round((x1 - x0) / 6.3)))
        xs = [x0 + (x1 - x0) * i / nb for i in range(nb + 1)]
        for i, x in enumerate(xs):
            xa = min(max(x - 0.18, x0), x1 - 0.36)
            box(mb, pyr, xa, xa + 0.36, yf, yb, 0.5, H - 0.5, bevel=0.06, caps=(False, False))
        beam(mb, pyr, (x0, ym - 0.05, H - 0.25), (x1, ym - 0.05, H - 0.25), D + 0.1, 0.5, bevel=0.1, caps=(True, True))
        beam(mb, pyr, (x0 + 0.05, ym, 0.25), (x1 - 0.05, ym, 0.25), D, 0.5, bevel=0.08, caps=(True, True))
        for z in (2.55, 4.7, 6.85):
            beam(mb, pyr, (x0 + 0.36, ym, z), (x1 - 0.36, ym, z), D - 0.1, 0.18, bevel=0.0)
        quad(mb, (x0 + 0.36, yb - 0.06, 0.5), (x1 - 0.36, yb - 0.06, 0.5), (x1 - 0.36, yb - 0.06, H - 0.5), (x0 + 0.36, yb - 0.06, H - 0.5), "books", 0.3, 0.985, 0.7, 0.995)
        for bi in range(nb):
            bx0, bx1 = xs[bi] + 0.18, xs[bi + 1] - 0.18
            if bi == 0:
                bx0 = x0 + 0.36
            if bi == nb - 1:
                bx1 = x1 - 0.36
            for r, (z0, z1) in enumerate(rows):
                top = z0 + min(z1 - z0, 1.85)
                o = (0.07 * (3 * nbay + r)) % 0.2
                sa, sb = (o, o + 0.8) if (r + nbay) % 2 == 0 else (o + 0.8, o)
                yf2 = yf + 0.28
                quad(mb, (bx0, yf2, z0), (bx1, yf2, z0), (bx1, yf2, top), (bx0, yf2, top), "books", sa, 0.0, sb, 1.0)
                quad(mb, (bx0, yf2 + 0.03, top), (bx1, yf2 + 0.03, top), (bx1, yb - 0.08, top), (bx0, yb - 0.08, top), "books", 0.3, 0.985, 0.7, 0.995)
            nbay += 1
    lx0, lx1 = low
    beam(mb, pyr, (lx0, ym, 0.25), (lx1, ym, 0.25), D, 0.5, bevel=0.08, caps=(False, False))
    quad(mb, (lx0, yf + 0.28, 0.5), (lx1, yf + 0.28, 0.5), (lx1, yf + 0.28, 2.3), (lx0, yf + 0.28, 2.3), "books", 0.1, 0.0, 0.9, 0.95)
    beam(mb, pyr, (lx0, ym - 0.05, 2.45), (lx1, ym - 0.05, 2.45), D + 0.1, 0.3, bevel=0.06, caps=(False, False))
    quad_flat(mb, (lx0 + 0.15, yf + 0.05, 2.85), (lx1 - 0.15, yf + 0.05, 2.85), (lx1 - 0.15, yb - 0.1, 2.85), (lx0 + 0.15, yb - 0.1, 2.85), "velvet", 0.2, 0.3, 0.7, 0.6)
    quad(mb, (lx0 + 0.15, yf + 0.05, 2.6), (lx1 - 0.15, yf + 0.05, 2.6), (lx1 - 0.15, yf + 0.05, 2.85 - WELD_GAP), (lx0 + 0.15, yf + 0.05, 2.85 - WELD_GAP), "velvet", 0.2, 0.2, 0.7, 0.3)
    mb.boxes = [((0.0, 0.0, H / 2.0), (2 * hw, 1.5, H))]
    mb.shadow = True
    return mb


@piece("Bookcase_Window_24_A", "room", batch=19)
def bookcase_window_24_a(key, rng, pyr):
    """The Library's built-in bookcase with its window seat 4 right of its middle (+x): the north wall's (yaw 0)."""
    return [bookcase_window(key, pyr)]


@piece("Bookcase_Window_24_B", "room", batch=19)
def bookcase_window_24_b(key, rng, pyr):
    """Bookcase_Window_24_A mirrored, its window seat 4 left of its middle: the south wall's (yaw 180)."""
    mb = bookcase_window(key, pyr)
    mirror_x(mb)
    return [mb]


@piece("Globe_Floor", "prop", batch=19, front="any")
def globe_floor(key, rng, pyr):
    """A library globe on a tripod stand, 3.4 tall: three curved timber legs up to a brass horizon ring, an old map of
    invented lands (globe3) on a sphere tilted 23 degrees. No collision (the greybox Globe was not solid)."""
    mb = MeshB(key)
    zc, R = 2.3, 1.0
    for k in range(3):
        a = math.tau * k / 3 + 0.3
        c, s = math.cos(a), math.sin(a)
        tube(mb, [(1.0 * c, 1.0 * s, 0.0), (0.7 * c, 0.7 * s, 1.1), (1.3 * c, 1.3 * s, zc - 0.08)], [0.1, 0.09, 0.08], n=4, cell="timber3", t_range=(0.2, 0.8), up=(0, 0, 1))
    beam(mb, pyr, (0.0, 0.0, 0.9), (0.0, 0.0, zc - R + 0.05), 0.16, 0.16, up=(0, 1, 0), bevel=0.0, cell="timber3", studs_per_cell=T2)
    lathe(mb, [(1.42, zc - 0.08), (1.42, zc), (1.24, zc)], n=12, cell="brass3", t=[0.3, 0.6, 0.9])
    s0 = len(mb.v)
    prof = [(R * math.sin(math.pi * i / 6.0), -R * math.cos(math.pi * i / 6.0)) for i in range(7)]
    lathe(mb, prof, n=12, cell="globe3", s=(0.0, 1.0), t=[i / 6.0 for i in range(7)])
    xform(mb, s0, Matrix.Translation((0.0, 0.0, zc)) @ Matrix.Rotation(math.radians(23.0), 4, "Y"))
    beam(mb, pyr, (-0.39, 0.0, zc - 0.92), (0.39, 0.0, zc + 0.92), 0.07, 0.07, up=(0, 1, 0), bevel=0.0, cell="brass3", u0=0.4, studs_per_cell=2.0)
    mb.shadow = False
    return [mb]


@piece("Ladder_Library", "prop", batch=19)
def ladder_library(key, rng, pyr):
    """A library ladder leaning on a bookcase, 8.5 high: two rails, nine round rungs, iron hooks over the case's top
    edge. Origin on the floor under its feet, leaning back toward +y (place it 1.7 in front of the shelf face)."""
    mb = MeshB(key)
    a, b = (-0.95, 0.0), (0.75, 8.5)
    for x in (-0.62, 0.62):
        beam(mb, pyr, (x, a[0], a[1]), (x, b[0], b[1]), 0.22, 0.32, up=(1, 0, 0), bevel=0.04, cell="timber", u0=0.3)
        beam(mb, pyr, (x, b[0], b[1] - 0.05), (x, b[0] + 0.35, b[1] - 0.25), 0.08, 0.08, up=(1, 0, 0), bevel=0.0, cell="iron", u0=0.2, studs_per_cell=2.0)
    for i in range(9):
        f = (i + 0.7) / 9.6
        y, z = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
        tube(mb, [(-0.55, y, z), (0.55, y, z)], [0.08, 0.08], n=5, cell="timber", t_range=(0.3, 0.7), up=(0, 0, 1))
    mb.shadow = False
    return [mb]


# Batch 20: the Vault's showpieces (architecture-vault.md section 1, the premium Vault, 2026-11-06). Two hand-modelled
# display chests in the Forge style (Chest_Vault_Wood, Chest_Vault_Gem) and the coins and gems spilled on their plinths'
# front ledges (Coin_Spill_Plinth, Gem_Spill_Plinth), on their own sheet, world_atlas_4.png. The chests keep the cutscene
# chests' contract (Body, Lid, Lock, Crest; Hinge, Mouth, LockSeat), their tier palettes and their silhouette (a barrel
# lid, two bands, a front hasp), so a player reads them as the chests they open. Budget kind showpiece: 3,000 triangles.
#
# Weld discipline (T64, T66): Roblox merges every vertex position a mesh repeats and averages the normals there, so no
# position may be shared across a hard edge. sp_convex cuts any convex block by T64's rule (a lower-ranked face sits
# WELD_GAP inside the solid and runs to a higher one's surface, which overhangs it by WELD_GAP); sp_sweep cuts a profile
# swept along a smooth path (the bands over the barrel lid) the same way across the profile while sharing its rings along
# the path. Curves meant to be smooth (the barrel, rings, domes, the rounded hasp tip) share their vertices on purpose.

sp_g = WELD_GAP


def iuv(cell, isle, s, t):
    """A UV on world_atlas_4.png: s, t (0..1) inside island isle of cell (ISLES4, pixels from the cell's bottom left),
    at pixel centres, so a face never samples a neighbouring island."""
    cx, cy, cw, ch = CELLS4[cell]
    ix, iy, iw, ih = ISLES4[cell][isle]
    s, t = min(max(s, 0.0), 1.0), min(max(t, 0.0), 1.0)
    yb = ATLAS_PX - (cy + ch)
    return _UV4(((cx + ix + 0.5 + s * (iw - 1)) / ATLAS_PX, (yb + iy + 0.5 + t * (ih - 1)) / ATLAS_PX))


# Rows of a brass (or gold) trim island, as t ranges: a member's side faces take EDGE, its bevels BEVEL (the painted
# highlight line), its broad face FACE. Each facet maps into the middle of its row so mips never mix two rows.
TRIM4 = {"edge": (0.03, 0.11), "bev": (0.165, 0.235), "face": (0.30, 0.70), "bev2": (0.765, 0.835), "edge2": (0.89, 0.97)}


def _basis(n):
    n = Vector(n).normalized()
    a = Vector((0.0, 0.0, 1.0)) if abs(n.z) < 0.9 else Vector((1.0, 0.0, 0.0))
    e1 = a.cross(n).normalized()
    e2 = n.cross(e1).normalized()
    return e1, e2


def _clip(poly, n, d):
    """Sutherland-Hodgman: keep the part of a convex polygon with n . p <= d."""
    out = []
    m = len(poly)
    for i in range(m):
        a, b = poly[i], poly[(i + 1) % m]
        da, db = n.dot(a) - d, n.dot(b) - d
        if da <= 0.0:
            out.append(a)
        if (da < 0.0 < db) or (db < 0.0 < da):
            out.append(a + (b - a) * (da / (da - db)))
    clean = []
    for p in out:
        if not clean or (p - clean[-1]).length > 1e-7:
            clean.append(p)
    if len(clean) > 1 and (clean[0] - clean[-1]).length <= 1e-7:
        clean.pop()
    return clean


def face_plane(n, p):
    """A plane through p with outward normal n, as sp_convex wants it."""
    n = Vector(n).normalized()
    return n, n.dot(Vector(p))


def sp_convex(mb, faces, big=40.0):
    """A convex solid cut for Roblox's weld (T64's rule in general). faces: dicts with n (outward normal) and d (n . p = d
    on the plane), rank, k (0 or 1), uv(p) -> UV, optional skip (the plane bounds the solid but makes no face) and group.
    Face i lies on its plane moved k * WELD_GAP inward and runs to every other face j's plane: j's actual (moved) plane
    when j ranks above i or shares i's group, j's true plane otherwise. A lower face therefore meets a higher one on its
    surface and the higher overhangs it by WELD_GAP: no position is shared across a hard edge and no slit opens. Faces of
    one group (a smooth curve) meet exactly and share their vertices. Returns {face index: [vertex ids]}."""
    g = sp_g
    planes = []
    for f in faces:
        n = Vector(f["n"]).normalized()
        planes.append((n, f["d"]))
    shared = {}
    made = {}
    for i, f in enumerate(faces):
        if f.get("skip"):
            continue
        n, d = planes[i]
        di = d - f.get("k", 0) * g
        e1, e2 = _basis(n)
        c = n * di
        poly = [c + (e1 * a + e2 * b) * big for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for j, h in enumerate(faces):
            if j == i:
                continue
            nj, dj = planes[j]
            same = f.get("group") is not None and h.get("group") == f.get("group")
            s = h.get("k", 0) * g if (same or h["rank"] > f["rank"]) else 0.0
            poly = _clip(poly, nj, dj - s)
            if len(poly) < 3:
                break
        if len(poly) < 3:
            continue
        ids = []
        grp = f.get("group")
        for p in poly:
            if grp is not None:
                key = (grp, round(p.x, 6), round(p.y, 6), round(p.z, 6))
                if key not in shared:
                    shared[key] = mb.vert(p)
                ids.append(shared[key])
            else:
                ids.append(mb.vert(p))
        mb.face(ids, [f["uv"](p) for p in poly])
        made[i] = ids
    return made


def F(n, p, rank, uvf, k=1, skip=False, group=None):
    """One face for sp_convex: outward normal n through point p."""
    nn, d = face_plane(n, p)
    return {"n": nn, "d": d, "rank": rank, "k": k, "uv": uvf, "skip": skip, "group": group}


def rim_plan(pts, hard):
    """hard_rim's cut as data, for a closed counter-clockwise 2D outline pts (Vectors) with hard[k] saying whether the
    corner at pts[k] is hard. Returns (start, end, smooth, inner): segment k runs start[k] -> end[k]; smooth[k] when the
    corner at pts[k] is shared by its two segments; inner[k] the cut outline's corner (where a cap's edge meets the
    facets)."""
    n = len(pts)
    g = sp_g
    d = [(pts[(k + 1) % n] - pts[k]).normalized() for k in range(n)]
    inward = [Vector((-v.y, v.x)) for v in d]
    turn = []
    for k in range(n):
        a, b = d[k - 1], d[k]
        turn.append(math.degrees(math.atan2(a.x * b.y - a.y * b.x, a.dot(b))))
    off = [0.0] * n
    if any(hard):
        first = hard.index(True)
        runs, cur = [], []
        for i in range(n):
            k = (first + i) % n
            cur.append(k)
            if hard[(k + 1) % n]:
                runs.append(cur)
                cur = []
        m = len(runs)
        length = [sum((pts[(k + 1) % n] - pts[k]).length for k in r) for r in runs]
        convex = [turn[(runs[i][-1] + 1) % n] > 0 for i in range(m)]
        if all(convex):
            if m % 2:
                raise RuntimeError("rim_plan: an odd ring of %d convex corners cannot alternate" % m)
            chains = [list(range(m))]
        else:
            c0 = convex.index(False) + 1
            chains, cur = [], []
            for i in range(m):
                r = (c0 + i) % m
                cur.append(r)
                if not convex[r]:
                    chains.append(cur)
                    cur = []
        inset = [False] * m
        for chain in chains:
            even = sum(length[r] for j, r in enumerate(chain) if j % 2 == 0)
            odd = sum(length[r] for j, r in enumerate(chain) if j % 2 == 1)
            for j, r in enumerate(chain):
                inset[r] = (j % 2 == 1) if even >= odd else (j % 2 == 0)
        for i, r in enumerate(runs):
            for k in r:
                off[k] = g if inset[i] else 0.0
    base = [pts[k] + inward[k] * off[k] for k in range(n)]
    start, end, inner = [None] * n, [None] * n, [None] * n
    for v in range(n):
        A, B = (v - 1) % n, v
        X = _line_meet(base[A], d[A], base[B], d[B])
        if X is None:
            X = base[B]
        inner[v] = X
        if not hard[v]:
            end[A], start[B] = X, X
        elif turn[v] > 0:
            if off[A] > 0:
                end[A], start[B] = X, pts[v]
            else:
                end[A], start[B] = pts[v], X
        else:
            end[A], start[B] = X, X - d[B] * g
    return start, end, [not h for h in hard], inner


def sp_sweep(mb, outline, hard, frames, uvf, skip=(), caps=(False, False), cap_uv=None):
    """A closed 2D outline (r, u) swept along a smooth path: frames = [(P, R, U)] (position, the outline's r and u axes in
    world). One strip per outline segment, cut by rim_plan so no position is shared across a hard corner of the outline;
    the rings are shared along the path (the path is smooth). skip: segments not built (embedded or hidden). caps: flat
    ends WELD_GAP inside each end of the path, their corners where the facets meet (hard_rail's rule). uvf(k, i, p2, run)
    -> UV of segment k's point p2 at ring i (run: studs along the path); cap_uv(end, p2) -> UV."""
    pts = [Vector(p) for p in outline]
    if signed_area(pts) < 0:
        raise RuntimeError("sp_sweep: the outline must run counter-clockwise")
    n = len(pts)
    start, end, smooth, inner = rim_plan(pts, list(hard))
    m = len(frames)
    runs = [0.0]
    for i in range(1, m):
        runs.append(runs[-1] + (Vector(frames[i][0]) - Vector(frames[i - 1][0])).length)

    def at(i, p2):
        P, R, U = frames[i]
        return Vector(P) + Vector(R) * p2.x + Vector(U) * p2.y

    corner_ids = {}

    def vid(i, v, p2):  # a smooth corner's vertex at ring i is shared by its two segments
        if smooth[v]:
            key = (i, v)
            if key not in corner_ids:
                corner_ids[key] = mb.vert(at(i, p2))
            return corner_ids[key]
        return None

    for k in range(n):
        if k in skip:
            continue
        a2, b2 = start[k], end[k]
        dd = (b2 - a2)
        out2 = Vector((dd.y, -dd.x)).normalized()
        ra, rb = [], []
        for i in range(m):
            va = vid(i, k, a2)
            vb = vid(i, (k + 1) % n, b2)
            ra.append(va if va is not None else mb.vert(at(i, a2)))
            rb.append(vb if vb is not None else mb.vert(at(i, b2)))
        for i in range(m - 1):
            P, R, U = frames[i]
            want = Vector(R) * out2.x + Vector(U) * out2.y
            q = [ra[i], rb[i], rb[i + 1], ra[i + 1]]
            uvs = [uvf(k, i, a2, runs[i]), uvf(k, i, b2, runs[i]), uvf(k, i + 1, b2, runs[i + 1]), uvf(k, i + 1, a2, runs[i + 1])]
            nrm = (mb.v[q[1]] - mb.v[q[0]]).cross(mb.v[q[3]] - mb.v[q[0]])
            if nrm.dot(want) < 0:
                q.reverse()
                uvs.reverse()
            mb.face(q, uvs)
    for end_i, on in enumerate(caps):
        if not on:
            continue
        i = 0 if end_i == 0 else m - 1
        j = 1 if end_i == 0 else m - 2
        T = (Vector(frames[i][0]) - Vector(frames[j][0])).normalized()  # outward along the path
        poly2 = list(inner)
        tris = geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in poly2]])
        ids = [mb.vert(at(i, p) - T * sp_g) for p in poly2]
        for a, b, c in tris:
            tri = [a, b, c]
            nrm = (mb.v[ids[b]] - mb.v[ids[a]]).cross(mb.v[ids[c]] - mb.v[ids[a]])
            if nrm.dot(T) < 0:
                tri = [a, c, b]
            mb.face([ids[q] for q in tri], [cap_uv(end_i, poly2[q]) for q in tri])


def path_frames(points, normals, side_sign=1.0):
    """Frames along a smooth path: points and outward normals (U); the tangent T from the neighbours; R = U x T (so
    R, U, T are right-handed). side_sign = -1 mirrors R (a band on the other end of a lid)."""
    P = [Vector(p) for p in points]
    frames = []
    m = len(P)
    for i in range(m):
        T = (P[min(i + 1, m - 1)] - P[max(i - 1, 0)]).normalized()
        U = Vector(normals[i]).normalized()
        U = (U - T * U.dot(T)).normalized()
        R = U.cross(T).normalized() * side_sign
        frames.append((P[i], R, U))
    return frames


def band_outline(hw, h, be, embed=0.03):
    """A strap's cross-section (r across, u out of the surface): embedded bottom, sides, two bevels, the face."""
    return [(-hw, -embed), (hw, -embed), (hw, h - be), (hw - be, h), (-hw + be, h), (-hw, h - be)]


BAND_ROWS = {0: "edge", 1: "edge", 2: "bev", 3: "face", 4: "bev2", 5: "edge2"}  # band_outline's segments -> TRIM4 rows


def trim_uv(cell, isle, row, run, s0, studs, frac):
    """A trim island's UV: s along the member (run studs from its start, studs for the island's whole length), t across
    the row (frac 0..1)."""
    a, b = TRIM4[row]
    return iuv(cell, isle, s0 + run / studs, a + (b - a) * frac)


def sp_ring(mb, centre, e1, e2, R1, R2, r, seg, sides, uvf):
    """A smooth closed ring (a handle, a staple): an ellipse of radii R1 (along e1), R2 (along e2) about centre, a round
    bar of radius r with sides facets, all shared (it shades round). uvf(i, j) -> UV."""
    c, e1, e2 = Vector(centre), Vector(e1), Vector(e2)
    nrm = e1.cross(e2).normalized()
    rings = []
    for i in range(seg):
        a = math.tau * i / seg
        p = c + e1 * (R1 * math.cos(a)) + e2 * (R2 * math.sin(a))
        radial = (e1 * (math.cos(a) / R1) + e2 * (math.sin(a) / R2)).normalized()
        rings.append([mb.vert(p + (radial * math.cos(math.tau * j / sides) + nrm * math.sin(math.tau * j / sides)) * r) for j in range(sides)])
    for i in range(seg):
        i2 = (i + 1) % seg
        for j in range(sides):
            j2 = (j + 1) % sides
            q = [rings[i][j], rings[i2][j], rings[i2][j2], rings[i][j2]]
            mid = sum((mb.v[x] for x in q), Vector()) / 4.0
            ctr = c + e1 * (R1 * math.cos(math.tau * (i + 0.5) / seg)) + e2 * (R2 * math.sin(math.tau * (i + 0.5) / seg))
            nn = (mb.v[q[1]] - mb.v[q[0]]).cross(mb.v[q[3]] - mb.v[q[0]])
            if nn.dot(mid - ctr) < 0:
                q.reverse()
            mb.face(q, [uvf(i, j)] * 4)


def sp_half_ring(mb, centre, e1, e2, R, r, seg, sides, uvf):
    """Half a round ring (a staple's loop): from +e1 round through +e2 to -e1, its ends open (set into a plate)."""
    c, e1, e2 = Vector(centre), Vector(e1), Vector(e2)
    nrm = e1.cross(e2).normalized()
    rings = []
    for i in range(seg + 1):
        a = math.pi * i / seg
        radial = e1 * math.cos(a) + e2 * math.sin(a)
        p = c + radial * R
        rings.append([mb.vert(p + (radial * math.cos(math.tau * j / sides) + nrm * math.sin(math.tau * j / sides)) * r) for j in range(sides)])
    for i in range(seg):
        for j in range(sides):
            j2 = (j + 1) % sides
            q = [rings[i][j], rings[i + 1][j], rings[i + 1][j2], rings[i][j2]]
            a = math.pi * (i + 0.5) / seg
            ctr = c + (e1 * math.cos(a) + e2 * math.sin(a)) * R
            mid = sum((mb.v[x] for x in q), Vector()) / 4.0
            nn = (mb.v[q[1]] - mb.v[q[0]]).cross(mb.v[q[3]] - mb.v[q[0]])
            if nn.dot(mid - ctr) < 0:
                q.reverse()
            mb.face(q, [uvf(i, j)] * 4)


def sp_dome(mb, centre, nrm, radius, height, sides, uvf, rings=1, phase=0.0):
    """A low smooth dome on a surface (a rivet, a cabochon, a stud): its base ring on the surface (0.002 proud, no
    underside), rings of shared vertices up to an apex. uvf(local x, local y) -> UV, local in -1..1 over the base."""
    c, nrm = Vector(centre), Vector(nrm).normalized()
    e1, e2 = _basis(nrm)
    levels = []
    for lv in range(rings + 1):
        f = lv / float(rings + 1)
        rr = radius * math.cos(f * math.pi / 2.0)
        hh = 0.002 + height * math.sin(f * math.pi / 2.0)
        ring = []
        for j in range(sides):
            a = phase + math.tau * j / sides
            lx, ly = math.cos(a) * rr / radius, math.sin(a) * rr / radius
            ring.append((mb.vert(c + e1 * (math.cos(a) * rr) + e2 * (math.sin(a) * rr) + nrm * hh), (lx, ly)))
        levels.append(ring)
    apex = mb.vert(c + nrm * (0.002 + height))
    for lv in range(rings):
        lo, hi = levels[lv], levels[lv + 1]
        for j in range(sides):
            j2 = (j + 1) % sides
            mb.face([lo[j][0], lo[j2][0], hi[j2][0], hi[j][0]], [uvf(*lo[j][1]), uvf(*lo[j2][1]), uvf(*hi[j2][1]), uvf(*hi[j][1])])
    top = levels[-1]
    for j in range(sides):
        j2 = (j + 1) % sides
        mb.face([top[j][0], top[j2][0], apex], [uvf(*top[j][1]), uvf(*top[j2][1]), uvf(0.0, 0.0)])


SIDES = {"-x": (-1, 0, 0), "+x": (1, 0, 0), "-y": (0, -1, 0), "+y": (0, 1, 0), "-z": (0, 0, -1), "+z": (0, 0, 1)}


def block(mb, lo, hi, spec, uvf, bevels=None):
    """An axis-aligned block for sp_convex: spec = {side: (rank, k, skip)} for the six sides ("-x" .. "+z"; a side not
    named is skipped, k 0, rank 30: it still bounds the block); bevels = {(side_a, side_b): (size, rank, k)} cut 45
    degree chamfers along those edges. uvf(name, p) -> UV, name a side or "a|b" for a bevel."""
    lo, hi = Vector(lo), Vector(hi)
    faces, ds = [], {}
    for side, nrm in SIDES.items():
        n = Vector(nrm)
        d = n.dot(hi) if sum(nrm) > 0 else n.dot(lo)
        ds[side] = (n, d)
        rank, k, skip = spec.get(side, (30, 0, True))
        faces.append({"n": n, "d": d, "rank": rank, "k": k, "skip": skip, "uv": (lambda nm: (lambda p: uvf(nm, p)))(side)})
    for (sa, sb), (be, rank, k) in (bevels or {}).items():
        na, da = ds[sa]
        nb, db = ds[sb]
        n = (na + nb).normalized()
        d = (da + db - be) / math.sqrt(2.0)
        faces.append({"n": n, "d": d, "rank": rank, "k": k, "skip": False, "uv": (lambda nm: (lambda p: uvf(nm, p)))(sa + "|" + sb)})
    return sp_convex(mb, faces)


def band_prism(mb, a, b, R, U, hw, h, be, uvf, embed=0.03, caps=(None, None), ranks=(5, 4, 3)):
    """A straight bevelled strap from a to b: R across it (half width hw), U out of the surface it lies on (proud h, set
    embed into it), its two outer long edges bevelled be. Faces (sp_convex names): "face", "side+", "side-", "bev+",
    "bev-", caps "cap0" / "cap1" (caps[i] None: no face, the end is hidden in something; else (rank, k)). ranks: face,
    sides, bevels. uvf(name, p, along, across) -> UV with along = studs from a, across = 0..1 over the facet."""
    if abs(be - 2.0 * sp_g) < 2e-3:
        raise RuntimeError("band_prism: a bevel of 2 x WELD_GAP puts the face's cut corner on the side's (a shared position)")
    a, b, R, U = Vector(a), Vector(b), Vector(R).normalized(), Vector(U).normalized()
    T = (b - a).normalized()
    L = (b - a).length
    rf, rs, rb = ranks
    faces = []

    def mk(name, n, p, rank, k, skip=False, across=None):
        n = Vector(n).normalized()
        def f(q, name=name, across=across):
            along = (q - a).dot(T)
            ac = across(q) if across else 0.5
            return uvf(name, q, along, min(max(ac, 0.0), 1.0))
        faces.append({"n": n, "d": n.dot(Vector(p)), "rank": rank, "k": k, "skip": skip, "uv": f})

    rel = lambda q: ((q - a).dot(R), (q - a).dot(U))  # noqa: E731
    mk("face", U, a + U * h, rf, 1, across=lambda q: (rel(q)[0] + hw - be) / (2 * (hw - be)))
    mk("side+", R, a + R * hw, rs, 1, across=lambda q: (rel(q)[1] + embed) / (h - be + embed))
    mk("side-", -R, a - R * hw, rs, 1, across=lambda q: 1.0 - (rel(q)[1] + embed) / (h - be + embed))
    for sgn, nm in ((1, "bev+"), (-1, "bev-")):
        n = (U + R * sgn).normalized()
        d = (U.dot(a + U * h) + (R * sgn).dot(a + R * sgn * hw) - be) / math.sqrt(2.0)
        faces.append({"n": n, "d": d, "rank": rb, "k": 1, "skip": False,
                      "uv": (lambda nm2: (lambda q: uvf(nm2, q, (q - a).dot(T), 0.5)))(nm)})
    mk("bottom", -U, a - U * embed, 30, 0, skip=True)
    for i, (P, n) in enumerate(((a, -T), (b, T))):
        c = caps[i]
        if c is None:
            mk("cap%d" % i, n, P, 31 + i, 0, skip=True)
        else:
            mk("cap%d" % i, n, P, c[0], c[1], across=lambda q: (rel(q)[0] + hw) / (2 * hw))
    return sp_convex(mb, faces)


# Islands of each sheet-4 cell: (x, y, w, h) in pixels from the cell's bottom left. The painters and the meshes share
# these and the stud ranges below, so every painted shadow lands where its geometry is.
ISLES4 = {
    "chest_wood": {
        "front": (4, 4, 300, 152), "end": (310, 4, 190, 152), "lid": (4, 162, 300, 290), "lidend": (310, 162, 190, 86),
        "lock": (310, 254, 100, 106), "hasp": (416, 254, 40, 106), "iron": (462, 254, 38, 50), "rivet": (462, 310, 38, 38),
        "velvet": (310, 366, 100, 86), "grain": (416, 366, 84, 86), "brass": (4, 458, 496, 42),
    },
}

# Chest_Vault_Wood, authored axes (x right, y away from the viewer, z up; origin on the ground under the middle; front
# -y). The plank box, its brass corner posts and bands, the barrel lid (the cutscene chest's silhouette, finer).
CW = {
    "A": 2.2, "B": 1.5, "z0": 0.25, "rim": 2.5, "wall": 0.16, "floor": 1.9,
    "post_in": 0.14, "post_out": 0.08, "post_top": 2.48, "post_be": 0.035,
    "LA": 2.28, "LB": 1.58, "skirt": 2.72, "crown": 3.77, "arc": 12,
    "strap_x": 1.25, "strap_hw": 0.18, "strap_h": 0.1, "lidstrap_h": 0.08, "be": 0.025,
    "rimband": (2.28, 2.48), "baseband": (0.25, 0.45), "band_h": 0.06,
    "hinge": (1.7, 2.5), "barrel_r": 0.1,
    "plate": (0.36, 1.45, 2.25, 0.06), "pane_z": 2.15,
    "hasp": (0.16, 2.14, 2.30, 0.065),
}
BRASS_STUDS = 6.0  # studs one trim island's length covers


def lid_profile(LB, z_lip, z_skirt, z_crown, n):
    """The barrel lid's cross-section (y, z), front to back: front lip, front skirt top, n arc segments over the crown,
    back skirt top, back lip. Returns (points, arc centre z, radius, half angle)."""
    s = z_crown - z_skirt
    R = (LB * LB + s * s) / (2.0 * s)
    zc = z_crown - R
    th = math.asin(LB / R)
    pts = [(-LB, z_lip)]
    for j in range(n + 1):
        ph = -th + 2.0 * th * j / n
        pts.append((R * math.sin(ph), zc + R * math.cos(ph)))
    pts.append((LB, z_lip))
    return pts, zc, R, th


def lid_normals(pts, zc):
    """Outward normals along lid_profile's points: the skirts face front and back, the arc points out from its centre;
    the two creases take the bisector (a band bends over them)."""
    out = []
    m = len(pts)
    for i, (y, z) in enumerate(pts):
        if i == 0:
            out.append((0.0, -1.0, 0.0))
        elif i == m - 1:
            out.append((0.0, 1.0, 0.0))
        else:
            r = Vector((0.0, y, z - zc)).normalized()
            if i == 1:
                r = (r + Vector((0.0, -1.0, 0.0))).normalized()
            elif i == m - 2:
                r = (r + Vector((0.0, 1.0, 0.0))).normalized()
            out.append(tuple(r))
    return out


def lid_run(pts):
    """Arc length along lid_profile from the front lip, per point, and the whole length."""
    run = [0.0]
    for i in range(1, len(pts)):
        run.append(run[-1] + (Vector(pts[i]) - Vector(pts[i - 1])).length)
    return run, run[-1]


def lid_t(y, z, pts, run):
    """A lid-sheet point's distance along the profile (nearest segment), for its UV and its paint."""
    best, bd = 0.0, 1e9
    p = Vector((y, z))
    for i in range(len(pts) - 1):
        a, b = Vector(pts[i]), Vector(pts[i + 1])
        ab = b - a
        f = min(max((p - a).dot(ab) / ab.length_squared, 0.0), 1.0)
        q = a + ab * f
        dist = (p - q).length
        if dist < bd:
            bd, best = dist, run[i] + ab.length * f
    return best


def wood_body(key, pyr):
    c = CW
    A, B, z0, rim, wall = c["A"], c["B"], c["z0"], c["rim"], c["wall"]
    mb = MeshB(key + "_Body")
    mb.part = "Body"
    cell = "chest_wood"
    g = sp_g
    # The plank box: its four walls sit WELD_GAP inside its underside's edge and the rim's outer edge (both keep the
    # corners), the end walls between the front and back walls' planes.
    def box_uv(side, p):
        if side == "-y":
            return iuv(cell, "front", (p.x + A) / (2 * A), (p.z - z0) / (rim - z0))
        if side == "+y":
            return iuv(cell, "front", (A - p.x) / (2 * A), (p.z - z0) / (rim - z0))
        if side == "-x":
            return iuv(cell, "end", (B - p.y) / (2 * B), (p.z - z0) / (rim - z0))
        if side == "+x":
            return iuv(cell, "end", (p.y + B) / (2 * B), (p.z - z0) / (rim - z0))
        return iuv(cell, "grain", (p.x + A) / (2 * A), (p.y + B) / (2 * B))
    block(mb, (-A, -B, z0), (A, B, rim), {"-y": (5, 1, False), "+y": (5, 1, False), "-x": (4, 1, False), "+x": (4, 1, False),
                                         "-z": (20, 0, False), "+z": (21, 0, True)}, box_uv)
    # The rim: the top of the walls, a flat ring the lid closes on (its inner edge overhangs the velvet walls).
    Ai, Bi = A - wall, B - wall
    outer = [(-A, -B), (A, -B), (A, B), (-A, B)]
    inner = [(-Ai, -Bi), (Ai, -Bi), (Ai, Bi), (-Ai, Bi)]
    oid = [mb.vert((x, y, rim)) for x, y in outer]
    iid = [mb.vert((x, y, rim)) for x, y in inner]
    per = 4 * (A + B)
    runs = [0.0, 2 * A, 2 * A + 2 * B, 4 * A + 2 * B, per]
    for k in range(4):
        k2 = (k + 1) % 4
        s0, s1 = runs[k] / per, runs[k + 1] / per
        mb.face((oid[k], oid[k2], iid[k2], iid[k]), (iuv(cell, "grain", s0, 0.0), iuv(cell, "grain", s1, 0.0), iuv(cell, "grain", s1, 1.0), iuv(cell, "grain", s0, 1.0)))
    # The velvet inside: walls pushed WELD_GAP into the wood under the rim's inner edge, each end wall running on behind
    # the front and back walls (concave corners), the floor running under all four.
    fl = c["floor"]
    vel = lambda u, v: iuv(cell, "velvet", u, v)  # noqa: E731
    x1, y1 = Ai + g, Bi + g
    for sy in (-1, 1):  # front and back inner walls, facing in
        y = sy * y1
        q = [(-x1, y, fl), (x1, y, fl), (x1, y, rim), (-x1, y, rim)]
        ids = [mb.vert(p) for p in q]
        uvs = [vel(0.1 + 0.8 * (p[0] + x1) / (2 * x1), 0.1 + 0.5 * (p[2] - fl) / (rim - fl)) for p in q]
        if sy < 0:
            mb.face(ids[::-1], uvs[::-1]) if False else mb.face(ids, uvs)
        else:
            mb.face(ids[::-1], uvs[::-1])
    for sx in (-1, 1):
        x = sx * x1
        q = [(x, -(y1 + g), fl), (x, y1 + g, fl), (x, y1 + g, rim), (x, -(y1 + g), rim)]
        ids = [mb.vert(p) for p in q]
        uvs = [vel(0.1 + 0.8 * (p[1] + y1) / (2 * y1), 0.6 + 0.3 * (p[2] - fl) / (rim - fl)) for p in q]
        if sx > 0:
            mb.face(ids, uvs)
        else:
            mb.face(ids[::-1], uvs[::-1])
    q = [(-(x1 + g), -(y1 + g), fl), (x1 + g, -(y1 + g), fl), (x1 + g, y1 + g, fl), (-(x1 + g), y1 + g, fl)]
    mb.face([mb.vert(p) for p in q], [vel(0.1 + 0.8 * (p[0] + x1) / (2 * x1), 0.1 + 0.8 * (p[1] + y1) / (2 * y1)) for p in q])
    # Brass corner posts, down to the ground as the feet: the two outer faces rank over the bevel between them, the
    # hidden inner faces lowest; the top a cap 0.02 under the rim.
    pin, pout, ptop, pbe = c["post_in"], c["post_out"], c["post_top"], c["post_be"]
    for sx in (-1, 1):
        for sy in (-1, 1):
            xa, xb = sorted((sx * (A - pin), sx * (A + pout)))
            ya, yb = sorted((sy * (B - pin), sy * (B + pout)))
            xo, yo = ("+x" if sx > 0 else "-x"), ("+y" if sy > 0 else "-y")
            xi, yi = ("-x" if sx > 0 else "+x"), ("-y" if sy > 0 else "+y")
            s0 = pyr.uniform(0.0, 0.5)

            def post_uv(nm, p, xa=xa, xb=xb, ya=ya, yb=yb, s0=s0, xo=xo, yo=yo):
                if nm == "+z":
                    return iuv(cell, "brass", s0 + 0.02 * (p.x - xa) / (xb - xa), 0.3 + 0.4 * (p.y - ya) / (yb - ya))
                row = "bev" if "|" in nm else ("face" if nm in (xo, yo) else "edge")
                if nm in ("-y", "+y"):
                    fr = (p.x - xa) / (xb - xa)
                elif nm in ("-x", "+x"):
                    fr = (p.y - ya) / (yb - ya)
                else:
                    fr = 0.5
                return trim_uv(cell, "brass", row, p.z, s0, BRASS_STUDS, fr)
            block(mb, (xa, ya, 0.0), (xb, yb, ptop),
                  {xo: (6, 1, False), yo: (7, 1, False), xi: (2, 1, False), yi: (2, 1, False), "+z": (20, 0, False), "-z": (21, 0, True)},
                  post_uv, bevels={(xo, yo): (pbe, 5, 1), (xo, yi): (pbe, 3, 1), (xi, yo): (pbe, 3, 1)})
    # Brass bands round the rim and the foot, their ends hidden in the posts.
    bh = c["band_h"]
    for (za, zb) in (c["rimband"], c["baseband"]):
        zc_, hw = (za + zb) / 2.0, (zb - za) / 2.0
        for sy in (-1, 1):
            s0 = pyr.uniform(0.0, 0.3)
            band_prism(mb, (-(A - 0.1), sy * B, zc_), ((A - 0.1), sy * B, zc_), (0, 0, 1), (0, sy, 0), hw, bh, 0.02,
                       lambda nm, p, al, ac, s0=s0: trim_uv(cell, "brass", {"face": "face", "bev+": "bev", "bev-": "bev2", "side+": "edge", "side-": "edge2"}.get(nm, "face"), al, s0, BRASS_STUDS, ac), embed=0.02)
        for sx in (-1, 1):
            s0 = pyr.uniform(0.0, 0.3)
            band_prism(mb, (sx * A, -(B - 0.1), zc_), (sx * A, (B - 0.1), zc_), (0, 0, 1), (sx, 0, 0), hw, bh, 0.02,
                       lambda nm, p, al, ac, s0=s0: trim_uv(cell, "brass", {"face": "face", "bev+": "bev", "bev-": "bev2", "side+": "edge", "side-": "edge2"}.get(nm, "face"), al, s0, BRASS_STUDS, ac), embed=0.02)
    # The two straps up the front and the back (they carry on over the lid), proud of the bands.
    sxp, shw, sh, be = c["strap_x"], c["strap_hw"], c["strap_h"], c["be"]
    for sy in (-1, 1):
        for x in (-sxp, sxp):
            s0 = pyr.uniform(0.0, 0.4)
            band_prism(mb, (x, sy * B, z0), (x, sy * B, c["post_top"]), (1, 0, 0), (0, sy, 0), shw, sh, be,
                       lambda nm, p, al, ac, s0=s0: trim_uv(cell, "brass", {"face": "face", "bev+": "bev", "bev-": "bev2", "side+": "edge", "side-": "edge2", "cap1": "face"}.get(nm, "face"), al, s0, BRASS_STUDS, ac),
                       caps=(None, (10, 0)))
    # Rivets: three up each front strap, two on each front post.
    riv = lambda lx, ly: iuv(cell, "rivet", 0.5 + 0.46 * lx, 0.5 + 0.46 * ly)  # noqa: E731
    for x in (-sxp, sxp):
        for z in (0.62, 1.36, 2.1):
            sp_dome(mb, (x, -B - sh + sp_g, z), (0, -1, 0), 0.055, 0.032, 6, riv)
    for sx in (-1, 1):
        for z in (0.62, 2.12):
            sp_dome(mb, (sx * (A - pin + (pin + pout) / 2.0), -B - pout + sp_g, z), (0, -1, 0), 0.05, 0.03, 6, riv)
    # Iron handles on the ends: a plate, two eyes and a D-ring hanging a little out from the wood.
    iro = lambda u, v: iuv(cell, "iron", u, v)  # noqa: E731
    for sx in (-1, 1):
        xo, xi = ("+x" if sx > 0 else "-x"), ("-x" if sx > 0 else "+x")
        xa, xb = sorted((sx * (A - 0.02), sx * (A + 0.05)))

        def plate_uv(nm, p, xa=xa, xb=xb):
            return iro(0.15 + 0.7 * (p.y + 0.36) / 0.72, 0.1 + 0.4 * (p.z - 1.8) / 0.26)
        block(mb, (xa, -0.36, 1.8), (xb, 0.36, 2.06), {xo: (10, 0, False), "-y": (5, 1, False), "+y": (5, 1, False), "-z": (4, 1, False), "+z": (6, 1, False), xi: (30, 0, True)}, plate_uv)
        for ey in (-0.24, 0.24):
            ea, eb = sorted((sx * (A + 0.03), sx * (A + 0.15)))
            block(mb, (ea, ey - 0.045, 1.87), (eb, ey + 0.045, 2.01), {xo: (10, 0, False), "-y": (5, 1, False), "+y": (5, 1, False), "-z": (4, 1, False), "+z": (6, 1, False), xi: (30, 0, True)},
                  lambda nm, p: iro(0.6, 0.8))
        tilt = math.radians(19.0)
        e2 = Vector((sx * math.sin(tilt), 0.0, -math.cos(tilt)))
        R1, R2, r = 0.3, 0.24, 0.045
        top = Vector((sx * (A + 0.11), 0.0, 1.95))
        ctr = top + e2 * R2
        sp_ring(mb, ctr, (0, 1, 0), e2, R1, R2, r, 10, 6, lambda i, j: iro(0.2 + 0.6 * ((i % 5) / 4.0), 0.6 + 0.3 * (j % 2)))
    # Hinge barrels on the back, on the hinge line, under the lid's back lip.
    hy, hz = c["hinge"]
    br = c["barrel_r"]
    for x in (-sxp, sxp):
        n8 = 8
        faces = []
        for j in range(n8):
            a = math.tau * (j + 0.5) / n8
            nrm = Vector((0.0, math.cos(a), math.sin(a)))
            faces.append(F(nrm, Vector((0.0, hy, hz)) + nrm * br, 5, (lambda a2: (lambda p: trim_uv(cell, "brass", "face", (p.x - x + 0.2), 0.8, BRASS_STUDS, 0.5 + 0.4 * math.sin(a2))))(a), k=0, group="barrel"))
        for sgn in (-1, 1):
            faces.append(F((sgn, 0, 0), (x + sgn * 0.2, 0, 0), 3, lambda p: iuv(cell, "rivet", 0.5 + 0.45 * (p.y - hy) / br, 0.5 + 0.45 * (p.z - hz) / br), k=1))
        sp_convex(mb, faces)
    mb.boxes = [((0.0, 0.0, 3.85 / 2.0), (2 * c["LA"], 2 * c["LB"], 3.85))]
    mb.box_names = ["Collision_Body"]
    mb.shadow = True
    lb = c["LB"]
    mb.points = {
        "Hinge": (0.0, hy, hz),
        "Mouth": (0.0, 0.0, rim - 0.1),
        "LockSeat": (0.0, -B, (c["plate"][1] + c["plate"][2]) / 2.0),
        "FxMotes_Wood": (0.0, -lb - 0.04, rim),
        "FxGlint_2": (A + pout - 0.03, -B - pout - 0.02, ptop - 0.05),
    }
    return mb


def wood_lid(key, pyr):
    c = CW
    LA, LB, rim = c["LA"], c["LB"], c["rim"]
    mb = MeshB(key + "_Lid")
    mb.part = "Lid"
    cell = "chest_wood"
    pts, zc, R, th = lid_profile(LB, rim, c["skirt"], c["crown"], c["arc"])
    run, total = lid_run(pts)
    # The lid's core: the underside (velvet), the two skirts, the arc (one smooth group) and the two arched ends.
    def sheet_uv(p):
        return iuv(cell, "lid", (p.x + LA) / (2 * LA), lid_t(p.y, p.z, pts, run) / total)
    faces = [F((0, 0, -1), (0, 0, rim), 20, lambda p: iuv(cell, "velvet", 0.1 + 0.8 * (p.x + LA) / (2 * LA), 0.1 + 0.8 * (p.y + LB) / (2 * LB)), k=0)]
    faces.append(F((0, -1, 0), (0, -LB, 0), 6, sheet_uv, k=1))
    faces.append(F((0, 1, 0), (0, LB, 0), 6, sheet_uv, k=1))
    n = c["arc"]
    for j in range(n):
        a, b = Vector(pts[1 + j]), Vector(pts[2 + j])
        mid = (a + b) / 2.0
        nrm = Vector((0.0, mid.x, mid.y - zc)).normalized()
        faces.append(F(nrm, (0.0, a.x, a.y), 10, sheet_uv, k=0, group="arc"))
    for sx in (-1, 1):
        faces.append(F((sx, 0, 0), (sx * LA, 0, 0), 4, (lambda sx2: (lambda p: iuv(cell, "lidend", (sx2 * p.y + LB) / (2 * LB), (p.z - rim) / (c["crown"] - rim))))(sx), k=1))
    sp_convex(mb, faces)
    normals = lid_normals(pts, zc)
    # Two straps over the lid, in line with the body's.
    shw, h, be = c["strap_hw"], c["lidstrap_h"], c["be"]
    outline = band_outline(shw, h, be)
    rows = BAND_ROWS
    for x in (-c["strap_x"], c["strap_x"]):
        frames = path_frames([(x, y, z) for y, z in pts], normals)
        s0 = pyr.uniform(0.0, 0.2)
        sp_sweep(mb, outline, [True] * 6, frames,
                 lambda k, i, p2, rn, s0=s0, hw=shw: trim_uv(cell, "brass", rows[k], rn, s0, BRASS_STUDS, (p2.x + hw) / (2 * hw) if k in (2, 3, 4) else (p2.y + 0.03) / (h + 0.03)),
                 skip={0})
    # The arched ends' brass frames: a band on the barrel's last 0.24 that wraps the corner and runs 0.2 down the end.
    ew = 0.24
    end_outline = [(ew, -0.03), (ew, 0.07), (0.03, 0.07), (-0.025, 0.015), (-0.025, -0.2), (0.005, -0.2), (0.005, -0.03)]
    # rows: 0 inner step, 1 top, 2 bevel, 3 outer side, 4 underside of the flange, 5 / 6 hidden
    end_rows = {0: "edge", 1: "face", 2: "bev", 3: "face", 4: "edge2", 5: "edge", 6: "edge"}
    for sx in (-1, 1):
        ppts = [(sx * LA, y, z) for y, z in pts]
        nrms = list(normals)
        if sx < 0:
            ppts, nrms = ppts[::-1], nrms[::-1]
        frames = path_frames(ppts, nrms)
        s0 = pyr.uniform(0.0, 0.2)

        def end_uv(k, i, p2, rn, s0=s0):
            if k in (1, 2):
                fr = (ew - p2.x) / ew
            else:
                fr = (p2.y + 0.2) / 0.27
            return trim_uv(cell, "brass", end_rows[k], rn, s0, BRASS_STUDS, fr)
        sp_sweep(mb, end_outline, [True] * 7, frames, end_uv, skip={4, 5, 6})
    # A brass lip along the lid's front and back edges, between the end frames.
    for sy in (-1, 1):
        s0 = pyr.uniform(0.0, 0.3)
        band_prism(mb, (-(LA - 0.2), sy * LB, rim + 0.06), ((LA - 0.2), sy * LB, rim + 0.06), (0, 0, 1), (0, sy, 0), 0.06, 0.035, 0.015,
                   lambda nm, p, al, ac, s0=s0: trim_uv(cell, "brass", {"face": "face", "bev+": "bev", "bev-": "bev2", "side+": "edge", "side-": "edge2"}.get(nm, "face"), al, s0, BRASS_STUDS, ac), embed=0.02)
    # Rivets on the straps: one on the skirt, one on the front shoulder.
    riv = lambda lx, ly: iuv(cell, "rivet", 0.5 + 0.46 * lx, 0.5 + 0.46 * ly)  # noqa: E731
    for x in (-c["strap_x"], c["strap_x"]):
        sp_dome(mb, (x, -LB - h, (rim + c["skirt"]) / 2.0 + 0.03), (0, -1, 0), 0.05, 0.03, 6, riv)
        y, z = pts[3]
        nrm = Vector(normals[3])
        sp_dome(mb, Vector((x, y, z)) + nrm * h, nrm, 0.05, 0.03, 6, riv)
    # The hasp: a brass strap from the lid's front skirt hanging over the lock plate, its tip rounded.
    hw, ztip, zr, ht = c["hasp"]
    ztop = c["skirt"]
    y0, y1 = -LB + 0.02, -LB - ht
    tip = []
    for j in range(5):
        a = math.pi + math.pi * j / 4.0
        tip.append((hw * math.cos(a), zr + hw * math.sin(a)))
    outline = [(hw, zr), (hw, ztop), (-hw, ztop)] + tip[:-1]  # counter-clockwise in (x, z): right side up, top, left side down, the tip
    hasp_uv = lambda p: iuv(cell, "hasp", (p.x + hw) / (2 * hw), (p.z - ztip) / (ztop - ztip))  # noqa: E731
    faces = [F((0, -1, 0), (0, y1, 0), 20, hasp_uv, k=0), F((0, 1, 0), (0, y0, 0), 21, hasp_uv, k=0, skip=True)]
    m = len(outline)
    for k in range(m):
        a, b = Vector(outline[k]), Vector(outline[(k + 1) % m])
        d = (b - a).normalized()
        nrm = Vector((d.y, 0.0, -d.x))
        if (Vector((a.x, 0, a.y)) - Vector((0, 0, zr))).dot(nrm) < 0 and k != 1:
            nrm = -nrm
        top = k == 1
        faces.append(F(nrm, (a.x, 0, a.y), 8 if top else 6, lambda p: trim_uv(cell, "brass", "edge", p.z, 0.7, BRASS_STUDS, (p.y - y1) / (y0 - y1)), k=1, group=None if top else "hasp"))
    sp_convex(mb, faces)
    for z in (ztop - 0.12, zr - 0.02):
        sp_dome(mb, (0.0, y1, z), (0, -1, 0), 0.045, 0.028, 6, riv)
    mb.shadow = True
    mb.points = {
        "FxGlint_1": (-c["strap_x"] + 0.05, pts[4][0] - 0.02, pts[4][1] + h + 0.03),
        "FxGlint_3": (0.05, y1 - 0.03, ztip + 0.32),
    }
    return mb


def wood_lock(key, pyr):
    c = CW
    B = c["B"]
    mb = MeshB(key + "_Lock")
    mb.part = "Lock"
    cell = "chest_wood"
    hw, za, zb, pr = c["plate"]
    ch = 0.08
    outline = [(-hw + ch, za), (hw - ch, za), (hw, za + ch), (hw, zb - ch), (hw - ch, zb), (-hw + ch, zb), (-hw, zb - ch), (-hw, za + ch)]
    yb, yf = -B + 0.02, -B - pr
    lock_uv = lambda p: iuv(cell, "lock", (p.x + hw) / (2 * hw), (p.z - za) / (zb - za))  # noqa: E731
    faces = [F((0, -1, 0), (0, yf, 0), 20, lock_uv, k=0), F((0, 1, 0), (0, yb, 0), 21, lock_uv, k=0, skip=True)]
    for k in range(8):
        a, b = Vector(outline[k]), Vector(outline[(k + 1) % 8])
        d = (b - a).normalized()
        nrm = Vector((d.y, 0.0, -d.x))
        faces.append(F(nrm, (a.x, 0, a.y), 6 if k % 2 == 0 else 5, lambda p: trim_uv(cell, "brass", "edge2", p.x + p.z, 0.55, BRASS_STUDS, (p.y - yf) / (yb - yf)), k=1))
    sp_convex(mb, faces)
    riv = lambda lx, ly: iuv(cell, "rivet", 0.5 + 0.46 * lx, 0.5 + 0.46 * ly)  # noqa: E731
    for x in (-hw + 0.1, hw - 0.1):
        for z in (za + 0.1, zb - 0.1):
            sp_dome(mb, (x, yf, z), (0, -1, 0), 0.04, 0.025, 6, riv)
    # The staple the hasp drops over: a round loop standing out of the plate under the hasp's tip.
    sp_half_ring(mb, (0.0, yf + 0.01, 2.06), (1, 0, 0), (0, -1, 0), 0.13, 0.04, 6, 6, lambda i, j: iuv(cell, "iron", 0.3 + 0.1 * (i % 3), 0.2 + 0.25 * (j % 2)))
    mb.shadow = False
    return mb


def wood_pane(key):
    c = CW
    pane = MeshB(key + "_Spill_Pane", role="pane")
    pane.part = "Spill_Pane"
    pane.neon = True
    pane.neon_colour = "#FFC66B"
    x, y, z = c["A"] - c["wall"] - 0.02, c["B"] - c["wall"] - 0.02, c["pane_z"]
    ids = [pane.vert(p) for p in ((-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z))]
    pane.face(ids, ((0, 0),) * 4)
    pane.light = {"name": "Spill", "range": 8, "brightness": 0.1, "color": "#FFC66B"}
    return pane


@piece("Chest_Vault_Wood", "showpiece", batch=20)
def chest_vault_wood(key, rng, pyr):
    """The Vault's oak chest, 5.0 x 3.85 x 3.6 on its plinth (86, 205, 73), yaw 270: oak planks in brass corner posts
    and bands, a barrel lid with a 12-segment arc, two brass straps over body and lid at x +-1.25, iron D-ring handles on
    the ends, a brass hasp hanging from the lid onto a lock plate with a keyhole and a staple, red velvet inside. Body
    (PrimaryPart), Lid, Lock, Spill_Pane (Neon, PointLight Spill), Collision_Body; Body carries Hinge, Mouth, LockSeat,
    FxMotes_Wood and FxGlint_2, the Lid FxGlint_1 and FxGlint_3. Pivot at the base's middle, front +Z as filed."""
    return [wood_body(key, pyr), wood_lid(key, pyr), wood_lock(key, pyr), wood_pane(key)]


# ─── Sheet 4 painters ───────────────────────────────────────────────────────────
# Each island is painted at its own size with the stud ranges its mesh maps, then the cell's empty pixels take the
# nearest island's colour (dilate), so mips never pull in the background. Painted light stays soft (Roblox adds its own):
# contact shadows where a band, post or plate sits on the planks, a lighter worn edge on every plank, a brighter highlight
# line on every bevel, grime low down.


def isle_xy(iw, ih, x0, x1, y0, y1):
    """Stud coordinates of an island's pixel centres: X across (s), Y up (t), row 0 at the bottom."""
    S, T = grid(iw, ih)
    return x0 + S * (x1 - x0), y0 + T * (y1 - y0)


def near(d, w):
    """1 at distance 0 falling to 0 at w (smooth), for contact shadows."""
    return np.clip(1.0 - np.asarray(d) / w, 0.0, 1.0) ** 2


def planks(rng, pyr, along, across, bounds, stops, grain=1.0, knots=2, worn=0.10, seam="#24140A"):
    """Painted boards: along runs with the grain, across steps over the boards; bounds = board edges (studs, across).
    Each board its own tone and grain; dark seams with a lit top edge on the board below and a shaded bottom edge on
    the board above (light from above); a few knots. Returns (colour, distance to the nearest seam)."""
    h, w = along.shape
    n1 = fbm(rng, w, h, 3, 30, 4)
    n2 = fbm(rng, w, h, 10, 80, 3)
    lo = fbm(rng, w, h, 2, 4, 3)
    idx = np.searchsorted(np.asarray(bounds), across)
    tone = np.zeros_like(along)
    phase = np.zeros_like(along)
    for i in range(len(bounds) + 1):
        tone = np.where(idx == i, pyr.uniform(-0.09, 0.09), tone)
        phase = np.where(idx == i, pyr.uniform(0.0, 10.0), phase)
    wav = np.sin((across * 95.0 + phase + 5.0 * n1 + 1.2 * np.sin(along * 1.3 + phase)) * grain)
    field = 0.66 + 0.07 * wav + 0.3 * (n2 - 0.5) + 0.14 * (lo - 0.5) + tone
    col = ramp(stops, np.clip(field, 0.0, 1.0))
    dmin = np.full_like(along, 9.0)
    for b in bounds:
        d = across - b
        dmin = np.minimum(dmin, np.abs(d))
        col = col * (1.0 - 0.13 * near(np.clip(d, 0, None), 0.07))[..., None]  # the board above: its lower edge in shade
        col = blend(col, col * 1.18 + 0.04, near(np.clip(-d, 0, None), 0.05) * (d < 0))  # the board below: its top edge lit
        col = blend(col, hx(seam), np.exp(-(d / 0.012) ** 2) * 0.92)
    for _ in range(knots):
        kx, ky = pyr.uniform(along.min() + 0.3, along.max() - 0.3), pyr.uniform(across.min() + 0.1, across.max() - 0.1)
        dd = np.hypot((along - kx) / 0.11, (across - ky) / 0.06)
        col = blend(col, hx(stops[0][1]) * 0.75, np.clip(1.2 - dd, 0, 1) * 0.8)
        col = col * (1.0 - 0.12 * np.clip(np.cos(dd * 5.0), 0, 1) * (dd < 2.2))[..., None]
    wear = np.clip((fbm(rng, w, h, 20, 6, 2) - 0.6) * 4.0, 0, 1) * near(dmin, 0.06) * worn * 6.0
    col = blend(col, hx(stops[-1][1]) * 1.12, np.clip(wear, 0, 0.6))
    return col, dmin


OAK_LIFT = 1.22  # the boards' paint, lifted so the shaded mean sits near the spec's #8A5530 (contact shadows and seams take the rest)
LACQUER_LIFT = 1.2
WOOD_STOPS = [(0.0, "#5E3418"), (0.3, "#764422"), (0.6, "#8E5832"), (0.82, "#A86A3A"), (1.0, "#C2844C")]
BRASS = {"dark": "#8C6420", "mid": "#D9A441", "light": "#F7D98B", "hot": "#FFF2C4"}


def paint_brass_trim(iw, ih, rng, pyr, palette=BRASS):
    """The brass trim island: rows (TRIM4) for sides, bevels and broad faces along the member (s). The face has a soft
    sheen down its middle and brushing along it; bevels are the bright highlight lines; sides fall to dark brass."""
    S, T = grid(iw, ih)
    n = fbm(rng, iw, ih, 40, 2, 3)
    pat = fbm(rng, iw, ih, 60, 6, 2)
    col = np.zeros((ih, iw, 3))
    for row, (a, b) in TRIM4.items():
        lo, hi = a - 0.035, b + 0.035
        m = (T >= lo) & (T < hi)
        f = np.clip((T - a) / (b - a), 0, 1)
        if row == "face":
            sheen = np.exp(-((f - 0.42) / 0.3) ** 2)
            v = 0.42 + 0.26 * sheen + 0.1 * (n - 0.5)
            c = ramp([(0.0, palette["dark"]), (0.5, palette["mid"]), (0.85, palette["light"]), (1.0, palette["hot"])], np.clip(v, 0, 1))
            c = c * (0.94 + 0.08 * pat)[..., None]
        elif row in ("bev", "bev2"):
            v = 0.82 + (0.12 if row == "bev" else 0.04) * np.exp(-((f - 0.5) / 0.35) ** 2) + 0.05 * (n - 0.5)
            c = ramp([(0.0, palette["mid"]), (0.6, palette["light"]), (1.0, palette["hot"])], np.clip(v, 0, 1))
        else:
            v = 0.25 + 0.2 * (f if row == "edge" else 1 - f) + 0.08 * (n - 0.5)
            c = ramp([(0.0, palette["dark"]), (1.0, palette["mid"])], np.clip(v, 0, 1))
        col = np.where(m[..., None], c, col)
    specks = np.clip((fbm(rng, iw, ih, 90, 9, 2) - 0.86) * 6.0, 0, 1)
    col = blend(col, hx(palette["dark"]) * 0.8, specks * 0.3)
    for _ in range(18):  # fine scratches along the member
        y = pyr.uniform(0.3, 0.7)
        x0 = pyr.uniform(0, 0.95)
        ln = pyr.uniform(0.01, 0.05)
        m = (np.abs(T - y) < 0.006) & (S > x0) & (S < x0 + ln)
        col = np.where(m[..., None], np.minimum(col * 1.15, 1.0), col)
    return col


def paint_rivet(iw, ih, palette=BRASS):
    """A domed brass rivet head seen from its top: lit from the upper left, a dark rim."""
    S, T = grid(iw, ih)
    X, Y = S * 2 - 1, T * 2 - 1
    r = np.hypot(X, Y)
    lit = np.clip(0.55 + 0.45 * (-X * 0.6 + Y * 0.8) - 0.25 * r, 0, 1)
    col = ramp([(0.0, palette["dark"]), (0.5, palette["mid"]), (0.85, palette["light"]), (1.0, palette["hot"])], lit)
    col = blend(col, hx(palette["hot"]), np.exp(-(((X + 0.3) / 0.22) ** 2 + ((Y - 0.35) / 0.18) ** 2)) * 0.8)
    col = np.where((r > 0.85)[..., None], col * 0.6, col)
    return col


def paint_iron(iw, ih, rng):
    S, T = grid(iw, ih)
    n = fbm(rng, iw, ih, 6, 6, 3)
    col = ramp([(0.0, "#24242C"), (0.5, "#3A3A44"), (1.0, "#5C5C68")], np.clip(0.35 + 0.5 * n + 0.2 * T, 0, 1))
    rust = np.clip((fbm(rng, iw, ih, 12, 12, 2) - 0.72) * 5, 0, 1)
    return blend(col, hx("#5A3A2A"), rust * 0.45)


def paint_velvet(iw, ih, rng, base="#7A1F2B"):
    S, T = grid(iw, ih)
    n = fbm(rng, iw, ih, 4, 4, 4)
    folds = 0.5 + 0.5 * np.sin(S * 9.0 + 3.0 * n)
    edge = np.minimum(np.minimum(S, 1 - S), np.minimum(T, 1 - T))
    v = 0.45 + 0.18 * folds + 0.12 * (n - 0.5) - 0.3 * near(edge, 0.12)
    c = hx(base)
    col = ramp([(0.0, tuple_hex(c * 0.45)), (0.5, base), (1.0, tuple_hex(np.minimum(c * 1.35 + 0.04, 1)))], np.clip(v, 0, 1))
    return col


def tuple_hex(c):
    c = np.clip(np.asarray(c), 0, 1)
    return "#%02X%02X%02X" % tuple(int(round(v * 255)) for v in c)


def dilate_into(canvas, mask, steps=6):
    """Spread island colours into the cell's empty pixels (4-neighbour mean), so mips never sample the background."""
    col, m = canvas.copy(), mask.copy()
    for _ in range(steps):
        acc = np.zeros_like(col)
        cnt = np.zeros(m.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sm = np.roll(m, (dy, dx), axis=(0, 1))
            sc = np.roll(col, (dy, dx), axis=(0, 1))
            acc += sc * sm[..., None]
            cnt += sm
        grow = (~m) & (cnt > 0)
        col[grow] = acc[grow] / cnt[grow][..., None]
        m = m | grow
    return col


def paint_cell4(cell, w, h, painters, back="#5A3A22"):
    canvas = np.ones((h, w, 3)) * hx(back)
    mask = np.zeros((h, w), dtype=bool)
    for name, (x, y, iw, ih) in ISLES4[cell].items():
        rng, pyr = seeded("cell:%s:%s" % (cell, name))
        canvas[y:y + ih, x:x + iw] = np.clip(painters[name](iw, ih, rng, pyr), 0, 1)
        mask[y:y + ih, x:x + iw] = True
    return dilate_into(canvas, mask, 8)


def paint_chest_wood(w, h, rng, pyr):
    c = CW
    A, B, z0, rim = c["A"], c["B"], c["z0"], c["rim"]
    sx, shw = c["strap_x"], c["strap_hw"]
    pin = c["post_in"]

    def front(iw, ih, rng, pyr):
        X, Z = isle_xy(iw, ih, -A, A, z0, rim)
        bounds = [0.25 + 0.45 * k + d for k, d in zip(range(1, 5), (0.01, -0.01, 0.02, 0.0))]
        col, _ = planks(rng, pyr, X, Z, bounds, WOOD_STOPS)
        ao = np.zeros_like(X)
        ao = np.maximum(ao, near(np.clip(c["rimband"][0] - Z, 0, None), 0.16) * 0.55)   # under the rim band
        ao = np.maximum(ao, near(np.clip(Z - c["baseband"][1], 0, None), 0.1) * 0.35)   # over the base band
        for x in (-sx, sx):
            ao = np.maximum(ao, near(np.clip(np.abs(X - x) - shw, 0, None), 0.08) * 0.45)
        ao = np.maximum(ao, near(np.clip(A - pin - np.abs(X), 0, None), 0.1) * 0.5)        # beside the posts
        hw, za, zb, _ = c["plate"]
        dx = np.clip(np.abs(X) - hw, 0, None)
        dz = np.clip(np.maximum(za - Z, Z - zb), 0, None)
        ao = np.maximum(ao, near(np.hypot(dx, dz), 0.09) * 0.5)                             # round the lock plate
        light = 0.92 + 0.12 * (Z - z0) / (rim - z0)
        grime = 1.0 - 0.12 * np.clip((0.9 - Z) / 0.65, 0, 1)
        return col * (OAK_LIFT * light * grime * (1.0 - ao))[..., None]

    def end(iw, ih, rng, pyr):
        Y, Z = isle_xy(iw, ih, -B, B, z0, rim)
        bounds = [0.25 + 0.45 * k + d for k, d in zip(range(1, 5), (-0.01, 0.015, 0.0, -0.02))]
        col, _ = planks(rng, pyr, Y, Z, bounds, WOOD_STOPS, knots=1)
        ao = near(np.clip(c["rimband"][0] - Z, 0, None), 0.16) * 0.55
        ao = np.maximum(ao, near(np.clip(Z - c["baseband"][1], 0, None), 0.1) * 0.35)
        ao = np.maximum(ao, near(np.clip(B - pin - np.abs(Y), 0, None), 0.1) * 0.5)
        dy = np.clip(np.abs(Y) - 0.36, 0, None)
        dz = np.clip(np.maximum(1.8 - Z, Z - 2.06), 0, None)
        ao = np.maximum(ao, near(np.hypot(dy, dz), 0.08) * 0.5)                             # round the handle plate
        ring = np.hypot(Y / 0.32, (Z - 1.66) / 0.26)
        ao = np.maximum(ao, np.clip(1.0 - np.abs(ring - 1.0) / 0.25, 0, 1) ** 2 * 0.35 * (Z < 1.9))  # the ring's shadow
        light = 0.92 + 0.12 * (Z - z0) / (rim - z0)
        return col * (OAK_LIFT * light * (1.0 - ao))[..., None]

    pts, zc, R, th = lid_profile(c["LB"], rim, c["skirt"], c["crown"], c["arc"])
    run, total = lid_run(pts)

    def lid(iw, ih, rng, pyr):
        X, Tt = isle_xy(iw, ih, -c["LA"], c["LA"], 0.0, total)
        s_skirt = run[1]
        arc_len = run[-2] - run[1]
        bounds = [s_skirt] + [s_skirt + arc_len * k / 8.0 for k in range(1, 8)] + [run[-2]]
        col, _ = planks(rng, pyr, X, Tt, bounds, WOOD_STOPS, knots=2)
        # light: the crown and the front shoulder lighter, the skirts and the back darker
        ang = np.clip((Tt - s_skirt) / arc_len, 0, 1) * 2 - 1
        up = np.cos(ang * th)
        light = np.where((Tt > s_skirt) & (Tt < run[-2]), 0.95 + 0.14 * up - 0.05 * np.clip(ang, 0, 1), 0.9)
        ao = np.zeros_like(X)
        for x in (-sx, sx):
            ao = np.maximum(ao, near(np.clip(np.abs(X - x) - shw, 0, None), 0.08) * 0.45)
        ao = np.maximum(ao, near(np.clip(c["LA"] - 0.24 - np.abs(X), 0, None), 0.1) * 0.5)  # beside the end frames
        hw_, ztip, zr, _ = c["hasp"]
        ao = np.maximum(ao, near(np.clip(np.abs(X) - hw_, 0, None), 0.07) * 0.4 * (Tt < s_skirt + 0.05))
        ao = np.maximum(ao, near(np.clip(Tt - 0.12, 0, None), 0.08) * 0.3 * (Tt > 0.12) * (Tt < s_skirt))  # over the lip band
        return col * (OAK_LIFT * light * (1.0 - ao))[..., None]

    def lidend(iw, ih, rng, pyr):
        Y, Z = isle_xy(iw, ih, -c["LB"], c["LB"], rim, c["crown"])
        bounds = [rim + 0.3, rim + 0.62, rim + 0.94]
        col, _ = planks(rng, pyr, Y, Z, bounds, WOOD_STOPS, knots=1)
        r = np.hypot(Y, Z - zc)
        inside = np.where(Z > c["skirt"], R - r, c["LB"] - np.abs(Y))
        ao = near(np.clip(inside - 0.2, 0, None), 0.14) * 0.55
        light = 0.9 + 0.1 * (Z - rim) / (c["crown"] - rim)
        return col * (OAK_LIFT * light * (1.0 - ao))[..., None]

    def lock(iw, ih, rng, pyr):
        hw, za, zb, _ = c["plate"]
        X, Z = isle_xy(iw, ih, -hw, hw, za, zb)
        n = fbm(rng, iw, ih, 5, 5, 3)
        e = np.minimum(np.minimum(X + hw, hw - X), np.minimum(Z - za, zb - Z))
        v = 0.44 + 0.14 * (Z - za) / (zb - za) + 0.08 * (n - 0.5)
        col = ramp([(0.0, BRASS["dark"]), (0.5, BRASS["mid"]), (0.85, BRASS["light"]), (1.0, BRASS["hot"])], np.clip(v, 0, 1))
        bevel = (e < 0.045)
        lit = ((zb - Z) < 0.045) | ((X + hw) < 0.045)
        col = np.where((bevel & lit)[..., None], ramp([(0, BRASS["light"]), (1, BRASS["hot"])], np.clip(0.6 + 0.3 * n, 0, 1)), col)
        col = np.where((bevel & ~lit)[..., None], col * 0.7, col)
        col = np.where(((e > 0.06) & (e < 0.072))[..., None], col * 0.72, col)  # an engraved line inside the bevel
        # the keyhole
        kz = 1.7
        hole = (np.hypot(X, Z - kz) < 0.055) | ((np.abs(X) < 0.022 + 0.012 * (kz - Z) / 0.15) & (Z < kz) & (Z > kz - 0.15))
        ring = (np.hypot(X, Z - kz) < 0.085) & ~hole
        col = np.where(ring[..., None], col * (0.85 + 0.25 * ((Z - kz) < 0))[..., None], col)
        col = np.where(hole[..., None], hx("#1E120A") * (1.0 + 0.4 * ((Z - kz) < -0.02))[..., None], col)
        # shadow under the hasp tip and round the staple's feet
        col = col * (1.0 - 0.35 * near(np.clip(np.abs(X) - 0.16, 0, None) + np.clip(c["hasp"][1] - Z, 0, None), 0.06) * (Z < c["hasp"][1] + 0.02))[..., None]
        for x in (-0.13, 0.13):
            col = col * (1.0 - 0.4 * near(np.hypot(X - x, Z - 2.06), 0.08))[..., None]
        for x in (-hw + 0.1, hw - 0.1):
            for z in (za + 0.1, zb - 0.1):
                col = col * (1.0 - 0.35 * near(np.clip(np.hypot(X - x, Z - z) - 0.04, 0, None), 0.03))[..., None]
        return col

    def hasp(iw, ih, rng, pyr):
        hw, ztip, zr, _ = c["hasp"]
        X, Z = isle_xy(iw, ih, -hw, hw, ztip, c["skirt"])
        n = fbm(rng, iw, ih, 3, 6, 3)
        d_side = hw - np.abs(X)
        d_tip = np.where(Z < zr, hw - np.hypot(X, Z - zr), d_side)
        e = np.minimum(d_side, d_tip)
        v = 0.6 + 0.2 * np.exp(-(X / 0.08) ** 2) + 0.08 * (n - 0.5)
        col = ramp([(0.0, BRASS["dark"]), (0.5, BRASS["mid"]), (0.85, BRASS["light"]), (1.0, BRASS["hot"])], np.clip(v, 0, 1))
        col = np.where((e < 0.03)[..., None], blend(col, hx(BRASS["light"]), 0.5 * (X < 0)[..., None] + 0.0) * (0.8 + 0.3 * (X < 0))[..., None], col)
        for z in (c["skirt"] - 0.12, zr - 0.02):
            col = col * (1.0 - 0.35 * near(np.clip(np.hypot(X, Z - z) - 0.045, 0, None), 0.03))[..., None]
        return col

    def grain(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        n = fbm(rng, iw, ih, 40, 3, 3)
        col = ramp([(0.0, "#6E4226"), (0.5, "#9A6438"), (1.0, "#B47A48")], np.clip(0.45 + 0.4 * (n - 0.5) + 0.2 * np.sin(S * 160), 0, 1))
        return col * (0.85 + 0.15 * (1 - T))[..., None]

    painters = {
        "front": front, "end": end, "lid": lid, "lidend": lidend, "lock": lock, "hasp": hasp,
        "iron": lambda iw, ih, rng, pyr: paint_iron(iw, ih, rng), "rivet": lambda iw, ih, rng, pyr: paint_rivet(iw, ih),
        "velvet": lambda iw, ih, rng, pyr: paint_velvet(iw, ih, rng), "grain": grain,
        "brass": lambda iw, ih, rng, pyr: paint_brass_trim(iw, ih, rng, pyr),
    }
    return paint_cell4("chest_wood", w, h, painters)


PAINTERS["chest_wood"] = paint_chest_wood


ISLES4["chest_gem"] = {
    "front": (4, 4, 300, 132), "end": (310, 4, 190, 132), "lid": (4, 142, 300, 290), "lidend": (310, 142, 190, 80),
    "lock": (310, 228, 96, 108), "hasp": (412, 228, 40, 106), "gem": (458, 228, 42, 42), "cyan": (458, 276, 42, 42),
    "dome": (458, 324, 42, 42), "velvet": (310, 342, 96, 90), "grain": (412, 342, 40, 90), "gold": (4, 458, 496, 42),
}
ISLES4["crest_gem"] = {"facets": (4, 4, 240, 240)}

# Chest_Vault_Gem, authored axes as Chest_Vault_Wood. Purple lacquer panels in a bevelled gold frame on a moulded gold
# skirt and four claw feet; a domed lid with three gold bands set with cyan studs and a gold collet on its crown holding
# the turning Crest; two magenta cabochons in gold bezels flank the hasp and the magenta lock gem.
CG = {
    "SA": 2.8, "SB": 1.95, "feet": 0.35, "skirt_top": 0.62, "skirt_be": 0.12,
    "A": 2.5, "B": 1.66, "rim": 2.8, "wall": 0.16, "floor": 2.2,
    "post_in": 0.14, "post_out": 0.12, "post_top": 2.78, "post_be": 0.04,
    "rail_h": 0.08, "toprail": (2.52, 2.78), "baserail": (0.62, 0.84), "stile_x": 0.66, "stile_hw": 0.1,
    "LA": 2.64, "LB": 1.8, "skirt": 3.06, "crown": 4.32, "arc": 12,
    "band_x": (-1.8, 0.0, 1.8), "band_hw": 0.2, "band_h": 0.08, "be": 0.03,
    "hinge": (1.85, 2.8), "barrel_r": 0.1,
    "plate": (0.4, 1.4, 2.35, 0.06), "pane_z": 2.45,
    "hasp": (0.17, 2.3, 2.46, 0.07),
    "cab_x": 1.5, "cab_z": 1.72, "cab_r": (0.24, 0.3),
    "crest": (0.35, 0.9), "crest_z": 4.4, "collet": (0.2, 0.32, 4.34, 4.6),
}
GOLD = {"dark": "#A97A1E", "mid": "#F2C14E", "light": "#FFE38A", "hot": "#FFF6CF"}


def sp_gem(mb, centre, up, r_girdle, h_crown, h_pav, table, n, uvf, rank0=10, phase=0.0, skip_pav=False, girdle=0.0):
    """A cut gem (sp_convex, every facet hard): an n-sided girdle of radius r_girdle about centre, a crown of n facets up
    h_crown to a table of radius table * r_girdle (0: a point), a pavilion of n facets down h_pav to a point. Facets rank
    in a strict order, so each pair meeting at the culet or the crown's point has a primary. uvf(kind, j, p) -> UV."""
    c, up = Vector(centre), Vector(up).normalized()
    e1, e2 = _basis(up)
    faces = []
    rank = rank0
    if table > 0:
        faces.append(F(up, c + up * h_crown, rank0 + 3 * n + 5, lambda p: uvf("table", 0, p), k=0))
    ring = []
    for j in range(n):
        a = phase + math.tau * (j + 0.5) / n
        ring.append((math.cos(a), math.sin(a)))
    for j in range(n):
        ca, sa = ring[j]
        rad = e1 * ca + e2 * sa
        top_r = r_girdle * table
        # the crown facet: through the girdle edge's middle and the table edge's middle
        p0 = c + rad * (r_girdle * math.cos(math.pi / n)) + up * girdle
        p1 = c + rad * (top_r * math.cos(math.pi / n)) + up * h_crown
        tang = up.cross(rad)
        nrm = (p1 - p0).cross(tang).normalized()
        if nrm.dot(rad) < 0:
            nrm = -nrm
        faces.append(F(nrm, p0, rank0 + 2 * n + j, (lambda jj: (lambda p: uvf("crown", jj, p)))(j), k=1))
        if girdle > 0:
            faces.append(F(rad, c + rad * (r_girdle * math.cos(math.pi / n)), rank0 + n + j, (lambda jj: (lambda p: uvf("girdle", jj, p)))(j), k=1))
        a2 = a + math.pi / n  # the pavilion turned half a step, so no vertex joins four facets
        rad2 = e1 * math.cos(a2) + e2 * math.sin(a2)
        tang2 = up.cross(rad2)
        q0 = c + rad2 * (r_girdle * math.cos(math.pi / n))
        q1 = c - up * h_pav
        nrm2 = (q1 - q0).cross(tang2).normalized()
        if nrm2.dot(rad2) < 0:
            nrm2 = -nrm2
        if not skip_pav:
            faces.append(F(nrm2, q0, rank0 + j, (lambda jj: (lambda p: uvf("pavilion", jj, p)))(j), k=1))
    if skip_pav:  # set into a surface: the girdle's plane bounds it below
        faces.append(F(-up, c, rank0 + 3 * n + 6, lambda p: uvf("table", 0, p), k=0, skip=True))
    return sp_convex(mb, faces)


def gem_body(key, pyr):
    c = CG
    A, B, rim, wall = c["A"], c["B"], c["rim"], c["wall"]
    st = c["skirt_top"]
    mb = MeshB(key + "_Body")
    mb.part = "Body"
    cell = "chest_gem"
    g = sp_g
    gold = lambda row, run, s0, fr: trim_uv(cell, "gold", row, run, s0, BRASS_STUDS, fr)  # noqa: E731
    # The moulded skirt: a gold plinth with a chamfered top and bevelled corners, wider than the body all round.
    SA, SB, fz, sbe = c["SA"], c["SB"], c["feet"], c["skirt_be"]

    def skirt_uv(nm, p):
        if nm == "+z":
            return gold("face", p.x + p.y, 0.1, 0.5)
        along = (p.x + SA) * 0.5 if nm.startswith("-y") or nm.startswith("+y") else (p.y + SB) * 0.5 + 2.9
        if "|" in nm and "+z" in nm:
            return gold("bev", along, 0.05, 0.5)
        if "|" in nm:
            return gold("bev2", p.z, 0.2, 0.5)
        return gold("face", along, 0.05, (p.z - fz) / (st - sbe - fz))
    block(mb, (-SA, -SB, fz), (SA, SB, st), {"-y": (6, 1, False), "+y": (6, 1, False), "-x": (5, 1, False), "+x": (5, 1, False), "+z": (20, 0, False), "-z": (21, 0, True)},
          skirt_uv, bevels={("-y", "+z"): (sbe, 4, 1), ("+y", "+z"): (sbe, 4, 1), ("-x", "+z"): (sbe, 4, 1), ("+x", "+z"): (sbe, 4, 1),
                            ("-x", "-y"): (0.05, 3, 1), ("+x", "-y"): (0.05, 3, 1), ("-x", "+y"): (0.05, 3, 1), ("+x", "+y"): (0.05, 3, 1)})
    # The lacquer box between the skirt and the rim.
    def box_uv(side, p):
        if side == "-y":
            return iuv(cell, "front", (p.x + A) / (2 * A), (p.z - st) / (rim - st))
        if side == "+y":
            return iuv(cell, "front", (A - p.x) / (2 * A), (p.z - st) / (rim - st))
        if side == "-x":
            return iuv(cell, "end", (B - p.y) / (2 * B), (p.z - st) / (rim - st))
        if side == "+x":
            return iuv(cell, "end", (p.y + B) / (2 * B), (p.z - st) / (rim - st))
        return iuv(cell, "grain", 0.5, 0.5)
    block(mb, (-A, -B, st - 0.05), (A, B, rim), {"-y": (5, 1, False), "+y": (5, 1, False), "-x": (4, 1, False), "+x": (4, 1, False),
                                                "-z": (20, 0, True), "+z": (21, 0, True)}, box_uv)
    Ai, Bi = A - wall, B - wall
    outer = [(-A, -B), (A, -B), (A, B), (-A, B)]
    inner = [(-Ai, -Bi), (Ai, -Bi), (Ai, Bi), (-Ai, Bi)]
    oid = [mb.vert((x, y, rim)) for x, y in outer]
    iid = [mb.vert((x, y, rim)) for x, y in inner]
    per = 4 * (A + B)
    runs = [0.0, 2 * A, 2 * A + 2 * B, 4 * A + 2 * B, per]
    for k in range(4):
        k2 = (k + 1) % 4
        s0, s1 = runs[k] / per, runs[k + 1] / per
        mb.face((oid[k], oid[k2], iid[k2], iid[k]), (iuv(cell, "grain", 0.1, s0), iuv(cell, "grain", 0.1, s1), iuv(cell, "grain", 0.9, s1), iuv(cell, "grain", 0.9, s0)))
    fl = c["floor"]
    vel = lambda u, v: iuv(cell, "velvet", u, v)  # noqa: E731
    x1, y1 = Ai + g, Bi + g
    for sy in (-1, 1):
        y = sy * y1
        q = [(-x1, y, fl), (x1, y, fl), (x1, y, rim), (-x1, y, rim)]
        face_toward(mb, q, [vel(0.1 + 0.8 * (p[0] + x1) / (2 * x1), 0.1 + 0.5 * (p[2] - fl) / (rim - fl)) for p in q], (0, -sy, 0))
    for sx in (-1, 1):
        x = sx * x1
        q = [(x, -(y1 + g), fl), (x, y1 + g, fl), (x, y1 + g, rim), (x, -(y1 + g), rim)]
        face_toward(mb, q, [vel(0.1 + 0.8 * (p[1] + y1) / (2 * y1), 0.6 + 0.3 * (p[2] - fl) / (rim - fl)) for p in q], (-sx, 0, 0))
    q = [(-(x1 + g), -(y1 + g), fl), (x1 + g, -(y1 + g), fl), (x1 + g, y1 + g, fl), (-(x1 + g), y1 + g, fl)]
    face_toward(mb, q, [vel(0.1 + 0.8 * (p[0] + x1) / (2 * x1), 0.1 + 0.8 * (p[1] + y1) / (2 * y1)) for p in q], (0, 0, 1))
    # The gold frame: corner posts, a top rail under the rim, a bottom rail on the skirt, two stiles framing the lock.
    pin, pout, ptop, pbe = c["post_in"], c["post_out"], c["post_top"], c["post_be"]
    for sx in (-1, 1):
        for sy in (-1, 1):
            xa, xb = sorted((sx * (A - pin), sx * (A + pout)))
            ya, yb = sorted((sy * (B - pin), sy * (B + pout)))
            xo, yo = ("+x" if sx > 0 else "-x"), ("+y" if sy > 0 else "-y")
            xi, yi = ("-x" if sx > 0 else "+x"), ("-y" if sy > 0 else "+y")
            s0 = pyr.uniform(0.0, 0.5)

            def post_uv(nm, p, xa=xa, xb=xb, ya=ya, yb=yb, s0=s0, xo=xo, yo=yo):
                if nm == "+z":
                    return iuv(cell, "gold", s0, 0.5)
                row = "bev" if "|" in nm else ("face" if nm in (xo, yo) else "edge")
                fr = (p.x - xa) / (xb - xa) if nm in ("-y", "+y") else ((p.y - ya) / (yb - ya) if nm in ("-x", "+x") else 0.5)
                return gold(row, p.z, s0, fr)
            block(mb, (xa, ya, st - 0.02), (xb, yb, ptop),
                  {xo: (6, 1, False), yo: (7, 1, False), xi: (2, 1, False), yi: (2, 1, False), "+z": (20, 0, False), "-z": (21, 0, True)},
                  post_uv, bevels={(xo, yo): (pbe, 5, 1), (xo, yi): (pbe, 3, 1), (xi, yo): (pbe, 3, 1)})
    rh = c["rail_h"]
    rows = {"face": "face", "bev+": "bev", "bev-": "bev2", "side+": "edge", "side-": "edge2", "cap1": "face"}
    for (za, zb) in (c["toprail"], c["baserail"]):
        zc_, hw = (za + zb) / 2.0, (zb - za) / 2.0
        for sy in (-1, 1):
            s0 = pyr.uniform(0.0, 0.3)
            band_prism(mb, (-(A - 0.1), sy * B, zc_), ((A - 0.1), sy * B, zc_), (0, 0, 1), (0, sy, 0), hw, rh, 0.04,
                       lambda nm, p, al, ac, s0=s0: gold(rows.get(nm, "face"), al, s0, ac), embed=0.02)
        for sx in (-1, 1):
            s0 = pyr.uniform(0.0, 0.3)
            band_prism(mb, (sx * A, -(B - 0.1), zc_), (sx * A, (B - 0.1), zc_), (0, 0, 1), (sx, 0, 0), hw, rh, 0.04,
                       lambda nm, p, al, ac, s0=s0: gold(rows.get(nm, "face"), al, s0, ac), embed=0.02)
    for x in (-c["stile_x"], c["stile_x"]):
        s0 = pyr.uniform(0.0, 0.3)
        band_prism(mb, (x, -B, c["baserail"][1] - 0.04), (x, -B, c["toprail"][0] + 0.04), (1, 0, 0), (0, -1, 0), c["stile_hw"], rh - 0.02, 0.025,
                   lambda nm, p, al, ac, s0=s0: gold(rows.get(nm, "face"), al, s0, ac), embed=0.02)
    # Claw feet: a squat gold paw under each corner, two toes forward and out.
    dome = lambda lx, ly: iuv(cell, "dome", 0.5 + 0.46 * lx, 0.5 + 0.46 * ly)  # noqa: E731
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (SA - 0.34), sy * (SB - 0.34)
            n8 = 8
            rings = [(0.27, 0.0), (0.3, 0.1), (0.24, 0.26), (0.16, fz + 0.03)]
            ids = []
            for r_, z_ in rings:
                ids.append([mb.vert((cx + r_ * math.cos(math.tau * j / n8), cy + r_ * math.sin(math.tau * j / n8), z_)) for j in range(n8)])
            for i in range(len(rings) - 1):
                for j in range(n8):
                    j2 = (j + 1) % n8
                    lo, hi = rings[i][0], rings[i + 1][0]
                    uvq = [dome(math.cos(math.tau * jj / n8) * rr / 0.3, math.sin(math.tau * jj / n8) * rr / 0.3) for jj, rr in ((j, lo), (j2, lo), (j2, hi), (j, hi))]
                    mb.face([ids[i][j], ids[i][j2], ids[i + 1][j2], ids[i + 1][j]], uvq)
            for ang in (0.0, 0.7):  # two toes, pointing out of the corner
                a0 = math.atan2(sy, sx) + (ang - 0.35)
                tp = (cx + 0.22 * math.cos(a0), cy + 0.22 * math.sin(a0), 0.09)
                sp_dome(mb, tp, (math.cos(a0) * 0.8, math.sin(a0) * 0.8, 0.6), 0.09, 0.07, 6, dome)
    # Two magenta cabochons in gold bezels on the front panels.
    gem = lambda lx, ly: iuv(cell, "gem", 0.5 + 0.46 * lx, 0.5 + 0.46 * ly)  # noqa: E731
    for x in (-c["cab_x"], c["cab_x"]):
        rx, rz = c["cab_r"]
        ctr = Vector((x, -B - 0.01, c["cab_z"]))
        sp_ring(mb, ctr + Vector((0, -0.02, 0)), (1, 0, 0), (0, 0, 1), rx + 0.02, rz + 0.02, 0.05, 10, 4, lambda i, j: iuv(cell, "dome", 0.25 + 0.5 * ((i % 4) / 3.0), 0.3 + 0.4 * (j % 2)))
        # the stone: an oval dome
        e1, e2, nrm = Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((0, -1, 0))
        levels = []
        for lv, (f, hh) in enumerate(((1.0, 0.002), (0.8, 0.07), (0.45, 0.115))):
            levels.append([mb.vert(ctr + e1 * (rx * f * math.cos(math.tau * j / 12)) + e2 * (rz * f * math.sin(math.tau * j / 12)) + nrm * hh) for j in range(12)])
        apex = mb.vert(ctr + nrm * 0.13)
        luv = lambda f, j: gem(f * math.cos(math.tau * j / 12), f * math.sin(math.tau * j / 12))  # noqa: E731
        fs = (1.0, 0.8, 0.45)
        for lv in range(2):
            for j in range(12):
                j2 = (j + 1) % 12
                face_ids = [levels[lv][j], levels[lv][j2], levels[lv + 1][j2], levels[lv + 1][j]]
                uvs = [luv(fs[lv], j), luv(fs[lv], j2), luv(fs[lv + 1], j2), luv(fs[lv + 1], j)]
                nn = (mb.v[face_ids[1]] - mb.v[face_ids[0]]).cross(mb.v[face_ids[3]] - mb.v[face_ids[0]])
                if nn.dot(nrm) < 0:
                    face_ids.reverse()
                    uvs.reverse()
                mb.face(face_ids, uvs)
        for j in range(12):
            j2 = (j + 1) % 12
            face_ids = [levels[2][j], levels[2][j2], apex]
            uvs = [luv(0.45, j), luv(0.45, j2), gem(0.0, 0.0)]
            nn = (mb.v[face_ids[1]] - mb.v[face_ids[0]]).cross(mb.v[face_ids[2]] - mb.v[face_ids[0]])
            if nn.dot(nrm) < 0:
                face_ids.reverse()
                uvs.reverse()
            mb.face(face_ids, uvs)
    # A gold medallion with a cyan stud on each end panel.
    cyan = lambda kind, j, p: iuv(cell, "cyan", 0.5 + (0.35 if kind == "table" else 0.15) * math.cos(j * 1.3), 0.5 + (0.35 if kind == "table" else 0.15) * math.sin(j * 1.3))  # noqa: E731
    for sx in (-1, 1):
        ctr = Vector((sx * A, 0.0, 1.72))
        sp_ring(mb, ctr + Vector((sx * 0.02, 0, 0)), (0, 1, 0), (0, 0, 1), 0.22, 0.22, 0.045, 8, 4, lambda i, j: iuv(cell, "dome", 0.3 + 0.4 * ((i % 3) / 2.0), 0.3 + 0.4 * (j % 2)))
        sp_gem(mb, ctr + Vector((sx * 0.005, 0, 0)), (sx, 0, 0), 0.15, 0.09, 0.05, 0.55, 6, cyan, skip_pav=True)
    # Hinge barrels.
    hy, hz = c["hinge"]
    br = c["barrel_r"]
    for x in (-1.8, 1.8):
        faces = []
        for j in range(8):
            a = math.tau * (j + 0.5) / 8
            nrm = Vector((0.0, math.cos(a), math.sin(a)))
            faces.append(F(nrm, Vector((0.0, hy, hz)) + nrm * br, 5, (lambda a2: (lambda p: gold("face", p.x + 0.2, 0.8, 0.5 + 0.4 * math.sin(a2))))(a), k=0, group="barrel"))
        for sgn in (-1, 1):
            faces.append(F((sgn, 0, 0), (x + sgn * 0.22, 0, 0), 3, lambda p: iuv(cell, "dome", 0.5 + 0.45 * (p.y - hy) / br, 0.5 + 0.45 * (p.z - hz) / br), k=1))
        sp_convex(mb, faces)
    mb.boxes = [((0.0, 0.0, 4.4 / 2.0), (2 * SA, 2 * SB, 4.4))]
    mb.box_names = ["Collision_Body"]
    mb.shadow = True
    mb.points = {
        "Hinge": (0.0, hy, hz),
        "Mouth": (0.0, 0.0, rim - 0.1),
        "LockSeat": (0.0, -B, (c["plate"][1] + c["plate"][2]) / 2.0),
        "FxMotes_Gem": (0.0, -c["LB"] - 0.04, rim),
        "FxGlint_2": (c["cab_x"] - 0.08, -B - 0.16, c["cab_z"] + 0.1),
    }
    return mb


def gem_lid(key, pyr):
    c = CG
    LA, LB, rim = c["LA"], c["LB"], c["rim"]
    mb = MeshB(key + "_Lid")
    mb.part = "Lid"
    cell = "chest_gem"
    gold = lambda row, run, s0, fr: trim_uv(cell, "gold", row, run, s0, BRASS_STUDS, fr)  # noqa: E731
    pts, zc, R, th = lid_profile(LB, rim, c["skirt"], c["crown"], c["arc"])
    run, total = lid_run(pts)

    def sheet_uv(p):
        return iuv(cell, "lid", (p.x + LA) / (2 * LA), lid_t(p.y, p.z, pts, run) / total)
    faces = [F((0, 0, -1), (0, 0, rim), 20, lambda p: iuv(cell, "velvet", 0.1 + 0.8 * (p.x + LA) / (2 * LA), 0.1 + 0.8 * (p.y + LB) / (2 * LB)), k=0)]
    faces.append(F((0, -1, 0), (0, -LB, 0), 6, sheet_uv, k=1))
    faces.append(F((0, 1, 0), (0, LB, 0), 6, sheet_uv, k=1))
    for j in range(c["arc"]):
        a, b = Vector(pts[1 + j]), Vector(pts[2 + j])
        mid = (a + b) / 2.0
        faces.append(F((0.0, mid.x, mid.y - zc), (0.0, a.x, a.y), 10, sheet_uv, k=0, group="arc"))
    for sx in (-1, 1):
        faces.append(F((sx, 0, 0), (sx * LA, 0, 0), 4, (lambda sx2: (lambda p: iuv(cell, "lidend", (sx2 * p.y + LB) / (2 * LB), (p.z - rim) / (c["crown"] - rim))))(sx), k=1))
    sp_convex(mb, faces)
    normals = lid_normals(pts, zc)
    bhw, h, be = c["band_hw"], c["band_h"], c["be"]
    outline = band_outline(bhw, h, be)
    for x in c["band_x"]:
        frames = path_frames([(x, y, z) for y, z in pts], normals)
        s0 = pyr.uniform(0.0, 0.2)
        sp_sweep(mb, outline, [True] * 6, frames,
                 lambda k, i, p2, rn, s0=s0, hw=bhw: gold(BAND_ROWS[k], rn, s0, (p2.x + hw) / (2 * hw) if k in (2, 3, 4) else (p2.y + 0.03) / (h + 0.03)),
                 skip={0})
    ew = 0.26
    end_outline = [(ew, -0.03), (ew, 0.08), (0.03, 0.08), (-0.025, 0.025), (-0.025, -0.22), (0.005, -0.22), (0.005, -0.03)]
    end_rows = {0: "edge", 1: "face", 2: "bev", 3: "face", 4: "edge2", 5: "edge", 6: "edge"}
    for sx in (-1, 1):
        ppts = [(sx * LA, y, z) for y, z in pts]
        nrms = list(normals)
        if sx < 0:
            ppts, nrms = ppts[::-1], nrms[::-1]
        frames = path_frames(ppts, nrms)
        s0 = pyr.uniform(0.0, 0.2)

        def end_uv(k, i, p2, rn, s0=s0):
            fr = (ew - p2.x) / ew if k in (1, 2) else (p2.y + 0.22) / 0.3
            return gold(end_rows[k], rn, s0, fr)
        sp_sweep(mb, end_outline, [True] * 7, frames, end_uv, skip={4, 5, 6})
    rows = {"face": "face", "bev+": "bev", "bev-": "bev2", "side+": "edge", "side-": "edge2"}
    for sy in (-1, 1):
        s0 = pyr.uniform(0.0, 0.3)
        band_prism(mb, (-(LA - 0.2), sy * LB, rim + 0.07), ((LA - 0.2), sy * LB, rim + 0.07), (0, 0, 1), (0, sy, 0), 0.07, 0.04, 0.018,
                   lambda nm, p, al, ac, s0=s0: gold(rows.get(nm, "face"), al, s0, ac), embed=0.02)
    # Cyan studs on the bands' shoulders (the crown of the middle band holds the collet instead).
    cyan = lambda kind, j, p: iuv(cell, "cyan", 0.5 + (0.32 if kind == "table" else 0.12) * math.cos(j * 1.3), 0.5 + (0.32 if kind == "table" else 0.12) * math.sin(j * 1.3))  # noqa: E731
    studs = []
    for x in c["band_x"]:
        for idx in (3, len(pts) - 4):
            y, z = pts[idx]
            nrm = Vector(normals[idx])
            p = Vector((x, y, z)) + nrm * (h - 0.004)
            sp_gem(mb, p, nrm, 0.11, 0.065, 0.04, 0.5, 6, cyan, skip_pav=True)
            studs.append((p, nrm))
    # The collet on the crown: an octagonal gold cup the Crest stands in.
    r0, r1, za, zb = c["collet"]
    faces = [F((0, 0, 1), (0, 0, zb), 20, lambda p: iuv(cell, "dome", 0.5 + 0.4 * p.x / r1, 0.5 + 0.4 * p.y / r1), k=0),
             F((0, 0, -1), (0, 0, za), 21, lambda p: iuv(cell, "dome", 0.5, 0.5), k=0, skip=True)]
    for j in range(8):
        a = math.tau * (j + 0.5) / 8
        rad = Vector((math.cos(a), math.sin(a), 0.0))
        p0 = rad * (r0 * math.cos(math.pi / 8)) + Vector((0, 0, za))
        p1 = rad * (r1 * math.cos(math.pi / 8)) + Vector((0, 0, zb))
        tang = Vector((0, 0, 1)).cross(rad)
        nrm = (p1 - p0).cross(tang).normalized()
        if nrm.dot(rad) < 0:
            nrm = -nrm
        faces.append(F(nrm, p0, 5 + (j % 2), lambda p, j=j: gold("face" if j % 2 else "bev", p.z * 3 + j * 0.4, 0.1, 0.5), k=1))
    sp_convex(mb, faces)
    # The hasp, as the oak chest's but gold and broader.
    hw, ztip, zr, ht = c["hasp"]
    ztop = c["skirt"]
    y0, y1 = -LB + 0.02, -LB - ht
    tip = [(hw * math.cos(math.pi + math.pi * j / 4.0), zr + hw * math.sin(math.pi + math.pi * j / 4.0)) for j in range(5)]
    outline = [(hw, zr), (hw, ztop), (-hw, ztop)] + tip[:-1]
    hasp_uv = lambda p: iuv(cell, "hasp", (p.x + hw) / (2 * hw), (p.z - ztip) / (ztop - ztip))  # noqa: E731
    faces = [F((0, -1, 0), (0, y1, 0), 20, hasp_uv, k=0), F((0, 1, 0), (0, y0, 0), 21, hasp_uv, k=0, skip=True)]
    m = len(outline)
    for k in range(m):
        a, b = Vector(outline[k]), Vector(outline[(k + 1) % m])
        d = (b - a).normalized()
        faces.append(F((d.y, 0.0, -d.x), (a.x, 0, a.y), 8 if k == 1 else 6, lambda p: gold("edge", p.z, 0.7, (p.y - y1) / (y0 - y1)), k=1, group=None if k == 1 else "hasp"))
    sp_convex(mb, faces)
    sp_gem(mb, (0.0, y1, zr + 0.02), (0, -1, 0), 0.07, 0.04, 0.02, 0.5, 6, cyan, skip_pav=True)
    mb.shadow = True
    sp_, sn = studs[0]
    mb.points = {
        "FxGlint_1": tuple(sp_ + sn * 0.1),
        "FxGlint_4": (0.12, -0.2, zb + 0.02),
    }
    return mb


def gem_lock(key, pyr):
    c = CG
    B = c["B"]
    mb = MeshB(key + "_Lock")
    mb.part = "Lock"
    cell = "chest_gem"
    hw, za, zb, pr = c["plate"]
    ch = 0.12
    outline = [(-hw + ch, za), (hw - ch, za), (hw, za + ch), (hw, zb - ch), (hw - ch, zb), (-hw + ch, zb), (-hw, zb - ch), (-hw, za + ch)]
    yb, yf = -B + 0.02, -B - pr
    lock_uv = lambda p: iuv(cell, "lock", (p.x + hw) / (2 * hw), (p.z - za) / (zb - za))  # noqa: E731
    faces = [F((0, -1, 0), (0, yf, 0), 20, lock_uv, k=0), F((0, 1, 0), (0, yb, 0), 21, lock_uv, k=0, skip=True)]
    for k in range(8):
        a, b = Vector(outline[k]), Vector(outline[(k + 1) % 8])
        d = (b - a).normalized()
        faces.append(F((d.y, 0.0, -d.x), (a.x, 0, a.y), 6 if k % 2 == 0 else 5, lambda p: trim_uv(cell, "gold", "edge2", p.x + p.z, 0.55, BRASS_STUDS, (p.y - yf) / (yb - yf)), k=1))
    sp_convex(mb, faces)
    # The lock gem: a magenta hexagon (as the Chests icon's) on an octagonal gold boss.
    kz = 1.78
    r0, r1, bz = 0.2, 0.16, 0.05
    faces = [F((0, -1, 0), (0, yf - bz, 0), 20, lambda p: iuv(cell, "dome", 0.5 + 0.4 * p.x / r1, 0.5 + 0.4 * (p.z - kz) / r1), k=0),
             F((0, 1, 0), (0, yf + 0.01, 0), 21, lambda p: iuv(cell, "dome", 0.5, 0.5), k=0, skip=True)]
    for j in range(8):
        a = math.tau * (j + 0.5) / 8
        rad = Vector((math.cos(a), 0.0, math.sin(a)))
        p0 = rad * (r0 * math.cos(math.pi / 8)) + Vector((0, yf, kz))
        p1 = rad * (r1 * math.cos(math.pi / 8)) + Vector((0, yf - bz, kz))
        tang = Vector((0, -1, 0)).cross(rad)
        nrm = (p1 - p0).cross(tang).normalized()
        if nrm.dot(rad) < 0:
            nrm = -nrm
        faces.append(F(nrm, p0, 5 + (j % 2), lambda p, j=j: trim_uv(cell, "gold", "bev" if j % 2 else "face", p.x + p.z, 0.3, BRASS_STUDS, 0.5), k=1))
    sp_convex(mb, faces)
    gemuv = lambda kind, j, p: iuv(cell, "gem", 0.5 + (0.3 if kind == "table" else 0.1) * math.cos(j * 1.05 + 0.4), 0.5 + (0.3 if kind == "table" else 0.1) * math.sin(j * 1.05 + 0.4))  # noqa: E731
    sp_gem(mb, (0.0, yf - bz, kz), (0, -1, 0), 0.15, 0.07, 0.03, 0.55, 6, gemuv, skip_pav=True, phase=math.pi / 6)
    sp_half_ring(mb, (0.0, yf + 0.01, 2.2), (1, 0, 0), (0, -1, 0), 0.13, 0.04, 6, 6, lambda i, j: iuv(cell, "dome", 0.3 + 0.1 * (i % 3), 0.3 + 0.2 * (j % 2)))
    mb.shadow = False
    mb.points = {"FxGlint_3": (0.05, yf - bz - 0.09, kz + 0.05)}
    return mb


def gem_crest(key, pyr):
    """The Crest: a faceted magenta crystal 0.7 x 0.9, its pivot (its bounding box's middle) on its own spin axis, which
    stands in the crown's collet. Eight girdle facets; the crown's eight facets turned half a step from them up to a small
    table, the pavilion's turned the other way down to a culet, so every vertex joins three facets and the weld cut never
    meets itself (every facet ranks apart). Each facet its own strip of crest_gem, light and dark in turn."""
    c = CG
    r, H = c["crest"]
    z0 = c["crest_z"]
    mb = MeshB(key + "_Crest")
    mb.part = "Crest"
    mb.pivot_self = True
    cell = "crest_gem"
    n = 8

    def fuv(tier, j, p):
        rel = p - Vector((0.0, 0.0, z0))
        a = (math.atan2(rel.y, rel.x) / math.tau) % 1.0
        col = ((j + {"crown": 0.0, "girdle": 3.0, "pavilion": 5.0, "table": 2.0, "culet": 6.0}[tier]) % n + 0.5) / n
        return iuv(cell, "facets", col + 0.04 * (((a * n) % 1.0) - 0.5) / n * n * 0.25, 0.05 + 0.9 * min(max(rel.z / H, 0.0), 1.0))
    zg0, zg1 = z0 + 0.3 * H, z0 + 0.56 * H
    rg = r * math.cos(math.pi / n)
    faces = [F((0, 0, 1), (0, 0, z0 + H), 200, lambda p: fuv("table", 0, p), k=0),
             F((0, 0, -1), (0, 0, z0 + 0.02), 201, lambda p: fuv("culet", 0, p), k=0)]
    for j in range(n):
        a = math.tau * (j + 0.5) / n
        rad = Vector((math.cos(a), math.sin(a), 0.0))
        faces.append(F(rad, rad * rg, 100 + j, (lambda jj: (lambda p: fuv("girdle", jj, p)))(j), k=1))
        for tier, a2, zr, zt, rt, base in (("crown", a + math.pi / n, zg1, z0 + H, 0.16 * r, 50), ("pavilion", a - math.pi / n, zg0, z0 + 0.02, 0.3 * r, 10)):
            rad2 = Vector((math.cos(a2), math.sin(a2), 0.0))
            tang = Vector((0, 0, 1)).cross(rad2)
            p0 = rad2 * rg + Vector((0, 0, zr))
            p1 = rad2 * rt + Vector((0, 0, zt))
            nrm = (p1 - p0).cross(tang).normalized()
            if nrm.dot(rad2) < 0:
                nrm = -nrm
            faces.append(F(nrm, p0, base + j, (lambda tt, jj: (lambda p: fuv(tt, jj, p)))(tier, j), k=1))
    sp_convex(mb, faces)
    # The cut moves facets by WELD_GAP, not symmetrically: centre the crystal's box on the axis exactly, so the filed
    # part's CFrame (its box's middle) lies on the axis HubShowpieces turns it about.
    xs, ys = [p.x for p in mb.v], [p.y for p in mb.v]
    xform(mb, 0, Matrix.Translation((-(min(xs) + max(xs)) / 2.0, -(min(ys) + max(ys)) / 2.0, 0.0)))
    mb.shadow = False
    return mb


def gem_pane(key):
    c = CG
    pane = MeshB(key + "_Spill_Pane", role="pane")
    pane.part = "Spill_Pane"
    pane.neon = True
    pane.neon_colour = "#C98BFF"
    x, y, z = c["A"] - c["wall"] - 0.02, c["B"] - c["wall"] - 0.02, c["pane_z"]
    ids = [pane.vert(p) for p in ((-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z))]
    pane.face(ids, ((0, 0),) * 4)
    pane.light = {"name": "Spill", "range": 8, "brightness": 0.1, "color": "#C98BFF"}
    return pane


@piece("Chest_Vault_Gem", "showpiece", batch=20)
def chest_vault_gem(key, rng, pyr):
    """The Vault's gem chest, 5.6 x 4.4 x 3.9 (the Crest to 5.3) on its plinth (86, 205, 85), yaw 270: purple lacquer
    panels in a bevelled gold frame on a moulded gold skirt and four claw feet; a domed lid with three gold bands set with
    cyan studs; two magenta cabochons in gold bezels flank a gold hasp and the magenta lock gem; a gold collet on the
    crown holds the Crest, a faceted magenta crystal that turns on its own axis; violet velvet inside. Body (PrimaryPart),
    Lid, Lock, Crest (pivot on its spin axis), Spill_Pane (Neon, PointLight Spill), Collision_Body; Body carries Hinge,
    Mouth, LockSeat, FxMotes_Gem and FxGlint_2, the Lid FxGlint_1 and FxGlint_4, the Lock FxGlint_3."""
    return [gem_body(key, pyr), gem_lid(key, pyr), gem_lock(key, pyr), gem_crest(key, pyr), gem_pane(key)]


LACQUER = [(0.0, "#2E1670"), (0.35, "#4E2AA6"), (0.66, "#6B3FD1"), (1.0, "#9A73F0")]


def lacquer(rng, pyr, along, across, bounds):
    """Purple lacquered boards: the board edges as the oak's, but the grain under a glossy coat (low contrast), so the
    panels read as polished; the reflections are painted per panel."""
    col, dmin = planks(rng, pyr, along, across, bounds, LACQUER, grain=0.6, knots=0, worn=0.0, seam="#1A0C40")
    base = ramp(LACQUER, np.full(along.shape, 0.64))
    return np.clip(blend(base, col, 0.45) * LACQUER_LIFT, 0, 1), dmin


def paint_gem_disc(iw, ih, rng, colour, light, facets=6):
    """A cut stone seen from the front: facet sectors alternating light and dark, a lit table, a white glint."""
    S, T = grid(iw, ih)
    X, Y = S * 2 - 1, T * 2 - 1
    r = np.hypot(X, Y)
    a = np.arctan2(Y, X)
    sector = np.floor((a + math.pi) / (math.tau / facets)).astype(int) % 2
    v = 0.45 + 0.25 * sector + 0.25 * (Y * 0.6 - X * 0.4) - 0.15 * r
    col = ramp([(0.0, tuple_hex(hx(colour) * 0.35)), (0.45, colour), (0.8, light), (1.0, "#FFFFFF")], np.clip(v, 0, 1))
    table = r < 0.42
    col = np.where(table[..., None], ramp([(0.0, colour), (1.0, light)], np.clip(0.55 + 0.4 * (Y - X) * 0.6, 0, 1)), col)
    glint = np.exp(-(((X + 0.25) / 0.16) ** 2 + ((Y - 0.3) / 0.12) ** 2))
    return blend(col, hx("#FFFFFF"), np.clip(glint, 0, 1) * 0.85)


def paint_chest_gem(w, h, rng, pyr):
    c = CG
    A, B, rim, st = c["A"], c["B"], c["rim"], c["skirt_top"]
    pin = c["post_in"]

    def front(iw, ih, rng, pyr):
        X, Z = isle_xy(iw, ih, -A, A, st, rim)
        bounds = [st + 0.42 * k + d for k, d in zip(range(1, 5), (0.02, -0.01, 0.01, 0.0))]
        col, _ = lacquer(rng, pyr, X, Z, bounds)
        refl = np.exp(-((X * 0.35 + Z * 0.9 - 2.2) / 0.28) ** 2) * 0.35 + np.exp(-((X * 0.35 + Z * 0.9 - 1.5) / 0.12) ** 2) * 0.15
        col = blend(col, hx("#B89CF8"), refl)
        ao = near(np.clip(c["toprail"][0] - Z, 0, None), 0.16) * 0.55
        ao = np.maximum(ao, near(np.clip(Z - c["baserail"][1], 0, None), 0.12) * 0.4)
        ao = np.maximum(ao, near(np.clip(A - pin - np.abs(X), 0, None), 0.1) * 0.5)
        ao = np.maximum(ao, near(np.clip(np.abs(np.abs(X) - c["stile_x"]) - c["stile_hw"], 0, None), 0.08) * 0.45)
        rx, rz = c["cab_r"]
        for x in (-c["cab_x"], c["cab_x"]):
            e = np.hypot((X - x) / (rx + 0.07), (Z - c["cab_z"]) / (rz + 0.07))
            ao = np.maximum(ao, np.clip(1.0 - (e - 1.0) / 0.35, 0, 1) ** 2 * 0.45 * (e > 0.9))
        hw, za, zb, _ = c["plate"]
        dx = np.clip(np.abs(X) - hw, 0, None)
        dz = np.clip(np.maximum(za - Z, Z - zb), 0, None)
        ao = np.maximum(ao, near(np.hypot(dx, dz), 0.09) * 0.5)
        light = 0.93 + 0.1 * (Z - st) / (rim - st)
        return col * (light * (1.0 - ao))[..., None]

    def end(iw, ih, rng, pyr):
        Y, Z = isle_xy(iw, ih, -B, B, st, rim)
        bounds = [st + 0.42 * k + d for k, d in zip(range(1, 5), (-0.01, 0.02, 0.0, 0.01))]
        col, _ = lacquer(rng, pyr, Y, Z, bounds)
        col = blend(col, hx("#B89CF8"), np.exp(-((Y * 0.4 + Z * 0.9 - 2.3) / 0.25) ** 2) * 0.3)
        ao = near(np.clip(c["toprail"][0] - Z, 0, None), 0.16) * 0.55
        ao = np.maximum(ao, near(np.clip(Z - c["baserail"][1], 0, None), 0.12) * 0.4)
        ao = np.maximum(ao, near(np.clip(B - pin - np.abs(Y), 0, None), 0.1) * 0.5)
        e = np.hypot(Y, Z - 1.72)
        ao = np.maximum(ao, near(np.clip(e - 0.27, 0, None), 0.08) * 0.5)
        return col * ((0.93 + 0.1 * (Z - st) / (rim - st)) * (1.0 - ao))[..., None]

    pts, zc, R, th = lid_profile(c["LB"], rim, c["skirt"], c["crown"], c["arc"])
    run, total = lid_run(pts)

    def lid(iw, ih, rng, pyr):
        X, Tt = isle_xy(iw, ih, -c["LA"], c["LA"], 0.0, total)
        s_skirt = run[1]
        arc_len = run[-2] - run[1]
        bounds = [s_skirt] + [s_skirt + arc_len * k / 9.0 for k in range(1, 9)] + [run[-2]]
        col, _ = lacquer(rng, pyr, X, Tt, bounds)
        on_arc = (Tt > s_skirt) & (Tt < run[-2])
        ang = np.clip((Tt - s_skirt) / arc_len, 0, 1) * 2 - 1
        up = np.cos(ang * th)
        light = np.where(on_arc, 0.86 + 0.18 * up, 0.84)
        col = blend(col, hx("#C2A8FA"), np.exp(-((ang + 0.28) / 0.1) ** 2) * 0.45 * on_arc)  # the lacquer's reflection on the front shoulder
        ao = np.zeros_like(X)
        for x in c["band_x"]:
            ao = np.maximum(ao, near(np.clip(np.abs(X - x) - c["band_hw"], 0, None), 0.08) * 0.45)
        ao = np.maximum(ao, near(np.clip(c["LA"] - 0.26 - np.abs(X), 0, None), 0.1) * 0.5)
        ao = np.maximum(ao, near(np.clip(np.abs(X) - c["hasp"][0], 0, None), 0.07) * 0.4 * (Tt < s_skirt + 0.05))
        return col * (light * (1.0 - ao))[..., None]

    def lidend(iw, ih, rng, pyr):
        Y, Z = isle_xy(iw, ih, -c["LB"], c["LB"], rim, c["crown"])
        col, _ = lacquer(rng, pyr, Y, Z, [rim + 0.36, rim + 0.74, rim + 1.12])
        r = np.hypot(Y, Z - zc)
        inside = np.where(Z > c["skirt"], R - r, c["LB"] - np.abs(Y))
        ao = near(np.clip(inside - 0.22, 0, None), 0.14) * 0.55
        return col * ((0.9 + 0.1 * (Z - rim) / (c["crown"] - rim)) * (1.0 - ao))[..., None]

    def lock(iw, ih, rng, pyr):
        hw, za, zb, _ = c["plate"]
        X, Z = isle_xy(iw, ih, -hw, hw, za, zb)
        n = fbm(rng, iw, ih, 5, 5, 3)
        ch = 0.12
        ex = np.minimum(X + hw, hw - X)
        ez = np.minimum(Z - za, zb - Z)
        e = np.minimum(np.minimum(ex, ez), (ex + ez - ch) / math.sqrt(2.0))
        v = 0.58 + 0.14 * (Z - za) / (zb - za) + 0.08 * (n - 0.5)
        col = ramp([(0.0, GOLD["dark"]), (0.5, GOLD["mid"]), (0.85, GOLD["light"]), (1.0, GOLD["hot"])], np.clip(v, 0, 1))
        col = np.where((e < 0.05)[..., None], col * (0.75 + 0.45 * (((Z - (za + zb) / 2) - X) > 0))[..., None], col)
        col = np.where(((e > 0.07) & (e < 0.085))[..., None], col * 0.7, col)
        for sgn in (-1, 1):  # engraved scrolls either side of the staple
            cx, cz = sgn * 0.22, 2.06
            rr = np.hypot(X - cx, Z - cz)
            curl = np.abs(rr - 0.05 - 0.02 * np.arctan2(Z - cz, X - cx)) < 0.008
            col = np.where((curl & (rr < 0.1))[..., None], col * 0.72, col)
        col = col * (1.0 - 0.45 * near(np.clip(np.hypot(X, Z - 1.78) - 0.2, 0, None), 0.05))[..., None]
        col = col * (1.0 - 0.35 * near(np.clip(np.abs(X) - c["hasp"][0], 0, None) + np.clip(c["hasp"][1] - Z, 0, None), 0.06) * (Z < c["hasp"][1] + 0.02))[..., None]
        return col

    def hasp(iw, ih, rng, pyr):
        hw, ztip, zr, _ = c["hasp"]
        X, Z = isle_xy(iw, ih, -hw, hw, ztip, c["skirt"])
        n = fbm(rng, iw, ih, 3, 6, 3)
        d_side = hw - np.abs(X)
        e = np.minimum(d_side, np.where(Z < zr, hw - np.hypot(X, Z - zr), d_side))
        v = 0.62 + 0.2 * np.exp(-(X / 0.09) ** 2) + 0.08 * (n - 0.5)
        col = ramp([(0.0, GOLD["dark"]), (0.5, GOLD["mid"]), (0.85, GOLD["light"]), (1.0, GOLD["hot"])], np.clip(v, 0, 1))
        col = np.where((e < 0.03)[..., None], col * (0.8 + 0.35 * (X < 0))[..., None], col)
        return col * (1.0 - 0.4 * near(np.clip(np.hypot(X, Z - zr - 0.02) - 0.075, 0, None), 0.03))[..., None]

    def grain(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        return ramp(LACQUER, np.clip(0.5 + 0.2 * S, 0, 1)) * 0.9

    painters = {
        "front": front, "end": end, "lid": lid, "lidend": lidend, "lock": lock, "hasp": hasp,
        "gem": lambda iw, ih, rng, pyr: paint_gem_disc(iw, ih, rng, "#E040C8", "#FF9BEF"),
        "cyan": lambda iw, ih, rng, pyr: paint_gem_disc(iw, ih, rng, "#4FD6F0", "#BDF4FF"),
        "dome": lambda iw, ih, rng, pyr: paint_rivet(iw, ih, GOLD),
        "velvet": lambda iw, ih, rng, pyr: paint_velvet(iw, ih, rng, "#3B1E6E"), "grain": grain,
        "gold": lambda iw, ih, rng, pyr: paint_brass_trim(iw, ih, rng, pyr, GOLD),
    }
    return paint_cell4("chest_gem", w, h, painters)


def paint_crest_gem(w, h, rng, pyr):
    def facets(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        col = np.zeros((ih, iw, 3))
        n = 8
        cols = np.floor(S * n).astype(int)
        f = S * n - cols
        for j in range(n):
            m = cols == j
            base = 0.35 + 0.35 * ((j * 3) % 5) / 4.0
            v = base + 0.35 * T * (1 if j % 2 else -0.4) + 0.12 * np.sin(f * math.pi)
            c = ramp([(0.0, "#5A0E52"), (0.35, "#B0249C"), (0.65, "#E040C8"), (0.88, "#FF9BEF"), (1.0, "#FFFFFF")], np.clip(v, 0, 1))
            col = np.where(m[..., None], c, col)
        for _ in range(10):
            cx, cy = pyr.uniform(0.05, 0.95), pyr.uniform(0.3, 0.95)
            col = blend(col, hx("#FFFFFF"), np.exp(-(((S - cx) / 0.018) ** 2 + ((T - cy) / 0.03) ** 2)) * 0.9)
        return col
    return paint_cell4("crest_gem", w, h, {"facets": facets}, back="#8A1E7A")


PAINTERS["chest_gem"] = paint_chest_gem
PAINTERS["crest_gem"] = paint_crest_gem


ISLES4["spill_coins"] = {"face": (4, 4, 112, 112), "face2": (124, 4, 112, 112), "rim": (4, 124, 232, 30), "stack": (4, 160, 232, 76)}
ISLES4["spill_gems"] = {"magenta": (4, 4, 72, 72), "cyan": (84, 4, 72, 72), "violet": (164, 4, 72, 72),
                        "velvet": (4, 84, 152, 152), "cord": (164, 84, 72, 152)}


def rest_on_ledge(mb, start):
    """Lift everything made since vertex start so its lowest point sits on the ledge (z 0): nothing hangs below the
    piece's origin, so its bounding box's bottom is the plinth's top."""
    zmin = min(mb.v[i].z for i in range(start, len(mb.v)))
    xform(mb, start, Matrix.Translation((0.0, 0.0, -zmin)))


def sp_coin(mb, cell, centre, up, r, t, isle, phase, rim_from=None, k_rank=0):
    """An eight-sided coin (sp_convex): its face (the top) keeps the outline, the rim's eight facets sit WELD_GAP inside
    and shade round (one group); the underside is not made (it lies on the ledge or on a coin). rim_from: only the rim
    facets whose normals face that way (a flat coin's back half cannot be seen)."""
    c, up = Vector(centre), Vector(up).normalized()
    e1, e2 = _basis(up)
    e1 = e1 * math.cos(phase) + e2 * math.sin(phase)
    e2 = up.cross(e1).normalized()
    faces = [F(up, c + up * t, 20 + k_rank, lambda p: iuv(cell, isle, 0.5 + 0.48 * (p - c).dot(e1) / r, 0.5 + 0.48 * (p - c).dot(e2) / r), k=0),
             F(-up, c, 30 + k_rank, lambda p: iuv(cell, isle, 0.5, 0.5), k=0, skip=True)]
    for j in range(8):
        a = math.tau * (j + 0.5) / 8
        rad = e1 * math.cos(a) + e2 * math.sin(a)
        hide = rim_from is not None and rad.dot(Vector(rim_from)) < -0.3
        faces.append(F(rad, c + rad * (r * math.cos(math.pi / 8)), 10, lambda p, j=j: iuv(cell, "rim", (j + 0.5) / 8.0, 0.5 + 0.4 * ((p - c).dot(up) / t - 0.5)), k=1, group="rim", skip=hide))
    return sp_convex(mb, faces)


@piece("Coin_Spill_Plinth", "prop", batch=20)
def coin_spill_plinth(key, rng, pyr):
    """Gold coins spilled on the oak chest's plinth ledge, 2.2 x 0.5 x 1.0 (world x 1.0 deep toward the door, z 2.2 along
    the ledge when placed at (83.6, 205, 71.4), yaw 270): two short stacks and fifteen eight-sided coins, some flat,
    some leaning on the stacks. Origin on the ledge under the middle, front -y; no collision. FxGlint_1 on the tall
    stack's top coin, FxGlint_2 on a flat coin."""
    mb = MeshB(key)
    cell = "spill_coins"
    r, t = 0.135, 0.04
    # the stacks: one octagonal prism each, its side painted as stacked milled edges
    stacks = [((-0.62, 0.1), 8), ((0.52, 0.16), 5)]
    tops = []
    for (x, y), n in stacks:
        H = n * t
        phase = pyr.uniform(0, 1)
        faces = [F((0, 0, 1), (x, y, H), 20, lambda p, x=x, y=y: iuv(cell, "face", 0.5 + 0.48 * (p.x - x) / r, 0.5 + 0.48 * (p.y - y) / r), k=0),
                 F((0, 0, -1), (x, y, 0.0), 30, lambda p: iuv(cell, "face", 0.5, 0.5), k=0, skip=True)]
        for j in range(8):
            a = phase + math.tau * (j + 0.5) / 8
            rad = Vector((math.cos(a), math.sin(a), 0.0))
            faces.append(F(rad, Vector((x, y, 0)) + rad * (r * math.cos(math.pi / 8)), 10, lambda p, j=j, H=H: iuv(cell, "stack", (j + 0.5) / 8.0, min(p.z / 0.36, 1.0)), k=1, group="stack%d" % n))
        sp_convex(mb, faces)
        tops.append((x, y, H))
    # coins leaning on the stacks
    lean = [((-0.42, 0.06, 0.07), (0.62, 0.15, 0.77), 0.3), ((-0.8, -0.12, 0.07), (-0.55, -0.45, 0.7), 1.1), ((0.72, 0.02, 0.07), (-0.6, -0.1, 0.79), 2.0),
            ((0.34, 0.2, 0.06), (0.75, 0.0, 0.66), 0.7), ((-0.6, 0.12, 0.33), (0.25, -0.2, 0.95), 1.6), ((0.5, 0.18, 0.21), (-0.2, -0.3, 0.93), 2.4)]
    for (cx, cy, cz), up, ph in lean:
        s0 = len(mb.v)
        sp_coin(mb, cell, (cx, cy, cz), up, r, t, "face2" if ph > 1.5 else "face", ph)
        if cz < 0.1:
            rest_on_ledge(mb, s0)
    # coins lying flat on the ledge, a few overlapping (the upper one tipped a little over the lower)
    flat = [(-0.18, -0.22, 0.0, (0, 0, 1)), (0.06, -0.3, 0.0, (0, 0, 1)), (-0.36, -0.32, 0.0, (0, 0, 1)), (0.24, -0.1, 0.0, (0, 0, 1)),
            (0.86, -0.28, 0.0, (0, 0, 1)), (-0.92, 0.22, 0.0, (0, 0, 1)), (-0.06, 0.12, 0.0, (0, 0, 1)), (0.1, -0.16, 0.035, (0.12, -0.08, 0.99)),
            (-0.28, -0.12, 0.03, (-0.1, 0.06, 0.99))]
    for i, (x, y, z, up) in enumerate(flat):
        s0 = len(mb.v)
        sp_coin(mb, cell, (x, y, z), up, r, t, "face" if i % 2 else "face2", pyr.uniform(0, 1), rim_from=(0, -1, 0.3))
        if z == 0.0:
            rest_on_ledge(mb, s0)
    mb.shadow = False
    x, y, H = tops[0]
    mb.points = {"FxGlint_1": (x + 0.05, y - 0.05, H + 0.03), "FxGlint_2": (0.06, -0.3, t + 0.03)}
    return [mb]


@piece("Gem_Spill_Plinth", "prop", batch=20)
def gem_spill_plinth(key, rng, pyr):
    """Cut gems spilled on the gem chest's plinth ledge from a tipped velvet pouch, 2.2 x 0.45 x 1.0 (placed at (83.55,
    205, 86.6), yaw 270): six stones in magenta, cyan and violet, the pouch on its side with its gold cord. Origin on
    the ledge under the middle, front -y; no collision. FxGlint_1 and FxGlint_2 on the two largest stones."""
    mb = MeshB(key)
    cell = "spill_gems"
    # the pouch, lying on its side toward +x (its mouth), a little turned
    s0 = len(mb.v)
    prof = [(0.0, -0.27), (0.19, -0.22), (0.23, -0.04), (0.15, 0.13), (0.09, 0.2), (0.13, 0.27)]
    NS = 7
    rings = []
    for r_, z_ in prof:
        if r_ <= 0:
            rings.append([mb.vert((0, 0, z_))] * NS)
        else:
            rings.append([mb.vert((r_ * math.cos(math.tau * j / NS), r_ * math.sin(math.tau * j / NS), z_)) for j in range(NS)])
    vel = lambda s, t: iuv(cell, "velvet", s, t)  # noqa: E731
    nb = len(prof) - 1.0
    for i in range(len(prof) - 1):
        for j in range(NS):
            j2 = (j + 1) % NS
            a, b, cc, d = rings[i][j], rings[i][j2], rings[i + 1][j2], rings[i + 1][j]
            sa, sb = j / NS * 0.9 + 0.05, (j + 1) / NS * 0.9 + 0.05
            ua, ub = vel(sa, 0.05 + 0.9 * i / nb), vel(sb, 0.05 + 0.9 * i / nb)
            uc, ud = vel(sb, 0.05 + 0.9 * (i + 1) / nb), vel(sa, 0.05 + 0.9 * (i + 1) / nb)
            if a == b:
                mb.face((a, cc, d), (ua, uc, ud))
            else:
                mb.face((a, b, cc, d), (ua, ub, uc, ud))
    neck = Matrix.Translation((0.64, 0.06, 0.19)) @ Matrix.Rotation(math.radians(16.0), 4, "Z") @ Matrix.Rotation(math.radians(-82.0), 4, "Y")
    xform(mb, s0, neck)
    lift = -min(mb.v[i].z for i in range(s0, len(mb.v)))
    neck = Matrix.Translation((0.0, 0.0, lift)) @ neck
    xform(mb, s0, Matrix.Translation((0.0, 0.0, lift)))
    # the pouch's mouth, a dark disc a little inside its lip, and the cord round its neck
    lip = [neck @ Vector((0.11 * math.cos(math.tau * j / NS), 0.11 * math.sin(math.tau * j / NS), 0.255)) for j in range(NS)]
    face_toward(mb, lip, [iuv(cell, "velvet", 0.5 + 0.1 * math.cos(math.tau * j / NS), 0.85) for j in range(NS)], neck.to_3x3() @ Vector((0, 0, 1)))
    ctr = neck @ Vector((0.0, 0.0, 0.19))
    ax1 = (neck.to_3x3() @ Vector((1, 0, 0))).normalized()
    ax2 = (neck.to_3x3() @ Vector((0, 1, 0))).normalized()
    sp_ring(mb, ctr, ax1, ax2, 0.1, 0.1, 0.022, 7, 3, lambda i, j: iuv(cell, "cord", 0.3 + 0.4 * (j / 2.0), 0.1 + 0.8 * i / 7.0))
    # the stones: two round brilliants and four hexagonal cuts, table up, set a little into the ledge
    stones = [((-0.45, -0.12), 0.17, "magenta", 8, 0.2), ((0.08, -0.2), 0.15, "cyan", 8, 1.0), ((-0.12, 0.17), 0.12, "violet", 6, 0.4),
              ((-0.86, 0.12), 0.11, "cyan", 6, 0.9), ((0.3, 0.08), 0.1, "magenta", 6, 0.1), ((-0.72, -0.3), 0.09, "violet", 6, 1.4)]
    glints = []
    for (x, y), rad, col, n, ph in stones:
        tilt = Vector((pyr.uniform(-0.15, 0.15), pyr.uniform(-0.15, 0.15), 1.0)).normalized()
        cz = rad * 0.35
        uvf = (lambda col2: (lambda kind, j, p: iuv(cell, col2, 0.5 + (0.32 if kind == "table" else 0.12) * math.cos(j * 1.1), 0.5 + (0.32 if kind == "table" else 0.12) * math.sin(j * 1.1))))(col)
        s0 = len(mb.v)
        sp_gem(mb, (x, y, cz), tilt, rad, rad * 0.55, rad * 0.6, 0.55, n, uvf, phase=ph, skip_pav=True)
        rest_on_ledge(mb, s0)
        glints.append((x, y, max(mb.v[i].z for i in range(s0, len(mb.v))) + 0.04))
    mb.shadow = False
    mb.points = {"FxGlint_1": glints[0], "FxGlint_2": glints[1]}
    return [mb]


def paint_coin_face(iw, ih, rng, emblem):
    """A gold coin's face: a raised rim, a field and an embossed emblem (a crown or a star), lit from the upper left."""
    S, T = grid(iw, ih)
    X, Y = S * 2 - 1, T * 2 - 1
    r = np.hypot(X, Y)
    a = np.arctan2(Y, X)
    lit = np.clip(0.55 + 0.3 * (Y * 0.8 - X * 0.6), 0, 1)
    col = ramp([(0.0, "#8A5A10"), (0.45, "#D9A030"), (0.8, "#F6D36A"), (1.0, "#FFF0B0")], lit)
    rim = (r > 0.8)
    col = np.where(rim[..., None], ramp([(0.0, "#A87418"), (1.0, "#FFE38A")], np.clip(0.5 + 0.5 * (Y - X) * 0.7 * np.sign(r - 0.9), 0, 1)), col)
    col = np.where(((r > 0.76) & (r < 0.8))[..., None], col * 0.7, col)
    if emblem == "star":
        k = np.cos(5 * a) * 0.18 + 0.38
        shape = r < k
    else:
        band = (Y > -0.32) & (Y < -0.12) & (np.abs(X) < 0.42)
        pts_ = (Y >= -0.12) & (Y < 0.32) & (np.abs(X) < 0.42) & (np.abs(((X + 0.42) / 0.28) % 1.0 - 0.5) * 0.28 * 2 < (0.32 - Y) * 0.55)
        shape = band | pts_
    emb = ramp([(0.0, "#B07A1C"), (1.0, "#FFF2B8")], np.clip(0.5 + 0.6 * (Y * 0.8 - X * 0.6), 0, 1))
    col = np.where(shape[..., None], emb, col)
    edge = shape & ~np.roll(shape, (2, -2), axis=(0, 1))
    col = np.where(edge[..., None], col * 0.65, col)
    return col


def paint_spill_coins(w, h, rng, pyr):
    def rim(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        mill = 0.5 + 0.5 * np.sin(S * iw * 1.6)
        return ramp([(0.0, "#8A5A10"), (0.5, "#C8902A"), (1.0, "#F2CC66")], np.clip(0.3 + 0.35 * mill + 0.3 * T, 0, 1))

    def stack(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        Z = T * 0.36
        k = (Z / 0.04) % 1.0
        n = fbm(rng, iw, ih, 8, 9, 2)
        mill = 0.5 + 0.5 * np.sin(S * iw * 1.4 + np.floor(Z / 0.04) * 1.7)
        v = 0.35 + 0.3 * mill * (k > 0.15) + 0.25 * np.sin(k * math.pi) + 0.1 * n
        col = ramp([(0.0, "#6A4208"), (0.45, "#C8902A"), (0.8, "#F2CC66"), (1.0, "#FFF0B0")], np.clip(v, 0, 1))
        col = np.where((k < 0.12)[..., None], col * 0.45, col)
        return col
    return paint_cell4("spill_coins", w, h, {"face": lambda iw, ih, rng, pyr: paint_coin_face(iw, ih, rng, "crown"),
                                             "face2": lambda iw, ih, rng, pyr: paint_coin_face(iw, ih, rng, "star"),
                                             "rim": rim, "stack": stack}, back="#B08020")


def paint_spill_gems(w, h, rng, pyr):
    def velvet(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        n = fbm(rng, iw, ih, 5, 5, 4)
        folds = 0.5 + 0.5 * np.sin(S * 6.28 * 4 + 2.5 * n)
        v = 0.4 + 0.25 * folds + 0.15 * (n - 0.5) - 0.25 * near(np.abs(T - 0.82), 0.1)
        return ramp([(0.0, "#24103E"), (0.5, "#4E2A86"), (1.0, "#8A64C8")], np.clip(v, 0, 1))

    def cord(iw, ih, rng, pyr):
        S, T = grid(iw, ih)
        twist = 0.5 + 0.5 * np.sin((S * 3 + T * 12) * math.pi)
        return ramp([(0.0, "#8A5A10"), (0.5, "#E0A838"), (1.0, "#FFE38A")], np.clip(0.3 + 0.6 * twist, 0, 1))
    return paint_cell4("spill_gems", w, h, {
        "magenta": lambda iw, ih, rng, pyr: paint_gem_disc(iw, ih, rng, "#E040C8", "#FF9BEF", 8),
        "cyan": lambda iw, ih, rng, pyr: paint_gem_disc(iw, ih, rng, "#4FD6F0", "#BDF4FF", 8),
        "violet": lambda iw, ih, rng, pyr: paint_gem_disc(iw, ih, rng, "#8A4FE0", "#CDB2FF", 6),
        "velvet": velvet, "cord": cord}, back="#3B1E6E")


PAINTERS["spill_coins"] = paint_spill_coins
PAINTERS["spill_gems"] = paint_spill_gems


# ─── Slice 6: the match-map decor (batch 22, sheet 5; architecture-arenas.md section 5, REVISION 2 of 2026-11-07) ────
# Eight decor-only pieces in the Gate S kit style: chunky, bevelled, painted on a fifth sheet of 512 px. None carries a
# Collision box (they are filed CollisionFidelity Box and the arena library makes every part non-solid); the drip's
# crystals are its Neon *_Pane, coloured per row. Every flat face is cut for Roblox's weld (sp_convex, or kept apart by
# WELD_GAP), so tops, rings and panels stay flat after import; rock, cloth, needles and stalactites shade round on
# purpose. Sheet 5's cells are the architecture's rects (CELLS5); each is a hand-laid set of islands (ISLES5) that the
# meshes map by studs, and the painters wrap where a mesh tiles. TARGET5 holds section 5's table: the run stops on any
# piece over its triangle target, any box more than 2% off its size, or an origin that is not where the table says.
# REVISION 2 (Aiden, Gate M: "Use the blocky assets as the base then model assets to place on top. The island as the
# modelled asset doesn't work."): batch 21 (the seven SkyIsle_* meshes) is retired and its number never reused; every
# island body is a block isle, Parts drawn as VoxelService.SetBlock draws the block (section 1a), built by the
# world-builder's library, never a mesh. Sheet 5 lost the five isle cells and was repacked onto 512 px: every cell
# keeps its revision-1 pixel size and painting (the painters are seeded by name), only its place moved, so batch 22's
# geometry is unchanged and only its UVs follow the cells (check_kit22_geometry proves it against REV1_GEOMETRY22).

ATLAS5_PATH = os.path.join(OUT, "world_atlas_5.png")
ATLAS5_PX = 512
KIT5_SINCE = 22  # batch 21 was retired by REVISION 2; sheet 5 starts at batch 22
RETIRED_BATCHES = {21}  # never imported; their manifest rows leave the manifest (check_town_frozen lets them go)
GUTTER5 = 4
CELLS5 = {
    "stand_timber": (4, 4, 248, 184), "mm_bookcase": (260, 4, 248, 184),
    "ruin_stone": (4, 196, 248, 120), "mm_table": (260, 196, 248, 120),
    "pine_snow": (4, 324, 120, 184), "shrine_stone": (132, 324, 120, 120), "mm_shelf": (260, 324, 120, 120),
}
CELLS5_REV1 = {  # revision 1's places on its 1024 sheet (sizes equal CELLS5's), for the UV proof only
    "shrine_stone": (260, 260, 120, 120), "ruin_stone": (388, 260, 248, 120), "stand_timber": (644, 260, 248, 184),
    "pine_snow": (900, 260, 120, 184), "mm_shelf": (4, 388, 120, 120), "mm_table": (132, 388, 248, 120), "mm_bookcase": (388, 388, 248, 184),
}
UPLOADED_CELLS5 = {  # frozen by the Game Master at the upload of world_atlas_5.png on 2026-11-08 (WorldAtlas5)
    "stand_timber": (4, 4, 248, 184), "mm_bookcase": (260, 4, 248, 184),
    "ruin_stone": (4, 196, 248, 120), "mm_table": (260, 196, 248, 120),
    "pine_snow": (4, 324, 120, 184), "shrine_stone": (132, 324, 120, 120), "mm_shelf": (260, 324, 120, 120),
}
check_rects(CELLS5, size=ATLAS5_PX, gutter=GUTTER5)
if set(CELLS5) != set(CELLS5_REV1) or any(CELLS5[k][2:] != CELLS5_REV1[k][2:] for k in CELLS5):
    raise RuntimeError("a sheet-5 cell changed its pixel size or went (REVISION 2 keeps every revision-1 size)")
if set(CELLS5) & (set(CELLS) | set(CELLS2) | set(CELLS3) | set(CELLS4)):
    raise RuntimeError("a cell name is on two sheets: " + ", ".join(sorted(set(CELLS5) & (set(CELLS) | set(CELLS2) | set(CELLS3) | set(CELLS4)))))
if any(CELLS5.get(name) != rect for name, rect in UPLOADED_CELLS5.items()):
    raise RuntimeError("a world_atlas_5.png cell frozen at upload moved or went")


class _UV5(tuple):
    """A UV on world_atlas_5.png (the match-map decor)."""

    __slots__ = ()
    atlas = 5


# Islands of each sheet-5 cell: (x, y, w, h) in pixels from the cell's bottom left.
ISLES5 = {
    "shrine_stone": {"ring": (4, 44, 72, 72), "edge": (4, 4, 72, 34), "drip": (82, 4, 34, 112)},
    "ruin_stone": {"face": (4, 28, 240, 88), "bevel": (4, 4, 240, 18)},
    "stand_timber": {"deck": (4, 128, 240, 52), "trim": (4, 104, 240, 20), "canopy": (4, 54, 240, 46), "panel": (4, 4, 116, 46), "rock": (124, 4, 120, 46)},
    "pine_snow": {"needles": (4, 60, 112, 120), "snow": (4, 24, 112, 32), "bark": (4, 4, 112, 16)},
    "mm_shelf": {"wood": (4, 80, 112, 36), "books": (4, 24, 112, 52), "jar": (4, 4, 112, 16)},
    "mm_table": {"top": (4, 62, 160, 54), "drape": (4, 4, 240, 54)},
    "mm_bookcase": {"books": (4, 64, 240, 116), "spines": (4, 44, 240, 16), "wood": (4, 4, 240, 36)},
}


def iuv5(cell, isle, s, t):
    """A UV on world_atlas_5.png: s, t (0..1) inside island isle of cell (ISLES5), at pixel centres."""
    cx, cy, cw, ch = CELLS5[cell]
    ix, iy, iw, ih = ISLES5[cell][isle]
    s, t = min(max(s, 0.0), 1.0), min(max(t, 0.0), 1.0)
    yb = ATLAS5_PX - (cy + ch)
    return _UV5(((cx + ix + 0.5 + s * (iw - 1)) / ATLAS5_PX, (yb + iy + 0.5 + t * (ih - 1)) / ATLAS5_PX))


def paint_atlas5():
    """Sheet 5 at ATLAS5_PX: paint_atlas's rule (each cell painted at its own size from its name's seed, its edge
    pixels repeated GUTTER5 outward) on the smaller sheet."""
    atlas = np.ones((ATLAS5_PX, ATLAS5_PX, 3)) * hx("#6B5A48")
    for name, (x, y, w, h) in CELLS5.items():
        rng, pyr = seeded("cell:" + name)
        cell = np.clip(PAINTERS[name](w, h, rng, pyr), 0.0, 1.0)
        yb = ATLAS5_PX - (y + h)
        rows = np.clip(np.arange(-GUTTER5, h + GUTTER5), 0, h - 1)
        colsx = np.clip(np.arange(-GUTTER5, w + GUTTER5), 0, w - 1)
        atlas[yb - GUTTER5:yb + h + GUTTER5, x - GUTTER5:x + w + GUTTER5] = cell[np.ix_(rows, colsx)]
    return atlas


def prove_sheet5(new_png, rev1_png):
    """Every cell of the repacked sheet as saved (new_png: its RGB bytes, rows bottom up, png_bytes) holds, pixel for
    pixel, what the same cell held on revision 1's 1024 sheet as saved (rev1_png, or None when that file is gone: the
    first run after the repack overwrites it). File against file, so both went through the same PNG writer. Stops
    the run otherwise."""
    if rev1_png is None or rev1_png.shape[0] != 1024:
        return "revision 1's 1024 sheet is no longer on disk (the repack replaced it); cells painted from their seeds"
    new = new_png
    bad = []
    for name, (x, y, w, h) in CELLS5.items():
        ox, oy = CELLS5_REV1[name][:2]
        a = new[ATLAS5_PX - (y + h):ATLAS5_PX - y, x:x + w]
        b = rev1_png[1024 - (oy + h):1024 - oy, ox:ox + w]
        if not np.array_equal(a, b):
            bad.append("%s (max diff %d)" % (name, int(np.abs(a.astype(int) - b.astype(int)).max())))
    if bad:
        raise RuntimeError("sheet 5 repack changed a cell's pixels: " + ", ".join(bad))
    return "%d cells equal revision 1's pixels exactly (only their places moved)" % len(CELLS5)


def flat_from(mb, f0):
    """Mark every face added since face index f0 as a flat face (check_weld5 measures these)."""
    if not hasattr(mb, "flat"):
        mb.flat = set()
    mb.flat.update(range(f0, len(mb.f)))


def face5(mb, pts, uvs, want):
    """One polygon of new vertices, wound so its normal points along want."""
    ids = [mb.vert(p) for p in pts]
    n = (mb.v[ids[1]] - mb.v[ids[0]]).cross(mb.v[ids[-1]] - mb.v[ids[0]])
    if n.dot(Vector(want)) < 0:
        ids.reverse()
        uvs = list(reversed(uvs))
    mb.face(ids, uvs)
    return ids


def ring_stack(mb, rings, uvf, m=None):
    """Quads between consecutive closed rings listed bottom to top (each a list of positions, counter-clockwise seen
    from above, or one Vector for an apex), shared along and around, so the skin faces out and shades round. The
    island repeats every m vertices around (default once round): uvf(i, s) -> UV, s 0..1 inside one repeat."""
    ids = []
    for ring in rings:
        ids.append(mb.vert(ring) if isinstance(ring, Vector) else [mb.vert(p) for p in ring])
    n = max(len(r) for r in ids if isinstance(r, list))
    m = m or n
    for i in range(len(ids) - 1):
        lo, hi = ids[i], ids[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            sa = (k % m) / float(m)
            sb = sa + 1.0 / m
            if not isinstance(lo, list):
                mb.face((lo, hi[k2], hi[k]), (uvf(i, 0.5 * (sa + sb)), uvf(i + 1, sb), uvf(i + 1, sa)))
            elif not isinstance(hi, list):
                mb.face((lo[k], lo[k2], hi), (uvf(i, sa), uvf(i, sb), uvf(i + 1, 0.5 * (sa + sb))))
            else:
                mb.face((lo[k], lo[k2], hi[k2], hi[k]), (uvf(i, sa), uvf(i, sb), uvf(i + 1, sb), uvf(i + 1, sa)))
    return ids


def resample(pts, n):
    """n points evenly spaced by arc length round a closed polyline."""
    L = [0.0]
    for i in range(1, len(pts) + 1):
        L.append(L[-1] + (pts[i % len(pts)] - pts[i - 1]).length)
    total = L[-1]
    out, j = [], 0
    for k in range(n):
        d = total * k / n
        while L[j + 1] < d:
            j += 1
        f = (d - L[j]) / max(L[j + 1] - L[j], 1e-9)
        out.append(pts[j].lerp(pts[(j + 1) % len(pts)], f))
    return out


def fit_box(pts, W, D):
    """Scale and centre a 2D outline so its bounding box is exactly W x D about the origin."""
    xs, ys = [p.x for p in pts], [p.y for p in pts]
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    sx, sy = W / (max(xs) - min(xs)), D / (max(ys) - min(ys))
    return [Vector(((p.x - cx) * sx, (p.y - cy) * sy)) for p in pts]


def clip2(poly, axis, v, keep_below):
    """Sutherland-Hodgman on a 2D outline against the line coordinate[axis] = v."""
    out = []
    m = len(poly)
    for i in range(m):
        a, b = poly[i], poly[(i + 1) % m]
        da = (a[axis] - v) if keep_below else (v - a[axis])
        db = (b[axis] - v) if keep_below else (v - b[axis])
        if da <= 0.0:
            out.append(a)
        if (da < 0.0 < db) or (db < 0.0 < da):
            out.append(a.lerp(b, da / (da - db)))
    clean = []
    for p in out:
        if not clean or (p - clean[-1]).length > 1e-7:
            clean.append(p)
    if len(clean) > 1 and (clean[0] - clean[-1]).length <= 1e-7:
        clean.pop()
    return clean


def tiled_cap(mb, outline, z, tile, uvf, up=True):
    """A flat face over a 2D outline at height z, cut on a grid of tile = (tx, ty) studs so its island repeats (one
    texture per MeshPart cannot wrap): each cut piece is triangulated and mapped by uvf(s, t) inside its own tile."""
    tx, ty = tile
    xs, ys = [p.x for p in outline], [p.y for p in outline]
    f0 = len(mb.f)
    want = Vector((0.0, 0.0, 1.0 if up else -1.0))
    for i in range(int(math.floor(min(xs) / tx)), int(math.ceil(max(xs) / tx))):
        for j in range(int(math.floor(min(ys) / ty)), int(math.ceil(max(ys) / ty))):
            x0, y0 = i * tx, j * ty
            poly = clip2(outline, 0, x0, False)
            for axis, v, below in ((0, x0 + tx, True), (1, y0, False), (1, y0 + ty, True)):
                if len(poly) >= 3:
                    poly = clip2(poly, axis, v, below)
            if len(poly) < 3 or abs(signed_area(poly)) < 1e-4:
                continue
            ids = [mb.vert((p.x, p.y, z)) for p in poly]
            for a, b, c in geometry.tessellate_polygon([[Vector((p.x, p.y, 0.0)) for p in poly]]):
                tri = [a, b, c]
                n = (mb.v[ids[b]] - mb.v[ids[a]]).cross(mb.v[ids[c]] - mb.v[ids[a]])
                if n.dot(want) < 0:
                    tri = [a, c, b]
                mb.face([ids[q] for q in tri], [uvf((poly[q].x - x0) / tx, (poly[q].y - y0) / ty) for q in tri])
    flat_from(mb, f0)


def cvx(mb, planes):
    """sp_convex over plane rows (normal, point, rank, k, uvf[, skip]); every face it makes is flat."""
    f0 = len(mb.f)
    faces = []
    for row in planes:
        n, p, rank, k, uvf = row[:5]
        faces.append(F(n, p, rank, uvf, k=k, skip=row[5] if len(row) > 5 else False))
    made = sp_convex(mb, faces)
    flat_from(mb, f0)
    return made


def bevel_plane(na, pa, nb, pb, be):
    """The 45-degree chamfer, be studs, along the edge where two perpendicular planes meet: (normal, a point on it)."""
    na, nb = Vector(na).normalized(), Vector(nb).normalized()
    n = (na + nb).normalized()
    d = (na.dot(Vector(pa)) + nb.dot(Vector(pb)) - be) / math.sqrt(2.0)
    return n, n * d


SIDE_AXES = {"+z": (0, 1), "-z": (0, 1), "+y": (0, 2), "-y": (0, 2), "+x": (1, 2), "-x": (1, 2)}


def box_uv(cell, isle, lo, hi, studs, pyr, bevel=None, top_band=None, top_t=False):
    """UVs for a hard_box5 by projection, never wrapping inside a face: each side maps its own stretch of the island
    (a random place where the face fits; a face longer than studs is squeezed in). isle may be a dict {side: isle,
    "*": default}; bevel = (isle, t) for chamfers; top_band = (t0, t1) maps top faces into that band; top_t puts a
    side's top edge at t = 1 (moss on a ruin, the top of a board)."""
    lo, hi = Vector(lo), Vector(hi)
    ext = hi - lo
    offs = {}

    def pick(side):
        return isle.get(side, isle.get("*")) if isinstance(isle, dict) else isle

    def uvf(side, p):
        if side == "be":
            bi, bt = bevel or (pick("*"), 0.5)
            ax = max(range(3), key=lambda i: ext[i])
            return iuv5(cell, bi, 0.03 + 0.94 * (p[ax] - lo[ax]) / max(ext[ax], 1e-6) * min(1.0, ext[ax] / studs[0]), bt)
        a, b = SIDE_AXES[side]
        su, sv = max(studs[0], ext[a]), max(studs[1], ext[b])
        if side not in offs:
            offs[side] = (pyr.uniform(0.0, 1.0 - ext[a] / su), pyr.uniform(0.0, 1.0 - ext[b] / sv))
        ou, ov = offs[side]
        s = ou + (p[a] - lo[a]) / su
        if side == "+z" and top_band:
            return iuv5(cell, pick(side), s, top_band[0] + (top_band[1] - top_band[0]) * (p[b] - lo[b]) / max(ext[b], 1e-6))
        if top_t and side not in ("+z", "-z"):
            return iuv5(cell, pick(side), s, 1.0 - (hi[b] - p[b]) / sv)
        return iuv5(cell, pick(side), s, ov + (p[b] - lo[b]) / sv)
    return uvf


# sp_convex ranks of a block's faces (added to its rank): every pair that can meet differs, so no corner position is
# ever shared (two equal sides under two symmetric chamfers met in one point: the weld bent them 45 degrees).
BOX_RANKS = {"+z": 4, "-x": 1, "+x": 1, "-y": 0, "+y": 0, "-z": -2}


def hard_box5(mb, lo, hi, uvf, bevels=(), be=0.1, skip=(), rot=None, pivot=None, rank=5):
    """An axis-aligned block cut for the weld (every face its own vertices: sp_convex), chamfers on the edges named by
    side pairs ("+x+z", ...), no face on the sides in skip; rot (a 3x3 Matrix) turns it about pivot (default its
    centre) afterwards. uvf(side, p) -> UV, side "-x".."+z" or "be" for a chamfer."""
    lo, hi = Vector(lo), Vector(hi)
    sides = {"-x": (Vector((-1, 0, 0)), lo), "+x": (Vector((1, 0, 0)), hi), "-y": (Vector((0, -1, 0)), lo),
             "+y": (Vector((0, 1, 0)), hi), "-z": (Vector((0, 0, -1)), lo), "+z": (Vector((0, 0, 1)), hi)}
    rows = []
    for name, (n, p) in sides.items():
        rows.append((n, p, rank + BOX_RANKS[name], 0 if name == "+z" else 1, (lambda nm: (lambda q: uvf(nm, q)))(name), name in skip))
    for pair in bevels:
        a, b = pair[:2], pair[2:]
        zb = "z" in a or "z" in b
        # unequal chamfers: two equal ones on adjacent edges meet both sides in one point whatever the ranks
        n, p = bevel_plane(sides[a][0], sides[a][1], sides[b][0], sides[b][1], be * (1.0 if ("x" in pair and zb) else (0.8 if zb else 0.9)))
        r = (3 if "x" in pair else 2) if zb else -1
        rows.append((n, p, rank + r, 1, (lambda q: uvf("be", q))))
    v0 = len(mb.v)
    made = cvx(mb, rows)
    if rot is not None:
        c = Vector(pivot) if pivot is not None else (lo + hi) / 2.0
        for i in range(v0, len(mb.v)):
            mb.v[i] = c + rot @ (mb.v[i] - c)
    return made


def rot_xyz(rx=0.0, ry=0.0, rz=0.0):
    return Matrix.Rotation(math.radians(rz), 3, "Z") @ Matrix.Rotation(math.radians(ry), 3, "Y") @ Matrix.Rotation(math.radians(rx), 3, "X")


# ─── Batch 21: retired (REVISION 2) ─────────────────────────────────────────────
# The seven SkyIsle_* meshes are gone: an island body is a block isle (architecture-arenas section 1a), Parts in
# the blocks' own look that the world-builder's library builds from art/world/arena-isle-shapes.json. The stills
# draw them as cubes (ISLE_SHAPES below); batch 21's code is in git at ac97be0c, its FBX in _archive/2026-11-07.


# ─── Batch 22: shrines, the ruin, the duel stands, the snowy pine, the manor's furniture skins ─────────────────
RING5 = {"half": 2.1, "chamfer": 2.95, "open": 1.5, "h": 0.1, "be": 0.025}


@piece("Shrine_Ring", "prop", batch=22, front="any")
def shrine_ring(key, rng, pyr):
    """A generator's stone ring, 0.1 thin: four carved slabs on the four cells round the pad (|x|, |z| from 1.5 to 2.1,
    their ends on the octagon |x| + |z| = 2.95, so none reaches a corner cell), bevelled along both long edges. The
    origin is its bottom centre: set it 0.02 over the blocks' tops."""
    mb = MeshB(key)
    c = RING5
    h, be, R = c["h"], c["be"], 2.0 * c["half"]
    up = Vector((0, 0, 1))

    def ring_uv(p):
        return iuv5("shrine_stone", "ring", 0.5 + p.x / R, 0.5 + p.y / R)

    def side_uv(nrm):
        tang = Vector(nrm).cross(up)
        return lambda p: iuv5("shrine_stone", "edge", 0.5 + 0.23 * p.dot(tang), 0.15 + 0.6 * p.z / h)

    def bev_uv(p):
        return iuv5("shrine_stone", "edge", 0.5 + 0.23 * p.x, 0.92)

    for q in range(4):
        M = Matrix.Rotation(math.radians(90.0 * q), 3, "Z")
        out_n = M @ Vector((1, 0, 0))
        in_n = -out_n
        ca, cb = (M @ Vector((1, 1, 0))).normalized(), (M @ Vector((1, -1, 0))).normalized()
        rows = [(up, (0, 0, h), 10, 0, ring_uv), (out_n, out_n * c["half"], 5, 1, side_uv(out_n)), (in_n, out_n * c["open"], 5, 1, side_uv(in_n)),
                (ca, ca * (c["chamfer"] / math.sqrt(2.0)), 4, 1, side_uv(ca)), (cb, cb * (c["chamfer"] / math.sqrt(2.0)), 4, 1, side_uv(cb)),
                (Vector((0, 0, -1)), (0, 0, 0), 30, 0, ring_uv, True)]
        for nn, pp in ((out_n, out_n * c["half"]), (in_n, out_n * c["open"])):
            bn, bp = bevel_plane(up, (0, 0, h), nn, pp, be)
            rows.append((bn, bp, 7, 1, bev_uv))
        cvx(mb, rows)
    mb.shadow = False
    return [mb]


def stalactite(mb, pyr, centre, r0, profile, n, uvt=(1.0, 0.0), tilt=(0.0, 0.0), clamp=1.39):
    """A lumpy hanging cone from z 0: profile [(z, radius factor)] top to bottom, the last radius 0 its apex; tilt
    drifts the axis (x, y a stud down). Every vertex is kept within |x|, |y| <= clamp (UndersideHang.MaxHalf 1.4)."""
    rings = []
    zs = [z for z, _ in profile]
    zmin = min(zs)
    for j, (z, f) in enumerate(profile):
        c = Vector((centre[0] - tilt[0] * z, centre[1] - tilt[1] * z, z))
        if f <= 1e-6:
            rings.append(c)
            continue
        ringj = []
        for k in range(n):
            th = math.tau * k / n + (0.35 * j if j else 0.0)
            r = r0 * f * (pyr.uniform(0.88, 1.05) if j else 1.0)
            ringj.append(Vector((max(-clamp, min(clamp, c.x + math.cos(th) * r)), max(-clamp, min(clamp, c.y + math.sin(th) * r)), z)))
        rings.append(ringj)
    ts = list(reversed([uvt[0] + (uvt[1] - uvt[0]) * (z / zmin) for z in zs]))
    ring_stack(mb, list(reversed(rings)), lambda i, s: iuv5("shrine_stone", "drip", s, ts[i]), n)


def crystal(pane, base, tip, half, turn=0.0):
    """A four-sided crystal: a square prism from base (hidden in the stone) toward tip, ending in a point; Neon."""
    base, tip = Vector(base), Vector(tip)
    d = (tip - base).normalized()
    e1, e2 = _basis(d)
    M = Matrix.Rotation(turn, 3, d)
    e1, e2 = M @ e1, M @ e2
    mid = base.lerp(tip, 0.62)
    zero = (0.0, 0.0)
    a = [pane.vert(base + (e1 * math.cos(math.tau * q / 4) + e2 * math.sin(math.tau * q / 4)) * half) for q in range(4)]
    b = [pane.vert(mid + (e1 * math.cos(math.tau * q / 4) + e2 * math.sin(math.tau * q / 4)) * half) for q in range(4)]
    t = pane.vert(tip)
    for q in range(4):
        q2 = (q + 1) % 4
        for poly, ref in (([a[q], a[q2], b[q2], b[q]], base.lerp(mid, 0.5)), ([b[q], b[q2], t], mid.lerp(tip, 0.3))):
            ctr = sum((pane.v[i] for i in poly), Vector()) / len(poly)
            n = (pane.v[poly[1]] - pane.v[poly[0]]).cross(pane.v[poly[-1]] - pane.v[poly[0]])
            if n.dot(ctr - ref) < 0:
                poly = list(reversed(poly))
            pane.face(poly, (zero,) * len(poly))


@piece("Shrine_Drip", "cliff", batch=22, front="any")
def shrine_drip(key, rng, pyr):
    """Crystals of a generator's resource hanging under its pad's column: a lumpy stone stalactite 2.8 across at its
    top (the origin, its top centre: set it under the column's lowest block), two smaller ones beside it, and three
    Neon crystals growing out of their tips, the longest to 7 under the top. Shrine_Drip_Pane takes the row's colour."""
    mb = MeshB(key)
    stalactite(mb, pyr, (0.0, 0.0), 1.39, [(0.0, 1.0), (-0.5, 0.98), (-0.95, 0.84), (-1.05, 0.9), (-1.7, 0.72), (-2.35, 0.58), (-2.45, 0.64), (-3.05, 0.47), (-3.65, 0.33), (-4.3, 0.2), (-5.0, 0.0)], 12)
    f0 = len(mb.f)  # a lid on top, hidden under the block in play but closed from any other view
    lid = [Vector((math.cos(math.tau * k / 12) * 1.33, math.sin(math.tau * k / 12) * 1.33, 0.0)) for k in range(12)]
    face5(mb, lid, [iuv5("shrine_stone", "drip", 0.5 + 0.35 * math.cos(math.tau * k / 12), 0.85 + 0.1 * math.sin(math.tau * k / 12)) for k in range(12)], (0, 0, 1))
    flat_from(mb, f0)
    stalactite(mb, pyr, (0.74, 0.56), 0.56, [(0.0, 1.0), (-0.7, 0.82), (-1.5, 0.55), (-2.2, 0.3), (-2.7, 0.0)], 7, uvt=(1.0, 0.45))
    stalactite(mb, pyr, (-0.7, -0.62), 0.56, [(0.0, 1.0), (-0.8, 0.84), (-1.7, 0.56), (-2.6, 0.3), (-3.2, 0.0)], 7, uvt=(1.0, 0.36), tilt=(-0.04, -0.03))
    mb.shadow = False
    pane = MeshB(key + "_Pane", role="pane")
    pane.neon = True
    pane.neon_colour = "#5AE6E6"
    crystal(pane, (0.0, 0.0, -3.6), (0.03, -0.02, -7.0), 0.34, turn=0.4)
    crystal(pane, (0.76, 0.58, -1.9), (1.14, 0.88, -3.5), 0.17, turn=0.2)
    crystal(pane, (-0.76, -0.67, -2.4), (-1.13, -0.98, -4.15), 0.18, turn=0.7)
    return [mb, pane]


RUIN_BEVELS = ("-x+z", "+x+z", "-y+z", "+y+z", "-x-y", "+x-y", "-x+y", "+x+y")
RUIN_UPPER = ("-x+z", "+x+z", "-y+z", "-x-y", "+x-y")
RUIN_PIER = ("-x+z", "+x+z", "-y+z", "+y+z", "-x-y", "+x-y")


def ruin_block(mb, pyr, lo, hi, bevels=RUIN_BEVELS, be=0.14, rx=0.0, ry=0.0, rz=0.0, skip=("-z",)):
    """One weathered stone of the ruin: its own patch of ruin_stone (moss toward its top edge), chamfered edges."""
    uvf = box_uv("ruin_stone", "face", lo, hi, (10.0, 3.6), pyr, bevel=("bevel", 0.5), top_band=(0.8, 0.98), top_t=True)
    return hard_box5(mb, lo, hi, uvf, bevels=bevels, be=be, skip=skip, rot=rot_xyz(rx, ry, rz) if (rx or ry or rz) else None)


def voussoir(mb, pyr, centre, r0, r1, a0, a1, y0, y1, be=0.1):
    """One wedge stone of an arch in the x-z plane about centre, between angles a0 < a1 (degrees) and radii r0 < r1:
    flat chord faces in and out, radial joints 0.04 apart, front and back; chamfered along its front and back outer edges."""
    cx, cz = centre
    am, half = math.radians((a0 + a1) / 2.0), math.radians((a1 - a0) / 2.0)
    u = Vector((math.cos(am), 0.0, math.sin(am)))
    C = Vector((cx, 0.0, cz))
    n0 = Vector((math.sin(math.radians(a0)), 0.0, -math.cos(math.radians(a0))))
    n1 = Vector((-math.sin(math.radians(a1)), 0.0, math.cos(math.radians(a1))))
    jg = 0.02
    corners = [C + Vector((math.cos(math.radians(a)), 0, math.sin(math.radians(a)))) * r for a in (a0, a1) for r in (r0, r1)]
    lo = Vector((min(p.x for p in corners), y0, min(p.z for p in corners)))
    hi = Vector((max(p.x for p in corners), y1, max(p.z for p in corners)))
    flat = box_uv("ruin_stone", "face", lo, hi, (10.0, 3.6), pyr, bevel=("bevel", 0.5))
    out_p = C + u * r1 * math.cos(half)

    def side(nm):
        return lambda p: flat(nm, p)

    front, back = Vector((0, -1, 0)), Vector((0, 1, 0))
    rows = [(u, out_p, 6, 1, lambda p: flat("+z", p)), (-u, C + u * r0, 6, 1, lambda p: flat("-z", p)),
            (n0, C - n0 * jg, 5, 1, side("-x")), (n1, C - n1 * jg, 5, 1, side("+x")),
            (front, (0, y0, 0), 8, 0, side("-y")), (back, (0, y1, 0), 8, 0, side("+y"))]
    bn, bp = bevel_plane(u, out_p, front, (0, y0, 0), be)  # the front outer edge (the back faces the void)
    rows.append((bn, bp, 7, 1, lambda p: flat("be", p)))
    cvx(mb, rows)


@piece("Ruin_Arch", "landmark", batch=22)
def ruin_arch(key, rng, pyr):
    """A ruined stone arch 14 wide, 16 tall and 5 deep, front +Z: a cracked threshold of three slabs, two piers of
    four weathered courses under moulded imposts, a nine-stone arch with a proud keystone, the left shoulder standing
    to a broken tower top at 16, the right one fallen to a tipped block, a broken lintel stub and two fallen stones.
    Origin on the ground at its middle; every face is cut for the weld."""
    mb = MeshB(key)
    j = lambda a: pyr.uniform(-a, a)  # noqa: E731
    top4 = ("-x+z", "+x+z", "-y+z", "+y+z")
    ruin_block(mb, pyr, (-7.0, -2.5, 0.0), (-2.45, 2.5, 0.62), bevels=top4, be=0.12, rz=j(1.2))
    ruin_block(mb, pyr, (-2.35, -2.3, 0.07), (2.55, 2.35, 0.48), bevels=("-y+z", "+y+z"), be=0.1, ry=1.6, rz=j(2.0))
    ruin_block(mb, pyr, (2.65, -2.5, 0.0), (7.0, 2.5, 0.6), bevels=top4, be=0.12, rz=j(1.2))
    for sgn in (-1, 1):
        x0, x1 = (3.5, 6.3) if sgn > 0 else (-6.3, -3.5)
        for z0, z1 in ((0.6, 2.4), (2.4, 4.2), (4.2, 6.0), (6.0, 7.8)):
            dx, dy = j(0.07), j(0.06)
            ruin_block(mb, pyr, (x0 + dx, -1.5 + dy, z0), (x1 + dx, 1.5 + dy, z1 - 0.02), bevels=RUIN_PIER, rz=j(2.2), be=0.13)
        ruin_block(mb, pyr, (x0 - 0.3, -1.78, 7.8), (x1 + 0.3, 1.78, 8.5), bevels=("-x+z", "+x+z", "-y+z", "+y+z"), be=0.11)
    for k in range(9):
        a0, a1 = 180.0 - 20.0 * (k + 1), 180.0 - 20.0 * k
        key_stone = k == 4
        voussoir(mb, pyr, (0.0, 8.5), 3.5, 5.45 if key_stone else 5.0, a0, a1, -1.62 if key_stone else -1.5, 1.62 if key_stone else 1.5)
    ruin_block(mb, pyr, (-6.5, -1.25, 8.5), (-3.45, 1.25, 10.7), bevels=RUIN_UPPER, be=0.12, rz=j(1.5))
    ruin_block(mb, pyr, (-6.45, -1.25, 10.7), (-3.55, 1.25, 13.0), bevels=RUIN_UPPER, be=0.12, rz=j(1.5))
    ruin_block(mb, pyr, (-6.7, -1.4, 13.0), (1.25, 1.4, 14.2), bevels=RUIN_UPPER, be=0.14, rz=0.8)
    ruin_block(mb, pyr, (-6.85, -1.5, 14.2), (-3.4, 1.5, 15.2), bevels=RUIN_UPPER, be=0.14, rz=4.0)
    ruin_block(mb, pyr, (-6.4, -1.15, 15.2), (-4.55, 1.2, 15.97), bevels=top4, be=0.12, rz=-6.0, rx=3.0)
    ruin_block(mb, pyr, (3.45, -1.25, 8.5), (6.5, 1.25, 10.4), bevels=RUIN_UPPER, be=0.12, rz=j(1.5))
    ruin_block(mb, pyr, (4.1, -1.1, 10.45), (6.2, 1.15, 11.75), bevels=RUIN_UPPER, be=0.12, rz=9.0, ry=-11.0)
    ruin_block(mb, pyr, (1.35, -1.3, 13.05), (2.7, 1.3, 13.95), bevels=RUIN_UPPER, be=0.12, ry=-9.0, rz=3.0)
    ruin_block(mb, pyr, (2.4, -2.2, 0.07), (4.1, -0.95, 1.15), be=0.14, rz=24.0, rx=-5.0)
    ruin_block(mb, pyr, (-1.9, 0.75, 0.47), (-0.85, 1.75, 1.05), be=0.1, rz=-17.0, ry=6.0)
    return [mb]


# Stand_Tiers_24: authored x across, y 0 (the front edge, the first tier's floor) back to 9, z up. Three tiers of
# benches under a striped canopy on timber posts, on legs over a floating rock foot.
STAND_DECKS = [(0.0, 0.0, 3.0), (1.5, 3.0, 6.0), (3.0, 6.0, 9.0)]  # (floor z, y from, y to)
STAND_CANOPY = ((9.0, 12.0), (0.0, 10.1))  # (y, z) of its back and front edges


def timber(mb, pyr, lo, hi, isle="trim", studs=(8.0, 2.0), **kw):
    """A board or post of the stands, mapped along its length on stand_timber."""
    uvf = box_uv("stand_timber", isle, lo, hi, studs, pyr, bevel=("trim", 0.85))
    return hard_box5(mb, lo, hi, uvf, **kw)


def sloped_member(mb, a, b, w, h, uvf):
    """A straight rectangular timber from a to b (a rafter, a beam, a brace), every face its own vertices."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    R = d.cross(Vector((0, 0, 1)))
    if R.length < 1e-4:
        R = Vector((1, 0, 0))
    R.normalize()
    U = R.cross(d).normalized()
    cvx(mb, [(U, a + U * h / 2, 8, 0, uvf), (-U, a - U * h / 2, 5, 1, uvf), (R, a + R * w / 2, 6, 1, uvf), (-R, a - R * w / 2, 6, 1, uvf),
             (d, b, 4, 1, uvf), (-d, a, 4, 1, uvf)])


@piece("Stand_Tiers_24", "landmark", batch=22)
def stand_tiers_24(key, rng, pyr):
    """Timber stands for the duelling floor, 24 wide: three tiers of benches stepping up and back 9 from the front
    edge (the origin, at the first tier's floor), stepped side panels, a back rail, a cream-and-gold striped canopy
    with a scalloped valance on eight posts, and under it all legs and braces on a floating rock foot to 9 below."""
    mb = MeshB(key)
    xs = [(-11.7, -3.9), (-3.9, 3.9), (3.9, 11.7)]
    for zf, y0, y1 in STAND_DECKS:
        for x0, x1 in xs:
            timber(mb, pyr, (x0, y0, zf - 0.3), (x1, y1, zf), isle={"+z": "deck", "*": "trim"}, studs=(8.0, 3.0), bevels=("-y+z",), be=0.06, skip=("-z", "+y", "-x", "+x"))
            timber(mb, pyr, (x0 + 0.05, y0 + 1.55, zf + 0.72), (x1 - 0.05, y0 + 2.6, zf + 0.9), bevels=("-y+z",), be=0.05, skip=("-z", "+y"))
            timber(mb, pyr, (x0 + 0.05, y0 + 1.6, zf), (x1 - 0.05, y0 + 1.75, zf + 0.72), skip=("-z", "+z", "+y", "-x", "+x"))
    for (zl, _a, _b), (zh, y0, _c) in zip(STAND_DECKS, STAND_DECKS[1:]):  # risers
        for x0, x1 in xs:
            timber(mb, pyr, (x0, y0 - 0.12, zl), (x1, y0, zh - 0.3), skip=("-z", "+z", "+y", "-x", "+x"))
    for x0, x1 in xs:  # the front fascia under the first tier
        timber(mb, pyr, (x0, 0.0, -1.55), (x1, 0.16, -0.3), skip=("-z", "+z", "+y", "-x", "+x"))
    for sgn in (-1, 1):  # stepped side panels, one block per tier
        xa, xb = (11.7, 12.0) if sgn > 0 else (-12.0, -11.7)
        for zf, y0, y1 in STAND_DECKS:
            timber(mb, pyr, (xa, y0, -1.55), (xb, y1, zf + 1.05), isle="panel", studs=(4.5, 6.0), bevels=(("+x+z",) if sgn > 0 else ("-x+z",)), be=0.07, skip=("-z",))
    for x0, x1 in xs:  # the back rail
        timber(mb, pyr, (x0, 8.75, 3.0), (x1, 9.0, 5.3), isle="panel", studs=(4.5, 6.0), bevels=("-y+z",), be=0.06, skip=("-z", "+y", "-x", "+x"))
    (yb, zb), (yf, zfr) = STAND_CANOPY
    trim_run = lambda p: iuv5("stand_timber", "trim", 0.02 + 0.96 * min(1.0, abs(p.y) / 9.5), 0.3)  # noqa: E731
    for x in (-11.35, -5.7, 0.0, 5.7, 11.35):
        timber(mb, pyr, (x - 0.18, 8.42, 3.0), (x + 0.18, 8.78, zb - 0.32), studs=(9.0, 1.0), skip=("-z", "+z"))
        sloped_member(mb, (x, 8.95, zb - 0.22), (x, 0.05, zfr - 0.22), 0.3, 0.26, trim_run)
    for x in (-11.35, 0.0, 11.35):
        timber(mb, pyr, (x - 0.17, 0.18, 0.0), (x + 0.17, 0.52, zfr - 0.36), studs=(10.0, 1.0), skip=("-z", "+z"))
    # The canopy: eight stripes, cream and gold, each a sheet with its underside BACK_GAP below; a scalloped valance.
    back, front = Vector((0.0, yb, zb)), Vector((0.0, yf, zfr))
    slope = (front - back).normalized()
    nrm = Vector((0.0, -slope.z, slope.y))
    if nrm.z < 0:
        nrm = -nrm
    for k in range(8):
        x0, x1 = -12.0 + 3.0 * k, -12.0 + 3.0 * (k + 1)
        s0, s1 = (0.02, 0.46) if k % 2 == 0 else (0.54, 0.98)
        quad = [Vector((x0, yb, zb)), Vector((x1, yb, zb)), Vector((x1, yf, zfr)), Vector((x0, yf, zfr))]
        uvs = [iuv5("stand_timber", "canopy", s0, 1.0), iuv5("stand_timber", "canopy", s1, 1.0), iuv5("stand_timber", "canopy", s1, 0.2), iuv5("stand_timber", "canopy", s0, 0.2)]
        face5(mb, quad, uvs, nrm)
        face5(mb, [p - nrm * BACK_GAP for p in quad], uvs, -nrm)
        flap = [Vector((x0, yf, zfr)), Vector((x1, yf, zfr)), Vector((x1, yf, zfr - 0.55)), Vector(((x0 + x1) / 2, yf, zfr - 0.9)), Vector((x0, yf, zfr - 0.55))]
        fuv = [iuv5("stand_timber", "canopy", s0, 0.18), iuv5("stand_timber", "canopy", s1, 0.18), iuv5("stand_timber", "canopy", s1, 0.06), iuv5("stand_timber", "canopy", (s0 + s1) / 2, 0.0), iuv5("stand_timber", "canopy", s0, 0.06)]
        face5(mb, flap, fuv, (0, -1, 0))
        face5(mb, [p + Vector((0, BACK_GAP, 0)) for p in flap], fuv, (0, 1, 0))
    # Under the tiers: legs on the rock, cross beams and braces.
    for x in (-11.0, 0.0, 11.0):
        for y, ztop in ((0.55, -0.3), (4.5, 1.2), (8.45, 2.7)):
            timber(mb, pyr, (x - 0.2, y - 0.2, -3.35), (x + 0.2, y + 0.2, ztop), studs=(8.0, 1.0), skip=("-z", "+z"))
    beam_run = lambda p: iuv5("stand_timber", "trim", 0.02 + 0.96 * (p.x + 12.0) / 24.0, 0.7)  # noqa: E731
    for y in (0.55, 4.5, 8.45):
        sloped_member(mb, (-11.9, y, -1.35), (11.9, y, -1.35), 0.3, 0.34, beam_run)
    for xa, xb in ((-11.0, 0.0), (0.0, 11.0)):
        sloped_member(mb, (xa + 0.2, 0.32, -3.2), (xb - 0.2, 0.32, -0.55), 0.22, 0.24, beam_run)
    # The rock foot: a flat top under the legs, then a lumpy mass to 9 below the first tier's floor.
    n = 14
    top = []
    for k in range(n):
        th = math.tau * k / n
        c, s = math.cos(th), math.sin(th)
        r = (abs(c) ** 3.2 + abs(s) ** 3.2) ** (-1.0 / 3.2) * pyr.uniform(0.95, 1.0)
        top.append(Vector((max(-11.95, min(11.95, c * r * 11.7)), max(0.3, min(8.75, 4.5 + s * r * 3.95)))))
    tiled_cap(mb, top, -3.35, (8.0, 4.5), lambda s, t: iuv5("stand_timber", "rock", s, 0.72 + 0.26 * t))
    rings = []
    for jj, (z, sc) in enumerate(((-3.37, 1.0), (-4.3, 0.9), (-5.4, 0.72), (-6.6, 0.5), (-7.8, 0.27))):
        rings.append([Vector((p.x * sc * (pyr.uniform(0.9, 1.0) if jj else 1.0), 4.5 + (p.y - 4.5) * sc * (pyr.uniform(0.9, 1.0) if jj else 1.0), z)) for p in top])
    rings.append(Vector((1.2, 4.8, -9.0)))
    rts = list(reversed((0.68, 0.55, 0.4, 0.25, 0.12, 0.0)))
    ring_stack(mb, list(reversed(rings)), lambda i, s: iuv5("stand_timber", "rock", s, rts[i]), n // 2)
    return [mb]


@piece("Pine_Snow", "tree_small", batch=22, front="any")
def pine_snow(key, rng, pyr):
    """A snowy pine 7 across and 14 tall: a short trunk, four drooping needle tiers stepping in toward a pointed top,
    a lumpy snow cap on each tier and a snow mound at its foot. Origin on the ground at its middle."""
    mb = MeshB(key)
    n = 12
    trunk = [[Vector((math.cos(math.tau * k / 6) * r, math.sin(math.tau * k / 6) * r, z)) for k in range(6)] for z, r in ((0.0, 0.5), (1.4, 0.42), (3.0, 0.34))]
    ring_stack(mb, trunk, lambda i, s: iuv5("pine_snow", "bark", s, i / 2.0), 6)
    for ti, (zb, R, H) in enumerate(((2.0, 3.1, 3.7), (4.9, 2.6, 3.4), (7.6, 2.05, 3.3), (10.1, 1.4, 3.9))):
        ph = pyr.uniform(0.0, math.tau)

        def ring(r, z, j, droop=0.0, ph=ph):
            out = []
            for k in range(n):
                th = math.tau * k / n + 0.2 * j
                lob = 1.0 + 0.09 * math.cos(5 * th + ph) + 0.04 * math.cos(9 * th + 2 * ph)
                out.append(Vector((math.cos(th) * r * lob, math.sin(th) * r * lob, z - droop * (0.5 + 0.5 * math.cos(5 * th + ph)))))
            return out

        edge = ring(R, zb, 1, droop=0.24)
        mid = ring(R * 0.58, zb + H * 0.42, 2)
        apex = Vector((pyr.uniform(-0.08, 0.08), pyr.uniform(-0.08, 0.08), zb + H - 0.12))
        ring_stack(mb, [edge, ring(0.42 if ti < 3 else 0.26, zb + 0.55, 0)], lambda i, s: iuv5("pine_snow", "needles", s, 0.1 if i == 0 else 0.0), n)
        ring_stack(mb, [edge, mid, apex], lambda i, s: iuv5("pine_snow", "needles", s, (0.16, 0.6, 1.0)[i]), n)
        cap_lo = [Vector((p.x * 1.03, p.y * 1.03, p.z + 0.08)) for p in ring(R * 0.78, zb + H * 0.2, 3, droop=0.12)]
        cap_mid = [Vector((p.x * 1.04, p.y * 1.04, p.z + 0.1)) for p in mid]
        ring_stack(mb, [cap_lo, cap_mid, Vector((apex.x, apex.y, apex.z + 0.12))], lambda i, s: iuv5("pine_snow", "snow", s, (0.0, 0.55, 1.0)[i]), n)
    mound = [[Vector((math.cos(math.tau * k / 8 + 0.2) * r * pyr.uniform(0.9, 1.05), math.sin(math.tau * k / 8 + 0.2) * r * pyr.uniform(0.9, 1.05), z)) for k in range(8)] for z, r in ((0.0, 2.0), (0.32, 1.25))]
    ring_stack(mb, mound + [Vector((0.0, 0.0, 0.5))], lambda i, s: iuv5("pine_snow", "snow", s, (0.0, 0.5, 0.9)[i]), 8)
    # Fit the crown to 7 across exactly (the lobes decide the width), keeping the origin at the trunk's foot.
    xs, ys = [p.x for p in mb.v], [p.y for p in mb.v]
    kx, ky = 7.0 / (max(xs) - min(xs)), 7.0 / (max(ys) - min(ys))
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    mb.v = [Vector(((p.x - cx) * kx, (p.y - cy) * ky, p.z)) for p in mb.v]
    return [mb]


def book5(mb, pyr, cell, isle, lo, hi, slot, slots, spine="-y", rot=None, pivot=None):
    """A book as a block: its spine face maps spine slot of slots across the island, the rest its spine's colour."""
    lo, hi = Vector(lo), Vector(hi)
    s0, s1 = slot / float(slots) + 0.004, (slot + 1) / float(slots) - 0.004

    def uvf(side, p):
        if side == spine:
            a = (p.x - lo.x) / max(hi.x - lo.x, 1e-6)
            return iuv5(cell, isle, s0 + (s1 - s0) * a, 0.06 + 0.88 * (p.z - lo.z) / max(hi.z - lo.z, 1e-6))
        return iuv5(cell, isle, (s0 + s1) / 2.0, 0.5)
    return hard_box5(mb, lo, hi, uvf, skip=("-z",), rot=rot, pivot=pivot)


@piece("Shelf_Wall_MM", "furniture", batch=22)
def shelf_wall_mm(key, rng, pyr):
    """The manor's wall shelf, 6 wide, 2.2 tall and 1.4 deep: a bevelled walnut board on two brackets, five standing
    books and a leaning one, a stack of three lying books and a glazed jar. Origin on the wall's face at its middle,
    front +Z."""
    mb = MeshB(key)
    lo, hi = (-3.0, -1.4, -0.42), (3.0, 0.0, -0.2)
    hard_box5(mb, lo, hi, box_uv("mm_shelf", "wood", lo, hi, (3.0, 1.0), pyr, bevel=("wood", 0.8)), bevels=("-y+z", "-y-z"), be=0.05, skip=("+y",))
    for x in (-2.2, 2.2):  # brackets: a triangle from the board's underside to the wall
        wood = box_uv("mm_shelf", "wood", (x - 0.11, -1.0, -1.1), (x + 0.11, 0.0, -0.42), (3.0, 1.0), pyr)
        cvx(mb, [(Vector((1, 0, 0)), (x + 0.11, 0, 0), 5, 1, lambda p, w=wood: w("+x", p)), (Vector((-1, 0, 0)), (x - 0.11, 0, 0), 5, 1, lambda p, w=wood: w("-x", p)),
                 (Vector((0, 1, 0)), (0, 0, 0), 30, 0, lambda p, w=wood: w("+y", p), True), (Vector((0, 0, 1)), (0, 0, -0.42), 30, 0, lambda p, w=wood: w("+z", p), True),
                 (Vector((0, -0.68, -0.98)).normalized(), (0, -0.98, -0.42), 6, 1, lambda p, w=wood: w("-y", p)), (Vector((0, 0, -1)), (0, 0, -1.1), 4, 1, lambda p, w=wood: w("-z", p))])
    x, slots = -2.78, 8
    for k, (w, hgt, dep) in enumerate(((0.36, 1.18, 1.0), (0.3, 1.02, 0.92), (0.42, 1.3, 1.08), (0.32, 1.1, 0.96), (0.38, 0.94, 0.9))):
        book5(mb, pyr, "mm_shelf", "books", (x, -0.22 - dep, -0.2), (x + w, -0.22, -0.2 + hgt), k, slots)
        x += w + 0.02
    book5(mb, pyr, "mm_shelf", "books", (x + 0.06, -1.16, -0.2), (x + 0.38, -0.24, 0.98), 5, slots, rot=rot_xyz(ry=-17.0), pivot=(x + 0.38, -0.7, -0.2))
    z = -0.2
    for k, (w, t, dep, turn) in enumerate(((1.34, 0.2, 0.98, 3.0), (1.2, 0.17, 0.9, -4.0), (1.08, 0.18, 0.84, 8.0))):
        book5(mb, pyr, "mm_shelf", "books", (1.45 - w / 2, -0.25 - dep, z), (1.45 + w / 2, -0.25, z + t), 6 + (k % 2), slots, rot=rot_xyz(rz=turn), pivot=(1.45, -0.7, z))
        z += t
    rings = [[Vector((2.55 + math.cos(math.tau * k / 7) * r, -0.72 + math.sin(math.tau * k / 7) * r, zz)) for k in range(7)] for zz, r in ((-0.2, 0.28), (-0.1, 0.34), (0.2, 0.36), (0.42, 0.27), (0.5, 0.2), (0.56, 0.24))]
    rings.append(Vector((2.55, -0.72, 0.62)))
    ring_stack(mb, rings, lambda i, s: iuv5("mm_shelf", "jar", s, i / 6.0), 7)
    mb.shadow = False
    return [mb]


TABLE5 = {"x": 3.15, "y": 1.65, "top": 3.15, "block_x": 3.0, "block_y": 1.5}


@piece("Skin_Table_2x1", "furniture", batch=22)
def skin_table_2x1(key, rng, pyr):
    """The dressed table over Murder Mystery's two Log blocks: a cream linen cloth with a burgundy runner on a flat top,
    draping to the floor in folds all round, an embroidered band and a lace hem; a closed shell 0.03 to 0.15 outside
    the blocks (x +-3, y 0..3, z +-1.5 as filed). Origin on the floor at its middle, front +Z."""
    mb = MeshB(key)
    c = TABLE5
    X, Y, T = c["x"], c["y"], c["top"]
    f0 = len(mb.f)
    face5(mb, [Vector((-X, -Y, T)), Vector((X, -Y, T)), Vector((X, Y, T)), Vector((-X, Y, T))],
          [iuv5("mm_table", "top", 0.0, 0.0), iuv5("mm_table", "top", 1.0, 0.0), iuv5("mm_table", "top", 1.0, 1.0), iuv5("mm_table", "top", 0.0, 1.0)], (0, 0, 1))
    flat_from(mb, f0)
    # The drape: a loop round the table (rounded corners), folds deepening toward the hem.
    loop, rc = [], 0.14
    corners = [(X - rc, -Y + rc, -90.0), (X - rc, Y - rc, 0.0), (-X + rc, Y - rc, 90.0), (-X + rc, -Y + rc, 180.0)]
    sides = [(-X + rc, -Y, X - rc, -Y), (X, -Y + rc, X, Y - rc), (X - rc, Y, -X + rc, Y), (-X, Y - rc, -X, -Y + rc)]
    for (ax, ay, bx, by), (cx, cy, a0) in zip(sides, corners):
        L = math.hypot(bx - ax, by - ay)
        cols = max(2, int(round(L / 0.46)))
        for q in range(cols):
            loop.append((Vector((ax + (bx - ax) * q / cols, ay + (by - ay) * q / cols)), Vector(((by - ay) / L, -(bx - ax) / L))))
        for q in range(2):
            a = math.radians(a0 + 45.0 * q)
            loop.append((Vector((cx + math.cos(a) * rc, cy + math.sin(a) * rc)), Vector((math.cos(a), math.sin(a)))))
    rings = []
    for z, depth in ((0.0, 1.0), (1.2, 0.75), (2.45, 0.35), (T - sp_g, 0.0)):
        ring = []
        for k, (p, nrm) in enumerate(loop):
            fold = math.sin(k * math.pi * 0.5 + 0.3) * 0.5 + 0.5
            q = p + nrm * (-0.002 - 0.1 * depth * (1.0 - fold))
            q.x, q.y = max(-X, min(X, q.x)), max(-Y, min(Y, q.y))
            if abs(q.x) < c["block_x"] + 0.03 and abs(q.y) < c["block_y"] + 0.03:  # never inside 0.03 of the blocks
                if abs(nrm.x) > abs(nrm.y):
                    q.x = math.copysign(c["block_x"] + 0.03, q.x)
                else:
                    q.y = math.copysign(c["block_y"] + 0.03, q.y)
            ring.append(Vector((q.x, q.y, z)))
        rings.append(ring)
    ring_stack(mb, rings, lambda i, s: iuv5("mm_table", "drape", s, (0.0, 0.4, 0.78, 1.0)[i]), len(loop) // 2)
    mb.shadow = True
    return [mb]


BOOKCASE5 = {"x": 7.65, "y": 1.65, "top": 6.15, "face": -1.52, "front": -1.65, "shelves": (0.45, 1.8, 3.15, 4.5, 5.85), "stiles": (-4.5, -1.5, 1.5, 4.5)}


@piece("Skin_Bookcase_5x2", "room", batch=22)
def skin_bookcase_5x2(key, rng, pyr):
    """The manor's bookcase over its ten Planks blocks (15 x 6 x 3): a closed shell 0.15 outside them, dark walnut
    top, ends, back and plinth; four shelves across five bays of painted spines with a few real books pulled proud.
    Origin on the floor at its middle, the book face +Z."""
    mb = MeshB(key)
    c = BOOKCASE5
    X, Y, T, FACE, FR = c["x"], c["y"], c["top"], c["face"], c["front"]

    def wood(lo, hi, **kw):
        return hard_box5(mb, lo, hi, box_uv("mm_bookcase", "wood", lo, hi, (10.0, 1.5), pyr, bevel=("wood", 0.85)), **kw)

    wood((-X, -Y, T - 0.3), (X, Y, T), bevels=("-y+z", "-x+z", "+x+z"), be=0.06, skip=("-z",))
    for sgn in (-1, 1):
        wood((X - 0.3, -Y, 0.0) if sgn > 0 else (-X, -Y, 0.0), (X, Y, T - 0.3) if sgn > 0 else (-X + 0.3, Y, T - 0.3), bevels=(("+x-y",) if sgn > 0 else ("-x-y",)), be=0.05, skip=("-z", "+z"))
    wood((-X + 0.3, Y - 0.13, 0.0), (X - 0.3, Y, T - 0.3), skip=("-z", "+z", "-x", "+x", "-y"))
    wood((-X + 0.3, FR, 0.0), (X - 0.3, FACE, 0.45), skip=("-z", "+y", "-x", "+x"))
    sh = c["shelves"]
    for z in sh[1:-1]:
        wood((-X + 0.3, FR, z - 0.12), (X - 0.3, FACE, z), bevels=("-y+z",), be=0.03, skip=("-z", "+y", "-x", "+x"))
    wood((-X + 0.3, FR, sh[-1] - 0.14), (X - 0.3, FACE, sh[-1]), skip=("+z", "+y", "-x", "+x"))
    for x in c["stiles"]:
        wood((x - 0.09, FR, sh[0]), (x + 0.09, FACE, sh[-1] - 0.14), skip=("-z", "+z", "+y"))
    bays = [(-X + 0.3, -4.59), (-4.41, -1.59), (-1.41, 1.41), (1.59, 4.41), (4.59, X - 0.3)]
    f0 = len(mb.f)
    for x0, x1 in bays:
        for ri in range(4):
            z0, z1 = sh[ri], sh[ri + 1] - (0.12 if ri < 3 else 0.14)
            ci = pyr.randrange(6)
            cu, cv = (ci % 3) / 3.0, (ci // 3) / 2.0
            face5(mb, [Vector((x0 + 0.02, FACE, z0 + 0.02)), Vector((x1 - 0.02, FACE, z0 + 0.02)), Vector((x1 - 0.02, FACE, z1 - 0.02)), Vector((x0 + 0.02, FACE, z1 - 0.02))],
                  [iuv5("mm_bookcase", "books", cu + 0.005, cv + 0.01), iuv5("mm_bookcase", "books", cu + 0.328, cv + 0.01),
                   iuv5("mm_bookcase", "books", cu + 0.328, cv + 0.49), iuv5("mm_bookcase", "books", cu + 0.005, cv + 0.49)], (0, -1, 0))
    flat_from(mb, f0)
    for k in range(9):  # a few books pulled proud of the rest
        x0, x1 = bays[pyr.randrange(5)]
        ri = pyr.randrange(4)
        w = pyr.uniform(0.22, 0.36)
        xa = pyr.uniform(x0 + 0.1, x1 - 0.1 - w)
        book5(mb, pyr, "mm_bookcase", "spines", (xa, FR + 0.02, sh[ri]), (xa + w, FACE, sh[ri] + pyr.uniform(0.72, 1.08)), pyr.randrange(18), 18)
    mb.shadow = True
    return [mb]

# ─── Sheet 5 painters ───────────────────────────────────────────────────────────
# Each island is painted at its own size; islands a mesh tiles (the isles' tops, lips and rock, the drape, the rock
# foot) wrap at their edges (pnoise), so the repeats meet without a seam. Painted light stays soft and from above.


def pnoise(rng, w, h, cx, cy, octaves=4, wrap=(True, True)):
    """Value noise on a cx x cy lattice that tiles across the island's edges (wrap per axis)."""
    out = np.zeros((h, w))
    amp, total = 1.0, 0.0
    for o in range(octaves):
        gx, gy = max(1, cx << o), max(1, cy << o)
        g = rng.random((gy + 1, gx + 1))
        if wrap[0]:
            g[:, -1] = g[:, 0]
        if wrap[1]:
            g[-1, :] = g[0, :]
        xs = (np.arange(w) + 0.5) / w * gx
        ys = (np.arange(h) + 0.5) / h * gy
        xi, yi = np.minimum(xs.astype(int), gx - 1), np.minimum(ys.astype(int), gy - 1)
        fx, fy = xs - xi, ys - yi
        fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
        a, b = g[np.ix_(yi, xi)], g[np.ix_(yi, xi + 1)]
        c, d = g[np.ix_(yi + 1, xi)], g[np.ix_(yi + 1, xi + 1)]
        out += amp * ((a * (1 - fx) + b * fx) * (1 - fy)[:, None] + (c * (1 - fx) + d * fx) * fy[:, None])
        total += amp
        amp *= 0.5
    return norm(out / total)


def specks(rng, w, h, count, radius, wrap=True):
    """A mask of count soft round dots (radius in px), wrapped across the edges."""
    m = np.zeros((h, w))
    yy, xx = np.mgrid[0:h, 0:w]
    for _ in range(count):
        cx, cy = rng.uniform(0, w), rng.uniform(0, h)
        r = radius * rng.uniform(0.7, 1.3)
        dx = np.abs(xx - cx)
        dy = np.abs(yy - cy)
        if wrap:
            dx, dy = np.minimum(dx, w - dx), np.minimum(dy, h - dy)
        m = np.maximum(m, np.clip(1.0 - np.hypot(dx, dy) / r, 0.0, 1.0))
    return m


def paint_cell5(cell, w, h, painters, back="#5A5A5A", steps=24):
    canvas = np.ones((h, w, 3)) * hx(back)
    mask = np.zeros((h, w), dtype=bool)
    for name, (x, y, iw, ih) in ISLES5[cell].items():
        rng, pyr = seeded("cell5:%s:%s" % (cell, name))
        canvas[y:y + ih, x:x + iw] = np.clip(painters[name](iw, ih, rng, pyr), 0, 1)
        mask[y:y + ih, x:x + iw] = True
    return dilate_into(canvas, mask, steps)


def rock_strata(iw, ih, rng, pyr, stops, earth=("#3E2C20", "#6A4C34"), cool=True):
    """A hanging mass's skin, s round it (wrapping), t 1 at the top to 0 at the tip: an earth band with roots under
    the turf, then strata (each lit along its upper lip), cracks, darker toward the tip."""
    S, T = grid(iw, ih)
    warp = pnoise(rng, iw, ih, 6, 3, 3, wrap=(True, False))
    d = T + (warp - 0.5) * 0.06
    k = 9.0
    band = np.floor(d * k)
    f = d * k - band
    tone = 0.5 + 0.38 * np.sin(band * 2.17 + 0.7) * np.cos(band * 0.9)
    col = ramp(stops, np.clip(tone + 0.18 * (pnoise(rng, iw, ih, 18, 10, 3, wrap=(True, False)) - 0.5), 0, 1))
    col = col * (0.82 + 0.26 * smooth(0.55, 1.0, f))[..., None]
    crack = np.abs(pnoise(rng, iw, ih, 24, 8, 2, wrap=(True, False)) - 0.5) < 0.009
    col = np.where(crack[..., None], col * 0.78, col)
    soil = d > 0.9
    col = np.where(soil[..., None], ramp([(0.0, earth[0]), (1.0, earth[1])], np.clip(pnoise(rng, iw, ih, 20, 3, 2, wrap=(True, False)), 0, 1)), col)
    roots = smooth(0.74, 0.86, pnoise(rng, iw, ih, 36, 4, 2, wrap=(True, False))) * smooth(0.8, 0.9, d)
    col = blend(col, hx("#1A120C"), roots * 0.6)
    return col * (0.55 + 0.45 * smooth(0.0, 0.55, T))[..., None]


GREY_ROCK = [(0.0, "#55524F"), (0.35, "#6F6B66"), (0.65, "#88837C"), (1.0, "#A29B90")]


def paint_ring_top(iw, ih, rng, pyr):
    """The ring's top seen from above (x, y -2.1..2.1): stone, a carved groove 0.14 inside each slab's edges, a
    diamond at each slab's middle, wear on the outer edge."""
    S, T = grid(iw, ih)
    X, Y = (S - 0.5) * 4.2, (T - 0.5) * 4.2
    n = fbm(rng, iw, ih, 8, 8, 3)
    col = ramp([(0.0, "#7A7670"), (0.5, "#97928A"), (1.0, "#B4AEA3")], np.clip(0.45 + 0.4 * (n - 0.5) + 0.1 * fbm(rng, iw, ih, 30, 30, 2), 0, 1))
    ax, ay = np.abs(X), np.abs(Y)
    across = np.maximum(ax, ay)  # out from the pad: 1.5 .. 2.1 on a slab
    along = np.minimum(ax, ay)
    groove = (np.abs(across - 1.64) < 0.035) | (np.abs(across - 1.96) < 0.035) | (np.abs(ax + ay - 2.8) < 0.05)
    col = np.where(groove[..., None], col * 0.58, col)
    dia = (np.abs(across - 1.8) + np.abs(along) * 0.9) < 0.12
    col = np.where(dia[..., None], blend(col, hx("#5E5A55"), 0.7), col)
    col = blend(col, hx("#CFC8BC"), near(np.abs(across - 2.08), 0.04) * 0.5)
    return col


def paint_ring_edge(iw, ih, rng, pyr):
    S, T = grid(iw, ih)
    n = fbm(rng, iw, ih, 20, 4, 3)
    col = ramp([(0.0, "#5E5A55"), (1.0, "#8A857D")], np.clip(0.3 + 0.5 * n + 0.2 * T, 0, 1))
    return np.where((T > 0.84)[..., None], ramp([(0.0, "#A8A296"), (1.0, "#D2CBBE")], np.clip(n, 0, 1)), col)


def paint_drip_stone(iw, ih, rng, pyr):
    """A stalactite, s round it (wrapping), t 1 at its top to 0 at its tip: grey stone with mineral streaks running
    down, a paler wet tip."""
    S, T = grid(iw, ih)
    streak = pnoise(rng, iw, ih, 10, 2, 3, wrap=(True, False))
    n = pnoise(rng, iw, ih, 8, 16, 3, wrap=(True, False))
    col = ramp([(0.0, "#4E4C4E"), (0.4, "#6C6A6C"), (0.75, "#8C8A8A"), (1.0, "#A8A6A2")], np.clip(0.5 + 0.3 * (streak - 0.5) + 0.2 * (n - 0.5), 0, 1))
    col = col * (0.78 + 0.22 * T)[..., None]
    return blend(col, hx("#B9C4C8"), smooth(0.3, 0.0, T) * 0.5)


def paint_ruin_face(iw, ih, rng, pyr):
    """Weathered limestone, s across a face (10 studs), t up it (3.6): patches, cracks, lichen, rain streaks down
    from the top, moss along the top edge (t > 0.8)."""
    S, T = grid(iw, ih)
    big, mid = fbm(rng, iw, ih, 4, 2, 3), fbm(rng, iw, ih, 18, 7, 3)
    col = ramp([(0.0, "#857D6E"), (0.35, "#A0988A"), (0.7, "#B8B09F"), (1.0, "#CEC6B2")], np.clip(0.5 + 0.35 * (big - 0.5) + 0.25 * (mid - 0.5), 0, 1))
    crack = np.abs(fbm(rng, iw, ih, 10, 4, 3) - 0.5) < 0.007
    col = np.where(crack[..., None], col * 0.72, col)
    streak = smooth(0.55, 0.75, fbm(rng, iw, ih, 40, 2, 2)) * smooth(0.2, 0.8, T)
    col = blend(col, col * 0.78, streak * 0.6)
    lichen = smooth(0.7, 0.78, fbm(rng, iw, ih, 22, 9, 2))
    col = blend(col, hx("#A6A26A"), lichen * 0.55)
    edge = 0.8 + 0.08 * fbm(rng, iw, ih, 30, 3, 2)
    moss = smooth(edge - 0.04, edge + 0.04, T)
    mosscol = ramp([(0.0, "#4E6A2C"), (0.6, "#6C8A3A"), (1.0, "#8CA84E")], fbm(rng, iw, ih, 30, 10, 3))
    return blend(col, mosscol, moss)


def paint_ruin_bevel(iw, ih, rng, pyr):
    n = fbm(rng, iw, ih, 30, 2, 3)
    return ramp([(0.0, "#B8B09C"), (1.0, "#DDD5C2")], np.clip(0.3 + 0.6 * n, 0, 1))


STAND_WOOD = [(0.0, "#6A4424"), (0.3, "#835630"), (0.6, "#9C6A3C"), (0.82, "#B47E4A"), (1.0, "#C9925A")]


def paint_stand_deck(iw, ih, rng, pyr):
    """Deck boards along s (8 studs), six across t (3 studs), each its own tone, seams dark with lit edges."""
    along, across = isle_xy(iw, ih, 0.0, 8.0, 0.0, 3.0)
    col, _d = planks(rng, pyr, along, across, [0.5 * k for k in range(1, 6)], STAND_WOOD, grain=1.0, knots=3, seam="#2A1A0E")
    return col


def paint_stand_trim(iw, ih, rng, pyr):
    along, across = isle_xy(iw, ih, 0.0, 8.0, 0.0, 0.7)
    col, _d = planks(rng, pyr, along, across, [0.35], STAND_WOOD, grain=1.3, knots=2, seam="#2A1A0E")
    return col * 0.88


def paint_stand_canopy(iw, ih, rng, pyr):
    """The canopy: cream (s < 0.5) and gold (s > 0.5) stripes, t 1 at the back edge, 0.2 the front, a dark hem line
    and the valance below (t < 0.18)."""
    S, T = grid(iw, ih)
    folds = 0.5 + 0.5 * np.sin(T * 18.0 + 2.0 * fbm(rng, iw, ih, 4, 6, 2))
    n = fbm(rng, iw, ih, 6, 10, 3)
    cream = ramp([(0.0, "#CDBE9E"), (0.5, "#E8DCC0"), (1.0, "#F6EEDB")], np.clip(0.4 + 0.35 * folds + 0.25 * n, 0, 1))
    gold = ramp([(0.0, "#A9741E"), (0.5, "#D29A30"), (1.0, "#EDBE52")], np.clip(0.4 + 0.35 * folds + 0.25 * n, 0, 1))
    col = np.where((S < 0.5)[..., None], cream, gold)
    hem = (T > 0.18) & (T < 0.215)
    col = np.where(hem[..., None], hx("#6A3A1A"), col)
    stitch = (np.abs(S - 0.04) < 0.006) | (np.abs(S - 0.96) < 0.006) | (np.abs(S - 0.46) < 0.006) | (np.abs(S - 0.54) < 0.006)
    col = np.where((stitch & ((np.floor(T * 60) % 2) == 0))[..., None], col * 0.8, col)
    return col * (0.86 + 0.14 * smooth(0.0, 0.3, T))[..., None]


def paint_stand_panel(iw, ih, rng, pyr):
    """Side boards: vertical planks (s 4.5 studs, five boards), t up (6 studs)."""
    across, along = isle_xy(iw, ih, 0.0, 4.5, 0.0, 6.0)
    col, _d = planks(rng, pyr, along, across, [0.9 * k for k in range(1, 5)], STAND_WOOD, grain=1.0, knots=2, seam="#2A1A0E")
    return col * 0.92


def paint_stand_rock(iw, ih, rng, pyr):
    S, T = grid(iw, ih)
    col = rock_strata(iw, ih, rng, pyr, GREY_ROCK)
    top = T > 0.7  # the flat top under the legs: earth and moss
    tcol = ramp([(0.0, "#5A4A36"), (0.6, "#6E6A3E"), (1.0, "#7E8A48")], fbm(rng, iw, ih, 12, 6, 3))
    return np.where(top[..., None], tcol, col)


def paint_needles(iw, ih, rng, pyr):
    """A pine tier, s round it (wrapping), t from the underside (0) through the drooping edge (0.16) to the apex (1):
    dark needles in strokes, lighter toward the tips of each droop, frost specks."""
    S, T = grid(iw, ih)
    strokes = pnoise(rng, iw, ih, 40, 30, 2, wrap=(True, False))
    lobes = 0.5 + 0.5 * np.cos(S * math.tau * 5)
    v = 0.35 + 0.3 * (strokes - 0.5) + 0.2 * lobes * smooth(0.2, 0.6, T) + 0.2 * T
    col = ramp([(0.0, "#163020"), (0.35, "#21452D"), (0.65, "#2E5C3A"), (1.0, "#4A7A4E")], np.clip(v, 0, 1))
    col = np.where((T < 0.15)[..., None], col * 0.55, col)
    return blend(col, hx("#E8F2F6"), specks(rng, iw, ih, 30, 1.0, wrap=True) * smooth(0.2, 0.9, T) * 0.7)


def paint_pine_snow(iw, ih, rng, pyr):
    S, T = grid(iw, ih)
    n = pnoise(rng, iw, ih, 14, 4, 3, wrap=(True, False))
    col = ramp([(0.0, "#A6BCD2"), (0.4, "#D4E1EE"), (1.0, "#FAFCFE")], np.clip(0.25 + 0.5 * T + 0.3 * (n - 0.5), 0, 1))
    return blend(col, hx("#FFFFFF"), specks(rng, iw, ih, 12, 0.8) * 0.8)


def paint_bark(iw, ih, rng, pyr):
    S, T = grid(iw, ih)
    cracks = np.abs(np.sin(S * math.tau * 7 + 2.0 * pnoise(rng, iw, ih, 8, 2, 2, wrap=(True, False)))) > 0.85
    col = ramp([(0.0, "#3A2A1E"), (1.0, "#6A5442")], np.clip(0.3 + 0.5 * pnoise(rng, iw, ih, 12, 3, 3, wrap=(True, False)), 0, 1))
    return np.where(cracks[..., None], col * 0.6, col)


WALNUT = [(0.0, "#2E1C10"), (0.3, "#43291A"), (0.6, "#5A3A24"), (0.85, "#734C30"), (1.0, "#8A5E3C")]


def paint_walnut(iw, ih, rng, pyr):
    S, T = grid(iw, ih)
    g1 = fbm(rng, iw, ih, 3, 24, 4)
    wav = np.sin((T * 40.0 + 6.0 * g1 + 1.5 * np.sin(S * 4.0)) * 1.0)
    col = ramp(WALNUT, np.clip(0.55 + 0.12 * wav + 0.25 * (fbm(rng, iw, ih, 8, 4, 3) - 0.5), 0, 1))
    return col * (0.92 + 0.12 * fbm(rng, iw, ih, 40, 6, 2))[..., None]


def paint_spines(iw, ih, rng, pyr, slots, colours=("#7A2A20", "#2E5A36", "#2C4870", "#6B4527", "#A97A2E", "#5A3050", "#8C3A22", "#3E6A5E", "#4A3A6E", "#7A5A2A")):
    """slots book spines side by side (s), each a colour with gold bands near both ends and a round shading."""
    S, T = grid(iw, ih)
    col = np.zeros((ih, iw, 3))
    for k in range(slots):
        x0, x1 = int(round(k * iw / slots)), int(round((k + 1) * iw / slots))
        c = hx(colours[pyr.randrange(len(colours))]) * pyr.uniform(0.85, 1.12)
        span = np.linspace(0.0, math.pi, x1 - x0)
        shade = 0.68 + 0.32 * np.sin(span)
        sub = T[:, x0:x1]
        book = c[None, None, :] * shade[None, :, None]
        bands = (np.abs(sub - 0.14) < 0.03) | (np.abs(sub - 0.86) < 0.03) | ((np.abs(sub - 0.5) < 0.05) & (pyr.random() < 0.5))
        col[:, x0:x1] = np.where(bands[..., None], hx("#D6AE4A") * shade[None, :, None], book)
    return col * (0.9 + 0.1 * fbm(rng, iw, ih, 3, 12, 2))[..., None]


def paint_jar(iw, ih, rng, pyr):
    S, T = grid(iw, ih)
    col = ramp([(0.0, "#1E4A52"), (0.5, "#2E7480"), (1.0, "#5AA6AE")], np.clip(0.3 + 0.6 * T, 0, 1))
    col = blend(col, hx("#CDEFF0"), np.exp(-((S - 0.3) / 0.06) ** 2) * smooth(0.2, 0.6, T) * 0.6)
    return np.where((T > 0.8)[..., None], hx("#6B4A2E") * (0.8 + 0.2 * T[..., None]), col)


def paint_linen_top(iw, ih, rng, pyr):
    """The cloth on the table's top (s along its 6.3, t across its 3.3): cream linen, a burgundy runner down the
    middle with gold borders, a hem near the edges."""
    S, T = grid(iw, ih)
    weave = 0.5 + 0.5 * np.sin(S * iw * 1.6) * np.sin(T * ih * 1.6)
    col = ramp([(0.0, "#CFC3AA"), (0.6, "#E9DFC9"), (1.0, "#F7F1E2")], np.clip(0.5 + 0.2 * (fbm(rng, iw, ih, 4, 3, 3) - 0.5) + 0.15 * weave, 0, 1))
    run = np.abs(T - 0.5) < 0.2
    col = np.where(run[..., None], ramp([(0.0, "#5A1420"), (1.0, "#8A2434")], np.clip(0.5 + 0.3 * (fbm(rng, iw, ih, 6, 3, 2) - 0.5), 0, 1)), col)
    border = (np.abs(np.abs(T - 0.5) - 0.2) < 0.025) | ((np.abs(np.abs(T - 0.5) - 0.13) < 0.012) & (np.sin(S * 60.0) > 0))
    col = np.where(border[..., None], hx("#D6AE4A"), col)
    hem = (np.minimum(np.minimum(S, 1 - S), np.minimum(T, 1 - T)) < 0.035)
    return np.where(hem[..., None], col * 0.86, col)


def paint_drape(iw, ih, rng, pyr):
    """The drape round the table, s along it (wrapping), t up from the floor: a scalloped lace hem, linen with soft
    fold shading, a burgundy and gold embroidered band below the top edge."""
    S, T = grid(iw, ih)
    weave = 0.5 + 0.5 * np.sin(S * iw * 1.4) * np.sin(T * ih * 1.4)
    fold = 0.5 + 0.5 * np.sin(S * math.tau * 11.0)
    col = ramp([(0.0, "#BFB295"), (0.5, "#E4D9C2"), (1.0, "#F6EFDF")], np.clip(0.45 + 0.25 * fold * smooth(0.95, 0.2, T) + 0.12 * weave + 0.1 * (pnoise(rng, iw, ih, 6, 3, 2, wrap=(True, False)) - 0.5), 0, 1))
    band = (T > 0.8) & (T < 0.9)
    col = np.where(band[..., None], ramp([(0.0, "#5A1420"), (1.0, "#8A2434")], np.clip(0.5 + 0.3 * fold, 0, 1)), col)
    gold = (np.abs(T - 0.8) < 0.012) | (np.abs(T - 0.9) < 0.012) | ((np.abs(T - 0.85) < 0.02) & (np.sin(S * math.tau * 40) > 0.6))
    col = np.where(gold[..., None], hx("#D6AE4A"), col)
    lace_edge = 0.1 + 0.04 * np.abs(np.sin(S * math.tau * 24))
    lace = T < lace_edge
    holes = (np.sin(S * math.tau * 72) * np.sin(T * math.tau * 30) > 0.5) & lace
    col = np.where(lace[..., None], hx("#F8F4EA"), col)
    col = np.where(holes[..., None], hx("#B8AE98"), col)
    return col * (0.8 + 0.2 * smooth(0.0, 0.5, T))[..., None]


def paint_bookcase_books(iw, ih, rng, pyr):
    """Six compartments (three across, two up) of a bookcase bay: a dark back, books standing at varied heights,
    a few leaning, gold bands, the shadow under the shelf above."""
    col = np.ones((ih, iw, 3)) * hx("#1C120A")
    cw, chh = iw // 3, ih // 2
    colours = ["#7A2A20", "#2E5A36", "#2C4870", "#6B4527", "#A97A2E", "#5A3050", "#8C3A22", "#3E6A5E", "#4A3A6E", "#7A5A2A"]
    for cy in range(2):
        for cx in range(3):
            x = cx * cw + 1
            xe = (cx + 1) * cw - 1
            y0 = cy * chh
            while x < xe - 3:
                bw = pyr.randint(5, 9)
                x1 = min(x + bw, xe)
                top = int(y0 + chh * pyr.uniform(0.62, 0.93))
                c = hx(colours[pyr.randrange(len(colours))]) * pyr.uniform(0.82, 1.12)
                span = np.linspace(0.0, math.pi, x1 - x)
                shade = 0.66 + 0.34 * np.sin(span)
                h = top - y0
                for yy in range(y0 + 1, top):
                    f = (yy - y0) / max(h, 1)
                    band = abs(f - 0.12) < 0.035 or abs(f - 0.86) < 0.03
                    col[yy, x:x1] = (hx("#D2A848") if band else c) * shade[:, None]
                col[y0 + 1:top, x] *= 0.55
                x = x1 + (2 if pyr.random() < 0.15 else 0)
            col[y0 + chh - 6:y0 + chh, cx * cw:(cx + 1) * cw] *= 0.45  # under the shelf above
    return col


for _cell, _isles in (
    ("shrine_stone", {"ring": paint_ring_top, "edge": paint_ring_edge, "drip": paint_drip_stone}),
    ("ruin_stone", {"face": paint_ruin_face, "bevel": paint_ruin_bevel}),
    ("stand_timber", {"deck": paint_stand_deck, "trim": paint_stand_trim, "canopy": paint_stand_canopy, "panel": paint_stand_panel, "rock": paint_stand_rock}),
    ("pine_snow", {"needles": paint_needles, "snow": paint_pine_snow, "bark": paint_bark}),
    ("mm_shelf", {"wood": paint_walnut, "books": lambda w, h, rng, pyr: paint_spines(w, h, rng, pyr, 8), "jar": paint_jar}),
    ("mm_table", {"top": paint_linen_top, "drape": paint_drape}),
    ("mm_bookcase", {"books": paint_bookcase_books, "spines": lambda w, h, rng, pyr: paint_spines(w, h, rng, pyr, 18), "wood": paint_walnut}),
):
    PAINTERS[_cell] = (lambda cell, isles: (lambda w, h, rng, pyr: paint_cell5(cell, w, h, isles)))(_cell, _isles)
del _cell, _isles

# ─── TARGET5 and the section 5 checks ──────────────────────────────────────────
# Section 5's table as data: triangles (the pane apart), size W x H x D in the filed (pivot) frame (Roblox x, y, z),
# the origin rule and the cells. check_arenas5 stops the run on any piece over its target, a box more than 2% off,
# an origin not where the table says, a cell outside its row, or a class shape rule broken (the ring's octagon, the
# drip's hang half-width, the skins' enclosure). check_weld5 simulates Roblox's weld and stops the run if more than
# 10% of any mesh's flat area is bent; the rings are reported on their own.
TARGET5 = {
    "Shrine_Ring": {"tris": 120, "size": (4.2, 0.1, 4.2), "origin": "bottom", "cells": ("shrine_stone",)},
    "Shrine_Drip": {"tris": 400, "pane": 40, "size": (2.8, 7.0, 2.8), "origin": "top", "cells": ("shrine_stone",)},
    "Ruin_Arch": {"tris": 900, "size": (14.0, 16.0, 5.0), "origin": "bottom", "cells": ("ruin_stone",)},
    "Stand_Tiers_24": {"tris": 1400, "size": (24.0, 21.0, 9.0), "origin": "front", "cells": ("stand_timber",)},
    "Pine_Snow": {"tris": 700, "size": (7.0, 14.0, 7.0), "origin": "bottom", "cells": ("pine_snow",)},
    "Shelf_Wall_MM": {"tris": 300, "size": (6.0, 2.2, 1.4), "origin": "wall", "cells": ("mm_shelf",)},
    "Skin_Table_2x1": {"tris": 300, "size": (6.3, 3.15, 3.3), "origin": "bottom", "cells": ("mm_table",), "encloses": ((-3.0, 0.0, -1.5), (3.0, 3.0, 1.5))},
    "Skin_Bookcase_5x2": {"tris": 600, "size": (15.3, 6.15, 3.3), "origin": "bottom", "cells": ("mm_bookcase",), "encloses": ((-7.5, 0.0, -1.5), (7.5, 6.0, 1.5))},
}
ORIGIN_RULES = {"top": "top centre", "bottom": "bottom centre", "front": "front edge centre at the first tier's floor", "wall": "wall face, middle"}


def pv_box(meshes):
    """A piece's box in the filed (pivot) frame, unioning its meshes: (lo, hi) as Roblox (x, y, z)."""
    pts = [pv_pos(p) for m in meshes for p in m.v]
    return [min(p[i] for p in pts) for i in range(3)], [max(p[i] for p in pts) for i in range(3)]


def cells_of5(m):
    """The sheet-5 cells a mesh's UVs land in."""
    out = set()
    for corners in m.uv:
        for c in corners:
            if getattr(c, "atlas", 0) != 5:
                continue
            x, y = c[0] * ATLAS5_PX, ATLAS5_PX - c[1] * ATLAS5_PX
            for name, (cx, cy, cw, ch) in CELLS5.items():
                if cx <= x <= cx + cw and cy <= y <= cy + ch:
                    out.add(name)
    return out


def geom_digest(mb):
    """A mesh's geometry alone (positions to 1e-4 and faces), blind to its UVs."""
    h = hashlib.sha1()
    for p in mb.v:
        h.update(("%.4f,%.4f,%.4f;" % (p.x, p.y, p.z)).encode())
    for f in mb.f:
        h.update(str(tuple(f)).encode())
    return h.hexdigest()


def celluv_digest(uv_rows, cells, px):
    """A mesh's UVs as (cell, pixels from the cell's top-left corner), so a cell moved on its sheet keeps the digest:
    uv_rows are the face corners' (u, v) (no sheet: a pane), cells the sheet's rects, px its size."""
    h = hashlib.sha1()
    for corners in uv_rows:
        for u, v in corners:
            x, y = u * px, px - v * px
            hit = [n for n, (cx, cy, cw, ch) in cells.items() if cx - 1e-6 <= x <= cx + cw + 1e-6 and cy - 1e-6 <= y <= cy + ch + 1e-6]
            h.update(("%s:%.3f,%.3f;" % (hit[0], x - cells[hit[0]][0], y - cells[hit[0]][1]) if hit else "-;").encode())
    return h.hexdigest()


# Batch 22 as revision 1 made it (1024 sheet, CELLS5_REV1): geometry and cell-relative UV digests, from the meshes that
# batch-22.fbx sha1 4e5f62d9... held. REVISION 2 repacks sheet 5 only, so both must hold.
REV1_GEOMETRY22 = {
    "Shrine_Ring": ("01ebb760eeb19ad062ad200a4214f2a7c5e69d4a", "7e47650c93961bba8eb1ccacf24edf9b1ebf97f4"),
    "Shrine_Drip": ("df719db3832f9121a4644955d3a7d93ec4f67ff7", "6e1e5e997b897529940fcb626e96e0cc690b41b7"),
    "Shrine_Drip_Pane": ("bbda183ee610c51e24bf29fba97d3f860169cc46", "787469cff5c50f1e24725d51ed7608ecece08666"),
    "Ruin_Arch": ("eb09612b38c2a97aaec5b083f0829aeda3161b63", "7f6059471fee4f023898b8ba17e47f6bfb5d3fe2"),
    "Stand_Tiers_24": ("818630640e4a8939dc589c310ed037513dc36e72", "2ed76cee3f84406b12200aa38f3b2a0386cd629e"),
    "Pine_Snow": ("8b3b2b3c5ee289cdc689f0a9eeacc76e77f88792", "d54ba4212b8f90880fdf4bfbfa6e56949bc35571"),
    "Shelf_Wall_MM": ("ef75ecb4b0ea91a1e90bbf7de0cfc7a5138753d7", "637ead56a7a9d65e53e8cfcd01173f55a9832aa0"),
    "Skin_Table_2x1": ("e295bfd62215049838b0b99e816c0d680150de40", "2b7eefeabc5db469909e6164e05bbbdba4a8a531"),
    "Skin_Bookcase_5x2": ("8749b04e4f931b4ce4f1296bfc817afa0432f2d0", "71521079beb4030f564dcf772cdb56683544ad8e"),
}


def check_kit22_geometry(parts):
    """Batch 22 after the repack: every mesh keeps revision 1's geometry digest and its UVs sit at the same pixels of
    the same cells (only the cells moved). Stops the run otherwise."""
    bad, n = [], 0
    for key, (m, owner) in parts.items():
        if PIECES[owner]["batch"] != 22:
            continue
        n += 1
        want = REV1_GEOMETRY22.get(key)
        got = (geom_digest(m), celluv_digest([[(c[0], c[1]) if getattr(c, "atlas", 0) == 5 else (-1.0, -1.0) for c in cs] for cs in m.uv], CELLS5, ATLAS5_PX))
        if want is None or tuple(want) != got:
            bad.append("%s %s" % (key, "geometry" if want is None or want[0] != got[0] else "UVs"))
    if bad or n != len(REV1_GEOMETRY22):
        msg = "BATCH 22 CHANGED BEYOND THE REPACK: %s; %d meshes (want %d)" % (", ".join(bad) or "none", n, len(REV1_GEOMETRY22))
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    return "%d meshes of batch 22 keep revision 1's geometry digests, their UVs at the same pixels of their moved cells" % n


def check_arenas5(parts):
    """Section 5's checks on batch 22: triangles against TARGET5 (hard stops), sizes within 2%, origins, cells,
    and the class shapes. Returns the report lines; stops the run on any failure."""
    lines, bad = [], []
    for key, tgt in TARGET5.items():
        meshes = [m for m, owner in parts.values() if owner == key]
        if not meshes:
            bad.append(key + " is missing")
            continue
        body = [m for m in meshes if m.role != "pane"]
        panes = [m for m in meshes if m.role == "pane"]
        tris = sum(m.tris for m in body)
        ptris = sum(m.tris for m in panes)
        if tris > tgt["tris"]:
            bad.append("%s %d triangles, target %d" % (key, tris, tgt["tris"]))
        if panes and ptris > tgt.get("pane", 0):
            bad.append("%s pane %d triangles, target %d" % (key, ptris, tgt.get("pane", 0)))
        lo, hi = pv_box(meshes)
        size = [hi[i] - lo[i] for i in range(3)]
        off = [100.0 * (size[i] - tgt["size"][i]) / tgt["size"][i] for i in range(3)]
        if any(abs(o) > 2.0 for o in off):
            bad.append("%s size %s, table %s (%s%%)" % (key, [round(v, 3) for v in size], tgt["size"], [round(o, 2) for o in off]))
        c = [(hi[i] + lo[i]) / 2 for i in range(3)]
        rule = tgt["origin"]
        tol = 0.02
        if rule == "top":
            ok = abs(hi[1]) <= tol and abs(c[0]) <= tol and abs(c[2]) <= tol
        elif rule == "bottom":
            ok = abs(lo[1]) <= tol and abs(c[0]) <= max(tol, 0.01 * size[0]) and abs(c[2]) <= max(tol, 0.01 * size[2])
        elif rule == "front":
            ok = abs(hi[2]) <= tol and abs(c[0]) <= tol and abs(lo[1] + 9.0) <= 0.1 and abs(hi[1] - 12.0) <= 0.1
        else:  # wall: the back on the wall's face (z 0), the middle at y 0
            ok = abs(lo[2]) <= tol and abs(c[0]) <= tol and abs(c[1]) <= tol
        if not ok:
            bad.append("%s origin is not the %s (box %s .. %s)" % (key, ORIGIN_RULES[rule], [round(v, 3) for v in lo], [round(v, 3) for v in hi]))
        used = set()
        for m in body:
            used |= cells_of5(m)
            if m.atlas != 5:
                bad.append("%s is on sheet %d, not world_atlas_5.png" % (m.key, m.atlas))
        if used - set(tgt["cells"]):
            bad.append("%s maps cells %s outside its row %s" % (key, sorted(used - set(tgt["cells"])), tgt["cells"]))
        if "encloses" in tgt:  # BlockSkin: the box holds the blocks within +0.15 a side, and no vertex is inside them
            blo, bhi = tgt["encloses"]
            for i in range(3):
                if not (blo[i] - 0.15 - 1e-6 <= lo[i] <= blo[i] + 1e-6 and bhi[i] - 1e-6 <= hi[i] <= bhi[i] + 0.15 + 1e-6):
                    bad.append("%s does not enclose its blocks within +0.15 on axis %d (%s .. %s)" % (key, i, round(lo[i], 3), round(hi[i], 3)))
            inside = sum(1 for m in body for p in m.v if all(blo[i] + 0.001 < pv_pos(p)[i] < bhi[i] - 0.001 for i in range(3)))
            if inside:
                bad.append("%s has %d vertices inside its blocks" % (key, inside))
        extra = ""
        if key == "Shrine_Ring":
            pts = [pv_pos(p) for m in body for p in m.v]
            worst = max(abs(p[0]) + abs(p[2]) for p in pts)
            hole = sum(1 for p in pts if abs(p[0]) < 1.5 - 1e-3 and abs(p[2]) < 1.5 - 1e-3)
            if worst > RING5["chamfer"] + 1e-3 or hole:
                bad.append("Shrine_Ring leaves its octagon (|x|+|z| %.3f) or enters the opening (%d vertices)" % (worst, hole))
            extra = ", |x|+|z| <= %.3f, opening 3.0 x 3.0 clear, Inlay height %.3f <= 0.15" % (worst, size[1])
        if key == "Shrine_Drip":
            half = max(max(abs(lo[0]), abs(hi[0])), max(abs(lo[2]), abs(hi[2])))
            if half > 1.4:
                bad.append("Shrine_Drip half-width %.3f > UndersideHang.MaxHalf 1.4" % half)
            extra = ", half-width %.3f <= 1.4" % half
        lines.append("%-18s %4d / %4d tris%s  size %s (%s%%)  origin %s ok  cells %s%s" % (
            key, tris, tgt["tris"], (" + pane %d / %d" % (ptris, tgt.get("pane", 0))) if panes else "", "x".join("%.3f" % v for v in size),
            ", ".join("%+.2f" % o for o in off), ORIGIN_RULES[rule], ",".join(sorted(used)), extra))
    for key, p in PIECES.items():
        if p["batch"] >= KIT5_SINCE and key not in TARGET5:
            bad.append(key + " is in batch %d but not in TARGET5" % p["batch"])
    if bad:
        msg = "ARENA PIECES OFF TARGET: " + "; ".join(bad)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    return lines


def weld_bent(mb, faces=None, eps=1e-4, limit=10.0):
    """Roblox's weld on one mesh (positions within eps merged, angle-weighted normals): (bent area, area) over faces
    (default all), a face bent when a corner's welded normal is more than limit degrees from the face's own."""
    nrm = weld_normals(mb, eps)
    bent = total = 0.0
    for fi in (faces if faces is not None else range(len(mb.f))):
        f = mb.f[fi]
        p0 = mb.v[f[0]]
        fn = Vector((0.0, 0.0, 0.0))
        for i in range(1, len(f) - 1):
            fn += (mb.v[f[i]] - p0).cross(mb.v[f[i + 1]] - p0)
        area = fn.length / 2.0
        if area < 1e-9:
            continue
        fn.normalize()
        total += area
        if any(math.degrees(fn.angle(nrm[v])) > limit for v in f if nrm[v].length > 1e-9):
            bent += area
    return bent, total


def check_weld5(parts):
    """The weld simulation on every batch-22 mesh: the bent share of its flat faces (hard stop over 10%), and of
    all its faces for the record. Returns the report lines."""
    lines, bad = [], []
    for key, (m, owner) in parts.items():
        if PIECES[owner]["batch"] < KIT5_SINCE or m.role == "pane":
            continue
        flat = sorted(getattr(m, "flat", ()))
        fb, fa = weld_bent(m, flat)
        ab, aa = weld_bent(m)
        share = 100.0 * fb / fa if fa else 0.0
        if share > 10.0:
            bad.append("%s %.2f%% of its flat area bent" % (key, share))
        lines.append("%-18s flat %7.2f sq studs, %5.2f%% bent; all faces %5.2f%% bent" % (key, fa, share, 100.0 * ab / aa if aa else 0.0))
    if bad:
        msg = "WELD: flat faces bent: " + "; ".join(bad)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    return lines


# Batch 20 was imported and filed on 2026-11-07 (Gate V), so its eleven meshes are frozen like batches 1-19.
KIT20_FROZEN_MESHES = 11


def check_kit20_frozen(parts, last):
    old = {r["key"]: r.get("digest") for r in last.get("meshes", [])}
    keys = [k for k, (m, owner) in parts.items() if PIECES[owner]["batch"] == 20]
    bad = [k for k in keys if old.get(k) != digest(parts[k][0])]
    if bad or len(keys) != KIT20_FROZEN_MESHES:
        msg = "BATCH 20 CHANGED: %s; %d meshes (want %d)" % (", ".join(bad) or "none", len(keys), KIT20_FROZEN_MESHES)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    return "%d meshes of batch 20 keep the digests the manifest recorded" % len(keys)

# ─── Gate M stills: each match map rebuilt from its Build formulas, dressed at section 4's rows ─────────────────
# The maps are cubes in the frame of architecture-arenas section 1 (local cell (x, y, z) fills 3x-1.5..3x+1.5,
# 3y-3..3y, 3z-1.5..3z+1.5; every floor top at y 0), each face the block's own 16 px art (art/textures/v2/16, the
# MaterialVariants' colour maps) with nearest filtering; Barrier blocks are not drawn, generators are their Neon pads.
# The decor is every row of section 4 (turns and teams expanded, boxTop rows hung from their box's top centre), every
# mesh weld-shaded on the plastic as Roblox will shade it, panes in their row's colour. Light is BrightNoon
# (MetaConfig: ClockTime 13 at latitude 35, Brightness 3, OutdoorAmbient #9A9A9A, Atmosphere #D8E6F2).
ARENA_TEX = os.path.join(ART, "textures", "v2", "16")
NOON_SUN_TO = (-0.259, -0.554, 0.791)  # Blender axes: toward the sun at 13:00 (west 0.26, south 0.55, up 0.79)
NOON_SUN = ((1.0, 0.98, 0.94), 3.6)
NOON_AMBIENT = ((0.31, 0.32, 0.34), (0.16, 0.15, 0.14))
NOON_FOG = ("#D8E6F2", 80.0, 1100.0)
TEAM_COLOURS = ["#FF5555", "#5555FF", "#55FF55", "#FFFF55"]  # MatchService TEAM_DEFS: Red, Blue, Green, Yellow
PAD_COLOURS = {"Iron": "#E6E6E6", "Gold": "#FFC828", "Diamond": "#5AE6E6", "Emerald": "#3CDC64"}
GLASS_LIKE = {"Glass", "Barrier"}


def kit_island(B, cx, cy, cz, radius, top, under, depth=None):
    """Kit.Island: a rounded island on (cx, cy, cz), radius in cells, top block on the surface, under for the next two
    layers, then a stone cone."""
    d = depth or max(2, int(radius * 0.8))
    r2 = math.sqrt((radius + 0.4) ** 2)
    for x in range(cx - radius, cx + radius + 1):
        for y in range(cy - d, cy + 1):
            for z in range(cz - radius, cz + radius + 1):
                layer = cy - y
                shrink = max(0, layer - 1) * (radius / d)
                if (x - cx) ** 2 + (z - cz) ** 2 > max(0.5, r2 - shrink) ** 2:
                    continue
                B[(x, y, z)] = (top if layer == 0 else (under if layer <= 2 else "Stone"), None)


def fill(B, a, b, pick):
    for x in range(min(a[0], b[0]), max(a[0], b[0]) + 1):
        for y in range(min(a[1], b[1]), max(a[1], b[1]) + 1):
            for z in range(min(a[2], b[2]), max(a[2], b[2]) + 1):
                v = pick(x, y, z) if callable(pick) else pick
                if v:
                    B[(x, y, z)] = (v, None)


def arena_map(mode):
    """(blocks {cell: (id, tint)}, generator pads [(x, z, colour)], characters [(x, y, z, face x, face z)]) as the
    mode's Build makes it: Bed Wars with four teams, Sky Wars with four players on the ring at angle 0 (its random
    turn), after the cages open."""
    B, pads, chars = {}, [], []
    if mode == "BedWars":
        dirs = [(0, -1), (0, 1), (1, 0), (-1, 0)]
        for i, (dx, dz) in enumerate(dirs):
            px, pz = -dz, dx
            cx, cz = dx * 30, dz * 30
            kit_island(B, cx, 0, cz, 6, "Grass", "Dirt", 4)
            ax, az = cx + dx * 3, cz + dz * 3
            B[(ax, 1, az)] = ("Bed", TEAM_COLOURS[i])
            B[(ax + px, 1, az + pz)] = ("Bed", TEAM_COLOURS[i])
            gx, gz = cx + dx * 5, cz + dz * 5
            pads += [(gx, gz, PAD_COLOURS["Iron"]), (gx + px * 2, gz + pz * 2, PAD_COLOURS["Gold"])]
        for sx, sz in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            kit_island(B, sx * 19, 0, sz * 19, 3, "Grass", "Dirt", 3)
            pads.append((sx * 19, sz * 19, PAD_COLOURS["Diamond"]))
        kit_island(B, 0, 0, 0, 6, "Stone", "Stone", 4)
        pads += [(-2, 0, PAD_COLOURS["Emerald"]), (2, 0, PAD_COLOURS["Emerald"])]
        chars.append((-13.0, 0.0, -92.0, 0.15, -1.0))
    elif mode == "SkyWars":
        for k in range(4):
            a = k / 4.0 * math.tau
            p = (round(math.cos(a) * 22), round(math.sin(a) * 22))
            kit_island(B, p[0], 0, p[1], 3, "Grass", "Dirt", 3)
            L = math.hypot(*p)
            out = (p[0] / L, p[1] / L)
            B[(p[0] + round(out[0] * 2), 1, p[1] + round(out[1] * 2))] = ("Chest", None)
            tx, tz = p[0] - round(out[1] * 2), p[1] + round(out[0] * 2)
            for y in (1, 2, 3):
                B[(tx, y, tz)] = ("Log", None)
            B[(tx, 4, tz)] = ("Leaves", "#3C782E")
        kit_island(B, 0, 0, 0, 6, "Grass", "Stone", 5)
        for c in ((2, 2), (-2, 2), (2, -2), (-2, -2)):
            B[(c[0], 1, c[1])] = ("Chest", None)
        fill(B, (0, 1, 0), (0, 3, 0), "Stone")
        chars.append((74.5, 0.0, -5.5, 1.0, 0.0))
    elif mode == "Duels":
        fill(B, (-12, 0, -7), (12, 0, 7), lambda x, y, z: "Quartz" if (x + z) % 2 == 0 else "Stone")
        fill(B, (-12, -1, -7), (12, -1, 7), "Bedrock")
        for c in ((-12, -7), (12, -7), (-12, 7), (12, 7)):
            fill(B, (c[0], 1, c[1]), (c[0], 3, c[1]), "Brick")
        chars += [(-17.0, 0.0, -3.5, 1.0, 0.0), (27.0, 0.0, 0.0, -1.0, 0.0)]
    elif mode == "TNTRun":
        for y, blk in ((0, "Sand"), (-6, "Gravel"), (-12, "Sand")):
            fill(B, (-12, y, -12), (12, y, 12), blk)
        chars.append((13.1, 0.0, 29.9, 0.85, 0.53))
    elif mode == "Spleef":
        fill(B, (-10, 0, -10), (10, 0, 10), "Snow")
        fill(B, (-10, -6, -10), (10, -6, 10), "Snow")
        for a, b in (((-11, 0, -11), (11, 3, -11)), ((-11, 0, 11), (11, 3, 11)), ((-11, 0, -10), (-11, 3, 10)), ((11, 0, -10), (11, 3, 10))):
            fill(B, a, b, "Glass")
        chars.append((9.4, 0.0, -14.6, 0.62, 0.79))
    elif mode == "MurderMystery":
        S = 15
        fill(B, (-S, 0, -S), (S, 0, S), lambda x, y, z: "Planks" if (x // 3 + z // 3) % 2 == 0 else "Wood")
        for a, b in (((-S - 1, 0, -S - 1), (S + 1, 4, -S - 1)), ((-S - 1, 0, S + 1), (S + 1, 4, S + 1)), ((-S - 1, 0, -S), (-S - 1, 4, S)), ((S + 1, 0, -S), (S + 1, 4, S))):
            fill(B, a, b, "Brick")
        for wx in (-5, 5):
            fill(B, (wx, 1, -S), (wx, 3, S), lambda x, y, z: None if (abs(z - 10) <= 1 or abs(z) <= 1 or abs(z + 10) <= 1) else "Quartz")
        for wz in (-5, 5):
            fill(B, (-S, 1, wz), (S, 3, wz), lambda x, y, z: None if (abs(x - 10) <= 1 or abs(x) <= 1 or abs(x + 10) <= 1 or (x, y, z) in B) else "Quartz")
        for tx, tz in ((-10, -10), (10, 10), (-10, 10), (10, -10), (0, 0)):
            B[(tx, 1, tz)] = ("Log", None)
            B[(tx + 1, 1, tz)] = ("Log", None)
        fill(B, (-14, 1, -2), (-14, 2, 2), "Planks")
        fill(B, (14, 1, -2), (14, 2, 2), "Planks")
        chars.append((-5.0, 0.0, 3.0, 0.0, -1.0))
    elif mode == "Training":
        kit_island(B, 0, 0, 0, 8, "Grass", "Dirt", 1)
        kit_island(B, 14, 0, 0, 3, "Grass", "Dirt", 1)
        fill(B, (-5, 1, -6), (5, 2, -6), "Cobble")
        for i, blk in enumerate(("Wool", "Clay", "Wood", "EndStone", "Obsidian", "Dirt", "Sand", "Log", "Glass")):
            B[(-4 + i, 1, 7)] = (blk, None)
        B[(-6, 1, 4)] = ("Bed", "#FF5555")
        B[(-5, 1, 4)] = ("Bed", "#FF5555")
        B[(6, 1, 4)] = ("Chest", None)
        pads += [(-3, 5, PAD_COLOURS["Iron"]), (-1, 5, PAD_COLOURS["Gold"]), (1, 5, PAD_COLOURS["Diamond"]), (3, 5, PAD_COLOURS["Emerald"])]
        chars.append((-2.5, 0.0, -1.5, 0.0, -1.0))
        chars += [(x * 3.0, 0.0, -12.0, 0.0, 1.0) for x in (-6, -2, 2, 6)]
    return B, pads, chars


def _R(key, pos, yaw=0.0, group="Core", cls="Backdrop", anchor="pivot", k=1.0, pane=None, turns=False, on=None):
    return {"key": key, "pos": tuple(float(v) for v in pos), "yaw": float(yaw), "group": group, "class": cls, "anchor": anchor, "k": k, "pane": pane, "turns": turns, "on": on}


# ─── Block isles (architecture-arenas REVISION 2, section 1a) ─────────────────────────────────────────────────────
# An isle is whole cells of the map's own blocks: shape cell (i, j, k), j 0 the top layer, sits at frame cell
# (x/3 + i, y/3 + j, z/3 + k) for an isle at pos (x, y, z) (the top centre of its cell (0, 0, 0), so its surface is at
# pos y), its (i, k) turned by its yaw as section 1 turns (x, z). In play each box is one Part drawn as SetBlock draws
# its block; the stills draw every cell as the map's own cubes are drawn, which is what those Parts must look like.
ISLE_SHAPES = {  # (box, role, min cell, max cell), inclusive; every extent odd (TileParity "odd")
    "IsleL": [("L1", "top", (-6, 0, -3), (6, 0, 3)), ("L2", "top", (-5, 0, -4), (5, 0, -4)), ("L3", "top", (-5, 0, 4), (5, 0, 4)),
              ("L4", "under", (-5, -1, -3), (5, -1, 3)), ("L5", "core", (-4, -2, -2), (4, -2, 2)), ("L6", "core", (-2, -3, -1), (2, -3, 1))],
    "IsleM": [("M1", "top", (-3, 0, -2), (3, 0, 2)), ("M2", "top", (-2, 0, -3), (2, 0, -3)), ("M3", "top", (-2, 0, 3), (2, 0, 3)),
              ("M4", "under", (-2, -1, -2), (2, -1, 2)), ("M5", "core", (-1, -2, -1), (1, -2, 1))],
    "IsleS": [("S1", "top", (-2, 0, -2), (2, 0, 2)), ("S2", "under", (-1, -1, -1), (1, -1, 1)), ("S3", "core", (0, -2, 0), (0, -2, 0))],
    "SlabUnder": [("U1", "under", (-11, 0, -6), (11, 0, 6)), ("U2", "core", (-9, -1, -4), (9, -1, 4)), ("U3", "core", (-5, -2, -2), (5, -2, 2)),
                  ("U4", "core", (-1, -3, 0), (1, -3, 0))],
}
ISLE_THEMES = {
    "Grass": {"top": "Grass", "under": "Dirt", "core": "Stone"}, "Snow": {"top": "Snow", "under": "Dirt", "core": "Stone"},
    "Sand": {"top": "Sand", "under": "Gravel", "core": "Stone"}, "Stone": {"top": "Stone", "under": "Stone", "core": "Stone"},
}
TOPFACE_BLOCKS = {"Grass"}  # Shared.Blocks rows with a TopFace (Assets.BlockFaces.GrassTop on Face Top)
SEAT_INSET = 0.2
SEAT_BASE = {"Tree_Far_Green": 2.5}  # its one mesh is its canopy: a square of this half-width about the pivot
ARENA_STANDINS = {"Pine_Snow": ("Tree_Small_Green", 1.0), "Ruin_Arch": ("Arch_Timber", 1.0)}  # Seat runs for these too


def _check_isle_shapes():
    for shape, boxes in ISLE_SHAPES.items():
        seen = set()
        for name, role, lo, hi in boxes:
            if any((hi[a] - lo[a] + 1) < 1 or (hi[a] - lo[a] + 1) % 2 == 0 for a in range(3)):
                raise RuntimeError("isle %s box %s has an even or empty extent" % (shape, name))
            for x in range(lo[0], hi[0] + 1):
                for y in range(lo[1], hi[1] + 1):
                    for z in range(lo[2], hi[2] + 1):
                        if (x, y, z) in seen:
                            raise RuntimeError("isle %s box %s overlaps another box at %s" % (shape, name, (x, y, z)))
                        seen.add((x, y, z))


_check_isle_shapes()


def _I(isle_id, shape, theme, pos, yaw=0, group="Core", cls="Backdrop", turns=False):
    """A block isle row: pos the top centre of its shape cell (0, 0, 0), every coordinate a multiple of 3."""
    if any(abs(v / 3.0 - round(v / 3.0)) > 1e-9 for v in pos) or yaw % 90:
        raise RuntimeError("block isle %s is off the grid (pos %s, yaw %s)" % (isle_id, pos, yaw))
    return {"isle": isle_id, "shape": shape, "theme": theme, "pos": tuple(float(v) for v in pos), "yaw": int(yaw) % 360, "group": group, "class": cls, "turns": turns}


def _far(theme, spots, group, prefix, tree="Tree_Far_Green", shape="IsleS"):
    """Far isles at spots, not turned, each with tree seated on its centre (none if tree is None)."""
    isles, rows = [], []
    for i, p in enumerate(spots):
        iid = "%s%d" % (prefix, i + 1)
        isles.append(_I(iid, shape, theme, p, 0, group))
        if tree:
            rows.append(_R(tree, p, 0, group, on=iid))
    return isles, rows


def _turn_cell(i, k, deg):
    a = math.radians(deg)
    c, s = int(round(math.cos(a))), int(round(math.sin(a)))
    return i * c + k * s, -i * s + k * c


def isle_boxes(isle):
    """An expanded isle's boxes in frame cells: [(block, role, box name, (x0, y0, z0), (x1, y1, z1))]."""
    th = ISLE_THEMES[isle["theme"]]
    px, py, pz = (int(round(v / 3.0)) for v in isle["pos"])
    out = []
    for name, role, lo, hi in ISLE_SHAPES[isle["shape"]]:
        a, b = _turn_cell(lo[0], lo[2], isle["yaw"]), _turn_cell(hi[0], hi[2], isle["yaw"])
        x0, x1 = sorted((a[0], b[0]))
        z0, z1 = sorted((a[1], b[1]))
        out.append((th[role], role, name, (px + x0, py + lo[1], pz + z0), (px + x1, py + hi[1], pz + z1)))
    return out


def isle_parts_tris(isle):
    bx = isle_boxes(isle)
    return len(bx), 12 * len(bx) + 2 * sum(1 for b in bx if b[1] == "top" and b[0] in TOPFACE_BLOCKS)


# Section 4's rows, REVISION 2 as written (Bed Wars' team rows and isles in Team1's frame, {B} its banner). A row with
# on stands on that isle (the Seat rule); a turned row's on resolves to the isle of the same turn, a team row's to the
# isle of the same team. Stacked pieces (the third crate, Turret_Upper/_Spire, banners on turrets) carry no on.
_BW_FLOWERS = [((12, 0, -81), 0, "Flowers_Asters"), ((-9, 0, -78), 90, "Flowers_Asters"), ((15, 0, -96), 180, "Flowers_Asters"), ((9, 0, -75), 0, "Grass_Tuft"), ((-15, 0, -84), 90, "Grass_Tuft")]
_DU_FAR, _DU_TREES = _far("Grass", [(0, -21, -261), (0, 15, 279), (-300, 6, 90), (300, -9, -90)], "Extra", "Far")
_TN_FAR, _ = _far("Sand", [(279, -30, 0), (165, 24, 285), (-141, -30, 243), (-330, 24, 0), (-141, -30, -243), (165, 24, -285)], "Extra", "Far", tree=None)
_SP_FAR, _ = _far("Snow", [(279, 24, 0), (165, -30, 285), (-141, 24, 243), (-330, -30, 0), (-141, 24, -243), (165, -30, -285)], "Extra", "Far", tree=None)
_TR_FAR, _TR_TREES = _far("Grass", [(231, 21, -60), (-240, -15, -39), (60, 24, 261), (-81, -24, -261)], "Extra", "Far")
ARENA_ROWS = {
    "BedWars": {
        "team_isles": [_I("Home", "IsleL", "Grass", (0, -6, -189), 0, "Team1")],
        "team": [
            _R("Pillar_Stone", (-6, -6, -183), 0, "Team1", on="Home"), _R("Pillar_Stone", (6, -6, -183), 0, "Team1", on="Home"),
            _R("{B}", (-6, -6, -181.5), 0, "Team1", on="Home"), _R("{B}", (6, -6, -181.5), 0, "Team1", on="Home"),
            _R("Tree_Large_Green", (12, -6, -194), 0, "Team1", on="Home"),
            _R("Shrine_Ring", (0, 0.02, -105), 0, "Team1", "Inlay"), _R("Shrine_Ring", (6, 0.02, -105), 0, "Team1", "Inlay"),
            _R("Shrine_Drip", (0, -6, -105), 0, "Team1", "Underside", "boxTop", pane="#E6E6E6"),
            _R("Shrine_Drip", (6, -6, -105), 0, "Team1", "Underside", "boxTop", pane="#FFC828"),
            _R("Lantern_Post_A", (0, -6, -180), 0, "Team1Extra", on="Home"),
            _R("Rock_Medium", (-13, -6, -193), 40, "Team1Extra", on="Home"),
        ] + [_R(k_, p, yaw, "Team1Extra", "CellSkin") for p, yaw, k_ in _BW_FLOWERS] + [
            _R("Roots_Hanging", (-3, -15, -87), 0, "Team1Extra", "Underside", "boxTop", k=0.8),
            _R("Roots_Hanging", (3, -15, -93), 0, "Team1Extra", "Underside", "boxTop", k=0.8),
        ],
        "teams": [(1, 0.0, "Banner_Red"), (2, 180.0, "Banner_Blue"), (3, 270.0, "Banner_Green"), (4, 90.0, "Banner_Gold")],
        "isles": [_I("Diag", "IsleS", "Grass", (177, -18, 177), 0, "Always", turns=True)],
        "rows": [
            _R("Shrine_Ring", (57, 0.02, 57), 0, "Always", "Inlay", turns=True),
            _R("Shrine_Drip", (57, -12, 57), 0, "Always", "Underside", "boxTop", pane="#5AE6E6", turns=True),
            _R("Shrine_Ring", (-6, 0.02, 0), 0, "Always", "Inlay"), _R("Shrine_Ring", (6, 0.02, 0), 0, "Always", "Inlay"),
            _R("Shrine_Drip", (-6, -12, 0), 0, "Always", "Underside", "boxTop", pane="#3CDC64"),
            _R("Shrine_Drip", (6, -12, 0), 0, "Always", "Underside", "boxTop", pane="#3CDC64"),
            _R("Roots_Hanging", (0, -15, 0), 0, "Always", "Underside", "boxTop", k=0.8), _R("Roots_Hanging", (3, -15, -3), 0, "Always", "Underside", "boxTop", k=0.8),
            _R("Tree_Far_Green", (177, -18, 177), 0, "AlwaysExtra", turns=True, on="Diag"),
        ],
    },
    "SkyWars": {
        "isles": [_I("Ruin", "IsleL", "Grass", (174, -12, 0), 90, turns=True), _I("Pillars", "IsleM", "Grass", (153, 15, 153), 0, turns=True),
                  _I("Far1", "IsleS", "Grass", (285, 30, 117), 0, "Extra", turns=True), _I("Far2", "IsleS", "Grass", (138, -24, 333), 0, "Extra", turns=True)],
        "rows": [
            _R("Ruin_Arch", (165, -12, 0), 270, turns=True, on="Ruin"), _R("Tree_Large_Green", (181, -12, 11), 0, turns=True, on="Ruin"),
            _R("Pillar_Stone", (149, 15, 149), 0, turns=True, on="Pillars"), _R("Pillar_Stone", (157, 15, 155), 30, k=0.7, turns=True, on="Pillars"),
            _R("Tree_Far_Green", (285, 30, 117), 0, "Extra", turns=True, on="Far1"), _R("Tree_Far_Green", (138, -24, 333), 0, "Extra", turns=True, on="Far2"),
            _R("Rock_Boulder", (178, -12, -14), 60, "Extra", turns=True, on="Ruin"), _R("Rock_Medium", (182, -12, -4), 130, "Extra", turns=True, on="Ruin"),
            _R("Flagpole_Pennant", (168, -12, 10), 0, "Extra", turns=True, on="Ruin"), _R("Bush_Green", (171, -12, -9), 0, "Extra", turns=True, on="Ruin"),
        ]},
    "Duels": {
        "isles": [_I("West", "IsleL", "Grass", (-66, -6, 0), 0), _I("East", "IsleL", "Grass", (66, -6, 0), 0),
                  _I("Slab", "SlabUnder", "Stone", (0, -6, 0), 0, "Core", "Underside")] + _DU_FAR,
        "rows": [
            _R("Turret_Lower_10", (-57, -6, 0), 0, on="West"), _R("Turret_Lower_10", (57, -6, 0), 180, on="East"),
            _R("Turret_Upper_10", (-57, 8, 0), 0), _R("Turret_Upper_10", (57, 8, 0), 180),
            _R("Turret_Spire_10", (-57, 21.5, 0), 0), _R("Turret_Spire_10", (57, 21.5, 0), 180),
            _R("Banner_Red", (-49.5, 0, 0), 90), _R("Banner_Blue", (49.5, 0, 0), 270),
        ] + [_R("Stand_Tiers_24", (x, 0, z), yaw) for z, yaw in ((29.5, 180), (-29.5, 0)) for x in (-24, 0, 24)]
          + [_R("Flagpole_Pennant", (sx * 38, 0, sz * 36), 0 if sx > 0 else 180, "Extra") for sx in (1, -1) for sz in (1, -1)]
          + [_R("Lantern_Post_A", (sx * 52, -6, sz * 8.5), 0, "Extra", on="West" if sx < 0 else "East") for sx in (-1, 1) for sz in (-1, 1)] + [
            _R("Tree_Small_Green", (-75, -6, -6), 0, "Extra", on="West"), _R("Tree_Small_Green", (75, -6, 6), 180, "Extra", on="East"),
            _R("Roots_Hanging", (-12, -15, 0), 0, "Extra", "Underside", "boxTop"), _R("Roots_Hanging", (12, -15, 0), 0, "Extra", "Underside", "boxTop"),
        ] + _DU_TREES},
    "TNTRun": {
        "isles": [_I("Quarry", "IsleL", "Sand", (81, -21, 81), 0, turns=True), _I("Mesa", "IsleS", "Sand", (114, 9, 0), 0, turns=True)] + _TN_FAR,
        "rows": [
            _R("Rock_Boulder", (70, -21, 89), 20, turns=True, on="Quarry"), _R("Rock_Boulder", (92, -21, 74), 140, turns=True, on="Quarry"),
            _R("Block_Crate", (85, -21, 85), 0, "Extra", turns=True, on="Quarry"), _R("Block_Crate", (88.5, -21, 85), 0, "Extra", turns=True, on="Quarry"),
            _R("Block_Crate", (86.5, -18, 85), 0, "Extra", turns=True),
            _R("Barrel", (79, -21, 91), 0, "Extra", turns=True, on="Quarry"), _R("Lantern_Post_A", (91, -21, 91), 0, "Extra", turns=True, on="Quarry"),
            _R("Rock_Medium", (67, -21, 77), 0, "Extra", turns=True, on="Quarry"), _R("Rock_Medium", (97, -21, 85), 0, "Extra", turns=True, on="Quarry"),
        ]},
    "Spleef": {
        "isles": [_I("Peak", "IsleL", "Snow", (72, -15, 72), 0, turns=True), _I("Knoll", "IsleS", "Snow", (111, 15, 0), 0, turns=True)] + _SP_FAR,
        "rows": [
            _R("Pine_Snow", (66, -15, 80), 0, turns=True, on="Peak"), _R("Pine_Snow", (80, -15, 64), 70, turns=True, on="Peak"),
            _R("Pine_Snow", (111, 15, 0), 0, turns=True, on="Knoll"),
            _R("Rock_Medium", (60, -15, 70), 0, "Extra", turns=True, on="Peak"), _R("Rock_Medium", (84, -15, 76), 0, "Extra", turns=True, on="Peak"),
            _R("Pine_Snow", (78, -15, 81), 0, "Extra", turns=True, on="Peak"), _R("Lantern_Post_A", (64, -15, 66), 0, "Extra", turns=True, on="Peak"),
        ]},
    "MurderMystery": {"rows": [
        _R("Turret_Lower_10", (61, -3, 61), 0, turns=True), _R("Turret_Upper_10", (61, 11, 61), 0, turns=True), _R("Turret_Spire_10", (61, 24.5, 61), 0, turns=True),
        _R("Tree_Large_Green", (0, -3, 66), 0, turns=True), _R("Tree_Far_Green", (30, -3, 64), 0, turns=True),
    ] + [_R("Skin_Table_2x1", (x, 0, z), 0, "Core", "BlockSkin") for x, z in ((-28.5, -30), (31.5, 30), (-28.5, 30), (31.5, -30), (1.5, 0))] + [
        _R("Skin_Bookcase_5x2", (42, 0, 0), 270, "Core", "BlockSkin"), _R("Skin_Bookcase_5x2", (-42, 0, 0), 90, "Core", "BlockSkin"),
    ] + [_R("Painting_" + n, p, yaw, "Extra", "WallSkin") for n, p, yaw in (
        ("Hills", (-31.5, 4.5, -46.5), 0), ("Peaks", (0, 4.5, -46.5), 0), ("Ship", (31.5, 4.5, -46.5), 0),
        ("Ship", (-31.5, 4.5, 46.5), 180), ("Hills", (0, 4.5, 46.5), 180), ("Peaks", (31.5, 4.5, 46.5), 180),
        ("Peaks", (-46.5, 4.5, -31.5), 90), ("Portrait", (-46.5, 8.5, 0), 90), ("Hills", (-46.5, 4.5, 31.5), 90),
        ("Hills", (46.5, 4.5, -31.5), 270), ("Portrait", (46.5, 8.5, 0), 270), ("Ship", (46.5, 4.5, 31.5), 270),
        ("Portrait", (-13.5, 4.5, 9.25), 90), ("Portrait", (13.5, 4.5, -9.25), 270), ("Portrait", (-9.25, 4.5, -13.5), 0), ("Portrait", (9.25, 4.5, 13.5), 180))]
      + [_R("Sconce_Candle", p, yaw, "Extra", "WallSkin") for p, yaw in (((-7, 0, -46.5), 0), ((7, 0, -46.5), 0), ((-7, 0, 46.5), 180), ((7, 0, 46.5), 180),
                                                                       ((-46.5, 0, -7), 90), ((-46.5, 0, 7), 90), ((46.5, 0, -7), 270), ((46.5, 0, 7), 270))]
      + [_R("Shelf_Wall_MM", p, yaw, "Extra", "WallSkin") for p, yaw in (((-46.5, 7.4, -39), 90), ((-46.5, 7.4, 39), 90), ((46.5, 7.4, -39), 270), ((46.5, 7.4, 39), 270),
                                                                       ((-9.25, 7.4, -16.5), 180), ((9.25, 7.4, -16.5), 180), ((-9.25, 7.4, 16.5), 0), ((9.25, 7.4, 16.5), 0))]
      + [_R("Rug_Woven_10", (x, 0.02, z), 0, "Extra", "Inlay") for x, z in ((-28.5, -30), (31.5, 30), (-28.5, 30), (31.5, -30), (1.5, 0))]
      + [_R("Carpet_Runner_28", p, yaw, "Extra", "Inlay") for p, yaw in (((0, 0.02, -19.25), 0), ((0, 0.02, 19.25), 0), ((-19, 0.02, 0), 90), ((20.75, 0.02, 0), 90))]
      + [_R("Candle_Cluster", (x, 3.15, z), 0, "Extra", "BlockSkin", k=0.75) for x, z in ((-28.5, -30), (31.5, 30), (-28.5, 30), (31.5, -30), (1.5, 0))]},
    "Training": {
        "isles": [_I("Yard", "IsleL", "Grass", (0, -3, -111), 0), _I("SideE", "IsleM", "Grass", (111, -9, 69), 0), _I("SideW", "IsleM", "Grass", (-111, -9, 69), 0)] + _TR_FAR,
        "rows": [
            _R("Tree_Large_Green", (-13.5, -3, -112), 0, on="Yard"),
            _R("Tree_Far_Green", (111, -9, 69), 0, on="SideE"), _R("Tree_Far_Green", (-111, -9, 69), 0, on="SideW"),
        ] + [_R("Target_Archery", (x, -3, -104), 0, "Extra", on="Yard") for x in (-12, -4, 4, 12)]
          + [_R("Hay_Bale", (x, -3, -108), 0, "Extra", on="Yard") for x in (-6, 0, 6)] + [
            _R("Weapon_Rack", (16, -3, -114), 270, "Extra", on="Yard"),
            _R("Training_Post", (6, -3, -113), 0, "Extra", on="Yard"), _R("Training_Post", (-4, -3, -116), 0, "Extra", on="Yard"),
            _R("Fence_Timber_4", (-12, -3, -99), 0, "Extra", on="Yard"), _R("Fence_Timber_4", (12, -3, -99), 0, "Extra", on="Yard"),
            _R("Lantern_Post_A", (0, -3, -100), 0, "Extra", on="Yard"),
            _R("Pillar_Stone", (-10, -3, -121), 0, "Extra", on="Yard"), _R("Pillar_Stone", (10, -3, -121), 0, "Extra", on="Yard"),
            _R("Banner_Red", (-10, -3, -119.5), 0, "Extra", on="Yard"), _R("Banner_Red", (10, -3, -119.5), 0, "Extra", on="Yard"),
            _R("Roots_Hanging", (39, -6, 6), 0, "Extra", "Underside", "boxTop"), _R("Roots_Hanging", (45, -6, -6), 0, "Extra", "Underside", "boxTop"),
            _R("Roots_Hanging", (0, -6, -22.5), 0, "Extra", "Underside", "boxTop"),
        ] + _TR_TREES},
}
del _BW_FLOWERS, _DU_FAR, _DU_TREES, _TN_FAR, _SP_FAR, _TR_FAR, _TR_TREES
# Section 4's part counts (REVISION 2), per group, every isle box a Part: set_counts must give exactly these.
ARENA_PARTS_R2 = {
    "BedWars": {"Always": 32, "AlwaysExtra": 4, "Team1": 20, "Team2": 20, "Team3": 20, "Team4": 20, "Team1Extra": 10, "Team2Extra": 10, "Team3Extra": 10, "Team4Extra": 10},
    "SkyWars": {"Core": 64, "Extra": 52}, "Duels": {"Core": 32, "Extra": 38}, "TNTRun": {"Core": 44, "Extra": 50},
    "Spleef": {"Core": 48, "Extra": 38}, "MurderMystery": {"Core": 31, "Extra": 59}, "Training": {"Core": 20, "Extra": 39},
}
ARENA_ISLES_R2 = {"BedWars": (8, 36), "SkyWars": (16, 68), "Duels": (7, 28), "TNTRun": (14, 54), "Spleef": (14, 54), "MurderMystery": (0, 0), "Training": (7, 28)}
# Section 5's main cameras (REVISION 2; the Game Master's in-Studio stills use the same), local studs, and captions.
ARENA_SHOTS = {
    "BedWars": ("arena-look-bedwars.png", (0, 9, -84), (0, -2, -189), "BED WARS  -  your home isle of grass blocks behind the base, rings and crystals at the generators"),
    "SkyWars": ("arena-look-skywars.png", (66, 9, 0), (174, -6, 0), "SKY WARS  -  a ruined arch on a block isle across the void"),
    "Duels": ("arena-look-duels.png", (-27, 8, 0), (-57, 6, 0), "DUELS  -  your turret on its block isle, the stands along the floor"),
    "TNTRun": ("arena-look-tntrun.png", (0, 8, 30), (81, -18, 81), "TNT RUN  -  sand-and-gravel quarry isles with crates and boulders"),
    "Spleef": ("arena-look-spleef.png", (24, 8, 18), (72, -12, 72), "SPLEEF  -  snow isles with snowy pines, beyond the glass"),
    "MurderMystery": ("arena-look-murdermystery.png", (0, 6, 10), (0, 4, -40), "MURDER MYSTERY  -  the manor: tables, shelves, paintings, runners"),
    "Training": ("arena-look-training.png", (0, 14, -70), (0, -4, -111), "TRAINING  -  the practice-yard isle across the gap"),
}
# Under each main view, two closer looks (half size) at what it shows least (Bed Wars' are section 5's own).
ARENA_EXTRA = {
    "BedWars": [("a stone ring round each generator pad", (9.5, 6.5, -99.5), (3, 0, -106)), ("crystals of its colour hang under it", (14, -22, -112), (3, -9, -105))],
    "SkyWars": [("the arch on its isle: grass, dirt, stone", (147, 2, -26), (172, -10, 0)), ("stone pillars on a corner isle", (128, 24, 124), (153, 13, 153))],
    "Duels": [("the stands along the floor, your rival's turret", (-30, 9, -14), (57, 10, 6)), ("the stepped stone under the floor", (-44, -34, 40), (0, -14, 0))],
    "TNTRun": [("the quarry isle: crates, barrel, boulders", (58, -10, 52), (83, -21, 83)), ("its layers: sand over gravel over stone", (52, -27, 56), (81, -26, 81))],
    "Spleef": [("a snow isle with pines", (48, -2, 44), (72, -15, 72)), ("a snow knoll with its pine", (90, 22, -20), (111, 15, 0))],
    "MurderMystery": [("a dressed table, rug, shelf and painting", (22, 7, -20), (32, 2, -33)), ("the bookcase over the Planks", (30, 6, 5), (42, 3, 0))],
    "Training": [("from the dummies: the yard beyond the gap", (0, 14, 10), (0, -4, -111)), ("the yard: targets, bales, fences", (16, 4, -90), (0, -3, -110))],
}
CONTACT5 = "arena-pieces-contact.png"
CONTACT5_ISLES = "arena-isles-contact.png"


def _turn(pos, deg):
    a = math.radians(deg)
    x, y, z = pos
    return (round(x * math.cos(a) + z * math.sin(a), 6), y, round(-x * math.sin(a) + z * math.cos(a), 6))


def expand_rows(mode):
    """Every placed row of a mode: turns and teams expanded (a turned row's yaw is its yaw plus the turn), on resolved
    to the expanded isle id of the same turn or team."""
    spec = ARENA_ROWS[mode]
    out = []
    for r in spec.get("rows", []):
        for th in ((0.0, 90.0, 180.0, 270.0) if r["turns"] else (0.0,)):
            on = r["on"] and (r["on"] + ("@%d" % th if r["turns"] else ""))
            out.append(dict(r, pos=_turn(r["pos"], th), yaw=(r["yaw"] + th) % 360.0, on=on))
    for idx, th, banner in spec.get("teams", []):
        for r in spec["team"]:
            out.append(dict(r, key=banner if r["key"] == "{B}" else r["key"], pos=_turn(r["pos"], th), yaw=(r["yaw"] + th) % 360.0,
                            group=r["group"].replace("Team1", "Team%d" % idx), on=r["on"] and "Team%d.%s" % (idx, r["on"])))
    return out


def expand_isles(mode):
    """Every block isle of a mode, turns and teams expanded: ids <id>@<turn> and Team<i>.<id>."""
    spec = ARENA_ROWS[mode]
    out = []
    for r in spec.get("isles", []):
        for th in ((0, 90, 180, 270) if r["turns"] else (0,)):
            out.append(dict(r, id=r["isle"] + ("@%d" % th if r["turns"] else ""), pos=_turn(r["pos"], th), yaw=(r["yaw"] + th) % 360))
    for idx, th, _banner in spec.get("teams", []):
        for r in spec.get("team_isles", []):
            out.append(dict(r, id="Team%d.%s" % (idx, r["isle"]), pos=_turn(r["pos"], th), yaw=int(r["yaw"] + th) % 360,
                            group=r["group"].replace("Team1", "Team%d" % idx)))
    return out


def isle_cells(isles):
    """{frame cell: (block, None)} of every isle given, and the overlaps found (a cell two isles share)."""
    cells, clash = {}, []
    for isle in isles:
        for block, _role, _name, lo, hi in isle_boxes(isle):
            for x in range(lo[0], hi[0] + 1):
                for y in range(lo[1], hi[1] + 1):
                    for z in range(lo[2], hi[2] + 1):
                        if (x, y, z) in cells:
                            clash.append((isle["id"], (x, y, z)))
                        cells[(x, y, z)] = (block, None)
    return cells, clash


def _rot_y(v, deg):
    a = math.radians(deg)
    return (v[0] * math.cos(a) + v[2] * math.sin(a), v[1], -v[0] * math.sin(a) + v[2] * math.cos(a))


def piece_boxes(parts, main_only=False):
    boxes = {}
    for key in PIECES:
        meshes = [m for m, owner in parts.values() if owner == key and (m.main or not main_only)]
        if meshes:
            boxes[key] = pv_box(meshes)
    return boxes


def row_pivot(r, boxes):
    """The pivot a row puts its piece at: pos itself, or (boxTop) pos less the piece's box top centre, scaled and turned."""
    if r["anchor"] != "boxTop":
        return r["pos"]
    lo, hi = boxes[r["key"]]
    off = _rot_y(((lo[0] + hi[0]) / 2 * r["k"], hi[1] * r["k"], (lo[2] + hi[2]) / 2 * r["k"]), r["yaw"])
    return tuple(r["pos"][i] - off[i] for i in range(3))


def set_counts(parts, mode):
    """Parts (MeshParts, Collision boxes stripped; one Part a block-isle box) and triangles (panes included; 12 a box,
    2 a TopFace) of a mode's set, per group."""
    groups = {}
    for r in expand_rows(mode):
        meshes = [m for m, owner in parts.values() if owner == r["key"]]
        g = groups.setdefault(r["group"], [0, 0])
        g[0] += len(meshes)
        g[1] += sum(m.tris for m in meshes)
    for isle in expand_isles(mode):
        n, t = isle_parts_tris(isle)
        g = groups.setdefault(isle["group"], [0, 0])
        g[0] += n
        g[1] += t
    return groups


def seat_footprint(key, k, yaw, mains):
    """A seated piece's footprint about its pivot, (x0, z0, x1, z1) in the set frame: SEAT_BASE's square, or the XZ
    box of its main mesh after scale and yaw (the box of the turned corners)."""
    if key in SEAT_BASE:
        h = SEAT_BASE[key] * k
        return (-h, -h, h, h)
    lo, hi = mains[key]
    pts = [_rot_y((x * k, 0.0, z * k), yaw) for x in (lo[0], hi[0]) for z in (lo[2], hi[2])]
    return (min(p[0] for p in pts), min(p[2] for p in pts), max(p[0] for p in pts), max(p[2] for p in pts))


def seat_check(parts, mode):
    """Section 1a's Seat rule on every row with on, for the real piece and its stand-in: pivot y on the isle's surface
    (0.01), the footprint grown by SEAT_INSET over top cells of that isle only. Returns (failures, rows checked, worst
    margin as (studs, key, isle)): a failure is (key, pos, isle, what)."""
    mains = piece_boxes(parts, main_only=True)
    isles = {i["id"]: i for i in expand_isles(mode)}
    tops = {}
    for iid, isle in isles.items():
        tops[iid] = {(lo[0] + dx, lo[2] + dz) for _b, role, _n, lo, hi in isle_boxes(isle) if role == "top"
                     for dx in range(hi[0] - lo[0] + 1) for dz in range(hi[2] - lo[2] + 1)}
    bad, checked, margin = [], 0, None
    for r in expand_rows(mode):
        if not r["on"]:
            continue
        isle = isles.get(r["on"])
        if isle is None:
            bad.append((r["key"], r["pos"], r["on"], "no such isle"))
            continue
        for key, kk in [(r["key"], r["k"])] + ([(ARENA_STANDINS[r["key"]][0], ARENA_STANDINS[r["key"]][1] * r["k"])] if r["key"] in ARENA_STANDINS else []):
            checked += 1
            if abs(r["pos"][1] - isle["pos"][1]) > 0.01:
                bad.append((key, r["pos"], r["on"], "pivot y %.2f, surface %.2f" % (r["pos"][1], isle["pos"][1])))
                continue
            fx0, fz0, fx1, fz1 = seat_footprint(key, kk, r["yaw"], mains)
            x0, z0 = r["pos"][0] + fx0 - SEAT_INSET, r["pos"][2] + fz0 - SEAT_INSET
            x1, z1 = r["pos"][0] + fx1 + SEAT_INSET, r["pos"][2] + fz1 + SEAT_INSET
            cx0, cx1 = int(math.floor((x0 + 1.5) / 3.0 + 1e-9)), int(math.ceil((x1 + 1.5) / 3.0 - 1e-9)) - 1
            cz0, cz1 = int(math.floor((z0 + 1.5) / 3.0 + 1e-9)), int(math.ceil((z1 + 1.5) / 3.0 - 1e-9)) - 1
            off = [(cx, cz) for cx in range(cx0, cx1 + 1) for cz in range(cz0, cz1 + 1) if (cx, cz) not in tops[r["on"]]]
            if off:
                bad.append((key, r["pos"], r["on"], "footprint over %d cell(s) that are not its top, e.g. %s" % (len(off), off[0])))
                continue
            # how far the grown footprint stays inside the top cells' union along x and z (the tightest side)
            m = min(_inside_margin(tops[r["on"]], x0, z0, x1, z1))
            if margin is None or m < margin[0]:
                margin = (m, key, r["on"])
    return bad, checked, margin


def _inside_margin(top, x0, z0, x1, z1):
    """How far each side of a box (already over top cells only) could move out before a cell that is not a top cell
    comes under it: exact, from the cell lines (cell c spans 3c - 1.5 .. 3c + 1.5)."""
    def line_lo(v):
        return int(math.floor((v + 1.5) / 3.0 + 1e-9))

    def line_hi(v):
        return int(math.ceil((v + 1.5) / 3.0 - 1e-9)) - 1

    cx0, cx1, cz0, cz1 = line_lo(x0), line_hi(x1), line_lo(z0), line_hi(z1)
    out = []
    for c in range(cx0 - 1, cx0 - 40, -1):  # -x: column c comes under the box once x0 passes 3c + 1.5
        if any((c, cz) not in top for cz in range(cz0, cz1 + 1)):
            out.append(x0 - (3 * c + 1.5))
            break
    for c in range(cz0 - 1, cz0 - 40, -1):
        if any((cx, c) not in top for cx in range(cx0, cx1 + 1)):
            out.append(z0 - (3 * c + 1.5))
            break
    for c in range(cx1 + 1, cx1 + 40):
        if any((c, cz) not in top for cz in range(cz0, cz1 + 1)):
            out.append((3 * c - 1.5) - x1)
            break
    for c in range(cz1 + 1, cz1 + 40):
        if any((cx, c) not in top for cx in range(cx0, cx1 + 1)):
            out.append((3 * c - 1.5) - z1)
            break
    return out


def compare_placements(mode):
    """The stills' rows and isles against the world-builder's art/world/arena-<mode>-placement.json once it is in
    REVISION 2's form (a top-level isles list): None while it is not, else (only here, only there) as sorted keys."""
    path = os.path.join(OUT, "arena-%s-placement.json" % mode.lower())
    if not os.path.exists(path):
        return None
    d = json.load(open(path, encoding="utf-8"))
    if "isles" not in d:
        return None

    def rkey(key, pos, yaw, anchor, k, on):
        return ("row", key, tuple(round(v, 2) for v in pos), round(yaw % 360.0, 1), anchor, round(k, 3), on or "")

    def ikey(iid, shape, theme, pos, yaw, cls):
        return ("isle", iid, shape, theme, tuple(round(v, 2) for v in pos), int(yaw) % 360, cls)

    theirs = []
    for r in d.get("rows", []):
        for th in ((0.0, 90.0, 180.0, 270.0) if r.get("turns") else (0.0,)):
            on = r.get("on") and (r["on"] + ("@%d" % th if r.get("turns") else ""))
            theirs.append(rkey(r["key"], _turn(r["pos"], th), r.get("yaw", 0.0) + th, r.get("anchor", "pivot"), r.get("scale", 1.0), on))
    for i in d.get("isles", []):
        for th in ((0, 90, 180, 270) if i.get("turns") else (0,)):
            theirs.append(ikey(i["id"] + ("@%d" % th if i.get("turns") else ""), i["shape"], i["theme"], _turn(i["pos"], th), i.get("yaw", 0) + th, i.get("class", "Backdrop")))
    team = d.get("team")
    if team:
        for t in team.get("teams", []):
            th = t["turn"]
            for r in team.get("rows", []):
                key = t["banner"] if r["key"].startswith("{") or r["key"] == "Banner" else r["key"]
                theirs.append(rkey(key, _turn(r["pos"], th), r.get("yaw", 0.0) + th, r.get("anchor", "pivot"), r.get("scale", 1.0), r.get("on") and "Team%d.%s" % (t["index"], r["on"]) if "index" in t else r.get("on")))
            for i in team.get("isles", []):
                theirs.append(ikey("Team%d.%s" % (t.get("index", 0), i["id"]), i["shape"], i["theme"], _turn(i["pos"], th), i.get("yaw", 0) + th, i.get("class", "Backdrop")))
    mine = [rkey(r["key"], r["pos"], r["yaw"], r["anchor"], r["k"], r["on"]) for r in expand_rows(mode)]
    mine += [ikey(i["id"], i["shape"], i["theme"], i["pos"], i["yaw"], i["class"]) for i in expand_isles(mode)]
    a, b = sorted(mine), sorted(theirs)
    return [x for x in a if x not in b], [x for x in b if x not in a]


def block_material(name, image, tint=None, alpha=None, colour=None):
    """A block face: its 16 px art, nearest filtered, under the Part's tint, under fog; or a flat colour (Glass)."""
    mat = bpy.data.materials.new(name)
    if mat.node_tree is None:
        mat.use_nodes = True
    mat.use_backface_culling = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    s = nt.nodes.new("ShaderNodeBsdfDiffuse")
    s.inputs["Roughness"].default_value = 1.0
    if image is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = image
        tex.interpolation = "Closest"
        if tint:
            mix = nt.nodes.new("ShaderNodeMix")
            mix.data_type = "RGBA"
            mix.blend_type = "MULTIPLY"
            mix.inputs[0].default_value = 1.0
            nt.links.new(tex.outputs["Color"], mix.inputs[6])
            mix.inputs[7].default_value = (*linear_rgb(tint), 1.0)
            nt.links.new(mix.outputs[2], s.inputs["Color"])
        else:
            nt.links.new(tex.outputs["Color"], s.inputs["Color"])
    else:
        s.inputs["Color"].default_value = (*linear_rgb(colour), 1.0)
    if alpha is not None:
        tr = nt.nodes.new("ShaderNodeBsdfTransparent")
        mx = nt.nodes.new("ShaderNodeMixShader")
        mx.inputs[0].default_value = (1.0 - alpha) * 0.55  # Glass: mostly see-through, a pale tint
        nt.links.new(tr.outputs[0], mx.inputs[1])
        nt.links.new(s.outputs[0], mx.inputs[2])
        fog_shader(nt, mx.outputs[0], out)
        mat.surface_render_method = "BLENDED"
    else:
        fog_shader(nt, s.outputs[0], out)
    return mat


FACES6 = [((1, 0, 0), "side"), ((-1, 0, 0), "side"), ((0, 0, 1), "side"), ((0, 0, -1), "side"), ((0, 1, 0), "top"), ((0, -1, 0), "bottom")]


def build_blocks(scene, B):
    """The map's blocks as one mesh per face material, hidden faces left out."""
    imgs = {}

    def img(name):
        if name not in imgs:
            im = bpy.data.images.load(os.path.join(ARENA_TEX, name + ".png"), check_existing=True)
            im.colorspace_settings.name = "sRGB"
            imgs[name] = im
        return imgs[name]

    groups = {}
    for (x, y, z), (bid, tint) in B.items():
        if bid == "Barrier":
            continue
        for (dx, dy, dz), kind in FACES6:
            nb = B.get((x + dx, y + dy, z + dz))
            if nb and nb[0] not in GLASS_LIKE and bid not in GLASS_LIKE:
                continue
            if nb and bid in GLASS_LIKE and nb[0] in GLASS_LIKE:
                continue
            if bid == "Glass":
                mkey = ("Glass", None)
            else:
                tex = {"Chest": "VW_ChestSide"}.get(bid, "VW_" + bid)
                if kind == "top" and bid in ("Grass", "TNT"):
                    tex = {"Grass": "GrassTop", "TNT": "TNTTop"}[bid]
                mkey = (tex, tint)
            n = Vector((dx, dy, dz))
            # a face's four corners (Roblox axes), wound outward (right x up = n); u along right, v along up
            up = Vector((0, 1, 0)) if dy == 0 else Vector((0, 0, -dy))
            right = up.cross(n)
            c = Vector((3.0 * x, 3.0 * y - 1.5, 3.0 * z)) + n * 1.5
            quad = [c - right * 1.5 - up * 1.5, c + right * 1.5 - up * 1.5, c + right * 1.5 + up * 1.5, c - right * 1.5 + up * 1.5]
            uvq = [(0, 0), (1, 0), (1, 1), (0, 1)]
            gv, gf, gu = groups.setdefault(mkey, ([], [], []))
            base = len(gv)
            gv.extend([(p.x, -p.z, p.y) for p in quad])
            gf.append((base, base + 1, base + 2, base + 3))
            gu.extend(uvq)
    for mkey, (gv, gf, gu) in groups.items():
        tex, tint = mkey
        mat = block_material("Blk_%s_%s" % (tex, tint), None, alpha=0.55, colour="#C8E6FF") if tex == "Glass" else block_material("Blk_%s_%s" % (tex, tint), img(tex), tint=tint)
        me = bpy.data.meshes.new("Blocks_" + tex)
        me.from_pydata(gv, [], gf)
        layer = me.uv_layers.new(name="UVMap")
        layer.data.foreach_set("uv", [c for uv_ in gu for c in uv_])
        me.materials.append(mat)
        ob = bpy.data.objects.new("Blocks_%s_%s" % (tex, tint), me)
        scene.collection.objects.link(ob)


def build_pads(scene, pads):
    for i, (x, z, colour) in enumerate(pads):
        me = bpy.data.meshes.new("Pad%d" % i)
        x0, x1, z0, z1, y0, y1 = 3 * x - 1.35, 3 * x + 1.35, 3 * z - 1.35, 3 * z + 1.35, 0.0, 0.3
        v = [(x0, -z0, y0), (x1, -z0, y0), (x1, -z1, y0), (x0, -z1, y0), (x0, -z0, y1), (x1, -z0, y1), (x1, -z1, y1), (x0, -z1, y1)]
        me.from_pydata(v, [], [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (3, 2, 1, 0)])
        me.materials.append(still_material("PadNeon" + colour, emission=(colour, 1.6)))
        scene.collection.objects.link(bpy.data.objects.new("Pad%d" % i, me))


def weld_set(parts, keys, images, neon_mats):
    """Weld-shaded copies (what Roblox shades) on the plastic of every mesh of the pieces named."""
    mats = {sheet: plastic_material("ArenaWeld%d" % sheet, img) for sheet, img in images.items()}
    out = {}
    for key, (m, owner) in parts.items():
        if owner in keys:
            if m.neon and m.neon_colour not in neon_mats:
                neon_mats[m.neon_colour] = still_material("Neon" + m.neon_colour, emission=(m.neon_colour, 1.4))
            ob, _n = to_blender(m, neon_mats[m.neon_colour] if m.neon else mats[m.atlas], weld=True)
            out[key] = ob
    return out


def place_rows(scene, parts, weld, rows, boxes, neon_mats):
    """Every row's meshes as copies of the weld objects at its pivot, turned and scaled; panes in the row's colour."""
    for i, r in enumerate(rows):
        pv = row_pivot(r, boxes)
        for k, (m, owner) in parts.items():
            if owner != r["key"]:
                continue
            ob = bpy.data.objects.new("%s.r%d" % (k, i), weld[k].data)
            ob.location = rb_v(*pv)
            ob.rotation_euler = (0.0, 0.0, math.radians(180.0 + r["yaw"]))
            ob.scale = (r["k"],) * 3
            scene.collection.objects.link(ob)
            if m.neon and r["pane"]:
                if r["pane"] not in neon_mats:
                    neon_mats[r["pane"]] = still_material("Neon" + r["pane"], emission=(r["pane"], 1.4))
                ob.material_slots[0].link = "OBJECT"
                ob.material_slots[0].material = neon_mats[r["pane"]]


def caption(scene, px, text):
    h, w = px.shape[:2]
    size = max(16, h // 34)
    lbl = label_layer(scene, w, h, [(26, h - size - 30, size, text, "#141414"), (24, h - size - 32, size, text, "#FFFFFF")])
    return over(px, lbl)


def arena_stills(scene, parts, images, neon_mats):
    """Gate M (architecture-arenas section 5, REVISION 2): the seven arena-look stills, arena-pieces-contact.png and
    arena-isles-contact.png. Returns the files and the report lines (Seat, counts, the JSON comparison)."""
    import tempfile

    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    samples = 16 if draft else 64
    w, h = (800, 450) if draft else (1600, 900)
    only = set(filter(None, os.environ.get("VW_WORLD_ARENAS", ",".join(ARENA_SHOTS) + ",contact,isles").split(",")))
    outdir = os.environ.get("VW_WORLD_ARENA_OUT") or OUT  # framing aid: drafts elsewhere
    boxes = piece_boxes(parts)
    keys = {r["key"] for mode in ARENA_ROWS for r in expand_rows(mode)} | {k for k, p in PIECES.items() if p["batch"] >= KIT5_SINCE} | {v[0] for v in ARENA_STANDINS.values()}
    keys |= {p for p, _k in ISLE_CONTACT_PIECES.values()}
    weld = weld_set(parts, keys, images, neon_mats)
    tmp = os.path.join(tempfile.gettempdir(), "_vw_arena_still.png")
    written, report = [], []
    for mode, (fname, cam, aim_at, text) in ARENA_SHOTS.items():
        bad, checked, margin = seat_check(parts, mode)
        report.append("%s: Seat %d rows (stand-ins included) %s" % (mode, checked, ("all on their isle's top cells; tightest %s on %s, %.2f studs (after the 0.2 inset) from a cell that is not top" % (margin[1], margin[2], margin[0]) if margin is not None else "none seated") if not bad else "FAIL: " + "; ".join("%s at %s on %s: %s" % b for b in bad)))
        if mode not in only:
            continue
        for ob in list(scene.collection.objects):
            bpy.data.objects.remove(ob, do_unlink=True)
        B, pads, chars = arena_map(mode)
        cells, clash = isle_cells(expand_isles(mode))
        inside = [c for c in cells if c in B]
        if clash or inside:
            raise RuntimeError("%s: block isles overlap each other (%d) or the map (%d)" % (mode, len(clash), len(inside)))
        B.update(cells)
        build_blocks(scene, B)
        build_pads(scene, pads)
        place_rows(scene, parts, weld, expand_rows(mode), boxes, neon_mats)
        for x, y, z, fx, fz in chars:
            character_at(scene, x, z, fx, fz, y=y)
        add_sun(scene, NOON_SUN_TO, NOON_SUN[0], NOON_SUN[1], angle=1.0)
        make_day_world(scene, *NOON_AMBIENT)
        set_fog_params(*NOON_FOG)
        scene.eevee.shadow_pool_size = "1024"
        px = _render_to(scene, cam, aim_at, w, h, samples, tmp)
        panels = []
        for label, c2, a2 in ARENA_EXTRA[mode]:
            panels.append((_render_to(scene, c2, a2, w // 2, h // 2, samples, tmp), label))
        px = caption(scene, px, text)
        sheet = np.ones((h + h // 2, w, 4), dtype=np.float32)
        sheet[h // 2:, :] = px
        for i, (pp, label) in enumerate(panels):
            pp = caption(scene, pp, label)
            sheet[:h // 2, i * (w // 2):(i + 1) * (w // 2)] = pp
        sheet[h // 2 - 2:h // 2 + 1, :, :3] = 1.0  # white rules between the views
        sheet[:h // 2, w // 2 - 1:w // 2 + 2, :3] = 1.0
        written.append(_save_px(sheet, os.path.join(outdir, fname)))
    if "contact" in only:
        written.append(arena_contact(scene, parts, weld, os.path.join(outdir, CONTACT5), cols=4))
    if "isles" in only:
        written.append(arena_isles_contact(scene, parts, weld, boxes, neon_mats, os.path.join(outdir, CONTACT5_ISLES)))
    if os.path.exists(tmp):
        os.remove(tmp)
    return written, report


def arena_set_report(parts):
    """Each set's Parts and triangles per group against section 4 (REVISION 2), its isles, the Seat rule, and the stills'
    rows against the world-builder's placement JSON. Stops the run if a count is not section 4's or a row breaks Seat."""
    lines, bad = [], []
    for mode in ARENA_ROWS:
        groups = set_counts(parts, mode)
        isles = expand_isles(mode)
        n_isles, n_parts = len(isles), sum(isle_parts_tris(i)[0] for i in isles)
        want = ARENA_PARTS_R2[mode]
        got = {g_: n for g_, (n, _t) in groups.items()}
        if got != want:
            bad.append("%s parts %s, section 4 %s" % (mode, got, want))
        if (n_isles, n_parts) != ARENA_ISLES_R2[mode]:
            bad.append("%s isles %d / %d parts, section 7 %s" % (mode, n_isles, n_parts, ARENA_ISLES_R2[mode]))
        seat_bad, checked, margin = seat_check(parts, mode)
        if seat_bad:
            bad.append("%s Seat: %s" % (mode, "; ".join("%s at %s on %s: %s" % b_ for b_ in seat_bad)))
        cmp = compare_placements(mode)
        lines.append("%-13s %s; full %d parts, %d triangles; isles %d / %d parts; Seat %d rows ok%s; JSON %s" % (
            mode, ", ".join("%s %d/%d" % (g_, n, t) for g_, (n, t) in groups.items()), sum(n for n, _ in groups.values()), sum(t for _, t in groups.values()),
            n_isles, n_parts, checked, (" (tightest %s, %.2f in)" % (margin[1], margin[0])) if margin is not None else "",
            "not yet in REVISION 2 form" if cmp is None else ("identical" if not cmp[0] and not cmp[1] else "differs: only here %s; only there %s" % (cmp[0][:6], cmp[1][:6]))))
    if bad:
        msg = "ARENA SETS OFF SECTION 4: " + " | ".join(bad)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    return lines


def _contact_label_mat():
    mat = bpy.data.materials.get("Label5") or bpy.data.materials.new("Label5")
    if mat.node_tree is None:
        mat.use_nodes = True
    mat.node_tree.nodes.clear()
    lo_ = mat.node_tree.nodes.new("ShaderNodeOutputMaterial")
    em = mat.node_tree.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (0.02, 0.02, 0.02, 1.0)
    mat.node_tree.links.new(em.outputs[0], lo_.inputs[0])
    return mat


def arena_contact(scene, parts, weld, path, tile=400, cols=5):
    """Every batch-22 piece at true scale beside the blocky character, weld-shaded, labelled with its key and its
    triangles against TARGET5, on a neutral grey under a plain sun."""
    keys = [k for k, p in PIECES.items() if p["batch"] >= KIT5_SINCE]
    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    make_world(scene, neutral=True)
    add_sun(scene, (-0.5, -0.7, 0.55), (1.0, 0.98, 0.95), 3.2, angle=3.0)
    cam = add_camera(scene, ortho=True)
    render_settings(scene, tile, tile, samples=24)
    scene.render.use_compositing = False
    char = append_character(scene, 0.0, 0.0, -20.0)
    set_fog(False)
    label_mat = _contact_label_mat()
    rows = (len(keys) + cols - 1) // cols
    sheet_px = np.ones((rows * tile, cols * tile, 4), dtype=np.float32)
    import tempfile
    tmp = os.path.join(tempfile.gettempdir(), "_vw_arena_tile.png")
    az = math.radians(28.0)
    view = Vector((math.sin(az), -math.cos(az), 0.32)).normalized()
    for n, key in enumerate(keys):
        placed = []
        for k, (m, owner) in parts.items():
            if owner == key:
                ob = bpy.data.objects.new(k + ".sheet", weld[k].data)
                ob.rotation_euler = (0.0, 0.0, math.radians(180.0))
                scene.collection.objects.link(ob)
                placed.append(ob)
        bpy.context.view_layer.update()
        pts = [ob.matrix_world @ Vector(c) for ob in placed for c in ob.bound_box]
        lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
        hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
        char.location = (lo.x - 2.2, (lo.y + hi.y) / 2 - 1.0, 0.0)
        top, bottom = max(hi.z, 5.2), min(lo.z, 0.0)
        span = max(hi.x - lo.x + 4.5, (top - bottom) * 1.12, 7.5) * 1.2
        centre = Vector(((lo.x - 4.0 + hi.x) / 2, 0.0, (top + bottom) / 2 - span * 0.07))
        cam.data.ortho_scale = span
        aim(cam, centre + view * 200.0, centre)
        bpy.context.view_layer.update()
        body = [m for m, owner in parts.values() if owner == key and m.role != "pane"]
        txt = bpy.data.curves.new("Label5", "FONT")
        txt.body = "%s\n%d / %d tris" % (key, sum(m.tris for m in body), TARGET5[key]["tris"])
        txt.size = span * min(0.066, 1.3 / max(len(key), 1))
        txt.align_x = "CENTER"
        label = bpy.data.objects.new("Label5", txt)
        label.data.materials.append(label_mat)
        label.matrix_world = cam.matrix_world @ Matrix.Translation(Vector((0.0, -span * 0.38, -50.0)))
        scene.collection.objects.link(label)
        scene.render.filepath = tmp
        bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(tmp, check_existing=False)
        px = np.array(img.pixels[:], dtype=np.float32).reshape(tile, tile, 4)
        bpy.data.images.remove(img)
        r, c = n // cols, n % cols
        sheet_px[(rows - 1 - r) * tile:(rows - r) * tile, c * tile:(c + 1) * tile] = px
        for ob in placed + [label]:
            bpy.data.objects.remove(ob, do_unlink=True)
    if os.path.exists(tmp):
        os.remove(tmp)
    set_fog(True)
    return _save_px(sheet_px, path)


# arena-isles-contact.png: each shape in each theme with one piece seated on it (pos in the isle's frame), and the
# Duels SlabUnder hung under a slice of the duelling floor, as it ships.
ISLE_CONTACT_PIECES = {
    ("IsleL", "Grass"): ("Tree_Large_Green", (9, 0, -3)), ("IsleM", "Grass"): ("Pillar_Stone", (-3, 0, -2)), ("IsleS", "Grass"): ("Tree_Far_Green", (0, 0, 0)),
    ("IsleL", "Snow"): ("Pine_Snow", (8, 0, -2)), ("IsleM", "Snow"): ("Lantern_Post_A", (-3, 0, -2)), ("IsleS", "Snow"): ("Pine_Snow", (0, 0, 0)),
    ("IsleL", "Sand"): ("Rock_Boulder", (8, 0, -2)), ("IsleM", "Sand"): ("Block_Crate", (-3, 0, -2)), ("IsleS", "Sand"): ("Barrel", (0, 0, 0)),
}


def arena_isles_contact(scene, parts, weld, boxes, neon_mats, path, tile=400):
    """IsleL, IsleM and IsleS in Grass, Snow and Sand (rows), each with one piece seated on it and the blocky character
    beside it for scale, cubes drawn as the maps draw them; under them SlabUnder hung under the Duels floor. Each tile
    is labelled with its shape, theme, Parts and triangles (12 a box, 2 a TopFace)."""
    import tempfile
    tmp = os.path.join(tempfile.gettempdir(), "_vw_isle_tile.png")
    label_mat = _contact_label_mat()
    shapes, themes = ("IsleL", "IsleM", "IsleS"), ("Grass", "Snow", "Sand")
    sheet_px = np.ones((4 * tile, 3 * tile, 4), dtype=np.float32)
    jobs = [(r, c, sh, th) for r, th in enumerate(themes) for c, sh in enumerate(shapes)] + [(3, None, "SlabUnder", "Stone")]
    for r, c, shape, theme in jobs:
        for ob in list(scene.collection.objects):
            bpy.data.objects.remove(ob, do_unlink=True)
        make_world(scene, neutral=True)
        add_sun(scene, (-0.5, -0.7, 0.55), (1.0, 0.98, 0.95), 3.2, angle=3.0)
        isle = dict(_I("Contact", shape, theme, (0, -6, 0) if c is None else (0, 0, 0)), id="Contact")  # the Slab as Duels hangs it
        cells, _clash = isle_cells([isle])
        B = dict(cells)
        rows = []
        wide = c is None
        if wide:  # the Duels floor over it: Quartz and Stone on Bedrock, cells x +-12, z +-7 (Duels.luau)
            fill(B, (-12, 0, -7), (12, 0, 7), lambda x, y, z: "Quartz" if (x + z) % 2 == 0 else "Stone")
            fill(B, (-12, -1, -7), (12, -1, 7), "Bedrock")
        build_blocks(scene, B)
        n_parts, n_tris = isle_parts_tris(isle)
        if not wide:
            key, pos = ISLE_CONTACT_PIECES[(shape, theme)]
            rows.append(_R(key, pos, 0))
            place_rows(scene, parts, weld, rows, boxes, neon_mats)
            sx = {"IsleL": -13.5, "IsleM": 6.0, "IsleS": -4.5}[shape]
            character_at(scene, sx, 3.0, 0.3, 1.0, y=0.0)
        cam = add_camera(scene, ortho=True)
        tw = 3 * tile if wide else tile
        render_settings(scene, tw, tile, samples=24)
        scene.render.use_compositing = False
        bpy.context.view_layer.update()
        pts = [ob.matrix_world @ Vector(cc) for ob in scene.collection.objects if ob.type == "MESH" for cc in ob.bound_box]
        lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
        hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
        az = math.radians(28.0)
        view = Vector((math.sin(az), -math.cos(az), -0.22 if wide else 0.42)).normalized()
        centre = (lo + hi) / 2.0
        diag = (hi - lo).length
        span = diag * (1.12 if wide else 1.1)
        cam.data.sensor_fit = "HORIZONTAL"  # ortho_scale is the frame's width (the wide tile is 3:1)
        cam.data.ortho_scale = span
        aim(cam, centre + view * 300.0, centre + Vector((0.0, 0.0, (0.02 if wide else -0.07) * span)))
        bpy.context.view_layer.update()
        txt = bpy.data.curves.new("Label5", "FONT")
        if wide:
            txt.body = "SlabUnder / Stone, under the Duels floor\n%d Parts, %d tris; the floor above is the map" % (n_parts, n_tris)
        else:
            txt.body = "%s / %s  +  %s\n%d Parts, %d tris" % (shape, theme, rows[0]["key"], n_parts, n_tris)
        txt.size = span * (0.022 if wide else 0.05)
        txt.align_x = "LEFT" if wide else "CENTER"
        label = bpy.data.objects.new("Label5", txt)
        label.data.materials.append(label_mat)
        label.matrix_world = cam.matrix_world @ Matrix.Translation(Vector((-0.47 * span if wide else 0.0, (0.138 if wide else -0.4) * span, -50.0)))
        scene.collection.objects.link(label)
        set_fog(False)  # after every material of the tile exists (the blocks' and the character's take fog when made)
        scene.render.filepath = tmp
        bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(tmp, check_existing=False)
        px = np.array(img.pixels[:], dtype=np.float32).reshape(tile, tw, 4)
        bpy.data.images.remove(img)
        y0 = (3 - r) * tile
        x0 = 0 if wide else c * tile
        sheet_px[y0:y0 + tile, x0:x0 + tw] = px
    sheet_px[:, tile - 1:tile + 1, :3] = np.where(np.arange(4 * tile)[:, None, None] >= tile, 1.0, sheet_px[:, tile - 1:tile + 1, :3])
    sheet_px[:, 2 * tile - 1:2 * tile + 1, :3] = np.where(np.arange(4 * tile)[:, None, None] >= tile, 1.0, sheet_px[:, 2 * tile - 1:2 * tile + 1, :3])
    for k in (1, 2, 3):
        sheet_px[k * tile - 1:k * tile + 1, :, :3] = 1.0
    if os.path.exists(tmp):
        os.remove(tmp)
    set_fog(True)
    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    return _save_px(sheet_px, path)


# The 38 meshes of the Gate B kit as uploaded and imported (art/world/manifest.json, 2026-11-05). build_all stops if any
# of them changes, except the ones named in CHANGED_ON_PURPOSE, and a batch is only rewritten when one of its meshes is
# new or changed.
FROZEN_DIGESTS = {
    "Awning_Striped": "f46bfc0246fb4025d7a4ddd8c88dcb31461088ed", "Banner_Red": "bda90f745cf9981493a910a22f1484e9684fc4fb",
    "Banner_Red_Cloth": "e3daadb734659cb93b15d1db8350a709e30f171f", "Block_Crate": "84bd97badb832fd778b3b8e594961c5df5feda68",
    "Block_CrateStack": "e486c3814026a21d0e1519f40ffc7beabaf04416", "Block_SignBase": "2d76267582be7110531cd6079009a63209c4e28b",
    "Brazier_A": "b2dc74476d360ba0d39f0b0ea8ba9810b720ce7d", "Brazier_A_Coals": "8a471471af78f95bc7dd92dcae128b5d5443a1f6",
    "Building_Timber_A": "cfa6d2788f84ad336af9b2dd1d1307fc6a99d4ba", "Building_Timber_A_Pane": "cee7d88cd41e2752e2405516ae048ac149af5b2c",
    "Building_Timber_Corner": "9003f3448e1eb13c5c3d13666efa5afe59ebb3da", "Building_Timber_End_L": "46369c11f311d1759eafbfd0fdeab4d4347e7c22",
    "Building_Timber_End_R": "433c9d20758da7669f626532419de2df063dd00e", "Carpet_Gold": "2ccec995d78065534a849af1ae8b092aea686348",
    "Fence_Timber": "3565398f22a9913200208d36303c611cc393ec3f", "Flowers_Asters": "ce26537d7864d41e1a785d63d2377b2aed535327",
    "Grass_Tuft": "1a07ac1b3688d8531115402fae21f19611a633df", "Hay_Bale": "5428b141eda649ada1489c9f86468a80c1380602",
    "Lantern_Hanging_A": "e54a389a6dd2a84d8c22edb0c1a7ae1d2b50069b", "Lantern_Hanging_A_Pane": "816c572cd1efdc7cfe9d12ed612626bbf79ca9d2",
    "Lantern_Post_A": "734c7aef645b563c8b04933722c8fac7f5d81cc9", "Lantern_Post_A_Pane": "876846e44c66ac05d24af870fe972a6879e984a9",
    "Leaves_Pile": "fc3c0bfc3ef8220d7784226c7d3aa8b28afdca35", "Pumpkin_Large": "4efb5f03953096c5f2cd22233a8cae69828c1e08",
    "Pumpkin_Small": "55d5c12122c277e750e1aa3d23ca747236c00e83", "Rock_Boulder": "de2ca2b250fe6e66ef9d5f091dc0d269485544cb",
    "Rock_Medium": "55545d9a9a1514d55d6a88dc9b747ca9964388c7", "Rock_Small": "d9d07282e0f55fb2779ba83122168c66d3d852f5",
    "Stairs_Timber": "724f5f6821a7033087fa1799e5e5f165c983820a", "Tree_Far": "ef7c40c09bc8ac838e4d99c0b5bd0a9bba72ec75",
    "Tree_Large_Orange": "2229c68079846623c0904bade6bf32d0e4dbe423", "Tree_Large_Orange_CanopyLow": "9711fef5f2ce5b9c4ce3fc5abe096722d724eebd",
    "Tree_Large_Red": "71b9ef44f55d3466a014ab606322f78ff453e831", "Tree_Large_Red_CanopyLow": "3e6063bece484527f07b823fc653af3c5a64f536",
    "Tree_Small_Yellow": "d9c015d3852e04baa2e902e7bfc0b61a314e57cb", "Tree_Small_Yellow_CanopyLow": "719c6336b273e99ea2bcf0373bee3c31e86fd6da",
    "Word_LOCKER": "fe5427b780dcfc6ab6d66b7ef8a142518a1ba09c", "Word_PLAY": "283ef3fe53973d77f09e11c7e7abd188843596fe",
}
CHANGED_ON_PURPOSE = {"Tree_Small_Yellow_CanopyLow": "T40: the core is painted as shaded leaves (UVs only)"}
# T64 (2026-11-06): the three ceiling pieces re-cut with hard faces (hard_member, extrude_hard). Each keeps its box,
# centre, origin, front, triangles and cells; only its digest changes. key: (the digest batch-10.fbx / batch-17.fbx
# carry, which the new one must differ from; the manifest row's note).
CEILING_FIX = {
    "Ceiling_Panel_8x16": ("a5a8d59e88cf3985676fdd34e5d2dca7465dfa64", "T64 (2026-11-06): re-cut with hard faces (no position shared across a hard edge), so the joists shade as square timbers in Roblox; import art/world/fix-ceiling.fbx (batch-10.fbx still holds the old mesh)"),
    "Ceiling_Beam_40": ("4c77b4d6dece46d01b5ada070a2a28bf7cf2988b", "T64 (2026-11-06): re-cut with hard faces and bevels, and corbels whose flat sides no longer pillow into their rims; import art/world/fix-ceiling.fbx (batch-10.fbx still holds the old mesh)"),
    "Ceiling_Oculus_16": ("007a914aaa51cac2a9771cf7b66a546fc7bf1dc7", "T64 (2026-11-06): re-cut with hard faces (no position shared across a hard edge), so the joists, headers, trimmer and well lining shade square in Roblox; import art/world/fix-ceiling.fbx (batch-17.fbx still holds the old mesh)"),
}
# T66 (2026-11-06): the 14 pieces Studio showed rounded after T64's import, re-cut the same way (hard_rim, sign_slab,
# crisp_extrude, hard_rail, hard_box, the kerbs' and the vault leaf's inset sides). Same rules as CEILING_FIX: box,
# centre, origin, front, triangles, cells, shadow and collision kept; only the digest changes.
_FLAT_NOTE = "T66 (2026-11-06): re-cut with hard faces (no position shared across a hard edge), so %s in Roblox; import art/world/fix-flat.fbx (batch-%d.fbx still holds the old mesh)"
_SIGN_WHAT = "the board's planks read flat and framed (the cell now maps per half, so the border no longer slides along the board as bright bands) and its back, rim and wall plates are hard"
FLAT_FIX = {
    "Sign_Board_18": ("9b94488bec51d52a8e665e36a3cecdec22055d9f", _FLAT_NOTE % (_SIGN_WHAT, 13)),
    "Sign_Board_21": ("d5210657aa40a3834ce08483b583f4ab3fcf5a55", _FLAT_NOTE % (_SIGN_WHAT, 13)),
    "Sign_Board_25": ("839def6999abb5c75c973385dc1ca923ae3874b3", _FLAT_NOTE % (_SIGN_WHAT, 13)),
    "Sign_Board_28": ("2e07e2a66372a58a12eb20ab18dec2c8b685cd97", _FLAT_NOTE % (_SIGN_WHAT, 13)),
    "Sign_Board_Carved": ("16e6b0246a25c66e5a74c404ca8f736907767616", _FLAT_NOTE % (_SIGN_WHAT, 11)),
    "Door_Hood_12": ("3e8eaa97dc12bcc0fd838865dcf2d2cda4262741", _FLAT_NOTE % ("the console brackets' flat sides, the fascia and the batten no longer sheen (the pantiles are as before)", 13)),
    "Vault_Door_Round": ("4f157dc04fe48b6f154b7aef45934e5a50f6dfe9", _FLAT_NOTE % ("the steel face reads flat, not as a lens (the voussoirs, the hub and the wheel stay round)", 18)),
}
for _L, _was in ((64, "795b485781d45b0b9133512f0bf5f2e804f4488b"), (77, "1148d898b5afbf2d739dd20af5dfe7843a420540"), (82, "6c4c5811c441334411b72b406982ac79dfe7970a"),
                 (112, "cdc194942ea940b68fa91cd905ceaff87a64c336"), (125, "5c42b232de57463bad0cda79ee5e1fba02992efe"), (204, "875f1368bfbf4347548526e5482ad6154ce0e868"),
                 (230, "397a1f1229c0075a893674d45300c03de9066af8")):
    FLAT_FIX["Kerb_%d" % _L] = (_was, _FLAT_NOTE % ("each stone's top reads as one flat tone, not light to dark", 15))
RECUT = {**CEILING_FIX, **FLAT_FIX}  # every re-cut key: (the digest its batch carries, the manifest row's note)
# One-mesh files, so a fix imports without its batch. A batch FBX is never rewritten for a key a fix file carries.
FIX_FBX = {"fix-t40.fbx": ["Tree_Small_Yellow_CanopyLow"], "fix-ceiling.fbx": list(CEILING_FIX), "fix-flat.fbx": list(FLAT_FIX)}
FIXED_KEYS = {k for keys in FIX_FBX.values() for k in keys}
NEW_KEYS_SINCE = 4  # batches from here on are phase two: their sheet is contact-sheet-2


def check_frozen(parts):
    """Every frozen mesh must keep its digest (unless changed on purpose). Returns the batches that must be written."""
    changed, problems = set(), []
    for key, want in FROZEN_DIGESTS.items():
        if key not in parts:
            problems.append(key + " is missing")
            continue
        m, owner = parts[key]
        got = digest(m)
        if got != want and key not in CHANGED_ON_PURPOSE:
            problems.append("%s changed (digest %s, uploaded %s)" % (key, got[:10], want[:10]))
        elif got == want and key in CHANGED_ON_PURPOSE:
            problems.append("%s should have changed (%s) but did not" % (key, CHANGED_ON_PURPOSE[key]))
        if got != want:
            changed.add(PIECES[owner]["batch"])
    for key, (m, owner) in parts.items():
        if key not in FROZEN_DIGESTS:
            if PIECES[owner]["batch"] < NEW_KEYS_SINCE:
                problems.append("%s is new but sits in a Gate B batch (%d)" % (key, PIECES[owner]["batch"]))
            if key not in RECUT:  # T64, T66: re-cut pieces travel in fix-ceiling.fbx / fix-flat.fbx, never in their batch
                changed.add(PIECES[owner]["batch"])
    if problems:
        msg = "FROZEN KIT CHANGED: " + "; ".join(problems)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    print("frozen: %d Gate B meshes keep their digests%s" % (len(FROZEN_DIGESTS) - len(CHANGED_ON_PURPOSE), "".join("; %s changed on purpose (%s)" % kv for kv in CHANGED_ON_PURPOSE.items())))
    return changed


# ─── Building the meshes ─────────────────────────────────────────────────────


def build_all():
    """Every piece as MeshB rows, checked against its budget. Stops the run if a piece is over."""
    scale = float(os.environ.get("VW_WORLD_BUDGET_SCALE", "1"))
    parts, rows, over = {}, {}, []
    for key, p in PIECES.items():
        rng, pyr = seeded("piece:" + key)
        meshes = p["fn"](key, rng, pyr)
        count = sum(m.tris for m in meshes if m.role != "pane")
        limit = BUDGET[p["kind"]] * scale
        rows[key] = {"kind": p["kind"], "tris": count, "budget": limit, "split": {m.key: m.tris for m in meshes}}
        if count > limit:
            over.append(f"{key}: {count} tris, budget {limit:.0f}")
        for i, m in enumerate(meshes):
            m.main = i == 0
            parts[m.key] = (m, key)
            if len(m.atlases) > 1:
                over.append(f"{m.key} takes cells from both atlases (a mesh has one texture)")
            if m.atlas == 2 and p["batch"] < KIT2_SINCE:
                over.append(f"{m.key} is on world_atlas_2.png but sits in batch {p['batch']}")
            if m.atlas == 3 and p["batch"] < KIT3_SINCE:
                over.append(f"{m.key} is on world_atlas_3.png but sits in batch {p['batch']}")
            if (m.atlas == 4) != (KIT4_SINCE <= p["batch"] < KIT5_SINCE) and not m.neon:
                over.append(f"{m.key}: batch {p['batch']} and world_atlas_4.png go together (sheet {m.atlas})")
            if (m.atlas == 5) != (p["batch"] >= KIT5_SINCE) and not m.neon:
                over.append(f"{m.key}: batch {p['batch']} and world_atlas_5.png go together (sheet {m.atlas})")
    for key, row in rows.items():
        print(f"{key:<26} {row['tris']:>5} / {row['budget']:.0f} tris  {row['split']}")
    if over:
        msg = "BUDGET EXCEEDED: " + "; ".join(over)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    return parts, rows


def to_blender(mb, material, weld=False):
    """A MeshB as a Blender object in the export pose (authored turned 180 degrees about z), with custom normals (weld:
    the normals Roblox will shade it with, weld_normals; for a still only, never for export)."""
    me = bpy.data.meshes.new(mb.key + (".weld" if weld else ""))
    me.from_pydata([(-p.x, -p.y, p.z) for p in mb.v], [], [list(f) for f in mb.f])
    me.update()
    layer = me.uv_layers.new(name="UVMap")
    layer.data.foreach_set("uv", [c for corners in mb.uv for corner in corners for c in corner])
    me.shade_smooth()
    normals = weld_normals(mb) if weld else vertex_normals(mb)
    me.normals_split_custom_set_from_vertices([(-n.x, -n.y, n.z) for n in normals])
    me.materials.append(material)
    return bpy.data.objects.new(mb.key, me), normals


def digest(mb):
    h = hashlib.sha1()
    for p in mb.v:
        h.update(("%.4f,%.4f,%.4f;" % (p.x, p.y, p.z)).encode())
    for f, corners in zip(mb.f, mb.uv):
        h.update(str(f).encode())
        for c in corners:
            h.update(("%.5f,%.5f;" % c).encode())
    return h.hexdigest()


def rb_pos(p):
    """Authored (x right, y away, z up) to the stored parts' Roblox axes: (-x, z, y), front -Z. The filing chunk's own
    numbers; nothing else should use them."""
    return [round(-p[0] + 0.0, 3), round(p[2], 3), round(p[1], 3)]


def pv_pos(p):
    """Authored (x right, y away, z up) to the filed model's pivot frame: (x, z, -y). Front +Z, right +X (T39)."""
    return [round(p[0] + 0.0, 3), round(p[2] + 0.0, 3), round(-p[1] + 0.0, 3)]


def bbox_centre(mb):
    xs, ys, zs = [p.x for p in mb.v], [p.y for p in mb.v], [p.z for p in mb.v]
    return ((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2)


def rb_size(s):
    return [round(s[0], 3), round(s[2], 3), round(s[1], 3)]


def roblox_box(mb):
    xs, ys, zs = [p.x for p in mb.v], [p.y for p in mb.v], [p.z for p in mb.v]
    lo, hi = (min(xs), min(ys), min(zs)), (max(xs), max(ys), max(zs))
    return rb_size([hi[i] - lo[i] for i in range(3)]), rb_pos([(hi[i] + lo[i]) / 2 for i in range(3)])


def casts_shadow(mb, size):
    """Large things cast shadows, small ones do not (they cost shadow-map time and add little): 3.5 studs is the line."""
    if mb.role == "pane":
        return False
    if mb.shadow is not None:
        return mb.shadow
    return max(size) >= 3.5


def light_row(m):
    """A mesh's PointLight as the manifest and the filing carry it; name only when it is not the kit's Glow."""
    lt = {"range": m.light["range"], "brightness": m.light["brightness"], "color": m.light["color"]}
    if m.light.get("name", "Glow") != "Glow":
        lt["name"] = m.light["name"]
    return lt


def box_rows(m, pos):
    out = []
    for i, (c, s) in enumerate(m.boxes):
        b = {"centre": pos(c), "size": rb_size(s)}
        if i < len(m.box_names) and m.box_names[i]:
            b["name"] = m.box_names[i]
        out.append(b)
    return out


def write_manifest(parts, sha, sha2=None, sha3=None, sha4=None, sha5=None):
    meshes = []
    for key, (m, owner) in parts.items():
        size, _stored = roblox_box(m)
        row = {
            "key": key, "piece": owner, "role": m.role, "main": m.main, "batch": PIECES[owner]["batch"], "tris": m.tris,
            "sizeStuds": size, "centre": pv_pos(bbox_centre(m)), "front": PIECES[owner]["front"], "castShadow": casts_shadow(m, size),
            "collide": bool(m.boxes), "digest": digest(m),
        }
        if m.part:
            row["part"] = m.part  # the MeshPart's name in its model (the key stays the FBX object's name)
        if m.pivot_self:
            row["pivotSelf"] = True
        if m.boxes:
            row["boxes"] = box_rows(m, pv_pos)
        if m.neon:
            row["neonColour"] = m.neon_colour
        if m.light:
            row["light"] = light_row(m)
        if m.points:
            row["points"] = {name: pv_pos(p) for name, p in sorted(m.points.items())}
        if m.atlas in (2, 3, 4, 5):
            row["atlas"] = m.atlas  # world_atlas_2/3/4/5.png; a row without it is on world_atlas.png
        if key in RECUT:
            row["note"] = RECUT[key][1]
        meshes.append(row)
    meshes.sort(key=lambda r: (r["batch"], r["piece"], not r["main"], r["key"]))
    data = {
        "version": 3, "front": "+Z", "right": "+X", "up": "+Y", "frame": "pivot", "atlas": "world_atlas.png", "atlasSha1": sha, "atlasPx": ATLAS_PX,
        "atlas2": "world_atlas_2.png", "atlas2Sha1": sha2, "kit2Since": KIT2_SINCE,
        "atlas3": "world_atlas_3.png", "atlas3Sha1": sha3, "kit3Since": KIT3_SINCE,
        "atlas4": "world_atlas_4.png", "atlas4Sha1": sha4, "kit4Since": KIT4_SINCE, "gutter4": GUTTER4,
        "atlas5": "world_atlas_5.png", "atlas5Sha1": sha5, "atlas5Px": ATLAS5_PX, "kit5Since": KIT5_SINCE, "gutter5": GUTTER5,
        "cells": {k: list(v) for k, v in CELLS.items()},
        "cells2": {k: list(v) for k, v in CELLS2.items()},
        "cells3": {k: list(v) for k, v in CELLS3.items()},
        "cells4": {k: list(v) for k, v in CELLS4.items()},
        "cells5": {k: list(v) for k, v in CELLS5.items()},
        "note": (
            "Axes are Roblox axes, in studs, in the frame of the filed model's pivot (T39): PivotTo(CFrame.new()) puts a piece's front, and a word's "
            "readable face, toward +Z, with its right-hand side (seen from the front) toward +X. centre = the mesh's bounding-box centre from the "
            "piece's origin (the ground under the middle of the piece; Cliff_Hanging_* and Roots_Hanging hang from it instead). A piece is one Model "
            "in ServerStorage.WorldKit named by its piece key; its main mesh is the PrimaryPart. boxes are the piece's invisible collision boxes and "
            "points its Attachments, in the same frame. front any = turn it freely. Building_Timber_A steps by 12 along its width; End_L/End_R and "
            "Awning_Striped use the bay's own CFrame. Fence_Timber steps by 8, Hedge_Block by 6, Path_Stones by 9 (along Z). Forge_Hearth: its pocket "
            "floor is 2.0 above its origin, so set the origin 2.0 below the kept Coals' base. Mode statues: PromptPoint on the plinth's front, "
            "LabelPoint 1.5 above the top. Town kit v2 (batch kit2Since and later; rows with atlas 2 take world_atlas_2.png): a wall module's "
            "origin is its 3-stud band's centre line at floor level, its outer face 1.5 in front (+Z), its length centred; walls step by 6 "
            "or 8; Roof_Slope_18's origin is the eave line 2 outside the wall at the top of the upper storey; hanging pieces (Chandelier_Iron) "
            "hang from their origin; wall-hung pieces (shields, Tool_Wall, Sign_Board_Carved) sit on the wall's face at their own middle. "
            "art/world/forge-placement.json places the Forge. Town kit run 1 (batches 13 and later; rows with atlas 3 take world_atlas_3.png): "
            "Pave_* and Kerb_* are cut to one greybox part each and their origin is that part's middle on its top (201.5, the terrace 207.5); "
            "towers, turrets and spires stand on their storey's line from the tower square's middle; canopies and the door hood hang from the "
            "wall face at the door's top middle (215.5); art/world/library-, classes-, locker-, shop- and vault-placement.json place the other "
            "five buildings' outsides and art/world/town-placement.json the plaza, river, bridges, terrace, portal, yard, lookout and island. "
            "Town kit run 2 (batches 17 and later): the rooms' floors, the Vault's ceiling well, furniture and dressing; the same five building "
            "placements gain the rooms' rows (marked interior). Floor_Planks_8x16's top is 0.03 over its origin; tables, counters, the desk, "
            "shelf runs, wardrobes, the dressing panel and the plinths carry their greybox solid's box; chairs, stools, rugs, paintings, the "
            "vault door and gold piles carry none; wall-hung pieces (paintings, Mirror_Wall, Vault_Door_Round) sit on the wall's face at their "
            "own middle; Desk_Index_Pane is Neon without a light. Batch 20 (the premium Vault; rows with atlas 4 take world_atlas_4.png): "
            "Chest_Vault_Wood and Chest_Vault_Gem keep the cutscene chests' contract, so a row's part is its MeshPart's name in the model "
            "(Body is the PrimaryPart; Lid, Lock, Crest, Spill_Pane) while key stays the FBX object's name; boxes may carry a name "
            "(Collision_Body); a light may carry a name (Spill, which HubLighting never binds); pivotSelf files a part with its pivot on its "
            "own centre (the Crest, on its spin axis). Hinge's X axis runs along the hinge so that CFrame.Angles(rad(a), 0, 0) with a > 0 "
            "lifts the lid's front edge. Coin_Spill_Plinth and Gem_Spill_Plinth sit on a plinth's front ledge. Batch 22 (the "
            "match-map decor, architecture-arenas section 5, REVISION 2; rows with atlas 5 take world_atlas_5.png, atlas5Px 512 square; batch 21 "
            "was retired, its island bodies are block isles, never meshes) carries no collision boxes (decor, filed CollisionFidelity Box and "
            "placed non-solid). Shrine_Drip hangs from its top centre; Shrine_Ring's origin is its bottom centre and its four slabs stay inside |x| + |z| <= 2.95 round a 3 x 3 opening; "
            "Shrine_Drip_Pane is Neon and takes the row's colour; Ruin_Arch, Pine_Snow, Skin_Table_2x1 and Skin_Bookcase_5x2 stand on their "
            "origin (the skins enclose their furniture blocks within 0.15 a side); Stand_Tiers_24's origin is its front edge at the first "
            "tier's floor and it runs 9 to -Z; Shelf_Wall_MM sits on the wall's face at its own middle."
        ),
        "meshes": meshes,
    }
    with open(os.path.join(OUT, "manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, indent=1)
    return meshes


def export_set(path, members):
    bpy.ops.object.select_all(action="DESELECT")
    for ob in members:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = members[0]
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"},
        apply_unit_scale=True, global_scale=1.0, apply_scale_options="FBX_SCALE_ALL",
        axis_forward="-Z", axis_up="Y", bake_space_transform=True,
        mesh_smooth_type="FACE", use_tspace=False, use_triangles=True, use_mesh_modifiers=False,
        add_leaf_bones=False, bake_anim=False, path_mode="STRIP", embed_textures=False,
    )
    bpy.ops.object.select_all(action="DESELECT")


def unchanged_since_last_run(parts, batches):
    """Drop the batches whose every mesh has the digest the manifest on disk records, and whose file exists: the run that
    wrote them made the same meshes, and an FBX carries a time stamp, so writing it again would only churn a file that may
    already be imported. Returns (batches to write, fix files to write)."""
    path = os.path.join(OUT, "manifest.json")
    old = {}
    if os.path.exists(path):
        old = {r["key"]: r.get("digest") for r in json.load(open(path, encoding="utf-8")).get("meshes", [])}
    same = lambda keys: all(old.get(k) == digest(parts[k][0]) for k in keys)  # noqa: E731
    out = set()
    for b in batches:
        keys = [k for k, (_, owner) in parts.items() if PIECES[owner]["batch"] == b and k not in FIXED_KEYS]  # a fix file carries those
        if not (os.path.exists(os.path.join(OUT, f"batch-{b}.fbx")) and same(keys)):
            out.add(b)
    fixes = {name for name, keys in FIX_FBX.items() if not (os.path.exists(os.path.join(OUT, name)) and same(keys))}
    return out, fixes


def export_fbx(objects, parts, batches, fixes=None):
    """One FBX per batch named in batches (new or changed ones only: an FBX carries a time stamp, so a frozen batch is
    never written again), every object at the origin and named its key; plus the one-mesh fix files."""
    try:
        bpy.ops.export_scene.fbx.get_rna_type()
    except Exception:
        import addon_utils

        addon_utils.enable("io_scene_fbx")
    written = {}
    for batch in sorted(batches):
        members = [objects[k] for k, (_, owner) in parts.items() if PIECES[owner]["batch"] == batch]
        export_set(os.path.join(OUT, f"batch-{batch}.fbx"), members)
        written[f"batch-{batch}.fbx"] = [ob.name for ob in members]
    for name, keys in FIX_FBX.items():
        if any(k in CHANGED_ON_PURPOSE or k in RECUT for k in keys) and (fixes is None or name in fixes):
            export_set(os.path.join(OUT, name), [objects[k] for k in keys])
            written[name] = list(keys)
    return written


# ─── Filing chunk: world/49_file_worldkit.luau ───────────────────────────────

FILE_CHUNK = os.path.join(GAME, "world", "49_file_worldkit.luau")
UPLOADED = os.path.join(ART, "uploaded-world.json")
PLACE_GUARD = "assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, \"49_file_worldkit: wrong place\")"


def uploaded_atlas(sha):
    """The uploaded atlas id, or (None, why). The chunk is only written for the atlas the meshes were made against."""
    if not os.path.exists(UPLOADED):
        return None, "art/uploaded-world.json does not exist yet (upload art/world/world_atlas.png first)"
    data = json.load(open(UPLOADED, encoding="utf-8"))
    for row in data.get("rows", []):
        if row.get("asset") == "WorldAtlas":
            if row.get("sha1") != sha:
                return None, "the uploaded WorldAtlas (sha1 %s) is not this atlas (sha1 %s): upload it again" % (row.get("sha1"), sha)
            if not row.get("id"):
                return None, "the WorldAtlas row has no id"
            return int(row["id"]), None
    return None, "art/uploaded-world.json has no WorldAtlas row"


def lua_vec(v):
    return "{ " + ", ".join(("%.6g" % x) for x in v) + " }"


def filing_rows(parts):
    """The chunk's rows, in the stored parts' frame (rb_pos) its CFrame formula has used since Gate B, so filing again
    rebuilds the Gate B models exactly; the manifest carries the same numbers in the pivot's frame."""
    rows = []
    for key, (m, owner) in parts.items():
        size, centre = roblox_box(m)
        r = {"key": key, "piece": owner, "main": m.main, "batch": PIECES[owner]["batch"], "sizeStuds": size, "centre": centre, "castShadow": casts_shadow(m, size)}
        if m.part:
            r["part"] = m.part
        if m.pivot_self:
            r["pivotSelf"] = True
        if m.boxes:
            r["boxes"] = box_rows(m, rb_pos)
        if m.neon:
            r["neonColour"] = m.neon_colour
        if m.light:
            r["light"] = light_row(m)
        if m.points:
            r["points"] = {name: rb_pos(p) for name, p in sorted(m.points.items())}
        r["atlas"] = m.atlas
        rows.append(r)
    rows.sort(key=lambda r: (r["batch"], r["piece"], not r["main"], r["key"]))
    return rows


def uploaded_atlas2(sha2):
    """The uploaded id of world_atlas_2.png (a WorldAtlas2 row with this sha1), or (None, why)."""
    if not os.path.exists(UPLOADED):
        return None, "art/uploaded-world.json does not exist"
    for row in json.load(open(UPLOADED, encoding="utf-8")).get("rows", []):
        if row.get("asset") == "WorldAtlas2":
            if row.get("sha1") != sha2:
                return None, "the uploaded WorldAtlas2 (sha1 %s) is not this sheet (sha1 %s): upload it again" % (row.get("sha1"), sha2)
            return (int(row["id"]), None) if row.get("id") else (None, "the WorldAtlas2 row has no id")
    return None, "art/uploaded-world.json has no WorldAtlas2 row (upload art/world/world_atlas_2.png first)"


def uploaded_atlas3(sha3):
    """The uploaded id of world_atlas_3.png (a WorldAtlas3 row with this sha1), or (None, why)."""
    if not os.path.exists(UPLOADED):
        return None, "art/uploaded-world.json does not exist"
    for row in json.load(open(UPLOADED, encoding="utf-8")).get("rows", []):
        if row.get("asset") == "WorldAtlas3":
            if row.get("sha1") != sha3:
                return None, "the uploaded WorldAtlas3 (sha1 %s) is not this sheet (sha1 %s): upload it again" % (row.get("sha1"), sha3)
            return (int(row["id"]), None) if row.get("id") else (None, "the WorldAtlas3 row has no id")
    return None, "art/uploaded-world.json has no WorldAtlas3 row (upload art/world/world_atlas_3.png first)"


def uploaded_atlas5(sha5):
    """The uploaded id of world_atlas_5.png (a WorldAtlas5 row with this sha1), or (None, why)."""
    if not os.path.exists(UPLOADED):
        return None, "art/uploaded-world.json does not exist"
    for row in json.load(open(UPLOADED, encoding="utf-8")).get("rows", []):
        if row.get("asset") == "WorldAtlas5":
            if row.get("sha1") != sha5:
                return None, "the uploaded WorldAtlas5 (sha1 %s) is not this sheet (sha1 %s): upload it again" % (row.get("sha1"), sha5)
            return (int(row["id"]), None) if row.get("id") else (None, "the WorldAtlas5 row has no id")
    return None, "art/uploaded-world.json has no WorldAtlas5 row (upload art/world/world_atlas_5.png after Gate M first)"


def uploaded_atlas4(sha4):
    """The uploaded id of world_atlas_4.png (a WorldAtlas4 row with this sha1), or (None, why)."""
    if not os.path.exists(UPLOADED):
        return None, "art/uploaded-world.json does not exist"
    for row in json.load(open(UPLOADED, encoding="utf-8")).get("rows", []):
        if row.get("asset") == "WorldAtlas4":
            if row.get("sha1") != sha4:
                return None, "the uploaded WorldAtlas4 (sha1 %s) is not this sheet (sha1 %s): upload it again" % (row.get("sha1"), sha4)
            return (int(row["id"]), None) if row.get("id") else (None, "the WorldAtlas4 row has no id")
    return None, "art/uploaded-world.json has no WorldAtlas4 row (upload art/world/world_atlas_4.png first)"


def write_filing_chunk(meshes, atlas_id, path=FILE_CHUNK, atlas2_id=None, atlas3_id=None, atlas4_id=None, atlas5_id=None):
    by_piece = {}
    for r in meshes:
        by_piece.setdefault(r["piece"], []).append(r)
    L = []
    L.append("-- 49_file_worldkit.luau (VoxelWars slice 5, the world kit). GENERATED by tools/world/make_world_kit.py: do not edit by hand.")
    L.append("-- execute_luau, Edit, after File > Import 3D of art/world/batch-<n>.fbx (and fix-*.fbx). Idempotent: a piece already filed is")
    L.append("-- rebuilt with the same numbers, never duplicated; a batch not imported yet only shows as missing. Files each imported MeshPart into")
    L.append("-- ServerStorage.WorldKit.<Piece> (a Model: its meshes named by key, the main one PrimaryPart), with Size from the manifest, TextureID =")
    L.append("-- the uploaded atlas, Neon panes in their colour with no texture, invisible collision boxes, attachments (Fire, Hinge, PromptPoint,")
    L.append("-- LabelPoint) and a disabled PointLight Glow on each glowing mesh; repoints every MeshPart under WorldKit and MapV2 from an old atlas")
    L.append("-- id to this one. The numbers below are the stored parts' (front -Z); the pivot each model takes from its main mesh turns it half")
    L.append("-- about Y, so PivotTo(CFrame.new()) faces a piece +Z (T39), and a new model's pivot is set to match the Gate B models'. Edit mode only.")
    L.append("-- A row with part = files its mesh under that name (batch 20: Body, Lid, Lock, Crest, Spill_Pane); pivotSelf sets the part's")
    L.append("-- PivotOffset to identity; a box or light with a name (Collision_Body, Spill) is filed under it, and a light's default name is Glow.")
    L.append(PLACE_GUARD)
    L.append('assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(), "49_file_worldkit: run in Studio, in Edit mode")')
    L.append("")
    L.append(f'local ATLAS_ID = "rbxassetid://{atlas_id}" -- art/uploaded-world.json, WorldAtlas')
    L.append('assert(ATLAS_ID ~= "rbxassetid://0", "49_file_worldkit: this is a preview without an uploaded atlas")')
    L.append("local OLD_ATLAS_IDS = { " + ", ".join('"%d"' % i for i in OLD_ATLAS_IDS if i != atlas_id) + " } -- earlier uploads a mesh may still show")
    if atlas2_id is not None:
        L.append(f'local ATLAS2_ID = "rbxassetid://{atlas2_id}" -- art/uploaded-world.json, WorldAtlas2 (the town kit, rows with atlas = 2)')
    if atlas3_id is not None:
        L.append(f'local ATLAS3_ID = "rbxassetid://{atlas3_id}" -- art/uploaded-world.json, WorldAtlas3 (the town kit outside, rows with atlas = 3)')
    if atlas4_id is not None:
        L.append(f'local ATLAS4_ID = "rbxassetid://{atlas4_id}" -- art/uploaded-world.json, WorldAtlas4 (the Vault\'s showpieces, rows with atlas = 4)')
    if atlas5_id is not None:
        L.append(f'local ATLAS5_ID = "rbxassetid://{atlas5_id}" -- art/uploaded-world.json, WorldAtlas5 (the match-map decor, rows with atlas = 5)')
    L.append("")
    L.append("local PIECES = {")
    for piece_key in sorted(by_piece, key=lambda k: (by_piece[k][0]["batch"], k)):
        rows = by_piece[piece_key]
        L.append(f'\t{{ key = "{piece_key}", batch = {rows[0]["batch"]}, parts = {{')
        for r in rows:
            extra = ""
            if r.get("part"):
                extra += f', part = "{r["part"]}"'
            if r.get("pivotSelf"):
                extra += ", pivotSelf = true"
            if r.get("neonColour"):
                extra += f', neon = "{r["neonColour"]}"'
            if r.get("light"):
                lt = r["light"]
                name = f', name = "{lt["name"]}"' if lt.get("name") else ""
                extra += f', light = {{ range = {lt["range"]}, brightness = {lt["brightness"]}, color = "{lt["color"]}"{name} }}'
            if r.get("points"):
                extra += ", points = { " + ", ".join(f"{n} = {lua_vec(p)}" for n, p in r["points"].items()) + " }"
            fidelity = "Precise" if r["piece"].startswith("Word_") else "Automatic"
            if atlas2_id is not None and r.get("atlas") == 2 and not r.get("neonColour"):
                extra += ", atlas = 2"
            if atlas3_id is not None and r.get("atlas") == 3 and not r.get("neonColour"):
                extra += ", atlas = 3"
            if atlas4_id is not None and r.get("atlas") == 4 and not r.get("neonColour"):
                extra += ", atlas = 4"
            if atlas5_id is not None and r.get("atlas") == 5 and not r.get("neonColour"):
                extra += ", atlas = 5"
            L.append(
                f'\t\t{{ key = "{r["key"]}", main = {str(r["main"]).lower()}, size = {lua_vec(r["sizeStuds"])}, centre = {lua_vec(r["centre"])}, '
                f'shadow = {str(r["castShadow"]).lower()}, fidelity = "{fidelity}"{extra} }},'
            )
        L.append("\t}, boxes = {")
        for r in rows:
            for b in r.get("boxes", []):
                name = f', name = "{b["name"]}"' if b.get("name") else ""
                L.append(f"\t\t{{ centre = {lua_vec(b['centre'])}, size = {lua_vec(b['size'])}{name} }},")
        L.append("\t} },")
    L.append("}")
    body = LUA_BODY
    if atlas2_id is not None:  # a town-kit mesh takes the second sheet (or the third, or the Vault's fourth); everything else as before
        old = "\t\tpart.TextureID = ATLAS_ID\n"
        assert body.count(old) == 1, "LUA_BODY: the TextureID line moved"
        if atlas3_id is not None and atlas4_id is not None and atlas5_id is not None:
            body = body.replace(old, "\t\tpart.TextureID = if row.atlas == 2 then ATLAS2_ID elseif row.atlas == 3 then ATLAS3_ID elseif row.atlas == 4 then ATLAS4_ID elseif row.atlas == 5 then ATLAS5_ID else ATLAS_ID\n")
        elif atlas3_id is not None and atlas4_id is not None:
            body = body.replace(old, "\t\tpart.TextureID = if row.atlas == 2 then ATLAS2_ID elseif row.atlas == 3 then ATLAS3_ID elseif row.atlas == 4 then ATLAS4_ID else ATLAS_ID\n")
        elif atlas3_id is not None:
            body = body.replace(old, "\t\tpart.TextureID = if row.atlas == 2 then ATLAS2_ID elseif row.atlas == 3 then ATLAS3_ID else ATLAS_ID\n")
        else:
            body = body.replace(old, "\t\tpart.TextureID = if row.atlas == 2 then ATLAS2_ID else ATLAS_ID\n")
    L.append(body)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(L))
    return path


LUA_BODY = r'''
local SS = game:GetService("ServerStorage")
local kit = SS:FindFirstChild("WorldKit")
if not kit then
	kit = Instance.new("Folder")
	kit.Name = "WorldKit"
	kit.Parent = SS
end
local mapV2 = SS:FindFirstChild("MapV2")
local wsMap = workspace:FindFirstChild("Map")

local byKey, keys, pieceOf = {}, {}, {}
for _, p in ipairs(PIECES) do
	for _, row in ipairs(p.parts) do
		byKey[row.key] = row
		keys[#keys + 1] = row.key
		pieceOf[row.key] = p.key
	end
end
table.sort(keys, function(a, b)
	return #a > #b
end)

-- The pivot every filed piece shares (T39). Read from a Gate B model already filed, so new models match the old ones
-- whatever the importer did; the half turn about Y is what Gate B showed in Studio.
local HALF = CFrame.Angles(0, math.pi, 0)
local function samePivot(a: CFrame, b: CFrame): boolean
	return (a.Position - b.Position).Magnitude < 1e-3 and a.LookVector:Dot(b.LookVector) > 0.99999 and a.UpVector:Dot(b.UpVector) > 0.99999
end
local reference, referenceFrom = HALF, "the half turn (no Gate B model filed yet)"
for _, name in ipairs({ "Word_PLAY", "Word_LOCKER", "Building_Timber_A" }) do
	local m = kit:FindFirstChild(name)
	if m and m:IsA("Model") and m.PrimaryPart then
		reference, referenceFrom = m:GetPivot(), name
		break
	end
end
local existedBefore, kitMeshId = {}, {}
for _, m in ipairs(kit:GetChildren()) do
	existedBefore[m.Name] = true
	for _, d in ipairs(m:GetChildren()) do
		if d:IsA("MeshPart") then
			kitMeshId[d.Name] = d.MeshId
		end
	end
end
-- A mesh filed under its part name (batch 20: Body, Lid, Lock, Crest, Spill_Pane) is known by its key as well, so a placed
-- copy of it is never pulled back into the kit.
for _, p in ipairs(PIECES) do
	local m = kit:FindFirstChild(p.key)
	for _, row in ipairs(p.parts) do
		local c = if m and row.part then m:FindFirstChild(row.part) else nil
		if c and c:IsA("MeshPart") then
			kitMeshId[row.key] = c.MeshId
		end
	end
end
local function excluded(d: Instance): boolean
	return d:IsDescendantOf(kit) or (mapV2 ~= nil and d:IsDescendantOf(mapV2)) or (wsMap ~= nil and d:IsDescendantOf(wsMap))
end

-- A name matches a key exactly, or as the key plus a non-alphanumeric suffix ("Word_PLAY.001", "Word_PLAY_Mesh").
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

-- Fresh imports only: never a part of the kit, of ServerStorage.MapV2 or of Workspace.Map, and never a copy of a filed
-- mesh (same MeshId), so placed pieces are never pulled back into the kit.
local found, touched, copies = {}, {}, 0
for _, serviceName in ipairs({ "Workspace", "ReplicatedStorage", "ServerStorage", "ReplicatedFirst", "StarterPack", "Lighting" }) do
	local service = game:GetService(serviceName)
	for _, d in ipairs(service:GetDescendants()) do
		if d:IsA("MeshPart") and not excluded(d) then
			local k = matchKey(d.Name)
			if not k and d.Parent and d.Parent:IsA("Model") and #d.Parent:GetChildren() == 1 then
				k = matchKey(d.Parent.Name)
			end
			if k and kitMeshId[k] and d.MeshId == kitMeshId[k] then
				copies += 1
			elseif k and not found[k] then
				found[k] = d
			end
		end
	end
end

local warnings = {}
local function apply(part, row)
	local want = Vector3.new(row.size[1], row.size[2], row.size[3])
	local had = part.Size
	if had.Y > 0 then
		local rx, rz = (had.X / had.Y) / (want.X / want.Y), (had.Z / had.Y) / (want.Z / want.Y)
		if math.abs(rx - 1) > 0.05 or math.abs(rz - 1) > 0.05 then
			warnings[#warnings + 1] = row.key .. ": mesh axes look swapped, imported " .. tostring(had) .. " against " .. tostring(want)
		end
	end
	part.Anchored = true
	part.Size = want
	-- As in 41_file_models: the importer puts a model's front on +Z, so every mesh files with a half turn about Y.
	part.CFrame = CFrame.new(row.centre[1], row.centre[2], row.centre[3]) * CFrame.Angles(0, math.pi, 0)
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = row.shadow
	part.MaterialVariant = ""
	part.Transparency = 0
	if row.neon then
		part.Material = Enum.Material.Neon
		part.TextureID = ""
		part.Color = Color3.fromHex(row.neon)
	else
		part.Material = Enum.Material.SmoothPlastic
		part.TextureID = ATLAS_ID
		part.Color = Color3.new(1, 1, 1)
	end
	pcall(function()
		part.RenderFidelity = Enum.RenderFidelity[row.fidelity]
	end)
	pcall(function()
		part.CollisionFidelity = Enum.CollisionFidelity.Box
	end)
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("SurfaceAppearance") then
			c:Destroy()
		end
	end
	if row.pivotSelf then
		part.PivotOffset = CFrame.new() -- its pivot on its own centre (the Gem's Crest turns about it)
	end
	for name, p in pairs(row.points or {}) do
		local a = part:FindFirstChild(name) or Instance.new("Attachment")
		a.Name = name
		a.Parent = part
		a.CFrame = part.CFrame:ToObjectSpace(CFrame.new(p[1], p[2], p[3]))
		a.Visible = false
	end
	if row.light then
		local lightName = row.light.name or "Glow"
		local l = part:FindFirstChild(lightName) or Instance.new("PointLight")
		l.Name = lightName
		l.Range = row.light.range
		l.Brightness = row.light.brightness
		l.Color = Color3.fromHex(row.light.color)
		l.Shadows = false
		l.Enabled = false -- HubLighting turns these on under Polish (and leaves them off on the low-end path)
		l.Parent = part
	end
end

local filed, kept, missing, removed = 0, 0, {}, 0
local newModels, pivotsSet, pivotOdd, points = 0, 0, {}, {}
for _, p in ipairs(PIECES) do
	local model = kit:FindFirstChild(p.key)
	if not model then
		model = Instance.new("Model")
		model.Name = p.key
		model.Parent = kit
	end
	local mainReplaced = false
	for _, row in ipairs(p.parts) do
		local partName = row.part or row.key -- batch 20 files Body, Lid, Lock, Crest and Spill_Pane under their contract names
		local existing = model:FindFirstChild(partName)
		local incoming = found[row.key]
		if incoming then
			local c = incoming.Parent
			while c and c:IsA("Model") do
				touched[c] = true
				c = c.Parent
			end
			if existing and existing ~= incoming then
				existing:Destroy()
			end
			incoming.Name = partName
			incoming.Parent = model
			apply(incoming, row)
			filed += 1
			mainReplaced = mainReplaced or row.main
		elseif existing and existing:IsA("MeshPart") then
			apply(existing, row)
			kept += 1
		else
			missing[#missing + 1] = row.key
		end
		if row.main and model:FindFirstChild(partName) then
			model.PrimaryPart = model:FindFirstChild(partName)
		end
		for name in pairs(row.points or {}) do
			if model:FindFirstChild(partName) then
				points[name] = (points[name] or 0) + 1
			end
		end
	end
	local boxNames = {}
	for _, b in ipairs(p.boxes) do
		if b.name then
			boxNames[b.name] = true
		end
	end
	for _, old in ipairs(model:GetChildren()) do
		if old:IsA("BasePart") and (old.Name:match("^Collision_%d+$") or boxNames[old.Name]) then
			old:Destroy()
		end
	end
	for i, b in ipairs(p.boxes) do
		local box = Instance.new("Part")
		box.Name = b.name or ("Collision_" .. i) -- a named box (Collision_Body) keeps its contract name
		box.Anchored = true
		box.CanCollide = true
		box.CanQuery = false
		box.CanTouch = false
		box.CastShadow = false
		box.Transparency = 1
		box.Size = Vector3.new(b.size[1], b.size[2], b.size[3])
		box.CFrame = CFrame.new(b.centre[1], b.centre[2], b.centre[3])
		box.Parent = model
	end
	if model.PrimaryPart then
		-- WorldPivot is ignored once a PrimaryPart is set; the pivot is the main mesh's (its PivotOffset from the importer).
		if not samePivot(model:GetPivot(), reference) then
			if not existedBefore[p.key] or mainReplaced then
				model.PrimaryPart.PivotOffset = model.PrimaryPart.CFrame:ToObjectSpace(reference)
				pivotsSet += 1
			else
				pivotOdd[#pivotOdd + 1] = p.key
			end
		end
	elseif not existedBefore[p.key] then
		model.WorldPivot = reference
	end
	if not existedBefore[p.key] and #model:GetChildren() > 0 then
		newModels += 1
	end
	if #model:GetChildren() == 0 then
		model:Destroy()
	end
end

-- Repoint every mesh of the kit and of the placed sample from an earlier atlas upload to this one.
local OLD = {}
for _, id in ipairs(OLD_ATLAS_IDS) do
	OLD[id] = true
end
local function atlasNumber(textureId: string): string?
	return textureId:match("(%d+)%s*$")
end
local repointed = { WorldKit = 0, MapV2 = 0 }
local function repoint(root: Instance, label: string)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("MeshPart") then
			local n = atlasNumber(d.TextureID)
			if n and OLD[n] then
				d.TextureID = ATLAS_ID
				repointed[label] += 1
			end
		end
	end
end
repoint(kit, "WorldKit")
if mapV2 then
	repoint(mapV2, "MapV2")
end
local elsewhere = 0
for _, serviceName in ipairs({ "Workspace", "ReplicatedStorage", "ServerStorage", "StarterPack" }) do
	for _, d in ipairs(game:GetService(serviceName):GetDescendants()) do
		if d:IsA("MeshPart") and not d:IsDescendantOf(kit) and not (mapV2 and d:IsDescendantOf(mapV2)) then
			local n = atlasNumber(d.TextureID)
			if n and OLD[n] then
				elsewhere += 1
			end
		end
	end
end
local pointList = {}
for name, count in pairs(points) do
	pointList[#pointList + 1] = name .. "=" .. count
end
table.sort(pointList)

for container in pairs(touched) do
	if container.Parent and not container:IsDescendantOf(kit) then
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
	"WorldKit: %d models (%d new), meshes filed new=%d existing=%d, missing=%d, copies ignored=%d, import containers removed=%d\n"
		.. "pivot: %s; set on %d model(s); differing and left alone: %s\n"
		.. "attachments: %s\natlas %s: repointed WorldKit=%d MapV2=%d; old id still elsewhere=%d\n%s%s",
	#kit:GetChildren(),
	newModels,
	filed,
	kept,
	#missing,
	copies,
	removed,
	referenceFrom,
	pivotsSet,
	#pivotOdd > 0 and table.concat(pivotOdd, ", ") or "none",
	table.concat(pointList, " "),
	ATLAS_ID,
	repointed.WorldKit,
	repointed.MapV2,
	elsewhere,
	#missing > 0 and ("missing: " .. table.concat(missing, ", ") .. "\n") or "",
	#warnings > 0 and ("warnings:\n" .. table.concat(warnings, "\n")) or ""
)
'''


# ─── Sky box: art/world/sky/<face>.png ───────────────────────────────────────
# Painted from a direction, not rendered with a camera, so faces meet exactly. The design does not depend on which side
# face is which or on how Up and Down are turned: colour depends on elevation, the cloud bands repeat every 90 degrees
# of azimuth and are mirror-symmetric at each face's centre and edges, and no clouds reach the Up face. There is no
# painted sun: Roblox draws the sun (Sky.SunAngularSize) where Lighting puts it, so the two can never disagree.

SKY_FACES = {
    # face: (look, right, image up) in Roblox axes (+Y up, -Z forward)
    "Ft": ((0, 0, -1), (1, 0, 0), (0, 1, 0)),
    "Bk": ((0, 0, 1), (-1, 0, 0), (0, 1, 0)),
    "Rt": ((1, 0, 0), (0, 0, 1), (0, 1, 0)),
    "Lf": ((-1, 0, 0), (0, 0, -1), (0, 1, 0)),
    "Up": ((0, 1, 0), (1, 0, 0), (0, 0, 1)),
    "Dn": ((0, -1, 0), (1, 0, 0), (0, 0, -1)),
}
SKY_STOPS = [(-90.0, "#C9946E"), (0.0, "#EDB088"), (5.0, "#F2BC90"), (13.0, "#E2B09A"), (25.0, "#ABA9B0"), (44.0, "#7088A8"), (90.0, "#4E6A92")]


def sky_colour(d, noise):
    x, y, z = d[..., 0], d[..., 1], d[..., 2]
    elev = np.degrees(np.arcsin(np.clip(y, -1, 1)))
    az = np.arctan2(x, -z)
    col = ramp([(e, c) for e, c in SKY_STOPS], elev)
    # Cloud bands: stretched streaks low over the horizon, lit warm underneath, lilac on top. u repeats every 90 degrees.
    u = np.abs(np.cos(2.0 * az))
    band = smooth(1.5, 5.0, elev) * (1.0 - smooth(14.0, 26.0, elev))
    n = noise(u, elev)
    cloud = smooth(0.52, 0.78, n) * band
    lit = ramp([(0.0, "#F7CDA4"), (1.0, "#C4A6B0")], np.clip((elev - 2.0) / 20.0, 0, 1))
    return blend(col, lit, cloud * 0.75)


def write_sky(size=1024):
    rng, pyr = seeded("sky")
    grid_e = rng.random((40, 12))  # noise lattice over (elevation 0..30, u 0..1); u = 1 and u = 0 are mirror lines

    def noise(u, elev):
        out = np.zeros_like(u)
        amp, tot = 1.0, 0.0
        for o in range(3):
            fy = np.clip(elev, 0, 30) / 30.0 * 10.0 * (o + 1)  # streaks: many rows up the sky, few across a face
            fx = u * 2.5 * (o + 1)
            x0 = np.floor(fx).astype(int).clip(0, grid_e.shape[1] - 2)
            y0 = np.floor(fy).astype(int).clip(0, grid_e.shape[0] - 2)
            tx, ty = fx - x0, fy - y0
            tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
            g = grid_e
            v = (g[y0, x0] * (1 - tx) + g[y0, x0 + 1] * tx) * (1 - ty) + (g[y0 + 1, x0] * (1 - tx) + g[y0 + 1, x0 + 1] * tx) * ty
            out += amp * v
            tot += amp
            amp *= 0.5
        return out / tot

    folder = os.path.join(OUT, "sky")
    os.makedirs(folder, exist_ok=True)
    c = (np.arange(size) + 0.5) / size * 2 - 1
    U, V = np.meshgrid(c, -c)  # V = +1 on the image's top row
    faces = {}
    worst_file = 0
    for name, (look, right, up) in SKY_FACES.items():
        look, right, up = np.array(look, float), np.array(right, float), np.array(up, float)
        d = look[None, None, :] + U[..., None] * right[None, None, :] + V[..., None] * up[None, None, :]
        d = d / np.linalg.norm(d, axis=-1, keepdims=True)
        img = np.clip(sky_colour(d, noise), 0, 1)
        faces[name] = img
        h, w = img.shape[:2]
        path = os.path.join(folder, name + ".png")
        if os.path.exists(path):  # uploaded (art/uploaded-world.json): check it, never rewrite it
            disk = png_bytes(path)
            worst_file = max(worst_file, int(np.abs(disk.astype(int) - (img[::-1] * 255).round().astype(int)).max()))
            continue
        rgba = np.concatenate([img[::-1], np.ones((h, w, 1))], axis=-1).astype(np.float32)  # Blender stores rows bottom up
        im = bpy.data.images.new("Sky" + name, w, h, alpha=True, float_buffer=False)
        im.colorspace_settings.name = "sRGB"
        im.pixels.foreach_set(rgba.reshape(-1))
        im.filepath_raw = path
        im.file_format = "PNG"
        im.save()
        bpy.data.images.remove(im)
    # Seam check: the four side seams, under this convention and with the side faces swapped or mirrored.
    side = ["Ft", "Rt", "Bk", "Lf"]
    worst = 0.0
    for a, b in zip(side, side[1:] + side[:1]):
        worst = max(worst, float(np.abs(faces[a][:, -1] - faces[b][:, 0]).max()))
    swapped = max(float(np.abs(faces[a][:, -1] - faces[b][:, 0]).max()) for a, b in (("Ft", "Lf"), ("Rt", "Ft"), ("Lf", "Bk")))
    tops = max(float(np.abs(faces[s][0] - faces["Up"][0]).max()) for s in side)  # any turn of Up: its edges are alike
    return {"seam_max": round(worst * 255, 2), "swapped_seam_max": round(swapped * 255, 2), "up_edge_spread": round(tops * 255, 2), "uploaded_faces_max_diff": worst_file}


def png_bytes(path):
    """A PNG's RGB as uint8, rows bottom up (Blender's order, the same as the painted arrays)."""
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    px = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    return (px.reshape(h, w, 4)[..., :3] * 255.0).round().astype(np.uint8)


def atlas_sha(atlas):
    return hashlib.sha1((atlas * 255).round().astype(np.uint8).tobytes()).hexdigest()


def frozen_slices():
    for name, (x, y, w, h) in FROZEN_CELLS.items():
        yb = ATLAS_PX - (y + h)
        yield name, (slice(yb - GUTTER, yb + h + GUTTER), slice(x - GUTTER, x + w + GUTTER))


def prove_atlas(full, frozen_only):
    """Before saving: painting only the frozen cells must give the uploaded atlas (FROZEN_ATLAS_SHA1, the generator's
    sha1 of its pixel bytes), and every frozen cell, gutter included, must hold exactly the same values in the new atlas.
    Stops the run otherwise."""
    sha_frozen = atlas_sha(frozen_only)
    if sha_frozen != FROZEN_ATLAS_SHA1:
        raise RuntimeError("the frozen cells no longer paint the uploaded atlas: sha1 %s, uploaded %s" % (sha_frozen, FROZEN_ATLAS_SHA1))
    bad = [name for name, sl in frozen_slices() if not np.array_equal(full[sl], frozen_only[sl])]
    if bad:
        raise RuntimeError("frozen cells changed: " + ", ".join(bad))
    return "frozen-only atlas sha1 %s = uploaded; %d frozen cells, gutters included, hold the same values in the new atlas" % (sha_frozen, len(FROZEN_CELLS))


RUN1_ATLAS3_SHA1 = "23a51d0b257c37542e69b06f56b8145810939cc5"  # world_atlas_3.png as town kit run 1 made it (16 cells)


def sheet3_slices(cells):
    for name, (x, y, w, h) in cells.items():
        yb = ATLAS_PX - (y + h)
        yield name, (slice(yb - GUTTER, yb + h + GUTTER), slice(x - GUTTER, x + w + GUTTER))


def prove_sheet3(full, before):
    """Run 2 adds cells to world_atlas_3.png in free space only. Before saving: painting only run 1's cells must give
    run 1's sheet (RUN1_ATLAS3_SHA1), and every run-1 cell, gutter included, must hold the same values in the new sheet.
    After saving (before = the earlier PNG's bytes): the same cells' PNG bytes are unchanged, and every pixel that
    changed lies inside a new cell's padded rect. Stops the run otherwise."""
    run1 = paint_atlas(CELLS3_RUN1)
    if atlas_sha(run1) != RUN1_ATLAS3_SHA1:
        raise RuntimeError("run 1's cells no longer paint run 1's sheet 3: sha1 %s" % atlas_sha(run1))
    bad = [n for n, sl in sheet3_slices(CELLS3_RUN1) if not np.array_equal(full[sl], run1[sl])]
    if bad:
        raise RuntimeError("run-1 cells changed on sheet 3: " + ", ".join(bad))
    msg = "run-1-only sheet 3 sha1 %s = run 1's; its %d cells (gutters included) hold the same values" % (RUN1_ATLAS3_SHA1, len(CELLS3_RUN1))
    if before is None:
        return msg
    after = png_bytes(ATLAS3_PATH)
    bad = [n for n, sl in sheet3_slices(CELLS3_RUN1) if not np.array_equal(after[sl], before[sl])]
    if bad:
        raise RuntimeError("run-1 cells changed bytes in world_atlas_3.png: " + ", ".join(bad))
    changed = np.any(after != before, axis=-1)
    inside = np.zeros_like(changed)
    for _n, sl in sheet3_slices({k: v for k, v in CELLS3.items() if k not in CELLS3_RUN1}):
        inside[sl] = True
    stray = int((changed & ~inside).sum())
    if stray:
        raise RuntimeError("%d changed pixels of world_atlas_3.png lie outside the new cells" % stray)
    return msg + "; PNG bytes of the run-1 cells identical to the earlier file; %d pixels changed, all inside the %d new cells" % (int(changed.sum()), len(CELLS3) - len(CELLS3_RUN1))


def prove_png(before):
    """After saving: the PNG's own bytes in every frozen cell, gutter included, must be the bytes of the PNG that was there
    (the uploaded file when the run starts from it), so a mesh on the new atlas shows exactly what it showed."""
    if before is None:
        return "no earlier PNG to compare"
    after = png_bytes(ATLAS_PATH)
    bad = [name for name, sl in frozen_slices() if not np.array_equal(after[sl], before[sl])]
    if bad:
        raise RuntimeError("frozen cells changed bytes in the PNG: " + ", ".join(bad))
    changed = int(np.any(after != before, axis=-1).sum())
    return "PNG bytes of all %d frozen cells (gutters included) identical to the earlier file; %d pixels differ, all outside them" % (len(FROZEN_CELLS), changed)


# ─── Scenes: dusk as Roblox could light it, and a neutral contact sheet ──────
# Dusk: a low warm sun with shadows, a cool ambient from above and a warm bounce from below (Ambient plus
# EnvironmentDiffuseScale), distance fog in every material (Atmosphere), a small bloom over the Neon, unshadowed point
# lights at the panes. No AO, no bounced light, no reflections: Roblox has none of them on a plain MeshPart.

SUN_TO = (0.60, -0.74, 0.30)  # towards the sun: behind the camera's right shoulder, 17 degrees up
SUN_COLOUR = (1.0, 0.60, 0.32)
SUN_STRENGTH = 3.0
AMBIENT_UP = (0.25, 0.29, 0.40)
AMBIENT_DOWN = (0.13, 0.10, 0.10)
FOG_COLOUR = "#EDB088"
FOG_START = 14.0
FOG_STUDS = 150.0
GROUND_COLOUR = "#8B8460"
FOV_VERTICAL = 70.0  # Roblox's default, and this game's

# The Locker front: (key, x, y, yaw degrees). y runs away from the camera; yaw 0 faces the camera.
KIT_SCENE = [
    ("Building_Timber_A", -6.0, 12.0, 0.0), ("Building_Timber_A", 6.0, 12.0, 0.0),
    ("Building_Timber_End_L", -6.0, 12.0, 0.0), ("Building_Timber_End_R", 6.0, 12.0, 0.0),
    ("Awning_Striped", -6.0, 12.0, 0.0), ("Awning_Striped", 6.0, 12.0, 0.0),
    ("Banner_Red", 0.0, 11.35, 0.0),
    ("Lantern_Hanging_A", -12.0, 11.35, 0.0), ("Lantern_Hanging_A", 12.0, 11.35, 0.0),
    ("Carpet_Gold", 6.0, 4.8, 0.0),
    ("Word_LOCKER", 0.0, 16.25, 0.0), ("Block_SignBase", -26.0, 6.0, 28.0), ("Block_Crate", -30.5, 3.5, 40.0),
    ("Brazier_A", -9.5, 1.5, 0.0), ("Lantern_Post_A", 11.2, 3.2, 0.0),
    ("Block_CrateStack", -4.5, 7.6, 8.0), ("Block_Crate", 14.6, 8.4, 20.0),
    ("Pumpkin_Large", 1.8, 7.0, 0.0), ("Pumpkin_Small", 3.4, 6.4, 40.0), ("Pumpkin_Small", -1.2, 6.6, 120.0),
    ("Hay_Bale", 17.0, 7.5, 75.0), ("Pumpkin_Large", 16.6, 4.6, 200.0),
    ("Fence_Timber", -27.5, 9.0, 90.0), ("Fence_Timber", -27.5, 17.0, 90.0),
    ("Tree_Large_Orange", -27.0, 26.0, 20.0), ("Tree_Large_Red", 26.0, 24.0, 140.0), ("Tree_Small_Yellow", 20.0, 13.0, 60.0),
    ("Tree_Far", -50.0, 90.0, 0.0), ("Tree_Far", -12.0, 120.0, 70.0), ("Tree_Far", 30.0, 105.0, 150.0), ("Tree_Far", 66.0, 80.0, 220.0), ("Tree_Far", -85.0, 70.0, 300.0),
    ("Rock_Boulder", 22.5, 4.0, 30.0), ("Rock_Medium", -24.0, 7.5, 110.0), ("Rock_Small", 8.8, 0.6, 10.0), ("Rock_Small", -14.6, -1.0, 200.0),
    ("Leaves_Pile", -25.0, 21.0, 0.0), ("Leaves_Pile", 19.2, 10.5, 90.0), ("Leaves_Pile", 0.5, 1.4, 30.0),
    ("Flowers_Asters", -13.0, 2.4, 0.0), ("Flowers_Asters", -24.6, 1.6, 90.0), ("Flowers_Asters", 9.6, 2.0, 200.0),
    ("Grass_Tuft", -16.0, 0.4, 0.0), ("Grass_Tuft", -11.2, 4.0, 60.0), ("Grass_Tuft", 13.4, 1.0, 120.0), ("Grass_Tuft", 19.5, 1.6, 200.0),
    ("Grass_Tuft", -22.0, 4.2, 30.0), ("Grass_Tuft", 4.6, -1.5, 280.0), ("Grass_Tuft", -6.5, 2.2, 150.0),
    ("Grass_Tuft", -9.0, -6.0, 10.0), ("Grass_Tuft", 7.5, -7.5, 90.0), ("Leaves_Pile", -4.5, -5.0, 60.0), ("Rock_Small", 12.0, -5.5, 300.0),
    ("Flowers_Asters", 2.0, -8.0, 45.0),
]
KIT_CHARACTER = (-2.5, -1.5, -18.0)
KIT_STILL = ((-4.0, -25.0, 5.4), (-4.0, 10.0, 7.4))
RIDGE_TOP = 15.55  # Word_LOCKER stands on the bays' ridge beam (or SIGN_TOP = 3.0 on Block_SignBase)


def fog_shader(nt, surface_socket, out):
    """Mix a surface towards the fog colour by camera distance, as Atmosphere does. The rate node is named FogRate."""
    cam = nt.nodes.new("ShaderNodeCameraData")
    sub = nt.nodes.new("ShaderNodeMath")
    sub.operation = "SUBTRACT"
    sub.inputs[1].default_value = FOG_START
    nt.links.new(cam.outputs["View Distance"], sub.inputs[0])
    mx = nt.nodes.new("ShaderNodeMath")
    mx.operation = "MAXIMUM"
    mx.inputs[1].default_value = 0.0
    nt.links.new(sub.outputs[0], mx.inputs[0])
    mul = nt.nodes.new("ShaderNodeMath")
    mul.name = "FogRate"
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = -1.0 / FOG_STUDS
    nt.links.new(mx.outputs[0], mul.inputs[0])
    ex = nt.nodes.new("ShaderNodeMath")
    ex.operation = "EXPONENT"
    nt.links.new(mul.outputs[0], ex.inputs[0])
    one = nt.nodes.new("ShaderNodeMath")
    one.operation = "SUBTRACT"
    one.inputs[0].default_value = 1.0
    nt.links.new(ex.outputs[0], one.inputs[1])
    sub.name = "FogStart"
    em = nt.nodes.new("ShaderNodeEmission")
    em.name = "FogColour"
    em.inputs["Color"].default_value = (*linear_rgb(FOG_COLOUR), 1.0)
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(one.outputs[0], mix.inputs[0])
    nt.links.new(surface_socket, mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs[0])


def set_fog(on):
    for m in bpy.data.materials:
        if m.node_tree and "FogRate" in m.node_tree.nodes:
            m.node_tree.nodes["FogRate"].inputs[1].default_value = (-1.0 / FOG_STUDS) if on else 0.0


def linear_rgb(h):
    return tuple(float(c) for c in srgb_to_linear(hx(h)))


def still_material(name, image=None, colour=None, emission=None):
    """A plain diffuse of one image or colour, or a flat emission (a Neon pane), under fog. Backfaces culled, as in Roblox."""
    mat = bpy.data.materials.new(name)
    if mat.node_tree is None:
        mat.use_nodes = True
    mat.use_backface_culling = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    if emission:
        s = nt.nodes.new("ShaderNodeEmission")
        s.inputs["Color"].default_value = (*linear_rgb(emission[0]), 1.0)
        s.inputs["Strength"].default_value = emission[1]
    else:
        s = nt.nodes.new("ShaderNodeBsdfDiffuse")
        s.inputs["Roughness"].default_value = 1.0
        if image:
            tex = nt.nodes.new("ShaderNodeTexImage")
            tex.image = image
            tex.interpolation = "Linear"
            tex.extension = "EXTEND"
            nt.links.new(tex.outputs["Color"], s.inputs["Color"])
        else:
            s.inputs["Color"].default_value = (*linear_rgb(colour), 1.0)
    fog_shader(nt, s.outputs[0], out)
    return mat


def make_world(scene, neutral=False):
    """Dusk: ambient for lighting, the sky box's own gradient for what the camera sees. Neutral: flat grey for the sheet."""
    w = bpy.data.worlds.new("Neutral" if neutral else "Dusk")
    if w.node_tree is None:
        w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    nt.links.new(bg.outputs[0], out.inputs[0])
    scene.world = w
    if neutral:
        bg.inputs["Color"].default_value = (0.36, 0.36, 0.37, 1.0)
        return
    coord = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(coord.outputs["Generated"], sep.inputs[0])
    asin = nt.nodes.new("ShaderNodeMath")
    asin.operation = "ARCSINE"
    nt.links.new(sep.outputs["Z"], asin.inputs[0])
    deg = nt.nodes.new("ShaderNodeMath")
    deg.operation = "DEGREES"
    nt.links.new(asin.outputs[0], deg.inputs[0])
    sky_map = nt.nodes.new("ShaderNodeMapRange")
    sky_map.inputs[1].default_value = -90.0
    sky_map.inputs[2].default_value = 90.0
    nt.links.new(deg.outputs[0], sky_map.inputs[0])
    sky = nt.nodes.new("ShaderNodeValToRGB")
    cr = sky.color_ramp
    pos = [(e + 90.0) / 180.0 for e, _ in SKY_STOPS]
    cr.elements[0].position, cr.elements[1].position = pos[0], pos[-1]
    cr.elements[0].color = (*linear_rgb(SKY_STOPS[0][1]), 1.0)
    cr.elements[1].color = (*linear_rgb(SKY_STOPS[-1][1]), 1.0)
    for p_, (_, c) in zip(pos[1:-1], SKY_STOPS[1:-1]):
        e = cr.elements.new(p_)
        e.color = (*linear_rgb(c), 1.0)
    nt.links.new(sky_map.outputs[0], sky.inputs[0])
    amb_map = nt.nodes.new("ShaderNodeMapRange")
    amb_map.inputs[1].default_value = -1.0
    amb_map.inputs[2].default_value = 1.0
    nt.links.new(sep.outputs["Z"], amb_map.inputs[0])
    amb = nt.nodes.new("ShaderNodeValToRGB")
    amb.color_ramp.elements[0].color = (*AMBIENT_DOWN, 1.0)
    amb.color_ramp.elements[1].color = (*AMBIENT_UP, 1.0)
    nt.links.new(amb_map.outputs[0], amb.inputs[0])
    path = nt.nodes.new("ShaderNodeLightPath")
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    nt.links.new(path.outputs["Is Camera Ray"], mix.inputs[0])
    nt.links.new(amb.outputs[0], mix.inputs[6])
    nt.links.new(sky.outputs[0], mix.inputs[7])
    nt.links.new(mix.outputs[2], bg.inputs[0])


def add_bloom(scene):
    """A small bloom over anything brighter than white: the Neon panes. Roughly Lighting.VW_Bloom's look."""
    ng = bpy.data.node_groups.new("StillFinish", "CompositorNodeTree")
    ng.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    rl = ng.nodes.new("CompositorNodeRLayers")
    gl = ng.nodes.new("CompositorNodeGlare")
    gl.inputs["Type"].default_value = "Bloom"
    gl.inputs["Quality"].default_value = "High"
    gl.inputs["Threshold"].default_value = 1.0
    gl.inputs["Smoothness"].default_value = 0.6
    gl.inputs["Strength"].default_value = 0.5
    gl.inputs["Size"].default_value = 0.5
    out = ng.nodes.new("NodeGroupOutput")
    ng.links.new(rl.outputs["Image"], gl.inputs["Image"])
    ng.links.new(gl.outputs["Image"], out.inputs["Image"])
    scene.compositing_node_group = ng
    scene.render.use_compositing = True


def place_piece(scene, objects, parts, key, x, y, yaw, z=0.0, tag=""):
    """Copies of every mesh of a piece, sharing their data. An export-pose mesh faces +y, so yaw 0 is a half turn."""
    placed = []
    for k, (m, owner) in parts.items():
        if owner != key:
            continue
        ob = bpy.data.objects.new(f"{k}{tag}", objects[k].data)
        ob.location = (x, y, z)
        ob.rotation_euler = (0.0, 0.0, math.radians(180.0 + yaw))
        scene.collection.objects.link(ob)
        placed.append(ob)
        if m.light:
            add_pane_light(scene, k + tag, x, y, z, yaw, m)
    return placed


def add_pane_light(scene, name, x, y, z, yaw, mb):
    xs, ys, zs = [p.x for p in mb.v], [p.y for p in mb.v], [p.z for p in mb.v]
    forward = 1.4 if max(ys) - min(ys) < 1.0 else 0.0  # a flat window throws its light forward; a lantern all round
    c = Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2 - forward, (min(zs) + max(zs)) / 2))
    a = math.radians(yaw)
    data = bpy.data.lights.new("Glow", "POINT")
    data.color = tuple(float(v) for v in srgb_to_linear(hx(mb.light["color"])))
    data.energy = 30.0 * mb.light["range"] * mb.light["brightness"] / 2.0
    data.shadow_soft_size = 0.8
    data.use_shadow = False
    ob = bpy.data.objects.new("Glow_" + name, data)
    ob.location = (x + c.x * math.cos(a) - c.y * math.sin(a), y + c.x * math.sin(a) + c.y * math.cos(a), z + c.z)
    scene.collection.objects.link(ob)
    return ob


def append_character(scene, x, y, yaw):
    """The Minecraft-proportion rig's six boxes, read from vw_mc_rig.blend (never written), in the game's default skin,
    holding the diamond sword."""
    names = ["Torso", "Head", "RightArm", "LeftArm", "RightLeg", "LeftLeg"]  # the skin atlas's part order
    with bpy.data.libraries.load(RIG_BLEND, link=False) as (src, dst):
        dst.objects = list(names)
    skin = bpy.data.images.load(SKIN_PNG, check_existing=True)
    mat = still_material("CharacterSkin", image=skin)
    root = bpy.data.objects.new("Character", None)
    root.location = (x, y, 0.0)
    root.rotation_euler = (0.0, 0.0, math.radians(yaw))
    scene.collection.objects.link(root)
    pivots = {"RightArm": Vector((-1.125, 0.0, 4.125)), "LeftArm": Vector((1.125, 0.0, 4.125))}
    arm_angle = {"RightArm": math.radians(-38.0), "LeftArm": math.radians(6.0)}
    parts = {}
    for part_index, ob in enumerate(dst.objects):
        name = names[part_index]
        ob.modifiers.clear()
        ob.parent = None
        me = ob.data
        skin_uvs(me, part_index)
        me.materials.clear()
        me.materials.append(mat)
        pivot = pivots.get(name, Vector((0.0, 0.0, 0.0)))
        me.transform(Matrix.Translation(-pivot))
        ob.matrix_world = Matrix.Translation(pivot)
        if name in arm_angle:
            ob.rotation_euler = (arm_angle[name], 0.0, 0.0)
        ob.parent = root
        ob.name = "Char_" + name
        scene.collection.objects.link(ob)
        parts[name] = ob
    rig = bpy.data.objects.get("VW_MC_Rig")
    if rig:
        bpy.data.objects.remove(rig, do_unlink=True)
    import_sword(scene, parts["RightArm"])
    return root


def skin_uvs(me, part_index):
    """Box faces onto the skin atlas: cell = part * 6 + face, faces in the order +X -X +Y -Y +Z -Z (art/skins/manifest.json)."""
    layer = me.uv_layers.new(name="Skin")
    for poly in me.polygons:
        n = poly.normal
        axes = [(n.x, 0), (-n.x, 1), (n.y, 2), (-n.y, 3), (n.z, 4), (-n.z, 5)]
        face = max(axes)[1]
        cell = part_index * 6 + face
        col, row = cell % 8, cell // 8
        co = [me.vertices[me.loops[i].vertex_index].co for i in poly.loop_indices]
        lo = Vector((min(c.x for c in co), min(c.y for c in co), min(c.z for c in co)))
        hi = Vector((max(c.x for c in co), max(c.y for c in co), max(c.z for c in co)))
        size = hi - lo
        for i, c in zip(poly.loop_indices, co):
            fx, fy, fz = [((c[a] - lo[a]) / size[a]) if size[a] > 1e-6 else 0.0 for a in range(3)]
            a, b = {0: (fy, fz), 1: (1 - fy, fz), 2: (1 - fx, fz), 3: (fx, fz), 4: (fx, fy), 5: (fx, 1 - fy)}[face]
            a, b = 0.01 + 0.98 * a, 0.01 + 0.98 * b
            layer.data[i].uv = ((col + a) / 8.0, 1.0 - (row + 1.0 - b) / 8.0)


def import_sword(scene, arm):
    """The real sword from the item batch at its held size and grip (Theme.Voxel3D.HeldScale, Config HeldGripsVoxel)."""
    before = set(bpy.data.objects)
    try:
        bpy.ops.import_scene.fbx.get_rna_type()
    except Exception:
        import addon_utils

        addon_utils.enable("io_scene_fbx")
    bpy.ops.import_scene.fbx(filepath=ITEM_FBX)
    sword = None
    for o in [o for o in bpy.data.objects if o not in before]:
        if o.name.split(".")[0] == "Item_DiamondSword" and sword is None:
            sword = o
        else:
            bpy.data.objects.remove(o, do_unlink=True)
    if sword is None:
        raise RuntimeError("Item_DiamondSword not found in " + ITEM_FBX)
    palette = bpy.data.images.load(ITEM_PALETTE, check_existing=True)
    sword.data.materials.clear()
    sword.data.materials.append(still_material("ItemPalette", image=palette))
    axis_turn = sword.matrix_basis.copy()  # the importer's turn from the FBX's Y-up into Blender's Z-up
    sword.parent = arm
    held = 0.75
    hand = Vector((0.0, 0.0, 2.45 - 4.125))
    sword.matrix_parent_inverse = Matrix.Identity(4)
    sword.matrix_local = Matrix.Translation(hand) @ Matrix.Rotation(math.radians(90.0), 4, "Z") @ Matrix.Translation(Vector((-0.63, 0.0, 0.63)) * held) @ Matrix.Scale(held, 4) @ axis_turn
    return sword


def render_settings(scene, w, h, samples=64):
    r = scene.render
    r.engine = "BLENDER_EEVEE"
    r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100
    r.film_transparent = False
    r.image_settings.file_format = "PNG"
    r.image_settings.color_mode = "RGB"
    e = scene.eevee
    e.taa_render_samples = samples
    e.use_raytracing = False
    e.use_fast_gi = False
    e.use_shadows = True
    e.shadow_ray_count = 2
    e.shadow_step_count = 6
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.0
    scene.view_settings.gamma = 1.0


def add_sun(scene, to, colour, strength, angle=2.5):
    data = bpy.data.lights.new("Sun", "SUN")
    data.color = colour
    data.energy = strength
    data.angle = math.radians(angle)
    sun = bpy.data.objects.new("Sun", data)
    sun.rotation_euler = Vector(to).to_track_quat("Z", "Y").to_euler()
    scene.collection.objects.link(sun)
    return sun


def add_camera(scene, ortho=False):
    cam_data = bpy.data.cameras.new("Camera")
    cam_data.sensor_fit = "VERTICAL"
    if ortho:
        cam_data.type = "ORTHO"
    else:
        cam_data.angle = math.radians(FOV_VERTICAL)
    cam_data.clip_start = 0.5
    cam_data.clip_end = 5000.0
    cam = bpy.data.objects.new("Camera", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    return cam


def aim(cam, pos, target):
    cam.location = pos
    cam.rotation_euler = (Vector(target) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()


def kit_still(scene, objects, parts, path):
    """A little Locker front at dusk, eye level from about 22 studs, as a player sees it."""
    ground = bpy.data.meshes.new("Ground")
    s = 3000.0
    ground.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
    ground.materials.append(still_material("GroundMuted", colour=GROUND_COLOUR))
    scene.collection.objects.link(bpy.data.objects.new("Ground", ground))
    for i, (key, x, y, yaw) in enumerate(KIT_SCENE):
        place_piece(scene, objects, parts, key, x, y, yaw, z=RIDGE_TOP if key == "Word_LOCKER" else 0.0, tag=f".{i}")
    append_character(scene, *KIT_CHARACTER)
    add_sun(scene, SUN_TO, SUN_COLOUR, SUN_STRENGTH)
    make_world(scene)
    cam = add_camera(scene)
    render_settings(scene, 1600, 900)
    add_bloom(scene)
    set_fog(True)
    aim(cam, KIT_STILL[0], KIT_STILL[1])
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return path


STATUES = ["ModeStatue_BedWars", "ModeStatue_SkyWars", "ModeStatue_Duels", "ModeStatue_TNTRun", "ModeStatue_Spleef", "ModeStatue_MurderMystery"]


def statues_still(scene, objects, parts, path):
    """The six mode statues in a row on a plaza floor at dusk, 7 studs apart, seen from 25 studs at eye level (5.4), a
    lantern post at each end and the character for scale; autumn trees behind."""
    ground = bpy.data.meshes.new("Ground")
    s = 3000.0
    ground.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
    ground.materials.append(still_material("PlazaFloor", colour="#8C7B66"))
    scene.collection.objects.link(bpy.data.objects.new("Ground", ground))
    for i, key in enumerate(STATUES):
        place_piece(scene, objects, parts, key, -17.5 + 7.0 * i, 25.0, 0.0, tag=f".s{i}")
    dressing = [
        ("Lantern_Post_A", -22.5, 24.0, 0.0), ("Lantern_Post_A", 22.5, 24.0, 0.0), ("Brazier_A", -21.0, 18.5, 0.0), ("Brazier_A", 21.0, 18.5, 0.0),
        ("Tree_Large_Orange", -14.0, 44.0, 30.0), ("Tree_Large_Red", 12.0, 47.0, 200.0), ("Tree_Small_Yellow", -1.5, 40.0, 90.0),
        ("Tree_Far", -40.0, 95.0, 0.0), ("Tree_Far", 5.0, 110.0, 120.0), ("Tree_Far", 45.0, 92.0, 240.0),
        ("Bush_Round", -9.0, 31.0, 0.0), ("Bush_Round", 9.5, 31.5, 120.0), ("Hedge_Block", 0.0, 32.0, 0.0),
        ("Grass_Tuft", -13.8, 21.0, 0.0), ("Grass_Tuft", 6.9, 21.5, 80.0), ("Leaves_Pile", -6.8, 21.2, 30.0), ("Pumpkin_Small", 14.0, 21.4, 50.0),
    ]
    for i, (key, x, y, yaw) in enumerate(dressing):
        place_piece(scene, objects, parts, key, x, y, yaw, tag=f".d{i}")
    append_character(scene, -21.0, 22.5, -15.0)
    add_sun(scene, SUN_TO, SUN_COLOUR, SUN_STRENGTH)
    make_world(scene)
    cam = add_camera(scene)
    render_settings(scene, 1600, 900)
    add_bloom(scene)
    set_fog(True)
    aim(cam, (0.0, 0.0, 5.4), (0.0, 25.0, 6.4))
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return path


def contact_sheet(scene, objects, parts, path, tile=360, cols=6, keys=None):
    """Every piece (or the keys given) at true scale beside the blocky character, labelled by key, on a neutral grey,
    under a plain sun."""
    for ob in list(scene.collection.objects):
        scene.collection.objects.unlink(ob)
    make_world(scene, neutral=True)
    add_sun(scene, (-0.5, -0.7, 0.55), (1.0, 0.98, 0.95), 3.2, angle=3.0)
    cam = add_camera(scene, ortho=True)
    render_settings(scene, tile, tile, samples=24)
    scene.render.use_compositing = False
    char = append_character(scene, 0.0, 0.0, -20.0)
    set_fog(False)
    char_objects = [char] + list(char.children_recursive)
    label_mat = bpy.data.materials.new("Label")
    if label_mat.node_tree is None:
        label_mat.use_nodes = True
    label_mat.node_tree.nodes.clear()
    lo_ = label_mat.node_tree.nodes.new("ShaderNodeOutputMaterial")
    em = label_mat.node_tree.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (0.02, 0.02, 0.02, 1.0)
    label_mat.node_tree.links.new(em.outputs[0], lo_.inputs[0])
    keys = list(keys or PIECES.keys())
    rows = (len(keys) + cols - 1) // cols
    sheet_px = np.ones((rows * tile, cols * tile, 4), dtype=np.float32)
    tmp = os.path.join(OUT, "_tile.png")
    az = math.radians(28.0)
    view = Vector((math.sin(az), -math.cos(az), 0.32)).normalized()
    for n, key in enumerate(keys):
        placed = place_piece(scene, objects, parts, key, 0.0, 0.0, 0.0, tag=".sheet")
        bpy.context.view_layer.update()
        pts = [ob.matrix_world @ Vector(c) for ob in placed for c in ob.bound_box]
        lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
        hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
        char.location = (lo.x - 2.2, (lo.y + hi.y) / 2 - 1.0, 0.0)
        span = max(hi.x - lo.x + 4.5, hi.z - min(lo.z, 0.0), 7.5) * 1.18
        below = lo.z if lo.z < -1.0 else 0.0  # a hanging piece (cliffs, roots): frame what hangs below the origin too
        centre = Vector(((lo.x - 4.0 + hi.x) / 2, 0.0, (max(hi.z, 6.0) + below) / 2 - span * 0.06))
        cam.data.ortho_scale = span
        aim(cam, centre + view * 200.0, centre)
        bpy.context.view_layer.update()
        txt = bpy.data.curves.new("Label", "FONT")
        txt.body = key
        txt.size = span * min(0.052, 0.95 / max(len(key), 1))
        txt.align_x = "CENTER"
        label = bpy.data.objects.new("Label", txt)
        label.data.materials.append(label_mat)
        label.matrix_world = cam.matrix_world @ Matrix.Translation(Vector((0.0, -span * 0.44, -50.0)))
        scene.collection.objects.link(label)
        scene.render.filepath = tmp
        bpy.ops.render.render(write_still=True)
        img = bpy.data.images.load(tmp, check_existing=False)
        px = np.array(img.pixels[:], dtype=np.float32).reshape(tile, tile, 4)
        bpy.data.images.remove(img)
        r, c = n // cols, n % cols
        sheet_px[(rows - 1 - r) * tile : (rows - r) * tile, c * tile : (c + 1) * tile] = px
        for ob in placed + [label]:
            bpy.data.objects.remove(ob, do_unlink=True)
        for l in [o for o in scene.collection.objects if o.name.startswith("Glow_")]:
            bpy.data.objects.remove(l, do_unlink=True)
    if os.path.exists(tmp):
        os.remove(tmp)
    im = bpy.data.images.new("ContactSheet", cols * tile, rows * tile, alpha=True, float_buffer=False)
    im.pixels.foreach_set(sheet_px.reshape(-1))
    im.filepath_raw = path
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)
    return path


# ─── Gate S: the Forge placed at the greybox's numbers, by day ──────────────
# Roblox world studs (x, y up, z) map to Blender (x, -z, y), so a piece placed with place_piece's yaw equal to its Roblox
# yaw (PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, rad(yaw), 0))) lands exactly as the world-builder will put it.
# SunnyDay (architecture-town section 6): ClockTime 13.5 at latitude 35 puts the sun about 49 degrees up, a little west
# of south (+Z is south). OutdoorAmbient #A3ABB5 outside, Ambient #7C808A in a room.

DAY_SUN_TO = (-0.383, -0.530, 0.757)  # Blender axes: toward the sun (west 0.38, south 0.53, up 0.76)
DAY_SUN_COLOUR = (1.0, 0.95, 0.86)  # ColorShift_Top #FFF1D6
DAY_SKY = [(-5.0, "#B9C6D0"), (0.0, "#D3E3F1"), (8.0, "#B2D0EC"), (30.0, "#7DAEE0"), (90.0, "#3F78C4")]
PAVING = "#B8B2A6"  # the greybox plaza paving; its art comes with the plaza kit
GRASS = "#6C9444"
F_Y, U_Y, E_Y = 201.5, 222.5, 236.5  # floor top, upper storey, eaves (the top of the upper storey)
SIGN_Y = 226.0  # the word's middle over the door, as on the greybox


def forge_layout(parts, dz=0.0, shell_only=False):
    """The Forge from the kit at the greybox's coordinates: rows (key, x, y, z, yaw, folder) in Roblox world studs.
    folder names the Building folder InteriorFade reads (Walls, Upper, Ceiling, Interior), or Facade / Courtyard
    outside it. shell_only: walls and roof only (the neighbouring buildings in the outside still)."""
    P = []

    def put(key, x, y, z, yaw=0.0, folder="Interior"):
        P.append((key, round(x, 3), round(y, 3), round(z + dz, 3), float(yaw), folder))

    for k, z in (("Wall_Ground_Plain_6", -7), ("Wall_Ground_Window_8", 0), ("Wall_Ground_Door_16", 12), ("Wall_Ground_Window_8", 24), ("Wall_Ground_Plain_6", 31)):
        put(k, 61.5, F_Y, z, 270, "Walls")
    side = (("Wall_Ground_Window_8", 67), ("Wall_Ground_Plain_8", 75), ("Wall_Ground_Window_8", 83), ("Wall_Ground_Plain_8", 91), ("Wall_Ground_Plain_6", 98))
    for k, x in side:
        put(k, x, F_Y, -11.5, 180, "Walls")
        put(k, x, F_Y, 35.5, 0, "Walls")
    back = ((-7, 6), (0, 8), (8, 8), (16, 8), (24, 8), (31, 6))
    for z, L in back:
        put("Wall_Ground_Plain_%d" % L, 102.5, F_Y, z, 90, "Walls")
    for x, z in ((61.5, -11.5), (61.5, 35.5), (102.5, -11.5), (102.5, 35.5)):
        put("Corner_Post_Ground", x, F_Y, z, 0, "Walls")
        put("Corner_Post_Upper", x, U_Y, z, 0, "Upper")
    for k, z in (("Wall_Upper_Window_8", -6), ("Wall_Upper_Plain_6", 1), ("Wall_Upper_Plain_8", 8), ("Wall_Upper_Plain_8", 16), ("Wall_Upper_Plain_6", 23), ("Wall_Upper_Window_8", 30)):
        put(k, 61.5, U_Y, z, 270, "Upper")
    for k, x in (("Wall_Upper_Window_8", 67), ("Wall_Upper_Plain_8", 75), ("Wall_Upper_Window_8", 83), ("Wall_Upper_Plain_8", 91), ("Wall_Upper_Plain_6", 98)):
        put(k, x, U_Y, -11.5, 180, "Upper")
        put(k, x, U_Y, 35.5, 0, "Upper")
    for z, L in back:
        put("Wall_Upper_Plain_%d" % L, 102.5, U_Y, z, 90, "Upper")
    for z in (-6, 12, 30):
        put("Roof_Slope_18", 58, E_Y, z, 270, "Upper")
        put("Roof_Slope_18", 106, E_Y, z, 90, "Upper")
        put("Roof_Ridge_18", 82, E_Y + ROOF_RISE, z, 90, "Upper")
    put("Gable_End_44", 82, E_Y, -11.5, 180, "Upper")
    put("Gable_End_44", 82, E_Y, 35.5, 0, "Upper")
    if shell_only:
        return P
    for z in (-6, 30):
        put("Dormer_A", 63, E_Y + 5.0 * math.tan(math.radians(30.0)), z, 270, "Upper")
    for k in range(4):
        put("Chimney_Stack", 97, 215.6 + 10.6 * k, 12, 0, "Interior" if k == 0 else "Upper")
    put("Chimney_Top", 97, 215.6 + 42.4, 12, 0, "Upper")
    for i, x in enumerate((65, 73, 81, 89, 97)):
        for j, z in enumerate((-4, 12, 28)):
            put("Floor_Slate_8x16", x, F_Y, z, 180 if (i + j) % 2 else 0, "Interior")
            put("Ceiling_Panel_8x16", x, 221.5, z, 0, "Ceiling")
    for z in (-1, 12, 25):
        put("Ceiling_Beam_40", 82, 221.5, z, 0, "Ceiling")
    put("Chandelier_Iron", 82, 219.6, -1, 0)
    put("Chandelier_Iron", 82, 219.6, 25, 0)
    # The room: Bram's counter, the hearth (kit, kept Coals at (97, 204, 12)), the work round it, the walls' furniture
    put("Counter_Forge", 81.5, F_Y, 12, 270)
    put("Forge_Hearth", 97, F_Y, 12, 0)
    put("Anvil", 90, F_Y, 19, 0)
    put("Quench_Trough", 89.5, F_Y, 4.5, 0)
    put("Bellows", 97, F_Y, 3.2, 0)
    put("Coal_Pile", 97, F_Y, 21.5, 270)
    put("Tool_Wall", 101, 207.0, 24, 270)
    put("Weapon_Rack", 75, F_Y, -9.3, 0)
    put("Weapon_Rack", 75, F_Y, 33.3, 180)
    put("Shield_Wall_Round", 89.5, 207.5, -10, 0)
    put("Shield_Wall_Heater", 93.5, 207.5, -10, 0)
    put("Shield_Wall_Heater", 89.5, 207.5, 34, 180)
    put("Shield_Wall_Round", 93.5, 207.5, 34, 180)
    for x, z, yaw in ((63, -7, 90), (63, 31, 90), (77, -10, 0), (77, 34, 180), (101, 0, 270), (101, 24, 270)):
        put("Sconce_Candle", x, F_Y, z, yaw)
    put("Barrel", 68.8, F_Y, -6.6, 0)
    put("Sack_Grain", 71.6, F_Y, -7.6, 0)
    put("Barrel", 95.8, F_Y, 30.8, 40)
    put("Candle_Cluster", 81.5, 205.5, 6.5, 0)
    put("Carpet_Gold", 69, F_Y, 12, 90)  # the red runner from the door to the counter (the tavern's rugs)
    # The courtyard (x 44..60, z -4..28) and the front
    for x, z, yaw in ((48, 4, 0), (56, 4, 180), (48, 20, 180), (56, 20, 0)):
        put("Floor_Slate_8x16", x, F_Y, z, yaw, "Courtyard")
    put("Wall_Low_Stone_10", 55, F_Y, -3.5, 0, "Courtyard")
    put("Wall_Low_Stone_10", 55, F_Y, 27.5, 180, "Courtyard")
    put("Canopy_Striped_16", 60, 215.5, 12, 270, "Courtyard")
    put("Sign_Board_Carved", 60, SIGN_Y, 12, 270, "Upper")
    word = parts["Word_UPGRADES"][0]
    ys, zs = [p.y for p in word.v], [p.z for p in word.v]
    put("Word_UPGRADES", 60 - 1.4 - max(ys), SIGN_Y - (min(zs) + max(zs)) / 2.0, 12, 270, "Upper")  # its back on the board's face
    for z in (4.0, 20.0):
        put("Lantern_Hanging_A", 59.45, F_Y, z, 270, "Facade")
    for z in (-7, 31):
        put("Banner_Red", 60, F_Y, z, 270, "Facade")
    put("Grindstone", 57, F_Y, 1, 90, "Courtyard")
    put("Hay_Bale", 47, F_Y, 24, 20, "Courtyard")
    put("Hay_Bale", 46.5, F_Y, 0, 75, "Courtyard")
    put("Weapon_Rack", 53, F_Y, -2.4, 0, "Courtyard")
    put("Weapon_Rack", 53, F_Y, 26.4, 180, "Courtyard")
    put("Shield_Wall_Round", 57.6, 203.1, -2.98, 0, "Courtyard")
    put("Shield_Wall_Heater", 57.6, 203.2, 26.98, 180, "Courtyard")
    put("Barrel", 58.4, F_Y, 22.6, 0, "Courtyard")
    put("Barrel", 45.8, F_Y, -1.6, 0, "Courtyard")
    put("Sack_Grain", 45.6, F_Y, 26.4, 0, "Courtyard")
    return P


def placed_tris(parts, rows):
    counted = with_panes = 0
    meshes = 0
    for row in rows:
        for m, owner in parts.values():
            if owner == row[0]:
                meshes += 1
                with_panes += m.tris
                if m.role != "pane":
                    counted += m.tris
    return counted, with_panes, meshes


def write_forge_placement(parts):
    """art/world/forge-placement.json: the world-builder's table for placing the Forge from the kit, with its triangle
    and MeshPart totals. Stops the run if the Forge as placed is over FORGE_TRIS_CAP."""
    rows = forge_layout(parts)
    counted, with_panes, meshes = placed_tris(parts, rows)
    by_folder = {}
    for row in rows:
        c, w, n = placed_tris(parts, [row])
        f = by_folder.setdefault(row[5], [0, 0, 0])
        f[0] += c
        f[1] += w
        f[2] += n
    data = {
        "note": (
            "The Forge (UpgradesStall) from the town kit at the greybox's coordinates (architecture-town.md section 2). Roblox world studs; "
            "place each piece with model:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)) from ServerStorage.WorldKit.<key>. "
            "folder: the Building model's folder InteriorFade reads (Walls, Upper, Ceiling, Interior), or Facade / Courtyard outside it. "
            "The greybox's Floor (make it Transparency 1), Collision boxes, InteriorVolume, the kept Coals, PromptAnchor and NpcSpot stay."
        ),
        "trianglesCounted": counted, "trianglesWithPanes": with_panes, "meshParts": meshes, "cap": FORGE_TRIS_CAP,
        "byFolder": {k: {"triangles": v[1], "meshParts": v[2]} for k, v in sorted(by_folder.items())},
        "rows": [{"key": k, "pos": [x, y, z], "yaw": yaw, "folder": f} for k, x, y, z, yaw, f in rows],
    }
    with open(os.path.join(OUT, "forge-placement.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(data, fh, indent=1)
    msg = "%d pieces, %d MeshParts, %d triangles (%d with panes) of %d; %s" % (
        len(rows), meshes, counted, with_panes, FORGE_TRIS_CAP, ", ".join("%s %d" % (k, v[1]) for k, v in sorted(by_folder.items())))
    if with_panes > FORGE_TRIS_CAP:
        print("BUDGET EXCEEDED: the Forge as placed, " + msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError("Forge over budget")
    return msg


# ─── Town kit run 1: the other five buildings' outsides and the town's outside, as placed ─────
# Rows are (key, x, y, z, yaw, folder) in Roblox world studs, placed as the Forge's are. A building is written in the
# EAST frame (front band x 60..63, back 101..104) and mirrored for the west side (x -> -x, yaw -> 360 - yaw); pieces
# with a handedness (turrets, cut gables, the gate tower, the words on their boards) are written in the world frame.

E2_Y = 248.5  # the Classes hall's eaves, over its attic
# Architecture-town section 8: final-art caps per MapTown zone (parts, triangles).
ZONE_CAPS = {
    "HubIsland": (80, 14000), "Walkways": (230, 22000), "Spine": (70, 8000), "SpawnPad": (110, 10000), "Plaza": (330, 34000),
    "ArenaPortal": (70, 8000), "LeaderboardRow": (160, 8000), "IndexLibrary": (230, 30000), "ClassesHall": (300, 36000),
    "LockerBooth": (220, 26000), "ShopStall": (220, 28000), "UpgradesStall": (250, 30000), "CrateStage": (240, 28000),  # CrateStage raised 24000 -> 28000 for the Vault's showpieces (architecture-vault)
    "Garden": (180, 22000), "TrainingYard": (150, 12000), "Decor": (230, 24000),
}
# Kit pieces the greybox already places and the town keeps (counted in a zone's total, not placed by these tables).
KEPT_KIT = {
    "Plaza": ["ModeStatue_BedWars", "ModeStatue_SkyWars", "ModeStatue_Duels", "ModeStatue_TNTRun", "ModeStatue_Spleef", "ModeStatue_MurderMystery"],
    "ArenaPortal": ["Word_PLAY"], "TrainingYard": ["Word_TRAINING"],
}


class Lay:
    def __init__(self, side=1):
        self.rows, self.side = [], side

    def put(self, key, x, y, z, yaw=0.0, folder="Upper"):
        """East frame: mirrored for a west building."""
        X = self.side * x
        Y = yaw if self.side > 0 else (360.0 - yaw)
        self.rows.append((key, round(X + 0.0, 3), round(y, 3), round(z, 3), float(Y % 360.0), folder))

    def putw(self, key, x, y, z, yaw=0.0, folder="Upper"):
        """World frame."""
        self.rows.append((key, round(x + 0.0, 3), round(y, 3), round(z, 3), float(yaw % 360.0), folder))


def modules(start, plan):
    """[(key, centre)] along a run from start for a plan [(key, length)]."""
    out, p = [], start
    for key, L in plan:
        out.append((key, p + L / 2.0))
        p += L
    return out


G8, G6, G7, GW, GD = "Wall_Ground_Plain_8", "Wall_Ground_Plain_6", "Wall_Ground_Plain_7", "Wall_Ground_Window_8", "Wall_Ground_Door_12"
U8, U6, U7 = "Wall_Upper_Plain_8", "Wall_Upper_Plain_6", "Wall_Upper_Plain_7"
A8, A6, AW = "Wall_Attic_Plain_8", "Wall_Attic_Plain_6", "Wall_Attic_Window_8"
BUILDINGS = {
    # name: zone, side, z0, z1, door, word, board, upper window, ground window (sides), door module, porch, banner
    "Library": dict(zone="IndexLibrary", side=-1, z0=-80, z1=-30, dc=-55, word="Word_INDEX", board="Sign_Board_21", uw="Wall_Upper_Window_8_Blue", gw=GW, door=GD, porch="Door_Hood_12", banner="Banner_Blue"),
    "Shop": dict(zone="ShopStall", side=1, z0=-80, z1=-30, dc=-55, word="Word_SHOP", board="Sign_Board_18", uw="Wall_Upper_Window_8_Green", gw=GW, door=GD, porch="Canopy_Striped_12_Green", banner="Banner_Green"),
    "Locker": dict(zone="LockerBooth", side=-1, z0=54, z1=104, dc=79, word="Word_LOCKER", board="Sign_Board_25", uw="Wall_Upper_Window_8_Ochre", gw=GW, door=GD, porch="Canopy_Striped_12_Blue", banner="Banner_Gold"),
    "Vault": dict(zone="CrateStage", side=1, z0=54, z1=104, dc=79, word="Word_CHESTS", board="Sign_Board_25", uw="Wall_Upper_Window_8_Barred", gw="Wall_Ground_Window_8_Barred", door="Wall_Ground_Door_12_Stone", porch=None, banner="Banner_Gold"),
    "Classes": dict(zone="ClassesHall", side=-1, z0=-20, z1=44, dc=12, word="Word_CLASSES", board="Sign_Board_28", uw="Wall_Upper_Window_8", gw=GW, door=GD, porch=None, banner="Banner_Blue"),
}


def word_at(parts, key):
    """(depth of the word's back, height of its middle) from its origin, so its back sits on a board's face."""
    w = parts[key][0]
    ys, zs = [p.y for p in w.v], [p.z for p in w.v]
    return max(ys), (min(zs) + max(zs)) / 2.0


def building_layout(parts, name):
    s = BUILDINGS[name]
    side, z0, z1, dc = s["side"], s["z0"], s["z1"], s["dc"]
    lay = Lay(side)
    put, putw = lay.put, lay.putw
    long_hall = name == "Classes"
    zf, zb_ = z0 + 1.5, z1 - 1.5  # the end bands' centre lines
    # Ground storey: the front round the door, the two ends, the back, four corners
    gw = s["gw"]
    if long_hall:
        front = [(G7, 7), (gw, 8), (G8, 8), (s["door"], 12), (G8, 8), (gw, 8), (G7, 7)]
        back = [(G6, 6), (G8, 8), (G8, 8), (G8, 8), (G8, 8), (G8, 8), (G6, 6), (G6, 6)]
    else:
        front = [(G8, 8), (gw, 8), (s["door"], 12), (gw, 8), (G8, 8)]
        back = [(G6, 6), (G8, 8), (G8, 8), (G8, 8), (G8, 8), (G6, 6)]
    for k, z in modules(z0 + 3, front):
        put(k, 61.5, F_Y, z, 270, "Walls")
    for k, x in modules(63, [(s["gw"], 8), (G8, 8), (s["gw"], 8), (G8, 8), (G6, 6)]):
        put(k, x, F_Y, zf, 180, "Walls")
        put(k, x, F_Y, zb_, 0, "Walls")
    for k, z in modules(z0 + 3, back):
        put(k, 102.5, F_Y, z, 90, "Walls")
    for x, z in ((61.5, zf), (61.5, zb_), (102.5, zf), (102.5, zb_)):
        put("Corner_Post_Ground", x, F_Y, z, 0, "Walls")
    # Upper storey (and the Classes hall's attic)
    uw = s["uw"]
    storeys = [(U_Y, U8, U6, uw, "Corner_Post_Upper")]
    if long_hall:
        storeys.append((E_Y, A8, A6, AW, "Corner_Post_Attic"))
    for y, P8, P6, W8, corner in storeys:
        if name == "Library":  # the north-front turret takes the corner: the runs start at its faces (37 and 31)
            ufront = modules(z0 + 10, [(U7, 7), (P8, 8), (P8, 8), (P6, 6), (W8, 8)])
            north = modules(70, [(U7, 7), (W8, 8), (P8, 8), (W8, 8)])
            south = modules(63, [(W8, 8), (P8, 8), (W8, 8), (P8, 8), (P6, 6)])
            uback = modules(z0 + 3, [(P6, 6), (P8, 8), (P8, 8), (P8, 8), (P8, 8), (P6, 6)])
            corners = ((61.5, zb_), (102.5, zf), (102.5, zb_))
        elif name == "Vault":  # the south-back turret: the back run and the south run stop at it (37 and 31)
            ufront = modules(z0 + 3, [(W8, 8), (P6, 6), (P8, 8), (P8, 8), (P6, 6), (W8, 8)])
            north = modules(63, [(W8, 8), (P8, 8), (W8, 8), (P8, 8), (P6, 6)])
            south = modules(63, [(W8, 8), (P8, 8), (W8, 8), (U7, 7)])
            uback = modules(z0 + 3, [(P6, 6), (P8, 8), (P8, 8), (P8, 8), (U7, 7)])
            corners = ((61.5, zf), (61.5, zb_), (102.5, zf))
        elif long_hall:
            ufront = modules(z0 + 3, [(W8, 8), (P8, 8), (P6, 6), (P6, 6), (P6, 6), (P8, 8), (P8, 8), (W8, 8)])
            north = south = modules(63, [(W8, 8), (P8, 8), (W8, 8), (P8, 8), (P6, 6)])
            uback = modules(z0 + 3, [(P6, 6), (P8, 8), (P8, 8), (P8, 8), (P8, 8), (P8, 8), (P6, 6), (P6, 6)])
            corners = ((61.5, zf), (61.5, zb_), (102.5, zf), (102.5, zb_))
        else:
            ufront = modules(z0 + 3, [(W8, 8), (P6, 6), (P8, 8), (P8, 8), (P6, 6), (W8, 8)])
            north = south = modules(63, [(W8, 8), (P8, 8), (W8, 8), (P8, 8), (P6, 6)])
            uback = modules(z0 + 3, [(P6, 6), (P8, 8), (P8, 8), (P8, 8), (P8, 8), (P6, 6)])
            corners = ((61.5, zf), (61.5, zb_), (102.5, zf), (102.5, zb_))
        for k, z in ufront:
            put(k, 61.5, y, z, 270)
        for k, x in north:
            put(k, x, y, zf, 180)
        for k, x in south:
            put(k, x, y, zb_, 0)
        for k, z in uback:
            put(k, 102.5, y, z, 90)
        for x, z in corners:
            put(corner, x, y, z, 0)
    # Roof
    ey = E2_Y if long_hall else E_Y
    if name == "Library":
        fslopes = [("Roof_Slope_Upper_12", z0 - 2 + 6), ("Roof_Slope_14", z0 + 10 + 7), ("Roof_Slope_14", z0 + 24 + 7), ("Roof_Slope_14", z0 + 38 + 7)]
        bslopes = [("Roof_Slope_18", z0 + 7), ("Roof_Slope_18", z0 + 25), ("Roof_Slope_18", z0 + 43)]
    elif name == "Vault":
        fslopes = [("Roof_Slope_18", z0 + 7), ("Roof_Slope_18", z0 + 25), ("Roof_Slope_18", z0 + 43)]
        bslopes = [("Roof_Slope_14", z0 - 2 + 7), ("Roof_Slope_14", z0 + 12 + 7), ("Roof_Slope_14", z0 + 26 + 7), ("Roof_Slope_Upper_12", z0 + 40 + 6)]
    elif long_hall:
        fslopes = [("Roof_Slope_14", z0 - 2 + 7), ("Roof_Slope_14", z0 + 12 + 7), ("Roof_Slope_Upper_12", z0 + 26 + 6), ("Roof_Slope_14", z0 + 38 + 7), ("Roof_Slope_14", z0 + 52 + 7)]
        bslopes = [("Roof_Slope_18", z0 - 2 + 9), ("Roof_Slope_18", z0 + 16 + 9), ("Roof_Slope_18", z0 + 34 + 9), ("Roof_Slope_14", z0 + 52 + 7)]
    else:
        fslopes = [("Roof_Slope_18", z0 + 7), ("Roof_Slope_18", z0 + 25), ("Roof_Slope_18", z0 + 43)]
        bslopes = list(fslopes)
    for k, z in fslopes:
        put(k, 58, ey, z, 270)
    for k, z in bslopes:
        put(k, 106, ey, z, 90)
    ridges = [("Roof_Ridge_18", z) for _, z in bslopes] if not long_hall else [("Roof_Ridge_18", z0 + 7), ("Roof_Ridge_18", z0 + 25), ("Roof_Ridge_18", z0 + 43), ("Roof_Ridge_14", z0 + 59)]
    if name == "Vault":
        ridges = [("Roof_Ridge_18", z0 + 7), ("Roof_Ridge_18", z0 + 25), ("Roof_Ridge_18", z0 + 43)]
    for k, z in ridges:
        put(k, 82, ey + ROOF_RISE, z, 90)
    gx = side * 82.0
    if name == "Library":
        putw("Gable_End_44_Turret_L", gx, ey, zf, 180)
        put("Gable_End_44", 82, ey, zb_, 0)
    elif name == "Vault":
        put("Gable_End_44", 82, ey, zf, 180)
        putw("Gable_End_44_Turret_R", gx, ey, zb_, 0)
    else:
        put("Gable_End_44", 82, ey, zf, 180)
        put("Gable_End_44", 82, ey, zb_, 0)
    # Towers
    if name == "Library":
        for k, y in (("Turret_Lower_10", U_Y), ("Turret_Upper_10", E_Y), ("Turret_Frieze_10", 250.0), ("Turret_Spire_10", 252.0)):
            putw(k, -65.0, y, -75.0, 90)
    if name == "Vault":
        for k, y in (("Turret_Lower_10", U_Y), ("Turret_Upper_10", E_Y), ("Turret_Spire_10", 250.0)):
            putw(k, 99.0, y, 99.0, 0)
    if long_hall:
        for k, y in (("Gate_Tower_Lower_12", U_Y), ("Gate_Tower_Mid_12", E_Y), ("Gate_Tower_Top_12", E2_Y), ("Spire_12", 270.0)):
            putw(k, -64.0, y, 12.0, 90)
    # The sign: its board on the facade (the Classes board on the gate tower's face, 2 proud), the word's back on it
    face = 58.0 if long_hall else 60.0
    put(s["board"], face, SIGN_Y, dc, 270)
    back, mid = word_at(parts, s["word"])
    put(s["word"], face - 1.4 - back, SIGN_Y - mid, dc, 270)
    # The front's dressing: lanterns on the door jambs, banners on the plain modules, the porch
    for z in (dc - 6.0, dc + 6.0):
        put("Lantern_Hanging_A", 59.45, F_Y, z, 270, "Facade")
    if long_hall:
        for z, b in ((2.0, "Banner_Blue"), (22.0, "Banner_Blue"), (-13.5, "Banner_Gold"), (37.5, "Banner_Gold")):
            put(b, 60, F_Y, z, 270, "Facade")
    else:
        for z in (dc - 18.0, dc + 18.0):
            put(s["banner"], 60, F_Y, z, 270, "Facade")
    if s["porch"]:
        put(s["porch"], 60, 215.5, dc, 270, "Facade")
    if name == "Locker":
        for z in (z0 + 7, z1 - 7):
            put("Dormer_A", 63, E_Y + 5.0 * math.tan(math.radians(30.0)), z, 270)
    if name in ("Shop", "Locker"):
        zc = z0 + 10 if name == "Shop" else z1 - 10
        put("Chimney_Stack", 93, E_Y, zc, 0)
        put("Chimney_Stack", 93, E_Y + 10.6, zc, 0)
        put("Chimney_Top", 93, E_Y + 21.2, zc, 0)
    return lay.rows


def pave_rows():
    out = []
    for key, slab, _r, _c, zone, y, grey in PAVE_SLABS:
        out.append((key, (slab[0] + slab[1]) / 2.0, y, (slab[2] + slab[3]) / 2.0, 0.0, zone))
    return out


def town_layout(parts):
    """Every outside piece of the town by MapTown zone: rows (key, x, y, z, yaw, zone)."""
    R = list(pave_rows())

    def put(key, x, y, z, yaw, zone):
        R.append((key, round(x + 0.0, 3), round(y, 3), round(z, 3), float(yaw % 360.0), zone))

    # Plaza
    put("Fountain_Town", 0, F_Y, -4, 0, "Plaza")
    for x, z in ((-20, 40), (20, 40), (-20, 14), (20, 14), (-20, -14), (20, -14), (-20, -42), (20, -42), (-38, 60), (38, 60), (-38, 92), (38, 92)):
        put("Lantern_Post_A", x, F_Y, z, 0, "Plaza")
    put("Tree_Large_Green", -38, F_Y, -50, 30, "Plaza")
    put("Tree_Large_Green", 38, F_Y, -50, 200, "Plaza")
    put("Tree_Small_Green", -36, F_Y, 44, 70, "Plaza")
    put("Tree_Small_Green", 36, F_Y, 44, 250, "Plaza")
    for x, z, yaw in ((0, 10, 180), (0, -18, 0), (-36, 17, 90), (36, 17, 270), (-36, -9, 90), (36, -9, 270)):
        put("Bench_Wood", x, F_Y, z, yaw, "Plaza")
    for x, z in ((-57, -40), (-57, 30), (-57, 62), (57, -40), (57, 40), (57, 62)):
        put("Planter_Stone", x, F_Y, z, 0, "Plaza")
    # Walkways: water, kerbs, the south bridge (the paving is in pave_rows)
    put("River_Water_262", 0, F_Y, -94, 0, "Walkways")
    put("River_Water_262", 0, F_Y, 124, 0, "Walkways")
    put("River_Water_206", -125, F_Y, 15, 0, "Walkways")
    put("River_Water_206", 125, F_Y, 15, 0, "Walkways")
    for L, x, z, yaw in ((64, -87, -87.5, 0), (82, 0, -87.5, 0), (64, 87, -87.5, 0), (112, -63, 117.5, 0), (112, 63, 117.5, 0), (204, -118.5, 15, 90), (204, 118.5, 15, 90),
                         (77, -93.5, -100.5, 0), (82, 0, -100.5, 0), (77, 93.5, -100.5, 0), (125, -69.5, 130.5, 0), (125, 69.5, 130.5, 0), (230, -131.5, 15, 90), (230, 131.5, 15, 90)):
        put("Kerb_%d" % L, x, F_Y, z, yaw, "Walkways")
    put("Bridge_Stone_12", 0, F_Y, 124, 0, "Walkways")
    # Spine: the north bridges
    put("Bridge_Stone_12", -48, F_Y, -94, 0, "Spine")
    put("Bridge_Stone_12", 48, F_Y, -94, 0, "Spine")
    # SpawnPad
    put("Terrace_Medallion", 0, 207.5, 76, 0, "SpawnPad")
    put("Terrace_Wall_10", -25, F_Y, 62, 180, "SpawnPad")
    put("Terrace_Wall_10", 25, F_Y, 62, 180, "SpawnPad")
    put("Terrace_Wall_42", -30, F_Y, 83, 270, "SpawnPad")
    put("Terrace_Wall_42", 30, F_Y, 83, 90, "SpawnPad")
    put("Terrace_Wall_60", 0, F_Y, 104, 0, "SpawnPad")
    put("Stairs_Grand_40", 0, F_Y, 50, 180, "SpawnPad")
    put("Stairs_Side_12", -42, F_Y, 79, 270, "SpawnPad")
    put("Stairs_Side_12", 42, F_Y, 79, 90, "SpawnPad")
    T = 207.5
    for sg in (-1.0, 1.0):
        put("Balustrade_Post", sg * 29.5, T, 62.5, 0, "SpawnPad")
        put("Balustrade_8", sg * 25.0, T, 62.3, 0, "SpawnPad")
        put("Balustrade_Post", sg * 20.5, T, 62.3, 0, "SpawnPad")
        put("Balustrade_9", sg * 29.7, T, 67.5, 90, "SpawnPad")
        put("Balustrade_Post", sg * 29.7, T, 72.5, 0, "SpawnPad")
        put("Balustrade_Post", sg * 29.7, T, 85.5, 0, "SpawnPad")
        put("Balustrade_8", sg * 29.7, T, 90.0, 90, "SpawnPad")
        put("Balustrade_Post", sg * 29.7, T, 94.5, 0, "SpawnPad")
        put("Balustrade_8", sg * 29.7, T, 99.0, 90, "SpawnPad")
        put("Balustrade_Post", sg * 29.5, T, 103.5, 0, "SpawnPad")
    x = -29.0
    for i, L in enumerate((9, 9, 9, 8, 9, 9)):
        put("Balustrade_%d" % L, x + L / 2.0, T, 103.7, 0, "SpawnPad")
        x += L
        if i < 5:
            put("Balustrade_Post", x + 0.5, T, 103.7, 0, "SpawnPad")
            x += 1.0
    # ArenaPortal
    put("Portal_Dais", 0, F_Y, -69, 0, "ArenaPortal")
    put("Portal_Pillar", -10, 203.0, -74, 0, "ArenaPortal")
    put("Portal_Pillar", 10, 203.0, -74, 0, "ArenaPortal")
    put("Portal_Lintel", 0, 229.0, -74, 0, "ArenaPortal")
    put("Brazier_A", -15, 203.0, -66, 0, "ArenaPortal")
    put("Brazier_A", 15, 203.0, -66, 0, "ArenaPortal")
    # LeaderboardRow
    put("Hall_Wall_80", 0, F_Y, -140, 0, "LeaderboardRow")
    for x in (-36, -12, 12, 36):
        put("Lantern_Post_A", x, F_Y, -116, 0, "LeaderboardRow")
    # TrainingYard
    put("Arch_Yard_Gate", 80, F_Y, -111, 270, "TrainingYard")
    for x in (84, 92, 100, 108, 116):
        put("Fence_Timber", x, F_Y, -139.5, 0, "TrainingYard")
        put("Fence_Timber", x, F_Y, -104.5, 0, "TrainingYard")
    for z in (-136, -128, -120, -112):
        put("Fence_Timber", 119.5, F_Y, z, 90, "TrainingYard")
    put("Fence_Timber_4", 119.5, F_Y, -106, 90, "TrainingYard")
    for z in (-136, -128, -120):
        put("Fence_Timber", 80.5, F_Y, z, 90, "TrainingYard")
    # Decor: the lookout, the bands' trees and rocks, the outcrop and its falls
    put("Balustrade_Post", -23.5, F_Y, 143.7, 0, "Decor")
    x = -23.0
    for i, L in enumerate((8, 9, 8, 9, 8)):
        put("Balustrade_%d" % L, x + L / 2.0, F_Y, 143.7, 0, "Decor")
        x += L
        put("Balustrade_Post", x + 0.5, F_Y, 143.7, 0, "Decor")
        x += 1.0
    put("Telescope_Brass", 10, F_Y, 139, 0, "Decor")
    put("Bench_Wood", -8, F_Y, 140, 0, "Decor")
    put("Bench_Wood", 8, F_Y, 140, 0, "Decor")
    put("Flagpole_Pennant", -19, F_Y, 138.5, 0, "Decor")
    west = [(-142, -90), (-150, -70), (-140, -45), (-152, -20), (-143, 5), (-150, 30), (-141, 55), (-151, 80), (-144, 105)]
    east = [(141, -85), (151, -60), (139, -38), (152, -10), (142, 15), (150, 50), (140, 72), (152, 95), (143, 118)]
    kinds_w = ["Tree_Large_Green", "Tree_Far_Green", "Tree_Small_Green", "Tree_Far_Green", "Tree_Large_Green", "Tree_Far_Green", "Tree_Small_Green", "Tree_Far_Green", "Tree_Small_Green"]
    kinds_e = ["Tree_Small_Green", "Tree_Far_Green", "Tree_Large_Green", "Tree_Far_Green", "Tree_Small_Green", "Tree_Far_Green", "Tree_Small_Green", "Tree_Far_Green", "Tree_Small_Green"]
    for i, ((x, z), k) in enumerate(zip(west, kinds_w)):
        put(k, x, 201.0, z, 40 * i, "Decor")
    for i, ((x, z), k) in enumerate(zip(east, kinds_e)):
        put(k, x, 201.0, z, 55 * i + 20, "Decor")
    for i, (x, z) in enumerate(((-140, -60), (-155, 10), (-138, 70), (-152, 100), (140, -30), (152, 40), (138, 90), (150, 120))):
        put("Rock_Boulder" if i % 2 == 0 else "Rock_Medium", x, 201.0, z, 70 * i, "Decor")
    # Garden: its trees, a green bush on each flower bed, its benches (the paths and pond keep their greybox for now)
    for i, (x, z) in enumerate(((-146, -116), (-146, -132), (-138, -124), (-66, -118), (-66, -132), (-62, -125), (-150, -104), (-70, -140))):
        put("Tree_Large_Green" if i in (0, 4, 6) else "Tree_Small_Green", x, 201.0, z, 47 * i + 10, "Garden")
    for i, x in enumerate((-130, -118, -106, -80, -68, -60)):
        put("Bush_Green", x, 201.8, -102.5, 60 * i, "Garden")
    for x, z, yaw in ((-107, -113.5, 180), (-93, -113.5, 180), (-107, -134, 0), (-93, -134, 0)):
        put("Bench_Wood", x, F_Y, z, yaw, "Garden")
    put("Outcrop_Rock_NE", 140, 201.0, -123, 0, "Decor")
    put("Waterfall_Rim", 140, 201.0, -145, 180, "Decor")
    put("Waterfall_Rim", 160, 201.0, -123, 90, "Decor")
    # HubIsland: the underside, the rim all round, a few of the old hanging masses as stalactites
    put("Island_Underside", 0, 201.0, 0, 0, "HubIsland")
    for x in (-120, -60, 0, 60, 120):
        put("Cliff_Rim_60", x, 201.0, -145, 180, "HubIsland")
        put("Cliff_Rim_60", x, 201.0, 145, 0, "HubIsland")
    for z in (-105, -45, 15, 75):
        put("Cliff_Rim_60", -160, 201.0, z, 270, "HubIsland")
        put("Cliff_Rim_60", 160, 201.0, z, 90, "HubIsland")
    put("Cliff_Rim_30", -160, 201.0, 120, 270, "HubIsland")
    put("Cliff_Rim_30", 160, 201.0, 120, 90, "HubIsland")
    for x, z, yaw in ((160, 145, 0), (160, -145, 90), (-160, -145, 180), (-160, 145, 270)):
        put("Cliff_Rim_Corner", x, 201.0, z, yaw, "HubIsland")
    for k, x, y, z in (("Cliff_Hanging_A", -80, 180, 50), ("Cliff_Hanging_A", 90, 182, -40), ("Cliff_Hanging_B", 40, 160, 70), ("Cliff_Hanging_B", -30, 156, -60), ("Cliff_Hanging_C", -110, 187, -70), ("Cliff_Hanging_C", 112, 188, 80)):
        put(k, x, y, z, 37 * x % 360, "HubIsland")
    return R


# What each piece replaces in the greybox, by MapTown zone (world/70_town_*.luau). "invisible": keep the part as the
# collision (Transparency 1, CastShadow off), the art draws it; "remove": the art carries the part's box or it was never
# solid; "keep": stays as it is.
GREYBOX_MAP = {
    "Plaza": {
        "invisible": ["Paving.Paving_* (10 slabs)"],
        "remove": ["Fountain.FountainRim_North/South/West/East, FountainColumn (Fountain_Town carries their 5 boxes)", "Fountain.FountainWater, FountainBowl, FountainTop",
                   "Lamps.PostLight_1..12_Post/_Head (Lantern_Post_A carries a 1.2 x 6.8 post box; move each TownLight PointLight onto the Lantern_Post_A_Pane)",
                   "Trees.Tree_* (trunk boxes come with the trees)",
                   "Benches.Bench_* (Bench_Wood: set its filed collision box CanCollide false here, as the greybox benches were not solid; "
                   "solid, the benches at x +-36 cut the intended bot walks 2-7, 3-8, 4-9 and 5-10)", "Planters.Planter_* (Planter_Stone, not solid as before)"],
        "keep": ["ModeStatues.ModeStatue_* (kit)"],
    },
    "Walkways": {
        "invisible": ["Paving.Promenade_South, BackLane_West/East, Alley_* (6 slabs)", "RiverBeds.RiverBed_N/S/W/E (sand footsteps; under the water)"],
        "remove": ["Water.River_N/S/W/E (River_Water_262 x2, River_Water_206 x2; same flags: no collide, query or touch)",
                   "Kerbs.Kerb* (14; each Kerb_<length> carries the kerb's box)", "BridgeSouth.Bridge_S_Deck/_Parapet_W/_Parapet_E (Bridge_Stone_12 carries all three boxes)"],
        "keep": [],
    },
    "Spine": {
        "invisible": ["Promenade.Promenade_North", "BridgeHeads.BridgeHead_NW/NE"],
        "remove": ["BridgeNW.*, BridgeNE.* (two Bridge_Stone_12)"],
        "keep": [],
    },
    "SpawnPad": {
        "invisible": ["Terrace.Terrace_Core, Terrace_Top (the walls and Pave_Terrace draw them)", "*Stairs.*_Ramp (already invisible: the collision)"],
        "remove": ["Terrace.SpawnTile (Terrace_Medallion)", "GrandStairs/WestStairs/EastStairs.*_Step_1..12 (two stair pieces, not solid as before)",
                   "Balustrades.Balustrade_* (7; Balustrade_8/9 and the posts carry their boxes)"],
        "keep": ["the kept SpawnLocation"],
    },
    "ArenaPortal": {
        "invisible": [],
        "remove": ["Dais.Dais_Body/StepB/StepA (Portal_Dais carries the three boxes)", "Gate.Gate_Pillar_West/East (Portal_Pillar boxes)", "Gate.Gate_Lintel, Gate_Crown (Portal_Lintel)",
                   "Braziers.Brazier_West/East (Brazier_A, its Fire attachment for the flame)"],
        "keep": ["Gate.Word_PLAY (kit, on the lintel's frieze)", "the kept PortalFace and PromptAnchor"],
    },
    "LeaderboardRow": {
        "invisible": ["Hall.HallOfFame_Paving"],
        "remove": ["Hall.HallOfFame_BackWall (Hall_Wall_80 carries its box)", "Lamps.PostLight_1..4_* (Lantern_Post_A, move the TownLights)"],
        "keep": ["the kept boards, podiums and statue slots"],
    },
    "TrainingYard": {
        "invisible": ["Ground.YardPath (Pave_YardPath)"],
        "remove": ["Fence.Fence_* (5; Fence_Timber x 17 and Fence_Timber_4 carry their boxes)", "Arch.Arch_Post_North/South, Arch_Lintel (Arch_Yard_Gate)"],
        "keep": ["Ground.YardGround (dirt)", "Arch.Word_TRAINING at 0.7, moved onto the gate's board (row in moves)", "Targets.*, Hay.* (run 2 or a later dressing pass)"],
    },
    "Decor": {
        "invisible": ["Lookout.Lookout_Paving", "Outcrop.NE_Outcrop could stay invisible instead: Outcrop_Rock_NE carries the same box, so remove it"],
        "remove": ["Lookout.LookoutRail (Balustrade_8/9 and posts)", "Lookout.Telescope_Post/_Tube (Telescope_Brass)",
                   "Lookout.LookoutBench_* (Bench_Wood, its box CanCollide false: solid, the bench at x -8 grazes the bot walk 35-36)", "Lookout.Flag_Pole/_Cloth (Flagpole_Pennant)",
                   "Trees.TreeWest_*/TreeEast_* (18 trees)", "Rocks.Rock_* (Rock_Boulder / Rock_Medium, now solid)", "Outcrop.NE_Outcrop (Outcrop_Rock_NE carries the box)"],
        "keep": [],
    },
    "Garden": {
        "invisible": [],
        "remove": ["Trees.GardenTree_1..8 (Tree_Large_Green x3, Tree_Small_Green x5)", "Benches.GardenBench_* (Bench_Wood, its box CanCollide false as the greybox's)"],
        "keep": ["Paths.*, Pond.* (their art is a later pass)", "Beds.FlowerBed_* (a Bush_Green stands on each, its box 2.8 x 2 x 2.6 solid)"],
    },
    "HubIsland": {
        "invisible": [],
        "remove": ["Underside.Underside_1..5 (Island_Underside)"],
        "keep": ["the kept GrassTop and EdgeWalls"],
    },
}


# ─── Town kit run 2: the five rooms as placed ───────────────────────────────
# Rows as the outsides' (key, x, y, z, yaw, folder), written in the EAST frame and mirrored for a west building, plus
# per-row extras: name (the model's name where a check reads it: Chandelier_1..3), shadow (the one shadowed light),
# replaces (the greybox Interior part whose box the piece carries), boxes "off" (delete the placed model's Collision_*
# parts: benches, and the Library's back shelves whose greybox box stays the collision). Floor tiles and chandeliers go
# in Interior (they never fade); ceiling panels, the Vault's well and the tie beams in Ceiling.

CEIL_Y, HANG_Y = 221.5, 219.6  # the boards' underside; a chandelier's hook under a tie beam (ring at 217.2)


class RoomLay(Lay):
    def __init__(self, side=1):
        super().__init__(side)
        self.extra = []

    def put(self, key, x, y, z, yaw=0.0, folder="Interior", **kw):
        super().put(key, x, y, z, yaw, folder)
        self.extra.append(kw)

    def putw(self, key, x, y, z, yaw=0.0, folder="Interior", **kw):
        super().putw(key, x, y, z, yaw, folder)
        self.extra.append(kw)


ROOMS = {
    # floor tile, tie beams (z), chandeliers (z; the first is Chandelier_1, the shadowed one), the Vault's ceiling well
    "Library": dict(floor="Floor_Planks_8x16", beams=(-66, -55, -44), chand=(-66, -44)),
    "Shop": dict(floor="Floor_Planks_8x16", beams=(-66, -55, -44), chand=(-66, -44)),
    "Locker": dict(floor="Floor_Planks_8x16", beams=(66, 79, 92), chand=(66, 92)),
    "Vault": dict(floor="Floor_Slate_8x16", beams=(66, 92), chand=(66, 92), well=(85, 79)),
    "Classes": dict(floor="Floor_Planks_8x16", beams=(-4, 12, 28), chand=(-4, 12, 28)),
}


def room_shell(lay, name):
    """Floor tiles, ceiling panels, tie beams and chandeliers on the Forge's grid (x 65..97 by 16-stud rows)."""
    s, r = BUILDINGS[name], ROOMS[name]
    z0, z1 = s["z0"], s["z1"]
    n = int(round((z1 - z0) / 16.0))
    zc = (z0 + z1) / 2.0
    for i, x in enumerate((65, 73, 81, 89, 97)):
        for j in range(n):
            z = zc + 16.0 * (j - (n - 1) / 2.0)
            lay.put(r["floor"], x, F_Y, z, 180 if (i + j) % 2 else 0, "Interior")
            if r.get("well") and x in (81, 89) and abs(z - r["well"][1]) < 1e-6:
                continue
            lay.put("Ceiling_Panel_8x16", x, CEIL_Y, z, 0, "Ceiling")
    if r.get("well"):
        lay.put("Ceiling_Oculus_16", r["well"][0], CEIL_Y, r["well"][1], 0, "Ceiling")
    for z in r["beams"]:
        lay.put("Ceiling_Beam_40", 82, CEIL_Y, z, 0, "Ceiling")
    for i, z in enumerate(r["chand"]):
        lay.put("Chandelier_Iron", 82, HANG_Y, z, 0, "Interior", name="Chandelier_%d" % (i + 1), shadow=(i == 0), replaces="Chandelier_%d" % (i + 1))


def sconces(lay, spots):
    for x, z, yaw in spots:
        lay.put("Sconce_Candle", x, F_Y, z, yaw)


def room_layout(parts, name):
    """One room's pieces (RoomLay: rows + extras). Every number is the greybox's (world/70_town_*.luau) or keeps clear
    of its walks, anchors, probe stands and keeper zone (check_rooms in the report's scratch tools proves it)."""
    s = BUILDINGS[name]
    lay = RoomLay(s["side"])
    put, putw = lay.put, lay.putw
    room_shell(lay, name)
    if name == "Shop":
        put("Counter_Shop", 81.5, F_Y, -55, 270, replaces="Counter")
        put("Scales_Brass", 81.6, 205.5, -52.8, 270, replaces="Scales")  # off Maple's line from the door
        for z, k in ((-71.5, "A"), (-60.5, "B"), (-49.5, "A"), (-38.5, "B")):
            put("Shelf_Goods_11_" + k, 99.5, F_Y, z, 270, replaces="Shelves_Back")
        for i, z in enumerate((-70, -40)):
            put("Table_Trestle_5x3", 72, F_Y, z, 0, replaces="DisplayTable_%d" % (i + 1))
        put("Display_Goods_A", 72, 204.5, -70, 0)
        put("Display_Goods_B", 72, 204.5, -40, 180)
        put("Block_Crate", 67.5, F_Y, -75.5, 0, replaces="Crate_1")
        put("Block_Crate", 71.5, F_Y, -75.5, 0, replaces="Crate_2")
        put("Block_Crate", 67.5, 204.5, -75.5, 90)
        put("Sack_Grain", 75.6, F_Y, -75.6, 0, replaces="Sack_1")
        put("Sack_Grain", 77.5, F_Y, -75.3, 70)
        put("Barrel", 64.9, F_Y, -71.2, 0)
        put("Barrel_Cradle", 91.0, F_Y, -35.0, 180)
        put("Stool_Wood", 87.4, F_Y, -36.4, 0)
        put("Carpet_Gold", 69, F_Y, -55, 90)
        put("Painting_Ship", 75, 207.6, -77, 0)
        put("Painting_Hills", 75, 207.6, -33, 180)
        sconces(lay, ((63, -73, 90), (63, -37, 90), (91, -77, 0), (91, -33, 180)))
    elif name == "Vault":
        put("Plinth_Chest_Wood", 86, F_Y, 73, 270, replaces="Plinth_Wood")
        put("Plinth_Chest_Gem", 86, F_Y, 85, 270, replaces="Plinth_Gem")
        put("Vault_Door_Round", 101, 207.5, 79, 270, replaces="VaultDoor, VaultDoor_Hub")
        put("Gold_Pile", 98.2, F_Y, 59.8, 0, replaces="GoldPile_North")
        put("Gold_Pile", 98.2, F_Y, 98.2, 180, replaces="GoldPile_South")
        put("Strongbox_Iron", 91, F_Y, 58.2, 0)
        put("Strongbox_Iron", 91, F_Y, 99.8, 180)
        put("Banner_Gold", 101, 203.5, 71, 270)
        put("Banner_Gold", 101, 203.5, 87, 270)
        put("Painting_Portrait", 91, 208.4, 57, 0)
        put("Painting_Peaks", 91, 207.8, 101, 180)
        put("Carpet_Gold", 69, F_Y, 79, 90)
        sconces(lay, ((63, 61, 90), (63, 97, 90), (75, 57, 0), (75, 101, 180)))
        # The premium Vault (batch 20, architecture-vault section 1): the display chests on the plinths' tops (205.0),
        # fronts to the door; the spills on the plinths' front ledges; the well's light with its shaft, and the room's
        # effect anchors (plain Parts the world-builder makes from each row's part; kind "fx").
        for key, pos in VAULT_SHOWPIECES:
            put(key, *pos, 270)
        for row in vault_fx(parts):
            put(row["key"], *row["pos"], 0.0, kind="fx", part=row["part"], note=row["note"])
    elif name == "Locker":
        put("Counter_Tailor", 81.5, F_Y, 79, 270, replaces="Counter")
        put("Cloth_Stack", 81.6, 205.5, 84.5, 270)
        put("Cloth_Stack", 81.4, 205.5, 73.0, 250)
        for i, z in enumerate((70, 81, 92)):
            put("Wardrobe_8", 99, F_Y, z, 270, replaces="Wardrobe_%d" % (i + 1))
        put("Mirror_Wall", 91, 207.5, 57, 0, replaces="Mirror")
        put("Stool_Wood", 91, F_Y, 60.6, 0)
        put("Dress_Form_Blue", 89, F_Y, 96, 180, replaces="Mannequin_2")
        put("Dress_Form_Red", 95, F_Y, 96, 200, replaces="Mannequin_1")
        put("Dressing_Panel", 98, F_Y, 63, 0, replaces="DressingPanel")
        put("Rug_Woven_10", 71, F_Y, 79, 0, replaces="Rug")
        put("Fabric_Rack", 67, F_Y, 99.9, 180)
        put("Bench_Wood", 75, F_Y, 58.2, 0, boxes="off")
        put("Painting_Portrait", 75, 208.6, 57, 0)
        put("Painting_Hills", 75, 207.6, 101, 180)
        sconces(lay, ((63, 61, 90), (63, 97, 90), (98, 57, 0), (91, 101, 180)))
    elif name == "Library":
        put("Desk_Index", 81.5, F_Y, -55, 270, replaces="Desk")
        for i in range(7):
            put("Bookshelf_Tall", 100.1, F_Y, -55 + (i - 3) * 6.3, 270, boxes="off", replaces="Shelves_Back (kept as the collision)")
        # world frame: the north bookcase's window seat sits under the window at x -83 (local +4 on A, -4 on B turned)
        putw("Bookcase_Window_24_A", -87, F_Y, -76.25, 0, replaces="Shelves_North")
        putw("Bookcase_Window_24_B", -87, F_Y, -33.75, 180, replaces="Shelves_South")
        for i, z in enumerate((-66, -44)):
            put("Table_Trestle_5x3", 93, F_Y, z, 0, replaces="ReadingTable_%d" % (i + 1))
            put("Candle_Cluster", 93.2, 204.5, z + 0.35, 0, replaces="Candles_%d" % (i + 1))
            put("Book_Stack", 91.4, 204.5, z - 0.4, 20)
            put("Chair_Wood", 93, F_Y, z - 2.4, 0)
            put("Chair_Wood", 93, F_Y, z + 2.4, 180)
        put("Globe_Floor", 90, F_Y, -55, 0, replaces="Globe")
        put("Ladder_Library", 98.45, F_Y, -49.0, 270, replaces="Ladder")
        put("Ladder_Library", 93, F_Y, -74.7, 0)
        put("Lectern_Open", 69.5, F_Y, -71.0, 0)
        put("Book_Stack", 96.6, F_Y, -62.4, 40)
        put("Book_Stack", 70.6, F_Y, -73.9, 10)
        put("Carpet_Gold", 70, F_Y, -55, 90)
        put("Painting_Peaks", 63, 207.6, -73, 90)
        put("Painting_Portrait", 63, 208.0, -37, 90)
        sconces(lay, ((63, -73, 90), (63, -37, 90)))
    elif name == "Classes":
        put("Carpet_Runner_28", 77, F_Y, 12, 90, replaces="Carpet")
        put("Brazier_A", 70, F_Y, -12, 0, replaces="Brazier_North")
        put("Brazier_A", 70, F_Y, 36, 0, replaces="Brazier_South")
        for x in (74.5, 83.0, 91.5):
            put("Weapon_Rack", x, F_Y, -15.9, 0, replaces="WeaponWall_North")
            put("Weapon_Rack", x, F_Y, 39.9, 180, replaces="WeaponWall_South")
        put("Banner_Blue", 74.5, 205.0, -17, 0, replaces="Banner_North_1")
        put("Banner_Gold", 91.5, 205.0, -17, 0, replaces="Banner_North_2")
        put("Banner_Gold", 74.5, 205.0, 41, 180, replaces="Banner_South_1")
        put("Banner_Blue", 91.5, 205.0, 41, 180, replaces="Banner_South_2")
        put("Bench_Wood", 64.5, F_Y, -6, 90, boxes="off")
        put("Bench_Wood", 64.5, F_Y, 30, 90, boxes="off")
        put("Shield_Wall_Round", 101, 209.0, -14.5, 270)
        put("Shield_Wall_Heater", 101, 209.0, 38.5, 270)
        put("Painting_Ship", 63, 208.0, -13.5, 90)
        put("Painting_Peaks", 63, 208.0, 37.5, 90)
        sconces(lay, ((63, 2, 90), (63, 22, 90)))
    return lay


# The premium Vault's rows (architecture-vault section 1): the four batch-20 pieces at yaw 270 (fronts to the door, -X),
# and the room's fx Parts. The well's rect comes from Ceiling_Oculus_16 as room_shell places it, the piles' tops from
# Gold_Pile as the room places it, so the anchors follow the meshes if either is ever re-cut.
VAULT_SHOWPIECES = [("Chest_Vault_Wood", (86.0, 205.0, 73.0)), ("Chest_Vault_Gem", (86.0, 205.0, 85.0)),
                    ("Coin_Spill_Plinth", (83.6, 205.0, 71.4)), ("Gem_Spill_Plinth", (83.55, 205.0, 86.6))]
VAULT_OCULUS = (85.0, 221.5, 79.0)  # room_shell's Ceiling_Oculus_16 row (yaw 0)
VAULT_PILES = (("FxGlint_PileN", (98.2, 59.8)), ("FxGlint_PileS", (98.2, 98.2)))  # over the two Gold_Pile rows
WELL_LIGHT = {"pos_y": 212.0, "shaft_top": 221.3, "shaft_bottom": 201.6, "width1": 6.0}
FX_PART = {"className": "Part", "anchored": True, "transparency": 1, "canCollide": False, "canQuery": False, "canTouch": False, "castShadow": False}


def vault_well_rect(parts):
    """The Vault's ceiling well as placed, in world studs (x0, x1, z0, z1): the clear opening inside Ceiling_Oculus_16's
    lining boards (the only vertices 1.0 above the boards' underside). The x-side boards run WELD_GAP past the y-side
    boards (T64), so the y-side planes are the inner pair of the four y values."""
    m = parts["Ceiling_Oculus_16"][0]
    lin = [p for p in m.v if abs(p.z - 1.0) < 1e-6]
    xs = sorted({round(p.x, 4) for p in lin})
    ys = sorted({round(p.y, 4) for p in lin})
    x0, x1 = xs[0], xs[-1]
    y0, y1 = (ys[1], ys[-2]) if len(ys) == 4 else (ys[0], ys[-1])
    ox, _oy, oz = VAULT_OCULUS
    return (round(ox + x0, 3), round(ox + x1, 3), round(oz - y1, 3), round(oz - y0, 3))


def vault_fx(parts):
    """The Vault's four fx rows: Vault_Well_Light (PointLight Glow, ShaftTop and ShaftBottom, Beam WellShaft) centred on
    the well, FxAnchor_WellDust in its column, FxGlint_PileN and _PileS just under the gold piles' tops."""
    wx0, wx1, wz0, wz1 = vault_well_rect(parts)
    cx, cz = round((wx0 + wx1) / 2.0, 3), round((wz0 + wz1) / 2.0, 3)
    side = min(wx1 - wx0, wz1 - wz0)
    wl = WELL_LIGHT
    rows = [{
        "key": "Vault_Well_Light", "pos": [cx, wl["pos_y"], cz],
        "part": dict(FX_PART, size=[1, 1, 1],
                     light={"className": "PointLight", "name": "Glow", "range": 14, "brightness": 0.8, "color": "#FFF1D6", "shadows": False, "enabled": False},
                     attachments={"ShaftTop": [0, round(wl["shaft_top"] - wl["pos_y"], 3), 0], "ShaftBottom": [0, round(wl["shaft_bottom"] - wl["pos_y"], 3), 0]},
                     beam={"className": "Beam", "name": "WellShaft", "attachment0": "ShaftTop", "attachment1": "ShaftBottom", "faceCamera": True,
                           "segments": 1, "width0": round(side - 0.8, 2), "width1": wl["width1"], "texture": "VaultShaft (art/world/fx_vault_shaft.png)",
                           "textureMode": "Stretch", "color": "#FFF1D6", "lightEmission": 0.6, "lightInfluence": 0, "brightness": 1,
                           "transparency": [[0, 0.82], [0.7, 0.88], [1, 0.95]], "enabled": True},
                     wellRect=[wx0, wx1, wz0, wz1]),
        "note": "the well's light and shaft: Glow is a HubLighting row (LowEnd false, Wobble false); ShaftTop sits on the well's middle, 0.2 under "
                "the boards (221.5), so nothing new stands in the column above 221.5; WellShaft is never named Beam and has no runtime owner",
    }, {
        "key": "FxAnchor_WellDust", "pos": [cx, 211.9, cz], "part": dict(FX_PART, size=[4, 17, 4]),
        "note": "HubWorldFx Point anchor (WellDust row): a part anchor fills its box, the well's column from 203.4 to 220.4",
    }]
    pile = parts["Gold_Pile"][0]
    top = round(F_Y + max(p.z for p in pile.v), 3)
    for key, (x, z) in VAULT_PILES:
        rows.append({"key": key, "pos": [x, round(top - 0.3, 3), z], "part": dict(FX_PART, size=[2.4, 0.4, 2.4]),
                     "note": "HubWorldFx Point anchor (Glint row) under Gold_Pile's top (%.3f)" % top})
    return rows


# What each room's pieces replace in the greybox Building (world/70_town_*.luau), as GREYBOX_MAP does for the town.
ROOM_FLOOR = "Floor (stays the collision under the tiles, as the Forge's: Transparency 1, CastShadow false; its material keeps the footsteps)"
ROOM_CEILING = "Ceiling.CeilingSlab, CeilingBeam_1..4 (Ceiling_Panel_8x16 and Ceiling_Beam_40; not solid)"
ROOM_LIGHTS = ("Interior.Chandelier_n (the kit Chandelier_Iron rows carry the names Chandelier_n; the Glow on Chandelier_Iron_Pane replaces the "
               "greybox TownLight with the same Range 24, Brightness 1.4, #FFD9A0; Shadows only on Chandelier_1)")
ROOM_GREYBOX = {
    "Shop": {"invisible": [ROOM_FLOOR], "keep": ["Collision.*, InteriorVolume, the kept PromptAnchor and Maple's NpcSpot"],
             "remove": ["Interior.Counter (Counter_Shop carries its 18 x 4 x 3 box)", "Interior.Shelves_Back (the four Shelf_Goods_11 boxes tile it exactly)",
                        "Interior.Crate_1, Crate_2 (Block_Crate carries the 3 x 3 x 3 box)", "Interior.Sack_1 (Sack_Grain)", "Interior.Scales (Scales_Brass, no collision)",
                        "Interior.DisplayTable_1, DisplayTable_2 (Table_Trestle_5x3 carries the 5 x 3 x 3 box)", ROOM_LIGHTS, ROOM_CEILING]},
    "Vault": {"invisible": [ROOM_FLOOR.replace("Floor (", "Floor (Slate; ")], "keep": ["Collision.*, InteriorVolume, the kept PromptAnchor, CrateDisplay_Wood, CrateDisplay_Gem and Beam"],
              "remove": ["Interior.Plinth_Wood, Plinth_Gem (Plinth_Chest_Wood / _Gem carry the 6 x 3.5 x 6 boxes; tops at 205.0)", "Interior.VaultDoor, VaultDoor_Hub (Vault_Door_Round)",
                         "Interior.GoldPile_North, GoldPile_South (Gold_Pile, walk-through as before)",
                         "Interior.WindowPanel_North/South, WindowBar_North_1..3/South_1..3 (Wall_Ground_Window_8_Barred is finished inside: frame, sill and its bars)", ROOM_LIGHTS, ROOM_CEILING]},
    "Locker": {"invisible": [ROOM_FLOOR], "keep": ["Collision.*, InteriorVolume, the kept PromptAnchor and Juniper's NpcSpot"],
               "remove": ["Interior.Counter (Counter_Tailor carries its 18 x 4 x 3 box)", "Interior.Wardrobe_1..3 (Wardrobe_8 carries the 4 x 8 x 8 box)",
                          "Interior.Mirror (Mirror_Wall)", "Interior.Mannequin_1, Mannequin_2 (Dress_Form_Red / _Blue, not solid as before)",
                          "Interior.DressingPanel (Dressing_Panel carries the 4 x 6 x 2 box)", "Interior.Rug (Rug_Woven_10)", ROOM_LIGHTS, ROOM_CEILING]},
    "Library": {"invisible": [ROOM_FLOOR, "Interior.Shelves_Back: rename it Collision_ShelvesBack (Transparency 1, CanQuery false): it stays the collision under the seven "
                              "Bookshelf_Tall, whose own Collision_* parts are deleted (rows boxes 'off')"],
                "keep": ["Collision.*, InteriorVolume, the kept Index PromptAnchor"],
                "remove": ["Interior.Desk (Desk_Index carries its 10 x 4 x 3 box)", "Interior.Shelves_North, Shelves_South (Bookcase_Window_24_A / _B carry the 24 x 9 x 1.5 boxes)",
                           "Interior.ReadingTable_1, ReadingTable_2 (Table_Trestle_5x3)", "Interior.Candles_1, Candles_2 (Candle_Cluster)", "Interior.Globe (Globe_Floor)",
                           "Interior.Ladder (Ladder_Library)", ROOM_LIGHTS, ROOM_CEILING]},
    "Classes": {"invisible": [ROOM_FLOOR], "keep": ["ClassesHall.Bays (kept, untouched: nothing stands on x -100..-91 between z -12 and 36)", "Collision.*, InteriorVolume, the EntrancePromptAnchor"],
                "remove": ["Interior.Carpet (Carpet_Runner_28)", "Interior.Brazier_North, Brazier_South (Brazier_A; its 3.2 x 3.4 x 3.2 box is new, the greybox blocks were not solid)",
                           "Interior.Banner_North_1/2, Banner_South_1/2 (Banner_Blue / Banner_Gold)", "Interior.WeaponWall_North, WeaponWall_South (six Weapon_Rack, boxes against the walls)",
                           ROOM_LIGHTS, ROOM_CEILING]},
}


def glow_count(parts, rows, name="Glow"):
    """Glow lights as placed: one per mesh that carries a light (the filing chunk's PointLight named Glow). name="Spill":
    the showpieces' own lights, which HubShowpieces drives and HubLighting never binds."""
    return sum(1 for row in rows for m, owner in parts.values() if owner == row[0] and m.light and m.light.get("name", "Glow") == name)


WRITE_TOWN_PLACEMENTS_GLOW = {}  # zone -> Glow lights as placed, filled by write_town_placements
WRITE_TOWN_PLACEMENTS_SPILL = {}  # zone -> the showpieces' Spill lights (batch 20), not Glow
TOWN_GLOW_CAP = 120  # architecture-town section 8
ZONE_LIGHT_CAPS = {"CrateStage": 12}  # architecture-vault: the Vault's lights (Glow and Spill) raised from 8 to 12


def write_town_placements(parts):
    """art/world/<building>-placement.json for the five buildings (outside and, since run 2, the room) and
    art/world/town-placement.json for the town's outside, each with triangle and MeshPart totals; returns per-zone
    totals {zone: (parts, triangles)} and the files written."""
    zones = {}
    files = []
    WRITE_TOWN_PLACEMENTS_GLOW.clear()
    WRITE_TOWN_PLACEMENTS_SPILL.clear()
    for name, s in BUILDINGS.items():
        out_rows = building_layout(parts, name)
        room = room_layout(parts, name)
        rows = out_rows + room.rows
        counted, with_panes, meshes = placed_tris(parts, rows)
        r_c, r_w, r_m = placed_tris(parts, room.rows)
        by_folder = {}
        for row in rows:
            c, w, n = placed_tris(parts, [row])
            f = by_folder.setdefault(row[5], [0, 0])
            f[0] += w
            f[1] += n
        cap_parts, cap_tris = ZONE_CAPS[s["zone"]]
        o_c, o_w, o_m = placed_tris(parts, out_rows)
        glow_out, glow_room = glow_count(parts, out_rows), glow_count(parts, room.rows)
        fx_rows = [ex for ex in room.extra if ex.get("kind") == "fx"]
        glow_room += sum(1 for ex in fx_rows if ex["part"].get("light", {}).get("name") == "Glow")  # Vault_Well_Light
        spill_room = glow_count(parts, room.rows, "Spill")
        WRITE_TOWN_PLACEMENTS_GLOW[s["zone"]] = glow_out + glow_room
        WRITE_TOWN_PLACEMENTS_SPILL[s["zone"]] = spill_room
        lights = glow_out + glow_room + spill_room
        if lights > ZONE_LIGHT_CAPS.get(s["zone"], 10 ** 6):
            raise RuntimeError("%s over its light cap: %d of %d" % (name, lights, ZONE_LIGHT_CAPS[s["zone"]]))
        room_rows = []
        for (k, x, y, z, yaw, f), extra in zip(room.rows, room.extra):
            row = {"key": k, "pos": [x, y, z], "yaw": yaw, "folder": f, "interior": True}
            row.update({kk: vv for kk, vv in extra.items() if vv not in (None, False)})
            room_rows.append(row)
        data = {
            "note": (
                "The %s (%s): outside (walls, upper storey%s, roof, %s sign and dressing; town kit run 1) and room (rows marked interior; run 2), "
                "from the town kit at the greybox's coordinates (architecture-town.md section 2; world/70_town_%s.luau). Roblox world studs; place "
                "each piece with model:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)) from ServerStorage.WorldKit.<key>. folder: "
                "the Building model's folder InteriorFade reads (Walls, Upper, Ceiling, Interior), or Facade outside it. Interior rows: name = the "
                "placed model's name (Chandelier_n: C43 reads the prefix), shadow = the one Glow that casts shadows, replaces = the greybox Interior "
                "part whose box the piece carries, boxes 'off' = delete the placed model's Collision_* parts. greyboxRoom lists what goes, what turns "
                "invisible and what stays. The Collision boxes, InteriorVolume, kept parts, PromptAnchor and NpcSpot stay." % (
                    name, s["zone"], " and attic" if name == "Classes" else "", "towers, " if name in ("Library", "Vault", "Classes") else "",
                    {"Library": "library", "Shop": "shop", "Locker": "locker", "Vault": "vault", "Classes": "classes"}[name])
            ),
            "zone": s["zone"], "trianglesCounted": counted, "trianglesWithPanes": with_panes, "meshParts": meshes,
            "zoneCap": {"parts": cap_parts, "triangles": cap_tris}, "left": {"parts": cap_parts - meshes, "triangles": cap_tris - with_panes},
            "outside": {"trianglesWithPanes": o_w, "meshParts": o_m, "glow": glow_out},
            "room": {"trianglesCounted": r_c, "trianglesWithPanes": r_w, "meshParts": r_m, "glow": glow_room,
                     "capLeftByRun1": {"parts": cap_parts - o_m, "triangles": cap_tris - o_w}},
            "glow": glow_out + glow_room,
            "byFolder": {k: {"triangles": v[0], "meshParts": v[1]} for k, v in sorted(by_folder.items())},
            "greyboxRoom": ROOM_GREYBOX[name],
            "rows": [{"key": k, "pos": [x, y, z], "yaw": yaw, "folder": f} for k, x, y, z, yaw, f in out_rows] + room_rows,
        }
        if spill_room or fx_rows:  # the premium Vault (batch 20) only, so the other buildings' tables stay as they were
            boxes = sum(len(m.boxes) for row in room.rows for m, owner in parts.values() if owner == row[0] and PIECES[owner]["batch"] >= KIT4_SINCE)
            data["room"].update({"spill": spill_room, "fxParts": len(fx_rows), "showpieceBoxes": boxes})
            data.update({"lights": lights, "lightCap": ZONE_LIGHT_CAPS[s["zone"]],
                         "partsWithBoxesAndFx": meshes + boxes + len(fx_rows),
                         "showpieces": "rows kind fx are plain Parts the world-builder makes from their part (size, properties, the light, "
                                       "attachments and the Beam); Chest_Vault_* carry Collision_Body (showpieceBoxes); Spill lights are "
                                       "HubShowpieces' and not Glow (lights = glow + spill, capped at lightCap)"})
        path = os.path.join(OUT, "%s-placement.json" % name.lower())
        with open(path, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(data, fh, indent=1)
        files.append(path)
        zones[s["zone"]] = (meshes, with_panes)
        if with_panes > cap_tris or meshes > cap_parts:
            raise RuntimeError("%s over its zone cap: %d parts, %d triangles" % (name, meshes, with_panes))
        if r_w > cap_tris - o_w or r_m > cap_parts - o_m:
            raise RuntimeError("%s's room over what run 1 left: %d parts, %d triangles" % (name, r_m, r_w))
    fc, fw, fm = placed_tris(parts, forge_layout(parts))
    zones["UpgradesStall"] = (fm, fw)
    WRITE_TOWN_PLACEMENTS_GLOW["UpgradesStall"] = glow_count(parts, forge_layout(parts))
    trows = town_layout(parts)
    for row in trows:
        WRITE_TOWN_PLACEMENTS_GLOW[row[5]] = WRITE_TOWN_PLACEMENTS_GLOW.get(row[5], 0) + glow_count(parts, [row])
    by_zone = {}
    for row in trows:
        c, w, n = placed_tris(parts, [row])
        z = by_zone.setdefault(row[5], [0, 0])
        z[0] += n
        z[1] += w
    kept = {}
    for zone, keys in KEPT_KIT.items():
        kept[zone] = [sum(m.tris for m, owner in parts.values() if owner == k) for k in keys]
    word_tr = parts["Word_TRAINING"][0]
    ys_, zs_ = [p.y for p in word_tr.v], [p.z for p in word_tr.v]
    moves = [{"key": "Word_TRAINING", "zone": "TrainingYard", "scale": 0.7, "pos": [round(79.7 - 0.7 * max(ys_), 3), round(201.5 + 10.65 - 0.7 * (min(zs_) + max(zs_)) / 2.0, 3), -111.0], "yaw": 270.0,
              "note": "the kept kit word at 0.7 (Model:ScaleTo), its back on Arch_Yard_Gate's board face (x 79.7)"}]
    out_z = {}
    for zone, (n, w) in sorted(by_zone.items()):
        cp, ct = ZONE_CAPS[zone]
        kt = sum(kept.get(zone, []))
        out_z[zone] = {"meshParts": n, "triangles": w, "keptKitTriangles": kt, "cap": {"parts": cp, "triangles": ct}, "greybox": GREYBOX_MAP.get(zone, {})}
        zones[zone] = (n, w + kt)
        if w + kt > ct or n > cp:
            raise RuntimeError("%s over its cap: %d parts, %d triangles (+%d kept kit)" % (zone, n, w, kt))
    data = {
        "note": (
            "The town's outside from the town kit at the greybox's coordinates (architecture-town.md section 1; world/70_town_*.luau), by MapTown "
            "zone. Roblox world studs; place each piece with model:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)) from "
            "ServerStorage.WorldKit.<key> into ServerStorage.MapTown.<zone>. Each zone's greybox lists what the art replaces: 'invisible' parts stay "
            "as the collision (Transparency 1, CastShadow false), 'remove' parts go (the art carries their boxes where they were solid), 'keep' parts "
            "stay as they are. moves: kept kit pieces the art asks to move."
        ),
        "zones": out_z, "moves": moves,
        "rows": [{"key": k, "pos": [x, y, z], "yaw": yaw, "zone": zn} for k, x, y, z, yaw, zn in trows],
    }
    path = os.path.join(OUT, "town-placement.json")
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(data, fh, indent=1)
    files.append(path)
    return zones, files


def town_render_scene(scene, objects, parts, draft):
    """The whole town's outside for the run-1 stills: the six buildings (the Forge as placed), the town's pieces, the
    kept kit statues and PLAY on the lintel, grass, the yard's dirt and a sand bed under the water."""
    grass = still_material("Grass", colour=GRASS)
    rb_rect(scene, "Grass", -160.0, 160.0, -145.0, 145.0, 201.0, grass)  # the island's GrassTop: the sky beyond its rim
    sand = still_material("RiverBed", colour="#6B6F5A")
    for x0, x1, z0, z1 in ((-131, 131, -100, -88), (-131, 131, 118, 130), (-131, -119, -88, 118), (119, 131, -88, 118)):
        rb_rect(scene, "Bed", x0, x1, z0, z1, 201.1, sand)
    yard = still_material("YardGround", colour="#8A5A3B")
    rb_rect(scene, "Yard", 80, 120, -140, -104, 201.5, yard)
    place_layout(scene, objects, parts, forge_layout(parts), "f")
    kept_coals(scene)
    for i, name in enumerate(BUILDINGS):
        place_layout(scene, objects, parts, building_layout(parts, name), "b%d" % i)
    place_layout(scene, objects, parts, town_layout(parts), "t")
    for k, x, z, yaw in (("ModeStatue_BedWars", -28, 30, 90), ("ModeStatue_SkyWars", 28, 30, 270), ("ModeStatue_Duels", -28, 4, 90), ("ModeStatue_TNTRun", 28, 4, 270), ("ModeStatue_Spleef", -28, -22, 90), ("ModeStatue_MurderMystery", 28, -22, 270)):
        place_piece(scene, objects, parts, k, x, -z, yaw, z=201.45, tag=".k" + k[-4:])
    place_piece(scene, objects, parts, "Word_PLAY", 0.0, 71.8, 0.0, z=231.0 - 3.2, tag=".play")
    shadow_first_chandelier(scene, "f")


def town_still(scene, path, cam_pos, cam_aim, draft):
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.34, 0.37, 0.43), (0.17, 0.16, 0.14))
    set_fog_params("#C9DDF0", 90.0, 900.0)
    return gate_s_render(scene, path, cam_pos, cam_aim, draft)


def town_plaza(scene, objects, parts):
    """town-kit-1: the plaza from the spawn terrace, where the camera sits behind a player just spawned: the medallion,
    the balustrades and the grand stairs in front, the fountain, the statues and lamps down the lane, the portal and
    PLAY at the end, both rows of buildings with their words, the north bridges and the trees beyond."""
    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    town_render_scene(scene, objects, parts, draft)
    character_at(scene, 0.0, 76.0, 0.0, -1.0, y=207.6)
    character_at(scene, -6.0, 20.0, 0.4, -1.0)
    character_at(scene, 9.0, -30.0, -0.6, 1.0)
    return town_still(scene, os.path.join(OUT, "town-kit-1-plaza.png"), rb_v(0.0, 220.0, 91.0), rb_v(0.0, 206.0, -36.0), draft)


def town_classes(scene, objects, parts):
    """town-kit-2: the Classes hall from the lane: the 64-long front with its attic, the gate tower jettied over the
    door with the CLASSES board, the belfry and spire, the Library's turret to the left, the Locker to the right."""
    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    town_render_scene(scene, objects, parts, draft)
    character_at(scene, -8.0, 22.0, -1.0, -0.3)
    character_at(scene, -50.0, 12.0, -1.0, 0.0)
    return town_still(scene, os.path.join(OUT, "town-kit-2-classes.png"), rb_v(8.0, 211.0, 46.0), rb_v(-62.0, 235.0, 6.0), draft)


# Town kit run 2: one still per room, from where the hub camera sits when you have just walked in: the character a few
# steps inside the door looking in, the camera behind it inside the room, at most 12 studs from its head (MatchCamera's
# IndoorMaxZoom). Daylight comes through the door and the windows; the room's own Glow lights burn (Chandelier_1 casts
# shadows). The building's upper storey and roof are left out, as InteriorFade fades them while you are inside.
ROOM_SHOTS = {
    # name: (file, character (x, z, face x, face z), camera (x, y, z), aim (x, y, z)), Roblox world studs
    "Shop": ("town-room-1-shop.png", (73.0, -52.6, 1.0, -0.12), (63.8, 211.0, -57.6), (92.0, 206.0, -55.5)),
    "Vault": ("town-room-2-vault.png", (73.0, 81.6, 1.0, -0.1), (63.8, 211.0, 76.4), (95.0, 207.5, 79.0)),
    "Locker": ("town-room-3-locker.png", (-73.0, 81.6, -1.0, -0.1), (-63.8, 211.0, 76.4), (-92.0, 206.0, 78.5)),
    "Classes": ("town-room-4-classes.png", (-73.0, 14.6, -1.0, -0.1), (-63.8, 211.5, 9.4), (-95.0, 206.5, 13.0)),
    "Library": ("town-room-5-library.png", (-73.0, -52.6, -1.0, -0.1), (-63.8, 211.0, -57.6), (-92.0, 206.0, -56.0)),
}
BAY_COLOURS = ["#C9462C", "#E8B13A", "#7D7D86", "#5AB0F0", "#D8D8D8", "#5E7A2E", "#F2F2F2", "#5E5E66"]  # world/11_buildings.luau


def standin(scene, name, x0, x1, y0, y1, z0, z1, colour):
    """A render-only stand-in box for a kept part the kit does not model (bays, chests), in Roblox world studs."""
    import bmesh

    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(x1 - x0, z1 - z0, y1 - y0), verts=bm.verts)
    bmesh.ops.translate(bm, vec=((x0 + x1) / 2.0, -(z0 + z1) / 2.0, (y0 + y1) / 2.0), verts=bm.verts)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(still_material("Standin" + colour, colour=colour))
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def room_standins(scene, name):
    """The kept things the rooms show in play but the kit does not model: the keepers (the default character, as at
    Gate S), the Vault's two chest displays on their plinths, the Classes hall's eight bays (backdrop, mat, pedestal,
    plate in their colours, no class mannequins)."""
    if name == "Shop":
        character_at(scene, 86.0, -55.0, -1.0, 0.0, y=201.6)
    elif name == "Locker":
        character_at(scene, -86.0, 79.0, 1.0, 0.0, y=201.6)
    elif name == "Vault" and "Chest_Vault_Wood" in PIECES:
        pass  # the premium Vault: the kept chest displays are hidden in play (Layout.Hides) and the room rows place the new chests
    elif name == "Vault":
        for z, body, lid in ((73.0, "#8B5A2B", "#6B4423"), (85.0, "#6A3FA0", "#D9A22E")):
            standin(scene, "ChestBody", 84.0, 88.0, 205.0, 208.2, z - 2.4, z + 2.4, body)
            standin(scene, "ChestLid", 83.8, 88.2, 208.2, 209.5, z - 2.6, z + 2.6, lid)
            standin(scene, "ChestBand", 83.7, 88.3, 206.8, 207.2, z - 2.5, z + 2.5, "#3A3A42")
    elif name == "Classes":
        for i, z in enumerate((-9, -3, 3, 9, 15, 21, 27, 33)):
            c = BAY_COLOURS[i]
            standin(scene, "Backdrop", -100.0, -99.0, 202.0, 211.0, z - 2.2, z + 2.2, c)
            standin(scene, "FloorMat", -98.5, -91.5, 201.5, 201.6, z - 2.5, z + 2.5, c)
            standin(scene, "Pedestal", -98.0, -94.0, 201.5, 203.5, z - 2.0, z + 2.0, "#8F8A80")
            standin(scene, "Plate", -94.15, -93.65, 201.75, 203.25, z - 2.0, z + 2.0, "#2A2A33")


def room_render_scene(scene, objects, parts, name):
    """The town as town_render_scene places it, minus this building's Upper rows, plus this room (tag 'r') with its
    Chandelier_1 casting shadows, and the kept things' stand-ins."""
    grass = still_material("Grass", colour=GRASS)
    rb_rect(scene, "Grass", -160.0, 160.0, -145.0, 145.0, 201.0, grass)
    sand = still_material("RiverBed", colour="#6B6F5A")
    for x0, x1, z0, z1 in ((-131, 131, -100, -88), (-131, 131, 118, 130), (-131, -119, -88, 118), (119, 131, -88, 118)):
        rb_rect(scene, "Bed", x0, x1, z0, z1, 201.1, sand)
    place_layout(scene, objects, parts, forge_layout(parts), "f")
    kept_coals(scene)
    for i, b in enumerate(BUILDINGS):
        rows = building_layout(parts, b)
        if b == name:
            rows = [r for r in rows if r[5] != "Upper"]
        place_layout(scene, objects, parts, rows, "b%d" % i)
    place_layout(scene, objects, parts, town_layout(parts), "t")
    for k, x, z, yaw in (("ModeStatue_BedWars", -28, 30, 90), ("ModeStatue_SkyWars", 28, 30, 270), ("ModeStatue_Duels", -28, 4, 90), ("ModeStatue_TNTRun", 28, 4, 270), ("ModeStatue_Spleef", -28, -22, 90), ("ModeStatue_MurderMystery", 28, -22, 270)):
        place_piece(scene, objects, parts, k, x, -z, yaw, z=201.45, tag=".k" + k[-4:])
    place_piece(scene, objects, parts, "Word_PLAY", 0.0, 71.8, 0.0, z=231.0 - 3.2, tag=".play")
    shadow_first_chandelier(scene, "f")
    room = room_layout(parts, name)
    place_layout(scene, objects, parts, room.rows, "r")
    for i, ex in enumerate(room.extra):
        if ex.get("shadow"):
            light = bpy.data.objects.get("Glow_Chandelier_Iron_Pane.r%d" % i)
            if light is None:
                raise RuntimeError("no Glow light for %s's Chandelier_1" % name)
            light.data.use_shadow = True
    room_standins(scene, name)


def room_still(scene, objects, parts, name, cam=None, aim_at=None, path=None, draft=None):
    if draft is None:
        draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    fname, ch, cam0, aim0 = ROOM_SHOTS[name]
    room_render_scene(scene, objects, parts, name)
    character_at(scene, ch[0], ch[1], ch[2], ch[3])
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.18, 0.19, 0.21), (0.1, 0.09, 0.08))  # Ambient #7C808A, a room (as gate-s-2)
    set_fog_params("#C9DDF0", 200.0, 0.0)
    return gate_s_render(scene, path or os.path.join(OUT, fname), rb_v(*(cam or cam0)), rb_v(*(aim_at or aim0)), draft)


# T64: the re-cut ceiling as Roblox will shade it. The Vault is the one room with all three pieces (13 panels, the well,
# two tie beams); the camera stands where the room camera sits (11 studs under the boards, in the room's south-west
# quarter) and looks up past the north beam's west corbel, along the panels' joists, to the well.
FIX_SHOT = ("town-fix-ceiling.png", (70.0, 210.5, 82.0), (77.0, 220.5, 67.0))  # file, camera, aim (Roblox world studs)


def plastic_material(name, image):
    """The atlas on a smooth plastic (a soft highlight and a dim reflection of the ambient, roughly SmoothPlastic), under
    fog: the weld still's material, so rounded normals show the sheen Studio showed. Backfaces culled."""
    mat = bpy.data.materials.new(name)
    if mat.node_tree is None:
        mat.use_nodes = True
    mat.use_backface_culling = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    s = nt.nodes.new("ShaderNodeBsdfPrincipled")
    s.inputs["Roughness"].default_value = 0.42
    s.inputs["Specular IOR Level"].default_value = 0.5
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], s.inputs["Base Color"])
    fog_shader(nt, s.outputs[0], out)
    return mat


def weld_objects(parts, images, neon_mats):
    """Every mesh again with weld_normals (what Roblox shades) on plastic_material, for the T64 still."""
    mats = {sheet: plastic_material("WeldAtlas%d" % sheet, img) for sheet, img in images.items()}
    out = {}
    for key, (m, _owner) in parts.items():
        ob, _n = to_blender(m, neon_mats[m.neon_colour] if m.neon else mats[m.atlas], weld=True)
        out[key] = ob
    return out


def fix_ceiling_still(scene, parts, images, neon_mats, cam=None, aim_at=None, path=None, draft=None):
    """town-fix-ceiling (T64): the Vault's ceiling from below at room-camera distance, the chandeliers lit, every mesh
    with the normals Roblox gives it after the weld (weld_normals), on a plastic with a highlight."""
    if draft is None:
        draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    fname, cam0, aim0 = FIX_SHOT
    room_render_scene(scene, weld_objects(parts, images, neon_mats), parts, "Vault")
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.18, 0.19, 0.21), (0.1, 0.09, 0.08))  # Ambient #7C808A, a room (as the room stills)
    set_fog_params("#C9DDF0", 200.0, 0.0)
    return gate_s_render(scene, path or os.path.join(OUT, fname), rb_v(*(cam or cam0)), rb_v(*(aim_at or aim0)), draft)


# T66: the re-cut pieces as Roblox will shade them, four 800 x 450 panels in one 1600 x 900 still: the Library's front
# (Sign_Board_21 and Door_Hood_12) and the Forge's (Sign_Board_Carved and UPGRADES, the board approved at Gate S) from
# the plaza at a player's camera height, the north river's kerbs from its bank, and the Vault's door from inside the
# room. Every mesh in every panel is weld-shaded on the plastic.
FLAT_FILE = "town-fix-flat.png"
FLAT_SHOTS = [  # (panel, room or None, camera, aim), Roblox world studs; top left, top right, bottom left, bottom right
    ("library", None, (-46.0, 210.0, -56.5), (-60.0, 218.0, -55.0)),
    ("forge", None, (43.0, 211.0, 5.0), (60.0, 222.0, 12.0)),
    ("kerb", None, (4.0, 205.5, -82.0), (-14.0, 201.6, -89.0)),
    ("vault", "Vault", (89.0, 209.0, 77.0), (101.0, 207.5, 79.0)),
]


def fix_flat_panel(scene, parts, weld, room, cam, aim_at, path, w, h, samples):
    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    if room:
        room_render_scene(scene, weld, parts, room)
        add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
        make_day_world(scene, (0.18, 0.19, 0.21), (0.1, 0.09, 0.08))  # Ambient #7C808A, a room (as the room stills)
        set_fog_params("#C9DDF0", 200.0, 0.0)
    else:
        town_render_scene(scene, weld, parts, True)
        add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
        make_day_world(scene, (0.34, 0.37, 0.43), (0.17, 0.16, 0.14))  # OutdoorAmbient (as the town stills)
        set_fog_params("#C9DDF0", 90.0, 900.0)
    c = add_camera(scene)
    render_settings(scene, w, h, samples=samples)
    add_bloom(scene)
    aim(c, rb_v(*cam), rb_v(*aim_at))
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return path


def fix_flat_still(scene, parts, images, neon_mats, path=None, draft=None, shots=None):
    """town-fix-flat (T66): FLAT_SHOTS, every mesh with weld_normals on plastic_material, composed 2 x 2."""
    import tempfile

    if draft is None:
        draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    w, h = (400, 225) if draft else (800, 450)
    weld = weld_objects(parts, images, neon_mats)
    shots = shots or FLAT_SHOTS
    sheet = np.ones((2 * h, 2 * w, 4), dtype=np.float32)
    tmp = os.path.join(tempfile.gettempdir(), "_vw_fix_flat_panel.png")
    for n, (_name, room, cam, aim_at) in enumerate(shots):
        fix_flat_panel(scene, parts, weld, room, cam, aim_at, tmp, w, h, 16 if draft else 64)
        img = bpy.data.images.load(tmp, check_existing=False)
        px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
        bpy.data.images.remove(img)
        r, col = n // 2, n % 2
        sheet[(1 - r) * h : (2 - r) * h, col * w : (col + 1) * w] = px
    if os.path.exists(tmp):
        os.remove(tmp)
    sheet[h - 1 : h + 1, :, :3] = 1.0  # a 2-pixel white rule between the panels
    sheet[:, w - 1 : w + 1, :3] = 1.0
    out = path or os.path.join(OUT, FLAT_FILE)
    im = bpy.data.images.new("FixFlat", 2 * w, 2 * h, alpha=True, float_buffer=False)
    im.pixels.foreach_set(sheet.reshape(-1))
    im.filepath_raw = out
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)
    return out


# ─── The premium Vault: Gate V's stills, the motion strip and the shaft texture ─────────────────────────────────
# Every mesh is weld-shaded (weld_normals, as T64 and T66), on the plastic stand-in for SmoothPlastic. The chests' lids,
# the Crest, the panes and the Spill lights are posed by the same chain the code will run: 49's filing (stored parts,
# Hinge attachment, the half-turn pivot), PivotTo at the row, then HubShowpieces' Lid write, Hinge * CFrame.Angles(rad(a),
# 0, 0) * Hinge:Inverse() * restLid, with the motion keyed to the Config rows (architecture-vault section 3).

SHAFT_PATH = os.path.join(OUT, "fx_vault_shaft.png")
VAULT_FILES = {"room": "vault-chests-1-room.png", "close": "vault-chests-2-closeup.png", "pair": "vault-chests-3-side-by-side.png",
               "strip": "strip-vault-chests.png"}
CUTSCENE_FBX = os.path.join(ART, "models", "batch-1.fbx")
# Meta.Hub.World.Showpieces (architecture-vault section 3 and Config): per model, then the shared rows.
SHOW = {
    "Chest_Vault_Wood": {"breath": 3.0, "period": 3.2, "phase": 0.0, "near": 8.0, "delay": 0.0, "light_max": 0.9, "colour": "#FFC66B", "puff": 10, "puff_colour": "#FFD27A"},
    "Chest_Vault_Gem": {"breath": 3.5, "period": 3.8, "phase": 1.3, "near": 9.0, "delay": 0.08, "light_max": 1.0, "colour": "#C98BFF", "puff": 12, "puff_colour": "#E59BFF",
                        "crest": (10.0, 0.06, 2.4)},
}
SHOW_ALL = {"near_in": 0.35, "near_out": 0.6, "peak": 15.0, "peak_s": 0.12, "dip": 6.0, "dip_s": 0.2, "settle_s": 0.23, "full_at": 15.0,
            "pane": (0.75, 0.1), "light_min": 0.1}


def _quad_out(x):
    x = min(max(x, 0.0), 1.0)
    return 1.0 - (1.0 - x) ** 2


def _quad_in(x):
    x = min(max(x, 0.0), 1.0)
    return x * x


def _sine_inout(x):
    x = min(max(x, 0.0), 1.0)
    return -(math.cos(math.pi * x) - 1.0) / 2.0


def show_breath(key, t):
    r = SHOW[key]
    return r["breath"] * (0.5 - 0.5 * math.cos(math.tau * (t + r["phase"]) / r["period"]))


def show_angle(key, t, near_at=None, answer_at=None):
    """A lid's angle in degrees at clock t (seconds): breath round a base; the base eases to NearDegrees when the prompt
    shows at near_at (Quad Out, NearInSeconds); a press at answer_at knocks it (current -> Peak in PeakSeconds Quad Out,
    -> Dip in DipSeconds Quad In, -> base plus breath in SettleSeconds Sine InOut), the Gem DelaySeconds later."""
    r, a = SHOW[key], SHOW_ALL
    base = r["near"] * _quad_out((t - near_at) / a["near_in"]) if near_at is not None and t >= near_at else 0.0
    rest = base + show_breath(key, t)
    if answer_at is None:
        return rest
    t0 = answer_at + r["delay"]
    if t < t0:
        return rest
    tt = t - t0
    a0 = show_angle(key, t0, near_at)
    if tt <= a["peak_s"]:
        return a0 + (a["peak"] - a0) * _quad_out(tt / a["peak_s"])
    tt -= a["peak_s"]
    if tt <= a["dip_s"]:
        return a["peak"] + (a["dip"] - a["peak"]) * _quad_in(tt / a["dip_s"])
    tt -= a["dip_s"]
    return a["dip"] + (rest - a["dip"]) * _sine_inout(tt / a["settle_s"])


def show_spill(key, angle):
    """(pane Transparency, Spill Brightness) at a lid angle: k = clamp(angle / FullAtDegrees, 0, 1)."""
    a = SHOW_ALL
    k = min(max(angle / a["full_at"], 0.0), 1.0)
    return a["pane"][0] + (a["pane"][1] - a["pane"][0]) * k, a["light_min"] + (SHOW[key]["light_max"] - a["light_min"]) * k


def _T4(v):
    M = np.eye(4)
    M[:3, 3] = v
    return M


def _Rx4(a):
    c, s = math.cos(a), math.sin(a)
    M = np.eye(4)
    M[1, 1], M[1, 2], M[2, 1], M[2, 2] = c, -s, s, c
    return M


def _Ry4(a):
    c, s = math.cos(a), math.sin(a)
    M = np.eye(4)
    M[0, 0], M[0, 2], M[2, 0], M[2, 2] = c, s, -s, c
    return M


_C = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]], dtype=float)  # Blender (export pose) -> Roblox stored axes
_CI = np.linalg.inv(_C)


def chain_pose(parts, key, pos, yaw, angle=0.0, crest_yaw=0.0, bob=0.0):
    """Each mesh of a filed piece at a placement row and a lid angle, as Roblox will have it: a 4x4 from the stored frame
    to Roblox world per mesh key, and the Hinge's world CFrame. The chain: 49 files a mesh at CFrame.new(centre) *
    Angles(0, pi, 0) and Hinge at Body.CFrame:ToObjectSpace(CFrame.new(point)); the model pivot is the half turn at the
    origin; PivotTo(CFrame.new(pos) * Angles(0, rad(yaw), 0)) moves every part rigidly; HubShowpieces writes Lid =
    Hinge * Angles(rad(a), 0, 0) * Hinge:Inverse() * restLid and Crest = Lid * restLid:ToObjectSpace(restCrest) *
    CFrame.new(0, bob, 0) * Angles(0, yaw, 0)."""
    meshes = {m.key: m for m, owner in parts.values() if owner == key}
    stored = {k: _T4(roblox_box(m)[1]) @ _Ry4(math.pi) for k, m in meshes.items()}
    move = _T4(pos) @ _Ry4(math.radians(yaw)) @ np.linalg.inv(_Ry4(math.pi))
    world = {k: move @ cf for k, cf in stored.items()}
    body = next(k for k, m in meshes.items() if m.part == "Body") if any(m.part == "Body" for m in meshes.values()) else None
    hinge = None
    if body is not None and "Hinge" in meshes[body].points:
        a_local = np.linalg.inv(stored[body]) @ _T4(rb_pos(meshes[body].points["Hinge"]))
        hinge = world[body] @ a_local
        lid = next((k for k, m in meshes.items() if m.part == "Lid"), None)
        crest = next((k for k, m in meshes.items() if m.part == "Crest"), None)
        rest_lid = world[lid]
        world[lid] = hinge @ _Rx4(math.radians(angle)) @ np.linalg.inv(hinge) @ rest_lid
        if crest is not None:
            world[crest] = world[lid] @ (np.linalg.inv(rest_lid) @ world[crest]) @ _T4((0.0, bob, 0.0)) @ _Ry4(math.radians(crest_yaw))
    return {k: world[k] @ np.linalg.inv(stored[k]) for k in meshes}, hinge


def blender_matrix(S):
    """A Roblox world-from-stored 4x4 as a Blender matrix_world for an export-pose object."""
    return Matrix((_CI @ S @ _C).tolist())


def hinge_proof(parts):
    """The Hinge sign, proved on the chain: the lid's front edge (its lowest front point) rises at a = +15."""
    out = {}
    for key, (pos, yaw) in (("Chest_Vault_Wood", ((86.0, 205.0, 73.0), 270.0)), ("Chest_Vault_Gem", ((86.0, 205.0, 85.0), 270.0))):
        lid = next(m for m, owner in parts.values() if owner == key and m.part == "Lid")
        ymin = min(p.y for p in lid.v)
        front = [p for p in lid.v if p.y < ymin + 0.08]
        edge = min(front, key=lambda p: p.z)
        sp = np.array(list(rb_pos(edge)) + [1.0])
        S0, _ = chain_pose(parts, key, pos, yaw, 0.0)
        S1, h = chain_pose(parts, key, pos, yaw, 15.0)
        lk = lid.key
        y0, y1 = (S0[lk] @ sp)[1], (S1[lk] @ sp)[1]
        out[key] = {"frontEdgeY0": round(y0, 3), "frontEdgeY15": round(y1, 3), "rise": round(y1 - y0, 3),
                    "hingeX": [round(v, 3) for v in h[:3, 0]], "hingePos": [round(v, 3) for v in h[:3, 3]]}
        if not y1 > y0 + 0.5:
            raise RuntimeError("Hinge sign: %s's front edge does not rise at +15 (%s)" % (key, out[key]))
    return out


def write_vault_shaft():
    """art/world/fx_vault_shaft.png, 64 x 256 RGBA: white; alpha a soft bell across the beam (image y, 256 px) with a few
    faint rays, faded in at the top and out at the bottom along it (image x, 64 px: a Beam's texture runs from
    Attachment0, ShaftTop, to Attachment1 along x). Written only when its pixels change."""
    w, h = 64, 256
    u = (np.arange(w) + 0.5) / w
    v = (np.arange(h) + 0.5) / h
    U, V = np.meshgrid(u, v)
    s = np.abs(2.0 * V - 1.0)
    across = 1.0 - smooth(0.25, 1.0, s)
    rays = 1.0 + 0.1 * np.sin(V * math.tau * 3.0 + 0.6) + 0.07 * np.sin(V * math.tau * 7.0 + 2.1)
    ends = smooth(0.0, 0.14, U) * (1.0 - smooth(0.72, 1.0, U))
    alpha = np.clip(across * rays * ends, 0.0, 1.0)
    rgba = np.concatenate([np.ones((h, w, 3)), alpha[..., None]], axis=-1)
    key = hashlib.sha1((rgba * 255).round().astype(np.uint8).tobytes()).hexdigest()
    if os.path.exists(SHAFT_PATH):
        img = bpy.data.images.load(SHAFT_PATH, check_existing=False)
        old = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1]
        bpy.data.images.remove(img)
        if hashlib.sha1((old * 255).round().astype(np.uint8).tobytes()).hexdigest() == key:
            return SHAFT_PATH + " (unchanged, sha1 %s)" % key
    img = bpy.data.images.new("VaultShaft", w, h, alpha=True, float_buffer=False)
    img.alpha_mode = "STRAIGHT"
    img.pixels.foreach_set(rgba[::-1].astype(np.float32).reshape(-1))
    img.filepath_raw = SHAFT_PATH
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)
    return SHAFT_PATH + " (sha1 %s)" % key


def _emit_mix_material(name, colour, strength, alpha_image=None, alpha=1.0, u_fade=None):
    """Emission over transparency: a Neon pane at a Transparency, a beam, a sparkle. alpha_image multiplies by its
    alpha; u_fade: the beam's Transparency sequence along U (Blender's ColorRamp)."""
    mat = bpy.data.materials.new(name)
    if mat.node_tree is None:
        mat.use_nodes = True
    mat.use_backface_culling = False
    try:
        mat.surface_render_method = "BLENDED"
    except Exception:
        pass
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (*linear_rgb(colour), 1.0)
    em.inputs["Strength"].default_value = strength
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    fac = None
    if alpha_image is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = alpha_image
        tex.interpolation = "Linear"
        tex.extension = "EXTEND"
        fac = tex.outputs["Alpha"]
    if u_fade is not None:
        uvn = nt.nodes.new("ShaderNodeUVMap")
        sep = nt.nodes.new("ShaderNodeSeparateXYZ")
        nt.links.new(uvn.outputs[0], sep.inputs[0])
        cr = nt.nodes.new("ShaderNodeValToRGB")
        els = cr.color_ramp.elements
        els[0].position, els[1].position = u_fade[0][0], u_fade[-1][0]
        els[0].color = (1 - u_fade[0][1],) * 3 + (1.0,)
        els[1].color = (1 - u_fade[-1][1],) * 3 + (1.0,)
        for p_, t_ in u_fade[1:-1]:
            els.new(p_).color = (1 - t_,) * 3 + (1.0,)
        nt.links.new(sep.outputs["X"], cr.inputs[0])
        m2 = nt.nodes.new("ShaderNodeMath")
        m2.operation = "MULTIPLY"
        nt.links.new(cr.outputs[0], m2.inputs[0])
        if fac is not None:
            nt.links.new(fac, m2.inputs[1])
        else:
            m2.inputs[1].default_value = 1.0
        fac = m2.outputs[0]
    if fac is not None and alpha != 1.0:
        m3 = nt.nodes.new("ShaderNodeMath")
        m3.operation = "MULTIPLY"
        nt.links.new(fac, m3.inputs[0])
        m3.inputs[1].default_value = alpha
        fac = m3.outputs[0]
    if fac is None:
        mix.inputs[0].default_value = alpha
    else:
        nt.links.new(fac, mix.inputs[0])
    nt.links.new(tr.outputs[0], mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs[0])
    return mat


def _quad_object(scene, name, pts, uvs, mat):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(p) for p in pts], [], [(0, 1, 2, 3)])
    layer = me.uv_layers.new(name="UVMap")
    for i, c in enumerate(uvs):
        layer.data[i].uv = c
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def _sprite(scene, name, centre_rb, size, cam_bl, mat):
    """A camera-facing square (a sparkle, a mote) at a Roblox point."""
    c = Vector(rb_v(*centre_rb))
    fwd = (Vector(cam_bl) - c).normalized()
    right = fwd.cross(Vector((0, 0, 1)))
    right = right.normalized() if right.length > 1e-6 else Vector((1, 0, 0))
    up = right.cross(fwd).normalized()
    h = size / 2.0
    pts = [c - right * h - up * h, c + right * h - up * h, c + right * h + up * h, c - right * h + up * h]
    return _quad_object(scene, name, pts, [(0, 0), (1, 0), (1, 1), (0, 1)], mat)


def _star_image():
    """The SPARKLES star as a 64 px alpha sprite: four long rays and four short ones round a bright core."""
    n = 64
    a = (np.arange(n) + 0.5) / n * 2 - 1
    X, Y = np.meshgrid(a, a)
    r = np.hypot(X, Y)
    ang = np.arctan2(Y, X)
    ray = np.exp(-np.abs(np.sin(2 * ang)) * 9.0 / np.maximum(r, 0.05) * 0.18) * (1 - smooth(0.2, 1.0, r))
    core = np.exp(-(r / 0.16) ** 2)
    alpha = np.clip(ray * 0.9 + core, 0, 1)
    img = bpy.data.images.new("Sparkle", n, n, alpha=True, float_buffer=False)
    img.pixels.foreach_set(np.concatenate([np.ones((n, n, 3)), alpha[..., None]], axis=-1).astype(np.float32).reshape(-1))
    img.alpha_mode = "STRAIGHT"
    img.pack()
    return img


VAULT_FX = {}


def vault_room_fx(scene, parts, cam_rb, state, seed="room", glints=2, show_shaft=True):
    """What play adds to the room at one instant, as the stills show it: the well's Glow, the WellShaft beam (camera-
    facing, the shaft texture under its Transparency sequence), the dust drifting in it (about 22 live), the chests'
    motes (3 amber, 5 violet), a few glints (about 1.8 live room-wide) and, after a press, the puffs. state: {key: angle,
    "_puff": t since the press or None}."""
    cam_bl = rb_v(*cam_rb)
    if "star" not in VAULT_FX:
        VAULT_FX["star"] = _star_image()
        VAULT_FX["shaft"] = bpy.data.images.load(SHAFT_PATH, check_existing=True)
        VAULT_FX["shaft"].alpha_mode = "STRAIGHT"
    fx = {row["key"]: row for row in vault_fx(parts)}
    wl = fx["Vault_Well_Light"]
    lt = wl["part"]["light"]
    data = bpy.data.lights.new("WellGlow", "POINT")
    data.color = tuple(float(c) for c in srgb_to_linear(hx(lt["color"])))
    data.energy = 30.0 * lt["range"] * lt["brightness"] / 2.0
    data.shadow_soft_size = 1.0
    data.use_shadow = False
    ob = bpy.data.objects.new("Glow_Vault_Well_Light", data)
    ob.location = rb_v(*wl["pos"])
    scene.collection.objects.link(ob)
    if show_shaft:
        bm = wl["part"]["beam"]
        top = Vector(wl["pos"]) + Vector(wl["part"]["attachments"]["ShaftTop"])
        bot = Vector(wl["pos"]) + Vector(wl["part"]["attachments"]["ShaftBottom"])
        mid = (top + bot) / 2.0
        to_cam = Vector(cam_rb) - mid
        to_cam.y = 0.0
        side = Vector((0.0, 1.0, 0.0)).cross(to_cam).normalized()
        w0, w1 = bm["width0"] / 2.0, bm["width1"] / 2.0
        pts_rb = [top - side * w0, top + side * w0, bot + side * w1, bot - side * w1]
        mat = _emit_mix_material("WellShaft", bm["color"], bm["brightness"], alpha_image=VAULT_FX["shaft"],
                                 u_fade=[tuple(x) for x in bm["transparency"]])
        _quad_object(scene, "WellShaft", [rb_v(*p) for p in pts_rb], [(0, 0), (0, 1), (1, 1), (1, 0)], mat)
    rng, pyr = seeded("vault-fx:" + seed)
    dust = _emit_mix_material("WellDust", "#FFF1D6", 1.2, alpha_image=VAULT_FX["star"], alpha=0.55)
    d = fx["FxAnchor_WellDust"]
    for i in range(22):
        p = (d["pos"][0] + pyr.uniform(-2, 2), d["pos"][1] + pyr.uniform(-8.5, 8.5), d["pos"][2] + pyr.uniform(-2, 2))
        _sprite(scene, "Dust%d" % i, p, 0.14, cam_bl, dust)
    for key, (pos, yaw) in VAULT_ROWS_POSE.items():
        r = SHOW.get(key)
        if r is None:
            continue
        body = next(m for m, owner in parts.values() if owner == key and m.part == "Body")
        mote_name = next(n for n in body.points if n.startswith("FxMotes_"))
        S, _ = chain_pose(parts, key, pos, yaw, state.get(key, 0.0))
        origin = S[body.key] @ np.array(list(rb_pos(body.points[mote_name])) + [1.0])
        mat = _emit_mix_material("Mote" + key, "#FFD27A" if "Wood" in key else "#F0B8FF", 2.0, alpha_image=VAULT_FX["star"])
        for i in range(3 if "Wood" in key else 5):
            p = (origin[0] - pyr.uniform(0.05, 0.4), origin[1] + pyr.uniform(0.1, 0.9), origin[2] + pyr.uniform(-1.6, 1.6))
            _sprite(scene, "Mote%s%d" % (key[-3:], i), p, 0.16, cam_bl, mat)
        puff_t = state.get("_puff")
        if puff_t is not None and puff_t >= r["delay"]:
            mouth = S[body.key] @ np.array(list(rb_pos(body.points["Mouth"])) + [1.0])
            age = puff_t - r["delay"]
            pm = _emit_mix_material("Puff" + key, r["puff_colour"], 3.0, alpha_image=VAULT_FX["star"])
            for i in range(r["puff"]):
                spd = pyr.uniform(3.0, 5.0)
                a = pyr.uniform(-0.6, 0.6)
                b = pyr.uniform(-0.6, 0.6)
                t_ = min(age, 0.5)
                dist = spd * t_ * (1.0 - 0.75 * t_)
                p = (mouth[0] - dist * math.sin(abs(a)) * 0.6, mouth[1] + dist * math.cos(a) - 3.0 * t_ * t_, mouth[2] + dist * math.sin(b))
                _sprite(scene, "Puff%s%d" % (key[-3:], i), p, 0.25 * max(0.15, 1.0 - age / 0.75), cam_bl, pm)
    star = _emit_mix_material("Glint", "#FFF6D8", 4.0, alpha_image=VAULT_FX["star"])
    anchors = []
    for key, (pos, yaw) in VAULT_ROWS_POSE.items():
        S, _ = chain_pose(parts, key, pos, yaw, state.get(key, 0.0))
        for m, owner in parts.values():
            if owner == key:
                for n, p in m.points.items():
                    if n.startswith("FxGlint_"):
                        anchors.append(tuple((S[m.key] @ np.array(list(rb_pos(p)) + [1.0]))[:3]))
    for k in ("FxGlint_PileN", "FxGlint_PileS"):
        anchors.append(tuple(fx[k]["pos"]))
    for i in range(glints):
        p = anchors[pyr.randrange(len(anchors))]
        _sprite(scene, "Glint%d" % i, p, 0.6, cam_bl, star)


VAULT_ROWS_POSE = {k: (pos, 270.0) for k, pos in VAULT_SHOWPIECES}


def pose_vault(scene, parts, room_rows, state):
    """Pose the placed showpieces (objects k.r<row>) for a state {key: angle, "_t": clock}: Lid and Crest by the chain,
    each Spill_Pane's Transparency and its Spill light's brightness from the angle."""
    t = state.get("_t", 0.0)
    for i, (k, x, y, z, yaw, _f) in enumerate(room_rows):
        if k not in SHOW and k not in ("Coin_Spill_Plinth", "Gem_Spill_Plinth"):
            continue
        ang = state.get(k, 0.0)
        cr = SHOW.get(k, {}).get("crest")
        cyaw = (360.0 * t / cr[0]) % 360.0 if cr else 0.0
        bob = cr[1] * (0.5 - 0.5 * math.cos(math.tau * t / cr[2])) if cr else 0.0
        S, _ = chain_pose(parts, k, (x, y, z), yaw, ang, cyaw, bob)
        for mk, Sm in S.items():
            ob = bpy.data.objects.get("%s.r%d" % (mk, i))
            if ob is None:
                continue
            ob.matrix_world = blender_matrix(Sm)
            m = parts[mk][0]
            if m.part == "Spill_Pane":
                tr, br = show_spill(k, ang)
                mat = _emit_mix_material("Pane%s%d" % (k[-3:], i), m.neon_colour, 1.6, alpha=1.0 - tr)
                ob.material_slots[0].link = "OBJECT"
                ob.material_slots[0].material = mat
                light = bpy.data.objects.get("Glow_%s.r%d" % (mk, i))
                if light is not None:
                    light.data.energy = 30.0 * m.light["range"] * br / 2.0
                    light.data.shadow_soft_size = 1.5


def vault_scene(scene, parts, weld, state, cam_rb, seed, character=True, glints=2):
    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    room_render_scene(scene, weld, parts, "Vault")
    rows = room_layout(parts, "Vault").rows
    pose_vault(scene, parts, rows, state)
    if character:
        ch = ROOM_SHOTS["Vault"][1]
        character_at(scene, ch[0], ch[1], ch[2], ch[3])
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.18, 0.19, 0.21), (0.1, 0.09, 0.08))  # Ambient #7C808A, a room (as the room stills)
    set_fog_params("#C9DDF0", 200.0, 0.0)
    vault_room_fx(scene, parts, cam_rb, state, seed=seed, glints=glints)


def _render_to(scene, cam_rb, aim_rb, w, h, samples, path, lens_deg=None):
    cam = add_camera(scene)
    if lens_deg:
        cam.data.angle = math.radians(lens_deg)
    render_settings(scene, w, h, samples=samples)
    add_bloom(scene)
    aim(cam, rb_v(*cam_rb), rb_v(*aim_rb))
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path, check_existing=False)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(img)
    return px


def _save_px(px, path):
    h, w = px.shape[:2]
    im = bpy.data.images.new("VaultSheet", w, h, alpha=True, float_buffer=False)
    im.pixels.foreach_set(px.astype(np.float32).reshape(-1))
    im.filepath_raw = path
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)
    return path


def label_layer(scene, w, h, items):
    """Text over a sheet: renders items [(x px from the left, y px from the top, size px, text, "#hex")] with an
    orthographic camera, one unit a pixel, on a transparent film; returns RGBA (row 0 at the bottom)."""
    import tempfile

    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    scene.world = None
    cam = add_camera(scene, ortho=True)
    cam.data.sensor_fit = "HORIZONTAL"
    cam.data.ortho_scale = float(w)
    cam.location = (w / 2.0, -h / 2.0, 100.0)
    cam.rotation_euler = (0.0, 0.0, 0.0)
    cam.data.clip_end = 1000.0
    render_settings(scene, w, h, samples=8)
    scene.render.film_transparent = True
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.use_compositing = False
    scene.view_settings.view_transform = "Standard"
    mats = {}
    for i, (x, y, size, text, colour) in enumerate(items):
        if colour not in mats:
            m = bpy.data.materials.new("Text" + colour)
            m.use_nodes = True
            nt = m.node_tree
            nt.nodes.clear()
            o = nt.nodes.new("ShaderNodeOutputMaterial")
            e = nt.nodes.new("ShaderNodeEmission")
            e.inputs["Color"].default_value = (*linear_rgb(colour), 1.0)
            nt.links.new(e.outputs[0], o.inputs[0])
            mats[colour] = m
        cu = bpy.data.curves.new("Lbl%d" % i, "FONT")
        cu.body = text
        cu.size = size
        ob = bpy.data.objects.new("Lbl%d" % i, cu)
        ob.data.materials.append(mats[colour])
        ob.location = (x, -y - size * 0.8, 0.0)
        scene.collection.objects.link(ob)
    path = os.path.join(tempfile.gettempdir(), "_vw_vault_labels.png")
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path, check_existing=False)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(img)
    os.remove(path)
    scene.render.film_transparent = False
    scene.render.image_settings.color_mode = "RGB"
    return px


def over(base, top):
    a = top[..., 3:4]
    out = base.copy()
    out[..., :3] = top[..., :3] * a + base[..., :3] * (1.0 - a)
    return out


def _panel(px, w, h):
    return px[:h, :w]


def vault_stills(scene, parts, images, neon_mats):
    """Gate V (architecture-vault Build Order step 1): vault-chests-1-room (from the door at the indoor camera, the room
    lit as in play, idle), -2-closeup (each chest three-quarter at the prompt's distance and closer), -3-side-by-side
    (each room chest beside its cutscene chest), strip-vault-chests (breath, Near, Answer keyed to the Config rows, and
    the Hinge sign). Returns the files and the Hinge proof."""
    import tempfile

    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    samples = 16 if draft else 64
    proof = hinge_proof(parts)
    print("hinge proof:", proof)
    weld = weld_objects(parts, images, neon_mats)
    tmp = os.path.join(tempfile.gettempdir(), "_vw_vault_panel.png")
    written = []
    only = set(filter(None, os.environ.get("VW_WORLD_VAULT", "room,close,pair,strip").split(",")))
    # 1: the room from the door, idle at t 1.2 s (the oak near its breath's peak, the gem rising)
    if "room" in only:
        t = 1.2
        state = {k: show_angle(k, t) for k in SHOW}
        state["_t"] = t
        _f, ch, cam0, aim0 = ROOM_SHOTS["Vault"]
        vault_scene(scene, parts, weld, state, cam0, "room")
        w, h = (800, 450) if draft else (1600, 900)
        px = _render_to(scene, cam0, aim0, w, h, samples, tmp)
        written.append(_save_px(px, os.path.join(OUT, VAULT_FILES["room"])))
    # 2: each chest three-quarter, from where a player at the prompt sees it a little to one side
    if "close" in only:
        t = 2.0
        state = {k: show_angle(k, t, near_at=0.0) for k in SHOW}
        state["_t"] = t
        w, h = (400, 450) if draft else (800, 900)
        shots = [((77.6, 209.4, 66.2), (86.0, 207.0, 73.6)), ((77.6, 209.8, 92.0), (86.0, 207.4, 84.6))]
        sheet = np.ones((h, 2 * w, 4), dtype=np.float32)
        for n, (cam_rb, aim_rb) in enumerate(shots):
            vault_scene(scene, parts, weld, state, cam_rb, "close%d" % n, character=False, glints=1)
            px = _render_to(scene, cam_rb, aim_rb, w, h, samples, tmp)
            sheet[:, n * w:(n + 1) * w] = px
        sheet[:, w - 1:w + 1, :3] = 1.0
        written.append(_save_px(sheet, os.path.join(OUT, VAULT_FILES["close"])))
    if "pair" in only:
        written.append(vault_pair_still(scene, parts, weld, tmp, draft, samples))
    if "strip" in only:
        written.append(vault_strip(scene, parts, weld, tmp, draft, proof))
    if os.path.exists(tmp):
        os.remove(tmp)
    return written, proof


def vault_pair_still(scene, parts, weld, tmp, draft, samples):
    """-3-side-by-side: each room chest at rest beside the cutscene chest of its tier (art/models/batch-1.fbx, its own
    palette), same floor, same light, a stud a stud; labelled."""
    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    make_world(scene, neutral=True)
    add_sun(scene, (-0.45, -0.75, 0.62), (1.0, 0.97, 0.92), 3.0, angle=2.0)
    floor = still_material("PairFloor", colour="#6E6A64")
    flat_rect(scene, "Floor", -40.0, 40.0, -40.0, 40.0, 0.0, floor)
    set_fog(False)
    xs = {"Chest_Vault_Wood": -11.0, "Chest_Wood": -4.2, "Chest_Vault_Gem": 4.2, "Chest_Gem": 11.4}
    for key in ("Chest_Vault_Wood", "Chest_Vault_Gem"):
        for k, (m, owner) in parts.items():
            if owner == key:
                ob = bpy.data.objects.new(k + ".pair", weld[k].data)
                ob.location = (xs[key], 0.0, 0.0)
                ob.rotation_euler = (0.0, 0.0, math.radians(180.0))
                scene.collection.objects.link(ob)
                if m.part == "Spill_Pane":
                    ob.hide_render = True
    before = set(bpy.data.objects)
    try:
        bpy.ops.import_scene.fbx.get_rna_type()
    except Exception:
        import addon_utils

        addon_utils.enable("io_scene_fbx")
    bpy.ops.import_scene.fbx(filepath=CUTSCENE_FBX)
    palette = bpy.data.images.load(ITEM_PALETTE, check_existing=True)
    pmat = plastic_material("CutscenePalette", palette)  # the same plastic stand-in as the room chests: a fair comparison
    bpy.context.view_layer.update()
    fresh = [o for o in bpy.data.objects if o not in before]
    keep = {}
    for o in fresh:
        name = o.name.split(".")[0]
        tier = "Chest_Wood" if name.startswith("Chest_Wood_") else ("Chest_Gem" if name.startswith("Chest_Gem_") else None)
        if tier is not None and o.type == "MESH":
            keep[o] = (tier, o.matrix_world.copy())
    for o, (tier, mw) in keep.items():
        o.parent = None
        o.data.materials.clear()
        o.data.materials.append(pmat)
        o.matrix_world = Matrix.Translation((xs[tier], 0.0, 0.0)) @ Matrix.Rotation(math.radians(180.0), 4, "Z") @ mw
    for o in fresh:
        if o not in keep:
            bpy.data.objects.remove(o, do_unlink=True)
    from bpy_extras.object_utils import world_to_camera_view

    labels = []
    w, h = (800, 450) if draft else (1600, 900)
    cam_rb, aim_rb = (0.0, 6.4, 29.0), (0.0, 2.6, 0.0)
    px = _render_to(scene, cam_rb, aim_rb, w, h, samples, tmp, lens_deg=38.0)
    cam = scene.camera
    k = w / 1600.0
    for key, txt in (("Chest_Vault_Wood", "room: Chest_Vault_Wood"), ("Chest_Wood", "cutscene: Chest_Wood"), ("Chest_Vault_Gem", "room: Chest_Vault_Gem"), ("Chest_Gem", "cutscene: Chest_Gem")):
        p = world_to_camera_view(scene, cam, Vector((xs[key], -2.6, 0.0)))
        size = 21 * k
        labels.append((p.x * w - 0.27 * size * len(txt), (1.0 - p.y) * h + 10 * k, size, txt, "#F4F1EA"))
    labels.append((24 * k, 24 * k, 26 * k, "Each room chest beside the cutscene chest of its tier: same floor, same light, same plastic, true scale (studs)", "#F4F1EA"))
    lab = label_layer(scene, w, h, labels)
    return _save_px(over(px, lab), os.path.join(OUT, VAULT_FILES["pair"]))


def vault_strip(scene, parts, weld, tmp, draft, proof):
    """strip-vault-chests: three rows of frames from the prompt's side of the room (Idle: the breath; Near: the prompt
    shows at 0; Answer: E at 0 with the prompt shown), each frame labelled with its time and both lids' angles, the panes'
    Transparency and the Spill lights; a fourth row proves the Hinge sign (side view, the oak lid at 0 and +15 by the
    chain). Keyed to SHOW / SHOW_ALL (MetaConfig Showpieces)."""
    tw, th = (240, 160) if draft else (360, 240)
    samples = 12 if draft else 32
    rows = [
        ("IDLE  breath: oak 3.0 deg / 3.2 s, gem 3.5 deg / 3.8 s from 1.3 s; the crest turns once in 10 s", [0.0, 0.8, 1.6, 2.4, 3.2],
         lambda k, t: show_angle(k, t), None),
        ("NEAR  the prompt shows at 0: the base eases to 8 / 9 deg in 0.35 s (Quad Out), the breath goes on", [0.0, 0.1, 0.2, 0.35, 0.6],
         lambda k, t: show_angle(k, 10.0 + t, near_at=10.0), None),
        ("ANSWER  E at 0: 15 deg in 0.12 s, 6 deg by 0.32 s, settled by 0.55 s (the gem 0.08 s later); a puff, ChestRattle", [0.0, 0.06, 0.12, 0.2, 0.32, 0.55],
         lambda k, t: show_angle(k, 20.0 + t, near_at=10.0, answer_at=20.0), 20.0),
    ]
    cols = 6
    head = int(th * 0.22)
    W = cols * tw
    H = len(rows) * (th + head) + (th + head)
    sheet = np.zeros((H, W, 4), dtype=np.float32)
    sheet[..., :3] = 0.11
    sheet[..., 3] = 1.0
    cam_rb, aim_rb = (76.4, 209.7, 79.0), (86.0, 207.1, 79.0)
    labels = []
    y_top = 0
    for title, times, fn, answer in rows:
        labels.append((10, y_top + head * 0.18, head * 0.42, title, "#F4F1EA"))
        for c, tt in enumerate(times):
            state = {k: fn(k, tt) for k in SHOW}
            state["_t"] = (20.0 if answer else (10.0 if "NEAR" in title else 0.0)) + tt
            if answer is not None:
                state["_puff"] = tt
            vault_scene(scene, parts, weld, state, cam_rb, "strip%d%d" % (y_top, c), character=False, glints=1)
            px = _render_to(scene, cam_rb, aim_rb, tw, th, samples, tmp)
            y0 = H - (y_top + head + th)
            sheet[y0:y0 + th, c * tw:(c + 1) * tw] = px
            tr_w, br_w = show_spill("Chest_Vault_Wood", state["Chest_Vault_Wood"])
            tr_g, br_g = show_spill("Chest_Vault_Gem", state["Chest_Vault_Gem"])
            labels.append((c * tw + 6, y_top + head + 4, th * 0.075, "t %.2f s" % tt, "#FFFFFF"))
            labels.append((c * tw + 6, y_top + head + th - th * 0.2, th * 0.07, "oak %.1f deg  pane %.2f  Spill %.2f" % (state["Chest_Vault_Wood"], tr_w, br_w), "#FFD27A"))
            labels.append((c * tw + 6, y_top + head + th - th * 0.1, th * 0.07, "gem %.1f deg  pane %.2f  Spill %.2f" % (state["Chest_Vault_Gem"], tr_g, br_g), "#E9C2FF"))
        y_top += head + th
    # the Hinge sign: side views of the oak chest at a = 0 and a = +15 by the chain, and the numbers
    labels.append((10, y_top + head * 0.18, head * 0.42, "HINGE SIGN  Lid = Hinge * CFrame.Angles(rad(a), 0, 0) * Hinge:Inverse() * restLid; a = +15 lifts the front edge", "#F4F1EA"))
    side_cam, side_aim = (86.0, 207.4, 64.5), (85.7, 207.3, 73.0)
    for c, a in enumerate((0.0, 15.0)):
        state = {"Chest_Vault_Wood": a, "Chest_Vault_Gem": 0.0, "_t": 0.0}
        vault_scene(scene, parts, weld, state, side_cam, "hinge%d" % c, character=False, glints=0)
        px = _render_to(scene, side_cam, side_aim, tw, th, samples, tmp)
        y0 = H - (y_top + head + th)
        sheet[y0:y0 + th, c * tw:(c + 1) * tw] = px
        labels.append((c * tw + 6, y_top + head + 4, th * 0.075, "oak lid a = %+.0f" % a, "#FFFFFF"))
    pw = proof["Chest_Vault_Wood"]
    pg = proof["Chest_Vault_Gem"]
    for i, line in enumerate((
        "front edge y: oak %.3f at 0, %.3f at +15 (rises %.3f)" % (pw["frontEdgeY0"], pw["frontEdgeY15"], pw["rise"]),
        "gem %.3f at 0, %.3f at +15 (rises %.3f)" % (pg["frontEdgeY0"], pg["frontEdgeY15"], pg["rise"]),
        "Hinge X axis in the world, placed at yaw 270: oak (%.2f, %.2f, %.2f)" % tuple(pw["hingeX"]),
        "so CFrame.Angles(rad(a), 0, 0), a > 0, turns the front edge up",
        "(the chain is 49's filing, PivotTo at the row, HubShowpieces' write)")):
        labels.append((2 * tw + 14, y_top + head + 10 + i * th * 0.17, th * 0.075, line, "#F4F1EA"))
    lab = label_layer(scene, W, H, labels)
    return _save_px(over(sheet, lab), os.path.join(OUT, VAULT_FILES["strip"]))


TOWN_FROZEN_UPTO = 16  # town kit run 2 added batches 17 and later (run 1 / run 2 split for the counts and the sheets)
TOWN_FROZEN_MESHES = 219  # 120 of batches 1-12 (Gate B, phase two, the Forge) and 99 of run 1 (batches 13-16)
KIT_FROZEN_UPTO = 19  # T64: every batch is imported and filed in Studio (2026-11-06), so all of them are frozen now
KIT_FROZEN_MESHES = 256  # 219 of batches 1-16 and 37 of run 2 (batches 17-19)


def check_town_frozen(parts, last):
    """Batches 1 to 19, all 256 meshes, must keep the digests the manifest on disk records, except the re-cut pieces
    (RECUT: T64's three ceiling pieces, T66's fourteen): each of those must differ from the digest its batch carries
    and keep its manifest row's box (0.01), centre (0.01), collision boxes (exactly), front, triangles, sheet, shadow,
    collision and batch. Stops the run otherwise."""
    old = {r["key"]: r for r in last.get("meshes", [])}
    if not old:
        return "no earlier manifest to compare"
    frozen_keys = [k for k, (m, owner) in parts.items() if PIECES[owner]["batch"] <= KIT_FROZEN_UPTO]
    bad = [k for k in frozen_keys if k not in RECUT and old.get(k, {}).get("digest") != digest(parts[k][0])]
    missing = [k for k in old if k not in parts and old[k].get("batch") not in RETIRED_BATCHES]  # a retired batch's rows may go
    moved = [k for k, r in old.items() if k in parts and (r.get("batch") or 0) <= KIT_FROZEN_UPTO and PIECES[parts[k][1]]["batch"] != r.get("batch")]
    count = len(frozen_keys)
    fix_problems = []
    for k, (was, _note) in RECUT.items():
        if k not in parts or k not in old:
            fix_problems.append(k + " is missing")
            continue
        m, owner = parts[k]
        r = old[k]
        size, _stored = roblox_box(m)
        if digest(m) == was:
            fix_problems.append(k + " was not re-cut (it still has its batch's digest)")
        if any(abs(a - b) > 0.01 for a, b in zip(size, r["sizeStuds"])):
            fix_problems.append("%s box %s, filed %s" % (k, size, r["sizeStuds"]))
        if any(abs(a - b) > 0.01 for a, b in zip(pv_pos(bbox_centre(m)), r["centre"])):
            fix_problems.append("%s centre %s, filed %s" % (k, pv_pos(bbox_centre(m)), r["centre"]))
        same = {"tris": m.tris, "front": PIECES[owner]["front"], "atlas": m.atlas if m.atlas in (2, 3) else None, "castShadow": casts_shadow(m, size), "collide": bool(m.boxes), "role": m.role, "main": m.main}
        if m.boxes or "boxes" in r:
            same["boxes"] = [{"centre": pv_pos(c), "size": rb_size(s)} for c, s in m.boxes]
        for f, v in same.items():
            if r.get(f) != v:
                fix_problems.append("%s %s %s, filed %s" % (k, f, v, r.get(f)))
    if bad or missing or moved or fix_problems or count != KIT_FROZEN_MESHES:
        msg = "TOWN KIT CHANGED: batches 1-%d must not change but for %s; changed %s; missing %s; moved %s; re-cut %s; %d frozen meshes (want %d)" % (
            KIT_FROZEN_UPTO, ", ".join(RECUT), ", ".join(bad) or "none", ", ".join(missing) or "none", ", ".join(moved) or "none",
            "; ".join(fix_problems) or "fine", count, KIT_FROZEN_MESHES)
        print(msg)
        if bpy.app.background:
            sys.stdout.flush()
            os._exit(1)
        raise RuntimeError(msg)
    kept = [PIECES[parts[k][1]]["batch"] for k in frozen_keys if k not in RECUT]
    early, run1 = sum(1 for b in kept if b <= 12), sum(1 for b in kept if 12 < b <= TOWN_FROZEN_UPTO)
    return "%d meshes of batches 1-%d keep the digests the manifest recorded (%d of batches 1-12, %d of run 1, %d of run 2); the %d T64 ceiling pieces and the %d T66 pieces are re-cut with their boxes, centres, collision boxes and triangles kept" % (
        len(kept), KIT_FROZEN_UPTO, early, run1, len(kept) - early - run1, len(CEILING_FIX), len(FLAT_FIX))


def set_fog_params(colour, start, studs):
    for m in bpy.data.materials:
        nt = m.node_tree
        if nt and "FogRate" in nt.nodes:
            nt.nodes["FogRate"].inputs[1].default_value = -1.0 / studs if studs else 0.0
            nt.nodes["FogStart"].inputs[1].default_value = start
            nt.nodes["FogColour"].inputs["Color"].default_value = (*linear_rgb(colour), 1.0)


def make_day_world(scene, amb_up, amb_down):
    """SunnyDay as a camera sees it: a blue gradient by elevation with soft drifting cumulus (a noise on the cloud
    plane, so they shrink toward the horizon); lighting rays see a plain hemisphere (Ambient / OutdoorAmbient)."""
    w = bpy.data.worlds.new("Day")
    if w.node_tree is None:
        w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    nt.links.new(bg.outputs[0], out.inputs[0])
    scene.world = w
    coord = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(coord.outputs["Generated"], sep.inputs[0])

    def math_node(op, a, b=None, value=None):
        n = nt.nodes.new("ShaderNodeMath")
        n.operation = op
        nt.links.new(a, n.inputs[0])
        if b is not None:
            nt.links.new(b, n.inputs[1])
        elif value is not None:
            n.inputs[1].default_value = value
        return n.outputs[0]

    deg = math_node("DEGREES", math_node("ARCSINE", sep.outputs["Z"]))
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs[1].default_value, mr.inputs[2].default_value = -90.0, 90.0
    nt.links.new(deg, mr.inputs[0])
    sky = nt.nodes.new("ShaderNodeValToRGB")
    pos = [(e + 90.0) / 180.0 for e, _ in DAY_SKY]
    cr = sky.color_ramp
    cr.elements[0].position, cr.elements[1].position = pos[0], pos[-1]
    cr.elements[0].color = (*linear_rgb(DAY_SKY[0][1]), 1.0)
    cr.elements[1].color = (*linear_rgb(DAY_SKY[-1][1]), 1.0)
    for p_, (_, c) in zip(pos[1:-1], DAY_SKY[1:-1]):
        cr.elements.new(p_).color = (*linear_rgb(c), 1.0)
    nt.links.new(mr.outputs[0], sky.inputs[0])
    zc = math_node("MAXIMUM", sep.outputs["Z"], value=0.03)
    u = math_node("DIVIDE", sep.outputs["X"], zc)
    v = math_node("DIVIDE", sep.outputs["Y"], zc)
    comb = nt.nodes.new("ShaderNodeCombineXYZ")
    nt.links.new(u, comb.inputs[0])
    nt.links.new(v, comb.inputs[1])
    comb.inputs[2].default_value = 4.2
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 0.55
    noise.inputs["Detail"].default_value = 5.0
    noise.inputs["Roughness"].default_value = 0.55
    nt.links.new(comb.outputs[0], noise.inputs["Vector"])
    cm = nt.nodes.new("ShaderNodeMapRange")
    cm.inputs[1].default_value, cm.inputs[2].default_value = 0.56, 0.7
    nt.links.new(noise.outputs["Fac"], cm.inputs[0])
    fade = nt.nodes.new("ShaderNodeMapRange")
    fade.inputs[1].default_value, fade.inputs[2].default_value = 2.0, 14.0
    nt.links.new(deg, fade.inputs[0])
    mask = math_node("MULTIPLY", cm.outputs[0], fade.outputs[0])
    cloud = nt.nodes.new("ShaderNodeMix")
    cloud.data_type = "RGBA"
    nt.links.new(cm.outputs[0], cloud.inputs[0])
    cloud.inputs[6].default_value = (*linear_rgb("#C9D2DE"), 1.0)
    cloud.inputs[7].default_value = (*linear_rgb("#FAFBFC"), 1.0)
    mix_sky = nt.nodes.new("ShaderNodeMix")
    mix_sky.data_type = "RGBA"
    nt.links.new(mask, mix_sky.inputs[0])
    nt.links.new(sky.outputs[0], mix_sky.inputs[6])
    nt.links.new(cloud.outputs[2], mix_sky.inputs[7])
    amb_map = nt.nodes.new("ShaderNodeMapRange")
    amb_map.inputs[1].default_value, amb_map.inputs[2].default_value = -1.0, 1.0
    nt.links.new(sep.outputs["Z"], amb_map.inputs[0])
    amb = nt.nodes.new("ShaderNodeValToRGB")
    amb.color_ramp.elements[0].color = (*amb_down, 1.0)
    amb.color_ramp.elements[1].color = (*amb_up, 1.0)
    nt.links.new(amb_map.outputs[0], amb.inputs[0])
    path = nt.nodes.new("ShaderNodeLightPath")
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    nt.links.new(path.outputs["Is Camera Ray"], mix.inputs[0])
    nt.links.new(amb.outputs[0], mix.inputs[6])
    nt.links.new(mix_sky.outputs[2], mix.inputs[7])
    nt.links.new(mix.outputs[2], bg.inputs[0])


def paving_material(name, colour, mortar, size=4.0):
    """The plaza and lanes as the greybox colour under a brick-bond flagstone stand-in (render only)."""
    mat = bpy.data.materials.new(name)
    if mat.node_tree is None:
        mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    br = nt.nodes.new("ShaderNodeTexBrick")
    br.inputs["Scale"].default_value = 1.0 / size
    br.inputs["Mortar Size"].default_value = 0.05
    br.inputs["Brick Width"].default_value = 1.6
    br.inputs["Row Height"].default_value = 1.0
    c = linear_rgb(colour)
    br.inputs["Color1"].default_value = (*[x * 1.04 for x in c], 1.0)
    br.inputs["Color2"].default_value = (*[x * 0.9 for x in c], 1.0)
    br.inputs["Mortar"].default_value = (*linear_rgb(mortar), 1.0)
    coord = nt.nodes.new("ShaderNodeTexCoord")
    nt.links.new(coord.outputs["Object"], br.inputs["Vector"])
    nt.links.new(br.outputs["Color"], d.inputs["Color"])
    fog_shader(nt, d.outputs[0], out)
    return mat


def flat_rect(scene, name, x0, x1, y0, y1, z, mat):
    me = bpy.data.meshes.new(name)
    me.from_pydata([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], [], [(0, 1, 2, 3)])
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def rb_rect(scene, name, x0, x1, z0, z1, y, mat):
    """A flat rectangle at Roblox height y over Roblox x0..x1, z0..z1."""
    return flat_rect(scene, name, x0, x1, -z1, -z0, y, mat)


def place_layout(scene, objects, parts, rows, tag):
    placed = []
    for i, (key, x, y, z, yaw, _f) in enumerate(rows):
        placed += place_piece(scene, objects, parts, key, x, -z, yaw, z=y, tag=f".{tag}{i}")
    return placed


def kept_coals(scene):
    """The kept Coals part (5 x 1 x 5 Neon at (97, 204, 12)) the hearth sits round: render stand-in, not kit."""
    me = bpy.data.meshes.new("Coals")
    x0, x1, z0, z1, y0, y1 = 94.5, 99.5, 9.5, 14.5, 203.5, 204.5
    v = [(x0, -z1, y0), (x1, -z1, y0), (x1, -z0, y0), (x0, -z0, y0), (x0, -z1, y1), (x1, -z1, y1), (x1, -z0, y1), (x0, -z0, y1)]
    me.from_pydata(v, [], [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    me.materials.append(still_material("CoalsNeon", emission=("#FF7A2E", 1.6)))
    scene.collection.objects.link(bpy.data.objects.new("KeptCoals", me))


def character_at(scene, x, z, face_x, face_z, y=F_Y):
    """The hub character standing at Roblox (x, y, z), facing the Roblox direction (face_x, face_z)."""
    root = append_character(scene, x, -z, math.degrees(math.atan2(face_x, face_z)))
    root.location.z = y
    return root


def shadow_first_chandelier(scene, tag):
    for ob in scene.collection.objects:
        if ob.type == "LIGHT" and ob.name.startswith("Glow_Chandelier_Iron_Pane." + tag):
            ob.data.use_shadow = True  # Chandelier_1: the one shadowed light (ShadowLights, C43)
            return ob.name
    return None


def town_ground(scene):
    grass = still_material("Grass", colour=GRASS)
    flat_rect(scene, "Grass", -400.0, 400.0, -400.0, 400.0, 201.0, grass)
    pave = paving_material("Paving", PAVING, "#8C867C")
    rb_rect(scene, "Plaza", -60.0, 60.0, -80.0, 104.0, F_Y, pave)
    rb_rect(scene, "FrontageNorth", 60.0, 118.0, -30.0, -13.0, F_Y, pave)
    rb_rect(scene, "FrontageSouth", 60.0, 118.0, 37.0, 54.0, F_Y, pave)
    rb_rect(scene, "BackLane", 104.0, 118.0, -80.0, 104.0, F_Y, pave)


def gate_s_render(scene, path, cam_pos, cam_aim, draft):
    cam = add_camera(scene)
    w, h = (800, 450) if draft else (1600, 900)
    render_settings(scene, w, h, samples=16 if draft else 64)
    add_bloom(scene)
    aim(cam, cam_pos, cam_aim)
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return path


def rb_v(x, y, z):
    return (x, -z, y)


def gate_s_outside(scene, objects, parts):
    """gate-s-1: the Forge from the plaza, a little above a player's eye, its courtyard, canopy, sign, roof, dormers and
    chimney; the Shop and the Vault on either side as the same shell; the character in the courtyard for scale."""
    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    town_ground(scene)
    place_layout(scene, objects, parts, forge_layout(parts), "f")
    place_layout(scene, objects, parts, forge_layout(parts, dz=-67.0, shell_only=True), "s")
    place_layout(scene, objects, parts, forge_layout(parts, dz=67.0, shell_only=True), "v")
    kept_coals(scene)
    shadow_first_chandelier(scene, "f")
    character_at(scene, 51.0, 9.0, -0.89, -0.45)
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.34, 0.37, 0.43), (0.17, 0.16, 0.14))
    set_fog_params("#C9DDF0", 60.0, 700.0)
    return gate_s_render(scene, os.path.join(OUT, "gate-s-1-forge-outside.png"), rb_v(-6.0, 226.5, -22.0), rb_v(72.0, 227.5, 12.5), draft)


def gate_s_inside(scene, objects, parts):
    """gate-s-2: the room from just inside the door, where the indoor camera (zoom 12) sits behind a player walking to
    the counter: Bram's counter and spot, the hearth, both chandeliers, the beams, the walls, sun through the lattices."""
    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    town_ground(scene)
    place_layout(scene, objects, parts, forge_layout(parts), "f")
    kept_coals(scene)
    shadow_first_chandelier(scene, "f")
    character_at(scene, 75.5, 9.0, 1.0, 0.2)
    character_at(scene, 86.0, 12.0, -1.0, 0.0, y=201.6)  # Bram's spot (the keeper's own look is not modelled here)
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.18, 0.19, 0.21), (0.1, 0.09, 0.08))  # Ambient #7C808A, a room
    set_fog_params("#C9DDF0", 200.0, 0.0)
    return gate_s_render(scene, os.path.join(OUT, "gate-s-2-forge-inside.png"), rb_v(63.4, 211.5, 5.2), rb_v(96.0, 208.0, 14.0), draft)


def gate_s_trees(scene, objects, parts):
    """gate-s-3: the two tree palettes side by side by day on grass beside a strip of plaza paving: the approved autumn
    Tree_Large_Orange (left) and Tree_Large_Green (right), the character between them."""
    draft = bool(os.environ.get("VW_WORLD_DRAFT"))
    grass = still_material("Grass3", colour=GRASS)
    flat_rect(scene, "Grass", -400.0, 400.0, -400.0, 400.0, 0.0, grass)
    flat_rect(scene, "Paving", -60.0, 60.0, -16.0, -3.0, 0.02, paving_material("Paving3", PAVING, "#8C867C"))
    place_piece(scene, objects, parts, "Tree_Large_Orange", -13.0, 9.0, 30.0, tag=".t0")
    place_piece(scene, objects, parts, "Tree_Large_Green", 13.0, 9.0, 200.0, tag=".t1")
    place_piece(scene, objects, parts, "Lantern_Post_A", 0.0, -2.0, 0.0, tag=".t2")
    place_piece(scene, objects, parts, "Bench_Wood", -5.0, -1.4, 0.0, tag=".t3")
    place_piece(scene, objects, parts, "Bench_Wood", 5.0, -1.4, 0.0, tag=".t4")
    root = append_character(scene, 2.0, -8.0, -10.0)
    root.location.z = 0.02
    add_sun(scene, DAY_SUN_TO, DAY_SUN_COLOUR, 3.2, angle=1.0)
    make_day_world(scene, (0.34, 0.37, 0.43), (0.17, 0.16, 0.14))
    set_fog_params("#C9DDF0", 60.0, 700.0)
    return gate_s_render(scene, os.path.join(OUT, "gate-s-3-trees.png"), (0.0, -27.0, 6.0), (0.0, 8.0, 11.2), draft)


# ─── Main ────────────────────────────────────────────────────────────────────


def clear_file():
    """Empty the file in place. Reading factory settings would also unload the Blender MCP add-on in the open Blender."""
    if bpy.context.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    for coll in (bpy.data.objects, bpy.data.meshes, bpy.data.materials, bpy.data.lights, bpy.data.cameras, bpy.data.worlds, bpy.data.node_groups, bpy.data.images, bpy.data.armatures, bpy.data.actions, bpy.data.curves):
        for d in list(coll):
            try:
                coll.remove(d)
            except Exception:
                pass
    scene = bpy.context.scene
    for child in list(scene.collection.children):
        bpy.data.collections.remove(child)
    return scene


def main():
    os.makedirs(OUT, exist_ok=True)
    scene = clear_file()
    parts, rows = build_all()
    print("pieces: %d, meshes: %d, triangles (one of each, panes included): %d" % (len(rows), len(parts), sum(m.tris for m, _ in parts.values())))
    new_rows = {k: r for k, r in rows.items() if PIECES[k]["batch"] >= NEW_KEYS_SINCE}
    print("phase two: %d pieces, %d meshes, %d triangles counted against budgets (one of each)" % (
        len(new_rows), sum(len(r["split"]) for r in new_rows.values()), sum(r["tris"] for r in new_rows.values())))
    batches = check_frozen(parts)
    last = {}
    if os.path.exists(os.path.join(OUT, "manifest.json")):
        last = json.load(open(os.path.join(OUT, "manifest.json"), encoding="utf-8"))
    print("town frozen:", check_town_frozen(parts, last))
    print("batch 20 frozen:", check_kit20_frozen(parts, last))
    print("arena pieces (architecture-arenas section 5, TARGET5):")
    for line in check_arenas5(parts):
        print("  " + line)
    print("weld simulation, batch 22 (flat faces at most 10% bent):")
    for line in check_weld5(parts):
        print("  " + line)
    print("batch 22 after the sheet-5 repack:", check_kit22_geometry(parts))
    print("arena sets (REVISION 2 section 4; block isles counted as Parts):")
    for line in arena_set_report(parts):
        print("  " + line)
    run1 = {k: r for k, r in rows.items() if KIT3_SINCE <= PIECES[k]["batch"] <= TOWN_FROZEN_UPTO}
    print("town kit run 1: %d pieces, %d meshes, %d triangles counted (one of each)" % (len(run1), sum(len(r["split"]) for r in run1.values()), sum(r["tris"] for r in run1.values())))

    before = png_bytes(ATLAS_PATH) if os.path.exists(ATLAS_PATH) else None
    atlas = paint_atlas()
    print("atlas proof:", prove_atlas(atlas, paint_atlas(FROZEN_CELLS)))
    sha = atlas_sha(atlas)
    if before is not None and sha == last.get("atlasSha1"):  # the pixels the last run saved: leave world_atlas.png alone
        print("atlas: world_atlas.png holds this atlas already (sha1 as the manifest records); not rewritten")
    else:
        sha = save_atlas(atlas)
    print("atlas file proof:", prove_png(before))
    print(f"atlas: {ATLAS_PX} px, {len(CELLS)} cells ({len(NEW_CELLS)} new), sha1 {sha}")
    for name, rect in NEW_CELLS.items():
        print(f"  new cell {name:<12} {rect}")
    used = sum(w * h for _, _, w, h in CELLS.values()) + sum((w + 2 * GUTTER) * (h + 2 * GUTTER) - w * h for _, _, w, h in CELLS.values())
    print("  sheet used, gutters included: %.1f%%" % (100.0 * used / ATLAS_PX ** 2))
    before2 = png_bytes(ATLAS2_PATH) if os.path.exists(ATLAS2_PATH) else None
    atlas2 = paint_atlas(CELLS2)
    sha2 = atlas_sha(atlas2)
    if before2 is not None and sha2 == last.get("atlas2Sha1"):
        print("atlas 2: world_atlas_2.png holds this sheet already (sha1 as the manifest records); not rewritten")
    else:
        save_atlas(atlas2, ATLAS2_PATH)
    used2 = sum((w + 2 * GUTTER) * (h + 2 * GUTTER) for _, _, w, h in CELLS2.values())
    print("atlas 2: %d px, %d cells, sha1 %s, sheet used (gutters included) %.1f%%" % (ATLAS_PX, len(CELLS2), sha2, 100.0 * used2 / ATLAS_PX ** 2))
    before3 = png_bytes(ATLAS3_PATH) if os.path.exists(ATLAS3_PATH) else None
    atlas3 = paint_atlas(CELLS3)
    sha3 = atlas_sha(atlas3)
    if before3 is not None and sha3 == last.get("atlas3Sha1"):
        print("atlas 3: world_atlas_3.png holds this sheet already (sha1 as the manifest records); not rewritten")
        print("atlas 3 proof:", prove_sheet3(atlas3, None))
    else:
        save_atlas(atlas3, ATLAS3_PATH)
        print("atlas 3 proof:", prove_sheet3(atlas3, before3))
    for name, rect in CELLS3.items():
        if name not in CELLS3_RUN1:
            print(f"  run-2 cell {name:<18} {rect}")
    used3 = sum((w + 2 * GUTTER) * (h + 2 * GUTTER) for _, _, w, h in CELLS3.values())
    print("atlas 3: %d px, %d cells, sha1 %s, sheet used (gutters included) %.1f%%" % (ATLAS_PX, len(CELLS3), sha3, 100.0 * used3 / ATLAS_PX ** 2))
    before4 = png_bytes(ATLAS4_PATH) if os.path.exists(ATLAS4_PATH) else None
    atlas4 = paint_atlas(CELLS4, gutter=GUTTER4)
    sha4 = atlas_sha(atlas4)
    if before4 is not None and sha4 == last.get("atlas4Sha1"):
        print("atlas 4: world_atlas_4.png holds this sheet already (sha1 as the manifest records); not rewritten")
    else:
        save_atlas(atlas4, ATLAS4_PATH)
    used4 = sum((w + 2 * GUTTER4) * (h + 2 * GUTTER4) for _, _, w, h in CELLS4.values())
    print("atlas 4: %d px, %d cells (%s), sha1 %s, sheet used (gutters included) %.1f%%, frozen at upload: %s" % (
        ATLAS_PX, len(CELLS4), ", ".join(CELLS4), sha4, 100.0 * used4 / ATLAS_PX ** 2, ", ".join(UPLOADED_CELLS4) or "none yet"))
    before5 = png_bytes(ATLAS5_PATH) if os.path.exists(ATLAS5_PATH) else None
    atlas5 = paint_atlas5()
    sha5 = atlas_sha(atlas5)
    if before5 is not None and sha5 == last.get("atlas5Sha1"):
        print("atlas 5: world_atlas_5.png holds this sheet already (sha1 as the manifest records); not rewritten")
    else:
        save_atlas(atlas5, ATLAS5_PATH)
    print("atlas 5 proof:", prove_sheet5(png_bytes(ATLAS5_PATH), before5))
    used5 = sum((w + 2 * GUTTER5) * (h + 2 * GUTTER5) for _, _, w, h in CELLS5.values())
    print("atlas 5: %d px, %d cells (%s), sha1 %s, sheet used (gutters included) %.1f%%, frozen at upload: %s" % (
        ATLAS5_PX, len(CELLS5), ", ".join(CELLS5), sha5, 100.0 * used5 / ATLAS5_PX ** 2, ", ".join(UPLOADED_CELLS5) or "none yet"))

    plain = bpy.data.materials.new("WorldAtlas")
    plain2 = bpy.data.materials.new("WorldAtlas2")
    plain3 = bpy.data.materials.new("WorldAtlas3")
    plain4 = bpy.data.materials.new("WorldAtlas4")
    plain5 = bpy.data.materials.new("WorldAtlas5")
    neon = bpy.data.materials.new("PaneNeon")
    objects = {}
    for key, (m, _) in parts.items():
        ob, _n = to_blender(m, neon if m.neon else {1: plain, 2: plain2, 3: plain3, 4: plain4, 5: plain5}[m.atlas])
        scene.collection.objects.link(ob)
        objects[key] = ob
    bpy.context.view_layer.update()
    batches, fixes = unchanged_since_last_run(parts, batches)
    written = export_fbx(objects, parts, batches, fixes)
    write_manifest(parts, sha, sha2, sha3, sha4, sha5)
    for name, keys in written.items():
        print(f"{name}: {len(keys)} meshes, {sum(parts[k][0].tris for k in keys)} triangles (panes included)")
    print("not rewritten: " + ", ".join(f"batch-{b}.fbx" for b in sorted({p['batch'] for p in PIECES.values()} - set(batches))))
    town = {k: r for k, r in rows.items() if PIECES[k]["batch"] >= KIT2_SINCE}
    print("town kit v2: %d pieces, %d meshes, %d triangles counted (one of each)" % (len(town), sum(len(r["split"]) for r in town.values()), sum(r["tris"] for r in town.values())))
    print("forge as placed:", write_forge_placement(parts))
    zones, placement_files = write_town_placements(parts)
    print("placements:", ", ".join(os.path.basename(p) for p in placement_files))
    total_tris = sum(t for _, t in zones.values())
    for zone, (n, t) in sorted(zones.items()):
        print("  %-15s %4d MeshParts %6d triangles (cap %d parts, %d triangles)" % (zone, n, t, ZONE_CAPS[zone][0], ZONE_CAPS[zone][1]))
    total_parts = sum(n for n, _ in zones.values())
    print("  town as placed: %d triangles of %d, %d kit MeshParts" % (total_tris, TOWN_TRIS_CAP, total_parts))
    if total_tris > TOWN_TRIS_CAP:
        raise RuntimeError("the town is over its triangle cap")
    glow = WRITE_TOWN_PLACEMENTS_GLOW
    print("  Glow lights as placed: %d of %d (%s); the showpieces' Spill lights: %d (%s)" % (sum(glow.values()), TOWN_GLOW_CAP, ", ".join("%s %d" % kv for kv in sorted(glow.items())),
          sum(WRITE_TOWN_PLACEMENTS_SPILL.values()), ", ".join("%s %d" % kv for kv in sorted(WRITE_TOWN_PLACEMENTS_SPILL.items()) if kv[1])))
    if sum(glow.values()) + sum(WRITE_TOWN_PLACEMENTS_SPILL.values()) > TOWN_GLOW_CAP:
        raise RuntimeError("the town is over its Glow cap")
    run2 = {k: r for k, r in rows.items() if PIECES[k]["batch"] > TOWN_FROZEN_UPTO}
    print("town kit run 2: %d pieces, %d meshes, %d triangles counted (one of each)" % (len(run2), sum(len(r["split"]) for r in run2.values()), sum(r["tris"] for r in run2.values())))

    meshes = filing_rows(parts)
    atlas_id, why = uploaded_atlas(sha)
    atlas2_id, why2 = uploaded_atlas2(sha2)
    atlas3_id, why3 = uploaded_atlas3(sha3)
    atlas4_id, why4 = uploaded_atlas4(sha4)
    atlas5_id, why5 = uploaded_atlas5(sha5)
    if not atlas2_id:  # the town kit cannot be filed before its sheet has an id; the chunk stays as the Gate B and phase-two kit
        meshes = [r for r in meshes if r["batch"] < KIT2_SINCE]
        print("filing chunk leaves out batches %d and later: %s" % (KIT2_SINCE, why2))
    elif not atlas3_id:  # a piece with any mesh on the third sheet waits for its id; the rest of the town kit files
        on3 = {r["piece"] for r in meshes if r.get("atlas") in (3, 4)}
        meshes = [r for r in meshes if r["piece"] not in on3]
        print("filing chunk leaves out %d pieces on world_atlas_3.png and _4.png: %s" % (len(on3), why3))
    if not atlas4_id:  # the Vault's showpieces wait for their sheet's id (the Game Master uploads it after Gate V)
        on4 = {r["piece"] for r in meshes if r.get("atlas") == 4}
        meshes = [r for r in meshes if r["piece"] not in on4]
        if on4:
            print("filing chunk leaves out %d pieces on world_atlas_4.png (%s): %s" % (len(on4), ", ".join(sorted(on4)), why4))
    if not atlas5_id:  # the match-map decor waits for its sheet's id (the Game Master uploads it after Gate M)
        on5 = {r["piece"] for r in meshes if r.get("atlas") == 5}
        meshes = [r for r in meshes if r["piece"] not in on5]
        if on5:
            print("filing chunk leaves out %d pieces on world_atlas_5.png (%s): %s" % (len(on5), ", ".join(sorted(on5)), why5))
    preview = os.environ.get("VW_WORLD_FILING_PREVIEW")
    if atlas_id:
        print("filing chunk:", write_filing_chunk(meshes, atlas_id, atlas2_id=atlas2_id, atlas3_id=atlas3_id, atlas4_id=atlas4_id, atlas5_id=atlas5_id))
    else:
        print("filing chunk NOT written: " + why)
        if preview:
            print("filing chunk preview (refuses to run):", write_filing_chunk(meshes, 0, preview))
    if os.environ.get("VW_WORLD_FILING_PREVIEW2"):  # review only: the chunk as it will be once sheets 2, 3 and 4 have ids
        print("filing chunk preview with the town kit (refuses to run):", write_filing_chunk(filing_rows(parts), 0, os.environ["VW_WORLD_FILING_PREVIEW2"], atlas2_id=0, atlas3_id=0, atlas4_id=0, atlas5_id=0))
    print("sky:", write_sky())
    print("vault shaft:", write_vault_shaft())

    if os.environ.get("VW_WORLD_NO_RENDER"):
        print("stills skipped")
        return
    atlas_image = bpy.data.images.load(ATLAS_PATH, check_existing=True)
    atlas_image.colorspace_settings.name = "sRGB"
    atlas_mat = still_material("WorldAtlasStill", image=atlas_image)
    atlas2_image = bpy.data.images.load(ATLAS2_PATH, check_existing=True)
    atlas2_image.colorspace_settings.name = "sRGB"
    atlas2_mat = still_material("WorldAtlas2Still", image=atlas2_image)
    atlas3_image = bpy.data.images.load(ATLAS3_PATH, check_existing=True)
    atlas3_image.colorspace_settings.name = "sRGB"
    atlas3_mat = still_material("WorldAtlas3Still", image=atlas3_image)
    atlas4_image = bpy.data.images.load(ATLAS4_PATH, check_existing=True)
    atlas4_image.colorspace_settings.name = "sRGB"
    atlas4_mat = still_material("WorldAtlas4Still", image=atlas4_image)
    atlas5_image = bpy.data.images.load(ATLAS5_PATH, check_existing=True)
    atlas5_image.colorspace_settings.name = "sRGB"
    atlas5_mat = still_material("WorldAtlas5Still", image=atlas5_image)
    neon_mats = {}
    for key, ob in objects.items():
        m = parts[key][0]
        ob.data.materials.clear()
        if m.neon:
            if m.neon_colour not in neon_mats:
                neon_mats[m.neon_colour] = still_material("Neon" + m.neon_colour, emission=(m.neon_colour, 1.4))
            ob.data.materials.append(neon_mats[m.neon_colour])
        else:
            ob.data.materials.append({1: atlas_mat, 2: atlas2_mat, 3: atlas3_mat, 4: atlas4_mat, 5: atlas5_mat}[m.atlas])
        scene.collection.objects.unlink(ob)
    # Default: the run-2 stills and sheet. The Gate S record (outside, inside, trees, sheet) and run 1's (plaza, classes,
    # sheet2, sheet3) are made again only on request.
    only = os.environ.get("VW_WORLD_ONLY", "")
    wanted = set(only.split(",")) if only else {"room1", "room2", "room3", "room4", "room5", "sheet4"}
    for name, fn in (("outside", gate_s_outside), ("inside", gate_s_inside), ("trees", gate_s_trees), ("plaza", town_plaza), ("classes", town_classes)):
        if name in wanted:
            for ob in list(scene.collection.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            print(name + ":", fn(scene, objects, parts))
    for tag, room in (("room1", "Shop"), ("room2", "Vault"), ("room3", "Locker"), ("room4", "Classes"), ("room5", "Library")):
        if tag in wanted:
            for ob in list(scene.collection.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            print(tag + ":", room_still(scene, objects, parts, room))
    weld_images = {1: atlas_image, 2: atlas2_image, 3: atlas3_image, 4: atlas4_image, 5: atlas5_image}
    if "vault" in wanted:  # the premium Vault: Gate V's stills and the motion strip, every mesh shaded as Roblox will
        print("vault:", vault_stills(scene, parts, weld_images, neon_mats))
    if "arenas" in wanted:  # Gate M: the seven arena-look stills and the two contact sheets (REVISION 2)
        files, support = arena_stills(scene, parts, weld_images, neon_mats)
        print("arenas:", ", ".join(os.path.basename(f) for f in files))
        for line in support:
            print("  seat: " + line)
    if "fixceiling" in wanted:  # T64: the re-cut ceiling as Roblox will shade it
        for ob in list(scene.collection.objects):
            bpy.data.objects.remove(ob, do_unlink=True)
        print("fixceiling:", fix_ceiling_still(scene, parts, weld_images, neon_mats))
    if "fixflat" in wanted:  # T66: the re-cut sign boards, door hood, kerbs and vault door as Roblox will shade them
        print("fixflat:", fix_flat_still(scene, parts, weld_images, neon_mats))
    flat_looks = os.environ.get("VW_WORLD_FLAT_LOOK")  # framing aid: "name:room:x,y,z:ax,ay,az|..." (room "-" outdoors), one draft sheet
    if flat_looks:
        shots = []
        for spec in flat_looks.split("|"):
            nm, room, cp, ap = spec.split(":")
            shots.append((nm, None if room == "-" else room, tuple(float(v) for v in cp.split(",")), tuple(float(v) for v in ap.split(","))))
        print("flat look:", fix_flat_still(scene, parts, weld_images, neon_mats, path=os.path.join(os.environ["VW_WORLD_LOOK_DIR"], "flat-look.png"), draft=True, shots=shots))
    fix_looks = os.environ.get("VW_WORLD_FIX_LOOK")  # framing aid: "nm:x,y,z:ax,ay,az|..." weld drafts of the Vault into VW_WORLD_LOOK_DIR
    if fix_looks:
        for spec in fix_looks.split("|"):
            nm, cp, ap = spec.split(":")
            for ob in list(scene.collection.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            c = tuple(float(v) for v in cp.split(","))
            a = tuple(float(v) for v in ap.split(","))
            print("fix look:", fix_ceiling_still(scene, parts, weld_images, neon_mats, cam=c, aim_at=a, path=os.path.join(os.environ["VW_WORLD_LOOK_DIR"], "fix-%s.png" % nm), draft=True))
    room_looks = os.environ.get("VW_WORLD_ROOM_LOOK")  # framing aid: "Room:nm:x,y,z:ax,ay,az|..." drafts into VW_WORLD_LOOK_DIR
    if room_looks:
        for spec in room_looks.split("|"):
            room, nm, cp, ap = spec.split(":")
            for ob in list(scene.collection.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            c = tuple(float(v) for v in cp.split(","))
            a = tuple(float(v) for v in ap.split(","))
            print("room look:", room_still(scene, objects, parts, room, cam=c, aim_at=a, path=os.path.join(os.environ["VW_WORLD_LOOK_DIR"], "room-%s.png" % nm), draft=True))
    looks = os.environ.get("VW_WORLD_LOOK")  # framing aid: "name:x,y,z:ax,ay,az|..." (Roblox studs), drafts into VW_WORLD_LOOK_DIR
    if looks:
        for spec in looks.split("|"):
            nm, cp, ap = spec.split(":")
            for ob in list(scene.collection.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            town_render_scene(scene, objects, parts, True)
            c = [float(v) for v in cp.split(",")]
            a = [float(v) for v in ap.split(",")]
            print("look:", town_still(scene, os.path.join(os.environ["VW_WORLD_LOOK_DIR"], "look-%s.png" % nm), rb_v(*c), rb_v(*a), True))
    for name, path, cols, keys in (
        ("sheet", "contact-sheet-town-1.png", 6, [k for k, p in PIECES.items() if KIT2_SINCE <= p["batch"] < KIT3_SINCE]),
        ("sheet2", "contact-sheet-town-2.png", 6, [k for k, p in PIECES.items() if p["batch"] == 13]),
        ("sheet3", "contact-sheet-town-3.png", 7, [k for k, p in PIECES.items() if 13 < p["batch"] <= TOWN_FROZEN_UPTO]),
        ("sheet4", "contact-sheet-town-4.png", 6, [k for k, p in PIECES.items() if p["batch"] > TOWN_FROZEN_UPTO]),
    ):
        if name in wanted:
            for ob in list(scene.collection.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            print(name + ":", contact_sheet(scene, objects, parts, os.path.join(OUT, path), cols=cols, keys=keys))
    if not os.environ.get("VW_WORLD_RENDER_PHASE2"):  # the phase-two record: made again only on request
        return
    for ob in list(scene.collection.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    if os.environ.get("VW_WORLD_RENDER_OLD"):
        print("still:", kit_still(scene, objects, parts, os.path.join(OUT, "kit-still-1.png")))
        blend = os.path.join(OUT, "kit_still.blend")  # style_check.blend stays the step-1 record
        if os.path.exists(blend):
            os.remove(blend)
        bpy.ops.wm.save_as_mainfile(filepath=blend, copy=True, check_existing=False)
        print("saved:", blend)
        print("sheet:", contact_sheet(scene, objects, parts, os.path.join(OUT, "contact-sheet-1.png"), keys=[k for k, p in PIECES.items() if p["batch"] < NEW_KEYS_SINCE]))
        for ob in list(scene.collection.objects):
            scene.collection.objects.unlink(ob)
    print("statues:", statues_still(scene, objects, parts, os.path.join(OUT, "statues-still-1.png")))
    print("sheet:", contact_sheet(scene, objects, parts, os.path.join(OUT, "contact-sheet-2.png"), cols=7, keys=[k for k, p in PIECES.items() if p["batch"] >= NEW_KEYS_SINCE]))


if __name__ == "__main__":
    main()
