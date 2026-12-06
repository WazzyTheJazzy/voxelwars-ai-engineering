"""Legendary / Mythic / Brainrot God / Secret fish (head -Y, up +Z)."""
from designs import *


# =========================================================== Tostapane Tunarino
def toaster(B):
    rbox(B, (1.7, 2.6, 1.75), 'chrome', M((0, 0, 0)), bevel=0.38, segs=5, label='body')
    rbox(B, (1.84, 2.72, 0.3), lambda X: T.plastic(X, 'navy'), M((0, 0, -0.85)), bevel=0.12, label='base')
    for sx in (1, -1):
        rbox(B, (0.42, 1.95, 0.08), 'charcoal', M((sx * 0.38, 0, 0.87)), bevel=0.03, segs=2, label='slot')
        rbox(B, (0.28, 1.82, 0.08), 'glow_orange', M((sx * 0.38, 0, 0.885)), bevel=0.02, segs=1, label='slot_glow')
        toast_slice(B, M((sx * 0.38, 0.0, 1.15), (0, sx * 9, 0)), thick=0.26, s=0.66, pores=0, seed=sx + 5)
    # lever track + knob, browning dial with chrome ring and pointer
    rbox(B, (0.06, 0.18, 0.9), 'charcoal', M((0.86, -0.55, 0.05)), bevel=0.02, segs=2, label='lever_slot')
    rbox(B, (0.25, 0.4, 0.16), lambda X: T.plastic(X, (25, 25, 30)), M((0.95, -0.55, 0.32)), bevel=0.06, label='lever')
    rcyl(B, 0.2, 0.12, lambda X: T.plastic(X, (25, 25, 30)), M((0.89, 0.55, -0.15), (0, 90, 0)), seg=32, bevel=0.035,
         label='dial')
    B.add(torus(0.21, 0.025, 32, 8), 'chrome', M((0.86, 0.55, -0.15), (0, 90, 0)), label='dial_ring')
    rbox(B, (0.05, 0.05, 0.16), 'red', M((0.96, 0.55, -0.07)), bevel=0.015, segs=1, label='pointer')
    for k in range(5):
        a = math.radians(-60 + 30 * k)
        B.add(ellipsoid(0.022, 8, 5), 'charcoal', M((0.855, 0.55 + 0.27 * math.sin(a), -0.15 + 0.27 * math.cos(a))),
              label='tick')
    for sx in (1, -1):
        eye(B, (sx * 0.42, -1.12, 0.3), (sx * 0.3, -1, 0.12), 0.4, lid='chrome', lid_cover=42, iris='iris_blue')
        bp = [B.surf(0, (sx * x, -5, z), (0, 1, 0))[0] + Vector((0, -0.02, 0)) for x, z in ((0.14, 0.74), (0.42, 0.82), (0.68, 0.7))]
        brow(B, [tuple(p) for p in bp], 0.06, 'charcoal')
    lips(B, [(0.42, -1.31, -0.25), (0.22, -1.33, -0.42), (0.0, -1.335, -0.46), (-0.22, -1.33, -0.42),
             (-0.42, -1.31, -0.25)], 0.06, lip=(70, 80, 120))
    B.add(tube([(0, 1.0, 0.0), (0, 1.45, 0.0), (0, 1.7, 0.0)], [0.38, 0.25, 0.18], seg=20), lambda X: T.plastic(X, 'navy'),
          label='peduncle')
    yz_fin(B, CRESCENT, 0.21, 'navy', (0, 1.6, 0.0), s=1.15, edge=(70, 100, 190), label='tail')
    B.add(tube([(0, 1.62, 0), (0, 1.78, 0)], 0.1, seg=12), 'yellow', label='keel')
    for k in range(4):
        y = 0.42 + 0.2 * k
        for zs in (1, -1):
            B.add(prism([(0, 0), (0.18, 0), (0.16, 0.2)], 0.07), 'yellow',
                  M((0, y, zs * 0.84), (0 if zs > 0 else 180, 0, 0)) @ plane_yz(),
                  mods=[('BEVEL', dict(width=0.015, segments=2, limit_method='ANGLE', angle_limit=math.radians(50)))],
                  label='finlet')
    sickle = [(-0.15, 0.0), (0.15, 0.0), (0.2, 0.6), (0.08, 1.25), (-0.05, 0.75)]
    pect(B, (0.8, -0.35, -0.1), 1.0, 'navy', thick=0.11, out=1.1, droop=-0.25, outline=sickle, edge=(70, 100, 190))
    cord = [(0, 1.25, -0.8), (0.2, 1.55, -0.95)]
    for k in range(10):
        a = k * 0.9
        cord.append((0.45 + 0.25 * math.cos(a), 1.75 + k * 0.05, -0.95 + 0.22 * math.sin(a)))
    B.add(tube(cord, 0.05, seg=8, res=3), 'charcoal', label='cord')
    pe = Vector(cord[-1])
    rbox(B, (0.3, 0.26, 0.2), lambda X: T.plastic(X, 'dark_gray'), M(pe + Vector((0.1, 0.1, 0))), bevel=0.05, label='plug')
    for dz in (-0.05, 0.05):
        rbox(B, (0.14, 0.03, 0.05), 'brass', M(pe + Vector((0.3, 0.1, dz))), bevel=0.008, segs=1, label='prong')


