"""VoxelWars class gear, REVISION 2 (architecture-gear.md R2, Slice 7): 23 kit-quality pieces, 2-3 per class.

Run headless (never the Blender MCP GUI, never Studio):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/models/make_gear.py

Output (all under art/gear/ unless named):
  gear_atlas_1.png      1024 x 1024: Brawler (0,0), Builder (512,0), Miner (0,512), Scout (512,512), one 512 cell a class
  gear_atlas_2.png      1024 x 1024: Knight, Forager, Medic, Tank, the same cells
  gear-2.fbx            23 meshes, each named its key, in the export pose (as make_voxels.py): filed by world/42 with a half
                        turn about Y so the front faces -Z, the pivot at the seat
  gear.blend            each piece an object named its key at its seat (export pose), on its sheet
  gear-manifest.json    per piece { key, class, slot, part, offset, size, centre, tris, sheet, cell, hidesHair, digest,
                        components [{name, role}], cardFacing, profile (shoulder pieces) }
  gear-checks.json      every number of checks 1-16, per piece and per class (check 16, clean geometry, runs first: islands,
                        single-sided and zero-thickness faces, flipped normals, outline and box envelopes, the part's
                        top edge standing out of a cap; a failure stops the run before anything is written)
  gear-1-portraits.png .. gear-11-sheets.png   the Gate G stills, and knight-card-strip.png (R2 names art/anim/ for it, Build
                        Order step 2's folder; this tool writes its copy here). VW_GEAR_STRIP_OUT=<file> writes the strip
                        there instead (the approved knight-card-strip.png is then left alone)
  world/42_file_gear.luau   written only once art/gear/uploaded-gear.json holds both sheets with this run's pixel sha1s;
                        VW_GEAR_FILING_PREVIEW=<file> writes it there with ids 0, which refuses to run

Environment switches:
  VW_GEAR_NO_RENDER=1   skip the stills (the checks still render their id passes)
  VW_GEAR_ONLY=<list>   which stills to make (portraits, lineup, back, hats, contact, compare, closeups, thirty, beforeafter,
                        sheets, strip, motion; default all)
  VW_GEAR_DRAFT=1       stills at half size and 8 samples
  VW_GEAR_NO_SWEEP=1    skip check 5 (framing work only; a real run never sets it)
  VW_GEAR_SWEEP_JOBS=n  check 5 runs one Blender per class, n at a time (default 4)
  VW_GEAR_CLEAN_ONLY=1  build the 23 pieces, run check 16 (clean geometry) and stop; VW_GEAR_CLEAN_OUT=<file> writes its JSON.
                        A real run runs check 16 first and stops (exit 3, nothing written) when it fails.
  VW_GEAR_NEW_SHEETS=1  allow a run to repaint a sheet art/gear/uploaded-gear.json holds (an uploaded sheet is frozen: by
                        default the run stops, exit 4, before anything is written)

The kit-quality bar (R2 section 3). Every piece is a set of named components, each with a role (SHELL, TRIM, FASTENING,
DETAIL). Every component is a union of convex solids cut for Roblox's vertex weld by T64's rule (sp_convex, as
tools/world/make_world_kit.py batch 20, copied here): a lower-ranked face sits WELD_GAP inside the solid and the higher one
overhangs it, so no position is shared across a hard edge and flat faces stay flat. Faces of one smooth group share their
vertices on purpose and shade round. The same planes are the solids the checks test.

UVs. Every visible face is unfolded with its neighbours (edge unfolding of each component, no stretch: one texel is the same
size everywhere), the charts are packed into the class's 512 cell with 8 px gutters at the highest density that fits, and
repeated hardware (rivets, eyelets, studs) shares one stacked set of charts. Faces hidden against the part they ride on, or
buried inside another solid of the piece, map to a 6 px swatch of their material. Paint is computed per texel from the
texel's own point on the model: material (brushed steel, leather, cloth, canvas, wood, wicker, glass), stitches 0.04 in
from the edges, edge-light on convex edges, baked ambient occlusion (rays against the piece and the part under it), wear,
emblems, and a top-lit gradient of at most 12%.

Frames. A piece is authored in Roblox axes in the frame of the part it rides on (Config.Character.Rig: +X the character's
right, +Y up, -Z its front), then moved so the seat (its MetaConfig Offset) is the origin. Blender's export pose is
(X, -Z, Y), the same pose the rig has in make_atlas.py's scene (vw_anim.blend's rig turned half about Z, scale 3).

The Knight's card clip. Class_Knight_Card is read from art/anim/card-clips.json (Build Order step 2: author_clips.py and
export_clips.py with VW_ANIM_CARD=1, then clips_to_luau.mjs --module AnimationDataCard), the clip the game plays: the
Poser keys it per frame from the file's thinned keys, interpolated as AnimationPlayer does (CFrame:Lerp), so every view,
check and still poses what a player sees. The run stops if card-clips.json is missing or misses a CardClips clip. The
recipe bake stays as the proof: VW_Class_Knight_Card__bake, made in memory by author_clips.py's own functions (its source
up to main(), never main(), so vw_anim.blend is never written) from the Class_Knight table with the five la keys of R2
section 3 changed; check 15 compares the file clip with it (equal on frame 0, within the export tolerance elsewhere).
make_atlas.py VW_ATLAS_GEAR=1 still bakes that recipe for its frame 0 (bake_card_clips, unchanged).

Nothing here writes outside art/gear/ and art/icons/ (through make_atlas.py), except the 42 preview when asked. Every
frozen sheet, batch, the anim .blend, clips.json and AnimationData are hashed before and after; the run stops if one changes.

kitlib (Part B Slice 8a, 2026-11-10). The parts every kit recipe shares now live in tools/kit/kitlib/ (rig, geom, uv,
paint, export, stage, checks), moved there verbatim; this file keeps the gear's own roster, recipes, stills, the 42 chunk
and main(), imports every moved name (so its namespace is what it was) and hands kitlib its roster with kitlib.configure.
tools/kit/proof_gear.py runs main()'s sheet sequence on any copy of this file: the original and this one give every piece
digest and both uploaded sheets byte for byte (reports/v1/wardrobe-art/kitlib-proof-8a.json).
"""
import hashlib
import heapq
import json
import math
import os
import re
import subprocess
import sys
import tempfile
import time
import zlib

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector, bvhtree

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "kit")))
import kitlib  # noqa: E402  (tools/kit/kitlib: the parts of this tool every kit recipe shares)
from kitlib.rig import (  # noqa: E402
    ANIMDATA, ANIMDATA_CARD, ANIM_BLEND, ARM_H, AUTHOR_CLIPS, BM, BM_INV, CARD_CLIPS,
    CARD_CLIPS_JSON, CARD_FILE_TOL, CARD_FRAME0_TOL, CARD_JOINT_OF, CARD_LA, CF, CLASSSVC, CONFIG,
    HALVES, HEAD_H, JOINT_BONE, META, MODELS_MANIFEST, PART_BONE, Poser, RB_AXES,
    SHARED, SIDE_N, SIDE_NEXT, SKINS, STUDS_PER_BLOCK, THEME, TORSO_H, _rows,
    _table, _v3, author_namespace, bake_card_clips, cape_cut, card_clip, card_table, cf_angles,
    class_tables, eval_cframe, file_clip_basis, import_module, load_card_file, parse_inputs, parse_rig, rb_to_bl,
    side_of, track_at,
)
from kitlib.geom import (  # noqa: E402
    BOX_FACES, KN_CUT_INNER, Piece, RIGHT_BELT_MAX, ROLES, WELD_GAP, _GROUP, _basis,
    _clip, _rebuild, _split, abox, arcbar, arm_sides, belt_ring, blob,
    bounds, box_ring, buckle, chamfer_plane, comp, convex, cut_points, dome,
    dome_strap, drop_collinear, edge_flags, face_axes, face_normal, fc, fray, frustum,
    gap_for, head_ring, hidden_faces, lame, legal_bevel, limb_band, limb_cap, lobe,
    new_group, no_weld_bevel, note_bevel, obox, on_dome, plate, poly_area, prism,
    ray_box_hits, rim_ring, rivet, rod, rot_axis, rot_x, rot_y, rot_z,
    rounded_cap, safe_bevel, seat_verts, shell_band, shoulder_cuts, solid, solid_depths, sq_blob,
    sq_normal, sq_plan, sq_ring, sq_value, strap, stud, surface_frame, trim_buried,
    trim_to_part, vertex_normals, weld_normals,
)
from kitlib.uv import (  # noqa: E402
    CELL, CHART_FILL, CHART_MAX, GUTTER_PX, INSET, PACK_ORDERS, PX_STUD_CARD, PX_STUD_MIN,
    SHEET_W, TIER_LOW, _rodrigues, _sat_overlap, card_facing, comp_frame_map, hull2, layout_class,
    pack_best, pack_rects, tier_scale, unfold,
)
from kitlib.paint import (  # noqa: E402
    AO_K, AO_RAYS, AO_REACH, BLUED, DILATE_PX, EDGE_BEVEL, EDGE_LINE, IRON,
    MATS, STEEL, _ao_dirs, _h2, aa, bake_ao, de2000, dilate,
    edge_maps, emblem_decal, fbm2, hx, load_png, lum, mat, metal,
    mixc, paint_cell, pixels_sha, planar, raster_cell, save_png, sd_box, sd_circle,
    sd_seg, srgb_lab, sstep, style_base, to_hex, vnoise2, vnoise3,
)
from kitlib.export import (  # noqa: E402
    CENTRE_TOL, FROZEN_GLOBS, atlas_material, export_fbx, frozen_hashes, lua_vec, piece_digest, reimport_check,
    sha1_file, to_object,
)
from kitlib.stage import (  # noqa: E402
    FONT, Stage, THIRTY_VIEWS, composed_hair, flatten, id_material, label, mannequin,
    paste, sheet, text_px, thirty_cam, with_ids,
)
from kitlib.checks import (  # noqa: E402
    ACTION_PREFIX, BAND_MAX, BARE_OF_HEAD_MIN, BARE_SHARE_MIN, BENT_MAX, BEVEL_MAX, BEVEL_MIN, BoxSolid,
    CLEAN_BACK_SHARE, CLEAN_BOX_TOL, CLEAN_COVER_IN, CLEAN_MIN_THICK, CLEAN_OPENING_BAND, CLEAN_OUTLINE_TOL, CLEAN_TOUCH, EDGE_LIGHT_MIN,
    EDGE_LIGHT_STEEL, EDGE_LIGHT_STOP, GRADIENT_MAX, GRADIENT_STOP, HAT_EXTRA, HEAD_SHARE_MIN, HELD_TOL, HOLDS,
    KNIGHT_PAID_DE_MIN, LOCOMOTION, LOOSE_DEPTH_MAX, LOOSE_FRAMES_MAX, OUTLINE_30_MIN, PAINT_SPREAD_MIN, PAINT_SPREAD_STOP, PX_STUD_STOP,
    RARITY_DE_MIN, RELIEF_MAX, RELIEF_MIN, RIGHT_ARM_MIN_Y, SHOULDER_CREST_MAX, SLIVER_MAX, Sweep, VoxelSolid,
    _depth_in, _solid_samples, _weld_lip, action_mask, animation_data_card, apply4, box_depth, box_samples,
    card_clip_check, card_read, check_band, check_clean, check_kit, check_static, check_texels, check_weld,
    clean_backs, clean_box, clean_cover, clean_islands, clean_normals, clean_outline, clean_thin, clip_sets,
    frames_of, held_bodies, joint_mask, main_colours, never_geared, paint_stats_piece, read_thirty, rest_widths,
    run_sweep_class, solids_depth, solids_world, tri_samples, wrap_gap,
)
HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
ART = os.path.join(GAME, "art")
OUT = os.path.join(ART, "gear")
SHEET_PATHS = {1: os.path.join(OUT, "gear_atlas_1.png"), 2: os.path.join(OUT, "gear_atlas_2.png")}
FBX_PATH = os.path.join(OUT, "gear-2.fbx")
BLEND_PATH = os.path.join(OUT, "gear.blend")
MANIFEST_PATH = os.path.join(OUT, "gear-manifest.json")
CHECKS_PATH = os.path.join(OUT, "gear-checks.json")
UPLOADED = os.path.join(OUT, "uploaded-gear.json")
FILE_CHUNK = os.path.join(GAME, "world", "42_file_gear.luau")
R1_STILLS = os.environ.get("VW_GEAR_R1_DIR", "")  # the archived R1 portraits (gear-9); git history when the archive is absent
PLACE_GUARD = "assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)"

