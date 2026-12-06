"""pose_check.py: the gap between a posed voxel rig's parts, measured the way the world-builder's play kit measures
it in Studio (world/d413-91-folk-play-kit.luau, T.gap): every pair of voxel boxes as oriented boxes, the largest
separation along the 15 separating axes; positive means apart by at least that much, negative means the boxes
overlap by that depth along the weakest axis.

    python -P pose_check.py <model.json> [--pose <json text or file>] [--pairs A:B,C:D] [--sweep <arm>]

--pose     joint rotations as rig_render.py takes them, e.g. '{"LeftShoulder": [["z", -60], ["x", 40]]}'
--pairs    the part pairs to measure (default: each arm part against Head and Hat)
--sweep    Left or Right: the closest approach of that UpperArm to the Head over a grid of shoulder raises (sideways
           z, forward x, twist y), and the worst pose
The rig is the model's own "rig" (pivot, parent, joint per part; pivots are rig-space x, y at z = 0).
"""
import itertools
import json
import math
import os
import sys

import numpy as np

ARMS = ["RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand"]


def rot(axis, deg):
    t = math.radians(deg)
    c, s = math.cos(t), math.sin(t)
    if axis == "x":
        return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    if axis == "y":
        return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def load(path):
    """The model and, per part, its boxes in rig space as (centres (n, 3), half sizes (n, 3))."""
    with open(path, encoding="utf-8") as f:
        m = json.load(f)
    vs, org = m["voxelSize"], np.array(m["origin"], dtype=np.float64)
    parts = {}
    for p in m["parts"]:
        off = np.array(p.get("offset", [0, 0, 0]))
        b = np.array([row[1:] for row in p["boxes"]], dtype=np.float64)
        lo = org + (off + b[:, :3]) * vs
        half = b[:, 3:] * vs / 2
        parts[p["name"]] = (lo + half, half)
    return m, parts


def world(rig, pose):
    P = rig["parts"]
    local = {}
    for name, info in P.items():
        R = np.eye(3)
        for ax, deg in pose.get(info.get("joint") or "", []):
            R = R @ rot(ax, deg)
        piv = np.array([info["pivot"][0], info["pivot"][1], 0.0])
        local[name] = (R, piv - R @ piv)
    out = {}

    def resolve(name):
        if name in out:
            return out[name]
        R, t = local[name]
        parent = P[name].get("parent")
        if parent and parent in P:
            pR, pt = resolve(parent)
            out[name] = (pR @ R, pR @ t + pt)
        else:
            out[name] = (R, t)
        return out[name]

    for name in P:
        resolve(name)
    return out


def axes_of(Ra, Rb):
    """The 15 separating axes of two box frames (their 3 + 3 face normals and the 9 edge cross products), unit,
    degenerate ones dropped."""
    ax = [Ra[:, i] for i in range(3)] + [Rb[:, i] for i in range(3)]
    ax += [np.cross(Ra[:, i], Rb[:, j]) for i in range(3) for j in range(3)]
    ax = np.array(ax)
    n = np.linalg.norm(ax, axis=1)
    return ax[n > 1e-5] / n[n > 1e-5, None]


def gap(parts, W, a, b):
    """(gap, box index in a, box index in b), 1-based as the kit prints them. Every box of part a against every box
    of part b whose centres are within 3.2 studs (the kit's filter), as oriented boxes in the parts' posed frames."""
    if a not in parts or b not in parts:
        return math.inf, 0, 0
    (ca, ha), (cb, hb) = parts[a], parts[b]
    Ra, ta = W[a]
    Rb, tb = W[b]
    wa = ca @ Ra.T + ta                                      # (n, 3) box centres in the world
    wb = cb @ Rb.T + tb                                      # (m, 3)
    ax = axes_of(Ra, Rb)                                     # (k, 3)
    ra = ha @ np.abs(Ra.T @ ax.T)                            # (n, k): each A box's radius along each axis
    rb = hb @ np.abs(Rb.T @ ax.T)                            # (m, k)
    t = wb[None, :, :] - wa[:, None, :]                      # (n, m, 3)
    proj = np.abs(t @ ax.T)                                  # (n, m, k)
    g = (proj - ra[:, None, :] - rb[None, :, :]).max(axis=2)  # (n, m): the SAT separation of each pair
    g[np.linalg.norm(t, axis=2) >= 3.2] = math.inf
    i, j = np.unravel_index(np.argmin(g), g.shape)
    return float(g[i, j]), int(i) + 1, int(j) + 1


def measure(path, pose, pairs=None):
    m, parts = load(path)
    W = world(m["rig"], pose)
    pairs = pairs or [(arm, other) for arm in ARMS for other in ("Head", "Hat")]
    return {f"{a}:{b}": gap(parts, W, a, b) for a, b in pairs}


def sweep(path, side, zs=None, xs=None, ys=None):
    """The UpperArm against the Head over shoulder raises; returns rows (z, x, y, gap, head box)."""
    m, parts = load(path)
    zs = zs if zs is not None else range(0, 181, 5)
    xs = xs if xs is not None else range(-40, 181, 10)
    ys = ys if ys is not None else (-30, 0, 30)
    sign = -1 if side == "Left" else 1  # a raise out to the side: z < 0 for the left arm, > 0 for the right
    rows = []
    for z, x, y in itertools.product(zs, xs, ys):
        pose = {side + "Shoulder": [["z", sign * z], ["x", x], ["y", y]]}
        W = world(m["rig"], pose)
        g, _, bj = gap(parts, W, side + "UpperArm", "Head")
        rows.append((z, x, y, g, bj))
    return rows


def main():
    path = sys.argv[1]
    args = sys.argv[2:]

    def opt(flag):
        return args[args.index(flag) + 1] if flag in args else None

    if opt("--sweep"):
        side = opt("--sweep")
        rows = sweep(path, side)
        worst = min(rows, key=lambda r: r[3])
        bad = [r for r in rows if r[3] < -1e-6]
        print(f"{os.path.basename(path)} {side}UpperArm vs Head over {len(rows)} shoulder poses: overlapping in {len(bad)}, "
              f"worst {worst[3]:.3f} at raise {worst[0]} forward {worst[1]} twist {worst[2]} (head box #{worst[4]})")
        return
    pose_s = opt("--pose") or "{}"
    pose = json.load(open(pose_s, encoding="utf-8")) if os.path.exists(pose_s) else json.loads(pose_s)
    pairs = None
    if opt("--pairs"):
        pairs = [tuple(p.split(":")) for p in opt("--pairs").split(",")]
    for k, (g, i, j) in measure(path, pose, pairs).items():
        print(f"{k:22s} {g:+.3f}  (boxes #{i} / #{j})")


if __name__ == "__main__":
    main()
