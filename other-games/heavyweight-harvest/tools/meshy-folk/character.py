"""character.py: a baked Meshy character (bake_character.py's .npz) -> a voxel R15 rig in frame A or B.

    python -P character.py <specs.json> <name> <frame A|B> <out dir>

How a Meshy character becomes a voxel rig (the board's build plan, step by step):
1. Label every fine voxel of the T-pose by bone region with planes through the spec's landmarks: the hat above
   hat_lo, the head above the neck, the arms beyond shoulder_x inside the arm band (split at elbow_x and wrist_x),
   the torso between hip and neck (split at the waist), the legs below the hip (split at the knee and the ankle),
   and any prop box the spec names.
2. Each R15 part is today's box (frame A) or the chibi box (frame B), filled solid on the 0.25-stud grid. Each of
   its voxels maps into its source region along that part's own bone frame (along the bone, across it, through it;
   a T-pose arm turns down 90 degrees about Z, so its top side becomes its outer side) and takes the colour of the
   nearest source surface voxel. Outside the box, a voxel is kept only where the source region is (hair buns,
   braids, collars, skirt flares).
3. Colours snap to the character's palette (OKLab). Hands and feet are cleaned to solid blocks of their main colour,
   the hat is rebuilt by a hand rule from the spec (Meshy's brims are thinner than a voxel), props ride on a hand
   upright, the face is painted on the head's flat front, and (frame A) the head's lowest rows step in from the
   shoulders (jaw_rule, report 203).
4. Write the model (t-interactive-voxel/1) and a .rig.json with each part's pivot, parent and joint. The boxes are
   merged first and the layers written from them, so both describe the shape that is built; the palette written is
   the spec's palette_out where it names a colour (the face's luminance caps), else the snapped palette.
"""
import json
import math
import os
import sys

import numpy as np
from scipy import ndimage

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frames import FRAMES  # noqa: E402

import runpy  # noqa: E402

# voxelize_mesh.py's greedy box merge (the same merge voxlib.mjs makes), usable outside Blender
VM = runpy.run_path(os.environ.get("VOXELIZE_MESH") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "tools", "voxelize_mesh.py"), run_name="voxelize_mesh_helpers")

EMPTY = "."
REGIONS = ["Hat", "Head", "UpperTorso", "LowerTorso",
           "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand",
           "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
           "RightProp", "LeftProp", "BackProp"]
RID = {r: i + 1 for i, r in enumerate(REGIONS)}
VS = 0.25


# ----------------------------------------------------------------------------------------------- colour

def hex_rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], dtype=np.float64)


def srgb_to_oklab(rgb):
    c = np.asarray(rgb, dtype=np.float64) / 255.0
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    r, g, b = lin[..., 0], lin[..., 1], lin[..., 2]
    l = np.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    m = np.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    s = np.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return np.stack([0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
                     1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
                     0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s], axis=-1)


def snap_palette(rgbs, palette, aliases=None):
    """Nearest key in OKLab. aliases: {key: [hex, ...]} more source colours that mean that key (a texture's own
    shade of a colour the game keeps exact, like a grower's shirt)."""
    keys = list(palette.keys())
    hexes = [palette[k] for k in keys]
    for k, extra in (aliases or {}).items():
        if k in palette:
            for h in extra:
                keys.append(k)
                hexes.append(h)
    lab = srgb_to_oklab(np.array([hex_rgb(h) for h in hexes]))
    q = srgb_to_oklab(rgbs)
    d = np.linalg.norm(q[:, None, :] - lab[None, :, :], axis=2)
    return [keys[i] for i in np.argmin(d, axis=1)]


# ----------------------------------------------------------------------------------------------- source