# =========================================================== Rocketto Swordfino
def rocket(B):
    ctrl = [(-1.1, 0.08, 0.08), (-0.95, 0.48, 0.48), (-0.6, 0.98, 0.98), (-0.1, 1.2, 1.2), (0.6, 1.2, 1.2),
            (1.05, 1.06, 1.06), (1.2, 0.82, 0.82)]

    def hull(X):
        y = X.y
        white = T.plastic(X, (236, 236, 232))
        blue = T.plastic(X, 'blue')
        red = T.plastic(X, (220, 50, 45))
        e = 0.2 + 0.1 * np.sin(y * 10)
        res = T.mix(white, blue, sstep(e - 0.03, e + 0.03, X.nz))
        nose = sstep(-0.53, -0.57, y)
        band = sstep(0.4, 0.44, y) * sstep(0.62, 0.58, y)
        res = T.mix(res, red, np.clip(nose + band, 0, 1))
        th = np.arctan2(X.z, X.x)
        seams = np.zeros(X.n)
        for yl in (-0.55, 0.42, 0.6, 0.05):
            seams = np.maximum(seams, sstep(0.012, 0.004, np.abs(y - yl)))
            rv = np.hypot(y - (yl + (0.05 if yl != 0.6 else -0.05)), ((th * 8 / np.pi) % 1.0 - 0.5) * 0.25)
            seams = np.maximum(seams, 0.8 * sstep(0.022, 0.014, rv) * (yl != 0.05))
        res = (res[0] * (1 - 0.45 * seams[:, None]), res[1] - 0.006 * seams)
        return res
    body = body_loft(B, ctrl, hull, n=30)
    B.add(tube([(0, -1.0, 0.0), (0, -1.7, 0.05), (0, -2.6, 0.12)], [0.16, 0.1, 0.02], seg=14, res=6), 'steel',
          label='sword')
    noz = [(1.1, 0.78, 0.78), (1.25, 0.62, 0.62), (1.45, 0.76, 0.76), (1.62, 0.98, 0.98)]
    B.add(loft(sections_smooth(noz, 3), 36), lambda X: T.matcap_metal(X, (30, 30, 36), (150, 150, 160), (90, 92, 100)),
          label='nozzle')
    spiky = lambda amp, ph: (lambda y, a, i, j: 1 + amp * max(0.0, math.cos(a * 5 + ph + y * 2.0)) ** 2)

    def flame(c0, c1, y0, y1):
        def f(X):
            t = np.clip((X.y - y0) / (y1 - y0), 0, 1)
            rgb = T.C(c0)[None] * (1 - t[:, None]) + T.C(c1)[None] * t[:, None]
            rgb = rgb * (1 + 0.06 * T.fbm(X.P * np.array([1, 0.4, 1]), 5, 2)[:, None])
            return np.clip(rgb, 0, 1), np.zeros(X.n)
        return f
    B.add(loft(sections_smooth([(1.45, 0.78, 0.78), (1.75, 0.82, 0.82), (2.05, 0.7, 0.7), (2.25, 0.05, 0.05)], 3), 28),
          flame((255, 250, 200), 'glow_yellow', 1.5, 2.2), label='flame_core')
    B.add(loft(sections_smooth([(1.85, 0.5, 0.5), (2.05, 0.98, 0.98), (2.4, 0.9, 0.9), (2.7, 0.3, 0.3),
                                (2.85, 0.02, 0.02)], 3), 40, rfn=spiky(0.35, 0.0)), flame('glow_yellow', 'glow_orange', 1.9, 2.8),
          label='flame_mid')
    B.add(loft(sections_smooth([(2.45, 0.45, 0.45), (2.65, 0.82, 0.82), (2.95, 0.6, 0.6), (3.2, 0.2, 0.2),
                                (3.32, 0.02, 0.02)], 3), 40, rfn=spiky(0.4, 0.6)), flame('glow_orange', 'glow_red', 2.5, 3.3),
          label='flame_out')
    fo = [(0, 0), (0.85, 0), (1.15, 0.8), (0.9, 0.85), (0.25, 0.32)]
    for a in (210, 330, 90):
        ar = math.radians(a)
        rd = Vector((math.cos(ar), 0, math.sin(ar)))
        nrm = Vector((0, 1, 0)).cross(rd)
        m = Matrix((Vector((0, 1, 0)), rd, nrm)).transposed().to_4x4()
        m.translation = Vector((0, 0.3, 0)) + rd * 0.42
        fo2 = fo if a != 90 else sc(fo, 0.8)
        B.add(prism(fo2, 0.14), lambda X: T.plastic(X, (220, 50, 45)), m,
              mods=[('BEVEL', dict(width=0.05, segments=q(3, 2), limit_method='ANGLE', angle_limit=math.radians(40)))],
              label='rocket_fin')
    yz_fin(B, [(0, 0), (0.95, 0), (0.6, 0.3), (0.22, 0.95), (-0.02, 0.85)], 0.13, 'blue', (0, -0.55, 0.5),
           edge=(130, 180, 250), label='sail')
    pect(B, (0.5, -0.45, -0.25), 0.75, 'blue', out=1.0, edge=(130, 180, 250))
    for sx in (1, -1):
        loc, nrm = B.surf(body, (sx * 3, 0.1, 0.12), (-sx, 0, 0))
        B.add(torus(0.2, 0.06, 28, 10), 'steel', look(loc, nrm), label='porthole')
        B.add(ellipsoid((0.19, 0.19, 0.05), 24, 8), lambda X: T.glass_lens(X, (60, 130, 200)), look(loc, nrm),
              label='glass')
    eye_on(B, body, (3, -0.5, 0.2), (-1, 0, 0), 0.36, out_dir=(1, -0.7, 0.25), lid=hull, lid_cover=40,
           lid_roll=-8, iris='iris_blue')
    pts = wrap_curve(B, body, [(-0.62, -0.32), (-0.85, -0.24)], -0.2, inset=0.0)
    lips(B, pts, 0.05, lip=(235, 110, 100))


