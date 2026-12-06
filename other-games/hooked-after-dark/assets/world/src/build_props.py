"""Dock pieces + small props: Dock_Deck, Dock_Post, Dock_Railing, Beacon, Boat, Lantern, Bobber, Crate, Barrel."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *


def toy_fish(L, color, belly='white', fin=None, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Small decorative fish (for crates / market). Head toward -X."""
    fin = fin or color
    out = []
    body = sphere((L * 0.42, L * 0.16, L * 0.22), color=color, seg=10, rings=6)
    warp(body, lambda p: Vector((p.x, p.y, p.z * (1 - 0.35 * max(0, p.x) / (L * 0.42)))))
    out.append(body)
    out.append(prism([(0, 0), (L * 0.28, L * 0.2), (L * 0.22, 0), (L * 0.28, -L * 0.2)], L * 0.05, color=fin,
                     loc=(L * 0.36, 0, 0)))
    out.append(prism([(-L * 0.1, 0), (L * 0.12, 0), (L * 0.05, L * 0.12)], L * 0.04, color=fin,
                     loc=(0, 0, L * 0.18)))
    for s in (-1, 1):
        out.append(sphere(L * 0.06, loc=(-L * 0.26, s * L * 0.11, L * 0.05), color='white', seg=8, rings=5))
        out.append(sphere(L * 0.03, loc=(-L * 0.29, s * L * 0.155, L * 0.05), color='black', seg=6, rings=4))
    M = mat(loc, rot)
    for o in out:
        o.data.transform(M)
    return out


# ------------------------------------------------------------------ dock
def dock_deck():
    parts = []
    n = 10
    pw = 10.0 / n
    random.seed(4)
    tones = ['wood', 'wood_light', 'wood', 'wood', 'wood_light']
    for i in range(n):
        y = -5 + pw * (i + 0.5)
        t = tones[(i * 3) % len(tones)]
        # every plank spans the tile (seams land on the tile edge = butt joint); a few have a mid butt joint
        if i % 3 == 1:
            xs = [(-5.0, 0.6 - 0.04), (0.6 + 0.04, 5.0)]
        else:
            xs = [(-5.0, 5.0)]
        for (a, b) in xs:
            parts.append(box(b - a, pw - 0.12, 0.32, loc=((a + b) / 2, y, 0.34), color=t, bevel=0.045))
        # nail heads over each joist (+ the mid joint)
        for jx in (-3.5, 3.5) + ((0.6 - 0.25, 0.6 + 0.25) if i % 3 == 1 else ()):
            for dy in (-0.25, 0.25):
                parts.append(sphere((0.06, 0.06, 0.013), loc=(jx + (0.05 if i % 2 else -0.05), y + dy, 0.497),
                                    color='dark_gray', seg=8, rings=4))
    # joists (span the full tile depth so they continue across tiles)
    for jx in (-3.5, 3.5):
        parts.append(box(0.7, 10.0, 0.68, loc=(jx, 0, -0.16), color='wood_dark', bevel=0.05))
    # cross beam under, keeps the bottom from looking empty
    parts.append(box(9.6, 0.5, 0.4, loc=(0, 0, -0.3), color='wood_dark', bevel=0.05))
    return finalize('Dock_Deck', parts)