class Source:
    def __init__(self, npz, spec):
        d = np.load(npz)
        self.occ = d["occ"]
        self.col = d["col"].astype(np.float64)
        self.surf = d["surf"]
        self.vs = float(d["vs"])
        self.lo = np.array(d["lo"], dtype=np.float64)
        self.n = np.array(self.occ.shape)
        self.spec = spec
        self.lm = spec["landmarks"]
        self.label = self._label()
        self._near = {}

    def centre(self, i, axis):
        return self.lo[axis] + (i + 0.5) * self.vs

    def _label(self):
        lm = self.lm
        n0, n1, n2 = self.occ.shape
        X = self.lo[0] + (np.arange(n0) + 0.5) * self.vs
        Y = self.lo[1] + (np.arange(n1) + 0.5) * self.vs
        Z = self.lo[2] + (np.arange(n2) + 0.5) * self.vs
        x, y, z = np.meshgrid(X, Y, Z, indexing="ij")
        ax = np.abs(x)
        lab = np.zeros(self.occ.shape, np.int16)
        hat = y >= lm["hat_lo"]
        head = (y >= lm["neck"]) & ~hat
        armband = (y >= lm["arm_lo"]) & (y < lm["neck"]) & (ax > lm["shoulder_x"])
        upper_arm = armband & (ax <= lm["elbow_x"])
        lower_arm = armband & (ax > lm["elbow_x"]) & (ax <= lm["wrist_x"])
        hand = armband & (ax > lm["wrist_x"])
        torso_u = (y >= lm["waist"]) & (y < lm["neck"]) & ~armband
        torso_l = (y >= lm["hip"]) & (y < lm["waist"]) & ~armband
        legs = y < lm["hip"]
        upper_leg = legs & (y >= lm["knee"])
        lower_leg = legs & (y < lm["knee"]) & (y >= lm["ankle"])
        foot = legs & (y < lm["ankle"])
        right = x > 0
        for name, m in (("Hat", hat), ("Head", head), ("UpperTorso", torso_u), ("LowerTorso", torso_l)):
            lab[m] = RID[name]
        for side, s in (("Right", right), ("Left", ~right)):
            for part, m in (("UpperArm", upper_arm), ("LowerArm", lower_arm), ("Hand", hand),
                            ("UpperLeg", upper_leg), ("LowerLeg", lower_leg), ("Foot", foot)):
                lab[m & s] = RID[side + part]
        for prop in self.spec.get("props", []):
            if "box" not in prop:
                continue
            x0, x1, y0, y1, z0, z1 = prop["box"]
            m = (x >= x0) & (x <= x1) & (y >= y0) & (y <= y1) & (z >= z0) & (z <= z1)
            lab[m] = RID[prop["region"]]
        lab[~self.occ] = 0
        return lab

    def nearest_surface(self, region):
        if region not in self._near:
            mask = self.surf & (self.label == RID[region])
            if not mask.any():
                mask = self.occ & (self.label == RID[region])
            if not mask.any():
                self._near[region] = None
            else:
                _, ind = ndimage.distance_transform_edt(~mask, return_indices=True)
                self._near[region] = ind
        return self._near[region]

    def sample(self, q, region):
        """q: (N, 3) points. Returns (inside: bool, rgb: (N, 3) of the region's nearest surface voxel)."""
        idx = np.floor((q - self.lo) / self.vs).astype(np.int64)
        ok = np.all((idx >= 0) & (idx < self.n), axis=-1)
        idc = np.clip(idx, 0, self.n - 1)
        lab = self.label[idc[..., 0], idc[..., 1], idc[..., 2]]
        inside = ok & (lab == RID[region])
        rgb = np.zeros(q.shape[:-1] + (3,))
        ind = self.nearest_surface(region)
        if ind is not None:
            ni = ind[:, idc[..., 0], idc[..., 1], idc[..., 2]]
            rgb = self.col[ni[0], ni[1], ni[2]]
        return inside, rgb

    def robust(self, region, axis, q=(4, 96)):
        m = self.label == RID[region]
        if not m.any():
            return None
        idx = np.nonzero(m)[axis]
        a, b = np.percentile(idx, q)
        return self.centre(a, axis) - self.vs / 2, self.centre(b, axis) + self.vs / 2

    def extent(self, region, axis):
        m = self.label == RID[region]
        if not m.any():
            return None
        ids = np.nonzero(m.any(axis=tuple(a for a in range(3) if a != axis)))[0]
        return self.centre(ids[0], axis) - self.vs / 2, self.centre(ids[-1], axis) + self.vs / 2


# ----------------------------------------------------------------------------------------------- mapping