# =========================================================== Discoball Angleroni
def disco_ball(B, bc, rb, rnd):
    B.add(ellipsoid(rb * 0.97, 24, 14), (40, 40, 50), M(bc), label='ball_core')
    sv, sf = ellipsoid(1.0, 20, 12)
    tv, tf = [], []
    for f in sf:
        pts = [Vector(sv[i]) for i in f]
        cen = sum(pts, Vector()) / len(pts)
        base = len(tv)
        ring_in = [(cen + (p - cen) * 0.82).normalized() * rb * 0.98 for p in pts]
        ring_out = [(cen + (p - cen) * 0.82).normalized() * rb * 1.04 for p in pts]
        tv += [tuple(bc + p) for p in ring_in + ring_out]
        n = len(pts)
        tf.append(tuple(base + i for i in range(n)))
        tf.append(tuple(base + n + i for i in range(n)))
        for i in range(n):
            tf.append((base + i, base + (i + 1) % n, base + n + (i + 1) % n, base + n + i))
    tc = np.array([T.C(c) for c in [(232, 236, 245), (250, 250, 250), (180, 186, 200), (200, 235, 250),
                                     (225, 230, 240), (200, 180, 245), (150, 250, 245), (140, 200, 245),
                                     (245, 190, 230), (255, 240, 150)]])
    bcn = np.array(bc)

    def tiles(X):
        d = X.P - bcn[None]
        d /= np.linalg.norm(d, axis=1, keepdims=True)
        k = np.round(d * 5)
        hsh = T.hash3(k[:, 0], k[:, 1], k[:, 2], 9)
        col = tc[(hsh * len(tc)).astype(int) % len(tc)]
        shade = 0.55 + 0.45 * T.sstep(-0.4, 0.9, X.nz) + 0.25 * T.hash3(k[:, 0], k[:, 1], k[:, 2], 3)
        rim = T.sstep(0.6, 0.9, np.abs((X.N * d).sum(1)))
        rgb = col * shade[:, None] * (0.6 + 0.4 * rim[:, None])
        return np.clip(rgb, 0, 1), np.zeros(X.n)
    B.add((tv, tf), tiles, smooth=False, tw=1.2, label='tiles')


def angler(B):
    ctrl = [(-1.15, 0.7, 0.55, 0.0), (-1.05, 1.45, 1.4, 0.05), (-0.7, 1.9, 1.82, 0.08), (-0.1, 1.98, 1.86, 0.05),
            (0.5, 1.6, 1.5, 0.0), (0.95, 0.9, 0.8, 0.0), (1.2, 0.4, 0.35, 0)]

    def skin(X):
        res = T.skin(X, 'dark_purple', 'purple', lambda X: -0.5 + 0.06 * np.sin(X.y * 9), soft=0.08, scale=0.09,
                     scale_amt=0.22, back=(48, 20, 80), y0=-0.5)
        d, rid = T.voronoi(X.P, 6.0, 41)
        dots = sstep(0.16, 0.1, d) * (rid > 0.7) * sstep(-0.6, -0.2, X.z)
        return T.over(res, (120, 245, 240), dots)
    body = body_loft(B, ctrl, skin, n=30)
    mouth = deform_geo(ellipsoid((0.82, 0.3, 0.22), 36, 14), lambda p: p + Vector((0, 0, 0.42 * (p.x / 0.82) ** 2)))
    B.add(mouth, (28, 10, 26), M((0, -1.0, -0.38)), label='mouth')
    B.add(deform_geo(ellipsoid((0.4, 0.2, 0.09), 20, 8), lambda p: p + Vector((0, 0, 0.1 * (p.x / 0.4) ** 2))), 'tongue',
          M((0, -1.1, -0.5)), label='tongue')
    # lips around the grin
    lp = []
    for k in range(13):
        x = -0.8 + 1.6 * k / 12
        lp.append((x, -1.0 - 0.28 * math.sqrt(max(0.0, 1 - (x / 0.84) ** 2)), -0.38 + 0.42 * (x / 0.82) ** 2 + 0.2))
    B.add(tube(lp, 0.055, seg=10, res=2), (110, 50, 150), label='lip')
    lp2 = [(x, y + 0.01, z - 0.4) for x, y, z in lp[2:-2]]
    B.add(tube(lp2, 0.05, seg=10, res=2), (110, 50, 150), label='lip')
    rnd = random.Random(9)
    for k in range(9):
        x = -0.62 + 1.24 * k / 8
        zt = -0.38 + 0.42 * (x / 0.82) ** 2 + 0.2
        loc, nrm = B.surf(body, (x, -3, zt + 0.05), (0, 1, 0))
        ln = rnd.uniform(0.16, 0.26) * (1.25 if k in (2, 6) else 1.0)
        B.add(fang(0.065, ln), 'bone', M(loc + Vector((0, -0.02, -0.02)), (180, 0, 0)), label='tooth')
    for k in range(7):
        x = -0.5 + 1.0 * k / 6
        zb = -0.38 + 0.42 * (x / 0.82) ** 2 - 0.2
        loc, nrm = B.surf(body, (x, -3, zb - 0.06), (0, 1, 0))
        B.add(fang(0.055, rnd.uniform(0.12, 0.2)), 'bone', M(loc + Vector((0, -0.02, 0.02))), label='tooth')
    stalk = [(0, -0.55, 0.85), (0, -0.7, 1.45), (0, -1.2, 1.82), (0, -1.75, 1.72), (0, -1.95, 1.4)]
    B.add(tube(stalk, [0.09, 0.07, 0.06, 0.05, 0.05], seg=10), skin, label='stalk')
    bc = Vector((0, -1.95, 0.95))
    rcyl(B, 0.1, 0.12, 'chrome', M(bc + Vector((0, 0, 0.43))), seg=16, bevel=0.02, label='cap')
    B.add(torus(0.06, 0.02, 12, 6), 'chrome', M(bc + Vector((0, 0, 0.5)), (90, 0, 0)), label='loop')
    disco_ball(B, bc, 0.42, rnd)
    eye_on(B, body, (3, -0.78, 0.42), (-1, 0, 0), 0.36, out_dir=(1, -0.8, 0.3), lid=skin, lid_cover=18, lid_roll=16,
           iris=(200, 40, 60))
    for sx in (1, -1):
        brow(B, [(sx * 0.3, -1.08, 0.9), (sx * 0.6, -0.98, 0.8), (sx * 0.86, -0.72, 0.62)], 0.075, (20, 8, 30))
    tail = [(0, -0.2), (0.6, -0.7), (1.0, -0.85), (0.9, -0.4), (1.1, 0.0), (0.9, 0.4), (1.0, 0.85), (0.6, 0.7), (0, 0.2)]
    yz_fin(B, tail, 0.17, 'purple', (0, 1.1, 0.0), s=1.0, edge=(190, 150, 250), label='tail')
    pect(B, (0.85, -0.2, -0.3), 0.75, 'purple', out=0.9, edge=(190, 150, 250))
    for k, y in enumerate((0.0, 0.35, 0.65)):
        loc, nrm = tsurf(B, body, 0, y)
        B.add(fang(0.1, 0.38 - k * 0.08), skin, look(loc - nrm * 0.05, nrm + Vector((0, 0.6, 0))), label='spine')
    gill(B, body, -0.42, -0.45, 0.25, (50, 20, 85), bow=0.07)
    for sx in (1, -1):
        for k in range(5):
            y = -0.35 + k * 0.28
            loc, nrm = B.surf(body, (sx * 3, y, -0.15 + 0.08 * math.sin(k)), (-sx, 0, 0))
            B.add(ellipsoid((0.07, 0.07, 0.04), 12, 6), 'glow_cyan', look(loc, nrm), label='photophore')


