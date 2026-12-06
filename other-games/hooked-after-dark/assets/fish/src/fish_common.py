"""Common-tier fish (head -Y, up +Z)."""
from designs import *


# =========================================================== Toastini Troutini
def toast_face(X):
    """Bread face: soft crumb, toasted golden toward the crust, a few darker toast marks."""
    rgb, h = T.bread(X)
    d = np.sqrt((X.y / 1.35) ** 2 + ((X.z - 0.1) / 1.25) ** 2)
    t = sstep(0.62, 1.05, d) * 0.6 + 0.15 * sstep(0.1, 0.4, T.fbm(X.P, 2.5, 3, 4.0))
    toasted = T.C((196, 128, 58))[None]
    rgb = rgb * (1 - t[:, None]) + rgb * toasted / T.C('bread')[None] * t[:, None]
    return np.clip(rgb, 0, 1), h


def butter(X):
    rgb, h = T.solid(X, (255, 222, 105), 0.03, 3.0)
    top = sstep(0.3, 0.95, X.nz)
    return np.clip(rgb * (1 + 0.08 * top[:, None]), 0, 1), h


def toastini(B):
    T_ = 0.52
    toast_slice(B, Matrix.Identity(4), T_, 1.0, pores=0, crumb=toast_face)
    # butter pat + melt drips
    rbox(B, (0.95, 0.8, 0.26), butter, M((0.0, 0.15, 1.36), (0, 0, 8)), bevel=0.08, label='butter')
    B.add(tube([(0.28, 0.0, 1.33), (0.33, 0.05, 1.15), (0.31, 0.08, 0.92), (0.31, 0.07, 0.78)],
               [0.09, 0.08, 0.07, 0.085], seg=12), butter, label='drip')
    B.add(tube([(-0.28, 0.4, 1.33), (-0.32, 0.42, 1.18), (-0.31, 0.43, 1.05)], [0.08, 0.07, 0.08], seg=12), butter,
          label='drip')
    # trout tail fin with spots
    tail = [(0.0, -0.4), (0.6, -0.65), (1.25, -1.2), (1.1, -0.3), (1.05, 0.0), (1.1, 0.3), (1.25, 1.2), (0.6, 0.65),
            (0.0, 0.4)]
    yz_fin(B, tail, 0.22, 'salmon', (0, 1.15, 0.0), spots=('dark_red', 5.0, 0.3, 2), label='tail')
    yz_fin(B, [(0.0, 0.0), (0.2, -0.42), (0.62, -0.5), (0.5, -0.25), (0.55, 0.0)], 0.15, 'salmon', (0, 0.55, -0.9),
           label='ventral')
    for sx in (1, -1):
        eye(B, (sx * 0.12, -0.7, 0.38), (sx, -0.5, 0.15), 0.44, lid=toast_face, lid_cover=40, lid_roll=-6 * sx,
            iris='iris_brown')
    # mouth wraps around the front crust edge onto both faces
    pts = [(0.29, -0.55, -0.26), (0.315, -0.78, -0.4), (0.315, -1.06, -0.34), (0.2, -1.33, -0.2),
           (0.0, -1.38, -0.18), (-0.2, -1.33, -0.2), (-0.315, -1.06, -0.34), (-0.315, -0.78, -0.4),
           (-0.29, -0.55, -0.26)]
    lips(B, pts, 0.065, lip='salmon', inner='mouth')
    for sx in (1, -1):
        B.add(ellipsoid((0.14, 0.11, 0.025), 14, 6), (245, 150, 140), look((sx * 0.30, -0.4, -0.12), (sx, 0, 0)),
              label='blush')


