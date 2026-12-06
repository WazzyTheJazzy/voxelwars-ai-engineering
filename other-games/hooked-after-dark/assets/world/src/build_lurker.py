"""Lurker_Head + Lurker_Eye (HD).  Blender: front = -Y, up = +Z.

Head: boolean-fused cranium/turrets/neck -> voxel remesh -> smooth -> displaced bumpy skin
(warts + ridges) -> decimated to budget; layered curved fangs on wet gums, heavy brow ridges with
bone spurs, crest fins and side frills with membranes + ribs, ridged bone horns.
The eye sockets stay EMPTY (Lurker_Eye is placed by the game at the manifest eyeOffsets).
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *

EYE_L = Vector((-6.34, -9.925, 5.115))   # pre-fit socket centers (blender coords), tuned so the fitted
EYE_R = Vector((6.34, -9.925, 5.115))   # offsets match the original contract (-6.28, 4.04, -10.53)
TARGET = (26, 28, 22)                # blender x, y, z  (= roblox 26 x 22 x 28)
HI = []                              # high-res copies (normal-map bake source)


def boolean_union(o, other):
    m = o.modifiers.new('u', 'BOOLEAN')
    m.operation = 'UNION'; m.object = other; m.solver = 'EXACT'
    apply_mods(o)
    bpy.data.objects.remove(other, do_unlink=True)
    return o


def remesh(o, voxel):
    m = o.modifiers.new('rm', 'REMESH')
    m.mode = 'VOXEL'; m.voxel_size = voxel
    m.use_smooth_shade = True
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


def smoothstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def bumps(scale, amp, seed=0, ridge=0.0):
    """Displacement function: rounded warts (voronoi) + fbm lumps (+ optional ridges)."""
    off = Vector((seed * 3.1, seed * 1.7, seed * 2.3))

    def f(p, n):
        q = p * scale + off
        d = noise.voronoi(q, distance_metric='DISTANCE', exponent=2.5)[0]
        wart = max(0.0, 1.0 - d[0] / 0.55) ** 2
        lump = noise.fractal(p * scale * 0.35 + off, 0.6, 2.0, 3)
        r = 0.0
        if ridge:
            r = (1 - abs(noise.noise(p * scale * 0.25 + off * 2))) ** 3 * ridge
        return amp * (wart * 0.8 + lump * 0.6 + r)
    return f


def fang(base, direction, length, r, curl=Vector((0, 0.25, 0)), color='bone', sides=6):
    d = Vector(direction).normalized()
    b = Vector(base)
    pts = [b - d * r * 0.6, b + d * length * 0.33 + curl * 0.15 * length,
           b + d * length * 0.7 + curl * 0.45 * length, b + d * length + curl * length * 0.8]
    P = smooth_path(pts, 2)
    rad = [r * (1 - (i / (len(P) - 1)) ** 1.15) for i in range(len(P))]
    rad[-1] = 0.0
    t = tube(P, rad, color=color, sides=sides)
    jitter(t, r * 0.06, 2.0, seed=int(abs(b.x * 7 + b.y * 3)))
    return t


def lurker_head():
    parts = []
    HI.clear()
    # ---------------- cranium / upper jaw: one deformed sphere
    head = sphere((9.8, 13.0, 7.6), loc=(0, 0.5, 2.5), color='dark_teal', seg=64, rings=40)

    def shape(p):
        c = 2.5
        low = smoothstep(c + 4, c - 7, p.z)
        p.x *= 1.0 + 0.2 * low
        if p.y < 0:
            p.y *= 1.0 + 0.08 * low
        if p.y < -4 and p.z > c:
            p.z -= (p.z - c) * 0.25 * smoothstep(-4, -13, p.y)
        if p.z < -3.4:
            p.z = -3.4 - (p.z + 3.4) * 0.15
        # nostril bumps / snout ridge
        return p
    warp(head, shape)
    for e in (EYE_L, EYE_R):
        m = sphere((4.4, 4.2, 4.3), loc=e + Vector((0, 3.0, 0.3)), color='dark_teal', seg=40, rings=24)
        boolean_union(head, m)
    neck = lathe([(0, -9.0), (9.5, -9.0), (10.0, -7.5), (9.6, -5.0), (8.0, -1.5), (0, -1.0)], seg=48,
                 color='dark_teal', loc=(0, 5.0, 0), bevel=0)
    xf(neck, scale=(1.0, 0.85, 1.0))
    xf(neck, loc=(0, 0.75, 0))
    boolean_union(head, neck)
    # nostril mounds on the snout
    for s in (-1, 1):
        nm = sphere((1.3, 1.1, 0.9), loc=(s * 2.2, -12.0, 3.3), color='dark_teal', seg=20, rings=12)
        boolean_union(head, nm)
    # heavy brow ridges + lid rolls fused into the skull (angry V toward the snout)
    for s in (-1, 1):
        e = EYE_R if s > 0 else EYE_L
        pts = [e + Vector((s * -4.0, -0.9, 0.6)), e + Vector((s * -2.2, -0.9, 2.5)),
               e + Vector((s * 0.6, -0.4, 3.75)), e + Vector((s * 3.0, 1.0, 4.0)), e + Vector((s * 4.8, 3.4, 3.2))]
        P = smooth_path(pts, 4)
        rad = [1.25 * math.sin(math.pi * min(1, 0.12 + 0.88 * i / (len(P) - 1))) ** 0.5 + 0.3 for i in range(len(P))]
        brow = tube(P, rad, color='dark_teal', sides=16, flat=(1.0, 0.75))
        boolean_union(head, brow)
        lid = torus(3.5, 0.75, loc=e + Vector((0, -0.6, 0)), rot=(90, 0, 0), color='dark_teal', seg=40, sides=12)
        boolean_union(head, lid)
        # cheek ridge under the eye
        ck = tube(smooth_path([e + Vector((s * -2.5, -0.2, -3.4)), e + Vector((s * 1.0, 0.8, -3.9)),
                               e + Vector((s * 4.2, 3.0, -3.3))], 4), [0.5, 0.7, 0.8, 0.8, 0.75, 0.6, 0.45, 0.35, 0.2],
                  color='dark_teal', sides=12)
        boolean_union(head, ck)
    remesh(head, 0.26)
    smooth(head, 0.6, 5)
    # sockets (after remesh so the cavity stays crisp)
    for e in (EYE_L, EYE_R):
        cut = sphere((3.3, 3.6, 3.3), loc=e + Vector((0, 0.4, 0)), color='black', seg=48, rings=28)
        boolean_diff(head, cut)
    for s in (-1, 1):
        cut = sphere((0.55, 0.7, 0.45), loc=(s * 2.3, -12.9, 3.5), color='black', seg=16, rings=10)
        boolean_diff(head, cut)
    # bumpy skin: displace along normals (not inside sockets / palate)
    bf = bumps(0.62, 0.5, seed=3, ridge=0.7)

    def disp(p, n):
        for e in (EYE_L, EYE_R):
            if (p - (e + Vector((0, 0.4, 0)))).length < 3.9:
                return 0.0
        if p.z < -3.0 and n.z < -0.5:
            return 0.0
        return bf(p, n) * (0.55 + 0.45 * smoothstep(-3, 6, p.z))
    displace_normal(head, disp)

    def hcol(f):
        c = f.calc_center_median()
        n = f.normal
        if c.z < -3.0 and n.z < -0.6 and c.y < 7:
            return 'dark_red:flesh'
        for e in (EYE_L, EYE_R):
            cc = e + Vector((0, 0.4, 0))
            if (c - cc).length < 3.7:
                return 'black:socket'
        if abs(c.x) < 2.9 and c.y < -11.6 and 2.6 < c.z < 4.4 and (c - Vector((math.copysign(2.3, c.x), -12.9, 3.5))).length < 0.85:
            return 'black:socket'
        return 'dark_teal:skin'
    recolor(head, hcol)
    HI.append(dup(head))
    decimate_to(head, 5400)
    parts.append(head)

    # ---------------- lower jaw (hinged open)
    jaw = sphere((10.6, 12.0, 3.8), loc=(0, -0.5, -5.6), color='dark_teal', seg=56, rings=28)

    def jshape(p):
        top = -4.6
        if p.z > top:
            p.z = top + (p.z - top) * 0.1
        if p.y < -6:
            p.z -= smoothstep(-6, -12, p.y) * 0.8
        return p
    warp(jaw, jshape)
    jb = bumps(0.6, 0.3, seed=7)
    displace_normal(jaw, lambda p, n: 0.0 if n.z > 0.6 else jb(p, n))

    def jcol(f):
        c = f.calc_center_median()
        if f.normal.z > 0.7 and c.z > -5.0:
            return 'dark_red:flesh'
        if f.normal.z < -0.45:
            return 'teal:belly'
        return 'dark_teal:skin'
    recolor(jaw, jcol)
    jaw_hi = dup(jaw)
    decimate_to(jaw, 1700)
    jparts = [jaw]
    # tongue
    tongue = sphere((4.6, 7.0, 1.5), loc=(0, -2.0, -4.4), color='red:flesh', seg=22, rings=12)
    warp(tongue, lambda p: Vector((p.x, p.y, max(p.z, -4.6) + 0.18 * math.cos(p.x * 0.9) - 0.25 * (p.x / 4.6) ** 2)))
    jparts.append(tongue)
    # lower gum ridge + two rows of teeth pointing up
    random.seed(11)
    rim = []
    for i in range(25):
        a = D(-80 + 160 * i / 24)
        rim.append(Vector((9.3 * math.sin(a), -0.5 - 10.6 * math.cos(a), -5.0 - smoothstep(-6, -12, -0.5 - 10.6 * math.cos(a)) * 0.8)))
    jparts.append(tube(rim, 0.75, color='dark_red:gum', sides=8))
    for i in range(13):
        a = D(-78 + 156 * i / 12)
        x = 9.3 * math.sin(a)
        y = -0.5 - 10.6 * math.cos(a)
        big = abs(abs(math.degrees(a)) - 30) < 9
        L = (4.1 if big else 2.2 + random.random() * 1.1)
        r = (1.0 if big else 0.6 + random.random() * 0.22)
        z0 = -5.0 - (smoothstep(-6, -12, y) * 0.8)
        inward = Vector((-math.sin(a), math.cos(a), 0)) * 0.12
        jparts.append(fang((x, y, z0), Vector((0, 0, 1)) + Vector((random.uniform(-.1, .1), random.uniform(-.1, .1), 0)),
                           L, r, curl=inward + Vector((0, 0.18, 0))))
    for i in range(8):
        a = D(-70 + 140 * i / 7)
        x = 8.0 * math.sin(a)
        y = 0.4 - 9.0 * math.cos(a)
        z0 = -4.9 - (smoothstep(-6, -12, y) * 0.7)
        jparts.append(fang((x, y, z0), (0, 0.15, 1), 1.4 + random.random() * 0.7, 0.42 + random.random() * 0.1,
                           curl=Vector((0, 0.3, 0)), sides=7))
    hinge = Vector((0, 8.0, -4.5))
    for p in jparts + [jaw_hi]:
        p.data.transform(Matrix.Translation(hinge) @ Matrix.Rotation(D(13), 4, 'X') @ Matrix.Translation(-hinge))
    HI.append(jaw_hi)
    parts += jparts

    # ---------------- throat
    parts.append(sphere((9.0, 6.0, 4.0), loc=(0, 3.0, -4.6), color='black:throat', seg=20, rings=10))

    # ---------------- upper gum + two rows of fangs pointing down
    random.seed(5)
    rim = []
    for i in range(27):
        a = D(-84 + 168 * i / 26)
        rim.append(Vector((10.3 * math.sin(a), 0.5 - 11.6 * math.cos(a), -2.75)))
    parts.append(tube(rim, 0.8, color='dark_red:gum', sides=8))
    for i in range(15):
        a = D(-80 + 160 * i / 14)
        x = 10.3 * math.sin(a)
        y = 0.5 - 11.6 * math.cos(a)
        big = abs(abs(math.degrees(a)) - 22) < 8
        L = (5.0 if big else 2.3 + random.random() * 1.4)
        r = (1.1 if big else 0.66 + random.random() * 0.26)
        inward = Vector((-math.sin(a), math.cos(a), 0)) * 0.15
        parts.append(fang((x, y, -2.6), Vector((random.uniform(-.1, .1), random.uniform(-.1, .1), -1)), L, r,
                          curl=inward + Vector((0, 0.15, 0))))
    for i in range(9):
        a = D(-72 + 144 * i / 8)
        x = 8.9 * math.sin(a)
        y = 1.2 - 10.0 * math.cos(a)
        parts.append(fang((x, y, -2.7), (0, 0.15, -1), 1.6 + random.random() * 0.8, 0.45 + random.random() * 0.1,
                          curl=Vector((0, 0.3, 0)), sides=7))

    # ---------------- bony spurs along the brow ridges
    for s in (-1, 1):
        e = EYE_R if s > 0 else EYE_L
        for k, (dx, dy, dz) in enumerate(((0.6, -0.3, 4.6), (2.6, 0.9, 4.9), (4.3, 2.7, 4.2))):
            q = e + Vector((s * dx, dy, dz))
            parts.append(fang(q, (s * 0.35, 0.75, 0.8), 1.5 - 0.25 * k, 0.48 - 0.07 * k,
                              curl=Vector((0, 0.35, 0.05)), color='bone', sides=7))

    # ---------------- dorsal crest: spiky membrane fins with ribs, forehead -> neck
    crest = [(-7.0, 7.5, 1.6), (-4.4, 8.6, 2.3), (-1.6, 9.2, 2.75), (1.3, 9.4, 2.9), (4.2, 9.0, 2.85), (7.0, 8.0, 2.6),
             (9.6, 6.4, 2.25), (11.8, 4.4, 1.8)]
    for i, (y, z, h) in enumerate(crest):
        w = 3.3
        poly = [(-w / 2, -1.2), (w / 2, -1.2), (w * 0.55, h * 0.3), (w * 1.0, h * 0.98), (w * 0.62, h * 0.62),
                (w * 0.45, h * 0.82), (w * 0.15, h * 0.5), (-w * 0.05, h * 0.62), (-w * 0.3, h * 0.25)]
        f = prism(poly, 0.5, color='teal:fin', bevel=0.18, bseg=2)
        rib = tube(smooth_path([(-w * 0.25, 0, -0.9), (w * 0.35, 0, h * 0.45), (w * 0.98, 0, h * 0.96)], 2),
                   [0.38, 0.32, 0.24, 0.14, 0.0], color='charcoal:skin', sides=6)
        for q in (f, rib):
            q.data.transform(Matrix.Translation((0, y, z)) @ Matrix.Rotation(D(-15 - i * 3), 4, 'X') @
                             Matrix.Rotation(D(-90), 4, 'Z'))
            parts.append(q)
    # bone horns curving up and back, ridged
    for s in (-1, 1):
        pts = [(s * 6.3, 1.5, 7.0), (s * 8.2, 3.4, 8.6), (s * 9.2, 6.2, 9.4), (s * 9.4, 9.0, 9.5), (s * 9.0, 11.4, 8.8)]
        P = smooth_path(pts, 4)
        n = len(P) - 1
        rad = [(1.55 * (1 - i / n) ** 0.9) * (1 - 0.07 * (math.sin(i * 1.9) > 0.3)) for i in range(n + 1)]
        rad[-1] = 0.0
        parts.append(tube(P, rad, color='bone:horn', sides=12))

    # ---------------- side frills (fan fins behind the jaw)
    for s in (-1, 1):
        rays = [(-55, 5.0), (-25, 7.0), (5, 8.0), (35, 7.2), (65, 5.4)]
        poly = [(0.0, -1.6)]
        for k, (ang, ln) in enumerate(rays):
            aa = D(ang)
            poly.append((math.cos(aa) * ln, math.sin(aa) * ln))
            if k < len(rays) - 1:
                a2 = D((ang + rays[k + 1][0]) / 2)
                l2 = min(ln, rays[k + 1][1]) * 0.68
                poly.append((math.cos(a2) * l2, math.sin(a2) * l2))
        poly.append((0.0, 1.6))
        mem = prism(poly, 0.45, color='teal:fin', bevel=0.16, bseg=2)
        group = [mem]
        for (ang, ln) in rays:
            aa = D(ang)
            P = smooth_path([(0.3, 0, 0), (math.cos(aa) * ln * 0.55, 0.15, math.sin(aa) * ln * 0.55),
                             (math.cos(aa) * ln * 1.1, 0, math.sin(aa) * ln * 1.1)], 3)
            rr = [0.45 * (1 - i / (len(P) - 1)) + 0.02 for i in range(len(P))]
            rr[-1] = 0.0
            group.append(tube(P, rr, color='charcoal:skin', sides=6))
        M = Matrix.Translation((s * 9.0, 4.5, 0.8)) @ Matrix.Diagonal((s, 1, 1, 1)) @ \
            Matrix.Rotation(D(62), 4, 'Z') @ Matrix.Rotation(D(10), 4, 'Y')
        for q in group:
            q.data.transform(M)
            if s < 0:
                q.data.flip_normals()
            parts.append(q)

    # ---------------- glowing cyan spots along the cheeks (night accent)
    for s in (-1, 1):
        for k in range(5):
            y = -5.0 + k * 2.6
            z = -0.7 + k * 0.45
            x = s * (11.35 - abs(y + 1) * 0.08)
            r = 0.5 - 0.05 * abs(k - 2)
            parts.append(ico(r, loc=(x, y, z), color='glow_cyan', sub=2))
        for k in range(3):
            parts.append(ico(0.3, loc=(s * (6.0 + k * 1.6), -9.0 + k * 3.0, 9.3 - k * 0.2), color='glow_cyan',
                             sub=1))

    low_head, low_jaw = parts[0], jparts[0]
    hi_parts = [dup(p) for p in parts if p not in (low_head, low_jaw)] + HI
    o = finalize('Lurker_Head', parts, center=False, bake=False)
    hi = finalize('Lurker_Head_hi', hi_parts, center=False, bake=False, weighted=False)
    M = fit_and_center(o)
    hi.data.transform(M)
    return bake_asset(o, hires=hi)


def fit_and_center(o):
    me = o.data
    xs = [v.co for v in me.vertices]
    mn = Vector((min(p.x for p in xs), min(p.y for p in xs), min(p.z for p in xs)))
    mx = Vector((max(p.x for p in xs), max(p.y for p in xs), max(p.z for p in xs)))
    c = (mn + mx) / 2
    dim = mx - mn
    s = Vector((TARGET[0] / dim.x, TARGET[1] / dim.y, TARGET[2] / dim.z))
    M = Matrix.Diagonal((s.x, s.y, s.z, 1)) @ Matrix.Translation(-c)
    me.transform(M)
    me.update()
    eyes = []
    for e in (EYE_L, EYE_R):
        p = M @ e
        eyes.append([round(p.x, 2), round(p.z, 2), round(p.y, 2)])
    print('[lurker] scale', s, 'eyes roblox', eyes)
    ex_path = WORLD + '/src/extra_notes.json'
    ex = json.load(open(ex_path)) if os.path.exists(ex_path) else {}
    ex['Lurker_Head'] = {
        'eyeOffsets': eyes,
        'notes': (f'Eye sockets are empty. Place one Lurker_Eye at each eyeOffsets entry '
                  f'(Roblox studs, relative to the head origin = bbox center, head unrotated; '
                  f'left eye first). Eyes face front (-Z) like the head. Mouth is open (lower jaw dropped). '
                  f'Small glow_cyan cheek spots can be Neon too.'),
    }
    json.dump(ex, open(ex_path, 'w'), indent=1)
    return M


# ===================================================================== eye
def k_eyeball(g, c, C, p):
    """Glowing reptile iris: hot centre -> amber rim, radial fibres, dark limbal ring, baked highlight."""
    x, y, z = c.px, c.py, c.pz
    r = g.m('SQRT', g.add(g.mul(x, x), g.mul(z, z)))
    rn = g.mul(r, 1 / 3.0)
    ang = g.m('ARCTAN2', z, x)
    fib = g.noise(g.vec(g.mul(ang, 6.0), g.mul(rn, 3.0), 0.0), scale=3.0, detail=4)
    hot = g.rgb((1.0, 1.0, 0.75))
    yel = g.rgb(C)
    amb = g.rgb((1.0, 0.45, 0.04))
    col = g.mix(hot, yel, g.ss(0.05, 0.45, rn))
    col = g.mix(col, amb, g.ss(0.55, 0.95, rn))
    col = g.cmul(col, g.remap(fib, 0.3, 0.7, 0.78, 1.12))
    # dark limbal ring
    col = g.mix(col, g.rgb((0.25, 0.08, 0.0)), g.mul(g.ss(0.86, 0.97, rn), 0.85))
    # baked specular highlight (upper left)
    hl = g.v('LENGTH', g.v('SUBTRACT', g.vec(x, 0.0, z), (-1.0, 0.0, 1.15)))
    col = g.mix(col, g.rgb((1.0, 1.0, 1.0)), g.ss(0.42, 0.26, hl))
    hl2 = g.v('LENGTH', g.v('SUBTRACT', g.vec(x, 0.0, z), (0.9, 0.0, -1.1)))
    col = g.mix(col, g.rgb((1.0, 1.0, 0.9)), g.mul(g.ss(0.22, 0.12, hl2), 0.8))
    return col, g.mul(fib, 0.1), 1.0


def k_pupil(g, c, C, p):
    x, y, z = c.px, c.py, c.pz
    n = g.noise(c.pos, scale=4.0, detail=3)
    col = g.cmul(g.rgb(C), g.remap(n, 0.3, 0.7, 0.8, 1.3))
    # wet glint on the slit
    hl = g.v('LENGTH', g.v('SUBTRACT', g.vec(x, 0.0, z), (-0.12, 0.0, 1.0)))
    col = g.mix(col, g.rgb((0.9, 0.9, 0.9)), g.mul(g.ss(0.25, 0.1, hl), 0.8))
    return col, None, 0.0


shaders.BESPOKE['eyeball'] = k_eyeball
shaders.BESPOKE['pupil'] = k_pupil


def lurker_eye():
    """6 x 6 x 3 lens: glow_yellow dome facing front (-Y) with a vertical slit pupil."""
    parts = []
    N = 22
    prof = [(0, 0.0), (2.95, 0.0)]
    for i in range(N + 1):
        a = (math.pi / 2) * i / N
        r = 2.98 * math.cos(a) ** 0.92
        prof.append((max(r, 0.0) if i < N else 0.0, 0.25 + 2.73 * math.sin(a)))
    eye = lathe(prof, seg=64, color='glow_yellow:eyeball', bevel=0)
    xf(eye, rot=(90, 0, 0))     # +Z -> -Y
    subsurf(eye, 1)
    parts.append(eye)
    # vertical slit pupil hugging the dome surface (slightly sunk lens bulge)
    slit = sphere((0.42, 0.35, 2.25), loc=(0, 0, 0), color='black:pupil', seg=24, rings=32)

    def onsurf(p):
        rr = (p.x ** 2 + p.z ** 2) / 9.0
        ysurf = -2.98 * max(0.0, 1 - rr) ** 0.5
        return Vector((p.x, ysurf + p.y * 0.35 - 0.06, p.z))
    warp(slit, onsurf)
    parts.append(slit)
    # gold rim ring (bezel) at the base
    ring = torus(2.86, 0.16, color='gold', seg=64, sides=10, rot=(90, 0, 0), loc=(0, -0.2, 0))
    parts.append(ring)
    return finalize('Lurker_Eye', parts)


BUILDERS = {'Lurker_Head': lurker_head, 'Lurker_Eye': lurker_eye}
if __name__ == '__main__':
    run(BUILDERS)