# =========================================================== Fridgeon Flounderini
def fridge(B):
    """Retro fridge lying on its back: the door faces +X (the flounder's eyed side), fridge top = fish head (-Y)."""
    X_ = 0.45
    mint = lambda X: T.enamel(X, (150, 225, 190))
    rbox(B, (0.9, 3.0, 2.0), mint, M((0, 0, 0)), bevel=0.34, segs=5, label='body')
    rbox(B, (0.1, 2.75, 1.78), 'glow_cyan', M((X_, 0.0, 0.0)), bevel=0.04, segs=2, label='seam')
    rbox(B, (0.16, 0.86, 1.72), mint, M((X_ + 0.04, -0.93, 0.0)), bevel=0.07, segs=3, label='door1')
    rbox(B, (0.16, 1.78, 1.72), mint, M((X_ + 0.04, 0.47, 0.0)), bevel=0.07, segs=3, label='door2')
    D = X_ + 0.12
    for y0, y1 in ((-1.25, -0.62), (-0.32, 1.2)):
        B.add(tube([(D - 0.02, y0, 0.62), (D + 0.16, y0 + 0.1, 0.64), (D + 0.16, y1 - 0.1, 0.64), (D - 0.02, y1, 0.62)],
                   0.075, seg=14), 'chrome', label='handle')
    side = lambda y, z, rot=0: look((D, y, z), (1, 0, 0), up=(0, 0, 1)) @ M(rot=(0, 0, rot))
    rbox(B, (0.62, 0.2, 0.06), 'chrome', side(0.95, -0.62), bevel=0.04, segs=2, label='badge')
    rbox(B, (0.44, 0.1, 0.05), 'red', side(0.95, -0.62) @ Matrix.Translation((0, 0, 0.03)), bevel=0.012, segs=1,
         label='badge_red')
    bev = [('BEVEL', dict(width=0.025, segments=q(3, 2), limit_method='ANGLE', angle_limit=math.radians(50)))]
    heart = smooth_outline([(0, -0.18), (0.2, 0.02), (0.2, 0.14), (0.1, 0.2), (0, 0.12), (-0.1, 0.2), (-0.2, 0.14),
                            (-0.2, 0.02)], 4)
    B.add(prism(sc(heart, 1.3), 0.08), lambda X: T.plastic(X, 'red'), side(0.0, 0.15, 10), mods=bev, label='heart')
    star = []
    for k in range(10):
        a = math.pi / 2 + k * math.pi / 5
        rr = 0.27 if k % 2 == 0 else 0.12
        star.append((rr * math.cos(a), rr * math.sin(a)))
    B.add(prism(star, 0.08), lambda X: T.plastic(X, 'yellow'), side(0.55, 0.05, -12), mods=bev, label='star')
    rcyl(B, 0.15, 0.08, lambda X: T.plastic(X, 'sky'), side(0.95, 0.25), seg=24, bevel=0.025, label='dot')

    def note(X):
        rgb, h = T.solid(X, (246, 240, 210), 0.02, 4)
        Lz = X.P[:, 2]
        lines = sstep(0.008, 0.003, np.abs(((Lz + 0.45) % 0.07) - 0.035)) * sstep(0.6, 0.9, X.nx)
        return rgb * (1 - 0.35 * lines[:, None]), h
    rbox(B, (0.34, 0.42, 0.04), note, side(0.3, -0.45, 12), bevel=0.012, segs=1, label='note')
    B.add(prism(sc(smooth_outline([(-0.22, 0), (0, -0.09), (0.12, 0), (0.22, -0.08), (0.22, 0.08), (0.12, 0), (0, 0.09)],
                                  3), 1.2), 0.08), lambda X: T.plastic(X, 'orange'), side(-0.15, -0.35, 15), mods=bev,
          label='fish_magnet')
    for (y, z, r) in ((-1.02, 0.38, 0.36), (-0.82, -0.32, 0.33)):
        rcyl(B, r * 0.85, 0.3, mint, look((D + 0.05, y, z), (1, 0, 0)), seg=28, bevel=0.08, label='socket')
        eye(B, (D + 0.25, y, z), (1.0, -0.45, 0.1), r, lid=mint, lid_cover=40, iris='iris_blue')
    lips(B, [(0.3, -1.52, -0.55), (0.15, -1.53, -0.68), (-0.05, -1.53, -0.66), (-0.18, -1.52, -0.55)], 0.055,
         lip=(240, 130, 140))
    coil = []
    for k in range(9):
        y = -0.9 + k * 0.24
        coil += [(-X_ - 0.02, y, 0.6), (-X_ - 0.02, y + 0.12, -0.6)] if k % 2 == 0 else [(-X_ - 0.02, y, -0.6), (-X_ - 0.02, y + 0.12, 0.6)]
    B.add(tube(coil, 0.04, seg=8, res=2), 'charcoal', label='coil')
    for zs in (1, -1):
        pts = []
        for k in range(17):
            t = k / 16
            y = -0.95 + 2.25 * t
            h = 0.22 + 0.42 * math.sin(math.pi * t) ** 0.7 + 0.07 * abs(math.sin(t * 22))
            pts.append((y, zs * (0.85 + h)))
        outline = [(1.3, zs * 0.7), (-0.95, zs * 0.7)] + pts
        if zs < 0:
            outline = list(reversed(outline))
        fin(B, outline, 0.15, 'teal', plane_yz(), smooth_pts=False, edge=(120, 220, 210), ribs=12, label='frill')
    yz_fin(B, sc(FAN, 1.0, 1.25), 0.16, 'teal', (0, 1.42, 0.0), s=1.05, edge=(120, 220, 210), label='tail')
    side_fin_pair(B, (0.3, -0.35, -0.55), Vector((0.5, 1.0, -0.4)), Vector((1.0, -0.2, 0.6)), sc(PECT, 0.6), 0.09, 'teal')
    for k, y in enumerate((-1.25, -1.05, -0.85, -0.65)):
        B.add(fang(0.07, 0.24 + 0.08 * (k % 2)), 'ice', M((0.2 - 0.12 * k, y, -0.96), (180, 0, 0)), label='icicle')


