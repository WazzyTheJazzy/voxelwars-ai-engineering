"""Procedural bake shaders for the HD pass.

Every finished asset is baked from one procedural material per palette colour.
Each part carries two helper UV layers written by lib.from_bm():
    pa = (local long axis, local mid axis)      pb = (local short axis, per-part random)
so wood grain / brushed streaks follow the part's long axis and every plank gets its
own tone.  Object-space position + normal drive rock noise, moss, leaf clumps, skin.

kind(g, c) -> (colour_socket, height_socket_or_None, glow_mask_float)
"""
import bpy, math


def srgb2lin(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def lin(rgb):
    return tuple(srgb2lin(v) for v in rgb)


class G:
    """Tiny node-graph DSL."""

    def __init__(self, mat):
        self.nt = mat.node_tree
        self.N = self.nt.nodes
        self.Lk = self.nt.links

    def node(self, t, **kw):
        n = self.N.new(t)
        for k, v in kw.items():
            setattr(n, k, v)
        return n

    def put(self, sock, v):
        if isinstance(v, bpy.types.NodeSocket):
            self.Lk.new(v, sock)
        else:
            if hasattr(sock, 'default_value'):
                dv = sock.default_value
                if hasattr(dv, '__len__') and not hasattr(v, '__len__'):
                    v = [v] * len(dv)
                elif hasattr(dv, '__len__') and len(dv) == 4 and len(v) == 3:
                    v = tuple(v) + (1.0,)
                sock.default_value = v

    # ---- scalar
    def m(self, op, a, b=0.0, c=0.0, clamp=False):
        n = self.node('ShaderNodeMath', operation=op, use_clamp=clamp)
        self.put(n.inputs[0], a); self.put(n.inputs[1], b)
        if len(n.inputs) > 2:
            self.put(n.inputs[2], c)
        return n.outputs[0]

    def add(self, a, b): return self.m('ADD', a, b)
    def mul(self, a, b): return self.m('MULTIPLY', a, b)
    def sub(self, a, b): return self.m('SUBTRACT', a, b)

    def mad(self, a, k, o):   # a*k + o
        return self.m('MULTIPLY_ADD', a, k, o)

    def clamp01(self, a):
        return self.m('ADD', a, 0.0, clamp=True)

    def ss(self, e0, e1, x):
        n = self.node('ShaderNodeMapRange', interpolation_type='SMOOTHSTEP')
        self.put(n.inputs[0], x); self.put(n.inputs[1], e0); self.put(n.inputs[2], e1)
        self.put(n.inputs[3], 0.0); self.put(n.inputs[4], 1.0)
        return n.outputs[0]

    def remap(self, x, a0, a1, b0, b1, clamp=True):
        n = self.node('ShaderNodeMapRange', clamp=clamp)
        self.put(n.inputs[0], x); self.put(n.inputs[1], a0); self.put(n.inputs[2], a1)
        self.put(n.inputs[3], b0); self.put(n.inputs[4], b1)
        return n.outputs[0]

    # ---- vector
    def v(self, op, a, b=(0, 0, 0), scale=1.0):
        n = self.node('ShaderNodeVectorMath', operation=op)
        self.put(n.inputs[0], a); self.put(n.inputs[1], b)
        if op == 'SCALE':
            self.put(n.inputs[3], scale)
        return n.outputs['Value'] if op in ('DOT_PRODUCT', 'LENGTH', 'DISTANCE') else n.outputs[0]

    def vec(self, x, y, z):
        n = self.node('ShaderNodeCombineXYZ')
        self.put(n.inputs[0], x); self.put(n.inputs[1], y); self.put(n.inputs[2], z)
        return n.outputs[0]

    def sep(self, v):
        n = self.node('ShaderNodeSeparateXYZ')
        self.put(n.inputs[0], v)
        return n.outputs[0], n.outputs[1], n.outputs[2]

    def vscale(self, v, s):
        if isinstance(s, (tuple, list)):
            return self.v('MULTIPLY', v, s)
        return self.v('SCALE', v, scale=s)

    def rgb(self, c):
        n = self.node('ShaderNodeRGB')
        n.outputs[0].default_value = tuple(c) + (1.0,)
        return n.outputs[0]

    # ---- colour
    def mix(self, a, b, fac, blend='MIX'):
        n = self.node('ShaderNodeMix', data_type='RGBA', blend_type=blend)
        self.put(n.inputs[0], fac); self.put(n.inputs[6], a); self.put(n.inputs[7], b)
        return n.outputs[2]

    def cmul(self, col, f):
        """colour * scalar (socket or float)."""
        return self.v('SCALE', col, scale=f)

    def tint(self, c, k):
        return tuple(max(0.0, x * k) for x in c)

    # ---- textures
    def noise(self, vec, scale=5.0, detail=4.0, rough=0.5, dist=0.0, w=None, color=False):
        n = self.node('ShaderNodeTexNoise')
        n.noise_dimensions = '3D'
        self.put(n.inputs['Vector'], vec)
        self.put(n.inputs['Scale'], scale); self.put(n.inputs['Detail'], detail)
        self.put(n.inputs['Roughness'], rough); self.put(n.inputs['Distortion'], dist)
        return n.outputs['Color'] if color else n.outputs['Fac']

    def voronoi(self, vec, scale=5.0, feature='F1', metric='EUCLIDEAN', rand=1.0, out='Distance'):
        n = self.node('ShaderNodeTexVoronoi', feature=feature, distance=metric)
        self.put(n.inputs['Vector'], vec); self.put(n.inputs['Scale'], scale)
        self.put(n.inputs['Randomness'], rand)
        return n.outputs[out]

    def wave(self, vec, scale=3.0, dist=4.0, detail=3.0, kind='BANDS', direction='X', profile='SIN'):
        n = self.node('ShaderNodeTexWave', wave_type=kind, bands_direction=direction, wave_profile=profile)
        self.put(n.inputs['Vector'], vec); self.put(n.inputs['Scale'], scale)
        self.put(n.inputs['Distortion'], dist); self.put(n.inputs['Detail'], detail)
        return n.outputs['Fac']


class Ctx:
    pass


def inputs(g):
    c = Ctx()
    ua = g.node('ShaderNodeUVMap', uv_map='pa').outputs[0]
    ub = g.node('ShaderNodeUVMap', uv_map='pb').outputs[0]
    ax, ay, _ = g.sep(ua)
    bx, by, _ = g.sep(ub)
    c.L = g.vec(ax, ay, bx)
    c.rnd = by
    tc = g.node('ShaderNodeTexCoord')
    c.pos = tc.outputs['Object']
    geo = g.node('ShaderNodeNewGeometry')
    c.nrm = geo.outputs['Normal']
    c.point = geo.outputs['Pointiness']
    c.px, c.py, c.pz = g.sep(c.pos)
    c.nx, c.ny, c.nz = g.sep(c.nrm)
    # per-part random offset vector (decorrelates patterns between parts)
    c.roff = g.vscale(g.vec(c.rnd, g.mul(c.rnd, 1.7), g.mul(c.rnd, 2.3)), 37.0)
    return c


# =====================================================================  kinds
def k_plain(g, c, C, p):
    n = g.noise(g.v('ADD', c.pos, c.roff), scale=p.get('nscale', 3.0), detail=3)
    f = g.remap(n, 0.3, 0.7, 1 - p.get('var', 0.07), 1 + p.get('var', 0.07))
    col = g.cmul(g.rgb(C), f)
    h = g.mul(n, 0.05)
    return col, h, 0.0


def k_paint(g, c, C, p):
    # painted wood: base colour, faint grain showing through, worn lighter edges
    Lw = g.v('ADD', g.vscale(c.L, (0.35, 6.0, 6.0)), c.roff)
    grain = g.noise(Lw, scale=2.0, detail=3, dist=1.0)
    lines = g.ss(0.45, 0.55, g.m('FRACT', g.mul(grain, 7.0)))
    f = g.add(0.95, g.mul(lines, 0.06))
    n = g.noise(c.pos, scale=6.0, detail=3)
    f = g.mul(f, g.remap(n, 0.3, 0.7, 0.95, 1.04))
    col = g.cmul(g.rgb(C), f)
    edge = g.ss(0.52, 0.62, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.25 + 0.05) for x in C)), g.mul(edge, 0.6))
    return col, g.mul(lines, 0.15), 0.0


