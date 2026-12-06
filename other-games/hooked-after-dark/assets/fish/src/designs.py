"""Shared design helpers for the fish. Head toward -Y, up +Z. Units are arbitrary; finalize() normalizes length to 4."""
import math, random
import numpy as np
from mathutils import Vector, Matrix
from fishlib import *
import texlib as T
from texlib import sstep


# ---------------------------------------------------------------- common bits
def smile(B, pts, r=0.05, color='chocolate', lip=None):
    """Mouth line; with lip= a plump lipped mouth (crease + upper/lower lips)."""
    if lip is not None:
        return lips(B, pts, r, lip=lip, inner=color)
    return B.add(tube(pts, r, seg=10, res=4), color, label='mouth')


def eye_on(B, body, origin, ray_dir, r, out_dir=None, sink=0.42, mirror=True, **kw):
    """Cast a ray at the body, sink the eye ball into the surface. Mirrors to -X when mirror."""
    for sx in ((1, -1) if mirror else (1,)):
        o = Vector(origin); rd = Vector(ray_dir)
        o.x *= sx; rd.x *= sx
        loc, nrm = B.surf(body, o, rd)
        if out_dir is not None:
            d = Vector(out_dir); d.x *= sx
        else:
            d = nrm
        k = dict(kw)
        if 'look_off' in k and sx < 0:
            k['look_off'] = (-k['look_off'][0], k['look_off'][1])
        if 'lid_roll' in k and sx < 0:
            k['lid_roll'] = -k['lid_roll']
        eye(B, loc - nrm * r * sink, d, r, **k)


def sc(outline, sx, sy=None, ox=0.0, oy=0.0):
    sy = sx if sy is None else sy
    return [(u * sx + ox, v * sy + oy) for u, v in outline]


FORK = [(0, -0.25), (0.5, -0.5), (1.0, -0.95), (0.88, -0.35), (0.72, 0), (0.88, 0.35), (1.0, 0.95), (0.5, 0.5), (0, 0.25)]
FAN = [(0, -0.2), (0.6, -0.8), (1.1, -0.9), (1.32, -0.45), (1.38, 0), (1.32, 0.45), (1.1, 0.9), (0.6, 0.8), (0, 0.2)]
CRESCENT = [(0, -0.15), (0.35, -0.45), (0.95, -1.25), (0.72, -0.5), (0.58, 0), (0.72, 0.5), (0.95, 1.25), (0.35, 0.45), (0, 0.15)]


def side_fin_pair(B, root, fin_dir, normal, outline, thick, color, **kw):
    m = look(root, normal, up=fin_dir)
    fin(B, outline, thick, color, m, **kw)
    fin(B, outline, thick, color, MIRROR_X @ m, **kw)


PECT = [(-0.18, 0.0), (0.18, 0.0), (0.32, 0.5), (0.22, 0.95), (0.0, 1.05), (-0.2, 0.8), (-0.24, 0.35)]


def pect(B, root, s, color, thick=0.1, out=0.7, droop=-0.35, outline=None, nrm=(1.0, -0.2, 0.9), **kw):
    fd = Vector((out, 1.0, droop)).normalized()
    side_fin_pair(B, root, fd, Vector(nrm), sc(outline or PECT, s), thick, color, **kw)


def wrap_curve(B, body, side_pts, front_z, inset=0.0, front=True):
    right = surface_points(B, body, [(6, y, z) for y, z in side_pts], (-1, 0, 0), inset)
    mid = surface_points(B, body, [(0, -10, front_z)], (0, 1, 0), inset) if front else []
    left = [(-x, y, z) for x, y, z in reversed(right)]
    return right + mid + left


def body_loft(B, ctrl, color, n=24, res=4, rfn=None, sub=2, tw=1.0):
    """Organic body: coarse Catmull-Rom cage lofted from control sections + subdivision surface."""
    full = [tuple(list(c) + [0, 0, 2][len(c) - 3:]) if len(c) < 6 else tuple(c) for c in ctrl]
    secs = catmull(full, max(1, int(round(res / 2))))
    nc = max(8, int(round(n * 0.5 * Q[0])))
    if sub:
        return B.add(loft(secs, nc, rfn=rfn, scale_n=False), color, sub=sub, tw=tw, label='body')
    return B.add(loft(sections_smooth(ctrl, res), n, rfn=rfn), color, tw=tw, label='body')


