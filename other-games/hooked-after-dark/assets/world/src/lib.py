"""Shared helpers for Group B (world) assets -- HD pass.

Every build script does:  import lib; from lib import *
Geometry is created part-by-part.  Each part stores
  * a face int attribute 'ckey'  = palette colour index (which procedural material it gets)
  * UV layers 'pa'/'pb'          = part-local coords (long, mid, short axis) + a per-part random
`finalize()` joins all parts into ONE mesh, recentres it, smooths normals (auto-smooth +
weighted normals), Smart-UV unwraps it and bakes a base-colour texture from procedural shaders
(see shaders.py) with ambient occlusion multiplied in, plus an optional tangent-space normal
map.  The result gets one simple Principled material, so the glTF exporter embeds the textures.
Per-asset quality knobs (segment multiplier, bevel width, texture size, material kinds) live in
hd_config.py.
"""
import sys as _s
# Blender 4.0 here runs on system Python 3.12 without numpy (needed by the glTF add-on):
#   python3.12 -m pip install --target /tmp/blender_py312 numpy
for _p in ('/tmp/blender_py312', '/tmp/world_pydeps'):
    if _p not in _s.path:
        _s.path.append(_p)
import bpy, bmesh, json, math, os, sys, random, zlib
from mathutils import Vector, Matrix, Euler, noise

_here = os.path.dirname(os.path.abspath(__file__))
if _here not in sys.path:
    sys.path.insert(0, _here)
import shaders
from hd_config import CFG, TEX1024

ROOT = '/work/HookedAfterDark/assets'
WORLD = ROOT + '/world'
TEXDIR = WORLD + '/tex'
PAL = json.load(open(ROOT + '/shared/palette.json'))['colors']
PNAMES = list(PAL)
PIDX = {n: i for i, n in enumerate(PNAMES)}

D = math.radians

# geometry quality knobs (set per asset by run() from hd_config.CFG)
Q = dict(seg=1.0, bev=0.05, bseg=2, autobev=True)


def S(n, lo=3):
    return max(lo, int(round(n * Q['seg'])))


# ----------------------------------------------------------------- scene
def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for m in list(bpy.data.meshes):
        bpy.data.meshes.remove(m)
    for c in list(bpy.data.curves):
        bpy.data.curves.remove(c)
    for m in list(bpy.data.materials):
        bpy.data.materials.remove(m)
    for im in list(bpy.data.images):
        bpy.data.images.remove(im)


# ----------------------------------------------------------------- parts
def ckey_layer(bm):
    return bm.faces.layers.int.get('ckey') or bm.faces.layers.int.new('ckey')


VARS = []   # shading variants: colour 'blue:thread' = palette blue shaded with kind/alias 'thread'


def ckey_of(c):
    if ':' in c:
        base, var = c.split(':', 1)
        if var not in VARS:
            VARS.append(var)
        return PIDX[base] + 100 * (VARS.index(var) + 1)
    return PIDX[c]


