"""Rare + Epic fish (head -Y, up +Z)."""
from designs import *


# =========================================================== Croissanto Carpo
def croissant_paint(X):
    """Laminated croissant: glossy deep-golden egg-wash on the crown of each roll, paler flaky ends."""
    nz = X.N[:, 2]
    a = T.solid(X, (200, 116, 42), 0.06, 3.0, hue=0.03)
    b = T.solid(X, (238, 182, 104), 0.05, 3.0)
    mid = 1 - np.clip(np.abs(X.L[:, 1]) / 0.33, 0, 1)  # 1 at the middle of a roll, 0 at its tucked ends
    t = np.clip(sstep(-0.5, 0.4, nz) * (0.45 + 0.55 * sstep(0.0, 0.6, mid)), 0, 1)
    rgb = b[0] * (1 - t[:, None]) + a[0] * t[:, None]
    # soft flaky layer bands wrapping around each roll + crisp flake speckle
    band = 0.5 + 0.5 * np.sin(X.L[:, 1] * 42 + 2.0 * T.fbm(X.P, 3, 2))
    rgb = rgb * (1 - 0.07 * band[:, None] * (1 - t[:, None] * 0.5))
    d, rid = T.voronoi(X.P, 28.0, 14)
    fl = sstep(0.3, 0.1, d) * (rid > 0.6)
    rgb = rgb * (1 + 0.09 * fl[:, None])
    rgb = rgb * (1 + 0.1 * sstep(0.6, 0.95, nz)[:, None])
    return np.clip(rgb, 0, 1), 0.006 * band + 0.004 * fl


def croissant(B):
    N = 7
    arc = []
    for i in range(N):
        t = (i + 0.5) / N
        y = -0.75 + 2.35 * t
        z = 0.55 * math.sin(math.pi * t) - 0.1
        dz = 0.55 * math.pi * math.cos(math.pi * t) / 2.35
        tang = Vector((0, 1, dz)).normalized()
        up = Vector((0, -tang.z, tang.y))
        r = 0.28 + 0.62 * math.sin(math.pi * min(1.0, t * 1.04)) ** 0.9
        arc.append(((0, y, z), r))
        Ls = 0.66
        w, h = 2 * r * 1.25, 2 * r
        sec = [(-Ls / 2, 0.3 * w, 0.3 * h), (-0.3 * Ls, 0.88 * w, 0.88 * h), (0, w, h), (0.3 * Ls, 0.88 * w, 0.88 * h),
               (Ls / 2, 0.3 * w, 0.3 * h)]
        m = look((0, y, z), up, up=tang)
        B.add(loft(sec, 8, scale_n=False), croissant_paint, m, sub=2, label='seg')
    core = [((0, -0.95, -0.05), 0.3)] + [(p, r * 0.8) for p, r in arc] + [((0, 1.75, -0.3), 0.18)]
    B.add(tube([c[0] for c in core], [c[1] for c in core], seg=20, res=3), lambda X: T.bread(X, (236, 190, 120)),
          label='core')
    ctrl = [(-2.0, 0.3, 0.26, -0.06), (-1.9, 0.66, 0.6, 0.0), (-1.6, 0.96, 0.92, 0.05), (-1.2, 1.04, 1.0, 0.08),
            (-0.8, 0.92, 0.9, 0.1), (-0.5, 0.7, 0.7, 0.1)]

    def koi(X):
        res = T.skin(X, 'orange', (250, 170, 90), -0.25, soft=0.1, scale=0.08, scale_amt=0.15, y0=-1.08)
        n = T.fbm(X.P, 2.2, 3, 11.0)
        white = sstep(0.03, 0.09, n + 0.35 * (X.z - 0.25))
        return T.over(res, (244, 240, 230), white)
    head = body_loft(B, ctrl, koi)
    B.add(torus(0.17, 0.085, 24, 10), (236, 120, 110), look((0, -2.0, -0.08), (0, -1, -0.25)), label='lips')
    B.add(ellipsoid((0.12, 0.12, 0.06), 14, 7), 'mouth', look((0, -2.03, -0.08), (0, -1, -0.25)), label='mouth')
    for sx in (1, -1):
        B.add(tube([(sx * 0.2, -1.95, -0.16), (sx * 0.42, -2.12, -0.3), (sx * 0.56, -2.18, -0.52),
                    (sx * 0.6, -2.06, -0.68)], [0.06, 0.05, 0.04, 0.032], seg=8), 'orange', label='barbel')
    gill(B, head, -1.12, -0.3, 0.32, (215, 105, 30), bow=0.06)
    eye_on(B, head, (3, -1.45, 0.2), (-1, 0, 0), 0.34, out_dir=(1, -0.6, 0.25), lid=koi, lid_cover=40,
           iris='iris_brown')
    pect(B, (0.3, -1.1, -0.32), 0.75, 'orange', edge=(255, 225, 190))
    tail = [(0, -0.25), (0.5, -0.65), (1.05, -0.95), (1.25, -0.55), (1.05, -0.1), (1.05, 0.1), (1.25, 0.55),
            (1.05, 0.95), (0.5, 0.65), (0, 0.25)]
    yz_fin(B, tail, 0.16, 'orange', (0, 1.45, -0.02), edge=(255, 225, 190), edge_mix=0.5, label='tail')
    yz_fin(B, [(0, 0), (0.7, 0), (0.55, 0.4), (0.1, 0.45)], 0.13, 'orange', (0, -0.1, 1.15), rx=-12,
           edge=(255, 225, 190), label='dorsal')
    yz_fin(B, [(0, 0), (0.5, 0), (0.5, -0.35), (0.15, -0.3)], 0.11, 'orange', (0, 0.62, -0.28), label='anal')