def dock_post():
    parts = []
    H = 20.0
    post = lathe([(0, -H / 2), (0.55, -H / 2), (0.59, -H / 2 + 0.3), (0.59, H / 2 - 0.4), (0.53, H / 2 - 0.12),
                  (0.38, H / 2), (0, H / 2)], seg=14, color='wood:pile', bevel=0)
    for v in post.data.vertices:   # gentle irregular, weathered taper
        v.co.x *= 1 + 0.03 * math.sin(v.co.z * 0.7)
        v.co.y *= 1 + 0.03 * math.cos(v.co.z * 0.55)
    jitter(post, 0.03, 2.0, seed=3, axes=(1, 1, 0))
    parts.append(post)
    # sawn top end grain
    parts.append(cyl(0.4, 0.03, loc=(0, 0, H / 2 + 0.005), color='wood_light:endgrain', seg=14, bevel=0))
    # rope wrap near the top: a tight helical coil + tail
    z0, z1 = H / 2 - 2.5, H / 2 - 1.4
    turns = 5.5
    pts = []
    for i in range(int(turns * 16) + 1):
        f = i / (turns * 16)
        a = 2 * math.pi * turns * f
        pts.append((math.cos(a) * 0.64, math.sin(a) * 0.64, z0 + (z1 - z0) * f))
    parts.append(tube(pts, 0.08, color='tan:rope', sides=8))
    parts.append(tube(smooth_path([(0.64, 0.0, z0), (0.6, -0.26, z0 - 0.5), (0.56, -0.3, z0 - 1.2),
                                   (0.52, -0.32, z0 - 1.7)], 3), [0.08, 0.078, 0.076, 0.074, 0.072, 0.07, 0.07, 0.068,
                                                                 0.066, 0.065], color='tan:rope', sides=8))
    # iron band with bolts, algae + barnacles low on the post
    parts.append(torus(0.6, 0.07, loc=(0, 0, H / 2 - 4.5), color='dark_gray:iron', seg=24, sides=6))
    for k in range(4):
        a = D(k * 90 + 20)
        parts.append(sphere(0.07, loc=(math.cos(a) * 0.66, math.sin(a) * 0.66, H / 2 - 4.5), color='dark_gray:iron',
                            seg=8, rings=4))
    alg = lathe([(0.6, -H / 2 + 1), (0.63, -H / 2 + 1.1), (0.632, -1.5), (0.6, -1.2)], seg=14, color='moss:algae',
                bevel=0)
    for v in alg.data.vertices:    # ragged algae line
        if v.co.z > -2.0:
            a = math.atan2(v.co.y, v.co.x)
            v.co.z += 0.5 * math.sin(a * 3) + 0.3 * math.sin(a * 7 + 1)
    parts.append(alg)
    random.seed(9)
    for k in range(14):
        a = random.uniform(0, 2 * math.pi)
        z = random.uniform(-H / 2 + 1.5, -3.0)
        parts.append(lathe([(0, 0), (0.09, 0), (0.06, 0.06), (0.025, 0.07), (0, 0.06)], seg=6, color='bone:barnacle',
                           bevel=0, loc=(math.cos(a) * 0.62, math.sin(a) * 0.62, z),
                           rot=(0, 90, math.degrees(a))))
    return finalize('Dock_Post', parts)


def dock_railing():
    parts = []
    L = 10.0
    for s in (-1, 1):
        x = s * (L / 2 - 0.3)
        p = box(0.55, 0.55, 2.75, loc=(x, 0, 1.375), color='wood', bevel=0.06)
        parts.append(p)
        parts.append(lathe([(0, 2.7), (0.3, 2.7), (0.3, 2.82), (0.18, 3.0), (0, 3.0)], seg=8, color='wood_dark',
                           loc=(x, 0, 0)))
    # rails (slightly sagging rustic logs)
    for z, r in ((2.4, 0.2), (1.25, 0.16)):
        pts = [(-L / 2 + 0.3, 0.0, z), (-1.5, 0.0, z - 0.04), (1.5, 0.0, z - 0.03), (L / 2 - 0.3, 0.0, z)]
        rail = tube(pts, r, color='wood_light' if z > 2 else 'wood', sides=7)
        jitter(rail, 0.02, 2.0, seed=int(z * 10))
        parts.append(rail)
    # X brace between rails
    for a, b in (((-4.4, 0.05, 1.3), (-0.2, 0.05, 2.35)), ((0.2, 0.05, 2.35), (4.4, 0.05, 1.3)),
                 ((-4.4, -0.05, 2.35), (-0.2, -0.05, 1.3)), ((0.2, -0.05, 1.3), (4.4, -0.05, 2.35))):
        parts.append(tube([a, b], 0.1, color='wood_dark', sides=5))
    # rope lashings at joints
    for s in (-1, 1):
        for z in (2.4, 1.25):
            for k in range(3):
                parts.append(torus(0.22, 0.05, loc=(s * (L / 2 - 0.68) + k * 0.07 * s, 0, z), rot=(0, 90, 0),
                                   color='tan:rope', seg=12, sides=6))
    return finalize('Dock_Railing', parts, smooth=40)


