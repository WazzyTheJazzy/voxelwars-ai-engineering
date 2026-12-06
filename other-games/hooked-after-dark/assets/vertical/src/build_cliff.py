"""The Waterfall climb: Cliff_Ledge, Cliff_Chunk_A/B, Waterfall_Lip, Summit_Shrine.
Front = -Y (roblox -Z), up = +Z.   blender -b -P build_cliff.py -- [Name ...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *

LEDGE_TOP = 2.5
POOL_FLOOR = 1.5
POOL_C = Vector((0.0, -0.6, 0))


def blade(base, ang, lean, h, w, color, bend=0.35):
    """Tapered curved reed blade (same as world/Reeds)."""
    a = D(ang)
    d = Vector((math.cos(a), math.sin(a), 0))
    pts = []
    n = 6
    for i in range(n + 1):
        f = i / n
        out = lean * f + bend * f * f * h * 0.25
        pts.append(Vector(base) + d * out + Vector((0, 0, h * f - bend * f * f * h * 0.08)))
    radii = [w * (1 - i / n) ** 0.8 for i in range(n + 1)]
    radii[-1] = 0
    o = tube(pts, radii, color=color, sides=4)
    warp(o, lambda v: Vector((v.x, v.y, v.z)))
    return o


def reed_clump(parts, c, n, hmax, seed):
    rnd = random.Random(seed)
    cols = ['green', 'dark_green', 'olive', 'lime', 'green', 'moss']
    for k in range(n):
        a = rnd.uniform(0, 360)
        rr = rnd.uniform(0, 0.45)
        base = (c[0] + math.cos(D(a)) * rr, c[1] + math.sin(D(a)) * rr, c[2] - 0.05)
        parts.append(blade(base, a + rnd.uniform(-30, 30), rnd.uniform(0.15, 0.45), rnd.uniform(0.65, 1.0) * hmax,
                           rnd.uniform(0.11, 0.16), cols[k % len(cols)], bend=rnd.uniform(0.15, 0.35)))
    # one brown cattail head for character
    parts.append(tube([(c[0], c[1], c[2]), (c[0] + 0.1, c[1], c[2] + hmax * 0.7)], [0.05, 0.04], color='olive', sides=3))
    parts.append(tube([(c[0] + 0.1, c[1], c[2] + hmax * 0.53), (c[0] + 0.1, c[1], c[2] + hmax * 0.55),
                       (c[0] + 0.11, c[1], c[2] + hmax * 0.7), (c[0] + 0.11, c[1], c[2] + hmax * 0.72)],
                      [0.07, 0.12, 0.12, 0.07], color='chocolate', sides=8))


# ---------------------------------------------------------------- outlines (sdf + rays)
def sdf_rbox(p, hx, hy, r_front, r_back, c=Vector((0, 0, 0))):
    q = Vector((p.x - c.x, p.y - c.y))
    r = r_back if q.y > 0 else r_front
    dx = abs(q.x) - (hx - r); dy = abs(q.y) - (hy - r)
    out = Vector((max(dx, 0), max(dy, 0))).length
    return out + min(max(dx, dy), 0) - r


def ray_hit(c, u, f, level=0.0, tmax=40):
    lo, hi = 0.0, tmax
    for _ in range(50):
        m = (lo + hi) / 2
        if f(c + u * m) < level:
            lo = m
        else:
            hi = m
    return c + u * lo


def cliff_ledge():
    parts = []
    N = 80
    C = POOL_C
    dirs = [Vector((math.cos(2 * math.pi * k / N), math.sin(2 * math.pi * k / N), 0)) for k in range(N)]
    plate = lambda p: sdf_rbox(p, 9.0, 7.0, 3.2, 0.5)
    opening = lambda p: sdf_rbox(p, 4.0, 3.0, 1.0, 1.0, C)
    coping = lambda p: sdf_rbox(p, 5.1, 4.1, 1.9, 1.9, C)
    R0 = [ray_hit(C, u, opening) for u in dirs]
    R1 = [ray_hit(C, u, coping) for u in dirs]
    R3 = []
    R2 = []
    for k, u in enumerate(dirs):
        p = ray_hit(C, u, plate)
        back = p.y > 6.95
        if not back:
            j = 0.42 * noise.noise(Vector((k * 0.35, 1.3, 0.2))) + 0.18 * math.sin(k * 1.7)
            p = p + Vector((p.x - C.x, p.y - C.y, 0)).normalized() * (j - 0.25)
            p.y = min(p.y, 7.0)
            p.x = max(-8.82, min(8.82, p.x)); p.y = max(-6.82, p.y)
        R3.append(p)
        m = 0.9 + 0.5 * noise.noise(Vector((k * 0.5, 4.1, 0.0)))
        R2.append(ray_hit(C, u, plate, level=-m) if not back else ray_hit(C, u, plate, level=-0.35))
    # ---- top: coping ring, walkable stone, moss rim  (all exactly at LEDGE_TOP)
    bm = bmesh.new()
    T = LEDGE_TOP
    V = lambda ring, z: [bm.verts.new((p.x, p.y, z)) for p in ring]
    v0, v1, v2, v3 = V(R0, T), V(R1, T), V(R2, T), V(R3, T)
    # walkable band split into sub-rings so the stone can be mottled (still perfectly flat)
    subs = [v1]
    for fr in (0.3, 0.6):
        subs.append(V([a.lerp(b, fr) for a, b in zip(R1, R2)], T))
    subs.append(v2)
    kind = {}
    for k in range(N):
        k1 = (k + 1) % N
        kind[bm.faces.new((v0[k], v0[k1], v1[k1], v1[k]))] = 'bone'
        for si, (a, b) in enumerate(zip(subs, subs[1:])):
            c = (a[k].co + b[k1].co) / 2
            nz = noise.noise(c * 0.33 + Vector((5.0, 2.0, 1.0)))
            kind[bm.faces.new((a[k], a[k1], b[k1], b[k]))] = 'light_gray'
        kind[bm.faces.new((v2[k], v2[k1], v3[k1], v3[k]))] = 'moss'
    # ---- side walls: mossy lip, then tapering corbel down into the pillar
    #      (bottom depth mirrors the reed height so bbox centre == origin; set after the reeds)
    side_levels = [(T - 0.45, 0.18), (T - 1.2, 0.05), (0.2, -0.1), (-1.6, None)]
    ztop_decor = T + 2.5
    zbot = -ztop_decor
    B = Vector((0, 7.0, 0))
    levels = [(T - 0.45, 0.0), (T - 1.25, 0.03), (0.0, 0.12), (-1.6, 0.35), (-3.0, 0.62), (zbot, 0.85)]
    prev = v3
    rings_side = [v3]
    for li, (z, shrink) in enumerate(levels):
        ring = []
        for k, p in enumerate(R3):
            back = p.y > 6.95
            q = B + (p - B) * (1 - shrink)
            q.y = min(q.y, 7.0)
            if li == 0 and not back:   # mossy lip bulges out a touch
                q = q + Vector((p.x - C.x, p.y - C.y, 0)).normalized() * 0.18
                q.x = max(-9.0, min(9.0, q.x)); q.y = max(-7.0, q.y)
            if 0 < li < len(levels) - 1:
                n3 = noise.noise_vector(Vector((k * 0.4, li * 1.7, 0.5)))
                q = q + Vector((n3.x, 0 if back else n3.y, 0)) * 0.35
                zz = z + n3.z * 0.25
            else:
                zz = z
            q.y = min(q.y, 7.0)
            ring.append(bm.verts.new((q.x, q.y, zz)))
        for k in range(N):
            k1 = (k + 1) % N
            f = bm.faces.new((prev[k], ring[k], ring[k1], prev[k1]))
            kind[f] = ('side', li)
        prev = ring
        rings_side.append(ring)
    # bottom cap (fan)
    cb = sum((v.co for v in prev), Vector()) / N
    cv = bm.verts.new(cb)
    for k in range(N):
        kind[bm.faces.new((prev[k1 := (k + 1) % N], prev[k], cv))] = 'dark_gray'
    # ---- basin: vertical walls + floor
    w0 = V(R0, POOL_FLOOR)
    for k in range(N):
        k1 = (k + 1) % N
        kind[bm.faces.new((v0[k1], v0[k], w0[k], w0[k1]))] = 'cream'
    cf = bm.verts.new((C.x, C.y, POOL_FLOOR))
    for k in range(N):
        kind[bm.faces.new((w0[k], w0[(k + 1) % N], cf))] = 'sand'
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()

    def col(f):
        kd = kind.get(f, 'gray')
        if isinstance(kd, tuple):
            li = kd[1]
            c = f.calc_center_median()
            if c.y > 6.9 and abs(f.normal.y) > 0.9:
                return 'dark_gray'
            return 'gray'
        return kd
    body = from_bm(bm, col)
    parts.append(body)
    # ---- smooth stones lining the basin walls and floor (tops stay below the walkable top)
    rnd = random.Random(6)
    cols = ['light_gray', 'white', 'sand', 'bone', 'gray']
    for k in range(0, N, 3):
        p = R0[k]
        out = Vector((p.x - C.x, p.y - C.y, 0)).normalized()
        r = rnd.uniform(0.38, 0.5)
        st = ico((r, r, r * 0.75), loc=(p.x + out.x * r * 0.35, p.y + out.y * r * 0.35, POOL_FLOOR + 0.35 + rnd.uniform(0, 0.1)),
                 color='white', sub=2)
        st['prt'] = rnd.random()
        parts.append(st)
    for k in range(9):
        a = rnd.uniform(0, 2 * math.pi); rr = rnd.uniform(0.3, 1.0)
        x = C.x + math.cos(a) * 2.6 * rr; y = C.y + math.sin(a) * 1.7 * rr
        r = rnd.uniform(0.3, 0.5)
        pb = ico((r, r * 0.85, r * 0.3), loc=(x, y, POOL_FLOOR + 0.02), color='white', sub=2)
        pb['prt'] = rnd.random()
        parts.append(pb)
    # ---- decor on top: two reed clumps + mossy boulders at the back corners
    reed_clump(parts, (-6.9, -4.6, T), 11, 2.5, 3)
    reed_clump(parts, (7.3, 2.6, T), 9, 2.2, 8)
    for (x, y, s, sd) in [(-7.7, 5.6, 1.5, 1), (7.8, 5.7, 1.2, 2), (-8.0, 3.9, 0.8, 3)]:
        pts = rock_points(s * 1.6, s * 1.4, s * 1.1, n=14, seed=sd + 40)
        b = hull([Vector((x, y, T + s * 0.45)) + p for p in pts])
        b = bev(b, 0.12, 2, 35)
        parts.append(b)
    # little lily pad + flower floating spot is left to the game's water; add one pad on the stone rim
    mn, mx = bbox(parts)
    # mirror the decor height below so that bbox centre == origin (top stays at exactly LEDGE_TOP)
    for v in body.data.vertices:
        if abs(v.co.z - zbot) < 1e-4:
            v.co.z = -mx.z
    body.data.update()
    mn, mx = bbox(parts)
    print('[ledge] raw bbox z', round(mn.z, 3), round(mx.z, 3))
    styles = {'light_gray': ('flag', dict(base=lin('light_gray', 0.95), scale=0.55, var=0.14)),
              'bone': ('flag', dict(base=tint(lin('bone'), lin('light_gray'), 0.4), scale=1.4, grout=0.05, var=0.1)),
              'moss': ('skin', dict(axis='normal', back=lin('moss', 1.1), belly=lin('moss', 0.7), ns=2.5,
                                    spots=lin('lime', 0.8), spot_scale=2.0)),
              'gray': ('rock', dict(moss='moss', moss_thr=0.35, ns=0.35, dark=0.62, light=1.3, strata=0.6, bump=1.0)),
              'dark_gray': ('rock', dict(ns=0.4)),
              'cream': ('rock', dict(base=lin('light_gray'), ns=1.0, speck=False, dark=0.8, light=1.1)),
              'white': ('plain', dict(base=tint(lin('light_gray'), lin('sand'), 0.35), var=0.2, amp=0.05)),
              'sand': ('speckle', dict(scale=10.0, dot_amt=0.08)),
              'green': ('grad', dict(k0=0.6, k1=1.25)), 'dark_green': ('grad', dict(k0=0.6, k1=1.25)),
              'olive': ('grad', dict(k0=0.6, k1=1.25)), 'lime': ('grad', dict(k0=0.6, k1=1.1)),
              'chocolate': ('speckle', dict(scale=30.0, dot_amt=0.05))}
    o = hd_finalize('Cliff_Ledge', parts, styles=styles, center=True, origin=((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, 0.0),
                    smooth=40, tex=1024, ao=0.45, ao_dist=1.5, normal=True, rough=0.85)
    shift = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2))
    pc = Vector((C.x - shift.x, C.y - shift.y))
    note('Cliff_Ledge', ledgeTopY=LEDGE_TOP, poolFloorY=POOL_FLOOR,
         poolOpeningSize=[8.0, 6.0],
         poolCenter=[round(-pc.x, 3) + 0.0, round((LEDGE_TOP + POOL_FLOOR) / 2, 3), round(pc.y, 3)])
    return o


# ---------------------------------------------------------------- rock chunks
CHUNK_STYLES = {'gray': ('rock', dict(base=tint(lin('gray', 0.72), lin('tan'), 0.15), moss='moss', moss_thr=0.55, ns=0.22,
                                      dark=0.45, light=1.25, strata=0.45, var=0.15, bump=1.0,
                                      moss_col=lin('moss', 0.85)))}
def chunk_rock(pts_spec, seed):
    """Crisp bevelled boulders (convex hull of a squashed superellipsoid point cloud), slightly noise-warped."""
    parts = []
    for i, (sx, sy, sz, loc, rotz) in enumerate(pts_spec):
        pts = rock_points(sx, sy, sz, n=26, seed=seed + i * 5, top_jag=min(sx, sy, sz) * 0.12)
        o = hull(pts)
        o = bev(o, min(sx, sy, sz) * 0.035, 2, 32)
        off = Vector((seed * 1.3 + i, 2.0, 0.5))
        warp(o, lambda p: p + noise.noise_vector(p * (1.6 / min(sx, sy, sz)) + off) * min(sx, sy, sz) * 0.07)
        o.data.transform(Matrix.Translation(loc) @ Matrix.Rotation(D(rotz), 4, 'Z'))
        o['prt'] = (i * 0.37) % 1.0
        parts.append(o)
    return parts


def strata(o, seed, step=2.2, amp=0.35):
    """Push vertices in/out in horizontal bands -> layered cliff look."""
    for v in o.data.vertices:
        band = math.floor((v.co.z + seed) / step)
        k = 1 + amp * 0.1 * ((band * 7919) % 5 - 2)
        v.co.x *= k; v.co.y *= k
    o.data.update()


def cliff_chunk_a():
    spec = [(18, 15, 12, (0.5, 0.0, 6.0), 8), (11, 11, 8, (-4.0, -2.5, 11.0), -14), (9, 9, 6.5, (5.0, 3.0, 11.5), 30),
            (8, 7, 5, (6.5, -5.0, 2.5), 50), (6, 5.5, 4, (-7.0, 3.5, 2.0), 15), (5, 4.5, 3.2, (-1.0, 4.0, 11.8), 70),
            (4, 3.5, 2.6, (2.5, -6.2, 1.3), -30)]
    parts = chunk_rock(spec, 3)
    fit(parts, (20, 16, 18))
    return hd_finalize('Cliff_Chunk_A', parts, styles=CHUNK_STYLES, smooth=38, tex=512, ao=0.45, ao_dist=3.0,
                       normal=True, rough=0.9)


def prism_rock(r, h, sides, seed, loc, rotz=0.0, taper=0.9):
    rnd = random.Random(seed)
    pts = []
    for k in range(sides):
        a = 2 * math.pi * k / sides + rnd.uniform(-0.15, 0.15)
        rr = r * rnd.uniform(0.85, 1.05)
        pts.append(Vector((math.cos(a) * rr, math.sin(a) * rr, -h / 2)))
        pts.append(Vector((math.cos(a) * rr * taper, math.sin(a) * rr * taper, h / 2 - rnd.uniform(0, h * 0.18))))
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    bmesh.ops.convex_hull(bm, input=bm.verts)
    for v in [v for v in bm.verts if not v.link_faces]:
        bm.verts.remove(v)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=1, use_grid_fill=True)
    off = Vector((seed * 1.7, seed * 2.9, 0.3))
    for v in bm.verts:
        d = noise.noise_vector(v.co * (1.6 / r) + off)
        v.co += Vector((d.x, d.y, d.z * 0.5)) * r * 0.08
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, 'gray')
    o.data.transform(Matrix.Translation(loc) @ Matrix.Rotation(D(rotz), 4, 'Z'))
    return o


def cliff_chunk_b():
    """Tall stacked rock column: chunky 7-sided drums, each a bit narrower and twisted, mossy ledges."""
    parts = []
    z = 0.0
    drums = [(6.6, 5.0, 0.0, 0.0), (6.0, 4.6, 0.4, -0.3), (5.5, 4.8, -0.3, 0.4), (4.9, 4.4, 0.3, 0.1), (4.0, 3.4, -0.2, -0.2)]
    for i, (r, h, ox, oy) in enumerate(drums):
        pr = prism_rock(r, h + 0.3, 7, 30 + i, (ox, oy, z + h / 2), rotz=i * 23, taper=0.92)
        parts.append(bev(pr, 0.25, 2, 30))
        z += h
    # leaning side boulder + a small slab for an irregular silhouette
    parts += chunk_rock([(5.0, 4.4, 6.5, (4.6, -2.6, 3.2), 20), (3.6, 3.2, 2.4, (-4.4, 3.4, 1.2), -10),
                         (2.6, 2.4, 1.8, (-3.2, -3.9, 0.9), 40)], 91)
    fit(parts, (14, 22, 14))
    return hd_finalize('Cliff_Chunk_B', parts, styles=CHUNK_STYLES, smooth=38, tex=512, ao=0.45, ao_dist=3.0,
                       normal=True, rough=0.9)


# ---------------------------------------------------------------- waterfall lip
def waterfall_lip():
    """16 x 6 x 10: two jagged mossy banks, a smooth polished channel between them that runs along Y
    and pours over a rounded stone nose overhanging the front (-Y) face."""
    parts = []
    W = 3.0                         # channel half width (bed)
    NX = 28
    ys = [5.0, 4.0, 3.0, 2.0, 1.0, 0.0, -1.0, -1.8, -2.6, -3.2, -3.7, -4.1, -4.4, -4.65, -4.85, -5.0, -5.1, -5.17, -5.2]
    drop = [0.0, 0.035, 0.07, 0.105, 0.14, 0.18, 0.22, 0.26, 0.3, 0.34, 0.38, 0.44, 0.5, 0.62, 0.75, 0.92, 1.1, 1.32, 1.55]
    bm = bmesh.new()
    rows = []
    for yi, y in enumerate(ys):
        top = []
        for i in range(NX + 1):
            x = -W - 1.0 + (2 * W + 2.0) * i / NX
            u = max(-1.0, min(1.0, x / W))
            zb = 3.0 + 0.9 * u ** 4 + 0.4 * u ** 2 + max(0, abs(x) - W) * 0.3
            top.append((x, zb - drop[yi]))
        # slab underside: thick at the back, thinning to a rounded nose at the front
        thick = 1.6 if y > -2.6 else 1.6 - (-2.6 - y) / 2.6 * 1.0
        bot = [(x, z - thick - 0.6 * (abs(x) / (W + 1)) ** 2) for (x, z) in reversed(top)]
        prof = top + bot
        rows.append([bm.verts.new((x, y, z)) for (x, z) in prof])
    n = len(rows[0])
    kind = {}
    for ra, rb in zip(rows, rows[1:]):
        for i in range(n):
            i1 = (i + 1) % n
            kind[bm.faces.new((ra[i], ra[i1], rb[i1], rb[i]))] = 'bed' if i < NX else 'under'
    kind[bm.faces.new(list(reversed(rows[0])))] = 'under'
    kind[bm.faces.new(rows[-1])] = 'under'
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()

    def ccol(f):
        c = f.calc_center_median()
        if kind[f] == 'bed':
            return 'light_gray'
        return 'dark_gray'
    ch = from_bm(bm, ccol)
    parts.append(ch)
    # central rock under the slab, recessed behind the nose so the water falls clear
    core = facet_rock(7.4, 8.4, 2.8, seed=71, n=30, cuts=1, amt=0.05, loc=(0, 0.6, 1.4))
    for v in core.data.vertices:
        v.co.z = max(0.0, min(v.co.z, 2.2)); v.co.y = max(-3.9, min(v.co.y, 5.0))
    core.data.update()
    color_faces(core, lambda f: 'dark_gray')
    parts.append(core)
    # rock banks on both sides: jagged, mossy, rising to the full 6 height
    rnd = random.Random(12)
    for s in (-1, 1):
        for j, (y, sy, h, xo) in enumerate([(2.4, 5.8, 6.0, 0.0), (-1.8, 5.0, 5.4, 0.2), (-4.0, 2.4, 4.4, 0.5)]):
            sx = 5.6
            c = Vector((s * (W + sx / 2 - 0.8 + xo), y, h / 2))
            o = facet_rock(sx, sy, h, seed=s * 10 + j + 50, n=30, cuts=1, amt=0.06, loc=c, top_jag=0.8)
            for v in o.data.vertices:
                q = v.co
                q.x = s * max(abs(q.x), W - 0.1)       # never intrude into the channel
                q.x = max(-8.0, min(8.0, q.x))
                q.y = max(-5.0, min(5.0, q.y))
                q.z = max(0.0, min(6.0, q.z))
            o.data.update()
            parts.append(o)
        # mossy overhang tuft at the front corner of each bank + a fern
        reed_clump(parts, (s * 5.6, -3.4, 4.2), 6, 1.6, 20 + s)
    # pebbles resting on the channel shoulders
    for (x, y, r) in [(-2.7, 3.4, 0.5), (2.8, 0.6, 0.45), (-2.8, -2.6, 0.4), (2.6, -3.5, 0.32)]:
        u = x / W
        zb = 3.0 + 0.9 * u ** 4 + 0.4 * u ** 2 - 0.12
        parts.append(ico((r, r, r * 0.7), loc=(x, y, zb), color='white', sub=2))
    fit(parts, (16, 6, 10))
    styles = dict(CHUNK_STYLES)
    styles.update({'light_gray': ('grad', dict(axis='y', base=tint(lin('gray'), lin('teal'), 0.18), k0=1.05, k1=0.7,
                                               amp=0.08)),
                   'dark_gray': ('rock', dict(ns=0.5, dark=0.6, light=1.2, moss='moss', moss_thr=0.5)),
                   'white': ('plain', dict(base=tint(lin('gray'), lin('sand'), 0.3))),
                   'green': ('grad', dict(k0=0.6, k1=1.25)), 'dark_green': ('grad', dict(k0=0.6, k1=1.25)),
                   'olive': ('grad', dict(k0=0.6, k1=1.25)), 'lime': ('grad', dict(k0=0.6, k1=1.1)),
                   'moss': ('grad', dict(k0=0.6, k1=1.1)), 'chocolate': ('speckle', dict(scale=30.0, dot_amt=0.05))})
    o = hd_finalize('Waterfall_Lip', parts, styles=styles, smooth=40, tex=512, ao=0.45, ao_dist=1.5, normal=True,
                    rough=0.6)
    note('Waterfall_Lip', notes='Smooth channel (6 wide) runs along Z and pours over the rounded nose at the front (-Z) edge, '
                               'which overhangs the rock below it by ~1.3 studs; spawn the waterfall sheet at the front edge, '
                               'bed centre about 0.4 above the bbox centre.')
    return o


# ---------------------------------------------------------------- summit shrine
def summit_shrine():
    parts = []
    # stepped plinth
    parts.append(box(10, 10, 0.8, loc=(0, 0, 0.4), color='gray', bevel=0.15, bseg=3))
    parts.append(box(8.6, 8.6, 0.7, loc=(0, 0, 1.15), color='light_gray', bevel=0.12, bseg=3))
    # front steps (-Y) cut into the lower plinth look
    parts.append(box(3.2, 0.9, 0.35, loc=(0, -4.6, 0.95), color='light_gray', bevel=0.06, bseg=3))
    # moss creeping on the plinth corners
    for (x, y) in [(-4.6, -4.4), (4.5, 4.5), (-4.4, 4.6)]:
        m = sphere((1.3, 1.0, 0.25), loc=(x, y, 0.82), color='moss', seg=12, rings=5)
        jitter(m, 0.1, 1.0, seed=int(x * 3))
        sm(m, 1)
        parts.append(m)
    # four pillars with rune bands
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 3.2, sy * 3.2
            parts.append(box(1.6, 1.6, 0.5, loc=(x, y, 1.75), color='gray', bevel=0.08, bseg=3))
            parts.append(lathe([(0.62, 2.0), (0.66, 2.08), (0.55, 2.3), (0.55, 3.5), (0.55, 5.0), (0.55, 5.7), (0.66, 5.92),
                                (0.62, 6.0)], seg=16, color='light_gray', loc=(x, y, 0)))
            parts.append(rcyl(0.6, 0.35, loc=(x, y, 3.9), color='glow_cyan', seg=16, bv=0.05))
            parts.append(box(1.6, 1.6, 0.5, loc=(x, y, 6.2), color='gray', bevel=0.08, bseg=3))
    # altar with glowing bowl in the middle
    parts.append(box(2.2, 2.2, 1.6, loc=(0, 0, 2.3), color='gray', bevel=0.15, bseg=3))
    parts.append(lathe([(0, 3.1), (0.6, 3.1), (1.05, 3.5), (0.95, 3.6), (0, 3.4)], seg=20,
                       colors=['gold', 'gold', 'gold', 'glow_cyan']))
    # roof: slab + stepped pyramid
    parts.append(box(9.0, 9.0, 0.6, loc=(0, 0, 6.75), color='gray', bevel=0.12, bseg=3))
    parts.append(box(7.6, 7.6, 0.5, loc=(0, 0, 7.3), color='dark_teal', bevel=0.1, bseg=3))
    pyr = lathe([(5.0, 7.55), (3.4, 8.3), (1.4, 9.0), (0.9, 9.05)], seg=4, color='teal')
    xf(pyr, rot=(0, 0, 45))
    pyr = bev(pyr, 0.08, 2, 20)
    parts.append(pyr)
    # gold trim ring under the roof
    parts.append(box(9.2, 9.2, 0.18, loc=(0, 0, 6.5), color='gold', bevel=0.05, bseg=2))
    # crystal pedestal + rainbow crystal on top
    parts.append(rcyl(1.5, 0.45, loc=(0, 0, 9.2), color='gold', seg=24, bv=0.08))
    cs = [(0, 0, 0.55, 1.7, 0, 'purple', 'lavender'), (0.55, 0.15, 0.32, 0.9, 25, 'red', 'salmon'),
          (0.05, 0.6, 0.3, 1.0, 25, 'yellow', 'gold'), (-0.55, 0.1, 0.32, 0.95, 25, 'lime', 'green'),
          (0.0, -0.6, 0.32, 1.05, 25, 'cyan', 'teal'), (0.4, -0.45, 0.24, 0.6, 35, 'orange', 'dark_orange'),
          (-0.4, -0.45, 0.24, 0.65, 35, 'hot_pink', 'pink'), (-0.4, 0.5, 0.24, 0.6, 35, 'blue', 'sky')]
    cs = [(x * 1.5, y * 1.5, r * 1.5, h * 1.6, t, a, b) for (x, y, r, h, t, a, b) in cs]
    for (x, y, r, h, tilt, c1, c2) in cs:
        o = crystal(r, h, r * 1.4, (x, y, 9.35), color=c1, side2=c1, spin=x * 40, base_sink=0.2)
        o = bev(o, 0.04, 2, 20)
        if tilt:
            a = math.atan2(y, x)
            axis = Vector((-math.sin(a), math.cos(a), 0))
            p = Vector((x, y, 9.35))
            o.data.transform(Matrix.Translation(p) @ Matrix.Rotation(D(tilt), 4, axis) @ Matrix.Translation(-p))
        parts.append(o)
    fit(parts, (10, 12, 10))
    styles = {c: ('crystal', dict(axis='z', lo='f0.78', hi='f1.0', k0=0.45, k1=1.25, white=0.4)) for c in
              ('purple', 'red', 'yellow', 'lime', 'cyan', 'orange', 'hot_pink', 'blue')}
    styles.update({'gray': ('rock', dict(ns=0.6, dark=0.75, light=1.2, moss='moss', moss_thr=0.75, speck=False)),
                   'light_gray': ('rock', dict(base=tint(lin('light_gray'), lin('cream'), 0.3), ns=0.8, dark=0.85,
                                               light=1.1, speck=False)),
                   'dark_teal': ('plain', {}), 'teal': ('flag', dict(base=lin('teal'), scale=1.5, var=0.12)),
                   'gold': ('metal', dict(axis='z')), 'glow_cyan': ('glow', dict(white=0.3)),
                   'moss': ('grad', dict(k0=0.8, k1=1.2))})
    return hd_finalize('Summit_Shrine', parts, styles=styles, smooth=35, tex=512, ao=0.45, ao_dist=1.2, rough=0.6)


BUILDERS = {'Cliff_Ledge': cliff_ledge, 'Cliff_Chunk_A': cliff_chunk_a, 'Cliff_Chunk_B': cliff_chunk_b,
            'Waterfall_Lip': waterfall_lip, 'Summit_Shrine': summit_shrine}
if __name__ == '__main__':
    run(BUILDERS)