def key_name(k):
    base = PNAMES[k % 100]
    return (base, VARS[k // 100 - 1]) if k >= 100 else (base, None)


def color_bm(bm, color):
    # evaluate colours BEFORE adding the layer (adding a layer invalidates face wrappers used as dict keys)
    cols = [color(f) if callable(color) else color for f in bm.faces]
    ck = ckey_layer(bm)
    bm.faces.ensure_lookup_table()
    for f, c in zip(bm.faces, cols):
        if c is not None:
            f[ck] = ckey_of(c)


def face_color(f, ck):
    b, v = key_name(f[ck])
    return b if v is None else f'{b}:{v}'


def bevel_bm(bm, width, segs=None, angle=None, edges=None):
    """Bevel sharp edges (angle in degrees; None = every edge)."""
    if width <= 1e-4:
        return
    segs = segs or Q['bseg']
    if edges is None:
        if angle is None:
            edges = list(bm.edges)
        else:
            bm.normal_update()
            edges = [e for e in bm.edges if len(e.link_faces) == 2 and
                     e.calc_face_angle(0.0) > D(angle)]
    if edges:
        bmesh.ops.bevel(bm, geom=edges, offset=width, segments=segs, affect='EDGES', profile=0.5,
                        clamp_overlap=True, offset_type='OFFSET')


def local_coords(bm, axis=None):
    """Write part-local coords into UV layers pa/pb (long, mid, short) + per-part random."""
    if not bm.verts:
        return
    la = bm.loops.layers.uv.get('pa') or bm.loops.layers.uv.new('pa')
    lb = bm.loops.layers.uv.get('pb') or bm.loops.layers.uv.new('pb')
    mn = [min(v.co[i] for v in bm.verts) for i in range(3)]
    mx = [max(v.co[i] for v in bm.verts) for i in range(3)]
    ex = [mx[i] - mn[i] for i in range(3)]
    order = sorted(range(3), key=lambda i: -ex[i])
    if axis is not None:
        order = [axis] + [i for i in order if i != axis]
    r = random.random()
    for f in bm.faces:
        for l in f.loops:
            co = l.vert.co
            l[la].uv = (co[order[0]], co[order[1]])
            l[lb].uv = (co[order[2]], r)


def from_bm(bm, color, name='part', bevel=None, axis=None):
    """bevel: None or (width, segments, angle_or_None)."""
    color_bm(bm, color)
    if bevel:
        bevel_bm(bm, bevel[0], bevel[1], bevel[2])
    local_coords(bm, axis)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    if os.environ.get('TRIDEBUG'):
        import traceback
        st = [f.name for f in traceback.extract_stack()[:-1] if f.filename.endswith('.py')]
        o['src'] = '/'.join(st[-4:])
    return o


def mat(loc=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
    if not hasattr(scale, '__len__'):
        scale = (scale, scale, scale)
    Sm = Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    R = Euler([D(a) for a in rot], 'XYZ').to_matrix().to_4x4()
    return Matrix.Translation(loc) @ R @ Sm


def xf(o, loc=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
    o.data.transform(mat(loc, rot, scale))
    o.data.update()
    return o


def recolor(o, color):
    bm = bmesh.new(); bm.from_mesh(o.data)
    bm.normal_update()
    color_bm(bm, color)
    bm.to_mesh(o.data); bm.free()
    return o


def _auto_w(*dims, k=0.18):
    return min(Q['bev'], k * min(dims))


def box(sx, sy, sz, loc=(0, 0, 0), color='white', rot=(0, 0, 0), bevel=None, bseg=1):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    if bevel is None:
        bevel = _auto_w(sx, sy, sz) if Q['autobev'] else 0.0
    bv = (bevel, max(bseg, Q['bseg']), None) if bevel > 0 else None
    o = from_bm(bm, color, bevel=bv)
    return xf(o, loc, rot)


def cyl(r1, depth, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=12, r2=None,
        bevel=None, bseg=1, cap=True):
    """Cylinder/cone along local Z, centered."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=cap, cap_tris=False, segments=S(seg),
                          radius1=r1, radius2=r1 if r2 is None else r2, depth=depth)
    if bevel is None:
        bevel = _auto_w(r1, depth, k=0.25) if (Q['autobev'] and cap) else 0.0
    color_bm(bm, color)
    if bevel > 0:
        rim = [e for e in bm.edges if all(abs(abs(v.co.z) - depth / 2) < 1e-5 for v in e.verts)
               and len(e.link_faces) == 2 and e.calc_face_angle(0) > D(30)]
        bevel_bm(bm, bevel, max(bseg, Q['bseg']), edges=rim)
    o = from_bm(bm, _keep, axis=2 if depth >= 2 * r1 else None)
    return xf(o, loc, rot)


def _keep(f):   # colour already assigned (used when colour precedes bevel)
    return None


KEEP = _keep


def cone(r, depth, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=8):
    """Cone with base at local z=0 and tip at z=depth."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=S(seg),
                          radius1=r, radius2=0.0, depth=depth)
    bmesh.ops.translate(bm, vec=(0, 0, depth / 2), verts=bm.verts)
    o = from_bm(bm, color, axis=2)
    return xf(o, loc, rot)


def sphere(r, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=16, rings=8):
    if not hasattr(r, '__len__'):
        r = (r, r, r)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=S(seg), v_segments=S(rings), radius=1.0)
    bmesh.ops.scale(bm, vec=r, verts=bm.verts)
    o = from_bm(bm, color)
    return xf(o, loc, rot)


def ico(r, loc=(0, 0, 0), color='white', rot=(0, 0, 0), sub=1):
    if not hasattr(r, '__len__'):
        r = (r, r, r)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    bmesh.ops.scale(bm, vec=r, verts=bm.verts)
    o = from_bm(bm, color)
    return xf(o, loc, rot)


def torus(R, r, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=16, sides=6, arc=360.0):
    """Torus in XY plane around Z."""
    seg, sides = S(seg), S(sides)
    bm = bmesh.new()
    closed = arc >= 359.9
    n = seg if closed else seg + 1
    rings = []
    for i in range(n):
        a = D(arc) * i / seg
        c, s = math.cos(a), math.sin(a)
        ring = []
        for j in range(sides):
            b = 2 * math.pi * j / sides
            rr = R + r * math.cos(b)
            ring.append(bm.verts.new((rr * c, rr * s, r * math.sin(b))))
        rings.append(ring)
    for i in range(seg):
        a, b = rings[i], rings[(i + 1) % n]
        for j in range(sides):
            bm.faces.new((a[j], b[j], b[(j + 1) % sides], a[(j + 1) % sides]))
    if not closed:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, color)
    return xf(o, loc, rot)


def lathe(profile, seg=16, color='white', colors=None, loc=(0, 0, 0), rot=(0, 0, 0), bevel=None, bev_angle=35):
    """Revolve [(r, z), ...] around Z. r==0 points become poles.
    colors: optional list (len(profile)-1) of per-band colors.
    Sharp profile corners get an automatic bevel (bevel=0 disables)."""
    seg = S(seg)
    bm = bmesh.new()
    rings = []
    for (r, z) in profile:
        if r <= 1e-6:
            rings.append([bm.verts.new((0, 0, z))])
        else:
            rings.append([bm.verts.new((r * math.cos(2 * math.pi * k / seg),
                                        r * math.sin(2 * math.pi * k / seg), z)) for k in range(seg)])
    band = {}
    for i in range(len(rings) - 1):
        a, b = rings[i], rings[i + 1]
        for k in range(seg):
            k1 = (k + 1) % seg
            if len(a) == 1 and len(b) == 1:
                continue
            if len(a) == 1:
                f = bm.faces.new((a[0], b[k], b[k1]))
            elif len(b) == 1:
                f = bm.faces.new((a[k], b[0], a[k1]))
            else:
                f = bm.faces.new((a[k], b[k], b[k1], a[k1]))
            band[f] = i
    if len(rings[0]) > 1:
        band[bm.faces.new(list(reversed(rings[0])))] = 0
    if len(rings[-1]) > 1:
        band[bm.faces.new(rings[-1])] = len(rings) - 2
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if colors:
        cf = lambda f: colors[band.get(f, 0)]
    else:
        cf = color
    color_bm(bm, cf)
    rmax = max(r for r, z in profile)
    h = max(z for r, z in profile) - min(z for r, z in profile)
    if bevel is None:
        bevel = _auto_w(rmax, max(h, 1e-3), k=0.12) if Q['autobev'] else 0.0
    if bevel > 0:
        bevel_bm(bm, bevel, Q['bseg'], angle=bev_angle)
    o = from_bm(bm, _keep, axis=2 if h >= rmax else None)
    return xf(o, loc, rot)


def _frames(pts):
    pts = [Vector(p) for p in pts]
    tans = []
    for i in range(len(pts)):
        a = pts[max(i - 1, 0)]; b = pts[min(i + 1, len(pts) - 1)]
        tans.append((b - a).normalized())
    up = Vector((0, 0, 1)) if abs(tans[0].z) < 0.9 else Vector((1, 0, 0))
    n = tans[0].cross(up).normalized()
    frames = []
    for i, t in enumerate(tans):
        if i > 0:
            n = n - t * n.dot(t)
            if n.length < 1e-6:
                n = t.orthogonal()
            n.normalize()
        b = t.cross(n)
        frames.append((n, b))
    return pts, frames


def tube(pts, radii, color='white', sides=6, cap=True, colors=None, flat=None):
    """Sweep a circle along a polyline. radii: float or list per point.
    flat: optional (sx, sy) ellipse scale of the cross-section."""
    sides = S(sides)
    pts, frames = _frames(pts)
    if not hasattr(radii, '__len__'):
        radii = [radii] * len(pts)
    fx, fy = flat or (1.0, 1.0)
    bm = bmesh.new()
    rings = []
    for p, (n, b), r in zip(pts, frames, radii):
        if r <= 1e-6:
            rings.append([bm.verts.new(p)])
            continue
        rings.append([bm.verts.new(p + (n * math.cos(2 * math.pi * k / sides) * fx +
                                         b * math.sin(2 * math.pi * k / sides) * fy) * r) for k in range(sides)])
    band = {}
    for i in range(len(rings) - 1):
        a, c = rings[i], rings[i + 1]
        for k in range(sides):
            k1 = (k + 1) % sides
            if len(a) == 1 and len(c) == 1:
                continue
            if len(a) == 1:
                f = bm.faces.new((a[0], c[k], c[k1]))
            elif len(c) == 1:
                f = bm.faces.new((a[k], c[0], a[k1]))
            else:
                f = bm.faces.new((a[k], c[k], c[k1], a[k1]))
            band[f] = i
    if cap:
        if len(rings[0]) > 1:
            band[bm.faces.new(list(reversed(rings[0])))] = 0
        if len(rings[-1]) > 1:
            band[bm.faces.new(rings[-1])] = len(rings) - 2
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    cf = (lambda f: colors[band.get(f, 0)]) if colors else color
    return from_bm(bm, cf)


def smooth_path(pts, n=4):
    """Catmull-Rom resample of a polyline (n sub-steps per segment)."""
    P = [Vector(p) for p in pts]
    out = []
    for i in range(len(P) - 1):
        p0 = P[max(i - 1, 0)]; p1 = P[i]; p2 = P[i + 1]; p3 = P[min(i + 2, len(P) - 1)]
        for k in range(n):
            t = k / n
            t2, t3 = t * t, t * t * t
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 +
                              (-p0 + 3 * p1 - 3 * p2 + p3) * t3))
    out.append(P[-1])
    return out