def yz_fin(B, outline, thick, color, loc, rx=0.0, s=1.0, smooth_pts=True, **kw):
    """Fin drawn in side view (u=back, v=up) at loc, tilted about X by rx degrees."""
    return fin(B, sc(outline, s), thick, color, M(loc, (rx, 0, 0)) @ plane_yz(), smooth_pts=smooth_pts, **kw)


def toast_slice(B, mat, thick=0.52, s=1.0, pores=8, seed=3, crumb='bread', crust_key='crust'):
    out = [(-1.25, -1.1), (0.0, -1.12), (1.25, -1.1), (1.32, -0.2), (1.3, 0.35), (1.5, 0.72), (1.45, 1.1),
           (1.1, 1.32), (0.5, 1.3), (0.0, 1.2), (-0.5, 1.3), (-1.1, 1.32), (-1.45, 1.1), (-1.5, 0.72),
           (-1.3, 0.35), (-1.32, -0.2)]
    o = smooth_outline(sc(out, s), 3)
    m = mat @ plane_yz()
    B.add(prism(o, thick), crust_key, m,
          mods=[('BEVEL', dict(width=0.13 * s, segments=q(4, 2), limit_method='ANGLE', angle_limit=math.radians(50)))],
          label='crust')
    # bread face sits slightly proud inside the crust lip, softly domed
    B.add(prism(offset_outline(o, 0.16 * s), thick + 0.06 * s), crumb, m,
          mods=[('BEVEL', dict(width=0.035 * s, segments=q(3, 2), limit_method='ANGLE', angle_limit=math.radians(50)))],
          label='bread')
    rnd = random.Random(seed)
    for k in range(pores):
        u, v = rnd.uniform(-0.8, 0.9) * s, rnd.uniform(-0.8, 0.9) * s
        for sx in (1, -1):
            B.add(ellipsoid((0.07 * s, 0.05 * s, 0.02 * s), 8, 4), 'tan',
                  mat @ look((sx * (thick / 2 + 0.03 * s), u, v), (sx, 0, 0)), label='pore')


def tsurf(B, idx, x, y, z_from=8.0):
    return B.surf(idx, (x, y, z_from), (0, 0, -1))


def grid_slab(nx, ny, sx, sy, t):
    nx, ny = q(nx, 4), q(ny, 4)
    verts, faces = [], []

    def vid(i, j, k):
        return k * (nx + 1) * (ny + 1) + j * (nx + 1) + i
    for k, z in enumerate((-t / 2, t / 2)):
        for j in range(ny + 1):
            for i in range(nx + 1):
                verts.append((-sx / 2 + sx * i / nx, -sy / 2 + sy * j / ny, z))
    for k in (0, 1):
        for j in range(ny):
            for i in range(nx):
                f = (vid(i, j, k), vid(i + 1, j, k), vid(i + 1, j + 1, k), vid(i, j + 1, k))
                faces.append(f if k else tuple(reversed(f)))
    ring = [(i, 0) for i in range(nx)] + [(nx, j) for j in range(ny)] + \
           [(i, ny) for i in range(nx, 0, -1)] + [(0, j) for j in range(ny, 0, -1)]
    for a in range(len(ring)):
        i0, j0 = ring[a]
        i1, j1 = ring[(a + 1) % len(ring)]
        faces.append((vid(i0, j0, 0), vid(i1, j1, 0), vid(i1, j1, 1), vid(i0, j0, 1)))
    return verts, faces


def deform_geo(geo, fn):
    verts, faces = geo
    return [tuple(fn(Vector(v))) for v in verts], faces


def rrect(hx, hy, rc, n=5):
    pts = []
    for cx, cy, a0 in ((hx - rc, -hy + rc, -90), (hx - rc, hy - rc, 0), (-hx + rc, hy - rc, 90), (-hx + rc, -hy + rc, 180)):
        for k in range(n + 1):
            a = math.radians(a0 + 90 * k / n)
            pts.append((cx + rc * math.cos(a), cy + rc * math.sin(a)))
    return pts


def rcyl_geo(r, h, seg=12):
    return cylinder(r, h, seg)


# ---------------------------------------------------------------- paint helpers
def zsplit(top, belly, z0, amp=0.0, freq=9.0, soft=0.06, **kw):
    """Fish skin painter: belly/back split at z0 + amp*sin(freq*y)."""
    return lambda X: T.skin(X, top, belly, lambda X: z0 + amp * np.sin(X.y * freq), soft=soft, **kw)


def key(k):
    return T.M_(k)
