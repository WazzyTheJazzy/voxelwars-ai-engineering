"""kitlib.checks: The checks: samples and solids, the per-clip sweep (check 5) and its masks, the static checks (held, envelope,
band, texels, weld, colour, kit build, card read, read at 30), clean geometry (check 16) and the card clip (check 15).

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import hashlib
import math
import os
import re
import time

import numpy as np
from mathutils import Vector, bvhtree
from .rig import ANIMDATA_CARD, CARD_CLIPS_JSON, CARD_FILE_TOL, CARD_FRAME0_TOL, CARD_LA, CF, CLASS_ORDER, GEAR, HALVES, card_clip, class_of, side_of
from .geom import RIGHT_BELT_MAX, ROLES, _basis, face_normal, hidden_faces, poly_area, seat_verts, shoulder_cuts, weld_normals
from .uv import PX_STUD_CARD, PX_STUD_MIN, SHEET_W
from .paint import MATS, de2000, hx, lum, srgb_lab, to_hex
from .export import sha1_file
from .stage import THIRTY_VIEWS, thirty_cam, with_ids

PX_STUD_STOP = 75
HELD_TOL = 0.02
LOOSE_FRAMES_MAX = 4
LOOSE_DEPTH_MAX = 0.12
RIGHT_ARM_MIN_Y = 0.58
SLIVER_MAX = 0.045
SHOULDER_CREST_MAX = 0.125
BAND_MAX = 0.15
BENT_MAX = 0.10


RARITY_DE_MIN, KNIGHT_PAID_DE_MIN = 12, 10
BARE_SHARE_MIN, HEAD_SHARE_MIN, BARE_OF_HEAD_MIN, OUTLINE_30_MIN = 0.05, 0.08, 0.5, 0.025
RELIEF_MIN, RELIEF_MAX, BEVEL_MIN, BEVEL_MAX = 0.015, 0.08, 0.025, 0.06
PAINT_SPREAD_MIN, PAINT_SPREAD_STOP = 0.05, 0.03
EDGE_LIGHT_MIN, EDGE_LIGHT_STEEL, EDGE_LIGHT_STOP = 0.12, 0.35, 0.08
GRADIENT_MAX, GRADIENT_STOP = 0.12, 0.18


def box_samples(half, step=0.06):
    pts = []
    for ax in range(3):
        o = [a for a in range(3) if a != ax]
        n0 = max(2, int(2 * half[o[0]] / step) + 1)
        n1 = max(2, int(2 * half[o[1]] / step) + 1)
        U, V = np.meshgrid(np.linspace(-half[o[0]], half[o[0]], n0), np.linspace(-half[o[1]], half[o[1]], n1))
        for s in (-1, 1):
            q = np.zeros((U.size, 3))
            q[:, ax] = s * half[ax]
            q[:, o[0]] = U.ravel()
            q[:, o[1]] = V.ravel()
            pts.append(q)
    return np.vstack(pts)


def tri_samples(P, step=0.05):
    """Surface points of a piece in its part's frame: every vertex and a barycentric grid on every triangle."""
    pts = [np.array([tuple(p) for p in P.v])]
    for f in P.f:
        for i in range(1, len(f) - 1):
            a, b, c = (np.array(tuple(P.v[j])) for j in (f[0], f[i], f[i + 1]))
            L = max(np.linalg.norm(b - a), np.linalg.norm(c - a), np.linalg.norm(c - b))
            n = int(L / step) + 1
            if n < 2:
                pts.append(((a + b + c) / 3)[None])
                continue
            W = np.array([(i_ / n, j_ / n) for i_ in range(n + 1) for j_ in range(n + 1 - i_)])
            pts.append(a + (b - a) * W[:, :1] + (c - a) * W[:, 1:2])
    out = np.vstack(pts)
    return np.unique(np.round(out, 4), axis=0)


def apply4(M, pts):
    return pts @ M[:3, :3].T + M[:3, 3]


def box_depth(pts_world, M, half):
    Mi = np.linalg.inv(M)
    q = apply4(Mi, pts_world)
    return np.maximum(np.min(np.array(half)[None, :] - np.abs(q), axis=1), 0.0)


def solids_world(P, M):
    out = []
    R, t = M[:3, :3], M[:3, 3]
    for planes, lo, hi, _c, _g in P.solids:
        n = planes[:, :3] @ R.T
        d = planes[:, 3] + n @ t
        corners = np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])])
        cw = apply4(M, corners)
        out.append((n, d, cw.min(axis=0) - 0.01, cw.max(axis=0) + 0.01))
    return out


def solids_depth(pts, solids):
    best = np.zeros(len(pts))
    for n, d, lo, hi in solids:
        sel = np.all((pts >= lo) & (pts <= hi), axis=1)
        if not sel.any():
            continue
        dd = np.min(d[None, :] - pts[sel] @ n.T, axis=1)
        best[sel] = np.maximum(best[sel], np.maximum(dd, 0.0))
    return best


class VoxelSolid:
    """A voxel model (make_voxels.Model) as a solid in its pivot frame (Roblox axes), scaled: inside tests and depths."""

    def __init__(self, m, scale=1.0):
        self.key = m.key
        cells = np.array(sorted(m.grid.v.keys()), dtype=int)
        self.lo = cells.min(axis=0)
        dims = cells.max(axis=0) - self.lo + 1
        self.occ = np.zeros(dims + 2, dtype=bool)
        self.occ[tuple((cells - self.lo + 1).T)] = True
        self.pitch, self.origin, self.scale = m.pitch * scale, np.array(m.origin, dtype=float), scale
        faces = []
        for ax in range(3):
            for s in (-1, 1):
                nb = np.roll(self.occ, -s, axis=ax)
                exp = self.occ & ~nb
                idx = np.argwhere(exp) - 1 + self.lo
                for v in idx:
                    faces.append((ax, v[ax] + (1 if s > 0 else 0), v))
        self.F = np.array([[f[0], f[1]] + list(f[2]) for f in faces], dtype=float)
        samples = []
        for ax, c, v in faces:
            o = [a for a in range(3) if a != ax]
            for du, dv in ((0.5, 0.5), (0.05, 0.05), (0.95, 0.05), (0.05, 0.95), (0.95, 0.95)):
                p = np.array(v, dtype=float)
                p[ax] = c
                p[o[0]] += du
                p[o[1]] += dv
                samples.append(p)
        self.samples = self.to_pivot(np.array(samples))

    def to_pivot(self, vox):
        a = (vox - self.origin) * self.pitch
        return np.stack([-a[:, 0], a[:, 2], a[:, 1]], axis=1)

    def to_vox(self, pts):
        a = np.stack([-pts[:, 0], pts[:, 2], pts[:, 1]], axis=1)
        return a / self.pitch + self.origin

    def depth(self, pts):
        v = self.to_vox(pts)
        idx = np.floor(v).astype(int) - self.lo + 1
        ok = np.all((idx >= 0) & (idx < np.array(self.occ.shape)), axis=1)
        inside = np.zeros(len(pts), dtype=bool)
        inside[ok] = self.occ[tuple(idx[ok].T)]
        out = np.zeros(len(pts))
        if inside.any():
            q = v[inside]
            best = np.full(len(q), 1e9)
            for ax in range(3):
                o = [a for a in range(3) if a != ax]
                Fa = self.F[self.F[:, 0] == ax]
                if not len(Fa):
                    continue
                dn = np.abs(q[:, ax : ax + 1] - Fa[None, :, 1])
                du = np.maximum(0, np.maximum(Fa[None, :, 2 + o[0]] - q[:, o[0] : o[0] + 1], q[:, o[0] : o[0] + 1] - (Fa[None, :, 2 + o[0]] + 1)))
                dv = np.maximum(0, np.maximum(Fa[None, :, 2 + o[1]] - q[:, o[1] : o[1] + 1], q[:, o[1] : o[1] + 1] - (Fa[None, :, 2 + o[1]] + 1)))
                best = np.minimum(best, np.sqrt(dn ** 2 + du ** 2 + dv ** 2).min(axis=1))
            out[inside] = best * self.pitch
        return out


class BoxSolid:
    def __init__(self, key, half):
        self.key, self.half = key, tuple(half)
        self.samples = box_samples(half, 0.05)

    def depth(self, pts):
        return np.maximum(np.min(np.array(self.half)[None, :] - np.abs(pts), axis=1), 0.0)


