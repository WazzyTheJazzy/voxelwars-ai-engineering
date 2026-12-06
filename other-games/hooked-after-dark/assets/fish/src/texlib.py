"""Numpy texture painting for the HD fish (no bpy in here).

Every mesh part carries a *paint*: a palette key ('gold'), or a callable f(X) -> (rgb, height)
where X is a Ctx of per-texel arrays:
    X.P  (n,3) design-space rest position     X.N (n,3) object-space normal
    X.L  (n,3) position in the part's local frame (eye / fin plane / ...)
rgb is (n,3) sRGB 0..1, height (n,) in design units (fed into the tangent-space normal map).
"""
import json, math, os
import numpy as np

ASSETS = '/work/HookedAfterDark/assets'
_PAL = json.load(open(os.path.join(ASSETS, 'shared', 'palette.json')))['colors']
PAL = {k: np.array(v['rgb'], float) / 255.0 for k, v in _PAL.items()}
# softened / extra tones (keep the palette look, but no blown-out whites)
PAL.update({
    'white': np.array([236, 234, 226]) / 255.0,
    'snow': np.array([244, 243, 238]) / 255.0,
    'sclera': np.array([246, 245, 240]) / 255.0,
    'iris_brown': np.array([92, 58, 34]) / 255.0,
    'iris_blue': np.array([40, 90, 170]) / 255.0,
    'iris_green': np.array([50, 120, 60]) / 255.0,
    'lip': np.array([214, 92, 96]) / 255.0,
    'mouth': np.array([70, 18, 28]) / 255.0,
    'tongue': np.array([226, 98, 110]) / 255.0,
})


def C(c):
    if isinstance(c, str):
        return PAL[c]
    c = np.asarray(c, float)
    return c / 255.0 if c.max() > 1.0 else c


# ------------------------------------------------------------------ context
class Ctx:
    def __init__(self, P, N, L):
        self.P, self.N, self.L = P, N, L
        self.n = len(P)

    x = property(lambda s: s.P[:, 0])
    y = property(lambda s: s.P[:, 1])
    z = property(lambda s: s.P[:, 2])
    nx = property(lambda s: s.N[:, 0])
    ny = property(lambda s: s.N[:, 1])
    nz = property(lambda s: s.N[:, 2])


def sstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def full(X, c):
    return np.repeat(C(c)[None, :], X.n, 0)


def mix(a, b, t):
    """Blend two (rgb, h) results with weight t (n,) or scalar."""
    t = np.asarray(t, float)
    tt = t[:, None] if t.ndim else t
    return a[0] * (1 - tt) + b[0] * tt, a[1] * (1 - t) + b[1] * t


def tint(res, f):
    """Multiply rgb by f (scalar or (n,) or rgb)."""
    f = np.asarray(f, float)
    if f.ndim == 1 and f.shape[0] != 3:
        f = f[:, None]
    return res[0] * f, res[1]


def over(res, col, t):
    """Paint colour col over res with coverage t (height untouched)."""
    t = np.asarray(t, float)
    tt = t[:, None] if t.ndim else t
    c = col if isinstance(col, np.ndarray) and col.ndim == 2 else C(col)[None, :]
    return res[0] * (1 - tt) + c * tt, res[1]


def bump(res, h):
    return res[0], res[1] + h


# ------------------------------------------------------------------ noise
_rs = np.random.RandomState(1337)
_PERM = _rs.permutation(256)
_PERM = np.concatenate([_PERM, _PERM]).astype(np.int64)
_GRAD = np.array([[1, 1, 0], [-1, 1, 0], [1, -1, 0], [-1, -1, 0], [1, 0, 1], [-1, 0, 1], [1, 0, -1], [-1, 0, -1],
                  [0, 1, 1], [0, -1, 1], [0, 1, -1], [0, -1, -1]], float)