# =========================================================== Sneakerino Salmone
def sneaker(B):
    sole = [(-1.78, 0.5, 0.32, 0.16, 0, 3), (-1.66, 1.05, 0.44, 0.2, 0, 3), (-1.3, 1.36, 0.46, 0.2, 0, 3),
            (0.0, 1.3, 0.46, 0.2, 0, 3), (1.0, 1.36, 0.5, 0.22, 0, 3), (1.55, 1.26, 0.52, 0.24, 0, 3),
            (1.72, 0.6, 0.42, 0.24, 0, 3)]

    def solep(X):
        res = T.rubber(X, (234, 232, 224))
        bot = sstep(-0.5, -0.8, X.nz)
        tread = sstep(0.0, 0.6, np.sin(X.y * 40)) * bot
        res = T.over(res, (175, 175, 182), bot)
        res = (res[0] * (1 - 0.12 * tread[:, None]), res[1] + 0.012 * tread)
        # midsole line groove
        g = sstep(0.018, 0.0, np.abs(X.z - 0.1)) * (1 - bot)
        return T.over(res, (200, 198, 192), g)
    B.add(loft(sections_smooth(sole, 3), 32), solep, label='sole')
    band = [(s[0], s[1] + 0.05, 0.11, 0.3, 0, 3) for s in sole[1:-1]]
    B.add(loft(sections_smooth(band, 3), 32), lambda X: T.rubber(X, 'orange'), label='band')
    upper = [(-1.64, 0.6, 0.3, 0.42, 0, 2.3), (-1.5, 1.02, 0.52, 0.5, 0, 2.3), (-1.1, 1.2, 0.78, 0.62, 0, 2.3),
             (-0.5, 1.22, 1.06, 0.78, 0, 2.4), (0.2, 1.2, 1.42, 0.95, 0, 2.5), (0.9, 1.16, 1.6, 1.02, 0, 2.5),
             (1.35, 1.06, 1.5, 0.98, 0, 2.4), (1.55, 0.5, 0.62, 0.9, 0, 2.2)]

    def upperp(X):
        res = T.fabric(X, 'blue', 95.0, axis=2)
        res = (res[0] * (1 + 0.1 * T.fbm(X.P, 5, 2)[:, None]), res[1])
        edge = -0.95 + 0.1 * X.z
        toe = sstep(edge + 0.012, edge - 0.012, X.y)
        res = T.over(res, (236, 234, 226), toe)
        heel = sstep(1.13, 1.17, X.y)
        res = T.over(res, (255, 210, 60), heel)
        # stitch lines just inside the toe cap and heel panels
        res = T.stitches(X, res, np.abs(X.y - edge) + 0.035 - 0.035 * 0, period=0.05, width=0.008,
                         col=(250, 250, 245))
        res = T.stitches(X, res, np.abs(X.y - 1.15) + 0.0, period=0.05, width=0.008, col=(30, 50, 120))
        return res
    up = B.add(loft(sections_smooth(upper, 4), 40), upperp, label='upper')
    B.add(torus(1.0, 0.13, 40, 10), lambda X: T.fabric(X, 'navy', 120, axis=0), M((0, 0.95, 1.78), (0, 0, 0), (0.52, 0.6, 1.0)),
          label='collar')
    rbox(B, (0.72, 0.16, 0.8), lambda X: T.fabric(X, 'blue', 95, axis=2), M((0, 0.32, 1.72), (-18, 0, 0)), bevel=0.07,
         label='tongue')
    for k, y in enumerate((-0.75, -0.42, -0.1, 0.18)):
        pts = []
        for x in (-0.36, 0.0, 0.36):
            loc, nrm = tsurf(B, up, x, y)
            pts.append(tuple(loc + Vector((0, 0, 0.03))))
        B.add(tube(pts, 0.058, seg=10, res=4), lambda X: T.fabric(X, (244, 242, 236), 160, axis=0), label='lace')
        for x in (-0.38, 0.38):
            loc, nrm = tsurf(B, up, x, y)
            B.add(torus(0.07, 0.03, 16, 6), 'chrome', look(loc + nrm * 0.01, nrm), label='eyelet')
    loc, nrm = tsurf(B, up, 0.0, 0.3)
    for sx in (1, -1):
        B.add(torus(0.16, 0.052, 20, 8), lambda X: T.fabric(X, (244, 242, 236), 160, axis=0),
              M(loc + Vector((sx * 0.17, 0, 0.08)), (0, sx * 20, 0), (1, 0.6, 1)), label='bow')
        B.add(tube([tuple(loc), tuple(loc + Vector((sx * 0.2, -0.18, -0.05))), tuple(loc + Vector((sx * 0.3, -0.25, -0.2)))],
                   0.048, seg=8), lambda X: T.fabric(X, (244, 242, 236), 160, axis=0), label='lace_end')
        B.add(tube([tuple(loc + Vector((sx * 0.3, -0.25, -0.2))), tuple(loc + Vector((sx * 0.31, -0.26, -0.3)))],
                   0.05, seg=8, res=1), 'charcoal', label='aglet')
    bolt = [(-0.45, 0.32), (0.05, 0.32), (-0.08, 0.06), (0.45, 0.06), (-0.25, -0.38), (-0.05, -0.08), (-0.55, -0.08)]
    for sx in (1, -1):
        loc, nrm = B.surf(up, (sx * 3, 0.15, 0.78), (-sx, 0, 0))
        m = look(loc - nrm * 0.05, nrm, up=(0, 0, 1)) @ M(rot=(0, 0, 90 if sx > 0 else -90))
        B.add(prism(bolt, 0.12), lambda X: T.leather(X, (255, 212, 60)), m @ M(scale=(sx, 1, 1)),
              mods=[('BEVEL', dict(width=0.03, segments=q(3, 2), limit_method='ANGLE', angle_limit=math.radians(50)))],
              label='bolt')
    yz_fin(B, FORK, 0.21, 'salmon', (0, 1.0, 1.5), rx=58, s=1.25, edge=(255, 200, 185), label='tail')
    pect(B, (0.55, -0.45, 0.45), 0.85, 'salmon', out=1.1, droop=-0.1, edge=(255, 200, 185))
    toe = lambda X: T.rubber(X, (236, 234, 226))
    for sx in (1, -1):
        loc, nrm = tsurf(B, up, sx * 0.3, -0.98)
        eye(B, loc - nrm * 0.1, (sx * 0.45, -0.85, 0.55), 0.33, lid=toe, lid_cover=40, iris='iris_blue')
    pts = wrap_curve(B, up, [(-1.4, 0.42), (-1.55, 0.45)], 0.44, inset=0.0)
    lips(B, pts, 0.055, lip='salmon')