def held_bodies(inv, vox_models):
    """Every held kind, card prop and the mannequin stick, each as (solid, CF from its own frame to the Right Arm's)."""
    T0 = CF(p=(0, -1.125, -inv["forward"]))
    out = {}
    out["held:block"] = (BoxSolid("HeldBlock", (inv["block"] / 2,) * 3), CF(p=(0, -1.125, -inv["block"] / 2 + inv["forward"])))
    sc = inv["scale"]
    for kind, key, row in (("sword", "Item_WoodSword", "Sword"), ("pickaxe", "Item_WoodPickaxe", "Pickaxe"), ("axe", "Item_IronAxe", "Axe"),
                           ("food", "Item_Steak", "Food"), ("bow stave", "Bow_Stave", "Gun")):
        s = sc.get(row, sc["Default"])
        cf = T0 * inv["grips"][row]
        if key == "Bow_Stave":
            cf = cf * CF(p=(inv["stave_centre"] * s, 0, 0))
        out["held:" + kind] = (VoxelSolid(vox_models[key], s), cf)
    pr = inv["prop"]
    Tp = CF(p=(0, -1.125, -pr["forward"]))
    for cid in CLASS_ORDER:
        item = inv["classes"][cid]["kit"][0]
        key = "Item_" + item
        size = inv["models"][key]["sizeStuds"]
        flat = size[2] < pr["flat_depth"]
        out["prop:" + item] = (VoxelSolid(vox_models[key], pr["flat_scale"] if flat else pr["block_scale"]), Tp * (pr["flat"] if flat else pr["block"]))
    size, grip = inv["stick"]
    out["stick"] = (BoxSolid("MannequinStick", (size[0] / 2, size[1] / 2, size[2] / 2)), grip)
    return out


# ─── Check 5: the sweep (one Blender per class, run beside the rest) ─────────

LOCOMOTION = ["Idle", "Idle_LookAround", "Idle_Scratch", "Idle_Stretch", "Idle_TapFoot", "Walk", "Run", "Sprint", "Sneak", "Crouch_Idle",
              "Crouch_Walk", "Jump", "Jump_New", "Fall", "Fall_New", "Land_Soft", "Land_Hard"]
HOLDS = ["HoldItem", "HoldSword", "HoldBlock", "HoldBow"]
HAT_EXTRA = ["Kill_Flex", "Win_Dance1", "Win_Dance2", "Win_Dance3", "Respawn_Pop"]
ACTION_PREFIX = ("Swing", "BlockMine", "Mine_", "Eat", "Bow", "BlockPlace", "Place_")


def never_geared(clip):
    c = (clip or "").split("@")[0].split("+")[0]
    return c.startswith(("Cut_", "Keeper_", "Pose_", "Portal_"))


def clip_sets(inv, cid):
    """R2 check 5: the clips that can play on this class's geared rig, split strict and loose. Every other class's card
    clip is out; a class with a CardClips row plays that on its card, not its Class_ clip."""
    card_clips = {c: card_clip(inv, c) for c in CLASS_ORDER}
    allc = list(inv["clips"]) + [v for v in inv["card_clips"].values() if v not in inv["clips"]]
    geared, out = [], {}
    for clip in allc:
        if never_geared(clip):
            out[clip] = "never geared (Cut_, Keeper_, Pose_, Portal_)"
            continue
        if clip in [card_clips[c] for c in CLASS_ORDER if c != cid]:
            out[clip] = "another class's card clip"
            continue
        if clip.startswith("Class_") and clip != card_clips[cid]:
            out[clip] = "the class's own card plays %s" % card_clips[cid]
            continue
        geared.append(clip)
    strict = [c for c in geared if c in LOCOMOTION or c in HOLDS or c == card_clips[cid]]
    loose = [c for c in geared if c not in strict]
    missing = [c for c in LOCOMOTION + HOLDS if c not in inv["clips"]]
    return {"geared": geared, "strict": strict, "loose": loose, "out": out, "missingNamed": missing, "card": card_clips[cid]}


def action_mask(inv, clip):
    m = inv["masks"]
    for name, row in (("Swing", "Swing"), ("BlockMine", "BlockMine"), ("Mine_", "BlockMine"), ("Eat", "Eat"), ("Bow_Draw", "BowDraw"),
                      ("BowDraw", "BowDraw"), ("Bow_Release", "BowRelease"), ("BowRelease", "BowRelease"), ("BlockPlace", "BlockPlace"), ("Place_", "BlockPlace")):
        if clip.startswith(name) and row in m:
            return None if "all" in m[row] else m[row]
    return None


def joint_mask(mask):
    if not mask:
        return None
    return [{"rs": "Right Shoulder", "ls": "Left Shoulder", "neck": "Neck", "root": "RootJoint"}.get(m, m) for m in mask]


class Sweep:
    """Check 5 and the static checks: the rig's parts, the class's pieces as samples and solids, every body."""

    def __init__(self, inv, pieces, poser, vox_models, rig_parts):
        self.inv, self.pieces, self.poser, self.rig_parts = inv, pieces, poser, rig_parts
        self.half = {p: tuple(s / 2 for s in rig_parts[p][0]) for p in rig_parts}
        self.body_samples = {p: box_samples(self.half[p]) for p in rig_parts}
        self.samples, self.vis = {}, {}
        for k, P in pieces.items():
            S = tri_samples(P)
            self.samples[k] = S
            self.vis[k] = S[np.min(np.array(self.half[P.part])[None, :] - np.abs(S), axis=1) <= 0.005]
        self.cape = VoxelSolid(vox_models["CapeMesh_Starter"])
        self.cape_cf = inv["cape_c0"] * inv["capes"]["Cape_Starter"].inv()
        self.hats = {k: (VoxelSolid(vox_models[k]), cf) for k, cf in inv["heads"].items()}
        self.held = held_bodies(inv, vox_models)

    def class_pieces(self, cid, head=True):
        return [self.pieces[g[0]] for g in GEAR if class_of(g[0]) == cid and g[0] in self.pieces and (head or g[1] != "Head")]

    def frame(self, cid, pose, bodies, head=True, rest=False):
        """One posed frame: rule (a)'s worst excess with its detail, and rule (b)'s worst excess per body."""
        ps = self.class_pieces(cid, head)
        world_b = {p: apply4(pose[p], self.body_samples[p]) for p in self.rig_parts}
        dd_cache, own_cache = {}, {}
        a_worst, a_detail = -9.0, None
        b = {}
        for P in ps:
            Mw = pose[P.part]
            gs = apply4(Mw, self.vis[P.key])
            sol = solids_world(P, Mw)
            for other in self.rig_parts:
                if other == P.part:
                    continue
                g1 = box_depth(gs, pose[other], self.half[other]).max() if len(gs) else 0.0
                ob = world_b[other][box_depth(world_b[other], Mw, self.half[P.part]) <= 0.005]
                g2 = solids_depth(ob, sol).max() if len(ob) else 0.0
                g = max(g1, g2)
                if g <= 0.0:
                    continue
                key = (P.part, other)
                if key not in dd_cache:
                    d1 = box_depth(world_b[P.part], pose[other], self.half[other]).max()
                    d2 = box_depth(world_b[other], pose[P.part], self.half[P.part]).max()
                    dd_cache[key] = max(d1, d2)
                d = dd_cache[key]
                allow = max(0.05, d + 0.05)
                if rest and "Torso" in (P.part, other) and ({P.part, other} & {"Left Arm", "Right Arm"}):
                    allow = max(allow, 0.06)
                m = g - allow
                if m > a_worst:
                    a_worst, a_detail = m, {"piece": P.key, "body": other, "depth": round(float(g), 4), "d": round(float(d), 4), "allow": round(float(allow), 4)}
            if not bodies:
                continue
            vis = np.ones(len(gs), dtype=bool)
            for q in self.rig_parts:
                vis &= box_depth(gs, pose[q], self.half[q]) <= 0.005
            gv = gs[vis]
            for name, (solid, part, cf) in bodies.items():
                M = pose[part] @ cf.m4()
                Mi = np.linalg.inv(M)
                d1 = solid.depth(apply4(Mi, gv)).max() if len(gv) else 0.0
                ss_all = apply4(M, solid.samples)
                keep = np.ones(len(ss_all), dtype=bool)
                for q in self.rig_parts:
                    keep &= box_depth(ss_all, pose[q], self.half[q]) <= 0.005
                ss = ss_all[keep]
                d2 = solids_depth(ss, sol).max() if len(ss) else 0.0
                dv = max(d1, d2)
                if dv <= 0.0:
                    continue
                key = (P.part, name)
                if key not in own_cache:
                    o1 = solid.depth(apply4(Mi, world_b[P.part])).max()
                    o2 = box_depth(ss_all, Mw, self.half[P.part]).max()
                    own_cache[key] = max(o1, o2)
                h = own_cache[key]
                ex = dv - max(HELD_TOL, h + HELD_TOL)
                if name not in b or ex > b[name][0]:
                    b[name] = (ex, P.key, round(float(dv), 4), round(float(h), 4))
        return a_worst, a_detail, b