def part_maps(src, frame):
    """Per target part: a function mapping target points (N, 3) to source points."""
    lm = src.lm
    P = frame["parts"]
    maps = {}

    def zr(region, default=None):
        e = src.robust(region, 2)
        return e if e else default

    def box_map(tpart, sx0, sx1, sy0, sy1, sz0, sz1):
        (tx0, ty0, tz0), (tx1, ty1, tz1) = P[tpart]["lo"], P[tpart]["hi"]

        def f(p):
            u = (p[:, 0] - tx0) / (tx1 - tx0)
            v = (p[:, 1] - ty0) / (ty1 - ty0)
            w = (p[:, 2] - tz0) / (tz1 - tz0)
            return np.stack([sx0 + u * (sx1 - sx0), sy0 + v * (sy1 - sy0), sz0 + w * (sz1 - sz0)], axis=1)
        return f

    hx = lm.get("head_hw") or max(abs(v) for v in src.extent("Head", 0))
    hz0, hz1 = lm.get("head_z") or zr("Head")
    maps["Head"] = box_map("Head", -hx, hx, lm["neck"], lm["hat_lo"], hz0, hz1)
    maps["Hat"] = maps["Head"]
    tz0, tz1 = lm.get("torso_z") or zr("UpperTorso")
    sw = lm["shoulder_x"]
    maps["UpperTorso"] = box_map("UpperTorso", -sw, sw, lm["waist"], lm["neck"], tz0, tz1)
    maps["BackProp"] = maps["UpperTorso"]
    lz0, lz1 = lm.get("lower_z") or zr("LowerTorso", (tz0, tz1))
    lw = lm.get("lower_hw", sw)
    maps["LowerTorso"] = box_map("LowerTorso", -lw, lw, lm["hip"], lm["waist"], lz0, lz1)
    ay, ar = (lm["arm_lo"] + lm["arm_hi"]) / 2, (lm["arm_hi"] - lm["arm_lo"]) / 2
    for side, sx in (("Right", 1), ("Left", -1)):
        az = lm.get("arm_z") or zr(side + "UpperArm") or (tz0, tz1)
        azc, azh = (az[0] + az[1]) / 2, (az[1] - az[0]) / 2
        tip = lm.get("tip_x") or max(abs(v) for v in src.extent(side + "Hand", 0))
        segs = {"UpperArm": (lm["shoulder_x"], lm["elbow_x"]), "LowerArm": (lm["elbow_x"], lm["wrist_x"]),
                "Hand": (lm["wrist_x"], tip)}
        for part, (a0, a1) in segs.items():
            (tx0, ty0, tzl), (tx1, ty1, tzh) = P[side + part]["lo"], P[side + part]["hi"]
            xc, half = (tx0 + tx1) / 2, (tx1 - tx0) / 2

            def f(p, a0=a0, a1=a1, ty0=ty0, ty1=ty1, xc=xc, half=half, tzl=tzl, tzh=tzh, sx=sx, azc=azc, azh=azh):
                u = (ty1 - p[:, 1]) / (ty1 - ty0)          # 0 at the joint, 1 at the far end
                v = (p[:, 0] - xc) * sx / half              # +1 outward
                w = (p[:, 2] - (tzl + tzh) / 2) / ((tzh - tzl) / 2)
                return np.stack([sx * (a0 + u * (a1 - a0)), ay + v * ar, azc + w * azh], axis=1)
            maps[side + part] = f
        lx = lm["leg_x"]
        lr = lm.get("leg_hw", 0.06)
        for part, (y0, y1) in {"UpperLeg": (lm["hip"], lm["knee"]), "LowerLeg": (lm["knee"], lm["ankle"]),
                               "Foot": (lm["ankle"], 0.0)}.items():
            (tx0, ty0, tzl), (tx1, ty1, tzh) = P[side + part]["lo"], P[side + part]["hi"]
            xc, half = (tx0 + tx1) / 2, (tx1 - tx0) / 2
            zz = lm.get("leg_z") or zr(side + part) or (tz0, tz1)
            zzc, zzh = (zz[0] + zz[1]) / 2, (zz[1] - zz[0]) / 2

            def g(p, y0=y0, y1=y1, ty0=ty0, ty1=ty1, xc=xc, half=half, tzl=tzl, tzh=tzh, sx=sx, zzc=zzc, zzh=zzh):
                u = (ty1 - p[:, 1]) / (ty1 - ty0)
                v = (p[:, 0] - xc) * sx / half
                w = (p[:, 2] - (tzl + tzh) / 2) / ((tzh - tzl) / 2)
                return np.stack([sx * (lx + v * lr), y0 + u * (y1 - y0), zzc + w * zzh], axis=1)
            maps[side + part] = g
    return maps


# ----------------------------------------------------------------------------------------------- build

def gidx(p):
    return tuple(int(v) for v in np.floor(np.asarray(p) / VS + 1e-6))


def gcen(k):
    return (np.array(k) + 0.5) * VS


def walk(lo, hi):
    lo = np.floor(np.asarray(lo) / VS + 1e-6).astype(int)
    hi = np.ceil(np.asarray(hi) / VS - 1e-6).astype(int)
    g = np.stack(np.meshgrid(*[np.arange(a, b) for a, b in zip(lo, hi)], indexing="ij"), axis=-1).reshape(-1, 3)
    return g


def inside_box(g, lo, hi):
    c = (g + 0.5) * VS
    return np.all((c > np.asarray(lo)) & (c < np.asarray(hi)), axis=1)