# =========================================================== Donutto Dorado
def donut(B):
    C = Vector((0, 0.3, 0.05))
    R, r = 1.0, 0.56
    tm = Matrix.Translation(C) @ M(rot=(0, 90, 0))
    B.add(torus(R, r, 48, 18), lambda X: T.dough(X, 'crust', 'bread', axis=0), tm, label='donut')
    v, f = torus(R, r + 0.035, 48, 18)
    wv = [tm @ Vector(p) for p in v]
    keep = []
    for face in f:
        c = sum((wv[i] for i in face), Vector()) / len(face)
        rel = c - C
        ang = math.atan2(rel.z, rel.y)
        rr = math.hypot(rel.y, rel.z)
        thr = 0.28 + 0.12 * math.sin(ang * 7) + (0.12 if rr > R + 0.3 else 0)
        if abs(rel.x) > thr:
            keep.append(face)
    icing = B.add(([tuple(p) for p in wv], keep), lambda X: T.icing(X, (248, 130, 182)),
                  mods=[('SOLIDIFY', dict(thickness=0.05, offset=0.0)),
                        ('SUBSURF', dict(levels=1, render_levels=1))], label='icing')
    rnd = random.Random(7)
    cols = [(245, 245, 235), 'yellow', 'sky', 'lime', 'purple', 'orange', (245, 245, 235)]
    for k in range(60):
        sx = 1 if k % 2 else -1
        ang = rnd.uniform(0, 2 * math.pi)
        rr = rnd.uniform(R - 0.32, R + 0.32)
        if math.cos(ang) < -0.75 and abs(math.sin(ang)) < 0.6:
            continue
        o = C + Vector((sx * 3, rr * math.cos(ang), rr * math.sin(ang)))
        loc, nrm = B.ray(icing, o, (-sx, 0, 0))
        if loc is None:
            continue
        g = tube([(-0.08, 0, 0), (0.08, 0, 0)], 0.036, seg=8, res=1)
        B.add(g, cols[k % len(cols)], look(loc + nrm * 0.022, nrm) @ M(rot=(0, 0, rnd.uniform(0, 180))), tw=0.6,
              label='sprinkle')
    ctrl = [(-1.95, 0.22, 0.2, -0.22), (-1.86, 0.55, 0.62, -0.16), (-1.62, 0.8, 1.05, 0.0), (-1.25, 0.9, 1.28, 0.08),
            (-0.85, 0.85, 1.2, 0.08), (-0.5, 0.7, 1.0, 0.05)]

    def dorado(X):
        res = T.skin(X, 'gold', 'yellow', -0.3, soft=0.1, scale=0.075, y0=-0.98)
        e = 0.28 + 0.06 * np.sin(X.y * 12)
        teal = sstep(e - 0.03, e + 0.03, X.z)
        top = T.skin(X, 'teal', 'teal', 0.0, scale=0.075, spots=((30, 110, 130), 10, 0.14, 4), y0=-0.98)
        return T.mix(res, top, teal)
    head = body_loft(B, ctrl, dorado)
    gill(B, head, -1.0, -0.38, 0.4, (200, 140, 25), bow=0.06)
    eye_on(B, head, (3, -1.45, 0.2), (-1, 0, 0), 0.34, out_dir=(1, -0.55, 0.25), lid=dorado, lid_cover=38,
           iris='iris_brown')
    pts = wrap_curve(B, head, [(-1.6, -0.36), (-1.8, -0.27)], -0.26, inset=0.01)
    lips(B, pts, 0.055, lip=(236, 130, 90))
    pect(B, (0.38, -1.15, -0.3), 0.7, 'gold', edge=(255, 235, 150))
    inner, outer = [], []
    th0, th1 = math.radians(150), math.radians(30)
    for k in range(13):
        t = k / 12
        th = th0 + (th1 - th0) * t
        inner.append((C.y + (R + r - 0.25) * math.cos(th), C.z + (R + r - 0.25) * math.sin(th)))
        h = 0.18 + 0.42 * math.sin(math.pi * min(1, t * 1.15)) ** 0.7 + 0.06 * math.sin(t * 40)
        outer.append((C.y + (R + r + h) * math.cos(th), C.z + (R + r + h) * math.sin(th)))
    fin(B, inner + list(reversed(outer)), 0.15, 'teal', plane_yz(), smooth_pts=True, res=1, focus=(C.y, C.z),
        edge=(120, 220, 210), ribs=9, label='dorsal')
    yz_fin(B, FORK, 0.19, 'gold', (0, C.y + R + r - 0.15, C.z), s=1.15, edge=(255, 235, 150), label='tail')
    yz_fin(B, [(0, 0), (0.5, 0), (0.55, -0.35), (0.15, -0.3)], 0.12, 'teal', (0, C.y + 0.75, C.z - R - r + 0.22),
           rx=-25, label='anal')