def perlin(P):
    P = np.asarray(P, float)
    Pi = np.floor(P).astype(np.int64)
    Pf = P - Pi
    Pi &= 255
    u = Pf * Pf * Pf * (Pf * (Pf * 6 - 15) + 10)

    def g(dx, dy, dz):
        h = _PERM[_PERM[_PERM[(Pi[:, 0] + dx) & 255] + ((Pi[:, 1] + dy) & 255)] + ((Pi[:, 2] + dz) & 255)] % 12
        G = _GRAD[h]
        return G[:, 0] * (Pf[:, 0] - dx) + G[:, 1] * (Pf[:, 1] - dy) + G[:, 2] * (Pf[:, 2] - dz)

    x0 = g(0, 0, 0) + u[:, 0] * (g(1, 0, 0) - g(0, 0, 0))
    x1 = g(0, 1, 0) + u[:, 0] * (g(1, 1, 0) - g(0, 1, 0))
    x2 = g(0, 0, 1) + u[:, 0] * (g(1, 0, 1) - g(0, 0, 1))
    x3 = g(0, 1, 1) + u[:, 0] * (g(1, 1, 1) - g(0, 1, 1))
    y0 = x0 + u[:, 1] * (x1 - x0)
    y1 = x2 + u[:, 1] * (x3 - x2)
    return y0 + u[:, 2] * (y1 - y0)


def fbm(P, freq=4.0, octaves=4, seed=0.0):
    P = np.asarray(P, float) * freq + seed * 17.31
    s, a, tot = 0.0, 1.0, 0.0
    for _ in range(octaves):
        s = s + a * perlin(P)
        tot += a
        P = P * 2.03 + 3.7
        a *= 0.5
    return s / tot  # roughly -0.5..0.5


def hash3(ix, iy, iz, k=0):
    h = (ix.astype(np.int64) * 73856093) ^ (iy.astype(np.int64) * 19349663) ^ (iz.astype(np.int64) * 83492791) ^ (k * 2654435761)
    h = (h & 0xffffffff).astype(np.uint64)
    h ^= h >> np.uint64(15)
    h = (h * np.uint64(0x2c1b3c6d)) & np.uint64(0xffffffff)
    h ^= h >> np.uint64(12)
    h = (h * np.uint64(0x297a2d39)) & np.uint64(0xffffffff)
    h ^= h >> np.uint64(15)
    return h.astype(np.float64) / 4294967296.0


def voronoi(P, freq=8.0, seed=0):
    """F1 distance (cell units) and per-cell random value."""
    P = np.asarray(P, float) * freq
    b = np.floor(P).astype(np.int64)
    best = np.full(len(P), 9.0)
    rid = np.zeros(len(P))
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                cx, cy, cz = b[:, 0] + dx, b[:, 1] + dy, b[:, 2] + dz
                jx = hash3(cx, cy, cz, seed * 3 + 1)
                jy = hash3(cx, cy, cz, seed * 3 + 2)
                jz = hash3(cx, cy, cz, seed * 3 + 3)
                d = np.sqrt((cx + jx - P[:, 0]) ** 2 + (cy + jy - P[:, 1]) ** 2 + (cz + jz - P[:, 2]) ** 2)
                m = d < best
                best = np.where(m, d, best)
                rid = np.where(m, hash3(cx, cy, cz, seed * 3 + 7), rid)
    return best, rid


def seg_dist(P, pts):
    """Min distance from points P (n,3) to a polyline pts (m,3)."""
    pts = np.asarray(pts, float)
    best = np.full(len(P), 1e9)
    for a, b in zip(pts[:-1], pts[1:]):
        ab = b - a
        t = np.clip(((P - a) @ ab) / max(ab @ ab, 1e-12), 0, 1)
        d = np.linalg.norm(P - (a + t[:, None] * ab), axis=1)
        best = np.minimum(best, d)
    return best


# ------------------------------------------------------------------ base materials
def solid(X, c, var=0.06, freq=5.0, seed=0.0, hue=0.03):
    base = full(X, c)
    n1 = fbm(X.P, freq, 3, seed)
    n2 = fbm(X.P, freq * 0.7, 2, seed + 5.0)
    f = 1.0 + var * 2.0 * n1
    rgb = base * f[:, None]
    rgb = rgb + hue * n2[:, None] * np.array([1.0, -0.4, -0.8])[None, :]
    return rgb, np.zeros(X.n)


def plastic(X, c, var=0.04):
    return solid(X, c, var, 3.0)