# ------------------------------------------------------------------ beacon
def beacon():
    parts = []
    # stepped stone base
    parts.append(box(3.0, 3.0, 0.6, loc=(0, 0, 0.3), color='gray', bevel=0.12, bseg=2))
    parts.append(box(2.4, 2.4, 0.45, loc=(0, 0, 0.8), color='light_gray', bevel=0.1, bseg=2))
    # pillar: dark core + courses of individually bevelled stone blocks (staggered)
    parts.append(lathe([(0, 0.9), (0.86, 0.9), (0.72, 4.6), (0, 4.6)], seg=16, color='dark_gray', bevel=0))
    nc = 6
    for c in range(nc):
        z0 = 1.02 + c * (3.5 / nc)
        z1 = z0 + 3.5 / nc - 0.07
        r = 0.95 - (z0 - 0.9) * 0.04
        nb = 7
        for b in range(nb):
            a = 2 * math.pi * (b + 0.5 * (c % 2)) / nb
            w = 2 * math.pi * r / nb - 0.08
            blk = box(w, 0.36, z1 - z0, color='gray', bevel=0.05)
            jitter(blk, 0.02, 3.0, seed=c * 10 + b)
            xf(blk, loc=(0, r - 0.17, 0))
            xf(blk, rot=(0, 0, math.degrees(a) - 90))
            xf(blk, loc=(0, 0, (z0 + z1) / 2))
            parts.append(blk)
    # neck + bowl (open top with coals)
    parts.append(lathe([(0, 4.5), (1.0, 4.5), (1.15, 4.75), (0, 4.75)], seg=8, color='light_gray'))
    bowl_out = [(0, 4.7), (0.9, 4.7), (1.35, 5.2), (1.5, 6.1), (1.5, 6.55), (1.25, 6.55), (1.2, 6.15), (0, 6.15)]
    parts.append(lathe(bowl_out, seg=12, colors=['gray', 'gray', 'gray', 'gray', 'light_gray', 'dark_gray',
                                                 'charcoal']))
    # iron band + rivets
    parts.append(torus(1.47, 0.1, loc=(0, 0, 5.9), color='dark_gray:iron', seg=16, sides=6))
    for k in range(8):
        a = D(k * 45 + 22.5)
        parts.append(sphere(0.07, loc=(math.cos(a) * 1.56, math.sin(a) * 1.56, 5.9), color='dark_gray:iron', seg=8, rings=4))
    # coals heap inside
    random.seed(2)
    for k in range(7):
        a = D(k * 51)
        rr = 0.6 if k else 0
        parts.append(ico(0.42, loc=(math.cos(a) * rr, math.sin(a) * rr, 6.25 + (0.12 if k == 0 else 0)),
                         color='charcoal:coal' if k % 2 else 'dark_orange:coal', sub=2))
    # little stone horns on the bowl rim
    for k in range(4):
        a = D(45 + k * 90)
        parts.append(cone(0.22, 0.45, loc=(math.cos(a) * 1.38, math.sin(a) * 1.38, 6.5), color='light_gray', seg=8))
    return finalize('Beacon', parts, smooth=35)


