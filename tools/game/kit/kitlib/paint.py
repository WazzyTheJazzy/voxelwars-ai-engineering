"""kitlib.paint: Per-texel paint: materials (mat, metal), the styles, the raster of a cell, edge maps, baked AO, emblems and
decals, dilation, and the PNG read/write and pixel hash.

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import hashlib
import math
import zlib

import bpy
import numpy as np
from mathutils import Vector, bvhtree
from .geom import weld_normals
from .uv import CELL, CLASS_SHEET, SHEET_W

DILATE_PX = 16


# ─── Colour ──────────────────────────────────────────────────────────────────


def hx(h):
    h = h.lstrip("#")
    return np.array([int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)], dtype=np.float64)


def to_hex(c):
    c = np.clip(np.asarray(c, dtype=float), 0, 1)
    return "#%02X%02X%02X" % tuple(int(round(v * 255)) for v in c)


def lum(c):
    c = np.asarray(c, dtype=float)
    return c[..., 0] * 0.2126 + c[..., 1] * 0.7152 + c[..., 2] * 0.0722


def srgb_lab(c):
    c = np.asarray(c, dtype=float)
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    M = np.array([[0.4124564, 0.3575761, 0.1804375], [0.2126729, 0.7151522, 0.0721750], [0.0193339, 0.1191920, 0.9503041]])
    xyz = M @ lin / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > (6 / 29) ** 3, np.cbrt(xyz), xyz / (3 * (6 / 29) ** 2) + 4 / 29)
    return np.array([116 * f[1] - 16, 500 * (f[0] - f[1]), 200 * (f[1] - f[2])])


def de2000(c1, c2):
    L1, a1, b1 = srgb_lab(c1)
    L2, a2, b2 = srgb_lab(c2)
    C1, C2 = math.hypot(a1, b1), math.hypot(a2, b2)
    Cb = (C1 + C2) / 2
    G = 0.5 * (1 - math.sqrt(Cb ** 7 / (Cb ** 7 + 25 ** 7)))
    a1p, a2p = (1 + G) * a1, (1 + G) * a2
    C1p, C2p = math.hypot(a1p, b1), math.hypot(a2p, b2)
    h1p = math.degrees(math.atan2(b1, a1p)) % 360
    h2p = math.degrees(math.atan2(b2, a2p)) % 360
    dLp, dCp = L2 - L1, C2p - C1p
    dh = h2p - h1p
    if C1p * C2p == 0:
        dh = 0
    elif dh > 180:
        dh -= 360
    elif dh < -180:
        dh += 360
    dHp = 2 * math.sqrt(C1p * C2p) * math.sin(math.radians(dh / 2))
    Lbp, Cbp = (L1 + L2) / 2, (C1p + C2p) / 2
    if C1p * C2p == 0:
        hbp = h1p + h2p
    elif abs(h1p - h2p) <= 180:
        hbp = (h1p + h2p) / 2
    else:
        hbp = (h1p + h2p + 360) / 2 if h1p + h2p < 360 else (h1p + h2p - 360) / 2
    T = 1 - 0.17 * math.cos(math.radians(hbp - 30)) + 0.24 * math.cos(math.radians(2 * hbp)) + 0.32 * math.cos(math.radians(3 * hbp + 6)) - 0.20 * math.cos(math.radians(4 * hbp - 63))
    dth = 30 * math.exp(-(((hbp - 275) / 25) ** 2))
    Rc = 2 * math.sqrt(Cbp ** 7 / (Cbp ** 7 + 25 ** 7))
    Sl = 1 + 0.015 * (Lbp - 50) ** 2 / math.sqrt(20 + (Lbp - 50) ** 2)
    Sc, Sh = 1 + 0.045 * Cbp, 1 + 0.015 * Cbp * T
    Rt = -math.sin(math.radians(2 * dth)) * Rc
    return math.sqrt((dLp / Sl) ** 2 + (dCp / Sc) ** 2 + (dHp / Sh) ** 2 + Rt * (dCp / Sc) * (dHp / Sh))


# ─── Noise ───────────────────────────────────────────────────────────────────


def _h2(i, j, seed):
    h = np.sin(i * 127.1 + j * 311.7 + seed * 74.7 + 0.5) * 43758.5453
    return h - np.floor(h)


def vnoise2(x, y, seed=0):
    xi, yi = np.floor(x), np.floor(y)
    fx, fy = x - xi, y - yi
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a, b = _h2(xi, yi, seed), _h2(xi + 1, yi, seed)
    c, d = _h2(xi, yi + 1, seed), _h2(xi + 1, yi + 1, seed)
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def fbm2(x, y, seed=0, octaves=3):
    out, amp, tot = 0.0, 1.0, 0.0
    for i in range(octaves):
        out = out + amp * vnoise2(x * (2 ** i), y * (2 ** i), seed + 13 * i)
        tot += amp
        amp *= 0.5
    return out / tot


def vnoise3(p, seed=0):
    x, y, z = p[:, 0], p[:, 1], p[:, 2]
    xi, yi, zi = np.floor(x), np.floor(y), np.floor(z)
    fx, fy, fz = x - xi, y - yi, z - zi
    fx, fy, fz = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy), fz * fz * (3 - 2 * fz)

    def h(i, j, k):
        q = np.sin(i * 127.1 + j * 311.7 + k * 191.3 + seed * 74.7 + 0.5) * 43758.5453
        return q - np.floor(q)
    out = 0.0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (fx if dx else 1 - fx) * (fy if dy else 1 - fy) * (fz if dz else 1 - fz)
                out = out + w * h(xi + dx, yi + dy, zi + dz)
    return out


def sstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def mixc(a, b, t):
    t = np.asarray(t, dtype=float)
    if t.ndim >= 1:
        t = t[..., None]
    return a + (b - a) * t


# ─── Materials ───────────────────────────────────────────────────────────────

MATS = {}  # cls -> {name: row}
STEEL = {"base": "#8A8F98", "edge": "#C9CED6", "dark": "#5A5E66"}
BLUED = {"base": "#4A5568", "edge": "#9AA6B8", "dark": "#2E3440"}
IRON = {"base": "#4A4A52", "light": "#6E6E78", "dark": "#2E2E34", "edge": "#9A9AA3"}


def mat(cls, name, style, base, dark=None, light=None, edge=None, thread=None, **kw):
    b = hx(base)
    row = {"style": style, "base": b, "dark": hx(dark) if dark else b * 0.68, "light": hx(light) if light else np.clip(b * 1.22, 0, 1),
           "thread": hx(thread) if thread else None, "hex": base}
    row["edge"] = hx(edge) if edge else row["light"]
    row.update(kw)
    MATS.setdefault(cls, {})[name] = row
    return row


def metal(cls, name, which, **kw):
    m = {"steel": STEEL, "blued": BLUED, "iron": IRON}[which]
    return mat(cls, name, "steel", m["base"], m["dark"], m.get("light"), m["edge"], **kw)


# Edge-light per style: (on the 1-2 texel line along a lit edge, on a bevel face). Steel mixes toward its edge colour;
# the rest brighten by these factors. Burnish: leather edges darker for 0.03 inside the light line.
EDGE_LINE = {"painted": 0.24, "steel": 0.95, "leather": 0.40, "cloth": 0.26, "canvas": 0.34, "linen": 0.16, "wood": 0.24, "wicker": 0.2, "rope": 0.18,
             "leaf": 0.2, "ore": 0.32, "glass": 0.0, "lit": 0.0, "plain": 0.18}
EDGE_BEVEL = {"painted": 0.16, "steel": 0.85, "leather": 0.30, "cloth": 0.19, "canvas": 0.26, "linen": 0.12, "wood": 0.18, "wicker": 0.14, "rope": 0.12,
              "leaf": 0.14, "ore": 0.22, "glass": 0.0, "lit": 0.0, "plain": 0.14}
AO_K, AO_RAYS, AO_REACH = 0.52, 12, 0.32


def style_base(m, X, seed):
    """The material's own surface at each texel (before decals, stitches, edges, AO and light)."""
    st = m["style"]
    B, Dk, Lt = m["base"], m["dark"], m["light"]
    u, v = X["uvc"][:, 0], X["uvc"][:, 1]
    p = X["pos"]
    n = len(u)
    if st == "steel":
        streak = fbm2(u * 2.5, v * 70.0, seed, 3) - 0.5
        speck = vnoise2(u * 140, v * 140, seed + 5) - 0.5
        out = B[None, :] * (1 + 0.12 * streak + 0.03 * speck)[:, None]
        mott = fbm2(u * 3, v * 3, seed + 9, 2)
        out = mixc(out, Dk[None, :], np.clip(0.42 - mott, 0, 1) * 0.5)
        # fine scratches near the edges: short bright lines along one direction per plate
        ang = (seed % 7) * 0.45
        ca, sa = math.cos(ang), math.sin(ang)
        a = u * ca + v * sa
        b = -u * sa + v * ca
        line = np.abs(((b * 9.0) % 1.0) - 0.5) < 0.05
        seg = vnoise2(a * 5.0, np.floor(b * 9.0), seed + 21) > 0.80
        near = X["D"] < 0.14
        out[line & seg & near] = mixc(out[line & seg & near], m["edge"][None, :], 0.55)
        return out
    if st == "leather":
        grain = fbm2(u * 28, v * 28, seed, 2) - 0.5
        mott = fbm2(u * 3.5, v * 3.5, seed + 3, 3) - 0.5
        out = B[None, :] * (1 + 0.08 * grain + 0.12 * mott)[:, None]
        crease = np.abs(fbm2(u * 6, v * 2.5, seed + 7, 3) - 0.5) < 0.012
        out[crease] = out[crease] * 0.86
        scuff = (fbm2(u * 7, v * 7, seed + 11, 2) > 0.66) & (X["D"] < 0.09)
        out[scuff] = mixc(out[scuff], Lt[None, :], 0.35)
        return out
    if st in ("cloth", "canvas", "linen"):
        per = 0.045 if st != "canvas" else 0.035
        weave = np.sin(u * math.tau / per) * np.sin(v * math.tau / per)
        mott = fbm2(u * 3, v * 3, seed, 3) - 0.5
        k = 0.03 if st != "canvas" else 0.035
        out = B[None, :] * (1 + k * weave + 0.10 * mott + 0.02 * (vnoise2(u * 120, v * 120, seed + 2) - 0.5))[:, None]
        return out
    if st == "wood":
        g = np.array(m.get("grain", (0, 1, 0)), dtype=float)
        nn = X["nrm"]
        q = np.cross(g[None, :], nn)
        ql = np.linalg.norm(q, axis=1)
        endg = ql < 0.45
        q = q / np.maximum(ql, 1e-6)[:, None]
        across = np.sum(p * q, axis=1)
        along = p @ g
        warp = fbm2(along * 2.0, across * 6.0, seed, 3)
        stripes = np.sin((across * 34.0 + warp * 5.0) * math.tau / 2.0)
        out = mixc(B[None, :] * np.ones((n, 1)), Dk[None, :], np.clip(stripes, 0, 1) * 0.35)
        out = out * (1 + 0.06 * (fbm2(along * 12, across * 40, seed + 4, 2) - 0.5))[:, None]
        if endg.any():
            r = np.linalg.norm(p[endg] - np.mean(p[endg], axis=0), axis=1)
            rings = 0.5 + 0.5 * np.sin(r * 90.0)
            out[endg] = mixc(Dk[None, :] * 1.05 * np.ones((int(endg.sum()), 1)), B[None, :], rings * 0.5)
        return out
    if st == "painted":
        g = fbm2(u * 1.2, v * 26.0, seed, 3) - 0.5
        mott = fbm2(u * 4, v * 4, seed + 3, 3) - 0.5
        return B[None, :] * (1 + 0.04 * g + 0.05 * mott)[:, None]
    if st == "wicker":
        along = fbm2(u * 1.5, v * 30, seed, 2) - 0.5
        out = B[None, :] * (1 + 0.14 * along)[:, None]
        return out
    if st == "rope":
        s = ((u + v) / 0.05) % 1.0
        out = mixc(B[None, :] * np.ones((n, 1)), Dk[None, :], np.clip(np.abs(s - 0.5) * 2 - 0.55, 0, 1) * 1.6)
        return out
    if st == "leaf":
        out = B[None, :] * (1 + 0.10 * (fbm2(u * 6, v * 6, seed, 3) - 0.5))[:, None]
        return out
    if st == "ore":
        nz = vnoise3(p * 14.0, seed)
        out = mixc(B[None, :] * np.ones((n, 1)), Lt[None, :], np.clip(nz - 0.55, 0, 1) * 1.6)
        spk = vnoise2(u * 160, v * 160, seed + 1) > 0.86
        out[spk] = mixc(out[spk], m["edge"][None, :], 0.7)
        return out
    if st == "glass":
        ny = X["nrm"][:, 1]
        t = sstep(-0.6, 0.9, ny + 0.35 * (v - v.mean()))
        out = mixc(Dk[None, :] * np.ones((n, 1)), Lt[None, :], t)
        return out
    if st == "lit":
        r = np.linalg.norm(X["uvc"] - X["uvc"].mean(axis=0), axis=1)
        out = mixc(Lt[None, :] * np.ones((n, 1)), B[None, :], sstep(0.04, 0.2, r))
        return out
    return B[None, :] * (1 + 0.06 * (fbm2(u * 5, v * 5, seed, 2) - 0.5))[:, None]