# =========================================================== Pizzarelli Pikeroni
def pizza(B):
    def half(y):
        return 0.12 + 1.0 * (y + 2.0) / 3.0
    outline = [(0.0, -2.05)]
    for k in range(1, 7):
        y = -2.05 + 3.05 * k / 6
        outline.append((half(y), y))
    outline += [(0.6, 1.08), (0.0, 1.12), (-0.6, 1.08)]
    for k in range(6, 0, -1):
        y = -2.05 + 3.05 * k / 6
        outline.append((-half(y), y))
    o = smooth_outline(outline, 3)

    def base(X):
        res = T.bread(X, (232, 185, 110))
        under = sstep(-0.4, -0.85, X.nz)
        d, rid = T.voronoi(X.P, 6.0, 19)
        char = sstep(0.4, 0.15, d) * (rid > 0.6) * under
        res = T.over(res, (150, 90, 40), under * 0.45)
        return T.over(res, (70, 45, 25), char * 0.7)
    B.add(prism(o, 0.3), base, None,
          mods=[('BEVEL', dict(width=0.08, segments=q(4, 2), limit_method='ANGLE', angle_limit=math.radians(50)))],
          label='base')

    def sauce_cheese(X):
        res = T.cheese(X)
        # tomato sauce peeking at the rim of the cheese layer
        rim = sstep(0.0, -0.6, X.nz) + sstep(0.6, 0.9, np.abs(X.nx)) * sstep(0.17, 0.12, X.z)
        return T.over(res, (200, 55, 35), np.clip(rim, 0, 1) * 0.85)
    B.add(prism(offset_outline(o, 0.06), 0.14, z0=0.1), sauce_cheese, None,
          mods=[('BEVEL', dict(width=0.05, segments=q(3, 2), limit_method='ANGLE', angle_limit=math.radians(50)))],
          label='cheese')
    B.add(tube([(-1.2, 0.85, 0.12), (-0.65, 1.08, 0.16), (0, 1.15, 0.18), (0.65, 1.08, 0.16), (1.2, 0.85, 0.12)],
               [0.24, 0.27, 0.28, 0.27, 0.24], seg=22, res=6), lambda X: T.dough(X, 'crust', (232, 185, 110), axis=2),
          label='crust')
    for (x, y) in [(-0.05, -0.75), (0.45, -0.1), (-0.45, 0.05), (0.05, 0.55), (0.72, 0.6), (-0.7, 0.62)]:
        rcyl(B, 0.22, 0.07, 'pepperoni', M((x, y, 0.27)), seg=28, bevel=0.03, label='pepperoni')
    for (x, y, rot) in [(0.4, -0.55, 30), (-0.35, 0.4, -50)]:
        def leaf(X, x=x, y=y, rot=rot):
            rgb, h = T.solid(X, (60, 140, 50), 0.08, 8)
            a = math.radians(rot)
            u = (X.x - x) * math.cos(a) + (X.y - y) * math.sin(a)
            v = -(X.x - x) * math.sin(a) + (X.y - y) * math.cos(a)
            vein = sstep(0.012, 0.004, np.abs(v)) * sstep(0.16, 0.1, np.abs(u))
            side = sstep(0.009, 0.003, np.abs(np.abs(v) - 0.35 * (u + 0.12))) * sstep(0.0, 0.03, u + 0.1) * sstep(0.14, 0.08, np.abs(u))
            vein = np.clip(vein + side * 0.8, 0, 1)
            return T.over((rgb, h), (140, 200, 100), np.clip(vein, 0, 1))
        B.add(ellipsoid((0.16, 0.09, 0.03), 16, 6), leaf, M((x, y, 0.255), (0, 0, rot)), label='basil')
    for (x, y) in [(-0.3, -0.4), (0.3, 0.3)]:
        B.add(torus(0.08, 0.04, 16, 8), (30, 28, 34), M((x, y, 0.26)), label='olive')
    for sx in (1, -1):
        for y, ln in [(-1.05, 0.3), (-0.45, 0.45), (0.25, 0.32), (0.75, 0.5)]:
            x = sx * (half(y) - 0.02)
            B.add(tube([(x - sx * 0.08, y, 0.22), (x + sx * 0.03, y, 0.12), (x + sx * 0.04, y, -0.1),
                        (x + sx * 0.03, y, 0.12 - ln)], [0.07, 0.07, 0.06, 0.085], seg=10), 'cheese', label='drip')
    for sx in (1, -1):
        eye(B, (sx * 0.27, -1.18, 0.33), (sx * 0.55, -0.55, 0.75), 0.3, lid=T.cheese, lid_cover=42, lid_roll=-10 * sx,
            iris='iris_green')
        pts = [(sx * (half(y) + 0.02), y, -0.02) for y in (-1.45, -1.7, -1.95)] + [(0, -2.1, -0.02)]
        B.add(tube(pts, 0.05, seg=8), 'mouth', label='mouth')
        for y in (-1.5, -1.68, -1.86):
            B.add(fang(0.045, 0.13), 'bone', M((sx * (half(y) + 0.05), y, 0.02), (180, 0, 0)), label='tooth')
    yz_fin(B, FORK, 0.19, 'green', (0, 1.3, 0.12), s=1.05, spots=('lime', 6.0, 0.22, 3), label='tail')
    yz_fin(B, [(0, 0), (0.55, 0), (0.45, 0.42), (0.1, 0.38)], 0.13, 'green', (0, 0.9, 0.35), rx=-8, label='dorsal')
    pect(B, (half(-0.9) - 0.1, -0.9, -0.12), 0.7, 'green', out=1.2, droop=-0.2)
    B.deform(lambda v: v + Vector((0, 0, -0.32 * smoothstep(-0.4, -2.1, v.y) ** 1.5)))