def frames_of(poser, clip, step=2):
    n = poser.length(clip)
    return list(range(0, n + 1, step))


def run_sweep_class(sw, inv, cid, log):
    """Check 5 for one class. Strict frames may not exceed either rule; a loose clip's excess may last at most
    LOOSE_FRAMES_MAX frames (refined frame by frame) and never pass LOOSE_DEPTH_MAX."""
    t0 = time.time()
    sets = clip_sets(inv, cid)
    poser = sw.poser
    cape = {"cape": (sw.cape, "Torso", sw.cape_cf)}
    held = {k: (s, "Right Arm", cf) for k, (s, cf) in sw.held.items() if k.startswith("held:")}
    hats = {"hat:" + k: (s, "Head", cf) for k, (s, cf) in sw.hats.items()}
    prop = "prop:" + inv["classes"][cid]["kit"][0]
    propb = {prop: (sw.held[prop][0], "Right Arm", sw.held[prop][1])}
    strict_fail, loose_hits, frames = [], {}, [0]
    worst = {"a": -9.0, "b": -9.0}

    def evaluate(setname, label, pose, bodies, strict, head=True, rest=False, refine=None):
        frames[0] += 1
        a, det, b = sw.frame(cid, pose, bodies, head=head, rest=rest)
        worst["a"] = max(worst["a"], a)
        rows = []
        if a > 1e-9:
            rows.append(("a", a, det))
        for name, (ex, pk, dv, h) in b.items():
            worst["b"] = max(worst["b"], ex)
            if ex > 1e-9:
                rows.append(("b", ex, {"piece": pk, "body": name, "depth": dv, "own": h}))
        for rule, ex, det_ in rows:
            rec = dict(det_ or {}, rule=rule, set=setname, at=label, excess=round(float(ex), 4))
            if strict:
                strict_fail.append(rec)
            else:
                loose_hits.setdefault((setname, label.split("@")[0], rule, rec.get("body")), []).append((refine, rec))

    rest = poser.pose(None)
    evaluate("Full", "rest@0", rest, cape, True, rest=True)
    evaluate("Hat", "rest@0", rest, hats, True, head=False, rest=True)
    for clip in sets["geared"]:
        strict = clip in sets["strict"]
        for f in frames_of(poser, clip):
            pose = poser.pose(clip, f)
            evaluate("Full", "%s@%d" % (clip, f), pose, cape, strict, refine=(clip, f, None, None))
            if strict or clip in HAT_EXTRA:
                evaluate("Hat", "%s@%d" % (clip, f), pose, hats, strict, head=False, refine=(clip, f, None, "hat"))
    for clip in [sets["card"]]:
        for f in frames_of(poser, clip):
            evaluate("Held", "%s@%d" % (clip, f), poser.pose(clip, f), propb, True)
    for h in HOLDS:
        hl = poser.length(h)
        mask = joint_mask(inv["masks"].get(h))
        for base in LOCOMOTION:
            if base not in inv["clips"]:
                continue
            for f in frames_of(poser, base):
                pose = poser.pose(h, f % (hl + 1), over=(base, f), mask=mask)
                evaluate("Held", "%s+%s@%d" % (h, base, f), pose, held, True)
                evaluate("Hat", "%s+%s@%d" % (h, base, f), pose, hats, True, head=False)
    il = poser.length("Idle")
    for clip in sets["loose"]:
        if not clip.startswith(ACTION_PREFIX):
            continue
        mask = joint_mask(action_mask(inv, clip))
        for f in frames_of(poser, clip):
            pose = poser.pose(clip, f, over=("Idle", f % (il + 1)), mask=mask)
            evaluate("Held", "%s@%d" % (clip, f), pose, held, False, refine=(clip, f, ("Idle", il), "held"))
    # loose runs: refine the odd frames next to every hit, then measure runs in frames
    runs_over, runs = [], []
    for (setname, clip, rule, body), hits in loose_hits.items():
        fr = {}
        for ref, rec in hits:
            f = int(rec["at"].split("@")[1])
            fr[f] = rec["excess"]
        if hits and hits[0][0] is not None:
            ref = hits[0][0]
            for f in sorted(list(fr)):
                for g_ in (f - 1, f + 1):
                    if g_ < 0 or g_ in fr or g_ > poser.length(ref[0]):
                        continue
                    if ref[2] is None:
                        pose = poser.pose(ref[0], g_)
                    else:
                        pose = poser.pose(ref[0], g_, over=("Idle", g_ % (ref[2][1] + 1)), mask=joint_mask(action_mask(inv, ref[0])))
                    bodies = cape if ref[3] is None else (hats if ref[3] == "hat" else held)
                    a, det, b = sw.frame(cid, pose, bodies, head=ref[3] != "hat")
                    ex = a if rule == "a" else (b.get(body, (-9,))[0])
                    if ex > 1e-9:
                        fr[g_] = round(float(ex), 4)
        fs = sorted(fr)
        start = prev = fs[0]
        for x in fs[1:] + [None]:
            if x is not None and x == prev + 1:
                prev = x
                continue
            span = prev - start + 1
            depth = max(fr[q] for q in range(start, prev + 1) if q in fr)
            run = {"set": setname, "clip": clip, "rule": rule, "body": body, "frames": [start, prev], "span": span, "excess": depth}
            runs.append(run)
            if span > LOOSE_FRAMES_MAX or depth > LOOSE_DEPTH_MAX:
                runs_over.append(run)
            if x is not None:
                start = prev = x
    worst_loose = max(runs, key=lambda r: (r["excess"], r["span"])) if runs else None
    res = {"class": cid, "sets": {k: v for k, v in sets.items() if k != "out"}, "setsOut": sets["out"], "frames": frames[0],
           "strictFails": strict_fail[:200], "strictFailCount": len(strict_fail), "looseRuns": sorted(runs, key=lambda r: -r["excess"])[:120],
           "looseRunCount": len(runs), "looseRunsOver": runs_over, "worstLoose": worst_loose,
           "worstExcess": {k: round(float(v), 4) for k, v in worst.items()}, "seconds": round(time.time() - t0, 1)}
    res["pass"] = not strict_fail and not runs_over
    log("  sweep %s: %d frames, %d strict fails, %d loose runs (%d over), worst a %+.3f b %+.3f, %.0f s" % (
        cid, frames[0], len(strict_fail), len(runs), len(runs_over), worst["a"], worst["b"], res["seconds"]))
    return res


# ─── The static checks ───────────────────────────────────────────────────────