# ─── Raster, ambient occlusion, paint ────────────────────────────────────────


def raster_cell(cls, pieces):
    """Every visible face of the class's pieces drawn into its cell: per texel the piece, the face, the point on the model
    (its part's frame), the shading normal and the chart coordinates."""
    S = CELL
    _sheet, cx, cy = CLASS_SHEET[cls]
    R = {"pi": np.full((S, S), -1, np.int32), "fi": np.full((S, S), -1, np.int32), "pos": np.zeros((S, S, 3)),
         "nrm": np.zeros((S, S, 3)), "gn": np.zeros((S, S, 3)), "uvc": np.zeros((S, S, 2))}
    for pi, P in enumerate(pieces):
        vn = weld_normals(P)
        P.welded = vn
        for fi, poly in enumerate(P.fpoly):
            if fi in P.hidden or fi in P.stacked:
                continue
            C = np.array([(u * SHEET_W - cx, (1 - v) * SHEET_W - cy) for u, v in P.uv[fi]])
            P3 = np.array([tuple(p) for p in poly])
            gn = np.array(tuple(P.fn[fi]))
            N3 = np.array([tuple(vn[i]) for i in P.f[fi]]) if P.fgroup[fi] is not None else np.repeat(gn[None, :], len(poly), 0)
            A, c = P.face_aff[fi]
            for k in range(1, len(poly) - 1):
                tri = [0, k, k + 1]
                a, b, cc = C[tri]
                x0, x1 = int(max(0, math.floor(min(a[0], b[0], cc[0]) - 1))), int(min(S - 1, math.ceil(max(a[0], b[0], cc[0]) + 1)))
                y0, y1 = int(max(0, math.floor(min(a[1], b[1], cc[1]) - 1))), int(min(S - 1, math.ceil(max(a[1], b[1], cc[1]) + 1)))
                if x1 < x0 or y1 < y0:
                    continue
                X, Y = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
                det = (b[1] - cc[1]) * (a[0] - cc[0]) + (cc[0] - b[0]) * (a[1] - cc[1])
                if abs(det) < 1e-9:
                    continue
                l1 = ((b[1] - cc[1]) * (X - cc[0]) + (cc[0] - b[0]) * (Y - cc[1])) / det
                l2 = ((cc[1] - a[1]) * (X - cc[0]) + (a[0] - cc[0]) * (Y - cc[1])) / det
                l3 = 1 - l1 - l2
                hs = [abs(det) / max(np.linalg.norm(q), 1e-9) for q in (b - cc, cc - a, a - b)]
                ins = (l1 >= -0.55 / hs[0]) & (l2 >= -0.55 / hs[1]) & (l3 >= -0.55 / hs[2])
                if not ins.any():
                    continue
                L = np.stack([np.clip(l1, 0, 1), np.clip(l2, 0, 1), np.clip(l3, 0, 1)], -1)[ins]
                L /= L.sum(axis=1, keepdims=True)
                ys, xs = (Y[ins] - 0.5).astype(int), (X[ins] - 0.5).astype(int)
                pos = L @ P3[tri]
                nr = L @ N3[tri]
                nr /= np.maximum(np.linalg.norm(nr, axis=1), 1e-9)[:, None]
                R["pi"][ys, xs] = pi
                R["fi"][ys, xs] = fi
                R["pos"][ys, xs] = pos
                R["nrm"][ys, xs] = nr
                R["gn"][ys, xs] = gn
                R["uvc"][ys, xs] = pos @ A.T + c
    return R