# =========================================================== Sockeye Sockaroni
def sockeye(B):
    ctrl = [(-2.05, 0.1, 0.1, -0.16), (-1.95, 0.5, 0.45, -0.12), (-1.7, 0.92, 0.95, 0.0), (-1.3, 1.15, 1.35, 0.1),
            (-0.7, 1.25, 1.6, 0.18), (0.0, 1.2, 1.5, 0.12), (0.7, 0.95, 1.1, 0.05), (1.3, 0.5, 0.55, 0.0),
            (1.7, 0.3, 0.32, 0.0)]

    def skin(X):
        edge = -1.05 + 0.08 * np.sin(X.z * 9)
        head = sstep(edge + 0.035, edge - 0.035, X.y)
        red = T.skin(X, 'red', 'salmon', -0.42, soft=0.09, scale=0.085)
        grn = T.skin(X, 'green', 'lime', -0.28, soft=0.09, scale=0.085, spots=('forest', 9.0, 0.17, 2), y0=-1.22)
        return T.mix(red, grn, head)
    body = body_loft(B, ctrl, skin)
    sock_ctrl = [(-0.42, 1.5, 1.86, 0.17), (-0.3, 1.58, 1.92, 0.17), (-0.05, 1.5, 1.84, 0.15), (0.4, 1.38, 1.62, 0.12),
                 (0.9, 1.12, 1.26, 0.05), (1.35, 0.95, 1.04, -0.02), (1.75, 0.9, 0.96, -0.12), (2.1, 0.82, 0.86, -0.3),
                 (2.32, 0.55, 0.58, -0.45), (2.42, 0.12, 0.12, -0.5)]

    def sock(X):
        y = X.y
        res = T.fabric(X, 'white', 70.0, axis=2)
        def band(a, b):
            return sstep(a - 0.012, a + 0.012, y) * sstep(b + 0.012, b - 0.012, y)
        res = T.over(res, (205, 45, 45), band(-0.12, 0.06) + band(0.34, 0.48))
        res = T.over(res, 'navy', band(0.14, 0.27))
        res = T.over(res, (200, 198, 196), sstep(2.0, 2.1, y))  # grey toe
        inside = (X.ny < -0.6) & (y < -0.3)
        res = T.over(res, (165, 160, 160), inside.astype(float))
        return res

    def rib(y, a, i, j):
        return 1.0 + (0.03 * math.cos(a * 14) if y < 0.6 else 0.0)
    B.add(loft(sections_smooth(sock_ctrl, 4), 40, rfn=rib), sock, label='sock')
    B.add(torus(1.0, 0.11, 40, 10), lambda X: T.fabric(X, 'white', 90.0, axis=0), M((0, -0.4, 0.17), (90, 0, 0), (0.78, 0.94, 1.0)),
          label='cuff')
    sock_idx = len(B.parts) - 2
    loc, nrm = B.surf(sock_idx, (0, 4, -0.2), (0, -1, -0.15))
    yz_fin(B, FORK, 0.2, 'green', (0, loc.y - 0.15, loc.z + 0.05), rx=22, s=1.25, label='tail')
    B.add(torus(0.2, 0.07, 20, 8), lambda X: T.fabric(X, (200, 198, 196), 90.0), look(loc, (0, 1, 0.4)) @ M(scale=(0.7, 1.4, 1)),
          label='toe_hole')
    yz_fin(B, [(0.0, 0.0), (0.75, 0.0), (0.55, 0.4), (0.15, 0.5), (-0.05, 0.25)], 0.15, 'green', (0, -1.05, 0.8),
           label='dorsal')
    pect(B, (0.45, -1.15, -0.4), 0.8, 'green', out=0.9)
    gill(B, body, -1.22, -0.42, 0.38, 'dark_green', bow=0.07)
    eye_on(B, body, (3, -1.5, 0.28), (-1, 0, 0), 0.36, out_dir=(1, -0.6, 0.25), lid=skin, lid_cover=36,
           iris='iris_green')
    pts = wrap_curve(B, body, [(-1.62, -0.42), (-1.8, -0.32), (-1.93, -0.24)], -0.26, inset=0.01)
    lips(B, pts, 0.055, lip='salmon')
    for sx in (1, -1):
        B.add(fang(0.05, 0.14), 'bone', M((sx * 0.12, -1.96, -0.2), (180, 0, 0)), label='tooth')