def k_wood(g, c, C, p):
    s = p.get('gscale', 1.0)
    Lw = g.v('ADD', g.vscale(c.L, (0.22 * s, 3.2 * s, 3.2 * s)), c.roff)
    warpn = g.noise(Lw, scale=1.2, detail=2, color=True)
    Lw2 = g.v('ADD', Lw, g.vscale(warpn, 0.6))
    grain = g.noise(Lw2, scale=2.2, detail=6, rough=0.55)
    rings = g.m('FRACT', g.mul(grain, p.get('rings', 9.0)))
    lines = g.m('POWER', g.ss(0.0, 0.85, rings), 3.0)          # sharp dark late-wood lines
    fine = g.noise(g.vscale(c.L, (0.6 * s, 40.0 * s, 40.0 * s)), scale=1.0, detail=2)
    # per-plank tone (rand) and long soft streaks
    tone = g.remap(c.rnd, 0.0, 1.0, 1 - p.get('pvar', 0.14), 1 + p.get('pvar', 0.14))
    streak = g.noise(g.v('ADD', g.vscale(c.L, (0.15, 1.6, 1.6)), c.roff), scale=1.5, detail=2)
    f = g.mul(tone, g.remap(streak, 0.3, 0.7, 0.88, 1.1))
    f = g.mul(f, g.remap(fine, 0.3, 0.7, 0.94, 1.05))
    base = g.cmul(g.rgb(C), f)
    dark = g.cmul(g.rgb(C), g.mul(f, 0.62))
    col = g.mix(base, dark, g.mul(lines, p.get('line', 0.75)))
    # warm hue shift per plank
    col = g.mix(col, g.cmul(g.rgb((C[0] * 1.1, C[1] * 0.95, C[2] * 0.8)), f), g.mul(c.rnd, 0.35))
    # pale worn edges
    edge = g.ss(0.52, 0.64, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.3) for x in C)), g.mul(edge, p.get('wear', 0.35)))
    h = g.add(g.mul(lines, -0.25), g.mul(fine, 0.08))
    return col, h, 0.0