# Tool constants (architecture-gear.md R2, Config: tool constants)
MAX_TRIS_PIECE, MAX_TRIS_CLASS = 1800, 3600
PARITY_TRIS, PARITY_SHARE, FREE_SHARE_MIN = 0.20, 0.40, 0.8
HAT_TOL = 0.02
INNER_CUT = 0.30
SHIELD_FACE_CARD, SHIELD_FACE_REST, SHIELD_FACE_FRONT = 0.55, 0.70, 0.80
CENTRE_REPORT = 0.06
CLASS_ORDER = ["Brawler", "Builder", "Miner", "Scout", "Knight", "Forager", "Medic", "Tank"]
CLASS_SHEET = {c: (1 + i // 4, (i % 2) * CELL, ((i % 4) // 2) * CELL) for i, c in enumerate(CLASS_ORDER)}  # sheet, x, y


def shape_fist(s, t):
    palm = sd_box(s, t, 0.0, -0.06, 0.26, 0.22, 0.06)
    thumb = sd_box(s, t, -0.2, 0.06, 0.1, 0.08, 0.04)
    cuff = sd_box(s, t, 0.0, -0.36, 0.2, 0.08, 0.02)
    out = np.minimum(np.minimum(palm, thumb), cuff)
    for x in (-0.12, 0.0, 0.12):
        out = np.maximum(out, -sd_seg(s, t, x, 0.16, x, -0.02, 0.012))
    return out


def shape_block_hammer(s, t):
    blk = np.maximum(sd_box(s, t, -0.12, -0.08, 0.2, 0.2), -sd_box(s, t, -0.12, -0.08, 0.13, 0.13))
    handle = sd_seg(s, t, 0.02, -0.34, 0.3, 0.2, 0.04)
    head = sd_box(s, t, 0.26, 0.26, 0.15, 0.07, 0.02)
    return np.minimum(np.minimum(blk, handle), head)


def shape_crossed_picks(s, t):
    out = np.minimum(sd_seg(s, t, -0.32, -0.36, 0.3, 0.3, 0.035), sd_seg(s, t, 0.32, -0.36, -0.3, 0.3, 0.035))
    for sx in (-1, 1):
        a0 = sd_circle(s, t, 0.3 * sx, 0.3, 0.2)
        arc = np.maximum(np.abs(a0) - 0.035, -(t - 0.3 - (s * sx - 0.3) * 0.0))
        arc = np.maximum(np.abs(sd_circle(s, t, 0.22 * sx, 0.16, 0.24)) - 0.035, -(t - 0.22))
        out = np.minimum(out, arc)
    return out


def shape_arrow(s, t):
    shaft = sd_seg(s, t, -0.36, 0.0, 0.26, 0.0, 0.035)
    head = np.maximum(np.maximum(sd_seg(s, t, 0.42, 0.0, 0.2, 0.16, 0.0), -10), -10)
    tri = np.maximum(np.maximum(-(s - 0.18), (s - 0.42) + np.abs(t) * 1.4), -0.0 - 10)
    fl = np.minimum(sd_seg(s, t, -0.4, 0.12, -0.26, 0.0, 0.03), sd_seg(s, t, -0.4, -0.12, -0.26, 0.0, 0.03))
    return np.minimum(np.minimum(shaft, tri), fl)


def shape_rose(s, t):
    out = np.full(np.shape(s), 9.0)
    for k in range(8):
        a = math.tau * k / 8
        L = 0.44 if k % 2 == 0 else 0.26
        ca, sa = math.cos(a), math.sin(a)
        u_, v_ = s * ca + t * sa, -s * sa + t * ca
        out = np.minimum(out, np.maximum(np.abs(v_) - 0.07 * np.clip(1 - u_ / L, 0, 1) - 0.004, np.maximum(-u_, u_ - L)))
    return out


def shape_leaf(s, t):
    body = np.hypot(s / 0.24, (t - 0.0) / 0.42) - 1.0
    stem = sd_seg(s, t, 0.0, -0.42, 0.0, -0.5, 0.025)
    return np.minimum(body * 0.2, stem)


def shape_tower(s, t):
    body = sd_box(s, t, 0.0, -0.08, 0.2, 0.3)
    top = sd_box(s, t, 0.0, 0.28, 0.27, 0.07)
    out = np.minimum(body, top)
    for x in (-0.18, 0.0, 0.18):
        out = np.maximum(out, -sd_box(s, t, x + 0.09, 0.33, 0.035, 0.05))
    door = sd_box(s, t, 0.0, -0.28, 0.07, 0.1, 0.06)
    win = sd_box(s, t, 0.0, 0.06, 0.04, 0.07)
    return np.maximum(out, -np.minimum(door, win))


# ─── Brawler: red sash, stepped red wraps on the guard fist, twisted headband ─


def reg_brawler(c):
    mat(c, "red", "cloth", "#C9462C", "#8E2E1C", "#E06A4E", thread="#EFE6D2")
    mat(c, "hem", "cloth", "#7A2618", "#5A1A10", "#9A3A28", thread="#EFE6D2")
    mat(c, "wrap", "cloth", "#B83A26", "#8E2E1C", "#D9583E", thread="#EFE6D2")
    mat(c, "linen", "linen", "#E6DCC4", "#BFAE88", "#F2EEE4", thread="#BFAE88")
    mat(c, "tape", "linen", "#F2EEE4", "#CFC8B8", "#FFFFFF")


def p_brawler_sash(P, c):
    with comp(P, "sash", "SHELL", "red", stitch=False):
        belt_ring(P, -1.10, -0.84, out=0.05, bevel=0.028)
        # three fold ridges bunching toward the knot
        for (yr, yl) in ((-0.885, -0.925), (-0.968, -0.972), (-1.052, -1.015)):
            rod(P, (0.70, yr, -0.426), (-0.34, yl, -0.43), 0.024, sides=6, phase=0.5)
    with comp(P, "hems", "TRIM", "hem", stitch=True, stitch_in=0.017):
        for y0, y1 in ((-0.875, -0.834), (-1.106, -1.065)):
            abox(P, (-0.79, y0, -0.442), (0.762, y1, -0.37), skip=("+z",), bevel=0.026, bev_edges=[("-z", "+y"), ("-z", "-y")],
                 extra=[chamfer_plane((-1, 0, 0), 0.79, (0, 0, -1), 0.442, 0.05), chamfer_plane((1, 0, 0), 0.762, (0, 0, -1), 0.442, 0.05)])
    with comp(P, "knot and tails", "FASTENING", "red", stitch=False):
        k = Vector((-0.42, -0.965, -0.47))
        blob(P, k, (0.095, 0.10, 0.05), n_lon=10, n_lat=3)
        for sx in (-1, 1):
            ax = (rot_z((1, 0, 0), 28 * sx), rot_z((0, 1, 0), 28 * sx), (0, 0, 1))
            blob(P, k + Vector((0.13 * sx, 0.035, 0.012)), (0.085, 0.056, 0.04), axes=ax, n_lon=9, n_lat=2)
        # two tails, each an upper and a lower panel with a fold, to torso y -1.34, 0.05 in front of the thigh
        for i, (xa, xb, tilt) in enumerate(((-0.585, -0.445, 6), (-0.40, -0.27, -7))):
            mid = (xa + xb) / 2
            up = [(xa - mid, 0.0), (xb - mid, 0.0), (xb - mid + 0.01, -0.17), (xa - mid - 0.01, -0.17)]
            o1 = Vector((mid, -1.02, -0.455))
            e_u, e_v = Vector((-1, 0, 0)), rot_x((0, 1, 0), -8)
            plate(P, o1, e_u, e_v, [(-x, y) for x, y in up], -0.022, 0.022, bevel=0.012)
            o2 = Vector((mid + 0.012 * (1 if i else -1), -1.17, -0.47))
            e_v2 = rot_z(rot_x((0, 1, 0), 6), tilt)
            low = [(xa - mid - 0.005, 0.0), (xb - mid + 0.005, 0.0), (xb - mid + 0.012, -0.12), (xa - mid - 0.012, -0.12)]
            plate(P, o2, e_u, e_v2, [(-x, y) for x, y in low], -0.022, 0.022, bevel=0.012)
            rod(P, o1 + Vector(((xb - xa) * 0.18, -0.03, -0.026)), o1 + Vector(((xb - xa) * 0.05, -0.15, -0.03)), 0.017, sides=5)
            rod(P, o2 + Vector((-(xb - xa) * 0.15, -0.01, -0.028)), o2 + Vector((-(xb - xa) * 0.05, -0.10, -0.03)), 0.015, sides=5)
            fray(P, o2 + Vector((0, -0.118, -0.002)), e_v2 * -1, (1, 0, 0), (0, 0, -1), count=4, w=(xb - xa) / 4.3, L=0.075, t=0.022, seed=7 + i)
    with comp(P, "fist patch", "DETAIL", "linen", stitch=True, stitch_in=0.018,
              decal=emblem_decal(planar((-0.515, -1.09, -0.48), (-1, 0, 0), rot_x((0, 1, 0), -8), 0.13), shape_fist, "#C9462C", w=0.06)):
        plate(P, Vector((-0.515, -1.09, -0.476)), Vector((-1, 0, 0)), rot_x((0, 1, 0), -8),
              [(-0.058, -0.06), (0.058, -0.06), (0.058, 0.06), (-0.058, 0.06)], -0.004, 0.016, bevel=0.008)


def p_brawler_wrap(P, c):
    arm = "Left Arm"
    with comp(P, "linen under-wrap", "SHELL", "linen", wrap=(arm, -0.80), grime=(-1.19, -1.05)):
        limb_band(P, arm, -1.135, -0.46, out=0.022, inner=0.02, bevel=0.0, chamfer=0.02)
        limb_cap(P, arm, -1.125, 0.045, out=0.022, inner=0.02, bevel=0.0)
    turns = []
    t10 = math.tan(math.radians(8)) * math.sqrt(0.5)
    for k in range(6):
        y0 = -1.115 + k * 0.108
        sg = 1 if k % 2 == 0 else -1
        out = 0.058 + 0.01 * (k % 2)
        with comp(P, "red turns", "FASTENING", "wrap", wrap=(arm, y0 + 0.05, sg * t10, sg * t10)):
            limb_band(P, arm, y0, y0 + 0.10, out=out, inner=0.03, a=sg * t10, b=sg * t10, bevel=0.03, chamfer=0.04)
        turns.append((y0, sg, out))
    with comp(P, "figure-eight and tail", "FASTENING", "wrap"):
        # the figure-eight over the fist end: two strips crossing the hand end
        for sg in (-1, 1):
            d = Vector((sg * 0.7, 0, 1)).normalized()
            obox(P, Vector((0, -1.172 - 0.012, 0.06)), (0.53, 0.018, 0.062), axes=(d, (0, 1, 0), d.cross(Vector((0, 1, 0)))), bevel=0.014,
                 bev_edges=[("-y", "+z"), ("-y", "-z")], extra=[cape_cut(arm), ((0, 0, 1), 0.44), ((0, 0, -1), 0.44), ((1, 0, 0), 0.40), ((-1, 0, 0), 0.40)])
        # the tucked tail on the outer face
        plate(P, Vector((-0.44, -0.52, 0.05)), Vector((0, 0, 1)), rot_x((0, 1, 0), 18), [(-0.06, 0.0), (0.06, 0.0), (0.05, -0.16), (-0.03, -0.15)], -0.012, 0.012)
    for y0, sg, out in turns:
        with comp(P, "linen edges", "TRIM", "linen", wrap=(arm, y0 - 0.002, sg * t10, sg * t10)):
            limb_band(P, arm, y0 - 0.009, y0 + 0.006, out=0.042, inner=0.025, a=sg * t10, b=sg * t10, bevel=0.0, chamfer=0.03)
    with comp(P, "knuckle tape", "DETAIL", "tape", grime=(-1.21, -1.17)):
        for sg in (-1, 1):
            d = Vector((sg, 0, 0.55)).normalized()
            obox(P, Vector((0.0, -1.188, -0.12)), (0.36, 0.017, 0.055), axes=(d, (0, 1, 0), d.cross(Vector((0, 1, 0)))), bevel=0.01,
                 bev_edges=[("-y", "+z"), ("-y", "-z")], extra=[cape_cut(arm), ((1, 0, 0), 0.40), ((-1, 0, 0), 0.40), ((0, 0, -1), 0.40)])


def p_brawler_headband(P, c):
    with comp(P, "hem band", "TRIM", "hem", stitch=True, stitch_in=0.016):
        head_ring(P, 0.25, 0.49, off=0.032, bevel=0.0, chamfer=0.03)
    L = 1.5
    for side in ("front", "right", "back", "left"):
        n = SIDE_N[side]
        along = Vector((0, 1, 0)).cross(n).normalized()
        ts = (-0.60, -0.36, 0.36, 0.60) if side == "front" else (-0.495, -0.165, 0.165, 0.495)
        for t in ts:
            ctr = n * (0.75 + 0.036) + along * t + Vector((0, 0.37, 0))
            dirv = (along * math.cos(math.radians(32)) + Vector((0, 1, 0)) * math.sin(math.radians(32))).normalized()
            with comp(P, "twisted strands", "SHELL", "red"):
                lobe(P, ctr, dirv, n, 0.30, 0.15, 0.042, n_lon=10, n_lat=1)
    with comp(P, "back knot", "FASTENING", "red"):
        k = Vector((0.0, 0.40, 0.812))
        blob(P, k, (0.11, 0.09, 0.04), n_lon=10, n_lat=3)
        for sx in (-1, 1):
            blob(P, k + Vector((0.14 * sx, 0.02, -0.01)), (0.085, 0.055, 0.045), axes=(rot_z((1, 0, 0), 22 * sx), rot_z((0, 1, 0), 22 * sx), (0, 0, 1)), n_lon=8, n_lat=2)
        for sx, tilt in ((-1, -14), (1, 12)):
            o = k + Vector((0.05 * sx, -0.06, 0.0))
            e_v = rot_z((0, -1, 0), tilt)
            # R2 fix (check 16): the tail hangs down from the knot to its frayed end; it pointed up into the knot before and
            # the frays floated alone 0.33 below it
            plate(P, o, Vector((-1, 0, 0)), e_v, [(0.05, 0.0), (-0.05, 0.0), (-0.06, 0.32), (0.04, 0.33)], -0.018, 0.018, bevel=0.01)
            fray(P, o + e_v * 0.33 + Vector((0.01 * sx, 0, 0)), e_v, (1, 0, 0), (0, 0, 1), count=3, w=0.03, L=0.05, t=0.02, seed=3 + sx)
    with comp(P, "fist patch", "DETAIL", "linen", stitch=True, stitch_in=0.016,
              decal=emblem_decal(planar((0.0, 0.37, -0.80), (1, 0, 0), (0, 1, 0), 0.24), shape_fist, "#C9462C", w=0.05)):
        abox(P, (-0.12, 0.265, -0.812), (0.12, 0.475, -0.775), skip=("+z",), bevel=0.012, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])


# ─── Builder: tool belt, work glove, six-panel cap ───────────────────────────


def reg_builder(c):
    mat(c, "leather", "leather", "#B08852", "#7A5A30", "#CDA470", thread="#EAD9B0")
    metal(c, "steel", "steel")
    mat(c, "handle", "wood", "#A0703C", "#6E4A24", "#C08A50", grain=(0, 1, 0))
    mat(c, "pencil", "plain", "#F2C94C", "#B8902A", "#FFE27A")
    mat(c, "ruler", "wood", "#E8D9A8", "#BCA878", "#F4EACC", grain=(0, 1, 0))
    mat(c, "glove", "leather", "#C8A060", "#8C6A3A", "#E2C38A", thread="#F0E2BE")
    mat(c, "strap", "leather", "#7A5A30", "#5A4020", "#94704A", thread="#F0E2BE")
    mat(c, "cap", "canvas", "#B8902A", "#8A6A1C", "#D4AE4E", thread="#EAD9B0")


def p_builder_belt(P, c):
    with comp(P, "belt", "SHELL", "leather", stitch=True, double_stitch=True, stitch_in=0.04):
        belt_ring(P, -1.10, -0.84, out=0.05, bevel=0.028)
    with comp(P, "buckle", "FASTENING", "steel"):
        buckle(P, (0.0, -0.97, -0.425), (0, 0, -1), (0, 1, 0), 0.13, 0.17, bar=0.032, depth=0.032)
    with comp(P, "keeper", "FASTENING", "leather", stitch=False):
        abox(P, (0.12, -1.12, -0.452), (0.19, -0.82, -0.37), skip=("+z",), bevel=0.012, bev_edges=[("-z", "+x"), ("-z", "-x")])
    for x0, x1 in ((-0.61, -0.25), (0.24, 0.60)):
        with comp(P, "pouches", "TRIM", "leather", stitch=True, stitch_in=0.035, relief="volume"):
            abox(P, (x0, -1.22, -0.60), (x1, -0.94, -0.37), skip=(), bevel=0.034,  # R2 fix: closed back (open below the torso)
                 bev_edges=[("-z", "-y"), ("-z", "+x"), ("-z", "-x"), ("-y", "+x"), ("-y", "-x")])
            # the flap, slanted over the top front
            plate(P, Vector(((x0 + x1) / 2, -0.945, -0.602)), Vector((1, 0, 0)), rot_x((0, -1, 0), 10),
                  [(-(x1 - x0) / 2 - 0.012, -0.035), ((x1 - x0) / 2 + 0.012, -0.035), ((x1 - x0) / 2 + 0.012, 0.10),
                   ((x1 - x0) * 0.3, 0.15), (-(x1 - x0) * 0.3, 0.15), (-(x1 - x0) / 2 - 0.012, 0.10)], 0.0, 0.035, bevel=0.016)
    for x0, x1 in ((-0.61, -0.25), (0.24, 0.60)):
        # R2 fix (check 16): the stud up 0.02 onto the flap (it overhung the flap's tip) and the rivets up 0.03 onto the
        # pouch's flat front (they sat half over its bevelled bottom edge); both showed their open undersides
        stud(P, ((x0 + x1) / 2, -1.055, -0.6515), rot_x((0, 0, -1), 10), r=0.035, h=0.022, mat="steel")
        for x in (x0 + 0.03, x1 - 0.03):
            rivet(P, (x, -1.16, -0.60), (0, 0, -1), r=0.02, h=0.012, mat="steel")
    with comp(P, "ruler", "DETAIL", "ruler", relief="free"):
        obox(P, Vector((-0.50, -0.86, -0.50)), (0.035, 0.12, 0.012), axes=(rot_z((1, 0, 0), -6), rot_z((0, 1, 0), -6), (0, 0, 1)), bevel=0.008)
    with comp(P, "pencil", "DETAIL", "pencil", relief="free"):
        rod(P, (-0.36, -1.00, -0.53), (-0.345, -0.80, -0.53), 0.026, sides=6, phase=0.5)
        prism(P, (-0.344, -0.775, -0.53), (0.075, 1, 0), 0.016, 0.022, sides=6)
    with comp(P, "nails", "DETAIL", "steel", relief="free"):
        for x, z in ((0.36, -0.50), (0.45, -0.47), (0.50, -0.53)):
            rod(P, (x, -1.0, z), (x, -0.86, z), 0.009, sides=4)
            prism(P, (x, -0.855, z), (0, 1, 0), 0.026, 0.008, sides=6)
    with comp(P, "hammer frog", "FASTENING", "leather", stitch=False):
        abox(P, (0.70, -1.16, 0.06), (0.762, -1.104, 0.16), skip=(), bevel=0.0)
        abox(P, (0.811, -1.27, 0.03), (1.035, -1.15, 0.21), bevel=0.026, bev_edges=[("+y", "+x"), ("-y", "+x"), ("+y", "-z"), ("+y", "+z")])
        abox(P, (0.74, -1.20, 0.07), (0.825, -1.106, 0.15), skip=(), bevel=0.0)
    with comp(P, "claw hammer", "DETAIL", "handle", relief="free", grime=(-1.86, -1.70)):
        rod(P, (0.925, -1.16, 0.12), (0.925, -1.72, 0.12), 0.046, sides=8)
    with comp(P, "hammer head", "DETAIL", "steel", relief="free"):
        abox(P, (0.865, -1.84, -0.04), (0.985, -1.68, 0.22), bevel=0.028)
        prism(P, (0.925, -1.76, -0.065), (0, 0, 1), 0.07, 0.03, sides=8, cap_bevel=0.012)
        plate(P, (0.925, 0, 0), (0, 0, 1), (0, 1, 0), [(0.20, -1.69), (0.27, -1.71), (0.35, -1.86), (0.30, -1.86), (0.21, -1.80)], -0.045, 0.045, bevel=0.026)


def p_builder_glove(P, c):
    arm = "Left Arm"
    with comp(P, "glove", "SHELL", "glove", stitch=True, stitch_in=0.035, wrap=(arm, -0.95), grime=(-1.19, -1.05)):
        limb_band(P, arm, -1.125, -0.70, out=0.045, inner=0.035, bevel=0.022, chamfer=0.04)
        limb_cap(P, arm, -1.125, 0.05, out=0.045, inner=0.035, bevel=0.026)
        # seams: a raised welt down the back and the outer side
        rod(P, (-0.25, -0.72, 0.43), (-0.25, -1.15, 0.43), 0.016, sides=5)
        rod(P, (-0.432, -0.72, -0.12), (-0.432, -1.15, -0.12), 0.016, sides=5)
    with comp(P, "palm and knuckle pads", "TRIM", "glove", stitch=True, double_stitch=True, stitch_in=0.03):
        abox(P, (-0.33, -1.10, -0.468), (0.31, -0.84, -0.40), skip=("+z",), bevel=0.026,
             bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
        abox(P, (-0.458, -1.10, -0.32), (-0.40, -0.86, 0.30), skip=("+x",), bevel=0.026,
             bev_edges=[("-x", "+y"), ("-x", "-y"), ("-x", "+z"), ("-x", "-z")])
    with comp(P, "wrist strap", "FASTENING", "strap", stitch=True, stitch_in=0.018, wrap=(arm, -0.72)):
        limb_band(P, arm, -0.765, -0.67, out=0.07, inner=0.04, bevel=0.03, chamfer=0.05)
    with comp(P, "strap buckle", "FASTENING", "steel"):
        buckle(P, (-0.445, -0.718, 0.0), (-1, 0, 0), (0, 1, 0), 0.10, 0.07, bar=0.026, depth=0.028)
    with comp(P, "flared cuff", "DETAIL", "glove", stitch=True, stitch_in=0.03):
        # R2 fix (check 16): both rings closed underneath (from below, the open cuffs showed their insides)
        frustum(P, -0.66, -0.42, (-0.415, 0.34, -0.415, 0.415), (-0.455, 0.34, -0.455, 0.455), skip=(), bevel=0.026, arm=arm)
        frustum(P, -0.44, -0.40, (-0.465, 0.35, -0.465, 0.465), (-0.475, 0.35, -0.475, 0.475), skip=(), bevel=0.0, arm=arm)




def shape_cube(s, t):
    hexd = np.maximum(np.abs(s) * 0.866 + np.abs(t) * 0.5, np.abs(t)) - 0.36
    ring = np.abs(hexd) - 0.035
    spokes = np.minimum(np.minimum(sd_seg(s, t, 0, 0, 0, 0.36, 0.03), sd_seg(s, t, 0, 0, -0.312, -0.18, 0.03)), sd_seg(s, t, 0, 0, 0.312, -0.18, 0.03))
    return np.minimum(ring, np.maximum(spokes, hexd))


def p_builder_cap(P, c):
    with comp(P, "crown", "SHELL", "cap", stitch=False):
        # R2 fix (check 16): the upright edges round at 0.10, not 0.30, so the head's top edge and corners stay inside the
        # crown (they stood out of it all round); the six panel seams follow the new shoulder
        lo, hi = Vector((-0.80, 0.20, -0.80)), Vector((0.80, 0.86, 0.80))
        RS, RT = 0.10, 0.30
        rounded_cap(P, lo, hi, RT, cuts=(((0, -1, 0), (0, 0.33, 0), True),), r_side=RS)
        top = Vector((0, 0.86, 0))
        for k in range(6):
            a = math.radians(30 + 60 * k)
            d = Vector((math.sin(a), 0, -math.cos(a)))
            nf = Vector((0, 0, math.copysign(1.0, d.z))) if abs(d.z) >= abs(d.x) else Vector((math.copysign(1.0, d.x), 0, 0))
            q1 = d * ((0.80 - RS) / max(abs(d.x), abs(d.z)))
            seam = [top + d * 0.05 + Vector((0, -0.004, 0))]
            for th in (0.0, 45.0, 90.0):
                t = math.radians(th)
                on = q1 + nf * (RS * math.sin(t)) + Vector((0, 0.86 - RT + RT * math.cos(t), 0))
                nrm = (nf * (math.sin(t) / RS) + Vector((0, math.cos(t) / RT, 0))).normalized()
                seam.append(on - nrm * 0.004)
            for i in range(len(seam) - 1):
                rod(P, seam[i], seam[i + 1], 0.017, sides=5)
    with comp(P, "top button", "DETAIL", "cap"):
        blob(P, (0, 0.866, 0), (0.07, 0.03, 0.07), n_lon=8, n_lat=1, poles=(True, False), cuts=(((0, -1, 0), (0, 0.85, 0), True),))
    with comp(P, "brim", "TRIM", "cap", stitch=True, double_stitch=True, stitch_in=0.04, relief="free"):
        out = [(-0.62, 0.0), (0.62, 0.0), (0.58, 0.20), (0.42, 0.34), (0.0, 0.42), (-0.42, 0.34), (-0.58, 0.20)]
        e_v = rot_x((0, 0, -1), 10)
        plate(P, Vector((0.0, 0.31, -0.76)), Vector((1, 0, 0)), e_v, out, -0.03, 0.03, bevel=0.022)
    with comp(P, "sweatband", "TRIM", "cap", stitch=True, stitch_in=0.03, grime=(0.20, 0.30)):
        head_ring(P, 0.20, 0.34, off=0.045, bevel=0.03, chamfer=0.045)
    with comp(P, "back strap", "FASTENING", "strap", stitch=False):
        abox(P, (-0.30, 0.215, 0.80), (0.30, 0.285, 0.835), skip=("-z",), bevel=0.0)
    with comp(P, "slide", "FASTENING", "steel"):
        abox(P, (-0.07, 0.19, 0.82), (0.05, 0.31, 0.865), bevel=0.014)
    with comp(P, "block emblem", "DETAIL", "strap", stitch=True, stitch_in=0.02,
              decal=emblem_decal(planar((0.0, 0.47, -0.83), (1, 0, 0), (0, 1, 0), 0.22), shape_cube, "#E6C878", w=0.05, normal=(0, 0, -1))):
        plate(P, Vector((0.0, 0.47, -0.80)), Vector((1, 0, 0)), Vector((0, 1, 0)), [(-0.11, -0.11), (0.11, -0.11), (0.11, 0.11), (-0.11, 0.11)],
              -0.004, 0.03, bevel=0.012)
    with comp(P, "pencil", "DETAIL", "pencil", relief="free"):
        rod(P, (0.83, 0.37, 0.20), (0.83, 0.37, -0.17), 0.028, sides=6, phase=0.5)
        prism(P, (0.83, 0.37, -0.195), (0, 0, -1), 0.018, 0.024, sides=6)


# ─── Miner: ore sack at the right hip, lit lantern, boiled-leather hard hat ──


def reg_miner(c):
    mat(c, "belt", "leather", "#3A3029", "#2A221C", "#5A4A3E", thread="#8E7E66")
    mat(c, "canvas", "canvas", "#A89A78", "#7E7258", "#C4B894", thread="#E6DCC4")
    mat(c, "rope", "rope", "#B89A62", "#8A7044", "#D4B67A")
    mat(c, "ore", "ore", "#C9C2B8", "#8E8880", "#E2DCD2", edge="#F2EEE6")
    mat(c, "coal", "ore", "#2A2A2E", "#18181C", "#4A4A52", edge="#7A7A84")
    metal(c, "iron", "iron")
    metal(c, "steel", "steel")
    mat(c, "glass", "lit", "#FFD27A", "#E8A94A", "#FFF4D0")
    mat(c, "candle", "plain", "#F4EBD0", "#C8BC9E", "#FFFFFF")
    mat(c, "hat", "leather", "#7A5A3A", "#5A3F26", "#9C7A52", thread="#C8A878")
    mat(c, "lens", "lit", "#FFE7A8", "#F2C66A", "#FFFFF0")


def p_miner_sack(P, c):
    with comp(P, "belt", "SHELL", "belt", stitch=True, stitch_in=0.035):
        belt_ring(P, -1.10, -0.81, out=0.05, bevel=0.028)  # R2 fix: 0.03 taller, so the body gear still outweighs the hat (check 7)
    with comp(P, "buckle", "FASTENING", "steel"):
        buckle(P, (0.0, -0.97, -0.425), (0, 0, -1), (0, 1, 0), 0.11, 0.16, bar=0.032, depth=0.03)
    with comp(P, "hip ring and drawstring", "FASTENING", "steel", relief="free"):
        arcbar(P, (0.825, -1.19, 0.17), (0, 1, 0), (0, 0, 1), 0.065, 0.017, 0.0, math.tau, 8, sides=5)
    with comp(P, "hanger tab", "FASTENING", "belt", stitch=False):
        # R2 fix (check 16): a leather tab from under the belt through the hip ring, so the sack hangs from the belt (the
        # ring stood 0.05 off the belt's right side, and the whole sack floated)
        abox(P, (0.745, -1.135, 0.145), (0.84, -1.105, 0.195), bevel=0.0)
    with comp(P, "rope", "FASTENING", "rope"):
        for k in range(10):
            a0, a1 = math.tau * k / 10, math.tau * (k + 1) / 10
            r = 0.158
            p0 = Vector((1.04 + r * math.cos(a0), -1.265 + 0.012 * (k % 2), 0.17 + r * math.sin(a0)))
            p1 = Vector((1.04 + r * math.cos(a1), -1.265 - 0.012 * (k % 2), 0.17 + r * math.sin(a1)))
            rod(P, p0, p1, 0.022, sides=5, extend=0.012)
        rod(P, (0.98, -1.27, 0.03), (0.96, -1.40, -0.015), 0.016, sides=5)
        rod(P, (0.83, -1.20, 0.13), (0.91, -1.25, 0.11), 0.016, sides=5)
    with comp(P, "sack", "TRIM", "canvas", stitch=False, grime=(-1.78, -1.55)):
        blob(P, (1.04, -1.52, 0.17), (0.21, 0.26, 0.19), n_lon=12, n_lat=4, cuts=(((0, 1, 0), (0, -1.28, 0), True),))
        frustum(P, -1.30, -1.21, (0.91, 1.17, 0.04, 0.30), (0.88, 1.20, 0.01, 0.33), skip=("+y",))
        for ang in (-40, 15, 70):
            a = math.radians(ang)
            p0 = Vector((1.04 + 0.17 * math.cos(a), -1.33, 0.17 - 0.16 * math.sin(a)))
            p1 = Vector((1.04 + 0.205 * math.cos(a), -1.62, 0.17 - 0.185 * math.sin(a)))
            rod(P, p0, p1, 0.02, sides=5)
    with comp(P, "sack patch", "TRIM", "canvas", stitch=True, stitch_in=0.02):
        plate(P, Vector((1.135, -1.53, -0.002)), Vector((-0.6, 0, -0.35)), Vector((0, 1, 0)), [(-0.05, -0.055), (0.05, -0.055), (0.05, 0.05), (-0.05, 0.05)],
              -0.012, 0.022, bevel=0.008)
    if True:
        for at, rad, m_, ph in (((0.98, -1.19, 0.12), (0.08, 0.065, 0.075), "ore", 0.3), ((1.11, -1.185, 0.22), (0.075, 0.06, 0.07), "coal", 1.1),
                                ((1.08, -1.20, 0.07), (0.065, 0.055, 0.06), "ore", 2.0), ((0.99, -1.20, 0.25), (0.06, 0.05, 0.055), "coal", 0.7)):
            with comp(P, "ore and coal", "DETAIL", m_, relief="free"):
                blob(P, at, rad, n_lon=6, n_lat=2, phase=ph, smooth=False)
    with comp(P, "pick tab", "DETAIL", "belt", stitch=True, stitch_in=0.02,
              decal=emblem_decal(planar((-0.44, -0.985, -0.47), (1, 0, 0), (0, 1, 0), 0.20), shape_crossed_picks, "#1E1814", mode="stamp", w=0.06,
                                 normal=(0, 0, -1))):
        plate(P, Vector((-0.44, -0.985, -0.43)), Vector((-1, 0, 0)), Vector((0, 1, 0)), [(-0.11, -0.11), (0.11, -0.11), (0.11, 0.07), (0.0, 0.11), (-0.11, 0.07)],
              -0.004, 0.034, bevel=0.012)


def p_miner_lantern(P, c):
    with comp(P, "frame", "SHELL", "iron", grime=(-1.90, -1.80)):
        abox(P, (-0.23, -1.89, -0.23), (0.23, -1.775, 0.23), bevel=0.028)
        abox(P, (-0.205, -1.445, -0.205), (0.205, -1.395, 0.205), bevel=0.0)
        for x in (-0.18, 0.18):
            for z in (-0.18, 0.18):
                abox(P, (x - 0.028, -1.80, z - 0.028), (x + 0.028, -1.44, z + 0.028), bevel=0.012)
    with comp(P, "cap", "TRIM", "iron", relief="free"):
        frustum(P, -1.397, -1.31, (-0.19, 0.19, -0.19, 0.19), (-0.08, 0.08, -0.08, 0.08), skip=("-y",), bevel=0.026)
        prism(P, (0, -1.29, 0), (0, 1, 0), 0.06, 0.025, sides=8, cap_bevel=0.012)
    for nrm in ((0, 0, -1), (0, 0, 1), (-1, 0, 0), (1, 0, 0)):
        n_ = Vector(nrm)
        t_ = Vector((0, 1, 0)).cross(n_)
        for o_ in (-0.1, 0.1):
            rivet(P, n_ * 0.205 + t_ * o_ + Vector((0, -1.42, 0)), n_, r=0.017, h=0.011, mat="iron")
    with comp(P, "bail", "FASTENING", "iron", relief="free"):
        arcbar(P, (0, -1.28, 0), (1, 0, 0), (0, 1, 0), 0.20, 0.019, 0.0, math.pi, 7, sides=5)
        for sx in (-1, 1):
            prism(P, (sx * 0.20, -1.30, 0), (1, 0, 0), 0.03, 0.02, sides=8)
            # R2 fix (check 16): an upright lug from the frame's top plate carries each pivot (the lantern hung free of its bail)
            abox(P, (sx * 0.20 - 0.016, -1.40, -0.035), (sx * 0.20 + 0.016, -1.29, 0.035), bevel=0.01)
    with comp(P, "panes, candle and flame", "DETAIL", "glass", relief="free",
              decal=lambda X: lantern_glow(X)):
        abox(P, (-0.155, -1.795, -0.155), (0.155, -1.445, 0.155), bevel=0.026)
    with comp(P, "candle", "DETAIL", "candle", relief="free"):
        prism(P, (0, -1.74, 0), (0, 1, 0), 0.045, 0.05, sides=6)


def lantern_glow(X):
    """The lit panes: a flame and candle silhouette on each pane, painted, glowing warm toward the middle."""
    p = X["pos"]
    n = X["nrm"]
    up = (p[:, 1] + 1.62) / 0.17
    side = np.where(np.abs(n[:, 0]) > np.abs(n[:, 2]), p[:, 2], p[:, 0]) / 0.155
    flame = np.clip(1 - np.hypot(side * 2.6, (up - 0.05) * 1.3), 0, 1)
    candle = (np.abs(side) < 0.28) & (up < -0.25)
    rgb = mixc(hx("#FFF8E0")[None, :] * np.ones((len(p), 1)), hx("#FFB84A")[None, :], 1 - flame)
    a = np.clip(flame * 1.6, 0, 1) * 0.9
    rgb[candle] = hx("#E8DCC0")
    a = np.where(candle, 0.85, a)
    return rgb, a


def p_miner_hardhat(P, c):
    with comp(P, "dome", "SHELL", "hat", stitch=False, decal=emblem_decal(planar((0.0, 0.70, 0.0), (1, 0, 0), (0, 0, -1), 1.6),
                                                                           lambda s, t: np.minimum(sd_circle(s, t, 0.18, 0.10, 0.07), sd_circle(s, t, -0.22, -0.12, 0.06)),
                                                                           "#5A3F26", w=0.06)):
        # R2 fix: the upright edges round at 0.08 (check 16 "cover": the head's corners stood out of the 0.36 rounding) and
        # the crown sits 0.09 lower, so the hat's share of the card stays under the body gear's (check 7)
        lo, hi = Vector((-0.79, 0.34, -0.79)), Vector((0.79, 0.84, 0.79))
        rounded_cap(P, lo, hi, 0.22, cuts=(((0, -1, 0), (0, 0.43, 0), True),), r_side=0.08)
    with comp(P, "centre ridge", "SHELL", "hat"):
        plate(P, Vector((0, 0.0, 0.0)), Vector((0, 0, -1)), Vector((0, 1, 0)), [(-0.50, 0.74), (0.0, 0.865), (0.50, 0.74), (0.50, 0.68), (-0.50, 0.68)],
              -0.045, 0.045, bevel=0.026)  # R2 fix: 0.09 lower with the crown
    with comp(P, "rolled rim", "TRIM", "hat", stitch=True, stitch_in=0.03, relief="free"):
        pts = []
        for k in range(16):
            a = math.tau * k / 16
            pts.append((0.85 * math.cos(a), -math.sin(a) * (0.95 if math.sin(a) > 0 else 0.85)))  # R2 fix: 0.03-0.05 narrower (check 7)
        plate(P, Vector((0, 0, 0)), Vector((1, 0, 0)), Vector((0, 0, -1)), pts, 0.30, 0.37, bevel=0.024)
        head_ring(P, 0.34, 0.44, off=0.075, bevel=0.03, chamfer=0.05)
    with comp(P, "lamp strap", "FASTENING", "hat", stitch=True, stitch_in=0.018):
        abox(P, (-0.11, 0.47, -0.835), (0.11, 0.76, -0.79), skip=("+z",), bevel=0.02, bev_edges=[("-z", "+x"), ("-z", "-x")])  # R2 fix: lower crown
    for s in (-1, 1):
        for y in (0.50, 0.62):
            rivet(P, (s * 0.786, y, -0.30), (s, 0, 0), r=0.035, h=0.02, mat="steel")  # R2 fix: on the dome (they floated 0.04 off it)
    with comp(P, "lamp housing", "DETAIL", "iron", relief="free"):
        # R2 fix: the lamp sits 0.04 lower and a size smaller with the lower crown (check 7: the hat's share of the card)
        abox(P, (-0.13, 0.60, -0.92), (0.13, 0.80, -0.81), bevel=0.028)
        prism(P, (0, 0.70, -0.945), (0, 0, 1), 0.13, 0.04, sides=12, cap_bevel=0.024)
    with comp(P, "lens", "DETAIL", "lens", relief="free"):
        prism(P, (0, 0.70, -0.98), (0, 0, 1), 0.10, 0.012, sides=12, cap_bevel=0.008)


# ─── Scout: teal neckerchief with a steel slide, laced compass bracer, goggles ─


def reg_scout(c):
    mat(c, "teal", "cloth", "#2F7F7A", "#1F5C58", "#4FA39C", thread="#F4F4F0")
    mat(c, "leather", "leather", "#8E6340", "#5A3A22", "#A87A52", thread="#EAD9B0")
    mat(c, "strap", "leather", "#6E4527", "#4A2E1A", "#8E6340", thread="#EAD9B0")
    mat(c, "lace", "rope", "#EAD9B0", "#BCA878", "#F8EED0")
    metal(c, "steel", "steel")
    mat(c, "face", "plain", "#F2E6C8", "#C8BC9E", "#FFFFFF")
    mat(c, "lens", "glass", "#8EC6D0", "#4E8A96", "#CFE8EE")


def teal_dots(X):
    u, v = X["uvc"][:, 0], X["uvc"][:, 1]
    gx = np.round(u / 0.085)
    off = (gx % 2) * 0.0425
    d = np.hypot(u - gx * 0.085, ((v + off) % 0.085) - 0.0425)
    a = aa(d - 0.014, 0.008)
    return np.repeat(hx("#F4F4F0")[None, :], len(u), 0), a * 0.95


def p_scout_neck(P, c):
    with comp(P, "neck roll", "SHELL", "teal", decal=teal_dots):
        prism(P, (0, 1.02, -0.43), (1, 0, 0), 0.085, 0.70, sides=10)
        for s in (-1, 1):
            prism(P, (s * 0.70, 1.02, -0.03), (0, 0, 1), 0.08, 0.40, sides=10)
        for k in range(5):
            x = -0.52 + k * 0.26
            rod(P, (x - 0.06, 0.95, -0.50), (x + 0.07, 1.085, -0.47), 0.02, sides=5)
    with comp(P, "front flap", "TRIM", "teal", decal=teal_dots, stitch=True, stitch_in=0.02):
        plate(P, Vector((0, 0, -0.38)), Vector((-1, 0, 0)), Vector((0, 1, 0)), [(-0.46, 1.00), (0.46, 1.00), (0.06, 0.60), (-0.06, 0.60)],
              -0.004, 0.05, bevel=0.016)
        rod(P, (-0.22, 0.95, -0.436), (-0.03, 0.66, -0.432), 0.018, sides=5)
        rod(P, (0.22, 0.95, -0.436), (0.03, 0.66, -0.432), 0.018, sides=5)
    with comp(P, "slide ring", "FASTENING", "steel", decal=emblem_decal(planar((0.12, 1.03, -0.56), (1, 0, 0), (0, 1, 0), 0.16), shape_arrow,
                                                                           "#3A3E46", mode="stamp", w=0.06, normal=(0, 0, -1))):
        abox(P, (0.03, 0.92, -0.56), (0.21, 1.12, -0.32), bevel=0.026, bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x"), ("+y", "+x"), ("+y", "-x")])
    with comp(P, "knot", "DETAIL", "teal", decal=teal_dots):
        blob(P, (-0.30, 1.02, -0.49), (0.095, 0.07, 0.05), n_lon=9, n_lat=3)
        for xa, xb in ((-0.40, -0.31), (-0.29, -0.20)):
            plate(P, Vector(((xa + xb) / 2, 0.0, -0.415)), Vector((-1, 0, 0)), Vector((0, 1, 0)),
                  [(-(xb - xa) / 2 - 0.01, 0.95), ((xb - xa) / 2, 0.95), ((xb - xa) / 2 + 0.02, 0.70), (-(xb - xa) / 2 - 0.03, 0.72)], -0.02, 0.02, bevel=0.01)


def p_scout_bracer(P, c):
    arm = "Left Arm"
    with comp(P, "bracer", "SHELL", "leather", stitch=True, stitch_in=0.04, wrap=(arm, -0.70)):
        limb_band(P, arm, -0.97, -0.43, out=0.045, inner=0.035, bevel=0.022, chamfer=0.04)
    with comp(P, "rolled edges", "TRIM", "leather", stitch=False, wrap=(arm, -0.97)):
        limb_band(P, arm, -0.995, -0.945, out=0.07, inner=0.04, bevel=0.022, chamfer=0.05)
        limb_band(P, arm, -0.455, -0.405, out=0.07, inner=0.04, bevel=0.022, chamfer=0.05)
    with comp(P, "lacing", "FASTENING", "lace"):
        ys = (-0.86, -0.70, -0.54)
        for i in range(len(ys) - 1):
            for sx in (-1, 1):
                rod(P, (-0.11 * sx, ys[i], -0.43), (0.11 * sx, ys[i + 1], -0.43), 0.014, sides=4)
        for y in ys:
            rod(P, (-0.11, y, -0.428), (0.11, y, -0.428), 0.013, sides=4)
    for y in (-0.86, -0.70, -0.54):
        for x in (-0.12, 0.12):
            stud(P, (x, y, -0.42), (0, 0, -1), r=0.024, h=0.016, mat="steel", name="eyelets")
    with comp(P, "straps", "FASTENING", "strap", stitch=True, stitch_in=0.016, wrap=(arm, -0.88)):
        limb_band(P, arm, -0.915, -0.855, out=0.072, inner=0.04, bevel=0.03, chamfer=0.05, which=("outer", "back", "inner"))
        limb_band(P, arm, -0.545, -0.485, out=0.072, inner=0.04, bevel=0.03, chamfer=0.05, which=("outer", "back", "inner"))
    with comp(P, "strap buckles", "FASTENING", "steel"):
        for y in (-0.885, -0.515):
            buckle(P, (0.10, y, 0.447), (0, 0, 1), (0, 1, 0), 0.07, 0.05, bar=0.022, depth=0.026)
    with comp(P, "compass case", "DETAIL", "steel", relief="free"):
        prism(P, (-0.47, -0.70, 0.0), (1, 0, 0), 0.17, 0.03, sides=12, cap_bevel=0.012)
        abox(P, (-0.505, -0.535, -0.04), (-0.44, -0.495, 0.04), bevel=0.012)
    with comp(P, "compass face", "DETAIL", "face", relief="free",
              decal=emblem_decal(planar((-0.51, -0.70, 0.0), (0, 0, -1), (0, 1, 0), 0.26), shape_rose, "#5A3A22", w=0.05)):
        prism(P, (-0.505, -0.70, 0.0), (-1, 0, 0), 0.135, 0.008, sides=12)
    with comp(P, "needle", "DETAIL", "face", relief="free", decal=lambda X: compass_needle(X)):
        prism(P, (-0.515, -0.70, 0.0), (-1, 0, 0), 0.03, 0.008, sides=8)  # R2 fix: 0.016 thick (0.006 turned inside out)


def compass_needle(X):
    p = X["pos"]
    s, t = -p[:, 2] / 0.03, (p[:, 1] + 0.70) / 0.03
    north = (np.abs(s) < 0.4 * np.clip(1 - t, 0, 1)) & (t > 0)
    rgb = np.where(north[:, None], hx("#C9462C")[None, :], hx("#FFFFFF")[None, :])
    return rgb, np.ones(len(p)) * 0.95


def p_scout_goggles(P, c):
    with comp(P, "strap", "SHELL", "strap", stitch=True, stitch_in=0.03):
        head_ring(P, 0.30, 0.46, off=0.05, bevel=0.028, chamfer=0.045)
    with comp(P, "adjuster", "FASTENING", "steel"):
        buckle(P, (0.80, 0.38, 0.12), (1, 0, 0), (0, 1, 0), 0.10, 0.10, bar=0.026, depth=0.03, prong=False)
    ax = Vector((0.0, math.sin(math.radians(28)), -math.cos(math.radians(28))))
    with comp(P, "cups", "TRIM", "steel", relief="free"):
        for s in (-1, 1):
            cen = Vector((0.30 * s, 0.44, -0.79))
            prism(P, cen, ax, 0.19, 0.065, sides=12, cap_bevel=0.024)
            prism(P, cen + ax * 0.072, ax, 0.205, 0.016, sides=12, cap_bevel=0.008)
        abox(P, (-0.13, 0.41, -0.86), (0.13, 0.47, -0.80), bevel=0.014)
    with comp(P, "lenses", "DETAIL", "lens", relief="free", decal=lambda X: lens_glint(X, ax)):
        for s in (-1, 1):
            cen = Vector((0.30 * s, 0.44, -0.79))
            prism(P, cen + ax * 0.08, ax, 0.15, 0.012, sides=12, cap_bevel=0.008)


def lens_glint(X, ax):
    p = X["pos"]
    cx = np.where(p[:, 0] > 0, 0.30, -0.30)
    e2 = np.array(tuple(Vector((1, 0, 0)).cross(ax).normalized()))
    d = p - np.stack([cx, np.full(len(p), 0.44), np.full(len(p), -0.79)], 1)
    s, t = d[:, 0] / 0.15, d @ e2 / 0.15
    sky = sstep(-0.9, 0.9, t)
    rgb = mixc(hx("#4E8A96")[None, :] * np.ones((len(p), 1)), hx("#E8F6F8")[None, :], sky * 0.8)
    glint = np.clip(1 - np.hypot((s + 0.35) / 0.18, (t - 0.38) / 0.12), 0, 1)
    rgb = mixc(rgb, np.ones(3)[None, :], np.clip(glint * 2, 0, 1))
    return rgb, np.ones(len(p)) * 0.9


# ─── Knight: navy heater shield on the forearm's front, boiled-leather pauldron ─


def reg_knight(c):
    mat(c, "field", "painted", "#2E4A86", "#1E3260", "#4A68A8")
    mat(c, "chevron", "linen", "#E9E2CF", "#C8BEA4", "#F6F2E6", thread="#B8AE94")
    mat(c, "oak", "wood", "#8A5530", "#6E3F22", "#A06A40", grain=(0, 1, 0))
    mat(c, "strap", "leather", "#5A3A22", "#3E2616", "#7A5232", thread="#C8A878")
    metal(c, "rim", "blued")
    metal(c, "steel", "steel")
    mat(c, "leather", "leather", "#8A5A34", "#6A4226", "#A87444", thread="#E9E2CF")
    mat(c, "band", "cloth", "#2E4A86", "#1E3260", "#4A68A8", thread="#E9E2CF")


SH_N = Vector((-0.26, 0.0, -0.966)).normalized()  # the shield face's normal (arm frame), turned 15 degrees outward
SH_U = Vector((0.966, 0.0, -0.26)).normalized()   # across the face, toward the inner (+x) edge
SH_C = Vector((-0.24, -0.60, -0.426))            # the face's centre on its back plane (just clear of the arm's front)
SH_RIM_W = 0.056                                  # the rim's width, standing out from the body's edge


def rim_points(n, inset=0.03):
    """n points spaced evenly round the heater outline, inset onto the rim (u, v)."""
    pts = [Vector(q) for q in heater_pts(1.0)]
    segs = [(pts[i], pts[(i + 1) % len(pts)]) for i in range(len(pts))]
    total = sum((b - a).length for a, b in segs)
    out = []
    for k in range(n):
        t = total * (k + 0.5) / n
        for a, b in segs:
            L = (b - a).length
            if t <= L:
                d = (b - a).normalized()
                p = a + d * t + Vector((-d.y, d.x)) * inset
                out.append((p.x, p.y))
                break
            t -= L
    return out


def heater_pts(sc=1.0, w=1.10, h=1.40):
    half = [(0.5, 0.5), (0.5, 0.22), (0.497, 0.10), (0.485, -0.02), (0.462, -0.12), (0.43, -0.21), (0.385, -0.29), (0.33, -0.36), (0.26, -0.42),
            (0.18, -0.463), (0.09, -0.49), (0.0, -0.5)]
    # R2 fix (gear-7): the mirrored half runs back up to the top-left corner. It stopped at (-0.55, 0.31) before, so the
    # top edge ran on a diagonal, and the body (built along -SH_U) and the rim (along +SH_U) mirrored it two ways: a blue
    # flap stood past the rim at one top corner and the oak brace showed at the other.
    pts = [(x * w * sc, y * h * sc) for x, y in half] + [(-x * w * sc, y * h * sc) for x, y in reversed(half[:-1])]
    out = []
    for q in pts:
        if not out or (Vector(q) - Vector(out[-1])).length > 1e-6:
            out.append(q)
    mirrored = sorted((round(-x, 6) + 0.0, round(y, 6)) for x, y in out)
    if mirrored != sorted((round(x, 6) + 0.0, round(y, 6)) for x, y in out):
        raise RuntimeError("heater_pts: the outline is not mirror-symmetric")
    return out


def heater_excess(pts):
    """How far each point (part frame) stands outside the heater outline, measured in the shield face's plane (u along
    SH_U, v up): the envelope the body, the rim and the chevron are designed to stay inside (check 16)."""
    poly = [Vector(q) for q in heater_pts(1.0)]
    area = sum(poly[i].x * poly[(i + 1) % len(poly)].y - poly[(i + 1) % len(poly)].x * poly[i].y for i in range(len(poly)))
    if area < 0:
        poly.reverse()
    d = np.asarray(pts, dtype=float) - np.array(tuple(SH_C))
    uv = np.stack([d @ np.array(tuple(SH_U)), d[:, 1]], axis=1)
    best = np.full(len(uv), -1e9)
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        e = b - a
        if e.length < 1e-9:
            continue
        m = np.array((e.y, -e.x)) / e.length  # outward for a counter-clockwise outline
        best = np.maximum(best, (uv - np.array((a.x, a.y))) @ m)
    return best


def p_knight_shield(P, c):
    up = Vector((0, 1, 0))
    with comp(P, "shield body", "SHELL", "field", decal=lambda X: shield_wear(X), envelope=heater_excess):
        # the body: the heater outline, 0.10 thick at its edges, the face bowed 8 degrees each side of its centre line
        pts = heater_pts(1.0)
        bow = math.radians(8)
        extra = []
        for sgn in (-1, 1):
            nb = (SH_N * math.cos(bow) + SH_U * (sgn * math.sin(bow))).normalized()
            extra.append((nb, nb.dot(SH_C + SH_N * 0.14)))
        plate(P, SH_C, -SH_U, up, pts, 0.0, 0.16, bevel=0.0, extra=extra, tag="shield face")
    with comp(P, "rim", "TRIM", "rim", envelope=lambda q: heater_excess(q) - SH_RIM_W):
        pts0 = heater_pts(1.0)
        pts = []
        for i in range(len(pts0)):
            a0, b0 = Vector(pts0[i]), Vector(pts0[(i + 1) % len(pts0)])
            nseg = max(1, int(math.ceil((b0 - a0).length / 0.2)))
            for s_ in range(nseg):
                pts.append(tuple(a0 + (b0 - a0) * (s_ / nseg)))
        m = len(pts)
        for i in range(m):
            a, b = Vector(pts[i]), Vector(pts[(i + 1) % m])
            d2 = (b - a).normalized()
            inward = Vector((-d2.y, d2.x))  # the outline runs clockwise, so this points out: the rim wraps the body's edge
            # each end runs on by 0.012 plus the miter of its corner, so the rim's outer corner is closed (the top corners
            # left an open notch before)
            t0 = (a - Vector(pts[i - 1])).normalized().angle(d2)
            t1 = d2.angle((Vector(pts[(i + 2) % m]) - b).normalized())
            e0, e1 = 0.012 + SH_RIM_W * math.tan(t0 / 2), 0.012 + SH_RIM_W * math.tan(t1 / 2)
            cm = (a + b) / 2 + d2 * ((e1 - e0) / 2) + inward * (SH_RIM_W / 2)
            centre = SH_C + SH_U * cm.x + up * cm.y + SH_N * (0.10 - 0.06 * min(1.0, abs(cm.x) / 0.55) + 0.025)
            ax_al = (SH_U * d2.x + up * d2.y).normalized()
            ax_in = (SH_U * inward.x + up * inward.y).normalized()
            obox(P, centre, ((b - a).length / 2 + (e0 + e1) / 2, SH_RIM_W / 2, 0.05), axes=(ax_al, ax_in, SH_N), bevel=0.026,
                 bev_edges=[("+z", "-y"), ("+z", "+y")])
    for (u, v) in rim_points(16):
        bowz = 0.10 - 0.06 * min(1.0, abs(u) / 0.55) + 0.025 + 0.05
        rivet(P, SH_C + SH_U * u + up * v + SH_N * (bowz - 0.004), SH_N, r=0.03, h=0.02, mat="rim", name="rim rivets", role="TRIM")
    with comp(P, "chevron", "DETAIL", "chevron", stitch=True, stitch_in=0.02, envelope=heater_excess):
        for sgn in (-1, 1):
            # one arm of an inverted V, its outer end low at the rim, raised 0.015 on the face
            a2 = Vector((0.0, 0.18))
            b2 = Vector((sgn * 0.50, -0.20))
            d2 = (b2 - a2).normalized()
            nrm2 = Vector((-d2.y, d2.x)) * sgn
            w = 0.075
            quad = [a2 + nrm2 * w + d2 * (-0.06), a2 - nrm2 * w + d2 * (-0.06 if sgn > 0 else -0.06), b2 - nrm2 * w, b2 + nrm2 * w]
            facing = (SH_N * math.cos(math.radians(8)) + SH_U * (sgn * math.sin(math.radians(8)))).normalized()
            eu = (SH_U - facing * SH_U.dot(facing)).normalized()
            ev = facing.cross(eu).normalized()
            base = SH_C + SH_N * 0.14
            plate(P, base + facing * (0.0), eu, ev, [tuple(q) for q in quad], -0.01, 0.017, bevel=0.008)
    with comp(P, "oak brace", "FASTENING", "oak"):
        n = SH_N
        faces = {"F": (n, n.dot(SH_C) + 0.004), "K": ((0, 0, 1), -0.375 + 0.004), "T": ((0, 1, 0), -0.05), "B": ((0, -1, 0), 1.18),
                 "L": ((-1, 0, 0), 0.30), "R": ((1, 0, 0), 0.32)}
        solid(P, faces, [("T", "L", 0.026), ("T", "R", 0.026), ("B", "L", 0.026), ("B", "R", 0.026)], corners=False, skip=("K", "F"))
    for y0 in (-1.05, -0.38):
        with comp(P, "enarmes", "FASTENING", "strap", stitch=True, stitch_in=0.016, wrap=("Left Arm", y0 + 0.05)):
            limb_band(P, "Left Arm", y0, y0 + 0.10, out=0.04, inner=0.03, bevel=0.0, chamfer=0.03)
    with comp(P, "enarme buckles", "FASTENING", "steel"):
        for y0 in (-1.05, -0.38):
            buckle(P, (-0.20, y0 + 0.05, 0.415), (0, 0, 1), (0, 1, 0), 0.075, 0.055, bar=0.022, depth=0.026)


def shield_wear(X):
    """Chips showing the wood near the rim, and a dented, scuffed lower corner."""
    p = X["pos"]
    d = p - np.array(tuple(SH_C))
    u = d @ np.array(tuple(SH_U))
    v = p[:, 1] - SH_C.y
    nz = vnoise2(u * 18, v * 18, 5)
    near_rim = 1 - np.clip(X["D"] / 0.09, 0, 1)
    chip = (nz > 0.80) & (near_rim > 0.2)
    rgb = np.repeat(hx("#A06A40")[None, :], len(p), 0)
    a = chip.astype(float) * 0.95
    dent = np.clip(1 - np.hypot((u + 0.30) / 0.12, (v + 0.32) / 0.10), 0, 1)
    rgb = np.where((dent > 0)[:, None], hx("#1E3260")[None, :], rgb)
    a = np.maximum(a, dent * 0.5)
    return rgb, a



def chevron_sd(s, t):
    a = sd_seg(s, t, -0.40, -0.25, 0.0, 0.22, 0.07)
    b = sd_seg(s, t, 0.40, -0.25, 0.0, 0.22, 0.07)
    return np.minimum(a, b)


# R2 fix (gear-7): the shoulder domes are superquadrics, (p, q) per class. An ellipsoid this low (its crest held at the
# arm top + SHOULDER_CREST_MAX) cannot reach the arm's front, back and outer top edges inside its box, so the arm's
# corner stood out of the dome; a squarer plan (p) and a flatter crest (q) cover them (check 16 "cover").
SHOULDER_EX = {"Knight": (3.0, 4.0), "Tank": (2.0, 4.0), "Forager": (3.5, 4.0)}


def p_knight_pauldron(P, c):
    cuts = shoulder_cuts()
    C, Rc = (0.10, 0.80, 0.0), (0.50, 0.45, 0.47)
    ex = SHOULDER_EX["Knight"]
    with comp(P, "cop", "SHELL", "leather", stitch=True, stitch_in=0.035):
        dome(P, C, Rc, 0.82, planes=cuts, x_in=-0.33, ex=ex)
    with comp(P, "edge band", "DETAIL", "band", stitch=True, stitch_in=0.018,
              decal=emblem_decal(planar((0.585, 0.875, 0.0), (0, 0, -1), (0, 1, 0), 0.26), chevron_sd, "#E9E2CF", w=0.05, normal=(1, 0, 0), front=0.3)):
        shell_band(P, C, (0.512, 0.45, 0.482), 0.825, 0.93, -84, 84, 10, t=0.04, bevel=0.012, ex=ex)  # R2 fix: 0.012 out (check 13 relief)
    with comp(P, "lames", "TRIM", "rim", relief="volume"):
        shell_band(P, (0.10, 0.78, 0.0), (0.50, 0.50, 0.45), 0.70, 0.835, -80, 80, 9, t=0.036, bevel=0.014)
    with comp(P, "lames", "TRIM", "rim", relief="volume"):
        shell_band(P, (0.10, 0.78, 0.0), (0.515, 0.52, 0.46), RIGHT_ARM_MIN_Y, 0.715, -78, 78, 9, t=0.036, bevel=0.014)
    for zz in (-0.30, 0.30):
        with comp(P, "lame straps", "FASTENING", "strap"):
            dome_strap(P, (0.10, 0.78, 0.0), (0.53, 0.53, 0.475), zz, 0.60, 0.86, planes=cuts)
    for el, yy in ((0.0, 0.77), (-0.0, 0.645)):
        for az in (-42, 0, 42):
            a = math.radians(az)
            rr = (0.515, 0.51, 0.465) if yy > 0.7 else (0.53, 0.53, 0.475)
            d = Vector((math.cos(a), (yy - 0.78) / 0.5, math.sin(a)))
            p, n = on_dome((0.10, 0.78, 0.0), rr, d)
            rivet(P, p - n * 0.004, n, r=0.024, h=0.016, mat="steel")
    with comp(P, "arm strap", "FASTENING", "strap", stitch=True, stitch_in=0.016, wrap=("Right Arm", 0.67)):
        limb_band(P, "Right Arm", 0.62, 0.72, out=0.045, inner=0.035, bevel=0.0, chamfer=0.03)
    with comp(P, "strap buckle", "FASTENING", "steel"):
        buckle(P, (-0.12, 0.67, -0.42), (0, 0, -1), (0, 1, 0), 0.07, 0.06, bar=0.022, depth=0.026)


def p_tank_pauldron(P, c, mirror=False):
    sx = -1.0 if mirror else 1.0
    cuts = shoulder_cuts()
    C, Rc = (0.11, 0.78, 0.0), (0.55, 0.47, 0.52)
    ex = SHOULDER_EX["Tank"]
    with comp(P, "cop", "SHELL", "iron"):
        dome(P, C, Rc, 0.80, planes=cuts, mirror=mirror, x_in=-0.33, n_lon=14, n_lat=4, ex=ex)
    with comp(P, "rolled edge", "SHELL", "iron"):
        rim_ring(P, C, (0.555, 0.47, 0.525), 0.815, segs=6, r=0.036, a0=-62, a1=62, mirror=mirror, ex=ex)
    p_, n_ = on_dome(C, Rc, (1.0, 0.30, 0.0), mirror, ex=ex)
    eu_, ev_ = surface_frame(n_)
    with comp(P, "tower emblem", "DETAIL", "iron", decal=tower_stamp(p_ + n_ * 0.02, eu_, ev_ * -1, 0.26, n_)):
        plate(P, p_ - n_ * 0.004, eu_, ev_, [(-0.12, -0.13), (0.12, -0.13), (0.12, 0.09), (0.0, 0.15), (-0.12, 0.09)], -0.004, 0.022, bevel=0.01)
    with comp(P, "lames", "TRIM", "iron", relief="volume"):
        shell_band(P, (0.11, 0.76, 0.0), (0.55, 0.50, 0.49), 0.69, 0.825, -80, 80, 8, t=0.04, bevel=0.016, mirror=mirror)
    with comp(P, "lames", "TRIM", "iron", relief="volume"):
        shell_band(P, (0.11, 0.76, 0.0), (0.565, 0.52, 0.50), RIGHT_ARM_MIN_Y, 0.71, -78, 78, 8, t=0.04, bevel=0.016, mirror=mirror)
    for zz in (-0.36, 0.36):
        with comp(P, "lame straps", "FASTENING", "strap", stitch=True, stitch_in=0.014):
            dome_strap(P, (0.11, 0.76, 0.0), (0.58, 0.53, 0.515), zz, 0.60, 0.84, w=0.05, mirror=mirror, planes=cuts)
    for yy, rr in ((0.757, (0.564, 0.51, 0.504)), (0.645, (0.58, 0.53, 0.514))):
        for az in (-50, -12, 12, 50):
            a = math.radians(az)
            d = Vector((math.cos(a), (yy - 0.76) / 0.5, math.sin(a)))
            p, n = on_dome((0.11, 0.76, 0.0), rr, d, mirror)
            rivet(P, p - n * 0.004, n, r=0.026, h=0.016, mat="iron")
    arm = "Left Arm" if mirror else "Right Arm"
    with comp(P, "arm strap", "FASTENING", "strap", stitch=True, stitch_in=0.016, wrap=(arm, 0.67)):
        limb_band(P, arm, 0.62, 0.72, out=0.045, inner=0.035, bevel=0.0, chamfer=0.03)
    with comp(P, "strap buckle", "FASTENING", "iron"):
        buckle(P, (-sx * 0.12, 0.67, -0.42), (0, 0, -1), (0, 1, 0), 0.07, 0.06, bar=0.022, depth=0.026)


def p_tank_pauldron_l(P, c):
    p_tank_pauldron(P, c, mirror=True)


def p_forager_mantle(P, c):
    cuts = shoulder_cuts()
    C, Rp = (0.10, 0.80, 0.0), (0.48, 0.42, 0.49)  # R2 fix: wider and deeper (inside its box) so the pad covers the arm top
    ex = SHOULDER_EX["Forager"]
    with comp(P, "pad", "SHELL", "pad", stitch=True, stitch_in=0.035):
        dome(P, C, Rp, 0.66, planes=cuts, x_in=-0.33, ex=ex)
    leaves = []
    with comp(P, "leaves", "TRIM", "leaf", decal=lambda X: leaf_veins(X)):
        # the oak leaf over the top: three lobes from its stem near the crest, lying on the pad
        for dz, w, L, tilt in ((-0.16, 0.20, 0.30, -28), (0.0, 0.25, 0.36, 0), (0.16, 0.20, 0.30, 28)):
            p, n = on_dome(C, Rp, (0.05, 1.0, dz), ex=ex)
            eu, ev = surface_frame(n, down=(1.0, -0.2, dz * 2.2))
            o = p + n * 0.006
            plate(P, o, eu, ev, [(-w / 2, -0.04), (w / 2, -0.04), (w / 2 * 0.85, L * 0.55), (0.0, L), (-w / 2 * 0.85, L * 0.55)], -0.012, 0.022, bevel=0.01)
    for i, (az, el, m_) in enumerate(((-40, 24, "leaf"), (-14, 17, "leaf"), (14, 20, "autumn"), (40, 13, "leaf"))):
        a, e = math.radians(az), math.radians(el)
        p, n = on_dome(C, Rp, (math.cos(e) * math.cos(a), math.sin(e), math.cos(e) * math.sin(a)), ex=ex)
        eu, ev = surface_frame(n, down=(0.25, -1.0, 0.1 * math.sin(a)))
        o = p + n * 0.004
        with comp(P, "leaves", "TRIM", m_, decal=lambda X, m__=m_: leaf_veins(X, "#E0A050" if m__ == "autumn" else "#8FAE4A")):
            plate(P, o, eu, ev, [(-0.14, -0.06), (0.14, -0.06), (0.17, 0.11), (0.09, 0.22), (0.0, 0.27), (-0.09, 0.22), (-0.17, 0.11)],
                  -0.010, 0.024, bevel=0.01)
            tip = o + ev * 0.27 + n * 0.012
            plate(P, tip, eu, (ev + n * 1.4).normalized(), [(-0.035, -0.02), (0.035, -0.02), (0.0, 0.055)], -0.009, 0.011)
        leaves.append((o, ev, n))
    with comp(P, "midribs", "DETAIL", "leaf"):
        for o, ev, n in leaves:
            rod(P, o + ev * 0.0 + n * 0.024, o + ev * 0.26 + n * 0.024, 0.011, sides=4)
    with comp(P, "fern frond", "DETAIL", "fern"):
        for k in range(5):
            p, n = on_dome(C, Rp, (0.35, 0.95 - 0.12 * k, 0.55 + 0.05 * k), ex=ex)
            eu, ev = surface_frame(n, down=(1, -0.3, 0.2))
            plate(P, p + n * 0.004, eu, ev, [(-0.013, 0.0), (0.013, 0.0), (0.010, 0.10), (-0.010, 0.10)], 0.0, 0.018)
    with comp(P, "twine and arm strap", "FASTENING", "twine", wrap=("Right Arm", 0.66)):
        limb_band(P, "Right Arm", 0.60, 0.68, out=0.045, inner=0.035, bevel=0.0, chamfer=0.03)
        for zz in (-0.20, 0.20):
            p1, n1 = on_dome(C, Rp, (0.95, -0.25, zz * 1.4), ex=ex)
            rod(P, Vector((0.39, 0.66, zz)), p1 + n1 * 0.01, 0.015, sides=4)
        rod(P, (-0.33, 1.08, -0.39), (0.32, 1.13, -0.40), 0.016, sides=4)


# ─── Forager: leaf mantle on the camera-side shoulder, basket at the front-left hip, bandana ─


def reg_forager(c):
    mat(c, "strap", "leather", "#7A5A30", "#5A3F20", "#94704A", thread="#D8C08A")
    mat(c, "wicker", "wicker", "#C9A060", "#9C7638", "#E0BC80")
    mat(c, "greens", "leaf", "#6E9A3C", "#4A6A26", "#8FAE4A")
    mat(c, "fern", "leaf", "#4E7A2A", "#36561C", "#6E9A3C")
    mat(c, "bolete", "plain", "#8A5A30", "#5E3A1C", "#A87448")
    mat(c, "stem", "plain", "#EFE6D2", "#C8BC9E", "#F8F2E4")
    mat(c, "leaf", "leaf", "#5E7A2E", "#3E5420", "#8FAE4A")
    mat(c, "autumn", "leaf", "#C9822E", "#8E5418", "#E0A050")
    mat(c, "twine", "rope", "#B89A62", "#8A7044", "#D4B67A")
    mat(c, "pad", "leather", "#7A5A30", "#5A3F20", "#94704A", thread="#D8C08A")
    mat(c, "bandana", "cloth", "#5E7A2E", "#3E5420", "#7E9A44", thread="#C8D8A0")
    metal(c, "steel", "steel")


def leaf_veins(X, base_light="#8FAE4A"):
    """Painted veins: a light midrib along the chart's long axis and side veins."""
    u, v = X["uvc"][:, 0], X["uvc"][:, 1]
    cu, cv = u - np.median(u), v - np.median(v)
    rib = aa(np.abs(cv) - 0.008, 0.008)
    side = aa(np.abs(((cu - np.abs(cv) * 1.2) / 0.07) % 1.0 - 0.5) * 0.07 - 0.004, 0.006) * (np.abs(cv) < 0.12)
    a = np.clip(rib * 0.7 + side * 0.35, 0, 1)
    return np.repeat(hx(base_light)[None, :], len(u), 0), a


def wicker_weave(X):
    """Over-under: alternate strips darker where they pass under."""
    u, v = X["uvc"][:, 0], X["uvc"][:, 1]
    cell = (np.floor(u / 0.07) + np.floor(v / 0.05)) % 2
    a = np.where(cell == 0, 0.0, 0.35) * (1 - np.abs(((v / 0.05) % 1.0) - 0.5) * 2) ** 0.5
    return np.repeat(hx("#7A5A28")[None, :], len(u), 0), a


def p_forager_basket(P, c):
    a, b = Vector((0.60, 1.10, 0)), Vector((-0.62, -1.02, 0))
    with comp(P, "strap", "FASTENING", "strap", stitch=True, stitch_in=0.03):
        d = (b - a).normalized()
        across = Vector((-d.y, d.x, 0))
        obox(P, (a + b) / 2 + Vector((0, 0, -0.39)), ((b - a).length / 2, 0.09, 0.022), axes=(d, across, (0, 0, 1)), skip=("+z",), bevel=0.026,
             bev_edges=[("-z", "+y"), ("-z", "-y")], extra=[((0, 1, 0), 1.12), ((-1, 0, 0), 0.74)])
        c2 = Vector((-0.82, -1.26, 0))
        d2 = (c2 - b).normalized()
        obox(P, (b + c2) / 2 + Vector((0, 0, -0.39)), ((c2 - b).length / 2 + 0.03, 0.045, 0.022), axes=(d2, Vector((-d2.y, d2.x, 0)), (0, 0, 1)), skip=())  # R2 fix: closed back
        abox(P, (-0.885, -1.36, -0.405), (-0.765, -1.21, -0.365), skip=(), bevel=0.012, bev_edges=[("-z", "+x"), ("-z", "-x")])
    with comp(P, "strap buckle", "FASTENING", "steel"):
        t = 0.36
        cpt = a + (b - a) * t
        buckle(P, (cpt.x, cpt.y, -0.41), (0, 0, -1), (b - a).normalized() * -1, 0.17, 0.09, bar=0.028, depth=0.03)
    with comp(P, "basket", "SHELL", "wicker", decal=wicker_weave, grime=(-1.70, -1.60)):
        frustum(P, -1.70, -1.36, (-1.24, -0.82, -0.38, -0.02), (-1.27, -0.79, -0.41, 0.01), skip=("+y",), bevel=0.03)
        for y in (-1.62, -1.53, -1.44):
            k = (y + 1.70) / 0.34
            x0, x1 = -1.24 - 0.03 * k - 0.012, -0.82 + 0.03 * k + 0.012
            z0, z1 = -0.38 - 0.03 * k - 0.012, -0.02 + 0.03 * k + 0.012
            frustum(P, y - 0.02, y + 0.02, (x0, x1, z0, z1), (x0, x1, z0, z1), skip=("+y", "-y"))
        for x in (-1.17, -1.09, -1.01, -0.93, -0.85):
            abox(P, (x - 0.017, -1.68, -0.418), (x + 0.017, -1.37, -0.385), skip=("+z",))
        for z in (-0.30, -0.18, -0.06):
            abox(P, (-1.282, -1.68, z - 0.017), (-1.248, -1.37, z + 0.017), skip=("+x",))
    with comp(P, "rim", "TRIM", "wicker"):
        frustum(P, -1.40, -1.345, (-1.29, -0.77, -0.43, 0.03), (-1.29, -0.77, -0.43, 0.03), skip=(), bevel=0.02)
    with comp(P, "rim binding", "FASTENING", "twine"):
        for k in range(7):
            x = -1.26 + k * 0.075
            rod(P, (x, -1.405, -0.436), (x + 0.04, -1.34, -0.436), 0.012, sides=4)
        for k in range(4):
            z = -0.38 + k * 0.1
            rod(P, (-1.296, -1.405, z), (-1.296, -1.34, z + 0.04), 0.012, sides=4)
    with comp(P, "lid", "TRIM", "wicker", relief="free", decal=emblem_decal(planar((-1.03, -1.25, -0.20), (1, 0, 0), (0, 0, -1), 0.22), shape_leaf, "#4A2A12", mode="burn", w=0.05,
                                                              normal=(0, 1, 0), front=0.5)):
        n = rot_x(rot_z((0, 1, 0), 8), -20)
        plate(P, Vector((-1.03, -1.338, 0.005)), Vector((1, 0, 0)), rot_x((0, 0, -1), 20), [(-0.25, 0.0), (0.25, 0.0), (0.25, 0.31), (-0.25, 0.31)], 0.0, 0.035, bevel=0.016)
    with comp(P, "greens", "DETAIL", "greens", relief="free", decal=lambda X: leaf_veins(X)):
        for at, rad, ph in (((-1.17, -1.33, -0.30), (0.10, 0.05, 0.09), 0.3), ((-0.92, -1.33, -0.32), (0.09, 0.045, 0.08), 1.2)):
            blob(P, at, rad, n_lon=7, n_lat=2, phase=ph)
    with comp(P, "fern", "DETAIL", "fern", relief="free", decal=lambda X: leaf_veins(X, "#6E9A3C")):
        for k in range(4):
            y = -1.33 + k * 0.06
            plate(P, Vector((-0.86 + 0.01 * k, y, -0.36)), rot_z((1, 0, 0), 35 - 6 * k), Vector((0, 0, -1)),
                  [(-0.015, 0.0), (0.015, 0.0), (0.012, 0.10 - 0.015 * k), (-0.012, 0.10 - 0.015 * k)], -0.008, 0.008)
        rod(P, (-0.86, -1.36, -0.36), (-0.83, -1.10, -0.37), 0.008, sides=4)
    with comp(P, "bolete", "DETAIL", "bolete", relief="free"):
        blob(P, (-1.12, -1.30, -0.10), (0.075, 0.04, 0.07), n_lon=8, n_lat=2, cuts=(((0, -1, 0), (0, -1.32, 0), False),))
    with comp(P, "stem", "DETAIL", "stem", relief="free"):
        prism(P, (-1.12, -1.345, -0.10), (0, 1, 0), 0.032, 0.03, sides=6)



def p_forager_bandana(P, c):
    with comp(P, "bandana", "SHELL", "bandana", decal=lambda X: bandana_print(X)):
        # R2 fix (check 16): 0.01 wider, 0.02 taller, its upright edges rounded at 0.11 and its top at 0.15, so the head's
        # top edge and corners stay inside (they stood out all round); the folds rise with the top
        lo, hi = Vector((-0.80, 0.10, -0.80)), Vector((0.80, 0.82, 0.80))
        nb = Vector((0, -1.6, -0.16)).normalized()
        rounded_cap(P, lo, hi, 0.15, cuts=((nb, (0, 0.24, -0.80), True), ((0, -1, 0), (0, 0.19, 0), True)), r_side=0.11)
        for k, (x0, x1) in enumerate(((-0.55, -0.1), (0.05, 0.45), (-0.25, 0.30))):
            rod(P, (x0, 0.79, 0.30 - 0.3 * k), (x1, 0.81, -0.25 + 0.2 * k), 0.022, sides=5)
    with comp(P, "hem", "TRIM", "bandana", stitch=True, stitch_in=0.02):
        head_ring(P, 0.10, 0.20, off=0.06, bevel=0.03, chamfer=0.04, which=("back", "left", "right"))
        plate(P, Vector((0, 0, 0)), Vector((-1, 0, 0)), Vector((0, 1, 0)), [(-0.80, 0.22), (0.80, 0.22), (0.80, 0.31), (-0.80, 0.31)], 0.792, 0.84, bevel=0.016)
    with comp(P, "knot and tails", "FASTENING", "bandana", decal=lambda X: bandana_print(X)):
        k = Vector((0.0, 0.30, 0.815))
        blob(P, k, (0.11, 0.10, 0.038), n_lon=9, n_lat=3)
        for sx in (-1, 1):
            blob(P, k + Vector((0.15 * sx, 0.02, -0.01)), (0.08, 0.06, 0.035), axes=(rot_z((1, 0, 0), 25 * sx), rot_z((0, 1, 0), 25 * sx), (0, 0, 1)), n_lon=8, n_lat=2)
            plate(P, k + Vector((0.04 * sx, -0.05, 0.0)), Vector((1, 0, 0)), rot_z((0, 1, 0), -18 * sx), [(-0.05, 0.0), (0.05, 0.0), (0.06, -0.26), (-0.04, -0.27)],
                  -0.018, 0.018, bevel=0.01)
    with comp(P, "tucked leaf", "DETAIL", "leaf", decal=lambda X: leaf_veins(X)):
        plate(P, Vector((0.80, 0.30, 0.12)), Vector((0, 0, -1)), rot_x((0, 1, 0), 10), [(-0.06, 0.0), (0.06, 0.0), (0.08, 0.18), (0.0, 0.40), (-0.08, 0.18)], -0.015, 0.025, bevel=0.008)
        rod(P, (0.83, 0.32, 0.12), (0.83, 0.66, 0.08), 0.009, sides=4)


def bandana_print(X):
    u, v = X["uvc"][:, 0], X["uvc"][:, 1]
    gx, gy = np.floor(u / 0.14), np.floor(v / 0.14)
    lu, lv = u - (gx + 0.5) * 0.14, v - (gy + 0.5) * 0.14
    ang = (gx * 1.7 + gy * 2.3) % math.tau
    ca, sa = np.cos(ang), np.sin(ang)
    s, t = lu * ca + lv * sa, -lu * sa + lv * ca
    leaf = np.hypot(s / 0.042, t / 0.022) - 1.0
    a = aa(leaf * 0.02, 0.006) * 0.85
    return np.repeat(hx("#8FAE4A")[None, :], len(u), 0), a


# ─── Medic: white belt with a green-plus pouch, a green-plus arm band, head mirror ─


def reg_medic(c):
    mat(c, "canvas", "canvas", "#E9E6DC", "#BDB8A8", "#F7F5EE", thread="#3FAE6A")
    mat(c, "plus", "cloth", "#3FAE6A", "#2E8A52", "#5CC484", thread="#E9E6DC")
    mat(c, "piping", "cloth", "#3FAE6A", "#2E8A52", "#5CC484")
    mat(c, "roll", "linen", "#F4F4F0", "#D8D4C8", "#FFFFFF")
    mat(c, "band", "cloth", "#E4E4DE", "#C8C4B8", "#FFFFFF", thread="#3FAE6A")
    metal(c, "steel", "steel")
    mat(c, "mount", "steel", "#9A9AA3", "#6E6E78", "#B8B8C0", edge="#D8D8E0")
    mat(c, "mirror", "glass", "#DADDE3", "#9AA0AA", "#F8F9FB")
    mat(c, "hole", "plain", "#2A2A2E", "#18181C", "#3A3A44")


def plus_patch(P, centre, n, up, arm=0.06, length=0.17, t0=-0.004, t1=0.018):
    """A raised green plus: two crossing bars (no cross: equal arms, a medical plus)."""
    centre, n, up = Vector(centre), Vector(n).normalized(), Vector(up).normalized()
    rt = up.cross(n).normalized()
    for ax_u, ax_v in ((rt, up), (up, -rt)):
        plate(P, centre, ax_u, ax_v, [(-length, -arm), (length, -arm), (length, arm), (-length, arm)], t0, t1, bevel=0.008)


def p_medic_belt(P, c):
    with comp(P, "belt", "SHELL", "canvas", stitch=True, stitch_in=0.035):
        belt_ring(P, -1.10, -0.84, out=0.045, bevel=0.026)
    with comp(P, "buckle", "FASTENING", "steel"):
        buckle(P, (-0.06, -0.97, -0.425), (0, 0, -1), (0, 1, 0), 0.11, 0.16, bar=0.03, depth=0.03)
    with comp(P, "pouch", "TRIM", "canvas", stitch=True, stitch_in=0.03, relief="volume"):
        abox(P, (0.12, -1.16, -0.60), (0.60, -0.80, -0.37), skip=(), bevel=0.036,  # R2 fix: closed back (open below the torso)
             bev_edges=[("-z", "-y"), ("-z", "+x"), ("-z", "-x"), ("-y", "+x"), ("-y", "-x"), ("+y", "+x"), ("+y", "-x"), ("+y", "-z")])
        plate(P, Vector((0.36, -0.80, -0.605)), Vector((1, 0, 0)), rot_x((0, -1, 0), 12), [(-0.255, -0.02), (0.255, -0.02), (0.255, 0.15), (0.18, 0.20), (-0.18, 0.20), (-0.255, 0.15)],
              0.0, 0.036, bevel=0.016)
    with comp(P, "pouch gussets", "TRIM", "canvas", stitch=True, stitch_in=0.02, relief="volume"):
        for x in (0.12, 0.60):
            s_ = -1 if x < 0.3 else 1
            plate(P, Vector((x + s_ * 0.004, -0.98, -0.49)), Vector((0, 0, -s_)), Vector((0, 1, 0)), [(-0.10, -0.17), (0.10, -0.17), (0.10, 0.16), (0.0, 0.19), (-0.10, 0.16)],
                  -0.004, 0.022, bevel=0.008)
            for k in range(3):
                rod(P, (x + s_ * 0.022, -1.12 + k * 0.1, -0.58), (x + s_ * 0.022, -1.12 + k * 0.1, -0.40), 0.008, sides=4)
    with comp(P, "green piping", "TRIM", "piping"):
        fo, fu, fv, fn_ = Vector((0.36, -0.80, -0.605)), Vector((1, 0, 0)), rot_x((0, -1, 0), 12), rot_x((0, 0, -1), 12)

        def fpt(u, v):
            return fo + fu * u + fv * v + fn_ * 0.034
        for (u0, v0), (u1, v1) in (((-0.255, -0.01), (-0.255, 0.15)), ((0.255, -0.01), (0.255, 0.15)), ((-0.255, 0.15), (-0.18, 0.20)),
                                   ((0.255, 0.15), (0.18, 0.20)), ((-0.18, 0.20), (0.18, 0.20))):
            rod(P, fpt(u0, v0), fpt(u1, v1), 0.015, sides=5, extend=0.008)
    with comp(P, "press stud", "FASTENING", "steel"):
        sp = Vector((0.36, -0.80, -0.605)) + rot_x((0, -1, 0), 12) * 0.17 + rot_x((0, 0, -1), 12) * 0.050
        prism(P, sp, rot_x((0, 0, -1), 12), 0.032, 0.012, sides=8, cap_bevel=0.008)
    with comp(P, "green plus", "DETAIL", "plus", stitch=True, stitch_in=0.012):
        fp = Vector((0.36, -0.80, -0.605)) + rot_x((0, -1, 0), 12) * 0.095 + rot_x((0, 0, -1), 12) * 0.036
        plus_patch(P, fp, rot_x((0, 0, -1), 12), rot_x((0, 1, 0), 12), arm=0.03, length=0.075, t0=-0.006, t1=0.019)
    with comp(P, "bandage rolls", "DETAIL", "roll", relief="free", decal=lambda X: roll_spiral(X)):
        for x in (-0.56, -0.33):
            prism(P, (x, -0.97, -0.55), (1, 0, 0), 0.11, 0.085, sides=16, cap_bevel=0.026)
            prism(P, (x, -0.97, -0.55), (1, 0, 0), 0.04, 0.092, sides=8)
        plate(P, Vector((-0.33, -1.07, -0.62)), Vector((-1, 0, 0)), rot_x((0, -1, 0), 8), [(-0.07, 0.0), (0.07, 0.0), (0.06, 0.16), (-0.065, 0.15)], -0.008, 0.008)
    with comp(P, "roll loops", "FASTENING", "canvas", stitch=False):
        for x in (-0.56, -0.33):
            obox(P, Vector((x, -0.97, -0.54)), (0.025, 0.122, 0.142), skip=("+z",), bevel=0.026, bev_edges=[("-z", "+y"), ("-z", "-y")])


def roll_spiral(X):
    p = X["pos"]
    r = np.hypot(p[:, 1] + 0.97, p[:, 2] + 0.55)
    endcap = np.abs(X["nrm"][:, 0]) > 0.8
    ring = aa(np.abs(((r / 0.025) % 1.0) - 0.5) * 0.025 - 0.003, 0.004) * endcap
    rgb = np.repeat(hx("#C8C4B8")[None, :], len(p), 0)
    return rgb, ring * 0.8


def p_medic_band(P, c):
    arm = "Right Arm"
    with comp(P, "band", "SHELL", "band", stitch=False, wrap=(arm, 0.70)):
        limb_band(P, arm, 0.605, 0.795, out=0.026, inner=0.012, bevel=0.0, chamfer=0.02)
        rod(P, (0.396, 0.70, -0.30), (0.396, 0.70, 0.30), 0.010, sides=4)
    with comp(P, "hems", "TRIM", "band", stitch=True, stitch_in=0.014, wrap=(arm, 0.60)):
        limb_band(P, arm, RIGHT_ARM_MIN_Y, 0.625, out=0.042, inner=0.015, bevel=0.02, chamfer=0.03)
        limb_band(P, arm, 0.775, 0.82, out=0.042, inner=0.015, bevel=0.02, chamfer=0.03)
    with comp(P, "back buckle", "FASTENING", "steel"):
        buckle(P, (0.02, 0.70, 0.41), (0, 0, 1), (0, 1, 0), 0.07, 0.06, bar=0.022, depth=0.026)
    with comp(P, "folds", "SHELL", "band"):
        for zz in (-0.18, 0.05, 0.24):
            rod(P, (0.399, 0.63, zz), (0.399, 0.77, zz + 0.04), 0.010, sides=4)
    with comp(P, "green plus patches", "DETAIL", "plus", stitch=True, stitch_in=0.012):
        plus_patch(P, (0.401, 0.70, 0.0), (1, 0, 0), (0, 1, 0), arm=0.028, length=0.075)
        plus_patch(P, (0.0, 0.70, -0.401), (0, 0, -1), (0, 1, 0), arm=0.028, length=0.075)


def p_medic_mirror(P, c):
    with comp(P, "headband", "SHELL", "band", stitch=True, stitch_in=0.025):
        head_ring(P, 0.24, 0.40, off=0.045, bevel=0.026, chamfer=0.04)
    with comp(P, "hems", "TRIM", "band"):
        for y0, y1 in ((0.235, 0.262), (0.378, 0.405)):
            head_ring(P, y0, y1, off=0.066, bevel=0.0, chamfer=0.05)
    ax = Vector((0.0, math.sin(math.radians(20)), -math.cos(math.radians(20))))
    cen = Vector((-0.30, 0.50, -0.88))
    with comp(P, "ball mount", "FASTENING", "mount", relief="free"):
        abox(P, (-0.38, 0.28, -0.835), (-0.22, 0.42, -0.79), bevel=0.016)
        blob(P, (-0.30, 0.44, -0.83), (0.042, 0.042, 0.042), n_lon=8, n_lat=2)
        rod(P, (-0.30, 0.44, -0.83), cen - ax * 0.03, 0.02, sides=6)
    with comp(P, "reflector", "DETAIL", "mount", relief="free"):
        prism(P, cen, ax, 0.245, 0.024, sides=24, cap_bevel=0.012)
        prism(P, cen - ax * 0.032, ax, 0.12, 0.012, sides=12, cap_bevel=0.006)
        for s_ in (-1, 1):
            prism(P, (-0.30 + s_ * 0.05, 0.44, -0.83), (1, 0, 0), 0.03, 0.012, sides=8)
    with comp(P, "mirror face", "DETAIL", "mirror", decal=lambda X: mirror_paint(X, cen, ax)):
        prism(P, cen + ax * 0.032, ax, 0.205, 0.01, sides=24)


def mirror_paint(X, cen, ax):
    p = X["pos"]
    d = p - np.array(tuple(cen))
    e1 = np.array([1.0, 0, 0])
    e2 = np.array(tuple(Vector((1, 0, 0)).cross(ax).normalized()))
    s, t = d @ e1 / 0.205, d @ e2 / 0.205
    r = np.hypot(s, t)
    rgb = mixc(hx("#F8F9FB")[None, :] * np.ones((len(p), 1)), hx("#A8AEB8")[None, :], sstep(-0.8, 0.9, -t * 0.7 + s * 0.3))
    hole = aa(r - 0.11, 0.03)
    rgb = mixc(rgb, hx("#2A2A2E")[None, :], hole)
    glint = np.clip(1 - np.hypot((s + 0.38) / 0.16, (t - 0.4) / 0.1), 0, 1)
    rgb = mixc(rgb, np.ones(3)[None, :], np.clip(glint * 2, 0, 1))
    return rgb, np.ones(len(p))


# ─── Tank: two broad dark-iron pauldrons and a dark-iron gauntlet ────────────


def reg_tank(c):
    metal(c, "iron", "iron")
    mat(c, "strap", "leather", "#7A4A2A", "#52301A", "#9A6A44", thread="#C8A878")
    mat(c, "glove", "leather", "#5A3A22", "#3E2616", "#7A5232", thread="#C8A878")


def tower_stamp(o, e1, e2, size, normal):
    return emblem_decal(planar(o, e1, e2, size), shape_tower, "#26262C", mode="stamp", w=0.05, normal=normal, front=0.4)




def p_tank_gauntlet(P, c):
    arm = "Left Arm"
    with comp(P, "glove", "SHELL", "glove", stitch=True, stitch_in=0.03, wrap=(arm, -0.95)):
        limb_band(P, arm, -1.125, -0.76, out=0.035, inner=0.03, bevel=0.0, chamfer=0.03)
    with comp(P, "cuff lames", "TRIM", "iron"):
        for k in range(5):
            y0 = -0.79 + k * 0.095
            f = k * 0.008
            frustum(P, y0, y0 + 0.11, (-0.415 - f, 0.30, -0.415 - f, 0.415 + f), (-0.44 - f, 0.30, -0.44 - f, 0.44 + f), skip=("-y", "+x"), bevel=0.026, arm=arm)
    with comp(P, "tower emblem", "DETAIL", "iron", decal=tower_stamp((-0.02, -0.535, -0.47), (1, 0, 0), (0, 1, 0), 0.17, (0, 0, -1))):
        plate(P, Vector((-0.02, -0.535, -0.446)), Vector((-1, 0, 0)), Vector((0, 1, 0)), [(-0.08, -0.075), (0.08, -0.075), (0.08, 0.05), (0.0, 0.085), (-0.08, 0.05)],
              -0.004, 0.022, bevel=0.01)
    with comp(P, "knuckle plate", "TRIM", "iron"):
        abox(P, (-0.40, -1.195, -0.45), (0.36, -1.13, 0.30), bevel=0.028)
        for x in (-0.26, -0.09, 0.08, 0.24):
            abox(P, (x - 0.07, -1.14, -0.47), (x + 0.07, -0.98, -0.40), skip=("+z",), bevel=0.026,
                 bev_edges=[("-z", "+y"), ("-z", "-y"), ("-z", "+x"), ("-z", "-x")])
    with comp(P, "wrist strap", "FASTENING", "glove", stitch=True, stitch_in=0.016, wrap=(arm, -0.76)):
        limb_band(P, arm, -0.80, -0.72, out=0.06, inner=0.035, bevel=0.03, chamfer=0.045)
    with comp(P, "strap buckle", "FASTENING", "iron"):
        buckle(P, (-0.435, -0.76, 0.0), (-1, 0, 0), (0, 1, 0), 0.08, 0.05, bar=0.022, depth=0.026)
    for x in (-0.26, -0.09, 0.08, 0.24):
        rivet(P, (x, -1.06, -0.47), (0, 0, -1), r=0.022, h=0.014, mat="iron")
    for k in (1, 3):  # R2 fix (check 16): on the cuff lames' outer face (they floated 0.05 off it)
        y0, f, t = -0.79 + k * 0.095, k * 0.008, 0.45
        n = Vector((-0.11, -0.025, 0.0)).normalized()
        rivet(P, Vector((-(0.415 + f) - 0.025 * t, y0 + 0.11 * t, 0.0)) - n * 0.004, n, r=0.026, h=0.016, mat="iron")


REGISTER = {"Brawler": reg_brawler, "Builder": reg_builder, "Miner": reg_miner, "Scout": reg_scout, "Knight": reg_knight,
            "Forager": reg_forager, "Medic": reg_medic, "Tank": reg_tank}

# R2 section 2 in priority order: key, slot, part, offset, box, centre, tris target, hides hair, builder.
GEAR = [
    ("Gear_Brawler_Sash", "Belt", "Torso", (0, -0.97, 0), (1.62, 0.54, 1.00), (0, -0.10, -0.12), 1100, False, p_brawler_sash),
    ("Gear_Brawler_WrapL", "ForearmL", "Left Arm", (0, -0.82, 0), (0.89, 0.74, 0.89), (0, 0, 0), 1000, False, p_brawler_wrap),
    ("Gear_Brawler_Headband", "Head", "Head", (0, 0.37, 0), (1.62, 0.56, 1.74), (0, -0.09, 0.06), 900, False, p_brawler_headband),
    ("Gear_Builder_ToolBelt", "Belt", "Torso", (0, -0.97, 0), (1.79, 1.02, 1.00), (0.085, -0.38, -0.12), 1500, False, p_builder_belt),
    ("Gear_Builder_GloveL", "ForearmL", "Left Arm", (0, -0.80, 0), (0.93, 0.78, 1.00), (-0.035, 0, 0), 900, False, p_builder_glove),
    ("Gear_Builder_Cap", "Head", "Head", (0, 0.75, 0), (1.68, 0.66, 1.98), (0.04, -0.22, -0.19), 1000, True, p_builder_cap),
    ("Gear_Miner_OreSack", "Belt", "Torso", (0, -0.97, 0), (2.03, 0.94, 0.81), (0.205, -0.34, -0.03), 1300, False, p_miner_sack),
    ("Gear_Miner_Lantern", "ForearmL", "Left Arm", (0, -1.125, 0), (0.46, 0.77, 0.46), (0, -0.38, 0), 1000, False, p_miner_lantern),
    ("Gear_Miner_HardHat", "Head", "Head", (0, 0.75, 0), (1.84, 0.72, 2.00), (0, -0.11, -0.08), 1200, True, p_miner_hardhat),
    ("Gear_Scout_Neckerchief", "Chest", "Torso", (0, 1.125, 0), (1.60, 0.52, 1.00), (0, -0.265, -0.12), 900, False, p_scout_neck),
    ("Gear_Scout_CompassBracer", "ForearmL", "Left Arm", (0, -0.70, 0), (0.95, 0.60, 0.85), (-0.05, 0, 0), 1100, False, p_scout_bracer),
    ("Gear_Scout_Goggles", "Head", "Head", (0, 0.40, 0), (1.60, 0.38, 1.72), (0, 0, -0.06), 1100, False, p_scout_goggles),
    ("Gear_Knight_Shield", "ForearmL", "Left Arm", (0, -0.60, -0.375), (1.20, 1.40, 1.14), (-0.20, 0, 0.20), 1600, False, p_knight_shield),
    ("Gear_Knight_Pauldron", "ShoulderR", "Right Arm", (0, 1.125, 0), (1.00, 0.67, 0.94), (0.10, -0.21, 0), 1500, False, p_knight_pauldron),
    ("Gear_Forager_ForageBasket", "Belt", "Torso", (0, 0, 0), (2.01, 2.82, 0.44), (-0.255, -0.29, -0.22), 1400, False, p_forager_basket),
    ("Gear_Forager_LeafMantle", "ShoulderR", "Right Arm", (0, 1.125, 0), (1.00, 0.67, 0.98), (0.10, -0.21, 0), 1000, False, p_forager_mantle),
    ("Gear_Forager_Bandana", "Head", "Head", (0, 0.75, 0), (1.66, 0.82, 1.72), (0.03, -0.34, 0.06), 900, True, p_forager_bandana),
    ("Gear_Medic_MedBelt", "Belt", "Torso", (0, -0.97, 0), (1.62, 0.42, 1.03), (0, 0.02, -0.14), 1200, False, p_medic_belt),
    ("Gear_Medic_ArmBand", "UpperArmR", "Right Arm", (0, 0.70, 0), (0.86, 0.24, 0.86), (0, 0, 0), 700, False, p_medic_band),
    ("Gear_Medic_HeadMirror", "Head", "Head", (0, 0.35, 0), (1.60, 0.49, 1.75), (0, 0.135, -0.075), 1000, False, p_medic_mirror),
    ("Gear_Tank_PauldronR", "ShoulderR", "Right Arm", (0, 1.125, 0), (1.06, 0.67, 1.06), (0.13, -0.21, 0), 1050, False, p_tank_pauldron),
    ("Gear_Tank_PauldronL", "ShoulderL", "Left Arm", (0, 1.125, 0), (1.06, 0.67, 1.06), (-0.13, -0.21, 0), 1050, False, p_tank_pauldron_l),
    ("Gear_Tank_GauntletL", "ForearmL", "Left Arm", (0, -0.75, 0), (0.95, 0.90, 1.04), (-0.045, 0, 0), 1000, False, p_tank_gauntlet),
]
kitlib.configure(CLASS_ORDER=CLASS_ORDER, CLASS_SHEET=CLASS_SHEET, GEAR=GEAR)  # the roster every kitlib module reads
SLOTS = {"Head": "Head", "ShoulderL": "Left Arm", "ShoulderR": "Right Arm", "UpperArmR": "Right Arm", "ForearmL": "Left Arm", "Chest": "Torso", "Belt": "Torso"}


def class_of(key):
    return key.split("_")[1]


def build_all(only=None):
    _GROUP[0] = 0
    MATS.clear()
    for cls in CLASS_ORDER:
        REGISTER[cls](cls)
    pieces = {}
    for key, slot, part, off, box, centre, target, hair, fn in GEAR:
        if only and key not in only and class_of(key) not in only:
            continue
        if SLOTS[slot] != part:
            raise RuntimeError("%s: slot %s rides on %s, not %s" % (key, slot, SLOTS[slot], part))
        P = Piece(key)
        P.cls, P.slot, P.part, P.offset, P.box, P.centre_t, P.target, P.hair = class_of(key), slot, part, Vector(off), box, centre, target, hair
        fn(P, P.cls)
        P.trimmed = trim_to_part(P, HALVES[part]) + trim_buried(P)
        for ci, row in enumerate(P.comps):
            if not row["faces"]:
                raise RuntimeError("%s: component %s made no face" % (key, row["name"]))
        pieces[key] = P
    return pieces


def sweep_worker(cid, out_path):
    """VW_GEAR_SWEEP_CLASS: one class's check 5 in its own Blender, written to out_path (nothing else is written)."""
    inv = parse_inputs()
    _px, rig_parts = parse_rig()
    pieces = build_all([cid])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    atlas_mod = import_module("make_atlas_for_gear", os.path.join(HERE, "make_atlas.py"))
    vox_models, _k, _kit = atlas_mod.vox.build_models()
    poser = Poser(atlas_mod, scene, rig_parts)
    sw = Sweep(inv, pieces, poser, vox_models, rig_parts)
    res = run_sweep_class(sw, inv, cid, lambda *a: print(*a, flush=True))
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(res, f, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else str(o))


def start_sweeps(classes, tmp, jobs):
    """Launches the per-class sweeps (this script, VW_GEAR_SWEEP_CLASS) and returns a waiter."""
    exe = bpy.app.binary_path
    me = os.path.join(HERE, "make_gear.py")
    queue = list(classes)
    running = {}
    done = {}
    logs = {}

    def launch():
        while queue and len(running) < jobs:
            cid = queue.pop(0)
            env = dict(os.environ, VW_GEAR_SWEEP_CLASS=cid, VW_GEAR_SWEEP_OUT=os.path.join(tmp, "sweep_%s.json" % cid))
            lg = open(os.path.join(tmp, "sweep_%s.log" % cid), "w", encoding="utf-8")
            logs[cid] = lg
            running[cid] = subprocess.Popen([exe, "--factory-startup", "--background", "--python", me], env=env, stdout=lg, stderr=subprocess.STDOUT)

    def poll(block=False):
        while True:
            launch()
            for cid, p in list(running.items()):
                if p.poll() is not None:
                    logs[cid].close()
                    path = os.path.join(tmp, "sweep_%s.json" % cid)
                    done[cid] = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {"class": cid, "pass": False, "error": "worker exit %d" % p.returncode}
                    del running[cid]
            if not block or (not running and not queue):
                return done
            time.sleep(5)

    launch()
    return poll


def check_shield(views, rest_pose, pieces, inv):
    """Check 12: the shield face's projected area over its true area, from its front faces' area-weighted cosines to the
    camera: on the card (frame 0 of the Knight's card clip), in the lineup (rest, front-left) and from the front."""
    P = pieces["Gear_Knight_Shield"]
    ci = [i for i, r in enumerate(P.comps) if r["name"] == "shield body"][0]
    faces = [fi for fi in P.comps[ci]["faces"] if P.fn[fi].dot(SH_N) > math.cos(math.radians(25))]
    a_ = math.radians(-38)
    cams = {"card": (views["Knight"][0], views["Knight"][1], SHIELD_FACE_CARD),
            "lineup": (rest_pose, (math.sin(a_) * 15, 4.6, -math.cos(a_) * 15), SHIELD_FACE_REST),
            "front": (rest_pose, (0.0, 5.0, -15.0), SHIELD_FACE_FRONT)}
    out = {}
    for name, (pose, cam, need) in cams.items():
        M = pose[P.part]
        tot = proj = 0.0
        for fi in faces:
            poly = P.fpoly[fi]
            A = poly_area(poly)
            cen = np.array(tuple(sum(poly, Vector()) / len(poly)))
            w = M[:3, :3] @ cen + M[:3, 3]
            n = M[:3, :3] @ np.array(tuple(P.fn[fi]))
            v = np.array(cam) - w
            proj += A * max(0.0, float(n @ v / np.linalg.norm(v)))
            tot += A
        r = proj / tot if tot else 0.0
        out[name] = {"ratio": round(r, 3), "need": need, "pass": r >= need}
    return {"views": out, "faces": len(faces), "pass": all(v["pass"] for v in out.values())}


# ─── Stills ──────────────────────────────────────────────────────────────────

SIGNATURE = {"Brawler": "Gear_Brawler_Sash", "Builder": "Gear_Builder_ToolBelt", "Miner": "Gear_Miner_OreSack", "Scout": "Gear_Scout_CompassBracer",
             "Knight": "Gear_Knight_Shield", "Forager": "Gear_Forager_ForageBasket", "Medic": "Gear_Medic_MedBelt", "Tank": "Gear_Tank_PauldronR"}
GOLD = (1.0, 0.86, 0.55)


def r1_portraits():
    """R1's portrait sheet: the archive when the Game Master has moved it, else git history (HEAD). (path, source)."""
    arch = os.path.normpath(os.path.join(GAME, "..", "..", "_archive", "2026-11-07", "voxelwars-gear-r1", "gear-1-portraits.png"))
    for p in (R1_STILLS and os.path.join(R1_STILLS, "gear-1-portraits.png"), arch):
        if p and os.path.exists(p):
            return p, p
    rel = "T-Interactive/games/voxelwars/art/gear/gear-1-portraits.png"
    root = os.path.normpath(os.path.join(GAME, "..", "..", ".."))
    tmpf = os.path.join(tempfile.mkdtemp(prefix="vw_gear_r1_"), "r1-portraits.png")
    try:
        data = subprocess.run(["git", "-C", root, "show", "ac97be0c:" + rel], capture_output=True, check=True).stdout
        with open(tmpf, "wb") as f:
            f.write(data)
        return tmpf, "git ac97be0c:" + rel
    except Exception as e:  # noqa: BLE001
        return None, "R1 portraits not found (%s)" % e


def stills(stage, tmp, only, draft, log, sweep=None, checks=None):
    inv = stage.inv
    S = 0.5 if draft else 1.0
    smp = 8 if draft else 48
    made = []
    names = {c: c.upper() for c in CLASS_ORDER}
    portraits = {}
    if "portraits" in only or "beforeafter" in only:
        stage.settings(int(512 * S), int(512 * S), smp)
        for cid in CLASS_ORDER:
            stage.dress(cid, clip=card_clip(inv, cid), prop=True)
            stage.card_camera()
            portraits[cid] = stage.render(os.path.join(tmp, "p_%s.png" % cid))
        if "portraits" in only:
            sheet([portraits[c] for c in CLASS_ORDER], 4, int(512 * S), int(512 * S), [names[c] for c in CLASS_ORDER], os.path.join(OUT, "gear-1-portraits.png"),
                  title="CLASS GEAR R2 - EACH CARD AS THE CLASSES PANEL FRAMES IT (KNIGHT ON CLASS_KNIGHT_CARD)")
            made.append("gear-1-portraits.png")
    for which, fname, title in (("lineup", "gear-2-lineup.png", "ALL 8 AT REST - FRONT-LEFT, EYE LEVEL"),
                                ("back", "gear-3-back.png", "FROM BEHIND - EACH WEARING THE STARTER CAPE")):
        if which not in only:
            continue
        pw, ph = int(300 * S), int(600 * S)
        stage.settings(pw, ph, smp)
        panels = []
        for cid in CLASS_ORDER:
            stage.dress(cid, clip=None, cape="CapeMesh_Starter" if which == "back" else None)
            a = math.radians(-38 if which == "lineup" else 205)
            stage.aim((math.sin(a) * 15, 4.6 if which == "lineup" else 4.9, -math.cos(a) * 15), (0, 3.0, 0), fov_deg=24)
            panels.append(stage.render(os.path.join(tmp, "%s_%s.png" % (which, cid))))
        sheet(panels, 8, pw, ph, [names[c] for c in CLASS_ORDER], os.path.join(OUT, fname), title=title, scale=2)
        made.append(fname)
    if "hats" in only:
        pw = int(256 * S)
        stage.settings(pw, pw, max(8, smp // 2))
        panels, labs = [], []
        hats = ["Head_Beanie", "Head_PumpkinHat", "Head_Crown", "Head_FlameHalo", "Head_KnightHelm"]
        for hat in hats:
            for cid in CLASS_ORDER:
                stage.dress(cid, clip=card_clip(inv, cid), hat=hat, prop=True)
                stage.card_camera()
                panels.append(stage.render(os.path.join(tmp, "h_%s_%s.png" % (hat, cid))))
                labs.append(cid.upper() if hat == hats[0] else "")
        sheet(panels, 8, pw, pw, labs, os.path.join(tmp, "hats_grid.png"), label_h=30, scale=2)
        grid = load_png(os.path.join(tmp, "hats_grid.png"))[..., :3]
        sw_ = int(340 * S)
        stage.settings(sw_, sw_, smp)
        strip, slabs = [], []
        for cid in ("Knight", "Tank", "Forager"):
            for yaw in (-30, 0, 30):
                stage.dress(cid, clip=None, hat="Head_KnightHelm", head_yaw=yaw)
                a = math.radians(30)
                stage.aim((math.sin(a) * 12, 6.2, -math.cos(a) * 12), (0, 4.55, 0), fov_deg=26)
                strip.append(stage.render(os.path.join(tmp, "hs_%s_%d.png" % (cid, yaw))))
                slabs.append("%s HEAD %+d" % (cid.upper(), yaw))
        W = max(grid.shape[1], 9 * sw_)
        H = 60 + grid.shape[0] + 60 + sw_ + 44
        canvas = np.ones((H, W, 3)) * 0.16
        label(canvas, "UNDER EACH OF THE FIVE HATS (HEAD PIECE OFF) - CARD CAMERA", 12, 14, colour=GOLD)
        paste(canvas, grid, 0, 60)
        for r, hat in enumerate(hats):
            label(canvas, hat.replace("Head_", ""), 6, 60 + r * (pw + 30) + 6, scale=2, colour=GOLD)
        y = 60 + grid.shape[0] + 10
        label(canvas, "KNIGHT HELM, HEAD TURNED -30 / 0 / +30 - SHOULDER CLEARANCE AT REST (FRONT-RIGHT)", 12, y + 8, colour=GOLD)
        for i, (img, lab) in enumerate(zip(strip, slabs)):
            paste(canvas, flatten(img), i * sw_, y + 50)
            label(canvas, lab, i * sw_, y + 50 + sw_ - 30, scale=2, centre_w=sw_)
        save_png(canvas, os.path.join(OUT, "gear-4-hats.png"))
        made.append("gear-4-hats.png")
    if "contact" in only:
        made.append(contact_sheet(stage, tmp, S, smp))
    if "compare" in only:
        pw = int(512 * S)
        stage.settings(pw, pw, smp)
        pairs = [
            (("Brawler", {}), ("Tank", {}), "(A) FREE BRAWLER  -  GEM TANK"),
            (("Knight", {}), ("Knight", {"hat": "Head_KnightHelm", "cape": "CapeMesh_Knight"}), "(B) KNIGHT  -  IN THE PAID KNIGHT HELM AND CAPE"),
            (("Miner", {"hair": "Hair_LongBrown"}), ("Builder", {"hair": "Hair_CurlyBlack"}), "(C) MINER (LONG BROWN)  -  BUILDER (CURLY BLACK)"),
            (("Knight", {"clip": "Class_Knight"}), ("Knight", {}), "(D) KNIGHT CARD: CLASS_KNIGHT FRAME 0  -  CLASS_KNIGHT_CARD"),
        ]
        panels, labs = [], []
        for left, right, cap in pairs:
            for cid, kw in (left, right):
                kw = dict(kw)
                clip = kw.pop("clip", card_clip(inv, cid))
                stage.dress(cid, clip=clip, prop=True, **kw)
                stage.card_camera()
                if "cape" in kw:
                    a = math.radians(140)
                    stage.aim((math.sin(a) * 14, 1.5 + 3.25 + 0.6, -math.cos(a) * 14), (0, 3.15, 0), fov_deg=inv["fov"])
                panels.append(stage.render(os.path.join(tmp, "c_%s_%d.png" % (cid, len(panels)))))
            labs += [cap, ""]
        H = 60 + 4 * (pw + 50) + 40
        canvas = np.ones((H, 2 * pw, 3)) * 0.16
        label(canvas, "FOUR PAIRS AT THE CARD CAMERA", 12, 14, colour=GOLD)
        for i, img in enumerate(panels):
            r, c = i // 2, i % 2
            paste(canvas, flatten(img), c * pw, 60 + r * (pw + 50))
            if c == 0:
                label(canvas, labs[i], 0, 60 + r * (pw + 50) + pw + 10, scale=2, centre_w=2 * pw)
        label(canvas, "(B) RIGHT: SEEN FROM BEHIND-RIGHT SO THE CAPE SHOWS", 0, H - 34, scale=2, centre_w=2 * pw, colour=(0.8, 0.8, 0.8))
        save_png(canvas, os.path.join(OUT, "gear-6-compare.png"))
        made.append("gear-6-compare.png")
    if "closeups" in only:
        made.append(closeups(stage, tmp, S))
    if "thirty" in only:
        made.append(thirty_still(stage, tmp, smp))
    if "beforeafter" in only:
        path, src = r1_portraits()
        pw = int(512 * S)
        canvas = np.ones((60 + 4 * (pw + 44) + 40, 4 * pw, 3)) * 0.16
        label(canvas, "R1 (LEFT OF EACH PAIR) BESIDE R2 - CARD CAMERA", 12, 14, colour=GOLD)
        r1 = load_png(path)[..., :3] if path else None
        for i, cid in enumerate(CLASS_ORDER):
            r, c = i // 2, i % 2
            ox, oy = c * 2 * pw, 60 + r * (pw + 44)
            if r1 is not None:
                col_, row_ = i % 4, i // 4
                cell = r1[56 + row_ * (512 + 44): 56 + row_ * (512 + 44) + 512, col_ * 512: col_ * 512 + 512]
                paste(canvas, cell if pw == 512 else cell[::2, ::2], ox, oy)
            paste(canvas, flatten(portraits[cid]), ox + pw, oy)
            label(canvas, cid.upper() + "  R1 / R2", ox, oy + pw + 8, scale=2, centre_w=2 * pw)
        label(canvas, "R1 SOURCE: " + (src or "")[-70:].upper(), 12, canvas.shape[0] - 32, scale=2, colour=(0.75, 0.75, 0.75))
        save_png(canvas, os.path.join(OUT, "gear-9-before-after.png"))
        made.append("gear-9-before-after.png")
    if "motion" in only and sweep is not None:
        made.append(motion_still(stage, tmp, S, smp, sweep))
    if "sheets" in only:
        made.append(sheets_still())
    if "strip" in only:
        made.append(card_strip(stage, tmp, S, smp))
    return made


def closeups(stage, tmp, S):
    """gear-7: each class's signature piece as a storefront close-up on a matte block where its part is."""
    stage.hide_all()
    tile = int(512 * S)
    stage.settings(tile, tile, 64 if S == 1.0 else 16, bg=(0.21, 0.2, 0.19))
    panels, labs = [], []
    for cid in CLASS_ORDER:
        key = SIGNATURE[cid]
        P = stage.pieces[key]
        ob = stage.objs[key]
        ob.matrix_world = Matrix.Identity(4)
        ob.hide_render = False
        mq = mannequin(stage, P)
        lo, hi = bounds(seat_verts(P))
        cen = (lo + hi) / 2
        rad = float(np.linalg.norm(hi - lo)) / 2
        side = 1.0 if P.part != "Left Arm" else -1.0
        d = Vector((0.55 * side, 0.35, -1.0)).normalized()
        if key == "Gear_Tank_PauldronR":
            d = Vector((0.9, 0.45, -0.55)).normalized()
        if key == "Gear_Scout_CompassBracer":
            d = Vector((-0.95, 0.3, -0.45)).normalized()
        dist = rad / math.tan(math.radians(14)) * 0.86
        pos = Vector(tuple(cen)) + d * dist
        stage.aim(tuple(pos), tuple(cen), fov_deg=28)
        panels.append(stage.render(os.path.join(tmp, "close_%s.png" % cid)))
        labs.append("%s - %s" % (cid.upper(), key.split("_", 2)[2].upper()))
        ob.hide_render = True
        mq.hide_render = True
    sheet(panels, 4, tile, tile, labs, os.path.join(OUT, "gear-7-closeups.png"), title="SIGNATURE PIECES - STOREFRONT CLOSE-UPS (MATTE BLOCK = THE BODY PART)", scale=2)
    return "gear-7-closeups.png"


def thirty_still(stage, tmp, smp):
    """gear-8: all eight at 30 studs, FOV 70, 1920 x 1080, front-right, side by side as a match would show them, and a 2x crop."""
    stage.settings(1920, 1080, max(16, smp // 2), transparent=True)
    canvas = np.ones((1080, 1920, 3)) * np.array([0.47, 0.62, 0.78])
    canvas[620:] = np.array([0.36, 0.52, 0.30])
    a = math.radians(35)
    right = Vector((math.cos(a), 0.0, math.sin(a)))  # the view's right in Roblox axes: a row square to the camera
    for i, cid in enumerate(CLASS_ORDER):
        s_ = (i - 3.5) * 3.6
        stage.dress(cid, clip=None)
        cam_ = Vector((math.sin(a) * 30, 4.6, -math.cos(a) * 30)) - right * s_
        stage.aim(tuple(cam_), tuple(Vector((0, 3.0, 0)) - right * s_), fov_deg=70)
        img = stage.render(os.path.join(tmp, "thirty_%s.png" % cid))
        al = img[..., 3:4]
        canvas = canvas * (1 - al) + img[..., :3] * al
    full = canvas.copy()
    label(full, "ALL 8 AT 30 STUDS, FOV 70, 1920 X 1080, FRONT-RIGHT (BRAWLER .. TANK, LEFT TO RIGHT)", 12, 14, colour=(1, 1, 1))
    crop = canvas[400:680, 560:1360]
    crop2 = np.kron(crop, np.ones((2, 2, 1)))
    out = np.ones((1080 + 40 + crop2.shape[0] + 50, 1920, 3)) * 0.16
    paste(out, full, 0, 0)
    label(out, "2X CROP OF THE MIDDLE (NEAREST NEIGHBOUR)", 12, 1090, colour=GOLD)
    paste(out, crop2, (1920 - crop2.shape[1]) // 2, 1130)
    save_png(out, os.path.join(OUT, "gear-8-thirty.png"))
    return "gear-8-thirty.png"


def motion_still(stage, tmp, S, smp, sweep):
    """gear-10: the worst remaining loose-set run per class, at its worst frame, labelled; 'clear' where none remains."""
    pw = int(384 * S)
    stage.settings(pw, pw, max(8, smp // 2))
    panels, labs = [], []
    for cid in CLASS_ORDER:
        res = sweep.get(cid) or {}
        w = res.get("worstLoose")
        if not w:
            stage.dress(cid, clip=None)
            stage.card_camera()
            panels.append(stage.render(os.path.join(tmp, "m_%s.png" % cid)))
            labs.append("%s: CLEAR" % cid.upper())
            continue
        clip, f0 = w["clip"], w["frames"][0]
        f = f0 + (w["frames"][1] - f0) // 2
        kw = {}
        if w["set"] == "Full":
            kw["cape"] = "CapeMesh_Starter"
        elif w["set"] == "Hat" and w.get("body", "").startswith("hat:"):
            kw["hat"] = w["body"].split(":", 1)[1]
        stage.dress(cid, clip=clip, frame=f, prop=w["set"] == "Held", **kw)
        stage.card_camera()
        panels.append(stage.render(os.path.join(tmp, "m_%s.png" % cid)))
        labs.append("%s: %s F%d-%d %.3f (%d FR)" % (cid.upper(), clip.upper(), w["frames"][0], w["frames"][1], w["excess"], w["span"]))
    sheet(panels, 4, pw, pw, labs, os.path.join(OUT, "gear-10-motion.png"), title="WORST REMAINING LOOSE-SET CLIP PER CLASS (EXCESS OVER THE ALLOWANCE, FRAMES)", scale=2)
    return "gear-10-motion.png"


def sheets_still():
    """gear-11: both sheets at 50% with the cell grid."""
    canvas = np.ones((60 + 512 + 50, 1024 + 30, 3)) * 0.16
    label(canvas, "GEAR_ATLAS_1 (LEFT) AND GEAR_ATLAS_2 AT 50%", 12, 14, colour=GOLD)
    for k in (1, 2):
        img = load_png(SHEET_PATHS[k])[..., :3]
        half_ = (img[0::2, 0::2] + img[1::2, 0::2] + img[0::2, 1::2] + img[1::2, 1::2]) / 4
        half_[255:257, :] = 0.95
        half_[:, 255:257] = 0.95
        ox = (k - 1) * (512 + 30)
        paste(canvas, half_, ox, 60)
        for cid in CLASS_ORDER:
            sh, cx, cy = CLASS_SHEET[cid]
            if sh == k:
                label(canvas, cid.upper(), ox + cx // 2 + 4, 60 + cy // 2 + 4, scale=2, colour=(1, 1, 1))
    save_png(canvas, os.path.join(OUT, "gear-11-sheets.png"))
    return "gear-11-sheets.png"


def card_strip(stage, tmp, S, smp, out=None, clip=None):
    """8 frames of Class_Knight_Card at the card camera (R2 names art/anim/knight-card-strip.png, Build Order step 2's file;
    this tool writes its copy under art/gear/, or to out / VW_GEAR_STRIP_OUT). clip overrides the pose source (the recipe
    bake, Class_Knight_Card__bake, for a comparison); the title stays the same so two strips compare pixel for pixel."""
    pw = int(320 * S)
    stage.settings(pw, pw, max(8, smp // 2))
    clip = clip or card_clip(stage.inv, "Knight")
    out = out or os.environ.get("VW_GEAR_STRIP_OUT") or os.path.join(OUT, "knight-card-strip.png")
    n = stage.poser.length(clip)
    panels, labs = [], []
    for i in range(8):
        f = int(round(i * n / 8))
        stage.dress("Knight", clip=clip, frame=f, prop=True)
        stage.card_camera()
        panels.append(stage.render(os.path.join(tmp, "strip_%d.png" % i)))
        labs.append("F%d" % f)
    sheet(panels, 8, pw, pw, labs, out, title="CLASS_KNIGHT_CARD, 8 FRAMES AT THE CARD CAMERA", scale=2)
    return os.path.basename(out)


def contact_sheet(stage, tmp, S, smp):
    """Every piece at true scale (one ortho camera, 100 px a stud), labelled with its key and triangles."""
    stage.hide_all()
    keys = [g[0] for g in GEAR]
    cols, cell = 6, 3.2
    rows = (len(keys) + cols - 1) // cols
    px_stud = int(100 * S)
    W, H = int(cols * cell * px_stud), int(rows * cell * px_stud)
    stage.settings(W, H, smp)
    d = Vector((math.sin(math.radians(32)) * math.cos(math.radians(20)), math.cos(math.radians(32)) * math.cos(math.radians(20)), math.sin(math.radians(20))))
    q = d.to_track_quat("Z", "Y")
    right, up = q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0))
    placed = []
    for i, key in enumerate(keys):
        P = stage.pieces[key]
        ob = stage.objs[key]
        r, c = i // cols, i % cols
        centre = right * ((c + 0.5) * cell - cols * cell / 2) + up * (rows * cell / 2 - (r + 0.5) * cell)
        lo, hi = bounds(seat_verts(P))
        mid = Vector(rb_to_bl((lo + hi) / 2))
        ob.matrix_world = Matrix.Translation(centre - mid)
        ob.hide_render = False
        placed.append(ob)
    cam = stage.cam
    cam.data.type, cam.data.ortho_scale, cam.data.sensor_fit = "ORTHO", cols * cell, "HORIZONTAL"
    cam.location = d * 60
    cam.rotation_euler = q.to_euler()
    img = stage.render(os.path.join(tmp, "contact.png"))
    canvas = flatten(img).copy()
    for i, key in enumerate(keys):
        r, c = i // cols, i % cols
        label(canvas, "%s %d" % (key.replace("Gear_", ""), stage.pieces[key].tris), int(c * cell * px_stud), int((r + 1) * cell * px_stud) - 30, scale=2, centre_w=int(cell * px_stud))
    out = np.ones((canvas.shape[0] + 60, canvas.shape[1], 3)) * 0.16
    label(out, "EVERY PIECE AT TRUE SCALE (100 PX A STUD), WITH ITS TRIANGLES", 12, 14, colour=GOLD)
    paste(out, canvas, 0, 60)
    save_png(out, os.path.join(OUT, "gear-5-contact.png"))
    for ob in placed:
        ob.hide_render = True
    return "gear-5-contact.png"


# ─── The filing chunk (world/42) ─────────────────────────────────────────────


def uploaded_sheets(pix):
    """{1: id, 2: id} when art/gear/uploaded-gear.json holds both sheets with this run's pixel sha1s, else None."""
    if not os.path.exists(UPLOADED):
        return None
    try:
        data = json.load(open(UPLOADED, encoding="utf-8"))
    except (OSError, ValueError):
        return None
    out = {}
    for k, name in ((1, "GearAtlas1"), (2, "GearAtlas2")):
        row = data.get(name) or {}
        if not row.get("id") or row.get("sha1") not in pix[k]:
            return None
        out[k] = int(row["id"])
    return out


def write_filing_chunk(rows, ids, path):
    lines = [
        "-- 42_file_gear.luau (VoxelWars class gear, Slice 7 R2). GENERATED by tools/models/make_gear.py from art/gear/gear-manifest.json: do not edit by hand.",
        "-- execute_luau, Edit, after File > Import 3D of art/gear/gear-2.fbx (Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig).",
        "-- Finds each imported MeshPart by its key wherever the importer put it, destroys that key's stand-in, files it under",
        "-- ServerStorage.ClassGearKit.<Class> with 41's frame (a half turn about Y, so the front faces -Z; the pivot is the seat), Size",
        "-- from the manifest, the flags of architecture-gear section 4, TextureID = its sheet (GearAtlas1 or GearAtlas2), and the",
        "-- attributes GearOffset, GearClass and GearSlot; removes the import containers. Returns filed, missing, stand-ins left and",
        "-- warnings (expected 23, 0, 0).",
        PLACE_GUARD,
        "local SHEET_IDS = { [1] = %d, [2] = %d } -- art/gear/uploaded-gear.json (GearAtlas1, GearAtlas2); 0 is the review preview and refuses to run" % (ids[1], ids[2]),
        "if SHEET_IDS[1] == 0 or SHEET_IDS[2] == 0 then",
        '\terror("42_file_gear: preview only; art/gear/uploaded-gear.json holds no ids for both gear sheets yet")',
        "end",
        'local SS = game:GetService("ServerStorage")',
        'local KIT_NAME = "ClassGearKit"',
        "",
        "local MESHES = {",
    ]
    for r in rows:
        lines.append('\t{ key = "%s", class = "%s", slot = "%s", sheet = %d, size = %s, centre = %s, offset = %s },' % (
            r["key"], r["class"], r["slot"], r["sheet"], lua_vec(r["size"]), lua_vec(r["centre"]), lua_vec(r["offset"])))
    lines += [
        "}",
        "",
        "local kit = SS:FindFirstChild(KIT_NAME)",
        "if not kit then",
        '\tkit = Instance.new("Folder")',
        "\tkit.Name = KIT_NAME",
        "\tkit.Parent = SS",
        "end",
        "local byKey, keys = {}, {}",
        "for _, row in ipairs(MESHES) do",
        "\tbyKey[row.key] = row",
        "\tkeys[#keys + 1] = row.key",
        "end",
        "table.sort(keys, function(a, b)",
        "\treturn #a > #b",
        "end)",
        "local function matchKey(name)",
        "\tif byKey[name] then",
        "\t\treturn name",
        "\tend",
        "\tfor _, k in ipairs(keys) do",
        '\t\tif name:sub(1, #k) == k and not name:sub(#k + 1, #k + 1):match("%w") then',
        "\t\t\treturn k",
        "\t\tend",
        "\tend",
        "\treturn nil",
        "end",
        "",
        "local found, touched, warnings = {}, {}, {}",
        'local SEARCH = { "Workspace", "ReplicatedStorage", "ServerStorage", "ReplicatedFirst", "StarterPack", "Lighting", "ServerScriptService" }',
        "for _, serviceName in ipairs(SEARCH) do",
        "\tlocal ok, service = pcall(function()",
        "\t\treturn game:GetService(serviceName)",
        "\tend)",
        "\tif ok and service then",
        "\t\tfor _, d in ipairs(service:GetDescendants()) do",
        '\t\t\tif d:IsA("MeshPart") and not d:IsDescendantOf(kit) then',
        "\t\t\t\tlocal k = matchKey(d.Name)",
        '\t\t\t\tif not k and d.Parent and d.Parent:IsA("Model") and #d.Parent:GetChildren() == 1 then',
        "\t\t\t\t\tk = matchKey(d.Parent.Name)",
        "\t\t\t\tend",
        "\t\t\t\tif k and not found[k] then",
        "\t\t\t\t\tfound[k] = d",
        "\t\t\t\tend",
        "\t\t\tend",
        "\t\tend",
        "\tend",
        "end",
        "",
        "local function apply(part, row)",
        "\tlocal want = Vector3.new(row.size[1], row.size[2], row.size[3])",
        "\tlocal had = part.Size",
        "\tif had.Y > 0 then",
        "\t\tlocal rx, rz = (had.X / had.Y) / (want.X / want.Y), (had.Z / had.Y) / (want.Z / want.Y)",
        "\t\tif math.abs(rx - 1) > 0.05 or math.abs(rz - 1) > 0.05 then",
        '\t\t\twarnings[#warnings + 1] = row.key .. ": mesh axes look swapped, imported Size " .. tostring(had)',
        "\t\tend",
        "\tend",
        "\tpart.Anchored = true",
        "\tpart.Size = want",
        "\tpart.CFrame = CFrame.new(row.centre[1], row.centre[2], row.centre[3]) * CFrame.Angles(0, math.pi, 0)",
        "\tpart.PivotOffset = part.CFrame:Inverse()",
        '\tpart.TextureID = "rbxassetid://" .. tostring(SHEET_IDS[row.sheet])',
        "\tpart.CanCollide = false",
        "\tpart.CanQuery = false",
        "\tpart.CanTouch = false",
        "\tpart.Massless = true",
        "\tpart.CastShadow = false",
        "\tpart.Material = Enum.Material.SmoothPlastic",
        '\tpart.MaterialVariant = ""',
        "\tpart.Color = Color3.new(1, 1, 1)",
        "\tpart.Transparency = 0",
        "\tpcall(function()",
        "\t\tpart.RenderFidelity = Enum.RenderFidelity.Automatic",
        "\tend)",
        "\tpcall(function()",
        "\t\tpart.CollisionFidelity = Enum.CollisionFidelity.Box",
        "\tend)",
        "\tfor _, c in ipairs(part:GetChildren()) do",
        '\t\tif c:IsA("SurfaceAppearance") then',
        "\t\t\tc:Destroy()",
        "\t\tend",
        "\tend",
        '\tpart:SetAttribute("GearOffset", Vector3.new(row.offset[1], row.offset[2], row.offset[3]))',
        '\tpart:SetAttribute("GearClass", row.class)',
        '\tpart:SetAttribute("GearSlot", row.slot)',
        '\tpart:SetAttribute("GearStandIn", nil)',
        "end",
        "",
        "local filed, missing = 0, {}",
        "for _, row in ipairs(MESHES) do",
        "\tlocal home = kit:FindFirstChild(row.class)",
        "\tif not home then",
        '\t\thome = Instance.new("Folder")',
        "\t\thome.Name = row.class",
        "\t\thome.Parent = kit",
        "\tend",
        "\tlocal incoming = found[row.key]",
        "\tlocal existing = home:FindFirstChild(row.key)",
        "\tif incoming then",
        "\t\tlocal p = incoming.Parent",
        '\t\twhile p and p:IsA("Model") do',
        "\t\t\ttouched[p] = true",
        "\t\t\tp = p.Parent",
        "\t\tend",
        "\t\tfor _, c in ipairs(home:GetChildren()) do",
        "\t\t\tif c.Name == row.key and c ~= incoming then",
        "\t\t\t\tc:Destroy()",
        "\t\t\tend",
        "\t\tend",
        "\t\tincoming.Name = row.key",
        "\t\tincoming.Parent = home",
        "\t\tapply(incoming, row)",
        "\t\tfiled += 1",
        '\telseif existing and existing:IsA("MeshPart") then',
        "\t\tapply(existing, row)",
        "\t\tfiled += 1",
        "\telse",
        "\t\tmissing[#missing + 1] = row.key",
        "\tend",
        "end",
        "",
        "local removed = 0",
        "for container in pairs(touched) do",
        "\tif container.Parent and not container:IsDescendantOf(kit) then",
        "\t\tlocal holdsPart = false",
        "\t\tfor _, d in ipairs(container:GetDescendants()) do",
        '\t\t\tif d:IsA("BasePart") then',
        "\t\t\t\tholdsPart = true",
        "\t\t\t\tbreak",
        "\t\t\tend",
        "\t\tend",
        "\t\tif not holdsPart then",
        "\t\t\tcontainer:Destroy()",
        "\t\t\tremoved += 1",
        "\t\tend",
        "\tend",
        "end",
        "",
        "local standIns = 0",
        "for _, d in ipairs(kit:GetDescendants()) do",
        '\tif d:IsA("BasePart") and (d:GetAttribute("GearStandIn") == true or not d:IsA("MeshPart")) then',
        "\t\tstandIns += 1",
        "\tend",
        "end",
        'return string.format("filed %d, missing %d (%s), stand-ins left %d, containers removed %d, warnings: %s", filed, #missing,',
        '\ttable.concat(missing, ", "), standIns, removed, if #warnings > 0 then table.concat(warnings, "; ") else "none")',
        "",
    ]
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))


def main():
    if os.environ.get("VW_GEAR_SWEEP_CLASS"):
        return sweep_worker(os.environ["VW_GEAR_SWEEP_CLASS"], os.environ["VW_GEAR_SWEEP_OUT"])
    t_start = time.time()
    log_lines = []

    def log(*a):
        s = " ".join(str(x) for x in a)
        print(s, flush=True)
        log_lines.append(s)

    frozen_before = frozen_hashes()
    os.makedirs(OUT, exist_ok=True)
    # check 16 first: no faulty geometry is written, and no sweep starts on it
    c16 = check_clean(build_all())
    for k, v in c16["pieces"].items():
        if v["faults"]:
            log("  check 16 %s: %s" % (k, " | ".join(v["faults"])))
    log("check 16 (clean geometry, %d pieces): %s" % (len(c16["pieces"]), "PASS" if c16["pass"] else "FAIL"))
    if os.environ.get("VW_GEAR_CLEAN_OUT"):
        with open(os.environ["VW_GEAR_CLEAN_OUT"], "w", encoding="utf-8", newline="\n") as f:
            json.dump(c16, f, indent=1)
    if os.environ.get("VW_GEAR_CLEAN_ONLY"):
        return None
    if not c16["pass"]:
        log("STOPPED: check 16 (clean geometry) failed; nothing written")
        raise SystemExit(3)
    inv = parse_inputs()
    _px, rig_parts = parse_rig()
    tmp = tempfile.mkdtemp(prefix="vw_gear2_")
    log("inputs: %d classes, %d rarities, %d Head rows, %d clips, CardClips %s (%s)" % (len(inv["classes"]), len(inv["rarities"]), len(inv["heads"]),
        len(inv["clips"]), inv["card_clips"], inv["card_clips_source"]))
    stops = []
    checks = {"version": 2, "constants": {k: globals()[k] for k in (
        "MAX_TRIS_PIECE", "MAX_TRIS_CLASS", "PARITY_TRIS", "PARITY_SHARE", "FREE_SHARE_MIN", "PX_STUD_CARD", "PX_STUD_MIN", "PX_STUD_STOP", "GUTTER_PX",
        "DILATE_PX", "RARITY_DE_MIN", "KNIGHT_PAID_DE_MIN", "HELD_TOL", "HAT_TOL", "LOOSE_FRAMES_MAX", "LOOSE_DEPTH_MAX", "RIGHT_ARM_MIN_Y", "SLIVER_MAX",
        "RIGHT_BELT_MAX", "SHOULDER_CREST_MAX", "INNER_CUT", "SHIELD_FACE_CARD", "SHIELD_FACE_REST", "SHIELD_FACE_FRONT", "BARE_SHARE_MIN",
        "HEAD_SHARE_MIN", "BARE_OF_HEAD_MIN", "OUTLINE_30_MIN", "RELIEF_MIN", "RELIEF_MAX", "BEVEL_MIN", "BEVEL_MAX", "PAINT_SPREAD_MIN",
        "PAINT_SPREAD_STOP", "EDGE_LIGHT_MIN", "EDGE_LIGHT_STEEL", "EDGE_LIGHT_STOP", "GRADIENT_MAX", "GRADIENT_STOP", "WELD_GAP")}}
    sweep_poll = None
    if not os.environ.get("VW_GEAR_NO_SWEEP"):
        jobs = int(os.environ.get("VW_GEAR_SWEEP_JOBS", "4"))
        sweep_poll = start_sweeps(CLASS_ORDER, tmp, jobs)
        log("check 5: %d class sweeps started, %d at a time (logs in %s)" % (len(CLASS_ORDER), jobs, tmp))

    # scene A: the card views, the card clip
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    atlas_mod = import_module("make_atlas_for_gear", os.path.join(HERE, "make_atlas.py"))
    vox_mod = atlas_mod.vox
    poser = Poser(atlas_mod, scene, rig_parts)
    pc = inv["portrait"]
    yaw = math.radians(pc["Yaw"])
    cam = (math.sin(yaw) * pc["Distance"], pc["Height"] + 3.25, -math.cos(yaw) * pc["Distance"])
    views = {c: (poser.pose(card_clip(inv, c), 0), cam) for c in CLASS_ORDER}
    rest_pose = poser.pose(None)
    c15 = card_clip_check(poser, inv)
    log("check 15: rebake %.2g, other parts %.2g, left arm %.3f, keys %s; file vs bake frame 0 %.2g, max %.4f (frame %d); AnimationDataCard %s" % (
        c15["rebakeVsStored"], c15["otherPartsDiff"], c15["leftArmDiff"], [k["frame"] for k in c15["changedKeys"]], c15["fileVsBake"]["frame0"],
        c15["fileVsBake"]["max"], c15["fileVsBake"]["maxAtFrame"], c15["animationDataCard"]))

    # the pieces, their charts and paint
    pieces = build_all()
    sheets = {1: np.zeros((SHEET_W, SHEET_W, 3)), 2: np.zeros((SHEET_W, SHEET_W, 3))}
    layouts, paint_stats, card_faces = {}, {}, {}
    for cls in CLASS_ORDER:
        ps = [pieces[g[0]] for g in GEAR if class_of(g[0]) == cls]
        rec, _charts, sw_uv = layout_class(cls, ps, HALVES, log=log, view=views[cls])
        for i, P in enumerate(ps):
            P._pi = i
        R = raster_cell(cls, ps)
        flags = {P.key: edge_flags(P, HALVES[P.part]) for P in ps}
        D, AL, ST, VX = edge_maps(R, ps, flags)
        occ = bake_ao(R, ps, HALVES)
        col, valid, maps = paint_cell(cls, ps, R, D, AL, ST, VX, occ, rec["pxPerStud"], sw_uv)
        for P in ps:
            paint_stats[P.key] = paint_stats_piece(P, cls, col, R, maps, occ)
            card_faces[P.key] = {fi for fi in range(len(P.f)) if fi not in P.hidden and card_facing(P, views[cls], fi)}
        col = dilate(col, valid, DILATE_PX)
        sh, cx, cy = CLASS_SHEET[cls]
        sheets[sh][cy : cy + CELL, cx : cx + CELL] = col
        layouts[cls] = rec
    sheets = {k: np.round(np.clip(v, 0, 1) * 255) / 255 for k, v in sheets.items()}
    pix = {k: pixels_sha(sheets[k]) for k in sheets}
    rows, per_class = [], {}
    for key, slot, part, off, box, centre, target, hair, fn in GEAR:
        P = pieces[key]
        lo, hi = bounds(seat_verts(P))
        size, cen = (hi - lo), (hi + lo) / 2
        dc = float(np.abs(cen - np.array(centre)).max())
        _sh, cx, cy = CLASS_SHEET[P.cls]
        comps_ = {}
        for r in P.comps:
            comps_.setdefault(r["name"], r["role"])
        cf_area = sum(poly_area(P.fpoly[fi]) for fi in card_faces[key])
        rows.append({"key": key, "class": P.cls, "slot": slot, "part": part, "offset": [round(v, 4) + 0.0 for v in off],
                     "size": [round(float(v), 4) for v in size], "centre": [round(float(v), 4) + 0.0 for v in cen], "tris": P.tris, "target": target,
                     "sheet": P.sheet, "cell": {"x": cx, "y": cy, "w": CELL, "h": CELL}, "hidesHair": hair, "digest": piece_digest(P),
                     "components": [{"name": n, "role": r} for n, r in comps_.items()],
                     "cardFacing": {"faces": len(card_faces[key]), "area": round(cf_area, 3)},
                     "box2": list(box), "centre2": list(centre), "centreDelta": round(dc, 4)})
        per_class[P.cls] = per_class.get(P.cls, 0) + P.tris
    offset_changes = [{"key": r["key"], "built centre": r["centre"], "section 2 centre": r["centre2"], "delta": r["centreDelta"], "size": r["size"],
                       "section 2 box": r["box2"]} for r in rows if r["centreDelta"] > CENTRE_REPORT]
    checks["offsetChanges"] = offset_changes
    # check 2: budgets and texels
    tex = check_texels(pieces, card_faces)
    c2 = {"pieces": {r["key"]: {"tris": r["tris"], "target": r["target"], "pass": r["tris"] <= MAX_TRIS_PIECE} for r in rows},
          "classes": {c: {"tris": t, "pass": t <= MAX_TRIS_CLASS} for c, t in per_class.items()}, "texels": tex, "layouts": layouts}
    c2["pass"] = all(v["pass"] for v in c2["pieces"].values()) and all(v["pass"] for v in c2["classes"].values()) and all(v["pass"] for v in tex.values())
    c2["texelTargetsMet"] = {k: v["meetsTarget"] for k, v in tex.items()}
    checks["2_budget_texels"] = c2
    c3 = check_weld(pieces)
    checks["3_weld"] = {"pieces": c3, "pass": all(v["pass"] for v in c3.values())}
    for k, v in tex.items():
        log("  %-28s tris %4d  min px/stud card %s other %s  bent %.2f%%" % (k, pieces[k].tris, v["minCard"], v["minOther"], 100 * c3[k]["bentShare"]))
    log("  classes:", per_class)

    # the sheets, the meshes, the .blend (rewritten only when something changed)
    digest_all = hashlib.sha1(("".join(r["digest"] for r in rows) + pix[1] + pix[2]).encode()).hexdigest()
    old = json.load(open(MANIFEST_PATH, encoding="utf-8")) if os.path.exists(MANIFEST_PATH) else {}
    unchanged = old.get("digestAll") == digest_all and all(os.path.exists(p) for p in list(SHEET_PATHS.values()) + [FBX_PATH, BLEND_PATH])
    up = json.load(open(UPLOADED, encoding="utf-8")) if os.path.exists(UPLOADED) else {}
    up_sha = {k: (up.get(n) or {}).get("sha1") for k, n in ((1, "GearAtlas1"), (2, "GearAtlas2"))}
    moved = [k for k in (1, 2) if up_sha[k] and up_sha[k] != pix[k]]
    if moved and not os.environ.get("VW_GEAR_NEW_SHEETS"):
        # an uploaded sheet is frozen: a run that would repaint one stops before anything is written
        log("STOPPED: gear_atlas_%s would change from its uploaded pixels %s (now %s); nothing written. VW_GEAR_NEW_SHEETS=1 for a deliberate "
            "remodel, which then needs a new upload" % (moved, [up_sha[k] for k in moved], [pix[k] for k in moved]))
        raise SystemExit(4)
    if not unchanged:
        for k in (1, 2):
            save_png(sheets[k], SHEET_PATHS[k])
    for k in (1, 2):
        if pixels_sha(load_png(SHEET_PATHS[k])[..., :3]) != pix[k]:
            stops.append("gear_atlas_%d.png on disk does not hold the painted pixels" % k)
    file_sha = {k: sha1_file(SHEET_PATHS[k]) for k in (1, 2)}
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if not unchanged:
        imgs = {}
        for k in (1, 2):
            imgs[k] = bpy.data.images.load(SHEET_PATHS[k])
            imgs[k].filepath = "//gear_atlas_%d.png" % k
        mats = {k: atlas_material("GearAtlas%d" % k, imgs[k], plastic=False) for k in (1, 2)}
        objs = []
        for key in [g[0] for g in GEAR]:
            ob = to_object(pieces[key], mats[pieces[key].sheet])
            bpy.context.scene.collection.objects.link(ob)
            objs.append(ob)
        export_fbx(objs, FBX_PATH)
        bpy.context.preferences.filepaths.save_version = 0
        bpy.ops.wm.save_as_mainfile(filepath=BLEND_PATH, compress=False, relative_remap=True)
        log("wrote gear-2.fbx, gear.blend, gear_atlas_1.png, gear_atlas_2.png")
    else:
        log("meshes and sheets unchanged since the manifest: not rewritten")
    manifest = {
        "version": 2, "sheets": {str(k): {"file": os.path.basename(SHEET_PATHS[k]), "pixelSha1": pix[k], "fileSha1": file_sha[k]} for k in (1, 2)},
        "size": [SHEET_W, SHEET_W], "cell": CELL, "inset": INSET, "gutter": GUTTER_PX, "dilate": DILATE_PX,
        "cells": {c: {"sheet": CLASS_SHEET[c][0], "x": CLASS_SHEET[c][1], "y": CLASS_SHEET[c][2], "w": CELL, "h": CELL} for c in CLASS_ORDER},
        "frame": "Roblox axes in the frame of the part each piece rides on, origin at the seat (its MetaConfig Offset): +X the character's right, +Y up, -Z its front. centre = the box centre from the seat, size = the box. Filed by world/42 with CFrame.new(centre) * CFrame.Angles(0, math.pi, 0) and PivotOffset = CFrame:Inverse().",
        "budget": {"kind": "gear", "piece": MAX_TRIS_PIECE, "class": MAX_TRIS_CLASS}, "digestAll": digest_all, "cardClips": inv["card_clips"],
        "pieces": rows, "layouts": layouts,
    }
    # check 4: the FBX read back
    c4 = reimport_check(FBX_PATH, rows)
    c4["pass"] = c4["meshes"] == len(GEAR) and not c4["problems"]
    c4["offsetChanges"] = offset_changes
    checks["4_reimport"] = c4
    log("check 4: %d meshes, problems %s" % (c4["meshes"], c4["problems"]))
    # world/42
    ids = uploaded_sheets({k: (pix[k], file_sha[k]) for k in (1, 2)})
    preview = os.environ.get("VW_GEAR_FILING_PREVIEW")
    if ids:
        write_filing_chunk(rows, ids, FILE_CHUNK)
        log("wrote world/42_file_gear.luau with ids", ids)
    elif preview:
        write_filing_chunk(rows, {1: 0, 2: 0}, preview if os.path.isabs(preview) else os.path.join(GAME, preview))
        log("no uploaded gear sheets with this run's sha1s: wrote the preview with ids 0 to %s" % preview)
    else:
        log("world/42_file_gear.luau not written: no uploaded gear sheets (VW_GEAR_FILING_PREVIEW writes a preview)")

    # scene B: every body, the static checks, the renders
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    atlas_mod = import_module("make_atlas_for_gear", os.path.join(HERE, "make_atlas.py"))
    vox_mod = atlas_mod.vox
    vox_models, _keys, _kit = vox_mod.build_models()
    poser = Poser(atlas_mod, scene, rig_parts)
    sw = Sweep(inv, pieces, poser, vox_models, rig_parts)
    held, env, zones, belts, profiles = check_static(pieces, sw, rig_parts)
    for r in rows:
        if r["key"] in profiles:
            r["profile"] = profiles[r["key"]]["profile"]
    with open(MANIFEST_PATH, "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, indent=1)
    checks["10_held_static"] = {"pieces": held, "belts": belts, "pass": all(v["pass"] for v in held.values()) and all(v["pass"] for v in belts.values())}
    checks["11_hat_envelope"] = {"pieces": env, "shoulders": profiles, "pass": all(v["pass"] for v in env.values()) and all(v["pass"] for v in profiles.values())}
    checks["zones_written"] = zones
    band = check_band(pieces, rig_parts)
    checks["6_band"] = {"classes": band, "pass": all(v["pass"] for v in band.values())}
    c9 = main_colours(pieces, sheets, inv)
    checks["9_colour"] = {"pieces": c9, "pass": all(v["pass"] for v in c9.values())}
    c12 = check_shield(views, rest_pose, pieces, inv)
    checks["12_shield"] = c12
    c13 = check_kit(pieces, HALVES, paint_stats)
    checks["13_kit"] = {"pieces": c13, "pass": all(v["pass"] for v in c13.values())}
    log("check 12:", {k: v["ratio"] for k, v in c12["views"].items()}, "check 13 problems:", {k: v["problems"] for k, v in c13.items() if v["problems"]})
    imgs = {k: bpy.data.images.load(SHEET_PATHS[k]) for k in (1, 2)}
    stage = Stage(scene, poser, pieces, imgs, vox_mod, vox_models, inv, atlas_mod)
    c7 = card_read(stage, tmp)
    checks["7_card_read"] = {"classes": c7, "pass": all(v["pass"] for v in c7.values())}
    c14 = read_thirty(stage, tmp)
    checks["14_thirty"] = {"classes": c14, "pass": all(v["pass"] for v in c14.values())}
    log("check 7:", {c: (v["bare"], v["withHead"]) for c, v in c7.items()})
    log("check 14:", {c: (v["front"], v["front-right"], v["side"]) for c, v in c14.items()})
    only = [s for s in os.environ.get("VW_GEAR_ONLY", "portraits,lineup,back,hats,contact,compare,closeups,thirty,beforeafter,sheets,strip,motion").split(",") if s]
    made = []
    if not os.environ.get("VW_GEAR_NO_RENDER"):
        made += stills(stage, tmp, [s for s in only if s != "motion"], bool(os.environ.get("VW_GEAR_DRAFT")), log)
        log("stills:", made)
    # check 5
    sweep = {}
    if sweep_poll is not None:
        sweep = sweep_poll(block=True)
        c5 = {"classes": sweep, "pass": all(v.get("pass") for v in sweep.values()) and len(sweep) == len(CLASS_ORDER)}
        for cid in CLASS_ORDER:
            v = sweep.get(cid, {})
            log("  sweep %s: pass %s, strict fails %s, loose runs over %s, worst %s" % (cid, v.get("pass"), v.get("strictFailCount"),
                len(v.get("looseRunsOver", [])), v.get("worstLoose")))
        if not os.environ.get("VW_GEAR_NO_RENDER") and "motion" in only:
            made += stills(stage, tmp, ["motion"], bool(os.environ.get("VW_GEAR_DRAFT")), log, sweep=sweep)
    else:
        c5 = {"skipped": True, "pass": False}
        log("check 5 SKIPPED (VW_GEAR_NO_SWEEP)")
    checks["5_sweep"] = c5
    checks["stills"] = made
    # check 8: parity
    widths = rest_widths(pieces, rig_parts)
    shares = {c: c7[c]["withHead"] for c in CLASS_ORDER}
    outline = {c: c14[c]["gain"] for c in CLASS_ORDER}
    med_t, med_s = float(np.median(list(per_class.values()))), float(np.median(list(shares.values())))
    gem = [c for c in CLASS_ORDER if inv["classes"][c]["unlock"] == "Gems"]
    free = [c for c in CLASS_ORDER if inv["classes"][c]["unlock"] == "Free"]
    c8 = {"medianTris": med_t, "medianShare": med_s, "tris": per_class, "share": shares, "restWidth": widths, "outline30": outline, "gem": gem, "free": free, "fails": []}
    for c in CLASS_ORDER:
        if abs(per_class[c] - med_t) > PARITY_TRIS * med_t:
            c8["fails"].append("%s tris %d vs median %.0f" % (c, per_class[c], med_t))
        if abs(shares[c] - med_s) > PARITY_SHARE * med_s:
            c8["fails"].append("%s card share %.3f vs median %.3f" % (c, shares[c], med_s))
    for g_ in gem:
        for name, d in (("tris", per_class), ("card share", shares), ("rest width", widths), ("outline gain at 30 studs", outline)):
            if all(d[g_] > d[c] for c in CLASS_ORDER if c != g_):
                c8["fails"].append("the Gem class %s is the strict maximum of %s" % (g_, name))
    for fc_ in free:
        if shares[fc_] < FREE_SHARE_MIN * med_s:
            c8["fails"].append("the free class %s card share %.3f < %.2f x median" % (fc_, shares[fc_], FREE_SHARE_MIN))
    c8["pass"] = not c8["fails"]
    checks["8_parity"] = c8
    checks["15_card_clip"] = c15
    checks["16_clean"] = c16
    # check 1: frozen files, after
    frozen_after = frozen_hashes()
    changed = sorted(k for k in frozen_before if frozen_before.get(k) != frozen_after.get(k))
    added = sorted(k for k in frozen_after if k not in frozen_before)
    checks["1_frozen"] = {"files": len(frozen_before), "changed": changed, "addedByOthers": added, "pass": not changed, "sha1": frozen_after}
    checks["sheets"] = {str(k): {"file": "art/gear/" + os.path.basename(SHEET_PATHS[k]), "fileSha1": file_sha[k], "pixelSha1": pix[k]} for k in (1, 2)}
    checks["seconds"] = round(time.time() - t_start, 1)
    names = {"1_frozen": "1 frozen", "2_budget_texels": "2 budgets/texels", "3_weld": "3 weld", "4_reimport": "4 re-import", "5_sweep": "5 sweep",
             "6_band": "6 band", "7_card_read": "7 card read", "8_parity": "8 parity", "9_colour": "9 colour", "10_held_static": "10 held static",
             "11_hat_envelope": "11 hat envelope", "12_shield": "12 shield face", "13_kit": "13 kit build", "14_thirty": "14 read at 30", "15_card_clip": "15 card clip",
             "16_clean": "16 clean geometry"}
    summary = {}
    for k, nm in names.items():
        summary[nm] = "PASS" if checks[k]["pass"] else "FAIL"
        if not checks[k]["pass"]:
            stops.append("check %s failed" % nm)
    checks["summary"] = summary
    checks["stops"] = stops
    checks["log"] = log_lines
    with open(CHECKS_PATH, "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else (sorted(o) if isinstance(o, set) else str(o)))
    log("SUMMARY", summary)
    log("sheets: %s" % {k: (file_sha[k], pix[k]) for k in (1, 2)})
    if stops:
        log("STOPPED:")
        for s in stops:
            log("  -", s)
        raise SystemExit(2)
    log("GEAR R2 OK in %.0f s" % (time.time() - t_start))


if __name__ == "__main__":
    main()