def edge_maps(R, pieces, flags):
    """Per texel: the distance to its face's nearest lit edge, the position along that edge, whether it may carry a stitch
    row, and the distance to the nearest corner of a lit edge."""
    S = CELL
    D = np.ones((S, S))
    AL = np.zeros((S, S))
    ST = np.zeros((S, S), bool)
    VX = np.ones((S, S))
    key = R["pi"].astype(np.int64) * 100000 + R["fi"]
    valid = R["pi"] >= 0
    idx = np.argwhere(valid)
    keys = key[valid]
    order = np.argsort(keys, kind="stable")
    keys_s = keys[order]
    starts = np.flatnonzero(np.r_[True, keys_s[1:] != keys_s[:-1]])
    ends = np.r_[starts[1:], len(keys_s)]
    for s0, e0 in zip(starts, ends):
        pi, fi = divmod(int(keys_s[s0]), 100000)
        rows = flags[pieces[pi].key][fi]
        sel = idx[order[s0:e0]]
        Q = R["pos"][sel[:, 0], sel[:, 1]]
        best = np.full(len(Q), 9.0)
        along = np.zeros(len(Q))
        st = np.zeros(len(Q), bool)
        vx = np.full(len(Q), 9.0)
        for a, b, lit, stitch in rows:
            if not lit:
                continue
            a_, b_ = np.array(tuple(a)), np.array(tuple(b))
            d = b_ - a_
            Ln = np.linalg.norm(d)
            if Ln < 1e-6:
                continue
            t = np.clip((Q - a_) @ d / (Ln * Ln), 0, 1)
            dist = np.linalg.norm(Q - (a_ + t[:, None] * d), axis=1)
            closer = dist < best
            best = np.where(closer, dist, best)
            along = np.where(closer, t * Ln, along)
            st = np.where(closer, stitch, st)
            vx = np.minimum(vx, np.minimum(np.linalg.norm(Q - a_, axis=1), np.linalg.norm(Q - b_, axis=1)))
        D[sel[:, 0], sel[:, 1]] = best
        AL[sel[:, 0], sel[:, 1]] = along
        ST[sel[:, 0], sel[:, 1]] = st
        VX[sel[:, 0], sel[:, 1]] = vx
    return D, AL, ST, VX


