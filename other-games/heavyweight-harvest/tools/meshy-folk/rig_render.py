"""rig_render.py: a small z-buffer renderer for posed voxel rigs (character.py's model + .rig.json), plain voxel
models and boxes, seen from a camera. Flat-shaded faces, a soft depth outline, supersampled.

    python -P rig_render.py <scene.json> <out.png>

scene.json:
{
  "camera": {"pos": [x,y,z], "look": [x,y,z], "fov": 40, "w": 900, "h": 900, "ortho": null | <view height studs>},
  "ss": 2, "bg": "#e9e2d3" | null (transparent),
  "rigs":   [ {"model": "<json>", "rig": "<rig.json> (optional: the model's embedded rig)", "pos": [x,y,z], "yaw": 0, "scale": 1,
               "pose": {"RightShoulder": [["z", 150]], ...}, "hide": ["Hat"], "alpha": {"Head": 0.4} (see-through
               parts), "extra": [{"model": ..., "part": "Head",
               "offset": [x,y,z]}] } ],
  "models": [ {"model": "<json>", "pos": [x,y,z], "yaw": 0, "scale": 1} ],
  "boxes":  [ {"min": [..], "max": [..], "color": "#hex", "alpha": 1} ]
}
A rig's pos is where its soles' centre stands; yaw turns it about +Y as CFrame.Angles(0, rad(yaw), 0) does (the rig
faces -Z, so yaw 180 faces +Z). A pose rotates a joint's child part (and everything below it) about the joint's
pivot, axes in the rig's own frame, applied in the listed order.
A pivot is [x, y] (the R15 rigs: every joint on the z = 0 plane) or [x, y, z] (Marmalade_Walk's legs, report 206).
A rig may also carry "tint": {"Eyes": "#e8862c"}: that part drawn in one colour, as UsePartColor does in Studio.
"""
import json
import math
import sys

import numpy as np
from PIL import Image

FACES = [((1, 0, 0)), ((-1, 0, 0)), ((0, 1, 0)), ((0, -1, 0)), ((0, 0, 1)), ((0, 0, -1))]


def hex_rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], dtype=np.float64)


def rot(axis, deg):
    t = math.radians(deg)
    c, s = math.cos(t), math.sin(t)
    if axis == "x":
        return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    if axis == "y":
        return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def load_model(path):
    with open(path, encoding="utf-8") as f:
        m = json.load(f)
    vs = m["voxelSize"]
    org = np.array(m["origin"], dtype=np.float64)
    pal = m["palette"]
    parts = {}
    for p in m["parts"]:
        sx, sy, sz = p["size"]
        ox, oy, oz = p.get("offset", [0, 0, 0])
        occ = {}
        if "layers" in p:
            for y in range(sy):
                for z in range(sz):
                    row = p["layers"][y][z]
                    for x in range(sx):
                        if row[x] != ".":
                            occ[(x + ox, y + oy, z + oz)] = pal[row[x]]
        else:
            for k, x, y, z, bx, by, bz in p["boxes"]:
                for i in range(bx):
                    for j in range(by):
                        for l in range(bz):
                            occ[(x + ox + i, y + oy + j, z + oz + l)] = pal[k]
        parts[p["name"]] = occ
    return {"vs": vs, "org": org, "parts": parts}