# =========================================================== Trumpetto Sharkatino
def shark(B):
    ctrl = [(-2.1, 0.1, 0.1, -0.05), (-2.0, 0.48, 0.36, -0.04), (-1.7, 0.88, 0.76, 0.0), (-1.2, 1.12, 1.06, 0.04),
            (-0.5, 1.16, 1.15, 0.05), (0.1, 1.0, 1.0, 0.03), (0.5, 0.78, 0.78, 0.0), (0.62, 0.6, 0.6, 0.0)]
    skin = zsplit((122, 128, 140), (236, 234, 228), -0.12, 0.07, 7.0, scale=0, back=(92, 98, 112))
    body = body_loft(B, ctrl, skin, n=28)
    B.add(torus(0.33, 0.1, 32, 10), 'brass', M((0, 0.6, 0.0), (90, 0, 0)), label='ring')
    B.add(tube([(0, 0.55, 0.05), (0, 1.0, 0.08), (0, 1.55, 0.1)], 0.13, seg=16), 'brass', label='pipe')
    bell = [(1.5, 0.28, 0.28, 0.1), (1.8, 0.34, 0.34, 0.1), (2.05, 0.5, 0.5, 0.1), (2.25, 0.82, 0.82, 0.1),
            (2.38, 1.25, 1.25, 0.1), (2.44, 1.38, 1.38, 0.1)]

    def bellp(X):
        inner = (X.ny > 0.75) & (X.y > 2.3)
        return T.mix(T.brass(X), T.copper(X), inner.astype(float))
    B.add(loft(sections_smooth(bell, 4), 44), bellp, label='bell')
    B.add(torus(0.69, 0.05, 48, 8), 'gold_metal', M((0, 2.43, 0.1), (90, 0, 0)), label='bell_rim')
    for k, y in enumerate((0.78, 1.0, 1.22)):
        rcyl(B, 0.1, 0.62, 'brass', M((0, y, -0.02)), seg=18, bevel=0.025, label='valve')
        B.add(cylinder(0.035, 0.22, 10), 'chrome', M((0, y, 0.36)), label='stem')
        rcyl(B, 0.09, 0.06, 'pearl', M((0, y, 0.48)), seg=18, bevel=0.025, label='cap')
    B.add(tube([(0, 0.78, -0.3), (0, 1.3, -0.36), (0, 1.62, -0.28), (0, 1.72, -0.08), (0, 1.6, 0.06)], 0.1, seg=14),
          'brass', label='slide')
    rbox(B, (0.12, 0.6, 0.05), 'gold_metal', M((0, 1.0, -0.33)), bevel=0.02, segs=1, label='brace')
    yz_fin(B, [(0, 0), (0.95, 0), (0.75, 0.25), (0.62, 0.95), (0.3, 0.55)], 0.17, (122, 128, 140), (0, -0.75, 0.42),
           edge=(190, 196, 206), scallop=0.02, label='dorsal')
    pect(B, (0.48, -0.95, -0.35), 1.05, (122, 128, 140), out=1.0, droop=-0.45,
         outline=[(-0.2, 0.0), (0.2, 0.0), (0.3, 0.6), (0.12, 1.15), (-0.12, 0.6)], edge=(190, 196, 206), scallop=0.02)
    for sx in (1, -1):
        for k in range(3):
            y = -1.05 + k * 0.13
            g = surface_points(B, body, [(sx * 3, y, z) for z in (0.12, -0.02, -0.16)], (-sx, 0, 0), inset=0.008)
            if len(g) == 3:
                B.add(tube(g, [0.02, 0.028, 0.02], seg=8), (80, 84, 96), label='gill')
    r = 0.34
    lens = smooth_outline([(-0.42, 0.12), (0.42, 0.12), (0.38, -0.1), (0.15, -0.24), (-0.2, -0.24), (-0.42, -0.08)], 4)
    gl = []
    for sx in (1, -1):
        loc, nrm = B.surf(body, (sx * 3, -1.45, 0.24), (-sx, 0, 0))
        d = Vector((sx * 1.0, -0.6, 0.3)).normalized()
        E = loc - nrm * r * 0.42
        eye(B, E, d, r, look_off=(0.0, 0.32), lid=skin, lid_cover=42, iris='iris_blue')
        m = look(E + d * (r * 1.0) + Vector((0, 0, -r * 0.42)), Vector((sx * 1.0, -0.75, 0.1)), up=(0, 0, 1))
        B.add(prism(lens if sx > 0 else [(-u, v) for u, v in lens], 0.08), T.glass_lens, m,
              mods=[('BEVEL', dict(width=0.03, segments=q(3, 2), limit_method='ANGLE', angle_limit=math.radians(50)))],
              label='lens')
        gl.append((m, sx))
    inner = [gl[0][0] @ Vector((-0.42, 0.06, 0)), gl[1][0] @ Vector((0.42, 0.06, 0))]
    top = B.surf(body, ((inner[0].x + inner[1].x) / 2, (inner[0].y + inner[1].y) / 2, 4), (0, 0, -1))[0]
    B.add(tube([tuple(inner[0]), tuple(top + Vector((0, 0, 0.04))), tuple(inner[1])], 0.035, seg=8), (20, 20, 26),
          label='bridge')
    for m, sx in gl:
        outer = m @ Vector((0.42 * sx, 0.06, 0))
        loc, nrm = B.surf(body, (sx * 3, -0.9, outer.z), (-sx, 0, 0))
        B.add(tube([tuple(outer), tuple((outer + loc) / 2 + Vector((sx * 0.06, 0, 0))), tuple(loc + nrm * 0.02)],
                   0.03, seg=8), (20, 20, 26), label='temple')
    pts = wrap_curve(B, body, [(-1.45, -0.22), (-1.7, -0.2), (-1.9, -0.14)], -0.12, inset=0.01)
    lips(B, pts, 0.05, lip=(150, 156, 168))
    for p in pts[1:-1]:
        B.add(fang(0.045, 0.12), 'bone', M(Vector(p) + Vector((0, 0, -0.01)), (180, 0, 0)), label='tooth')


