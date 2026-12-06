"""Group D floating picnic debris (HD pass).  Each piece ~2 studs at its largest dimension, bobs on the water,
so it is modelled resting as it would float (largest face up) with a readable top silhouette.
Each one matches the prop of the brainrot fish that fused with it (see assets/fish previews).
blender -b -P build_debris.py -- [Name ...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *

STORY = '/work/HookedAfterDark/assets/story'
set_group(STORY)


# ------------------------------------------------------------------------------------------- helpers
def chaikin(pts, it=2, closed=True):
    for _ in range(it):
        out = []
        n = len(pts)
        rng = range(n) if closed else range(n - 1)
        for i in rng:
            p, q = Vector(pts[i]), Vector(pts[(i + 1) % n])
            out += [p.lerp(q, 0.25), p.lerp(q, 0.75)]
        if not closed:
            out = [Vector(pts[0])] + out + [Vector(pts[-1])]
        pts = out
    return [tuple(p) for p in pts]


def outline_slab(outline, z0, z1, color, inset=None, inset_depth=0.0, inset_color=None, bevel=0.0, bseg=3):
    """Extrude an XY outline between z0 and z1.  Optional inset on the top+bottom faces (recessed by
    inset_depth) coloured inset_color.  Bevel on the outer rim edges."""
    bm = bmesh.new()
    vb = [bm.verts.new((x, y, z0)) for x, y in outline]
    vt = [bm.verts.new((x, y, z1)) for x, y in outline]
    n = len(outline)
    fb = bm.faces.new(list(reversed(vb)))
    ft = bm.faces.new(vt)
    for k in range(n):
        bm.faces.new((vb[k], vb[(k + 1) % n], vt[(k + 1) % n], vt[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    inner = set()
    if bevel:
        rim = [e for e in bm.edges if e.calc_face_angle(0) > 0.6]
        bmesh.ops.bevel(bm, geom=rim, offset=bevel, segments=bseg, affect='EDGES', profile=0.5, clamp_overlap=True)
        bm.faces.ensure_lookup_table()
        caps = [f for f in bm.faces if abs(f.normal.z) > 0.999 and len(f.verts) > 8]
    else:
        caps = [fb, ft]
    if inset:
        r = bmesh.ops.inset_individual(bm, faces=caps, thickness=inset, depth=-inset_depth, use_even_offset=True)
        inner = set(caps)
    cmap = lambda f: (inset_color or color) if f in inner else color
    return from_bm(bm, cmap)


def fit_max(objs, size):
    """Uniformly scale parts about their bbox centre so the LARGEST dimension equals `size` studs."""
    mn, mx = bbox(objs)
    k = size / max(mx - mn)
    c = (mn + mx) / 2
    M = Matrix.Translation(c) @ Matrix.Diagonal((k, k, k, 1)) @ Matrix.Translation(-c)
    for o in objs:
        o.data.transform(M)
        o.data.update()


def orient_to(o, loc, normal, roll=0.0):
    q = Vector(normal).normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
    o.data.transform(Matrix.Translation(loc) @ q @ Matrix.Rotation(roll, 4, 'Z'))
    return o


def capsule(p0, p1, r, color, sides=6):
    p0, p1 = Vector(p0), Vector(p1)
    d = (p1 - p0)
    pts = [p0 - d.normalized() * r * 0.6, p0, p1, p1 + d.normalized() * r * 0.6]
    return tube(pts, [r * 0.55, r, r, r * 0.55], color=color, sides=sides)


def glossy_eye(r, loc, look, parts, pupil=0.62):
    look = Vector(look).normalized()
    q = look.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    ps = [sphere((r, r, r * 0.7), color='black', seg=16, rings=8),
          sphere((r * 0.32, r * 0.32, r * 0.12), loc=(r * 0.3, r * 0.3, r * 0.62), color='white', seg=10, rings=5),
          sphere((r * 0.14, r * 0.14, r * 0.06), loc=(-r * 0.25, -r * 0.25, r * 0.66), color='white', seg=8, rings=4)]
    for o in ps:
        o.data.transform(Matrix.Translation(loc) @ q)
    parts += ps


# =========================================================================================== toast
def debris_toast():
    parts = []
    # classic bread-slice outline: straight sides, rounded bottom corners, mushroom top that overhangs a touch
    raw = [(-0.82, -0.98), (0.82, -0.98), (0.86, -0.9), (0.86, 0.22), (0.98, 0.42), (0.97, 0.66), (0.78, 0.9),
           (0.42, 1.0), (0.0, 0.96), (-0.42, 1.0), (-0.78, 0.9), (-0.97, 0.66), (-0.98, 0.42), (-0.86, 0.22),
           (-0.86, -0.9)]
    out = chaikin(raw, 3)
    inner = [(x * 0.86, y * 0.87) for x, y in out]   # uniform shrink keeps the shape clean
    crust = wall(out, inner, 0.0, 0.36, color='crust')
    crust = bev(crust, 0.05, 3, 40)
    crumb = outline_slab([(x * 1.01, y * 1.01) for x, y in inner], 0.03, 0.315, 'bread', bevel=0.02, bseg=2)
    curl = lambda p: Vector((p.x, p.y, p.z + 0.05 * (p.x * p.x + 0.4 * p.y * p.y)))
    warp(crust, curl)
    warp(crumb, curl)
    parts += [crust, crumb]
    # butter pat (slightly melted, sunk into the crumb) + a melted puddle with a drip over the crust
    bp = rbox(0.74, 0.68, 0.2, loc=(0.08, 0.05, 0.4), rot=(0, 0, 18), color='yellow', r=0.07, seg=3)
    warp(bp, lambda p: Vector((p.x, p.y, p.z - 0.03 * max(0, 1 - ((p.x - 0.08) ** 2 + (p.y - 0.05) ** 2) * 4))))
    parts.append(bp)
    pud = [(math.cos(a) * (0.5 + 0.07 * math.sin(5 * a) + 0.05 * math.sin(3 * a + 1)),
            math.sin(a) * (0.46 + 0.06 * math.sin(4 * a + 2))) for a in [2 * math.pi * k / 40 for k in range(40)]]
    pd = outline_slab([(x * 1.1 + 0.08, y * 1.1 + 0.05) for x, y in pud], 0.3, 0.335, 'cheese', bevel=0.015, bseg=2)
    warp(pd, lambda p: Vector((p.x, p.y, p.z + 0.05 * (p.x * p.x + 0.4 * p.y * p.y))))
    parts.append(pd)
    # crumbs / toasted bubbles on the crumb face (small bumps, darker)
    rnd = random.Random(3)
    for k in range(14):
        x, y = rnd.uniform(-0.62, 0.62), rnd.uniform(-0.75, 0.75)
        if (x - 0.08) ** 2 + (y - 0.05) ** 2 < 0.36:
            continue
        s = rnd.uniform(0.03, 0.06)
        parts.append(sphere((s, s, s * 0.5), loc=(x, y, 0.31 + 0.05 * (x * x + 0.4 * y * y)), color='crust', seg=8, rings=4))
    fit_max(parts, 2.0)
    styles = {
        'bread': ('speckle', dict(axis='rxy', lo=0.25, hi=0.95, c0=tint(lin('bread'), lin('cream'), 0.25),
                                  c1=lin('bread', 0.72), scale=26.0, dot_amt=0.06, dots=lin('bread', 0.55), amp=0.12)),
        'crust': ('speckle', dict(base=lin('crust'), scale=30.0, dot_amt=0.05, dots=lin('crust', 0.6), amp=0.15)),
        'yellow': ('grad', dict(axis='z', base=tint(lin('yellow'), lin('cream'), 0.25), k0=0.92, k1=1.08, amp=0.03)),
        'cheese': ('plain', dict(base=tint(lin('yellow'), lin('cheese'), 0.5), var=0.0, amp=0.03)),
    }
    return hd_finalize('Debris_Toast', parts, styles=styles, smooth=50, tex=512, ao=0.42, ao_dist=0.25, rough=0.6,
                       normal=True)


# =========================================================================================== sneaker
def debris_sneaker():
    parts = []
    # footprint outline (toe toward -Y)
    def half_w(y):           # y in [-1, 1]
        t = (y + 1) / 2
        return 0.36 + 0.12 * math.sin(math.pi * min(1, t * 1.6)) - 0.06 * max(0, t - 0.7) / 0.3
    fp = []
    N = 16
    for k in range(N + 1):
        y = -1 + 2 * k / N
        fp.append((half_w(y) + 0.04, y))
    fp = fp + [(-x, y) for x, y in reversed(fp)]
    # round the toe and heel
    fp = chaikin(fp, 1)
    fp = [(x * (1 - 0.35 * max(0, abs(y) - 0.85) / 0.15), y) for x, y in fp]
    # outsole (grey, thin) + chunky white midsole + orange stripe band
    parts.append(outline_slab(fp, 0.0, 0.07, 'dark_gray', bevel=0.025, bseg=2))
    parts.append(outline_slab(fp, 0.06, 0.3, 'white', bevel=0.06, bseg=3))
    stripe = [(x * 1.035, y * 1.012) for x, y in fp]
    parts.append(outline_slab(stripe, 0.14, 0.2, 'orange', bevel=0.012, bseg=2))
    # tread lugs on the bottom
    for k in range(7):
        y = -0.8 + k * 0.26
        parts.append(rbox(half_w(y) * 1.2, 0.1, 0.04, loc=(0, y, 0.0), color='gray', r=0.015, seg=1))
    # upper: lofted superellipse sections
    def top_h(y):
        t = (y + 1) / 2
        return 0.52 + 0.45 * (min(1, max(0, (t - 0.15) / 0.55)) ** 1.4) - 0.03 * max(0, t - 0.92) / 0.08
    secs = []
    NS = 14
    SP = 16
    bm = bmesh.new()
    for k in range(NS + 1):
        y = -0.94 + 1.86 * k / NS
        w = half_w(y) * 0.98
        z0, z1 = 0.28, top_h(y)
        # taper toe/heel ends into a rounded cap
        e = max(0, abs(y) - 0.8) / 0.14
        sc = math.sqrt(max(0.04, 1 - e * e))
        ring = []
        for j in range(SP):
            a = 2 * math.pi * j / SP
            cx, cz = math.cos(a), math.sin(a)
            ex = math.copysign(abs(cx) ** 0.6, cx)
            ez = math.copysign(abs(cz) ** 0.7, cz)
            zc = (z0 + z1) / 2
            zh = (z1 - z0) / 2
            ring.append(bm.verts.new((ex * w * sc, y, zc + ez * zh * (sc if cz > 0 else 1))))
        secs.append(ring)
    for a, b_ in zip(secs, secs[1:]):
        for j in range(SP):
            bm.faces.new((a[j], a[(j + 1) % SP], b_[(j + 1) % SP], b_[j]))
    bm.faces.new(list(reversed(secs[0])))
    bm.faces.new(secs[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    up = from_bm(bm, 'blue')
    sm(up, 1)
    parts.append(up)
    # white rubber toe cap
    tc = sphere((0.4, 0.22, 0.17), loc=(0, -0.8, 0.33), color='white', seg=18, rings=8)
    warp(tc, lambda p: Vector((p.x, p.y, max(p.z, 0.29))))
    parts.append(tc)
    # collar opening (navy padded ring + dark inside) near the heel
    cy, cz = 0.5, top_h(0.5) + 0.01
    col = torus(1.0, 0.07, color='navy', seg=28, sides=8)
    col.data.transform(Matrix.Translation((0, cy, cz)) @ Matrix.Rotation(D(-8), 4, 'X') @ Matrix.Diagonal((0.3, 0.4, 1, 1)))
    # (torus minor radius got squashed by the diagonal scale -> rebuild with uniform tube)
    bpy.data.objects.remove(col, do_unlink=True)
    cpts = [Vector((0.3 * math.cos(a), cy + 0.38 * math.sin(a), cz + 0.03 * math.sin(a))) for a in
            [2 * math.pi * k / 28 for k in range(29)]]
    parts.append(tube(cpts, 0.075, color='navy', sides=8, cap=False))
    hole = cyl(1.0, 0.04, loc=(0, 0, 0), color='charcoal', seg=28)
    hole.data.transform(Matrix.Translation((0, cy, cz - 0.01)) @ Matrix.Diagonal((0.29, 0.37, 1, 1)))
    parts.append(hole)
    # tongue: padded slab rising out of the collar front
    tg = rbox(0.34, 0.42, 0.07, color='sky', r=0.03, seg=2)
    tg.data.transform(Matrix.Translation((0, 0.2, top_h(0.2) + 0.02)) @ Matrix.Rotation(D(-35), 4, 'X'))
    parts.append(tg)
    # eyelets + crisscross laces + a bow
    ys = [-0.32, -0.16, 0.0, 0.16]
    eye_pts = {}
    for i, y in enumerate(ys):
        for s in (-1, 1):
            z = top_h(y) - 0.02
            p = Vector((s * 0.2, y, z))
            eye_pts[(i, s)] = p
            parts.append(torus(0.035, 0.012, loc=p + Vector((0, 0, 0.012)), color='light_gray', seg=10, sides=4))
    for i in range(len(ys) - 1):
        for s in (-1, 1):
            a, b_ = eye_pts[(i, s)], eye_pts[(i + 1, -s)]
            m = (a + b_) / 2 + Vector((0, 0, 0.05))
            parts.append(tube([a + Vector((0, 0, 0.02)), m, b_ + Vector((0, 0, 0.02))], 0.028, color='white', sides=6))
    for i in range(len(ys)):
        a, b_ = eye_pts[(i, -1)], eye_pts[(i, 1)]
        if i == 0:
            parts.append(tube([a + Vector((0, 0, 0.02)), (a + b_) / 2 + Vector((0, 0, 0.045)), b_ + Vector((0, 0, 0.02))],
                              0.028, color='white', sides=6))
    top = (eye_pts[(3, -1)] + eye_pts[(3, 1)]) / 2 + Vector((0, 0.02, 0.06))
    for s in (-1, 1):
        lp = [top + Vector((s * 0.02 * k, 0, 0)) for k in range(1)]
        loop = [top + Vector((s * (0.06 + 0.12 * math.sin(a / 2) ** 1), -0.06 * math.sin(a), 0.03 * math.sin(a)))
                for a in [math.pi * 2 * k / 10 for k in range(11)]]
        parts.append(tube(loop, 0.024, color='white', sides=6))
        parts.append(tube([top, top + Vector((s * 0.1, -0.22, -0.12)), top + Vector((s * 0.16, -0.35, -0.28))],
                          [0.024, 0.022, 0.02], color='white', sides=6))
    # yellow lightning bolt on both sides (the fish has it too)
    bolt = [(-0.16, 0.18), (0.04, 0.18), (-0.04, 0.03), (0.14, 0.03), (-0.1, -0.2), (-0.02, -0.04), (-0.18, -0.04)]
    for s in (-1, 1):
        y0 = 0.15
        w = half_w(y0)
        bo = prism([(x * 1.5, z * 1.5) for x, z in bolt], 0.06, color='yellow', bevel=0.012, bseg=2)
        bo.data.transform(Matrix.Translation((s * (w * 0.97 + 0.01), y0, 0.5)) @ Matrix.Rotation(D(90), 4, 'Z') @
                          Matrix.Rotation(D(-s * 8), 4, 'Y'))
        parts.append(bo)
    # heel tab
    parts.append(rbox(0.16, 0.08, 0.3, loc=(0, 0.93, top_h(0.9) - 0.05), color='navy', r=0.03, seg=2))
    fit_max(parts, 2.0)
    styles = {
        'blue': ('fabric', dict(base=lin('blue'), scale=70.0, amp=0.07)),
        'sky': ('fabric', dict(base=tint(lin('blue'), lin('sky'), 0.4), scale=70.0, amp=0.07)),
        'navy': ('plain', dict(var=0.0)), 'white': ('grad', dict(axis='z', base=lin('white'), k0=0.88, k1=1.0, amp=0.02)),
        'orange': ('plain', dict(var=0.0)), 'yellow': ('plain', dict(var=0.0, amp=0.02)),
        'dark_gray': ('plain', dict(var=0.0)), 'gray': ('plain', dict(base=lin('dark_gray', 1.2), var=0.0)),
        'charcoal': ('plain', dict(base=lin('charcoal', 0.5), var=0.0)), 'light_gray': ('metal', {}),
    }
    return hd_finalize('Debris_Sneaker', parts, styles=styles, smooth=50, tex=512, ao=0.42, ao_dist=0.25, rough=0.55)


# =========================================================================================== cup
def debris_cup():
    parts = []
    H = 1.5
    r0, r1 = 0.37, 0.5
    R = lambda z: r0 + (r1 - r0) * z / H
    body = lathe([(0, 0.02), (r0 - 0.03, 0.0), (r0, 0.04), (R(H - 0.02), H - 0.02), (0, H - 0.02)], seg=64, color='white')
    parts.append(body)
    # red cardboard sleeve (like the band on the cappuccino fish's cup) with bevelled edges
    za, zb = 0.42, 1.02
    sl = lathe([(R(za) + 0.005, za), (R(za) + 0.03, za + 0.01), (R(za + 0.02) + 0.035, za + 0.03),
                (R(zb - 0.02) + 0.035, zb - 0.03), (R(zb) + 0.03, zb - 0.01), (R(zb) + 0.005, zb)], seg=64, color='red')
    parts.append(sl)
    # lid: rolled rim, raised dome, sip slot, drink-through notch
    lid = lathe([(0, H + 0.2), (0.3, H + 0.2), (0.34, H + 0.19), (0.38, H + 0.12), (0.47, H + 0.1), (0.52, H + 0.06),
                 (0.535, H + 0.02), (0.53, H - 0.03), (0.505, H - 0.05), (0.49, H - 0.02), (0, H - 0.02)], seg=64,
                color='light_gray')
    parts.append(lid)
    # stacking ridges on the lid + the cup's rolled lip peeking out under the lid rim
    parts.append(torus(0.36, 0.018, loc=(0, 0, H + 0.165), color='light_gray', seg=64, sides=6))
    parts.append(torus(0.43, 0.016, loc=(0, 0, H + 0.11), color='light_gray', seg=64, sides=6))
    parts.append(torus(R(H - 0.07), 0.025, loc=(0, 0, H - 0.07), color='white', seg=64, sides=8))
    # bottom rim
    parts.append(torus(r0 - 0.01, 0.022, loc=(0, 0, 0.03), color='white', seg=48, sides=6))
    slot = rbox(0.16, 0.06, 0.06, loc=(0, -0.24, H + 0.2), color='charcoal', r=0.02, seg=2)
    parts.append(slot)
    # coffee drip running from the slot down the lid and cup
    dp = [(0.0, -0.27, H + 0.19), (0.02, -0.36, H + 0.14), (0.03, -0.47, H + 0.1), (0.035, -0.53, H + 0.02),
          (0.04, -0.52, H - 0.12), (0.04, -0.515, H - 0.22)]
    drip = tube(dp, [0.025, 0.028, 0.03, 0.03, 0.028, 0.0], color='coffee', sides=8)
    parts.append(drip)
    parts.append(sphere(0.034, loc=(0.04, -0.512, H - 0.2), color='coffee', seg=8, rings=5))
    fit_max(parts, 2.0)
    styles = {
        'white': ('grad', dict(axis='z', base=lin('white'), k0=0.85, k1=1.0, amp=0.02)),
        'red': ('fabric', dict(base=lin('red'), scale=40.0, amp=0.06)),
        'light_gray': ('grad', dict(axis='z', lo='f0.85', hi='f1.0', base=lin('white'), k0=0.92, k1=0.98, amp=0.02)),
        'cream': ('plain', dict(var=0.0)), 'coffee': ('plain', dict(var=0.0)),
        'charcoal': ('plain', dict(base=lin('coffee', 0.4), var=0.0)),
    }
    return hd_finalize('Debris_Cup', parts, styles=styles, smooth=50, tex=512, ao=0.42, ao_dist=0.3, rough=0.45)


# =========================================================================================== pizza box
def debris_pizzabox():
    parts = []
    S = 2.0
    # tray (bottom) with folded walls
    tray = rbox(S - 0.04, S - 0.04, 0.24, loc=(0, 0, 0.12), color='tan', r=0.03, seg=2)
    color_faces(tray, lambda f: 'tan' if abs(f.normal.z) > 0.7 else 'wood_light')   # corrugated cut edges
    parts.append(tray)
    # lid: thin board hinged at the back, propped open a little at the front by the slice; soggy sag + curled corner
    lid = box(S, S, 0.06, color='tan', bevel=0.025, bseg=2)
    bm = bmesh.new(); bm.from_mesh(lid.data)
    bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if abs((e.verts[0].co - e.verts[1].co).z) < 1e-6],
                              cuts=8, use_grid_fill=True)
    bm.to_mesh(lid.data); bm.free()
    def lidwarp(p):
        x, y = p.x / (S / 2), p.y / (S / 2)
        z = p.z - 0.07 * (1 - x * x) * (1 - y * y)               # soggy sag
        z += 0.06 * max(0, x - 0.6) * max(0, -y - 0.5) * 12      # curled front-right corner
        return Vector((p.x, p.y, z))
    warp(lid, lidwarp)
    hinge = Vector((0, S / 2, 0.27))
    lid.data.transform(Matrix.Translation(hinge) @ Matrix.Rotation(D(-10), 4, 'X') @ Matrix.Translation((0, -S / 2, 0)))
    parts.append(lid)
    # front flap of the lid
    fl = rbox(S - 0.02, 0.05, 0.2, color='tan', r=0.02, seg=2)
    color_faces(fl, lambda f: 'tan' if abs(f.normal.y) > 0.7 else 'wood_light')
    fl.data.transform(Matrix.Translation(hinge) @ Matrix.Rotation(D(-10), 4, 'X') @ Matrix.Translation((0, -S - 0.0, -0.08)))
    parts.append(fl)
    # print on the lid: red roundel with a cartoon slice + "steam" bars
    T = Matrix.Translation(hinge) @ Matrix.Rotation(D(-10), 4, 'X') @ Matrix.Translation((0, -S / 2, 0.03))
    rd = cyl(0.6, 0.012, color='red', seg=48, loc=(0, 0.15, 0.0))
    rd.data.transform(T); parts.append(rd)
    rw = cyl(0.5, 0.014, color='cream', seg=48, loc=(0, 0.15, 0.0))
    rw.data.transform(T); parts.append(rw)
    # 'PIZZA' print: chunky red letter blocks + a green stripe (reads as a logo from afar)
    for k, w_ in enumerate((0.16, 0.12, 0.16, 0.16, 0.16)):
        bx = rbox(w_, 0.2, 0.012, color='red', r=0.004, seg=1, loc=(-0.42 + k * 0.21, -0.62, 0.008))
        bx.data.transform(T); parts.append(bx)
    gs = rbox(1.1, 0.06, 0.012, color='green', r=0.004, seg=1, loc=(0, -0.44, 0.008))
    gs.data.transform(T); parts.append(gs)
    sl_icon = prism([(-0.22, -0.2), (0.22, -0.2), (0.0, 0.28)], 0.02, color='yellow')
    sl_icon.data.transform(T @ Matrix.Translation((0, 0.0, 0.012)) @ Matrix.Rotation(D(90), 4, 'X'))
    parts.append(sl_icon)
    for (x, y) in ((-0.06, 0.0), (0.07, -0.08), (0.0, 0.12)):
        pp = cyl(0.045, 0.02, color='tomato', seg=12, loc=(x, y + 0.02, 0.024))
        pp.data.transform(T); parts.append(pp)
    cr = rbox(0.5, 0.08, 0.02, color='crust', r=0.008, seg=2, loc=(0, -0.2, 0.02))
    cr.data.transform(T); parts.append(cr)
    # the slice poking out of the front gap: wedge lying on the tray, tip drooping over the front edge (soggy)
    b0, b1, tip = Vector((-0.5, -0.05)), Vector((0.6, -0.3)), Vector((0.12, -1.62))
    def droop(p):
        over = max(0.0, -1.0 - p.y)
        return Vector((p.x, p.y, p.z - 0.55 * over * over - 0.05 * over))
    NSL = 10
    bm = bmesh.new()
    top, bot = [], []
    for i in range(NSL + 1):
        t = i / NSL
        l = b0.lerp(tip, t); r = b1.lerp(tip, t)
        rowt, rowb = [], []
        for j in range(5):
            q = l.lerp(r, j / 4)
            rowt.append(bm.verts.new(droop(Vector((q.x, q.y, 0.33)))))
            rowb.append(bm.verts.new(droop(Vector((q.x, q.y, 0.255)))))
        top.append(rowt); bot.append(rowb)
    for i in range(NSL):
        for j in range(4):
            bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
            bm.faces.new((bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j], bot[i][j]))
        bm.faces.new((top[i][0], bot[i][0], bot[i + 1][0], top[i + 1][0]))
        bm.faces.new((top[i + 1][4], bot[i + 1][4], bot[i][4], top[i][4]))
    for j in range(4):
        bm.faces.new((top[0][j + 1], bot[0][j + 1], bot[0][j], top[0][j]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    sl = from_bm(bm, 'cheese')
    sl = bev(sl, 0.012, 2, 40)
    parts.append(sl)
    # crust edge at the back (inside the box, visible through the gap)
    parts.append(tube([Vector((b0.x - 0.03, b0.y + 0.03, 0.31)), Vector(((b0.x + b1.x) / 2, (b0.y + b1.y) / 2 + 0.05, 0.33)),
                       Vector((b1.x + 0.03, b1.y + 0.02, 0.31))], 0.07, color='crust', sides=10))
    # pepperoni on the slice (follow the droop)
    for (u, v, rr) in ((0.45, 0.25, 0.1), (0.62, 0.65, 0.09), (0.3, 0.6, 0.09), (0.78, 0.45, 0.07), (0.86, 0.5, 0.06)):
        l = b0.lerp(tip, u); r = b1.lerp(tip, u)
        q = l.lerp(r, v)
        p0 = droop(Vector((q.x, q.y, 0.34)))
        p1 = droop(Vector((q.x, q.y - 0.02, 0.34)))
        pe = rcyl(rr, 0.03, color='tomato', seg=16, bv=0.008, bseg=2)
        nrm = Vector((0, -(p1.z - p0.z) / 0.02 * 0.02, 0.02)).normalized() if p1 != p0 else Vector((0, 0, 1))
        orient_to(pe, p0, nrm)
        parts.append(pe)
    # cheese strings / drips hanging off the tip and the tray edge
    tp = droop(Vector((tip.x, tip.y + 0.06, 0.3)))
    parts.append(tube([tp, tp + Vector((0.0, -0.02, -0.12)), tp + Vector((0.01, -0.03, -0.24))], [0.03, 0.025, 0.0],
                      color='cheese', sides=8))
    for x in (-0.15, 0.42):
        p0 = Vector((x, -1.0, 0.27))
        parts.append(tube([p0, p0 + Vector((0, -0.03, -0.08)), p0 + Vector((0, -0.04, -0.17))], [0.03, 0.026, 0.0],
                          color='cheese', sides=8))
    fit_max(parts, 2.0)
    styles = {
        'tan': ('speckle', dict(base=tint(lin('tan'), lin('wood_light'), 0.3), scale=1.6, dot_amt=0.09, amp=0.07,
                                dots=tint(lin('tan'), lin('coffee'), 0.45), ns=2.0)),     # grease spots
        'wood_light': ('fabric', dict(base=tint(lin('tan'), lin('wood_light'), 0.45), scale=160.0, amp=0.2)),
        'green': ('plain', dict(var=0.0)),
        'red': ('plain', dict(var=0.0, amp=0.03)), 'cream': ('plain', dict(var=0.0, amp=0.03)),
        'yellow': ('plain', dict(var=0.0)), 'tomato': ('speckle', dict(base=lin('tomato'), scale=40.0, dot_amt=0.05)),
        'crust': ('speckle', dict(base=lin('crust'), scale=30.0, dot_amt=0.05)),
        'cheese': ('skin', dict(axis='normal', back=lin('cheese', 1.05), belly=lin('cheese', 0.85), ns=8.0,
                                spots=lin('orange', 0.9), spot_scale=9.0, spot_amt=-0.08)),
    }
    return hd_finalize('Debris_PizzaBox', parts, styles=styles, smooth=45, tex=512, ao=0.45, ao_dist=0.3, rough=0.85,
                       normal=True)


# =========================================================================================== donut
def debris_donut():
    parts = []
    R, r = 0.66, 0.34
    dough = torus(R, r, color='bread', seg=48, sides=20)
    warp(dough, lambda p: Vector((p.x, p.y, p.z * 0.92)))
    parts.append(dough)
    # icing: top cap of the torus with a wavy drip edge, offset outward, thickened
    SEG, SID = 64, 16
    bm = bmesh.new()
    rings = []
    rnd = random.Random(5)
    for i in range(SEG):
        th = 2 * math.pi * i / SEG
        # icing covers tube angle range [-lo, pi + lo] measured from the outer equator up over the top to the inner
        wob = 0.22 * math.sin(5 * th + 0.4) + 0.12 * math.sin(11 * th + 1.3)
        drip = 0.35 * max(0, math.sin(7 * th + 2.0)) ** 6
        lo_out = 0.32 - max(0, wob) * 0.8 - drip      # outer edge (0 = outer equator, negative = below)
        lo_in = math.pi - 0.1 + max(0, -wob) * 0.3
        ring = []
        for j in range(SID + 1):
            phi = lo_out + (lo_in - lo_out) * j / SID
            rr = r + 0.03
            ring.append(bm.verts.new(((R + rr * math.cos(phi)) * math.cos(th), (R + rr * math.cos(phi)) * math.sin(th),
                                      rr * math.sin(phi) * 0.92 + 0.005)))
        rings.append(ring)
    for i in range(SEG):
        a, b_ = rings[i], rings[(i + 1) % SEG]
        for j in range(SID):
            bm.faces.new((a[j], b_[j], b_[j + 1], a[j + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=-0.035)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ic = from_bm(bm, 'pink')
    parts.append(ic)
    # sprinkles standing off the icing (on the upper surface only)
    cols = ['red', 'yellow', 'blue', 'white', 'lime', 'orange', 'purple']
    k = 0
    tries = 0
    while k < 60 and tries < 2000:
        tries += 1
        th = rnd.uniform(0, 2 * math.pi)
        phi = rnd.uniform(0.6, math.pi - 0.3)
        rr = r + 0.07
        c = Vector(((R + rr * math.cos(phi)) * math.cos(th), (R + rr * math.cos(phi)) * math.sin(th),
                    rr * math.sin(phi) * 0.92 + 0.005))
        n = Vector((math.cos(phi) * math.cos(th), math.cos(phi) * math.sin(th), math.sin(phi))).normalized()
        t = n.orthogonal().normalized()
        q = Matrix.Rotation(rnd.uniform(0, math.pi), 3, n) @ t
        L = 0.065
        parts.append(capsule(c - q * L, c + q * L, 0.024, cols[k % len(cols)], sides=5))
        k += 1
    fit_max(parts, 2.0)
    styles = {
        'bread': ('skin', dict(axis='absnz', back=lin('bread', 0.78), belly=tint(lin('bread'), lin('cream'), 0.55), ns=6.0)),
        'pink': ('grad', dict(axis='z', base=lin('pink'), c0=lin('hot_pink', 0.95), c1=tint(lin('pink'), (1, 1, 1), 0.2),
                              amp=0.03)),
    }
    for c in cols:
        styles[c] = ('plain', dict(var=0.0, amp=0.03))
    return hd_finalize('Debris_Donut', parts, styles=styles, smooth=60, tex=512, ao=0.4, ao_dist=0.2, rough=0.4)


# =========================================================================================== rubber duck
def debris_rubberduck():
    parts = []
    body = sphere((0.72, 0.95, 0.5), loc=(0, 0.12, 0.5), color='yellow', seg=32, rings=16)
    # flat-ish bottom + perky tail rising at the back
    def bw(p):
        z = max(p.z, 0.12 + 0.05 * ((p.x / 0.72) ** 2))
        t = max(0, (p.y - 0.45) / 0.65)
        z += 0.45 * t ** 2 * max(0, (p.z - 0.3)) / 0.7 * 2.0
        y = p.y + 0.12 * t ** 2 * max(0, p.z - 0.4)
        return Vector((p.x * (1 - 0.35 * t ** 2), y, z))
    warp(body, bw)
    parts.append(body)
    head = sphere(0.44, loc=(0, -0.55, 1.18), color='yellow', seg=28, rings=14)
    parts.append(head)
    # cheeks / neck blend
    parts.append(sphere((0.36, 0.36, 0.3), loc=(0, -0.45, 0.85), color='yellow', seg=20, rings=10))
    # beak: upper + lower bill
    ub = sphere((0.26, 0.24, 0.085), loc=(0, -0.97, 1.1), color='orange', seg=20, rings=10)
    warp(ub, lambda p: Vector((p.x * (1 - 0.25 * max(0, -0.9 - p.y) / 0.3), p.y, p.z + 0.04 * max(0, -0.85 - p.y) / 0.36)))
    parts.append(ub)
    lb = sphere((0.2, 0.18, 0.05), loc=(0, -0.92, 1.02), color='orange', seg=16, rings=8)
    parts.append(lb)
    # eyes (glossy black with highlights)
    for s in (-1, 1):
        glossy_eye(0.085, Vector((s * 0.22, -0.88, 1.32)), (s * 0.55, -1, 0.15), parts)
    # wings
    for s in (-1, 1):
        wg = sphere((0.1, 0.42, 0.22), loc=(s * 0.6, 0.25, 0.62), color='yellow', seg=20, rings=10)
        wg.data.transform(Matrix.Translation((s * 0.66, 0.25, 0.62)) @ Matrix.Rotation(D(-s * 12), 4, 'Y') @
                          Matrix.Rotation(D(14), 4, 'X') @ Matrix.Translation((-s * 0.66, -0.25, -0.62)))
        warp(wg, lambda p: Vector((p.x, p.y, p.z + 0.12 * max(0, p.y - 0.3))))
        parts.append(wg)
    # a little hair tuft
    parts.append(tube([(0, -0.55, 1.58), (0.02, -0.5, 1.7), (0.0, -0.42, 1.76)], [0.06, 0.04, 0.0], color='yellow', sides=8))
    fit_max(parts, 2.0)
    styles = {
        'yellow': ('grad', dict(axis='z', base=lin('yellow'), c0=lin('gold', 0.95), c1=tint(lin('yellow'), (1, 1, 1), 0.12),
                                amp=0.02)),
        'orange': ('grad', dict(axis='z', base=lin('orange'), k0=0.85, k1=1.05, amp=0.02)),
        'black': ('plain', dict(var=0.0, amp=0.0)), 'white': ('plain', dict(var=0.0, amp=0.0)),
    }
    return hd_finalize('Debris_RubberDuck', parts, styles=styles, smooth=60, tex=512, ao=0.35, ao_dist=0.25, rough=0.3)


# =========================================================================================== sock
def debris_sock():
    parts = []
    # centre line: cuff -> leg -> heel bend -> foot -> toe, lying on the water, crumpled
    ctrl = [Vector(p) for p in [(0.5, 1.0, 0.28), (0.45, 0.55, 0.3), (0.38, 0.1, 0.27), (0.3, -0.2, 0.27),
                                (0.12, -0.42, 0.26), (-0.3, -0.53, 0.25), (-0.72, -0.56, 0.24)]]
    # Catmull-Rom resample
    def cr(p0, p1, p2, p3, t):
        return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)
    pts = []
    P = [ctrl[0] * 2 - ctrl[1]] + ctrl + [ctrl[-1] * 2 - ctrl[-2]]
    for i in range(1, len(P) - 2):
        for k in range(8):
            pts.append(cr(P[i - 1], P[i], P[i + 1], P[i + 2], k / 8))
    pts.append(ctrl[-1])
    n = len(pts)
    s = [0.0]
    for i in range(1, n):
        s.append(s[-1] + (pts[i] - pts[i - 1]).length)
    L = s[-1]
    radii = []
    for i in range(n):
        t = s[i] / L
        r = 0.26 + 0.05 * math.exp(-((t - 0.54) / 0.06) ** 2)           # heel bulge
        r *= 1 + 0.06 * math.sin(t * 46) * (1 if t < 0.5 else 0.4)     # crumple folds
        if t > 0.94:                                                    # rounded toe
            r *= math.sqrt(max(0.0, 1 - ((t - 0.94) / 0.06) ** 2)) * 0.85 + 0.15 * (1 - (t - 0.94) / 0.06)
        radii.append(r)
    radii[-1] = 0.0
    # band colours: ribbed white cuff, red/navy stripes, white leg, red heel + toe
    def band(t):
        if t < 0.08:
            return 'cream'
        for a, b_, c in ((0.1, 0.15, 'red'), (0.18, 0.22, 'navy'), (0.25, 0.3, 'red')):
            if a <= t < b_:
                return c
        if 0.47 < t < 0.6 or t > 0.9:
            return 'red'
        return 'white'
    cols = [band(s[i] / L) for i in range(n - 1)]
    sk = tube(pts, radii, sides=16, colors=cols, cap=False)
    # flatten (it's a limp wet sock) + noise crumple
    off = Vector((2.3, 1.1, 0.4))
    warp(sk, lambda p: Vector((p.x, p.y, 0.26 + (p.z - 0.26) * 0.62)) + noise.noise_vector(p * 3.0 + off) * 0.03)
    sm(sk, 1)
    parts.append(sk)
    # cuff opening: dark inside + thick ribbed lip
    c0, c1 = pts[0], pts[1]
    d = (c0 - c1).normalized()
    ins = cyl(radii[0] * 0.92, 0.02, color='charcoal', seg=24)
    orient_to(ins, c0 - d * 0.06, d)
    warp(ins, lambda p: Vector((p.x, p.y, 0.26 + (p.z - 0.26) * 0.62)))
    parts.append(ins)
    lip = torus(radii[0] * 0.98, 0.045, color='cream', seg=32, sides=8)
    orient_to(lip, c0, d)
    warp(lip, lambda p: Vector((p.x, p.y, 0.26 + (p.z - 0.26) * 0.62)))
    parts.append(lip)
    fit_max(parts, 2.0)
    styles = {
        'white': ('fabric', dict(base=lin('white', 0.97), scale=90.0, amp=0.06)),
        'cream': ('fabric', dict(base=lin('white', 0.95), scale=50.0, amp=0.12)),
        'red': ('fabric', dict(base=lin('red'), scale=90.0, amp=0.06)),
        'navy': ('fabric', dict(base=lin('navy', 1.1), scale=90.0, amp=0.08)),
        'charcoal': ('plain', dict(base=lin('charcoal', 0.6), var=0.0)),
    }
    return hd_finalize('Debris_Sock', parts, styles=styles, smooth=60, tex=512, ao=0.42, ao_dist=0.25, rough=0.9)


# =========================================================================================== trumpet
def debris_trumpet():
    parts = []
    # axis: bell at the front (-Y), mouthpiece at the back (+Y); valves vertical in the middle
    zb = 0.0
    prof = []
    for k in range(17):
        t = k / 16
        y = 0.25 - t * 1.2                         # from y=0.25 (narrow) to -0.95 (mouth)
        r = 0.045 + 0.38 * t ** 3.2
        prof.append((r, y))
    # lathe around Z, then rotate so the axis is Y
    bell_o = [(r, -y) for (r, y) in prof]          # z = -y
    bell_o.append((0.4, 0.98))                       # rolled rim
    bell_o.append((0.39, 0.93))
    bl = lathe([(r, z) for r, z in bell_o], seg=26, color='gold')
    bl.data.transform(Matrix.Translation((0, 0, zb)) @ Matrix.Rotation(D(90), 4, 'X'))
    # open the mouth (drop the cap n-gon) and give the bell a real wall thickness so its inside is brass
    bmb = bmesh.new(); bmb.from_mesh(bl.data)
    cap = max(bmb.faces, key=lambda f: f.calc_area())
    bmb.faces.remove(cap)
    bmesh.ops.solidify(bmb, geom=bmb.faces[:], thickness=0.025)
    bmesh.ops.recalc_face_normals(bmb, faces=bmb.faces)
    bmb.to_mesh(bl.data); bmb.free()
    parts.append(bl)
    parts.append(torus(0.395, 0.022, color='gold', seg=40, sides=8, loc=(0, -0.955, zb), rot=(90, 0, 0)))
    # valves
    vy = [0.02, 0.17, 0.32]
    for y in vy:
        parts.append(rcyl(0.07, 0.5, loc=(0, y, 0.12), color='gold', seg=14, bv=0.015))
        parts.append(rcyl(0.085, 0.06, loc=(0, y, 0.39), color='gold', seg=14, bv=0.015))
        parts.append(rcyl(0.085, 0.07, loc=(0, y, -0.14), color='gold', seg=14, bv=0.015))
        parts.append(rcyl(0.025, 0.12, loc=(0, y, 0.47), color='brass', seg=10, bv=0.006))
        parts.append(rcyl(0.07, 0.035, loc=(0, y, 0.54), color='white', seg=14, bv=0.012))
    # lead pipe: mouthpiece -> valves (top tube)
    lp = [Vector((0, 1.0, 0.24)), Vector((0, 0.75, 0.24)), Vector((0, 0.5, 0.22)), Vector((0, 0.36, 0.2))]
    parts.append(tube(lp, [0.03, 0.035, 0.04, 0.045], color='gold', sides=10))
    mp = lathe([(0, 0), (0.03, 0.0), (0.035, 0.12), (0.07, 0.2), (0.075, 0.23), (0.05, 0.22), (0, 0.18)], seg=14,
               color='white')
    mp.data.transform(Matrix.Translation((0, 1.0, 0.24)) @ Matrix.Rotation(D(-90), 4, 'X'))
    parts.append(mp)
    # main tuning slide: U loop behind the valves (below)
    u = [Vector((0, 0.32, -0.1))]
    for k in range(9):
        a = math.pi * k / 8
        u.append(Vector((0, 0.68 + 0.14 * math.sin(a), -0.24 + 0.14 * math.cos(a))))
    u.append(Vector((0, 0.32, -0.38)))
    u.append(Vector((0, 0.05, -0.38)))
    u.append(Vector((0, -0.1, -0.3)))
    u.append(Vector((0, -0.12, -0.15)))
    parts.append(tube(u, 0.04, color='gold', sides=10))
    # bell pipe from the first valve back into the bell's narrow end
    bp = [Vector((0, 0.02, 0.0)), Vector((0, 0.2, 0.0)), Vector((0, 0.25, 0.0))]
    parts.append(tube([Vector((0, -0.05, 0.0)), Vector((0, 0.32, 0.0))], 0.045, color='gold', sides=10))
    # small 1st/3rd valve slides on the sides
    for s, y in ((1, 0.02), (-1, 0.32)):
        sl = [Vector((s * 0.07, y, -0.05)), Vector((s * 0.16, y, -0.05)), Vector((s * 0.2, y - 0.05 * s, -0.12)),
              Vector((s * 0.16, y, -0.2)), Vector((s * 0.07, y, -0.2))]
        parts.append(tube(sl, 0.028, color='gold', sides=10))
    # braces + water key
    parts.append(rcyl(0.018, 0.22, loc=(0, -0.3, 0.11), color='gold', seg=8, bv=0.004))
    parts.append(rcyl(0.018, 0.2, loc=(0, 0.62, 0.0), color='gold', seg=8, bv=0.004))
    parts.append(rbox(0.03, 0.12, 0.02, loc=(0, 0.55, -0.4), color='brass', r=0.008, seg=2))
    fit_max(parts, 2.0)
    styles = {
        'gold': ('metal', dict(base=tint(lin('gold'), lin('brass'), 0.4), axis='y', streak=30.0, amp=0.14)),
        'brass': ('metal', dict(base=lin('brass'), axis='z')),
        'dark_orange': ('grad', dict(axis='y', base=lin('brass', 0.85), k0=0.55, k1=1.0)),
        'white': ('grad', dict(axis='z', base=tint(lin('white'), lin('cream'), 0.4), k0=0.9, k1=1.05, amp=0.02)),
    }
    return hd_finalize('Debris_Trumpet', parts, styles=styles, smooth=50, tex=512, ao=0.4, ao_dist=0.25, rough=0.3,
                       metallic=0.35)


BUILDERS = {'Debris_Toast': debris_toast, 'Debris_Sneaker': debris_sneaker, 'Debris_Cup': debris_cup,
            'Debris_PizzaBox': debris_pizzabox, 'Debris_Donut': debris_donut, 'Debris_RubberDuck': debris_rubberduck,
            'Debris_Sock': debris_sock, 'Debris_Trumpet': debris_trumpet}
if __name__ == '__main__':
    run(BUILDERS)