def k_bark(g, c, C, p):
    s = p.get('bscale', 1.0)
    Lb = g.v('ADD', g.vscale(c.L, (0.5 * s, 4.5 * s, 4.5 * s)), c.roff)
    warpn = g.noise(Lb, scale=1.0, detail=2, color=True)
    Lb2 = g.v('ADD', Lb, g.vscale(warpn, 0.5))
    cr = g.voronoi(Lb2, scale=1.4, feature='DISTANCE_TO_EDGE')
    crack = g.m('SUBTRACT', 1.0, g.ss(0.0, 0.16, cr))
    n = g.noise(g.vscale(c.pos, 2.5), scale=2.0, detail=4)
    f = g.remap(n, 0.3, 0.7, 0.82, 1.18)
    col = g.cmul(g.rgb(C), f)
    col = g.mix(col, g.rgb(g.tint(C, 0.32)), g.mul(crack, 0.85))
    # lichen / moss on top
    if p.get('moss', 0.0) > 0:
        mn = g.noise(g.vscale(c.pos, 1.2), scale=2.0, detail=3)
        mm = g.mul(g.ss(0.35, 0.8, c.nz), g.ss(0.48, 0.6, mn))
        col = g.mix(col, g.rgb(p.get('moss_col', lin((105, 130, 60)))), g.mul(mm, p['moss']))
    return col, g.mul(crack, -0.5), 0.0


def k_metal(g, c, C, p):
    br = g.noise(g.vscale(c.L, (0.4, 70.0, 70.0)), scale=1.0, detail=2)
    big = g.noise(g.v('ADD', c.pos, c.roff), scale=2.5, detail=3)
    f = g.mul(g.remap(br, 0.3, 0.7, 0.9, 1.08), g.remap(big, 0.3, 0.7, 0.92, 1.06))
    col = g.cmul(g.rgb(C), f)
    edge = g.ss(0.52, 0.62, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.45 + 0.04) for x in C)), g.mul(edge, 0.55))
    cav = g.ss(0.48, 0.38, c.point)
    col = g.mix(col, g.rgb(g.tint(C, 0.55)), g.mul(cav, 0.5))
    if p.get('tarnish', 0.0) > 0:
        tn = g.noise(g.vscale(c.pos, 3.0), scale=2.0, detail=4)
        col = g.mix(col, g.rgb(p.get('tarnish_col', g.tint(C, 0.6))), g.mul(g.ss(0.5, 0.7, tn), p['tarnish']))
    return col, g.mul(br, 0.03), 0.0