def matcap_metal(X, dark, mid, light, streak=0.06, sharp=0.12, seed=0.0, axis=1):
    """Stylised reflective metal painted into albedo: sky above, ground below, a bright horizon band."""
    nz = X.N[:, 2]
    d, m, l = C(dark), C(mid), C(light)
    t_up = sstep(-0.15, 0.6, nz)
    rgb = d[None] * (1 - t_up[:, None]) + l[None] * t_up[:, None]
    band = np.exp(-((nz - 0.05) / sharp) ** 2)
    rgb = rgb * (1 - 0.5 * band[:, None]) + m[None] * 0.5 * band[:, None]
    low = sstep(-0.05, -0.6, nz)
    rgb = rgb * (1 - 0.35 * low[:, None])
    # side rim light
    rim = sstep(0.55, 0.95, np.abs(X.N[:, 0]))
    rgb = rgb + 0.06 * rim[:, None]
    # brushed streaks along an axis
    Q = X.P.copy()
    Q[:, axis] *= 0.04
    s = fbm(Q, 28.0, 2, seed)
    rgb = rgb * (1 + streak * 2 * s[:, None])
    return np.clip(rgb, 0, 1), np.zeros(X.n)


def chrome(X):
    return matcap_metal(X, (88, 96, 112), (240, 244, 250), (222, 230, 240))


def steel(X):
    return matcap_metal(X, (95, 102, 112), (215, 220, 226), (178, 186, 196))


def brass(X):
    return matcap_metal(X, (120, 80, 25), (255, 236, 160), (225, 180, 85), streak=0.05)


def gold(X):
    return matcap_metal(X, (150, 95, 15), (255, 240, 150), (245, 190, 50), streak=0.04)


def copper(X):
    return matcap_metal(X, (110, 50, 25), (255, 200, 150), (215, 125, 70), streak=0.05)


def bread(X, c='bread', pores=True):
    rgb, h = solid(X, c, 0.07, 3.0)
    d, rid = voronoi(X.P, 16.0, 3)
    pore = sstep(0.26, 0.1, d) * (rid > 0.7)
    rgb = rgb * (1 - 0.25 * pore[:, None])
    d2, _ = voronoi(X.P, 40.0, 4)
    rgb = rgb * (1 - 0.08 * sstep(0.3, 0.05, d2)[:, None])
    h = -0.012 * pore + 0.004 * fbm(X.P, 30.0, 2)
    return rgb, h


def crust(X, c='crust'):
    rgb, h = solid(X, c, 0.1, 4.0, hue=0.05)
    burn = sstep(0.1, 0.45, fbm(X.P, 6.0, 3, 2.0))
    rgb = rgb * (1 - 0.14 * burn[:, None])
    d, rid = voronoi(X.P, 22.0, 9)
    rgb = rgb * (1 + 0.1 * sstep(0.25, 0.0, d)[:, None])
    return rgb, 0.006 * fbm(X.P, 18.0, 3)


def fabric(X, c, freq=60.0, axis=1):
    rgb, h = solid(X, c, 0.04, 4.0)
    k = np.sin(X.P[:, axis] * freq) * 0.5 + 0.5
    rgb = rgb * (0.94 + 0.06 * k[:, None])
    return rgb, 0.006 * k


def glow(X, c):
    base = full(X, c)
    n = fbm(X.P, 3.0, 2)
    return np.clip(base * (1.0 + 0.04 * n[:, None]), 0, 1), np.zeros(X.n)


def rubber(X, c):
    rgb, h = solid(X, c, 0.035, 8.0)
    return rgb, 0.002 * fbm(X.P, 40, 2)


def icing(X, c='pink'):
    rgb, h = solid(X, c, 0.04, 3.0, hue=0.02)
    sh = sstep(0.2, 0.9, X.N[:, 0] ** 2)  # slightly brighter facing the viewer
    return rgb * (1 + 0.05 * sh[:, None]), 0.003 * fbm(X.P, 8, 2)


