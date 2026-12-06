"""HD pass pipeline (asset_spec_hd.md).  Builds on lib.py / vparts.py.

Builders still create parts with palette colour names (lib.from_bm writes the palette cell into
the UVs).  hd_finalize():
  1. joins all parts into ONE mesh; every face remembers its palette colour (-> material slot)
     and a per-part random value (face attribute 'prt', used for per-plank / per-rock tone variation)
  2. one procedural material per used colour, built from a STYLE (wood / rock / metal / skin /
     glow / crystal / speckle / plain ...), optional bump -> tangent-space normal map
  3. Smart-UV unwraps (non-overlapping, margin), bakes DIFFUSE colour, bakes AO, multiplies
     AO in (numpy), optional normal bake
  4. replaces everything by a single Principled material with the embedded baked texture(s)
GLB export then embeds the PNGs.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vparts import *
import numpy as np

GROUP = WORLD                     # overridden by story builds (set_group)
TEXDIR = None


def set_group(path):
    """Point exports/textures at another asset group folder (e.g. assets/story)."""
    global GROUP
    import lib, vparts
    GROUP = path
    lib.WORLD = path
    vparts.EXTRA_PATH = path + '/src/extra_notes.json'
    globals()['EXTRA_PATH'] = vparts.EXTRA_PATH


def note(name, **kw):
    import vparts
    ex = json.load(open(vparts.EXTRA_PATH)) if os.path.exists(vparts.EXTRA_PATH) else {}
    ex.setdefault(name, {}).update(kw)
    json.dump(ex, open(vparts.EXTRA_PATH, 'w'), indent=1)


def srgb2lin(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def lin(name_or_rgb, k=1.0):
    rgb = PAL[name_or_rgb]['rgb'] if isinstance(name_or_rgb, str) else name_or_rgb
    return tuple(min(1.0, srgb2lin(v) * k) for v in rgb) + (1.0,)


# ----------------------------------------------------------------------------------- geometry helpers
def sm(o, lv=1):
    """Catmull-Clark subdivision (organic parts)."""
    return subsurf(o, lv)


def bev(o, w, seg=2, angle=30):
    """Angle-limited bevel on a part (hard surfaces)."""
    m = o.modifiers.new('bev', 'BEVEL')
    m.width = w
    m.segments = seg
    m.limit_method = 'ANGLE'
    m.angle_limit = D(angle)
    m.profile = 0.5
    m.use_clamp_overlap = True
    return apply_mods(o)


def rbox(sx, sy, sz, loc=(0, 0, 0), color='white', rot=(0, 0, 0), r=None, seg=2):
    """Box with every edge bevelled (hard surface)."""
    r = min(sx, sy, sz) * 0.12 if r is None else r
    return box(sx, sy, sz, loc=loc, color=color, rot=rot, bevel=r, bseg=seg)


def rcyl(r1, depth, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=24, r2=None, bv=None, bseg=2):
    bv = min(r1, depth) * 0.12 if bv is None else bv
    return cyl(r1, depth, loc=loc, color=color, rot=rot, seg=seg, r2=r2, bevel=bv, bseg=bseg)


def symmetrize_bbox(objs):
    """For assets whose origin is fixed (not the bbox centre): nudge the single extreme vertex on the 'short'
    side of each axis outward so the bbox becomes symmetric about the origin (moves < a few hundredths)."""
    for ax in range(3):
        vs = [(o, v) for o in objs for v in o.data.vertices]
        hi = max(vs, key=lambda t: t[1].co[ax])
        lo = min(vs, key=lambda t: t[1].co[ax])
        a, b_ = hi[1].co[ax], -lo[1].co[ax]
        if a < b_:
            hi[1].co[ax] = b_
        else:
            lo[1].co[ax] = -a
    for o in objs:
        o.data.update()


# ----------------------------------------------------------------------------------- node helpers
class NB:
    def __init__(self, mat):
        self.nt = mat.node_tree
        self.N = self.nt.nodes
        self.L = self.nt.links

    def n(self, typ, **kw):
        node = self.N.new(typ)
        for k, v in kw.items():
            if k.startswith('i_'):
                key = k[2:]
                key = int(key) if key.isdigit() else key.replace('__', ' ')
                node.inputs[key].default_value = v
            else:
                setattr(node, k, v)
        return node

    def link(self, a, b):
        self.L.new(a, b)

    def math(self, op, a, b=None, clamp=False):
        m = self.n('ShaderNodeMath', operation=op, use_clamp=clamp)
        for i, x in enumerate((a, b)):
            if x is None:
                continue
            if isinstance(x, (int, float)):
                m.inputs[i].default_value = x
            else:
                self.link(x, m.inputs[i])
        return m.outputs[0]

    def mix(self, fac, a, b, blend='MIX'):
        m = self.n('ShaderNodeMix', data_type='RGBA', blend_type=blend)
        for sock, x in ((m.inputs[0], fac), (m.inputs[6], a), (m.inputs[7], b)):
            if isinstance(x, (int, float)):
                sock.default_value = x
            elif isinstance(x, tuple):
                sock.default_value = x
            else:
                self.link(x, sock)
        return m.outputs[2]

    def vmath(self, op, a, b=None):
        m = self.n('ShaderNodeVectorMath', operation=op)
        for i, x in enumerate((a, b)):
            if x is None:
                continue
            if isinstance(x, (tuple, list)):
                m.inputs[i].default_value = x
            else:
                self.link(x, m.inputs[i])
        return m.outputs[0] if op not in ('LENGTH', 'DOT_PRODUCT', 'DISTANCE') else m.outputs[1]

    def sep(self, v):
        s = self.n('ShaderNodeSeparateXYZ')
        self.link(v, s.inputs[0])
        return s.outputs

    def comb(self, x, y, z):
        c = self.n('ShaderNodeCombineXYZ')
        for i, v in enumerate((x, y, z)):
            if isinstance(v, (int, float)):
                c.inputs[i].default_value = v
            else:
                self.link(v, c.inputs[i])
        return c.outputs[0]

    def noise(self, vec, scale=5.0, detail=4.0, rough=0.55, dist=0.0):
        t = self.n('ShaderNodeTexNoise', i_Scale=scale, i_Detail=detail, i_Roughness=rough, i_Distortion=dist)
        self.link(vec, t.inputs['Vector'])
        return t.outputs['Fac']

    def voronoi(self, vec, scale=5.0, feature='F1', rnd=1.0, out='Distance'):
        t = self.n('ShaderNodeTexVoronoi', feature=feature, i_Scale=scale, i_Randomness=rnd)
        self.link(vec, t.inputs['Vector'])
        return t.outputs[out]

    def wave(self, vec, scale=3.0, dist=4.0, detail=2.0, wtype='BANDS', axis='X', profile='SIN'):
        t = self.n('ShaderNodeTexWave', wave_type=wtype, bands_direction=axis, wave_profile=profile,
                   i_Scale=scale, i_Distortion=dist, i_Detail=detail)
        self.link(vec, t.inputs['Vector'])
        return t.outputs['Fac']

    def ramp(self, fac, stops):
        r = self.n('ShaderNodeValToRGB')
        cr = r.color_ramp
        cr.elements[0].position = stops[0][0]; cr.elements[0].color = stops[0][1]
        cr.elements[1].position = stops[-1][0]; cr.elements[1].color = stops[-1][1]
        for p, c in stops[1:-1]:
            e = cr.elements.new(p); e.color = c
        self.link(fac, r.inputs[0])
        return r.outputs[0]

    def maprange(self, x, a, b, c=0.0, d=1.0, clamp=True):
        m = self.n('ShaderNodeMapRange', clamp=clamp)
        m.inputs[1].default_value = a; m.inputs[2].default_value = b
        m.inputs[3].default_value = c; m.inputs[4].default_value = d
        self.link(x, m.inputs[0])
        return m.outputs[0]

    def scale_v(self, v, s):
        return self.vmath('MULTIPLY', v, s)


def shade(c, k):
    return tuple(min(1.0, x * k) for x in c[:3]) + (1.0,)


def tint(c, t, f):
    return tuple(a * (1 - f) + b * f for a, b in zip(c[:3], t[:3])) + (1.0,)


# ----------------------------------------------------------------------------------- styles
# A style returns (color_socket, height_socket_or_None).  ctx: dict(P=pos, N=normal, prt=float socket,
# bmin, bmax, base=linear rgba, params)

def st_plain(b, ctx, var=0.08, ns=6.0, amp=0.07, **_):
    base = ctx['base']
    n1 = b.noise(ctx['P'], scale=ns, detail=3)
    c = b.mix(b.maprange(n1, 0.3, 0.7), shade(base, 1 - amp), shade(base, 1 + amp))
    if var:
        f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
        c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    return c, None


def _axis_t(b, ctx, axis='z', lo=None, hi=None):
    """0..1 along an axis.  lo/hi: absolute coords, or fractions of the bbox when given as 'f0.3' strings."""
    if axis == 'r':      # distance from the object origin
        d = b.vmath('LENGTH', ctx['P'])
        return b.maprange(d, lo, hi)
    if axis == 'rxy':    # distance from the Z axis
        s = b.sep(ctx['P'])
        d = b.vmath('LENGTH', b.comb(s[0], s[1], 0.0))
        return b.maprange(d, lo, hi)
    s = b.sep(ctx['P'])
    i = 'xyz'.index(axis)
    def val(x, dflt):
        if x is None:
            return dflt
        if isinstance(x, str):
            f = float(x[1:])
            return ctx['bmin'][i] + f * (ctx['bmax'][i] - ctx['bmin'][i])
        return x
    a = val(lo, ctx['bmin'][i])
    z = val(hi, ctx['bmax'][i])
    return b.maprange(s[i], a, z)


def st_grad(b, ctx, axis='z', lo=None, hi=None, c0=None, c1=None, k0=0.7, k1=1.15, ns=5.0, amp=0.05, var=0.0, **_):
    base = ctx['base']
    t = _axis_t(b, ctx, axis, lo, hi)
    A = c0 if c0 else shade(base, k0)
    B = c1 if c1 else shade(base, k1)
    c = b.mix(t, A, B)
    n1 = b.noise(ctx['P'], scale=ns, detail=3)
    c = b.mix(1.0, c, b.comb(*(b.maprange(n1, 0.3, 0.7, 1 - amp, 1 + amp),) * 3), 'MULTIPLY')
    if var:
        f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
        c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    return c, None


def st_wood(b, ctx, grain='x', scale=1.0, var=0.12, dark=0.7, light=1.12, knots=True, bump=0.6, density=1.2,
            hue=0.012, fibre=0.25, knot_k=0.85, **_):
    """Wood: distorted wave bands running ALONG the grain axis, fine fibre streaks, per-part (plank) tone
    variation (value + tiny hue shift), occasional dark knots."""
    base = ctx['base']
    P = ctx['P']
    s = b.sep(P)
    if grain in ('radial', 'ring'):
        r = b.vmath('LENGTH', b.comb(s[0], s[1], 0.0))
        th = b.math('ARCTAN2', s[1], s[0])
        arc = b.math('MULTIPLY', th, r)
        A, L = (arc, r) if grain == 'radial' else (r, arc)
        A = b.math('ADD', A, b.math('MULTIPLY', s[2], 0.7))
        O = s[2]
    else:
        i = 'xyz'.index(grain)
        L = s[i]
        o1, o2 = [s[j] for j in range(3) if j != i]
        A = b.math('ADD', o1, o2)
        O = b.math('SUBTRACT', o1, o2)
    off = b.math('MULTIPLY', ctx['prt'], 53.0)
    V = b.comb(b.math('MULTIPLY', A, density * scale), b.math('ADD', b.math('MULTIPLY', L, 0.35 * scale), off),
               b.math('MULTIPLY', O, density * scale))
    g = b.wave(V, scale=1.0, dist=4.0, detail=3.0, axis='X')
    fib = b.noise(b.comb(b.math('MULTIPLY', A, 12.0 * scale), b.math('MULTIPLY', L, 0.8 * scale),
                         b.math('MULTIPLY', O, 12.0 * scale)), scale=1.0, detail=2)
    t = b.math('ADD', b.math('MULTIPLY', g, 1 - fibre), b.math('MULTIPLY', fib, fibre))
    c = b.ramp(t, [(0.0, shade(base, dark)), (0.35, shade(base, 0.92)), (0.6, base), (1.0, shade(base, light))])
    if knots:
        kn = b.voronoi(b.comb(A, b.math('MULTIPLY', L, 0.4), O), scale=0.5 * scale)
        km = b.maprange(kn, 0.07, 0.02)
        c = b.mix(b.math('MULTIPLY', km, knot_k), c, shade(base, 0.45))
    f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
    hs = b.n('ShaderNodeHueSaturation')
    b.link(c, hs.inputs['Color'])
    b.link(b.maprange(ctx['prt'], 0, 1, 0.5 - hue, 0.5 + hue), hs.inputs['Hue'])
    b.link(f, hs.inputs['Value'])
    h = b.math('MULTIPLY', t, bump)
    return hs.outputs[0], h


def st_rock(b, ctx, moss=None, moss_thr=0.55, dark=0.62, light=1.25, ns=0.45, var=0.1, speck=True, bump=1.0,
            moss_col=None, strata=0.0, cracks=None, crack_scale=1.5, crack_w=0.05, **_):
    base = ctx['base']
    P = ctx['P']
    n1 = b.noise(P, scale=ns, detail=6, rough=0.6)
    n2 = b.noise(P, scale=ns * 5, detail=4, rough=0.5)
    t = b.math('ADD', b.math('MULTIPLY', n1, 0.65), b.math('MULTIPLY', n2, 0.35))
    c = b.ramp(t, [(0.3, shade(base, dark)), (0.5, base), (0.7, shade(base, light))])
    if strata:
        s = b.sep(P)
        w = b.wave(P, scale=strata, dist=3.0, axis='Z', detail=3)
        c = b.mix(b.math('MULTIPLY', w, 0.25), c, shade(base, 0.6))
    if speck:
        vv = b.voronoi(P, scale=ns * 22)
        c = b.mix(b.maprange(vv, 0.12, 0.0), c, shade(base, 1.5))
    if var:
        f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
        c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    h = b.math('MULTIPLY', t, bump)
    if cracks:
        e = b.n('ShaderNodeTexVoronoi', feature='DISTANCE_TO_EDGE', i_Scale=crack_scale)
        wv = b.vmath('ADD', P, b.vmath('MULTIPLY', b.n('ShaderNodeTexNoise', i_Scale=1.5).outputs['Color'], (0.4, 0.4, 0.4)))
        b.link(wv, e.inputs['Vector'])
        cm = b.maprange(e.outputs['Distance'], crack_w, crack_w * 0.3)
        c = b.mix(cm, c, cracks)
    if moss:
        mc = moss_col or lin(moss)
        nz = b.sep(ctx['N'])[2]
        mn = b.noise(P, scale=ns * 3, detail=4)
        m = b.maprange(b.math('ADD', nz, b.math('MULTIPLY', b.math('SUBTRACT', mn, 0.5), 0.9)), moss_thr, moss_thr + 0.12)
        mtex = b.mix(b.maprange(b.noise(P, scale=ns * 12, detail=3), 0.3, 0.7), shade(mc, 0.75), shade(mc, 1.2))
        c = b.mix(m, c, mtex)
        h = b.math('ADD', h, b.math('MULTIPLY', m, 0.3 * bump))
    return c, h


def st_metal(b, ctx, axis='z', streak=40.0, rust=0.0, rust_col='rust', amp=0.1, var=0.0, **_):
    base = ctx['base']
    k = {'x': (1, streak, streak), 'y': (streak, 1, streak), 'z': (streak, streak, 1)}[axis]
    v = b.vmath('MULTIPLY', ctx['P'], (k[0] * 0.3, k[1] * 0.3, k[2] * 0.3))
    s = b.noise(v, scale=1.0, detail=3)
    c = b.mix(b.maprange(s, 0.35, 0.65), shade(base, 1 - amp), shade(base, 1 + amp))
    if rust:
        rn = b.noise(ctx['P'], scale=3.0, detail=6)
        m = b.maprange(rn, 0.62 - rust * 0.25, 0.7 - rust * 0.25)
        c = b.mix(m, c, b.mix(b.noise(ctx['P'], scale=20.0), lin(rust_col, 0.7), lin(rust_col, 1.2)))
    if var:
        f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
        c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    return c, b.math('MULTIPLY', s, 0.15)


def st_skin(b, ctx, axis='z', back=None, belly=None, k_back=0.7, k_belly=1.25, spots=None, spot_scale=3.0,
            spot_amt=0.0, ns=3.0, lo=None, hi=None, var=0.0, front_light=0.0, **_):
    """Creature skin: back-dark -> belly-light gradient (by normal or by height), noise mottling, spots."""
    base = ctx['base']
    if axis == 'normal':
        t = b.maprange(b.sep(ctx['N'])[2], -0.8, 0.8)
    elif axis == 'absnz':      # 1 on top/bottom, 0 around the equator (donut dough band)
        t = b.maprange(b.math('ABSOLUTE', b.sep(ctx['N'])[2]), 0.15, 0.7)
    elif axis == 'nfront':     # lighter where the surface faces -Y (front)
        t = b.maprange(b.sep(ctx['N'])[1], 0.6, -0.8)
    else:
        t = _axis_t(b, ctx, axis, lo, hi)
    A = back if back else shade(base, k_back)
    B = belly if belly else shade(base, k_belly)
    c = b.mix(t, A, B) if axis == 'nfront' else b.mix(t, B, A)
    n = b.noise(ctx['P'], scale=ns, detail=5)
    c = b.mix(1.0, c, b.comb(*(b.maprange(n, 0.3, 0.7, 0.88, 1.1),) * 3), 'MULTIPLY')
    if spots:
        v = b.voronoi(ctx['P'], scale=spot_scale)
        m = b.maprange(v, 0.22 + spot_amt, 0.12 + spot_amt)
        c = b.mix(m, c, spots)
    if var:
        f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
        c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    return c, b.math('MULTIPLY', n, 0.2)


def st_glow(b, ctx, emit=True, core=1.0, axis=None, lo=None, hi=None, white=0.35, **_):
    """Bright, saturated glow paint, with a whiter hot core (by height if axis, else noise)."""
    base = ctx['base']
    hot = tint(base, (1, 1, 1), white)
    if axis:
        t = _axis_t(b, ctx, axis, lo, hi)
    else:
        t = b.maprange(b.noise(ctx['P'], scale=4.0, detail=2), 0.35, 0.65)
    return b.mix(t, shade(base, 1.0), hot), None


def st_crystal(b, ctx, axis='z', lo=None, hi=None, k0=0.45, k1=1.25, white=0.45, **_):
    """Gem: dark saturated root -> bright tip, inner streaks."""
    base = ctx['base']
    t = _axis_t(b, ctx, axis, lo, hi)
    n = b.noise(b.vmath('MULTIPLY', ctx['P'], (3, 3, 0.6)), scale=2.0, detail=3)
    t2 = b.math('ADD', t, b.math('MULTIPLY', b.math('SUBTRACT', n, 0.5), 0.35), clamp=True)
    c = b.ramp(t2, [(0.0, shade(base, k0)), (0.55, base), (0.85, shade(base, k1)), (1.0, tint(base, (1, 1, 1), white))])
    return c, None


def st_speckle(b, ctx, scale=12.0, dots=None, dot_amt=0.08, amp=0.1, ns=4.0, var=0.0, edge=None, axis=None,
               lo=None, hi=None, c0=None, c1=None, **_):
    """Food / porous surfaces: mottled base (optionally a gradient c0->c1 along axis) + voronoi dots."""
    base = ctx['base']
    n = b.noise(ctx['P'], scale=ns, detail=4)
    if axis:
        t = _axis_t(b, ctx, axis, lo, hi)
        g = b.mix(t, c0 or base, c1 or base)
        c = b.mix(1.0, g, b.comb(*(b.maprange(n, 0.3, 0.7, 1 - amp, 1 + amp),) * 3), 'MULTIPLY')
    else:
        c = b.mix(b.maprange(n, 0.3, 0.7), shade(base, 1 - amp), shade(base, 1 + amp))
    v = b.voronoi(ctx['P'], scale=scale)
    m = b.maprange(v, dot_amt + 0.05, dot_amt)
    c = b.mix(m, c, dots or shade(base, 0.6))
    if var:
        f = b.maprange(ctx['prt'], 0, 1, 1 - var, 1 + var)
        c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    return c, b.math('MULTIPLY', b.math('ADD', n, m), 0.25)


def st_fabric(b, ctx, scale=60.0, amp=0.08, **_):
    """Knit: fine ribbing along Z + soft noise."""
    base = ctx['base']
    w = b.wave(ctx['P'], scale=scale, dist=0.5, axis='X', detail=0)
    n = b.noise(ctx['P'], scale=8.0, detail=3)
    k = b.math('ADD', b.math('MULTIPLY', w, 0.6), b.math('MULTIPLY', n, 0.4))
    c = b.mix(b.maprange(k, 0.2, 0.8), shade(base, 1 - amp), shade(base, 1 + amp))
    return c, b.math('MULTIPLY', w, 0.2)


def st_flag(b, ctx, scale=0.5, grout=0.06, grout_k=0.45, var=0.18, **_):
    """Flagstones: voronoi cells (per-cell tone), dark grout lines, light noise."""
    base = ctx['base']
    v = b.n('ShaderNodeTexVoronoi', feature='F1', i_Scale=scale)
    b.link(ctx['P'], v.inputs['Vector'])
    e = b.n('ShaderNodeTexVoronoi', feature='DISTANCE_TO_EDGE', i_Scale=scale)
    b.link(ctx['P'], e.inputs['Vector'])
    cell = b.sep(v.outputs['Color'])[0]
    f = b.maprange(cell, 0, 1, 1 - var, 1 + var)
    n = b.noise(ctx['P'], scale=3.0, detail=4)
    c = b.mix(b.maprange(n, 0.3, 0.7), shade(base, 0.9), shade(base, 1.08))
    c = b.mix(1.0, c, b.comb(f, f, f), 'MULTIPLY')
    g = b.maprange(e.outputs['Distance'], grout, grout * 0.4)
    c = b.mix(g, c, shade(base, grout_k))
    return c, b.math('SUBTRACT', 1.0, g)


def st_meander(b, ctx, k_ridge=1.25, k_groove=0.45, scale=2.5, dist=10.0, **_):
    """Brain-coral meanders: heavily distorted wave bands -> ridges light, grooves dark."""
    base = ctx['base']
    w = b.wave(ctx['P'], scale=scale, dist=dist, detail=2.0, axis='X')
    t = b.maprange(w, 0.25, 0.75)
    c = b.mix(t, shade(base, k_groove), shade(base, k_ridge))
    return c, b.math('MULTIPLY', t, 0.5)


def st_rainbow(b, ctx, scale=0.08, direction=(0.3, 0.5, 1.0), warp=0.6, sat=1.0, val=1.0, white=0.0, emit=True, **_):
    """Saturated rainbow stripes: hue cycles along a direction (noise-warped)."""
    P = ctx['P']
    d = b.vmath('DOT_PRODUCT', P, direction)
    n = b.noise(P, scale=0.15, detail=2)
    h = b.math('FRACT', b.math('ADD', b.math('MULTIPLY', d, scale), b.math('MULTIPLY', n, warp)))
    cc = b.n('ShaderNodeCombineColor', mode='HSV')
    b.link(h, cc.inputs[0])
    cc.inputs[1].default_value = sat
    cc.inputs[2].default_value = val
    out = cc.outputs[0]
    if white:
        out = b.mix(white, out, (1, 1, 1, 1))
    return out, None


STYLES = dict(rainbow=st_rainbow, meander=st_meander, flag=st_flag, plain=st_plain, grad=st_grad, wood=st_wood, rock=st_rock, metal=st_metal, skin=st_skin,
              glow=st_glow, crystal=st_crystal, speckle=st_speckle, fabric=st_fabric)


def default_style(cname):
    if cname.startswith('glow_'):
        return ('glow', {})
    if cname in ('wood', 'wood_light', 'wood_dark', 'bark', 'tan'):
        return ('wood', {})
    if cname in ('gold', 'brass', 'steel', 'chrome', 'copper', 'rust'):
        return ('metal', {})
    return ('plain', {})


def build_material(cname, spec, bmin, bmax, want_bump):
    kind, params = spec
    params = dict(params)
    m = bpy.data.materials.new(f'S_{cname}')
    m.use_nodes = True
    b = NB(m)
    bsdf = b.N['Principled BSDF']
    tc = b.n('ShaderNodeTexCoord')
    geo = b.n('ShaderNodeNewGeometry')
    at = b.n('ShaderNodeAttribute', attribute_name='prt', attribute_type='GEOMETRY')
    base = params.pop('base', None)
    base = lin(base) if isinstance(base, str) else (base or lin(cname))
    ctx = dict(P=tc.outputs['Object'], N=geo.outputs['Normal'], prt=at.outputs['Fac'], bmin=bmin, bmax=bmax, base=base)
    col, h = STYLES[kind](b, ctx, **params)
    b.link(col, bsdf.inputs['Base Color'])
    if kind in ('glow', 'rainbow') and params.get('emit', True) or params.get('emit'):
        bsdf.inputs['Emission Strength'].default_value = 1.0
        bsdf.inputs['Emission Color'].default_value = (1, 1, 1, 1)
    if want_bump and h is not None:
        bp = b.n('ShaderNodeBump', i_Strength=params.get('bump_strength', 0.5), i_Distance=params.get('bump_dist', 0.1))
        b.link(h, bp.inputs['Height'])
        b.link(bp.outputs['Normal'], bsdf.inputs['Normal'])
    return m


# ----------------------------------------------------------------------------------- join + bake
def _join(objs):
    bm = bmesh.new()
    prt_layer = bm.faces.layers.float.new('prt')
    rnd = random.Random(1234)
    for o in objs:
        if o.modifiers:
            apply_mods(o)
        tmp = o.data.copy()
        tmp.transform(o.matrix_world)
        n0 = len(bm.faces)
        bm.from_mesh(tmp)
        bpy.data.meshes.remove(tmp)
        bm.faces.ensure_lookup_table()
        r = o.get('prt', rnd.random())
        for i in range(n0, len(bm.faces)):
            bm.faces[i][prt_layer] = r
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    return bm


def _shrink_down_islands(o, k):
    """Downward-facing UV islands (undersides nobody sees) get k x the texel density of the rest."""
    bm = bmesh.from_edit_mesh(o.data)
    uv = bm.loops.layers.uv.verify()
    faces = set(bm.faces)
    # islands = faces connected through shared UV-coincident edges
    seen = set()
    for f0 in bm.faces:
        if f0 in seen:
            continue
        isl = []
        stack = [f0]
        seen.add(f0)
        while stack:
            f = stack.pop()
            isl.append(f)
            for l in f.loops:
                for l2 in l.edge.link_loops:
                    g = l2.face
                    if g in seen or g is f:
                        continue
                    # same UV on both ends of the shared edge -> same island
                    a1, b1 = l[uv].uv, l.link_loop_next[uv].uv
                    a2, b2 = l2.link_loop_next[uv].uv, l2[uv].uv
                    if (a1 - a2).length < 1e-6 and (b1 - b2).length < 1e-6:
                        seen.add(g)
                        stack.append(g)
        A = sum(f.calc_area() for f in isl)
        nz = sum(f.normal.z * f.calc_area() for f in isl) / max(A, 1e-9)
        if nz < -0.6:
            ls = [l for f in isl for l in f.loops]
            c = sum((l[uv].uv for l in ls), Vector((0, 0))) / len(ls)
            for l in ls:
                l[uv].uv = c + (l[uv].uv - c) * k
    bmesh.update_edit_mesh(o.data)


def bake_setup(samples):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = samples
    sc.cycles.use_denoising = False
    sc.render.bake.margin_type = 'EXTEND'
    return sc


def hd_finalize(name, objs, styles=None, smooth=40, center=True, origin=None, tex=512, ao=0.42, ao_dist=None,
                normal=False, rough=0.65, metallic=0.0, margin=None, ao_samples=128, island=0.004, uv_angle=60,
                keep_attr=False, down_scale=0.35):
    """Join -> material per colour -> UV -> bake -> single textured material.  Returns the object."""
    styles = styles or {}
    bm = _join(objs)
    uv = bm.loops.layers.uv.verify()
    prt = bm.faces.layers.float.get('prt')
    names = list(PAL.keys())
    face_col = {}
    for f in bm.faces:
        u = sum((l[uv].uv for l in f.loops), Vector((0, 0))) / len(f.loops)
        best = min(range(len(CELLS)), key=lambda i: (CELLS[i][0] - u.x) ** 2 + (CELLS[i][1] - u.y) ** 2)
        face_col[f.index] = names[best]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    xs = [v.co for v in bm.verts]
    mn = Vector((min(p.x for p in xs), min(p.y for p in xs), min(p.z for p in xs)))
    mx = Vector((max(p.x for p in xs), max(p.y for p in xs), max(p.z for p in xs)))
    if center:
        c = (mn + mx) / 2 if origin is None else Vector(origin)
        bmesh.ops.translate(bm, vec=-c, verts=bm.verts)
        mn -= c; mx -= c
    used = sorted(set(face_col.values()))
    slot = {c: i for i, c in enumerate(used)}
    for f in bm.faces:
        f.material_index = slot[face_col[f.index]]
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    me.use_auto_smooth = True
    me.auto_smooth_angle = D(smooth)
    want_bump = bool(normal)
    for c in used:
        spec = styles.get(c, default_style(c))
        me.materials.append(build_material(c, spec, tuple(mn), tuple(mx), want_bump))
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    import collections
    cc = collections.Counter()
    for p in me.polygons:
        cc[used[p.material_index]] += len(p.vertices) - 2
    print('[hd] tris by colour:', dict(cc.most_common()))
    print(f'[hd] {name}: tris={tris} dims={tuple(round(x, 2) for x in o.dimensions)} colours={len(used)}')
    # ---- UV unwrap (non-overlapping)
    for ob in bpy.context.scene.objects:
        ob.select_set(ob == o)
    bpy.context.view_layer.objects.active = o
    while len(me.uv_layers) > 0:
        me.uv_layers.remove(me.uv_layers[0])
    me.uv_layers.new(name='UVMap')
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=D(uv_angle), island_margin=island, area_weight=0.0, correct_aspect=True,
                             scale_to_bounds=False)
    if down_scale != 1.0:
        _shrink_down_islands(o, down_scale)
    bpy.ops.uv.select_all(action='SELECT')
    try:
        bpy.ops.uv.pack_islands(udim_source='CLOSEST_UDIM', rotate=True, rotate_method='ANY', scale=True,
                                merge_overlap=False, margin_method='FRACTION', margin=island, shape_method='CONCAVE')
    except TypeError:
        bpy.ops.uv.pack_islands(rotate=True, margin=island)
    bpy.ops.object.mode_set(mode='OBJECT')
    # ---- bake images
    margin = margin if margin is not None else max(4, tex // 128)
    sc = bake_setup(4)
    sc.render.bake.margin = margin
    img_d = bpy.data.images.new(f'{name}_diffuse', tex, tex, alpha=False, float_buffer=True)
    img_a = bpy.data.images.new(f'{name}_ao', tex, tex, alpha=False, float_buffer=True)
    img_n = bpy.data.images.new(f'{name}_normal', tex, tex, alpha=False, float_buffer=True) if normal else None

    def target(img):
        for m in me.materials:
            nt = m.node_tree
            t = nt.nodes.get('_bake') or nt.nodes.new('ShaderNodeTexImage')
            t.name = '_bake'
            t.image = img
            nt.nodes.active = t
            t.select = True
    target(img_d)
    sc.render.bake.use_pass_direct = False
    sc.render.bake.use_pass_indirect = False
    sc.render.bake.use_pass_color = True
    bpy.ops.object.bake(type='DIFFUSE', pass_filter={'COLOR'}, margin=margin, use_clear=True)
    # AO
    sc.cycles.samples = ao_samples
    w = sc.world or bpy.data.worlds.new('w')
    sc.world = w
    w.light_settings.distance = ao_dist or max(0.3, (mx - mn).length * 0.08)
    target(img_a)
    bpy.ops.object.bake(type='AO', margin=margin, use_clear=True)
    # preview-only glow mask (not exported): emission of the glow materials
    if any(m.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value > 0 for m in me.materials):
        sc.cycles.samples = 1
        img_g = bpy.data.images.new(f'{name}_glowmask', tex, tex, alpha=False)
        target(img_g)
        bpy.ops.object.bake(type='EMIT', margin=margin, use_clear=True)
        img_g.filepath_raw = f'{GROUP}/tex/{name}_glowmask.png'
        img_g.file_format = 'PNG'
        os.makedirs(GROUP + '/tex', exist_ok=True)
        img_g.save()
        bpy.data.images.remove(img_g)
    elif os.path.exists(f'{GROUP}/tex/{name}_glowmask.png'):
        os.remove(f'{GROUP}/tex/{name}_glowmask.png')
    if normal:
        sc.cycles.samples = 4
        img_n.colorspace_settings.name = 'Non-Color'
        target(img_n)
        bpy.ops.object.bake(type='NORMAL', normal_space='TANGENT', margin=margin, use_clear=True)
    # ---- combine (numpy): diffuse * lerp(1, ao, strength)
    d = np.array(img_d.pixels[:], dtype=np.float32).reshape(tex, tex, 4)
    a = np.array(img_a.pixels[:], dtype=np.float32).reshape(tex, tex, 4)[..., :1]
    a = np.clip(a, 0, 1)
    # light 3x3 blur to kill residual sampling grain (islands have >= 4 px of extended margin, so no bleeding)
    ap = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode='edge')
    a = sum(ap[1 + dy:1 + dy + tex, 1 + dx:1 + dx + tex] * w for dy, dx, w in
            [(0, 0, 4), (-1, 0, 2), (1, 0, 2), (0, -1, 2), (0, 1, 2), (-1, -1, 1), (-1, 1, 1), (1, -1, 1), (1, 1, 1)]) / 16.0
    out = d.copy()
    out[..., :3] = d[..., :3] * (1.0 - ao + ao * a)
    out[..., 3] = 1.0
    # linear -> sRGB byte image
    tdir = GROUP + '/tex'
    os.makedirs(tdir, exist_ok=True)
    rgb = out[..., :3]
    srgb = np.where(rgb <= 0.0031308, rgb * 12.92, 1.055 * np.power(np.clip(rgb, 0, None), 1 / 2.4) - 0.055)
    out[..., :3] = np.clip(srgb, 0, 1)
    final = bpy.data.images.new(f'{name}_base', tex, tex, alpha=False)
    final.pixels.foreach_set(out.ravel())
    final.filepath_raw = f'{tdir}/{name}_base.png'
    final.file_format = 'PNG'
    final.save()
    final.pack()
    nimg = None
    if normal:
        nimg = bpy.data.images.new(f'{name}_nrm', tex, tex, alpha=False)
        nimg.colorspace_settings.name = 'Non-Color'
        npx = np.array(img_n.pixels[:], dtype=np.float32)
        nimg.pixels.foreach_set(npx)
        nimg.filepath_raw = f'{tdir}/{name}_normal.png'
        nimg.file_format = 'PNG'
        nimg.save()
        nimg.pack()
    # ---- single material
    fm = bpy.data.materials.new(f'M_{name}')
    fm.use_nodes = True
    nt = fm.node_tree
    bsdf = nt.nodes['Principled BSDF']
    t = nt.nodes.new('ShaderNodeTexImage')
    t.image = final
    nt.links.new(t.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = metallic
    if nimg:
        tn = nt.nodes.new('ShaderNodeTexImage')
        tn.image = nimg
        nm = nt.nodes.new('ShaderNodeNormalMap')
        nt.links.new(tn.outputs['Color'], nm.inputs['Color'])
        nt.links.new(nm.outputs['Normal'], bsdf.inputs['Normal'])
    old = list(me.materials)
    me.materials.clear()
    me.materials.append(fm)
    for p in me.polygons:
        p.material_index = 0
    for m in old:
        bpy.data.materials.remove(m)
    for im in (img_d, img_a, img_n):
        if im:
            bpy.data.images.remove(im)
    if not keep_attr and 'prt' in me.attributes:
        me.attributes.remove(me.attributes['prt'])
    o['tex'] = tex
    o['normalMap'] = bool(normal)
    return o


def export_glb(o):
    for ob in bpy.context.scene.objects:
        ob.select_set(ob == o)
    bpy.context.view_layer.objects.active = o
    path = f'{GROUP}/glb/{o.name}.glb'
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_yup=True,
                              export_apply=True, export_texcoords=True, export_normals=True,
                              export_materials='EXPORT', export_colors=False, export_image_format='AUTO',
                              export_attributes=False)
    print('[export]', path)


def run(builders):
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    names = argv or list(builders)
    for n in names:
        clear()
        for m in list(bpy.data.materials):
            bpy.data.materials.remove(m)
        for im in list(bpy.data.images):
            bpy.data.images.remove(im)
        random.seed(zlib.crc32(n.encode()))
        o = builders[n]()
        assert o.name == n, (o.name, n)
        export_glb(o)