def k_stone(g, c, C, p):
    s = p.get('sscale', 1.0)
    P = g.vscale(c.pos, s)
    n1 = g.noise(P, scale=0.9, detail=6, rough=0.6)
    n2 = g.noise(P, scale=6.0, detail=3)
    cr = g.voronoi(g.v('ADD', P, g.vscale(g.noise(P, scale=0.8, detail=3, color=True), 1.6)), scale=0.9,
                   feature='DISTANCE_TO_EDGE')
    crn = g.noise(g.vscale(P, 2.0), scale=1.0, detail=2)
    crack = g.mul(g.m('SUBTRACT', 1.0, g.ss(0.0, 0.035, cr)), g.ss(0.42, 0.6, crn))
    f = g.mul(g.remap(n1, 0.25, 0.75, 0.72, 1.22), g.remap(n2, 0.3, 0.7, 0.92, 1.06))
    col = g.cmul(g.rgb(C), f)
    # warm/cool variation
    col = g.mix(col, g.cmul(g.rgb((C[0] * 1.08, C[1] * 1.0, C[2] * 0.88)), f), g.ss(0.4, 0.65, n1))
    col = g.mix(col, g.rgb(g.tint(C, 0.4)), g.mul(crack, p.get('crack', 0.6)))
    # speckles
    sp = g.voronoi(P, scale=14.0, out='Distance')
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.35) for x in C)), g.mul(g.ss(0.12, 0.04, sp), 0.35))
    edge = g.ss(0.53, 0.65, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.3) for x in C)), g.mul(edge, 0.3))
    if p.get('moss', 0.0) > 0:
        mn = g.noise(g.vscale(c.pos, 0.6), scale=1.5, detail=4)
        fine = g.noise(g.vscale(c.pos, 8.0), scale=1.0, detail=2)
        thr = p.get('moss_thr', 0.45)
        mm = g.mul(g.ss(thr, thr + 0.3, c.nz), g.ss(0.42, 0.55, g.add(mn, g.mul(fine, 0.15))))
        mc = p.get('moss_col', lin((105, 130, 60)))
        moss = g.mix(g.rgb(mc), g.rgb(tuple(x * 1.35 for x in mc)), fine)
        col = g.mix(col, moss, g.mul(mm, p['moss']))
    h = g.add(g.mul(n1, 0.4), g.mul(crack, -0.4))
    return col, h, 0.0


def k_leaf(g, c, C, p):
    """Foliage: clusters of small domed leaves with per-leaf hue jitter, sunlit tops, shaded undersides."""
    s = p.get('lscale', 1.0)
    P = g.v('ADD', g.vscale(c.pos, s), g.vscale(g.noise(g.vscale(c.pos, s), scale=1.5, color=True), 0.25))
    clus = g.sep(g.voronoi(P, scale=1.4, out='Color'))[0]
    leafP = g.vscale(P, 5.0)
    f1 = g.voronoi(leafP, scale=1.0, out='Distance')
    lc = g.sep(g.voronoi(leafP, scale=1.0, out='Color'))
    dome = g.sub(1.0, g.ss(0.05, 0.75, f1))
    f = g.mul(g.remap(clus, 0.0, 1.0, 0.85, 1.12), g.remap(dome, 0.0, 1.0, 0.72, 1.12))
    col = g.cmul(g.rgb(C), f)
    # per-leaf hue jitter: yellow-green <-> blue-green
    warm = g.cmul(g.rgb((C[0] * 1.5 + 0.02, C[1] * 1.08, C[2] * 0.6)), f)
    cool = g.cmul(g.rgb((C[0] * 0.7, C[1] * 0.95, C[2] * 1.25)), f)
    col = g.mix(col, warm, g.mul(g.ss(0.6, 1.0, lc[0]), 0.6))
    col = g.mix(col, cool, g.mul(g.ss(0.6, 1.0, lc[1]), 0.5))
    # sunlit tops yellower, undersides darker/bluer
    col = g.mix(col, g.cmul(g.rgb((C[0] * 1.4 + 0.03, C[1] * 1.22, C[2] * 0.7)), f), g.mul(g.ss(0.2, 0.95, c.nz), 0.45))
    col = g.mix(col, g.rgb((C[0] * 0.35, C[1] * 0.5, C[2] * 0.65)), g.mul(g.ss(-0.1, -0.8, c.nz), 0.6))
    return col, g.mul(dome, 0.5), 0.0


