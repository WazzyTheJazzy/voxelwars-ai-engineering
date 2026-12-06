"""The Drop: DropRing + Sinkhole_Rim.   Blender: front = -Y, up = +Z.
blender -b -P build_drop.py -- [Name ...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *

R_IN, R_OUT = 34.0, 46.0
DECK_TOP = 1.0


def arc_board(r0, r1, z0, z1, a0, a1, n, color):
    """Curved board (annulus sector) between angles a0..a1 with n segments, all edges bevelled."""
    bm = bmesh.new()
    V = []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        c, s_ = math.cos(a), math.sin(a)
        V.append([bm.verts.new((r * c, r * s_, z)) for (r, z) in ((r0, z0), (r1, z0), (r1, z1), (r0, z1))])
    for i in range(n):
        A, B = V[i], V[i + 1]
        for j in range(4):
            bm.faces.new((A[j], A[(j + 1) % 4], B[(j + 1) % 4], B[j]))
    bm.faces.new(list(reversed(V[0])))
    bm.faces.new(V[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    te = [e for e in bm.edges if all(abs(v.co.z - z1) < 1e-6 for v in e.verts)]
    te = [e for e in te if e.calc_face_angle(0) > 0.5]
    bmesh.ops.bevel(bm, geom=te, offset=min(0.08, (r1 - r0) * 0.2), segments=2, affect='EDGES', profile=0.5,
                    clamp_overlap=True)
    return from_bm(bm, color)


def ring_slab(r0, r1, z0, z1, seg, color, top_color=None, inner_color=None):
    o = circle(r1, seg); i = circle(r0, seg)
    return wall(o, i, z0, z1, color=color, top_color=top_color, inner_color=inner_color)


def drop_ring():
    parts = []
    rnd = random.Random(4)
    # ---- radial planks (the walkable deck, top exactly at DECK_TOP)
    N = 120
    step = 2 * math.pi / N
    for k in range(N):
        a = k * step
        gap = 0.09
        ri = R_IN + 0.1 + rnd.uniform(0, 0.2)
        ro = 45.75 - rnd.uniform(0, 0.15)
        bm = bmesh.new()
        vs = []
        for z in (0.45, DECK_TOP):
            for r in (ri, ro):
                da = step / 2 - gap / r
                for s in (-1, 1):
                    vs.append(bm.verts.new((r * math.cos(a + s * da), r * math.sin(a + s * da), z)))
        # vs index: z(0/1)*4 + r(0/1)*2 + s(0/1)
        F = lambda *ix: bm.faces.new([vs[i] for i in ix])
        F(4, 5, 7, 6); F(0, 2, 3, 1); F(0, 1, 5, 4); F(2, 6, 7, 3); F(0, 4, 6, 2); F(1, 3, 7, 5)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.normal_update()
        top = [e for e in bm.edges if all(abs(v.co.z - DECK_TOP) < 1e-6 for v in e.verts)]
        bmesh.ops.bevel(bm, geom=top, offset=0.07, segments=2, affect='EDGES', profile=0.5, clamp_overlap=True)
        pl = from_bm(bm, 'wood_light')
        pl['prt'] = rnd.random()
        parts.append(pl)
        # nail heads over the rim boards + support beam (hex discs 0.01 above the deck top)
        for r, s_ in ((ri + 0.4, -1), (ri + 0.4, 1), (40.0, (-1) ** k), (ro - 0.35, -1), (ro - 0.35, 1)):
            if r == 40.0 and k % 2:
                continue
            aa = a + s_ * (step / 2 - gap / r) * 0.55
            bmn = bmesh.new()
            vs_ = [bmn.verts.new((r * math.cos(aa) + 0.09 * math.cos(j * math.pi / 2 + aa + 0.785),
                                  r * math.sin(aa) + 0.09 * math.sin(j * math.pi / 2 + aa + 0.785), DECK_TOP + 0.01))
                   for j in range(4)]
            bmn.faces.new(vs_)
            parts.append(from_bm(bmn, 'steel'))
    # ---- rim boards (fascia) inner + outer, slightly below the deck top so planks overhang them
    # (vertices pushed out by 1/cos so even the chords between them stay outside r = 34)
    NB_ = 12
    for k in range(NB_):
        a0 = 2 * math.pi * k / NB_ + 0.002
        a1 = 2 * math.pi * (k + 1) / NB_ - 0.002
        for r0, r1 in ((R_IN / math.cos(math.pi / 80) + 0.02, R_IN + 0.47), (R_OUT - 0.5, R_OUT)):
            bd = arc_board(r0, r1, -1.0, 0.9, a0, a1, 5, 'wood_dark')
            bd['prt'] = rnd.random()
            parts.append(bd)
    # ---- railing on the OUTER edge only, with a 10-stud gap at the front (-Y = roblox -Z)
    RP = 45.1
    half_gap = (5.0 + 0.62) / RP
    a0 = -math.pi / 2 + half_gap
    a1 = -math.pi / 2 + 2 * math.pi - half_gap
    NP = 28
    posts = []
    for k in range(NP + 1):
        a = a0 + (a1 - a0) * k / NP
        p = Vector((RP * math.cos(a), RP * math.sin(a), 0))
        posts.append(p)
        end = k in (0, NP)
        h = 3.5 if not end else 3.9
        w = 0.6 if not end else 0.8
        bmp = bmesh.new()
        bmesh.ops.create_cube(bmp, size=1.0)
        bmesh.ops.scale(bmp, vec=(w, w, h + 1.4), verts=bmp.verts)
        bmesh.ops.bevel(bmp, geom=[e for e in bmp.edges if not all(v.co.z < 0 for v in e.verts)], offset=0.07,
                        segments=2, affect='EDGES', profile=0.5, clamp_overlap=True)
        po = xf(from_bm(bmp, 'wood_dark'), (p.x, p.y, (h - 1.4) / 2), (0, 0, math.degrees(a)))
        po['prt'] = rnd.random()
        parts.append(po)
        cap_c = 'brass' if end else 'wood'
        cp = cyl(w * 0.62, 0.3, loc=(p.x, p.y, h + 0.15), color=cap_c, seg=4, r2=w * 0.3, rot=(0, 0, math.degrees(a) + 45))
        parts.append(cp)
        if end:
            # a lantern-style glow on the entrance posts
            parts.append(rcyl(0.3, 0.5, loc=(p.x, p.y, h + 0.7), color='glow_yellow', seg=10, bv=0.04, bseg=1))
            parts.append(rcyl(0.4, 0.12, loc=(p.x, p.y, h + 1.0), color='dark_gray', seg=10, bv=0.03, bseg=1))
            parts.append(rcyl(0.38, 0.1, loc=(p.x, p.y, h + 0.4), color='dark_gray', seg=10, bv=0.03, bseg=1))
    for k in range(NP):
        p, q = posts[k], posts[k + 1]
        for z, sag in ((3.05, 0.45), (1.95, 0.3)):
            pts = []
            n = 4
            for i in range(n + 1):
                t = i / n
                m = p.lerp(q, t)
                pts.append((m.x, m.y, z - sag * 4 * t * (1 - t)))
            parts.append(tube(pts, 0.13, color='cream', sides=5, cap=False))
    # life ring hanging on two posts near the entrance
    for kk in (3, NP - 3):
        p = posts[kk]
        d = p.normalized()
        c = p - d * 0.45 + Vector((0, 0, 2.5))
        ang = math.degrees(math.atan2(d.y, d.x))
        lr = torus(0.75, 0.24, loc=c, rot=(0, 90, ang), color='red', seg=20, sides=8)
        parts.append(lr)
        for j in range(4):
            b = torus(0.75, 0.255, loc=c, rot=(0, 90, ang), color='white', seg=3, sides=8, arc=24)
            b.data.transform(Matrix.Translation(c) @ Matrix.Rotation(D(90 * j + 33), 4, d) @ Matrix.Translation(-c))
            parts.append(b)
    # ---- pilings going down into the water; their length mirrors the railing height so that
    #      the bbox centre == ring centre (origin) even if an importer recentres the mesh
    ztop = max(v.co.z for o in parts for v in o.data.vertices)
    for k in range(12):
        a = 2 * math.pi * (k + 0.5) / 12
        for r in (35.1, 44.85):
            L = 0.45 + ztop
            pi_ = cyl(0.55, L, loc=(r * math.cos(a), r * math.sin(a), 0.45 - L / 2), color='bark', seg=8, bevel=0.08,
                      bseg=1)
            pi_['prt'] = rnd.random()
            parts.append(pi_)
    styles = {
        'wood_light': ('wood', dict(grain='radial', var=0.13, dark=0.6, light=1.12, density=0.3, fibre=0.1, knot_k=0.5)),
        'wood_dark': ('wood', dict(grain='ring', var=0.1, dark=0.7, light=1.1, density=0.7)),
        'wood': ('wood', dict(grain='z', var=0.1)),
        'bark': ('wood', dict(grain='z', var=0.12, dark=0.6)),
        'cream': ('fabric', dict(base=tint(lin('tan'), lin('cream'), 0.5), scale=25.0, amp=0.15)),
        'steel': ('plain', dict(base=lin('dark_gray', 0.8), amp=0.2)),
        'brass': ('metal', dict(axis='z')),
        'red': ('plain', dict(var=0.0)),
        'white': ('plain', dict(var=0.0)),
        'dark_gray': ('metal', dict(axis='z', rust=0.3)),
        'glow_yellow': ('glow', dict(white=0.4)),
    }
    o = hd_finalize('DropRing', parts, styles=styles, center=False, smooth=40, tex=1024, ao=0.45, ao_dist=1.2,
                    normal=True, rough=0.75)
    note('DropRing', deckTopY=DECK_TOP, holeInnerRadius=R_IN)
    return o


def sinkhole_rim():
    parts = []
    rnd = random.Random(9)
    RI, RO = 33.0, 38.0
    NR = 28
    runes = {3, 10, 17, 24}

    def clampr(pts, ri=RI, ro=RO):
        out = []
        for p in pts:
            r = math.hypot(p.x, p.y)
            rc = min(max(r, ri + 0.05), ro - 0.05)
            out.append(Vector((p.x * rc / r, p.y * rc / r, max(min(p.z, 3.0), -3.0))))
        return out

    def place(pts, a, rc, z):
        M = Matrix.Translation((rc * math.cos(a), rc * math.sin(a), z)) @ Matrix.Rotation(a, 4, 'Z')
        return [M @ p for p in pts]

    for k in range(NR):
        a = 2 * math.pi * k / NR + rnd.uniform(-0.03, 0.03)
        if k in runes:
            continue
        L = 2 * math.pi * 35.5 / NR * rnd.uniform(1.5, 1.8)
        h = rnd.uniform(3.4, 5.4)
        pts = rock_points(rnd.uniform(3.6, 4.4), L, h, n=13, seed=k * 7 + 1, top_jag=rnd.uniform(0.6, 1.6))
        o = hull(clampr(place(pts, a, 34.9, -3.0 + h / 2)))
        o = bev(o, 0.22, 2, 42)
        o['prt'] = rnd.random()
        parts.append(o)
        # lower outer boulder row (fills gaps, breaks the silhouette)
        h2 = rnd.uniform(2.0, 3.0)
        pts = rock_points(rnd.uniform(2.6, 3.2), L * 0.8, h2, n=10, seed=k * 11 + 5)
        o2 = hull(clampr(place(pts, a + math.pi / NR, 36.6, -3.0 + h2 / 2)))
        o2 = bev(o2, 0.18, 2, 42)
        o2['prt'] = rnd.random()
        parts.append(o2)
        # occasional jagged spire
        if k % 4 == 1:
            h3 = rnd.uniform(5.2, 6.0)
            pts = rock_points(1.8, 2.2, h3, n=10, seed=k + 300, top_jag=0.0)
            pts = [Vector((p.x * (1 - 0.6 * (p.z / h3 + 0.5)), p.y * (1 - 0.6 * (p.z / h3 + 0.5)), p.z)) for p in pts]
            o3 = hull(clampr(place(pts, a + 0.05, 34.4, -3.0 + h3 / 2)))
            o3 = bev(o3, 0.15, 2, 42)
            parts.append(o3)
    # rune stones: tall dressed slabs facing the hole with glowing cyan glyphs
    glyphs = [
        [((0, 0.0), (0, 1.6)), ((-0.5, 1.1), (0.5, 0.5))],
        [((-0.45, 0.2), (0, 1.6)), ((0, 1.6), (0.45, 0.2)), ((-0.3, 0.7), (0.3, 0.7))],
        [((0, 0.0), (0, 1.6)), ((0, 1.6), (0.5, 1.15)), ((0, 0.9), (0.5, 0.45))],
        [((-0.45, 0.0), (0.45, 1.6)), ((0.45, 0.0), (-0.45, 1.6))],
    ]
    for gi, k in enumerate(sorted(runes)):
        a = 2 * math.pi * k / NR
        c = Vector((35.3 * math.cos(a), 35.3 * math.sin(a), 0))
        M = Matrix.Translation(c) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')  # local -Y faces the hole centre
        st = box(3.8, 3.4, 5.4, color='dark_gray', bevel=0.35, bseg=3)
        # taper the top
        warp(st, lambda p: Vector((p.x * (1 - 0.18 * (p.z + 2.7) / 5.4), p.y * (1 - 0.1 * (p.z + 2.7) / 5.4), p.z - 0.3)))
        jitter(st, 0.12, 0.8, seed=k)
        st.data.transform(M)
        parts.append(st)
        # glyph strokes (on the inward face, at local y = -1.8)
        for (p0, p1) in glyphs[gi % len(glyphs)]:
            q0 = Vector((p0[0] * 1.5, -1.62, p0[1] * 1.5 - 1.6)); q1 = Vector((p1[0] * 1.5, -1.62, p1[1] * 1.5 - 1.6))
            g = tube([q0, q1], 0.17, color='glow_cyan', sides=6)
            g.data.transform(M)
            parts.append(g)
        # glow chip on top
        gc = ico((0.55, 0.55, 0.5), loc=(0, 0, 2.5), color='glow_cyan', sub=1)
        gc.data.transform(M)
        parts.append(gc)
        # moss cap
        mc = sphere((1.45, 1.35, 0.3), loc=(0.05, 0.05, 2.3), color='moss', seg=8, rings=4)
        jitter(mc, 0.1, 1.0, seed=k)
        sm(mc, 1)
        mc.data.transform(M)
        parts.append(mc)
    styles = {
        'gray': ('rock', dict(moss='moss', moss_thr=0.5, ns=0.25, dark=0.6, light=1.3, var=0.12, bump=1.0)),
        'dark_gray': ('rock', dict(moss='moss', moss_thr=0.75, ns=0.4, dark=0.7, light=1.2, speck=False)),
        'moss': ('skin', dict(axis='normal', back=lin('moss', 1.1), belly=lin('moss', 0.6), ns=2.0,
                              spots=lin('lime', 0.8), spot_scale=3.0)),
        'glow_cyan': ('glow', dict(white=0.4)),
    }
    for o_ in parts:
        apply_mods(o_) if o_.modifiers else None
    symmetrize_bbox(parts)
    o = hd_finalize('Sinkhole_Rim', parts, styles=styles, center=False, smooth=35, tex=512, ao=0.45, ao_dist=2.0,
                    normal=True, rough=0.85)
    note('Sinkhole_Rim', innerRadius=RI)
    return o


BUILDERS = {'DropRing': drop_ring, 'Sinkhole_Rim': sinkhole_rim}
if __name__ == '__main__':
    run(BUILDERS)