# =========================================================== Lurkerino Larvissimo
def lurker(B):
    rnd = random.Random(21)
    noise = {}

    def bump(y, a, i, j):
        if (i, j) not in noise:
            noise[(i, j)] = rnd.uniform(-1, 1)
        return 1.0 + 0.03 * noise[(i, j)]

    def skin(X):
        res = T.skin(X, (22, 90, 100), (50, 155, 160), lambda X: -0.62 + 0.06 * np.sin(X.y * 8), soft=0.08, scale=0,
                     back=(10, 50, 60))
        d, rid = T.voronoi(X.P, 5.0, 51)
        bumpm = sstep(0.5, 0.0, d)
        rgb = res[0] * (1 + 0.15 * bumpm[:, None])
        d2, r2 = T.voronoi(X.P, 9.0, 52)
        spot = sstep(0.14, 0.09, d2) * (r2 > 0.82) * sstep(-0.5, -0.1, X.z)
        rgb = rgb * (1 - spot[:, None]) + T.C((120, 245, 240))[None] * spot[:, None]
        return np.clip(rgb, 0, 1), res[1] + 0.03 * bumpm
    body = body_loft(B, ctrl := [(-1.2, 0.6, 0.6, 0.0), (-1.1, 1.45, 1.38, 0.02), (-0.75, 2.0, 1.9, 0.05),
                                 (-0.15, 2.2, 2.05, 0.05), (0.45, 1.95, 1.8, 0.0), (0.9, 1.32, 1.22, -0.05),
                                 (1.2, 0.5, 0.45, -0.1)], skin, n=30, rfn=bump)
    ed = Vector((0.0, -1, 0.3)).normalized()
    ep = Vector((0, -1.52, 0.2))
    R = 0.78
    eye(B, ep, ed, R, sclera='glow_yellow', pupil=0.6, slit=True, iris=(255, 196, 60), lid=skin, lid_cover=40,
        lid_side=10, tw=2.2)
    B.add(torus(R * 0.98, 0.13, 48, 12), skin, look(ep + ed * (R * 0.12), ed), label='eye_rim')
    pts = wrap_curve(B, body, [(-0.95, -0.66), (-1.08, -0.72)], -0.74, inset=0.01)
    lips(B, pts, 0.055, lip=(30, 110, 120))
    for k in range(5):
        x = -0.32 + 0.64 * k / 4
        loc, nrm = B.surf(body, (x, -3, -0.76 + 0.12 * (x / 0.4) ** 2), (0, 1, 0))
        B.add(fang(0.055, 0.13), 'bone', M(loc + Vector((0, -0.03, -0.02)), (180, 0, 0)), label='tooth')

    def tent(X):
        res = T.skin(X, (18, 78, 88), (40, 140, 150), 0.0, scale=0, sheen=False)
        under = sstep(-0.2, -0.6, X.nz)
        d, rid = T.voronoi(X.P, 11.0, 61)
        s = sstep(0.32, 0.22, d) * under
        ring = sstep(0.36, 0.3, d) * sstep(0.22, 0.28, d) * under
        res = T.over(res, (150, 205, 200), s)
        res = T.over(res, (20, 70, 80), ring)
        return res[0], res[1] - 0.01 * s
    for k in range(6):
        ph = math.radians(-25 + k * 46)
        d = Vector((math.cos(ph), math.sin(ph), 0))
        base = Vector((0, 0.2, -0.55)) + d * 0.45
        p1 = base + d * 0.35 + Vector((0, 0, -0.4))
        p2 = base + d * 0.75 + Vector((0, 0, -0.5))
        p3 = base + d * 0.98 + Vector((0, 0, -0.3))
        p4 = base + d * 0.9 + Vector((0, 0, -0.12))
        B.add(tube([tuple(base), tuple(p1), tuple(p2), tuple(p3), tuple(p4)], [0.26, 0.22, 0.16, 0.11, 0.08], seg=16,
                   res=5), tent, label='tentacle')
    frill = [(0, 0), (0.55, -0.1), (0.75, 0.3), (0.55, 0.35), (0.6, 0.65), (0.35, 0.5), (0.25, 0.8), (0.05, 0.45)]
    for sx in (1, -1):
        m = look((sx * 0.85, -0.2, 0.55), (sx * 0.4, 0.2, 1.0), up=(sx * 0.8, 0.3, 0.6))
        fin(B, frill if sx > 0 else [(-u, v) for u, v in frill], 0.11, (40, 150, 160), m @ M(rot=(0, 0, -60 * sx)),
            smooth_pts=False, edge=(120, 240, 235), scallop=0.0, label='frill')
    for k, y in enumerate((-0.45, -0.1, 0.25, 0.55)):
        loc, nrm = tsurf(B, body, 0, y)
        B.add(fang(0.11, 0.3 - 0.04 * k), 'bone', look(loc - nrm * 0.04, nrm + Vector((0, 0.5, 0))), label='spike')
    for k in range(7):
        a = rnd.uniform(0.25, 2.9)
        y = rnd.uniform(-0.4, 0.6)
        d = Vector((math.cos(a), 0, math.sin(a)))
        loc, nrm = B.surf(body, Vector((0, y, 0)) + d * 3, -d)
        B.add(ellipsoid((0.08, 0.08, 0.04), 12, 6), 'glow_cyan', look(loc, nrm), label='photophore')
    yz_fin(B, [(0, -0.2), (0.5, -0.45), (0.45, 0), (0.5, 0.45), (0, 0.2)], 0.13, (40, 150, 160), (0, 1.1, -0.08), s=1.0,
           edge=(120, 240, 235), label='tail')


