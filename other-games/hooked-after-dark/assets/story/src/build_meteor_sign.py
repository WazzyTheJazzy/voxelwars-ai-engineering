"""Group D: Brainrot_Meteor (climax of the deepest dive) and Lake_Sign.
blender -b -P build_meteor_sign.py -- [Name ...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *

STORY = '/work/HookedAfterDark/assets/story'
set_group(STORY)

# ------------------------------------------------------------------------------- meteor fissures
# Fissure i: f_i(p^) = dot(p^, n_i) + A*sin(7 dot(p^, a_i)) + B*sin(13 dot(p^, b_i));  groove where |f_i| < w.
# The same analytic function drives the vertex grooves (Python) and the glowing paint (shader) so they line up.
FISS = [((0.25, -0.35, 0.9), (0.9, 0.3, 0.1), (0.1, 0.8, -0.5), 0.07, 0.035),
        ((0.85, 0.4, -0.2), (0.1, 0.2, 0.95), (0.6, -0.7, 0.2), 0.06, 0.04),
        ((-0.3, 0.9, 0.35), (0.7, 0.0, 0.7), (-0.5, -0.4, 0.75), 0.065, 0.03)]
FISS = [(Vector(n).normalized(), Vector(a).normalized(), Vector(b).normalized(), A, B) for n, a, b, A, B in FISS]
FW = 0.05        # half width of a fissure (in normalised-direction units)


def fiss_val(p):
    q = p.normalized()
    best = 9.0
    for n, a, b, A, B in FISS:
        f = q.dot(n) + A * math.sin(7 * q.dot(a)) + B * math.sin(13 * q.dot(b))
        best = min(best, abs(f))
    return best


def st_meteor(b, ctx, **_):
    """Dark cratered space rock + rainbow glowing fissures (analytic, matches the geometry) + a fine glowing
    crack network + rainbow halo around the fissures."""
    P = ctx['P']
    q = b.vmath('NORMALIZE', P)
    fm = None
    for n, a, bb, A, B in FISS:
        d = b.vmath('DOT_PRODUCT', q, tuple(n))
        s1 = b.math('SINE', b.math('MULTIPLY', b.vmath('DOT_PRODUCT', q, tuple(a)), 7.0))
        s2 = b.math('SINE', b.math('MULTIPLY', b.vmath('DOT_PRODUCT', q, tuple(bb)), 13.0))
        f = b.math('ABSOLUTE', b.math('ADD', d, b.math('ADD', b.math('MULTIPLY', s1, A), b.math('MULTIPLY', s2, B))))
        fm = f if fm is None else b.math('MINIMUM', fm, f)
    core = b.maprange(fm, FW * 0.95, FW * 0.55)            # glowing fissure floor
    halo = b.maprange(fm, FW * 3.2, FW * 0.9)               # tinted rock near the fissures
    # fine meandering crack network (shader only): thin iso-lines of noise, branching off the fissures
    def iso(scale, w):
        n = b.noise(P, scale=scale, detail=3, rough=0.5)
        return b.maprange(b.math('ABSOLUTE', b.math('SUBTRACT', n, 0.5)), w, w * 0.25)
    fine = b.math('MAXIMUM', iso(0.09, 0.022), b.math('MULTIPLY', iso(0.2, 0.018), 0.85))
    patch = b.maprange(b.noise(P, scale=0.06, detail=1), 0.52, 0.6)
    near = b.maprange(fm, FW * 5.0, FW * 1.2)
    fine = b.math('MULTIPLY', fine, b.math('MAXIMUM', patch, near))
    glow = b.math('MAXIMUM', core, fine)
    # rainbow hue cycling along the surface
    d = b.vmath('DOT_PRODUCT', P, (0.35, 0.55, 0.75))
    h = b.math('FRACT', b.math('ADD', b.math('MULTIPLY', d, 0.09), b.math('MULTIPLY', b.noise(P, scale=0.05), 0.5)))
    cc = b.n('ShaderNodeCombineColor', mode='HSV')
    b.link(h, cc.inputs[0]); cc.inputs[1].default_value = 1.0; cc.inputs[2].default_value = 1.0
    rb = cc.outputs[0]
    hot = b.mix(0.3, rb, (1, 1, 1, 1))
    # rock
    base = tint(lin('charcoal'), lin('dark_purple'), 0.3)
    n1 = b.noise(P, scale=0.12, detail=6, rough=0.6)
    n2 = b.noise(P, scale=0.7, detail=4)
    t = b.math('ADD', b.math('MULTIPLY', n1, 0.6), b.math('MULTIPLY', n2, 0.4))
    rock = b.ramp(t, [(0.3, shade(base, 0.45)), (0.5, base), (0.72, shade(base, 1.7))])
    sp = b.voronoi(P, scale=2.5)
    rock = b.mix(b.maprange(sp, 0.1, 0.0), rock, shade(base, 2.2))
    rock = b.mix(b.math('MULTIPLY', halo, 0.55), rock, b.mix(1.0, rb, (0.35, 0.35, 0.35, 1), 'MULTIPLY'))
    c = b.mix(glow, rock, b.mix(core, rb, hot))
    h_ = b.math('SUBTRACT', b.math('MULTIPLY', t, 1.0), b.math('MULTIPLY', glow, 0.8))
    return c, h_


STYLES['meteor'] = st_meteor


def orient_to(o, loc, normal, roll=0.0):
    q = Vector(normal).normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
    o.data.transform(Matrix.Translation(loc) @ q @ Matrix.Rotation(roll, 4, 'Z'))
    return o


def meteor_core():
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=6, radius=1.0)     # 20480 faces in Blender 4.0
    rnd = random.Random(11)
    craters = []
    for k in range(22):
        v = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized()
        if fiss_val(v) < FW * 2.5 or any((v - c).length < 0.35 for c, _ in craters):
            continue
        craters.append((v, rnd.uniform(0.15, 0.3)))
    R = 11.0
    off = Vector((3.1, 7.7, 1.3))
    for vt in bm.verts:
        q = vt.co.normalized()
        r = R * (1 + 0.1 * noise.noise(q * 1.4 + off) + 0.04 * noise.noise(q * 4.5 + off))
        # flattened-ish lumpy potato
        r *= 1 + 0.07 * q.x * q.x - 0.06 * q.z * q.z
        for c, cr in craters:
            d = (q - c).length / cr
            if d < 1.35:
                if d < 1.0:
                    r -= R * cr * 0.38 * (1 - d * d)          # bowl
                else:
                    r += R * cr * 0.14 * math.sin((d - 1.0) / 0.35 * math.pi)   # raised rim
        fv = fiss_val(q)
        if fv < FW * 1.6:
            k = max(0.0, 1 - fv / (FW * 1.6))
            r -= 1.6 * k ** 1.5                               # fissure groove
        vt.co = q * r
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, 'charcoal')
    m = o.modifiers.new('dec', 'DECIMATE')
    m.ratio = 0.5
    apply_mods(o)
    return o


def brainrot_meteor():
    parts = [meteor_core()]
    core = parts[0]
    # rainbow crystal clusters erupting out of the fissures on the upper half (seen from above during the dive)
    cols = ['red', 'orange', 'yellow', 'lime', 'cyan', 'blue', 'purple', 'hot_pink']
    rnd = random.Random(21)
    centres = []
    tries = 0
    while len(centres) < 5 and tries < 20000:
        tries += 1
        v = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(0.2, 1))).normalized()
        if v.z < 0.3 or fiss_val(v) > FW * 0.6 or any((v - d).length < 0.7 for d in centres):
            continue
        centres.append(v)
    ci = 0
    for k, d in enumerate(centres):
        side = d.orthogonal().normalized()
        side2 = d.cross(side)
        n_sat = 4 if k < 3 else 3
        for j in range(n_sat + 1):
            big = j == 0
            if big:
                L = rnd.uniform(8.0, 10.5) * (1.0 if d.z > 0.2 else 0.8)
                r = rnd.uniform(1.8, 2.3)
                ax = (d + Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * 0.12).normalized()
                base = d * 9.0
            else:
                a = 2 * math.pi * j / n_sat + rnd.uniform(-0.4, 0.4)
                off = side * math.cos(a) + side2 * math.sin(a)
                L = rnd.uniform(3.5, 6.0)
                r = rnd.uniform(0.8, 1.25)
                ax = (d + off * rnd.uniform(0.45, 0.8)).normalized()
                base = d * 9.4 + off * rnd.uniform(1.8, 2.6)
            col = cols[ci % len(cols)]
            ci += 1
            c = crystal(r, L, r * 1.25, (0, 0, 0), color=col, side2=col, spin=rnd.uniform(0, 60), base_sink=2.0)
            c = bev(c, 0.1 if big else 0.06, 2, 20)
            orient_to(c, base, ax)
            parts.append(c)
    # loose shards around the base of the clusters
    for k in range(10):
        d = centres[k % len(centres)]
        off = (d.orthogonal().normalized() * rnd.uniform(-1, 1) + d.cross(d.orthogonal()).normalized() * rnd.uniform(-1, 1))
        col = cols[(k * 3) % len(cols)]
        c = crystal(0.45, 1.2, 0.6, (0, 0, 0), color=col, side2=col, spin=k * 20, base_sink=0.6)
        c = bev(c, 0.04, 2, 20)
        orient_to(c, d * 10.4 + off * 3.2, (d + off * 0.6).normalized())
        parts.append(c)
    fit(parts, (30, 26, 30))
    styles = {'charcoal': ('meteor', {})}
    for c in cols:
        styles[c] = ('crystal', dict(axis='r', lo=10.0, hi=19.0, k0=0.55, k1=1.3, white=0.45, emit=True))
    o = hd_finalize('Brainrot_Meteor', parts, styles=styles, smooth=45, tex=1024, ao=0.45, ao_dist=4.0, normal=True,
                    rough=0.7, ao_samples=48)
    note('Brainrot_Meteor', notes='Fissures + crystals are painted bright and saturated (rainbow): make the crystal tips / '
                                  'crack glow with a PointLight or a Neon overlay part; the texture alone stays readable '
                                  'in the dark.')
    return o


# ================================================================================ Lake_Sign
def lake_sign():
    parts = []
    W, H = 7.0, 9.0
    PR = 0.45
    px = W / 2 - PR
    # posts: round logs with rounded tops
    for s in (-1, 1):
        po = lathe([(0, 0), (PR, 0), (PR * 0.98, 4.0), (PR, 7.6), (PR * 0.9, 7.95), (PR * 0.6, 8.1), (0, 8.15)],
                   seg=16, color='bark', loc=(s * px, 0, 0))
        po['prt'] = 0.3 + 0.4 * (s > 0)
        parts.append(po)
        # rope lashing where the board meets the post
        for z in (4.15, 6.65):
            parts.append(torus(PR + 0.04, 0.06, loc=(s * px, 0, z), color='tan', seg=20, sides=6))
            parts.append(torus(PR + 0.04, 0.06, loc=(s * px, 0, z + 0.14), color='tan', seg=20, sides=6))
    # board: three horizontal planks with gaps, rounded ends, between the posts
    BW = 2 * px + 0.3
    zb0, zb1 = 3.7, 7.15
    ph = (zb1 - zb0) / 3
    for i in range(3):
        pl = rbox(BW, 0.32, ph - 0.07, loc=(0, 0.02, zb0 + ph * (i + 0.5)), color='wood', r=0.07, seg=3)
        pl['prt'] = [0.15, 0.6, 0.85][i]
        parts.append(pl)
    # back battens
    for s in (-1, 1):
        parts.append(rbox(0.4, 0.14, zb1 - zb0 - 0.1, loc=(s * 1.4, 0.24, (zb0 + zb1) / 2), color='wood_dark', r=0.04, seg=2))
    # carved frame around the panel + the FLAT blank light panel (front, -Y)
    fw, fh = 4.7, 2.3
    zc = (zb0 + zb1) / 2
    yf = -0.14
    for (sx, sz, x, z) in ((fw + 0.36, 0.18, 0, zc + fh / 2 + 0.09), (fw + 0.36, 0.18, 0, zc - fh / 2 - 0.09),
                           (0.18, fh, -fw / 2 - 0.09, zc), (0.18, fh, fw / 2 + 0.09, zc)):
        parts.append(rbox(sx, 0.12, sz, loc=(x, yf - 0.06, z), color='wood_dark', r=0.04, seg=2))
    panel = rbox(fw, 0.08, fh, loc=(0, yf - 0.04, zc), color='cream', r=0.02, seg=2)
    parts.append(panel)
    # carved corner studs + notches on the board around the panel
    for sx in (-1, 1):
        for sz in (-1, 1):
            parts.append(rcyl(0.16, 0.06, loc=(sx * (fw / 2 + 0.55), -0.16, zc + sz * (fh / 2 + 0.35)), rot=(90, 0, 0),
                              color='wood_dark', seg=12, bv=0.02, bseg=2))
    for k in range(-3, 4):
        parts.append(rbox(0.08, 0.06, 0.32, loc=(k * 0.8, -0.155, zb1 - 0.25), color='wood_dark', r=0.02, seg=2))
    # nail heads on the planks at the posts
    for s in (-1, 1):
        for i in range(3):
            parts.append(rcyl(0.06, 0.04, loc=(s * px, -0.15, zb0 + ph * (i + 0.5)), rot=(90, 0, 0), color='steel', seg=8,
                              bv=0.012, bseg=2))
    # carved fish on top of the board (painted teal, cream belly, dark eye)
    fish = [(-1.25, 0.0), (-1.05, 0.28), (-0.6, 0.5), (0.0, 0.56), (0.55, 0.42), (0.9, 0.22), (1.3, 0.5), (1.38, 0.1),
            (1.38, -0.1), (1.3, -0.5), (0.9, -0.22), (0.55, -0.42), (0.0, -0.52), (-0.6, -0.45), (-1.05, -0.25)]
    fish = [(x, z) for (x, z) in fish[::-1]]
    fo = prism([(x * 1.2, z * 1.2) for (x, z) in fish], 0.32, color='teal', bevel=0.07, bseg=3)
    fo.data.transform(Matrix.Translation((0, 0.02, zb1 + 0.72)) @ Matrix.Rotation(D(-6), 4, 'Y'))
    parts.append(fo)
    # belly stripe, fins, eye, gill
    dors = prism([(-0.3, 0.55), (0.35, 0.6), (0.0, 0.95)], 0.2, color='dark_teal', bevel=0.04, bseg=2)
    parts.append(xf(dors, loc=(0, 0.02, zb1 + 0.72), rot=(0, -6, 0)))
    for s in (-1, 1):
        ey = sphere((0.13, 0.05, 0.13), loc=(-0.95, s * 0.17 + 0.02, zb1 + 0.85), color='black', seg=12, rings=6)
        parts.append(ey)
        parts.append(sphere((0.04, 0.02, 0.04), loc=(-0.98, s * 0.21 + 0.02, zb1 + 0.89), color='white', seg=8, rings=4))
        gill = tube([(-0.62, s * 0.17 + 0.02, zb1 + 1.05), (-0.55, s * 0.18 + 0.02, zb1 + 0.82),
                     (-0.6, s * 0.17 + 0.02, zb1 + 0.6)], 0.03, color='dark_teal', sides=6)
        parts.append(gill)
    # fish stand (dowel into the board)
    parts.append(rcyl(0.1, 0.4, loc=(0.1, 0.02, zb1 + 0.12), color='wood_dark', seg=10, bv=0.02))
    # grass tufts at the post bases
    rnd = random.Random(4)
    for s in (-1, 1):
        for k in range(7):
            a = rnd.uniform(0, 2 * math.pi)
            b0 = Vector((s * px + math.cos(a) * 0.5, math.sin(a) * 0.3, 0.0))
            tip = b0 + Vector((math.cos(a) * 0.25, math.sin(a) * 0.1, rnd.uniform(0.5, 0.9)))
            parts.append(tube([b0, b0.lerp(tip, 0.5) + Vector((0, 0, 0.05)), tip], [0.06, 0.04, 0.0], color='green', sides=4))
    fit(parts, (7, 9, 1))
    styles = {
        'bark': ('wood', dict(grain='z', density=1.4, var=0.1, dark=0.6)),
        'wood': ('wood', dict(grain='x', density=1.6, var=0.12)),
        'wood_dark': ('wood', dict(grain='x', density=2.0, var=0.08)),
        'cream': ('plain', dict(base=tint(lin('cream'), (1, 1, 1), 0.2), var=0.0, amp=0.012)),
        'teal': ('grad', dict(axis='z', lo='f0.84', hi='f0.97', base=lin('teal'), c0=tint(lin('teal'), lin('cream'), 0.6),
                              c1=lin('teal', 0.75), amp=0.05)),
        'dark_teal': ('plain', dict(var=0.0)), 'tan': ('fabric', dict(base=lin('tan'), scale=40.0, amp=0.15)),
        'steel': ('plain', dict(base=lin('dark_gray'), var=0.0)), 'black': ('plain', dict(var=0.0)),
        'white': ('plain', dict(var=0.0)), 'green': ('grad', dict(k0=0.6, k1=1.2)),
    }
    o = hd_finalize('Lake_Sign', parts, styles=styles, smooth=40, tex=512, ao=0.4, ao_dist=0.6, normal=True, rough=0.75)
    note('Lake_Sign', notes='Front (-Z after the pack yaw) carries a flat, blank, light cream panel for the SurfaceGui '
                            'text; its measured size/centre/face plane are in textPanel.')
    return o


BUILDERS = {'Brainrot_Meteor': brainrot_meteor, 'Lake_Sign': lake_sign}
if __name__ == '__main__':
    run(BUILDERS)