def k_pad(g, c, C, p):
    """Lily pad: radial veins from the stem point, speckles, darker yellowed rim."""
    x = g.sub(c.px, 0.15)
    y = c.py
    r = g.m('SQRT', g.add(g.mul(x, x), g.mul(y, y)))
    ang = g.m('ARCTAN2', y, x)
    v = g.m('ABSOLUTE', g.m('SINE', g.mul(ang, p.get('veins', 9.0))))
    veins = g.mul(g.ss(0.9, 1.0, v), g.ss(0.1, 0.4, r))
    n = g.noise(c.pos, scale=7.0, detail=4)
    col = g.cmul(g.rgb(C), g.remap(n, 0.3, 0.7, 0.85, 1.1))
    col = g.mix(col, g.rgb(tuple(min(1, x_ * 1.6 + 0.03) for x_ in C)), g.mul(veins, 0.5))
    rim = g.ss(1.4, 2.0, r)
    col = g.mix(col, g.rgb((C[0] * 1.6 + 0.05, C[1] * 0.9, C[2] * 0.4)), g.mul(rim, 0.45))
    sp = g.voronoi(c.pos, scale=9.0, out='Distance')
    col = g.mix(col, g.rgb(g.tint(C, 0.55)), g.mul(g.ss(0.12, 0.04, sp), 0.4))
    col = g.mix(col, g.rgb((C[0] * 0.4, C[1] * 0.45, C[2] * 0.5)), g.mul(g.ss(-0.2, -0.8, c.nz), 0.6))
    return col, g.mul(veins, 0.4), 0.0


def k_grass(g, c, C, p):
    st = g.noise(g.v('ADD', g.vscale(c.L, (0.4, 30.0, 30.0)), c.roff), scale=1.0, detail=2)
    f = g.mul(g.remap(st, 0.3, 0.7, 0.85, 1.12), g.remap(c.rnd, 0, 1, 0.88, 1.12))
    col = g.cmul(g.rgb(C), f)
    # lighter toward the tips (world height)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.4 + 0.03) for x in C)), g.mul(g.ss(0.0, 6.0, c.pz), 0.45))
    col = g.mix(col, g.rgb(g.tint(C, 0.5)), g.mul(g.ss(1.0, 0.0, c.pz), 0.5))
    return col, g.mul(st, 0.1), 0.0


def k_fabric(g, c, C, p):
    k = p.get('weave', 90.0)
    a = g.m('SINE', g.mul(g.sep(c.L)[0], k))
    b = g.m('SINE', g.mul(g.sep(c.L)[1], k))
    w = g.mul(g.add(g.mul(a, b), 1.0), 0.5)
    n = g.noise(g.v('ADD', c.pos, c.roff), scale=2.0, detail=3)
    f = g.mul(g.remap(w, 0, 1, 0.94, 1.03), g.remap(n, 0.3, 0.7, 0.93, 1.05))
    col = g.cmul(g.rgb(C), f)
    return col, g.mul(w, 0.08), 0.0


def k_rope(g, c, C, p):
    x, y, z = g.sep(c.pos)
    d = g.add(g.add(x, y), z)
    s = g.m('SINE', g.mul(d, p.get('freq', 45.0)))
    strands = g.ss(-0.6, 0.9, s)
    fib = g.noise(g.vscale(c.pos, 30.0), scale=1.0, detail=2)
    f = g.mul(g.remap(strands, 0, 1, 0.62, 1.08), g.remap(fib, 0.3, 0.7, 0.9, 1.08))
    col = g.cmul(g.rgb(C), f)
    return col, g.mul(strands, 0.3), 0.0


def k_cork(g, c, C, p):
    P = g.vscale(c.pos, p.get('cscale', 1.0))
    pits = g.voronoi(P, scale=60.0)
    n = g.noise(P, scale=25.0, detail=4)
    big = g.noise(P, scale=6.0, detail=2)
    f = g.mul(g.remap(n, 0.3, 0.7, 0.85, 1.12), g.remap(big, 0.3, 0.7, 0.92, 1.06))
    col = g.cmul(g.rgb(C), f)
    col = g.mix(col, g.rgb(g.tint(C, 0.45)), g.mul(g.ss(0.22, 0.06, pits), 0.8))
    # rings between cork discs
    ax = g.sep(c.L)[0]
    ring = g.ss(0.9, 1.0, g.m('FRACT', g.mul(ax, p.get('rings', 9.0))))
    col = g.mix(col, g.rgb(g.tint(C, 0.7)), g.mul(ring, 0.5))
    return col, g.add(g.mul(g.ss(0.22, 0.06, pits), -0.3), g.mul(ring, -0.2)), 0.0


def k_rubber(g, c, C, p):
    P = g.vscale(c.pos, p.get('cscale', 1.0))
    n = g.noise(P, scale=80.0, detail=2)
    f = g.remap(n, 0.3, 0.7, 0.88, 1.1)
    col = g.cmul(g.rgb(C), f)
    # grip ridges around the axis
    ax = g.sep(c.L)[0]
    rid = g.ss(0.6, 0.9, g.m('SINE', g.mul(ax, p.get('ridges', 70.0))))
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.5 + 0.03) for x in C)), g.mul(rid, 0.35))
    return col, g.mul(rid, 0.3), 0.0