# =========================================================== Bubblegum Guppino
def guppino(B):
    ctrl = [(-1.05, 0.12, 0.12, -0.06), (-0.95, 0.48, 0.48, -0.05), (-0.7, 0.78, 0.86, 0.0), (-0.3, 0.88, 0.98, 0.04),
            (0.15, 0.72, 0.8, 0.03), (0.5, 0.38, 0.42, 0.02), (0.7, 0.22, 0.26, 0.02)]
    skin = zsplit('hot_pink', 'pink', -0.12, 0.05, 10.0, scale=0.065, y0=-0.62)
    body = body_loft(B, ctrl, skin, n=24)
    bc = Vector((0, -2.05, 0.08))
    hd = Vector((0.45, -0.55, 0.7)).normalized()

    def gum(X):
        rgb, h = T.solid(X, (248, 132, 186), 0.035, 2.5)
        rel = X.P - np.array(bc)[None]
        n = rel / np.linalg.norm(rel, axis=1, keepdims=True)
        sp = n @ np.array(hd)
        hl = T.sstep(0.955, 0.975, sp) * 0.85
        sp2 = n @ np.array(Vector((0.7, -0.3, 0.45)).normalized())
        hl = np.maximum(hl, T.sstep(0.993, 0.997, sp2) * 0.85)
        rim = T.sstep(0.35, 0.05, np.abs(n @ np.array(Vector((1, -0.75, 0.42)).normalized())))
        rgb = rgb * (1 - 0.1 * rim[:, None])
        rgb = rgb * (1 - hl[:, None]) + np.array([0.99, 0.9, 0.95])[None] * hl[:, None]
        # faint chewed streaks
        rgb = rgb * (1 + 0.04 * np.sin(n[:, 2] * 20 + T.fbm(X.P, 2, 2) * 6)[:, None])
        return np.clip(rgb, 0, 1), 0.004 * T.fbm(X.P, 6, 2)
    B.add(ellipsoid(1.0, 48, 30), gum, M(bc, (90, 0, 0)), tw=0.8, label='bubble')
    B.add(tube([(0, -0.92, -0.06), (0, -1.12, -0.03)], [0.16, 0.13], seg=16), gum, label='gum_neck')
    B.add(torus(0.15, 0.08, 24, 10), (232, 70, 140), look((0, -1.0, -0.06), (0, -1, 0)), label='lips')

    def tailp(X):
        rgb, h = T.solid(X, 'purple', 0.05, 4.0)
        d, rid = T.voronoi(X.P, 5.5, 5)
        s = T.sstep(0.3, 0.24, d) * (rid > 0.25)
        cols = np.where((rid < 0.5)[:, None], T.C('lavender')[None], np.where((rid < 0.75)[:, None], T.C('hot_pink')[None], T.C('sky')[None]))
        rgb = rgb * (1 - s[:, None]) + cols * s[:, None]
        return rgb, h
    tail = [(0, -0.2), (0.45, -0.75), (1.0, -1.1), (1.45, -0.85), (1.55, -0.3), (1.6, 0.25), (1.45, 0.85),
            (1.0, 1.1), (0.45, 0.75), (0, 0.2)]
    yz_fin(B, tail, 0.15, tailp, (0, 0.6, 0.02), edge='lavender', label='tail')
    yz_fin(B, [(0, 0), (0.55, 0), (0.95, 0.4), (0.7, 0.55), (0.2, 0.35)], 0.11, 'purple', (0, -0.2, 0.4),
           edge='lavender', label='dorsal')
    pect(B, (0.3, -0.55, -0.22), 0.6, 'hot_pink', thick=0.09)
    yz_fin(B, [(0, 0), (0.4, 0), (0.55, -0.35), (0.2, -0.3)], 0.09, 'purple', (0, 0.05, -0.33), edge='lavender',
           label='anal')
    gill(B, body, -0.66, -0.25, 0.3, (200, 40, 115), bow=0.05, r=0.026)
    eye_on(B, body, (3, -0.58, 0.18), (-1, 0, 0), 0.31, out_dir=(1, -0.75, 0.2), lid=skin, lid_cover=44,
           iris='iris_blue')