def foam(X, c='milk_foam'):
    rgb, h = solid(X, c, 0.05, 4.0)
    d, rid = voronoi(X.P, 20.0, 5)
    b = sstep(0.35, 0.15, d) * (rid > 0.4)
    rgb = rgb * (1 - 0.1 * b[:, None])
    # cocoa dusting: soft brown cloud + fine speckle on the up-facing foam
    up = sstep(0.2, 0.8, X.N[:, 2])
    cloud = sstep(0.0, 0.3, fbm(X.P, 2.5, 3, 9.0)) * up * 0.55
    rgb = rgb * (1 - cloud[:, None]) + C((196, 150, 108))[None] * cloud[:, None]
    d3, r3 = voronoi(X.P, 55.0, 6)
    sp = sstep(0.25, 0.12, d3) * (r3 > 0.55) * up
    rgb = rgb * (1 - sp[:, None]) + C((120, 72, 42))[None] * sp[:, None]
    return rgb, -0.006 * b + 0.004 * fbm(X.P, 12, 2)


def coffee(X):
    rgb, h = solid(X, 'coffee', 0.08, 3.0)
    sw = np.sin(np.arctan2(X.P[:, 1], X.P[:, 0]) * 3 + np.hypot(X.P[:, 0], X.P[:, 1]) * 9)
    rgb = rgb * (1 + 0.12 * sw[:, None])
    return rgb, np.zeros(X.n)


def lettuce(X):
    rgb, h = solid(X, 'lettuce', 0.1, 6.0, hue=0.05)
    v = np.abs(np.sin(np.arctan2(X.P[:, 1] - 0.1, X.P[:, 0]) * 22))
    rgb = rgb * (1 + 0.12 * sstep(0.85, 1.0, v)[:, None])
    return rgb, 0.005 * fbm(X.P, 14, 3)


def wet(X, c, var=0.06):
    return solid(X, c, var, 6.0)


MATS = {
    'chrome': chrome, 'steel': steel, 'brass': brass, 'gold_metal': gold, 'copper': copper,
    'bread': bread, 'crust': crust, 'tan': lambda X: bread(X, 'tan'), 'milk_foam': foam, 'coffee': coffee,
    'lettuce': lettuce, 'pink_icing': icing,
    'black': lambda X: solid(X, (22, 20, 26), 0.05, 6),
    'charcoal': lambda X: solid(X, 'charcoal', 0.06, 6),
}
for _g in ('glow_yellow', 'glow_cyan', 'glow_orange', 'glow_red'):
    MATS[_g] = (lambda g: (lambda X: glow(X, g)))(_g)


def material(key, X):
    if key in MATS:
        return MATS[key](X)
    return solid(X, key)


def M_(key):
    """Paint callable from a key (use when a callable is required)."""
    return lambda X: material(key, X)


# ------------------------------------------------------------------ fish skin
def scales(X, size=0.13, zc=0.0, rad=0.6, axis_y=1):
    """Overlapping fish-scale pattern. Returns (rim 0..1, height)."""
    P = X.P
    u = P[:, 1] / size
    th = np.arctan2(P[:, 2] - zc, np.abs(P[:, 0]) + 1e-6)
    v = th * rad / (size * 0.8)
    j0 = np.floor(v).astype(np.int64)
    R = 0.78
    best_u = np.full(len(P), 1e9)
    best_t = np.ones(len(P))
    for dj in (-1, 0, 1):
        j = j0 + dj
        off = 0.5 * (j & 1)
        i0 = np.floor(u - off).astype(np.int64)
        for di in (-1, 0, 1, 2):
            cu = i0 + di + off
            cv = j.astype(float)
            # scale centre sits slightly forward so the round free edge faces the tail (+Y)
            du = u - cu
            dv = v - cv
            t = np.sqrt((du * 0.9) ** 2 + dv ** 2) / R
            inside = t < 1.0
            better = inside & (cu < best_u)
            best_u = np.where(better, cu, best_u)
            best_t = np.where(better, t, best_t)
    rim = sstep(0.62, 0.98, best_t)
    h = (1 - best_t ** 2) * 0.012 * size / 0.13
    return rim, h