def k_carbon(g, c, C, p):
    ax, ay, az = g.sep(c.L)
    ang = g.m('ARCTAN2', az, ay)
    k = p.get('weave', 30.0)
    u = g.mul(ax, k)
    v = g.mul(ang, p.get('around', 6.0) / math.pi)
    t1 = g.m('FLOOR', g.add(u, v))
    t2 = g.m('FLOOR', g.sub(u, v))
    chk = g.m('MODULO', g.m('ABSOLUTE', g.add(t1, t2)), 2.0)
    fu = g.m('FRACT', g.add(u, v))
    fv = g.m('FRACT', g.sub(u, v))
    sheen = g.mix(g.rgb((0.0, 0.0, 0.0)), g.rgb((1.0, 1.0, 1.0)), g.m('SINE', g.mul(fu, math.pi)))
    s1 = g.m('SINE', g.mul(fu, math.pi))
    s2 = g.m('SINE', g.mul(fv, math.pi))
    sel = g.mix(g.rgb((0, 0, 0)), g.rgb((1, 1, 1)), chk)
    sx = g.sep(sel)[0]
    s = g.add(g.mul(s1, sx), g.mul(s2, g.sub(1.0, sx)))
    col = g.mix(g.rgb(C), g.rgb(tuple(min(1, x * 2.6 + 0.03) for x in C)), g.mul(s, 0.8))
    return col, g.mul(s, 0.05), 0.0


def k_glow(g, c, C, p):
    n = g.noise(c.pos, scale=p.get('nscale', 3.0), detail=3)
    f = g.remap(n, 0.3, 0.7, 0.92, 1.06)
    col = g.cmul(g.rgb(C), f)
    hot = g.rgb(tuple(min(1.0, x * 1.15 + 0.08) for x in C))
    col = g.mix(col, hot, g.ss(0.5, 0.7, n))
    if p.get('rings'):
        r = g.m('SQRT', g.add(g.mul(c.px, c.px), g.mul(c.py, c.py)))
        rg = g.m('SINE', g.mul(r, p['rings'] * 6.2832))
        col = g.cmul(col, g.remap(rg, -1, 1, 0.86, 1.04))
        col = g.mix(col, g.rgb((1.0, 1.0, 0.92)), g.mul(g.ss(0.5, 0.0, r), 0.6))
    return col, None, 1.0


def k_ice(g, c, C, p):
    n = g.noise(c.pos, scale=3.0, detail=5, dist=0.8)
    st = g.noise(g.vscale(c.pos, (1.0, 1.0, 6.0)), scale=4.0, detail=2)
    f = g.remap(n, 0.3, 0.7, 0.9, 1.05)
    col = g.cmul(g.rgb(C), f)
    col = g.mix(col, g.rgb((1.0, 1.0, 1.0)), g.mul(g.ss(0.58, 0.75, st), 0.6))
    return col, g.mul(n, 0.2), 0.0


def k_bone(g, c, C, p):
    ax = g.sep(c.L)[0]
    st = g.noise(g.vscale(c.L, (1.0, 18.0, 18.0)), scale=1.0, detail=3)
    f = g.remap(st, 0.3, 0.7, 0.9, 1.06)
    col = g.cmul(g.rgb(C), f)
    # stained near the root / cavities
    cav = g.ss(0.5, 0.42, c.point)
    col = g.mix(col, g.rgb((C[0] * 0.65, C[1] * 0.55, C[2] * 0.35)), g.mul(cav, 0.6))
    edge = g.ss(0.52, 0.62, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.12 + 0.02) for x in C)), edge)
    return col, g.mul(st, 0.1), 0.0


def k_gloss(g, c, C, p):
    # smooth lacquer / fibreglass: faint long fibres, soft value drift
    st = g.noise(g.v('ADD', g.vscale(c.L, (0.3, 50.0, 50.0)), c.roff), scale=1.0, detail=2)
    big = g.noise(g.v('ADD', c.pos, c.roff), scale=1.5, detail=2)
    f = g.mul(g.remap(st, 0.3, 0.7, 0.95, 1.04), g.remap(big, 0.3, 0.7, 0.95, 1.04))
    col = g.cmul(g.rgb(C), f)
    edge = g.ss(0.52, 0.62, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.2 + 0.04) for x in C)), g.mul(edge, 0.5))
    return col, None, 0.0