# ------------------------------------------------------------------ boat
def boat():
    parts = []
    L, Wd, Dp = 13.6, 5.6, 2.3
    stations = 14

    def halfw(t):   # t in [0,1] from bow (-Y) to stern (+Y)
        if t < 0.55:
            return Wd / 2 * (1 - ((0.55 - t) / 0.55) ** 2) ** 0.5
        return Wd / 2 * (1 - 0.32 * ((t - 0.55) / 0.45) ** 2)

    def sheer(t):   # gunwale height rises at the bow
        return Dp + 0.55 * (1 - t) ** 3

    outer, inner = [], []
    prof_n = 10
    for i in range(stations + 1):
        t = i / stations
        y = -L / 2 + L * t
        w = max(halfw(t), 0.06)
        top = sheer(t)
        sec_o, sec_i = [], []
        for k in range(prof_n + 1):
            u = k / prof_n           # 0 = left gunwale, 1 = right
            a = math.pi * u
            x = -math.cos(a) * w
            z = top - math.sin(a) * top * (0.45 + 0.55 * min(1.0, t / 0.35))
            sec_o.append(Vector((x, y, z)))
            wi = max(w - 0.18, 0.02)
            zi = top - math.sin(a) * (top * (0.45 + 0.55 * min(1.0, t / 0.35)) - 0.25)
            sec_i.append(Vector((-math.cos(a) * wi, y if 0 < i < stations else y + (0.18 if i == 0 else -0.18), zi)))
        outer.append(sec_o); inner.append(sec_i)
    bm = bmesh.new()
    VO = [[bm.verts.new(p) for p in s] for s in outer]
    VI = [[bm.verts.new(p) for p in s] for s in inner]
    kind = {}
    # clinker planking: every strake is its own strip whose keel-side edge laps out over the next one
    def push(i, k):
        t = i / stations
        lap = 0.05 * math.sin(math.pi * t) ** 0.6
        sec = outer[i]
        c = Vector((0, sec[k].y, sec[0].z))
        n = sec[k] - c
        n.y = 0
        return sec[k] + n.normalized() * lap if n.length > 1e-6 else sec[k]
    mid = prof_n / 2
    for k in range(prof_n):
        lo_is_k1 = (k + 1 - mid) ** 2 < (k - mid) ** 2     # which edge of this strake is nearer the keel
        rowA, rowB = [], []
        for i in range(stations + 1):
            pa = outer[i][k] if lo_is_k1 else push(i, k)
            pb = push(i, k + 1) if lo_is_k1 else outer[i][k + 1]
            rowA.append(bm.verts.new(pa)); rowB.append(bm.verts.new(pb))
        for i in range(stations):
            kind[bm.faces.new((rowA[i], rowA[i + 1], rowB[i + 1], rowB[i]))] = 'o%d' % k
        # lap step (thickness of the plank edge) back to the shared hull line
        lo_row = rowB if lo_is_k1 else rowA
        kk = k + 1 if lo_is_k1 else k
        for i in range(stations):
            f = bm.faces.new((lo_row[i], lo_row[i + 1], VO[i + 1][kk], VO[i][kk]))
            kind[f] = 'o%d' % k
    for i in range(stations):
        for k in range(prof_n):
            kind[bm.faces.new((VI[i][k + 1], VI[i + 1][k + 1], VI[i + 1][k], VI[i][k]))] = 'i'
        for k in (0, prof_n):
            kind[bm.faces.new((VO[i][k], VI[i][k], VI[i + 1][k], VO[i + 1][k]))] = 'r'
    for i in (0, stations):
        for k in range(prof_n):
            kind[bm.faces.new((VO[i][k], VO[i][k + 1], VI[i][k + 1], VI[i][k]))] = 'e'
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    def bc(f):
        kd = kind[f]
        if kd == 'i':
            return 'wood_light'
        if kd in ('r', 'e'):
            return 'wood_dark'
        k = int(kd[1:])
        if k in (0, prof_n - 1):
            return 'red:paint'
        if k in (4, 5):
            return 'dark_red:paint'
        return 'white:paint'
    color_bm(bm, lambda f: bc(f) if f in kind else 'wood_dark')
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    hull = from_bm(bm, KEEP)
    parts.append(hull)
    # interior ribs (frames) following the inner skin + gunwale rails
    for i in range(2, stations - 1, 2):
        sec = inner[i]
        c = Vector((0, sec[0].y, sec[0].z))
        P = []
        for q in sec:
            n = q - c; n.y = 0
            P.append(q - n.normalized() * 0.05 if n.length > 1e-6 else q)
        parts.append(tube(P, 0.07, color='wood_dark', sides=6, flat=(1.0, 0.6)))
    for sx in (0, prof_n):
        P = [outer[i][sx] + Vector((0, 0, -0.1)) for i in range(stations + 1)]
        parts.append(tube(smooth_path(P, 2), 0.095, color='wood_dark', sides=8))
    # transom board at stern
    # seats (thwarts)
    for y, z in ((-2.4, 1.55), (1.0, 1.55), (4.6, 1.65)):
        t = (y + L / 2) / L
        w = halfw(t) * 2 - 0.25
        parts.append(box(w, 0.8, 0.16, loc=(0, y, z), color='wood', bevel=0.04))
    # oars lying across the seats
    for s in (-1, 1):
        x = s * 1.0
        parts.append(tube([(x, -3.4, 1.75), (x, 4.4, 1.75)], 0.09, color='wood', sides=6))
        parts.append(box(0.5, 1.6, 0.08, loc=(x, -4.0, 1.75), color='wood_light', bevel=0.03))
    # oarlocks
    for s in (-1, 1):
        t = (1.0 + L / 2) / L
        parts.append(torus(0.12, 0.04, loc=(s * (halfw(t) - 0.05), 1.0, sheer(t) + 0.12), rot=(90, 0, 0),
                           color='dark_gray', seg=8, sides=4))
    # bow ring + rope
    parts.append(torus(0.16, 0.05, loc=(0, -L / 2 - 0.02, sheer(0) - 0.4), rot=(0, 90, 0), color='dark_gray', seg=8,
                       sides=4))
    parts.append(torus(0.5, 0.1, loc=(0.0, 3.0, 0.45), color='tan:rope', seg=16, sides=6))
    parts.append(torus(0.36, 0.1, loc=(0.0, 3.0, 0.62), color='tan:rope', seg=16, sides=6))
    parts.append(tube(smooth_path([(0.5, 3.0, 0.45), (0.9, 2.0, 0.5), (0.6, -1.0, 0.75), (0, -L / 2 + 0.3, sheer(0) - 0.4)], 3),
                      0.07, color='tan:rope', sides=6))
    return finalize('Boat', parts, smooth=35)