def _ao_dirs(n):
    out = []
    ga = math.pi * (3 - math.sqrt(5))
    for i in range(n):
        r = math.sqrt((i + 0.5) / n)
        a = i * ga
        out.append((r * math.cos(a), r * math.sin(a), math.sqrt(max(0.0, 1 - r * r))))
    return np.array(out)


def bake_ao(R, pieces, halves):
    """Ambient occlusion per texel: AO_RAYS cosine rays against every piece of the class on the same part and the part."""
    S = CELL
    occ = np.zeros((S, S))
    dirs = _ao_dirs(AO_RAYS)
    by_part = {}
    for pi, P in enumerate(pieces):
        by_part.setdefault(P.part, []).append(pi)
    for part, pis in by_part.items():
        verts, polys = [], []
        for pi in pis:
            P = pieces[pi]
            base = len(verts)
            verts += [tuple(v) for v in P.v]
            polys += [[i + base for i in f] for f in P.f]
        h = halves[part]
        base = len(verts)
        verts += [(sx * h[0], sy * h[1], sz * h[2]) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        polys += [[base + i for i in q] for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3))]
        tree = bvhtree.BVHTree.FromPolygons(verts, polys)
        sel = np.argwhere(np.isin(R["pi"], pis))
        if not len(sel):
            continue
        O = R["pos"][sel[:, 0], sel[:, 1]] + R["gn"][sel[:, 0], sel[:, 1]] * 0.004
        N = R["nrm"][sel[:, 0], sel[:, 1]]
        G = R["gn"][sel[:, 0], sel[:, 1]]
        N = N + G * 0.15
        N /= np.linalg.norm(N, axis=1)[:, None]
        helper = np.where(np.abs(N[:, 1:2]) < 0.9, np.array([[0.0, 1.0, 0.0]]), np.array([[1.0, 0.0, 0.0]]))
        T1 = np.cross(helper, N)
        T1 /= np.linalg.norm(T1, axis=1)[:, None]
        T2 = np.cross(N, T1)
        rot = _h2(sel[:, 0].astype(float), sel[:, 1].astype(float), 3.0) * math.tau
        cr, sr = np.cos(rot)[:, None], np.sin(rot)[:, None]
        T1r, T2r = T1 * cr + T2 * sr, -T1 * sr + T2 * cr
        Dd = dirs[None, :, 0:1] * T1r[:, None, :] + dirs[None, :, 1:2] * T2r[:, None, :] + dirs[None, :, 2:3] * N[:, None, :]
        ok = np.einsum("krc,kc->kr", Dd, G) > 0.03
        Ol, Dl, okl = O.tolist(), Dd.tolist(), ok.tolist()
        val = np.zeros(len(sel))
        rc = tree.ray_cast
        for k in range(len(Ol)):
            o = Vector(Ol[k])
            acc = 0.0
            for d, good in zip(Dl[k], okl[k]):
                if not good:
                    continue
                hit = rc(o, Vector(d), AO_REACH)
                if hit[0] is not None:
                    acc += 1.0 - hit[3] / AO_REACH
            val[k] = acc / AO_RAYS
        occ[sel[:, 0], sel[:, 1]] = val
    # smooth within each face (two passes of a 3 x 3 box)
    key = R["pi"].astype(np.int64) * 100000 + R["fi"]
    for _ in range(2):
        acc = np.zeros((S, S))
        cnt = np.zeros((S, S))
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                sk = np.roll(np.roll(key, dy, 0), dx, 1)
                so = np.roll(np.roll(occ, dy, 0), dx, 1)
                m = (sk == key) & (R["pi"] >= 0)
                acc += so * m
                cnt += m
        occ = np.where(cnt > 0, acc / np.maximum(cnt, 1), occ)
    return np.clip(occ * 1.25, 0, 1)