def k_thread(g, c, C, p):
    # tight thread wrap: fine rings around the long axis
    ax = g.sep(c.L)[0]
    r = g.m('SINE', g.mul(ax, p.get('freq', 900.0)))
    f = g.remap(r, -1, 1, 0.78, 1.1)
    col = g.cmul(g.rgb(C), f)
    edge = g.ss(0.52, 0.62, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.3 + 0.03) for x in C)), g.mul(edge, 0.4))
    return col, g.mul(r, 0.1), 0.0


def k_leather(g, c, C, p):
    P = g.vscale(c.pos, p.get('lscale', 1.0))
    n = g.noise(P, scale=40.0, detail=5, rough=0.6)
    cell = g.voronoi(P, scale=90.0, feature='DISTANCE_TO_EDGE')
    big = g.noise(P, scale=5.0, detail=2)
    f = g.mul(g.remap(n, 0.3, 0.7, 0.85, 1.12), g.remap(big, 0.3, 0.7, 0.9, 1.1))
    col = g.cmul(g.rgb(C), f)
    col = g.mix(col, g.rgb(g.tint(C, 0.6)), g.mul(g.ss(0.05, 0.0, cell), 0.5))
    edge = g.ss(0.52, 0.62, c.point)
    col = g.mix(col, g.rgb(tuple(min(1, x * 1.35 + 0.03) for x in C)), g.mul(edge, 0.5))
    return col, g.mul(n, 0.2), 0.0


def k_skin(g, c, C, p):
    # organic skin: bumpy cells with dark crevices, darker back / lighter belly, optional spots
    sc = p.get('cell', 30.0)
    P = g.v('ADD', c.pos, g.vscale(g.noise(c.pos, scale=p.get('warp_s', 8.0), color=True), p.get('warp', 0.02)))
    f1 = g.voronoi(P, scale=sc, out='Distance')
    edge = g.voronoi(P, scale=sc, feature='DISTANCE_TO_EDGE')
    cc = g.sep(g.voronoi(P, scale=sc, out='Color'))[0]
    bump = g.sub(1.0, g.ss(0.0, 0.7, f1))
    n = g.noise(c.pos, scale=p.get('nscale', 3.0), detail=4)
    f = g.mul(g.remap(cc, 0, 1, 0.88, 1.1), g.remap(n, 0.3, 0.7, 0.82, 1.15))
    col = g.cmul(g.rgb(C), f)
    hi = p.get('hi', tuple(min(1, x * 1.6 + 0.02) for x in C))
    col = g.mix(col, g.rgb(hi), g.mul(g.ss(0.5, 1.0, bump), p.get('bump_light', 0.35)))
    col = g.mix(col, g.rgb(g.tint(C, 0.35)), g.mul(g.ss(0.08, 0.0, edge), p.get('crevice', 0.6)))
    if 'belly' in p:
        col = g.mix(col, g.rgb(p['belly']), g.mul(g.ss(0.0, -0.8, c.nz), p.get('belly_amt', 0.6)))
    if 'back' in p:
        col = g.mix(col, g.rgb(p['back']), g.mul(g.ss(0.2, 0.9, c.nz), p.get('back_amt', 0.5)))
    if 'spot' in p:
        sp = g.voronoi(g.vscale(c.pos, p.get('spot_s', 1.0)), scale=3.0, out='Distance')
        col = g.mix(col, g.rgb(p['spot']), g.mul(g.ss(0.22, 0.12, sp), p.get('spot_amt', 0.7)))
    cav = g.ss(0.49, 0.4, c.point)
    col = g.mix(col, g.rgb(g.tint(C, 0.3)), g.mul(cav, 0.5))
    return col, g.add(g.mul(bump, 0.5), g.mul(n, 0.3)), 0.0


def k_endgrain(g, c, C, p):
    # sawn end of a log/post: concentric growth rings around the part's own axis + radial cracks
    ax, ay, az = g.sep(c.L)
    r = g.m('SQRT', g.add(g.mul(ax, ax), g.mul(ay, ay)))
    wob = g.noise(c.L, scale=p.get('wob_s', 2.0), detail=2)
    rings = g.m('FRACT', g.mul(g.add(r, g.mul(wob, 0.15)), p.get('rings', 9.0)))
    lines = g.ss(0.75, 1.0, rings)
    ang = g.m('ARCTAN2', ay, ax)
    crack = g.ss(0.93, 1.0, g.noise(g.vec(g.mul(ang, 3.0), 0.0, 0.0), scale=4.0, detail=1))
    col = g.cmul(g.rgb(C), g.remap(r, 0.0, p.get('rmax', 1.0), 1.12, 0.9))
    col = g.mix(col, g.rgb(g.tint(C, 0.6)), g.mul(lines, 0.6))
    col = g.mix(col, g.rgb(g.tint(C, 0.35)), g.mul(crack, 0.7))
    return col, g.mul(lines, -0.2), 0.0


