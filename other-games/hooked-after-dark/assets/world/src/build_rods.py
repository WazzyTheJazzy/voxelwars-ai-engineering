"""Rods (HD).  Blender: rod along Y, TIP at -Y (Roblox front -Z), reel hangs below (-Z).

rod-space: t = distance along the rod, butt at -L/2, tip at +L/2;  blender y = -t.
Layout (kept from the original contract so the game's hand offset still fits):
  butt cap  -h .. -h+0.2 | rear grip .. -h+1.35 | reel seat .. -h+1.95 | fore grip .. -h+2.5 | blank -> tip
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *


def ylathe(profile, seg=32, color='white', colors=None, x=0.0, z=0.0, y=0.0, bevel=None):
    """profile [(r, t)] revolved around an axis parallel to the rod (through x, z)."""
    o = lathe([(r, t) for r, t in profile], seg=seg, color=color, colors=colors, bevel=bevel)
    return xf(o, loc=(x, y, z), rot=(90, 0, 0))


def xlathe(profile, seg=32, color='white', colors=None, loc=(0, 0, 0), bevel=None):
    """profile [(r, s)] revolved around the X axis (s = +X offset)."""
    o = lathe(profile, seg=seg, color=color, colors=colors, bevel=bevel)
    return xf(o, loc=loc, rot=(0, 90, 0))


def band(t0, t1, r, color, seg=24, lip=0.006):
    """Open-ended raised band around the blank (ends hidden inside the blank)."""
    e = min(lip, (t1 - t0) * 0.3)
    prof = [(r - 2 * e, t0), (r - e * 0.3, t0 + e * 0.3), (r, t0 + e), (r, t1 - e), (r - e * 0.3, t1 - e * 0.3),
            (r - 2 * e, t1)]
    return ylathe(prof, seg=seg, color=color, bevel=0)


def wrapband(t0, t1, rb, wrap, trim, seg=14, d=0.007, tw=0.008):
    """Thread wrap with raised metallic trim rings at both ends (one open lathe, per-band colours)."""
    prof = [(rb - 0.002, t0), (rb + d + 0.003, t0 + 0.001), (rb + d + 0.003, t0 + tw), (rb + d, t0 + tw + 0.001),
            (rb + d, t1 - tw - 0.001), (rb + d + 0.003, t1 - tw), (rb + d + 0.003, t1 - 0.001), (rb - 0.002, t1)]
    cols = [trim, trim, trim, wrap + ':thread', trim, trim, trim]
    return ylathe(prof, seg=seg, colors=cols, bevel=0)


def ring_t(t, r, thick, color, seg=32, sides=8):
    """Small torus ring around the blank at rod position t."""
    return torus(r, thick, loc=(0, -t, 0), rot=(90, 0, 0), color=color, seg=seg, sides=sides)


def fluted(t0, t1, r, color, flutes=18, depth=0.008, seg=None, x=0.0, z=0.0):
    """Knurled / fluted nut around an axis parallel to the rod."""
    seg = flutes * 2
    bm = bmesh.new()
    rings = []
    e = min(0.008, (t1 - t0) * 0.25)
    for (tt, rs) in ((t0, r - e), (t0 + e, 1.0), (t1 - e, 1.0), (t1, r - e)):
        ring = []
        for k in range(seg):
            a = 2 * math.pi * k / seg
            rr = (r - (depth if k % 2 else 0)) if rs == 1.0 else rs
            ring.append(bm.verts.new((x + rr * math.cos(a), -tt, z + rr * math.sin(a))))
        rings.append(ring)
    for i in range(3):
        for k in range(seg):
            k1 = (k + 1) % seg
            bm.faces.new((rings[i][k], rings[i + 1][k], rings[i + 1][k1], rings[i][k1]))
    bm.faces.new(rings[0]); bm.faces.new(list(reversed(rings[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return from_bm(bm, color, axis=1)


def helix(t0, t1, r, pitch, wr, color, sides=6, phase=0.0, steps_per_turn=20, x=0.0, z=0.0, rfun=None):
    turns = (t1 - t0) / pitch
    n = max(4, int(turns * steps_per_turn))
    pts = []
    for i in range(n + 1):
        f = i / n
        t = t0 + (t1 - t0) * f
        a = phase + 2 * math.pi * turns * f
        rr = rfun(t) if rfun else r
        pts.append((x + math.cos(a) * rr, -t, z + math.sin(a) * rr))
    return tube(pts, wr, color=color, sides=sides)


# ===================================================================== guides
def guide(t, rb, R, frame, insert, wrap, trim, legs=2):
    """Ring guide hanging under the blank, whipped on with thread (two feet, or one near the tip)."""
    out = []
    zc = -(rb + R * 1.2 + 0.025)
    fr = max(0.006, R * 0.14)
    sg = 18 if R > 0.07 else 14
    out.append(torus(R, fr, loc=(0, -t, zc), rot=(90, 0, 0), color=frame, seg=sg, sides=6))
    out.append(torus(R - fr * 1.25, fr * 0.8, loc=(0, -t, zc), rot=(90, 0, 0), color=insert, seg=sg, sides=5))
    dL = 0.05 + R * 0.8
    for s in ((-1, 1) if legs == 2 else (1,)):
        top = Vector((0, -(t + s * dL), -rb * 0.92))
        mid = Vector((0, -(t + s * dL * 0.4), (zc + R) * 0.5 - rb * 0.4))
        bot = Vector((0, -(t + s * fr * 0.2), zc + R * 0.7))
        for sx in ((-1, 1) if legs == 2 else (-1, 1)):
            pts = [top + Vector((sx * 0.006, 0, 0)), mid + Vector((sx * R * 0.3, 0, 0)),
                   bot + Vector((sx * R * 0.55, 0, 0))]
            out.append(tube(smooth_path(pts, 2), fr * 0.7, color=frame, sides=5))
        out.append(box(0.02, 0.06, 0.007, loc=(0, -(t + s * (dL + 0.02)), -rb - 0.001), color=frame, bevel=0))
        a, b = t + s * (dL - 0.015), t + s * (dL + 0.065)
        out.append(wrapband(min(a, b), max(a, b), rb, wrap, trim))
    return out


def tiptop(t, r, frame, insert):
    out = [ylathe([(0, t - 0.08), (r + 0.006, t - 0.08), (r + 0.008, t - 0.06), (r * 0.8 + 0.006, t + 0.0),
                   (0, t + 0.0)], color=frame, seg=20)]
    out.append(torus(0.034, 0.008, loc=(0, -(t + 0.03), -0.012), rot=(0, 90, 0), color=frame, seg=16, sides=6))
    out.append(torus(0.026, 0.005, loc=(0, -(t + 0.03), -0.012), rot=(0, 90, 0), color=insert, seg=16, sides=5))
    return out


def hook_keeper(t, rb, color):
    out = [box(0.016, 0.06, 0.008, loc=(0, -t, rb + 0.003), color=color, bevel=0.002)]
    out.append(torus(0.022, 0.004, loc=(0, -(t + 0.045), rb + 0.012), rot=(0, 90, 0), color=color, seg=16,
                     sides=6))
    return out


# ===================================================================== reels
def reel_foot(yr, top, foot, stem_to, w=0.05):
    out = [box(w, 0.3, 0.022, loc=(0, yr, top - 0.011), color=foot, bevel=0.006)]
    p0 = Vector((0, yr, top - 0.02))
    p1 = Vector((0, yr + 0.01, (top + stem_to.z) / 2))
    out.append(tube(smooth_path([p0, p1, stem_to], 3), 0.022, color=foot, sides=10, flat=(0.65, 1.0)))
    return out


def spin_reel(yr, top, R=0.14, body='charcoal', spool='red', line='white', rotor='charcoal', bail='chrome',
              arm='chrome', knob='red', foot='charcoal', accent='red', cs=1):
    """Spinning reel under the rod: spool axis along the rod, spool toward the tip (-Y)."""
    out = []
    k = R / 0.14
    zc = top - 0.235 * k
    yb = yr + 0.05 * k                       # gearbox centre (behind the spool)
    # reel foot + blade-shaped leg sweeping down into the gearbox
    out.append(box(0.05, 0.3, 0.022, loc=(0, yr, top - 0.011), color=foot, bevel=0.006))
    zt, zb = top - 0.018, zc + 0.06 * k
    fr, bk = [], []
    for i in range(9):
        f = i / 8
        z = zt + (zb - zt) * f
        w = 0.1 * (1 - f) ** 1.6 + 0.045 * k
        cy = yr + 0.035 * k * f + 0.025 * math.sin(f * math.pi) * k
        fr.append((cy - w, z))
        bk.append((cy + w * 0.8, z))
    lg = prism(fr + list(reversed(bk)), 0.034 * k, color=foot, bevel=0.01)
    xf(lg, rot=(0, 0, 90))          # profile drawn in XZ -> lies in YZ (x becomes y)
    out.append(lg)
    out.append(sphere((0.09 * k, 0.12 * k, 0.1 * k), loc=(0, yb, zc + 0.008 * k), color=body, seg=30, rings=18))
    # side cover discs
    for sx in (-1, 1):
        d = xlathe([(0, 0), (0.066 * k, 0), (0.072 * k, 0.006 * k), (0.066 * k, 0.012 * k), (0, 0.012 * k)],
                   seg=24, color=accent if sx == cs else body)
        if sx < 0:
            xf(d, rot=(0, 0, 180))
        xf(d, loc=(sx * 0.074 * k, yb, zc))
        out.append(d)
    # rear cap
    ty = -yb
    out.append(ylathe([(0, ty - 0.13 * k), (0.035 * k, ty - 0.13 * k), (0.058 * k, ty - 0.105 * k),
                       (0.06 * k, ty - 0.085 * k), (0, ty - 0.085 * k)], z=zc, color=accent, seg=28))
    # rotor cup (front of the gearbox)
    r0 = ty + 0.08 * k
    out.append(ylathe([(0, r0), (0.06 * k, r0), (0.088 * k, r0 + 0.03 * k), (0.092 * k, r0 + 0.07 * k),
                       (0.07 * k, r0 + 0.075 * k), (0, r0 + 0.075 * k)], z=zc, color=rotor, seg=32))
    # spool: skirt, line, front lip
    s0 = r0 + 0.075 * k
    sp = [(R * 0.7, s0 - 0.01 * k), (R * 0.96, s0), (R, s0 + 0.012 * k), (R, s0 + 0.03 * k), (R * 0.84, s0 + 0.036 * k),
          (R * 0.84, s0 + 0.12 * k), (R * 0.95, s0 + 0.126 * k), (R * 0.95, s0 + 0.142 * k), (R * 0.5, s0 + 0.148 * k),
          (0, s0 + 0.148 * k)]
    out.append(ylathe(sp, z=zc, color=spool, seg=36))
    out.append(ylathe([(R * 0.8, s0 + 0.034 * k), (R * 0.9, s0 + 0.038 * k), (R * 0.92, s0 + 0.048 * k),
                       (R * 0.92, s0 + 0.112 * k), (R * 0.9, s0 + 0.122 * k), (R * 0.8, s0 + 0.124 * k)],
                      z=zc, color=line + ':thread', seg=36, bevel=0))
    # drag knob
    out.append(fluted(s0 + 0.146 * k, s0 + 0.19 * k, 0.05 * k, accent if accent != spool else body, flutes=14,
                      depth=0.006 * k, z=zc))
    out.append(ylathe([(0, s0 + 0.188 * k), (0.032 * k, s0 + 0.188 * k), (0.024 * k, s0 + 0.205 * k),
                       (0, s0 + 0.208 * k)], z=zc, color=arm, seg=24))
    # rotor arms + roller + bail wire (lower half-loop around the spool front)
    ya, yl = r0 + 0.05 * k, s0 + 0.03 * k
    for sx in (-1, 1):
        pts = [Vector((sx * 0.08 * k, -ya, zc)), Vector((sx * 0.11 * k, -(ya + yl) / 2, zc)),
               Vector((sx * (R + 0.018 * k), -yl, zc))]
        out.append(tube(smooth_path(pts, 3), 0.016 * k, color=rotor, sides=8, flat=(1.0, 1.7)))
        out.append(cyl(0.02 * k, 0.03 * k, loc=(sx * (R + 0.018 * k), -yl, zc), rot=(0, 90, 0), color=arm, seg=16))
    bail_pts = []
    for i in range(29):
        a = math.pi * i / 28
        bail_pts.append((math.cos(a) * (R + 0.022 * k), -(yl + 0.05 * k * math.sin(a)),
                         zc - math.sin(a) * (R + 0.022 * k)))
    out.append(tube(bail_pts, 0.009 * k, color=bail, sides=8))
    # handle: shaft, folding arm, knob (on the cs side)
    hx = cs * 0.08 * k
    sh = xlathe([(0, 0), (0.026 * k, 0), (0.026 * k, 0.03 * k), (0.018 * k, 0.042 * k), (0, 0.042 * k)],
                color=arm, seg=24)
    if cs < 0:
        xf(sh, rot=(0, 0, 180))
    xf(sh, loc=(hx, yb, zc))
    out.append(sh)
    ax = hx + cs * 0.046 * k
    arm_end = Vector((ax + cs * 0.07 * k, yb + 0.05 * k, zc - 0.13 * k))
    out.append(tube(smooth_path([Vector((ax, yb, zc)), Vector((ax + cs * 0.01 * k, yb + 0.025 * k, zc - 0.065 * k)),
                                 arm_end], 3), 0.015 * k, color=arm, sides=8, flat=(0.6, 1.5)))
    kp = [(0, 0), (0.012 * k, 0), (0.026 * k, 0.012 * k), (0.032 * k, 0.045 * k), (0.027 * k, 0.08 * k),
          (0, 0.086 * k)]
    kn = xlathe(kp, color=knob, seg=24)
    if cs < 0:
        xf(kn, rot=(0, 0, 180))
    xf(kn, loc=(arm_end.x + cs * 0.008 * k, arm_end.y, arm_end.z))
    out.append(kn)
    return out, zc


def pin_reel(yr, top, R=0.178, W=0.36, side='brass', spool='wood_dark', line='cream', pillar='brass',
             knob='wood_dark', foot='brass', hub='brass', spoke=None, cs=1, extra=None):
    """Centre-pin / fly reel: spool axis across the rod (X), handles on the outer (+X) plate."""
    out = []
    zc = top - 0.035 - R
    out += reel_foot(yr, top, foot, Vector((0, yr, zc + R * 0.85)), w=0.055)
    # back plate (solid) and outer plate (spoked ring)
    pt = 0.028
    xb = -W / 2
    out.append(xlathe([(0, 0), (R * 0.97, 0), (R, 0.006), (R, pt - 0.006), (R * 0.97, pt), (0, pt)], seg=40,
                      color=side, loc=(xb, yr, zc)))
    xo = W / 2 - pt
    ring = wall(circle(R, 56), circle(R * 0.8, 56), 0, pt, color=side)
    xf(ring, rot=(0, 90, 0), loc=(xo, yr, zc))
    out.append(ring)
    sp = spoke or side
    for k in range(5):
        b = box(pt * 0.9, R * 0.74, 0.026, color=sp, bevel=0.006)
        xf(b, loc=(0, R * 0.45, 0))
        xf(b, rot=(360 * k / 5 + 17, 0, 0))
        xf(b, loc=(xo + pt * 0.5, yr, zc))
        out.append(b)
    # hub dome
    out.append(xlathe([(0, pt + 0.03), (0.035, pt + 0.025), (0.05, pt + 0.012), (0.055, 0), (0, 0)], seg=32,
                      color=hub, loc=(xo, yr, zc)))
    # spool core with line
    out.append(xlathe([(0, -W / 2 + pt), (R * 0.74, -W / 2 + pt), (R * 0.76, -W / 2 + pt + 0.012),
                       (R * 0.76, W / 2 - pt - 0.012), (R * 0.74, W / 2 - pt), (0, W / 2 - pt)], seg=40,
                      color=line + ':thread', loc=(0, yr, zc), bevel=0))
    out.append(xlathe([(0, -W / 2 + pt), (R * 0.88, -W / 2 + pt), (R * 0.88, -W / 2 + pt + 0.012),
                       (0, -W / 2 + pt + 0.012)], seg=40, color=spool, loc=(0, yr, zc)))
    out.append(xlathe([(0, W / 2 - pt - 0.012), (R * 0.88, W / 2 - pt - 0.012), (R * 0.88, W / 2 - pt),
                       (0, W / 2 - pt)], seg=40, color=spool, loc=(0, yr, zc)))
    # pillars between the plates
    for a in (25, 155, 230, 310):
        aa = D(a)
        out.append(cyl(0.012, W - pt, loc=(0, yr + math.cos(aa) * R * 0.93, zc + math.sin(aa) * R * 0.93),
                       rot=(0, 90, 0), color=pillar, seg=12))
    # two handle knobs on the outer plate rim
    for a in (200,):
        aa = D(a)
        hy, hz = yr + math.cos(aa) * R * 0.62, zc + math.sin(aa) * R * 0.62
        out.append(xlathe([(0, 0), (0.022, 0), (0.03, 0.014), (0.033, 0.065), (0.027, 0.098), (0, 0.105)], seg=24,
                          color=knob, loc=(W / 2 + 0.003, hy, hz)))
        out.append(xlathe([(0, 0), (0.014, 0), (0.014, 0.012), (0, 0.012)], seg=16, color=hub,
                          loc=(W / 2 - 0.006, hy, hz)))
    # check button on the back plate
    out.append(xlathe([(0, 0), (0.025, 0), (0.025, 0.012), (0.018, 0.02), (0, 0.02)], seg=20, color=hub,
                      loc=(xb - 0.018, yr + R * 0.45, zc + R * 0.45)))
    if extra:
        out += extra(yr, zc, R, W)
    return out, zc


# ===================================================================== rod builder
def std_rod(name, L=7.0, grip='tan:cork', grip2=None, butt='wood_dark', seat='brass', hood='brass', nut='brass',
            blank='wood_light', blank_tip=None, wrap='wood_dark', trim='brass', frame='brass',
            insert='charcoal', r0=0.1, r1=0.045, grip_r=0.165, reel='pin', reel_kw=None, extra=None,
            ferrules=(), ferrule_col=None, grip_style='cork', deco=None, tip_col=None, n_guides=6):
    h = L / 2
    parts = []
    grip2 = grip2 or grip
    gr = grip_r
    # ---- butt cap
    parts.append(ylathe([(0, -h), (gr * 0.75, -h), (gr * 0.98, -h + 0.025), (gr * 1.06, -h + 0.07),
                         (gr * 1.06, -h + 0.16), (gr * 1.0, -h + 0.2), (0, -h + 0.2)], color=butt, seg=32))
    parts.append(band(-h + 0.17, -h + 0.21, gr * 1.0 + 0.012, trim, seg=32))
    # ---- rear grip: gentle swell
    g0, g1 = -h + 0.2, -h + 1.33
    prof = [(0, g0)]
    for i in range(13):
        f = i / 12
        r = gr * (0.93 + 0.12 * math.sin(math.pi * min(1, f * 1.15)) - 0.08 * f)
        prof.append((r, g0 + (g1 - g0) * f))
    prof.append((0, g1))
    parts.append(ylathe(prof, color=grip, seg=32, bevel=0))
    # winding check where grip meets the seat
    parts.append(band(g1 - 0.02, g1 + 0.025, gr * 0.86, trim, seg=32))
    # ---- reel seat: tube + fixed hood (rear) + sliding hood with knurled lock nuts (front)
    seat0, seat1 = -h + 1.33, -h + 1.95
    parts.append(ylathe([(0, seat0), (0.098, seat0), (0.098, seat1), (0, seat1)], color=seat, seg=32))
    parts.append(ylathe([(0, seat0 + 0.0), (0.122, seat0), (0.125, seat0 + 0.03), (0.118, seat0 + 0.12),
                         (0.104, seat0 + 0.135), (0, seat0 + 0.135)], color=hood, seg=32))
    parts.append(ylathe([(0, seat1 - 0.2), (0.104, seat1 - 0.2), (0.118, seat1 - 0.185), (0.122, seat1 - 0.12),
                         (0.122, seat1 - 0.1), (0, seat1 - 0.1)], color=hood, seg=32))
    parts.append(fluted(seat1 - 0.1, seat1 - 0.04, 0.128, nut, flutes=20, depth=0.008))
    parts.append(fluted(seat1 - 0.035, seat1 + 0.005, 0.124, nut, flutes=20, depth=0.007))
    # thread rings visible between hoods
    for k in range(2):
        tt = seat1 - 0.22 - k * 0.02
        parts.append(torus(0.099, 0.004, loc=(0, -tt, 0), rot=(90, 0, 0), color=seat, seg=24, sides=4))
    # ---- fore grip
    f0, f1 = seat1 + 0.005, seat1 + 0.55
    fprof = [(0, f0)]
    for i in range(9):
        f = i / 8
        r = 0.122 + 0.02 * math.sin(math.pi * min(1, f * 1.4)) - 0.035 * f
        fprof.append((r, f0 + (f1 - f0) * f))
    fprof.append((0, f1))
    parts.append(ylathe(fprof, color=grip2, seg=32, bevel=0))
    if grip_style == 'leather':
        parts.append(helix(g0 + 0.03, g1 - 0.04, 0, 0.09, 0.012, 'wood_dark:leather', sides=6, steps_per_turn=14,
                           rfun=lambda t: gr * (0.93 + 0.12 * math.sin(math.pi * min(1, (t - g0) / (g1 - g0) * 1.15))
                                               - 0.08 * (t - g0) / (g1 - g0)) + 0.002))
        parts.append(helix(f0 + 0.03, f1 - 0.03, 0, 0.09, 0.011, 'wood_dark:leather', sides=6, steps_per_turn=14,
                           rfun=lambda t: 0.122 + 0.02 * math.sin(math.pi * min(1, (t - f0) / (f1 - f0) * 1.4))
                           - 0.035 * (t - f0) / (f1 - f0) + 0.002))
    # ---- blank
    b0 = f1 - 0.02
    tip = h - 0.07
    rad = lambda t: r0 + (r1 - r0) * ((t - b0) / (tip - b0)) ** 0.85
    prof = [(0, b0)]
    N = 18
    for i in range(N + 1):
        t = b0 + (tip - b0) * i / N
        prof.append((rad(t), t))
    prof.append((0, tip))
    cols = None
    if blank_tip:
        cols = [blank] * (len(prof) - 1)
        for i in range(len(prof) - 1):
            if i >= len(prof) - 4:
                cols[i] = blank_tip
    parts.append(ylathe(prof, color=blank, colors=cols, seg=22, bevel=0))
    # winding check + decorative butt wrap above the fore grip
    parts.append(band(b0 - 0.005, b0 + 0.03, rad(b0) + 0.016, trim, seg=32))
    w0 = b0 + 0.1
    parts.append(wrapband(w0, w0 + 0.16, rad(w0), wrap, trim, seg=28))
    if deco:
        parts += deco(dict(h=h, b0=b0, tip=tip, rad=rad))
    parts += hook_keeper(b0 + 0.36, rad(b0 + 0.36), frame)
    for ft in ferrules:
        fc = ferrule_col or wrap
        parts.append(wrapband(ft - 0.06, ft + 0.06, rad(ft), fc, trim, seg=24))
    # ---- guides (decreasing size toward the tip)
    gts = [b0 + 0.55 + (tip - 0.35 - b0 - 0.55) * (i / (n_guides - 1)) ** 0.85 for i in range(n_guides)]
    for i, gt in enumerate(gts):
        R = 0.12 - 0.075 * (i / (n_guides - 1)) ** 0.8
        parts += guide(gt, rad(gt), R, frame, insert, wrap, trim, legs=2 if i < 3 else 1)
    parts += tiptop(tip + 0.02, rad(tip), tip_col or frame, insert)
    # ---- reel
    rk = dict(reel_kw or {})
    yr = -(seat0 + seat1 - 0.06) / 2
    if reel == 'spin':
        rp, zc = spin_reel(yr, -0.098, **rk)
    else:
        rp, zc = pin_reel(yr, -0.098, **rk)
    parts += rp
    if extra:
        parts += extra(dict(h=h, b0=b0, tip=tip, rad=rad, zc=zc, yr=yr, seat=(seat0 + seat1) / 2))
    return finalize(name, parts)


# ===================================================================== individual rods
def rod_oak():
    def deco(c):
        out = []
        for t in (c['b0'] + 0.62, c['b0'] + 1.5):
            out.append(band(t - 0.025, t + 0.025, c['rad'](t) + 0.012, 'brass', lip=0.004))
            out.append(band(t - 0.05, t - 0.03, c['rad'](t) + 0.006, 'wood_dark', lip=0.003))
            out.append(band(t + 0.03, t + 0.05, c['rad'](t) + 0.006, 'wood_dark', lip=0.003))
        return out
    return std_rod('Rod_Oak', grip='tan:cork', butt='wood_dark', seat='wood_dark', hood='brass', nut='brass',
                   blank='wood_light', wrap='dark_red', trim='brass', frame='brass', insert='dark_gray',
                   r0=0.105, r1=0.05, reel='pin', deco=deco,
                   reel_kw=dict(side='brass', spool='wood_dark', line='cream', pillar='brass', knob='wood_dark',
                                foot='brass', hub='brass'))


def rod_fiberglass():
    b0 = -3.5 + 1.95 + 0.55
    return std_rod('Rod_Fiberglass', grip='tan:cork', butt='blue', seat='blue', hood='steel', nut='blue',
                   blank='white:gloss', blank_tip='blue:gloss', wrap='blue', trim='steel', frame='steel',
                   insert='light_gray', r0=0.1, r1=0.045, reel='spin', ferrules=(b0 + 1.2, b0 + 2.5),
                   reel_kw=dict(R=0.14, body='white:gloss', spool='blue', line='sky', rotor='white:gloss',
                                bail='chrome', arm='steel', knob='blue', foot='steel', accent='blue'))


def rod_carbon():
    def deco(c):
        out = []
        t = c['b0'] + 0.5
        out.append(band(t, t + 0.05, c['rad'](t) + 0.008, 'red:gloss', lip=0.003))
        return out
    return std_rod('Rod_Carbon', grip='charcoal:rubber', butt='red:gloss', seat='black:carbon',
                   hood='dark_gray', nut='red', blank='black:carbon', blank_tip='red:gloss', wrap='red',
                   trim='chrome', frame='chrome', insert='dark_gray', r0=0.1, r1=0.045, reel='spin', deco=deco,
                   tip_col='red',
                   reel_kw=dict(R=0.15, body='black:gloss', spool='red', line='light_gray',
                                rotor='black:gloss', bail='chrome', arm='chrome', knob='red', foot='charcoal',
                                accent='red'))


def lantern_small(x, y, ztop, s=1.0, frame='brass', glow='glow_yellow', cap='wood_dark'):
    out = []
    out.append(torus(0.035 * s, 0.009 * s, loc=(x, y, ztop - 0.035 * s), rot=(90, 0, 0), color=frame, seg=16,
                     sides=6))
    zc = ztop - 0.07 * s - 0.17 * s
    # cap (dome) + chimney
    out.append(lathe([(0, 0.17 * s), (0.03 * s, 0.17 * s), (0.035 * s, 0.15 * s), (0.07 * s, 0.13 * s),
                      (0.11 * s, 0.09 * s), (0.115 * s, 0.075 * s), (0, 0.075 * s)], seg=24, color=frame,
                     loc=(x, y, zc)))
    # glass + inner flame
    out.append(lathe([(0, -0.09 * s), (0.07 * s, -0.09 * s), (0.085 * s, -0.04 * s), (0.088 * s, 0.02 * s),
                      (0.075 * s, 0.075 * s), (0, 0.075 * s)], seg=24, color=glow, loc=(x, y, zc)))
    # cage bars
    for k in range(4):
        a = D(45 + 90 * k)
        pts = [(x + math.cos(a) * 0.085 * s, y + math.sin(a) * 0.085 * s, zc - 0.09 * s),
               (x + math.cos(a) * 0.1 * s, y + math.sin(a) * 0.1 * s, zc - 0.0),
               (x + math.cos(a) * 0.092 * s, y + math.sin(a) * 0.092 * s, zc + 0.08 * s)]
        out.append(tube(smooth_path(pts, 3), 0.009 * s, color=frame, sides=6))
    out.append(torus(0.098 * s, 0.008 * s, loc=(x, y, zc), color=frame, seg=24, sides=6))
    # base
    out.append(lathe([(0, -0.13 * s), (0.08 * s, -0.13 * s), (0.105 * s, -0.115 * s), (0.105 * s, -0.095 * s),
                      (0.085 * s, -0.085 * s), (0, -0.085 * s)], seg=24, color=frame, loc=(x, y, zc)))
    return out


def rod_lantern():
    def ex(c):
        out = []
        t = c['tip'] - 0.55
        y = -t
        r = c['rad'](t)
        out.append(band(t - 0.04, t + 0.04, r + 0.014, 'brass', lip=0.004))
        # bracket arm + chain links
        out.append(torus(0.03, 0.008, loc=(0, y, -r - 0.03), rot=(90, 0, 90), color='brass', seg=16, sides=6))
        out.append(torus(0.03, 0.008, loc=(0, y, -r - 0.08), rot=(90, 0, 0), color='brass', seg=16, sides=6))
        out += lantern_small(0, y, -r - 0.085, s=1.25)
        return out
    return std_rod('Rod_Lantern', grip='brown:leather', butt='wood_dark', seat='wood_dark', hood='brass',
                   nut='brass', blank='wood', wrap='wood_dark', trim='brass', frame='brass', insert='dark_gray',
                   r0=0.105, r1=0.05, reel='pin', grip_style='leather',
                   reel_kw=dict(side='wood_dark', spool='brass', line='cream', pillar='brass', knob='brass',
                                foot='brass', hub='brass', spoke='brass'), extra=ex)


def rod_abyss():
    L = 7.5

    def eye_extra(yr, zc, R, W):
        out = []
        x0 = W / 2 + 0.02
        # bulging glowing eyeball in a fleshy socket ring, vertical slit pupil, bony spines around the rim
        out.append(sphere((0.06, 0.125, 0.125), loc=(x0, yr, zc), color='glow_cyan', seg=32, rings=16))
        slit = sphere((0.02, 0.022, 0.1), loc=(x0 + 0.055, yr, zc), color='black', seg=12, rings=10)
        out.append(slit)
        out.append(torus(0.13, 0.03, loc=(x0 - 0.005, yr, zc), rot=(0, 90, 0), color='magenta:skin2', seg=40,
                         sides=10))
        for a in (40, 90, 140, 220, 270, 320):
            aa = D(a)
            p = Vector((0, yr + math.cos(aa) * R * 1.0, zc + math.sin(aa) * R * 1.0))
            d = Vector((0, math.cos(aa), math.sin(aa)))
            out.append(tube(smooth_path([p, p + d * 0.06, p + d * 0.11 + Vector((0.02, 0, 0))], 3),
                            [0.03, 0.027, 0.022, 0.016, 0.01, 0.005, 0.0], color='magenta', sides=8))
        return out

    def ex(c):
        out = []
        # tentacle spiralling around the blank from the fore grip toward the tip, with suckers
        pts, radii = [], []
        t0, t1 = c['b0'] - 0.25, c['tip'] - 0.3
        n = 100
        turns = 4.5
        for i in range(n + 1):
            f = i / n
            t = t0 + (t1 - t0) * f
            a = turns * 2 * math.pi * f
            rr = c['rad'](min(max(t, c['b0']), c['tip'])) + 0.03 * (1 - f) + 0.012
            pts.append((math.cos(a) * rr, -t, math.sin(a) * rr))
            radii.append(0.045 * (1 - f) ** 0.8 + 0.008)
        out.append(tube(pts, radii, color='magenta:skin2', sides=12))
        for i in range(5, n - 10, 5):
            p = Vector(pts[i])
            nrm = Vector((p.x, 0, p.z)).normalized()
            rs = radii[i] * 0.45
            out.append(sphere((rs, rs, rs * 0.5), loc=p + nrm * radii[i] * 0.85, color='lavender', seg=10, rings=6,
                              rot=(0, 0, 0)))
        # glowing tip orb + claws
        out.append(sphere(0.055, loc=(0, -(c['tip'] + 0.06), 0), color='glow_cyan', seg=24, rings=14))
        for a in (0, 120, 240):
            aa = D(a)
            p0 = Vector((math.cos(aa) * 0.03, -(c['tip'] + 0.0), math.sin(aa) * 0.03))
            out.append(tube(smooth_path([p0, p0 + Vector((math.cos(aa) * 0.04, -0.06, math.sin(aa) * 0.04)),
                                         p0 + Vector((math.cos(aa) * 0.02, -0.11, math.sin(aa) * 0.02))], 3),
                            [0.014, 0.01, 0.007, 0.004, 0.003, 0.002, 0.0], color='lavender', sides=6))
        # spines on the butt
        for a in (0, 120, 240):
            aa = D(a + 90)
            p0 = Vector((math.cos(aa) * 0.15, -(-c['h'] + 0.1), math.sin(aa) * 0.15))
            d = Vector((math.cos(aa), 0.6, math.sin(aa))).normalized()
            out.append(tube(smooth_path([p0, p0 + d * 0.07, p0 + d * 0.13 + Vector((0, 0.03, 0))], 3),
                            [0.035, 0.03, 0.024, 0.018, 0.012, 0.007, 0.0], color='magenta', sides=10))
        return out
    return std_rod('Rod_Abyss', L=L, grip='dark_purple:skin', butt='magenta', seat='charcoal', hood='lavender',
                   nut='magenta', blank='dark_purple:gloss', blank_tip='purple:gloss', wrap='magenta',
                   trim='lavender', frame='lavender', insert='glow_cyan', r0=0.11, r1=0.05, reel='pin',
                   tip_col='lavender',
                   reel_kw=dict(R=0.19, W=0.36, side='dark_purple', spool='purple', line='lavender',
                                pillar='magenta', knob='magenta', foot='charcoal', hub='magenta',
                                spoke='magenta', extra=eye_extra), extra=ex)


# ===================================================================== twig rod
def rod_twig():
    h = 3.5
    parts = []
    random.seed(4)
    pts, radii = [], []
    N = 48
    for i in range(N + 1):
        t = -h + 7.0 * i / N
        f = i / N
        x = 0.05 * math.sin(f * 7.0) * (0.3 + f)
        z = 0.06 * math.sin(f * 4.0 + 1.0) * (0.4 + f) + 0.05 * f
        r = 0.14 * (1 - f) + 0.042 * f
        r *= 1.0 + 0.12 * math.exp(-((f * 16) % 5.3 - 2.6) ** 2 * 2.0) * (1 - f * 0.5)   # knuckles
        if i == N:
            r = 0.03
        pts.append((x, -t, z))
        radii.append(r)
    stick = tube(pts, radii, color='wood:twig', sides=14)
    jitter(stick, 0.014, 5.0, seed=2)
    jitter(stick, 0.006, 18.0, seed=5)
    parts.append(stick)
    P = [Vector(p) for p in pts]
    # knots and little branch stubs (with pale cut ends)
    for i, s in ((9, 1), (21, -1), (33, 1), (40, -1)):
        p = P[i]
        d = Vector((s * 0.6, -0.4, 0.8)).normalized()
        e = p + d * (radii[i] + 0.1)
        parts.append(tube(smooth_path([p, p + d * radii[i] * 0.9, e], 2), [radii[i] * 0.55, radii[i] * 0.42,
                                                                         radii[i] * 0.35, radii[i] * 0.3, 0.0],
                          color='bark', sides=10))
        parts.append(sphere((radii[i] * 0.3, radii[i] * 0.3, 0.01), loc=e, color='wood_light',
                            rot=(math.degrees(math.acos(max(-1, min(1, d.z)))), 0,
                                 math.degrees(math.atan2(-d.x, d.y))), seg=12, rings=6))
    # leaves near tip
    for (i, ang, sc) in ((N - 6, 40, 1.0), (N - 9, -50, 0.8)):
        lp = P[i]
        leaf = prism([(0, 0), (0.08, 0.06), (0.2, 0.06), (0.3, 0.0), (0.2, -0.045), (0.08, -0.045)], 0.012,
                     color='green:leafy', bevel=0.003)
        warp(leaf, lambda v: Vector((v.x, v.y + (v.x / 0.3) ** 2 * 0.05, v.z)))
        xf(leaf, scale=sc)
        xf(leaf, loc=(lp.x + 0.02, lp.y, lp.z + 0.03), rot=(90, 0, ang))
        parts.append(leaf)
        parts.append(tube([lp, lp + Vector((0.02, 0, 0.03))], 0.006, color='olive', sides=5))
    # string-wrapped grip: two helical wraps + end bindings
    def rf(t):
        y = -t
        j = min(range(len(P)), key=lambda k: abs(P[k].y - y))
        return radii[j] + 0.004
    def cf(t):
        y = -t
        j = min(range(len(P)), key=lambda k: abs(P[k].y - y))
        return P[j]
    gpts = []
    t0, t1 = -h + 0.3, -h + 1.4
    n = 160
    for k in range(n + 1):
        f = k / n
        t = t0 + (t1 - t0) * f
        a = 2 * math.pi * 11 * f
        c = cf(t)
        r = rf(t) + 0.006
        gpts.append((c.x + math.cos(a) * r, -t, c.z + math.sin(a) * r))
    parts.append(tube(gpts, 0.012, color='cream:rope', sides=6))
    for tt in (t0, t1):
        c = cf(tt)
        for k in range(3):
            parts.append(torus(rf(tt) + 0.008, 0.012, loc=(c.x, -(tt + (k - 1) * 0.022), c.z), rot=(90, 0, 0),
                               color='cream:rope', seg=20, sides=6))
    # string guides: bound loops
    for i in (16, 25, 33, 41):
        p = P[i]
        r = radii[i]
        for k in range(3):
            parts.append(torus(r + 0.006, 0.009, loc=(p.x, p.y + (k - 1) * 0.018, p.z), rot=(90, 0, 0),
                               color='cream:rope', seg=16, sides=6))
        parts.append(torus(0.04 + r * 0.1, 0.009, loc=(p.x, p.y, p.z - r - 0.045), rot=(90, 0, 0),
                           color='cream:rope', seg=16, sides=6))
        parts.append(tube([(p.x, p.y, p.z - r + 0.005), (p.x, p.y, p.z - r - 0.008)], 0.009, color='cream:rope',
                          sides=6))
    # tip loop
    p = P[N]
    parts.append(torus(0.025, 0.007, loc=(p.x, p.y - 0.02, p.z), rot=(0, 90, 0), color='cream:rope', seg=16,
                       sides=6))
    # tiny reel: carved wooden spool with string, lashed under the grip
    p = P[11]
    y = p.y
    zc = p.z - radii[11] - 0.125
    parts.append(box(0.06, 0.16, 0.05, loc=(p.x, y, p.z - radii[11] - 0.02), color='wood_dark', bevel=0.012))
    for k in (-1, 1):
        parts.append(torus(radii[11] + 0.01, 0.01, loc=(p.x, y + k * 0.06, p.z), rot=(90, 0, 0),
                           color='cream:rope', seg=20, sides=6))
    parts.append(box(0.035, 0.05, 0.08, loc=(p.x, y, zc + 0.09), color='wood_dark', bevel=0.01))
    for sx in (-1, 1):
        parts.append(xlathe([(0, 0), (0.115, 0), (0.12, 0.008), (0.12, 0.03), (0.112, 0.038), (0, 0.038)], seg=32,
                            color='wood', loc=(p.x + sx * 0.1 - (0.038 if sx > 0 else 0), y, zc)))
    parts.append(xlathe([(0, -0.08), (0.075, -0.08), (0.08, -0.07), (0.08, 0.07), (0.075, 0.08), (0, 0.08)],
                        seg=32, color='cream:thread', loc=(p.x, y, zc), bevel=0))
    parts.append(xlathe([(0, 0), (0.025, 0), (0.025, 0.04), (0, 0.04)], seg=20, color='wood_dark',
                        loc=(p.x + 0.1, y, zc)))
    # crank: little bent stick + knob
    a0 = Vector((p.x + 0.16, y, zc))
    parts.append(tube(smooth_path([a0, a0 + Vector((0.01, 0.03, -0.05)), a0 + Vector((0.015, 0.05, -0.1))], 3),
                      0.012, color='bark', sides=8))
    parts.append(xlathe([(0, 0), (0.02, 0), (0.024, 0.03), (0.02, 0.06), (0, 0.065)], seg=20, color='wood_dark',
                        loc=(a0.x + 0.015, a0.y + 0.05, a0.z - 0.1)))
    return finalize('Rod_Twig', parts)


BUILDERS = {
    'Rod_Twig': rod_twig, 'Rod_Oak': rod_oak, 'Rod_Fiberglass': rod_fiberglass,
    'Rod_Carbon': rod_carbon, 'Rod_Lantern': rod_lantern, 'Rod_Abyss': rod_abyss,
}
if __name__ == '__main__':
    run(BUILDERS)