def paint_cell(cls, pieces, R, D, AL, ST, VX, occ, s, sw_uv):
    """The class's cell, texel by texel; also the maps check 13 reads."""
    S = CELL
    ts = 1.0 / s
    col = np.zeros((S, S, 3))
    light = np.ones((S, S))
    edge_m = np.zeros((S, S), bool)
    inner_m = np.zeros((S, S), bool)
    plain_m = np.zeros((S, S), bool)
    valid = R["pi"] >= 0
    comp_of = np.full((S, S), -1, np.int32)
    for pi, P in enumerate(pieces):
        m_p = valid & (R["pi"] == pi)
        if not m_p.any():
            continue
        fis = R["fi"][m_p]
        comp_of[m_p] = np.array(P.fcomp)[fis]
        for ci, row in enumerate(P.comps):
            m_c = m_p & (comp_of == ci)
            if not m_c.any():
                continue
            sel_c = np.argwhere(m_c)
            mats_c = np.array(P.fmat, dtype=object)[R["fi"][m_c]]
            for mname in sorted(set(mats_c)):
                sel = sel_c[mats_c == mname]
                if not len(sel):
                    continue
                mrow = MATS[cls][mname]
                ys, xs = sel[:, 0], sel[:, 1]
                X = {"pos": R["pos"][ys, xs], "nrm": R["nrm"][ys, xs], "uvc": R["uvc"][ys, xs], "D": D[ys, xs],
                     "AL": AL[ys, xs], "ST": ST[ys, xs], "VX": VX[ys, xs], "rank": np.array(P.frank)[R["fi"][ys, xs]],
                     "fi": R["fi"][ys, xs]}
                seed = zlib.crc32((P.key + ":" + row["name"] + ":" + mname).encode()) % 997
                c = style_base(mrow, X, seed)
                st = mrow["style"]
                plain = np.ones(len(ys), bool)
                if row.get("decal"):
                    rgb, al = row["decal"](X)
                    c = c * (1 - al[:, None]) + rgb * al[:, None]
                    plain &= al < 0.1
                if row.get("stitch") and mrow.get("thread") is not None:
                    inset = row.get("stitch_in", 0.04)
                    dash = (X["AL"] % 0.08) < 0.05
                    band = np.abs(X["D"] - inset) < max(0.008, 0.9 * ts)
                    shadow = (X["D"] - inset > max(0.008, 0.9 * ts)) & (X["D"] - inset < max(0.008, 0.9 * ts) + 1.2 * ts)
                    okf = X["ST"] & (X["rank"] >= 10)
                    sm = band & dash & okf
                    c[sm] = mrow["thread"][None, :] * (1 + 0.06 * (vnoise2(X["AL"][sm] * 60, X["D"][sm] * 60, seed) - 0.5))[:, None]
                    sh = shadow & dash & okf
                    c[sh] = c[sh] * 0.72
                    plain &= ~(band & okf) & ~(shadow & okf)
                    if row.get("double_stitch"):
                        band2 = np.abs(X["D"] - inset - 0.035) < max(0.008, 0.9 * ts)
                        sm2 = band2 & dash & okf
                        c[sm2] = mrow["thread"][None, :]
                if st == "leather":
                    burn = (X["D"] > 1.6 * ts) & (X["D"] < 0.03) & (X["rank"] >= 10)
                    c[burn] = c[burn] * 0.8
                if st in ("cloth", "canvas", "linen") and float(lum(mrow["base"])) > 0.72:
                    # near-white cloth cannot brighten at its edges: its faces settle a little instead (soft fold shade)
                    flat_ = (X["D"] > 1.6 * ts) & (X["rank"] >= 10)
                    c[flat_] = c[flat_] * 0.93
                if row.get("grime"):
                    y0, y1 = row["grime"]
                    gk = sstep(y1, y0, X["pos"][:, 1]) * (0.6 + 0.4 * fbm2(X["uvc"][:, 0] * 9, X["uvc"][:, 1] * 9, seed + 31, 2))
                    c = mixc(c, mrow["dark"][None, :] * 0.8, gk * 0.35)
                # ambient occlusion, then edge-light where the edge is open
                o = occ[ys, xs]
                c = c * (1 - AO_K * o)[:, None]
                line = (X["D"] < 1.6 * ts) & (X["rank"] >= 10)
                bev = X["rank"] < 10
                open_ = np.clip(1.0 - o * 1.6, 0, 1)
                if st == "steel":
                    c[line] = mixc(c[line], mrow["edge"][None, :] * 1.04, EDGE_LINE[st] * open_[line])
                    c[bev] = mixc(c[bev], mrow["edge"][None, :], EDGE_BEVEL[st] * open_[bev])
                else:
                    c[line] = c[line] * (1 + EDGE_LINE.get(st, 0.15) * open_[line])[:, None]
                    c[bev] = c[bev] * (1 + EDGE_BEVEL.get(st, 0.12) * open_[bev])[:, None]
                lf = 1 + 0.05 * X["nrm"][:, 1] if st not in ("lit",) else np.ones(len(ys))
                c = c * lf[:, None]
                col[ys, xs] = np.clip(c, 0, 1)
                light[ys, xs] = lf
                edge_m[ys, xs] = (line | bev) & (o < 0.2)
                inner_m[ys, xs] = (X["D"] > 0.06) & (X["rank"] >= 10) & (o < 0.2)
                plain_m[ys, xs] = plain
    # the hidden faces' swatches
    _sheet, cx, cy = CLASS_SHEET[cls]
    for mname, (u, v) in sw_uv.items():
        x, y = int(u * SHEET_W - cx), int((1 - v) * SHEET_W - cy)
        col[y - 3 : y + 3, x - 3 : x + 3] = MATS[cls][mname]["base"]
        valid[y - 3 : y + 3, x - 3 : x + 3] = True
    return col, valid, {"light": light, "edge": edge_m, "inner": inner_m, "plain": plain_m, "comp": comp_of}


