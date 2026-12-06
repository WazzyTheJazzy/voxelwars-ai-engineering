"""Nature + pond dressing (HD, still cheap: <= 3k tris each because they are instanced a lot).

Smooth-shaded organic shapes, real baked textures: bark, needle/leaf clusters, rock noise with moss.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *


def remesh(o, voxel):
    m = o.modifiers.new('rm', 'REMESH')
    m.mode = 'VOXEL'; m.voxel_size = voxel
    return apply_mods(o)


def smooth(o, factor=0.5, it=4):
    m = o.modifiers.new('sm', 'SMOOTH')
    m.factor = factor; m.iterations = it
    return apply_mods(o)


def decimate_to(o, tris):
    cur = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if cur > tris:
        decimate(o, tris / cur)
    return o


def union_all(objs):
    base = objs[0]
    for o in objs[1:]:
        m = base.modifiers.new('u', 'BOOLEAN'); m.operation = 'UNION'; m.object = o; m.solver = 'EXACT'
        apply_mods(base)
        bpy.data.objects.remove(o, do_unlink=True)
    return base


def blob(r, loc, sub=3, amt=0.25, sc=0.6, seed=0):
    o = ico(r, loc=(0, 0, 0), sub=sub)
    jitter(o, amt * (min(r) if hasattr(r, '__len__') else r), sc, seed=seed)
    return xf(o, loc=loc)


def lumpy(o, amp, scale, seed=0):
    off = Vector((seed * 5.3, seed * 2.1, seed * 3.7))
    return displace_normal(o, lambda p, n: amp * noise.fractal(p * scale + off, 0.6, 2.0, 3))


# ------------------------------------------------------------------ trees
def pine_tier(r, h, z, seg=14, seed=0, twist=0):
    """Drooping, jagged needle tier: apex -> 3 rings -> star rim, with a concave underside."""
    bm = bmesh.new()
    apex = bm.verts.new((0, 0, z + h))
    n = seg * 2
    rings = []
    for j, (fr, fz) in enumerate(((0.3, 0.72), (0.62, 0.38), (1.0, 0.0))):
        ring = []
        for k in range(n):
            a = 2 * math.pi * k / n + D(twist)
            jag = 1.0 if k % 2 == 0 else (0.86 if j < 2 else 0.72)
            rr = r * fr * jag
            zz = z + h * fz + (h * 0.1 if (k % 2 and j == 2) else 0) - (h * 0.05 * fr if j == 1 else 0)
            ring.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), zz)))
        rings.append(ring)
    under = []
    for k in range(n):
        a = 2 * math.pi * k / n + D(twist)
        under.append(bm.verts.new((r * 0.45 * math.cos(a), r * 0.45 * math.sin(a), z + h * 0.18)))
    uc = bm.verts.new((0, 0, z + h * 0.3))
    for k in range(n):
        k1 = (k + 1) % n
        bm.faces.new((rings[0][k], rings[0][k1], apex))
        for j in range(2):
            bm.faces.new((rings[j + 1][k], rings[j + 1][k1], rings[j][k1], rings[j][k]))
        bm.faces.new((rings[2][k1], rings[2][k], under[k], under[k1]))
        bm.faces.new((under[k1], under[k], uc))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, 'dark_green:needles')
    jitter(o, 0.22, 0.5, seed=seed, axes=(1, 1, 0.6))
    return o


def tree_pine():
    parts = []
    trunk = lathe([(0, 0), (1.0, 0), (0.88, 0.6), (0.7, 2.0), (0.55, 7.5), (0, 7.5)], seg=12, color='bark', bevel=0)
    jitter(trunk, 0.06, 1.2, seed=1)
    parts.append(trunk)
    for k in range(5):
        a = D(20 + 72 * k)
        P = smooth_path([(math.cos(a) * 0.4, math.sin(a) * 0.4, 1.0), (math.cos(a) * 1.0, math.sin(a) * 1.0, 0.35),
                         (math.cos(a) * 1.6, math.sin(a) * 1.6, 0.0)], 2)
        parts.append(tube(P, [0.45, 0.38, 0.3, 0.22, 0.12], color='bark', sides=6))
    tiers = [(4.0, 7.0, 3.4), (3.2, 6.4, 8.0), (2.3, 5.8, 12.2), (1.4, 5.6, 16.4)]
    for i, (r, h, z) in enumerate(tiers):
        sg = 16 if i < 2 else 12
        parts.append(pine_tier(r, h, z, seg=sg, seed=i + 3, twist=i * 13))
        # inner, offset layer of boughs -> fuller, layered silhouette
        parts.append(pine_tier(r * 0.82, h * 0.85, z + h * 0.2, seg=sg, seed=i + 13, twist=i * 13 + 180 / (2 * sg)))
    return finalize('Tree_Pine', parts)


def tree_round():
    parts = []
    trunk = tube(smooth_path([(0, 0, 0), (0.1, 0.0, 3.0), (-0.2, 0.1, 6.0), (0.0, 0.0, 9.0)], 3),
                 [1.25, 1.1, 1.0, 0.95, 0.9, 0.85, 0.8, 0.75, 0.7, 0.65], color='bark', sides=10)
    jitter(trunk, 0.06, 1.0, seed=2)
    parts.append(trunk)
    parts.append(tube(smooth_path([(0, 0, 5.0), (1.8, 0.5, 7.4), (2.8, 0.8, 9.0)], 2), [0.5, 0.45, 0.4, 0.35, 0.3],
                      color='bark', sides=7))
    parts.append(tube(smooth_path([(0, 0, 5.8), (-1.6, -0.9, 7.8), (-2.6, -1.2, 9.2)], 2), [0.45, 0.4, 0.35, 0.3, 0.25],
                      color='bark', sides=7))
    for k in range(5):
        a = D(20 + 72 * k)
        P = smooth_path([(math.cos(a) * 0.5, math.sin(a) * 0.5, 1.0), (math.cos(a) * 1.2, math.sin(a) * 1.2, 0.3),
                         (math.cos(a) * 1.9, math.sin(a) * 1.9, 0.0)], 2)
        parts.append(tube(P, [0.5, 0.42, 0.33, 0.25, 0.15], color='bark', sides=6))
    lumps = [((4.6, 4.6, 3.8), (0, 0, 12.0)), ((3.4, 3.4, 3.0), (3.0, 1.2, 10.4)),
             ((3.2, 3.2, 2.8), (-2.9, -1.4, 10.6)), ((3.0, 3.0, 2.8), (-0.8, 2.9, 11.2)),
             ((3.0, 3.0, 2.6), (1.0, -3.0, 10.8)), ((3.0, 3.0, 2.8), (0.4, 0.2, 15.0))]
    blobs = [blob(r, loc, sub=3, amt=0.12, sc=0.5, seed=i) for i, (r, loc) in enumerate(lumps)]
    can = union_all(blobs)
    remesh(can, 0.35)
    smooth(can, 0.5, 3)
    lumpy(can, 0.35, 0.7, seed=4)
    decimate_to(can, 1900)
    recolor(can, 'green:canopy')
    parts.append(can)
    return finalize('Tree_Round', parts)


def bush():
    parts = []
    lumps = [((2.2, 2.2, 1.9), (0, 0, 1.9)), ((1.6, 1.6, 1.4), (1.6, 0.6, 1.4)), ((1.5, 1.5, 1.3), (-1.6, -0.5, 1.3)),
             ((1.4, 1.4, 1.3), (0.2, -1.6, 1.3)), ((1.4, 1.4, 1.2), (-0.4, 1.7, 1.3))]
    blobs = [blob(r, loc, sub=3, amt=0.12, sc=0.7, seed=i + 10) for i, (r, loc) in enumerate(lumps)]
    b = union_all(blobs)
    remesh(b, 0.18)
    smooth(b, 0.5, 3)
    lumpy(b, 0.2, 1.4, seed=3)
    lumpy(b, 0.05, 3.5, seed=8)
    smooth(b, 0.4, 1)
    warp(b, lambda p: Vector((p.x, p.y, max(p.z, 0.15))))
    decimate_to(b, 1850)
    recolor(b, 'green:canopy')
    parts.append(b)
    random.seed(3)
    for k in range(7):
        a = D(k * 52 + 10)
        rr = [1.9, 2.4, 1.2, 2.6, 1.6, 0.6, 2.0][k]
        z = 3.65 - rr * 0.6
        p = Vector((math.cos(a) * rr, math.sin(a) * rr, z))
        col = 'pink' if k % 2 else 'white'
        for j in range(5):
            aa = D(j * 72 + k * 13)
            parts.append(sphere((0.2, 0.12, 0.05), loc=p + Vector((math.cos(aa) * 0.17, math.sin(aa) * 0.17, 0.12)),
                                rot=(0, 0, math.degrees(aa)), color=col, seg=6, rings=3))
        parts.append(sphere(0.11, loc=p + Vector((0, 0, 0.17)), color='yellow', seg=6, rings=4))
    return finalize('Bush', parts)


# ------------------------------------------------------------------ rocks
def rock(name, r, seed, extra=(), tris=2400, target=None):
    parts = []
    rs = [(r, (0, 0, 0))] + list(extra)
    bl = []
    for i, (rr, loc) in enumerate(rs):
        o = ico(rr, loc=(0, 0, 0), sub=4)
        jitter(o, 0.26 * min(rr), 0.35, seed=seed + i)
        jitter(o, 0.06 * min(rr), 1.4, seed=seed + 7 + i)
        xf(o, loc=loc)
        bl.append(o)
    o = union_all(bl) if len(bl) > 1 else bl[0]
    remesh(o, max(0.08, min(r) * 0.07))
    # chunky facets: clamp the blob by random cutting planes (rock = intersection of half-spaces)
    rnd = random.Random(seed)
    xs = [v.co for v in o.data.vertices]
    ctr = sum(xs, Vector()) / len(xs)
    planes = []
    for i in range(26):
        n = Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 0.8))).normalized()
        dmax = max((v - ctr).dot(n) for v in xs)
        planes.append((n, dmax * rnd.uniform(0.86, 0.95)))
    for v in o.data.vertices:
        p = v.co.copy()
        for n, d in planes:
            e = (p - ctr).dot(n) - d
            if e > 0:
                p -= n * e
        v.co = p
    o.data.update()
    smooth(o, 0.4, 1)
    # chunky planar facets: blend toward a coarse quantised version + crack noise
    off = Vector((seed, seed * 2, 0))
    displace_normal(o, lambda p, n: 0.08 * min(r) * noise.fractal(p * 1.2 + off, 0.7, 2.0, 4)
                    - 0.05 * min(r) * (1 - abs(noise.noise(p * 0.8 + off))) ** 4)
    zmin = min(v.co.z for v in o.data.vertices)
    warp(o, lambda p: Vector((p.x, p.y, max(p.z, zmin + 0.5 * r[2]))))
    decimate_to(o, tris)
    if target:   # keep the original footprint (roblox x, y, z)
        xs = [v.co for v in o.data.vertices]
        mn = Vector([min(p[i] for p in xs) for i in range(3)]); mx = Vector([max(p[i] for p in xs) for i in range(3)])
        sc = Vector((target[0] / (mx.x - mn.x), target[2] / (mx.y - mn.y), target[1] / (mx.z - mn.z)))
        warp(o, lambda p: Vector((p.x * sc.x, p.y * sc.y, p.z * sc.z)))
    recolor(o, 'gray:rock')
    parts.append(o)
    return finalize(name, parts, smooth=60)


def rock_a():
    return rock('Rock_A', (2.6, 2.3, 2.4), 1, extra=[((1.7, 1.6, 1.5), (2.0, 0.9, -0.7))], target=(6.65, 3.43, 5.4))


def rock_b():
    return rock('Rock_B', (3.6, 3.0, 3.0), 5,
                extra=[((2.2, 2.0, 1.9), (2.6, 0.9, -0.6)), ((1.7, 1.5, 1.4), (-2.7, -0.7, -1.0))], tris=2800,
                target=(9.14, 4.61, 6.64))


def rock_c():
    return rock('Rock_C', (1.75, 1.55, 1.8), 9, tris=1800, target=(3.36, 2.92, 2.92))


# ------------------------------------------------------------------ reeds / cattails
def blade(base, ang, lean, h, w, color, bend=0.35, n=6):
    """Flat, V-folded tapered grass blade curving outward."""
    a = D(ang)
    d = Vector((math.cos(a), math.sin(a), 0))
    side = Vector((-d.y, d.x, 0))
    bm = bmesh.new()
    rows = []
    for i in range(n + 1):
        f = i / n
        out = lean * f + bend * f * f * h * 0.25
        c = Vector(base) + d * out + Vector((0, 0, h * f - bend * f * f * h * 0.08))
        ww = w * (1 - f) ** 0.7 if i < n else 0.0
        fold = d * (-0.25 * ww)
        rows.append((bm.verts.new(c - side * ww), bm.verts.new(c + fold), bm.verts.new(c + side * ww)))
    for i in range(n):
        a0, a1 = rows[i], rows[i + 1]
        bm.faces.new((a0[0], a1[0], a1[1], a0[1]))
        bm.faces.new((a0[1], a1[1], a1[2], a0[2]))
    o = from_bm(bm, color)
    return o


def mound(r, z, color='dirt:mud'):
    m = sphere((r, r, 0.35), loc=(0, 0, z), color=color, seg=14, rings=6)
    lumpy(m, 0.06, 2.0, seed=2)
    return m


def reeds():
    parts = []
    random.seed(7)
    cols = ['green', 'dark_green', 'olive', 'green', 'lime', 'moss']
    for k in range(22):
        a = random.uniform(0, 360)
        rr = random.uniform(0, 0.8)
        base = (math.cos(D(a)) * rr, math.sin(D(a)) * rr, 0)
        h = random.uniform(3.4, 5.8)
        parts.append(blade(base, a + random.uniform(-30, 30), random.uniform(0.3, 0.9), h,
                           random.uniform(0.14, 0.22), cols[k % len(cols)] + ':blade', bend=random.uniform(0.2, 0.5)))
    parts.append(mound(1.4, 0.05))
    return finalize('Reeds', parts, smooth=80)


def cattails():
    parts = []
    random.seed(12)
    heads = [(0.0, 0.0, 5.0, 0), (0.6, 0.35, 4.4, 30), (-0.55, 0.4, 4.0, -20), (0.2, -0.6, 4.7, 10), (-0.4, -0.45, 3.6, -40)]
    for i, (x, y, h, lean) in enumerate(heads):
        d = Vector((x, y, 0)).normalized() if (x or y) else Vector((0, 0, 0))
        top = Vector((x, y, 0)) + d * (h * 0.12) + Vector((0, 0, h))
        mid = Vector((x, y, 0)) + d * (h * 0.04) + Vector((0, 0, h * 0.5))
        parts.append(tube(smooth_path([(x * 0.3, y * 0.3, 0), mid, top], 3), 0.055, color='olive:blade', sides=6))
        ax = (top - mid).normalized()
        hd = top - Vector((0, 0, 0.95))
        P = [hd + ax * t for t in (0.0, 0.06, 0.2, 0.45, 0.7, 0.86, 0.95)]
        parts.append(tube(P, [0.06, 0.16, 0.22, 0.235, 0.22, 0.15, 0.06], color='chocolate:fuzz', sides=12))
        parts.append(tube([top - ax * 0.05, top + ax * 0.25, top + ax * 0.5], [0.035, 0.022, 0.0], color='olive:blade',
                          sides=5))
    for k in range(11):
        a = random.uniform(0, 360)
        parts.append(blade((math.cos(D(a)) * 0.3, math.sin(D(a)) * 0.3, 0), a, random.uniform(0.3, 0.8),
                           random.uniform(2.4, 4.2), 0.15, ['green', 'dark_green', 'olive'][k % 3] + ':blade',
                           bend=0.6))
    parts.append(mound(0.9, 0.05))
    return finalize('Cattails', parts, smooth=80)


# ------------------------------------------------------------------ pond
def lilypad():
    parts = []
    seg = 40
    notch = 32
    R = 2.0
    bm = bmesh.new()
    a0, a1 = D(notch / 2), D(360 - notch / 2)
    rings_r = (0.0, 0.35, 0.7, 0.92, 1.0)
    top = 0.17
    vt = []
    for j, fr in enumerate(rings_r):
        row = []
        for k in range(seg + 1):
            a = a0 + (a1 - a0) * k / seg
            r = R * fr * (1 + 0.03 * math.sin(k * 2.3))
            z = top - 0.04 * fr + (0.06 if j == len(rings_r) - 1 else 0.0)   # rim curls up
            if fr == 0:
                row.append(bm.verts.new((0.15, 0, top)))
                break
            row.append(bm.verts.new((0.15 * (1 - fr) + r * math.cos(a), r * math.sin(a), z)))
        vt.append(row)
    vb = [bm.verts.new((v.co.x, v.co.y, 0.0)) for v in vt[-1]]
    for j in range(1, len(rings_r)):
        for k in range(seg):
            if j == 1:
                bm.faces.new((vt[0][0], vt[1][k], vt[1][k + 1]))
            else:
                bm.faces.new((vt[j - 1][k], vt[j][k], vt[j][k + 1], vt[j - 1][k + 1]))
    for k in range(seg):
        bm.faces.new((vt[-1][k + 1], vt[-1][k], vb[k], vb[k + 1]))
    # underside fan + notch walls
    cb = bm.verts.new((0.15, 0, 0.0))
    for k in range(seg):
        bm.faces.new((cb, vb[k + 1], vb[k]))
    for side in (0, seg):
        chain = [vt[0][0]] + [vt[j][side] for j in range(1, len(rings_r))]
        poly = chain + [vb[side], cb]
        bm.faces.new(poly if side == 0 else list(reversed(poly)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, 'green:pad')
    parts.append(o)
    for k in range(9):
        a = D(30 + k * 37.5)
        P = smooth_path([(0.15, 0, top + 0.005), (0.15 + math.cos(a) * 0.9, math.sin(a) * 0.9, top - 0.015),
                         (0.15 + math.cos(a) * 1.75, math.sin(a) * 1.75, top - 0.03)], 2)
        parts.append(tube(P, [0.045, 0.04, 0.032, 0.022, 0.0], color='lime:pad', sides=4, flat=(1.0, 0.4)))
    return finalize('LilyPad', parts, smooth=70)


def petal(length, width, ang, tilt, z, color, nl=5, nw=4, th=0.045):
    """Thin cupped petal (closed shell): tapered grid, concave across, tip curled up."""
    bm = bmesh.new()
    top, bot = [], []
    for i in range(nl + 1):
        f = i / nl
        half = width * 0.5 * max(0.0, 1 - ((f - 0.42) / 0.62) ** 2) ** 0.5 + width * 0.04
        rt, rb = [], []
        for j in range(nw + 1):
            u = -1 + 2 * j / nw
            x = u * half
            yy = -(f ** 2) * length * 0.25 + (u ** 2) * half * 0.6
            rt.append(bm.verts.new((x, yy - th / 2, f * length)))
            rb.append(bm.verts.new((x, yy + th / 2, f * length)))
        top.append(rt); bot.append(rb)
    for i in range(nl):
        for j in range(nw):
            bm.faces.new((top[i][j], top[i][j + 1], top[i + 1][j + 1], top[i + 1][j]))
            bm.faces.new((bot[i][j], bot[i + 1][j], bot[i + 1][j + 1], bot[i][j + 1]))
    for i in range(nl):
        for j in (0, nw):
            bm.faces.new((top[i][j], top[i + 1][j], bot[i + 1][j], bot[i][j]))
    for i in (0, nl):
        for j in range(nw):
            bm.faces.new((top[i][j], bot[i][j], bot[i][j + 1], top[i][j + 1]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p = from_bm(bm, color)
    p.data.transform(Matrix.Translation((0, 0, z)) @ Matrix.Rotation(D(ang), 4, 'Z') @
                     Matrix.Rotation(D(-(90 - tilt)), 4, 'X'))
    return p


def lilyflower():
    parts = []
    for k in range(8):
        parts.append(petal(0.78, 0.38, k * 45, 28, 0.1, 'pink:petal'))
    for k in range(6):
        parts.append(petal(0.6, 0.32, k * 60 + 22, 55, 0.2, ('hot_pink' if k % 2 else 'pink') + ':petal'))
    for k in range(5):
        parts.append(petal(0.42, 0.26, k * 72 + 10, 72, 0.3, 'white:petal'))
    parts.append(cyl(0.2, 0.25, loc=(0, 0, 0.45), color='yellow', seg=14))
    for k in range(9):
        a = D(k * 40)
        parts.append(tube([(math.cos(a) * 0.12, math.sin(a) * 0.12, 0.5), (math.cos(a) * 0.17, math.sin(a) * 0.17, 0.66)],
                          [0.02, 0.012], color='gold', sides=4))
        parts.append(sphere(0.025, loc=(math.cos(a) * 0.17, math.sin(a) * 0.17, 0.67), color='orange', seg=6, rings=4))
    parts.append(lathe([(0, 0.0), (0.35, 0.02), (0.42, 0.18), (0, 0.22)], seg=14, color='dark_green', bevel=0))
    for p in parts:
        xf(p, scale=(1.24, 1.24, 1.5))
    return finalize('LilyFlower', parts, smooth=70)


def log():
    parts = []
    L, r = 10.0, 1.0
    body = tube(smooth_path([(-L / 2 + 0.05, 0, 0), (-2, 0, 0.05), (1.5, 0, -0.02), (L / 2 - 0.05, 0, 0)], 3),
                [0.95, 0.97, 0.99, 1.0, 1.0, 0.99, 0.98, 0.97, 0.95, 0.93], color='bark', sides=16, cap=False)
    jitter(body, 0.07, 1.2, seed=2)
    parts.append(body)
    for s in (-1, 1):
        x = s * (L / 2 - 0.05)
        cap = cyl(0.93, 0.14, loc=(x + s * 0.02, 0, 0), rot=(0, 90, 0), color='wood_light:endgrain', seg=16, bevel=0.03)
        parts.append(cap)
    for (x, y, sx, sy) in [(-2.6, 0.1, 1.6, 0.8), (1.2, -0.2, 2.1, 0.75), (3.6, 0.15, 0.9, 0.6)]:
        m = sphere((sx, sy, 0.3), loc=(x, y, 0.84), color='moss:mossy', seg=14, rings=6)
        lumpy(m, 0.07, 2.0, seed=int(x * 10))
        parts.append(m)
    parts.append(tube(smooth_path([(0.5, 0.45, 0.6), (0.62, 0.6, 0.85), (0.75, 0.75, 1.05)], 2), [0.3, 0.26, 0.23, 0.21, 0.2],
                      color='bark', sides=8))
    parts.append(cyl(0.19, 0.05, loc=(0.75, 0.75, 1.05), rot=(-35, 0, 30), color='wood_light:endgrain', seg=10))
    for (x, y, h) in [(-0.6, -0.55, 0.3), (-0.2, -0.75, 0.22), (-0.35, -0.4, 0.18)]:
        parts.append(cyl(0.06, h, loc=(x, y, 0.82 + h / 2), color='cream', seg=8))
        parts.append(lathe([(0, 0.0), (0.24 * h / 0.3, 0.0), (0.2 * h / 0.3, 0.08), (0.1 * h / 0.3, 0.15), (0, 0.17)],
                           seg=12, color='red:shroom', loc=(x, y, 0.82 + h), bevel=0))
    return finalize('Log', parts)


def buoy():
    parts = []
    prof = [(0, 0.0), (0.7, 0.0), (1.15, 0.35), (1.25, 0.8), (1.15, 1.3), (0.8, 1.7), (0.55, 1.85), (0, 1.9)]
    cols = ['red:paint', 'red:paint', 'white:paint', 'white:paint', 'red:paint', 'red:paint', 'red:paint']
    parts.append(lathe(prof, seg=16, colors=cols))
    parts.append(torus(1.22, 0.1, loc=(0, 0, 0.8), color='dark_gray', seg=16, sides=6))
    for k in range(8):
        a = D(k * 45)
        parts.append(sphere(0.05, loc=(math.cos(a) * 1.27, math.sin(a) * 1.27, 0.8), color='steel', seg=8, rings=4))
    mast = lathe([(0, 1.8), (0.16, 1.8), (0.16, 2.5), (0.14, 3.2), (0.14, 3.9), (0.12, 4.6), (0, 4.6)], seg=8,
                 colors=['white:paint', 'white:paint', 'red:paint', 'white:paint', 'red:paint', 'red:paint'])
    parts.append(mast)
    parts.append(cyl(0.22, 0.32, loc=(0, 0, 4.72), color='glow_yellow', seg=8))
    for k in range(4):
        a = D(45 + k * 90)
        parts.append(cyl(0.025, 0.32, loc=(math.cos(a) * 0.235, math.sin(a) * 0.235, 4.72), color='dark_gray', seg=4,
                         bevel=0))
    parts.append(lathe([(0, 4.86), (0.3, 4.86), (0.2, 5.0), (0, 5.0)], seg=8, color='dark_gray'))
    parts.append(cyl(0.28, 0.06, loc=(0, 0, 4.55), color='dark_gray', seg=8))
    # flat sign plate (front face toward -Y = roblox -Z): keep the exact face position/size from the contract
    parts.append(box(2.3, 0.1, 1.0, loc=(0, -0.24, 3.3), color='white', bevel=0.02))
    parts.append(box(2.42, 0.12, 1.12, loc=(0, -0.17, 3.3), color='dark_red:paint', bevel=0.035))
    parts.append(box(0.12, 0.12, 1.0, loc=(0, -0.1, 3.3), color='dark_gray'))
    return finalize('Buoy', parts)


BUILDERS = {
    'Tree_Pine': tree_pine, 'Tree_Round': tree_round, 'Bush': bush,
    'Rock_A': rock_a, 'Rock_B': rock_b, 'Rock_C': rock_c,
    'Reeds': reeds, 'Cattails': cattails, 'LilyPad': lilypad, 'LilyFlower': lilyflower,
    'Log': log, 'Buoy': buoy,
}
if __name__ == '__main__':
    run(BUILDERS)