def smooth_vals(vals, n=4):
    out = []
    for i in range(len(vals) - 1):
        for k in range(n):
            out.append(vals[i] + (vals[i + 1] - vals[i]) * k / n)
    out.append(vals[-1])
    return out


def prism(poly, depth, color='white', loc=(0, 0, 0), rot=(0, 0, 0), bevel=None, bseg=1):
    """Extrude a 2D polygon [(x, z)...] (drawn in the XZ plane) along Y by depth (centered)."""
    bm = bmesh.new()
    vs = [bm.verts.new((x, -depth / 2, z)) for (x, z) in poly]
    f = bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    nv = [g for g in r['geom'] if isinstance(g, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=nv)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel is None:
        bevel = _auto_w(depth, k=0.3) if Q['autobev'] else 0.0
    bv = (bevel, max(bseg, Q['bseg']), 25) if bevel > 0 else None
    o = from_bm(bm, color, bevel=bv)
    return xf(o, loc, rot)


# ----------------------------------------------------------------- deformers
def apply_mods(o):
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    old = o.data
    o.modifiers.clear()
    o.data = me
    if old.users == 0:
        bpy.data.meshes.remove(old)
    return o


def subsurf(o, levels=1, simple=False):
    m = o.modifiers.new('ss', 'SUBSURF')
    m.levels = levels
    m.render_levels = levels
    m.uv_smooth = 'PRESERVE_BOUNDARIES'
    if simple:
        m.subdivision_type = 'SIMPLE'
    return apply_mods(o)


def decimate(o, ratio):
    m = o.modifiers.new('dec', 'DECIMATE')
    m.ratio = ratio
    return apply_mods(o)


def bevel_mod(o, width, seg=2, angle=40):
    m = o.modifiers.new('bev', 'BEVEL')
    m.width = width
    m.segments = seg
    m.limit_method = 'ANGLE'
    m.angle_limit = D(angle)
    m.harden_normals = False
    return apply_mods(o)


def boolean_diff(o, cutter):
    m = o.modifiers.new('bool', 'BOOLEAN')
    m.operation = 'DIFFERENCE'
    m.object = cutter
    m.solver = 'EXACT'
    apply_mods(o)
    bpy.data.objects.remove(cutter, do_unlink=True)
    return o


def jitter(o, amt=0.1, scale=1.0, seed=0, axes=(1, 1, 1)):
    """Position-based noise displacement (coincident verts move together)."""
    off = Vector((seed * 13.7, seed * 7.3, seed * 3.1))
    for v in o.data.vertices:
        p = v.co * scale + off
        d = noise.noise_vector(p)
        v.co += Vector((d.x * axes[0], d.y * axes[1], d.z * axes[2])) * amt
    o.data.update()
    return o


def displace_normal(o, fn):
    """Move every vertex along its (smooth) normal by fn(co, normal)."""
    me = o.data
    me.update()
    for v in me.vertices:
        v.co += v.normal * fn(v.co.copy(), v.normal.copy())
    me.update()
    return o


def warp(o, fn):
    """fn(Vector)->Vector applied to every vertex."""
    for v in o.data.vertices:
        v.co = fn(v.co.copy())
    o.data.update()
    return o


def dup(o):
    n = o.copy()
    n.data = o.data.copy()
    bpy.context.scene.collection.objects.link(n)
    return n


def mirror_x(o):
    """Return a mirrored copy across X (normals fixed)."""
    n = dup(o)
    n.data.transform(Matrix.Diagonal((-1, 1, 1, 1)))
    n.data.flip_normals()
    n.data.update()
    return n


# ----------------------------------------------------------------- finalize
CUR = {'name': None}


def finalize(name, objs=None, smooth=None, center=True, origin=None, bake=True, **kw):
    """Join objs (default: all mesh objects) into a single mesh object `name`, smooth the
    normals, then UV-unwrap and bake its texture (unless bake=False; then call bake_asset later).
    smooth: auto-smooth angle (deg); default from hd_config or 40."""
    cfg = dict(CFG.get(name, {}))
    cfg.update(kw)
    if objs is None:
        objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    if os.environ.get('TRIDEBUG'):
        acc = {}
        for o in objs:
            k = o.get('src', '?')
            acc[k] = acc.get(k, 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
        for k, v in sorted(acc.items(), key=lambda kv: -kv[1])[:25]:
            print(f'   {v:6d}  {k}')
    bm = bmesh.new()
    for o in objs:
        if o.modifiers:
            apply_mods(o)
        tmp = o.data.copy()
        tmp.transform(o.matrix_world)
        bm.from_mesh(tmp)
        bpy.data.meshes.remove(tmp)
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if cfg.get('cull_down') is not None:
        # drop never-seen downward faces (asset rests on the ground) to save tris + texture space
        zmin = min(v.co.z for v in bm.verts)
        bm.normal_update()
        dead = [f for f in bm.faces if f.normal.z < -0.95 and f.calc_center_median().z < zmin + cfg['cull_down']]
        bmesh.ops.delete(bm, geom=dead, context='FACES')
    if center:
        xs = [v.co for v in bm.verts]
        mn = Vector((min(p.x for p in xs), min(p.y for p in xs), min(p.z for p in xs)))
        mx = Vector((max(p.x for p in xs), max(p.y for p in xs), max(p.z for p in xs)))
        c = (mn + mx) / 2 if origin is None else Vector(origin)
        bmesh.ops.translate(bm, vec=-c, verts=bm.verts)
    if cfg.get('fit'):
        # keep the original contract footprint exactly (roblox x, y, z = blender x, z, y)
        fx, fy, fz = cfg['fit']
        xs = [v.co for v in bm.verts]
        dx = max(p.x for p in xs) - min(p.x for p in xs)
        dy = max(p.y for p in xs) - min(p.y for p in xs)
        dz = max(p.z for p in xs) - min(p.z for p in xs)
        bmesh.ops.scale(bm, vec=(fx / dx, fz / dy, fy / dz), verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    if me.validate(verbose=False, clean_customdata=False):
        print(f'[finalize] {name}: mesh validated/cleaned')
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    ang = cfg.get('smooth', smooth if smooth is not None else 40)
    shade(o, ang, weighted=cfg.get('weighted', True))
    me = o.data
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    dims = o.dimensions
    print(f'[finalize] {name}: tris={tris} blender dims=({dims.x:.2f},{dims.y:.2f},{dims.z:.2f})'
          f' roblox=({dims.x:.2f},{dims.z:.2f},{dims.y:.2f})')
    if bake and not os.environ.get('NOBAKE'):
        bake_asset(o, **kw)
    return o


def shade(o, angle=40, weighted=True):
    me = o.data
    for p in me.polygons:
        p.use_smooth = True
    me.use_auto_smooth = True
    me.auto_smooth_angle = D(angle)
    if weighted:
        m = o.modifiers.new('wn', 'WEIGHTED_NORMAL')
        m.keep_sharp = True
        m.weight = 50
        m.mode = 'FACE_AREA'
        apply_mods(o)
        o.data.name = o.name
        o.data.use_auto_smooth = True
        o.data.auto_smooth_angle = D(angle)


def tex_size(name):
    return 1024 if name in TEX1024 else 512


def _select_only(o):
    for ob in bpy.context.scene.objects:
        ob.select_set(ob == o)
    bpy.context.view_layer.objects.active = o


def _setup_cycles(samples):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = samples
    sc.cycles.use_denoising = False
    sc.render.bake.use_selected_to_active = False
    if not sc.world:
        sc.world = bpy.data.worlds.new('W')
    return sc


def bake_asset(o, **kw):
    """UV unwrap + bake procedural colour * AO (+ normal map) into one embedded texture."""
    import numpy as np
    name = o.name
    cfg = dict(CFG.get(name, {}))
    cfg.update(kw)
    me = o.data
    size = cfg.get('tex', tex_size(name))
    fast = bool(os.environ.get('FAST'))
    if fast:
        size = min(size, 256)
    os.makedirs(TEXDIR, exist_ok=True)
    # ---- materials: one procedural material per palette colour present
    ck = me.attributes.get('ckey')
    keys = [0] * len(me.polygons)
    if ck:
        ck.data.foreach_get('value', keys)
    used = sorted(set(keys))
    me.materials.clear()
    kinds = cfg.get('kinds', {})
    xs = [v.co for v in me.vertices]
    zmin, zmax = min(p.z for p in xs), max(p.z for p in xs)
    grad = cfg.get('grad', 0.8)
    for k in used:
        cn, var = key_name(k)
        if var is None:
            kd = kinds.get(cn, shaders.DEFAULT_KIND.get(cn, 'plain'))
        elif f'{cn}:{var}' in kinds:
            kd = kinds[f'{cn}:{var}']
        elif var in kinds:
            kd = kinds[var]
        else:
            kd = var
        params = {}
        for _ in range(4):   # resolve alias chains ('iron' -> ('metal', {...}))
            if isinstance(kd, tuple):
                kd, p2 = kd
                params = dict(p2, **params)
            if isinstance(kd, str) and kd not in shaders.KINDS and kd not in shaders.BESPOKE and kd in kinds:
                kd = kinds[kd]
            else:
                break
        params = dict(cfg.get('params', {}).get(kd, {}), **params)
        rgb = PAL[cn]['rgb']
        m = shaders.proc_material(f'P_{cn}_{var}', cn, rgb, kd, params,
                                  grad=(zmin, zmax, grad) if grad and grad < 1 else None)
        me.materials.append(m)
    remap = {k: i for i, k in enumerate(used)}
    me.polygons.foreach_set('material_index', [remap[k] for k in keys])
    # ---- UV unwrap into 'bake'
    uvb = me.uv_layers.new(name='bake')
    me.uv_layers.active = uvb
    uvb.active_render = True
    _select_only(o)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=D(cfg.get('uv_angle', 60)), island_margin=cfg.get('uv_margin', 0.004),
                             area_weight=0.0, correct_aspect=True, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    # ---- images
    def newimg(tag, noncolor=False):
        im = bpy.data.images.new(f'{name}_{tag}', size, size, alpha=False)
        if noncolor:
            im.colorspace_settings.name = 'Non-Color'
        return im
    img_col = newimg('col')
    img_ao = newimg('ao', True)
    img_glow = newimg('glow', True)
    want_nrm = cfg.get('normal', True)
    img_nrm = newimg('nrm', True) if want_nrm else None
    tnodes = []
    for m in me.materials:
        n = m.node_tree.nodes.new('ShaderNodeTexImage')
        m.node_tree.nodes.active = n
        tnodes.append(n)

    def target(im):
        for n in tnodes:
            n.image = im
    margin = max(4, size // 96)
    sc = _setup_cycles(4)
    bk = sc.render.bake
    bk.margin = margin
    bk.margin_type = 'EXTEND'
    _select_only(o)
    # colour
    target(img_col)
    bpy.ops.object.bake(type='DIFFUSE', pass_filter={'COLOR'}, margin=margin, use_clear=True)
    # glow mask
    target(img_glow)
    bpy.ops.object.bake(type='EMIT', margin=margin, use_clear=True)
    # normal
    if img_nrm:
        target(img_nrm)
        hi = cfg.get('hires')
        if hi is not None:
            # high -> low: bake the high-res sculpt (with its procedural bump) onto the game mesh
            hme = hi.data
            hme.materials.clear()
            for m in me.materials:
                hme.materials.append(m)
            hk = [0] * len(hme.polygons)
            if hme.attributes.get('ckey'):
                hme.attributes['ckey'].data.foreach_get('value', hk)
            hme.polygons.foreach_set('material_index', [remap.get(k, 0) for k in hk])
            for ob in bpy.context.scene.objects:
                ob.select_set(ob in (hi, o))
            bpy.context.view_layer.objects.active = o
            bk.use_selected_to_active = True
            bk.cage_extrusion = cfg.get('cage', 0.3)
            bk.max_ray_distance = cfg.get('ray', 0.8)
            bpy.ops.object.bake(type='NORMAL', normal_space='TANGENT', margin=margin, use_clear=True,
                                use_selected_to_active=True, cage_extrusion=cfg.get('cage', 0.3),
                                max_ray_distance=cfg.get('ray', 0.8))
            bk.use_selected_to_active = False
            bpy.data.objects.remove(hi, do_unlink=True)
            _select_only(o)
        else:
            bpy.ops.object.bake(type='NORMAL', normal_space='TANGENT', margin=margin, use_clear=True)
    # AO (optionally with neighbour copies / ground plane as occluders)
    extra = []
    for off in cfg.get('ao_neighbors', []):
        c = o.copy()
        c.location = Vector(off)
        bpy.context.scene.collection.objects.link(c)
        extra.append(c)
    if cfg.get('ground', False):
        bmg = bmesh.new()
        dim = max(o.dimensions) * 3
        bmesh.ops.create_grid(bmg, x_segments=1, y_segments=1, size=dim)
        mg = bpy.data.meshes.new('ground'); bmg.to_mesh(mg); bmg.free()
        go = bpy.data.objects.new('ground', mg)
        go.location = (0, 0, zmin - 0.002)
        bpy.context.scene.collection.objects.link(go)
        extra.append(go)
    sc.world.light_settings.distance = cfg.get('ao_dist', max(0.3, min(6.0, max(o.dimensions) * 0.12)))
    sc.cycles.samples = 8 if fast else cfg.get('ao_samples', 48)
    target(img_ao)
    _select_only(o)
    bpy.ops.object.bake(type='AO', margin=margin, use_clear=True)
    for e in extra:
        bpy.data.objects.remove(e, do_unlink=True)
    # ---- combine colour * AO
    npx = size * size * 4
    col = np.empty(npx, np.float32); img_col.pixels.foreach_get(col)
    ao = np.empty(npx, np.float32); img_ao.pixels.foreach_get(ao)
    col = col.reshape(-1, 4); ao = ao.reshape(-1, 4)[:, :1]
    s = cfg.get('ao', 0.45)
    aof = np.clip(ao, 0, 1) ** cfg.get('ao_gamma', 1.0)
    col[:, :3] *= (1 - s) + s * aof
    col[:, 3] = 1.0
    img_col.pixels.foreach_set(col.ravel())
    paths = {}
    for tag, im in (('col', img_col), ('glow', img_glow), ('nrm', img_nrm), ('ao', img_ao)):
        if im is None:
            continue
        p = f'{TEXDIR}/{name}_{tag}.png'
        im.filepath_raw = p
        im.file_format = 'PNG'
        im.save()
        paths[tag] = p
    # ---- final single material
    for m in list(me.materials):
        pass
    me.materials.clear()
    fm = bpy.data.materials.new(f'M_{name}')
    fm.use_nodes = True
    nt = fm.node_tree
    bsdf = nt.nodes['Principled BSDF']
    t = nt.nodes.new('ShaderNodeTexImage')
    t.image = img_col
    nt.links.new(t.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = cfg.get('rough', 0.62)
    bsdf.inputs['Metallic'].default_value = 0.0
    if img_nrm:
        tn = nt.nodes.new('ShaderNodeTexImage')
        tn.image = img_nrm
        nm = nt.nodes.new('ShaderNodeNormalMap')
        nm.inputs['Strength'].default_value = 1.0
        nt.links.new(tn.outputs['Color'], nm.inputs['Color'])
        nt.links.new(nm.outputs['Normal'], bsdf.inputs['Normal'])
    me.materials.append(fm)
    me.polygons.foreach_set('material_index', [0] * len(me.polygons))
    for m in list(bpy.data.materials):
        if m.name.startswith('P_') and m.users == 0:
            bpy.data.materials.remove(m)
    # ---- strip helper layers
    for nm_ in ('pa', 'pb'):
        l = me.uv_layers.get(nm_)
        if l:
            me.uv_layers.remove(l)
    for l in list(me.uv_layers):
        if l.name != 'bake':
            me.uv_layers.remove(l)
    me.uv_layers['bake'].name = 'UVMap'
    if me.attributes.get('ckey'):
        me.attributes.remove(me.attributes['ckey'])
    me.validate(verbose=False, clean_customdata=False)
    me.name = name
    o['hd_tex'] = size
    o['hd_nrm'] = bool(img_nrm)
    print(f'[bake] {name}: {size}px normal={bool(img_nrm)}')
    return o


def export_glb(o):
    _select_only(o)
    path = f'{WORLD}/glb/{o.name}.glb'
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True,
                              export_yup=True, export_apply=True, export_texcoords=True,
                              export_normals=True, export_materials='EXPORT', export_colors=False,
                              export_image_format='AUTO')
    print('[export]', path)


def run(builders):
    """builders: dict name -> fn returning the finished object (via finalize).
    CLI: blender -b -P script.py -- [Name ...]"""
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    names = [n for n in argv if n in builders] or list(builders)
    for n in names:
        clear()
        random.seed(zlib.crc32(n.encode()))
        Q.update(seg=1.0, bev=0.05, bseg=2, autobev=True)
        VARS.clear()
        Q.update(CFG.get(n, {}).get('geo', {}))
        CUR['name'] = n
        o = builders[n]()
        assert o.name == n, (o.name, n)
        export_glb(o)


# ----------------------------------------------------------------- 2D outlines
def rsq(w, d, r, seg=4):
    """Rounded rectangle outline (w along X, d along Y), CCW, corner radius r."""
    seg = S(seg, 2)
    pts = []
    for cx, cy, a0 in ((w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90),
                       (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)):
        for k in range(seg + 1):
            a = D(a0 + 90 * k / seg)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def circle(r, n=16):
    n = S(n)
    return [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n)) for k in range(n)]


def _cap_rim_edges(bm, zs):
    out = []
    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        if all(any(abs(v.co.z - z) < 1e-5 for z in zs) for v in e.verts) and \
                abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6 and e.calc_face_angle(0) > D(30):
            out.append(e)
    return out


def slab(pts, z0, z1, color='white', bevel=None):
    """Extrude a (convex or simple) XY outline between z0 and z1 (rim edges bevelled)."""
    bm = bmesh.new()
    vb = [bm.verts.new((x, y, z0)) for x, y in pts]
    vt = [bm.verts.new((x, y, z1)) for x, y in pts]
    n = len(pts)
    bm.faces.new(list(reversed(vb)))
    bm.faces.new(vt)
    for k in range(n):
        bm.faces.new((vb[k], vb[(k + 1) % n], vt[(k + 1) % n], vt[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    color_bm(bm, color)
    if bevel is None:
        bevel = _auto_w(abs(z1 - z0), k=0.3) if Q['autobev'] else 0.0
    if bevel > 0:
        bevel_bm(bm, bevel, Q['bseg'], edges=_cap_rim_edges(bm, (z0, z1)))
    return from_bm(bm, _keep)


def wall(outer, inner, z0, z1, color='white', inner_color=None, top_color=None, bevel=None):
    """Closed ring wall between two outlines with equal point counts."""
    bm = bmesh.new()
    n = len(outer)
    ob = [bm.verts.new((x, y, z0)) for x, y in outer]
    ot = [bm.verts.new((x, y, z1)) for x, y in outer]
    ib = [bm.verts.new((x, y, z0)) for x, y in inner]
    it = [bm.verts.new((x, y, z1)) for x, y in inner]
    kind = {}
    for k in range(n):
        k1 = (k + 1) % n
        kind[bm.faces.new((ob[k], ob[k1], ot[k1], ot[k]))] = 'o'
        kind[bm.faces.new((ib[k1], ib[k], it[k], it[k1]))] = 'i'
        kind[bm.faces.new((ot[k], ot[k1], it[k1], it[k]))] = 't'
        kind[bm.faces.new((ob[k1], ob[k], ib[k], ib[k1]))] = 'b'
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    cmap = {'o': color, 'i': inner_color or color, 't': top_color or color, 'b': color}
    color_bm(bm, lambda f: cmap[kind[f]])
    if bevel is None:
        thick = min((Vector(outer[k]) - Vector(inner[k])).length for k in range(n))
        bevel = _auto_w(abs(z1 - z0), thick, k=0.3) if Q['autobev'] else 0.0
    if bevel > 0:
        bevel_bm(bm, bevel, Q['bseg'], edges=_cap_rim_edges(bm, (z0, z1)))
    return from_bm(bm, _keep)


def offset_outline(pts, d):
    """Offset a CCW outline outward by d (simple miter, fine for rounded shapes)."""
    n = len(pts)
    out = []
    for k in range(n):
        p0 = Vector(pts[k - 1]); p1 = Vector(pts[k]); p2 = Vector(pts[(k + 1) % n])
        e1 = (p1 - p0).normalized(); e2 = (p2 - p1).normalized()
        n1 = Vector((e1.y, -e1.x)); n2 = Vector((e2.y, -e2.x))
        m = (n1 + n2).normalized()
        out.append(tuple(p1 + m * (d / max(0.3, m.dot(n1)))))
    return out