# =========================================================== Pickle Perchio
def perchio(B):
    ctrl = [(-1.8, 0.15, 0.15, 0.28), (-1.7, 0.62, 0.64, 0.22), (-1.45, 0.98, 1.02, 0.13), (-0.95, 1.16, 1.24, 0.04),
            (-0.2, 1.22, 1.3, 0.0), (0.5, 1.16, 1.24, 0.02), (1.0, 1.0, 1.06, 0.09), (1.35, 0.7, 0.72, 0.17),
            (1.55, 0.25, 0.25, 0.23)]
    rnd = random.Random(11)
    noise = {}

    def bump(y, a, i, j):
        if (i, j) not in noise:
            noise[(i, j)] = rnd.uniform(-1, 1)
        return 1.0 + 0.025 * noise[(i, j)]

    def pickle(X):
        rgb, h = T.solid(X, 'pickle', 0.07, 3.5, hue=0.04)
        bars = sstep(0.3, 0.6, np.sin((X.y + 0.25) * 6.0)) * sstep(-0.3, 0.1, X.nz)
        rgb = rgb * (1 - bars[:, None]) + T.C((52, 104, 46))[None] * bars[:, None] * (1 + 0.1 * T.fbm(X.P, 6, 2))[:, None]
        belly = sstep(-0.3, -0.7, X.nz)
        rgb = rgb * (1 - belly[:, None]) + T.C((150, 158, 70))[None] * belly[:, None]
        d, rid = T.voronoi(X.P, 7.0, 8)
        wart = sstep(0.42, 0.1, d)
        rgb = rgb * (1 + 0.12 * wart[:, None])
        # glossy brine sheen + fine seed speckle
        d2, r2 = T.voronoi(X.P, 26.0, 3)
        sp = sstep(0.22, 0.1, d2) * (r2 > 0.8)
        rgb = rgb * (1 + 0.15 * sp[:, None])
        rgb = rgb * (1 - 0.1 * sstep(0.5, 1.0, X.nz))[:, None]
        return np.clip(rgb, 0, 1), 0.02 * wart + 0.004 * T.fbm(X.P, 20, 2)
    body = body_loft(B, ctrl, pickle, n=28, rfn=bump)
    for k in range(26):
        y = rnd.uniform(-1.3, 1.2)
        a = rnd.uniform(-1.2, 4.3)
        d = Vector((math.cos(a), 0, math.sin(a)))
        o = Vector((0, y, 0.05)) + d * 3
        if y < -0.9 and math.sin(a) > -0.2:
            continue
        stud(B, body, o, -d, ellipsoid((0.075, 0.075, 0.055), 10, 6), (165, 210, 85), sink=0.02, label='wart')
    spiky = [(0, 0), (1.05, 0), (0.98, 0.25), (0.88, 0.55), (0.76, 0.3), (0.62, 0.62), (0.5, 0.33), (0.36, 0.66),
             (0.24, 0.35), (0.1, 0.62), (-0.02, 0.3)]
    yz_fin(B, spiky, 0.13, 'orange', (0, -0.75, 0.48), smooth_pts=False, ribs=5, scallop=0.0, rib_col='dark_orange',
           label='spiny')
    yz_fin(B, [(0, 0), (0.65, 0), (0.55, 0.38), (0.12, 0.42)], 0.12, 'orange', (0, 0.45, 0.5), label='dorsal2')
    yz_fin(B, FORK, 0.18, 'orange', (0, 1.42, 0.2), s=1.05, label='tail')
    yz_fin(B, [(0, 0), (0.5, 0), (0.62, -0.38), (0.2, -0.32)], 0.11, 'orange', (0, 0.55, -0.45), label='anal')
    pect(B, (0.48, -0.85, -0.35), 0.75, 'orange')
    gill(B, body, -1.15, -0.4, 0.42, (60, 100, 40), bow=0.07)
    eye_on(B, body, (3, -1.22, 0.33), (-1, 0, 0), 0.38, out_dir=(1, -0.6, 0.25), lid=pickle, lid_cover=24,
           lid_roll=8, iris='iris_brown')
    pts = wrap_curve(B, body, [(-1.4, -0.25), (-1.6, -0.12)], -0.02, inset=0.01)
    lips(B, pts, 0.06, lip=(150, 175, 70), inner='mouth')


FISH = [
    ('Fish_ToastiniTroutini', 'Common', toastini,
     'Toast-slice trout: crust lip, toasted crumb faces, melting butter pat, spotted salmon trout tail, lidded eyes, lips.'),
    ('Fish_SockeyeSockaroni', 'Common', sockeye,
     'Green-headed red sockeye with scales and gills; back half in a knit striped tube sock, tail out of a toe hole.'),
    ('Fish_BubblegumGuppino', 'Common', guppino,
     'Hot-pink guppy with a polka-dot purple fan tail blowing a huge glossy bubblegum bubble (bubble is the front).'),
    ('Fish_PicklePerchio', 'Common', perchio,
     'Bumpy glossy pickle body with perch bars and warts, orange spiny dorsal with ribs, lidded eyes, lips.'),
]
