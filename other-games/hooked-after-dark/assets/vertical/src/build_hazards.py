"""Climb hazards (HD): Hazard_Jellyfish, Hazard_SpikeRock, Lurker_Tentacle.  Front = -Y, up = +Z.
They fly past the camera against dark-blue water -> bright, saturated, high-contrast, glowing accents.
blender -b -P build_hazards.py -- [Name ...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *


def wavy_ring(R, r, z, waves=8, amp=0.12, ramp=0.1, seg=48, sides=6, color='pink', flat=0.8):
    """Frilly torus: radius + height wobble (scalloped skirt)."""
    bm = bmesh.new()
    rings = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        w = math.sin(a * waves)
        RR = R + ramp * w
        zz = z + amp * w
        ring = []
        for j in range(sides):
            b = 2 * math.pi * j / sides
            ring.append(bm.verts.new(((RR + r * math.cos(b)) * math.cos(a), (RR + r * math.cos(b)) * math.sin(a),
                                      zz + r * flat * math.sin(b))))
        rings.append(ring)
    for i in range(seg):
        A, B = rings[i], rings[(i + 1) % seg]
        for j in range(sides):
            bm.faces.new((A[j], B[j], B[(j + 1) % sides], A[(j + 1) % sides]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return from_bm(bm, color)


def hd_eye(r, loc, look=(0, -1, 0), pupil=0.56, iris=None, depth=0.62, lid=None):
    """Glossy cartoon eye: smooth sclera, (iris), pupil, big + small highlight, optional lid."""
    look = Vector(look).normalized()
    q = look.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    parts = [sphere((r, r, r * depth), color='white', seg=22, rings=11)]
    if iris:
        parts.append(sphere((r * pupil * 1.35, r * pupil * 1.35, r * 0.3), loc=(0, 0, r * depth * 0.62), color=iris,
                            seg=20, rings=8))
    parts.append(sphere((r * pupil, r * pupil, r * 0.3), loc=(0, 0, r * depth * 0.7), color='black', seg=16, rings=7))
    parts.append(sphere((r * 0.22, r * 0.22, r * 0.1), loc=(r * 0.2, r * 0.24, r * depth * 0.97), color='glow_yellow',
                        seg=12, rings=6))
    parts.append(sphere((r * 0.1, r * 0.1, r * 0.06), loc=(-r * 0.16, -r * 0.2, r * depth * 0.97), color='glow_yellow',
                        seg=10, rings=5))
    if lid:
        lo = sphere((r * 1.06, r * 1.06, r * depth * 1.06), color=lid, seg=28, rings=14)
        warp(lo, lambda p: Vector((p.x, max(p.y, r * 0.42), p.z)))
        parts.append(lo)
    for o in parts:
        o.data.transform(Matrix.Translation(loc) @ q)
    return parts


# ============================================================================== jellyfish
def hazard_jellyfish():
    parts = []
    prof = [(0, 4.52), (0.38, 4.5), (0.72, 4.42), (1.02, 4.25), (1.26, 4.0), (1.43, 3.66), (1.52, 3.28),
            (1.53, 2.95), (1.47, 2.68), (1.3, 2.56), (1.0, 2.58), (0.62, 2.7), (0.25, 2.78), (0, 2.8)]
    bell = lathe(prof, seg=28, color='pink')
    # gentle lobes so the bell is not a perfect solid of revolution
    warp(bell, lambda p: Vector((p.x, p.y, p.z)) * (1 + 0.025 * math.sin(8 * math.atan2(p.y, p.x)) *
                                                     max(0, min(1, (3.9 - p.z) / 1.0))))
    # inner subumbrella faces magenta
    color_faces(bell, lambda f: 'magenta' if f.normal.z < -0.3 and f.calc_center_median().z < 2.85 else 'pink')
    sm(bell, 1)
    parts.append(bell)
    # frilly scalloped rim (two layers: thick hot pink scallops + thin pale frill below)
    parts.append(wavy_ring(1.42, 0.18, 2.62, waves=10, amp=0.14, ramp=0.09, seg=56, sides=7, color='hot_pink'))
    parts.append(wavy_ring(1.32, 0.09, 2.47, waves=14, amp=0.1, ramp=0.07, seg=64, sides=5, color='lavender'))

    def rz(z):
        for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
            if z1 <= z <= z0:
                return r0 + (r1 - r0) * (z0 - z) / (z0 - z1)
        return 1.5

    def surf(x, z, out=0.0):
        r = rz(z)
        return Vector((x, -math.sqrt(max(0.01, r * r - x * x)) - out, z))

    # glowing spots on the dome (keep the face clear)
    rnd = random.Random(3)
    for k in range(14):
        a = D(k * 26 + rnd.uniform(-8, 8))
        el = D(rnd.uniform(5, 60))
        deg = math.degrees(a) % 360
        if 215 < deg < 325 and el < D(64):
            continue
        x, y = math.cos(a) * math.cos(el), math.sin(a) * math.cos(el)
        zz = 2.95 + math.sin(el) * 1.5
        p = Vector((math.cos(a) * rz(zz), math.sin(a) * rz(zz), zz))
        n = Vector((x, y, math.sin(el) * 1.3)).normalized()
        rr = rnd.uniform(0.13, 0.22)
        s = sphere((rr, rr, 0.05), color='glow_cyan' if k % 3 else 'ice', seg=10, rings=4)
        s.data.transform(Matrix.Translation(p + n * 0.025) @ n.to_track_quat('Z', 'Y').to_matrix().to_4x4())
        parts.append(s)
    # ---- face (front -Y): big glossy eyes, angry brows, fanged grin, blush
    for sx in (-1, 1):
        p = surf(sx * 0.52, 3.32, -0.1)
        parts += hd_eye(0.42, p, look=(sx * 0.3, -1, 0.06), pupil=0.55)
        bp = [surf(sx * x, z, 0.05) for (x, z) in ((0.16, 3.78), (0.42, 3.92), (0.66, 4.0), (0.86, 3.98))]
        br = tube(bp, [0.07, 0.1, 0.09, 0.05], color='dark_purple', sides=8)
        sm(br, 1)
        parts.append(br)
    mp = [surf(x, 2.96 + 0.55 * x * x, 0.0) for x in (-0.36, -0.24, -0.12, 0.0, 0.12, 0.24, 0.36)]
    mo = tube(mp, [0.035, 0.07, 0.085, 0.09, 0.085, 0.07, 0.035], color='dark_red', sides=8)
    sm(mo, 1)
    parts.append(mo)
    for sx in (-1, 1):
        q = surf(sx * 0.14, 2.95, 0.06)
        fg = cone(0.065, 0.18, loc=q + Vector((0, 0, 0.0)), rot=(180, 0, 0), color='white', seg=10)
        parts.append(fg)
    for sx in (-1, 1):
        q = surf(sx * 0.98, 3.02, -0.03)
        n = Vector((q.x, q.y, 0)).normalized()
        bl = sphere((0.2, 0.2, 0.05), color='salmon', seg=14, rings=6)
        bl.data.transform(Matrix.Translation(q) @ n.to_track_quat('Z', 'Y').to_matrix().to_4x4())
        parts.append(bl)
    # ---- 6 dangling tentacles: wavy, tapering, pink -> white glowing tips (gradient in the texture)
    for k in range(6):
        a = D(k * 60 + 30)
        r0 = 1.0
        pts = []
        n = 16
        for i in range(n + 1):
            t = i / n
            z = 2.6 - t * 2.6
            wob = 0.3 * math.sin(t * 9.0 + k * 1.7) * (0.3 + t)
            rr = r0 + 0.28 * t
            pts.append((math.cos(a) * rr - math.sin(a) * wob, math.sin(a) * rr + math.cos(a) * wob, z))
        radii = [0.17 * (1 - i / n) ** 0.65 + 0.045 for i in range(n + 1)]
        radii[-1] = 0.045
        tt = tube(pts, radii, sides=7, color='hot_pink')
        parts.append(tt)
        parts.append(sphere(0.065, loc=pts[-1], color='hot_pink', seg=8, rings=4))
    # central frilly oral arms (shorter, ruffled ribbons)
    for k in range(3):
        a = D(k * 120 + 10)
        pts = []
        for i in range(12):
            t = i / 11
            z = 2.72 - t * 1.75
            w = 0.18 * math.sin(t * 11 + k)
            pts.append((math.cos(a) * (0.22 + 0.22 * t) + w * -math.sin(a), math.sin(a) * (0.22 + 0.22 * t) + w * math.cos(a), z))
        rad = [0.27 * (1 - (i / 11) ** 1.6) + 0.02 for i in range(12)]
        rad[-1] = 0.0
        arm = tube(pts, rad, sides=8, color='lavender')
        # ruffle: radial wobble
        c0 = Vector((0, 0, 0))
        warp(arm, lambda p: p + Vector((math.cos(p.z * 9), math.sin(p.z * 9), 0)) * 0.015)
        parts.append(arm)
    fit(parts, (3, 4.5, 3))
    styles = {
        'pink': ('grad', dict(axis='z', lo='f0.6', hi='f1.0', c0=lin('hot_pink'), c1=tint(lin('pink'), (1, 1, 1), 0.35))),
        'magenta': ('grad', dict(axis='z', lo='f0.55', hi='f0.65', c0=lin('magenta', 0.8), c1=lin('hot_pink'))),
        'hot_pink': ('grad', dict(axis='z', lo='f0.0', hi='f0.58', c0=tint(lin('pink'), (1, 1, 1), 0.45),
                                  c1=lin('hot_pink'))),
        'lavender': ('grad', dict(axis='z', lo='f0.3', hi='f0.6', c0=tint(lin('lavender'), (1, 1, 1), 0.5),
                                  c1=lin('magenta'))),
        'glow_cyan': ('glow', dict(white=0.5)),
        'ice': ('glow', dict(base='ice', white=0.6)),
    }
    return hd_finalize('Hazard_Jellyfish', parts, styles=styles, smooth=60, tex=512, ao=0.35, ao_dist=0.6, rough=0.35)


# ============================================================================== spike rock
def hazard_spikerock():
    parts = []
    core = ico(1.35, sub=3, color='dark_purple')
    jitter(core, 0.32, 0.9, seed=4)
    jitter(core, 0.06, 3.0, seed=7)
    sm(core, 1)
    parts.append(core)
    # spikes on a fibonacci sphere: smooth tapered cones; shaft gradient dark -> hot red (radial, in the
    # texture), glowing tip caps
    N = 26
    ga = math.pi * (3 - math.sqrt(5))
    rnd = random.Random(8)
    for i in range(N):
        z = 1 - 2 * (i + 0.5) / N
        r = math.sqrt(1 - z * z)
        d = Vector((math.cos(ga * i) * r, math.sin(ga * i) * r, z))
        d = (d + Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * 0.08).normalized()
        L = rnd.uniform(0.95, 1.2) * (0.85 if abs(z) > 0.85 else 1.0)
        base = d * 0.9
        tip = d * (1.25 + L)
        ts = [0.0, 0.2, 0.45, 0.68, 0.84, 0.94, 1.0]
        rs = [0.42, 0.33, 0.22, 0.14, 0.085, 0.04, 0.0]
        pts = [base.lerp(tip, t) for t in ts]
        parts.append(tube(pts, rs, sides=10, colors=['red'] * 4 + ['glow_red'] * 2))
    # stubby secondary spines for a busier silhouette
    for i in range(16):
        d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized()
        pts = [d * 1.0, d * 1.35, d * 1.65, d * 1.85]
        parts.append(tube(pts, [0.2, 0.12, 0.05, 0.0], sides=8, colors=['red', 'red', 'glow_orange']))
    fit(parts, (4, 4, 4))
    styles = {
        'dark_purple': ('rock', dict(base=tint(lin('charcoal'), lin('purple'), 0.12), dark=0.6, light=1.5, ns=0.8,
                                     speck=True, var=0.0, cracks=lin('glow_red'), crack_scale=1.3, crack_w=0.035,
                                     bump=0.6)),
        'red': ('grad', dict(axis='r', lo=1.15, hi=1.9, c0=tint(lin('charcoal', 1.2), lin('red'), 0.2),
                             c1=tint(lin('red'), lin('glow_red'), 0.5), amp=0.04)),
        'glow_red': ('glow', dict(base='glow_red', axis='r', lo=1.8, hi=2.25, white=0.3)),
        'glow_orange': ('glow', dict(base='glow_orange', white=0.3)),
    }
    return hd_finalize('Hazard_SpikeRock', parts, styles=styles, smooth=60, tex=512, ao=0.45, ao_dist=0.7, rough=0.5)


# ============================================================================== Lurker tentacle
def lurker_tentacle():
    parts = []
    # ---- centreline: S-bend up the shaft, then a big hook curling sideways (+X) at the tip, so the
    #      "?" silhouette reads from the front; suckers stay on the front (-Y) face all the way.
    C = Vector((0.55, 0, 23.2))
    R0 = 1.95
    pts, fronts = [], []
    NS = 40
    xtop = C.x - R0
    for i in range(NS):
        t = i / NS
        z = t * 23.2
        x = xtop * t ** 1.4 + 0.75 * math.sin(2 * math.pi * t) * (1 - t) ** 0.7
        y = 0.25 * math.sin(math.pi * t * 1.5)
        pts.append(Vector((x, y * (1 - t) ** 2, z)))
        fronts.append(Vector((0, -1, 0)))
    NC = 36
    for i in range(NC + 1):
        u = i / NC
        th = math.pi - D(320) * u
        R = R0 * (1 - 0.62 * u)
        p = Vector((C.x + R * math.cos(th), 0, C.z + R * math.sin(th)))
        pts.append(p)
        fronts.append(Vector((0, -1, 0)))
    # radius profile
    total = len(pts)
    # arc length
    s = [0.0]
    for i in range(1, total):
        s.append(s[-1] + (pts[i] - pts[i - 1]).length)
    Ls = s[-1]
    s_curl = s[NS - 1]

    def rad(si):
        t = si / Ls
        if si < s_curl:
            return 2.0 - 1.1 * (si / s_curl) ** 0.8
        u = (si - s_curl) / (Ls - s_curl)
        return 0.9 - 0.72 * u ** 0.9
    radii = [rad(si) for si in s]
    radii[0] *= 1.08
    # ---- custom swept tube so the sucker side is known
    SIDES = 12
    bm = bmesh.new()
    rings = []
    frames = []
    for i, p in enumerate(pts):
        a = pts[max(i - 1, 0)]; b = pts[min(i + 1, total - 1)]
        tng = (b - a).normalized()
        f = fronts[i] - tng * fronts[i].dot(tng)
        f.normalize()
        sd = tng.cross(f).normalized()
        frames.append((tng, f, sd))
        ring = []
        for j in range(SIDES):
            ph = 2 * math.pi * j / SIDES
            # slightly flattened on the sucker side
            k = 0.88 if math.cos(ph) > 0.5 else 1.0
            ring.append(bm.verts.new(p + (f * math.cos(ph) * k + sd * math.sin(ph)) * radii[i]))
        rings.append(ring)
    kind = {}
    for i in range(total - 1):
        A, B = rings[i], rings[i + 1]
        for j in range(SIDES):
            j1 = (j + 1) % SIDES
            ph = 2 * math.pi * (j + 0.5) / SIDES
            kind[bm.faces.new((A[j], B[j], B[j1], A[j1]))] = 'dark_teal'
    kind[bm.faces.new(list(reversed(rings[0])))] = 'dark_teal'
    tipv = bm.verts.new(pts[-1] + frames[-1][0] * 0.12)
    for j in range(SIDES):
        kind[bm.faces.new((rings[-1][j], rings[-1][(j + 1) % SIDES], tipv))] = 'dark_teal'
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    body = from_bm(bm, lambda f: kind.get(f, 'dark_teal'))
    body['prt'] = 0.5
    # bumpy skin (base cap kept flat)
    off = Vector((5.3, 1.1, 7.7))
    for v in body.data.vertices:
        if v.co.z > 0.05:
            v.co += noise.noise_vector(v.co * 0.9 + off) * 0.18
    body.data.update()
    sm(body, 1)
    parts.append(body)
    # ---- suckers: two staggered rows on the front side
    si = 0.0
    i = 2
    row = 0
    while i < total - 3:
        tng, f, sd = frames[i]
        r = radii[i]
        sr = max(0.16, r * 0.3)
        for side in ((-1, 1) if r > 0.45 else (0,)):
            off_s = side * r * 0.42
            ang = math.asin(max(-0.9, min(0.9, off_s / r)))
            c = pts[i] + (f * math.cos(ang) * 0.88 + sd * math.sin(ang)) * r * 0.97
            nrm = (f * math.cos(ang) + sd * math.sin(ang)).normalized()
            q = nrm.to_track_quat('Z', 'Y').to_matrix().to_4x4()
            cup = lathe([(0, -sr * 0.35), (sr, -sr * 0.35), (sr * 1.05, sr * 0.18), (sr * 0.8, sr * 0.32),
                         (sr * 0.45, sr * 0.1), (sr * 0.2, -sr * 0.05), (0, -sr * 0.08)], seg=10,
                        colors=['bone', 'bone', 'bone', 'peach', 'peach', 'peach'])
            cup.data.transform(Matrix.Translation(c) @ q)
            parts.append(cup)
        # step along the curve by ~ 2.4 sucker radii
        target = s[i] + sr * 2.85
        while i < total - 3 and s[i] < target:
            i += 1
        row += 1
    # ---- warts on the back + glowing cyan spots on the sides (match Lurker_Head)
    rnd = random.Random(5)
    for i in range(2, NS + 8, 2):
        tng, f, sd = frames[i]
        r = radii[i]
        ph = math.pi + rnd.uniform(-1.3, 1.3)
        d = f * math.cos(ph) + sd * math.sin(ph)
        w = sphere((r * 0.22, r * 0.22, r * 0.12), color='charcoal', seg=10, rings=5)
        w.data.transform(Matrix.Translation(pts[i] + d * r * 0.95) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4())
        parts.append(w)
    for i in range(3, NS + 6, 4):
        tng, f, sd = frames[i]
        r = radii[i]
        for side in (-1, 1):
            d = (f * 0.15 + sd * side).normalized()
            g = sphere((r * 0.13, r * 0.13, r * 0.07), color='glow_cyan', seg=10, rings=5)
            g.data.transform(Matrix.Translation(pts[i] + d * r * 0.98) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4())
            parts.append(g)
    # ---- back ridge fins (teal like the Lurker crest), shrinking toward the tip
    for i in range(3, NS, 3):
        tng, f, sd = frames[i]
        r = radii[i]
        h = r * 0.75
        poly = [(-h * 0.7, 0), (h * 0.7, 0), (h * 0.35, h * 0.9), (-h * 0.1, h * 1.2)]
        fin = prism(poly, 0.18, color='teal')
        fin = bev(fin, 0.06, 2, 30)
        # prism: XZ poly, thickness Y. map X->tangent, Z->back(-f), Y->side
        M = Matrix((tuple(tng) + (0,), tuple(sd) + (0,), tuple(-f) + (0,), (0, 0, 0, 1))).transposed()
        M = Matrix.Translation(pts[i] - f * r * 0.85) @ M
        fin.data.transform(M)
        parts.append(fin)
    fit(parts, (5, 30, 5))
    mn, mx = bbox(parts)
    styles = {
        'dark_teal': ('skin', dict(axis='nfront', back=lin('dark_teal', 0.55), belly=lin('teal', 0.8), ns=1.4,
                                   spots=lin('dark_teal', 0.4), spot_scale=1.2, spot_amt=-0.04)),
        'bone': ('grad', dict(axis='z', c0=lin('bone', 1.0), c1=lin('bone', 1.1), amp=0.06)),
        'peach': ('plain', dict(base=tint(lin('peach'), lin('salmon'), 0.5), var=0.0)),
        'charcoal': ('plain', dict(base=tint(lin('dark_teal', 0.45), lin('charcoal'), 0.3), amp=0.15, var=0.1)),
        'teal': ('grad', dict(axis='z', c0=lin('teal', 0.8), c1=tint(lin('teal'), lin('cyan'), 0.4))),
        'glow_cyan': ('glow', dict(white=0.4)),
    }
    o = hd_finalize('Lurker_Tentacle', parts, styles=styles, smooth=60, tex=1024, ao=0.45, ao_dist=1.5, rough=0.45,
                    origin=((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))
    note('Lurker_Tentacle', originAtBase=True, bboxCenterOffsetY=15.0)
    return o


BUILDERS = {'Hazard_Jellyfish': hazard_jellyfish, 'Hazard_SpikeRock': hazard_spikerock,
            'Lurker_Tentacle': lurker_tentacle}
if __name__ == '__main__':
    run(BUILDERS)