def check_static(pieces, sw, rig_parts):
    """Check 10 (held, static; the belts' right side), check 11 (hat envelope; the shoulder profile) and the zones."""
    held, env, zones, belts, profiles = {}, {}, {}, {}, {}
    for key, P in pieces.items():
        S = sw.samples[key]
        if P.part == "Right Arm":
            half = sw.half[P.part]
            So = S[np.min(np.array(half)[None, :] - np.abs(S), axis=1) <= 0.005]
            worst = {}
            for name, (solid, cf) in sw.held.items():
                Mi = np.linalg.inv(cf.m4())
                d1 = solid.depth(apply4(Mi, So)).max() if len(So) else 0.0
                ss = apply4(cf.m4(), solid.samples)
                ss = ss[np.min(np.array(half)[None, :] - np.abs(ss), axis=1) <= 0.005]
                d2 = solids_depth(ss, solids_world(P, np.eye(4))).max() if len(ss) else 0.0
                worst[name] = round(float(max(d1, d2)), 4)
            lo = S.min(axis=0)
            held[key] = {"worst": worst, "minY": round(float(lo[1]), 4), "minZ": round(float(lo[2]), 4),
                         "pass": max(worst.values()) <= HELD_TOL and lo[1] >= RIGHT_ARM_MIN_Y - 1e-3 and lo[2] >= -0.60 - 1e-3}
        if P.part == "Torso" and P.slot == "Belt":
            side = S[(S[:, 0] > 0.75 + 1e-4) & (np.abs(S[:, 2]) <= 0.30) & (S[:, 1] >= -1.10) & (S[:, 1] <= -0.84)]
            proud = float((side[:, 0] - 0.75).max()) if len(side) else 0.0
            belts[key] = {"rightSideProud": round(proud, 4), "pass": proud <= RIGHT_BELT_MAX + 1e-4}
        rig = S + np.array(rig_parts[P.part][1])
        if P.slot != "Head":
            inside = (rig[:, 1] > 4.5 + 1e-3) & (np.abs(rig[:, 0]) < 0.965 - 1e-3) & (rig[:, 2] > -1.15 + 1e-3) & (rig[:, 2] < 0.96 - 1e-3)
            env[key] = {"pointsInside": int(inside.sum()), "pass": not inside.any()}
        if P.slot in ("ShoulderL", "ShoulderR"):
            s = 1 if P.part == "Right Arm" else -1
            top = S[S[:, 1] > 1.125 + 1e-3]
            crest = float(S[:, 1].max())
            inner_top = int(((s * top[:, 0]) < -0.075 - 1e-3).sum()) if len(top) else 0
            prof = []
            for x in np.linspace(-0.375, 0.375, 13):
                col = S[np.abs(s * S[:, 0] - x) < 0.035]
                prof.append([round(float(x), 3), round(float(col[:, 1].max()), 4) if len(col) else None])
            profiles[key] = {"crest": round(crest, 4), "innerTopPoints": inner_top, "profile": prof,
                             "pass": crest <= 1.125 + SHOULDER_CREST_MAX + 1e-3 and inner_top == 0}
        z = []
        lo, hi = S.min(axis=0), S.max(axis=0)
        if P.part in ("Right Arm", "Left Arm"):
            s = 1 if P.part == "Right Arm" else -1
            inner = S[s * S[:, 0] < -0.185]
            if len(inner) and inner[:, 2].max() > 0.37 + 2e-3:
                z.append("inner-back cut: z %.3f" % inner[:, 2].max())
            sl = S[s * S[:, 0] < -0.375 - 1e-3]
            if len(sl) and (-0.375 - (s * sl[:, 0])).max() > SLIVER_MAX + 0.002:
                z.append("inner face: %.3f proud" % (-0.375 - (s * sl[:, 0])).max())
        if P.part == "Torso":
            if hi[1] > 1.12 + 1e-3:
                z.append("under the head: y %.3f" % hi[1])
            back = S[(S[:, 2] > 0.375 + 0.006) & (np.abs(S[:, 0]) < 0.70)]
            if len(back):
                z.append("on the back face: %d points" % len(back))
            left = S[(S[:, 0] < -0.75 - 1e-3) & (S[:, 1] > -1.125) & (S[:, 1] < 1.125)]
            if len(left) and (-0.75 - left[:, 0]).max() > SLIVER_MAX + 0.002:
                z.append("left side: %.3f proud" % (-0.75 - left[:, 0]).max())
            legs = S[(S[:, 1] < -1.125 - 0.02) & (np.abs(S[:, 0]) < 0.75 - 0.02)]
            if len(legs):
                z.append("before or behind a thigh: %d points (lowest y %.2f)" % (len(legs), legs[:, 1].min()))
        if P.slot == "Head":
            front = S[(S[:, 2] < -0.75 - 1e-3) & (S[:, 1] < 0.20 - 1e-3)]
            if len(front):
                z.append("on the eyes: %d points" % len(front))
            off = max(hi[0] - 0.75, -0.75 - lo[0], hi[1] - 0.75, -0.75 - lo[2], hi[2] - 0.75)
            z.append("furthest off the head %.3f (%s)" % (off, "brim allowed" if P.hair else "no brim"))
        zones[key] = z
    return held, env, zones, belts, profiles


def check_band(pieces, rig_parts):
    """Check 6: at rest, the share of each torso face's team band (y -0.42..+0.56) covered by the class's gear within 0.7."""
    out = {}
    tc = Vector(rig_parts["Torso"][1])
    for cid in CLASS_ORDER:
        verts, polys = [], []
        for P in pieces.values():
            if P.cls != cid:
                continue
            c = Vector(rig_parts[P.part][1]) - tc
            base = len(verts)
            verts += [p + c for p in P.v]
            polys += [[i + base for i in f] for f in P.f]
        tree = bvhtree.BVHTree.FromPolygons(verts, polys)
        faces = {}
        for name, n, ax_u, ax_v, o, (u0, u1) in (
            ("front", (0, 0, -1), (1, 0, 0), (0, 1, 0), (0, 0, -0.375), (-0.75, 0.75)),
            ("back", (0, 0, 1), (1, 0, 0), (0, 1, 0), (0, 0, 0.375), (-0.75, 0.75)),
            ("left", (-1, 0, 0), (0, 0, 1), (0, 1, 0), (-0.75, 0, 0), (-0.375, 0.375)),
            ("right", (1, 0, 0), (0, 0, 1), (0, 1, 0), (0.75, 0, 0), (-0.375, 0.375)),
        ):
            n, au, av, o = Vector(n), Vector(ax_u), Vector(ax_v), Vector(o)
            hit = tot = 0
            for u in np.linspace(u0 + 0.01, u1 - 0.01, 60):
                for v in np.linspace(-0.42 + 0.01, 0.56 - 0.01, 40):
                    loc = tree.ray_cast(o + au * u + av * v - n * 0.002, n, 0.7)[0]
                    tot += 1
                    hit += loc is not None
            faces[name] = round(hit / tot, 4)
        out[cid] = {"faces": faces, "pass": max(faces.values()) <= BAND_MAX}
    return out


def check_texels(pieces, card_faces):
    """Check 2's density: px a stud along each face's least-sampled direction (the UV map's singular values), the worst on
    the faces the card sees and on the rest (hidden faces exempt)."""
    out = {}
    for key, P in pieces.items():
        worst_card, worst_other, low_card, low_other = 1e9, 1e9, 0, 0
        for fi, (f, uvs) in enumerate(zip(P.f, P.uv)):
            if fi in P.hidden:
                continue
            for i in range(1, len(f) - 1):
                a, b, c = (np.array(tuple(P.v[j])) for j in (f[0], f[i], f[i + 1]))
                ua, ub, uc = (np.array(uvs[j]) * SHEET_W for j in (0, i, i + 1))
                e1, e2 = b - a, c - a
                if np.linalg.norm(np.cross(e1, e2)) < 2e-4:
                    continue
                x = e1 / np.linalg.norm(e1)
                y = e2 - x * e2.dot(x)
                y /= np.linalg.norm(y)
                E = np.array([[e1.dot(x), e2.dot(x)], [e1.dot(y), e2.dot(y)]])
                U = np.column_stack([ub - ua, uc - ua])
                s = float(np.linalg.svd(U @ np.linalg.inv(E), compute_uv=False).min())
                if fi in card_faces[key]:
                    worst_card = min(worst_card, s)
                    low_card += s < PX_STUD_CARD - 0.5
                else:
                    worst_other = min(worst_other, s)
                    low_other += s < PX_STUD_MIN - 0.5
        wc = None if worst_card > 1e8 else round(worst_card, 1)
        wo = None if worst_other > 1e8 else round(worst_other, 1)
        allv = [v for v in (wc, wo) if v is not None]
        out[key] = {"minCard": wc, "minOther": wo, "trisUnderCardTarget": low_card, "trisUnderOtherTarget": low_other,
                    "meetsTarget": (wc is None or wc >= PX_STUD_CARD - 0.5) and (wo is None or wo >= PX_STUD_MIN - 0.5),
                    "pass": min(allv) >= PX_STUD_STOP if allv else True}
    return out


def check_weld(pieces):
    """Check 3: Roblox's vertex weld simulated (weld_normals); the share of hard (flat) face area whose welded corner
    normals bend more than 5 degrees off the face, overall and for the named flat faces (at most 10%)."""
    out = {}
    for key, P in pieces.items():
        wn = weld_normals(P)
        tot = bent = 0.0
        tags = {}
        for fi, f in enumerate(P.f):
            n = face_normal(P, f)
            area = n.length / 2
            if area < 0.004 or P.fgroup[fi] is not None or P.frank[fi] < 10:
                continue
            n.normalize()
            dev = max((math.degrees(n.angle(wn[i])) if wn[i].length > 1e-6 else 90.0) for i in f)
            tot += area
            b = dev > 5.0
            bent += area if b else 0.0
            if fi in P.flat_tags:
                t = tags.setdefault(P.flat_tags[fi], [0.0, 0.0])
                t[0] += area
                t[1] += area if b else 0.0
        share = bent / tot if tot else 0.0
        named = {k: round(v[1] / v[0], 4) if v[0] else 0.0 for k, v in tags.items()}
        out[key] = {"bentShare": round(share, 4), "named": named, "pass": share <= BENT_MAX and all(v <= BENT_MAX for v in named.values())}
    return out


