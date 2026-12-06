"""VoxelWars wearables, Release 2 "Wardrobe" (Part B Slice 10): hats, capes with drape, outfit sets, as kitlib recipes.

Run headless (never the Blender MCP GUI, never Studio):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python-exit-code 1 \\
      --python tools/kit/make_wear.py -- \\
      [--family hats|capes|outfits|all] [--only <group or key,...> [--merge]] [--stills] [--draft] [--out <folder>] [--body <class>]
      [--boxes-only]
  (--python-exit-code 1 before --python: without it Blender exits 0 on a Python traceback. The tool also turns any
  unexpected error into exit 7 itself.)

Output (art/kit/wear/<family>/ unless --out names another folder; nothing else is written):
  wear_<family>_<n>.png         1024 x 1024 sheets: a hat or a cape is one 512 cell (4 a sheet), an outfit set one 1024 sheet
  wear-<family>.fbx             every piece a mesh named its key, in the export pose (as gear-2.fbx: Roblox (X, Y, Z) is
                                Blender (X, -Z, Y), the seat at the origin); faces of a glow component split to <key>_Glow
                                (Neon in Studio)
  wear-<family>-manifest.json   per piece { key, kind, group, slot, part, offset, size, centre, tris, target, rarity, glowShare,
                                sheet, cell, digest, components [{name, role, glow, anim, matchYield}], drape (capes: row pivots,
                                lengths and widths for the sway), name, pool, direction, cls/classId, skin, kitOutfit,
                                source {kind Chest|ClassKit|Bundle|Pack, only, crates, productOnly, product, packKey,
                                classId, status} (see source_of) }; items {<group>: {png, fbx, size, pngSha1, pixelSha1,
                                meshes, pxPerStudMin, pass}}; meshBoxes {<mesh>: {size, centre}} (every exported mesh's box in
                                the seat frame, the frame Studio files it in: Slice 10 decision 4); sheetsLag after a --merge
  wear-<family>-checks.json    check 16 (clean geometry), budgets (hat 1,500, cape 1,000, outfit set 3,800 triangles), the glow
                                steps (Epic 4%, Legendary 8%, Mythic 12% of the visible area; none below Epic), texels, weld,
                                sources (every pool resolves; a chest row's rarity is one its chest rolls; a Kit outfit only
                                in its own class's Kit), frozen files before and after
  stills/<group>-<view>.png, wear-<family>-contact.png   with --stills, on a class body (--body, default Brawler):
                                hats: a front and a back head close-up, the card camera, the voxel original
                                capes: back three-quarter, side, sway frames both ways (bend: one skinned mesh; hinge: rigid
                                rows), the voxel original
                                outfits: front and back; with --family all also a hub view with a hat and a cape, and match
                                views with the class gear over the outfit (art/gear/gear.blend, read only)

The roster is WEAR: one row a piece, (key, kind, group, slot, offset, box, centre, tris target, hides hair, rarity, voxel
original, recipe). A recipe fn(P, group) registers its materials (kitlib.paint.mat / metal) and builds named components with
roles in the frame of the part it rides on (kitlib.geom; Config.Character.Rig axes: +X the character's right, +Y up, -Z its
front), as tools/models/make_gear.py's pieces; the run moves the seat (the offset) to the origin. Rows of one group share a
cell: a hat or a cape is its own group; an outfit set's five pieces (Torso, ArmL, ArmR, LegL, LegR) are one group. A
component with glow=True is the rarity glow (Neon): its visible share is checked against GLOW_CAP. anim="..." names the
Mythic tier's one animated element. In a class match an outfit piece on a part that carries class gear hides (the match
views draw that rule; match_yield, a per-accent variant, is kept in the code but no W0 row uses it).

Capes. drape_rows() gives points down the cape's centre line, from the cape joint (MetaConfig Cosmetics.CapeJointC0, the
top-back of the torso) down and out to the hem. pleat_rows() lays each row as n pleat strips (a zigzag whose depth grows
toward the hem; each strip runs past its neighbours and each row under the next, so a bend never opens a crack) and records
the row pivots in P.drape and the solids of each row in P.row_solids. Two motions are drawn for W0: bend() (one skinned mesh:
every vertex turns about X round the joint by amp * (depth / length) ** 1.6) and hinge() (rigid rows on hinges at their
pivots, each row turned by the same curve at its middle). +amp swings the hem back, away from the body.

Status: W0 round 2 (2026-11-10, after Aiden's answers in reports/v1/wardrobe-art/w0-spec.md section 11). Hats are all
Storybook (B): the five W0B remakes and the W1 hats (Prism Halo's crystals export as <key>_Spin, the turning MeshPart).
Capes move on hinged rows (B): every cape exports as <key> (collar) and <key>_Row1..5 (+ _Glow), each row's origin on its
hinge pivot (manifest "hinged"). Outfits are one closed garment per class, W1_Outfit_<Class>_<Skin>_<Piece> (CLASS_OUTFITS),
checked by coverage, gearclear and poseclip against that class's frozen gear (outfit_checks). Every item also exports as its
own image and FBX under <family>/items/ (one 512 image a hat or cape, one 1024 an outfit). The round-1 A hats and all
round-1 outfit sets are retired (is_retired; --with-retired rebuilds them; their output files are kept). Extra switches:
--no-outfit-checks, --coarse (every second frame, for quick iteration; a real run samples every frame). Nothing here touches
Studio, src-mirror, uploads or the class gear (its sheets, FBX and .blend are in the frozen set and only read).

Slice 10 (A2; reports/v1/roblox-architect-wardrobe-s10.md decisions 3 and 4). The upload set is the item images and item FBX.
  --boxes-only   geometry only, for whole families (build_wear, export_parts, hinged_parts: no paint, renders or outfit
                 checks). It writes into each manifest meshBoxes and items[g].pixelSha1 (the item image's pixels, read from
                 disk) and nothing else. It refuses, writing nothing (exit 6), unless for every family: the manifest
                 re-serialised without the two fields is the file on disk byte for byte; the pieces, their order and their
                 triangles are the manifest's; every mesh list is pieces[].meshes; every piece's union of mesh boxes is its
                 size and centre within 0.001; every item PNG still has its pngSha1; every sheet's pixels read back to its
                 pixelSha1 (the reader agrees with the painter, so pixelSha1 is what a full run hashes); every item FBX on disk
                 holds exactly its meshes, at their boxes within 0.001. It prints the hinge-face gap of every cape row
                 (decision 10: RowN's pivot against RowN's top face and Z extent, Theme.KitArt.HingeTolerance 0.05); a row
                 outside it is reported (make_filing refuses it), not refused here.
  Every manifest write carries meshBoxes and items[g].pixelSha1, in fixed places (with_wear_fields).
  --only         with the default output refuses (exit 5, nothing written) unless --merge or --out <folder> is given.
  --only <group,...> --merge   keeps each group's cell and sheet number from the manifest, writes only items/<group>.png
                 and .fbx, replaces only that group's rows in the manifest (pieces, cells, items, layouts, meshBoxes) and the
                 checks file (and only its coverage renders), recomputes every pass and the summary, never writes a sheet or
                 the family FBX, and records "sheetsLag": [<group>, ...]: a later full-family run refreshes the sheets and
                 clears it. It refuses (exit 5) a group the manifest does not hold, a manifest without meshBoxes, and
                 --stills, --draft, --coarse, --no-outfit-checks, --with-retired.
  The freeze: every top-level entry of art/kit/wear/uploaded-wear.json (decision 3's schema) whose "file" is an item image
  this run writes ("retired" and "note" skipped) is frozen by its pixel sha1 ("sha1"): a change stops the run before it
  writes anything (exit 4). Paths are compared resolved (absolute, links followed, case folded), so a relative or
  differently spelled --out is the same folder. It fails closed (exit 4, nothing written) on an entry it cannot verify: one
  with no sha1, and (writing into art/kit/wear) an entry keyed by one of this run's groups that names no file or another
  file, or is not an entry object (a bare id, null). A run that writes more than one family first builds and paints every
  later family whose freeze could stop it (into art/kit/wear, an entry keyed by one of its groups; anywhere, a frozen file
  in its items folder) and checks its freeze, before the first family writes (a pre-check: no pixel change, no stop; after
  the uploads it costs that paint time). The sheets and the family FBX have no entry: they are working files.
  Switches are checked before anything is built: an unknown switch, a value switch with no value or a blank one, an --only
  of commas alone, and an --only name that no family of the run builds (a typo, another family, a retired group without
  --with-retired) refuse (exit 5).
  Each manifest and checks file is written through a sibling .part file and os.replace; --boxes-only stages all its
  manifests before it replaces any.
  Exit codes: 2 a check failed or the frozen gear changed, 3 check 16, 4 the freeze, 5 a refused switch, 6 --boxes-only,
  7 an unexpected error (Blender alone would exit 0; files the run wrote before it are not proven).
"""
import copy
import json
import math
import os
import re
import sys
import time

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
KIT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, KIT_DIR)
import kitlib  # noqa: E402
from kitlib.rig import CF, GAME, HALVES, Poser, cape_cut, import_module, parse_inputs, parse_rig, rb_to_bl, side_of  # noqa: E402
from kitlib.geom import (  # noqa: E402
    Piece, _GROUP, _basis, convex, fc, gap_for, new_group, abox, arcbar, blob, box_ring, comp, edge_flags, frustum, head_ring, limb_band, lobe, obox, plate, poly_area, prism,
    rivet, rod, rot_x, rot_y, rot_z, rounded_cap, seat_verts, bounds, strap, stud, buckle, belt_ring, trim_buried, trim_to_part,
)
from kitlib.uv import card_facing, layout_class  # noqa: E402
from kitlib.paint import (  # noqa: E402
    DILATE_PX, MATS, aa, bake_ao, dilate, edge_maps, fbm2, hx, load_png, mat, metal, mixc, paint_cell, pixels_sha, planar, raster_cell,
    save_png, sd_box, sd_circle, sd_seg, sstep, vnoise2, emblem_decal,
)
from kitlib.export import export_fbx, atlas_material, frozen_hashes, piece_digest, sha1_file, to_object  # noqa: E402
from kitlib.checks import apply4, box_depth, box_samples, check_clean, check_texels, check_weld, solids_depth, solids_world, tri_samples  # noqa: E402
from kitlib.paint import de2000, srgb_lab  # noqa: E402
from kitlib.stage import Stage, sheet  # noqa: E402

ART = os.path.join(GAME, "art")
OUT_ROOT = os.path.join(ART, "kit", "wear")
MAKE_ATLAS = os.path.join(GAME, "tools", "models", "make_atlas.py")
UPLOADED = os.path.join(OUT_ROOT, "uploaded-wear.json")  # item images uploaded after Aiden's gate: frozen from then on
BOX_TOL = 0.001  # --boxes-only: a piece's union of mesh boxes against its manifest size and centre; the FBX on disk likewise
HINGE_TOL = 0.05  # Theme.KitArt.HingeTolerance (Slice 10 decision 10): the 0.04 row overlap of w0-spec.md:62 plus 0.01
GEAR_BLEND = os.path.join(ART, "gear", "gear.blend")  # the class gear, read only (match views)
GEAR_MANIFEST = os.path.join(ART, "gear", "gear-manifest.json")

CLASS_ORDER = ["Brawler", "Builder", "Miner", "Scout", "Knight", "Forager", "Medic", "Tank"]  # the bodies (parse_inputs checks it)
FAMILIES = {"hats": ("Hat",), "capes": ("Cape",), "outfits": ("Outfit",)}
FAMILY_CELL = {"hats": 512, "capes": 512, "outfits": 1024}
KIND_TRIS = {"Hat": 1500, "Cape": 1000, "Outfit": 3800}  # Part B budgets; an outfit's cap is its whole set's
GLOW_CAP = {"Common": 0.0, "Uncommon": 0.0, "Rare": 0.0, "Epic": 0.04, "Legendary": 0.08, "Mythic": 0.12}
SLOTS = {"Head": "Head", "Back": "Torso", "Torso": "Torso", "ArmL": "Left Arm", "ArmR": "Right Arm", "LegL": "Left Leg", "LegR": "Right Leg"}
CAPE_JOINT = (0.0, 1.125, 0.47)  # MetaConfig Cosmetics.CapeJointC0, the top-back of the torso
HAT_SEAT = (0.0, 0.75, 0.0)  # the top of the head (Theme.Worn.Head: a hat's base centre in the head's frame)
VIEWS = {"Hat": "card", "Cape": "back", "Outfit": "front"}  # which camera's faces get the card texel density
SWAY = (-6, 20, 60)  # sway frames (the hem's direction, degrees): settling forward, walking, running
WARM_BG = (0.43, 0.35, 0.28)  # the stills' ground: the dressing room's warm room (Aiden's pick A on its board)
# Only what this tool could clobber (art/anim is read here and edited by other sessions)
WEAR_FROZEN = [
    ("art/gear", r"^(gear_atlas_[12]\.png|gear-2\.fbx|gear\.blend|gear-manifest\.json)$"),
    ("art/models", r"^batch-\d+\.fbx$"),
    ("art/icons", r"^(atlas-v\d\.png|icons-v\d\.json)$"),
    ("art/world", r"^(world_atlas(_\d)?\.png|batch-\d+\.fbx)$"),
]
CACHE = {}  # family -> (pieces, sheet paths): the hub and match views of a later family dress with an earlier one's pieces
WRITTEN = []  # families this run has started writing (a freeze stop names them; with the pre-check it should never have any)


# ─── Paint helpers (decals in the part frame or the chart) ───────────────────


def over(*layers):
    """Several decals as one: each (rgb, alpha) composited over the ones before."""
    def f(X):
        n = len(X["pos"])
        rgb, a = np.zeros((n, 3)), np.zeros(n)
        for fn in layers:
            r, al = fn(X)
            na = a + al * (1 - a)
            w = np.where(na > 1e-6, al / np.maximum(na, 1e-6), 0.0)
            rgb = rgb * (1 - w[:, None]) + r * w[:, None]
            a = na
        return rgb, a
    return f


def ribs(colour, period=0.07, width=0.022, alpha=0.45, axis=0):
    """Knit ribs: soft darker lines across a chart axis (walls: axis 0 runs round, so the ribs stand upright)."""
    c = hx(colour)

    def f(X):
        u = X["uvc"][:, axis]
        d = np.abs(((u / period) % 1.0) - 0.5) * period
        return np.repeat(c[None, :], len(u), 0), aa(d - width / 2, 0.008) * alpha
    return f


def speckle(colour, scale=60.0, cut=0.72, alpha=0.6, seed=3):
    c = hx(colour)

    def f(X):
        u, v = X["uvc"][:, 0], X["uvc"][:, 1]
        n = vnoise2(u * scale, v * scale, seed)
        return np.repeat(c[None, :], len(u), 0), np.clip((n - cut) / (1 - cut), 0, 1) * alpha
    return f


def grad_y(stops, y0, y1):
    """Colour by height in the part frame: stops [(t, hex)], t 0 at y0, 1 at y1."""
    cols = [(t, hx(c)) for t, c in stops]

    def f(X):
        t = np.clip((X["pos"][:, 1] - y0) / (y1 - y0), 0, 1)
        out = np.repeat(cols[0][1][None, :], len(t), 0)
        for (ta, ca), (tb, cb) in zip(cols, cols[1:]):
            k = np.clip((t - ta) / max(tb - ta, 1e-6), 0, 1)[:, None]
            sel = (t >= ta)[:, None]
            out = np.where(sel, ca + (cb - ca) * k, out)
        return out, np.ones(len(t))
    return f


def band_y(colour, y0, y1, alpha=1.0, soft=0.006):
    c = hx(colour)

    def f(X):
        y = X["pos"][:, 1]
        a = np.clip(np.minimum(y - y0, y1 - y) / soft + 0.5, 0, 1) * alpha
        return np.repeat(c[None, :], len(y), 0), a
    return f


def dashes_y(colour, y, along=0, period=0.08, on=0.05, width=0.009, alpha=0.95):
    """A painted stitch row at height y (dashes along x or z)."""
    c = hx(colour)

    def f(X):
        p = X["pos"]
        t = p[:, 0] if along == 0 else p[:, 2]
        a = (np.abs(p[:, 1] - y) < width) & ((np.abs(t) % period) < on)
        return np.repeat(c[None, :], len(t), 0), a.astype(float) * alpha
    return f


def cells_hash(i, j, seed):
    h = np.sin(i * 127.1 + j * 311.7 + seed * 74.7) * 43758.5453
    return h - np.floor(h)


def starfield(colours, cell=0.08, density=0.35, r=0.016, seed=5, plane=None):
    """Small round stars: a star point in some cells of a 3D grid in the part frame; a surface shows the ones it passes
    near, so every face (walls, tops, a brim) gets the same scatter."""
    cs = [hx(c) for c in colours]

    def f(X):
        p = X["pos"] / cell
        i, j, k_ = np.floor(p[:, 0]), np.floor(p[:, 1]), np.floor(p[:, 2])
        hh = cells_hash(i + 17.0 * k_, j - 5.0 * k_, seed)
        o = np.stack([cells_hash(i, j + 3.0 * k_, seed + q) * 0.6 + 0.2 for q in (1, 2, 3)], 1)
        d = np.linalg.norm(p - np.stack([i, j, k_], 1) - o, axis=1) * cell
        rr = r * (0.6 + 0.8 * cells_hash(i - k_, j, seed + 4))
        al = aa(d - rr, 0.006) * (hh < density)
        kk = (cells_hash(i, j - k_, seed + 5) * len(cs)).astype(int) % len(cs)
        return np.stack(cs)[kk], al
    return f


def plaid(base_dark, line_a, line_b, period=0.34, wa=0.07, wb=0.018, plane=(0, 1)):
    """A woven check in part-frame coordinates: broad dark bands and thin bright lines both ways."""
    d, la, lb = hx(base_dark), hx(line_a), hx(line_b)

    def f(X):
        p = X["pos"]
        out = np.zeros((len(p), 3))
        al = np.zeros(len(p))
        for ax in plane:
            q = (p[:, ax] / period) % 1.0 * period
            broad = (q < wa * 2).astype(float) * 0.55
            thin_a = (np.abs(q - period * 0.62) < wb / 2).astype(float)
            thin_b = (np.abs(q - period * 0.80) < wb / 2).astype(float)
            for c_, m_ in ((d, broad), (la, thin_a * 0.9), (lb, thin_b * 0.8)):
                na = al + m_ * (1 - al)
                w = np.where(na > 1e-6, m_ / np.maximum(na, 1e-6), 0.0)
                out = out * (1 - w[:, None]) + c_[None, :] * w[:, None]
                al = na
        return out, al
    return f


def scales(dark, light, sx=0.16, sy=0.11, plane=(0, 1)):
    """Overlapping scales (rows offset half a scale): a dark rim and a light lip on each."""
    dk, lt = hx(dark), hx(light)

    def f(X):
        p = X["pos"]
        a, b = p[:, plane[0]] / sx, -p[:, plane[1]] / sy
        j = np.floor(b)
        a2 = a + 0.5 * (j % 2)
        i = np.floor(a2)
        s, t = a2 - i - 0.5, b - j
        r = np.hypot(s, t * (sy / sx) * 1.0)
        rim = aa(np.abs(r - 0.5) * sx - 0.008, 0.006)
        lip = aa(np.abs(r - 0.38) * sx - 0.006, 0.008) * (t > 0.2)
        rgb = np.where((rim > lip)[:, None], dk[None, :], lt[None, :])
        return rgb, np.maximum(rim * 0.7, lip * 0.45)
    return f


def leaf_sd(s, t):
    body = np.hypot(s / 0.26, t / 0.44) - 1.0
    return np.minimum(body * 0.2, sd_seg(s, t, 0.0, -0.44, 0.0, -0.56, 0.03))


def scattered(shape, colours, cell=0.38, density=0.35, size=0.16, seed=9, plane=(0, 1)):
    """A painted shape (a leaf) scattered by cell, turned at random."""
    cs = [hx(c) for c in colours]

    def f(X):
        p = X["pos"]
        a, b = p[:, plane[0]] / cell, p[:, plane[1]] / cell
        i, j = np.floor(a), np.floor(b)
        on = cells_hash(i, j, seed) < density
        ang = cells_hash(i, j, seed + 1) * math.tau
        ox, oy = cells_hash(i, j, seed + 2) * 0.5 + 0.25, cells_hash(i, j, seed + 3) * 0.5 + 0.25
        ls, lt = (a - i - ox) * cell / size, (b - j - oy) * cell / size
        ca, sa = np.cos(ang), np.sin(ang)
        s, t = ls * ca + lt * sa, -ls * sa + lt * ca
        al = aa(shape(s, t), 0.04) * on
        k = (cells_hash(i, j, seed + 4) * len(cs)).astype(int) % len(cs)
        rgb = np.stack(cs)[k]
        return rgb, al * 0.92
    return f


def masked(fn, test):
    """fn's decal only where test(X) holds."""
    def f(X):
        rgb, a = fn(X)
        return rgb, a * test(X).astype(float)
    return f


# ─── Shapes shared by wearables ──────────────────────────────────────────────


def drape_rows(length=3.0, top_w=1.62, bottom_w=2.05, flare=0.32, rows=5, joint=CAPE_JOINT, clear=0.02):
    """Points down a cape's centre line and its width there: from the joint down, out behind by flare at the hem."""
    out = []
    for i in range(rows + 1):
        t = i / rows
        out.append((Vector((0.0, joint[1] - length * t, joint[2] + clear + flare * t ** 1.4)), top_w + (bottom_w - top_w) * t))
    return out


PLEAT_N, PLEAT_K = 4, 0.04  # pleat strips a row; pleat depth per stud of cape width (so every strip is exactly planar)


def pleat_rows(P, rows, n=PLEAT_N, k=PLEAT_K, t=0.05, ext=0.012, under=0.04):
    """One row of n pleat strips per drape row: a zigzag whose odd edges stand k x the row's width out behind. Depth
    proportional to width keeps each strip planar, so neighbours meet edge to edge; ext (just past the fold notch) and
    `under` (each row under the next) close every crack in a bend. Records P.drape (pivot, length, widths) and
    P.row_solids."""
    nr = len(rows) - 1
    P.drape, P.row_solids, P.drape_rows, P.pleat = [], [], rows, (n, k)
    for i in range(nr):
        (a, wa), (b, wb) = rows[i], rows[i + 1]
        L = (b - a).length
        ev = (b - a).normalized()
        down = under if i < nr - 1 else 0.0
        b2 = b + ev * down
        wb2 = wb + (wb - wa) * down / L
        outn = Vector((-1.0, 0.0, 0.0)).cross(ev).normalized()
        s0 = len(P.solids)

        def corner(c, w, j):
            return c + Vector((-w / 2 + w * j / n, 0.0, 0.0)) + outn * (k * w if j % 2 else 0.0)
        for j in range(n):
            A, B = corner(a, wa, j), corner(a, wa, j + 1)
            C, D = corner(b2, wb2, j), corner(b2, wb2, j + 1)
            eu = (B - A).normalized()
            nn = eu.cross(C - A).normalized()
            evo = nn.cross(eu).normalized()

            def uv(p):
                return ((p - A).dot(eu), (p - A).dot(evo))
            (ub, vb), (uc, vc), (ud, vd) = uv(B), uv(C), uv(D)
            e0 = ext if j > 0 else 0.0
            e1 = ext if j < n - 1 else 0.0
            plate(P, A, eu, C - A, [(-e0, 0.0), (ub + e1, vb), (ud + e1, vd), (uc - e0, vc)], -t / 2, t / 2)
        P.row_solids.append(list(range(s0, len(P.solids))))
        P.drape.append({"row": i, "pivot": [round(float(c), 4) for c in a], "length": round(L, 4), "width": [round(wa, 4), round(wb, 4)]})


def row_frame(rows, i):
    (a, wa), (b, wb) = rows[i], rows[i + 1]
    ev = (b - a).normalized()
    return a, ev, Vector((-1.0, 0.0, 0.0)).cross(ev).normalized(), (b - a).length, wa, wb


def surf_lift(rows, i, x, s, n=PLEAT_N, k=PLEAT_K):
    """How far the pleated outside stands out at (x, s) of row i: the zigzag's depth there (0 in a valley)."""
    _a, _ev, _nn, L, wa, wb = row_frame(rows, i)
    w = wa + (wb - wa) * min(max(s / L, 0.0), 1.0)
    u = (x + w / 2) / (w / n)
    return k * w * (1.0 - abs((u % 2.0) - 1.0))


def on_row(rows, i, x, s, t=0.025, lift=None, span=0.0):
    """A point on the outside of drape row i: x across (the character's right +), s down the row. lift None follows the
    pleats: the highest point of the cloth within span either side (a flat patch laid there rests on the folds)."""
    a, ev, n, _L, _wa, _wb = row_frame(rows, i)
    if lift is None:
        lift = max(surf_lift(rows, i, x + d, s) for d in np.linspace(-span, span, 7)) - (0.004 if span else 0.0)
    return a + Vector((x, 0.0, 0.0)) + ev * s + n * (t + lift), ev, n


def strip_frame(rows, i, x, s, n=PLEAT_N, k=PLEAT_K, t=0.025):
    """The pleat strip under (x, s) of row i: the point on its outside there and its axes (e_u toward the character's
    left, e_v down the strip, e_u x e_v its outward normal), so a small patch lies flat on the fold."""
    a, ev, outn, L, wa, wb = row_frame(rows, i)
    b = rows[i + 1][0]
    w = wa + (wb - wa) * min(max(s / L, 0.0), 1.0)
    u = (x + w / 2) / (w / n)
    j = min(n - 1, max(0, int(math.floor(u))))

    def corner(c, w_, jj):
        return c + Vector((-w_ / 2 + w_ * jj / n, 0.0, 0.0)) + outn * (k * w_ if jj % 2 else 0.0)
    A, B, C = corner(a, wa, j), corner(a, wa, j + 1), corner(b, wb, j)
    across = (B - A).normalized()
    nn = across.cross(C - A).normalized()
    down = nn.cross(across).normalized()
    cs = a + ev * s
    p0, p1 = corner(cs, w, j), corner(cs, w, j + 1)
    pm = p0 + (p1 - p0) * (u - j)
    return pm - nn * t, -across, down, -nn


def patch(P, rows, i, x, s, outline, ang=0.0, t0=-0.006, t1=0.02, bevel=0.0):
    """A small flat patch (outline (u, v): u toward the character's left, v down) on the strip under (x, s), turned ang
    degrees in its plane."""
    p, eu, ev, _n = strip_frame(rows, i, x, s)
    a = math.radians(ang)
    ol = [(math.cos(a) * u - math.sin(a) * v, math.sin(a) * u + math.cos(a) * v) for u, v in outline]
    plate(P, p, eu, ev, ol, t0, t1, bevel=bevel)


def cape_point(rows, x, y, span=0.0):
    """The row, and the point on its pleated outside, at x and part-frame height y."""
    for i in range(len(rows) - 1):
        if rows[i + 1][0].y <= y or i == len(rows) - 2:
            a, b = rows[i][0], rows[i + 1][0]
            s = (a.y - y) / max(a.y - b.y, 1e-6) * (b - a).length
            return (i,) + on_row(rows, i, x, s, span=span)
    raise RuntimeError("cape_point")


def applique(P, rows, i, x, s, outline, t0=-0.006, t1=0.02, lift=None, bevel=0.0):
    """A flat patch on the outside of row i; outline (u, v): u toward the character's left, v down the row."""
    p, ev, n = on_row(rows, i, x, s, lift=lift)
    plate(P, p, Vector((-1.0, 0.0, 0.0)), ev, outline, t0, t1, bevel=bevel)


def sparkle(P, at, e_u, e_v, size=0.10, w=0.032, t0=-0.006, t1=0.016):
    """A four-point star: two crossing diamonds lying on a surface (e_u x e_v its outward normal)."""
    plate(P, at, e_u, e_v, [(0.0, -size), (w, 0.0), (0.0, size), (-w, 0.0)], t0, t1)
    plate(P, at, e_u, e_v, [(-size * 0.75, 0.0), (0.0, -w), (size * 0.75, 0.0), (0.0, w)], t0, t1 * 0.9)


def cone(P, c0, c1, r0, r1, sides=12, caps=(True, True), phase=0.0):
    """A round tapering solid from c0 (radius r0) to c1 (radius r1): one smooth group, so it shades round."""
    c0, c1 = Vector(c0), Vector(c1)
    ax = c1 - c0
    L = ax.length
    ax.normalize()
    e1 = _basis(ax)[0]
    e2 = ax.cross(e1).normalized()
    grp = new_group()
    faces = []
    for k in range(sides):
        a = phase + math.tau * k / sides
        d = e1 * math.cos(a) + e2 * math.sin(a)
        faces.append(fc((d * L + ax * (r0 - r1)).normalized(), c0 + d * r0, rank=12, k=0, group=grp))
    faces.append(fc(-ax, c0, rank=10, skip=not caps[0]))
    faces.append(fc(ax, c1, rank=10, skip=not caps[1]))
    return convex(P, faces, gap=gap_for(min(r1, L / 2)))


def crystal(P, base, axis, r, h_body, h_tip, sides=6, phase=0.0):
    """A cut crystal: an n-sided prism from base along axis (h_body tall, apothem r) and, as a second solid set into its
    top, a faceted point h_tip high ending in a small table. Hard facets (no smooth group). Two solids, because six
    facets clipped against six sides in one solid leave corners Roblox's weld merges (their normals bend)."""
    base, ax = Vector(base), Vector(axis).normalized()
    e1 = _basis(ax)[0]
    e2 = ax.cross(e1).normalized()
    top = base + ax * h_body
    body = [fc(-ax, base, rank=12), fc(ax, top, rank=12)]
    tip = [fc(-ax, top - ax * 0.004, rank=12), fc(ax, top + ax * (h_tip * 0.86), rank=12)]
    for k in range(sides):
        a = phase + math.tau * k / sides
        d = e1 * math.cos(a) + e2 * math.sin(a)
        body.append(fc(d, base + d * r, rank=10))
        tip.append(fc((d * h_tip + ax * r * 0.97).normalized(), top + d * r * 0.97, rank=10))
    convex(P, body, gap=gap_for(min(r, h_body / 2)))
    if h_tip > 0:
        convex(P, tip, gap=gap_for(min(r, h_tip / 2)))


def ring_bar(P, c, R, r, y, segs=16, sides=6):
    """A round bar bent into a full horizontal circle of radius R at height y about c (a halo's carrier ring)."""
    c = Vector(c)
    for i in range(segs):
        a0, a1 = math.tau * i / segs, math.tau * (i + 1) / segs
        p0 = c + Vector((R * math.cos(a0), y, R * math.sin(a0)))
        p1 = c + Vector((R * math.cos(a1), y, R * math.sin(a1)))
        rod(P, p0, p1, r, sides=sides, extend=r * 0.6, ref=(0, 1, 0))


def inner_sign(part):
    return 1.0 if part.startswith("Left") else -1.0  # the x sign of a limb's inner face


def limb_flare(P, part, y0, y1, out0, out1, inner=0.02, bevel=0.03):
    """A closed flared tube round a limb: out0 proud at y0, out1 at y1 (a bell cuff, a flared trouser, a folded boot top)."""
    s = inner_sign(part)

    def b(o):
        return (-0.375 - (o if s > 0 else inner), 0.375 + (inner if s > 0 else o), -0.375 - o, 0.375 + o)
    return frustum(P, y0, y1, b(out0), b(out1), skip=(), bevel=bevel, arm=part if "Arm" in part else None)


def round_sleeve(P, part, y0, y1, r0, r1, sides=12):
    """A round tube round an arm from y0 (radius r0) to y1 (r1): at least 0.54 holds the square arm inside, so the sleeve
    reads as cloth, not a box."""
    return cone(P, (0.0, y0, 0.0), (0.0, y1, 0.0), r0, r1, sides=sides, phase=math.pi / sides)


def round_puff(P, part, y0, y1, r_max, r_rest=0.555):
    ym = (y0 + y1) / 2
    round_sleeve(P, part, y0, ym + 0.01, r_rest, r_max)
    round_sleeve(P, part, ym - 0.01, y1, r_max, r_rest)


def rounded_band(P, y0, y1, half, rs):
    """A band round the head with round corners (a slice of a rounded box): half its half width, rs the corner radius."""
    return rounded_cap(P, Vector((-half, y0 - 0.5, -half)), Vector((half, y1 + 0.5, half)), 0.05,
                       cuts=(((0, -1, 0), (0, y0, 0), False), ((0, 1, 0), (0, y1, 0), False)), r_side=rs)


def puff(P, part, y0, y1, bulge, rest=0.035, inner=0.02):
    """A puffed sleeve or a gathered roll: two flares meeting at the widest point."""
    ym = (y0 + y1) / 2
    limb_flare(P, part, y0, ym + 0.012, rest, bulge, inner, bevel=0.04)
    limb_flare(P, part, ym - 0.012, y1, bulge, rest, inner, bevel=0.04)


def pleat_panel(P, c0, across, down, out, w0, w1, L, n=3, k=0.035, t=0.04, ext=0.012):
    """A pleated cloth panel hanging from the line through c0 along `across`, L down `down`, w0 wide at the top and w1 at
    the hem; the odd fold edges stand k x the width out along `out`. Depth proportional to width keeps each strip planar."""
    across, down = Vector(across).normalized(), Vector(down).normalized()
    out = Vector(out)
    out = (out - down * out.dot(down) - across * out.dot(across)).normalized()
    c0 = Vector(c0)
    c1 = c0 + down * L

    def corner(c, w, j):
        return c + across * (-w / 2 + w * j / n) + out * (k * w if j % 2 else 0.0)
    for j in range(n):
        A, B = corner(c0, w0, j), corner(c0, w0, j + 1)
        C, D = corner(c1, w1, j), corner(c1, w1, j + 1)
        eu = (B - A).normalized()
        nn = eu.cross(C - A).normalized()
        evo = nn.cross(eu).normalized()

        def uv(q):
            return ((q - A).dot(eu), (q - A).dot(evo))
        (ub, vb), (uc, vc), (ud, vd) = uv(B), uv(C), uv(D)
        e0 = ext if j > 0 else 0.0
        e1 = ext if j < n - 1 else 0.0
        plate(P, A, eu, C - A, [(-e0, 0.0), (ub + e1, vb), (ud + e1, vd), (uc - e0, vc)], -t / 2, t / 2)


def hip_skirt(P, y_top, L, flare, front=0.05, n=3, k=0.035, sides=True):
    """A skirt round the torso's bottom: pleated front and back panels (and narrower side panels), flaring out."""
    for sz in (-1, 1):
        c0 = Vector((0.0, y_top, sz * (0.375 + front)))
        pleat_panel(P, c0, (1, 0, 0), (0, -L, sz * flare), (0, 0, sz), 1.5 + 2 * front, 1.5 + 2 * front + 1.2 * flare, L, n=n, k=k)
    if sides:
        for sx in (-1, 1):
            c0 = Vector((sx * (0.75 + front * 0.5), y_top, 0.0))
            pleat_panel(P, c0, (0, 0, 1), (sx * flare * 0.6, -L, 0), (sx, 0, 0), 0.75 + 2 * front, 0.75 + 2 * front + 2 * flare, L, n=2, k=k)


def flame_outline(w, h, lean=0.0):
    return [(-w / 2, -0.03), (w / 2, -0.03), (w * 0.44 + lean * 0.3, h * 0.36), (w * 0.14 + lean, h * 0.82), (lean * 1.2, h),
            (-w * 0.18 + lean, h * 0.78), (-w * 0.46 + lean * 0.3, h * 0.34)]


def feather_outline(w, L):
    return [(-w / 2, 0.0), (w / 2, 0.0), (w / 2 * 0.92, L * 0.62), (0.0, L), (-w / 2 * 0.92, L * 0.62)]


def rounded_square_point(half, rs, ang):
    """The point of a rounded square (half size, corner radius rs) in the plan direction ang (0 = front, -Z)."""
    d = Vector((math.sin(ang), 0.0, -math.cos(ang)))
    b = half - rs
    lo_, hi_ = 0.0, 3.0
    for _ in range(40):
        m = (lo_ + hi_) / 2
        p = d * m
        q = Vector((max(abs(p.x) - b, 0.0), 0.0, max(abs(p.z) - b, 0.0)))
        if q.length > rs:
            hi_ = m
        else:
            lo_ = m
    p = d * lo_
    q = Vector((math.copysign(max(abs(p.x) - b, 0.0), p.x), 0.0, math.copysign(max(abs(p.z) - b, 0.0), p.z)))
    n = q.normalized() if q.length > 1e-6 else (Vector((math.copysign(1, p.x), 0, 0)) if abs(p.x) > abs(p.z) else Vector((0, 0, math.copysign(1, p.z))))
    return p, n


def torso_ring(P, y0, y1, front, back=None, side=0.012, bevel=0.02, chamfer=0.035):
    back = front if back is None else back
    return box_ring(P, 0.75, 0.375, y0, y1, {"front": front, "back": back, "left": side, "right": side}, bevel=bevel, chamfer=chamfer)


def leg_ring(P, leg, y0, y1, out, inner=0.012, which=("front", "outer", "back", "inner"), bevel=0.02, chamfer=0.035):
    s = 1.0 if leg == "Left Leg" else -1.0  # the inner face's sign of x
    name = {"front": "front", "back": "back", "outer": "left" if s > 0 else "right", "inner": "right" if s > 0 else "left"}
    return box_ring(P, 0.375, 0.375, y0, y1, {name[w]: (inner if w == "inner" else out) for w in which}, bevel=bevel, chamfer=chamfer)


def outer_x(part):
    """The x of a limb's outer face (Left limbs are at the character's left, -X; their outer face is -x)."""
    return -0.375 if part.startswith("Left") else 0.375


def arm_top(P, arm, t=0.025, out=0.03, inner=0.012):
    """A cap over the arm's top (the shoulder seam), as wide as a sleeve out proud, kept off the cape's corner."""
    s = side_of(arm)
    lo = (-0.375 - (out if s > 0 else inner), 1.121, -0.375 - out)
    hi = (0.375 + (inner if s > 0 else out), 1.125 + t, 0.375 + out)
    return abox(P, lo, hi, bevel=min(0.012, t * 0.45), bev_edges=[("+y", "-z"), ("+y", "+z"), ("+y", "-x" if s > 0 else "+x")],
                extra=[cape_cut(arm)])


def toe_cap(P, leg, y1=-0.95, out=0.075, side=0.04, inner=0.02, bevel=0.03):
    s = 1.0 if leg == "Left Leg" else -1.0  # the inner face's sign of x
    lo = (-0.375 - (side if s > 0 else inner), -1.125, -0.375 - out)
    hi = (0.375 + (inner if s > 0 else side), y1, -0.375 + 0.004)
    return abox(P, lo, hi, bevel=bevel, bev_edges=[("-z", "+y"), ("-z", "+x"), ("-z", "-x"), ("+y", "+x"), ("+y", "-x")])


def laces(P, part, y0, y1, n=3, z=-0.45, w=0.12, r=0.013):
    ys = [y0 + (y1 - y0) * k / n for k in range(n + 1)]
    for i in range(n):
        for sx in (-1, 1):
            rod(P, (-w * sx, ys[i], z), (w * sx, ys[i + 1], z), r, sides=4)


# ─── Hats: the five remakes (A fitted kit, B bold toy) ───────────────────────


def p_hat_beanie(P, g, bold=False):
    mat(g, "knit", "cloth", "#C9462C", "#8E2E1C", "#E06A4A", thread="#F2D6C8")
    mat(g, "cuff", "cloth", "#EFE3C8", "#C8B898", "#FFF6E4", thread="#B8A888")
    mat(g, "pom", "cloth", "#E8B13A", "#B88620", "#FFD86A")
    if not bold:
        lo, hi, r, rs, ring, pc, pr = (-0.90, 0.30, -0.90), (0.90, 1.20, 0.90), 0.50, 0.48, (0.30, 0.60, 0.10), Vector((0, 1.28, 0)), 0.17
    else:
        lo, hi, r, rs, ring, pc, pr = (-0.88, 0.24, -0.88), (0.88, 1.40, 0.88), 0.52, 0.18, (0.22, 0.66, 0.14), Vector((0, 1.52, 0)), 0.31
    with comp(P, "crown", "SHELL", "knit", decal=ribs("#7A2616", 0.075 if not bold else 0.11, 0.024 if not bold else 0.04, 0.42)):
        rounded_cap(P, Vector(lo), Vector(hi), r, cuts=(((0, -1, 0), (0, 0.56 if not bold else 0.42, 0), True),), r_side=rs)
    with comp(P, "turned cuff", "TRIM", "cuff", stitch=not bold, stitch_in=0.03, decal=ribs("#B8A888", 0.06 if not bold else 0.10, 0.02 if not bold else 0.035, 0.5)):
        head_ring(P, ring[0], ring[1], off=ring[2], bevel=0.03 if not bold else 0.05, chamfer=0.16 if not bold else 0.22)
    with comp(P, "pompom", "DETAIL", "pom", relief="free", decal=speckle("#FFE9A8", 70.0, 0.7, 0.6)):
        blob(P, pc, (pr, pr * 0.85, pr), n_lon=10, n_lat=3)
        for k in range(6 if not bold else 7):
            a = math.tau * k / (6 if not bold else 7) + 0.3
            q = pc + Vector((math.cos(a) * pr * 0.62, (0.05 if k % 2 else -0.02) * pr * 3, math.sin(a) * pr * 0.62))
            blob(P, q, (pr * 0.55, pr * 0.5, pr * 0.55), n_lon=7, n_lat=2, phase=a)


def p_hat_pumpkin(P, g, bold=False):
    mat(g, "rind", "painted", "#E07A2E", "#B85A1C", "#F09A4A")
    mat(g, "stem", "wood", "#5A6B2A", "#3E4A1C", "#7A8A3A", grain=(0, 1, 0))
    mat(g, "leaf", "leaf", "#6F9A3A", "#4A6A26", "#8AB84A")
    W, y0, y1, rs = (0.86, 0.24, 1.26, 0.32) if not bold else (0.90, 0.20, 1.40, 0.40)
    fy = 0.58 if not bold else 0.72  # the face's middle
    fs = 0.95 if not bold else 1.15

    def face(s, t):
        eyes = np.minimum(sd_circle(s, t, -0.20, 0.13, 0.085), sd_circle(s, t, 0.20, 0.13, 0.085))
        smile = np.maximum(np.abs(np.hypot(s, t - 0.16) - 0.30) - 0.048, np.maximum(t - 0.02, np.abs(s) - 0.27))
        nose = sd_box(s, t, 0.0, -0.02, 0.035, 0.03, 0.02)
        return np.minimum(np.minimum(eyes, smile), nose)
    carve = emblem_decal(planar((0.0, fy, -1.0), (1, 0, 0), (0, 1, 0), fs), face, "#5A2A0A", w=0.035, normal=(0, 0, -1), front=0.35)
    rim = emblem_decal(planar((0.0, fy - 0.012, -1.0), (1, 0, 0), (0, 1, 0), fs), lambda s, t: face(s, t) - 0.022, "#F7B455", w=0.03,
                       normal=(0, 0, -1), front=0.35)
    with comp(P, "rind", "SHELL", "rind", decal=over(rim, carve)):
        rounded_cap(P, Vector((-W, y0, -W)), Vector((W, y1, W)), 0.36 if not bold else 0.44, cuts=(((0, -1, 0), (0, y0 + 0.06, 0), True),), r_side=rs)
        nl = 12 if not bold else 10
        for k in range(nl):
            ang = math.radians(15 + 360.0 / nl * k)
            p, n = rounded_square_point(W, rs, ang)
            c = Vector((p.x, (y0 + y1) / 2 - 0.02, p.z)) - n * 0.15
            along = (Vector((0, 1, 0)) - n * 0.30).normalized()
            lobe(P, c, along, n, (y1 - y0) * 1.04, 0.52 if not bold else 0.60, 0.20 if not bold else 0.22, n_lon=6, n_lat=2)
    with comp(P, "stem", "DETAIL", "stem", relief="free"):
        top = Vector((0.0, y1 - 0.06, 0.02))
        rod(P, top, top + Vector((0.05, 0.22 if not bold else 0.30, -0.03)), 0.085 if not bold else 0.11, sides=6, phase=0.4)
        blob(P, top + Vector((0.07, 0.24 if not bold else 0.33, -0.04)), (0.075, 0.04, 0.075) if not bold else (0.10, 0.05, 0.10), n_lon=6, n_lat=1)
    with comp(P, "curled leaf", "DETAIL", "leaf", relief="free", decal=lambda X: (np.repeat(hx("#A8D068")[None, :], len(X["pos"]), 0),
                                                                                   aa(np.abs(X["uvc"][:, 1] - np.median(X["uvc"][:, 1])) - 0.008, 0.008) * 0.7)):
        o = Vector((0.10, y1 + 0.02, 0.0))
        eu, ev = Vector((0.0, 0.0, -1.0)), rot_z((1.0, 0.0, 0.0), -24)
        L = 0.42 if not bold else 0.55
        plate(P, o, eu, ev, [(-0.03, 0.0), (0.03, 0.0), (0.16, L * 0.45), (0.0, L), (-0.14, L * 0.5)], -0.012, 0.012, bevel=0.006)


def p_hat_knighthelm(P, g, bold=False):
    mat(g, "plate", "steel", "#8A8A92", "#5E5E66", "#A4A4AE", edge="#C9CED6")
    mat(g, "strap", "steel", "#D8D8D8", "#A4A4B0", "#F0F0F4", edge="#FFFFFF")
    mat(g, "rim", "steel", "#5E5E66", "#3A3A42", "#7A7A84", edge="#A4A4AE")
    top = 0.94

    def slits(s, t):
        slit = np.minimum(sd_box(s, t, -0.24, 0.235, 0.13, 0.038), sd_box(s, t, 0.24, 0.235, 0.13, 0.038))
        holes = np.full(np.shape(s), 9.0)
        for x in (-0.30, -0.20, 0.20, 0.30):
            for y in (-0.16, -0.30):
                holes = np.minimum(holes, sd_circle(s, t, x, y, 0.026 if not bold else 0.034))
        return np.minimum(slit, holes)
    with comp(P, "barrel", "SHELL", "plate"):
        rounded_cap(P, Vector((-0.90, -0.78, -0.90)), Vector((0.90, top, 0.90)), 0.22, cuts=(((0, -1, 0), (0, -0.70, 0), True),), r_side=0.40)
    zf = -0.90
    dark = emblem_decal(planar((0.0, 0.0, zf - 0.06), (1, 0, 0), (0, 1, 0), 1.0), slits, "#1E1E26", w=0.012, normal=(0, 0, -1), front=0.5)
    with comp(P, "face plate", "TRIM", "plate", decal=dark):
        abox(P, (-0.46, -0.66, zf - 0.05), (0.46, 0.66, zf + 0.012), bevel=0.03, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
    with comp(P, "visor straps", "TRIM", "strap"):
        abox(P, (-0.09, -0.62, zf - 0.088), (0.09, 0.64, zf - 0.046), bevel=0.014, bev_edges=[("-z", "+x"), ("-z", "-x"), ("-z", "+y"), ("-z", "-y")])
        for y0, y1 in ((0.30, 0.40), (0.07, 0.17)):
            abox(P, (-0.44, y0, zf - 0.084), (0.44, y1, zf - 0.046), bevel=0.012, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
    with comp(P, "bands", "TRIM", "rim"):
        rounded_band(P, -0.72, -0.60, 0.935, 0.42)
        rounded_band(P, 0.46, 0.56, 0.93, 0.42)
    for y, oo in ((-0.66, 0.935), (0.51, 0.93)):
        for n in (Vector((-1, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, 1))):
            along = Vector((0, 1, 0)).cross(n)
            for t in (-0.26, 0.0, 0.26):
                rivet(P, n * (oo - 0.004) + along * t + Vector((0, y, 0)), n, r=0.028, h=0.018, mat="rim")
    for x in (-0.36, 0.36):
        for y in (0.35, 0.12):
            rivet(P, (x, y, zf - 0.084 + 0.004), (0, 0, -1), r=0.024, h=0.016, mat="rim", name="visor rivets")


def p_hat_crown(P, g, bold=False):
    mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
    mat(g, "velvet", "cloth", "#B3233A", "#7A1424", "#D04058")
    mat(g, "amethyst", "lit", "#B26CFF", "#7A3CD0", "#F0E0FF")
    mat(g, "sapphire", "lit", "#2BC4FF", "#1A7ACC", "#D8F6FF")
    mat(g, "ruby", "lit", "#E0433A", "#A0201A", "#FFC0B8")
    y0, y1, off = (0.44, 0.72, 0.08) if not bold else (0.50, 0.88, 0.14)
    X = 0.75 + off
    with comp(P, "band", "SHELL", "gold"):
        head_ring(P, y0, y1, off=off, bevel=0.025, chamfer=0.128 if not bold else 0.19)
    with comp(P, "rims", "TRIM", "gold"):
        head_ring(P, y0 - 0.005, y0 + 0.05, off=off + 0.024, bevel=0.016, chamfer=0.13 if not bold else 0.21)
        head_ring(P, y1 - 0.05, y1 + 0.004, off=off + 0.024, bevel=0.016, chamfer=0.13 if not bold else 0.21)
    tall, mid, small = (0.30, 0.24, 0.12) if not bold else (0.52, 0.38, 0.0)
    pw = 0.20 if not bold else 0.30
    tips = []
    with comp(P, "points", "TRIM", "gold"):
        for m in (Vector((0, 0, -1)), Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((-1, 0, 0))):
            eu = Vector((0, 1, 0)).cross(m)
            base = m * X + Vector((0, y1 - 0.03, 0))
            plate(P, base, eu, (0, 1, 0), [(-pw / 2, 0.0), (pw / 2, 0.0), (pw / 2, mid * 0.55), (0.0, mid), (-pw / 2, mid * 0.55)], -0.05, 0.0, bevel=0.012)
            tips.append(base + Vector((0, mid, 0)) - m * 0.025)
            if small:
                for t in (-0.42, 0.42):
                    b2 = base + eu * t
                    plate(P, b2, eu, (0, 1, 0), [(-0.06, 0.0), (0.06, 0.0), (0.06, small * 0.5), (0.0, small), (-0.06, small * 0.5)], -0.045, 0.0)
        for sx in (-1, 1):
            for sz in (-1, 1):
                m = Vector((sx, 0, sz)).normalized()
                ch = 0.128 if not bold else 0.19
                base = Vector((sx * (X - ch / 2), y1 - 0.03, sz * (X - ch / 2)))
                eu = Vector((0, 1, 0)).cross(m)
                plate(P, base, eu, (0, 1, 0), [(-pw * 0.6, 0.0), (pw * 0.6, 0.0), (pw * 0.6, tall * 0.55), (0.0, tall), (-pw * 0.6, tall * 0.55)], -0.05, 0.0, bevel=0.012)
                tips.append(base + Vector((0, tall, 0)) - m * 0.025)
    with comp(P, "finials", "DETAIL", "gold", relief="free"):
        for q in tips:
            rr = 0.045 if not bold else 0.065
            blob(P, q + Vector((0, rr * 0.6, 0)), (rr, rr, rr), n_lon=5, n_lat=1)
    with comp(P, "velvet cap", "SHELL", "velvet"):
        h = 1.00 if not bold else 1.10
        rounded_cap(P, Vector((-0.70, 0.62, -0.70)), Vector((0.70, h, 0.70)), 0.18, cuts=(((0, -1, 0), (0, 0.70, 0), True),), r_side=0.20)
    with comp(P, "orb", "DETAIL", "gold", relief="free"):
        blob(P, (0, (1.00 if not bold else 1.10) + 0.03, 0), (0.07, 0.07, 0.07) if not bold else (0.10, 0.10, 0.10), n_lon=8, n_lat=2)
    yc = (y0 + y1) / 2
    gr = 0.075 if not bold else 0.11
    with comp(P, "bezels", "TRIM", "gold"):
        for m in (Vector((0, 0, -1)), Vector((1, 0, 0)), Vector((-1, 0, 0)), Vector((0, 0, 1))):
            prism(P, m * (X + 0.012) + Vector((0, yc, 0)), m, gr + 0.025, 0.02, sides=8)
    for m, mname in ((Vector((0, 0, -1)), "amethyst"), (Vector((1, 0, 0)), "sapphire"), (Vector((-1, 0, 0)), "sapphire"), (Vector((0, 0, 1)), "ruby")):
        with comp(P, "gems", "DETAIL", mname, glow=True, relief="free"):
            prism(P, m * (X + 0.045) + Vector((0, yc, 0)), m, gr, 0.03, sides=8, cap_bevel=0.016 if not bold else 0.022)


def p_hat_flamehalo(P, g, bold=False):
    mat(g, "ring", "steel", "#8A4A1C", "#5A2A10", "#B86A2A", edge="#E8A050")
    mat(g, "flame", "painted", "#FF7A2E", "#E0501A", "#FFB04A")
    mat(g, "core", "lit", "#FFE7A0", "#FFC83D", "#FFFBE8")
    Rx, Rz, r, yr = (0.80, 0.80, 0.05, 0.80) if not bold else (1.04, 0.92, 0.07, 0.82)
    N = 14 if not bold else 10
    hmax = 0.72 if not bold else 0.95
    with comp(P, "ring", "SHELL", "ring"):
        segs = 14
        for i in range(segs):
            a0, a1 = math.tau * i / segs, math.tau * (i + 1) / segs
            p0 = Vector((Rx * math.cos(a0), yr, Rz * math.sin(a0)))
            p1 = Vector((Rx * math.cos(a1), yr, Rz * math.sin(a1)))
            rod(P, p0, p1, r, sides=6, extend=r * 0.5)
    flames = []
    with comp(P, "flames", "SHELL", "flame", decal=grad_y([(0.0, "#C8401A"), (0.35, "#FF7A2E"), (0.75, "#FFB040"), (1.0, "#FFD86A")], yr, yr + hmax)):
        for k in range(N):
            th = math.tau * k / N + 0.11
            h = 0.28 + (hmax - 0.28) * abs(math.sin(th * 3.5 + 0.6)) ** 1.6
            d = Vector((math.cos(th), 0, math.sin(th)))
            p = Vector((Rx * d.x, yr - 0.02, Rz * d.z))
            tang = Vector((-math.sin(th) * Rx, 0, math.cos(th) * Rz)).normalized()
            al = math.radians(12)
            up = (Vector((0, math.cos(al), 0)) + d * math.sin(al)).normalized()
            w = (math.tau * (Rx + Rz) / 2) / N * (1.28 if not bold else 1.35)
            lean = 0.04 * math.sin(th * 2.3)
            plate(P, p, tang, up, flame_outline(w, h, lean), -0.022, 0.022)
            flames.append((p, tang, up, w, h, lean, d))
    with comp(P, "flame cores", "DETAIL", "core", glow=True, anim="flicker: the Neon cores pulse in size (0.92-1.08) and brightness on a 1.6 s loop, each a little out of step"):
        order = sorted(range(N), key=lambda k: -flames[k][4])[: (6 if not bold else 5)]
        for k in order:
            p, tang, up, w, h, lean, d = flames[k]
            plate(P, p + up * 0.02, tang, up, flame_outline(w * 0.42, h * 0.52, lean * 0.5), -0.04, -0.012)


# ─── Hats: direction B "Storybook" (the same five, bigger and curvier) ───────


def p_hat_beanie_story(P, g):
    mat(g, "knit", "cloth", "#C9462C", "#8E2E1C", "#E06A4A", thread="#F2D6C8")
    mat(g, "cuff", "cloth", "#EFE3C8", "#C8B898", "#FFF6E4", thread="#B8A888")
    mat(g, "pom", "cloth", "#E8B13A", "#B88620", "#FFD86A")
    with comp(P, "slouch crown", "SHELL", "knit", decal=ribs("#7A2616", 0.10, 0.035, 0.42)):
        rounded_cap(P, Vector((-0.88, 0.28, -0.88)), Vector((0.88, 1.24, 0.88)), 0.50, cuts=(((0, -1, 0), (0, 0.577, 0), True),), r_side=0.368)
        blob(P, (0.0, 1.10, 0.46), (0.66, 0.34, 0.50), axes=((1, 0, 0), rot_x((0, 1, 0), 38), rot_x((0, 0, 1), 38)), n_lon=10, n_lat=3)
    with comp(P, "turned cuff", "TRIM", "cuff", decal=ribs("#B8A888", 0.10, 0.035, 0.5)):
        head_ring(P, 0.22, 0.64, off=0.14, bevel=0.05, chamfer=0.22)
    with comp(P, "pompom", "DETAIL", "pom", relief="free", decal=speckle("#FFE9A8", 60.0, 0.68, 0.6)):
        pc, pr = Vector((0.0, 1.16, 0.86)), 0.27
        blob(P, pc, (pr, pr * 0.9, pr), n_lon=10, n_lat=3)
        for k in range(7):
            a = math.tau * k / 7 + 0.3
            q = pc + Vector((math.cos(a) * pr * 0.62, (0.05 if k % 2 else -0.02) * pr * 3, math.sin(a) * pr * 0.62))
            blob(P, q, (pr * 0.55, pr * 0.5, pr * 0.55), n_lon=7, n_lat=2, phase=a)


def p_hat_pumpkin_story(P, g):
    p_hat_pumpkin(P, g, bold=True)
    mat(g, "vine", "leaf", "#5E8A2E", "#3E5E1C", "#7EAA44")
    with comp(P, "curled stem", "DETAIL", "stem", relief="free"):
        pts = [Vector(q) for q in ((0.05, 1.62, -0.03), (0.16, 1.76, -0.08), (0.30, 1.78, -0.12))]
        for i, r in enumerate((0.085, 0.065)):
            rod(P, pts[i], pts[i + 1], r, sides=6, extend=0.03, phase=0.4)
    with comp(P, "tendril", "DETAIL", "vine", relief="free"):
        c = Vector((-0.20, 1.44, 0.12))
        prev = c + Vector((0.02, -0.16, -0.02))
        for k in range(9):
            a = 0.9 * k
            r = 0.05 + 0.025 * k
            q = c + Vector((math.cos(a) * r - 0.02 * k, 0.03 + 0.035 * k, math.sin(a) * r))
            if prev is not None:
                rod(P, prev, q, 0.022, sides=5, extend=0.012)
            prev = q


def p_hat_knighthelm_story(P, g):
    mat(g, "plate", "steel", "#8A8A92", "#5E5E66", "#A4A4AE", edge="#C9CED6")
    mat(g, "strap", "steel", "#D8D8D8", "#A4A4B0", "#F0F0F4", edge="#FFFFFF")
    mat(g, "rim", "steel", "#5E5E66", "#3A3A42", "#7A7A84", edge="#A4A4AE")
    mat(g, "plume", "cloth", "#C9462C", "#8E2E1C", "#E86A4A")
    zf = -0.90

    def slits(s_, t):
        slit = np.minimum(sd_box(s_, t, -0.24, 0.235, 0.13, 0.04), sd_box(s_, t, 0.24, 0.235, 0.13, 0.04))
        holes = np.full(np.shape(s_), 9.0)
        for x in (-0.30, -0.20, 0.20, 0.30):
            for y in (-0.16, -0.30):
                holes = np.minimum(holes, sd_circle(s_, t, x, y, 0.03))
        return np.minimum(slit, holes)
    dark = emblem_decal(planar((0.0, 0.0, zf - 0.06), (1, 0, 0), (0, 1, 0), 1.0), slits, "#1E1E26", w=0.012, normal=(0, 0, -1), front=0.5)
    with comp(P, "barrel", "SHELL", "plate"):
        rounded_cap(P, Vector((-0.90, -0.78, -0.90)), Vector((0.90, 1.12, 0.90)), 0.50, cuts=(((0, -1, 0), (0, -0.70, 0), True),), r_side=0.44)
    with comp(P, "crest", "TRIM", "rim"):
        plate(P, Vector((0, 0, 0)), Vector((0, 0, -1)), Vector((0, 1, 0)), [(-0.66, 0.98), (0.66, 0.98), (0.50, 1.20), (-0.40, 1.20)], -0.04, 0.04, bevel=0.018)
    with comp(P, "face plate", "TRIM", "plate", decal=dark):
        abox(P, (-0.46, -0.68, zf - 0.05), (0.46, 0.64, zf + 0.012), bevel=0.03, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
    with comp(P, "visor straps", "TRIM", "strap"):
        abox(P, (-0.11, -0.62, zf - 0.088), (0.11, 0.62, zf - 0.046), bevel=0.014, bev_edges=[("-z", "+x"), ("-z", "-x"), ("-z", "+y"), ("-z", "-y")])
        for y0, y1 in ((0.30, 0.40), (0.07, 0.17)):
            abox(P, (-0.44, y0, zf - 0.084), (0.44, y1, zf - 0.046), bevel=0.012, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
    with comp(P, "bands", "TRIM", "rim"):
        rounded_band(P, -0.72, -0.60, 0.94, 0.46)
    with comp(P, "plume", "DETAIL", "plume", relief="free", decal=ribs("#F2A080", 0.9, 0.014, 0.5, axis=1)):
        for k in range(5):
            o = Vector((0.0, 1.14 - 0.01 * k, 0.10 + 0.10 * k))
            ev = rot_x((0, 1, 0), 28 + 13 * k)
            plate(P, o, Vector((1, 0, 0)), ev, feather_outline(0.22 - 0.015 * k, 0.70 - 0.04 * k), -0.022, 0.022)
    for x in (-0.36, 0.36):
        for y in (0.35, 0.12):
            rivet(P, (x, y, zf - 0.084 + 0.004), (0, 0, -1), r=0.03, h=0.02, mat="rim", name="visor rivets")
    for n in (Vector((-1, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, 1))):
        along = Vector((0, 1, 0)).cross(n)
        for t in (-0.26, 0.0, 0.26):
            rivet(P, n * (0.94 - 0.004) + along * t + Vector((0, -0.66, 0)), n, r=0.036, h=0.024, mat="rim")


def p_hat_crown_story(P, g):
    mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
    mat(g, "velvet", "cloth", "#B3233A", "#7A1424", "#D04058")
    mat(g, "amethyst", "lit", "#B26CFF", "#7A3CD0", "#F0E0FF")
    mat(g, "sapphire", "lit", "#2BC4FF", "#1A7ACC", "#D8F6FF")
    mat(g, "ruby", "lit", "#E0433A", "#A0201A", "#FFC0B8")
    y0, y1, off = 0.50, 0.84, 0.12
    X = 0.75 + off
    with comp(P, "band", "SHELL", "gold"):
        head_ring(P, y0, y1, off=off, bevel=0.025, chamfer=0.19)
    with comp(P, "rims", "TRIM", "gold"):
        head_ring(P, y1 - 0.05, y1 + 0.004, off=off + 0.026, bevel=0.016, chamfer=0.21)
    tips = []
    with comp(P, "points", "TRIM", "gold"):
        for m, h, w in ((Vector((0, 0, -1)), 0.44, 0.30), (Vector((1, 0, 0)), 0.40, 0.28), (Vector((0, 0, 1)), 0.40, 0.28), (Vector((-1, 0, 0)), 0.40, 0.28)):
            eu = Vector((0, 1, 0)).cross(m)
            base = m * X + Vector((0, y1 - 0.03, 0))
            ev = (Vector((0, 1, 0)) * math.cos(math.radians(14)) + m * math.sin(math.radians(14))).normalized()
            plate(P, base, eu, ev, [(-w / 2, 0.0), (w / 2, 0.0), (w * 0.22, h * 0.72), (0.0, h), (-w * 0.22, h * 0.72)], -0.05, 0.0, bevel=0.012)
            tips.append(base + ev * h - m * 0.025)
        for sx in (-1, 1):
            for sz in (-1, 1):
                m = Vector((sx, 0, sz)).normalized()
                base = Vector((sx * (X - 0.095), y1 - 0.03, sz * (X - 0.095)))
                eu = Vector((0, 1, 0)).cross(m)
                ev = (Vector((0, 1, 0)) * math.cos(math.radians(16)) + m * math.sin(math.radians(16))).normalized()
                plate(P, base, eu, ev, [(-0.16, 0.0), (0.16, 0.0), (0.04, 0.42), (0.0, 0.56), (-0.04, 0.42)], -0.05, 0.0, bevel=0.012)
                tips.append(base + ev * 0.56 - m * 0.025)
    with comp(P, "finials", "DETAIL", "gold", relief="free"):
        for q in tips:
            blob(P, q + Vector((0, 0.05, 0)), (0.07, 0.07, 0.07), n_lon=6, n_lat=1)
    with comp(P, "velvet cap", "SHELL", "velvet"):
        rounded_cap(P, Vector((-0.70, 0.62, -0.70)), Vector((0.70, 1.22, 0.70)), 0.30, cuts=(((0, -1, 0), (0, 0.70, 0), True),), r_side=0.30)
    with comp(P, "orb", "DETAIL", "gold", relief="free"):
        blob(P, (0, 1.27, 0), (0.11, 0.11, 0.11), n_lon=8, n_lat=2)
    yc = (y0 + y1) / 2
    with comp(P, "bezels", "TRIM", "gold"):
        for m in (Vector((0, 0, -1)), Vector((1, 0, 0)), Vector((-1, 0, 0)), Vector((0, 0, 1))):
            prism(P, m * (X + 0.012) + Vector((0, yc, 0)), m, 0.135, 0.02, sides=8)
    for m, mname in ((Vector((0, 0, -1)), "amethyst"), (Vector((1, 0, 0)), "sapphire"), (Vector((-1, 0, 0)), "sapphire"), (Vector((0, 0, 1)), "ruby")):
        with comp(P, "gems", "DETAIL", mname, glow=True, relief="free"):
            prism(P, m * (X + 0.05) + Vector((0, yc, 0)), m, 0.11, 0.035, sides=8, cap_bevel=0.022)


def p_hat_flamehalo_story(P, g):
    mat(g, "ring", "steel", "#8A4A1C", "#5A2A10", "#B86A2A", edge="#E8A050")
    mat(g, "flame", "painted", "#FF7A2E", "#E0501A", "#FFB04A")
    mat(g, "core", "lit", "#FFE7A0", "#FFC83D", "#FFFBE8")
    Rx, Rz, r, yr, N, hmax = 1.02, 0.92, 0.075, 0.82, 12, 1.02
    with comp(P, "ring", "SHELL", "ring"):
        for i in range(14):
            a0, a1 = math.tau * i / 14, math.tau * (i + 1) / 14
            rod(P, (Rx * math.cos(a0), yr, Rz * math.sin(a0)), (Rx * math.cos(a1), yr, Rz * math.sin(a1)), r, sides=6, extend=r * 0.5)
    with comp(P, "embers", "DETAIL", "ring", relief="free"):
        for i in range(8):
            a = math.tau * (i + 0.5) / 8
            blob(P, (Rx * math.cos(a) * 1.07, yr - 0.02, Rz * math.sin(a) * 1.07), (0.05, 0.04, 0.05), n_lon=6, n_lat=1)
    flames = []
    with comp(P, "flames", "SHELL", "flame", decal=grad_y([(0.0, "#C8401A"), (0.35, "#FF7A2E"), (0.75, "#FFB040"), (1.0, "#FFD86A")], yr, yr + hmax)):
        for k in range(N):
            th = math.tau * k / N + 0.2
            h = 0.40 + (hmax - 0.40) * abs(math.sin(th * 2.5 + 0.6)) ** 1.4
            d = Vector((math.cos(th), 0, math.sin(th)))
            p_ = Vector((Rx * d.x, yr - 0.02, Rz * d.z))
            tang = Vector((-math.sin(th) * Rx, 0, math.cos(th) * Rz)).normalized()
            al = math.radians(18)
            up = (Vector((0, math.cos(al), 0)) + d * math.sin(al)).normalized()
            w = (math.tau * (Rx + Rz) / 2) / N * 1.30
            plate(P, p_, tang, up, flame_outline(w, h, 0.16), -0.024, 0.024)
            flames.append((p_, tang, up, w, h, d))
    with comp(P, "flame cores", "DETAIL", "core", glow=True, anim="flicker: the Neon cores pulse in size (0.92-1.08) and brightness on a 1.6 s loop, each a little out of step"):
        for k in sorted(range(N), key=lambda k: -flames[k][4])[:6]:
            p_, tang, up, w, h, d = flames[k]
            plate(P, p_ + up * 0.02, tang, up, flame_outline(w * 0.42, h * 0.52, 0.08), -0.044, -0.012)


# ─── Hats: new (direction A; the rest are named cards) ───────────────────────


def p_hat_acorn(P, g):
    mat(g, "cup", "leather", "#8A5A30", "#5E3A1C", "#B88450", thread="#D8B884")
    mat(g, "stem", "wood", "#6E4527", "#4A2E18", "#8E6340", grain=(0, 1, 0))
    mat(g, "leaf", "leaf", "#C9822E", "#8E5418", "#E0A050")

    def cupule(X):
        u, v = X["uvc"][:, 0], X["uvc"][:, 1]
        a, b = u / 0.11, v / 0.09
        j = np.floor(b)
        a2 = a + 0.5 * (j % 2)
        s, t = a2 - np.floor(a2) - 0.5, b - j
        tipd = np.hypot(s * 1.1, t - 0.25)
        lt = aa(tipd - 0.28, 0.06) * 0.55
        rim = aa(np.abs(np.hypot(s, t - 0.1) - 0.45) - 0.05, 0.04) * 0.5
        rgb = np.where((lt > rim)[:, None], hx("#C89A60")[None, :], hx("#4A2C14")[None, :])
        return rgb, np.maximum(lt, rim)
    with comp(P, "cupule", "SHELL", "cup", decal=cupule):
        rounded_cap(P, Vector((-0.90, 0.32, -0.90)), Vector((0.90, 1.08, 0.90)), 0.46, cuts=(((0, -1, 0), (0, 0.44, 0), True),), r_side=0.48)
    with comp(P, "rim", "TRIM", "cup", stitch=True, stitch_in=0.03):
        head_ring(P, 0.28, 0.46, off=0.12, bevel=0.04, chamfer=0.19)
    with comp(P, "stem", "DETAIL", "stem", relief="free"):
        rod(P, (0.0, 0.98, 0.02), (0.06, 1.24, -0.03), 0.07, sides=6, phase=0.3)
        rod(P, (0.06, 1.22, -0.03), (0.15, 1.33, -0.05), 0.05, sides=6, phase=0.3)
    with comp(P, "oak leaf", "DETAIL", "leaf", relief="free", decal=ribs("#E8B870", 0.6, 0.02, 0.6, axis=1)):
        o = Vector((0.55, 0.92, -0.62))
        eu, ev = Vector((0.6, 0.0, 0.8)).normalized(), rot_x((0.0, 1.0, 0.0), -38)
        plate(P, o, eu, ev, [(-0.05, 0.0), (0.05, 0.0), (0.16, 0.18), (0.13, 0.34), (0.0, 0.44), (-0.13, 0.34), (-0.16, 0.18)], -0.012, 0.014, bevel=0.006)


def p_hat_nightcap(P, g):
    mat(g, "navy", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#EFE3C8")
    mat(g, "cream", "cloth", "#EFE3C8", "#C8B898", "#FFF6E4", thread="#2E4A86")
    mat(g, "pom", "cloth", "#F4F0E6", "#C8C0B0", "#FFFFFF")
    with comp(P, "crown", "SHELL", "navy", decal=ribs("#1E3260", 0.08, 0.02, 0.3)):
        rounded_cap(P, Vector((-0.90, 0.30, -0.90)), Vector((0.90, 1.06, 0.90)), 0.44, cuts=(((0, -1, 0), (0, 0.50, 0), True),), r_side=0.46)
    with comp(P, "cuff", "TRIM", "cream", stitch=True, stitch_in=0.03):
        head_ring(P, 0.28, 0.54, off=0.10, bevel=0.035, chamfer=0.16)
    segs = (((0.0, 0.90, 0.04), (0.10, 1.28, 0.08), 0.64, 0.46), ((0.08, 1.24, 0.08), (0.40, 1.52, 0.12), 0.48, 0.33),
            ((0.36, 1.50, 0.12), (0.78, 1.50, 0.16), 0.35, 0.24), ((0.74, 1.51, 0.16), (1.04, 1.26, 0.20), 0.25, 0.17),
            ((1.02, 1.29, 0.20), (1.12, 0.98, 0.22), 0.18, 0.11))
    for i, (c0, c1, r0, r1) in enumerate(segs):
        with comp(P, "stripes", "SHELL", "cream" if i % 2 else "navy"):
            cone(P, c0, c1, r0, r1, sides=12)
    with comp(P, "pompom", "DETAIL", "pom", relief="free", decal=speckle("#C8C0B0", 60.0, 0.68, 0.5)):
        blob(P, (1.13, 0.92, 0.22), (0.15, 0.14, 0.15), n_lon=10, n_lat=3)


def p_hat_stargazer(P, g):
    mat(g, "felt", "cloth", "#2A2A5A", "#1A1A3A", "#4A4A8A", thread="#C8B060")
    mat(g, "gold", "steel", "#E0B040", "#9A7420", "#FFE080", edge="#FFF2C0")
    mat(g, "star", "lit", "#FFF2C0", "#FFD86A", "#FFFFFF")
    stars = starfield(["#C8C0F0", "#F0E8B8"], cell=0.14, density=0.14, r=0.012, seed=21, plane=(0, 1))
    with comp(P, "crown", "SHELL", "felt", decal=stars):
        rounded_cap(P, Vector((-0.88, 0.34, -0.88)), Vector((0.88, 1.00, 0.88)), 0.32, cuts=(((0, -1, 0), (0, 0.56, 0), True),), r_side=0.42)
        for c0, c1, r0, r1 in (((0, 0.90, 0.0), (0, 1.36, 0.06), 0.70, 0.46), ((0, 1.32, 0.055), (0, 1.70, 0.18), 0.48, 0.28),
                               ((0, 1.66, 0.17), (0, 1.94, 0.38), 0.30, 0.12)):
            cone(P, c0, c1, r0, r1, sides=14)
    with comp(P, "tip", "DETAIL", "felt", relief="free"):
        blob(P, (0.0, 1.93, 0.40), (0.11, 0.09, 0.11), n_lon=8, n_lat=2)
    with comp(P, "brim", "TRIM", "felt", stitch=True, stitch_in=0.05, decal=stars, relief="free"):
        pts = [(1.08 * math.cos(math.tau * k / 16), 1.08 * math.sin(math.tau * k / 16)) for k in range(16)]
        plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, -1)), pts, 0.40, 0.45, bevel=0.016)
    with comp(P, "band", "TRIM", "gold"):
        head_ring(P, 0.42, 0.60, off=0.10, bevel=0.02, chamfer=0.16)
    with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
        for at, n in (((0.0, 0.51, -0.851), (0, 0, -1)), ((-0.30, 1.12, -0.48), (-0.5, 0.55, -0.85)), ((0.14, 1.50, -0.29), (0.35, 0.7, -0.9)),
                      ((0.882, 0.70, -0.10), (1, 0, 0))):
            n = Vector(n).normalized()
            eu = Vector((0, 1, 0)).cross(n).normalized() if abs(n.y) < 0.9 else Vector((1, 0, 0))
            ev = n.cross(eu).normalized()
            sparkle(P, Vector(at) - n * 0.004, eu, ev, size=0.085, w=0.026, t0=-0.004, t1=0.016)


def p_hat_antlers(P, g):
    mat(g, "twig", "wood", "#7A5230", "#54381E", "#96704A", grain=(1, 0, 0))
    mat(g, "antler", "plain", "#E8DCC0", "#B8A888", "#F8F0DC")
    mat(g, "leaf", "leaf", "#C9822E", "#8E5418", "#E0A050")
    mat(g, "green", "leaf", "#6E9A3C", "#4A6A26", "#8FAE4A")
    mat(g, "rope", "rope", "#B89A62", "#8A7044", "#D4B67A")
    mat(g, "berry", "lit", "#FF5A3A", "#C83A1E", "#FFC8A8")
    with comp(P, "twig circlet", "SHELL", "twig"):
        head_ring(P, 0.50, 0.66, off=0.07, bevel=0.02, chamfer=0.11)
        head_ring(P, 0.60, 0.70, off=0.10, bevel=0.016, chamfer=0.15, a=0.06, b=0.04)
    with comp(P, "bindings", "FASTENING", "rope"):
        for x in (-0.5, 0.0, 0.5):
            abox(P, (x - 0.035, 0.47, -0.88), (x + 0.035, 0.73, -0.80), bevel=0.012)
    for sx in (-1, 1):
        with comp(P, "antlers", "SHELL", "antler", decal=grad_y([(0.0, "#A08A68"), (0.3, "#E8DCC0"), (1.0, "#FFF8E8")], 0.6, 1.9), relief="free"):
            b = [Vector((sx * x, y, z)) for x, y, z in ((0.78, 0.60, 0.05), (0.98, 0.86, 0.12), (1.12, 1.14, 0.10), (1.16, 1.42, 0.02), (1.08, 1.66, -0.06))]
            rr = (0.10, 0.085, 0.07, 0.055)
            for i in range(4):
                rod(P, b[i], b[i + 1], rr[i], sides=6, extend=0.04)
            for i, (dx, dy, dz) in ((1, (0.02, 0.26, -0.20)), (2, (-0.16, 0.30, -0.14)), (3, (0.10, 0.24, -0.08)), (2, (0.20, 0.16, 0.10))):
                tip = b[i] + Vector((sx * dx, dy, dz))
                rod(P, b[i], tip, 0.05, sides=5, extend=0.03)
    with comp(P, "tucked leaves", "DETAIL", "leaf", relief="free", decal=ribs("#E8B870", 0.6, 0.02, 0.6, axis=1)):
        for x, tilt, m_ in ((-0.30, 20, "leaf"), (0.22, -25, "leaf")):
            o = Vector((x, 0.56, -0.85))
            plate(P, o, Vector((1, 0, 0)), rot_z((0, 1, 0), tilt), [(-0.05, 0.0), (0.05, 0.0), (0.14, 0.16), (0.0, 0.36), (-0.14, 0.16)], -0.012, 0.012)
    with comp(P, "sprig", "DETAIL", "green", relief="free"):
        o = Vector((-0.05, 0.60, -0.86))
        plate(P, o, Vector((1, 0, 0)), rot_z((0, 1, 0), -5), [(-0.04, 0.0), (0.04, 0.0), (0.09, 0.14), (0.0, 0.30), (-0.09, 0.14)], -0.012, 0.012)
    with comp(P, "berries", "DETAIL", "berry", glow=True, relief="free"):
        for q in ((-0.14, 0.66, -0.88), (-0.08, 0.72, -0.89), (-0.18, 0.74, -0.87), (0.40, 0.66, -0.88), (0.46, 0.73, -0.87)):
            blob(P, q, (0.04, 0.04, 0.035), n_lon=6, n_lat=1)


# ─── Hats: W1, every one in the Storybook look (Aiden's pick B, 2026-11-10) ──

SPIN_PRISM = {"axis": [0.0, 1.0, 0.0], "pivot": [0.0, 0.0, 0.0], "secondsPerTurn": 18.0}


def p_hat_prismhalo(P, g):
    """Mythic. A round silver halo ring resting on the head's top corners, eight cut crystals standing round it in prism
    tints, and four Neon gems set in the ring between them. The crystals are the one animated element: they slowly turn
    round the ring (<key>_Spin turns about the seat's up axis; the ring is round, so they never leave it)."""
    mat(g, "silver", "steel", "#C9CED8", "#8A909E", "#EEF2FA", edge="#FFFFFF")
    mat(g, "setting", "steel", "#A9AFBC", "#6E7482", "#D8DCE6", edge="#F4F6FA")
    tints = (("ice", "#A8E4FF", "#3E86C8", "#F2FCFF"), ("lilac", "#CDB2FF", "#6E46C8", "#F6EEFF"),
             ("rose", "#FFB4D4", "#C8487E", "#FFF0F6"), ("citrine", "#FFE08A", "#C88A1E", "#FFFBEA"))
    for name, b_, d_, l_ in tints:
        mat(g, name, "glass", b_, d_, l_)
    mat(g, "gleam", "lit", "#F4FAFF", "#B8D8FF", "#FFFFFF")
    R, yr, rt = 1.0, 0.815, 0.07
    with comp(P, "halo ring", "SHELL", "silver"):
        ring_bar(P, (0, 0, 0), R, rt, yr, segs=18, sides=6)
    spin = "turn: the crystals (<key>_Spin) slowly turn round the halo ring about the head's up axis through the seat, one turn every 18 s"
    sizes = ((0.135, 0.30, 0.34), (0.10, 0.19, 0.25))
    for k in range(8):
        a = math.radians(22.5 + 45.0 * k)
        d = Vector((math.sin(a), 0.0, -math.cos(a)))
        ax = (Vector((0, 1, 0)) * math.cos(math.radians(13)) + d * math.sin(math.radians(13))).normalized()
        r, hb, ht = sizes[k % 2]
        base = Vector((0.0, yr + rt * 0.35, 0.0)) + d * R
        with comp(P, "crystals", "DETAIL", tints[k % 4][0], relief="free", spin=True, anim=spin):
            crystal(P, base, ax, r, hb, ht, sides=6, phase=a)
    with comp(P, "settings", "TRIM", "setting", relief="free"):
        for k in range(4):
            a = math.radians(90.0 * k)
            d = Vector((math.sin(a), 0.0, -math.cos(a)))
            prism(P, Vector((0.0, yr, 0.0)) + d * (R + rt * 0.7), d, 0.08, 0.02, sides=6, cap_bevel=0.008, phase=math.pi / 6)
    with comp(P, "gems", "DETAIL", "gleam", relief="free", glow=True):
        for k in range(4):
            a = math.radians(90.0 * k)
            d = Vector((math.sin(a), 0.0, -math.cos(a)))
            prism(P, Vector((0.0, yr, 0.0)) + d * (R + rt * 0.7 + 0.034), d, 0.055, 0.018, sides=6, cap_bevel=0.012, phase=math.pi / 6)
    P.spin = dict(SPIN_PRISM)


# ─── Capes: the seven remakes and three new ones ─────────────────────────────


def cape_cloth(P, mname, decal=None, n=PLEAT_N, k=PLEAT_K, name="cloth"):
    rows = drape_rows()
    with comp(P, name, "SHELL", mname, decal=decal):
        pleat_rows(P, rows, n=n, k=k)
    return rows


def cape_y(rows):
    return rows[0][0].y, rows[-1][0].y


def hem(colour, rows, h=0.13, alpha=1.0):
    return band_y(colour, rows[-1][0].y - 0.2, rows[-1][0].y + h, alpha)


def side_trim(colour, rows, w=0.07, alpha=1.0):
    c = hx(colour)
    yt, yb = cape_y(rows)
    wt, wb = rows[0][1], rows[-1][1]

    def f(X):
        p = X["pos"]
        t = np.clip((yt - p[:, 1]) / (yt - yb), 0, 1)
        half = (wt + (wb - wt) * t) / 2
        a = (np.abs(p[:, 0]) > half - w).astype(float) * alpha
        return np.repeat(c[None, :], len(t), 0), a
    return f


def collar_band(P, mname, y0=0.98, y1=1.15, w=0.72, z0=0.36, z1=0.62, bevel=0.02, **kw):
    with comp(P, "collar", "TRIM", mname, **kw):
        abox(P, (-w, y0, z0), (w, y1, z1), bevel=bevel)


def clasps(P, mname, kind="disc", x=0.58, y=1.07, z=0.625, r=0.08):
    with comp(P, "clasps", "FASTENING", mname, relief="free"):
        for s in (-1, 1):
            if kind == "disc":
                prism(P, (s * x, y, z), (0, 0, 1), r, 0.022, sides=8)
            else:
                blob(P, (s * x, y, z), (r, r, r * 0.55), n_lon=8, n_lat=1)


def p_cape_red(P, g):
    mat(g, "wool", "cloth", "#C9462C", "#8E2E1C", "#E06A4A", thread="#F2D6C8")
    mat(g, "gold", "steel", "#E8B030", "#A8741C", "#FFE27A", edge="#FFF2B8")
    mat(g, "cord", "rope", "#E8B030", "#A8741C", "#FFE27A")
    rows = drape_rows()
    cape_cloth(P, "wool", decal=over(hem("#8E2E1C", rows), dashes_y("#F2D6C8", rows[-1][0].y + 0.10)))
    collar_band(P, "gold", stitch=False)
    with comp(P, "cord", "TRIM", "cord"):
        for i in range(6):
            x0, x1 = -0.70 + 1.40 * i / 6, -0.70 + 1.40 * (i + 1) / 6
            rod(P, (x0, 0.985, 0.62), (x1, 0.985, 0.62), 0.03, sides=6, extend=0.01, phase=0.5 * (i % 2))
    clasps(P, "gold", "disc")


def p_cape_autumn(P, g):
    mat(g, "wool", "cloth", "#E07A2E", "#A8521C", "#F09A50", thread="#F8E0B0")
    mat(g, "collar", "leather", "#8A5C30", "#5E3A1C", "#A87A4A", thread="#E8C890")
    mat(g, "amber", "leaf", "#E8B13A", "#B88620", "#FFD86A")
    mat(g, "rust", "leaf", "#A8441C", "#7A2E10", "#C86A3A")
    mat(g, "wood", "wood", "#6E4527", "#4A2E18", "#8E6340", grain=(1, 0, 0))
    rows = drape_rows()
    leaves = scattered(leaf_sd, ["#E8B13A", "#A8441C", "#C9861E"], cell=0.42, density=0.30, size=0.15, seed=4)
    cape_cloth(P, "wool", decal=over(leaves, hem("#C9861E", rows, 0.12)))
    collar_band(P, "collar", stitch=True, stitch_in=0.03)
    with comp(P, "toggles", "FASTENING", "wood", relief="free"):
        for s in (-1, 1):
            rod(P, (s * 0.50, 1.07, 0.635), (s * 0.66, 1.07, 0.635), 0.032, sides=6, phase=0.3)
    for i, (x, s_, m_, tilt) in enumerate(((-0.42, 0.25, "amber", 20), (0.38, 0.30, "rust", -30), (-0.10, 0.25, "rust", 8), (0.52, 0.35, "amber", 35),
                                           (-0.55, 0.30, "rust", -12))):
        row = 1 + i % 3
        with comp(P, "leaf patches", "DETAIL", m_, stitch=False, decal=ribs("#FFE6A0" if m_ == "amber" else "#E08850", 0.5, 0.016, 0.6, axis=1)):
            patch(P, rows, row, x, s_, ((-0.04, -0.02), (0.04, -0.02), (0.13, 0.10), (0.10, 0.22), (0.0, 0.30), (-0.10, 0.22), (-0.13, 0.10)), ang=tilt)


def p_cape_knight(P, g):
    mat(g, "wool", "cloth", "#5E5E66", "#3E3E46", "#7A7A84", thread="#D8D8D8")
    mat(g, "linen", "linen", "#E9E2CF", "#C8BEA4", "#F6F2E6", thread="#B8AE94")
    mat(g, "steel", "steel", "#8A8A92", "#5E5E66", "#B0B0BA", edge="#D8D8D8")
    rows = drape_rows()
    cape_cloth(P, "wool", decal=over(hem("#3A3A42", rows, 0.10), side_trim("#4A4A52", rows, 0.06)))
    with comp(P, "gorget", "TRIM", "steel"):
        abox(P, (-0.74, 0.97, 0.36), (0.74, 1.16, 0.63), bevel=0.03)
        abox(P, (-0.64, 0.93, 0.50), (0.64, 1.00, 0.645), bevel=0.016)
    for x in (-0.55, -0.28, 0.0, 0.28, 0.55):
        rivet(P, (x, 1.065, 0.626), (0, 0, 1), r=0.026, h=0.016, mat="steel")
    with comp(P, "chevron", "DETAIL", "linen", stitch=True, stitch_in=0.02):
        for sx in (-1, 1):
            patch(P, rows, 1, sx * 0.012, 0.05, ((-0.07, -0.02), (0.07, -0.02), (0.07, 0.50), (-0.07, 0.50)), ang=34 * sx, bevel=0.008)


def p_cape_emerald(P, g):
    mat(g, "satin", "cloth", "#3CCB6A", "#1E7A44", "#8FF0AE", thread="#F2B82E")
    mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
    mat(g, "gem", "lit", "#E8FFF0", "#8FF0AE", "#FFFFFF")
    rows = drape_rows()
    cape_cloth(P, "satin", decal=over(scales("#1E7A44", "#8FF0AE", 0.17, 0.12), hem("#F2B82E", rows, 0.09), dashes_y("#FFE070", rows[-1][0].y + 0.13)))
    collar_band(P, "gold", stitch=False)
    clasps(P, "gold", "disc", r=0.07)
    with comp(P, "setting", "TRIM", "gold"):
        prism(P, (0.0, 1.065, 0.635), (0, 0, 1), 0.10, 0.02, sides=8, cap_bevel=0.01)
    with comp(P, "collar gem", "DETAIL", "gem", glow=True, relief="free"):
        prism(P, (0.0, 1.065, 0.665), (0, 0, 1), 0.07, 0.022, sides=8, cap_bevel=0.014)


def p_cape_phoenix(P, g):
    mat(g, "base", "cloth", "#8E1F12", "#5E150C", "#B83A22", thread="#FFC83D")
    for i, (b, d, l) in enumerate((("#8E1F12", "#5E150C", "#B83A22"), ("#C9381C", "#8E1F12", "#E05A30"), ("#E8601E", "#B8401A", "#FF8A40"),
                                   ("#FF8A2E", "#D9621C", "#FFB060"), ("#FFC23D", "#E8961C", "#FFE070"))):
        mat(g, "feather%d" % i, "cloth", b, d, l)
    mat(g, "gold", "steel", "#F5C033", "#B08014", "#FFE680", edge="#FFF4C0")
    mat(g, "ember", "lit", "#FFE6A0", "#FFC23D", "#FFFBE8")
    rows = cape_cloth(P, "base", n=1, k=0.0, name="backing")
    tips = []
    for i in range(5):
        a, ev, n, L, wa, wb = row_frame(rows, i)
        nf = (3, 3, 3, 4, 4)[i]
        with comp(P, "feathers", "SHELL", "feather%d" % i, decal=ribs("#5E150C" if i < 2 else "#FFF0C0", 9.0, 0.012, 0.45, axis=1)):
            for j in range(nf):
                x = -wa / 2 + wa * (j + 0.5) / nf
                w = wa / nf * 1.18
                Lf = L * 1.12 if i < 4 else L * 1.04
                p, _ev, _n = on_row(rows, i, x, 0.02, lift=0.004)
                tilt = rot_x(ev, -2)
                plate(P, p, Vector((-1, 0, 0)), tilt, feather_outline(w, Lf), -0.036, 0.014)
                if i == 4:
                    tips.append((p, tilt, w, Lf))
    with comp(P, "ember tips", "DETAIL", "ember", glow=True, relief="free"):
        for p, tilt, w, Lf in tips:
            nn = Vector((-1, 0, 0)).cross(tilt).normalized()
            q = p + tilt * (Lf * 0.68) + nn * 0.012
            plate(P, q, Vector((-1, 0, 0)), tilt, [(-w * 0.16, 0.0), (w * 0.16, 0.0), (0.0, Lf * 0.30)], -0.004, 0.012)
    collar_band(P, "gold", stitch=False)
    clasps(P, "gold", "disc", r=0.075)


def p_cape_starfall(P, g):
    mat(g, "velvet", "cloth", "#2A2A5A", "#16163A", "#4A4A8A", thread="#CDB4FF")
    mat(g, "silver", "steel", "#B8BCC8", "#7A7E8A", "#E0E4EE", edge="#F8F8FF")
    mat(g, "star", "lit", "#F6F2FF", "#CDB4FF", "#FFFFFF")
    mat(g, "trail", "lit", "#CDB4FF", "#8A50D8", "#F6F2FF")
    rows = drape_rows()
    sky = starfield(["#F6F2FF", "#CDB4FF", "#8A8AD0"], cell=0.15, density=0.16, r=0.012, seed=11)
    cape_cloth(P, "velvet", decal=over(sky, hem("#B26CFF", rows, 0.10), band_y("#4A3A8A", rows[-1][0].y + 0.10, rows[-1][0].y + 0.15)))
    collar_band(P, "silver", stitch=False)
    clasps(P, "silver", "disc", r=0.07)
    with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
        for i, x, s_, sz in ((0, -0.42, 0.30, 0.09), (1, 0.48, 0.20, 0.08), (2, -0.20, 0.30, 0.07), (3, 0.30, 0.25, 0.10), (3, -0.62, 0.40, 0.07), (4, 0.10, 0.30, 0.08)):
            p, eu, ev, _n = strip_frame(rows, i, x, s_)
            sparkle(P, p, eu, ev, size=sz, w=sz * 0.32)
    with comp(P, "shooting star", "DETAIL", "trail", glow=True, relief="free",
              anim="shimmer: the Neon trail's brightness runs down it (a 1.2 s loop, as if the star were still falling)"):
        p, eu, ev, _n = strip_frame(rows, 1, 0.42, 0.08)
        sparkle(P, p, eu, ev, size=0.13, w=0.04)
        p, ev, n = on_row(rows, 1, 0.42, 0.08, span=0.6)
        a = math.radians(-38)
        ol = [(-0.02, 0.0), (0.02, 0.0), (0.012, 0.95), (-0.012, 0.95)]
        ol = [(math.cos(a) * u - math.sin(a) * v, math.sin(a) * u + math.cos(a) * v) for u, v in ol]
        plate(P, p, Vector((-1, 0, 0)), ev, ol, -0.004, 0.012)


def p_cape_starter(P, g):
    mat(g, "cloth", "cloth", "#F2A201", "#C97F00", "#FFC23D", thread="#FFF1C4")
    mat(g, "deep", "cloth", "#C97F00", "#9A5E00", "#E09A1C", thread="#FFF1C4")
    mat(g, "gem", "lit", "#E23DF2", "#A01AB8", "#FFA8FF")
    mat(g, "gold", "steel", "#E8B030", "#A8741C", "#FFE27A", edge="#FFF2B8")
    rows = drape_rows()
    yt = rows[0][0].y
    cape_cloth(P, "cloth", decal=over(band_y("#FFF1C4", yt - 0.80, yt - 0.62), hem("#C97F00", rows, 0.14), dashes_y("#FFF1C4", rows[-1][0].y + 0.17)))
    collar_band(P, "deep", stitch=True, stitch_in=0.03)
    with comp(P, "setting", "TRIM", "gold"):
        prism(P, (0.0, 1.065, 0.635), (0, 0, 1), 0.10, 0.02, sides=8, cap_bevel=0.01)
    with comp(P, "collar gem", "DETAIL", "gem", glow=True, relief="free"):
        prism(P, (0.0, 1.065, 0.665), (0, 0, 1), 0.07, 0.022, sides=8, cap_bevel=0.014)
    clasps(P, "gold", "disc", r=0.06)


def p_cape_plaid(P, g):
    mat(g, "flannel", "canvas", "#4E6E3A", "#33502A", "#6E8E52", thread="#E8D8B0")
    mat(g, "fleece", "cloth", "#EFE6D2", "#C8BC9E", "#FFFFFF")
    mat(g, "wood", "wood", "#8A5530", "#6E3F22", "#A06A40", grain=(1, 0, 0))
    mat(g, "rope", "rope", "#B89A62", "#8A7044", "#D4B67A")
    rows = drape_rows()
    cape_cloth(P, "flannel", decal=over(plaid("#2A3E20", "#D8B870", "#C9462C", 0.36, 0.07, 0.02), hem("#33502A", rows, 0.08)))
    with comp(P, "fleece collar", "TRIM", "fleece", decal=speckle("#C8BC9E", 50.0, 0.6, 0.5)):
        rod(P, (-0.74, 1.05, 0.53), (0.74, 1.05, 0.53), 0.14, sides=10, extend=0.0, phase=0.2)
        for s in (-1, 1):
            blob(P, (s * 0.74, 1.05, 0.53), (0.14, 0.14, 0.14), n_lon=8, n_lat=2)
    with comp(P, "toggle", "FASTENING", "wood", relief="free"):
        rod(P, (-0.12, 0.98, 0.69), (0.12, 0.98, 0.69), 0.03, sides=6, phase=0.3)
    with comp(P, "loop", "FASTENING", "rope"):
        rod(P, (0.10, 0.99, 0.66), (0.22, 1.02, 0.65), 0.014, sides=4)
        rod(P, (-0.10, 0.99, 0.66), (-0.22, 1.02, 0.65), 0.014, sides=4)


def p_cape_thunder(P, g):
    mat(g, "storm", "cloth", "#3A4250", "#262C36", "#566070", thread="#C8D0E0")
    mat(g, "cloud", "cloth", "#9AA4B4", "#6E7888", "#C8D0DC", thread="#3A4250")
    mat(g, "silver", "steel", "#B8BCC8", "#7A7E8A", "#E0E4EE", edge="#F8F8FF")
    mat(g, "bolt", "lit", "#FFF27A", "#F2C21E", "#FFFFFF")
    rows = drape_rows()

    def zig(X):
        p = X["pos"]
        yb = rows[-1][0].y
        z = yb + 0.16 + 0.05 * np.abs(((p[:, 0] / 0.18) % 2.0) - 1.0)
        a = (np.abs(p[:, 1] - z) < 0.012).astype(float)
        return np.repeat(hx("#C8D0E0")[None, :], len(a), 0), a
    clouds = scattered(lambda s, t: np.hypot(s / 0.5, t / 0.25) - 1.0, ["#4A5262", "#56606E"], cell=0.5, density=0.5, size=0.3, seed=13)
    cape_cloth(P, "storm", decal=over(clouds, hem("#262C36", rows, 0.12), zig))
    with comp(P, "cloud collar", "TRIM", "cloud", decal=speckle("#6E7888", 40.0, 0.62, 0.4)):
        for x in (-0.55, -0.18, 0.18, 0.55):
            blob(P, (x, 1.06, 0.53), (0.24, 0.12, 0.14), n_lon=8, n_lat=2)
    clasps(P, "silver", "disc", r=0.06, x=0.40, z=0.665)
    with comp(P, "lightning bolt", "DETAIL", "bolt", glow=True, relief="free"):
        pts = ((0.12, 0.62), (-0.14, 0.12), (0.10, 0.02), (-0.12, -0.62))
        for k in range(3):
            (x0, y0), (x1, y1) = pts[k], pts[k + 1]
            _i0, p0, _e0, n0 = cape_point(rows, x0, y0, span=0.16)
            _i1, p1, _e1, n1 = cape_point(rows, x1, y1, span=0.16)
            d = p1 - p0
            n = (n0 + n1).normalized()
            dd = (d - n * d.dot(n)).normalized()
            Ld = d.length
            plate(P, p0 - dd * 0.04, dd.cross(n), dd, [(-0.055, 0.0), (0.055, 0.0), (0.035, Ld + 0.08), (-0.035, Ld + 0.08)], -0.006, 0.016)


def p_cape_void(P, g):
    mat(g, "void", "cloth", "#1D1030", "#100820", "#3A2458", thread="#B26CFF")
    mat(g, "violet", "cloth", "#5A2FA8", "#3A1A78", "#7A4FD0", thread="#E0C8FF")
    mat(g, "silver", "steel", "#9A90B8", "#5E5878", "#D0C8E8", edge="#F0E8FF")
    mat(g, "rift", "lit", "#C89AFF", "#7A4FD0", "#F4E8FF")
    rows = drape_rows()
    motes = starfield(["#7A4FD0", "#B26CFF"], cell=0.13, density=0.10, r=0.010, seed=17)
    cape_cloth(P, "void", decal=over(motes, grad_y([(0.0, "#3A1A78"), (0.4, "#1D1030"), (1.0, "#1D1030")], rows[-1][0].y, rows[0][0].y)))
    collar_band(P, "violet", stitch=True, stitch_in=0.03)
    clasps(P, "silver", "disc", r=0.065)
    with comp(P, "rifts", "DETAIL", "rift", glow=True, relief="free",
              anim="pulse: the Neon rifts breathe from dim to bright on a 2.4 s loop"):
        for i, x, s_, ang, L in ((1, -0.30, 0.10, 18, 0.42), (1, -0.18, 0.45, -22, 0.30), (2, 0.35, 0.05, -15, 0.45), (2, 0.25, 0.45, 25, 0.28),
                                 (3, -0.40, 0.10, 12, 0.40), (4, 0.30, 0.15, -18, 0.40)):
            patch(P, rows, i, x, s_, ((-0.022, 0.0), (0.022, 0.0), (0.006, L), (-0.006, L)), ang=ang, t0=-0.004, t1=0.012)


# ─── Outfit sets: torso, sleeves, legs (A proud kit / B painted shell) ───────


def _fieldhand(P, g, S):
    mat(g, "shirt", "linen", "#E8DCC0", "#BFAE88", "#F4EEDC", thread="#BFAE88")
    mat(g, "denim", "canvas", "#4A6A9A", "#334C72", "#6A8AB8", thread="#E8A33D")
    mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
    mat(g, "boot", "leather", "#7A5230", "#54381E", "#96704A", thread="#E8D8B0")
    mat(g, "sole", "leather", "#3A3029", "#2A221C", "#5A4A3E")
    mat(g, "lace", "rope", "#E8D8B0", "#BCA878", "#F8EED0")
    mat(g, "patch", "cloth", "#C9462C", "#8E2E1C", "#E06A4A", thread="#F2D6C8")
    part = P.part
    if P.slot == "Torso":
        if S == "A":
            with comp(P, "shirt", "SHELL", "shirt"):
                torso_ring(P, -0.34, 1.125, 0.03)
            with comp(P, "overalls", "SHELL", "denim", stitch=True, stitch_in=0.035, double_stitch=True):
                torso_ring(P, -1.125, -0.28, 0.07, side=0.02)
            with comp(P, "bib", "TRIM", "denim", stitch=True, stitch_in=0.035, double_stitch=True):
                abox(P, (-0.42, -0.32, -0.445), (0.42, 0.50, -0.371), bevel=0.02, bev_edges=[("-z", "+y"), ("-z", "+x"), ("-z", "-x")])
            with comp(P, "bib pocket", "DETAIL", "denim", stitch=True, stitch_in=0.025):
                abox(P, (-0.22, 0.06, -0.47), (0.12, 0.36, -0.441), bevel=0.012, bev_edges=[("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
            with comp(P, "straps", "FASTENING", "denim", stitch=True, stitch_in=0.02):
                for s in (-1, 1):
                    strap(P, (s * 0.32, 0.44, -0.405), (s * 0.36, 1.125, -0.405), (0, 0, -1), 0.14, 0.03)
                    strap(P, (s * 0.40, 1.125, 0.405), (-s * 0.30, -0.27, 0.405), (0, 0, 1), 0.13, 0.03)
            for s in (-1, 1):
                stud(P, (s * 0.33, 0.43, -0.447), (0, 0, -1), r=0.045, h=0.022, mat="brass", name="buttons")
                stud(P, (s * 0.70, -0.45, -0.447), (0, 0, -1), r=0.035, h=0.018, mat="brass", name="buttons")
            with comp(P, "collar", "TRIM", "shirt"):
                for s in (-1, 1):
                    plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 1, 0)), [(s * 0.04, 1.12), (s * 0.30, 1.12), (s * 0.10, 0.92)], -0.44, -0.40, bevel=0.008)
    elif P.slot in ("ArmL", "ArmR"):
        o = 0.03 if S == "A" else 0.02
        with comp(P, "sleeve", "SHELL", "shirt", stitch=(S == "A"), stitch_in=0.03):
            limb_band(P, part, -0.06, 1.125, out=o, inner=0.012, bevel=0.012, chamfer=0.03)
            arm_top(P, part, 0.025 if S == "A" else 0.02, out=o)
        with comp(P, "rolled cuff", "TRIM", "shirt", stitch=(S == "A"), stitch_in=0.03, decal=ribs("#BFAE88", 0.4, 0.02, 0.0)):
            if S == "A":
                limb_band(P, part, -0.20, 0.06, out=0.085, inner=0.03, bevel=0.03, chamfer=0.05)
                limb_band(P, part, -0.10, -0.02, out=0.10, inner=0.035, bevel=0.02, chamfer=0.05)
            else:
                limb_band(P, part, -0.16, 0.02, out=0.05, inner=0.02, bevel=0.02, chamfer=0.035)
    else:
        leg = part
        if S == "A":
            with comp(P, "trousers", "SHELL", "denim", stitch=True, stitch_in=0.035):
                leg_ring(P, leg, -0.74, 1.125, 0.04)
            with comp(P, "turn-up", "TRIM", "denim", stitch=True, stitch_in=0.02):
                leg_ring(P, leg, -0.80, -0.64, 0.065, inner=0.02, bevel=0.025)
            if leg == "Right Leg":
                with comp(P, "knee patch", "DETAIL", "patch", stitch=True, stitch_in=0.02):
                    abox(P, (-0.20, -0.22, -0.437), (0.18, 0.14, -0.411), bevel=0.01, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
            with comp(P, "boot", "SHELL", "boot", stitch=True, stitch_in=0.03):
                leg_ring(P, leg, -1.125, -0.70, 0.07, inner=0.02, bevel=0.03)
                toe_cap(P, leg, -0.94, out=0.10, side=0.07)
            with comp(P, "welt", "TRIM", "sole"):
                leg_ring(P, leg, -1.125, -1.06, 0.10, inner=0.03, bevel=0.0)
            with comp(P, "laces", "FASTENING", "lace"):
                laces(P, leg, -0.92, -0.74, n=3, z=-0.447, w=0.11)
def _ranger(P, g, S):
    mat(g, "tunic", "cloth", "#4E7A3A", "#33542A", "#6E9A52", thread="#D8E8B8")
    mat(g, "trousers", "canvas", "#7A6448", "#54442E", "#977E5E", thread="#E8DCC0")
    mat(g, "leather", "leather", "#7A5230", "#54381E", "#96704A", thread="#F0E2BE")
    mat(g, "strap", "leather", "#5A3A22", "#3E2616", "#7A5232", thread="#E8D8B0")
    mat(g, "lace", "rope", "#EAD9B0", "#BCA878", "#F8EED0")
    mat(g, "wrap", "rope", "#B89A62", "#8A7044", "#D4B67A")
    metal(g, "steel", "steel")
    part = P.part
    if P.slot == "Torso":
        if S == "A":
            with comp(P, "tunic", "SHELL", "tunic", stitch=True, stitch_in=0.04,
                      decal=emblem_decal(planar((0, 0.86, -0.43), (1, 0, 0), (0, 1, 0), 1.0), lambda s, t: np.maximum(np.abs(s) - 0.16 * (t + 0.30) / 0.56, -t - 0.30),
                                         "#2A3E20", w=0.02, normal=(0, 0, -1))):
                torso_ring(P, -0.96, 1.125, 0.045)
            with comp(P, "hem", "TRIM", "tunic", stitch=True, stitch_in=0.03):
                torso_ring(P, -1.125, -0.94, 0.075, side=0.02, bevel=0.03)
            with comp(P, "lacing", "FASTENING", "lace"):
                for k in range(3):
                    y = 0.62 + k * 0.14
                    for sx in (-1, 1):
                        rod(P, (-0.10 * sx, y, -0.428), (0.10 * sx, y + 0.14, -0.428), 0.014, sides=4)
            with comp(P, "belt", "TRIM", "leather", stitch=True, stitch_in=0.03):
                belt_ring(P, -0.92, -0.70, out=0.085, left=0.03, right=0.012, bevel=0.028)
            with comp(P, "buckle", "FASTENING", "steel"):
                buckle(P, (0.0, -0.81, -0.462), (0, 0, -1), (0, 1, 0), 0.11, 0.14, bar=0.03, depth=0.03)
            with comp(P, "pouch", "TRIM", "leather", stitch=True, stitch_in=0.03):
                abox(P, (-0.68, -1.08, -0.62), (-0.36, -0.76, -0.45), bevel=0.03, bev_edges=[("-z", "-y"), ("-z", "+x"), ("-z", "-x"), ("-y", "+x"), ("-y", "-x")])
                plate(P, Vector((-0.52, -0.76, -0.625)), Vector((1, 0, 0)), rot_x((0, -1, 0), 8), [(-0.17, -0.02), (0.17, -0.02), (0.17, 0.12), (0.0, 0.17), (-0.17, 0.12)], 0.0, 0.03, bevel=0.012)
            with comp(P, "baldric", "FASTENING", "strap", stitch=True, stitch_in=0.02):
                strap(P, (0.55, 1.125, -0.42), (-0.62, -0.70, -0.42), (0, 0, -1), 0.13, 0.035)
                strap(P, (0.55, 1.125, 0.42), (-0.62, -0.70, 0.42), (0, 0, 1), 0.13, 0.035)
    elif P.slot in ("ArmL", "ArmR"):
        o = 0.045 if S == "A" else 0.02
        with comp(P, "sleeve", "SHELL", "tunic", stitch=(S == "A"), stitch_in=0.03):
            limb_band(P, part, -0.50, 1.125, out=o, inner=0.012, bevel=0.012, chamfer=0.03)
            arm_top(P, part, 0.025 if S == "A" else 0.02, out=o)
        if S == "A":
            with comp(P, "bracer", "TRIM", "leather", stitch=True, stitch_in=0.035):
                limb_band(P, part, -1.0, -0.46, out=0.07, inner=0.035, bevel=0.022, chamfer=0.045)
            with comp(P, "bracer lacing", "FASTENING", "lace"):
                xo = outer_x(part) * 1.0 + (-0.072 if part.startswith("Right") is False else 0.072)
                for k in range(3):
                    y = -0.92 + k * 0.15
                    for sz in (-1, 1):
                        rod(P, (xo, y, -0.10 * sz), (xo, y + 0.15, 0.10 * sz), 0.013, sides=4)
            with comp(P, "rolled edges", "TRIM", "leather"):
                limb_band(P, part, -1.02, -0.97, out=0.09, inner=0.04, bevel=0.018, chamfer=0.05)
                limb_band(P, part, -0.49, -0.44, out=0.09, inner=0.04, bevel=0.018, chamfer=0.05)
    else:
        leg = part
        if S == "A":
            with comp(P, "trousers", "SHELL", "trousers", stitch=True, stitch_in=0.035):
                leg_ring(P, leg, -0.60, 1.125, 0.035)
            with comp(P, "boot", "SHELL", "leather", stitch=True, stitch_in=0.03):
                leg_ring(P, leg, -1.125, -0.56, 0.06, inner=0.02, bevel=0.025)
                toe_cap(P, leg, -0.95, out=0.09, side=0.06)
            with comp(P, "boot cuff", "TRIM", "leather", stitch=True, stitch_in=0.02):
                leg_ring(P, leg, -0.64, -0.50, 0.09, inner=0.03, bevel=0.03)
            t8 = math.tan(math.radians(8))
            for k, y0 in enumerate((-1.00, -0.86, -0.72)):
                sg = 1 if k % 2 == 0 else -1
                with comp(P, "wraps", "FASTENING", "wrap"):
                    leg_ring(P, leg, y0, y0 + 0.06, 0.078, inner=0.03, bevel=0.0, chamfer=0.04)
            with comp(P, "welt", "TRIM", "strap"):
                leg_ring(P, leg, -1.125, -1.065, 0.09, inner=0.03, bevel=0.0)
def sunburst(s, t):
    out = sd_circle(s, t, 0, 0, 0.14)
    for k in range(12):
        a = math.tau * k / 12
        L = 0.44 if k % 2 == 0 else 0.32
        out = np.minimum(out, sd_seg(s, t, 0.0, 0.0, L * math.cos(a), L * math.sin(a), 0.035 if k % 2 == 0 else 0.025))
    return out


def _champion(P, g, S):
    mat(g, "navy", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#F2B82E")
    mat(g, "white", "linen", "#F2EEE4", "#CFC8B8", "#FFFFFF", thread="#2E4A86")
    mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
    mat(g, "boot", "leather", "#3A2A20", "#241A14", "#5A4434", thread="#C8A878")
    mat(g, "gem", "lit", "#5AE6E6", "#2AA6B6", "#E0FFFF")
    part = P.part
    if P.slot == "Torso":
        if S == "A":
            with comp(P, "shirt", "SHELL", "white"):
                torso_ring(P, -1.125, 1.125, 0.025)
            for z0, z1, nz in ((-0.44, -0.371, -1), (0.371, 0.44, 1)):
                with comp(P, "tabard", "SHELL", "navy", stitch=True, stitch_in=0.05, decal=emblem_decal(
                        planar((0, 0.40, 0.0), (1, 0, 0), (0, 1, 0), 0.62), sunburst, "#F2B82E", w=0.02, normal=(0, 0, nz), front=0.4) if nz < 0 else None):
                    abox(P, (-0.52, -1.125, z0), (0.52, 1.10, z1), bevel=0.02, bev_edges=[("-z" if nz < 0 else "+z", e) for e in ("+y", "-y", "+x", "-x")])
            with comp(P, "gold trim", "TRIM", "gold"):
                for nz, z in ((-1, -0.452), (1, 0.452)):
                    for x in (-0.50, 0.50):
                        rod(P, (x, -1.10, z), (x, 1.08, z), 0.022, sides=6)
                    rod(P, (-0.50, -1.10, z), (0.50, -1.10, z), 0.022, sides=6)
            with comp(P, "belt", "TRIM", "gold"):
                belt_ring(P, -0.95, -0.77, out=0.09, left=0.03, right=0.012, bevel=0.025)
            with comp(P, "buckle plate", "FASTENING", "gold"):
                abox(P, (-0.13, -0.98, -0.50), (0.13, -0.74, -0.46), bevel=0.016)
            with comp(P, "buckle gem", "DETAIL", "gem", glow=True, relief="free"):
                prism(P, (0.0, -0.86, -0.505), (0, 0, -1), 0.06, 0.016, sides=8, cap_bevel=0.01)
    elif P.slot in ("ArmL", "ArmR"):
        o = 0.03 if S == "A" else 0.02
        with comp(P, "sleeve", "SHELL", "white", stitch=(S == "A"), stitch_in=0.03):
            limb_band(P, part, -0.82, 1.125, out=o, inner=0.012, bevel=0.012, chamfer=0.03)
        with comp(P, "cuff", "TRIM", "navy", stitch=True, stitch_in=0.025, match_yield=(S == "B")):
            limb_band(P, part, -1.02, -0.78, out=0.07 if S == "A" else 0.045, inner=0.03, bevel=0.022, chamfer=0.045)
        with comp(P, "cuff band", "TRIM", "gold", match_yield=(S == "B")):
            limb_band(P, part, -0.82, -0.77, out=0.082 if S == "A" else 0.055, inner=0.035, bevel=0.012, chamfer=0.05)
        with comp(P, "epaulette", "TRIM", "navy", stitch=True, stitch_in=0.025, match_yield=(S == "B")):
            arm_top(P, part, 0.06 if S == "A" else 0.035, out=0.05 if S == "A" else 0.035)
        with comp(P, "fringe", "DETAIL", "gold", relief="free", match_yield=(S == "B")):
            xo = outer_x(part)
            sx = math.copysign(1.0, xo)
            for z in (-0.28, -0.14, 0.0, 0.14, 0.28):
                rod(P, (xo + sx * 0.055, 1.17, z), (xo + sx * 0.06, (0.96 if S == "A" else 1.02), z), 0.022, sides=5)
    else:
        leg = part
        def stripe(X):
            p = X["pos"]
            a = (np.abs(p[:, 0] - outer_x(leg)) < 0.02) | (np.abs(np.abs(p[:, 0]) - 0.395) < 0.0)
            a = a | ((np.abs(p[:, 0] - outer_x(leg) * 1.05) < 0.03) & (np.abs(X["nrm"][:, 0]) > 0.5) & (np.abs(p[:, 2]) < 0.05))
            return np.repeat(hx("#F2B82E")[None, :], len(p), 0), a.astype(float)
        with comp(P, "trousers", "SHELL", "navy", stitch=(S == "A"), stitch_in=0.035, decal=stripe):
            leg_ring(P, leg, -0.36, 1.125, 0.035 if S == "A" else 0.02, bevel=0.012, chamfer=0.03)
        with comp(P, "boot", "SHELL", "boot", stitch=True, stitch_in=0.03):
            leg_ring(P, leg, -1.125, -0.32, 0.06 if S == "A" else 0.045, inner=0.02, bevel=0.025)
            toe_cap(P, leg, -0.95, out=0.09 if S == "A" else 0.065, side=0.06 if S == "A" else 0.045)
        with comp(P, "boot top", "TRIM", "boot", stitch=True, stitch_in=0.02):
            leg_ring(P, leg, -0.40, -0.28, 0.085 if S == "A" else 0.06, inner=0.03, bevel=0.03)
        with comp(P, "welt", "TRIM", "boot"):
            leg_ring(P, leg, -1.125, -1.065, 0.09 if S == "A" else 0.07, inner=0.03, bevel=0.0)


def _stargazer(P, g, S):
    mat(g, "robe", "cloth", "#24245A", "#16163A", "#3A3A7A", thread="#D8DCF0")
    mat(g, "silver", "steel", "#C8CCD8", "#8A8E9A", "#E8ECF6", edge="#FFFFFF")
    mat(g, "sash", "cloth", "#7A4FD0", "#5A2FA8", "#9A70F0", thread="#E8DCFF")
    mat(g, "boot", "leather", "#3A2A4A", "#241A30", "#54406A", thread="#C8B8E8")
    mat(g, "star", "lit", "#F0E8FF", "#B8A8FF", "#FFFFFF")
    mat(g, "moon", "lit", "#D8F0FF", "#8AB8E8", "#FFFFFF")
    sky = starfield(["#D8DCF0", "#B8A8FF"], cell=0.13, density=0.12, r=0.011, seed=31, plane=(0, 1))
    part = P.part

    def star_at(at, n, size=0.075):
        n = Vector(n).normalized()
        eu = Vector((0, 1, 0)).cross(n).normalized()
        sparkle(P, Vector(at) - n * 0.004, eu, n.cross(eu).normalized(), size=size, w=size * 0.3, t0=-0.004, t1=0.016)
    if P.slot == "Torso":
        o = 0.04 if S == "A" else 0.02
        sash = (lambda X: (np.repeat(hx("#7A4FD0")[None, :], len(X["pos"]), 0),
                           ((np.abs((X["pos"][:, 0] + 0.55) * (-0.75 - 1.125) - (X["pos"][:, 1] - 1.125) * (0.62 + 0.55)) / math.hypot(1.875, 1.17) < 0.07)
                            & (np.abs(X["nrm"][:, 2]) > 0.5)).astype(float)))
        with comp(P, "robe", "SHELL", "robe", stitch=(S == "A"), stitch_in=0.04, decal=over(sky, sash) if S == "B" else sky):
            torso_ring(P, -1.125, 1.125, o, side=0.012, bevel=0.016 if S == "A" else 0.012, chamfer=0.03)
        if S == "A":
            with comp(P, "hem", "TRIM", "silver"):
                torso_ring(P, -1.125, -1.04, 0.06, side=0.02, bevel=0.016)
            with comp(P, "sash", "TRIM", "sash", stitch=True, stitch_in=0.02):
                strap(P, (-0.55, 1.125, -0.415), (0.62, -0.75, -0.415), (0, 0, -1), 0.15, 0.035)
                strap(P, (-0.55, 1.125, 0.415), (0.62, -0.75, 0.415), (0, 0, 1), 0.15, 0.035)
        with comp(P, "clasp", "FASTENING", "silver", match_yield=(S == "B")):
            prism(P, (-0.32, 0.72, -0.44 if S == "A" else -0.40), (0, 0, -1), 0.10, 0.02, sides=10, cap_bevel=0.01)
        with comp(P, "moonstone", "DETAIL", "moon", glow=True, relief="free", match_yield=(S == "B")):
            blob(P, (-0.32, 0.72, -0.465 if S == "A" else -0.425), (0.06, 0.06, 0.025), n_lon=8, n_lat=1)
        with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
            z = -0.375 - o
            for x, y in ((0.30, 0.55), (0.10, -0.20), (-0.40, -0.50)):
                star_at((x, y, z), (0, 0, -1))
    elif P.slot in ("ArmL", "ArmR"):
        o = 0.04 if S == "A" else 0.02
        with comp(P, "sleeve", "SHELL", "robe", stitch=(S == "A"), stitch_in=0.03, decal=sky):
            limb_band(P, part, -0.66, 1.125, out=o, inner=0.012, bevel=0.012, chamfer=0.03)
            arm_top(P, part, 0.025 if S == "A" else 0.02, out=o)
        s = side_of(part)
        fl = 0.16 if S == "A" else 0.09
        b0 = (-0.375 - (fl if s > 0 else 0.03), 0.375 + (0.03 if s > 0 else fl), -0.375 - fl, 0.375 + fl)
        b1 = (-0.375 - o - 0.01, 0.375 + o + 0.01, -0.375 - o - 0.01, 0.375 + o + 0.01)
        with comp(P, "bell cuff", "TRIM", "robe", stitch=True, stitch_in=0.03, decal=sky, match_yield=(S == "B")):
            frustum(P, -1.02, -0.62, b0, b1, skip=(), bevel=0.02, arm=part)
        with comp(P, "cuff trim", "TRIM", "silver", match_yield=(S == "B")):
            b2 = tuple(v + (0.02 if i % 2 else -0.02) for i, v in enumerate(b0))
            frustum(P, -1.04, -0.98, b2, b2, skip=(), bevel=0.012, arm=part)
        with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
            xo = outer_x(part)
            star_at((xo + math.copysign(o, xo), 0.30, 0.0), (math.copysign(1, xo), 0, 0))
    else:
        leg = part
        o = 0.045 if S == "A" else 0.02
        with comp(P, "robe legs", "SHELL", "robe", stitch=(S == "A"), stitch_in=0.035, decal=sky):
            leg_ring(P, leg, -0.56, 1.125, o, bevel=0.014, chamfer=0.03)
        with comp(P, "boot", "SHELL", "boot", stitch=True, stitch_in=0.03):
            leg_ring(P, leg, -1.125, -0.52, 0.055 if S == "A" else 0.045, inner=0.02, bevel=0.025)
            toe_cap(P, leg, -0.96, out=0.10 if S == "A" else 0.07, side=0.05)
        with comp(P, "boot top", "TRIM", "silver"):
            leg_ring(P, leg, -0.58, -0.50, 0.075 if S == "A" else 0.06, inner=0.03, bevel=0.016)
        with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
            xo = outer_x(leg)
            star_at((xo + math.copysign(o, xo), 0.25, 0.0), (math.copysign(1, xo), 0, 0), size=0.07)


def _loose(P, g, S, set_):
    """Direction B "Loose drape": the same four sets as sculpted garments that leave the body (skirts, puffs, flares)."""
    part = P.part
    if set_ == "FieldHand":
        mat(g, "shirt", "linen", "#E8DCC0", "#BFAE88", "#F4EEDC", thread="#BFAE88")
        mat(g, "denim", "canvas", "#4A6A9A", "#334C72", "#6A8AB8", thread="#E8A33D")
        mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
        mat(g, "boot", "leather", "#7A5230", "#54381E", "#96704A", thread="#E8D8B0")
        mat(g, "sole", "leather", "#3A3029", "#2A221C", "#5A4A3E")
        mat(g, "kerchief", "cloth", "#C9462C", "#8E2E1C", "#E06A4A", thread="#F2D6C8")
        if P.slot == "Torso":
            with comp(P, "shirt", "SHELL", "shirt"):
                torso_ring(P, -0.34, 1.125, 0.03)
            with comp(P, "overalls", "SHELL", "denim", stitch=True, stitch_in=0.035, double_stitch=True):
                torso_ring(P, -1.125, -0.28, 0.08, side=0.02)
            with comp(P, "bib", "TRIM", "denim", stitch=True, stitch_in=0.035, double_stitch=True):
                abox(P, (-0.46, -0.32, -0.46), (0.46, 0.52, -0.371), bevel=0.03, bev_edges=[("-z", "+y"), ("-z", "+x"), ("-z", "-x")])
            with comp(P, "patch pocket", "DETAIL", "denim", stitch=True, stitch_in=0.025):
                abox(P, (-0.26, 0.02, -0.50), (0.18, 0.40, -0.455), bevel=0.016, bev_edges=[("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
            with comp(P, "straps", "FASTENING", "denim", stitch=True, stitch_in=0.02):
                for s_ in (-1, 1):
                    strap(P, (s_ * 0.34, 0.46, -0.405), (s_ * 0.38, 1.125, -0.405), (0, 0, -1), 0.16, 0.035)
                    strap(P, (s_ * 0.42, 1.125, 0.405), (-s_ * 0.30, -0.27, 0.405), (0, 0, 1), 0.15, 0.035)
            for s_ in (-1, 1):
                stud(P, (s_ * 0.35, 0.45, -0.462), (0, 0, -1), r=0.055, h=0.026, mat="brass", name="buttons")
            with comp(P, "neckerchief", "DETAIL", "kerchief", decal=ribs("#E06A4A", 0.12, 0.02, 0.35)):
                plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 1, 0)), [(-0.40, 1.12), (0.40, 1.12), (0.0, 0.66)], -0.47, -0.43, bevel=0.012)
                blob(P, (0.28, 1.02, -0.49), (0.10, 0.08, 0.06), n_lon=8, n_lat=2)
        elif "Arm" in part:
            with comp(P, "sleeve", "SHELL", "shirt"):
                limb_band(P, part, -0.10, 1.125, out=0.035, inner=0.012, bevel=0.012, chamfer=0.03)
                arm_top(P, part, 0.03, out=0.035)
            with comp(P, "rolled puff", "TRIM", "shirt", decal=ribs("#BFAE88", 0.05, 0.012, 0.4, axis=1)):
                round_puff(P, part, -0.32, 0.12, 0.66)
        else:
            with comp(P, "baggy leg", "SHELL", "denim", stitch=True, stitch_in=0.035):
                limb_flare(P, part, -0.62, 1.125, 0.11, 0.05)
            with comp(P, "turn-up", "TRIM", "denim", stitch=True, stitch_in=0.02):
                puff(P, part, -0.76, -0.56, 0.15, rest=0.10)
            with comp(P, "boot", "SHELL", "boot", stitch=True, stitch_in=0.03):
                leg_ring(P, part, -1.125, -0.70, 0.07, inner=0.02, bevel=0.03)
                toe_cap(P, part, -0.94, out=0.11, side=0.07)
            with comp(P, "welt", "TRIM", "sole"):
                leg_ring(P, part, -1.125, -1.06, 0.10, inner=0.03, bevel=0.0)
    elif set_ == "Ranger":
        mat(g, "tunic", "cloth", "#4E7A3A", "#33542A", "#6E9A52", thread="#D8E8B8")
        mat(g, "trousers", "canvas", "#7A6448", "#54442E", "#977E5E", thread="#E8DCC0")
        mat(g, "leather", "leather", "#7A5230", "#54381E", "#96704A", thread="#F0E2BE")
        mat(g, "strap", "leather", "#5A3A22", "#3E2616", "#7A5232", thread="#E8D8B0")
        mat(g, "lace", "rope", "#EAD9B0", "#BCA878", "#F8EED0")
        metal(g, "steel", "steel")
        if P.slot == "Torso":
            with comp(P, "tunic", "SHELL", "tunic", stitch=True, stitch_in=0.04):
                torso_ring(P, -1.0, 1.125, 0.045)
            with comp(P, "tunic skirt", "SHELL", "tunic", decal=band_y("#3E6A2E", -1.70, -1.40)):
                hip_skirt(P, -0.95, 0.62, 0.13, front=0.05, n=3, k=0.035)
            with comp(P, "cowl", "TRIM", "tunic"):
                rod(P, (-0.62, 1.03, -0.46), (0.62, 1.03, -0.46), 0.10, sides=10, phase=0.2)
                for s_ in (-1, 1):
                    blob(P, (s_ * 0.66, 1.03, -0.38), (0.12, 0.11, 0.16), n_lon=8, n_lat=2)
            with comp(P, "belt", "TRIM", "leather", stitch=True, stitch_in=0.03):
                torso_ring(P, -1.04, -0.84, 0.11, side=0.08, bevel=0.03, chamfer=0.06)
            with comp(P, "buckle", "FASTENING", "steel"):
                buckle(P, (0.0, -0.94, -0.487), (0, 0, -1), (0, 1, 0), 0.12, 0.14, bar=0.03, depth=0.03)
            with comp(P, "baldric", "FASTENING", "strap", stitch=True, stitch_in=0.02):
                strap(P, (0.55, 1.125, -0.42), (-0.62, -0.84, -0.42), (0, 0, -1), 0.13, 0.035)
        elif "Arm" in part:
            with comp(P, "sleeve", "SHELL", "tunic", stitch=True, stitch_in=0.03):
                limb_band(P, part, -0.50, 1.125, out=0.045, inner=0.012, bevel=0.012, chamfer=0.03)
                arm_top(P, part, 0.03, out=0.045)
            with comp(P, "flared bracer", "TRIM", "leather", stitch=True, stitch_in=0.03):
                round_sleeve(P, part, -1.02, -0.44, 0.66, 0.56)
        else:
            with comp(P, "trousers", "SHELL", "trousers", stitch=True, stitch_in=0.035):
                leg_ring(P, part, -0.56, 1.125, 0.035)
            with comp(P, "boot", "SHELL", "leather", stitch=True, stitch_in=0.03):
                leg_ring(P, part, -1.125, -0.56, 0.06, inner=0.02, bevel=0.025)
                toe_cap(P, part, -0.95, out=0.10, side=0.06)
            with comp(P, "folded boot top", "TRIM", "leather", stitch=True, stitch_in=0.02):
                limb_flare(P, part, -0.64, -0.36, 0.07, 0.15)
            with comp(P, "welt", "TRIM", "strap"):
                leg_ring(P, part, -1.125, -1.065, 0.09, inner=0.03, bevel=0.0)
    elif set_ == "Champion":
        mat(g, "navy", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#F2B82E")
        mat(g, "white", "linen", "#F2EEE4", "#CFC8B8", "#FFFFFF", thread="#2E4A86")
        mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
        mat(g, "boot", "leather", "#3A2A20", "#241A14", "#5A4434", thread="#C8A878")
        mat(g, "gem", "lit", "#5AE6E6", "#2AA6B6", "#E0FFFF")
        if P.slot == "Torso":
            with comp(P, "shirt", "SHELL", "white"):
                torso_ring(P, -1.125, 1.125, 0.025)
            for z0, z1, nz in ((-0.44, -0.371, -1), (0.371, 0.44, 1)):
                with comp(P, "tabard", "SHELL", "navy", stitch=True, stitch_in=0.05, decal=emblem_decal(
                        planar((0, 0.40, 0.0), (1, 0, 0), (0, 1, 0), 0.62), sunburst, "#F2B82E", w=0.02, normal=(0, 0, nz), front=0.4) if nz < 0 else None):
                    abox(P, (-0.52, -1.0, z0), (0.52, 1.10, z1), bevel=0.02, bev_edges=[("-z" if nz < 0 else "+z", e) for e in ("+y", "-y", "+x", "-x")])
            with comp(P, "tabard flaps", "SHELL", "navy", decal=band_y("#E8B030", -1.80, -1.62)):
                for sz in (-1, 1):
                    pleat_panel(P, (0.0, -0.94, sz * 0.43), (1, 0, 0), (0, -0.72, sz * 0.10), (0, 0, sz), 1.04, 1.16, 0.74, n=3, k=0.03)
            with comp(P, "belt", "TRIM", "gold"):
                torso_ring(P, -0.98, -0.80, 0.11, side=0.06, bevel=0.025, chamfer=0.06)
            with comp(P, "buckle plate", "FASTENING", "gold"):
                abox(P, (-0.14, -1.0, -0.52), (0.14, -0.78, -0.48), bevel=0.016)
            with comp(P, "buckle gem", "DETAIL", "gem", glow=True, relief="free"):
                prism(P, (0.0, -0.89, -0.525), (0, 0, -1), 0.065, 0.016, sides=8, cap_bevel=0.01)
        elif "Arm" in part:
            with comp(P, "sleeve", "SHELL", "white"):
                limb_band(P, part, -0.72, 1.125, out=0.03, inner=0.012, bevel=0.012, chamfer=0.03)
            with comp(P, "puffed shoulder", "TRIM", "navy", stitch=True, stitch_in=0.03):
                round_puff(P, part, 0.40, 1.12, 0.70)
            with comp(P, "fringe", "DETAIL", "gold", relief="free"):
                xo = outer_x(part)
                sx = math.copysign(1.0, xo)
                for z in (-0.24, -0.12, 0.0, 0.12, 0.24):
                    rod(P, (xo + sx * 0.12, 0.80, z), (xo + sx * 0.16, 0.56, z), 0.022, sides=5)
            with comp(P, "gauntlet cuff", "TRIM", "navy", stitch=True, stitch_in=0.025):
                round_sleeve(P, part, -1.05, -0.66, 0.70, 0.56)
            with comp(P, "cuff band", "TRIM", "gold"):
                round_sleeve(P, part, -1.07, -1.00, 0.72, 0.715)
        else:
            with comp(P, "trousers", "SHELL", "navy", stitch=True, stitch_in=0.035):
                leg_ring(P, part, -0.36, 1.125, 0.035, bevel=0.012, chamfer=0.03)
            with comp(P, "boot", "SHELL", "boot", stitch=True, stitch_in=0.03):
                leg_ring(P, part, -1.125, -0.36, 0.06, inner=0.02, bevel=0.025)
                toe_cap(P, part, -0.95, out=0.10, side=0.06)
            with comp(P, "flared boot top", "TRIM", "boot", stitch=True, stitch_in=0.02):
                limb_flare(P, part, -0.44, -0.16, 0.07, 0.15)
            with comp(P, "welt", "TRIM", "boot"):
                leg_ring(P, part, -1.125, -1.065, 0.09, inner=0.03, bevel=0.0)
    else:
        mat(g, "robe", "cloth", "#24245A", "#16163A", "#3A3A7A", thread="#D8DCF0")
        mat(g, "silver", "steel", "#C8CCD8", "#8A8E9A", "#E8ECF6", edge="#FFFFFF")
        mat(g, "sash", "cloth", "#7A4FD0", "#5A2FA8", "#9A70F0", thread="#E8DCFF")
        mat(g, "boot", "leather", "#3A2A4A", "#241A30", "#54406A", thread="#C8B8E8")
        mat(g, "star", "lit", "#F0E8FF", "#B8A8FF", "#FFFFFF")
        mat(g, "moon", "lit", "#D8F0FF", "#8AB8E8", "#FFFFFF")
        sky = starfield(["#D8DCF0", "#B8A8FF"], cell=0.08, density=0.35, r=0.014, seed=31)

        def star_at(at, n, size=0.075):
            n = Vector(n).normalized()
            eu = Vector((0, 1, 0)).cross(n).normalized()
            sparkle(P, Vector(at) - n * 0.004, eu, n.cross(eu).normalized(), size=size, w=size * 0.3, t0=-0.004, t1=0.016)
        if P.slot == "Torso":
            with comp(P, "robe", "SHELL", "robe", stitch=True, stitch_in=0.04, decal=sky):
                torso_ring(P, -1.0, 1.125, 0.04, side=0.012, bevel=0.016, chamfer=0.03)
            with comp(P, "robe skirt", "SHELL", "robe", decal=over(sky, band_y("#C8CCD8", -2.05, -1.86))):
                hip_skirt(P, -0.95, 0.90, 0.24, front=0.05, n=3, k=0.04)
            with comp(P, "sash", "TRIM", "sash", stitch=True, stitch_in=0.02):
                torso_ring(P, -1.02, -0.82, 0.10, side=0.08, bevel=0.03, chamfer=0.06)
                plate(P, Vector((0.30, -0.90, -0.485)), Vector((-1, 0, 0)), rot_z((0, -1, 0), -6), [(-0.08, 0.0), (0.08, 0.0), (0.09, 0.62), (-0.07, 0.60)], -0.012, 0.012)
                plate(P, Vector((0.48, -0.90, -0.48)), Vector((-1, 0, 0)), rot_z((0, -1, 0), 8), [(-0.07, 0.0), (0.07, 0.0), (0.08, 0.50), (-0.06, 0.48)], -0.012, 0.012)
            with comp(P, "clasp", "FASTENING", "silver"):
                prism(P, (0.30, -0.92, -0.50), (0, 0, -1), 0.10, 0.02, sides=10, cap_bevel=0.01)
            with comp(P, "moonstone", "DETAIL", "moon", glow=True, relief="free"):
                blob(P, (0.30, -0.92, -0.525), (0.06, 0.06, 0.025), n_lon=8, n_lat=1)
            with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
                for x, y in ((0.30, 0.55), (-0.25, 0.20), (-0.40, -0.55)):
                    star_at((x, y, -0.415), (0, 0, -1))
        elif "Arm" in part:
            with comp(P, "sleeve", "SHELL", "robe", stitch=True, stitch_in=0.03, decal=sky):
                limb_band(P, part, -0.42, 1.125, out=0.04, inner=0.012, bevel=0.012, chamfer=0.03)
                arm_top(P, part, 0.03, out=0.04)
            with comp(P, "bell sleeve", "TRIM", "robe", stitch=True, stitch_in=0.03, decal=sky):
                round_sleeve(P, part, -1.08, -0.38, 0.80, 0.56)
            with comp(P, "cuff trim", "TRIM", "silver"):
                round_sleeve(P, part, -1.10, -1.03, 0.82, 0.815)
            with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
                xo = outer_x(part)
                star_at((xo + math.copysign(0.04, xo), 0.70, 0.0), (math.copysign(1, xo), 0, 0))
        else:
            with comp(P, "robe legs", "SHELL", "robe", stitch=True, stitch_in=0.035, decal=sky):
                leg_ring(P, part, -0.56, 1.125, 0.045, bevel=0.014, chamfer=0.03)
            with comp(P, "boot", "SHELL", "boot", stitch=True, stitch_in=0.03):
                leg_ring(P, part, -1.125, -0.52, 0.055, inner=0.02, bevel=0.025)
                toe_cap(P, part, -0.96, out=0.12, side=0.05)
            with comp(P, "boot cuff", "TRIM", "silver"):
                limb_flare(P, part, -0.60, -0.46, 0.08, 0.11, bevel=0.016)


def acorn_cupule(X):
    u, v = X["uvc"][:, 0], X["uvc"][:, 1]
    a, b = u / 0.13, v / 0.11
    j = np.floor(b)
    a2 = a + 0.5 * (j % 2)
    s, t = a2 - np.floor(a2) - 0.5, b - j
    tipd = np.hypot(s * 1.1, t - 0.25)
    lt = aa(tipd - 0.28, 0.06) * 0.55
    rim = aa(np.abs(np.hypot(s, t - 0.1) - 0.45) - 0.05, 0.04) * 0.5
    rgb = np.where((lt > rim)[:, None], hx("#C89A60")[None, :], hx("#4A2C14")[None, :])
    return rgb, np.maximum(lt, rim)


def curl(P, pts, radii, sides=6):
    for i in range(len(pts) - 1):
        rod(P, pts[i], pts[i + 1], radii[min(i, len(radii) - 1)], sides=sides, extend=0.025, phase=0.3)


def oak_leaf(P, o, eu, ev, L=0.5, w=0.2, t=0.014):
    """A lobed oak leaf from three convex plates along its midrib."""
    for k, (y0, y1, ww) in enumerate(((0.0, 0.40, 0.75), (0.30, 0.72, 1.0), (0.62, 1.0, 0.7))):
        plate(P, o, eu, ev, [(-0.04 * w / 0.2, y0 * L), (0.04 * w / 0.2, y0 * L), (w * ww, (y0 + y1) / 2 * L), (0.0, y1 * L), (-w * ww, (y0 + y1) / 2 * L)],
              -t, t, bevel=0.005)


def p_hat_acorn_b(P, g):
    mat(g, "cup", "leather", "#8A5A30", "#5E3A1C", "#B88450", thread="#D8B884")
    mat(g, "stem", "wood", "#6E4527", "#4A2E18", "#8E6340", grain=(0, 1, 0))
    mat(g, "leaf", "leaf", "#C9822E", "#8E5418", "#E0A050")
    with comp(P, "cupule", "SHELL", "cup", decal=acorn_cupule):
        rounded_cap(P, Vector((-0.93, 0.30, -0.93)), Vector((0.93, 1.30, 0.93)), 0.58, cuts=(((0, -1, 0), (0, 0.42, 0), True),), r_side=0.52)
    with comp(P, "rim", "TRIM", "cup", stitch=True, stitch_in=0.04):
        head_ring(P, 0.24, 0.50, off=0.17, bevel=0.06, chamfer=0.24)
    with comp(P, "curled stem", "DETAIL", "stem", relief="free"):
        curl(P, [Vector(q) for q in ((0.0, 1.10, 0.0), (0.03, 1.34, -0.02), (0.12, 1.52, -0.06), (0.28, 1.58, -0.10), (0.40, 1.52, -0.12))],
             (0.10, 0.085, 0.07, 0.055))
    with comp(P, "oak leaf", "DETAIL", "leaf", relief="free", decal=ribs("#E8B870", 0.6, 0.02, 0.6, axis=1)):
        oak_leaf(P, Vector((0.50, 1.04, -0.66)), Vector((0.62, 0.0, 0.78)).normalized(), rot_x((0.0, 1.0, 0.0), -36), L=0.62, w=0.21)


def p_hat_strawsun(P, g):
    mat(g, "straw", "wicker", "#E2C27A", "#B8944A", "#F4DCA0")
    mat(g, "ribbon", "cloth", "#B8462C", "#86301C", "#D86A4A", thread="#F2D6C8")
    mat(g, "petal", "plain", "#F4EEDA", "#D8CCAA", "#FFFAEC")
    mat(g, "heart", "painted", "#E8B030", "#B88418", "#FFD860")
    weave = ribs("#9A7838", 0.06, 0.016, 0.45, axis=0)
    with comp(P, "crown", "SHELL", "straw", decal=over(weave, ribs("#9A7838", 0.06, 0.012, 0.3, axis=1))):
        rounded_cap(P, Vector((-0.90, 0.36, -0.90)), Vector((0.90, 1.26, 0.90)), 0.48, cuts=(((0, -1, 0), (0, 0.46, 0), True),), r_side=0.50)
    with comp(P, "brim", "SHELL", "straw", relief="free", decal=ribs("#9A7838", 0.07, 0.014, 0.4, axis=0)):
        pts = [(1.42 * math.cos(math.tau * k / 20), 1.36 * math.sin(math.tau * k / 20)) for k in range(20)]
        plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, -1)), pts, 0.40, 0.46, bevel=0.02, back_bevel=0.02)
    with comp(P, "ribbon", "TRIM", "ribbon", stitch=True, stitch_in=0.03):
        head_ring(P, 0.46, 0.66, off=0.17, bevel=0.03, chamfer=0.30)
    with comp(P, "ribbon tails", "DETAIL", "ribbon", relief="free"):
        for s, ang in ((-1, 12), (1, -10)):
            o = Vector((0.58 + s * 0.06, 0.60, 0.88))
            plate(P, o, Vector((1, 0, 0)), rot_z((0, -1, 0), ang * s), [(-0.07, 0.0), (0.07, 0.0), (0.08, 0.42), (0.0, 0.36), (-0.08, 0.42)], -0.014, 0.014)
    with comp(P, "daisy", "DETAIL", "petal", relief="free"):
        c = Vector((-0.56, 0.58, -0.94))
        for k in range(6):
            a = math.tau * k / 6
            d = Vector((math.cos(a), math.sin(a), 0.0))
            plate(P, c, Vector((1, 0, 0)), Vector((0, 1, 0)), [(d.x * 0.03 - d.y * 0.045, d.y * 0.03 + d.x * 0.045), (d.x * 0.17 - d.y * 0.04, d.y * 0.17 + d.x * 0.04),
                                                             (d.x * 0.20, d.y * 0.20), (d.x * 0.17 + d.y * 0.04, d.y * 0.17 - d.x * 0.04),
                                                             (d.x * 0.03 + d.y * 0.045, d.y * 0.03 - d.x * 0.045)], -0.03, -0.01)
    with comp(P, "daisy heart", "DETAIL", "heart", relief="free"):
        blob(P, (-0.56, 0.58, -0.975), (0.07, 0.07, 0.035), n_lon=8, n_lat=1)


def p_hat_nightcap_b(P, g):
    mat(g, "navy", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#EFE3C8")
    mat(g, "cream", "cloth", "#E8D9B4", "#C0B08A", "#F6ECD0", thread="#2E4A86")
    mat(g, "pom", "cloth", "#F4EEDC", "#C8C0B0", "#FFFFFF")
    with comp(P, "crown", "SHELL", "navy", decal=ribs("#1E3260", 0.09, 0.024, 0.32)):
        rounded_cap(P, Vector((-0.91, 0.30, -0.91)), Vector((0.91, 1.12, 0.91)), 0.48, cuts=(((0, -1, 0), (0, 0.48, 0), True),), r_side=0.48)
    with comp(P, "cuff", "TRIM", "cream", stitch=True, stitch_in=0.04, decal=ribs("#C0B08A", 0.09, 0.02, 0.4)):
        head_ring(P, 0.24, 0.58, off=0.15, bevel=0.05, chamfer=0.22)
    segs = (((0.0, 0.96, 0.10), (0.08, 1.40, 0.18), 0.70, 0.52), ((0.06, 1.36, 0.18), (0.36, 1.70, 0.30), 0.54, 0.40),
            ((0.32, 1.66, 0.30), (0.78, 1.78, 0.40), 0.41, 0.30), ((0.74, 1.79, 0.40), (1.12, 1.56, 0.46), 0.31, 0.22),
            ((1.10, 1.59, 0.46), (1.26, 1.20, 0.50), 0.23, 0.15))
    for i, (c0, c1, r0, r1) in enumerate(segs):
        with comp(P, "stripes", "SHELL", "cream" if i % 2 else "navy", decal=ribs("#1E3260" if i % 2 == 0 else "#C0B08A", 0.09, 0.02, 0.3)):
            cone(P, c0, c1, r0, r1, sides=12)
    with comp(P, "pompom", "DETAIL", "pom", relief="free", decal=speckle("#C8C0B0", 60.0, 0.66, 0.5)):
        pc, pr = Vector((1.28, 1.08, 0.50)), 0.21
        blob(P, pc, (pr, pr * 0.92, pr), n_lon=10, n_lat=3)
        for k in range(6):
            a = math.tau * k / 6 + 0.4
            blob(P, pc + Vector((math.cos(a) * pr * 0.6, (0.04 if k % 2 else -0.03), math.sin(a) * pr * 0.6)), (pr * 0.5, pr * 0.46, pr * 0.5), n_lon=7, n_lat=2, phase=a)


def p_hat_bolete(P, g):
    mat(g, "cap", "painted", "#8E4A22", "#5E2E14", "#B86A3A")
    mat(g, "pores", "plain", "#E8C870", "#B8964A", "#F6E2A0")
    mat(g, "stalk", "plain", "#EADCB8", "#C2B08A", "#F8F0DA")
    mat(g, "moss", "leaf", "#6E9A3C", "#4A6A26", "#8FAE4A")
    with comp(P, "cap", "SHELL", "cap", decal=over(speckle("#D8A070", 26.0, 0.80, 0.45, seed=5), grad_y([(0.0, "#6A3418"), (0.6, "#8E4A22"), (1.0, "#A85E30")], 0.6, 1.5))):
        rounded_cap(P, Vector((-1.06, 0.56, -1.06)), Vector((1.06, 1.66, 1.06)), 0.62, cuts=(((0, -1, 0), (0, 0.64, 0), True),), r_side=0.74)
    with comp(P, "pore rim", "TRIM", "pores", relief="free", decal=speckle("#9A7438", 90.0, 0.55, 0.7, seed=8)):
        pts = [(1.02 * math.cos(math.tau * k / 18), 1.02 * math.sin(math.tau * k / 18)) for k in range(18)]
        plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, -1)), pts, 0.58, 0.68, bevel=0.02, back_bevel=0.012)
    with comp(P, "stalk collar", "TRIM", "stalk", stitch=False):
        head_ring(P, 0.30, 0.60, off=0.07, bevel=0.03, chamfer=0.16)
    with comp(P, "moss tuft", "DETAIL", "moss", relief="free"):
        for k, (x, z, h) in enumerate(((0.30, -0.22, 0.20), (0.40, -0.10, 0.16), (0.22, -0.06, 0.14))):
            plate(P, Vector((x, 1.60, z)), Vector((1, 0, 0)), rot_x((0, 1, 0), -12 + 9 * k), [(-0.035, 0.0), (0.035, 0.0), (0.0, h)], -0.014, 0.014)


def p_hat_trapper(P, g):
    mat(g, "hide", "leather", "#7A4E2E", "#54341C", "#9A6E4A", thread="#E8D0A0")
    mat(g, "fur", "cloth", "#D8C8A8", "#A8946E", "#F0E4C8")
    mat(g, "cord", "rope", "#6E4A2E", "#4A301C", "#8E6A48")
    furd = speckle("#8E7A56", 70.0, 0.55, 0.65, seed=11)
    with comp(P, "crown", "SHELL", "hide", stitch=True, stitch_in=0.05, decal=quilt("#54341C", 0.34, 0.012, 0.45)):
        rounded_cap(P, Vector((-0.90, 0.30, -0.90)), Vector((0.90, 1.18, 0.90)), 0.40, cuts=(((0, -1, 0), (0, 0.44, 0), True),), r_side=0.44)
    with comp(P, "fur band", "TRIM", "fur", decal=furd):
        head_ring(P, 0.26, 0.62, off=0.18, bevel=0.07, chamfer=0.26)
    with comp(P, "front flap", "TRIM", "fur", relief="free", decal=furd):
        plate(P, Vector((0, 0.50, -0.90)), Vector((1, 0, 0)), rot_x((0, 1, 0), -18), [(-0.74, 0.0), (0.74, 0.0), (0.64, 0.44), (-0.64, 0.44)], -0.06, 0.05, bevel=0.03)
    for s in (-1, 1):
        with comp(P, "ear flaps", "SHELL", "hide", stitch=True, stitch_in=0.04):
            plate(P, Vector((s * 0.80, 0.34, 0.0)), Vector((0, 0, -s)), Vector((0, -1, 0)), [(-0.42, 0.0), (0.42, 0.0), (0.38, 0.72), (0.0, 0.86), (-0.38, 0.72)],
                  -0.03, 0.05, bevel=0.025)
        with comp(P, "flap fur", "TRIM", "fur", relief="free", decal=furd):
            plate(P, Vector((s * 0.80, 0.34, 0.0)), Vector((0, 0, -s)), Vector((0, -1, 0)), [(-0.34, 0.08), (0.34, 0.08), (0.30, 0.66), (0.0, 0.78), (-0.30, 0.66)],
                  -0.05, -0.01, bevel=0.0)
        with comp(P, "ties", "FASTENING", "cord", relief="free"):
            rod(P, (s * 0.86, -0.50, 0.0), (s * 0.90, -0.84, 0.06), 0.024, sides=5)
    with comp(P, "pom", "DETAIL", "fur", relief="free", decal=furd):
        blob(P, (0.0, 1.20, 0.0), (0.16, 0.12, 0.16), n_lon=8, n_lat=2)


def p_hat_tricorn(P, g):
    mat(g, "felt", "cloth", "#2A3350", "#1A2036", "#3E4A70", thread="#D8B860")
    mat(g, "gold", "steel", "#E0B040", "#9A7420", "#FFE080", edge="#FFF2C0")
    mat(g, "rosette", "cloth", "#E8DCC0", "#BCAE8E", "#FAF2DC")
    mat(g, "feather", "cloth", "#F2EEE2", "#C8C0A8", "#FFFFFF")
    with comp(P, "crown", "SHELL", "felt", stitch=False):
        rounded_cap(P, Vector((-0.88, 0.34, -0.88)), Vector((0.88, 1.14, 0.88)), 0.36, cuts=(((0, -1, 0), (0, 0.46, 0), True),), r_side=0.40)
    with comp(P, "band", "TRIM", "felt", stitch=True, stitch_in=0.03):
        head_ring(P, 0.40, 0.58, off=0.10, bevel=0.02, chamfer=0.16)
    corners = []
    R = 1.62
    for k in range(3):
        a = math.radians(120.0 * k)
        corners.append(Vector((math.sin(a) * R, 0.0, -math.cos(a) * R)))
    for k in range(3):
        a_, b_ = corners[k], corners[(k + 1) % 3]
        mid = (a_ + b_) / 2
        out = Vector((mid.x, 0.0, mid.z)).normalized()
        along = (b_ - a_).normalized()
        up = (Vector((0, 1, 0)) * 0.9 + out * 0.42).normalized()
        L = (b_ - a_).length
        base = Vector((mid.x, 0.40, mid.z)) + out * 0.02
        with comp(P, "upturned brim", "SHELL", "felt", stitch=True, stitch_in=0.04):
            plate(P, base, along, up, [(-L / 2, 0.0), (L / 2, 0.0), (L / 2 - 0.10, 0.22), (0.0, 0.66), (-L / 2 + 0.10, 0.22)], -0.035, 0.035, bevel=0.016)
        with comp(P, "gold braid", "TRIM", "gold"):
            p0, p1, p2 = base - along * (L / 2), base + up * 0.66, base + along * (L / 2)
            nn = along.cross(up).normalized()
            for q0, q1 in ((p0 + up * 0.0, p1), (p1, p2)):
                rod(P, q0 + nn * 0.0, q1 + nn * 0.0, 0.04, sides=6, extend=0.03)
    with comp(P, "rosette", "DETAIL", "rosette", relief="free", decal=ribs("#BCAE8E", 0.03, 0.006, 0.6, axis=0)):
        c = Vector((-0.62, 0.80, -0.62))
        prism(P, c, (-0.62, 0.30, -0.72), 0.16, 0.03, sides=12)
    with comp(P, "rosette button", "DETAIL", "gold", relief="free"):
        blob(P, Vector((-0.65, 0.81, -0.65)), (0.06, 0.06, 0.04), n_lon=8, n_lat=1)
    with comp(P, "plume", "DETAIL", "feather", relief="free", decal=ribs("#C8C0A8", 0.9, 0.012, 0.5, axis=1)):
        for k in range(3):
            o = Vector((-0.66 - 0.04 * k, 0.86, -0.56 + 0.10 * k))
            plate(P, o, Vector((0, 0, -1)), rot_z((0, 1, 0), 34 + 10 * k), feather_outline(0.16 - 0.02 * k, 0.62 - 0.06 * k), -0.016, 0.016)


def p_hat_stargazer_b(P, g):
    mat(g, "felt", "cloth", "#2A2A5A", "#1A1A3A", "#4A4A8A", thread="#C8B060")
    mat(g, "gold", "steel", "#E0B040", "#9A7420", "#FFE080", edge="#FFF2C0")
    mat(g, "star", "lit", "#FFF2C0", "#FFD86A", "#FFFFFF")
    stars = starfield(["#C8C0F0", "#F0E8B8"], cell=0.16, density=0.16, r=0.014, seed=21, plane=(0, 1))
    with comp(P, "crown", "SHELL", "felt", decal=stars):
        rounded_cap(P, Vector((-0.88, 0.34, -0.88)), Vector((0.88, 1.02, 0.88)), 0.34, cuts=(((0, -1, 0), (0, 0.56, 0), True),), r_side=0.42)
        for c0, c1, r0, r1 in (((0, 0.90, 0.0), (0.0, 1.38, 0.08), 0.70, 0.47), ((0.0, 1.34, 0.075), (0.02, 1.74, 0.22), 0.49, 0.29),
                               ((0.02, 1.70, 0.21), (0.10, 1.96, 0.44), 0.31, 0.16), ((0.10, 1.94, 0.43), (0.22, 1.94, 0.66), 0.17, 0.08)):
            cone(P, c0, c1, r0, r1, sides=14)
    with comp(P, "tip star", "DETAIL", "gold", relief="free"):
        blob(P, (0.24, 1.93, 0.70), (0.10, 0.10, 0.10), n_lon=8, n_lat=2)
    with comp(P, "brim", "TRIM", "felt", stitch=True, stitch_in=0.06, decal=stars, relief="free"):
        pts = [(1.20 * math.cos(math.tau * k / 18), 1.13 * math.sin(math.tau * k / 18)) for k in range(18)]
        plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, -1)), pts, 0.40, 0.46, bevel=0.02, back_bevel=0.012)
    with comp(P, "band", "TRIM", "gold"):
        head_ring(P, 0.44, 0.64, off=0.11, bevel=0.022, chamfer=0.17)
    with comp(P, "stars", "DETAIL", "star", glow=True, relief="free"):
        for at, n in (((0.0, 0.54, -0.861), (0, 0, -1)), ((-0.32, 1.16, -0.52), (-0.5, 0.5, -0.85)), ((0.12, 1.50, -0.27), (0.3, 0.45, -0.85))):
            n = Vector(n).normalized()
            eu = Vector((0, 1, 0)).cross(n).normalized()
            sparkle(P, Vector(at) - n * 0.004, eu, n.cross(eu).normalized(), size=0.10, w=0.03, t0=-0.004, t1=0.018)


def p_hat_antlers_b(P, g):
    mat(g, "twig", "wood", "#7A5230", "#54381E", "#96704A", grain=(1, 0, 0))
    mat(g, "antler", "plain", "#E8DCC0", "#B8A888", "#F8F0DC")
    mat(g, "leaf", "leaf", "#C9822E", "#8E5418", "#E0A050")
    mat(g, "green", "leaf", "#6E9A3C", "#4A6A26", "#8FAE4A")
    mat(g, "rope", "rope", "#B89A62", "#8A7044", "#D4B67A")
    mat(g, "berry", "lit", "#FF5A3A", "#C83A1E", "#FFC8A8")
    with comp(P, "twig circlet", "SHELL", "twig"):
        head_ring(P, 0.48, 0.68, off=0.09, bevel=0.03, chamfer=0.15)
        head_ring(P, 0.62, 0.74, off=0.13, bevel=0.02, chamfer=0.19, a=0.06, b=0.04)
    with comp(P, "bindings", "FASTENING", "rope"):
        for x in (-0.52, 0.0, 0.52):
            abox(P, (x - 0.04, 0.45, -0.90), (x + 0.04, 0.76, -0.81), bevel=0.014)
    for sx in (-1, 1):
        with comp(P, "antlers", "SHELL", "antler", decal=grad_y([(0.0, "#A08A68"), (0.3, "#E8DCC0"), (1.0, "#FFF8E8")], 0.6, 2.1), relief="free"):
            b = [Vector((sx * x, y, z)) for x, y, z in ((0.80, 0.60, 0.05), (1.04, 0.90, 0.14), (1.22, 1.22, 0.12), (1.30, 1.54, 0.02), (1.24, 1.84, -0.08))]
            rr = (0.13, 0.11, 0.09, 0.07)
            for i in range(4):
                rod(P, b[i], b[i + 1], rr[i], sides=7, extend=0.05)
            for i, (dx, dy, dz) in ((1, (0.02, 0.32, -0.24)), (2, (-0.18, 0.36, -0.16)), (3, (0.12, 0.28, -0.10)), (2, (0.24, 0.20, 0.12))):
                tip = b[i] + Vector((sx * dx, dy, dz))
                mid = b[i] + (tip - b[i]) * 0.5 + Vector((0, 0.03, 0))
                rod(P, b[i], mid, 0.065, sides=6, extend=0.03)
                rod(P, mid, tip, 0.05, sides=6, extend=0.03)
    with comp(P, "tucked leaves", "DETAIL", "leaf", relief="free", decal=ribs("#E8B870", 0.6, 0.02, 0.6, axis=1)):
        for x, tilt in ((-0.32, 22), (0.26, -26), (0.62, -40)):
            plate(P, Vector((x, 0.58, -0.90)), Vector((1, 0, 0)), rot_z((0, 1, 0), tilt), [(-0.06, 0.0), (0.06, 0.0), (0.17, 0.19), (0.0, 0.44), (-0.17, 0.19)], -0.014, 0.014)
    with comp(P, "sprig", "DETAIL", "green", relief="free"):
        plate(P, Vector((-0.05, 0.62, -0.91)), Vector((1, 0, 0)), rot_z((0, 1, 0), -5), [(-0.05, 0.0), (0.05, 0.0), (0.11, 0.17), (0.0, 0.38), (-0.11, 0.17)], -0.014, 0.014)
    with comp(P, "berries", "DETAIL", "berry", glow=True, relief="free"):
        for q in ((-0.15, 0.68, -0.93), (-0.08, 0.76, -0.94), (-0.20, 0.78, -0.92), (0.42, 0.68, -0.93), (0.49, 0.76, -0.92)):
            blob(P, q, (0.05, 0.05, 0.04), n_lon=6, n_lat=1)


def p_hat_emberlantern(P, g):
    mat(g, "bronze", "steel", "#8A5A2A", "#5A3616", "#C08A4A", edge="#F0C080")
    mat(g, "iron", "steel", "#4A4A52", "#2E2E34", "#6A6A74", edge="#9A9AA6")
    mat(g, "ember", "lit", "#FFB04A", "#E0601A", "#FFF0C0")
    mat(g, "glass", "glass", "#F0A050", "#A84A18", "#FFE0A8")
    X = 0.75 + 0.12
    with comp(P, "band", "SHELL", "bronze"):
        head_ring(P, 0.46, 0.78, off=0.12, bevel=0.03, chamfer=0.20)
    with comp(P, "points", "TRIM", "bronze"):
        for m in (Vector((0, 0, -1)), Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((-1, 0, 0))):
            eu = Vector((0, 1, 0)).cross(m)
            ev = (Vector((0, 1, 0)) * math.cos(math.radians(12)) + m * math.sin(math.radians(12))).normalized()
            plate(P, m * X + Vector((0, 0.76, 0)), eu, ev, [(-0.16, 0.0), (0.16, 0.0), (0.05, 0.30), (0.0, 0.38), (-0.05, 0.30)], -0.05, 0.0, bevel=0.012)
    lanterns = []
    for sx in (-1, 1):
        for sz in (-1, 1):
            m = Vector((sx, 0, sz)).normalized()
            lanterns.append(Vector((sx * (X - 0.10), 0.75, sz * (X - 0.10))) + m * 0.06)
    for c in lanterns:
        with comp(P, "lantern cages", "TRIM", "iron"):
            abox(P, c + Vector((-0.13, 0.0, -0.13)), c + Vector((0.13, 0.05, 0.13)))
            for dx in (-0.10, 0.10):
                for dz in (-0.10, 0.10):
                    rod(P, c + Vector((dx, 0.03, dz)), c + Vector((dx, 0.33, dz)), 0.022, sides=4, phase=math.pi / 4)
            abox(P, c + Vector((-0.14, 0.32, -0.14)), c + Vector((0.14, 0.37, 0.14)))
            prism(P, c + Vector((0, 0.42, 0)), (0, 1, 0), 0.10, 0.05, sides=4, phase=math.pi / 4)
            rod(P, c + Vector((0, 0.46, 0)), c + Vector((0, 0.56, 0)), 0.02, sides=4)
        with comp(P, "lantern glass", "DETAIL", "glass", relief="free"):
            abox(P, c + Vector((-0.085, 0.05, -0.085)), c + Vector((0.085, 0.32, 0.085)))
        with comp(P, "ember cores", "DETAIL", "ember", glow=True, relief="free"):
            blob(P, c + Vector((0, 0.17, 0)), (0.07, 0.10, 0.07), n_lon=5, n_lat=1)
    with comp(P, "front ember", "DETAIL", "ember", glow=True, relief="free"):
        prism(P, (0.0, 0.62, -X - 0.03), (0, 0, -1), 0.08, 0.025, sides=6, cap_bevel=0.014)
    with comp(P, "setting", "TRIM", "iron"):
        prism(P, (0.0, 0.62, -X - 0.005), (0, 0, -1), 0.11, 0.02, sides=6)


def p_hat_champion(P, g):
    mat(g, "royal", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#F2B82E")
    mat(g, "cream", "linen", "#F2EEE4", "#CFC8B8", "#FFFFFF", thread="#2E4A86")
    mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
    mat(g, "plume", "cloth", "#F2EEE4", "#C8C0A8", "#FFFFFF")
    mat(g, "gem", "lit", "#5AE6E6", "#2AA6B6", "#E0FFFF")
    with comp(P, "cap", "SHELL", "royal", stitch=True, stitch_in=0.05):
        rounded_cap(P, Vector((-0.92, 0.32, -0.92)), Vector((0.92, 1.20, 0.92)), 0.46, cuts=(((0, -1, 0), (0, 0.44, 0), True),), r_side=0.50)
        blob(P, (0.12, 1.06, 0.16), (0.72, 0.30, 0.62), axes=((1, 0, 0), rot_x((0, 1, 0), 18), rot_x((0, 0, 1), 18)), n_lon=10, n_lat=3)
    with comp(P, "band", "TRIM", "cream", stitch=True, stitch_in=0.04):
        head_ring(P, 0.26, 0.56, off=0.15, bevel=0.05, chamfer=0.22)
    with comp(P, "laurel", "TRIM", "gold", relief="free"):
        for s in (-1, 1):
            for k in range(5):
                x = s * (0.16 + 0.13 * k)
                o = Vector((x, 0.42 + 0.025 * k, -0.92))
                plate(P, o, Vector((1, 0, 0)), rot_z((0, 1, 0), s * (-40 + 6 * k)), [(-0.035, 0.0), (0.035, 0.0), (0.055, 0.11), (0.0, 0.20), (-0.055, 0.11)], -0.016, 0.012)
    with comp(P, "medallion", "TRIM", "gold"):
        prism(P, (0.0, 0.66, -0.935), (0, 0, -1), 0.16, 0.025, sides=12, cap_bevel=0.012)
    with comp(P, "sun rays", "DETAIL", "gold", relief="free"):
        for k in range(8):
            a = math.tau * k / 8 + math.pi / 8
            d = Vector((math.cos(a), math.sin(a), 0))
            plate(P, Vector((0.0, 0.66, -0.94)), Vector((1, 0, 0)), Vector((0, 1, 0)),
                  [(d.x * 0.15 - d.y * 0.04, d.y * 0.15 + d.x * 0.04), (d.x * 0.26, d.y * 0.26), (d.x * 0.15 + d.y * 0.04, d.y * 0.15 - d.x * 0.04)], -0.012, 0.014)
    with comp(P, "gem", "DETAIL", "gem", glow=True, relief="free"):
        prism(P, (0.0, 0.66, -0.97), (0, 0, -1), 0.075, 0.018, sides=8, cap_bevel=0.012)
    with comp(P, "plume", "DETAIL", "plume", relief="free", decal=ribs("#C8C0A8", 0.9, 0.014, 0.5, axis=1)):
        for k in range(4):
            o = Vector((0.50 + 0.02 * k, 1.04 - 0.02 * k, -0.10 + 0.08 * k))
            ev = (rot_x((0, 1, 0), 12 + 13 * k) + Vector((0.18, 0, 0))).normalized()
            plate(P, o, Vector((0, 0, -1)), ev, feather_outline(0.30 - 0.03 * k, 0.98 - 0.08 * k), -0.02, 0.02)
    with comp(P, "plume clasp", "FASTENING", "gold", relief="free"):
        blob(P, (0.52, 1.06, -0.04), (0.10, 0.10, 0.10), n_lon=8, n_lat=1)


def patch_grid(colours, cell=0.34, seam="#5A3A22", seam_w=0.012, seed=3):
    """Patchwork: squares of cloth in a few colours, offset each row, with darker seams."""
    cs = [hx(c) for c in colours]
    sc = hx(seam)

    def f(X):
        p = X["pos"]
        a, b = p[:, 0] / cell, p[:, 1] / cell
        j = np.floor(b)
        a2 = a + 0.5 * (j % 2)
        i = np.floor(a2)
        k = (cells_hash(i, j, seed) * len(cs)).astype(int) % len(cs)
        rgb = np.stack(cs)[k]
        du = np.minimum(a2 - i, 1 - (a2 - i)) * cell
        dv = np.minimum(b - j, 1 - (b - j)) * cell
        e = aa(np.minimum(du, dv) - seam_w / 2, 0.004)
        rgb = rgb * (1 - e[:, None]) + sc[None, :] * e[:, None]
        return rgb, np.ones(len(p))
    return f


def snowflake_sd(s, t):
    out = np.full(np.shape(s), 9.0)
    for k in range(6):
        a = math.tau * k / 6
        ca, sa = math.cos(a), math.sin(a)
        out = np.minimum(out, sd_seg(s, t, 0, 0, 0.42 * ca, 0.42 * sa, 0.03))
        for r_, L in ((0.22, 0.12), (0.32, 0.08)):
            bx, by = r_ * ca, r_ * sa
            for side in (-1, 1):
                b2 = a + side * math.radians(55)
                out = np.minimum(out, sd_seg(s, t, bx, by, bx + L * math.cos(b2), by + L * math.sin(b2), 0.022))
    return out


def snowflakes(colour, cell=0.42, density=0.45, size=0.26, seed=19, alpha=0.75):
    c = hx(colour)

    def f(X):
        p = X["pos"]
        a, b = p[:, 0] / cell, p[:, 1] / cell
        i, j = np.floor(a), np.floor(b)
        on = cells_hash(i, j, seed) < density
        ox, oy = cells_hash(i, j, seed + 2) * 0.4 + 0.3, cells_hash(i, j, seed + 3) * 0.4 + 0.3
        sz = size * (0.6 + 0.6 * cells_hash(i, j, seed + 4))
        s_, t_ = (a - i - ox) * cell / sz, (b - j - oy) * cell / sz
        al = aa(snowflake_sd(s_, t_), 0.05) * on * alpha
        return np.repeat(c[None, :], len(p), 0), al
    return f


def tree_mark(s, t):
    """A round oak: a canopy of three circles over a trunk on a mound (the Banner Cape's own device; no real-world crest)."""
    can = np.minimum(np.minimum(np.hypot(s, t - 0.12) - 0.24, np.hypot(s + 0.2, t - 0.0) - 0.16), np.hypot(s - 0.2, t - 0.0) - 0.16)
    trunk = sd_box(s, t, 0.0, -0.22, 0.05, 0.16)
    mound = np.maximum(np.hypot(s, t + 0.62) - 0.34, -(t + 0.36))
    return np.minimum(np.minimum(can, trunk), mound)


def p_cape_patchwork(P, g):
    mat(g, "quilt", "cloth", "#B87A3A", "#8A5424", "#D49A5A", thread="#F2DEB0")
    mat(g, "rope", "rope", "#B89A62", "#8A7044", "#D4B67A")
    mat(g, "wood", "wood", "#8A5530", "#6E3F22", "#A06A40", grain=(1, 0, 0))
    for name, b, d, l in (("rust", "#A8542E", "#7A3A1E", "#C87450"), ("sage", "#6E7C4C", "#4E5A34", "#8E9C6A"), ("denim", "#4A6A8E", "#334C6A", "#6A8AAE")):
        mat(g, name, "cloth", b, d, l, thread="#F2DEB0")
    rows = drape_rows()
    cape_cloth(P, "quilt", decal=over(patch_grid(["#B87A3A", "#A8542E", "#C9A04A", "#6E7C4C", "#4A6A8E", "#8E5A3A"]), hem("#6E4422", rows, 0.08),
                                      dashes_y("#F2DEB0", rows[-1][0].y + 0.11)))
    with comp(P, "rolled collar", "TRIM", "quilt", decal=patch_grid(["#A8542E", "#C9A04A"], cell=0.22)):
        rod(P, (-0.74, 1.05, 0.53), (0.74, 1.05, 0.53), 0.12, sides=10, extend=0.0, phase=0.2)
        for s in (-1, 1):
            blob(P, (s * 0.74, 1.05, 0.53), (0.12, 0.12, 0.12), n_lon=8, n_lat=2)
    with comp(P, "toggle", "FASTENING", "wood", relief="free"):
        rod(P, (-0.12, 0.98, 0.67), (0.12, 0.98, 0.67), 0.03, sides=6, phase=0.3)
    with comp(P, "tie", "FASTENING", "rope"):
        rod(P, (0.10, 0.99, 0.65), (0.22, 1.02, 0.64), 0.016, sides=4)
        rod(P, (-0.10, 0.99, 0.65), (-0.22, 1.02, 0.64), 0.016, sides=4)
    for i, (row, x, s_, m_, ang) in enumerate(((1, -0.40, 0.20, "rust", 6), (2, 0.42, 0.10, "sage", -8), (3, -0.18, 0.30, "denim", 4))):
        with comp(P, "patches", "DETAIL", m_, stitch=True, stitch_in=0.02, double_stitch=True):
            patch(P, rows, row, x, s_, ((-0.16, -0.02), (0.16, -0.02), (0.16, 0.28), (-0.16, 0.28)), ang=ang, bevel=0.008)


def p_cape_banner(P, g):
    mat(g, "plum", "cloth", "#5A2E5E", "#3E1C42", "#7A4A80", thread="#E8C870")
    mat(g, "ochre", "cloth", "#C8962E", "#9A6E1C", "#E8B850", thread="#5A2E5E")
    mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
    mat(g, "fringe", "rope", "#E0B040", "#A88020", "#F8D870")
    rows = drape_rows()
    yt, yb = cape_y(rows)
    field = lambda X: (np.where((X["pos"][:, 0] < 0)[:, None], hx("#5A2E5E")[None, :], hx("#3E5A6E")[None, :]) * np.ones((len(X["pos"]), 1)), np.ones(len(X["pos"])))  # noqa: E731
    device = emblem_decal(planar((0.0, yt - 1.35, 0.9), (-1, 0, 0), (0, 1, 0), 1.25), tree_mark, "#E8B850", w=0.025, normal=(0, 0, 1), front=0.2)
    cape_cloth(P, "plum", decal=over(field, side_trim("#C8962E", rows, 0.10), hem("#C8962E", rows, 0.12), device))
    with comp(P, "banner bar", "TRIM", "brass"):
        rod(P, (-0.86, 1.07, 0.56), (0.86, 1.07, 0.56), 0.05, sides=8, extend=0.0)
    with comp(P, "finials", "DETAIL", "brass", relief="free"):
        for s in (-1, 1):
            blob(P, (s * 0.92, 1.07, 0.56), (0.08, 0.08, 0.08), n_lon=8, n_lat=2)
    collar_band(P, "ochre", y0=0.99, y1=1.12, w=0.70, stitch=True, stitch_in=0.03)
    with comp(P, "hem fringe", "DETAIL", "fringe", relief="free"):
        a, ev, n, L, wa, wb = row_frame(rows, 4)
        for k in range(11):
            x = -wb / 2 + 0.08 + (wb - 0.16) * k / 10
            p_ = a + Vector((x, 0, 0)) + ev * (L - 0.02) + n * (0.03 + surf_lift(rows, 4, x, L - 0.02))
            rod(P, p_, p_ + ev * 0.16, 0.022, sides=4)


def p_cape_frost(P, g):
    mat(g, "ice", "cloth", "#4A86B8", "#2E5E8E", "#8AC0E8", thread="#E8F6FF")
    mat(g, "fur", "cloth", "#E4EEF4", "#B4C4D0", "#FFFFFF")
    mat(g, "silver", "steel", "#C8D4E0", "#8A98A8", "#F0F6FC", edge="#FFFFFF")
    mat(g, "crystal", "glass", "#BEEAFF", "#5EA8D8", "#F4FCFF")
    mat(g, "glint", "lit", "#E8FAFF", "#A8E0FF", "#FFFFFF")
    rows = drape_rows()
    yt, yb = cape_y(rows)
    cape_cloth(P, "ice", decal=over(grad_y([(0.0, "#C8E6F8"), (0.35, "#6AA6D4"), (1.0, "#2E5E8E")], yb, yt), snowflakes("#F0FAFF"),
                                    hem("#E4EEF4", rows, 0.10)))
    with comp(P, "fur collar", "TRIM", "fur", decal=speckle("#B4C4D0", 50.0, 0.6, 0.5)):
        for x in (-0.58, -0.20, 0.20, 0.58):
            blob(P, (x, 1.06, 0.54), (0.24, 0.13, 0.15), n_lon=8, n_lat=2)
    clasps(P, "silver", "disc", r=0.06, x=0.42, z=0.67)
    with comp(P, "icicles", "DETAIL", "crystal", relief="free"):
        a, ev, n, L, wa, wb = row_frame(rows, 4)
        for k, (x, h) in enumerate(((-0.80, 0.22), (-0.45, 0.30), (-0.10, 0.20), (0.25, 0.32), (0.62, 0.24))):
            p_ = a + Vector((x, 0, 0)) + ev * (L - 0.06) + n * (0.03 + surf_lift(rows, 4, x, L - 0.06))
            cone(P, p_, p_ + ev * h, 0.05, 0.014, sides=6)
    with comp(P, "frost glints", "DETAIL", "glint", glow=True, relief="free"):
        for i, x, s_ in ((1, -0.40, 0.25), (2, 0.38, 0.30), (3, -0.15, 0.20)):
            p_, eu, ev2, _n = strip_frame(rows, i, x, s_)
            sparkle(P, p_, eu, ev2, size=0.09, w=0.028)


def p_cape_champion(P, g):
    mat(g, "royal", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#F2B82E")
    mat(g, "cream", "linen", "#F2EEE4", "#CFC8B8", "#FFFFFF", thread="#2E4A86")
    mat(g, "gold", "steel", "#F2B82E", "#B07A14", "#FFE070", edge="#FFF4C0")
    mat(g, "tassel", "rope", "#F2B82E", "#B07A14", "#FFE070")
    mat(g, "gem", "lit", "#5AE6E6", "#2AA6B6", "#E0FFFF")
    rows = drape_rows()
    yt, yb = cape_y(rows)
    sun = emblem_decal(planar((0.0, yt - 1.05, 0.9), (-1, 0, 0), (0, 1, 0), 0.78), sunburst, "#F2B82E", w=0.02, normal=(0, 0, 1), front=0.2)
    stripe = band_y("#F2EEE4", yb + 0.20, yb + 0.30)
    cape_cloth(P, "royal", decal=over(sun, side_trim("#F2B82E", rows, 0.07), stripe, hem("#F2B82E", rows, 0.10), dashes_y("#2E4A86", yb + 0.13)))
    collar_band(P, "gold", stitch=False)
    with comp(P, "setting", "TRIM", "gold"):
        prism(P, (0.0, 1.065, 0.635), (0, 0, 1), 0.11, 0.02, sides=8, cap_bevel=0.01)
    with comp(P, "collar gem", "DETAIL", "gem", glow=True, relief="free"):
        prism(P, (0.0, 1.065, 0.665), (0, 0, 1), 0.075, 0.022, sides=8, cap_bevel=0.014)
    clasps(P, "gold", "disc", r=0.07)
    with comp(P, "tassels", "DETAIL", "tassel", relief="free"):
        a, ev, n, L, wa, wb = row_frame(rows, 4)
        for x in (-wb / 2 + 0.08, wb / 2 - 0.08):
            p_ = a + Vector((x, 0, 0)) + ev * (L - 0.02) + n * (0.03 + surf_lift(rows, 4, x, L - 0.02))
            blob(P, p_ + ev * 0.03, (0.06, 0.06, 0.06), n_lon=6, n_lat=1)
            for dx in (-0.03, 0.0, 0.03):
                rod(P, p_ + ev * 0.06 + Vector((dx, 0, 0)), p_ + ev * 0.24 + Vector((dx * 1.4, 0, 0)), 0.016, sides=4)


# ─── Class outfits (W1): one per class, closed garments under the class gear ─
#
# Round 1's sets were panels with skin and the default shirt showing at the sides, the shoulder tops and the arms (Aiden,
# 2026-11-10: "rip off clothes rather than actual fits"). Every W1 garment is a closed shell round its part: the torso front,
# back, both sides and its bottom (seen between the legs when they swing); each sleeve down to a finished cuff over the
# hand line (the hand, the arm's bottom 0.35, may show), its top capped; each leg down to a boot with a sole, its top
# capped. The torso's top lies under the head. Nothing on the torso hangs more than 0.25 below the hip line: coat tails and
# skirts are leg pieces. The sides that slide past another part (the torso's sides under the arms, the limbs' inner faces)
# are thin (0.005-0.008); the class gear sits on top and is never touched (art/gear is read only).

HAND_Y = -1.125 + 0.35  # the arm's hand line: below it the hand may show
CUFF_Y = HAND_Y - 0.03  # sleeves end here, over the hand line
TEAM_COLOURS = {"Red": "#FF5555", "Blue": "#5555FF", "Green": "#55FF55", "Yellow": "#FFFF55", "Aqua": "#55FFFF", "White": "#F0F0F0",
                "Pink": "#FF78C8", "Gray": "#969696"}  # Config.luau Teams (src-mirror, read only)
SINK = 0.012  # garment slabs reach this far into their part: a thin side (0.005 proud) still has check 16's thickness
OUTFIT_HEMS = {}  # class -> [(part, y0, y1, words)]: a deliberate bare zone, named on the board (coverage allows it)


def limb_outs(part, out, inner, front=None, back=None):
    s = 1.0 if part.startswith("Left") else -1.0
    o = {"front": out if front is None else front, "back": out if back is None else back}
    o["left" if s > 0 else "right"] = out
    o["right" if s > 0 else "left"] = inner
    return o


def t_ring(P, y0, y1, f, b, l, r, bevel=0.02, chamfer=0.035):
    """A band round the torso (front f, back b, its left side l, right side r proud); None leaves that side out."""
    outs = {k: v for k, v in (("front", f), ("back", b), ("left", l), ("right", r)) if v is not None}
    return box_ring(P, 0.75, 0.375, y0, y1, outs, bevel=bevel, chamfer=chamfer, sink=SINK)


def t_band(P, y0, y1, f=None, b=None, xmax=0.70, bevel=0.016):
    """A raised band on the torso's front and/or back (a yoke, a collar, a hem) that stops xmax from the middle: it stays
    clear of the plane the arms slide in, where a thick band's corner would meet a swinging sleeve."""
    for o, sz in ((f, -1), (b, 1)):
        if o is None:
            continue
        z0, z1 = (-0.375 - o, -0.371) if sz < 0 else (0.371, 0.375 + o)
        face = "-z" if sz < 0 else "+z"
        edges = [(face, e) for e in ("-x", "+x") + (("-y",) if y0 > -1.124 else ()) + (("+y",) if y1 < 1.124 else ())]
        abox(P, (-xmax, y0, z0), (xmax, y1, z1), bevel=bevel, bev_edges=edges)


def l_ring(P, part, y0, y1, out, inner=0.010, front=None, back=None, bevel=0.016, chamfer=0.03, sides=None):
    """A band round a limb; sides {front, back, outer, inner: proud} builds only those."""
    outs = limb_outs(part, out, inner, front, back)
    if sides:
        s = 1.0 if part.startswith("Left") else -1.0
        name = {"front": "front", "back": "back", "outer": "left" if s > 0 else "right", "inner": "right" if s > 0 else "left"}
        outs = {name[k]: v for k, v in sides.items()}
    return box_ring(P, 0.375, 0.375, y0, y1, outs, bevel=bevel, chamfer=chamfer, sink=SINK)


def l_span(part, out, inner, front=None, back=None):
    """The x and z extent of a limb's band (part frame): (x0, x1, z0, z1)."""
    s = 1.0 if part.startswith("Left") else -1.0
    f = out if front is None else front
    b = out if back is None else back
    x0, x1 = (-0.375 - out, 0.375 + inner) if s > 0 else (-0.375 - inner, 0.375 + out)
    return x0, x1, -0.375 - f, 0.375 + b


def top_cap(P, part, out, inner, t=0.014, front=None, back=None, bevel=0.01):
    """A closed shoulder top over an arm, as wide as its sleeve."""
    x0, x1, z0, z1 = l_span(part, out, inner, front, back)
    e = 0.002  # a hair inside the sleeve's faces, so the two never share a plane
    return abox(P, (x0 + e, 1.108, z0 + e), (x1 - e, 1.125 + t, z1 - e), bevel=bevel,
                bev_edges=[("+y", "-z"), ("+y", "+z"), ("+y", "-x"), ("+y", "+x")])


def foot_sole(P, leg, out, inner, t=0.03, toe=0.05, heel=0.02, bevel=0.012):
    x0, x1, z0, z1 = l_span(leg, out, inner)
    return abox(P, (x0, -1.125 - t, z0 - toe), (x1, -1.108, z1 + heel), bevel=bevel,
                bev_edges=[("-y", "-z"), ("-y", "+z"), ("+y", "-z"), ("+y", "+z")])


def toe_box(P, leg, out, inner, y1=-0.93, toe=0.05, bevel=0.035):
    x0, x1, z0, _z1 = l_span(leg, out, inner)
    return abox(P, (x0 + 0.004, -1.125, z0 - toe), (x1 - 0.004, y1, -0.371), bevel=bevel,
                bev_edges=[("-z", "+y"), ("-z", "+x"), ("-z", "-x"), ("+y", "+x"), ("+y", "-x")])


def quilt(colour, period=0.2, width=0.012, alpha=0.5):
    """Diamond quilting lines in the part frame (fronts and backs use x, the sides z)."""
    c = hx(colour)

    def f(X):
        p, n = X["pos"], X["nrm"]
        h = np.where(np.abs(n[:, 0]) > 0.5, p[:, 2], p[:, 0])
        d1 = np.abs(((h + p[:, 1]) / period + 0.5) % 1.0 - 0.5) * period / math.sqrt(2)
        d2 = np.abs(((h - p[:, 1]) / period + 0.5) % 1.0 - 0.5) * period / math.sqrt(2)
        return np.repeat(c[None, :], len(h), 0), aa(np.minimum(d1, d2) - width / 2, 0.006) * alpha
    return f


def cross_hatch(colour, period=0.05, width=0.006, alpha=0.18):
    """A fine twill of diagonal lines (canvas, denim, duck)."""
    c = hx(colour)

    def f(X):
        p, n = X["pos"], X["nrm"]
        h = np.where(np.abs(n[:, 0]) > 0.5, p[:, 2], p[:, 0])
        d = np.abs(((h + p[:, 1]) / period + 0.5) % 1.0 - 0.5) * period / math.sqrt(2)
        return np.repeat(c[None, :], len(h), 0), aa(d - width / 2, 0.004) * alpha
    return f


def soot(colour, y_top, scale=24.0, alpha=0.55, seed=7):
    """Soot and dust rising from below y_top (part frame), a mottled fade."""
    c = hx(colour)

    def f(X):
        p = X["pos"]
        u = p[:, 0] + p[:, 2] * 1.3
        nz = vnoise2(u * scale, p[:, 1] * scale, seed)
        fade = np.clip((y_top - p[:, 1]) / 0.5, 0, 1)
        return np.repeat(c[None, :], len(u), 0), np.clip(nz * 1.4 - 0.45, 0, 1) * fade * alpha
    return f


def front_emblem(shape, colour, y, size, z, w=0.02, nz=-1):
    return emblem_decal(planar((0, y, z), (1, 0, 0), (0, 1, 0), size), shape, colour, w=w, normal=(0, 0, nz), front=0.4)


def leaf_mark(s, t):
    """A sprig: a leaf body, a small leaf and a stem (the Medic's herbal mark; never a cross)."""
    body = np.hypot(s / 0.2, (t - 0.06) / 0.34) - 1.0
    leaf2 = np.hypot((s + 0.17) / 0.11, (t + 0.12) / 0.2) - 1.0
    stem = sd_seg(s, t, 0.0, -0.38, 0.0, 0.2, 0.025)
    return np.minimum(np.minimum(body * 0.18, leaf2 * 0.1), stem)


def ring_mark(s, t):
    """A stitched round patch with a five-point star in it (the Brawler's back patch)."""
    r = np.hypot(s, t)
    ring = np.abs(r - 0.36) - 0.04
    ang = np.arctan2(s, t)
    star = r - (0.09 + 0.11 * np.abs(np.cos(2.5 * ang)) ** 3)  # five rounded points, radius 0.09 to 0.20
    return np.minimum(ring, star)


def pocket(P, c, w, h, n, up, t=0.03, flap=0.08, bevel=0.012):
    """A patch pocket (and its flap) lying on a face: centre c on the surface, normal n, up toward its top."""
    c, n, up = Vector(c), Vector(n).normalized(), Vector(up).normalized()
    rt = up.cross(n).normalized()
    obox(P, c + n * (t / 2 - 0.004), (w / 2, h / 2, t / 2 + 0.002), axes=(rt, up, n), skip=("-z",), bevel=bevel,
         bev_edges=[("+z", "+x"), ("+z", "-x"), ("+z", "-y"), ("+z", "+y")])
    if flap:
        obox(P, c + up * (h / 2 - flap / 2 + 0.01) + n * (t + 0.008 - 0.004), (w / 2 + 0.012, flap / 2, 0.012), axes=(rt, up, n), skip=("-z",),
             bevel=0.008, bev_edges=[("+z", "-y"), ("+z", "+x"), ("+z", "-x")])


def strap_cut(P, a, b, n, width, thick, sink=0.004, ymax=1.125, bevel=0.0):
    """kitlib's strap, cut flat at the torso's top (a diagonal strap's corner would stand up into the head)."""
    a, b, n = Vector(a), Vector(b), Vector(n).normalized()
    along = b - a
    L = along.length
    along.normalize()
    across = n.cross(along).normalized()
    c = (a + b) / 2 - along * (width / 2) + n * (thick / 2 - sink)
    return obox(P, c, (L / 2 + width / 2, width / 2, thick / 2 + sink / 2), axes=(along, across, n), skip=("-z",),
                extra=[((0, 1, 0), ymax)], bevel=bevel, bev_edges=[("+z", "+y"), ("+z", "-y")] if bevel > 0 else None)


def buttons(P, pts, n, r=0.03, h=0.016, m="brass", name="buttons"):
    for q in pts:
        stud(P, q, n, r=r, h=h, mat=m, name=name)


def torso_caps(P):
    """The torso's bottom (seen between the legs when they swing) and its top under the head (the neck opening, seen when
    the head tilts in a sprint or a jump), each a flat cap 0.012 proud."""
    abox(P, (-0.744, -1.133, -0.369), (0.744, -1.108, 0.369))
    abox(P, (-0.744, 1.108, -0.369), (0.744, 1.135, 0.369))


def sleeve(P, part, m, out=0.02, inner=0.010, y0=CUFF_Y, decal=None, stitch=True, back=None, name="sleeve", cap_t=0.014):
    with comp(P, name, "SHELL", m, stitch=stitch, stitch_in=0.03, decal=decal):
        l_ring(P, part, y0, 1.125, out, inner, back=back, chamfer=0.012)
        top_cap(P, part, out, inner, t=cap_t, back=back)


def trousers(P, leg, m, y0, out=0.022, inner=0.010, decal=None, stitch=True, name="trousers", top=1.135):
    """A trouser leg from y0 (it reaches 0.06 further down, into the boot, so no skin shows between them) up to top, and
    the hip cap."""
    with comp(P, name, "SHELL", m, stitch=stitch, stitch_in=0.035, decal=decal):
        l_ring(P, leg, y0 - 0.06, top, out, inner, bevel=0.004, chamfer=0.012)
        abox(P, (-0.375, 1.108, -0.375), (0.375, 1.131, 0.375))  # the hip cap (a leg's top shows when it swings)


def boot(P, leg, m, y_top, out=0.045, inner=0.012, sole_m=None, toe=0.05, toe_m=None, decal=None, cuff=None):
    with comp(P, "boot", "SHELL", m, stitch=True, stitch_in=0.03, decal=decal):
        l_ring(P, leg, -1.125, y_top, out, inner, bevel=0.025, chamfer=0.04)
    with comp(P, "toe", "TRIM", toe_m or m, stitch=toe_m is None, stitch_in=0.025):
        toe_box(P, leg, out, inner, toe=toe)
    with comp(P, "sole", "TRIM", sole_m or m):
        foot_sole(P, leg, out + 0.012, inner, toe=toe + 0.012)
    if cuff:
        cm, h, extra = cuff
        with comp(P, "boot cuff", "TRIM", cm, stitch=True, stitch_in=0.02):
            l_ring(P, leg, y_top - h * 0.4, y_top + h * 0.6, out + extra, inner + 0.004, bevel=0.03, chamfer=0.045)


def tails(P, leg, m, y0, out=0.05, decal=None, name="coat tails", stitch=True, inset=0.05):
    """A coat's skirt split onto the leg: a front and a back panel from the hip down to y0 (they move with the leg), stopping
    inset short of the leg's outer edge, where a forearm's gear passes the hip."""
    s_ = 1.0 if leg.startswith("Left") else -1.0  # the inner face's sign of x
    x0, x1 = (-0.375 + inset, 0.375) if s_ > 0 else (-0.375, 0.375 - inset)
    with comp(P, name, "SHELL", m, stitch=stitch, stitch_in=0.035, decal=decal):
        for sz in (-1, 1):
            face = "-z" if sz < 0 else "+z"
            outer = "-x" if s_ > 0 else "+x"
            z0, z1 = (-0.375 - out, -0.375 + SINK) if sz < 0 else (0.375 - SINK, 0.375 + out)
            abox(P, (x0, y0, z0), (x1, 1.135, z1), bevel=0.02, bev_edges=[(face, "-y"), (face, outer), (face, "+y")])


def skirt(P, leg, m, y0, out=0.023, inner=0.012, decal=None, name="smock skirt", stitch=True):
    """A garment's skirt over the upper leg, closed round it (for a class whose belt gear hangs over the thigh: kept thin,
    so a pouch resting there sinks less than poseclip's tolerance into it)."""
    with comp(P, name, "SHELL", m, stitch=stitch, stitch_in=0.035, decal=decal):
        l_ring(P, leg, y0, 1.135, out, inner, bevel=0.016, chamfer=0.012, sides={"front": out, "back": out, "outer": 0.022, "inner": inner})


def cuff_band(P, part, m, y0, y1, out, inner=0.012, name="cuff", decal=None, stitch=True, bevel=0.022):
    with comp(P, name, "TRIM", m, stitch=stitch, stitch_in=0.02, decal=decal):
        l_ring(P, part, y0, y1, out, inner, bevel=bevel, chamfer=0.05)


# --- Brawler: Scrapper's Gi -------------------------------------------------


def o_brawler(P, g):
    mat(g, "gi", "cloth", "#353B55", "#22273A", "#4E5676", thread="#C9B78E")
    mat(g, "lapel", "canvas", "#4C557A", "#323A58", "#6A74A0", thread="#E0CFA0")
    mat(g, "rope", "rope", "#C9A46A", "#97773E", "#E2C28A")
    mat(g, "shoe", "leather", "#7A5236", "#54381E", "#9A7050", thread="#E8D8B0")
    mat(g, "sole", "leather", "#2E2620", "#1E1814", "#4A3E34")
    part = P.part
    sashiko = cross_hatch("#5A6286", 0.07, 0.006, 0.25)
    if P.slot == "Torso":
        patch_ = emblem_decal(planar((0, 0.32, 0.4), (-1, 0, 0), (0, 1, 0), 0.62), ring_mark, "#C9B78E", w=0.02, normal=(0, 0, 1), front=0.4)
        with comp(P, "jacket", "SHELL", "gi", stitch=True, stitch_in=0.04, decal=over(sashiko, patch_)):
            t_ring(P, -1.137, 1.131, 0.026, 0.024, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "lapels", "TRIM", "lapel", stitch=True, stitch_in=0.03, double_stitch=True):
            z = -0.375 - 0.026
            strap_cut(P, (-0.28, 1.04, z), (0.38, -0.62, z), (0, 0, -1), 0.17, 0.042, ymax=1.04)  # the outer lapel, to the hip
            strap_cut(P, (0.28, 1.04, z), (-0.06, 0.53, z), (0, 0, -1), 0.17, 0.028, ymax=1.04)  # the inner one, under it
        with comp(P, "back yoke", "TRIM", "gi", stitch=True, stitch_in=0.03):
            t_band(P, 0.70, 1.04, b=0.040)
        with comp(P, "hem", "TRIM", "lapel", stitch=True, stitch_in=0.03):
            t_band(P, -1.137, -0.98, f=0.034, b=0.032, bevel=0.012)
    elif P.slot in ("ArmL", "ArmR"):
        # both sleeves rolled to the elbow: bare forearms (named hems); in a match the left one is wrapped by the gear
        sleeve(P, part, "gi", 0.022, decal=sashiko, y0=-0.30)
        cuff_band(P, part, "lapel", -0.34, -0.14, 0.036, 0.012, name="rolled cuff", decal=ribs("#323A58", 0.06, 0.02, 0.5, axis=1), bevel=0.022)
    else:
        leg = part
        trousers(P, leg, "gi", -0.70, out=0.022, decal=sashiko)
        with comp(P, "knee patch", "DETAIL", "lapel", stitch=True, stitch_in=0.02, double_stitch=True):
            l_ring(P, leg, -0.18, 0.24, 0.046, sides={"front": 0.046}, bevel=0.02)
        with comp(P, "ankle wraps", "FASTENING", "rope"):
            for y in (-0.78, -0.70, -0.62):
                l_ring(P, leg, y - 0.035, y + 0.035, 0.05, 0.012, bevel=0.012, chamfer=0.03)
        boot(P, leg, "shoe", -0.74, out=0.04, sole_m="sole", toe=0.04)


OUTFIT_HEMS["Brawler"] = [("Right Arm", HAND_Y, -0.33, "both sleeves are rolled to the elbow: bare forearms under thick rolled cuffs (the class wrap covers the left one in a match)"),
                          ("Left Arm", HAND_Y, -0.33, "the left forearm, bare like the right, under the rolled cuff")]


# --- Builder: Site Overalls -------------------------------------------------


def o_builder(P, g):
    mat(g, "flannel", "cloth", "#8A4A32", "#5E3020", "#A86A4E", thread="#E8D0A0")
    mat(g, "duck", "canvas", "#9A6436", "#6E4422", "#B88050", thread="#F0C870")
    mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
    mat(g, "pad", "leather", "#5A3A22", "#3E2616", "#7A5232", thread="#E8D8B0")
    mat(g, "boot", "leather", "#A87A48", "#7A5430", "#C89A68", thread="#F0DEB0")
    mat(g, "sole", "leather", "#3A3029", "#2A221C", "#5A4A3E")
    mat(g, "steel", "steel", "#9AA0AA", "#646A74", "#C8CED8", edge="#E8ECF2")
    mat(g, "lace", "rope", "#E8D8B0", "#BCA878", "#F8EED0")
    part = P.part
    check = plaid("#4A2E1E", "#D8B060", "#2E3A28", 0.30, 0.06, 0.016)
    twill = cross_hatch("#6E4422", 0.05, 0.006, 0.22)
    if P.slot == "Torso":
        with comp(P, "shirt", "SHELL", "flannel", stitch=False, decal=check):
            t_ring(P, 0.50, 1.131, 0.02, 0.02, 0.012, 0.007, bevel=0.004, chamfer=0.015)
        with comp(P, "overalls", "SHELL", "duck", stitch=True, stitch_in=0.035, double_stitch=True, decal=twill):
            t_ring(P, -1.137, 0.54, 0.026, 0.026, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "bib", "TRIM", "duck", stitch=True, stitch_in=0.035, double_stitch=True, decal=twill):
            abox(P, (-0.48, -0.40, -0.425), (0.48, 0.66, -0.371), bevel=0.02, bev_edges=[("-z", "+y"), ("-z", "+x"), ("-z", "-x")])
        with comp(P, "bib pocket", "DETAIL", "duck", stitch=True, stitch_in=0.025, decal=twill):
            pocket(P, (0.0, 0.16, -0.425), 0.42, 0.34, (0, 0, -1), (0, 1, 0), t=0.026, flap=0.09)
        with comp(P, "straps", "FASTENING", "duck", stitch=True, stitch_in=0.02):
            for s in (-1, 1):
                strap_cut(P, (s * 0.36, 0.60, -0.405), (s * 0.38, 0.92, -0.405), (0, 0, -1), 0.15, 0.03, ymax=0.92)
                strap_cut(P, (s * 0.40, 0.92, 0.399), (-s * 0.34, -0.30, 0.399), (0, 0, 1), 0.14, 0.03 if s > 0 else 0.042, ymax=0.92)
        with comp(P, "back patch", "TRIM", "duck", stitch=True, stitch_in=0.025, decal=twill):
            abox(P, (-0.40, -0.66, 0.371), (0.40, -0.34, 0.437), bevel=0.018, bev_edges=[("+z", "+y"), ("+z", "-y"), ("+z", "+x"), ("+z", "-x")])
        for s in (-1, 1):
            stud(P, (s * 0.36, 0.55, -0.437), (0, 0, -1), r=0.05, h=0.024, mat="brass", name="buckles")
            stud(P, (s * 0.62, -0.30, -0.4), (0, 0, -1), r=0.035, h=0.018, mat="brass", name="rivets")
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "flannel", 0.02, decal=check, stitch=False)
        cuff_band(P, part, "flannel", CUFF_Y, CUFF_Y + 0.20, 0.030 if P.slot == "ArmR" else 0.026, 0.010, name="rolled cuff",
                  decal=over(check, ribs("#5E3020", 0.06, 0.016, 0.45, axis=1)), stitch=False, bevel=0.028)
        with comp(P, "elbow patch", "DETAIL", "pad", stitch=True, stitch_in=0.02):
            l_ring(P, part, -0.22, 0.14, 0.034, sides={"back": 0.036}, bevel=0.016)
    else:
        leg = part
        trousers(P, leg, "duck", -0.66, out=0.022, decal=twill)
        with comp(P, "knee pad", "TRIM", "pad", stitch=True, stitch_in=0.025, double_stitch=True):
            l_ring(P, leg, -0.24, 0.20, 0.062, sides={"front": 0.062}, bevel=0.03)
        with comp(P, "pad strap", "FASTENING", "pad"):
            l_ring(P, leg, -0.05, 0.03, 0.040, 0.010, bevel=0.01)
        if leg == "Left Leg":
            with comp(P, "hammer loop", "DETAIL", "duck", stitch=True, stitch_in=0.015):
                l_ring(P, leg, 0.30, 0.62, 0.05, sides={"outer": 0.05}, bevel=0.014)
        boot(P, leg, "boot", -0.62, out=0.048, sole_m="sole", toe=0.055, toe_m="steel", cuff=("duck", 0.12, 0.022))
        with comp(P, "laces", "FASTENING", "lace"):
            laces(P, leg, -0.92, -0.70, n=3, z=-0.428, w=0.12)


# --- Miner: Lamplight Coveralls --------------------------------------------


def o_miner(P, g):
    mat(g, "coverall", "canvas", "#3F4A5E", "#2A3242", "#5A6680", thread="#E0A040")
    mat(g, "yoke", "leather", "#6A4A30", "#4A321E", "#8A6A48", thread="#E8C890")
    mat(g, "copper", "steel", "#B8703A", "#7A4420", "#E0A070", edge="#F8D0A8")
    mat(g, "boot", "leather", "#2E2A28", "#1C1A18", "#4A4440", thread="#8A8070")
    mat(g, "sole", "leather", "#1E1C1A", "#141210", "#34302C")
    part = P.part
    twill = cross_hatch("#2A3242", 0.05, 0.006, 0.25)
    dust = soot("#1E2028", -0.1, alpha=0.45)
    if P.slot == "Torso":
        with comp(P, "coveralls", "SHELL", "coverall", stitch=True, stitch_in=0.04, decal=twill):
            t_ring(P, -1.137, 1.131, 0.024, 0.024, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "leather yoke", "TRIM", "yoke", stitch=True, stitch_in=0.03, double_stitch=True):
            t_band(P, 0.56, 0.95, f=0.046, b=0.046, xmax=0.68, bevel=0.022)
        with comp(P, "placket", "TRIM", "coverall", stitch=True, stitch_in=0.02):
            abox(P, (-0.07, -0.70, -0.42), (0.07, 0.62, -0.371), bevel=0.012, bev_edges=[("-z", "+x"), ("-z", "-x"), ("-z", "-y"), ("-z", "+y")])
        with comp(P, "chest pockets", "DETAIL", "coverall", stitch=True, stitch_in=0.02, decal=twill):
            for s in (-1, 1):
                pocket(P, (s * 0.40, 0.30, -0.399), 0.32, 0.30, (0, 0, -1), (0, 1, 0), t=0.026, flap=0.09)
        with comp(P, "back pleats", "TRIM", "coverall", stitch=True, stitch_in=0.015):
            for s in (-1, 1):
                abox(P, (s * 0.30 - 0.04, -0.70, 0.371), (s * 0.30 + 0.04, 0.62, 0.415), bevel=0.012, bev_edges=[("+z", "+x"), ("+z", "-x"), ("+z", "-y"), ("+z", "+y")])
        buttons(P, [(0.0, y, -0.42) for y in (0.55, 0.20, -0.15, -0.5)], (0, 0, -1), r=0.035, m="copper", name="buttons")
        for s in (-1, 1):
            rivet(P, (s * 0.60, 0.82, -0.421), (0, 0, -1), r=0.03, h=0.016, mat="copper")
            rivet(P, (s * 0.60, 0.82, 0.421), (0, 0, 1), r=0.03, h=0.016, mat="copper")
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "coverall", 0.02, decal=twill)
        cuff_band(P, part, "coverall", CUFF_Y, CUFF_Y + 0.13, 0.030, 0.010, name="snap cuff", decal=twill)
        with comp(P, "elbow patch", "DETAIL", "yoke", stitch=True, stitch_in=0.02):
            l_ring(P, part, -0.24, 0.16, 0.034, sides={"back": 0.036, "outer": 0.034}, bevel=0.016)
        with comp(P, "shoulder yoke", "TRIM", "yoke", stitch=True, stitch_in=0.02):
            l_ring(P, part, 0.80, 1.125, 0.026, 0.010, bevel=0.012, chamfer=0.012)
            top_cap(P, part, 0.026, 0.010, t=0.018)
    else:
        leg = part
        trousers(P, leg, "coverall", -0.40, out=0.022, decal=over(twill, dust))
        with comp(P, "knee pad", "TRIM", "yoke", stitch=True, stitch_in=0.025, double_stitch=True):
            l_ring(P, leg, -0.22, 0.20, 0.058, sides={"front": 0.058, "outer": 0.04}, bevel=0.028)
        boot(P, leg, "boot", -0.36, out=0.046, sole_m="sole", toe=0.05, decal=soot("#0E0E10", -0.5, alpha=0.4), cuff=("boot", 0.14, 0.024))
        with comp(P, "boot buckles", "FASTENING", "copper"):
            for y in (-0.62, -0.86):
                l_ring(P, leg, y - 0.025, y + 0.025, 0.062, sides={"outer": 0.062, "front": 0.058}, bevel=0.01)


# --- Scout: Trail Ranger ----------------------------------------------------


def o_scout(P, g):
    mat(g, "jacket", "canvas", "#5A7438", "#3E5226", "#7A9452", thread="#E8DCA8")
    mat(g, "khaki", "canvas", "#9C8558", "#74623E", "#B8A274", thread="#F0E2B8")
    mat(g, "leather", "leather", "#7A5230", "#54381E", "#96704A", thread="#F0E2BE")
    mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
    mat(g, "wrap", "rope", "#B89A62", "#8A7044", "#D4B67A")
    mat(g, "sole", "leather", "#3A3029", "#2A221C", "#5A4A3E")
    part = P.part
    twill = cross_hatch("#3E5226", 0.05, 0.006, 0.22)
    if P.slot == "Torso":
        with comp(P, "field jacket", "SHELL", "jacket", stitch=True, stitch_in=0.04, decal=twill):
            t_ring(P, -1.137, 1.131, 0.026, 0.024, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "placket", "TRIM", "jacket", stitch=True, stitch_in=0.02):
            abox(P, (-0.065, -0.66, -0.423), (0.065, 0.52, -0.371), bevel=0.012, bev_edges=[("-z", "+x"), ("-z", "-x"), ("-z", "+y")])
        with comp(P, "map pockets", "DETAIL", "jacket", stitch=True, stitch_in=0.02, decal=twill):
            for s in (-1, 1):
                pocket(P, (s * 0.40, 0.26, -0.401), 0.34, 0.34, (0, 0, -1), (0, 1, 0), t=0.03, flap=0.1)
                pocket(P, (s * 0.42, -0.30, -0.401), 0.36, 0.28, (0, 0, -1), (0, 1, 0), t=0.03, flap=0.09)
        with comp(P, "game pocket", "TRIM", "jacket", stitch=True, stitch_in=0.025, double_stitch=True, decal=twill):
            abox(P, (-0.58, -0.56, 0.371), (0.58, -0.08, 0.43), bevel=0.02, bev_edges=[("+z", "+y"), ("+z", "-y"), ("+z", "+x"), ("+z", "-x")])
            abox(P, (-0.60, -0.18, 0.42), (0.60, -0.04, 0.445), bevel=0.01, bev_edges=[("+z", "-y"), ("+z", "+x"), ("+z", "-x")])
        with comp(P, "belt", "TRIM", "leather", stitch=True, stitch_in=0.025):
            t_band(P, -0.80, -0.64, f=0.05, b=0.05, xmax=0.60, bevel=0.02)
        with comp(P, "buckle", "FASTENING", "brass"):
            buckle(P, (0.0, -0.72, -0.425), (0, 0, -1), (0, 1, 0), 0.10, 0.11, bar=0.026, depth=0.026, mat="brass")
        buttons(P, [(0.0, y, -0.423) for y in (0.42, 0.08, -0.26)], (0, 0, -1), r=0.03, m="brass")
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "jacket", 0.02, decal=twill)
        cuff_band(P, part, "jacket", CUFF_Y, CUFF_Y + 0.15, 0.030, 0.010, decal=twill)
        with comp(P, "elbow patch", "DETAIL", "khaki", stitch=True, stitch_in=0.02):
            l_ring(P, part, -0.22, 0.14, 0.034, sides={"back": 0.036}, bevel=0.016)
    else:
        leg = part
        trousers(P, leg, "khaki", -0.66, out=0.022, decal=cross_hatch("#74623E", 0.05, 0.006, 0.2))
        with comp(P, "cargo pocket", "DETAIL", "khaki", stitch=True, stitch_in=0.02):
            xo = outer_x(leg)
            pocket(P, (xo + math.copysign(0.022, xo), 0.10, 0.0), 0.42, 0.40, (math.copysign(1, xo), 0, 0), (0, 1, 0), t=0.03, flap=0.1)
        with comp(P, "puttees", "FASTENING", "wrap"):
            for y in (-0.68, -0.58, -0.48):
                l_ring(P, leg, y - 0.045, y + 0.045, 0.044, 0.012, bevel=0.014, chamfer=0.03)
        boot(P, leg, "leather", -0.70, out=0.046, sole_m="sole", toe=0.05)
        with comp(P, "laces", "FASTENING", "wrap"):
            laces(P, leg, -0.94, -0.74, n=3, z=-0.426, w=0.12)


# --- Knight: Squire's Gambeson ---------------------------------------------


def o_knight(P, g):
    mat(g, "gambeson", "cloth", "#6A2A36", "#4A1A24", "#8A4250", thread="#E8C88A")
    mat(g, "hose", "canvas", "#3E3430", "#2A2220", "#5A4C46", thread="#C8B090")
    mat(g, "leather", "leather", "#5A3A22", "#3E2616", "#7A5232", thread="#E8D0A0")
    mat(g, "boot", "leather", "#4A3022", "#2E1E14", "#6A4A36", thread="#D8B890")
    mat(g, "sole", "leather", "#2A201A", "#1C1612", "#443830")
    mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
    mat(g, "toggle", "wood", "#C8A878", "#9A7A4A", "#E0C898", grain=(1, 0, 0))
    part = P.part
    q = quilt("#3E1420", 0.2, 0.012, 0.6)
    if P.slot == "Torso":
        with comp(P, "gambeson", "SHELL", "gambeson", stitch=True, stitch_in=0.04, decal=q):
            t_ring(P, -1.137, 1.131, 0.024, 0.024, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "padded collar", "TRIM", "gambeson", stitch=True, stitch_in=0.02):
            abox(P, (-0.64, 0.76, -0.427), (0.58, 0.95, -0.371), bevel=0.026, bev_edges=[("-z", "-y"), ("-z", "+y"), ("-z", "+x"), ("-z", "-x")])
            abox(P, (-0.64, 0.76, 0.371), (0.58, 0.95, 0.427), bevel=0.026, bev_edges=[("+z", "-y"), ("+z", "+y"), ("+z", "+x"), ("+z", "-x")])
        with comp(P, "toggles", "FASTENING", "toggle", relief="free"):
            for y in (0.62, 0.30, -0.02, -0.34):
                rod(P, (-0.10, y, -0.418), (0.10, y, -0.418), 0.024, sides=6, phase=0.3)
        with comp(P, "toggle loops", "FASTENING", "leather"):
            for y in (0.62, 0.30, -0.02, -0.34):
                abox(P, (-0.035, y - 0.05, -0.415), (0.035, y + 0.05, -0.400))
        with comp(P, "belt", "TRIM", "leather", stitch=True, stitch_in=0.025):
            t_band(P, -0.82, -0.66, f=0.058, b=0.056, xmax=0.62, bevel=0.022)
        with comp(P, "buckle", "FASTENING", "brass"):
            buckle(P, (0.08, -0.74, -0.433), (0, 0, -1), (0, 1, 0), 0.11, 0.11, bar=0.028, depth=0.028, mat="brass")
        with comp(P, "baldric", "FASTENING", "leather", stitch=True, stitch_in=0.02):
            strap_cut(P, (-0.48, 1.04, -0.405), (0.56, -0.62, -0.405), (0, 0, -1), 0.13, 0.03, ymax=1.04)
            strap_cut(P, (-0.48, 1.04, 0.405), (0.56, -0.62, 0.405), (0, 0, 1), 0.13, 0.03, ymax=1.04)
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "gambeson", 0.024, decal=q)
        cuff_band(P, part, "leather", CUFF_Y, CUFF_Y + 0.17, 0.030, 0.010, name="leather cuff")
    else:
        leg = part
        trousers(P, leg, "hose", -0.40, out=0.022)
        tails(P, leg, "gambeson", 0.52, out=0.042, decal=q)
        with comp(P, "knee cop", "TRIM", "leather", stitch=True, stitch_in=0.025, double_stitch=True):
            l_ring(P, leg, -0.22, 0.14, 0.06, sides={"front": 0.062, "outer": 0.046}, bevel=0.03)
        boot(P, leg, "boot", -0.30, out=0.046, sole_m="sole", toe=0.05, cuff=("boot", 0.16, 0.026))


# --- Forager: Hedgerow Smock ------------------------------------------------


def o_forager(P, g):
    mat(g, "smock", "linen", "#A88236", "#7A5C22", "#C8A452", thread="#F0E0B0")
    mat(g, "sage", "canvas", "#6E7C4C", "#4E5A34", "#8E9C6A", thread="#E8E0B8")
    mat(g, "rust", "cloth", "#A8542E", "#7A3A1E", "#C87450", thread="#F0D8B0")
    mat(g, "moss", "cloth", "#5E7A3E", "#405628", "#7E9A5A", thread="#F0E8C0")
    mat(g, "boot", "leather", "#6A4A2E", "#4A321E", "#8A6A48", thread="#E8D8B0")
    mat(g, "sole", "leather", "#3A3029", "#2A221C", "#5A4A3E")
    mat(g, "wool", "cloth", "#8E3A2A", "#6A2618", "#B05A44")
    part = P.part
    weave = cross_hatch("#7A5C22", 0.045, 0.005, 0.2)
    smocking = over(weave, ribs("#7A5C22", 0.05, 0.014, 0.55, axis=0))
    if P.slot == "Torso":
        with comp(P, "smock", "SHELL", "smock", stitch=True, stitch_in=0.04,
                  decal=over(weave, masked(ribs("#7A5C22", 0.05, 0.014, 0.55, axis=0), lambda X: (X["pos"][:, 1] > 0.50) & (X["nrm"][:, 2] < -0.5)))):
            t_ring(P, -1.137, 1.131, 0.026, 0.024, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "smocked yoke", "TRIM", "smock", stitch=False, decal=smocking):
            abox(P, (-0.64, 0.46, 0.371), (0.64, 0.98, 0.413), bevel=0.016, bev_edges=[("+z", "-y"), ("+z", "+y"), ("+z", "+x"), ("+z", "-x")])
        with comp(P, "rust pocket", "DETAIL", "rust", stitch=True, stitch_in=0.02, double_stitch=True):
            pocket(P, (0.38, -0.55, -0.401), 0.40, 0.38, (0, 0, -1), (0, 1, 0), t=0.03, flap=0)
        with comp(P, "back patch", "DETAIL", "moss", stitch=True, stitch_in=0.02, double_stitch=True):
            abox(P, (0.12, -0.50, 0.371), (0.52, -0.12, 0.425), bevel=0.016, bev_edges=[("+z", "+y"), ("+z", "-y"), ("+z", "+x"), ("+z", "-x")])
        with comp(P, "neck ties", "FASTENING", "smock"):
            rod(P, (-0.06, 1.0, -0.43), (-0.10, 0.74, -0.44), 0.02, sides=5)
            rod(P, (0.06, 1.0, -0.43), (0.11, 0.76, -0.44), 0.02, sides=5)
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "smock", 0.022, decal=weave, cap_t=0.006 if P.slot == "ArmR" else 0.014)
        cuff_band(P, part, "smock", CUFF_Y, CUFF_Y + 0.17, 0.030, 0.010, name="gathered cuff", decal=smocking)
    else:
        leg = part
        trousers(P, leg, "sage", -0.56, out=0.020, top=0.74)
        skirt(P, leg, "smock", 0.66, decal=weave)
        if leg == "Left Leg":
            with comp(P, "knee patch", "DETAIL", "rust", stitch=True, stitch_in=0.02, double_stitch=True):
                l_ring(P, leg, -0.18, 0.18, 0.042, sides={"front": 0.042}, bevel=0.016)
        boot(P, leg, "boot", -0.58, out=0.046, sole_m="sole", toe=0.05, cuff=("wool", 0.12, 0.02))


# --- Medic: Field Medic -----------------------------------------------------


def o_medic(P, g):
    mat(g, "tunic", "cloth", "#2F6A60", "#1E4A42", "#4A8A7E", thread="#E8F0E8")
    mat(g, "slate", "canvas", "#33403E", "#222C2A", "#4A5A56", thread="#C8D8D0")
    mat(g, "bone", "plain", "#E8E2D0", "#C8C0A8", "#F8F4EA")
    mat(g, "boot", "leather", "#6A4A30", "#4A321E", "#8A6A48", thread="#E8D8B0")
    mat(g, "sole", "leather", "#3A3029", "#2A221C", "#5A4A3E")
    mat(g, "brass", "steel", "#C9A040", "#8A6A20", "#E8C870", edge="#F8E8B0")
    part = P.part
    if P.slot == "Torso":
        with comp(P, "tunic", "SHELL", "tunic", stitch=True, stitch_in=0.04, decal=front_emblem(leaf_mark, "#E8E2D0", 0.42, 0.42, -0.4)):
            t_ring(P, -1.137, 1.131, 0.026, 0.024, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "collar", "TRIM", "tunic", stitch=True, stitch_in=0.02):
            t_band(P, 0.80, 0.97, f=0.044, b=0.044, xmax=0.66, bevel=0.022)
        with comp(P, "side placket", "TRIM", "tunic", stitch=True, stitch_in=0.02):
            abox(P, (-0.58, -0.72, -0.42), (-0.40, 0.86, -0.371), bevel=0.014, bev_edges=[("-z", "+x"), ("-z", "-x"), ("-z", "-y")])
        buttons(P, [(-0.49, y, -0.42) for y in (0.70, 0.36, 0.02, -0.32, -0.62)], (0, 0, -1), r=0.032, m="bone")
        with comp(P, "half belt", "TRIM", "tunic", stitch=True, stitch_in=0.02):
            abox(P, (-0.56, -0.78, 0.371), (0.56, -0.62, 0.42), bevel=0.014, bev_edges=[("+z", "+y"), ("+z", "-y"), ("+z", "+x"), ("+z", "-x")])
        buttons(P, [(s * 0.46, -0.70, 0.42) for s in (-1, 1)], (0, 0, 1), r=0.03, m="bone", name="back buttons")
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "tunic", 0.016, inner=0.009 if P.slot == "ArmR" else 0.010)
        cuff_band(P, part, "tunic", CUFF_Y, CUFF_Y + 0.15, 0.030, 0.010)
        xo = outer_x(part)
        for y in (CUFF_Y + 0.05, CUFF_Y + 0.11):
            stud(P, (xo + math.copysign(0.026, xo), y, -0.15), (math.copysign(1, xo), 0, 0), r=0.025, h=0.014, mat="bone", name="cuff buttons")
    else:
        leg = part
        trousers(P, leg, "slate", -0.62, out=0.020, top=0.78)
        skirt(P, leg, "tunic", 0.70, name="tunic skirt")
        boot(P, leg, "boot", -0.66, out=0.044, sole_m="sole", toe=0.05)
        with comp(P, "ankle strap", "FASTENING", "boot"):
            l_ring(P, leg, -0.84, -0.78, 0.06, 0.012, bevel=0.012)
        with comp(P, "strap buckle", "FASTENING", "brass"):
            xo = outer_x(leg)
            abox(P, (xo + math.copysign(0.058, xo) - 0.012, -0.85, -0.07), (xo + math.copysign(0.058, xo) + 0.012, -0.77, 0.07))


# --- Tank: Bulwark Brigandine ----------------------------------------------


def o_tank(P, g):
    mat(g, "brigandine", "leather", "#4E3A2C", "#34261C", "#6E5440", thread="#C8A070")
    mat(g, "padding", "cloth", "#3C3C44", "#28282E", "#56565F", thread="#A8A8B4")
    mat(g, "steel", "steel", "#8A8E98", "#5A5E68", "#B8BCC6", edge="#E0E4EC")
    mat(g, "boot", "leather", "#2E2622", "#1E1916", "#4A3E38", thread="#9A8A78")
    mat(g, "sole", "leather", "#1E1A18", "#141210", "#34302C")
    part = P.part
    q = quilt("#202026", 0.16, 0.01, 0.55)
    if P.slot == "Torso":
        with comp(P, "padding", "SHELL", "padding", stitch=False, decal=q):
            t_ring(P, -1.137, 1.131, 0.022, 0.022, 0.012, 0.007, bevel=0.004, chamfer=0.015)
            torso_caps(P)
        with comp(P, "brigandine", "SHELL", "brigandine", stitch=True, stitch_in=0.035, double_stitch=True):
            abox(P, (-0.58, -0.62, -0.43), (0.58, 0.92, -0.371), bevel=0.026, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
            abox(P, (-0.58, -0.62, 0.371), (0.58, 0.92, 0.43), bevel=0.026, bev_edges=[("+z", "+y"), ("+z", "-y"), ("+z", "+x"), ("+z", "-x")])
        with comp(P, "shoulder straps", "FASTENING", "brigandine", stitch=True, stitch_in=0.02):
            for s in (-1, 1):
                abox(P, (s * 0.45 - 0.11, 0.78, -0.445), (s * 0.45 + 0.11, 0.93, -0.371), bevel=0.012, bev_edges=[("-z", "+x"), ("-z", "-x"), ("-z", "+y")])
                abox(P, (s * 0.45 - 0.11, 0.78, 0.371), (s * 0.45 + 0.11, 0.93, 0.445), bevel=0.012, bev_edges=[("+z", "+x"), ("+z", "-x"), ("+z", "+y")])
        with comp(P, "belt", "TRIM", "brigandine", stitch=True, stitch_in=0.025):
            t_band(P, -0.60, -0.44, f=0.07, b=0.07, xmax=0.58, bevel=0.024)
        with comp(P, "buckle", "FASTENING", "steel"):
            buckle(P, (0.0, -0.52, -0.445), (0, 0, -1), (0, 1, 0), 0.12, 0.12, bar=0.03, depth=0.03, mat="steel")
        for z, nz in ((-0.43, -1), (0.43, 1)):
            for y in (0.74, 0.44, 0.14, -0.16):
                for x in (-0.44, 0.0, 0.44):
                    rivet(P, (x, y, z), (0, 0, nz), r=0.034, h=0.02, mat="steel")
    elif P.slot in ("ArmL", "ArmR"):
        sleeve(P, part, "padding", 0.020, decal=q, stitch=False)
        cuff_band(P, part, "brigandine", CUFF_Y, CUFF_Y + 0.17, 0.026 if P.slot == "ArmL" else 0.030, 0.010, name="leather cuff")
        with comp(P, "arm band", "TRIM", "brigandine", stitch=True, stitch_in=0.02):
            l_ring(P, part, 0.20, 0.44, 0.05, 0.010, bevel=0.024)
        xo = outer_x(part)
        rivet(P, (xo + math.copysign(0.05, xo), 0.32, 0.0), (math.copysign(1, xo), 0, 0), r=0.032, h=0.018, mat="steel")
    else:
        leg = part
        trousers(P, leg, "padding", -0.60, out=0.022, decal=q, stitch=False)
        tails(P, leg, "brigandine", 0.50, out=0.046)
        for x in (-0.18, 0.18):
            rivet(P, (x, 0.80, -0.375 - 0.046), (0, 0, -1), r=0.03, h=0.018, mat="steel")
        with comp(P, "shin plate", "TRIM", "steel"):
            abox(P, (-0.30, -0.70, -0.44), (0.30, -0.08, -0.371), bevel=0.03, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
        boot(P, leg, "boot", -0.64, out=0.05, sole_m="sole", toe=0.055, toe_m="steel", cuff=("boot", 0.12, 0.024))


CLASS_OUTFITS = [
    # class, skin, rarity, recipe, player name, source, the class Kit's outfit.
    # Aiden, 2026-11-11: "make every class outfit a kit outfit": each is its Class Kit's outfit (Epic, only in the kit) and none
    # drops from a chest. A further skin for a class is one more row here (its source decided at the P gate).
    ("Brawler", "ScrappersGi", "Epic", o_brawler, "Scrapper's Gi", "ProductOnly (Brawler Kit)", True),
    ("Builder", "SiteOveralls", "Epic", o_builder, "Site Overalls", "ProductOnly (Builder Kit)", True),
    ("Miner", "LamplightCoveralls", "Epic", o_miner, "Lamplight Coveralls", "ProductOnly (Miner Kit)", True),
    ("Scout", "TrailRanger", "Epic", o_scout, "Trail Ranger", "ProductOnly (Scout Kit)", True),
    ("Knight", "SquiresGambeson", "Epic", o_knight, "Squire's Gambeson", "ProductOnly (Knight Kit)", True),
    ("Forager", "HedgerowSmock", "Epic", o_forager, "Hedgerow Smock", "ProductOnly (Forager Kit)", True),
    ("Medic", "FieldMedic", "Epic", o_medic, "Field Medic", "ProductOnly (Medic Kit)", True),
    ("Tank", "BulwarkBrigandine", "Epic", o_tank, "Bulwark Brigandine", "ProductOnly (Tank Kit)", True),
]


# ─── The roster ──────────────────────────────────────────────────────────────

# Board metadata per group: player name, rarity (in the row), pool proposal, direction
INFO = {}


def hat(group, rarity, voxel, fn, name, pool, direction, box=(2.1, 1.8, 2.1), centre=(0, 0.15, 0), target=1300, hair=True):
    INFO[group] = {"name": name, "pool": pool, "direction": direction, "rarity": rarity, "kind": "Hat", "voxel": voxel}
    return (group, "Hat", group, "Head", HAT_SEAT, box, centre, target, hair, rarity, voxel, fn)


def cape(group, rarity, voxel, fn, name, pool, box=(2.3, 3.2, 1.2), centre=(0, -1.40, 0.28)):
    INFO[group] = {"name": name, "pool": pool, "direction": "B", "rarity": rarity, "kind": "Cape", "voxel": voxel}
    return (group, "Cape", group, "Back", CAPE_JOINT, box, centre, 900, False, rarity, voxel, fn)


OUTFIT_BOX = {"Torso": ((2.3, 3.6, 1.7), (0, -0.45, 0)), "ArmL": ((1.5, 2.5, 1.5), (0, 0, 0)), "ArmR": ((1.5, 2.5, 1.5), (0, 0, 0)),
              "LegL": ((1.4, 2.4, 1.4), (0, 0, 0)), "LegR": ((1.4, 2.4, 1.4), (0, 0, 0))}


def outfit(group, rarity, fn, S, name, pool):
    INFO[group] = {"name": name, "pool": pool, "direction": S, "rarity": rarity, "kind": "Outfit", "voxel": None}
    out = []
    for slot, tgt in (("Torso", 1100), ("ArmL", 450), ("ArmR", 450), ("LegL", 450), ("LegR", 450)):
        box, cen = OUTFIT_BOX[slot]
        out.append(("%s_%s" % (group, slot), "Outfit", group, slot, (0, 0, 0), box, cen, tgt, False, rarity, None,
                    (lambda P, g, fn=fn, S=S: fn(P, g, S))))
    return out


WEAR = [
    hat("W0A_Hat_PumpkinHat", "Common", "Head_PumpkinHat", lambda P, g: p_hat_pumpkin(P, g), "Pumpkin Hat", "Wood", "A", box=(2.0, 1.6, 2.0), centre=(0, 0.1, 0)),
    hat("W0B_Hat_PumpkinHat", "Common", "Head_PumpkinHat", p_hat_pumpkin_story, "Pumpkin Hat", "Wood", "B", box=(2.2, 2.3, 2.2), centre=(0, 0.35, 0)),
    hat("W0A_Hat_Beanie", "Common", "Head_Beanie", lambda P, g: p_hat_beanie(P, g), "Beanie", "Wood", "A", box=(1.9, 1.5, 1.9), centre=(0, 0.1, 0)),
    hat("W0B_Hat_Beanie", "Common", "Head_Beanie", p_hat_beanie_story, "Beanie", "Wood", "B", box=(2.2, 1.6, 2.5), centre=(0, 0.15, 0.25)),
    hat("W0A_Hat_KnightHelm", "Rare", "Head_KnightHelm", lambda P, g: p_hat_knighthelm(P, g), "Knight Helm", "Wood + Gem", "A",
        box=(1.95, 1.75, 2.0), centre=(0, -0.70, -0.05), target=1400),
    hat("W0B_Hat_KnightHelm", "Rare", "Head_KnightHelm", p_hat_knighthelm_story, "Knight Helm", "Wood + Gem", "B",
        box=(2.2, 2.6, 2.6), centre=(0, -0.35, 0.25), target=1400),
    hat("W0A_Hat_Crown", "Legendary", "Head_Crown", lambda P, g: p_hat_crown(P, g), "Crown", "Gem", "A", box=(1.95, 1.0, 1.95), centre=(0, 0.05, 0), hair=False),
    hat("W0B_Hat_Crown", "Legendary", "Head_Crown", p_hat_crown_story, "Crown", "Gem", "B", box=(2.4, 1.4, 2.4), centre=(0, 0.3, 0), hair=False),
    hat("W0A_Hat_FlameHalo", "Mythic", "Head_FlameHalo", lambda P, g: p_hat_flamehalo(P, g), "Flame Halo", "Gem", "A", box=(2.0, 1.0, 2.0), centre=(0, 0.42, 0), hair=False),
    hat("W0B_Hat_FlameHalo", "Mythic", "Head_FlameHalo", p_hat_flamehalo_story, "Flame Halo", "Gem", "B", box=(2.6, 1.4, 2.4), centre=(0, 0.6, 0), hair=False),
    hat("W0A_Hat_AcornCap", "Common", None, p_hat_acorn, "Acorn Cap", "Wood", "A", box=(2.0, 1.4, 2.0), centre=(0, 0.1, 0)),
    hat("W0A_Hat_Nightcap", "Uncommon", None, p_hat_nightcap, "Nightcap", "Wood", "A", box=(2.4, 1.9, 1.9), centre=(0.2, 0.35, 0.05)),
    hat("W0A_Hat_StargazerHat", "Epic", None, p_hat_stargazer, "Stargazer Hat", "Gem", "A", box=(2.3, 1.8, 2.3), centre=(0, 0.55, 0.05)),
    hat("W0A_Hat_AntlerCrown", "Epic", None, p_hat_antlers, "Antler Crown", "Gem", "A", box=(2.8, 1.6, 1.9), centre=(0, 0.45, -0.1), hair=False),
    cape("W0_Cape_Red", "Common", "CapeMesh_Red", p_cape_red, "Red Cape", "Wood"),
    cape("W0_Cape_Autumn", "Uncommon", "CapeMesh_Autumn", p_cape_autumn, "Autumn Cape", "Wood + Gem"),
    cape("W0_Cape_Knight", "Rare", "CapeMesh_Knight", p_cape_knight, "Knight Cape", "Wood + Gem"),
    cape("W0_Cape_Emerald", "Epic", "CapeMesh_Emerald", p_cape_emerald, "Emerald Cape", "Gem"),
    cape("W0_Cape_Phoenix", "Legendary", "CapeMesh_Phoenix", p_cape_phoenix, "Phoenix Cape", "Gem"),
    cape("W0_Cape_Starfall", "Mythic", "CapeMesh_Starfall", p_cape_starfall, "Starfall Cape", "Gem"),
    cape("W0_Cape_Starter", "Epic", "CapeMesh_Starter", p_cape_starter, "Starter Cape", "ProductOnly (Starter Pack)"),
    cape("W0_Cape_PlaidCloak", "Uncommon", None, p_cape_plaid, "Plaid Cloak", "Wood"),
    cape("W0_Cape_Thunder", "Legendary", None, p_cape_thunder, "Thunder Cape", "Gem"),
    cape("W0_Cape_Void", "Mythic", None, p_cape_void, "Void Cape", "Gem"),
    hat("W1_Hat_PrismHalo", "Mythic", None, p_hat_prismhalo, "Prism Halo", "Gem", "B", box=(2.5, 0.75, 2.5), centre=(0, 0.33, 0), target=1400, hair=False),
    hat("W1_Hat_AcornCap", "Common", None, p_hat_acorn_b, "Acorn Cap", "Wood", "B", box=(2.2, 1.6, 2.1), centre=(0.05, 0.18, -0.02)),
    hat("W1_Hat_StrawSunHat", "Common", None, p_hat_strawsun, "Straw Sun Hat", "Wood", "B", box=(3.0, 1.3, 2.9), centre=(0, -0.03, 0)),
    hat("W1_Hat_Nightcap", "Uncommon", None, p_hat_nightcap_b, "Nightcap", "Wood", "B", box=(2.6, 2.0, 2.0), centre=(0.29, 0.34, 0.05)),
    hat("W1_Hat_BoleteCap", "Uncommon", None, p_hat_bolete, "Bolete Cap", "Wood", "B", box=(2.3, 1.6, 2.3), centre=(0, 0.27, 0)),
    hat("W1_Hat_TrapperHat", "Rare", None, p_hat_trapper, "Trapper Hat", "Wood + Gem", "B", box=(2.1, 2.4, 2.2), centre=(0, -0.5, -0.05)),
    hat("W1_Hat_CaptainsTricorn", "Rare", None, p_hat_tricorn, "Captain's Tricorn", "Wood + Gem", "B", box=(3.0, 1.4, 3.1), centre=(0, 0.1, -0.3)),
    hat("W1_Hat_StargazerHat", "Epic", None, p_hat_stargazer_b, "Stargazer Hat", "Gem", "B", box=(2.7, 2.0, 2.6), centre=(0, 0.52, 0)),
    hat("W1_Hat_AntlerCrown", "Epic", None, p_hat_antlers_b, "Antler Crown", "Gem", "B", box=(3.4, 1.9, 2.0), centre=(0, 0.55, -0.1), hair=False),
    hat("W1_Hat_EmberLanternCrown", "Legendary", None, p_hat_emberlantern, "Ember Lantern Crown", "Gem", "B", box=(2.1, 1.1, 2.1), centre=(0, 0.16, 0), hair=False),
    hat("W1_Hat_ChampionHat", "Epic", None, p_hat_champion, "Champion Hat", "ProductOnly (Champion Bundle)", "B", box=(2.2, 2.2, 2.2), centre=(0.05, 0.45, 0.05)),
    cape("W1_Cape_Patchwork", "Common", None, p_cape_patchwork, "Patchwork Cape", "Wood"),
    cape("W1_Cape_Banner", "Rare", None, p_cape_banner, "Banner Cape", "Wood + Gem", box=(2.3, 3.5, 1.2), centre=(0, -1.52, 0.28)),
    cape("W1_Cape_Frost", "Epic", None, p_cape_frost, "Frost Cape", "Gem", box=(2.3, 3.6, 1.2), centre=(0, -1.56, 0.28)),
    cape("W1_Cape_Champion", "Epic", None, p_cape_champion, "Champion Cape", "ProductOnly (Champion Bundle)", box=(2.3, 3.6, 1.2), centre=(0, -1.56, 0.28)),
]
for _S in ("A", "B"):
    for _set, _rar, _fn, _name, _pool in (("FieldHand", "Uncommon", _fieldhand, "Field Hand", "Wood"), ("Ranger", "Rare", _ranger, "Trail Ranger", "Wood + Gem"),
                                          ("Champion", "Epic", _champion, "Champion", "ProductOnly (Champion Bundle)"),
                                          ("Stargazer", "Legendary", _stargazer, "Stargazer", "Gem")):
        WEAR += outfit("W0%s_Outfit_%s" % (_S, _set), _rar, _fn if _S == "A" else (lambda P, g, S, set_=_set: _loose(P, g, S, set_)), _S, _name, _pool)


def is_retired(group):
    """Round-1 rows that no longer rebuild after Aiden's answers (w0-spec section 11): the A hats (B was picked) and every
    round-1 outfit set (rebuilt as class outfits). Their recipes stay for --with-retired; their output files are kept."""
    return group.startswith("W0A_") or group.startswith("W0B_Outfit_")




def class_outfit(cls, skin, rarity, fn, name, pool, kit):
    """A class outfit: W1_Outfit_<Class>_<Skin>_<Piece>. More skins for a class, or a new class, are more rows."""
    group = "W1_Outfit_%s_%s" % (cls, skin)
    INFO[group] = {"name": name, "pool": pool, "direction": "W1", "rarity": rarity, "kind": "Outfit", "voxel": None, "cls": cls,
                   "skin": skin, "kitOutfit": kit}
    out = []
    for slot, tgt in (("Torso", 1300), ("ArmL", 450), ("ArmR", 450), ("LegL", 650), ("LegR", 650)):
        box, cen = OUTFIT_BOX[slot]
        out.append(("%s_%s" % (group, slot), "Outfit", group, slot, (0, 0, 0), box, cen, tgt, False, rarity, None, fn))
    return out


for _row in CLASS_OUTFITS:
    WEAR += class_outfit(*_row)

for _g in INFO:
    INFO[_g]["retired"] = is_retired(_g)


# ─── Sources: where a player gets each item ──────────────────────────────────
# The live game (MetaConfig.Cosmetics) marks a pack-only item ProductOnly = true with Crates = {} and lists it in its pack's
# Packs.<Key>.Owns; a chest item lists its chests in Crates. Each manifest row carries `source` in those terms, resolved from
# the row's pool text, so a new row needs no more than its pool. Decided 2026-11-11 (Aiden): every class outfit only in its
# own Class Kit, the Kits ship with Release 2; the Champion Hat and Cape only in the Champion Bundle (250 Gems + both).
# Chest pools stay proposals for the P gate. A Kit's or the bundle's Packs key is the architect's (the Kits spec); only the
# live Starter Pack's key is known.
CHEST_POOLS = {"Wood": ["Wood"], "Gem": ["Gem"], "Wood + Gem": ["Wood", "Gem"]}
CHEST_ROLLS = {"Wood": ("Common", "Uncommon", "Rare", "Epic"), "Gem": ("Uncommon", "Rare", "Epic", "Legendary", "Mythic")}  # MetaConfig Crates odds
PRODUCTS = {"Starter Pack": ("Pack", "Starter", "live (MetaConfig Packs.Starter.Owns)"),
            "Champion Bundle": ("Bundle", None, "decided 2026-11-11 (Aiden): the bundle's only item source")}
SOURCE_DECIDED_KIT = "decided 2026-11-11 (Aiden): only in its own Class Kit; the Kits ship with Release 2"


def source_of(group):
    """(source, faults) for a group: kind Chest | ClassKit | Bundle | Pack, the live-schema fields (crates, productOnly), whether
    it is the item's only source, the product's player name, the live Packs key where one exists, and the classId of a Kit."""
    info = INFO.get(group, {})
    pool, cls, rar = info.get("pool") or "", info.get("cls"), info.get("rarity")
    src = {"kind": None, "only": False, "crates": [], "productOnly": False, "product": None, "packKey": None, "classId": None,
           "status": None}
    faults = []
    m = re.match(r"^ProductOnly \((.+)\)$", pool)
    if pool in CHEST_POOLS:
        src.update(kind="Chest", crates=list(CHEST_POOLS[pool]), status="proposal (the P gate pool table)")
        for ch in src["crates"]:
            if rar not in CHEST_ROLLS[ch]:
                faults.append("%s cannot roll %s" % (ch, rar))
    elif m and m.group(1).endswith(" Kit"):
        kit = m.group(1)[: -len(" Kit")]
        src.update(kind="ClassKit", only=True, productOnly=True, product=m.group(1), classId=kit, status=SOURCE_DECIDED_KIT)
        if kit not in CLASS_ORDER:
            faults.append("no class %r" % kit)
        if info.get("kind") == "Outfit" and kit != cls:
            faults.append("an outfit of class %r in the %s" % (cls, m.group(1)))
    elif m and m.group(1) in PRODUCTS:
        kind, key, status = PRODUCTS[m.group(1)]
        src.update(kind=kind, only=True, productOnly=True, product=m.group(1), packKey=key, status=status)
    else:
        faults.append("unknown pool %r" % pool)
    if info.get("kitOutfit") and src["kind"] != "ClassKit":
        faults.append("a Kit outfit whose source is %s" % src["kind"])
    if src["kind"] == "ClassKit" and info.get("kind") == "Outfit" and not info.get("kitOutfit"):
        faults.append("an outfit only in a Kit but kitOutfit is not set")
    return src, faults


# ─── The run ─────────────────────────────────────────────────────────────────


FLAG_SWITCHES = ("stills", "draft", "with-retired", "no-outfit-checks", "coarse", "boxes-only", "merge")
VALUE_SWITCHES = ("family", "only", "out", "body")


def args():
    """The switches after "--". An unknown switch, a value switch with no value or a blank one, and an --only of commas
    alone refuse (exit 5) before anything runs: a typo must never widen a run (--boxesonly would otherwise be read as a
    value and run a full build; --only "" or "," would build every group)."""
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    out = {"family": "all", "only": "", "stills": False, "draft": False, "out": OUT_ROOT, "body": "Brawler", "with-retired": False,
           "no-outfit-checks": False, "coarse": False, "boxes-only": False, "merge": False}
    i = 0
    while i < len(a):
        k = a[i][2:] if a[i].startswith("--") else None
        if k in FLAG_SWITCHES:
            out[k] = True
            i += 1
        elif k in VALUE_SWITCHES and i + 1 < len(a) and a[i + 1].strip() and not a[i + 1].startswith("--"):
            out[k] = a[i + 1]
            i += 2
        else:
            print("REFUSED: %r is not a switch of make_wear.py, or has no value or a blank one (flags: --%s; with a value: --%s); "
                  "nothing written" % (a[i], ", --".join(FLAG_SWITCHES), ", --".join(VALUE_SWITCHES)), flush=True)
            raise SystemExit(5)
    if out["only"] and not [s for s in out["only"].split(",") if s]:
        print("REFUSED: --only %r names no group or key (an empty --only would build every group); nothing written" % out["only"],
              flush=True)
        raise SystemExit(5)
    return out


def cells_for(groups, cell, sheet_w=1024):
    side = sheet_w // cell
    per = side * side
    return {g: (1 + i // per, (i % side) * cell, ((i % per) // side) * cell) for i, g in enumerate(groups)}


def build_wear(rows):
    _GROUP[0] = 0
    MATS.clear()
    pieces = {}
    for key, kind, group, slot, off, box, centre, target, hair, rarity, voxel, fn in rows:
        part = SLOTS[slot]
        P = Piece(key)
        P.cls, P.kind, P.group, P.slot, P.part = group, kind, group, slot, part
        P.offset, P.box, P.centre_t, P.target, P.hair, P.rarity, P.voxel = Vector(off), box, centre, target, hair, rarity, voxel
        fn(P, group)
        P.trimmed = trim_to_part(P, HALVES[part]) + trim_buried(P)
        for row in P.comps:
            if not row["faces"]:
                raise RuntimeError("%s: component %s made no face" % (key, row["name"]))
        pieces[key] = P
    return pieces


def export_parts(P):
    """The meshes a piece exports as: its key (the rest), <key>_Glow (glow faces, Neon), <key>_Spin and <key>_Spin_Glow (the
    faces of a component that turns, a Mythic's animated element, so the client can rotate that MeshPart alone)."""
    sets = {}
    for fi in range(len(P.f)):
        row = P.comps[P.fcomp[fi]]
        name = P.key + ("_Spin" if row.get("spin") else "") + ("_Glow" if row.get("glow") else "")
        sets.setdefault(name, []).append(fi)
    if list(sets) == [P.key]:
        return [(P, P.key)], [P.key]
    order = [n for n in (P.key, P.key + "_Glow", P.key + "_Spin", P.key + "_Spin_Glow") if n in sets]
    return [(sub_piece(P, sets[n], n), n) for n in order], order


def glow_share(P):
    vis = [fi for fi in range(len(P.f)) if fi not in P.hidden]
    total = sum(poly_area(P.fpoly[fi]) for fi in vis) or 1.0
    glow = sum(poly_area(P.fpoly[fi]) for fi in vis if P.comps[P.fcomp[fi]].get("glow"))
    return glow / total


def sub_piece(P, keep, key):
    """The piece cut to the faces in keep (vertices renumbered), for the glow split."""
    Q = copy.copy(P)
    Q.key = key
    used = sorted({v for fi in keep for v in P.f[fi]})
    remap = {v: i for i, v in enumerate(used)}
    Q.v = [P.v[v] for v in used]
    Q.f = [tuple(remap[v] for v in P.f[fi]) for fi in keep]
    for name in ("uv", "fpoly", "fn", "fgroup", "frank", "fcomp", "fsolid", "fmat"):
        if name == "uv" and not hasattr(P, "uv"):
            continue  # --boxes-only: the geometry before any UV layout
        setattr(Q, name, [getattr(P, name)[fi] for fi in keep])
    return Q


def _turn(p, a):
    c, s = math.cos(a), math.sin(a)
    return Vector((p.x, p.y * c + p.z * s, -p.y * s + p.z * c))


def bend(P, amp_deg, steps=90):
    """One skinned mesh on bones: the cape's centre line bends like a chain whose direction at depth d (along the drape rows)
    turns amp * (d / length)^1.6 about X; every vertex keeps its offset from the centre line, turned with it. The same law
    as hinge() at the row middles, so the two differ only in smooth against stepped (+amp swings the hem back)."""
    Q = copy.copy(P)
    off = P.offset
    rows = P.drape
    piv = [Vector(r["pivot"]) - off for r in rows]
    sv = seat_verts(P)
    ends = piv[1:] + [piv[-1] + (piv[-1] - piv[-2]).normalized() * rows[-1]["length"]]
    lens = [(e - q).length for q, e in zip(piv, ends)]
    cum = [0.0]
    for L in lens:
        cum.append(cum[-1] + L)
    total = cum[-1]

    def theta(d):
        return math.radians(amp_deg) * (max(0.0, min(d, total)) / total) ** 1.6
    # the bent centre line, sampled
    ds = total / steps
    C = [piv[0].copy()]
    for i in range(steps):
        dm = (i + 0.5) * ds
        k = min(len(lens) - 1, max(0, next((j for j in range(len(lens)) if dm <= cum[j + 1]), len(lens) - 1)))
        tan = (ends[k] - piv[k]).normalized()
        C.append(C[-1] + _turn(tan, theta(dm)) * ds)

    def bent_centre(d):
        f = min(max(d / ds, 0.0), steps - 1e-9)
        i = int(f)
        return C[i] + (C[i + 1] - C[i]) * (f - i)

    def locate(p):
        """Depth along the rows and the rest centre-line point at p's height."""
        if p.y >= piv[0].y:
            return 0.0, None
        for k in range(len(piv)):
            y0, y1 = piv[k].y, ends[k].y
            if p.y >= y1 or k == len(piv) - 1:
                t = (y0 - p.y) / max(y0 - y1, 1e-6)
                return cum[k] + t * lens[k], piv[k] + (ends[k] - piv[k]) * t
        return total, ends[-1]

    def xf(p):
        d, c = locate(p)
        if c is None:
            return p.copy(), 0.0
        a_ = theta(d)
        return bent_centre(d) + _turn(p - c, a_), a_
    Q.v = [xf(p)[0] + off for p in sv]
    Q.fpoly, Q.fn = [], []
    for fi, poly in enumerate(P.fpoly):
        cen = sum((q - off for q in poly), Vector()) / len(poly)
        _c, a_ = xf(cen)
        Q.fpoly.append([xf(q - off)[0] + off for q in poly])
        Q.fn.append(_turn(P.fn[fi], a_))
    return Q


def hinge(P, amp_deg):
    """Hinged rows: each drape row turns rigidly about its pivot (the row above's hinge carries it), by the bend curve at the
    row's middle. Solids above the first pivot (the collar, the clasps) stay on the torso."""
    Q = copy.copy(P)
    off = P.offset
    rows = P.drape
    piv = [Vector(r["pivot"]) - off for r in rows]
    sv = seat_verts(P)
    length = max(1e-6, -min(p.y for p in sv))
    ang = [math.radians(amp_deg) * (min(1.0, (-piv[k].y + rows[k]["length"] / 2) / length)) ** 1.6 for k in range(len(rows))]
    moved = []
    for k in range(len(rows)):
        if k == 0:
            moved.append(piv[0].copy())
        else:
            moved.append(_turn(piv[k] - piv[k - 1], ang[k - 1]) + moved[k - 1])

    def xf(k, p):
        if k < 0:
            return p.copy()
        return _turn(p - piv[k], ang[k]) + moved[k]
    srow = {}
    for k, sids in enumerate(P.row_solids):
        for s in sids:
            srow[s] = k
    cen = {}
    for fi, poly in enumerate(P.fpoly):
        cen.setdefault(P.fsolid[fi], []).append(sum((p - off for p in poly), Vector()) / len(poly))

    def row_of_solid(s):
        if s in srow:
            return srow[s]
        c = sum(cen[s], Vector()) / len(cen[s])
        if c.y > piv[0].y - 0.12:
            return -1
        for k in range(len(rows) - 1, -1, -1):
            if c.y <= piv[k].y:
                return k
        return 0
    rs = {s: row_of_solid(s) for s in cen}
    vrow = {}
    for fi, f in enumerate(P.f):
        for v in f:
            vrow[v] = rs[P.fsolid[fi]]
    Q.v = [xf(vrow.get(i, -1), sv[i]) + off for i in range(len(sv))]
    Q.fpoly, Q.fn = [], []
    for fi, poly in enumerate(P.fpoly):
        k = rs[P.fsolid[fi]]
        Q.fpoly.append([xf(k, p - off) + off for p in poly])
        Q.fn.append(_turn(P.fn[fi], ang[k]) if k >= 0 else P.fn[fi].copy())
    return Q


def cape_face_rows(P):
    """The drape row each face rides for hinged rows (-1: the collar and clasps above the first pivot, which stay on the
    torso): the pleat strips by their row, any other solid by its centre's height (as hinge() turns them)."""
    off = P.offset
    rows = P.drape
    piv = [Vector(r["pivot"]) - off for r in rows]
    srow = {}
    for k, sids in enumerate(P.row_solids):
        for s in sids:
            srow[s] = k
    cen = {}
    for fi, poly in enumerate(P.fpoly):
        cen.setdefault(P.fsolid[fi], []).append(sum((p - off for p in poly), Vector()) / len(poly))

    def row_of_solid(s):
        if s in srow:
            return srow[s]
        c = sum(cen[s], Vector()) / len(cen[s])
        if c.y > piv[0].y - 0.12:
            return -1
        for k in range(len(rows) - 1, -1, -1):
            if c.y <= piv[k].y:
                return k
        return 0
    rs = {s: row_of_solid(s) for s in cen}
    return [rs[P.fsolid[fi]] for fi in range(len(P.f))]


def hinged_parts(P):
    """A cape's export meshes for motion B (hinged rows): <key> (collar and clasps, on the torso), <key>_Row1..5 and their
    <key>_Row<n>_Glow, each row's origin at its hinge pivot. Returns [(sub piece, name, pivot in the seat frame or None)]."""
    fr = cape_face_rows(P)
    out = []
    for k in range(-1, len(P.drape)):
        for gl in (False, True):
            fis = [fi for fi in range(len(P.f)) if fr[fi] == k and bool(P.comps[P.fcomp[fi]].get("glow")) == gl]
            if not fis:
                continue
            name = P.key if k < 0 else "%s_Row%d" % (P.key, k + 1)
            name += "_Glow" if gl else ""
            piv = None if k < 0 else Vector(P.drape[k]["pivot"]) - P.offset
            out.append((sub_piece(P, fis, name), name, piv))
    return out


def pivot_object(Q, material, name, piv):
    """to_object, with the mesh's origin moved to piv (seat frame): the row turns about its own origin."""
    ob = to_object(Q, material, name=name)
    if piv is not None:
        d = Vector(rb_to_bl(tuple(piv)))
        for v in ob.data.vertices:
            v.co -= d
        ob.location = d
    return ob


def export_meshes(P):
    """[(sub piece, mesh name, hinge pivot or None)]: the meshes P exports as, in the manifest's pieces[].meshes order."""
    return hinged_parts(P) if P.kind == "Cape" else [(Q, n, None) for Q, n in export_parts(P)[0]]


def mesh_boxes(P, loose=None):
    """{mesh: {size, centre}} for each exported mesh, in the seat frame (bounds(seat_verts(Q)), 4 decimals as the piece rows):
    where Studio files each MeshPart (Slice 10 decision 4; Import 3D re-centres meshes, so Studio cannot give these). The
    box spans the vertices on faces, the ones Studio keeps; loose (a dict) collects any mesh that has others."""
    out = {}
    for Q, n, _piv in export_meshes(P):
        sv = seat_verts(Q)
        used = sorted({v for f in Q.f for v in f})
        if len(used) != len(sv) and loose is not None:
            loose[n] = len(sv) - len(used)
        lo, hi = bounds([sv[i] for i in used])
        out[n] = {"size": [round(float(v), 4) for v in hi - lo], "centre": [round(float(v), 4) + 0.0 for v in (hi + lo) / 2]}
    return out


def item_image(sheets, cells, g, cell):
    sh, cx, cy = cells[g]
    return sheets[sh][cy : cy + cell, cx : cx + cell]


def with_wear_fields(m, boxes, pix, lag=None):
    """The manifest with Slice 10's fields in fixed places, so every writer (a full run, --merge, --boxes-only) gives the
    same bytes: items[g].pixelSha1 right after pngSha1, meshBoxes right after items, then sheetsLag (only after a --merge)."""
    out = {}
    for k, v in m.items():
        if k in ("meshBoxes", "sheetsLag"):
            continue
        if k == "items":
            v = {g: _with_after(row, "pngSha1", "pixelSha1", pix[g]) for g, row in v.items()}
        out[k] = v
        if k == "items":
            out["meshBoxes"] = boxes
            if lag:
                out["sheetsLag"] = sorted(lag)
    return out


def without_wear_fields(m):
    """The manifest as it was before Slice 10: no meshBoxes, no items[g].pixelSha1 (sheetsLag stays: it is not a box field)."""
    out = {}
    for k, v in m.items():
        if k == "meshBoxes":
            continue
        if k == "items":
            v = {g: {kk: vv for kk, vv in row.items() if kk != "pixelSha1"} for g, row in v.items()}
        out[k] = v
    return out


def _with_after(row, after, key, value):
    out = {}
    for k, v in row.items():
        if k != key:
            out[k] = v
        if k == after:
            out[key] = value
    return out


def manifest_bytes(m):
    """A manifest serialised as every writer writes it (json.dump(indent=1), "\\n" line ends)."""
    return json.dumps(m, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else str(o)).encode("utf-8")


def write_atomic(path, data):
    """bytes to path through a sibling .part file and os.replace: a crash leaves the old file or the new one, never half."""
    part = path + ".part"
    try:
        with open(part, "wb") as f:
            f.write(data)
        os.replace(part, path)
    finally:
        if os.path.exists(part):
            os.remove(part)


def _real(p):
    """A path as the freeze compares it: absolute, links and junctions resolved, case folded, so a relative or differently
    spelled --out names the same files OUT_ROOT does."""
    return os.path.normcase(os.path.realpath(p))


def uploaded_entries():
    """uploaded-wear.json's top-level entries {key: value}: "retired" (the redo history) and "note" are skipped; every other
    value is kept as it is, so the freeze refuses a malformed entry (a bare id, null) keyed by a group of this run instead of
    passing it. No file: none. A file that is not a JSON object refuses (exit 4): the freeze cannot be read."""
    if not os.path.exists(UPLOADED):
        return {}
    with open(UPLOADED, encoding="utf-8") as f:
        up = json.load(f)
    if not isinstance(up, dict):
        print("STOPPED: %s is not a JSON object, so the freeze cannot be read; nothing written" % UPLOADED, flush=True)
        raise SystemExit(4)
    return {k: v for k, v in up.items() if k not in ("retired", "note")}


def frozen_items():
    """The frozen item images: {real path: (entry key, pixel sha1 or None)} for every top-level entry object with a file. An
    entry with no sha1 is kept with None, so the freeze refuses it instead of passing it."""
    return {_real(os.path.join(OUT_ROOT, v["file"])): (k, v.get("sha1") or None)
            for k, v in uploaded_entries().items() if isinstance(v, dict) and v.get("file")}


def freeze_items(fam, out, item_pix, log):
    """Stop (exit 4) before anything is written if an uploaded item image would change, if its entry records no sha1, or
    (writing into art/kit/wear) if the entry keyed by one of this run's groups names no file or another file."""
    entries = uploaded_entries()
    frozen = frozen_items()
    into_root = _real(os.path.dirname(out)) == _real(OUT_ROOT)
    hits, held = [], 0
    for g, px in item_pix.items():
        p = _real(os.path.join(out, "items", "%s.png" % g))
        if into_root and g in entries:
            if not isinstance(entries[g], dict):
                hits.append("%s (its uploaded entry is %r, not an entry object)" % (g, entries[g]))
                continue
            f_ = entries[g].get("file")
            if not f_:
                hits.append("%s (its uploaded entry names no file)" % g)
                continue
            if _real(os.path.join(OUT_ROOT, f_)) != p:
                hits.append("%s (its uploaded entry's file is %s, not this run's %s/items/%s.png)" % (g, f_, fam, g))
                continue
        if p not in frozen:
            continue
        held += 1
        key, sha = frozen[p]
        if sha is None:
            hits.append("%s (uploaded as %s, but the entry records no sha1)" % (g, key))
        elif sha != px:
            hits.append("%s (uploaded as %s, pixel sha1 %s, would be %s)" % (g, key, sha, px))
    if hits:
        log("STOPPED: %s: uploaded item images would change or cannot be verified; nothing of %s written%s: %s" % (
            fam, fam, (" (families this run wrote before it: %s)" % WRITTEN) if WRITTEN else "", "; ".join(hits)))
        log("  a redo needs the Game Master to move the entry under \"retired\" in %s first" % UPLOADED)
        raise SystemExit(4)
    return held  # this run's item images that are uploaded (each unchanged)


def freeze_due(fam, a):
    """Whether this family's freeze could stop this run, by freeze_items' own two tests: writing into art/kit/wear, an
    uploaded entry keyed by one of its groups; anywhere, a frozen file in its items folder (the multi-family pre-check paints
    only these)."""
    groups = {r[2] for r in family_rows(fam, a)}
    idir = _real(os.path.join(a["out"], fam, "items"))
    into_root = _real(a["out"]) == _real(OUT_ROOT)
    return (into_root and bool(groups & set(uploaded_entries()))) or any(os.path.dirname(p) == idir for p in frozen_items())


def hinge_faces(row, boxes):
    """Decision 10's frame check for one cape: each RowN's pivot (hinged.rows[n].pivot, the seat frame) against RowN's box
    top face (|y - top|) and its Z extent grown by HINGE_TOL. Returns (rows, worst gap, pass)."""
    rows, worst, ok = [], 0.0, True
    for r in (row.get("hinged") or {}).get("rows", []):
        b = boxes[r["mesh"]]
        p = r["pivot"]
        top = b["centre"][1] + b["size"][1] / 2
        z0, z1 = b["centre"][2] - b["size"][2] / 2, b["centre"][2] + b["size"][2] / 2
        gap = abs(p[1] - top)
        zin = z0 - HINGE_TOL <= p[2] <= z1 + HINGE_TOL
        zout = max(0.0, z0 - p[2], p[2] - z1)
        good = gap <= HINGE_TOL and zin
        ok = ok and good
        worst = max(worst, gap)
        rows.append({"row": r["row"], "pivotY": p[1], "top": round(top, 4), "gap": round(gap, 4), "pivotZ": p[2],
                     "z": [round(z0, 4), round(z1, 4)], "zOutside": round(zout, 4), "pass": good})
    return rows, round(worst, 4), ok


def item_uv(Q, cx, cy, cell):
    """Q's UVs remapped from the 1024 sheet to its own cell-sized image. The sheet array runs top-down (row cy is the cell's
    top; save_png turns it the right way up), so the cell spans v from 1 - (cy + cell) / 1024 to 1 - cy / 1024."""
    v0 = 1024 - cy - cell
    Q.uv = [[((u * 1024 - cx) / cell, (v * 1024 - v0) / cell) for u, v in corners] for corners in Q.uv]
    return Q


def item_texels(P, cx, cy, cell):
    """The texel floor proved on the item image: px a stud along each visible face's least-sampled direction, with the
    UVs remapped to the item image and scaled by its own size."""
    worst = 1e9
    for fi, (f, uvs) in enumerate(zip(P.f, P.uv)):
        if fi in P.hidden:
            continue
        for i in range(1, len(f) - 1):
            a, b, c = (np.array(tuple(P.v[j])) for j in (f[0], f[i], f[i + 1]))
            ua, ub, uc = (np.array(((uvs[j][0] * 1024 - cx), (uvs[j][1] * 1024 - (1024 - cy - cell)))) for j in (0, i, i + 1))
            e1, e2 = b - a, c - a
            if np.linalg.norm(np.cross(e1, e2)) < 2e-4:
                continue
            x = e1 / np.linalg.norm(e1)
            y = e2 - x * e2.dot(x)
            y /= np.linalg.norm(y)
            E = np.array([[e1.dot(x), e2.dot(x)], [e1.dot(y), e2.dot(y)]])
            U = np.column_stack([ub - ua, uc - ua])
            worst = min(worst, float(np.linalg.svd(U @ np.linalg.inv(E), compute_uv=False).min()))
    return round(worst, 1)


def export_items(fam, rows, pieces, sheets, cells, cell, out, log):
    """One image per item (Game Master's cell call, w0-spec section 11): each hat and cape its own 512 PNG, each outfit set
    its own 1024 PNG, cut from its packed cell, and its own FBX with the UVs remapped to that image. The packed sheets stay
    as working files. Capes export as hinged rows."""
    idir = os.path.join(out, "items")
    os.makedirs(idir, exist_ok=True)
    info = {}
    for g in dict.fromkeys(r[2] for r in rows):
        sh, cx, cy = cells[g]
        img = sheets[sh][cy : cy + cell, cx : cx + cell]
        png = os.path.join(idir, "%s.png" % g)
        save_png(img, png)
        bpy.ops.wm.read_factory_settings(use_empty=True)
        im = bpy.data.images.load(png)
        mt = atlas_material("Item_" + g, im, plastic=False)
        objs, meshes, px = [], [], {}
        for r in [r_ for r_ in rows if r_[2] == g]:
            P = pieces[r[0]]
            parts = [(Q, n, piv) for Q, n, piv in hinged_parts(P)] if P.kind == "Cape" else [(Q, n, None) for Q, n in export_parts(P)[0]]
            for Q, name, piv in parts:
                Q2 = item_uv(copy.copy(Q), cx, cy, cell)
                ob = pivot_object(Q2, mt, name, piv)
                bpy.context.scene.collection.objects.link(ob)
                objs.append(ob)
                meshes.append(name)
            px[P.key] = item_texels(P, cx, cy, cell)
        fbx = os.path.join(idir, "%s.fbx" % g)
        export_fbx(objs, fbx)
        uvs = np.array([c for ob in objs for d in ob.data.uv_layers[0].data for c in d.uv]).reshape(-1, 2)
        if uvs.min() < -1e-4 or uvs.max() > 1 + 1e-4:
            raise RuntimeError("%s: item UVs leave its image (%.3f..%.3f)" % (g, uvs.min(), uvs.max()))
        info[g] = {"png": "items/%s.png" % g, "fbx": "items/%s.fbx" % g, "size": cell, "pngSha1": sha1_file(png), "pixelSha1": pixels_sha(img), "meshes": meshes,
                   "pxPerStudMin": px, "pass": min(px.values()) >= 75}
    log("%s: %d item images (%d px), texel floor on the item images %s" % (fam, len(info), cell, "PASS" if all(v["pass"] for v in info.values()) else "FAIL"))
    return info


def run_family(fam, a, log, freeze_only=False):
    """One family: build, paint, the freeze, then every write. freeze_only stops after the freeze, having written nothing
    (main's pre-check of a later family in a multi-family run); it returns that family's uploaded-and-unchanged count."""
    t0 = time.time()
    rows = family_rows(fam, a)
    if not rows:
        return None
    out = os.path.join(a["out"], fam)
    groups = list(dict.fromkeys(r[2] for r in rows))
    cell = FAMILY_CELL[fam]
    base = merge_base(fam, out, groups, cell, log) if a["merge"] else None
    cells = {g: (base["m"]["cells"][g]["sheet"], base["m"]["cells"][g]["x"], base["m"]["cells"][g]["y"]) for g in groups} if base else cells_for(groups, cell)
    kitlib.configure(CLASS_ORDER=CLASS_ORDER, CLASS_SHEET=cells, CELL=cell, SHEET_W=1024, GEAR=[], FROZEN_GLOBS=WEAR_FROZEN)
    pieces = build_wear(rows)
    c16 = check_clean(pieces)
    for k, v in c16["pieces"].items():
        if v["faults"]:
            log("  check 16 %s: %s" % (k, " | ".join(v["faults"])))
    log("%s: check 16 (clean geometry, %d pieces): %s" % (fam, len(pieces), "PASS" if c16["pass"] else "FAIL"))
    if not c16["pass"] and not a["draft"]:
        log("STOPPED: check 16 failed (--draft renders anyway, for a board only)")
        raise SystemExit(3)
    inv = parse_inputs()
    _px, rig_parts = parse_rig()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    atlas_mod = import_module("make_atlas_for_wear", MAKE_ATLAS)
    poser = Poser(atlas_mod, scene, rig_parts)
    rest = poser.pose(None)
    pc = inv["portrait"]
    yaw = math.radians(pc["Yaw"])
    cams = {"card": (math.sin(yaw) * pc["Distance"], pc["Height"] + 3.25, -math.cos(yaw) * pc["Distance"]),
            "back": (0.0, 4.2, 9.0), "front": (0.0, 3.6, -9.0)}
    nsheets = max(c[0] for c in cells.values())
    sheets = {k: np.zeros((1024, 1024, 3)) for k in range(1, nsheets + 1)}
    layouts, card_faces = {}, {}
    for g in groups:
        ps = [pieces[r[0]] for r in rows if r[2] == g]
        view = (rest, cams[VIEWS[ps[0].kind]])
        rec, _charts, sw_uv = layout_class(g, ps, HALVES, log=log, view=view)
        for i, P in enumerate(ps):
            P._pi = i
        R = raster_cell(g, ps)
        flags = {P.key: edge_flags(P, HALVES[P.part]) for P in ps}
        D, AL, ST, VX = edge_maps(R, ps, flags)
        occ = bake_ao(R, ps, HALVES)
        col, valid, _maps = paint_cell(g, ps, R, D, AL, ST, VX, occ, rec["pxPerStud"], sw_uv)
        for P in ps:
            card_faces[P.key] = {fi for fi in range(len(P.f)) if fi not in P.hidden and card_facing(P, view, fi)}
        col = dilate(col, valid, DILATE_PX)
        sh, cx, cy = cells[g]
        sheets[sh][cy : cy + cell, cx : cx + cell] = col
        layouts[g] = rec
    sheets = {k: np.round(np.clip(v, 0, 1) * 255) / 255 for k, v in sheets.items()}
    pix = {k: pixels_sha(v) for k, v in sheets.items()}
    nfrozen = freeze_items(fam, out, {g: pixels_sha(item_image(sheets, cells, g, cell)) for g in groups}, log)
    if freeze_only:
        log("%s: freeze pre-check passed (%d uploaded item images unchanged), nothing written, %.0f s" % (fam, nfrozen, time.time() - t0))
        return nfrozen
    os.makedirs(out, exist_ok=True)  # the first write of this family: everything above only reads
    WRITTEN.append(fam)
    paths = {k: os.path.join(out, "wear_%s_%d.png" % (fam, k)) for k in sheets}
    if not base:  # a --merge run never writes a sheet: they lag until the next full-family run (sheetsLag)
        for k, p in paths.items():
            save_png(sheets[k], p)
        file_sha = {k: sha1_file(p) for k, p in paths.items()}

    # rows, budgets, glow
    man_rows, budget, glow = [], {}, {}
    set_tris = {}
    for r in rows:
        P = pieces[r[0]]
        lo, hi = bounds(seat_verts(P))
        comps_ = {}
        for c in P.comps:
            comps_.setdefault(c["name"], (c["role"], bool(c.get("glow")), c.get("anim"), bool(c.get("match_yield")), bool(c.get("spin"))))
        gs = glow_share(P)
        cap = GLOW_CAP[P.rarity]
        glow[P.key] = {"share": round(gs, 4), "cap": cap, "pass": gs <= cap + 1e-9}
        _sh, cx, cy = cells[P.group]
        info = INFO.get(P.group, {})
        row = {"key": P.key, "kind": P.kind, "group": P.group, "slot": P.slot, "part": P.part, "offset": [round(v, 4) + 0.0 for v in P.offset],
               "size": [round(float(v), 4) for v in hi - lo], "centre": [round(float(v), 4) + 0.0 for v in (hi + lo) / 2], "tris": P.tris,
               "target": P.target, "rarity": P.rarity, "hidesHair": P.hair, "voxel": P.voxel, "glowShare": round(gs, 4), "sheet": P.sheet,
               "cell": {"x": cx, "y": cy, "w": cell, "h": cell}, "digest": piece_digest(P), "pxPerStud": round(layouts[P.group]["pxPerStud"], 1),
               "name": info.get("name"), "pool": info.get("pool"), "direction": info.get("direction"), "cls": info.get("cls"),
               "skin": info.get("skin"), "kitOutfit": info.get("kitOutfit"), "classId": info.get("cls"), "source": source_of(P.group)[0],
               "components": [{"name": n, "role": ro, "glow": gl, "anim": an, "matchYield": my, "spin": sp} for n, (ro, gl, an, my, sp) in comps_.items()]}
        row["meshes"] = export_parts(P)[1]
        if getattr(P, "drape", None):
            row["drape"] = P.drape
            hp = hinged_parts(P)
            row["meshes"] = [n for _q, n, _p in hp]
            row["hinged"] = {"motion": "B: five rigid rows on Motor6D hinges (Aiden's pick, 2026-11-10)", "frame": "the cape frame: the seat at the cape joint (0, 1.125, 0.47) on the torso",
                             "collar": P.key, "rows": [{"row": d["row"] + 1, "mesh": "%s_Row%d" % (P.key, d["row"] + 1),
                                                        "glow": ("%s_Row%d_Glow" % (P.key, d["row"] + 1)) if ("%s_Row%d_Glow" % (P.key, d["row"] + 1)) in row["meshes"] else None,
                                                        "pivot": [round(float(c), 4) for c in Vector(d["pivot"]) - P.offset], "length": d["length"], "width": d["width"]}
                                                       for d in P.drape]}
        if getattr(P, "spin", None):
            row["spin"] = dict(P.spin, parts=[m for m in row["meshes"] if "_Spin" in m])
        man_rows.append(row)
        if P.kind == "Outfit":
            set_tris[P.group] = set_tris.get(P.group, 0) + P.tris
        else:
            budget[P.key] = {"tris": P.tris, "cap": KIND_TRIS[P.kind], "pass": P.tris <= KIND_TRIS[P.kind]}
    for g, t in set_tris.items():
        budget[g] = {"tris": t, "cap": KIND_TRIS["Outfit"], "pass": t <= KIND_TRIS["Outfit"]}
    tex = check_texels(pieces, card_faces)
    weld = check_weld(pieces)

    # FBX (glow faces split to <key>_Glow); a --merge run never writes the family FBX
    if not base:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        imgs = {k: bpy.data.images.load(p) for k, p in paths.items()}
        mats = {k: atlas_material("Wear%s%d" % (fam.title(), k), imgs[k], plastic=False) for k in imgs}
        objs = []
        for r in rows:
            P = pieces[r[0]]
            for Q, name, piv in export_meshes(P):
                ob = pivot_object(Q, mats[P.sheet], name, piv)
                bpy.context.scene.collection.objects.link(ob)
                objs.append(ob)
        fbx = os.path.join(out, "wear-%s.fbx" % fam)
        export_fbx(objs, fbx)
    items = export_items(fam, rows, pieces, sheets, cells, cell, out, log)
    boxes = {}
    for r in rows:
        boxes.update(mesh_boxes(pieces[r[0]]))

    if base:
        manifest = merge_manifest(base["m"], man_rows, cells, layouts, items, boxes, cell)
    else:
        manifest = {"version": 1, "family": fam, "cell": cell, "cells": {g: {"sheet": c[0], "x": c[1], "y": c[2], "w": cell, "h": cell} for g, c in cells.items()},
                    "sheets": {str(k): {"file": os.path.basename(paths[k]), "pixelSha1": pix[k], "fileSha1": file_sha[k]} for k in paths},
                    "frame": "Roblox axes in the frame of the part each piece rides on, origin at the seat (offset): +X the character's right, +Y up, -Z its front.",
                    "budget": KIND_TRIS, "glowCap": GLOW_CAP, "pieces": man_rows, "layouts": layouts, "items": items,
                    "itemsNote": "One image per item (w0-spec section 11): items/<group>.png (512 a hat or cape, 1024 an outfit set) and "
                                 "items/<group>.fbx with its UVs on that image; the packed sheets are working files."}
        manifest = with_wear_fields(manifest, boxes, {g: v["pixelSha1"] for g, v in items.items()})
    write_atomic(os.path.join(out, "wear-%s-manifest.json" % fam), manifest_bytes(manifest))

    CACHE[fam] = (pieces, paths)
    made = []
    if a["stills"]:
        made = stills(fam, rows, pieces, paths, inv, rig_parts, out, a, log)
    oc = outfit_checks(rows, pieces, inv, rig_parts, out, a, log) if fam == "outfits" and not a["no-outfit-checks"] else None
    checks = {"family": fam, "16_clean": c16, "budget": {"items": budget, "pass": all(v["pass"] for v in budget.values())},
              "glow": {"items": glow, "pass": all(v["pass"] for v in glow.values())},
              "texels": {"pieces": tex, "pass": all(v["pass"] for v in tex.values())},
              "weld": {"pieces": weld, "pass": all(v["pass"] for v in weld.values())}, "stills": made, "seconds": round(time.time() - t0, 1),
              "itemTexels": {"items": {g: v["pxPerStudMin"] for g, v in items.items()}, "floor": 75, "pass": all(v["pass"] for v in items.values())}}
    srcs = {g: source_of(g) for g in dict.fromkeys(r[2] for r in rows)}
    checks["sources"] = {"items": {g: {"kind": s["kind"], "only": s["only"], "crates": s["crates"], "classId": s["classId"],
                                       "faults": f, "pass": not f} for g, (s, f) in srcs.items()},
                         "pass": all(not f for _s, f in srcs.values())}
    for g, (_s, f) in srcs.items():
        if f:
            log("  sources %s: %s" % (g, " | ".join(f)))
    checks["summary"] = {k: ("PASS" if checks[k]["pass"] else "FAIL") for k in ("16_clean", "budget", "glow", "texels", "weld", "itemTexels", "sources")}
    if oc:
        checks["outfits"] = oc
        for k, v in oc["pass"].items():
            checks["summary"][k] = "PASS" if v else "FAIL"
    if base:
        checks = merge_checks(base["c"], checks, rows)
    write_atomic(os.path.join(out, "wear-%s-checks.json" % fam), json.dumps(
        checks, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else (sorted(o) if isinstance(o, set) else str(o))).encode("utf-8"))
    if base:
        log("%s: merged %s (%d pieces): items/<group>.png and .fbx, manifest and checks rows; sheets and the family FBX not "
            "written (sheetsLag %s); %d uploaded item images unchanged; summary %s, %.0f s" % (
                fam, groups, len(pieces), manifest.get("sheetsLag"), nfrozen, checks["summary"], time.time() - t0))
    else:
        log("%s: %d pieces, sheets %s, %d meshBoxes, %d uploaded item images unchanged, summary %s, %.0f s" % (
            fam, len(pieces), {k: pix[k][:12] for k in pix}, len(boxes), nfrozen, checks["summary"], time.time() - t0))
    return checks


def family_rows(fam, a):
    """The rows a run builds: the family's, cut to --only (a group or a key). A --merge run takes whole groups."""
    only = [s for s in a["only"].split(",") if s]
    keep = lambda r: a["with-retired"] or not is_retired(r[2])  # noqa: E731
    rows = [r for r in WEAR if r[1] in FAMILIES[fam] and (not only or r[2] in only or r[0] in only) and keep(r)]
    if a["merge"]:
        gs = {r[2] for r in rows}
        rows = [r for r in WEAR if r[1] in FAMILIES[fam] and r[2] in gs and keep(r)]
    return rows


def merge_base(fam, out, groups, cell, log):
    """The manifest and checks a --merge run replaces rows in (read only; exit 5 if they cannot take the merge)."""
    mp = os.path.join(out, "wear-%s-manifest.json" % fam)
    cp = os.path.join(out, "wear-%s-checks.json" % fam)

    def refuse(why):
        log("REFUSED (--merge): %s; nothing written" % why)
        raise SystemExit(5)
    if not (os.path.exists(mp) and os.path.exists(cp)):
        refuse("%s holds no manifest and checks file to merge into" % out)
    m = json.load(open(mp, encoding="utf-8"))
    c = json.load(open(cp, encoding="utf-8"))
    if "meshBoxes" not in m or any("pixelSha1" not in v for v in m["items"].values()):
        refuse("%s has no meshBoxes or pixelSha1 yet (run --boxes-only first)" % mp)
    miss = [g for g in groups if g not in m["cells"] or g not in m["items"] or g not in m["layouts"]]
    if miss:
        refuse("the %s manifest holds no cell for %s (a new group needs a full family run)" % (fam, miss))
    odd = [g for g in groups if (m["cells"][g]["w"], m["cells"][g]["h"]) != (cell, cell)]
    if odd:
        refuse("%s: cell size is not %d" % (odd, cell))
    return {"m": m, "c": c}


def merge_manifest(m, man_rows, cells, layouts, items, boxes, cell):
    """m with the merged groups' rows replaced in place (pieces, cells, items, layouts, meshBoxes); every other row, the sheets
    and their hashes kept as they are; sheetsLag gains the merged groups."""
    by_g = {}
    for r in man_rows:
        by_g.setdefault(r["group"], []).append(r)
    pieces, done = [], set()
    for r in m["pieces"]:
        g = r["group"]
        if g not in by_g:
            pieces.append(r)
        elif g not in done:
            pieces.extend(by_g[g])
            done.add(g)
    out = dict(m)
    out["pieces"] = pieces
    out["cells"] = {g: ({"sheet": cells[g][0], "x": cells[g][1], "y": cells[g][2], "w": cell, "h": cell} if g in by_g else v)
                    for g, v in m["cells"].items()}
    out["layouts"] = {g: (layouts[g] if g in by_g else v) for g, v in m["layouts"].items()}
    out["items"] = {g: (items[g] if g in by_g else v) for g, v in m["items"].items()}
    out["budget"], out["glowCap"] = KIND_TRIS, GLOW_CAP
    nb = {}
    for r in pieces:
        for n in r["meshes"]:
            nb[n] = boxes[n] if r["group"] in by_g else m["meshBoxes"][n]
    lag = set(m.get("sheetsLag") or []) | set(by_g)
    return with_wear_fields(out, nb, {g: v["pixelSha1"] for g, v in out["items"].items()}, lag)


def merge_checks(c, new, rows):
    """The checks file with the merged groups' rows replaced in place, every pass and the summary recomputed; the stills
    list and seconds are the last full run's."""
    gs = {r[2] for r in rows}
    mine = gs | {r[0] for r in rows}
    out = dict(c)
    for sec, sub in (("16_clean", "pieces"), ("budget", "items"), ("glow", "items"), ("texels", "pieces"), ("weld", "pieces"),
                     ("itemTexels", "items"), ("sources", "items")):
        old, nw = c[sec][sub], new[sec][sub]
        merged = {}
        for k, v in old.items():
            if k in nw:
                merged[k] = nw[k]
            elif k not in mine:
                merged[k] = v
        for k, v in nw.items():
            merged.setdefault(k, v)
        out[sec] = dict(c[sec])
        out[sec][sub] = merged
        if sec == "itemTexels":
            out[sec]["pass"] = all(min(v.values()) >= out[sec]["floor"] for v in merged.values())
        else:
            out[sec]["pass"] = all(v["pass"] for v in merged.values())
    summ = {k: ("PASS" if out[k]["pass"] else "FAIL") for k in ("16_clean", "budget", "glow", "texels", "weld", "itemTexels", "sources")}
    if "outfits" in c or "outfits" in new:
        oc_old = (c.get("outfits") or {}).get("classes", {})
        oc_new = (new.get("outfits") or {}).get("classes", {})
        classes = {g: oc_new.get(g, v) for g, v in oc_old.items()}
        for g, v in oc_new.items():
            classes.setdefault(g, v)
        keys = list(((c.get("outfits") or new.get("outfits"))["pass"]).keys())
        out["outfits"] = {"classes": classes, "pass": {k: all(r[k]["pass"] for r in classes.values()) for k in keys}}
        for k, v in out["outfits"]["pass"].items():
            summ[k] = "PASS" if v else "FAIL"
    out["summary"] = summ
    return out


# ─── Class outfit checks: coverage, gearclear, poseclip, team colours, match rig ─

OUTFIT_CLIPS = ("Idle", "Walk", "Run", "Sprint", "Jump_New")  # the game plays Jump_New and Sprint (Config.luau voxel clips)
COVER_TOL = 6  # body pixels a render may show at silhouette edges (a 300 x 420 render, about 58 px a stud)
CLIP_TOL = 0.02  # poseclip: how much deeper than the bare skin under it a garment may reach into another part or piece
CORNER_ZONE = 0.012  # gearclear's in-front test leaves the chamfered corners of a part's vertical edges to the coverage renders
FACE_DOT = 0.9  # gearclear tests a gear face whose normal lies within 26 degrees of the garment's (its outer face, not a bevel)
GEAR_MARGIN = 0.002  # gearclear: a garment under a gear piece stays this far below the gear's outer surface (a 24-bit
#                       depth buffer resolves about 0.0003 studs at 20 studs, so two faces 0.002 apart do not fight)
VIS_DEPTH = 0.06  # poseclip: a garment point buried deeper than this inside another part is hidden there (no garment is thicker)
HIP_HANG = 0.25  # nothing riding the torso hangs more than this below the hip line
ARMOR_TIER_TRIS = 3200  # Slice 8c's cap per armor tier (no tier is modelled yet: each counts at its cap)
MATCH_RIG_CAP = 10500
ARMOR_TIERS = {"Chain": ("LegL", "LegR"), "Iron": ("LegL", "LegR", "Torso"), "Diamond": ("LegL", "LegR", "Torso")}  # outfit pieces hidden
ID_COLOURS = {"Outfit": (0.0, 0.0, 0.0), "Gear": (0.5, 0.5, 0.5), "Head": (1.0, 1.0, 0.0), "Hand": (0.0, 1.0, 1.0), "Hem": (1.0, 0.5, 0.0),
              "Torso": (1.0, 0.0, 0.0), "Arm": (1.0, 0.0, 1.0), "Leg": (0.0, 0.0, 1.0)}
ALLOWED = ("Head", "Hand", "Hem")


def cover_views():
    v = [("yaw%03d" % y, y, 8.0) for y in range(0, 360, 45)]
    return v + [("top", 30.0, 82.0), ("low-front", 20.0, -40.0), ("low-back", 200.0, -40.0)]


def fresh_pose(poser, clip, frame):
    """A clip's pose at a frame with every bone first put back to rest: a clip that does not key a bone leaves it where the
    clip before left it (Poser caches by clip and frame, so its first answer could carry another clip's legs)."""
    poser.set_action(None)
    for pb in poser.arm.pose.bones:
        pb.matrix_basis = Matrix.Identity(4)
    poser.set_action(clip)
    bpy.context.scene.frame_set(int(frame))
    return poser._read()


def key_frame(poser, clip):
    """The frame of a clip with the widest limb swing (the arms raised highest in a jump)."""
    best, bf = -1.0, 0
    for f in range(0, poser.length(clip) + 1):
        P_ = fresh_pose(poser, clip, f)
        Ti = np.linalg.inv(P_["Torso"][:3, :3])
        tot = 0.0
        for part in ("Left Arm", "Right Arm", "Left Leg", "Right Leg"):
            R = Ti @ P_[part][:3, :3]
            tot += math.degrees(math.acos(max(-1.0, min(1.0, R[1, 1]))))
        if tot > best:
            best, bf = tot, f
    return bf


COARSE = [False]


def clip_frames(poser, clip):
    n = poser.length(clip)
    if COARSE[0]:
        return list(range(0, n + 1, 10 if clip == "Idle" else 2))
    return list(range(0, n + 1, 4 if clip == "Idle" else 1))


def box_mesh(name, lo, hi):
    me = bpy.data.meshes.new(name)
    vs = [rb_to_bl((x, y, z)) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
    me.from_pydata(vs, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
    me.update()
    return bpy.data.objects.new(name, me)


def body_zones(cls):
    """The id boxes of the bare body (part frame): head, torso, upper arms, hands (the arm's bottom 0.35), legs, and a
    class's named bare hems."""
    out = []
    for part in ("Head", "Torso", "Left Leg", "Right Leg"):
        h = HALVES[part]
        out.append((part, {"Head": "Head", "Torso": "Torso"}.get(part, "Leg"), (-h[0], -h[1], -h[2]), (h[0], h[1], h[2])))
    for arm in ("Left Arm", "Right Arm"):
        hems = [(y0, y1) for p_, y0, y1, _w in OUTFIT_HEMS.get(cls, []) if p_ == arm]
        cuts = sorted({HAND_Y, 1.125} | {y for hm in hems for y in hm})
        out.append((arm, "Hand", (-0.375, -1.125, -0.375), (0.375, HAND_Y, 0.375)))
        for a_, b_ in zip(cuts, cuts[1:]):
            zone = "Hem" if any(abs(a_ - y0) < 1e-9 and abs(b_ - y1) < 1e-9 for y0, y1 in hems) else "Arm"
            out.append((arm, zone, (-0.375, a_, -0.375), (0.375, b_, 0.375)))
    return out


def gear_rows(cls):
    man = json.load(open(GEAR_MANIFEST, encoding="utf-8"))
    return [r for r in man["pieces"] if r["class"] == cls]


def gear_meshes_part(cls):
    """Each class gear piece's triangles in its part's frame (Roblox axes), read from gear.blend (read only)."""
    out = []
    for ob, r in load_class_gear(bpy.context.scene, cls):
        off = np.array(r["offset"], dtype=float)
        V = np.array([(v.co.x, v.co.z, -v.co.y) for v in ob.data.vertices]) + off
        F = [list(p.vertices) for p in ob.data.polygons]
        out.append((r, V, F))
    return out


def outfit_samples(P, step=0.05):
    """A garment's visible surface samples (part frame), the outward normal of the face of its part each lies over, its
    height over the skin and the skin point under it."""
    S = tri_samples(P, step)
    h = np.array(HALVES[P.part])
    ex = np.abs(S) - h[None, :]
    keep = ex.max(axis=1) > 0.001
    S, ex = S[keep], ex[keep]
    ax = ex.argmax(axis=1)
    N = np.zeros_like(S)
    N[np.arange(len(S)), ax] = np.sign(S[np.arange(len(S)), ax])
    Q = np.clip(S, -h, h)
    return S, N, ex.max(axis=1), Q


def gearclear_class(cls, pieces_c, gear, poser, log):
    from mathutils.bvhtree import BVHTree
    same = {"inFront": 0, "pokes": 0, "under": 0, "minMargin": None, "worst": []}
    cross = {"sinks": 0, "pokes": 0, "worstSink": 0.0, "worst": [], "frames": 0}
    samp = {P.key: outfit_samples(P) for P in pieces_c}
    # same part: the garment and the gear ride one frame, so one test at rest holds in every pose
    for P in pieces_c:
        S, N, D, Q = samp[P.key]
        for r, V, F in gear:
            if r["part"] != P.part:
                continue
            tree = BVHTree.FromPolygons([tuple(v) for v in V], F, all_triangles=False, epsilon=0.0)
            lo, hi = V.min(axis=0) - 0.08, V.max(axis=0) + 0.08
            near = np.where(np.all((S >= lo) & (S <= hi), axis=1))[0]
            for i in near:
                p, n = Vector(tuple(S[i])), Vector(tuple(N[i]))
                hit = tree.ray_cast(p, -n, float(D[i]) + 0.004)
                if N[i][1] < -0.5:
                    hit = (None,)  # a garment's underside (a ring's lower edge at the hip): gear never covers it from below
                ax_ = int(np.argmax(np.abs(N[i])))
                others = [k for k in (0, 2) if k != ax_]
                if any(abs(S[i][k]) > HALVES[P.part][k] - CORNER_ZONE for k in others):
                    hit = (None,)  # the chamfered corner of a part's vertical edge: gear and garment both cut it, a face ray is no test there
                if hit[0] is not None and hit[1].dot(n) > FACE_DOT:
                    same["inFront"] += 1
                    if sum(1 for w in same["worst"] if "front" in w["fault"]) < 6:
                        same["worst"].append({"piece": P.key, "gear": r["key"], "at": [round(float(c), 3) for c in S[i]], "fault": "in front of the gear"})
                    continue
                up = tree.ray_cast(p + n * 1e-5, n, 0.8)
                if up[0] is not None and up[1].dot(n) > FACE_DOT:
                    same["under"] += 1
                    m = float(up[3])
                    same["minMargin"] = m if same["minMargin"] is None else min(same["minMargin"], m)
                    if m < GEAR_MARGIN:
                        same["pokes"] += 1
                        if sum(1 for w in same["worst"] if "under" in w["fault"]) < 6:
                            same["worst"].append({"piece": P.key, "gear": r["key"], "at": [round(float(c), 3) for c in S[i]],
                                                  "fault": "%.4f under the gear's surface" % m})
    # other parts: the gear moves against the garment; at every sampled frame of the clips
    for clip in OUTFIT_CLIPS:
        for f in clip_frames(poser, clip):
            pose = fresh_pose(poser, clip, f)
            cross["frames"] += 1
            for r, V, F in gear:
                Vw = apply4(pose[r["part"]], V)
                tree = None
                lo, hi = Vw.min(axis=0) - 0.06, Vw.max(axis=0) + 0.06
                for P in pieces_c:
                    if P.part == r["part"]:
                        continue
                    S, N, D, Q = samp[P.key]
                    M = pose[P.part]
                    Sw = apply4(M, S)
                    near = np.where(np.all((Sw >= lo) & (Sw <= hi), axis=1))[0]
                    if not len(near):
                        continue
                    if tree is None:
                        tree = BVHTree.FromPolygons([tuple(v) for v in Vw], F, all_triangles=False, epsilon=0.0)
                    Nw = N @ M[:3, :3].T
                    Qw = apply4(M, Q)
                    for i in near:
                        p, n = Vector(tuple(Sw[i])), Vector(tuple(Nw[i]))
                        hit = tree.ray_cast(p, -n, float(D[i]) + 0.004)
                        if hit[0] is not None and hit[1].dot(n) > FACE_DOT:
                            sink = float(D[i]) - float(hit[3])
                            cross["worstSink"] = max(cross["worstSink"], sink)
                            if sink > CLIP_TOL:
                                cross["sinks"] += 1
                                if len(cross["worst"]) < 12:
                                    cross["worst"].append({"piece": P.key, "gear": r["key"], "at": "%s@%d" % (clip, f), "sink": round(sink, 4)})
                            continue
                        up = tree.ray_cast(p + n * 1e-5, n, 0.8)
                        if up[0] is not None and up[1].dot(n) > FACE_DOT and float(up[3]) < GEAR_MARGIN:
                            cross["pokes"] += 1  # reported only: the gear already meets the bare part here (its own sweep's allowance)
    ok = same["inFront"] == 0 and same["pokes"] == 0 and cross["sinks"] == 0
    log("  gearclear %s: same part %d in front, %d pokes (%d samples under gear, min margin %s); other parts %d sinks, %d pokes over %d frames: %s" % (
        cls, same["inFront"], same["pokes"], same["under"], "%.4f" % same["minMargin"] if same["minMargin"] is not None else "-", cross["sinks"],
        cross["pokes"], cross["frames"], "PASS" if ok else "FAIL"))
    for w_ in (same["worst"][:4] + cross["worst"][:3]) if not ok else []:
        log("     ", w_)
    return {"samePart": same, "otherParts": cross, "margin": GEAR_MARGIN, "pass": ok,
            "method": "Rays along each garment sample's outward normal: toward the skin, meeting a gear's outer face (within 26 degrees of "
                      "the garment's) means the garment lies in front of the gear (fault; a garment's underside, facing down, and the 0.012 "
                      "chamfered corners of a part's vertical edges are not tested this way: gear never covers an underside, and at a corner both "
                      "are cut at 45 degrees); outward, leaving a gear's outer face within %.3f means the garment sits inside the gear "
                      "at its surface (fault). Same-part pairs once (they share a frame); other-part pairs at every sampled frame of "
                      "%s, a fault there only where the gear sinks more than %.2f into the garment layer (the gear's own sweep already "
                      "allows it to meet the bare part; points within %.3f of such a gear's surface are counted, not failed)." % (
                          GEAR_MARGIN, ", ".join(OUTFIT_CLIPS), CLIP_TOL, GEAR_MARGIN)}


def poseclip_class(cls, pieces_c, poser, log):
    halves = {p: np.array(h) for p, h in HALVES.items()}
    samp = {}
    for P in pieces_c:
        S, _N, _D, Q = outfit_samples(P, 0.06)
        samp[P.key] = (S, Q)
    body = {p: box_samples(tuple(h), 0.08) for p, h in halves.items()}
    worst = {"excess": -1.0}
    body_in = {"excess": -1.0}
    frames = 0
    hang = min(float(min(p.y for p in seat_verts(P))) for P in pieces_c if P.part == "Torso") + 1.125
    for clip in OUTFIT_CLIPS:
        for f in clip_frames(poser, clip):
            pose = fresh_pose(poser, clip, f)
            frames += 1
            sol = {P.key: solids_world(P, pose[P.part]) for P in pieces_c}
            for A in pieces_c:
                S, Q = samp[A.key]
                Sw, Qw = apply4(pose[A.part], S), apply4(pose[A.part], Q)
                for b in halves:
                    if b == A.part:
                        continue
                    exs = []
                    dp = box_depth(Sw, pose[b], halves[b])
                    if dp.max() > 0:
                        exs.append(("body " + b, np.where(dp <= VIS_DEPTH, dp - box_depth(Qw, pose[b], halves[b]), -1.0)))
                    for B in pieces_c:
                        if B.part != b:
                            continue
                        d1 = solids_depth(Sw, sol[B.key])
                        if d1.max() > 0:
                            exs.append((B.key, np.where(dp <= VIS_DEPTH, d1 - solids_depth(Qw, sol[B.key]), -1.0)))
                    bw = apply4(pose[b], body[b])
                    d2 = solids_depth(bw, sol[A.key])
                    if d2.max() > 0:
                        rev = float((d2 - box_depth(bw, pose[A.part], halves[A.part])).max())
                        if rev > body_in["excess"]:
                            body_in = {"excess": round(rev, 4), "piece": A.key, "part": b, "at": "%s@%d" % (clip, f)}
                    for what, ex in exs:
                        m = float(ex.max())
                        if m > worst["excess"]:
                            i = int(ex.argmax())
                            where = S[i]
                            worst = {"excess": round(m, 4), "piece": A.key, "against": what, "at": "%s@%d" % (clip, f),
                                     "where": [round(float(c), 3) for c in where]}
    ok = worst["excess"] <= CLIP_TOL and hang >= -HIP_HANG - 1e-6
    log("  poseclip %s: %d frames, worst %.4f (%s against %s at %s, at %s), torso hang %.3f below the hip: %s; bare body into a garment %s" % (
        cls, frames, worst["excess"], worst.get("piece"), worst.get("against"), worst.get("at"), worst.get("where"), -hang, "PASS" if ok else "FAIL", body_in))
    return {"frames": frames, "worst": worst, "tolerance": CLIP_TOL, "torsoHangBelowHip": round(-hang, 4), "hangCap": HIP_HANG, "pass": ok,
            "bareBodyIntoGarment": dict(body_in, note="the bare parts' own clip reaching into a garment (a sprinting thigh through a belt): reported, not judged"),
            "method": "Every sampled frame of %s: each garment's visible samples against every other body part (its box) and every "
                      "garment on it (their solids), measured as how much deeper the sample reaches than the bare skin point under "
                      "it (a point buried more than %.2f inside the other part is hidden there and not counted). PASS at %.2f or less, and "
                      "nothing on the torso more than %.2f below the hip line. The bare parts reaching into a garment (where the body "
                      "itself clips) is reported as bareBodyIntoGarment, not judged." % (", ".join(OUTFIT_CLIPS), VIS_DEPTH, CLIP_TOL, HIP_HANG)}


def coverage_class(cls, pieces_c, poser, gear_objs, sdir, log, w=300, h=420):
    scene = bpy.context.scene
    zones = []
    for part, zone, lo, hi in body_zones(cls):
        ob = box_mesh("Id_%s_%s_%.2f" % (part, zone, lo[1]), lo, hi)
        scene.collection.objects.link(ob)
        ob.color = (*ID_COLOURS[zone], 1.0)
        zones.append((ob, part))
    outs = []
    for P in pieces_c:
        ob = to_object(P, bpy.data.materials.get("IdFlat") or bpy.data.materials.new("IdFlat"), name="Id_" + P.key)
        scene.collection.objects.link(ob)
        ob.color = (*ID_COLOURS["Outfit"], 1.0)
        outs.append((ob, P))
    for ob, _r in gear_objs:
        ob.color = (*ID_COLOURS["Gear"], 1.0)
    sc = scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sh = sc.display.shading
    sh.light, sh.color_type = "FLAT", "OBJECT"
    for k in ("show_shadows", "show_cavity", "show_object_outline", "show_specular_highlight", "show_xray"):
        if hasattr(sh, k):
            setattr(sh, k, False)
    sc.display.render_aa = "OFF"
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.film_transparent = True
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = w, h, 100
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    cam = bpy.data.objects.get("IdCam") or bpy.data.objects.new("IdCam", bpy.data.cameras.new("IdCam"))
    if cam.name not in sc.collection.objects:
        sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.type, cam.data.ortho_scale = "ORTHO", 7.4
    cam.data.clip_start, cam.data.clip_end = 0.1, 100
    names = list(ID_COLOURS)

    def enc(c):
        return np.array([0.0 if v <= 0 else (1.0 if v >= 1 else 1.055 * v ** (1 / 2.4) - 0.055) for v in c])
    pal = np.stack([enc(ID_COLOURS[n]) for n in names])
    tmp = os.path.join(sdir, "_id.png")
    res = {"withGear": {}, "alone": {}}
    worst = {"withGear": (0, None), "alone": (0, None)}
    totals = {"withGear": 0, "alone": 0}
    for clip in OUTFIT_CLIPS:
        f = key_frame(poser, clip)
        pose = fresh_pose(poser, clip, f)
        for ob, part in zones:
            poser.place(ob, part, CF(), pose)
        for ob, P in outs:
            poser.place(ob, P.part, CF(p=tuple(P.offset)), pose)
        for ob, r in gear_objs:
            poser.place(ob, r["part"], CF(p=tuple(r["offset"])), pose)
        tgt = Vector(tuple(apply4(pose["Torso"], np.zeros((1, 3)))[0])) + Vector((0.0, -0.4, 0.0))
        for mode in ("withGear", "alone"):
            for ob, _r in gear_objs:
                ob.hide_render = mode == "alone"
            for vname, yaw, el in cover_views():
                a, e = math.radians(yaw), math.radians(el)
                d = Vector((math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e)))
                p = tgt + d * 20.0
                cam.location = Vector(rb_to_bl(tuple(p)))
                cam.rotation_euler = (Vector(rb_to_bl(tuple(tgt))) - cam.location).to_track_quat("-Z", "Y").to_euler()
                sc.render.filepath = tmp
                bpy.ops.render.render(write_still=True)
                img = load_png(tmp)
                rgb, al = img[..., :3], img[..., 3]
                fg = al > 0.5
                px = rgb[fg]
                lab = np.argmin(((px[:, None, :] - pal[None, :, :]) ** 2).sum(axis=2), axis=1)
                counts = {n: int((lab == i).sum()) for i, n in enumerate(names)}
                bad = sum(counts[n] for n in ("Torso", "Arm", "Leg"))
                key = "%s@%d %s" % (clip, f, vname)
                res[mode][key] = {"bad": bad, "torso": counts["Torso"], "arm": counts["Arm"], "leg": counts["Leg"], "allowed": sum(counts[n] for n in ALLOWED)}
                totals[mode] += bad
                if bad > worst[mode][0]:
                    worst[mode] = (bad, key)
                if bad > COVER_TOL:
                    import shutil
                    shutil.copyfile(tmp, os.path.join(sdir, "coverage-%s-%s-%s-%s.png" % (cls, mode, clip, vname)))
    for ob, _p in zones + [(o, None) for o, _ in outs]:
        bpy.data.objects.remove(ob, do_unlink=True)
    renders = len(res["withGear"]) + len(res["alone"])
    ok = all(v["bad"] <= COVER_TOL for m in res.values() for v in m.values())
    log("  coverage %s: %d renders (%d views x %d poses, with gear and alone), body pixels outside the allowed zones: worst %d (%s) "
        "with gear, %d (%s) alone, tolerance %d a render: %s" % (cls, renders, len(cover_views()), len(OUTFIT_CLIPS), worst["withGear"][0],
                                                                 worst["withGear"][1], worst["alone"][0], worst["alone"][1], COVER_TOL, "PASS" if ok else "FAIL"))
    return {"renders": renders, "views": [v[0] for v in cover_views()], "poses": {c: key_frame(poser, c) for c in OUTFIT_CLIPS},
            "tolerancePx": COVER_TOL, "worst": {k: {"px": v[0], "at": v[1]} for k, v in worst.items()}, "totals": totals,
            "allowedZones": ["head", "hands (the arm's bottom 0.35)"] + ["%s %.2f..%.2f: %s" % h for h in OUTFIT_HEMS.get(cls, [])],
            "renderPx": [w, h], "perRender": res, "pass": ok}


def team_clash(pieces_c):
    """The garment's dominant colour (the base of the material with the largest visible area) against the team colours."""
    area = {}
    for P in pieces_c:
        for fi, f in enumerate(P.f):
            if fi in P.hidden:
                continue
            area[P.fmat[fi]] = area.get(P.fmat[fi], 0.0) + poly_area(P.fpoly[fi])
    g = pieces_c[0].group
    tot = sum(area.values()) or 1.0
    top = sorted(area.items(), key=lambda kv: -kv[1])[:3]
    rows = []
    for m_, a_ in top:
        base = MATS[g][m_]["base"]
        de = {t: round(float(de2000(srgb_lab(base), srgb_lab(hx(c)))), 1) for t, c in TEAM_COLOURS.items()}
        near = min(de, key=de.get)
        rows.append({"material": m_, "hex": MATS[g][m_]["hex"], "share": round(a_ / tot, 3), "nearestTeam": near, "deltaE": de[near]})
    return {"dominant": rows[0], "next": rows[1:], "clash": rows[0]["deltaE"] < 15.0}


def match_rig(cls, pieces_c, out_root):
    """Class gear (a worn hat replaces its head piece) + the outfit pieces armor leaves showing + the heaviest hat + the
    heaviest cape + the worst armor tier (each tier at its cap until 8c models them)."""
    gr = gear_rows(cls)
    gear_all = sum(r["tris"] for r in gr)
    head = sum(r["tris"] for r in gr if r["slot"] == "Head")
    hats, capes = {}, {}
    for fam, d in (("hats", hats), ("capes", capes)):
        mp = os.path.join(out_root, fam, "wear-%s-manifest.json" % fam)
        if os.path.exists(mp):
            for r in json.load(open(mp, encoding="utf-8"))["pieces"]:
                d[r["key"]] = r["tris"]
    hat_k = max(hats, key=hats.get) if hats else None
    cape_k = max(capes, key=capes.get) if capes else None
    hat_t, cape_t = hats.get(hat_k, KIND_TRIS["Hat"]), capes.get(cape_k, KIND_TRIS["Cape"])
    by_slot = {P.slot: P.tris for P in pieces_c}
    outfit_t = sum(by_slot.values())
    tiers = {"none": outfit_t}
    for t, hidden in ARMOR_TIERS.items():
        tiers[t] = outfit_t - sum(by_slot.get(s, 0) for s in hidden) + ARMOR_TIER_TRIS
    worst = max(tiers, key=tiers.get)
    total = gear_all - head + hat_t + cape_t + tiers[worst]
    return {"gear": gear_all, "gearHeadReplaced": head, "outfit": outfit_t, "heaviestHat": [hat_k, hat_t], "heaviestCape": [cape_k, cape_t],
            "armorTier": ARMOR_TIER_TRIS, "worstTier": worst, "byTier": {t: gear_all - head + hat_t + cape_t + v for t, v in tiers.items()},
            "total": total, "cap": MATCH_RIG_CAP, "pass": total <= MATCH_RIG_CAP}


def outfit_checks(rows, pieces, inv, rig_parts, out, a, log):
    """coverage, gearclear and poseclip for every class outfit (W1 rows), plus team colours and the match rig."""
    groups = [g for g in dict.fromkeys(r[2] for r in rows) if INFO.get(g, {}).get("cls")]
    if not groups:
        return None
    COARSE[0] = bool(a.get("coarse"))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    atlas_mod = import_module("make_atlas_for_wear_checks", MAKE_ATLAS)
    poser = Poser(atlas_mod, scene, rig_parts)
    GEAR_OBJS.clear()
    cdir = os.path.join(out, "coverage")
    os.makedirs(cdir, exist_ok=True)
    # a --merge run clears only its own classes' renders: the other classes' stay with their checks rows
    mine = tuple("coverage-%s-" % INFO[g]["cls"] for g in groups) if a.get("merge") else ("coverage-",)
    for fn_ in os.listdir(cdir):
        if fn_.startswith(mine):
            os.remove(os.path.join(cdir, fn_))
    res = {}
    for g in groups:
        cls = INFO[g]["cls"]
        pcs = [P for P in pieces.values() if P.group == g]
        gear_objs = load_class_gear(scene, cls)
        gm = gear_meshes_part(cls)
        row = {"class": cls, "group": g}
        row["poseclip"] = poseclip_class(cls, pcs, poser, log)
        row["gearclear"] = gearclear_class(cls, pcs, gm, poser, log)
        row["coverage"] = coverage_class(cls, pcs, poser, gear_objs, cdir, log)
        row["team"] = team_clash(pcs)
        row["matchRig"] = match_rig(cls, pcs, a["out"])
        for ob, _r in gear_objs:
            ob.hide_render = True
        log("  %s: team colours nearest %s dE %.1f (%s), match rig %d / %d (worst tier %s)" % (
            cls, row["team"]["dominant"]["nearestTeam"], row["team"]["dominant"]["deltaE"], row["team"]["dominant"]["hex"],
            row["matchRig"]["total"], MATCH_RIG_CAP, row["matchRig"]["worstTier"]))
        res[g] = row
    summ = {k: all(r[k]["pass"] for r in res.values()) for k in ("coverage", "gearclear", "poseclip", "matchRig")}
    return {"classes": res, "pass": summ}


# ─── Stills ──────────────────────────────────────────────────────────────────


def glow_material(name, image, strength=1.05):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[1].default_value = strength
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], em.inputs[0])
    nt.links.new(em.outputs[0], out.inputs[0])
    return m


class Dresser:
    """Still objects for wear pieces: each piece (or a bent copy) split by glow (an emission material, as Neon reads) and by
    match_yield, so a view can hide what a class match hides."""

    def __init__(self, scene, poser, mats):
        self.scene, self.poser, self.mats = scene, poser, mats  # mats: sheet path -> (base, glow)
        self.objs = []
        self.cache = {}

    def build(self, P, path, Q=None, tag=None):
        key = (P.key, tag)
        if key in self.cache and Q is None:
            return self.cache[key]
        src = Q or P
        groups = {}
        for fi in range(len(P.f)):
            row = P.comps[P.fcomp[fi]]
            groups.setdefault((bool(row.get("glow")), bool(row.get("match_yield"))), []).append(fi)
        out = []
        base, gm = self.mats[path]
        for (gl, yl), fis in sorted(groups.items()):
            S = sub_piece(src, fis, "%s_%s_%d%d" % (P.key, tag or "rest", gl, yl))
            ob = to_object(S, gm if gl else base, weld=True, name=S.key)
            self.scene.collection.objects.link(ob)
            ob.hide_render = True
            self.objs.append(ob)
            out.append((ob, gl, yl))
        if Q is None:
            self.cache[key] = out
        return out

    def hide(self):
        for ob in self.objs:
            ob.hide_render = True

    def show(self, P, path, pose, Q=None, tag=None, no_yield=False):
        for ob, _gl, yl in self.build(P, path, Q, tag):
            if no_yield and yl:
                continue
            self.poser.place(ob, P.part, CF(p=tuple(P.offset)), pose)
            ob.hide_render = False


GEAR_OBJS = {}


def load_class_gear(scene, cls):
    if cls in GEAR_OBJS:
        return GEAR_OBJS[cls]
    man = json.load(open(GEAR_MANIFEST, encoding="utf-8"))
    rows = [r for r in man["pieces"] if r["class"] == cls]
    with bpy.data.libraries.load(GEAR_BLEND, link=False) as (src, dst):
        dst.objects = [r["key"] for r in rows if r["key"] in src.objects]
    out = []
    for ob in dst.objects:
        r = next(r for r in rows if r["key"] == ob.name)
        scene.collection.objects.link(ob)
        ob.hide_render = True
        out.append((ob, r))
    GEAR_OBJS[cls] = out
    return out


def stills(fam, rows, pieces, paths, inv, rig_parts, out, a, log):
    """On a class body: hats a front and a back head close-up and the card camera; capes back, side and the sway frames both
    ways; outfits front and back; the voxel original; with --family all the hub and match views."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    GEAR_OBJS.clear()
    scene = bpy.context.scene
    atlas_mod = import_module("make_atlas_for_wear", MAKE_ATLAS)
    vox_mod = atlas_mod.vox
    vox_models, _k, _kit = vox_mod.build_models()
    poser = Poser(atlas_mod, scene, rig_parts)
    imgs = {k: bpy.data.images.load(p) for k, p in paths.items()}
    stage = Stage(scene, poser, pieces, imgs, vox_mod, vox_models, inv, atlas_mod)
    mat_ = vox_mod.render_material(os.path.join(vox_mod.OUT, "voxel_palette.png"))
    pal = vox_mod.Palette(vox_models)
    for r in rows:
        if r[10] and r[10] not in stage.vox and r[10] in vox_models:
            ob = vox_mod.build_mesh(vox_models[r[10]], pal, mat_, scene)
            ob.color = (1, 1, 1, 1)
            ob.hide_render = True
            stage.vox[r[10]] = ob
    allpaths = {}
    for f_, (ps_, pa_) in list(CACHE.items()):
        for P in ps_.values():
            allpaths[P.key] = pa_[P.sheet]
    mats = {}
    for p in set(allpaths.values()):
        im = bpy.data.images.load(p, check_existing=True)
        mats[p] = (atlas_material("WearStill_" + os.path.basename(p), im), glow_material("WearGlow_" + os.path.basename(p), im))
    dz = Dresser(scene, poser, mats)
    w = h = 320 if a["draft"] else 640
    stage.settings(w, h, samples=8 if a["draft"] else 32, bg=WARM_BG)
    sdir = os.path.join(out, "stills")
    os.makedirs(sdir, exist_ok=True)
    body = a["body"]
    panels, labels, made = [], [], []

    def cam(view):
        if view == "card":
            stage.card_camera()
        elif view == "back":
            stage.aim((4.6, 5.2, 9.6), (0.0, 3.3, 0.0), fov_deg=30)
        elif view == "front":
            stage.aim((-3.2, 4.4, -9.4), (0.0, 3.2, 0.0), fov_deg=30)
        elif view == "side":
            stage.aim((10.5, 4.4, 0.6), (0.0, 3.0, 0.0), fov_deg=32)
        elif view == "head":
            stage.aim((3.0, 6.75, -5.8), (0.0, 5.80, 0.0), fov_deg=30)
        elif view == "headback":
            stage.aim((-3.0, 6.75, 5.8), (0.0, 5.80, 0.0), fov_deg=30)
        elif view == "run34":
            stage.aim((-7.6, 4.1, -6.4), (0.0, 3.0, -0.2), fov_deg=30)
        elif view == "front0":
            stage.aim((0.0, 4.2, -10.0), (0.0, 3.1, 0.0), fov_deg=30)
        elif view == "back0":
            stage.aim((0.0, 4.4, 10.0), (0.0, 3.2, 0.0), fov_deg=30)

    def shot(name, label_, sheet_it=True):
        p = os.path.join(sdir, name + ".png")
        img = stage.render(p)
        if sheet_it:
            panels.append(img)
            labels.append(label_)
        made.append(os.path.relpath(p, GAME).replace("\\", "/"))

    def wear(keys, pose, objs=None, tag=None, no_yield=False):
        for key in keys:
            P = pieces[key]
            dz.show(P, allpaths[key], pose, Q=(objs or {}).get(key), tag=tag, no_yield=no_yield)

    def dress(**kw):
        dz.hide()
        return stage.dress(body, gear=False, **kw)

    vox_done = set()
    for g in dict.fromkeys(r[2] for r in rows):
        keys = [r[0] for r in rows if r[2] == g]
        kind = pieces[keys[0]].kind
        voxel = pieces[keys[0]].voxel
        if kind == "Outfit" and INFO.get(g, {}).get("cls"):
            made += class_outfit_stills(stage, poser, dz, pieces, allpaths, cam, shot, keys, INFO[g]["cls"], g)
            continue
        views = {"Hat": ["head", "headback", "card"], "Cape": ["back", "side"], "Outfit": ["card", "back"]}[kind]
        for view in views:
            pose = dress()
            wear(keys, pose)
            cam(view)
            shot("%s-%s" % (g, view), "%s %s" % (g, view))
        if kind == "Cape" and (g in SWAY_STILLS or INFO.get(g, {}).get("retired") is None):
            for mode, fn in ((("bend", bend), ("hinge", hinge)) if g not in SWAY_STILLS else (("hinge", hinge),)):
                for amp in SWAY:
                    pose = dress()
                    objs = {k: fn(pieces[k], amp) for k in keys}
                    for k in keys:
                        dz.show(pieces[k], allpaths[k], pose, Q=objs[k], tag="%s%+d" % (mode, amp))
                    cam("side")
                    shot("%s-%s%+d" % (g, mode, amp), "%s %s %+d" % (g, mode, amp), sheet_it=(mode == "hinge" or amp == SWAY[-1]))
                pose = dress()
                objs = {k: fn(pieces[k], SWAY[-1]) for k in keys}
                for k in keys:
                    dz.show(pieces[k], allpaths[k], pose, Q=objs[k], tag="%s%+db" % (mode, SWAY[-1]))
                cam("back")
                shot("%s-%s-back%+d" % (g, mode, SWAY[-1]), "", sheet_it=False)
        if VOXEL_STILLS and voxel and voxel in stage.vox and voxel not in vox_done:
            vox_done.add(voxel)
            dz.hide()
            if kind == "Hat":
                stage.dress(body, gear=False, hat=voxel)
                cam("head")
            else:
                stage.dress(body, gear=False, cape=voxel)
                cam("back")
            shot("%s-voxel" % voxel, "%s before (voxel)" % voxel)

    if fam == "outfits" and "hats" in CACHE and "capes" in CACHE:
        made += hub_and_match(stage, poser, dz, pieces, allpaths, cam, sdir, body, log)
    if panels:
        sheet(panels, 4, w, h, labels, os.path.join(out, "wear-%s-contact.png" % fam), title="wear %s (%s body)" % (fam, body))
        made.append(os.path.relpath(os.path.join(out, "wear-%s-contact.png" % fam), GAME).replace("\\", "/"))
    log("%s stills: %d" % (fam, len(made)))
    return made


SWAY_STILLS = ("W1_Cape_Champion", "W1_Cape_Frost")  # the hinged sway strips the round-2 board shows
VOXEL_STILLS = False  # round 2 needs no voxel "before" pictures
HUB_COMBOS = (("Forager", "W1_Outfit_Forager_HedgerowSmock", "W1_Hat_StrawSunHat", "W1_Cape_Patchwork"),
              ("Knight", "W1_Outfit_Knight_SquiresGambeson", "W0B_Hat_Crown", "W1_Cape_Banner"))
CHAMPION = ("W1_Hat_ChampionHat", "W1_Cape_Champion")


def class_outfit_stills(stage, poser, dz, pieces, allpaths, cam, shot, keys, cls, g):
    """A class outfit: alone front and back (the hub look), under its class gear front and back (the match look), and a
    three-quarter view at the run pose with the gear."""
    gear = load_class_gear(stage.scene, cls)
    made = []

    def show(pose, with_gear):
        for k in keys:
            dz.show(pieces[k], allpaths[k], pose)
        for ob, r in gear:
            ob.hide_render = not with_gear
            if with_gear:
                poser.place(ob, r["part"], CF(p=tuple(r["offset"])), pose)
    for tag, view, with_gear, clip, frame in (("front", "front", False, None, 0), ("back", "back", False, None, 0), ("match-front", "front", True, None, 0),
                                              ("match-back", "back", True, None, 0), ("run34", "run34", True, "Run", 4)):
        dz.hide()
        pose = stage.dress(cls, gear=False, clip=clip, frame=frame)
        show(pose, with_gear)
        cam(view)
        shot("%s-%s" % (g, tag), "%s %s" % (cls, tag))
        made.append("%s-%s" % (g, tag))
    for ob, _r in gear:
        ob.hide_render = True
    return []


def hub_and_match(stage, poser, dz, pieces, allpaths, cam, sdir, body, log):
    """The hub (an outfit whole, with a hat and a cape) and class matches (class gear over the outfit: in A the outfit piece on
    a part that carries class gear hides; in B only its match_yield accents do)."""
    hats, _hp = CACHE["hats"]
    capes, _cp = CACHE["capes"]
    made = []

    def keys_of(group, pcs):
        return [k for k, P in pcs.items() if P.group == group]

    def show_all(pose, groups_pcs, hide_parts=(), no_yield=False):
        for group, pcs in groups_pcs:
            for k in keys_of(group, pcs):
                P = pcs[k]
                if P.kind == "Outfit" and P.part in hide_parts and not no_yield:
                    continue
                dz.show(P, allpaths[k], pose, no_yield=(no_yield and P.kind == "Outfit" and P.part in hide_parts))

    def shot(name):
        p = os.path.join(sdir, name + ".png")
        stage.render(p)
        made.append(os.path.relpath(p, GAME).replace("\\", "/"))
    for cls, og, hg, cg in HUB_COMBOS:
        if not keys_of(og, pieces):
            continue
        for view in ("card", "back"):
            dz.hide()
            pose = stage.dress(cls, gear=False, hat=None)
            show_all(pose, ((og, pieces), (hg, hats), (cg, capes)))
            cam(view)
            shot("hub-W1-%s-%s" % (cls, view))
    if keys_of(CHAMPION[0], hats) and keys_of(CHAMPION[1], capes):
        for view in ("card", "back"):
            dz.hide()
            pose = stage.dress(body, gear=False)
            show_all(pose, ((CHAMPION[0], hats), (CHAMPION[1], capes)))
            cam(view)
            shot("champion-kit-%s" % view)
    for S, og, hg, cg, cls in (("A", "W0A_Outfit_FieldHand", None, None, "Builder"), ("B", "W0B_Outfit_FieldHand", None, None, "Builder"),
                               ("A", "W0A_Outfit_Champion", "W0A_Hat_KnightHelm", "W0_Cape_Knight", "Knight"),
                               ("B", "W0B_Outfit_Champion", "W0B_Hat_KnightHelm", "W0_Cape_Knight", "Knight")):
        if not keys_of(og, pieces):
            continue
        gear = load_class_gear(stage.scene, cls)
        parts = {r["part"] for _ob, r in gear}
        hat_on = hg is not None
        for view in ("card", "back"):
            dz.hide()
            pose = stage.dress(cls, gear=False)
            for ob, r in gear:
                if hat_on and r["slot"] == "Head":
                    continue
                poser.place(ob, r["part"], CF(p=tuple(r["offset"])), pose)
                ob.hide_render = False
            grp = [(og, pieces)] + ([(hg, hats)] if hg else []) + ([(cg, capes)] if cg else [])
            show_all(pose, grp, hide_parts=parts)
            cam(view)
            shot("match-%s-%s-%s-%s" % (S, cls, og.split("_")[-1], view))
        for ob, _r in gear:
            ob.hide_render = True
    log("hub and match views: %d" % len(made))
    return made


def refuse_switches(a, fams, log):
    """Switch combinations that would overwrite what they should not (exit 5, before anything is read or written)."""
    def refuse(why):
        log("REFUSED: %s; nothing written" % why)
        raise SystemExit(5)
    if a["family"] != "all" and a["family"] not in FAMILIES:
        refuse("--family %s is not one of %s" % (a["family"], ", ".join(list(FAMILIES) + ["all"])))
    default_out = _real(a["out"]) == _real(OUT_ROOT)
    only = [s for s in a["only"].split(",") if s]
    if only and not a["boxes-only"]:
        hit = {s for f in fams for r in family_rows(f, a) for s in (r[0], r[2])}
        miss = [s for s in only if s not in hit]
        if miss:
            refuse("--only names %s, which no family of this run (%s) builds: a typo, another --family%s" % (
                miss, ", ".join(fams), "" if a["with-retired"] else ", or a retired group (it needs --with-retired)"))
    if a["boxes-only"]:
        bad = [k for k in ("only", "merge", "stills", "draft", "coarse", "with-retired") if a[k]]
        if bad:
            refuse("--boxes-only runs whole families and writes only the manifests' boxes; it takes no --%s" % ", --".join(bad))
        return
    if a["merge"]:
        if not a["only"]:
            refuse("--merge replaces the rows of the groups --only names; give --only <group>")
        bad = [k for k in ("stills", "draft", "coarse", "no-outfit-checks", "with-retired") if a[k]]
        if bad:
            refuse("--merge writes the record for a group, so it runs every check in full; it takes no --%s" % ", --".join(bad))
        for fam in fams:  # every family's base is proven before any family is built
            rows = family_rows(fam, a)
            if rows:
                merge_base(fam, os.path.join(a["out"], fam), list(dict.fromkeys(r[2] for r in rows)), FAMILY_CELL[fam], log)
        if not any(family_rows(f, a) for f in fams):
            refuse("--only %s names no group of %s" % (a["only"], fams))
    elif a["only"] and default_out:
        refuse("--only with the default output (%s) would rebuild each family from the selected rows alone, restart the cells "
               "at sheet 1 and overwrite its sheets, family FBX, manifest and checks file; add --merge, or --out <folder>" % OUT_ROOT)


def fbx_boxes(path):
    """An item FBX read back: {object: {size, centre}} in Roblox axes and the seat frame (the importer's Blender (x, y, z) is
    Roblox (x, z, -y), each object at its matrix_world: a cape row sits on its hinge pivot)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=path)
    out = {}
    for ob in bpy.context.scene.objects:
        if ob.type != "MESH":
            continue
        mw = np.array(ob.matrix_world)
        co = np.empty(len(ob.data.vertices) * 3, dtype=np.float64)
        ob.data.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3) @ mw[:3, :3].T + mw[:3, 3]
        rb = np.column_stack([co[:, 0], co[:, 2], -co[:, 1]])
        lo, hi = rb.min(axis=0), rb.max(axis=0)
        out[ob.name] = {"size": [round(float(v), 4) for v in hi - lo], "centre": [round(float(v), 4) + 0.0 for v in (hi + lo) / 2]}
    return out


def box_diff(a_, b_):
    return max(max(abs(x - y) for x, y in zip(a_["size"], b_["size"])), max(abs(x - y) for x, y in zip(a_["centre"], b_["centre"])))


def boxes_main(fams, a, log):
    """--boxes-only (the docstring): every family is rebuilt and proven against what is on disk first; the manifests are
    written only when every family passes, so a refusal writes nothing (exit 6)."""
    t0 = time.time()
    problems, writes, hinge = [], [], {}
    totals = {"meshBoxes": 0, "pixelSha1": 0}
    for fam in fams:
        src = os.path.join(OUT_ROOT, fam)
        mp = os.path.join(src, "wear-%s-manifest.json" % fam)
        bad = lambda why, fam=fam: problems.append("%s: %s" % (fam, why))  # noqa: E731
        raw = open(mp, "rb").read()
        m = json.loads(raw.decode("utf-8"))
        if manifest_bytes(m) != raw:
            bad("the manifest does not re-serialise to its own bytes (hand-edited?)")
        ref = manifest_bytes(without_wear_fields(m))
        rows = [r for r in WEAR if r[1] in FAMILIES[fam] and not is_retired(r[2])]
        cells = {g: (c["sheet"], c["x"], c["y"]) for g, c in m["cells"].items()}
        kitlib.configure(CLASS_ORDER=CLASS_ORDER, CLASS_SHEET=cells, CELL=m["cell"], SHEET_W=1024, GEAR=[], FROZEN_GLOBS=WEAR_FROZEN)
        pieces = build_wear(rows)
        keys, byk = [r[0] for r in rows], {r["key"]: r for r in m["pieces"]}
        if keys != [r["key"] for r in m["pieces"]]:
            bad("the rebuilt pieces %s are not the manifest's %s" % (keys, [r["key"] for r in m["pieces"]]))
        boxes, loose, worst = {}, {}, 0.0
        for k in keys:
            if k not in byk:
                continue
            P, row = pieces[k], byk[k]
            if P.tris != row["tris"]:
                bad("%s: %d triangles rebuilt, the manifest has %d" % (k, P.tris, row["tris"]))
            b = mesh_boxes(P, loose)
            if list(b) != row["meshes"]:
                bad("%s: meshes %s, the manifest has %s" % (k, list(b), row["meshes"]))
            lo = np.min([np.array(v["centre"]) - np.array(v["size"]) / 2 for v in b.values()], axis=0)
            hi = np.max([np.array(v["centre"]) + np.array(v["size"]) / 2 for v in b.values()], axis=0)
            d = box_diff({"size": list(hi - lo), "centre": list((hi + lo) / 2)}, row)
            worst = max(worst, d)
            if d > BOX_TOL:
                bad("%s: the union of its mesh boxes is %.4f off its size and centre" % (k, d))
            boxes.update(b)
        if loose:
            log("  %s: meshes with vertices on no face (boxed by their faces, as Studio does): %s" % (fam, loose))
        pix = {}
        for g, it in m["items"].items():
            png = os.path.join(src, it["png"])
            if sha1_file(png) != it["pngSha1"]:
                bad("%s: items/%s.png is not the file the manifest records (pngSha1)" % (g, g))
            pix[g] = pixels_sha(load_png(png)[..., :3])
            want = [n for r in m["pieces"] if r["group"] == g for n in r["meshes"]]
            if it["meshes"] != want:
                bad("%s: items[].meshes %s are not its pieces' meshes %s" % (g, it["meshes"], want))
        for k, sh in m["sheets"].items():
            if pixels_sha(load_png(os.path.join(src, sh["file"]))[..., :3]) != sh["pixelSha1"]:
                bad("sheet %s: its pixels read back to another hash than the painter's pixelSha1" % sh["file"])
        fworst = 0.0
        for g, it in m["items"].items():
            fb = fbx_boxes(os.path.join(src, it["fbx"]))
            if sorted(fb) != sorted(it["meshes"]):
                bad("%s: items/%s.fbx holds %s, not %s" % (g, g, sorted(fb), sorted(it["meshes"])))
            for n, bb in fb.items():
                if n in boxes:
                    fd = box_diff(bb, boxes[n])
                    fworst = max(fworst, fd)
                    if fd > BOX_TOL:
                        bad("%s: %s in items/%s.fbx is %.4f off its box" % (g, n, g, fd))
        if fam == "capes":
            for row in m["pieces"]:
                hinge[row["key"]] = hinge_faces(row, boxes)
        new = with_wear_fields(m, boxes, pix, m.get("sheetsLag"))
        if manifest_bytes(without_wear_fields(new)) != ref or ("meshBoxes" not in m and ref != raw):
            bad("the manifest without meshBoxes and pixelSha1 would not be the file on disk byte for byte")
        totals["meshBoxes"] += len(boxes)
        totals["pixelSha1"] += len(pix)
        writes.append((os.path.join(a["out"], fam, "wear-%s-manifest.json" % fam), manifest_bytes(new)))
        log("%s: %d pieces rebuilt, %d meshBoxes (union worst %.5f), %d pixelSha1, %d item FBX read back (worst %.5f)" % (
            fam, len(keys), len(boxes), worst, len(pix), len(m["items"]), fworst))
    for k, (rows_, w, ok) in hinge.items():
        log("  hinge faces %s: worst gap %.4f (tolerance %.2f) %s; rows %s" % (
            k, w, HINGE_TOL, "PASS" if ok else "OUTSIDE", [(r["row"], r["gap"], r["zOutside"]) for r in rows_]))
    if problems:
        for p in problems:
            log("  " + p)
        log("REFUSED (--boxes-only): %d problems; nothing written" % len(problems))
        raise SystemExit(6)
    staged = []
    try:
        for p, b in writes:  # every manifest is staged before any replaces its file: all of them or none
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p + ".part", "wb") as f:
                f.write(b)
            staged.append(p)
        for p in staged:
            os.replace(p + ".part", p)
    finally:
        for p, _b in writes:
            if os.path.exists(p + ".part"):
                os.remove(p + ".part")
    log("BOXES-ONLY: %d meshBoxes, %d pixelSha1 written into %d manifests; hinge faces %s; %.0f s" % (
        totals["meshBoxes"], totals["pixelSha1"], len(writes),
        ("all %d capes inside %.2f" % (len(hinge), HINGE_TOL)) if all(v[2] for v in hinge.values()) else
        ("OUTSIDE: %s" % [k for k, v in hinge.items() if not v[2]]), time.time() - t0))
    return hinge


def main():
    a = args()
    log = lambda *x: print(*x, flush=True)  # noqa: E731
    fams = list(FAMILIES) if a["family"] == "all" else [a["family"]]
    refuse_switches(a, fams, log)
    kitlib.configure(FROZEN_GLOBS=WEAR_FROZEN)
    before = frozen_hashes()
    if a["boxes-only"]:
        boxes_main(fams, a, log)
        after = frozen_hashes()
        changed = sorted(k for k in before if before.get(k) != after.get(k))
        log("frozen files:", len(before), "changed:", changed)
        if changed:
            raise SystemExit(2)
        return
    # decision 3: a freeze stop writes nothing, so every later family's freeze is known before the first family writes
    built = [f for f in fams if family_rows(f, a)]
    due = [f for f in built[1:] if freeze_due(f, a)]
    if due:
        log("freeze pre-check: %s hold uploaded item images; building and painting them first, before %s writes" % (due, built[0]))
        for f in due:
            run_family(f, a, log, freeze_only=True)
    res = {f: run_family(f, a, log) for f in fams}
    after = frozen_hashes()
    changed = sorted(k for k in before if before.get(k) != after.get(k))
    log("frozen files:", len(before), "changed:", changed)
    if changed:
        raise SystemExit(2)
    fails = [f for f, r in res.items() if r and any(v != "PASS" for v in r["summary"].values())]
    log("WEAR", {f: (r or {}).get("summary") for f, r in res.items()})
    if fails and not a["draft"]:
        raise SystemExit(2)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except BaseException:  # Blender exits 0 on a traceback: an unexpected stop must fail the run
        import traceback

        traceback.print_exc()
        print("STOPPED: unexpected error (exit 7); files this run wrote before it are not proven (families started: %s)" % WRITTEN, flush=True)
        raise SystemExit(7)