def build(src, frame, spec):
    maps = part_maps(src, frame)
    P = frame["parts"]
    pal = spec["palette"]
    snap_pal = {k: v for k, v in pal.items() if k not in spec.get("paint_only", [])}
    jit = np.array([[0, 0, 0], [1, 1, 1], [-1, -1, -1], [1, -1, 1], [-1, 1, -1], [1, 1, -1], [-1, -1, 1], [1, -1, -1],
                    [-1, 1, 1]], dtype=np.float64) * (VS * 0.3)
    over_by = {"Head": 0.75, "UpperTorso": 0.5, "LowerTorso": 0.5, "UpperArm": 0.0, "LowerArm": 0.0, "Hand": 0.0,
               "UpperLeg": 0.5, "LowerLeg": 0.25, "Foot": 0.0}
    over_by.update(spec.get("overflow", {}))
    out = {}
    for name in P:
        kind = name.replace("Right", "").replace("Left", "")
        over = over_by.get(kind, 0.25)
        lo, hi = np.array(P[name]["lo"]), np.array(P[name]["hi"])
        g = walk(lo - over, hi + over)
        if kind == "Head":  # no overflow below the chin (the torso's) or in front of the face (it is painted)
            g = g[((g[:, 1] + 0.5) * VS > lo[1]) & ((g[:, 2] + 0.5) * VS > lo[2])]
        cen = (g + 0.5) * VS
        votes = np.zeros(len(cen))
        rgb = None
        mirror = spec.get("mirror", {}).get(name)
        for jv in jit:
            if mirror:
                q = maps[mirror](cen * np.array([-1.0, 1.0, 1.0]) + jv * np.array([-1.0, 1.0, 1.0]))
                ins, c = src.sample(q, mirror)
            else:
                ins, c = src.sample(maps[name](cen + jv), name)
            votes += ins
            if rgb is None:
                rgb = c
        solid = inside_box(g, lo, hi) & (name not in spec.get("hollow", []))
        # an overflow voxel (a collar, a skirt's flare) never takes a cell inside another part's box
        others = np.zeros(len(g), bool)
        for other, op in P.items():
            if other != name:
                others |= inside_box(g, op["lo"], op["hi"])
        filled = solid | ((votes >= len(jit) * spec.get("fill_share", 0.5)) & ~others)
        if not filled.any():
            continue
        allowed = spec.get("region_keys", {}).get(kind) or spec.get("region_keys", {}).get(name)
        pal_here = {k: v for k, v in snap_pal.items() if not allowed or k in allowed} or snap_pal
        keys = snap_palette(rgb[filled], pal_here, spec.get("aliases"))
        out[name] = {tuple(int(v) for v in k): kk for k, kk in zip(g[filled], keys)}
    return out


def keep_main_island(vox):
    left = set(vox)
    keep = {}
    while left:
        start = left.pop()
        comp, stack = [start], [start]
        while stack:
            x, y, z = stack.pop()
            for d in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)):
                nb = (x + d[0], y + d[1], z + d[2])
                if nb in left:
                    left.remove(nb)
                    comp.append(nb)
                    stack.append(nb)
        if len(comp) >= 3:
            for c in comp:
                keep[c] = vox[c]
    return keep


def clean_blocks(parts, frame, spec):
    """Hands and feet: solid blocks of their main colour; a foot's bottom layer takes the sole key."""
    P = frame["parts"]
    for name in list(parts):
        kind = name.replace("Right", "").replace("Left", "")
        if kind not in ("Hand", "Foot") or name in spec.get("keep_raw", []):
            continue
        vox = parts[name]
        main = max(set(vox.values()), key=list(vox.values()).count)
        if kind == "Hand" and spec.get("hand_key"):
            main = spec["hand_key"]
        if kind == "Foot" and spec.get("boot_key"):
            main = spec["boot_key"]
        lo, hi = np.array(P[name]["lo"]), np.array(P[name]["hi"])
        g = walk(lo, hi)
        new = {tuple(int(v) for v in k): main for k in g}
        if kind == "Foot" and spec.get("sole_key"):
            ymin = min(k[1] for k in new)
            for k in new:
                if k[1] == ymin:
                    new[k] = spec["sole_key"]
        if kind == "Hand" and spec.get("hand_rows"):  # e.g. a cuff: the hand's top row in the sleeve colour
            ymax = max(k[1] for k in new)
            for k in new:
                if k[1] == ymax and spec["hand_rows"].get("top"):
                    new[k] = spec["hand_rows"]["top"]
        parts[name] = new