def main_colours(pieces, sheets, inv):
    """Check 9: each piece's main colour is the largest painted area on it (its faces sampled in its sheet, binned in Lab),
    against every rarity colour of Rank >= 2 and, for the Knight, the paid Knight Helm and Knight Cape (and R2's hexes)."""
    rar = [(name, c) for name, (rank, c) in inv["rarities"].items() if rank >= 2]
    paid = dict(inv["paid"])
    paid.update({"R2 #D8D8D8": "#D8D8D8", "R2 #5E5E66": "#5E5E66"})
    out = {}
    for key, P in pieces.items():
        img = sheets[P.sheet]
        bins = {}
        for fi, (f, uvs) in enumerate(zip(P.f, P.uv)):
            if fi in P.hidden:
                continue
            for i in range(1, len(f) - 1):
                a, b, c = (Vector(P.v[j]) for j in (f[0], f[i], f[i + 1]))
                area = (b - a).cross(c - a).length / 2
                if area < 1e-6:
                    continue
                for w0, w1 in ((1 / 3, 1 / 3), (0.6, 0.2), (0.2, 0.6), (0.2, 0.2)):
                    u = uvs[0][0] * (1 - w0 - w1) + uvs[i][0] * w0 + uvs[i + 1][0] * w1
                    v = uvs[0][1] * (1 - w0 - w1) + uvs[i][1] * w0 + uvs[i + 1][1] * w1
                    px = img[min(int((1 - v) * SHEET_W), SHEET_W - 1), min(int(u * SHEET_W), SHEET_W - 1)]
                    L, A, B_ = srgb_lab(px)
                    k = (int(L // 12), int(A // 12), int(B_ // 12))
                    e = bins.setdefault(k, [0.0, np.zeros(3)])
                    e[0] += area / 4
                    e[1] += px * area / 4
        k = max(bins, key=lambda q: bins[q][0])
        tot = sum(v[0] for v in bins.values())
        col = bins[k][1] / bins[k][0]
        des = {name: round(de2000(col, hx(c)), 2) for name, c in rar}
        row = {"main": to_hex(col), "share": round(bins[k][0] / tot, 3), "rarityDE": des, "minRarityDE": min(des.values())}
        ok = row["minRarityDE"] >= RARITY_DE_MIN
        if P.cls == "Knight":
            row["paidDE"] = {kk: round(de2000(col, hx(c)), 2) for kk, c in paid.items()}
            ok = ok and min(row["paidDE"].values()) >= KNIGHT_PAID_DE_MIN
        row["pass"] = ok
        out[key] = row
    return out


def check_kit(pieces, halves, paint_stats):
    """Check 13: four named components with every role; relief, bevels and wraps as bar point 1; paint as bar points 2-3."""
    out = {}
    for key, P in pieces.items():
        names = {}
        for r in P.comps:
            names.setdefault(r["name"], r["role"])
        roles = set(names.values())
        row = {"components": [{"name": n, "role": r} for n, r in names.items()], "roles": sorted(roles), "problems": [], "written": []}
        if len(names) < 4 or roles != set(ROLES):
            row["problems"].append("components %d, roles %s" % (len(names), sorted(roles)))
        # relief: from each face of a non-shell component that faces away from the part, march in to the first solid of
        # another component (or the part itself): how far it stands proud of what it sits on
        h = np.array(halves[P.part])
        reliefs = {}
        steps = np.arange(0.002, 0.25, 0.003)
        for ci, r in enumerate(P.comps):
            if r["role"] == "SHELL":
                continue
            if r.get("relief") in ("free", "volume"):
                reliefs.setdefault(r["name"] + ("" if r["relief"] == "free" else " (volume)"), []).append(None)
                continue
            fids = [fi for fi in r["faces"] if fi not in P.hidden and poly_area(P.fpoly[fi]) >= 0.0015]
            if not fids:
                continue
            cen_c = np.mean([tuple(sum(P.fpoly[fi], Vector()) / len(P.fpoly[fi])) for fi in fids], axis=0)
            ax = int(np.argmax(np.abs(cen_c) / h))
            base = np.zeros(3)
            base[ax] = 1.0 if cen_c[ax] >= 0 else -1.0
            own = set(r["solids"])
            others = [P.solids[si] for si in range(len(P.solids)) if si not in own]
            for fi in fids:
                n = np.array(tuple(P.fn[fi]))
                poly = np.array([tuple(p) for p in P.fpoly[fi]])
                cen = poly.mean(axis=0)
                ax_ = int(np.argmax(np.abs(cen) / h))  # the face of the part box this face stands over
                o_ = np.zeros(3)
                o_[ax_] = 1.0 if cen[ax_] >= 0 else -1.0
                if n @ o_ < 0.7:
                    continue
                probes = [cen] + [cen + (q - cen) * 0.6 for q in poly[:: max(1, len(poly) // 4)]]
                hits = []
                for pr in probes:
                    pts = pr[None, :] - n[None, :] * steps[:, None]
                    inside = np.min(h[None, :] - np.abs(pts), axis=1) > 0
                    for planes, lo, hi, _c, gs in others:
                        sel = np.all((pts >= lo - 1e-3) & (pts <= hi + 1e-3), axis=1)
                        if sel.any():
                            dd = np.min(planes[:, 3][None, :] - gs - pts[sel] @ planes[:, :3].T, axis=1)
                            inside[np.flatnonzero(sel)[dd > 0]] = True
                    k = np.flatnonzero(inside)
                    if len(k) and k[0] > 0:  # a probe that starts inside another solid is under it, not on it
                        hits.append(float(steps[k[0]]))
                reliefs.setdefault(r["name"], []).append(float(np.median(hits)) if hits else None)
        rel = {}
        for nm, ds in reliefs.items():
            hits = [d for d in ds if d is not None]
            if nm.endswith(" (volume)"):
                rel[nm] = {"relief": None, "volume": True}
                row["written"].append("%s is a volume (a pouch, a lame skirt): its depth is not a relief" % nm[:-9])
                continue
            if not hits or len(hits) < 0.4 * len(ds):
                rel[nm] = {"relief": None, "free": True}
                row["written"].append("%s stands free (no surface under %d of %d faces)" % (nm, len(ds) - len(hits), len(ds)))
                continue
            med = float(np.median(hits))
            rel[nm] = {"relief": round(med, 4), "free": False}
            if not (RELIEF_MIN - 1e-3 <= med <= RELIEF_MAX + 1e-3):
                row["problems"].append("%s relief %.3f" % (nm, med))
        row["relief"] = rel
        # bevels
        bev = []
        for r in P.comps:
            for b, size in r.get("bevels", []):
                bev.append((r["name"], b, size))
                if size >= 0.08 and not (BEVEL_MIN - 1e-3 <= b <= BEVEL_MAX + 1e-3):
                    row["problems"].append("%s bevel %.3f on %.3f" % (r["name"], b, size))
        row["bevels"] = {"count": len(bev), "min": min((b for _n, b, _s in bev), default=None), "max": max((b for _n, b, _s in bev), default=None),
                         "onThick": sorted({round(b, 3) for _n, b, s in bev if s >= 0.08})}
        # wraps
        wraps = {}
        for r in P.comps:
            if not r.get("wrap"):
                continue
            arm, y = r["wrap"][0], r["wrap"][1]
            a_, b_ = (r["wrap"][2], r["wrap"][3]) if len(r["wrap"]) > 2 else (0.0, 0.0)
            gap, inner = wrap_gap(P, r, arm, y, a_, b_)
            wraps.setdefault(r["name"], []).append({"y": round(y, 3), "gap": round(gap, 4), "inner": round(inner, 4)})
            if gap > 0.02 + 1e-4 or inner > SLIVER_MAX + 0.002:
                row["problems"].append("%s wrap at y %.2f: gap %.3f, inner %.3f" % (r["name"], y, gap, inner))
        row["wraps"] = wraps
        ps = paint_stats.get(key, {})
        row["paint"] = ps
        for nm, v in ps.get("problems", []):
            row["problems"].append(nm)
        row["pass"] = not row["problems"]
        out[key] = row
    return out


def wrap_gap(P, r, arm, y, a=0.0, b=0.0):
    """How much of the limb's perimeter the band leaves bare at its mid plane (the longest gap, the inner-back cut of R2
    section 1 excluded), and how far it stands off the inner face."""
    s = side_of(arm)
    verts = [tuple(v) for v in P.v]
    shell = [fi for q in P.comps if q["role"] == "SHELL" for fi in q["faces"]]
    polys = [list(P.f[fi]) for fi in list(r["faces"]) + shell]
    tree = bvhtree.BVHTree.FromPolygons(verts, polys)
    n = 480
    covered = []
    for k in range(n):
        t = k / n * 3.0  # perimeter of the 0.75 x 0.75 section, from the front-outer corner round
        side = int(t // 0.75)
        u = (t % 0.75) - 0.375
        if side == 0:
            p = Vector((u, 0, -0.375))
            d = Vector((0, 0, -1))
        elif side == 1:
            p = Vector((0.375, 0, u))
            d = Vector((1, 0, 0))
        elif side == 2:
            p = Vector((-u, 0, 0.375))
            d = Vector((0, 0, 1))
        else:
            p = Vector((-0.375, 0, -u))
            d = Vector((-1, 0, 0))
        p.y = y + a * p.x + b * p.z
        excluded = (s * p.x > 0.185 - 1e-6) and p.z > 0.37
        hit = tree.ray_cast(p - d * 0.01, d, 0.15)[0] is not None or tree.ray_cast(p + d * 0.14, -d, 0.15)[0] is not None
        covered.append(True if excluded else hit)
    longest = run = 0
    for c in covered + covered:
        run = 0 if c else run + 1
        longest = max(longest, run)
    longest = min(longest, n)
    pts = np.array([tuple(P.v[i]) for fi in r["faces"] for i in P.f[fi]])
    inner = float(max(0.0, (s * pts[:, 0]).max() - 0.375)) if len(pts) else 0.0
    return longest * 3.0 / n, inner


def paint_stats_piece(P, cls, col, R, maps, occ):
    """Check 13's paint numbers for one piece from its painted texels: the luminance spread inside its main material,
    the edge-light over the face interior per material (steel's own bar), and the range of the painted light term."""
    m = R["pi"] == P._pi
    out = {"materials": {}, "problems": []}
    if not m.any():
        return out
    mats = np.array(P.fmat, dtype=object)[R["fi"][m]]
    L = lum(col[m])
    plain = maps["plain"][m]
    edge = maps["edge"][m] & plain
    inner = maps["inner"][m] & plain
    lf = maps["light"][m]
    counts = {k: int((mats == k).sum()) for k in set(mats)}
    main = max(counts, key=counts.get)
    for k, cnt in counts.items():
        sel = mats == k
        st = MATS[cls][k]["style"]
        e, i_ = L[sel & edge], L[sel & inner]
        row = {"texels": cnt, "style": st}
        if len(e) >= 20 and len(i_) >= 20 and st not in ("glass", "lit"):
            gain = float(e.mean() / max(i_.mean(), 1e-6) - 1)
            row["edgeLight"] = round(gain, 3)
            need = EDGE_LIGHT_STEEL if st == "steel" else EDGE_LIGHT_MIN
            row["edgeTarget"] = need
            if gain < EDGE_LIGHT_STOP:
                out["problems"].append(("%s edge-light %.3f under the stop %.2f" % (k, gain, EDGE_LIGHT_STOP), gain))
        out["materials"][k] = row
    sel = mats == main
    spread = float(np.percentile(L[sel], 90) - np.percentile(L[sel], 10))
    grad = float(lf.max() / max(lf.min(), 1e-6) - 1)
    out.update({"main": main, "spread": round(spread, 3), "gradient": round(grad, 3)})
    if spread < PAINT_SPREAD_STOP:
        out["problems"].append(("spread %.3f under the stop %.2f" % (spread, PAINT_SPREAD_STOP), spread))
    if grad > GRADIENT_STOP:
        out["problems"].append(("gradient %.3f over the stop %.2f" % (grad, GRADIENT_STOP), grad))
    out["targets"] = {"spread": spread >= PAINT_SPREAD_MIN, "gradient": grad <= GRADIENT_MAX,
                      "edgeLight": all(v.get("edgeLight", 1) >= v.get("edgeTarget", 0) for v in out["materials"].values())}
    return out


def card_read(stage, tmp):
    """Check 7: the 256 px card render as ids, gear pixels over rig and gear pixels, without and with the head piece."""
    inv = stage.inv

    def run():
        stage.settings(256, 256, samples=1, transparent=True)
        out = {}
        for cid in CLASS_ORDER:
            row = {}
            for head in (False, True):
                stage.dress(cid, clip=card_clip(inv, cid), head=head, prop=True)
                stage.card_camera()
                px = stage.render(os.path.join(tmp, "id_%s_%d.png" % (cid, head)))
                a = px[..., 3] > 0.5
                r, g = a & (px[..., 0] > 0.5) & (px[..., 1] < 0.5), a & (px[..., 1] > 0.5) & (px[..., 0] < 0.5)
                row["withHead" if head else "bare"] = round(float(g.sum() / max(1, (r.sum() + g.sum()))), 4)
            row["bareOfHead"] = round(row["bare"] / max(row["withHead"], 1e-9), 3)
            row["pass"] = row["bare"] >= BARE_SHARE_MIN and row["withHead"] >= HEAD_SHARE_MIN and row["bareOfHead"] >= BARE_OF_HEAD_MIN
            out[cid] = row
        return out
    return with_ids(stage, run)


def read_thirty(stage, tmp):
    """Check 14: at 30 studs, FOV 70, 1920 x 1080, the gear pixels outside the bare rig's silhouette over the bare rig's
    pixels, in three views; at least OUTLINE_30_MIN in two of them."""
    def run():
        stage.settings(1920, 1080, samples=1, transparent=True)
        out = {}
        for cid in CLASS_ORDER:
            row = {}
            for name, yaw in THIRTY_VIEWS.items():
                thirty_cam(stage, yaw)
                stage.dress(cid, clip=None, gear=False)
                bare = stage.render(os.path.join(tmp, "t_%s_%s_0.png" % (cid, name)))
                stage.dress(cid, clip=None)
                full = stage.render(os.path.join(tmp, "t_%s_%s_1.png" % (cid, name)))
                b = bare[..., 3] > 0.5
                g = (full[..., 3] > 0.5) & (full[..., 1] > 0.5) & (full[..., 0] < 0.5)
                row[name] = round(float((g & ~b).sum() / max(1, b.sum())), 4)
            row["viewsOver"] = sum(1 for k in THIRTY_VIEWS if row[k] >= OUTLINE_30_MIN)
            row["gain"] = round(float(np.mean([row[k] for k in THIRTY_VIEWS])), 4)
            row["pass"] = row["viewsOver"] >= 2
            out[cid] = row
        return out
    return with_ids(stage, run)


def rest_widths(pieces, rig_parts):
    out = {}
    for cid in CLASS_ORDER:
        xs = [-1.5, 1.5]
        for P in pieces.values():
            if P.cls == cid:
                c = rig_parts[P.part][1][0]
                xs += [p.x + c for p in P.v]
        out[cid] = round(max(xs) - min(xs), 3)
    return out


# ─── Check 16: clean geometry (R2 fix after gear-7) ──────────────────────────
#
# A storefront close-up showed a shield flap standing past its rim and the arm's corner standing out of the Tank dome.
# Check 16 fails the run, before anything is written, on that class of fault in any of the 23 pieces:
#   islands   a set of solids that touches neither the part nor the rest of the piece (floating geometry)
#   backs     a visible face whose back can be seen from outside (a single-sided plane: rays from it backwards escape)
#   thin      a visible solid thinner than CLEAN_MIN_THICK (a zero-thickness plate)
#   flipped   a face wound against its plane's outward normal, and a face corner whose welded normal faces away from it
#   outline   a face of a component past the outline it is designed to stay inside (comp envelope=: the shield's heater)
#   box       a vertex past the piece's R2 section 2 box by more than CLEAN_BOX_TOL (the silhouette envelope)
#   cover     a piece that caps a part's top (a shoulder piece, a hat that hides the hair) leaves that part's top edge or
#             corner standing out of it, except inside its designed openings (the swept-helm, cape and inner cuts)

CLEAN_TOUCH, CLEAN_MIN_THICK, CLEAN_OUTLINE_TOL, CLEAN_BOX_TOL, CLEAN_COVER_IN, CLEAN_OPENING_BAND = 0.01, 0.008, 0.02, 0.12, 0.004, 0.012
CLEAN_BACK_SHARE = 0.2  # a face is single-sided when this share of its backward rays escapes (one grazing ray is not a hole)


def _solid_samples(P):
    """Per solid, sample points of the faces it still shows: corners, edge midpoints, centroid."""
    out = {}
    for fi, poly in enumerate(P.fpoly):
        a = np.array([tuple(p) for p in poly])
        out.setdefault(P.fsolid[fi], []).append(np.vstack([a, (a + np.roll(a, -1, axis=0)) / 2, a.mean(axis=0)[None, :]]))
    return {k: np.vstack(v) for k, v in out.items()}


def _depth_in(planes, pts, grow=0.0):
    """Per point, how deep it lies inside a convex solid whose planes are moved out by grow (negative: outside)."""
    return np.min(planes[:, 3][None, :] + grow - pts @ planes[:, :3].T, axis=1)


def clean_islands(P, half):
    """Floating geometry: union the solids that touch (within their weld gaps and CLEAN_TOUCH) and the part box; every
    group left without the part is an island."""
    sp = _solid_samples(P)
    ids = sorted(sp)
    parent = {i: i for i in ids + [-1]}

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    half = np.array(half, dtype=float)
    for i in ids:
        if (np.min(half[None, :] + CLEAN_TOUCH + P.solids[i][4] - np.abs(sp[i]), axis=1) >= 0).any():
            parent[find(i)] = find(-1)
    bb = {i: (sp[i].min(axis=0), sp[i].max(axis=0)) for i in ids}
    for ai, a in enumerate(ids):
        for b in ids[ai + 1 :]:
            if find(a) == find(b):
                continue
            m = P.solids[a][4] + P.solids[b][4] + CLEAN_TOUCH
            if (bb[a][0] > bb[b][1] + m).any() or (bb[b][0] > bb[a][1] + m).any():
                continue
            if (_depth_in(P.solids[b][0], sp[a], m) >= 0).any() or (_depth_in(P.solids[a][0], sp[b], m) >= 0).any():
                parent[find(a)] = find(b)
    groups = {}
    for i in ids:
        groups.setdefault(find(i), []).append(i)
    loose = []
    for root, mem in groups.items():
        if root == find(-1):
            continue
        pts = np.vstack([sp[i] for i in mem])
        loose.append({"solids": len(mem), "components": sorted({P.comps[P.solids[i][3]]["name"] for i in mem}),
                      "size": round(float(np.linalg.norm(pts.max(axis=0) - pts.min(axis=0))), 3), "at": [round(float(v), 3) for v in pts.mean(axis=0)]})
    return loose


def _weld_lip(P, fi):
    """A weld lip: the strip of a face that overhangs a recessed neighbour by the weld gap (T64's rule), every corner
    within 1.5 gaps of one other plane of its own solid. It is seen edge-on only, so check 16 does not count its back."""
    planes, _lo, _hi, _ci, g = P.solids[P.fsolid[fi]]
    pts = np.array([tuple(p) for p in P.fpoly[fi]])
    d = planes[:, 3][None, :] - pts @ planes[:, :3].T
    own = np.abs(planes[:, :3] @ np.array(tuple(P.fn[fi])) - 1.0) < 1e-6
    return bool(((d.max(axis=0) <= 1.5 * g + 1e-4) & ~own).any())


def clean_backs(P, half, hidden):
    """Single-sided planes: from up to five points inside each visible face, five rays go backwards (along -n and 30
    degrees off it); on a closed solid they meet the solid's far side, the part or a neighbour. When CLEAN_BACK_SHARE of
    them escape, the face's back can be seen from outside."""
    from mathutils.bvhtree import BVHTree
    verts = [tuple(v) for v in P.v]
    polys = [list(f) for f in P.f]
    base = len(verts)
    verts += [(sx * half[0], sy * half[1], sz * half[2]) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    polys += [[base + i for i in q] for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3))]
    tree = BVHTree.FromPolygons(verts, polys, all_triangles=False, epsilon=0.0)
    out = []
    for fi in range(len(P.f)):
        if fi in hidden or _weld_lip(P, fi):
            continue
        poly = P.fpoly[fi]
        cen = sum(poly, Vector()) / len(poly)
        n = P.fn[fi]
        samples = [cen] + [cen + (p - cen) * 0.6 for p in poly[:4]]
        e1, e2 = _basis(n)
        dirs = [-n] + [(-n * math.cos(math.radians(30)) + e * math.sin(math.radians(30))).normalized() for e in (e1, -e1, e2, -e2)]

        def opens(s, d):
            """The ray escapes, and so do four rays 3 degrees round it: an opening, not a slit along a plane."""
            if tree.ray_cast(s - n * 2e-4, d, 50.0)[0] is not None:
                return False
            a, b = _basis(d)
            for e in (a, -a, b, -b):
                if tree.ray_cast(s - n * 2e-4, (d + e * math.tan(math.radians(3))).normalized(), 50.0)[0] is not None:
                    return False
            return True
        escaped = sum(1 for s in samples for d in dirs if opens(s, d))
        total = len(samples) * len(dirs)
        if escaped >= CLEAN_BACK_SHARE * total:
            out.append({"face": fi, "component": P.comps[P.fcomp[fi]]["name"], "area": round(poly_area(poly), 4), "rays": "%d/%d" % (escaped, total),
                        "at": [round(float(v), 3) for v in cen]})
    return out


def clean_thin(P, hidden):
    """Zero-thickness plates: a visible solid's smallest width across any of its planes."""
    out = []
    shown = {}
    for fi in range(len(P.f)):
        if fi not in hidden:
            shown[P.fsolid[fi]] = shown.get(P.fsolid[fi], 0) + 1
    for si in shown:
        pts = P.solid_pts[si]
        nrm = P.solids[si][0][:, :3]
        proj = pts @ nrm.T
        w = float((proj.max(axis=0) - proj.min(axis=0)).min())
        if w < CLEAN_MIN_THICK:
            out.append({"solid": si, "component": P.comps[P.solids[si][3]]["name"], "width": round(w, 4)})
    return out


def clean_normals(P):
    """Flipped faces (winding against the plane's outward normal), degenerate faces, and face corners whose welded
    normal (as Roblox shades the mesh) points away from the face."""
    flipped, degenerate, shading = [], [], []
    wn = weld_normals(P)
    for fi, f in enumerate(P.f):
        n = face_normal(P, f)
        if n.length < 1e-10:
            degenerate.append(fi)
            continue
        if n.normalized().dot(P.fn[fi]) < 0.5:
            flipped.append(fi)
        if min(wn[v].dot(P.fn[fi]) for v in f) < 0.0:
            shading.append(fi)
    return flipped, degenerate, shading


def clean_outline(P):
    """Every component that declares an envelope (envelope=fn(points) -> excess) keeps its faces inside it."""
    out = {}
    for row in P.comps:
        fn_ = row.get("envelope")
        if not fn_ or not row["faces"]:
            continue
        pts = np.array([tuple(p) for fi in row["faces"] for p in P.fpoly[fi]])
        ex = float(np.max(fn_(pts)))
        prev = out.get(row["name"], -1e9)
        out[row["name"]] = round(max(prev, ex), 4)
    return out


def clean_box(P):
    """How far the piece stands past its R2 section 2 box (size P.box about centre P.centre_t, from the seat)."""
    S = np.array([tuple(p) for p in seat_verts(P)])
    ex = np.abs(S - np.array(P.centre_t)) - np.array(P.box) / 2
    return round(float(ex.max()), 4), [round(float(v), 4) for v in ex.max(axis=0)]


def clean_cover(P, half):
    """For a piece that caps its part's top (a shoulder piece; a hat that hides the hair): sample the part's four top
    edges every 0.02. Outside the designed openings every sample must lie CLEAN_COVER_IN inside one of the piece's solids
    (a solid dome) or be closed in by it (a shell hat: rays from it up, out and every way between all meet the piece);
    otherwise the part's edge stands out of the piece."""
    if P.slot not in ("ShoulderL", "ShoulderR") and not P.hair:
        return None
    openings = []
    if P.slot in ("ShoulderL", "ShoulderR"):
        sx = -1.0 if P.slot == "ShoulderL" else 1.0
        openings = [(Vector((sx * n[0], n[1], n[2])).normalized(), d) for n, d in shoulder_cuts()]
    hx_, hy_, hz_ = half
    pts = []
    for t in np.arange(-1.0, 1.0 + 1e-9, 0.02 / hx_):
        for zs in (-1, 1):
            pts.append((float(np.clip(t, -1, 1)) * hx_, hy_, zs * hz_))
    for t in np.arange(-1.0, 1.0 + 1e-9, 0.02 / hz_):
        for xs in (-1, 1):
            pts.append((xs * hx_, hy_, float(np.clip(t, -1, 1)) * hz_))
    pts = np.array(pts)
    keep = np.ones(len(pts), dtype=bool)
    for n, d in openings:
        keep &= pts @ np.array(tuple(n)) < d - CLEAN_OPENING_BAND
    S = pts[keep]
    best = np.full(len(S), -1e9)
    for planes, lo, hi, _c, _g in P.solids:
        best = np.maximum(best, _depth_in(planes, S, 0.0))
    from mathutils.bvhtree import BVHTree
    tree = BVHTree.FromPolygons([tuple(v) for v in P.v], [list(f) for f in P.f], all_triangles=False, epsilon=0.0)
    closed = np.zeros(len(S), dtype=bool)
    for i, q in enumerate(S):
        if best[i] >= CLEAN_COVER_IN:
            continue
        outs = [Vector((0.0, 1.0, 0.0))]
        if abs(abs(q[0]) - hx_) < 1e-6:
            outs.append(Vector((math.copysign(1.0, q[0]), 0.0, 0.0)))
        if abs(abs(q[2]) - hz_) < 1e-6:
            outs.append(Vector((0.0, 0.0, math.copysign(1.0, q[2]))))
        dirs = []
        for o in outs[1:]:
            dirs += [(outs[0] * math.cos(math.radians(a)) + o * math.sin(math.radians(a))).normalized() for a in (0, 30, 60, 90)]
        if len(outs) == 3:
            dirs.append((outs[0] + outs[1] + outs[2]).normalized())
        origin = Vector(tuple(q))
        closed[i] = all(tree.ray_cast(origin + d * 1e-4, d, 50.0)[0] is not None for d in dirs)
    bad = S[(best < CLEAN_COVER_IN) & ~closed]
    return {"samples": int(len(S)), "exempt": int((~keep).sum()), "uncovered": int(len(bad)), "worst": round(float(-best.min()), 4) if len(S) else 0.0,
            "at": [[round(float(v), 3) for v in q] for q in bad[:: max(1, len(bad) // 8)]]}


def check_clean(pieces):
    """Check 16 over every piece (see the block above). Returns {pieces: {key: row}, pass}."""
    rows = {}
    for key, P in pieces.items():
        half = HALVES[P.part]
        hidden = hidden_faces(P, half)
        loose = clean_islands(P, half)
        backs = clean_backs(P, half, hidden)
        thin = clean_thin(P, hidden)
        flipped, degenerate, shading = clean_normals(P)
        outline = clean_outline(P)
        box, box_axes = clean_box(P)
        cover = clean_cover(P, half)
        faults = []
        if loose:
            faults.append("%d floating island(s): %s" % (len(loose), "; ".join("%s %.2f at %s" % ("/".join(l["components"]), l["size"], l["at"]) for l in loose)))
        if backs:
            faults.append("%d single-sided face(s): %s" % (len(backs), "; ".join("%s %s" % (b["component"], b["at"]) for b in backs[:6])))
        if thin:
            faults.append("%d zero-thickness solid(s): %s" % (len(thin), "; ".join("%s %.4f" % (t["component"], t["width"]) for t in thin[:6])))
        if flipped or degenerate or shading:
            faults.append("normals: %d flipped, %d degenerate, %d inverted corner shading" % (len(flipped), len(degenerate), len(shading)))
        for nm, ex in outline.items():
            if ex > CLEAN_OUTLINE_TOL:
                faults.append("%s stands %.3f past its outline" % (nm, ex))
        if box > CLEAN_BOX_TOL:
            faults.append("%.3f past its R2 box (x, y, z %s)" % (box, box_axes))
        if cover and cover["uncovered"]:
            faults.append("the %s's top edge stands out of the shell at %d of %d samples (worst %.3f)" % (P.part, cover["uncovered"], cover["samples"], cover["worst"]))
        rows[key] = {"islands": loose, "singleSided": backs, "thin": thin, "flipped": len(flipped), "degenerate": len(degenerate), "invertedShading": len(shading),
                     "outline": outline, "boxExcess": box, "boxExcessXYZ": box_axes, "cover": cover, "faults": faults, "pass": not faults}
    return {"pieces": rows, "pass": all(r["pass"] for r in rows.values()),
            "constants": {"touch": CLEAN_TOUCH, "minThick": CLEAN_MIN_THICK, "outlineTol": CLEAN_OUTLINE_TOL, "boxTol": CLEAN_BOX_TOL,
                          "coverIn": CLEAN_COVER_IN, "openingBand": CLEAN_OPENING_BAND}}


# ─── Check 15 and the run ────────────────────────────────────────────────────


def animation_data_card(inv):
    """AnimationDataCard.luau as generated (clips_to_luau.mjs --module AnimationDataCard, then StyLua): its clips, and its
    Version against card-clips.json's sha256 (so the module is this file's)."""
    if not os.path.exists(ANIMDATA_CARD):
        return {"error": "art/anim/AnimationDataCard.luau is missing", "pass": False}
    src = open(ANIMDATA_CARD, encoding="utf-8").read()
    names = sorted(re.findall(r"^\t\t([A-Za-z_][A-Za-z0-9_]*) = \{", src[src.index("Clips = {") :], re.M)) if "Clips = {" in src else []
    ver = re.search(r'Version = "([0-9a-f]{12})"', src)
    want = hashlib.sha256(open(CARD_CLIPS_JSON, "rb").read()).hexdigest()[:12]
    row = {"clips": names, "strict": src.startswith("--!strict\n"), "version": ver.group(1) if ver else None, "cardClipsSha256": want,
           "clashWithAnimationData": sorted(set(names) & set(inv["clips"]))}
    row["pass"] = (row["strict"] and row["version"] == want and names == sorted(set(inv["card_clips"].values()))
                   and not row["clashWithAnimationData"])
    return row


def card_clip_check(poser, inv):
    """Check 15. The recipe: the rebake of Class_Knight from author_clips' table equals the stored clip frame by frame (so
    the recipe is the author's), and the recipe bake of Class_Knight_Card differs from it only in the left arm, through the
    five la keys of R2. The file: card-clips.json and AnimationDataCard hold exactly the CardClips clips, and the clip the
    game plays (card-clips.json, as the Poser keys it) equals the recipe bake on frame 0 and stays within the export's
    thinning everywhere else."""
    n = poser.length("Class_Knight")
    rebake = other = left = 0.0
    file_max, file0, file_at = 0.0, None, 0
    for f in range(n + 1):
        a = poser.pose("Class_Knight", f)
        b = poser.pose("Class_Knight__rebake", f)
        c = poser.pose("Class_Knight_Card__bake", f)
        k = poser.pose("Class_Knight_Card", f)
        rebake = max(rebake, max(float(np.abs(a[p] - b[p]).max()) for p in a))
        for p in a:
            d = float(np.abs(b[p] - c[p]).max())
            if p == "Left Arm":
                left = max(left, d)
            else:
                other = max(other, d)
        fd = max(float(np.abs(c[p] - k[p]).max()) for p in c)
        if f == 0:
            file0 = fd
        if fd > file_max:
            file_max, file_at = fd, f
    row = {"clip": "Class_Knight_Card", "frames": n, "changedKeys": poser.card_changed, "rebakeVsStored": round(rebake, 6),
           "otherPartsDiff": round(other, 6), "leftArmDiff": round(left, 4), "cardClips": inv["card_clips"], "cardClipsSource": inv["card_clips_source"]}
    data = inv["card_file"]
    names = sorted(data["clips"])
    row["cardClipsJson"] = {"clips": names, "exactly": names == sorted(set(inv["card_clips"].values())), "sha1": sha1_file(CARD_CLIPS_JSON)}
    row["fileVsBake"] = {"frame0": round(file0, 6), "max": round(file_max, 4), "maxAtFrame": file_at, "frame0Tol": CARD_FRAME0_TOL,
                         "tol": CARD_FILE_TOL, "fileFrames": poser.length("Class_Knight_Card")}
    row["animationDataCard"] = animation_data_card(inv)
    ok = rebake < 1e-4 and other < 1e-4 and left > 1e-3 and len(poser.card_changed) == len(CARD_LA)
    ok = ok and row["cardClipsJson"]["exactly"] and row["animationDataCard"]["pass"] and row["fileVsBake"]["fileFrames"] == n
    ok = ok and file0 <= CARD_FRAME0_TOL and file_max <= CARD_FILE_TOL
    row["pass"] = ok
    return row