# ------------------------------------------------------------------ small props
def lantern():
    parts = []
    # hanging ring + cap
    parts.append(torus(0.17, 0.045, loc=(0, 0, 1.78), rot=(90, 0, 0), color='dark_gray', seg=10, sides=5))
    parts.append(lathe([(0, 1.62), (0.22, 1.6), (0.48, 1.38), (0.48, 1.3), (0, 1.3)], seg=10, color='dark_gray'))
    # glass core
    parts.append(lathe([(0, 0.3), (0.3, 0.3), (0.36, 0.7), (0.34, 1.1), (0.26, 1.32), (0, 1.32)], seg=10,
                       color='glow_yellow'))
    # frame posts
    for k in range(4):
        a = D(45 + 90 * k)
        pts = [(math.cos(a) * 0.36, math.sin(a) * 0.36, 0.28), (math.cos(a) * 0.42, math.sin(a) * 0.42, 0.75),
               (math.cos(a) * 0.38, math.sin(a) * 0.38, 1.33)]
        parts.append(tube(pts, 0.05, color='dark_gray', sides=4))
    parts.append(torus(0.4, 0.04, loc=(0, 0, 0.8), color='dark_gray', seg=12, sides=4))
    # base
    parts.append(lathe([(0, 0.0), (0.38, 0.0), (0.46, 0.12), (0.46, 0.3), (0, 0.3)], seg=10, color='dark_gray'))
    parts.append(torus(0.42, 0.05, loc=(0, 0, 0.2), color='brass', seg=12, sides=4))
    return finalize('Lantern', parts, smooth=40)


def bobber():
    parts = []
    prof = [(0, 0.05), (0.14, 0.07), (0.3, 0.22), (0.35, 0.4), (0.33, 0.52), (0.33, 0.56), (0.26, 0.72),
            (0.12, 0.83), (0, 0.85)]
    parts.append(lathe(prof, seg=14, colors=['white', 'white', 'white', 'white', 'white', 'red', 'red', 'red']))
    parts.append(torus(0.34, 0.025, loc=(0, 0, 0.54), color='dark_gray', seg=14, sides=4))
    # antenna + tip
    parts.append(cyl(0.035, 0.32, loc=(0, 0, 0.98), color='white', seg=6))
    parts.append(sphere(0.07, loc=(0, 0, 1.15), color='red', seg=8, rings=5))
    # bottom eyelet
    parts.append(torus(0.045, 0.015, loc=(0, 0, 0.03), rot=(90, 0, 0), color='steel', seg=8, sides=4))
    return finalize('Bobber', parts, smooth=40)


def crate():
    parts = []
    S = 3.0
    h = S / 2
    # corner posts + frame
    for sx in (-1, 1):
        for sy in (-1, 1):
            parts.append(box(0.36, 0.36, S - 0.4, loc=(sx * (h - 0.18), sy * (h - 0.18), 0), color='wood_dark',
                             bevel=0.05))
    # slats on 4 sides (3 per side with gaps)
    for z in (-0.95, 0.0, 0.95):
        for sy in (-1, 1):
            parts.append(box(S - 0.1, 0.16, 0.72, loc=(0, sy * (h - 0.1), z), color='wood', bevel=0.04))
        for sx in (-1, 1):
            parts.append(box(0.16, S - 0.1, 0.72, loc=(sx * (h - 0.1), 0, z), color='wood_light', bevel=0.04))
    # bottom + top rim (open top)
    parts.append(box(S - 0.3, S - 0.3, 0.2, loc=(0, 0, -h + 0.1), color='wood_dark'))
    for sy in (-1, 1):
        parts.append(box(S, 0.3, 0.2, loc=(0, sy * (h - 0.15), h - 0.1), color='wood_dark', bevel=0.04))
    for sx in (-1, 1):
        parts.append(box(0.3, S - 0.6, 0.2, loc=(sx * (h - 0.15), 0, h - 0.1), color='wood_dark', bevel=0.04))
    # ice + fish inside
    ice = box(S - 0.5, S - 0.5, 0.5, loc=(0, 0, h - 0.75), color='ice')
    subsurf(ice, 1, simple=True)
    jitter(ice, 0.12, 2.0, seed=1, axes=(0.4, 0.4, 1))
    parts.append(ice)
    parts += toy_fish(2.0, 'sky', loc=(0.1, -0.5, h - 0.4), rot=(10, 0, 18))
    parts += toy_fish(1.8, 'salmon', loc=(-0.1, 0.6, h - 0.42), rot=(-8, 0, 200))
    # stencil plate
    parts.append(box(1.2, 0.04, 0.5, loc=(0, -h - 0.0, 0.0), color='cream'))
    return finalize('Crate', parts, smooth=35)