def hat_rule(spec, frame):
    """A hat rebuilt on the grid from the spec (Meshy's brims are thinner than a voxel). Cells in the global grid,
    above (and around) the head box, never inside it."""
    h = spec.get("hat")
    if not h:
        return {}
    hp = frame["parts"]["Head"]
    (x0, y0, z0), (x1, y1, z1) = hp["lo"], hp["hi"]
    gx0, gx1 = int(round(x0 / VS)), int(round(x1 / VS))
    gz0, gz1 = int(round(z0 / VS)), int(round(z1 / VS))
    gtop = int(round(y1 / VS))
    k = h["keys"]
    cells = {}
    t = h["type"]

    def ring(y, grow, key, round_corners=True):
        for gx in range(gx0 - grow, gx1 + grow):
            for gz in range(gz0 - grow, gz1 + grow):
                edge_x = gx < gx0 or gx >= gx1
                edge_z = gz < gz0 or gz >= gz1
                corner = (gx in (gx0 - grow, gx1 + grow - 1)) and (gz in (gz0 - grow, gz1 + grow - 1))
                if round_corners and corner and grow > 0:
                    continue
                if edge_x or edge_z or y >= gtop:
                    cells[(gx, y, gz)] = key

    def slab(y, inset, key):
        for gx in range(gx0 + inset, gx1 - inset):
            for gz in range(gz0 + inset, gz1 - inset):
                cells[(gx, y, gz)] = key

    if t in ("boater", "straw", "sun"):
        brim = h.get("brim", 2 if t != "sun" else 3)
        crown = h.get("crown", 3)
        inset = h.get("inset", 0)
        ring(gtop, brim, k["brim"])                        # the brim: one layer, flat
        for i in range(crown):
            key = k.get("band", k["crown"]) if i < h.get("band_rows", 1) else k["crown"]
            slab(gtop + 1 + i, inset, key)
        if t == "straw":  # a dented top
            slab(gtop + crown, inset + 1, k["crown"])
            for gx in range(gx0 + inset + 2, gx1 - inset - 2):
                cells.pop((gx, gtop + crown, (gz0 + gz1) // 2), None)
        if h.get("ragged"):  # the scarecrow's hat: a frayed brim and straw tufts hanging at the sides
            for c in [c for c in cells if c[1] == gtop]:
                outer = c[0] in (gx0 - brim, gx1 + brim - 1) or c[2] in (gz0 - brim, gz1 + brim - 1)
                if outer and (c[0] + c[2]) % 2 == 0:
                    cells.pop(c)
            for gx in (gx0 - 1, gx1):
                for gz in range(gz0 + 1, gz1 - 1, 2):
                    cells[(gx, gtop - 1, gz)] = k["brim"]
    elif t == "beanie":
        down = h.get("down", 2)  # layers it covers down the head's sides
        for i in range(down):
            ring(gtop - down + i, 1, k["band"] if i < h.get("band_rows", 1) else k["crown"], round_corners=False)
        slab(gtop, -1, k["crown"])
        slab(gtop + 1, 0, k["crown"])
        if k.get("pom"):
            cx, cz = (gx0 + gx1) // 2, (gz0 + gz1) // 2
            for d in ((0, 0), (-1, 0), (0, -1), (-1, -1)):
                cells[(cx + d[0], gtop + 2, cz + d[1])] = k["pom"]
                cells[(cx + d[0], gtop + 3, cz + d[1])] = k["pom"]
    elif t == "flatcap":
        slab(gtop, -1, k["crown"])
        slab(gtop + 1, 0, k["crown"])
        for gx in range(gx0, gx1):  # the peak, forward over the brow
            for gz in range(gz0 - h.get("peak", 2), gz0):
                cells[(gx, gtop, gz)] = k.get("peak", k["crown"])
        ring(gtop - 1, 1, k["crown"], round_corners=False)
    elif t == "beret":
        side = h.get("tilt", 1)
        slab(gtop, -1, k["crown"])
        for gx in range(gx0 - 1 + side, gx1 + 1 + side):
            for gz in range(gz0 - 1, gz1 + 1):
                cells[(gx, gtop + 1, gz)] = k["crown"]
        if k.get("button"):
            cx, cz = (gx0 + gx1) // 2 + side, (gz0 + gz1) // 2
            cells[(cx, gtop + 2, cz)] = k["button"]
    elif t == "starry":  # the Halloween starry hat (d4-30's design on the new grid)
        brim = h.get("brim", 2)
        ring(gtop, brim, k["brim"])
        cx, cz = (gx0 + gx1) / 2, (gz0 + gz1) / 2
        half = (gx1 - gx0) / 2
        for i, r in enumerate(h.get("cone", [1.0, 0.85, 0.7, 0.55, 0.4, 0.3, 0.2])):
            rr = half * r
            for gx in range(gx0 - 1, gx1 + 1):
                for gz in range(gz0 - 1, gz1 + 1):
                    if abs(gx + 0.5 - cx) <= rr and abs(gz + 0.5 - cz) <= rr:
                        cells[(gx + (1 if i >= 5 else 0), gtop + 1 + i, gz)] = k["crown"]
        # stars on the cone's front face: the frontmost cell of that layer and column
        for (dx, dy) in h.get("stars", [(1, 1), (-2, 3)]):
            gx = int(cx) + dx
            layer = [c for c in cells if c[1] == gtop + 1 + dy and c[0] == gx]
            if layer:
                front = min(layer, key=lambda c: c[2])
                cells[front] = k["star"]
    elif t == "ears":  # cat ears on a headband: a thin band over the crown and down the sides, two pointed ears
        bz = (gz0 + gz1) // 2 - 1
        for gx in range(gx0 - 1, gx1 + 1):          # over the top, 1 voxel thick, 2 deep
            for gz in (bz, bz + 1):
                cells[(gx, gtop, gz)] = k["band"]
        for gx in (gx0 - 1, gx1):                    # down both sides
            for gy in (gtop - 1, gtop - 2):
                for gz in (bz, bz + 1):
                    cells[(gx, gy, gz)] = k["band"]
        w = max(2, (gx1 - gx0) // 3)                 # ears: a stepped triangle, 2 deep, pink inside at the front
        for side, x0e in ((0, gx0), (1, gx1 - w)):
            for dy in range(w):
                width = w - dy
                xs = range(x0e + (dy if side == 0 else 0), x0e + (dy if side == 0 else 0) + width)
                for gx in xs:
                    cells[(gx, gtop + 1 + dy, bz + 1)] = k["ear"]
                    cells[(gx, gtop + 1 + dy, bz)] = k.get("inner", k["ear"]) if (dy < w - 1 and width > 1) else k["ear"]
    elif t == "bun":  # a hair bun on top (Mabel): a hair accessory in the hat's place
        cx, cz = (gx0 + gx1) // 2, (gz0 + gz1) // 2 + h.get("back", 1)
        r = h.get("r", 1)
        for gx in range(cx - r - 1, cx + r + 1):
            for gz in range(cz - r - 1, cz + r + 1):
                cells[(gx, gtop, gz)] = k["crown"]
        for gx in range(cx - r, cx + r):
            for gz in range(cz - r, cz + r):
                cells[(gx, gtop + 1, gz)] = k["crown"]
    elif t == "pumpkin":
        slab(gtop, -1, k["crown"])
        slab(gtop + 1, -1, k["crown"])
        slab(gtop + 2, 0, k["crown"])
        cx, cz = (gx0 + gx1) // 2, (gz0 + gz1) // 2
        cells[(cx, gtop + 3, cz)] = k["stem"]
        cells[(cx, gtop + 4, cz)] = k["stem"]
        for gx in range(gx0 - 1, gx1 + 1, 2):  # ribs
            cells[(gx, gtop + 1, gz0 - 1)] = k.get("rib", k["crown"])
    # never inside the head box
    return {c: v for c, v in cells.items()
            if not (gx0 <= c[0] < gx1 and int(round(y0 / VS)) <= c[1] < gtop and gz0 <= c[2] < gz1)}


def prop_rule(spec, frame, src):
    """Props: a source box carried upright onto a hand's grip (or a hand-made one). Returns {part: cells}."""
    out = {}
    P = frame["parts"]
    for prop in spec.get("props", []):
        attach = prop["attach"]
        lo, hi = np.array(P[attach]["lo"]), np.array(P[attach]["hi"])
        cells = {}
        if "cells" in prop:  # hand-made: rows of keys relative to the grip (the hand's bottom centre)
            gx0 = int(round(((lo[0] + hi[0]) / 2) / VS)) + prop.get("dx", 0)
            gy0 = int(round(lo[1] / VS)) + prop.get("dy", 0)
            gz0 = int(round(((lo[2] + hi[2]) / 2) / VS)) + prop.get("dz", 0)
            for (x, y, z, key) in prop["cells"]:
                cells[(gx0 + x, gy0 + y, gz0 + z)] = key
        elif "box" in prop:
            s = prop.get("scale", 7.5)
            anchor = np.array(prop["anchor"])
            grip = np.array([(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]) + np.array(prop.get("offset", [0, 0, 0]))
            x0, x1, y0, y1, z0, z1 = prop["box"]
            tlo = grip + (np.array([x0, y0, z0]) - anchor) * s
            thi = grip + (np.array([x1, y1, z1]) - anchor) * s
            g = walk(np.minimum(tlo, thi), np.maximum(tlo, thi))
            cen = (g + 0.5) * VS
            q = anchor + (cen - grip) / s
            ins, rgb = src.sample(q, prop["region"])
            if ins.any():
                snap_pal = {k: v for k, v in spec["palette"].items() if k not in spec.get("paint_only", [])}
                keys = snap_palette(rgb[ins], snap_pal)
                for k, kk in zip(g[ins], keys):
                    cells[tuple(int(v) for v in k)] = kk
        out.setdefault(attach, {}).update(cells)
    return out


def paint_face(parts, frame, spec):
    """The face map (rows top to bottom from row `top` below the head's top) on the head's front layer.
    Keys: '.' keep, 's' skin, 'h' hair, '_' carve, others as they are."""
    faces = spec.get("face", {})
    face = faces.get(frame["name"]) or faces.get(frame.get("face_from", ""))
    head = parts.get("Head")
    if not face or not head:
        return
    hp = frame["parts"]["Head"]
    x0, z0 = hp["lo"][0], hp["lo"][2]
    x1, y1 = hp["hi"][0], hp["hi"][1]
    rows = face["rows"]
    width = len(rows[0])
    cx = (x0 + x1) / 2
    gz = int(round(z0 / VS))
    gtop = int(round(y1 / VS))
    for r, line in enumerate(rows):
        gy = gtop - 1 - face.get("top", 0) - r
        for c, k in enumerate(line):
            if k == ".":
                continue
            # columns left to right as seen from the front: the rig's right (+X) is the viewer's left
            xc = cx + (width / 2 - c - 0.5) * VS
            gx = int(math.floor(xc / VS + 1e-6))
            key = spec["skin"] if k == "s" else spec["hair"] if k == "h" else k
            if k == "_":
                head.pop((gx, gy, gz), None)
                head[(gx, gy, gz + 1)] = spec.get("mouth_key", "M")
                continue
            # a feature may sit one voxel proud of the face (a nose, glasses) with '^' + key in face["proud"]
            head[(gx, gy, gz)] = key
    for (c, r, key) in face.get("proud", []):
        xc = cx + (width / 2 - c - 0.5) * VS
        gx = int(math.floor(xc / VS + 1e-6))
        head[(gx, gtop - 1 - face.get("top", 0) - r, gz - 1)] = key


def jaw_rule(parts, frame):
    """Report 203: a 2-stud head sits on the shoulder line, and the upper arm's top stands 0.21 stud above its
    shoulder joint, so the wave (507770239) and the head's turns swing it in under the head's lower corners (report
    199: up to 0.34 stud deep). The head steps in there: the outer column of its lowest `rows` layers goes, and any
    voxel outside the head box sideways (hair, an ear, a beard) in its lowest `side_rows` layers. Runs after the face
    is painted, whose bottom rows' outer cells are skin, hair or beard on every face map."""
    jaw = frame.get("jaw")
    head = parts.get("Head")
    if not jaw or not head:
        return
    hp = frame["parts"]["Head"]
    x0, x1 = hp["lo"][0], hp["hi"][0]
    gy0 = int(round(hp["lo"][1] / VS))
    for k in list(head):
        xc = (k[0] + 0.5) * VS
        row = k[1] - gy0
        outer = xc < x0 + VS or xc > x1 - VS
        outside = xc < x0 or xc > x1
        if (row < jaw["rows"] and outer) or (row < jaw["side_rows"] and outside):
            del head[k]


def apply_edits(parts, frame, spec):
    """Hand rules: boxes (rig studs) to set or clear in a part."""
    for e in spec.get("edits", {}).get(frame["name"], []) + spec.get("edits", {}).get("*", []):
        part = parts.setdefault(e["part"], {})
        x0, y0, z0, x1, y1, z1 = e["box"]
        for k in map(tuple, walk((x0, y0, z0), (x1, y1, z1))):
            if e.get("key") is None:
                part.pop(k, None)
            elif e.get("only_if") is None or part.get(k) in e["only_if"]:
                if e.get("fill", True) or k in part:
                    part[k] = e["key"]


def layers_from_boxes(size, boxes, keys):
    """The layers a part's boxes build (layers[y][z][x]). The box merge may leave a hidden inner voxel out or give it
    a neighbour's colour (voxelize_mesh.py's hidden-voxel rule), so the layers are written from the boxes, the shape
    that is built: d5-17, which reads layers, then checks what ships (report 199 #5)."""
    grid = [[[EMPTY] * size[0] for _ in range(size[2])] for _ in range(size[1])]
    for k, x, y, z, sx, sy, sz in boxes:
        for i in range(sx):
            for j in range(sy):
                for l in range(sz):
                    grid[y + j][z + l][x + i] = keys[k - 1]
    return [["".join(row) for row in layer] for layer in grid]


def write_model(parts, frame, spec, name, out_dir):
    allk = np.array([k for p in parts.values() for k in p])
    gmin = allk.min(axis=0)
    pal_used = sorted({v for p in parts.values() for v in p.values()})
    model_parts = []
    built = 0
    for pname, vox in parts.items():
        if not vox:
            continue
        g = np.array(list(vox.keys())) - gmin
        o = g.min(axis=0)
        s = g.max(axis=0) - o + 1
        keys_arr = np.zeros((s[0], s[1], s[2]), np.int16)
        kidx = {k: i + 1 for i, k in enumerate(pal_used)}
        for key, gg in zip(vox.values(), g):
            x, y, z = gg - o
            keys_arr[x, y, z] = kidx[key]
        boxes = VM["best_boxes"](keys_arr)
        VM["check_boxes"](keys_arr, boxes)
        built += sum(b[4] * b[5] * b[6] for b in boxes)
        model_parts.append({"name": pname, "size": [int(v) for v in s], "offset": [int(v) for v in o],
                            "layers": layers_from_boxes([int(v) for v in s], boxes, pal_used),
                            "boxes": [[pal_used[b[0] - 1], *[int(v) for v in b[1:]]] for b in boxes]})
    # the colours written: the palette the voxels snapped to, with any palette_out colour in its place (cast.py's
    # luminance caps on the face, report 203: the classification stays the texture's, only the shown colour moves)
    out_pal = {k: spec.get("palette_out", {}).get(k, spec["palette"][k]) for k in pal_used}
    model = {"format": "t-interactive-voxel/1", "name": name, "game": "giant-pumpkin", "voxelSize": VS,
             "origin": [round(float(v) * VS, 4) for v in gmin], "palette": out_pal,
             "notes": (f"Voxel R15 rig in frame A (Aiden's pick for Drop 4.1.3, report 198) from Meshy task "
                       f"{spec.get('meshy', '?')}, with report 203's fixes: feet 1.0 long, the jaw stepped in from "
                       f"the shoulders, layers written from the boxes, the face's colours capped for the Bloom. "
                       if frame["name"] == "A2" else
                       f"Voxel R15 rig in frame {frame['name']} from Meshy task {spec.get('meshy', '?')} "
                       f"(report 198 board prototype, not shipped). ")
                      + "Rig space: +X the rig's right, -Z its front, y 0 at the soles.",
             "parts": model_parts}
    rig = {"frame": frame["name"], "grid": VS, "parts": {}}
    for pname in parts:
        t = frame["parts"].get(pname)
        if t:
            rig["parts"][pname] = {"pivot": list(t["pivot"]), "parent": t["parent"], "joint": t["joint"],
                                   "axis": t["axis"]}
        else:
            rig["parts"][pname] = {"pivot": list(frame["parts"]["Head"]["pivot"]), "parent": "Head", "joint": None}
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, f"{name}.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(model, f, indent=1)
    with open(os.path.join(out_dir, f"{name}.rig.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(rig, f, indent=1)
    nvox = sum(len(p) for p in parts.values())
    print(f"{name}: frame {frame['name']}, {len(model_parts)} parts, {built} voxels built ({nvox} before the merge "
          f"dropped hidden ones), palette {''.join(pal_used)}")
    return model


def make(src, spec, fname, name, out_dir, hat_override=None):
    frame = FRAMES[fname]()
    parts = build(src, frame, spec)
    for k in list(parts):
        parts[k] = keep_main_island(parts[k])
    clean_blocks(parts, frame, spec)
    for attach, cells in prop_rule(spec, frame, src).items():
        # a prop never takes a cell inside another part's box (it rides beside the leg, not in it)
        if cells:
            g = np.array(list(cells.keys()))
            blocked = np.zeros(len(g), bool)
            for other, op in frame["parts"].items():
                if other != attach:
                    blocked |= inside_box(g, op["lo"], op["hi"])
            cells = {k: v for k, v, b in zip(cells.keys(), cells.values(), blocked) if not b}
        parts.setdefault(attach, {}).update(cells)
    hs = dict(spec)
    if hat_override is not None:
        hs["hat"] = hat_override
    hat = hat_rule(hs, frame)
    if hat:
        parts["Hat"] = hat
    apply_edits(parts, frame, spec)
    paint_face(parts, frame, spec)
    jaw_rule(parts, frame)
    # one cell, one part (d5-17's OVERLAP): the head and hat first, then the torso, then the limbs
    order = ["Head", "Hat", "UpperTorso", "LowerTorso"] + [p for p in parts if p not in
                                                            ("Head", "Hat", "UpperTorso", "LowerTorso")]
    seen = set()
    for pname in order:
        if pname in parts:
            parts[pname] = {k: v for k, v in parts[pname].items() if k not in seen}
            seen |= set(parts[pname])
    return write_model(parts, frame, spec, name, out_dir)


def main():
    spec_path, name, fname, out_dir = sys.argv[1:5]
    with open(spec_path, encoding="utf-8") as f:
        specs = json.load(f)
    spec = specs[name]
    work = os.path.dirname(os.path.abspath(spec_path))
    src = Source(os.path.join(work, spec.get("npz", name + ".npz")), spec)
    make(src, spec, fname, f"{name}_{fname}", out_dir)


if __name__ == "__main__":
    main()