# =========================================================== Pescatrice Suprema
def suprema(B):
    ctrl = [(-1.85, 0.16, 0.16, -0.1), (-1.75, 0.56, 0.6, -0.08), (-1.45, 0.9, 1.15, 0.0), (-0.9, 1.05, 1.55, 0.05),
            (-0.2, 1.0, 1.6, 0.05), (0.4, 0.85, 1.3, 0.02), (0.9, 0.45, 0.6, 0.0), (1.15, 0.28, 0.32, 0)]
    skin = zsplit((242, 178, 36), (255, 222, 90), -0.3, 0.06, 9.0, scale=0.08, scale_amt=0.18, back=(225, 150, 25), y0=-1.12)
    body = body_loft(B, ctrl, skin, n=24)
    secs = sections_smooth(ctrl, 4)

    def prof(y):
        for a, b in zip(secs, secs[1:]):
            if a[0] <= y <= b[0]:
                t = (y - a[0]) / max(1e-6, b[0] - a[0])
                return lerp(a[1], b[1], t), lerp(a[2], b[2], t), lerp(a[3], b[3], t)
        s = secs[0] if y < secs[0][0] else secs[-1]
        return s[1], s[2], s[3]
    veil = [(0, -0.25), (0.5, -0.9), (1.2, -1.4), (1.65, -1.15), (1.4, -0.5), (1.7, 0.0), (1.4, 0.5), (1.65, 1.15),
            (1.2, 1.4), (0.5, 0.9), (0, 0.25)]
    yz_fin(B, veil, 0.15, (245, 185, 40), (0, 1.0, 0.0), edge=(255, 238, 140), edge_mix=0.6, ribs=9, label='veil')
    for sx in (1, -1):
        for (u, v) in ((0.75, 0.55), (0.75, -0.55), (1.15, 0.0)):
            B.add(ellipsoid((0.06, 0.08, 0.08), 12, 8), lambda X: T.gem(X, (70, 230, 240)), M((sx * 0.05, 1.0 + u, v)),
                  label='tail_gem')
    yz_fin(B, [(0, 0), (0.6, 0), (0.85, -0.55), (0.5, -0.65), (0.15, -0.35)], 0.13, (245, 185, 40), (0, 0.2, -0.56),
           edge=(255, 238, 140), label='anal')
    pect(B, (0.45, -1.0, -0.35), 1.05, (245, 185, 40), out=0.9, droop=-0.5,
         outline=[(-0.2, 0), (0.2, 0), (0.35, 0.6), (0.25, 1.1), (0.0, 1.25), (-0.15, 0.85), (-0.25, 0.4)],
         edge=(255, 238, 140))
    # royal cape
    NU, NV = q(16, 8), q(22, 10)
    verts, faces = [], []
    for i in range(NU + 1):
        u = i / NU
        y = -0.75 + 2.05 * u
        w, h, zc = prof(min(y, 0.95))
        if y > 0.95:
            w, h = 0.45 + (y - 0.95) * 0.3, 0.6
        phmax = math.radians(68 + 40 * u)
        for j in range(NV + 1):
            v = -1 + 2 * j / NV
            ph = v * phmax
            fl = 0.07 + 0.32 * u ** 1.2 + 0.05 * math.sin(v * 9) * u
            x = (w / 2 + fl) * math.sin(ph)
            z = zc + (h / 2 + fl) * math.cos(ph) - 0.25 * u ** 2 * abs(v)
            yy = y + 0.1 * u * math.sin(v * 7) + 0.12 * u * abs(v)
            verts.append((x, yy, z + 0.02))
    for i in range(NU):
        for j in range(NV):
            a = i * (NV + 1) + j
            faces.append((a, a + 1, a + NV + 2, a + NV + 1))

    def cape(X):
        res = T.velvet(X, (200, 30, 40))
        # gold embroidered fleur dots on the outside
        d, rid = T.voronoi(X.P, 4.0, 71)
        dot = sstep(0.11, 0.07, d) * (rid > 0.4)
        inside = sstep(0.3, 0.6, -(X.N * np.c_[X.x, np.zeros(X.n), X.z - 0.3]).sum(1) / np.maximum(np.hypot(X.x, X.z - 0.3), 1e-3))
        res = T.over(res, (250, 200, 70), dot * (1 - inside))
        res = T.over(res, (150, 20, 35), inside * 0.6)
        return res
    B.add((verts, faces), cape, mods=[('SOLIDIFY', dict(thickness=0.06, offset=0.0))], label='cape')
    collar = [verts[j] for j in range(NV + 1)]
    hemL = [verts[i * (NV + 1)] for i in range(NU + 1)]
    hemR = [verts[i * (NV + 1) + NV] for i in range(NU + 1)]
    for line, rr in ((collar[::2], 0.13), (hemL[::2], 0.09), (hemR[::2], 0.09)):
        B.add(tube(line, rr, seg=12, res=2), 'ermine', label='trim')
    # crown
    cx, cy = 0.0, -1.0
    _, hh, zc = prof(cy)
    cz = zc + hh / 2 - 0.12
    N = q(40, 20)
    Rc, Ri = 0.42, 0.36
    cv, cf = [], []
    for k in range(N):
        a = 2 * math.pi * k / N
        frac = (a * 5 / (2 * math.pi)) % 1.0
        top = 0.24 + 0.36 * (1 - abs(2 * frac - 1)) ** 1.5
        for rr, zz in ((Rc, 0), (Rc, top), (Ri, top), (Ri, 0)):
            cv.append((rr * math.cos(a), rr * math.sin(a), zz))
    for k in range(N):
        a, b = k * 4, ((k + 1) % N) * 4
        for qq in range(4):
            cf.append((a + qq, b + qq, b + (qq + 1) % 4, a + (qq + 1) % 4))
    cm = M((cx, cy, cz), (-8, 10, 0))
    B.add((cv, cf), 'gold_metal', cm, mods=[('BEVEL', dict(width=0.015, segments=2, limit_method='ANGLE',
                                                          angle_limit=math.radians(50)))], label='crown')
    B.add(ellipsoid((0.36, 0.36, 0.3), 20, 10), lambda X: T.velvet(X, (150, 25, 35)), cm @ Matrix.Translation((0, 0, 0.1)),
          label='cushion')
    for k in range(5):
        a = 2 * math.pi * (k + 0.5) / 5
        B.add(ellipsoid(0.075, 14, 8), 'pearl', cm @ Matrix.Translation((Rc * 0.95 * math.cos(a), Rc * 0.95 * math.sin(a), 0.62)),
              label='crown_pearl')
    for k in range(5):
        a = 2 * math.pi * k / 5
        c = [(225, 30, 50), (70, 230, 240), (120, 220, 70), (225, 30, 50), (70, 230, 240)][k]
        p = Vector((Rc * math.cos(a), Rc * math.sin(a), 0.13))
        B.add(ellipsoid((0.075, 0.075, 0.045), 12, 6), (lambda c: (lambda X: T.gem(X, c)))(c),
              cm @ look(p, (math.cos(a), math.sin(a), 0)), label='crown_gem')
    w, h, zc = prof(-0.95)
    pearls = []
    for k in range(15):
        ph = math.radians(-80 + 160 * k / 14)
        dvec = Vector((math.sin(ph), -0.08 * math.cos(ph), -math.cos(ph))).normalized()
        loc, nrm = B.surf(body, Vector((0, -0.95, zc)) + dvec * 3, -dvec)
        pearls.append(loc + nrm * 0.045)
    for p in pearls:
        B.add(ellipsoid(0.068, 10, 6), 'pearl', M(p), label='pearl')
    low = pearls[7]
    B.add(torus(0.1, 0.035, 16, 6), 'gold_metal', look(low + Vector((0, -0.08, -0.08)), (0, -1, -0.3)), label='bail')
    B.add(ellipsoid((0.1, 0.13, 0.08), 8, 5), lambda X: T.gem(X, (225, 30, 50)), look(low + Vector((0, -0.1, -0.1)), (0, -1, -0.3)),
          smooth=False, label='ruby')
    for sx in (1, -1):
        cp = Vector(collar[0] if sx < 0 else collar[-1])
        rcyl(B, 0.1, 0.06, 'gold_metal', look(cp + Vector((sx * 0.06, -0.05, 0)), (sx, -0.4, 0)), seg=18, bevel=0.015,
             label='clasp')
        B.add(ellipsoid((0.05, 0.05, 0.03), 10, 5), lambda X: T.gem(X, (225, 30, 50)),
              look(cp + Vector((sx * 0.1, -0.07, 0)), (sx, -0.4, 0)), label='clasp_gem')
    loc, nrm = B.surf(body, (0, -3, 0.42), (0, 1, -0.3))
    B.add(torus(0.13, 0.04, 20, 8), 'gold_metal', look(loc, nrm), label='bezel')
    B.add(ellipsoid((0.12, 0.15, 0.1), 8, 5), lambda X: T.gem(X, (70, 230, 240)), look(loc + nrm * 0.03, nrm), smooth=False,
          label='forehead_gem')
    eye_on(B, body, (3, -1.38, 0.22), (-1, 0, 0), 0.33, out_dir=(1, -0.6, 0.25), lid=skin, lid_cover=38,
           iris=(40, 110, 200))
    for sx in (1, -1):
        loc, nrm = B.surf(body, (sx * 3, -1.38, 0.22), (-sx, 0, 0))
        for k in range(3):
            base = loc + Vector((sx * 0.03, -0.12 + k * 0.12, 0.26))
            B.add(tube([tuple(base), tuple(base + Vector((sx * 0.05, 0.03 + 0.02 * k, 0.09))),
                        tuple(base + Vector((sx * 0.08, 0.06 + 0.03 * k, 0.15)))], [0.028, 0.022, 0.012], seg=6, res=2),
                  (20, 16, 20), label='lash')
    pts = wrap_curve(B, body, [(-1.5, -0.25), (-1.68, -0.24)], -0.2, inset=0.01)
    lips(B, pts, 0.055, lip=(215, 40, 60))


