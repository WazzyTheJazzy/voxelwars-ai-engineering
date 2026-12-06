"""Shaft-wall layer decor (HD pass).  Scatter decor instanced dozens of times (Kelp, corals, mushrooms,
crystals) stays <= 3k tris; Bones and Anchor are medium props (4k-10k).
Kelp (Kelp Forest) | Coral_A, Coral_B (Twilight) | GlowMushroom, Anchor (Midnight)
Crystal_Abyss, Bones (Abyss) | Crystal_Rainbow (Brainrot Core).   Front = -Y, up = +Z."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *


def leaf(length, width, color, wav=0.0):
    """Flat blade in the XZ plane growing along +Z, thickness along Y."""
    n = 5
    left, right = [], []
    for i in range(1, n):
        t = i / n
        w = width * math.sin(math.pi * t) ** 0.8 * (1 - 0.25 * t)
        z = length * t
        e = wav * math.sin(t * 9)
        left.append((-w / 2 + e, z)); right.append((w / 2 + e, z))
    poly = [(0, 0)] + right + [(0, length)] + list(reversed(left))
    p = prism(poly, 0.07, color=color)
    return p


def orient(o, base, direction, roll=0.0):
    """Map local +Z to `direction` (local X roughly horizontal), then move to base."""
    d = Vector(direction).normalized()
    q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    o.data.transform(Matrix.Translation(base) @ q @ Matrix.Rotation(roll, 4, 'Z'))
    return o


def mound(r, h, color='dark_gray', seed=0, n=12, top=None):
    pts = rock_points(2 * r, 2 * r, h * 2, n=n, seed=seed)
    pts = [Vector((p.x, p.y, max(p.z, 0))) for p in pts] + [Vector((math.cos(a) * r * 0.9, math.sin(a) * r * 0.9, 0))
                                                           for a in [k * math.pi / 3 for k in range(6)]]
    o = hull(pts)
    color_faces(o, lambda f: (top or color) if f.normal.z > 0.6 else color)
    return o


# ------------------------------------------------------------------ Kelp Forest
def kelp():
    parts = []
    rnd = random.Random(2)
    strands = [((0.0, 0.0), 23.5, 0.0), ((0.75, 0.45), 19.0, 2.1), ((-0.65, 0.55), 15.5, 4.2), ((0.1, -0.75), 11.0, 1.0)]
    for si, ((bx, by), H, ph) in enumerate(strands):
        n = 16
        pts = []
        for i in range(n + 1):
            t = i / n
            z = H * t
            x = bx + 0.45 * math.sin(t * 7 + ph) * t ** 0.6
            y = by + 0.35 * math.cos(t * 5.5 + ph) * t ** 0.6
            pts.append(Vector((x, y, z)))
        parts.append(tube(pts, [0.22 - 0.1 * (i / n) for i in range(n + 1)], sides=5, color='olive'))
        # leaves alternate around the stalk, each with a float bladder at its base
        k = 0
        z = 1.6 + si * 0.4
        while z < H - 0.6:
            i = int(z / H * n)
            t = (z / H * n) - i
            p = pts[i].lerp(pts[min(i + 1, n)], t)
            a = k * 2.4 + si
            out = Vector((math.cos(a), math.sin(a), 0))
            L = 3.0 - 1.0 * (z / 24) + rnd.uniform(-0.2, 0.2)
            col = ['green', 'dark_green', 'moss', 'green'][k % 4]
            lf = leaf(L, 1.15, col, wav=0.1)
            warp(lf, lambda v: Vector((v.x, v.y + 0.12 * (v.z / L) ** 2 * L, v.z)))
            orient(lf, p + out * 0.22, out * 0.42 + Vector((0, 0, 1)), roll=a + math.pi / 2)
            parts.append(lf)
            if k % 2 == 0:
                parts.append(sphere(0.28, loc=p + out * 0.24, color='gold', seg=8, rings=5))
            z += rnd.uniform(2.1, 2.5)
            k += 1
        # top frond
        tp = pts[-1]
        lf = leaf(1.6, 0.6, 'lime', wav=0.05)
        orient(lf, tp, (pts[-1] - pts[-2]), roll=si)
        parts.append(lf)
    # holdfast
    for k in range(6):
        a = D(k * 60 + 15)
        parts.append(tube([(0, 0, 0.5), (math.cos(a) * 0.6, math.sin(a) * 0.6, 0.15), (math.cos(a) * 1.15, math.sin(a) * 1.15, 0.0)],
                          [0.2, 0.14, 0.06], sides=6, color='bark'))
    parts.append(sphere((0.6, 0.6, 0.45), loc=(0, 0, 0.2), color='bark', seg=8, rings=5))
    fit(parts, (3, 24, 3))
    leafy = ('grad', dict(axis='z', k0=0.55, k1=1.2, amp=0.08, var=0.12))
    styles = {'olive': ('grad', dict(axis='z', k0=0.6, k1=1.1)), 'green': leafy, 'dark_green': leafy, 'moss': leafy,
              'lime': ('grad', dict(axis='z', lo='f0.7', k0=0.8, k1=1.2)),
              'gold': ('skin', dict(axis='normal', k_back=1.15, k_belly=0.75)),
              'bark': ('speckle', dict(scale=8.0))}
    return hd_finalize('Kelp', parts, styles=styles, smooth=70, tex=512, ao=0.4, ao_dist=1.0, rough=0.55)


# ------------------------------------------------------------------ Twilight
def branch(parts, p, d, L, r, depth, cols, rnd):
    d = d.normalized()
    mid = p + d * L * 0.5 + Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0)) * L * 0.12
    end = p + d * L
    parts.append(tube([p, mid, end], [r, r * 0.9, r * 0.8], sides=5, color=cols[0], cap=False))
    if depth == 0:
        parts.append(sphere(r * 1.25, loc=end, color=cols[1], seg=6, rings=4))
        return
    parts.append(sphere(r * 0.88, loc=end, color=cols[0], seg=5, rings=3))
    nk = 2
    for k in range(nk):
        a = rnd.uniform(0, 2 * math.pi) if k == 0 else a + 2 * math.pi / nk + rnd.uniform(-0.4, 0.4)
        side = Vector((math.cos(a), math.sin(a), 0))
        nd = (d * 1.0 + side * 0.75 + Vector((0, 0, 0.35))).normalized()
        branch(parts, end, nd, L * 0.72, r * 0.72, depth - 1, cols, rnd)


def coral_a():
    parts = []
    rnd = random.Random(5)
    parts.append(mound(2.6, 0.8, color='dark_gray', top='sand', seed=3, n=14))
    colonies = [((0.0, 0.2), 1.9, 0.42, ('hot_pink', 'pink')), ((1.6, -0.9), 1.4, 0.34, ('orange', 'yellow')),
                ((-1.5, -0.8), 1.3, 0.32, ('salmon', 'peach')), ((-0.6, 1.5), 1.1, 0.3, ('orange', 'yellow'))]
    rnd = random.Random(5)
    for (x, y), L, r, cols in colonies:
        base = Vector((x, y, 0.4))
        branch(parts, base, Vector((x * 0.15, y * 0.15, 1)), L, r, 3 if L > 1.2 else 2, cols, rnd)
    # little bubbles/polyps at the base
    for k in range(5):
        a = D(k * 72 + 20)
        parts.append(sphere(0.25, loc=(math.cos(a) * 2.0, math.sin(a) * 2.0, 0.55), color='pink' if k % 2 else 'peach',
                            seg=6, rings=4))
    fit(parts, (6, 5, 6))
    br = lambda: ('grad', dict(axis='z', lo='f0.15', hi='f1.0', k0=0.65, k1=1.2, amp=0.06))
    styles = {c: br() for c in ('hot_pink', 'orange', 'salmon')}
    styles.update({c: ('grad', dict(axis='z', k0=0.9, k1=1.2)) for c in ('pink', 'yellow', 'peach')})
    styles['dark_gray'] = ('rock', dict(ns=0.8, dark=0.7, light=1.3))
    styles['sand'] = ('speckle', dict(scale=14.0, dot_amt=0.06))
    return hd_finalize('Coral_A', parts, styles=styles, smooth=70, tex=512, ao=0.45, ao_dist=0.8, rough=0.6)


def fan(parts, base, h, w, rot, color, tipc, rnd):
    """Sea fan: radiating ribs + cross links in the local XZ plane."""
    M = Matrix.Translation(base) @ Matrix.Rotation(rot, 4, 'Z')
    rays = 7
    ends = []
    for k in range(rays):
        a = D(-62 + 124 * k / (rays - 1))
        e = Vector((math.sin(a) * w, 0, math.cos(a) * h))
        m = e * 0.5 + Vector((0, rnd.uniform(-0.1, 0.1), 0))
        ends.append([Vector((0, 0, 0)), m, e])
        o = tube([Vector((0, 0, 0)), m, e], [0.13, 0.1, 0.06], sides=6, color=color)
        o.data.transform(M); parts.append(o)
        s = sphere(0.12, loc=e, color=tipc, seg=8, rings=4); s.data.transform(M); parts.append(s)
    # webbing: thin membrane between rays (two rings of quads)
    bm = bmesh.new()
    rows = []
    for fr in (0.25, 0.62, 0.95):
        rows.append([bm.verts.new(ray[0].lerp(ray[2], fr)) for ray in ends])
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(rays - 1):
            bm.faces.new((r0[k], r0[k + 1], r1[k + 1], r1[k]))
    # give it thickness
    ret = bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.06)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, color); o.data.transform(M); parts.append(o)


def coral_b():
    parts = []
    rnd = random.Random(7)
    parts.append(mound(2.8, 0.6, color='dark_gray', top='sand', seed=11, n=14))
    # brain coral: dome with meandering ridges
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=26, v_segments=13, radius=1.0)
    off = Vector((1.3, 4.2, 0.7))
    val = {}
    for v in bm.verts:
        p = v.co.copy()
        z = max(p.z, -0.15)
        q = Vector((p.x, p.y, z))
        g = math.sin(noise.noise(q * 1.6 + off) * 9.0)
        val[v] = g
        k = 1.0 + (0.07 if g > 0 else -0.04)
        v.co = Vector((q.x * 1.7 * k, q.y * 1.5 * k, (q.z + 0.15) * 1.25 * k))
    def bc(f):
        g = sum(val[v] for v in f.verts) / len(f.verts)
        if f.normal.z < -0.5:
            return 'dark_purple'
        return 'purple'
    brain = from_bm(bm, bc)
    xf(brain, loc=(-0.6, -0.5, 0.35))
    parts.append(brain)
    # two sea fans behind
    fan(parts, Vector((0.9, 1.2, 0.4)), 3.3, 2.2, D(-15), 'teal', 'cyan', rnd)
    fan(parts, Vector((-1.7, 1.4, 0.4)), 2.4, 1.6, D(25), 'cyan', 'mint', rnd)
    # tube sponges on the right
    for k, (x, y, h) in enumerate([(1.9, -0.9, 1.6), (2.3, -0.2, 1.1), (1.5, -1.6, 0.9)]):
        parts.append(lathe([(0, 0.3), (0.32, 0.3), (0.36, h), (0.26, h + 0.05), (0.2, 0.6), (0, 0.6)], seg=14,
                           colors=['magenta', 'magenta', 'lavender', 'dark_purple', 'dark_purple'], loc=(x, y, 0)))
    fit(parts, (6, 4, 6))
    styles = {'purple': ('meander', dict(scale=1.6, dist=9.0)),
              'dark_purple': ('skin', dict(axis='normal', k_back=0.9, k_belly=0.5, ns=4.0)),
              'teal': ('grad', dict(axis='z', k0=0.6, k1=1.25)), 'cyan': ('grad', dict(axis='z', k0=0.6, k1=1.25)),
              'mint': ('glow', dict(emit=False)), 'magenta': ('grad', dict(axis='z', k0=0.6, k1=1.2)),
              'lavender': ('plain', {}),
              'dark_gray': ('rock', dict(ns=0.8, dark=0.7, light=1.3)),
              'sand': ('speckle', dict(scale=14.0, dot_amt=0.06))}
    return hd_finalize('Coral_B', parts, styles=styles, smooth=60, tex=512, ao=0.45, ao_dist=0.8, rough=0.6)


# ------------------------------------------------------------------ Midnight
def glow_mushroom():
    parts = []
    parts.append(mound(1.9, 0.55, color='navy', top='dark_purple', seed=21, n=14))
    shrooms = [((0.2, 0.3), 4.2, 1.15, 6), ((-1.1, -0.55), 2.7, 0.85, -14), ((1.15, -0.7), 2.0, 0.7, 16),
               ((-0.5, 1.2), 1.5, 0.55, -10), ((0.6, -1.35), 1.0, 0.42, 22)]
    for i, ((x, y), h, cr, lean) in enumerate(shrooms):
        a = math.atan2(y, x) if (x or y) else 0
        d = Vector((math.cos(a), math.sin(a), 0)) * math.sin(D(abs(lean))) * (1 if lean > 0 else 0.6)
        top = Vector((x, y, 0.3)) + d * h + Vector((0, 0, h))
        mid = Vector((x, y, 0.3)) + d * h * 0.4 + Vector((0, 0, h * 0.5))
        b0 = Vector((x, y, 0.2))
        parts.append(tube([b0, b0.lerp(mid, 0.5), mid, mid.lerp(top, 0.5), top],
                          [cr * 0.36, cr * 0.3, cr * 0.25, cr * 0.23, cr * 0.22], sides=8, color='lavender'))
        # cap: dome + gills
        cap = lathe([(0, cr * 0.75), (cr * 0.55, cr * 0.65), (cr * 0.9, cr * 0.38), (cr, cr * 0.1), (cr * 0.92, 0.0),
                     (cr * 0.3, -0.02), (0, 0.04)], seg=16,
                    colors=['glow_cyan', 'glow_cyan', 'glow_cyan', 'cyan', 'teal', 'teal'])
        tilt = (top - mid).normalized()
        orient(cap, top - tilt * cr * 0.15, tilt)
        parts.append(cap)
        # spots
        for k in range(4 if cr > 0.6 else 2):
            sa = D(k * 90 + i * 30)
            el = D(48)
            dd = Vector((math.cos(sa) * math.cos(el), math.sin(sa) * math.cos(el), math.sin(el)))
            sp = sphere((cr * 0.17, cr * 0.17, cr * 0.06), color='white', seg=8, rings=4)
            loc = Vector((dd.x * cr * 0.78, dd.y * cr * 0.78, cr * 0.1 + dd.z * cr * 0.52))
            n = Vector((dd.x, dd.y, dd.z * 1.6)).normalized()
            sp.data.transform(Matrix.Translation(loc) @ n.to_track_quat('Z', 'Y').to_matrix().to_4x4())
            orient(sp, top - tilt * cr * 0.15, tilt)
            parts.append(sp)
    # glowing spores floating just above the mound
    for k in range(5):
        a = D(k * 72 + 40)
        parts.append(ico(0.09, loc=(math.cos(a) * 1.5, math.sin(a) * 1.5, 0.75 + 0.12 * k), color='glow_cyan', sub=1))
    fit(parts, (4, 5, 4))
    styles = {'glow_cyan': ('glow', dict(white=0.2, axis='z', lo='f0.3', hi='f1.0')), 'cyan': ('plain', dict(base=lin('cyan', 0.9))),
              'teal': ('plain', dict(base=lin('teal', 0.7))), 'white': ('glow', dict(base=tint(lin('glow_cyan'), (1, 1, 1), 0.7))),
              'lavender': ('grad', dict(axis='z', k0=0.55, k1=1.15)),
              'navy': ('rock', dict(ns=0.9, dark=0.6, light=1.4, moss='dark_purple', moss_thr=0.6)),
              'dark_purple': ('plain', {})}
    return hd_finalize('GlowMushroom', parts, styles=styles, smooth=60, tex=512, ao=0.45, ao_dist=0.6, rough=0.5)


def anchor():
    parts = []
    # shank
    parts.append(rcyl(0.34, 5.0, loc=(0, 0, 3.6), color='rust', seg=16, bv=0.08))
    # crown ball + arms (half ring) + flukes
    parts.append(sphere(0.55, loc=(0, 0, 1.0), color='rust', seg=18, rings=10))
    apts = [(math.cos(D(a)) * 1.55, 0, 2.3 + math.sin(D(a)) * 1.55) for a in range(-165, -14, 15)]
    parts.append(tube(apts, [0.26, 0.3, 0.33, 0.36, 0.38, 0.4, 0.38, 0.36, 0.33, 0.3, 0.26], sides=12, color='rust'))
    for s in (-1, 1):
        a = D(-90 + s * 75)
        tip = Vector((math.cos(a) * 1.55, 0, 2.3 + math.sin(a) * 1.55))
        poly = [(0, 0.0), (0.75, -0.25), (0.0, 1.15), (-0.75, -0.25)]
        fl = prism(poly, 0.3, color='rust', bevel=0.07, bseg=3)
        # point the fluke up-outward along the arm tangent
        fl.data.transform(Matrix.Translation(tip) @ Matrix.Rotation(D(s * 15), 4, 'Y') @ Matrix.Translation((0, 0, -0.35)))
        parts.append(fl)
    # stock (cross bar) with ball ends
    parts.append(rcyl(0.26, 3.4, loc=(0, 0, 5.15), rot=(0, 90, 0), color='wood_dark', seg=14, bv=0.06))
    for s in (-1, 1):
        parts.append(sphere(0.38, loc=(s * 1.75, 0, 5.15), color='rust', seg=16, rings=8))
        parts.append(torus(0.28, 0.06, loc=(s * 1.2, 0, 5.15), rot=(0, 90, 0), color='rust', seg=14, sides=6))
    # ring
    parts.append(torus(0.62, 0.17, loc=(0, 0, 6.65), rot=(90, 0, 0), color='rust', seg=24, sides=10))
    # collar band where the ring meets the shank
    parts.append(rcyl(0.42, 0.25, loc=(0, 0, 6.0), color='rust', seg=16, bv=0.05))
    # barnacles
    rnd = random.Random(4)
    for k in range(9):
        z = rnd.uniform(1.4, 5.8)
        a = rnd.uniform(0, 2 * math.pi)
        d = Vector((math.cos(a), math.sin(a), 0))
        b = lathe([(0, 0), (0.17, 0), (0.12, 0.16), (0.05, 0.16), (0, 0.1)], seg=10, colors=['bone', 'light_gray', 'gray', 'gray'])
        orient(b, Vector((0, 0, z)) + d * 0.3, d)
        parts.append(b)
    # seaweed wrapped around the shank
    pts = [(math.cos(t * 0.9) * 0.4, math.sin(t * 0.9) * 0.4, 1.6 + t * 0.32) for t in range(0, 13)]
    parts.append(tube(pts, 0.09, sides=6, color='dark_green'))
    for k in range(3):
        p = Vector(pts[3 + k * 4])
        lf = leaf(0.9, 0.35, 'green', wav=0.05)
        d = Vector((p.x, p.y, 0)).normalized()
        orient(lf, p, d + Vector((0, 0, -0.6)))
        parts.append(lf)
    styles = {'rust': ('rock', dict(base=tint(lin('rust'), lin('charcoal'), 0.55), ns=1.4, dark=0.6, light=1.5, speck=True,
                                    var=0.0, moss='rust', moss_thr=0.1, bump=0.5)),
              'wood_dark': ('wood', dict(grain='x', density=4.0)),
              'bone': ('plain', {}), 'light_gray': ('plain', {}), 'gray': ('plain', {}),
              'dark_green': ('grad', dict(k0=0.7, k1=1.2)), 'green': ('grad', dict(k0=0.7, k1=1.2))}
    return hd_finalize('Anchor', parts, styles=styles, smooth=50, tex=512, ao=0.45, ao_dist=0.8, rough=0.7,
                       normal=True)


# ------------------------------------------------------------------ Abyss
def crystal_cluster(parts, spec, base_r, base_h, seed, rock=('charcoal', 'dark_gray')):
    parts.append(mound(base_r, base_h, color=rock[0], top=rock[1], seed=seed, n=16))
    for (x, y, r, h, tilt, c1, c2) in spec:
        a = math.atan2(y, x) if (x or y) else 0
        tx = math.degrees(-math.sin(a)) * tilt / 57.3
        o = crystal(r, h, r * 1.3, (x, y, base_h * 0.4), color=c1, side2=c1, spin=(x * 37 + y * 11),
                    base_sink=base_h)
        o = bev(o, min(0.06, r * 0.08), 2, 20)
        # tilt outward
        d = Vector((math.cos(a), math.sin(a), 0))
        axis = Vector((0, 0, 1)).cross(d)
        if axis.length > 1e-6 and tilt:
            p = Vector((x, y, base_h * 0.4))
            o.data.transform(Matrix.Translation(p) @ Matrix.Rotation(D(tilt), 4, axis.normalized()) @ Matrix.Translation(-p))
        parts.append(o)


def crystal_abyss():
    parts = []
    spec = [(0.0, 0.0, 0.95, 5.6, 0, 'purple', 'dark_purple'),
            (1.3, 0.5, 0.6, 3.3, 24, 'dark_purple', 'purple'),
            (-1.2, 0.7, 0.65, 3.8, 22, 'purple', 'lavender'),
            (0.5, -1.3, 0.55, 2.6, 28, 'lavender', 'purple'),
            (-0.8, -1.1, 0.45, 2.1, 32, 'dark_purple', 'magenta'),
            (0.3, 1.5, 0.42, 2.0, 30, 'magenta', 'dark_purple'),
            (1.7, -0.6, 0.35, 1.3, 40, 'purple', 'lavender')]
    crystal_cluster(parts, spec, 2.4, 0.9, 31)
    # glowing shards scattered on the base
    for k, (x, y) in enumerate([(-1.9, -0.2), (1.0, 1.6), (-0.3, -2.0)]):
        parts.append(crystal(0.18, 0.4, 0.3, (x, y, 0.45), color='glow_cyan', side2='glow_cyan', base_sink=0.3))
    fit(parts, (6, 9, 6))
    styles = {c: ('crystal', dict(k0=0.35, k1=1.3, white=0.4)) for c in ('purple', 'dark_purple', 'lavender', 'magenta')}
    styles['charcoal'] = ('rock', dict(ns=0.7, dark=0.7, light=1.6, cracks=lin('purple', 1.2), crack_scale=1.2))
    styles['dark_gray'] = ('rock', dict(ns=0.7))
    styles['glow_cyan'] = ('glow', dict(base=tint(lin('lavender'), lin('glow_cyan'), 0.4), white=0.3))
    return hd_finalize('Crystal_Abyss', parts, styles=styles, smooth=30, tex=512, ao=0.4, ao_dist=1.0, rough=0.25)


def crystal_rainbow():
    parts = []
    spec = [(0.0, 0.0, 1.05, 6.8, 0, 'purple', 'lavender'),
            (1.45, 0.4, 0.68, 4.4, 20, 'red', 'salmon'),
            (0.7, 1.35, 0.6, 3.9, 22, 'orange', 'dark_orange'),
            (-0.75, 1.3, 0.62, 4.6, 20, 'yellow', 'gold'),
            (-1.5, 0.1, 0.65, 4.0, 22, 'lime', 'green'),
            (-0.8, -1.3, 0.58, 3.5, 26, 'cyan', 'teal'),
            (0.6, -1.4, 0.6, 3.8, 24, 'blue', 'sky'),
            (1.6, -0.75, 0.42, 2.4, 34, 'hot_pink', 'pink')]
    crystal_cluster(parts, spec, 2.8, 1.0, 41, rock=('dark_gray', 'gray'))
    for k, (x, y, c) in enumerate([(-2.2, -0.4, 'pink'), (1.3, 1.9, 'mint'), (-0.2, -2.3, 'yellow'), (2.3, 0.6, 'sky')]):
        parts.append(crystal(0.2, 0.45, 0.32, (x, y, 0.5), color=c, side2=c, base_sink=0.35))
    fit(parts, (7, 11, 7))
    styles = {c: ('crystal', dict(k0=0.4, k1=1.25, white=0.45)) for c in
              ('purple', 'red', 'orange', 'yellow', 'lime', 'cyan', 'blue', 'hot_pink', 'pink', 'mint', 'sky')}
    styles['dark_gray'] = ('rock', dict(ns=0.7, dark=0.7, light=1.4))
    styles['gray'] = ('rock', dict(ns=0.7))
    return hd_finalize('Crystal_Rainbow', parts, styles=styles, smooth=30, tex=512, ao=0.4, ao_dist=1.0, rough=0.25)


def bones():
    parts = []
    # spine: chain of vertebrae along X, gently arched
    NV = 10
    spine = []
    for i in range(NV):
        t = i / (NV - 1)
        x = -2.0 + t * 5.2
        z = 1.55 + 0.25 * math.sin(t * math.pi) - 0.35 * t
        spine.append(Vector((x, 0, z)))
    parts.append(tube(spine, 0.14, sides=8, color='bone'))
    for i, p in enumerate(spine):
        s = 1 - i / NV * 0.5
        parts.append(rcyl(0.3 * s, 0.32, loc=p, rot=(0, 90, 0), color='bone', seg=14, bv=0.06))
        # ribs: arcs from the spine down to the ground on both sides
        if 0 < i < NV - 2:
            reach = (1.75 - 0.12 * i) * (1 if i > 1 else 0.9)
            for sy in (-1, 1):
                pts = []
                for k in range(5):
                    u = k / 4
                    ang = u * math.pi * 0.62
                    pts.append(Vector((p.x + 0.35 * u, sy * math.sin(ang) * reach, p.z - (1 - math.cos(ang)) * p.z * 1.05 - 0.02)))
                pts[-1].z = max(0.08, pts[-1].z)
                parts.append(tube(pts, [0.12 * s, 0.11 * s, 0.1 * s, 0.09 * s, 0.07 * s], sides=7, color='bone'))
        # dorsal spines
        if 0 < i < NV - 1:
            parts.append(tube([p, p + Vector((0.35, 0, 0.75 * s + 0.2))], [0.08, 0.02], sides=7, color='bone'))
    # tail fin: V of rays
    tp = spine[-1]
    for k in range(5):
        a = D(-38 + 19 * k)
        e = tp + Vector((math.cos(a) * 1.15, 0, math.sin(a) * 1.15)) + Vector((0.2, 0, 0))
        parts.append(tube([tp, e], [0.1, 0.05], sides=7, color='bone'))
    # skull: rounded wedge with big socket, open jaw with teeth
    sk = sphere((1.25, 1.05, 1.05), loc=(-2.9, 0, 1.45), color='bone', seg=24, rings=14)
    warp(sk, lambda v: Vector((v.x - max(0, -2.9 - v.x) * 0.35, v.y * (1 - max(0, -2.9 - v.x) * 0.25),
                               max(v.z, 0.75) + max(0, -2.9 - v.x) * 0.15)))
    parts.append(sk)
    for sy in (-1, 1):
        parts.append(sphere((0.42, 0.18, 0.42), loc=(-3.2, sy * 0.93, 1.75), color='charcoal', seg=16, rings=8))
        # faint glow deep in the socket (Abyss mood)
        parts.append(sphere((0.12, 0.08, 0.12), loc=(-3.2, sy * 0.98, 1.75), color='glow_cyan', seg=8, rings=4))
        # cheek plate
        parts.append(sphere((0.55, 0.12, 0.5), loc=(-2.4, sy * 0.95, 1.2), color='cream', seg=14, rings=7))
    jaw = box(1.7, 1.2, 0.3, loc=(-3.75, 0, 0.42), rot=(0, -12, 0), color='bone', bevel=0.1, bseg=3)
    parts.append(jaw)
    for k in range(5):
        x = -4.35 + k * 0.28
        for sy in (-0.45, 0.45):
            parts.append(cone(0.08, 0.32, loc=(x, sy, 0.62 - (x + 4.35) * 0.0), color='white', seg=8))
            parts.append(cone(0.08, 0.3, loc=(x - 0.05, sy, 0.98), rot=(180, 0, 0), color='white', seg=8))
    # a little sand + pebble bed so it sits on the ledge instead of floating
    parts.append(sphere((3.6, 1.7, 0.18), loc=(-0.3, 0, 0.0), color='sand', seg=24, rings=8))
    for k, (x, y) in enumerate([(1.5, 1.4), (-1.2, -1.5), (2.8, -0.9)]):
        pb = ico((0.35, 0.3, 0.22), loc=(x, y, 0.12), color='gray', sub=2)
        jitter(pb, 0.04, 4.0, seed=k)
        parts.append(pb)
    fit(parts, (8, 3, 4))
    styles = {'bone': ('speckle', dict(base=lin('bone'), scale=18.0, dot_amt=0.04, amp=0.12)),
              'cream': ('plain', {}), 'white': ('plain', {}), 'charcoal': ('plain', dict(base=lin('charcoal', 0.5))),
              'sand': ('speckle', dict(scale=20.0, dot_amt=0.05)), 'gray': ('rock', dict(ns=2.0)),
              'glow_cyan': ('glow', {})}
    return hd_finalize('Bones', parts, styles=styles, smooth=55, tex=512, ao=0.5, ao_dist=0.8, rough=0.6)


BUILDERS = {'Kelp': kelp, 'Coral_A': coral_a, 'Coral_B': coral_b, 'GlowMushroom': glow_mushroom,
            'Crystal_Abyss': crystal_abyss, 'Crystal_Rainbow': crystal_rainbow, 'Bones': bones, 'Anchor': anchor}
if __name__ == '__main__':
    run(BUILDERS)