# =========================================================== Cappuccino Catfisho
def cappuccino(B):
    R90 = M(rot=(90, 0, 0))
    cup = [(-1.2, 1.3, 1.3), (-1.12, 1.62, 1.62), (-0.9, 1.88, 1.88), (-0.3, 2.22, 2.22), (0.3, 2.46, 2.46),
           (0.42, 2.52, 2.52)]

    def cupp(X):
        res = T.ceramic(X, (226, 219, 204))
        inside = (X.nz > 0.85) & (X.z > 0.3)
        res = T.over(res, (95, 55, 32), inside.astype(float))
        band = sstep(-0.07, -0.04, X.z) * sstep(0.14, 0.11, X.z)
        res = T.over(res, (205, 50, 45), band)
        band2 = sstep(-0.68, -0.66, X.z) * sstep(-0.6, -0.62, X.z)
        res = T.over(res, (205, 50, 45), band2)
        # coffee drips running down the outside from the rim
        ang = np.arctan2(X.y, X.x)
        rr = np.hypot(X.x, X.y)
        outside = (X.nz < 0.85).astype(float) * sstep(0.9, 1.0, rr)
        drip = np.zeros(X.n)
        for a0, ln, w in ((-1.9, 0.55, 0.11), (-1.35, 0.32, 0.09), (-2.5, 0.42, 0.1), (0.9, 0.5, 0.11), (2.6, 0.3, 0.09)):
            da = np.abs((ang - a0 + np.pi) % (2 * np.pi) - np.pi) * rr
            tip = 0.42 - ln
            width = w * (0.55 + 0.45 * sstep(tip, tip + 0.25, X.z))
            body = sstep(width, width * 0.8, da) * sstep(tip - 0.01, tip + 0.03, X.z)
            bulb = sstep(w * 0.75, w * 0.6, np.hypot(da, (X.z - tip - 0.02) * 1.0))
            drip = np.maximum(drip, np.maximum(body, bulb))
        drip = np.maximum(drip, sstep(0.33, 0.38, X.z))  # brown lip just under the rim
        res = T.over(res, (122, 74, 42), drip * outside)
        return res
    B.add(loft(sections_smooth(cup, 3), 44), cupp, R90, label='cup')
    B.add(torus(1.25, 0.08, 48, 10), lambda X: T.ceramic(X, (226, 219, 204)), M((0, 0, 0.42)), label='rim')
    saucer = [(-1.48, 2.0, 2.0), (-1.4, 3.1, 3.1), (-1.3, 3.6, 3.6), (-1.2, 3.55, 3.55), (-1.17, 3.0, 3.0), (-1.2, 2.2, 2.2)]

    def saucerp(X):
        res = T.ceramic(X, (224, 217, 202))
        rr = np.hypot(X.x, X.y)
        ring = sstep(0.03, 0.0, np.abs(rr - 1.62)) * sstep(0.5, 0.9, X.nz)
        return T.over(res, (205, 50, 45), ring)
    B.add(loft(sections_smooth(saucer, 2), 48), saucerp, R90, label='saucer')
    B.add(torus(0.36, 0.11, 28, 10), lambda X: T.ceramic(X, (226, 219, 204)), M((1.32, 0.0, -0.32), (90, 0, 0), (1, 1.25, 1)),
          label='handle')
    for k in range(9):
        a = 2 * math.pi * k / 9 + 0.3
        B.add(ellipsoid((0.32, 0.26, 0.12), 16, 8), 'milk_foam',
              M((0.95 * math.cos(a), 0.95 * math.sin(a), 0.45), (0, 0, math.degrees(a) + 90)), label='foam')
    first = len(B.parts)
    ctrl = [(-1.18, 0.55, 0.28, 0.72), (-1.08, 1.25, 0.66, 0.78), (-0.72, 1.6, 0.98, 0.86), (-0.2, 1.55, 1.08, 0.84),
            (0.3, 1.22, 0.98, 0.7), (0.62, 0.9, 0.72, 0.48), (0.78, 0.55, 0.4, 0.32)]

    def catp(X):
        return T.skin(X, (118, 118, 128), (196, 196, 202), lambda X: 0.62 + 0.04 * np.sin(X.x * 9), soft=0.06,
                      scale=0, spots=((84, 84, 96), 8.0, 0.16, 6))
    head = body_loft(B, ctrl, catp, n=26)
    foam = B.add(loft(sections_smooth([(-0.75, 0.2, 0.1, 1.3), (-0.6, 1.05, 0.4, 1.3), (-0.1, 1.25, 0.55, 1.38),
                                       (0.35, 0.95, 0.4, 1.26), (0.5, 0.2, 0.1, 1.2)], 4), 32,
                      rfn=lambda y, a, i, j: 1 + 0.06 * math.sin(a * 5 + y * 3)), 'milk_foam', label='foam_cap')
    for (x, y) in [(0.5, -0.4), (-0.48, -0.05)]:
        B.add(tube([(x, y, 1.3), (x * 1.12, y, 1.12), (x * 1.15, y, 1.02)], [0.1, 0.08, 0.09], seg=10), 'milk_foam',
              label='foam_drip')
    heart = [(0, -0.28), (0.3, 0.02), (0.3, 0.2), (0.16, 0.3), (0, 0.18), (-0.16, 0.3), (-0.3, 0.2), (-0.3, 0.02)]
    loc, nrm = tsurf(B, foam, 0, -0.15)
    B.add(prism(smooth_outline(heart, 4), 0.06), (120, 72, 42), look(loc, nrm, up=(0, 1, 0)) @ M(rot=(0, 0, 180)),
          mods=[('BEVEL', dict(width=0.02, segments=2, limit_method='ANGLE', angle_limit=math.radians(50)))],
          label='latte_heart')
    eye_on(B, head, (0.42, -0.85, 5), (0, 0, -1), 0.31, out_dir=(0.6, -0.75, 0.5), lid=catp, lid_cover=30,
           lid_roll=-6, iris='iris_brown')
    pts = wrap_curve(B, head, [(-0.85, 0.68), (-1.05, 0.68)], 0.68, inset=-0.035)
    lips(B, pts, 0.06, lip=(170, 150, 160))
    gill(B, head, -0.62, 0.62, 0.95, (100, 100, 112), bow=0.05, r=0.028)
    for sx in (1, -1):
        B.add(tube([(sx * 0.55, -1.0, 0.7), (sx * 0.95, -1.3, 0.78), (sx * 1.3, -1.45, 0.62), (sx * 1.42, -1.38, 0.42),
                    (sx * 1.3, -1.25, 0.34), (sx * 1.22, -1.35, 0.42)], [0.08, 0.068, 0.056, 0.05, 0.045, 0.045],
                   seg=10), 'charcoal', label='whisker')
        B.add(tube([(sx * 0.25, -1.08, 0.58), (sx * 0.35, -1.3, 0.42), (sx * 0.32, -1.38, 0.28), (sx * 0.25, -1.33, 0.22)],
                   [0.055, 0.048, 0.042, 0.04], seg=8), 'charcoal', label='whisker')
    yz_fin(B, FAN, 0.17, (130, 130, 140), (0, 0.85, 0.55), rx=40, s=0.8, edge=(205, 205, 212), label='tail')
    c0 = Vector((0, -0.1, 0.45))
    B.deform(lambda v: c0 + (v - c0) * 1.28, parts=set(range(first, len(B.parts))))
    B.add(tube([(0.62, -0.78, -1.14), (0.85, -1.02, -1.12), (1.05, -1.22, -1.13)], 0.05, seg=10), 'chrome', label='spoon')
    B.add(ellipsoid((0.18, 0.26, 0.06), 18, 8), 'chrome', M((1.12, -1.36, -1.14), (0, 0, 40)), label='spoon')

    def sugar(X):
        rgb, h = T.solid(X, (244, 242, 236), 0.03, 4)
        d, rid = T.voronoi(X.P, 60.0, 3)
        g = sstep(0.3, 0.1, d)
        return rgb * (1 - 0.06 * g[:, None]), 0.004 * g
    rbox(B, (0.32, 0.32, 0.3), sugar, M((-1.2, -0.9, -1.04), (0, 0, 20)), bevel=0.05, segs=2, label='sugar')