FISH = [
    ('Fish_TostapaneTunarino', 'Legendary', toaster,
     'Bevelled chrome toaster tuna: toast slices pop out of glowing slots, browning dial + lever, brows and lids, crescent tail, cord + plug.'),
    ('Fish_RockettoSwordfino', 'Legendary', rocket,
     'Rocket swordfish: riveted panel hull, steel sword nose, ribbed sail fin, red rocket fins, portholes, nozzle with layered glow flame.'),
    ('Fish_DiscoballAngleroni', 'Mythic', angler,
     'Scaled dark anglerfish with angry brows, lipped toothy grin, photophores; lure is a mirror-tiled disco ball (flat-shaded tiles).'),
    ('Fish_FridgeonFlounderini', 'Mythic', fridge,
     'Flat mint enamel retro-fridge flounder: both lidded eyes on top, chrome handles, magnets and note, ribbed frill fins, icicles.'),
    ('Fish_TrumpettoSharkatino', 'Brainrot God', shark,
     'Shark whose back half becomes a brass trumpet (valves, slide, copper-lined bell as tail), glossy shades, gills, toothy grin.'),
    ('Fish_LurkerinoLarvissimo', 'Brainrot God', lurker,
     'Baby lake monster: bumpy dark teal body, huge glowing yellow slit eye with heavy lid, tiny teeth, suckered tentacles, glow spots.'),
    ('Fish_PescatriceSuprema', 'Secret', suprema,
     'Regal golden fish: jewelled crown with pearls, red velvet cape with ermine trim, forehead jewel, pearl necklace, veil tail, lashes.'),
]