def skin(X, top, belly, edge, soft=0.07, scale=0.09, scale_amt=0.16, zc=0.0, rad=0.6, spots=None,
         back=None, var=0.05, sheen=True, seed=0.0, y0=None):
    """Fish skin: belly->back gradient with a soft wavy edge, darker dorsal ridge, overlapping scales.
    edge: callable(X)->(n,) z of the colour split, or float."""
    e = edge(X) if callable(edge) else np.full(X.n, float(edge))
    t = sstep(e - soft, e + soft, X.z)
    a = solid(X, belly, var, 4.0, seed)
    b = solid(X, top, var, 4.0, seed + 1)
    res = mix(a, b, t)
    rgb = res[0]
    # darker spine / lighter belly gradient within each band
    up = X.N[:, 2]
    rgb = rgb * (1 - 0.13 * sstep(0.45, 1.0, up))[:, None]
    rgb = rgb * (1 + 0.07 * sstep(-0.3, -0.95, up))[:, None]
    if back is not None:  # third, darker dorsal tone along the spine
        bt = (t * sstep(0.55, 0.95, up))[:, None]
        rgb = rgb * (1 - bt) + C(back)[None] * bt
    h = np.zeros(X.n)
    if scale:
        rim, sh = scales(X, scale, zc, rad)
        fade = np.ones(X.n) if y0 is None else sstep(y0, y0 + 0.18, X.y)
        rgb = rgb * (1 - scale_amt * rim * fade)[:, None]
        rgb = rgb * (1 + 0.05 * (1 - rim) * fade)[:, None]
        h = h + sh * fade
    if sheen:
        # soft iridescent sheen band along the flank
        fl = np.exp(-((X.z - e - 0.12) / 0.18) ** 2) * sstep(0.2, 0.8, np.abs(X.N[:, 0]))
        rgb = rgb + 0.05 * fl[:, None]
    if spots is not None:
        col, freq, thr, sd = spots
        d, rid = voronoi(X.P * np.array([1, 1, 1.0]), freq, sd)
        s = sstep(thr, thr - 0.08, d) * (rid > 0.35)
        rgb = rgb * (1 - s[:, None]) + C(col)[None] * s[:, None]
    return np.clip(rgb, 0, 1), h


def shade(key, f):
    return lambda X: tint(material(key, X), f)


# ------------------------------------------------------------------ eyes
def eye_paint(r, sq, look_off=(0.0, 0.0), pupil=0.58, iris='iris_brown', sclera='sclera', slit=False,
              pupil_col=(14, 12, 18)):
    """Painted eye in the eye's local frame (local +Z out of the eye)."""
    def f(X):
        L = X.L
        u = L[:, 0] / (r * sq[0])
        v = L[:, 1] / (r * sq[1])
        front = L[:, 2] > 0
        rho = np.sqrt(u * u + v * v)
        sc = solid(X, sclera, 0.015, 3.0)[0]
        # glossy ball shading baked in: cool shadow toward the rim, warm top-left bloom
        sc = sc * (1 - 0.22 * sstep(0.55, 1.0, rho))[:, None] + np.array([-0.02, 0.0, 0.03])[None] * sstep(0.6, 1.0, rho)[:, None]
        sc = sc * (1 - 0.18 * (~front))[:, None]
        cu, cv = look_off[0], look_off[1]
        du, dv = u - cu, v - cv
        ri = pupil
        if slit:
            d_ir = np.sqrt(du ** 2 + dv ** 2) / ri
            d_pu = np.sqrt((du / 0.36) ** 2 + (dv / 0.97) ** 2) / ri
        else:
            d_ir = np.sqrt(du ** 2 + dv ** 2) / ri
            d_pu = d_ir / 0.6
        icol = C(iris)
        ang = np.arctan2(dv, du)
        streak = 0.5 + 0.5 * np.sin(ang * 23 + 3 * np.sin(ang * 7))
        irgb = icol[None] * (0.75 + 0.5 * sstep(0.2, 1.0, -dv / ri)[:, None])  # lighter at the bottom
        irgb = irgb * (0.88 + 0.24 * streak[:, None] * sstep(0.55, 0.9, d_ir)[:, None])
        irgb = irgb * (1 - 0.55 * sstep(0.78, 1.0, d_ir))[:, None]  # limbal ring
        inner = sstep(1.02, 0.97, d_ir) * front
        rgb = sc * (1 - inner[:, None]) + irgb * inner[:, None]
        pu = sstep(1.02, 0.95, d_pu) * front
        rgb = rgb * (1 - pu[:, None]) + C(pupil_col)[None] * pu[:, None]
        # baked highlights (glossy): big soft-edged one upper-right, small one lower-left, bounce arc
        hx, hy = cu + 0.38 * ri, cv + 0.42 * ri
        hd = np.sqrt(((u - hx) / (0.30 * ri)) ** 2 + ((v - hy) / (0.34 * ri)) ** 2)
        h1 = sstep(1.0, 0.82, hd) * front
        hd2 = np.sqrt(((u - (cu - 0.36 * ri)) / (0.13 * ri)) ** 2 + ((v - (cv - 0.4 * ri)) / (0.13 * ri)) ** 2)
        h2 = sstep(1.0, 0.75, hd2) * front
        arc = np.exp(-((d_ir - 0.82) / 0.07) ** 2) * sstep(-0.1, -0.7, (v - cv) / ri) * front * 0.35
        hl = np.clip(h1 + h2 + arc, 0, 1)
        rgb = rgb * (1 - hl[:, None]) + np.array([0.985, 0.985, 0.975])[None] * hl[:, None]
        return np.clip(rgb, 0, 1), np.zeros(X.n)
    return f