def part_quads(occ, vs, org):
    """Exposed faces of one part in model space: (4 corners, normal, rgb)."""
    out = []
    for (x, y, z), col in occ.items():
        c = hex_rgb(col)
        for n in FACES:
            if (x + n[0], y + n[1], z + n[2]) in occ:
                continue
            x0, y0, z0 = org + np.array([x, y, z]) * vs
            x1, y1, z1 = x0 + vs, y0 + vs, z0 + vs
            if n == (1, 0, 0):
                q = [(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)]
            elif n == (-1, 0, 0):
                q = [(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)]
            elif n == (0, 1, 0):
                q = [(x0, y1, z0), (x0, y1, z1), (x1, y1, z1), (x1, y1, z0)]
            elif n == (0, -1, 0):
                q = [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)]
            elif n == (0, 0, 1):
                q = [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
            else:
                q = [(x0, y0, z0), (x0, y1, z0), (x1, y1, z0), (x1, y0, z0)]
            out.append((np.array(q, dtype=np.float64), np.array(n, dtype=np.float64), c))
    return out


def rig_world(r):
    """Every part's world transform (R, t) for a posed, placed rig. The rig is a .rig.json, or a model file with its
    rig embedded under "rig" (what build.py writes); with no "rig" given, the model's own."""
    with open(r.get("rig") or r["model"], encoding="utf-8") as f:
        rig = json.load(f)
    if "format" in rig:  # a model file: its embedded rig
        rig = rig["rig"]
    P = rig["parts"]
    pose = r.get("pose", {})
    by_joint = {v["joint"]: k for k, v in P.items() if v.get("joint")}
    local = {}
    for name, info in P.items():
        Rm = np.eye(3)
        for ax, deg in pose.get(info.get("joint") or "", []):
            Rm = Rm @ rot(ax, deg)
        p = info["pivot"]
        piv = np.array([p[0], p[1], p[2] if len(p) > 2 else 0.0])
        local[name] = (Rm, piv - Rm @ piv)
    world = {}

    def resolve(name):
        if name in world:
            return world[name]
        info = P[name]
        Rm, t = local[name]
        parent = info.get("parent")
        if parent and parent in P:
            pR, pt = resolve(parent)
            world[name] = (pR @ Rm, pR @ t + pt)
        else:
            world[name] = (Rm, t)
        return world[name]

    s = r.get("scale", 1.0)
    Y = rot("y", r.get("yaw", 0.0))
    pos = np.array(r["pos"], dtype=np.float64)
    out = {}
    for name in P:
        Rm, t = resolve(name)
        out[name] = (s * (Y @ Rm), s * (Y @ t) + pos, Y @ Rm)
    _ = by_joint
    return out


def gather(scene):
    quads = []
    for r in scene.get("rigs", []):
        m = load_model(r["model"])
        W = rig_world(r)
        hide = set(r.get("hide", []))
        ghost = r.get("alpha", {})  # {part: alpha}: see-through parts, to show what is inside them
        tint = r.get("tint", {})  # {part: "#hex"}: one colour for the part (Studio's UsePartColor)
        for name, occ in m["parts"].items():
            if name in hide:
                continue
            if name in tint:
                occ = {k: tint[name] for k in occ}
            base = name if name in W else "Head"
            Rm, t, Rn = W.get(base, W.get("LowerTorso"))
            for q, n, c in part_quads(occ, m["vs"], m["org"]):
                quads.append(((Rm @ q.T).T + t, Rn @ n, c, ghost.get(name, 1.0)))
        for e in r.get("extra", []):
            em = load_model(e["model"])
            Rm, t, Rn = W[e.get("part", "Head")]
            off = np.array(e.get("offset", [0, 0, 0]), dtype=np.float64)
            for name, occ in em["parts"].items():
                for q, n, c in part_quads(occ, em["vs"], em["org"] + off):
                    quads.append(((Rm @ q.T).T + t, Rn @ n, c, 1.0))
    for o in scene.get("models", []):
        m = load_model(o["model"])
        s = o.get("scale", 1.0)
        Y = rot("y", o.get("yaw", 0.0))
        pos = np.array(o["pos"], dtype=np.float64)
        for name, occ in m["parts"].items():
            for q, n, c in part_quads(occ, m["vs"], m["org"]):
                quads.append((s * (Y @ q.T).T + pos, Y @ n, c, 1.0))
    for b in scene.get("boxes", []):
        (X0, Y0, Z0), (X1, Y1, Z1) = b["min"], b["max"]
        c = hex_rgb(b["color"])
        a = b.get("alpha", 1.0)
        tile = b.get("tile", 4.0)

        def cuts(lo, hi):
            n = max(1, int(math.ceil((hi - lo) / tile)))
            return [lo + (hi - lo) * i / n for i in range(n + 1)]
        for n in FACES:
            ax = [i for i in range(3) if n[i] != 0][0]
            others = [i for i in range(3) if i != ax]
            lo = [X0, Y0, Z0]
            hi = [X1, Y1, Z1]
            v = hi[ax] if n[ax] > 0 else lo[ax]
            ca, cb = cuts(lo[others[0]], hi[others[0]]), cuts(lo[others[1]], hi[others[1]])
            for a0, a1 in zip(ca, ca[1:]):
                for b0, b1 in zip(cb, cb[1:]):
                    pts = []
                    for (u, w) in ((a0, b0), (a1, b0), (a1, b1), (a0, b1)):
                        p = [0.0, 0.0, 0.0]
                        p[ax] = v
                        p[others[0]] = u
                        p[others[1]] = w
                        pts.append(p)
                    quads.append((np.array(pts), np.array(n, dtype=np.float64), c, a))
    return quads


def render(scene, out_path, quiet=True):
    cam = scene["camera"]
    ss = scene.get("ss", 2)
    W, H = cam.get("w", 900) * ss, cam.get("h", 900) * ss
    eye = np.array(cam["pos"], dtype=np.float64)
    fwd = np.array(cam["look"], dtype=np.float64) - eye
    fwd /= np.linalg.norm(fwd)
    right = np.cross(fwd, [0, 1, 0])
    right /= np.linalg.norm(right)
    up = np.cross(right, fwd)
    ortho = cam.get("ortho")
    f = (H / 2) / math.tan(math.radians(cam.get("fov", 40)) / 2) if not ortho else H / ortho
    light = np.array(scene.get("light", [0.45, 0.85, -0.55]), dtype=np.float64)
    light /= np.linalg.norm(light)
    quads = gather(scene)
    bg = scene.get("bg", "#e9e2d3")
    img = np.zeros((H, W, 3))
    alpha = np.zeros((H, W))
    if bg:
        img[:] = hex_rgb(bg)
        alpha[:] = 1
    zbuf = np.full((H, W), np.inf)

    def shade(n, col):
        lam = 0.62 + 0.38 * max(0.0, float(n @ light))
        if n[1] > 0.5:
            lam = max(lam, 0.95)
        return np.clip(col * lam, 0, 255)

    def raster(q, blend):
        pts, n, col, a = q
        P = pts - eye
        cz = P @ fwd
        if np.any(cz < 0.05):
            return
        if ortho:
            if float(n @ fwd) >= 0:
                return
            sx = W / 2 + f * (P @ right)
            sy = H / 2 - f * (P @ up)
            depth = cz
        else:
            if float(n @ (pts[0] - eye)) >= 0:
                return
            sx = W / 2 + f * (P @ right) / cz
            sy = H / 2 - f * (P @ up) / cz
            depth = cz
        c = shade(n, col)
        for tri in ((0, 1, 2), (0, 2, 3)):
            xs, ys, zs = sx[list(tri)], sy[list(tri)], depth[list(tri)]
            x0, x1 = int(max(0, math.floor(xs.min()))), int(min(W - 1, math.ceil(xs.max())))
            y0, y1 = int(max(0, math.floor(ys.min()))), int(min(H - 1, math.ceil(ys.max())))
            if x0 > x1 or y0 > y1:
                continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            d = (ys[1] - ys[2]) * (xs[0] - xs[2]) + (xs[2] - xs[1]) * (ys[0] - ys[2])
            if abs(d) < 1e-9:
                continue
            l0 = ((ys[1] - ys[2]) * (gx - xs[2]) + (xs[2] - xs[1]) * (gy - ys[2])) / d
            l1 = ((ys[2] - ys[0]) * (gx - xs[2]) + (xs[0] - xs[2]) * (gy - ys[2])) / d
            l2 = 1 - l0 - l1
            inside = (l0 >= -1e-6) & (l1 >= -1e-6) & (l2 >= -1e-6)
            if not inside.any():
                continue
            if ortho:
                z = l0 * zs[0] + l1 * zs[1] + l2 * zs[2]
            else:
                iz = l0 / zs[0] + l1 / zs[1] + l2 / zs[2]
                z = 1 / np.where(iz > 0, iz, 1e-9)
            sub = zbuf[y0:y1 + 1, x0:x1 + 1]
            hit = inside & (z < sub - 1e-5)
            if not hit.any():
                continue
            region = img[y0:y1 + 1, x0:x1 + 1]
            ar = alpha[y0:y1 + 1, x0:x1 + 1]
            if blend:
                region[hit] = region[hit] * (1 - a) + c * a
            else:
                region[hit] = c
                sub[hit] = z[hit]
                ar[hit] = 1

    opaque = [q for q in quads if q[3] >= 1]
    clear = [q for q in quads if q[3] < 1]
    for q in opaque:
        raster(q, False)
    zf = np.where(np.isinf(zbuf), 1e6, zbuf)
    edge = np.zeros((H, W), dtype=bool)
    thr = 0.012 * np.minimum(zf[:, 1:], zf[:, :-1]) + 0.08
    edge[:, 1:] |= np.abs(zf[:, 1:] - zf[:, :-1]) > thr
    thr = 0.012 * np.minimum(zf[1:, :], zf[:-1, :]) + 0.08
    edge[1:, :] |= np.abs(zf[1:, :] - zf[:-1, :]) > thr
    if ss > 1:
        edge = np.maximum.reduce([edge, np.roll(edge, 1, 0), np.roll(edge, 1, 1)])
    dark = edge & ~np.isinf(zbuf)
    img[dark] *= 0.55
    alpha[edge & np.isinf(zbuf)] = np.maximum(alpha[edge & np.isinf(zbuf)], 0)
    clear.sort(key=lambda q: -float(np.mean(q[0] - eye, axis=0) @ fwd))
    for q in clear:
        raster(q, True)
    out = np.concatenate([img, alpha[..., None] * 255], axis=2).astype(np.uint8)
    im = Image.fromarray(out, "RGBA" if not bg else "RGBA")
    if ss > 1:
        im = im.resize((W // ss, H // ss), Image.LANCZOS)
    if bg:
        im = im.convert("RGB")
    im.save(out_path)
    if not quiet:
        print(out_path, im.size, len(quads), "quads")


def main():
    with open(sys.argv[1], encoding="utf-8") as f:
        scene = json.load(f)
    render(scene, sys.argv[2], quiet=False)


if __name__ == "__main__":
    main()