def barrel():
    parts = []
    H = 3.5
    prof = [(1.0, 0.0), (1.1, 0.25), (1.2, 0.8), (1.25, H / 2), (1.2, H - 0.8), (1.1, H - 0.25), (1.0, H)]
    N = 14
    gap = 0.012
    for k in range(N):
        a0 = 2 * math.pi * k / N + gap
        a1 = 2 * math.pi * (k + 1) / N - gap
        bm = bmesh.new()
        steps = 4
        rows_o, rows_i = [], []
        for (r, z) in prof:
            ro, ri = [], []
            for j in range(steps + 1):
                a = a0 + (a1 - a0) * j / steps
                ro.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)))
                ri.append(bm.verts.new((math.cos(a) * (r - 0.09), math.sin(a) * (r - 0.09), z)))
            rows_o.append(ro); rows_i.append(ri)
        n = len(prof)
        for i in range(n - 1):
            for j in range(steps):
                bm.faces.new((rows_o[i][j], rows_o[i][j + 1], rows_o[i + 1][j + 1], rows_o[i + 1][j]))
                bm.faces.new((rows_i[i][j], rows_i[i + 1][j], rows_i[i + 1][j + 1], rows_i[i][j + 1]))
            for j in (0, steps):
                bm.faces.new((rows_o[i][j], rows_o[i + 1][j], rows_i[i + 1][j], rows_i[i][j]))
        for i in (0, n - 1):
            for j in range(steps):
                bm.faces.new((rows_o[i][j], rows_i[i][j], rows_i[i][j + 1], rows_o[i][j + 1]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        st = from_bm(bm, 'wood', bevel=(0.012, 2, 30), axis=2)
        parts.append(st)
    # dark inner core so the stave gaps read as dark seams
    parts.append(lathe([(0, 0.06), (0.95, 0.06), (1.12, 0.8), (1.16, H / 2), (1.12, H - 0.8), (0.95, H - 0.2),
                        (0, H - 0.2)], seg=28, color='wood_dark', bevel=0))
    # hoops with rivets
    for z, r in ((0.32, 1.13), (1.0, 1.22), (H - 1.0, 1.22), (H - 0.32, 1.13)):
        hp = lathe([(r - 0.01, z - 0.09), (r + 0.075, z - 0.08), (r + 0.08, z + 0.08), (r - 0.01, z + 0.09)], seg=32,
                   color='dark_gray:iron')
        parts.append(hp)
        for k in range(6):
            a = 2 * math.pi * k / 6 + 0.2
            parts.append(sphere(0.03, loc=(math.cos(a) * (r + 0.075), math.sin(a) * (r + 0.075), z), color='dark_gray:iron',
                                seg=6, rings=4))
    # lid: planks inside the chime + bung
    for i, x in enumerate((-0.6, -0.2, 0.2, 0.6)):
        w = 0.38
        half = math.sqrt(max(0.01, 0.92 ** 2 - (abs(x) + w / 2) ** 2))
        parts.append(box(w - 0.03, 2 * half, 0.08, loc=(x, 0, H - 0.08), color='wood_light', bevel=0.015))
    parts.append(cyl(0.12, 0.1, loc=(0.4, 0.3, H + 0.02), color='dark_gray:iron', seg=10))
    return finalize('Barrel', parts)


BUILDERS = {'Dock_Deck': dock_deck, 'Dock_Post': dock_post, 'Dock_Railing': dock_railing, 'Beacon': beacon,
            'Boat': boat, 'Lantern': lantern, 'Bobber': bobber, 'Crate': crate, 'Barrel': barrel}
if __name__ == '__main__':
    run(BUILDERS)