# ------------------------------------------------------------------ fins
def fin_paint(base, O, angles, a_tab, rin_tab, rout_tab, edge=None, rib_col=None, edge_mix=0.35, root_dark=0.18,
              spots=None):
    """Membrane fin painted in its local plane: ribs radiate from O at the given angles (radians).
    a_tab/rin_tab/rout_tab: membrane inner (root) and outer radius per ray angle (a_tab increasing)."""
    angles = np.asarray(angles, float)
    a_tab, rin_tab, rout_tab = (np.asarray(t, float) for t in (a_tab, rin_tab, rout_tab))
    a_ref = a_tab[len(a_tab) // 2]

    if isinstance(base, (tuple, list)):
        bcol = base
        base = lambda X: solid(X, bcol)
        edge = edge if edge is not None else tuple(np.clip(C(bcol) * 1.25 + 0.08, 0, 1))

    def f(X):
        res = material(base, X) if isinstance(base, str) else base(X)
        rgb = res[0]
        du = X.L[:, 0] - O[0]
        dv = X.L[:, 1] - O[1]
        a = np.arctan2(dv, du)
        a = a_ref + (((a - a_ref) + np.pi) % (2 * np.pi) - np.pi)
        rr = np.hypot(du, dv)
        rin = np.interp(a, a_tab, rin_tab)
        rout = np.interp(a, a_tab, rout_tab)
        s = np.clip((rr - rin) / np.maximum(rout - rin, 1e-4), 0, 1.2)
        ec = C(edge) if edge is not None else np.clip(C(base if isinstance(base, str) else 'white') * 1.25 + 0.08, 0, 1)
        t = sstep(0.45, 1.0, s) * edge_mix
        rgb = rgb * (1 - t[:, None]) + ec[None] * t[:, None]
        rgb = rgb * (1 - root_dark * sstep(0.35, 0.0, s))[:, None]
        # ribs: angular distance to nearest rib, measured in arc length
        da = np.min(np.abs(((a[:, None] - angles[None, :]) + np.pi) % (2 * np.pi) - np.pi), axis=1)
        arcd = da * np.maximum(rr, 0.05)
        w = 0.022 + 0.018 * (1 - s)
        rib = sstep(w, w * 0.35, arcd) * sstep(0.08, 0.2, s)
        rc = C(rib_col) if rib_col is not None else None
        if rc is None:
            rgb = rgb * (1 - 0.22 * rib)[:, None]
        else:
            rgb = rgb * (1 - rib[:, None]) + rc[None] * rib[:, None]
        # membrane streaks between ribs
        rgb = rgb * (1 + 0.04 * np.sin(rr * 40)[:, None] * (1 - rib)[:, None])
        if spots is not None:
            col, freq, thr, sd = spots
            d, rid = voronoi(X.P, freq, sd)
            sp = sstep(thr, thr - 0.07, d) * (rid > 0.3) * sstep(0.2, 0.35, s)
            rgb = rgb * (1 - sp[:, None]) + C(col)[None] * sp[:, None]
        return np.clip(rgb, 0, 1), res[1] + 0.006 * rib
    return f


# ------------------------------------------------------------------ image ops
def dilate(img, mask, iters=12):
    """Fill pixels outside mask from filled neighbours (iterative)."""
    img = img.copy()
    m = mask.copy()
    for _ in range(iters):
        if m.all():
            break
        acc = np.zeros_like(img)
        cnt = np.zeros(m.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            sm = np.roll(np.roll(m, dy, 0), dx, 1)
            si = np.roll(np.roll(img, dy, 0), dx, 1)
            acc += si * sm[..., None] if img.ndim == 3 else si * sm
            cnt += sm
        new = (~m) & (cnt > 0)
        if img.ndim == 3:
            img[new] = acc[new] / cnt[new][:, None]
        else:
            img[new] = acc[new] / cnt[new]
        m = m | new
    if not m.all():
        fillv = img[m].mean(0)
        img[~m] = fillv
    return img


# ------------------------------------------------------------------ food / object materials
def ceramic(X, c='white'):
    rgb, h = solid(X, c, 0.025, 2.0)
    rgb = rgb * (1 - 0.06 * sstep(0.2, -0.8, X.N[:, 2]))[:, None]
    d, rid = voronoi(X.P, 30.0, 12)
    rgb = rgb * (1 - 0.03 * (rid > 0.9) * sstep(0.2, 0.05, d))[:, None]
    return np.clip(rgb, 0, 1), np.zeros(X.n)


def cheese(X):
    rgb, h = solid(X, 'cheese', 0.06, 3.0, hue=0.04)
    b = sstep(0.18, 0.4, fbm(X.P, 3.5, 3, 7.0))
    rgb = rgb * (1 - b[:, None]) + C((235, 150, 45))[None] * b[:, None]
    d, rid = voronoi(X.P, 9.0, 21)
    bub = sstep(0.25, 0.1, d) * (rid > 0.75)
    rgb = rgb * (1 - 0.25 * bub[:, None]) + C((205, 120, 40))[None] * 0.25 * bub[:, None]
    return np.clip(rgb, 0, 1), 0.006 * fbm(X.P, 10, 2) - 0.006 * bub


def pepperoni(X):
    rgb, h = solid(X, (200, 48, 40), 0.08, 9.0, hue=0.03)
    d, rid = voronoi(X.P, 22.0, 13)
    fat = sstep(0.25, 0.12, d) * (rid > 0.55)
    rgb = rgb * (1 - fat[:, None]) + C((235, 120, 100))[None] * fat[:, None]
    rgb = rgb * (1 - 0.25 * sstep(0.0, -0.6, X.N[:, 2]))[:, None]
    return np.clip(rgb, 0, 1), 0.005 * fat


def dough(X, top='crust', side='bread', axis=0):
    """Fried dough: golden-brown faces, pale ring around the equator (axis = ring axis)."""
    a = np.abs(X.N[:, axis])
    t = sstep(0.25, 0.75, a)
    res = mix(bread(X, side), crust(X, top), t)
    return res


def bun(X, cut_up=False):
    """Glossy brioche bun: deep golden top, pale cut face."""
    nz = X.N[:, 2]
    cut = sstep(-0.7, -0.92, nz) if not cut_up else sstep(0.7, 0.92, nz)
    a = solid(X, (184, 108, 44), 0.07, 3.0, hue=0.03)
    side = sstep(0.55, 0.05, np.abs(nz))
    a = (a[0] * (1 - 0.45 * side[:, None]) + C((236, 176, 96))[None] * 0.45 * side[:, None], a[1])
    a = (a[0] * (1 + 0.14 * sstep(0.3, 0.95, nz))[:, None], a[1])
    b = bread(X, (240, 205, 145))
    return mix(a, b, cut)


def tomato_slice(X, center=(0, 0)):
    rgb, h = solid(X, 'tomato', 0.05, 5.0)
    rr = np.hypot(X.P[:, 0] - center[0], X.P[:, 1] - center[1])
    ang = np.arctan2(X.P[:, 1] - center[1], X.P[:, 0] - center[0])
    return np.clip(rgb, 0, 1), h


def enamel(X, c='mint'):
    rgb, h = solid(X, c, 0.025, 2.0)
    rgb = rgb * (1 + 0.06 * sstep(-0.2, 0.9, X.N[:, 2]))[:, None]
    rgb = rgb * (1 - 0.07 * sstep(0.1, -0.9, X.N[:, 2]))[:, None]
    return np.clip(rgb, 0, 1), np.zeros(X.n)


def velvet(X, c='red'):
    rgb, h = solid(X, c, 0.05, 6.0)
    g = 1 - np.abs(X.N[:, 0]) * 0.0
    sheen = sstep(0.3, 0.0, np.abs(X.N @ np.array([0.6, -0.5, 0.6])))  # grazing sheen
    rgb = rgb * (1 + 0.25 * sheen[:, None])
    fold = fbm(X.P * np.array([3.0, 1.0, 1.0]), 3.0, 2, 3.0)
    rgb = rgb * (1 + 0.18 * fold[:, None])
    return np.clip(rgb, 0, 1), 0.004 * fbm(X.P, 30, 2)


def ermine(X):
    rgb, h = solid(X, (240, 238, 230), 0.04, 6.0)
    d, rid = voronoi(X.P, 7.0, 31)
    spot = sstep(0.2, 0.12, np.abs(d - 0.0)) * (rid > 0.5)
    rgb = rgb * (1 - spot[:, None]) + C((20, 18, 22))[None] * spot[:, None]
    return np.clip(rgb, 0, 1), 0.006 * fbm(X.P, 40, 2)


def pearl(X):
    rgb, h = solid(X, (238, 232, 222), 0.02, 3.0)
    ir = 0.04 * np.sin(X.N[:, 0] * 5 + X.N[:, 2] * 4)
    rgb = rgb + np.stack([ir, -ir * 0.3, -ir], 1)
    rgb = rgb * (1 - 0.12 * sstep(0.3, -0.8, X.N[:, 2]))[:, None]
    return np.clip(rgb, 0, 1), np.zeros(X.n)


def gem(X, c, facets=7.0):
    """Faceted jewel look: bright and dark facets from a quantised normal."""
    base = C(c)
    Nq = np.round(X.N * 2.0) / 2.0
    hsh = hash3(np.round(Nq[:, 0] * 2), np.round(Nq[:, 1] * 2), np.round(Nq[:, 2] * 2), 5)
    f = 0.7 + 0.6 * hsh
    rgb = base[None] * f[:, None]
    top = sstep(0.6, 0.95, X.N[:, 2])
    rgb = rgb * (1 - 0.5 * top[:, None]) + np.clip(base * 1.6 + 0.25, 0, 1)[None] * 0.5 * top[:, None]
    return np.clip(rgb, 0, 1), np.zeros(X.n)


def leather(X, c):
    rgb, h = solid(X, c, 0.05, 6.0)
    d, rid = voronoi(X.P, 45.0, 17)
    rgb = rgb * (1 - 0.06 * sstep(0.1, 0.4, d))[:, None]
    return np.clip(rgb, 0, 1), 0.003 * d


def glass_lens(X, c=(16, 16, 24)):
    """Glossy dark lens: gradient sky reflection on the upper half."""
    rgb = full(X, c)
    up = sstep(-0.1, 0.8, X.N[:, 2])
    rgb = rgb + np.array([0.22, 0.25, 0.32])[None] * up[:, None] * 0.6
    streak = sstep(0.06, 0.0, np.abs(X.N[:, 1] * 0.7 + X.N[:, 2] * 0.7 - 0.55))
    rgb = rgb + 0.35 * streak[:, None]
    return np.clip(rgb, 0, 1), np.zeros(X.n)


def stitches(X, res, dist, period=0.06, width=0.008, col=(250, 250, 245)):
    """Dashed stitch line where `dist` (n,) is the distance to a seam (design units)."""
    dash = (np.sin(X.P[:, 1] / period * np.pi * 2 + X.P[:, 2] * 40) > -0.2)
    m = sstep(width * 1.6, width, np.abs(dist - 0.035)) * dash
    return over(res, col, m)


MATS.update({
    'ceramic': ceramic, 'cheese': cheese, 'pepperoni': pepperoni, 'enamel_mint': lambda X: enamel(X, 'mint'),
    'velvet': velvet, 'ermine': ermine, 'pearl': pearl, 'bone': lambda X: solid(X, (232, 224, 200), 0.04, 6),
    'ice': lambda X: solid(X, (205, 238, 252), 0.04, 6),
})