def k_embers(g, c, C, p):
    # charcoal lumps with glowing orange cracks (cracks go into the glow mask)
    P = g.vscale(c.pos, p.get('escale', 1.0))
    cr = g.voronoi(g.v('ADD', P, g.vscale(g.noise(P, scale=2.0, color=True), 0.3)), scale=3.0,
                   feature='DISTANCE_TO_EDGE')
    hot = g.m('SUBTRACT', 1.0, g.ss(0.0, 0.07, cr))
    n = g.noise(P, scale=6.0, detail=3)
    base = g.cmul(g.rgb((0.02, 0.018, 0.018)), g.remap(n, 0.3, 0.7, 0.7, 1.4))
    glowc = g.mix(g.rgb((1.0, 0.25, 0.02)), g.rgb((1.0, 0.75, 0.2)), g.ss(0.5, 1.0, hot))
    col = g.mix(base, glowc, hot)
    return col, g.mul(hot, -0.3), hot


KINDS = dict(pad=k_pad, embers=k_embers, endgrain=k_endgrain, skin=k_skin, gloss=k_gloss, thread=k_thread, leather=k_leather, plain=k_plain, paint=k_paint, wood=k_wood, bark=k_bark, metal=k_metal, stone=k_stone, leaf=k_leaf,
             grass=k_grass, fabric=k_fabric, rope=k_rope, cork=k_cork, rubber=k_rubber, carbon=k_carbon,
             glow=k_glow, ice=k_ice, bone=k_bone)

DEFAULT_KIND = {
    'wood': 'wood', 'wood_light': 'wood', 'wood_dark': 'wood', 'brown': 'wood',
    'bark': 'bark',
    'steel': 'metal', 'chrome': 'metal', 'brass': 'metal', 'gold': 'metal', 'copper': 'metal',
    'dark_gray': 'metal', 'rust': 'metal',
    'gray': 'stone', 'light_gray': 'stone',
    'green': 'leaf', 'dark_green': 'leaf', 'forest': 'leaf', 'lime': 'leaf', 'moss': 'leaf', 'olive': 'leaf',
    'glow_yellow': 'glow', 'glow_cyan': 'glow', 'glow_orange': 'glow', 'glow_red': 'glow',
    'ice': 'ice', 'bone': 'bone',
}

# ---------------------------------------------------------------- material factory
BESPOKE = {}   # name -> fn(g, c, C, p) registered by build scripts for unusual colours


def proc_material(name, colname, rgb, kind, params, grad=None):
    """One bake material: procedural colour -> Principled base colour, glow mask -> emission."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    g = G(m)
    c = inputs(g)
    C = lin(rgb) if rgb is not None else (0.5, 0.5, 0.5)
    fn = BESPOKE.get(kind) or KINDS[kind]
    col, h, glow = fn(g, c, C, params)
    if grad:   # (zmin, zmax, low_factor): darken toward the bottom of the asset
        z0, z1, lo = grad
        col = g.cmul(col, g.remap(c.pz, z0, z1, lo, 1.0))
    bsdf = g.node('ShaderNodeBsdfPrincipled')
    g.put(bsdf.inputs['Base Color'], col)
    g.put(bsdf.inputs['Roughness'], 0.6)
    if isinstance(glow, bpy.types.NodeSocket):
        g.put(bsdf.inputs['Emission Color'], g.vec(glow, glow, glow))
    else:
        g.put(bsdf.inputs['Emission Color'], (glow, glow, glow, 1.0))
    g.put(bsdf.inputs['Emission Strength'], 1.0)
    if h is not None:
        b = g.node('ShaderNodeBump')
        g.put(b.inputs['Strength'], params.get('bump', 0.35))
        g.put(b.inputs['Distance'], params.get('bump_dist', 0.02))
        g.put(b.inputs['Height'], h)
        g.Lk.new(b.outputs['Normal'], bsdf.inputs['Normal'])
    out = g.node('ShaderNodeOutputMaterial')
    g.Lk.new(bsdf.outputs[0], out.inputs[0])
    return m