def dilate(canvas, mask, steps):
    c, m = canvas.copy(), mask.copy()
    for _ in range(steps):
        acc = np.zeros_like(c)
        cnt = np.zeros(m.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sm = np.roll(m, (dy, dx), (0, 1))
            sc = np.roll(c, (dy, dx), (0, 1))
            if dy == 1:
                sm[0, :] = False
            if dy == -1:
                sm[-1, :] = False
            if dx == 1:
                sm[:, 0] = False
            if dx == -1:
                sm[:, -1] = False
            acc += sc * sm[..., None]
            cnt += sm
        grow = (~m) & (cnt > 0)
        c[grow] = acc[grow] / cnt[grow][:, None]
        m = m | grow
    if m.any():
        c[~m] = c[m].mean(axis=0)
    return c


# ─── Decals: emblems and painted detail, in a plane of the piece ─────────────


def planar(o, e1, e2, size):
    """(s, t) in -0.5..0.5 across a square of `size` studs centred on o in the plane of e1, e2 (t up)."""
    o, e1, e2 = np.array(tuple(o)), np.array(tuple(Vector(e1).normalized())), np.array(tuple(Vector(e2).normalized()))

    def f(pos):
        d = pos - o
        return d @ e1 / size, d @ e2 / size
    return f


def aa(sd, w=0.02):
    """Coverage from a signed distance (negative inside), soft over w."""
    return np.clip(0.5 - sd / w, 0, 1)


def sd_box(s, t, cx, cy, hw, hh, r=0.0):
    qx, qy = np.abs(s - cx) - hw + r, np.abs(t - cy) - hh + r
    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r


def sd_seg(s, t, ax, ay, bx, by, r):
    px, py = s - ax, t - ay
    dx, dy = bx - ax, by - ay
    h = np.clip((px * dx + py * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(px - dx * h, py - dy * h) - r


def sd_circle(s, t, cx, cy, r):
    return np.hypot(s - cx, t - cy) - r


def emblem_decal(frame, shape, ink, mode="ink", normal=None, front=0.3, w=0.03):
    """A decal from a shape(s, t) -> signed distance. mode 'ink' paints it, 'stamp' presses it darker with a light lower
    lip (a stamped mark), 'burn' scorches it. normal limits it to faces looking that way."""
    ink = hx(ink) if isinstance(ink, str) else np.array(ink)
    nv = np.array(tuple(Vector(normal).normalized())) if normal is not None else None

    def f(X):
        s, t = frame(X["pos"])
        sd = shape(s, t)
        a = aa(sd, w)
        if nv is not None:
            a = a * sstep(front, front + 0.15, X["nrm"] @ nv)
        if mode == "ink":
            return np.repeat(ink[None, :], len(s), 0), a
        if mode == "burn":
            return np.repeat(ink[None, :], len(s), 0), a * 0.9
        # stamp: the pressed area darker, a light lip just under its lower edges
        sd2 = shape(s, t + 0.03)
        lip = aa(sd2, w) * (1 - a)
        if nv is not None:
            lip = lip * sstep(front, front + 0.15, X["nrm"] @ nv)
        out = np.repeat(ink[None, :], len(s), 0)
        return out, np.clip(a * 0.75 + lip * 0.0, 0, 1)
    return f


# ─── Sheets, objects, FBX ────────────────────────────────────────────────────


def save_png(rgb, path):
    h, w = rgb.shape[:2]
    rgba = np.concatenate([rgb, np.ones((h, w, 1))], axis=-1)[::-1].astype(np.float32)
    img = bpy.data.images.new("GearWrite", w, h, alpha=True, float_buffer=False)
    img.alpha_mode = "STRAIGHT"
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(rgba.reshape(-1))
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def load_png(path):
    img = bpy.data.images.load(path, check_existing=False)
    img.alpha_mode = "STRAIGHT"
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    return buf.reshape(h, w, 4)[::-1].copy()


def pixels_sha(rgb):
    return hashlib.sha1((np.clip(rgb, 0, 1) * 255).round().astype(np.uint8).tobytes()).hexdigest()