# =========================================================== Burgerfin Bassolini
def burger(B):
    R90 = M(rot=(90, 0, 0))
    bot = [(-1.3, 1.7, 1.7), (-1.24, 2.45, 2.45), (-1.08, 2.75, 2.75), (-0.82, 2.8, 2.8), (-0.62, 2.68, 2.68),
           (-0.56, 2.4, 2.4)]
    B.add(loft(sections_smooth(bot, 3), 44), lambda X: T.bun(X, cut_up=True), Matrix.Translation((0, 0.1, 0)) @ R90,
          label='bun_bottom')
    ctrl = [(-2.05, 0.3, 0.24, -0.32), (-1.95, 0.7, 0.72, -0.26), (-1.6, 0.98, 1.05, -0.18), (-1.0, 1.12, 1.18, -0.15),
            (0.0, 1.08, 1.12, -0.15), (0.8, 0.8, 0.82, -0.15), (1.35, 0.4, 0.44, -0.15), (1.55, 0.28, 0.3, -0.15)]

    def bass(X):
        res = T.skin(X, 'green', 'cream', lambda X: -0.45 + 0.04 * np.sin(X.y * 8), soft=0.06, scale=0.08,
                     back=(40, 100, 45), y0=-1.28)
        st = sstep(0.08, 0.04, np.abs(X.z + 0.18 + 0.05 * np.sin(X.y * 6) + 0.03 * T.fbm(X.P, 4, 2))) * \
            sstep(0.5, 0.7, np.abs(X.nx))
        return T.over(res, (35, 95, 45), st)
    body = body_loft(B, ctrl, bass)
    mm = look((0, -1.98, -0.3), (0, -1, -0.1))
    B.add(ellipsoid((0.4, 0.28, 0.2), 24, 12), 'mouth', mm, label='mouth')
    B.add(ellipsoid((0.22, 0.12, 0.1), 14, 7), 'tongue', mm @ Matrix.Translation((0, -0.1, 0.08)), label='tongue')
    B.add(torus(1.0, 0.075, 32, 10), (150, 200, 90), mm @ M(scale=(0.42, 0.3, 1)), label='lips')
    gill(B, body, -1.3, -0.5, 0.25, (40, 110, 45), bow=0.07)
    eye_on(B, body, (3, -1.45, 0.05), (-1, 0, 0), 0.33, out_dir=(1, -0.55, 0.3), lid=bass, lid_cover=32, lid_roll=10,
           iris='iris_brown')
    yz_fin(B, FORK, 0.19, 'green', (0, 1.45, -0.15), s=1.1, edge=(150, 210, 110), label='tail')
    pect(B, (0.48, -1.0, -0.45), 0.75, 'green', edge=(150, 210, 110))
    yz_fin(B, [(0, 0), (0.5, 0), (0.6, -0.4), (0.2, -0.35)], 0.13, 'green', (0, 0.9, -0.5), label='anal')

    def drape(v):
        rr = math.hypot(v.x, v.y)
        return v + Vector((0, 0, -max(0.0, rr - 0.95) ** 1.3 * 0.9))
    B.add(deform_geo(grid_slab(14, 14, 2.3, 2.3, 0.07), drape), 'cheese', M((0, 0.1, 0.45), (0, 0, 45)),
          mods=[('SUBSURF', dict(levels=1, render_levels=1))], label='cheese')
    lt = torus(1.32, 0.18, 72, 8, rfn=lambda u, v: 1.0 + 0.35 * max(0, math.cos(v)) * (0.5 + 0.5 * math.sin(u * 9)))
    lt = deform_geo(lt, lambda p: Vector((p.x, p.y, p.z * 0.45 + 0.07 * math.sin(math.atan2(p.y, p.x) * 11))))
    B.add(lt, 'lettuce', M((0, 0.1, 0.5)), label='lettuce')
    for x, y in [(0.5, -0.35), (-0.55, 0.15), (0.35, 0.65)]:
        def tom(X, cx=x, cy=0.1 + y):
            rgb, h = T.solid(X, 'tomato', 0.05, 5.0)
            rr = np.hypot(X.x - cx, X.y - cy)
            ang = np.arctan2(X.y - cy, X.x - cx)
            top = sstep(0.6, 0.9, np.abs(X.nz))
            seg = np.abs(np.sin(ang * 2.5))
            gel = sstep(0.5, 0.35, rr) * sstep(0.12, 0.2, rr) * sstep(0.25, 0.6, seg) * top
            rgb = rgb * (1 - gel[:, None]) + T.C((250, 120, 80))[None] * gel[:, None]
            dd = np.hypot(rr - 0.3, (seg - 0.75) * 0.25)
            seed = sstep(0.03, 0.015, dd) * top
            rgb = rgb * (1 - seed[:, None]) + T.C((255, 220, 140))[None] * seed[:, None]
            skin_ = sstep(0.49, 0.53, rr) * top
            rgb = rgb * (1 - skin_[:, None]) + T.C((205, 40, 30))[None] * skin_[:, None]
            return np.clip(rgb, 0, 1), np.zeros(X.n)
        rcyl(B, 0.55, 0.15, tom, M((x, 0.1 + y, 0.545)), seg=36, bevel=0.045, label='tomato')
    top = [(0.6, 2.55, 2.55), (0.66, 2.78, 2.78), (0.9, 2.9, 2.9), (1.25, 2.68, 2.68), (1.56, 2.05, 2.05),
           (1.75, 1.1, 1.1), (1.8, 0.2, 0.2)]
    bun = B.add(loft(sections_smooth(top, 3), 44), lambda X: T.bun(X), Matrix.Translation((0, 0.1, 0)) @ R90,
                label='bun_top')
    rnd = random.Random(4)
    for k in range(18):
        a = rnd.uniform(0, 2 * math.pi)
        rr = rnd.uniform(0.15, 1.1)
        loc, nrm = tsurf(B, bun, rr * math.cos(a), 0.1 + rr * math.sin(a))
        B.add(ellipsoid((0.06, 0.1, 0.035), 10, 5), (250, 238, 205), look(loc, nrm, up=(math.cos(a * 3), math.sin(a * 3), 0)),
              tw=0.5, label='sesame')
    B.add(tube([(0, 0.1, 1.4), (0, 0.1, 2.5)], 0.04, seg=8, res=1), lambda X: T.solid(X, 'wood_light', 0.08, 30),
          label='pick')
    B.add(prism([(0, 0), (0.6, 0.12), (0.0, 0.36)], 0.04), 'red', M((0.02, 0.1, 2.1)) @ plane_yz(),
          mods=[('BEVEL', dict(width=0.012, segments=2, limit_method='ANGLE', angle_limit=math.radians(50)))], label='flag')
    B.add(ellipsoid(0.13, 16, 10), 'olive', M((0, 0.1, 1.95)), label='olive')


FISH = [
    ('Fish_CroissantoCarpo', 'Rare', croissant,
     'Koi carp head (scales, gills, barbels, lidded eyes) on an arched 7-segment flaky croissant body, koi tail.'),
    ('Fish_SneakerinoSalmone', 'Rare', sneaker,
     'Chunky knit blue sneaker (treaded white sole, laces + chrome eyelets, stitching, bolt) with a face on the toe cap, salmon tail out of the collar.'),
    ('Fish_DonuttoDorado', 'Rare', donut,
     'Scaled dorado head on a fried ring donut with drippy pink icing and raised sprinkles; ribbed dorsal rides the ring.'),
    ('Fish_PizzarelliPikeroni', 'Epic', pizza,
     'Pizza-slice pike: tip is the toothy snout, bubbly cheese, pepperoni, basil, cheese drips, puffy crust before the tail.'),
    ('Fish_CappuccinoCatfisho', 'Epic', cappuccino,
     'Spotted catfish head in a glazed cappuccino cup on a saucer, foam cap with latte heart, long whiskers, spoon, sugar cube.'),
    ('Fish_BurgerfinBassolini', 'Epic', burger,
     'Largemouth bass as the patty between glossy sesame buns with melty cheese, lettuce, seeded tomato and a toothpick flag.'),
]
