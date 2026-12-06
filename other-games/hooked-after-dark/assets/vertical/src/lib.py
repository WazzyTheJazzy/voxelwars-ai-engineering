"""Shared helpers for Group B (world) assets.

Every build script does:  import lib; from lib import *
Geometry is created part-by-part (each part = temp object with palette UVs),
then `finalize()` merges everything into ONE mesh object, snaps every face's
UVs to a single palette cell, recenters the origin and assigns the palette
material.  `export_glb()` writes assets/world/glb/<Name>.glb.
"""
import sys as _s
# Blender 4.0 here runs on system Python 3.12 without numpy (needed by the glTF add-on):
#   python3.12 -m pip install --target /tmp/blender_py312 numpy
if '/tmp/blender_py312' not in _s.path: _s.path.append('/tmp/blender_py312')
import bpy, bmesh, json, math, os, sys, random, zlib
from mathutils import Vector, Matrix, Euler, noise

ROOT = '/work/HookedAfterDark/assets'
WORLD = ROOT + '/vertical'
PALPNG = ROOT + '/shared/palette.png'
PAL = json.load(open(ROOT + '/shared/palette.json'))['colors']
CELLS = [tuple(c['uv']) for c in PAL.values()]

D = math.radians


# ----------------------------------------------------------------- scene
def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for m in list(bpy.data.meshes):
        bpy.data.meshes.remove(m)
    for c in list(bpy.data.curves):
        bpy.data.curves.remove(c)


def palette_material():
    m = bpy.data.materials.get('Palette')
    if m:
        return m
    m = bpy.data.materials.new('Palette')
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    img = bpy.data.images.get('palette.png') or bpy.data.images.load(PALPNG)
    tex = nt.nodes.new('ShaderNodeTexImage')
    tex.image = img
    tex.interpolation = 'Closest'
    nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.75
    bsdf.inputs['Metallic'].default_value = 0.0
    return m


# ----------------------------------------------------------------- parts
def color_bm(bm, color):
    uv = bm.loops.layers.uv.verify()
    for f in bm.faces:
        c = color(f) if callable(color) else color
        u = PAL[c]['uv']
        for l in f.loops:
            l[uv].uv = u


def from_bm(bm, color, name='part'):
    color_bm(bm, color)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def mat(loc=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
    if not hasattr(scale, '__len__'):
        scale = (scale, scale, scale)
    S = Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    R = Euler([D(a) for a in rot], 'XYZ').to_matrix().to_4x4()
    return Matrix.Translation(loc) @ R @ S


def xf(o, loc=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
    o.data.transform(mat(loc, rot, scale))
    o.data.update()
    return o


def recolor(o, color):
    bm = bmesh.new(); bm.from_mesh(o.data)
    color_bm(bm, color)
    bm.to_mesh(o.data); bm.free()
    return o


def box(sx, sy, sz, loc=(0, 0, 0), color='white', rot=(0, 0, 0), bevel=0.0, bseg=1):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(sx, sy, sz), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=bseg,
                        affect='EDGES', profile=0.5, clamp_overlap=True)
    o = from_bm(bm, color)
    return xf(o, loc, rot)


def cyl(r1, depth, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=12, r2=None,
        bevel=0.0, bseg=1, cap=True):
    """Cylinder/cone along local Z, centered."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=cap, cap_tris=False, segments=seg,
                          radius1=r1, radius2=r1 if r2 is None else r2, depth=depth)
    if bevel > 0:
        rim = [e for e in bm.edges if all(abs(abs(v.co.z) - depth / 2) < 1e-5 for v in e.verts)]
        bmesh.ops.bevel(bm, geom=rim, offset=bevel, segments=bseg, affect='EDGES',
                        profile=0.5, clamp_overlap=True)
    o = from_bm(bm, color)
    return xf(o, loc, rot)


def cone(r, depth, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=8):
    """Cone with base at local z=0 and tip at z=depth."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg,
                          radius1=r, radius2=0.0, depth=depth)
    bmesh.ops.translate(bm, vec=(0, 0, depth / 2), verts=bm.verts)
    o = from_bm(bm, color)
    return xf(o, loc, rot)


def sphere(r, loc=(0, 0, 0), color='white', rot=(0, 0, 0), seg=16, rings=8):
    if not hasattr(r, '__len__'):
        r = (r, r, r)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0)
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


def lathe(profile, seg=16, color='white', colors=None, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Revolve [(r, z), ...] around Z. r==0 points become poles.
    colors: optional list (len(profile)-1) of per-band colors."""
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
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if colors:
        cf = lambda f: colors[band.get(f, 0)]
    else:
        cf = color
    o = from_bm(bm, cf)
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


def tube(pts, radii, color='white', sides=6, cap=True, colors=None):
    """Sweep a circle along a polyline. radii: float or list per point."""
    pts, frames = _frames(pts)
    if not hasattr(radii, '__len__'):
        radii = [radii] * len(pts)
    bm = bmesh.new()
    rings = []
    for p, (n, b), r in zip(pts, frames, radii):
        if r <= 1e-6:
            rings.append([bm.verts.new(p)])
            continue
        rings.append([bm.verts.new(p + (n * math.cos(2 * math.pi * k / sides) +
                                         b * math.sin(2 * math.pi * k / sides)) * r) for k in range(sides)])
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


def prism(poly, depth, color='white', loc=(0, 0, 0), rot=(0, 0, 0), bevel=0.0, bseg=1):
    """Extrude a 2D polygon [(x, z)...] (drawn in the XZ plane) along Y by depth (centered)."""
    bm = bmesh.new()
    vs = [bm.verts.new((x, -depth / 2, z)) for (x, z) in poly]
    f = bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    nv = [g for g in r['geom'] if isinstance(g, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=nv)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=bseg,
                        affect='EDGES', profile=0.5, clamp_overlap=True)
    o = from_bm(bm, color)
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
    m.uv_smooth = 'NONE'
    if simple:
        m.subdivision_type = 'SIMPLE'
    return apply_mods(o)


def decimate(o, ratio):
    m = o.modifiers.new('dec', 'DECIMATE')
    m.ratio = ratio
    return apply_mods(o)


def bevel_mod(o, width, seg=1, angle=40):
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
def finalize(name, objs=None, smooth=None, center=True, origin=None):
    """Join objs (default: all mesh objects) into a single mesh object `name`.
    smooth: None = flat shading, else auto-smooth angle (deg)."""
    if objs is None:
        objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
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
    uv = bm.loops.layers.uv.verify()
    # snap every face's UVs to one palette cell
    for f in bm.faces:
        u = sum((l[uv].uv for l in f.loops), Vector((0, 0))) / len(f.loops)
        best = min(CELLS, key=lambda c: (c[0] - u.x) ** 2 + (c[1] - u.y) ** 2)
        for l in f.loops:
            l[uv].uv = best
    # remove degenerate faces
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if center:
        xs = [v.co for v in bm.verts]
        mn = Vector((min(p.x for p in xs), min(p.y for p in xs), min(p.z for p in xs)))
        mx = Vector((max(p.x for p in xs), max(p.y for p in xs), max(p.z for p in xs)))
        c = (mn + mx) / 2 if origin is None else Vector(origin)
        bmesh.ops.translate(bm, vec=-c, verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = smooth is not None
    if smooth is not None:
        me.use_auto_smooth = True
        me.auto_smooth_angle = D(smooth)
    me.materials.append(palette_material())
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    dims = o.dimensions
    print(f'[finalize] {name}: tris={tris} blender dims=({dims.x:.2f},{dims.y:.2f},{dims.z:.2f})'
          f' roblox=({dims.x:.2f},{dims.z:.2f},{dims.y:.2f})')
    return o


def export_glb(o):
    for ob in bpy.context.scene.objects:
        ob.select_set(ob == o)
    bpy.context.view_layer.objects.active = o
    path = f'{WORLD}/glb/{o.name}.glb'
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True,
                              export_yup=True, export_apply=True, export_texcoords=True,
                              export_normals=True, export_materials='EXPORT', export_colors=False)
    print('[export]', path)


def run(builders):
    """builders: dict name -> fn returning the finished object (via finalize).
    CLI: blender -b -P script.py -- [Name ...]"""
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    names = argv or list(builders)
    for n in names:
        clear()
        random.seed(zlib.crc32(n.encode()))
        o = builders[n]()
        assert o.name == n, (o.name, n)
        export_glb(o)


# ----------------------------------------------------------------- 2D outlines
def rsq(w, d, r, seg=4):
    """Rounded rectangle outline (w along X, d along Y), CCW, corner radius r."""
    pts = []
    for cx, cy, a0 in ((w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90),
                       (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)):
        for k in range(seg + 1):
            a = D(a0 + 90 * k / seg)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def circle(r, n=16):
    return [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n)) for k in range(n)]


def slab(pts, z0, z1, color='white'):
    """Extrude a (convex or simple) XY outline between z0 and z1."""
    bm = bmesh.new()
    vb = [bm.verts.new((x, y, z0)) for x, y in pts]
    vt = [bm.verts.new((x, y, z1)) for x, y in pts]
    n = len(pts)
    bm.faces.new(list(reversed(vb)))
    bm.faces.new(vt)
    for k in range(n):
        bm.faces.new((vb[k], vb[(k + 1) % n], vt[(k + 1) % n], vt[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return from_bm(bm, color)


def wall(outer, inner, z0, z1, color='white', inner_color=None, top_color=None):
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
    return from_bm(bm, lambda f: cmap[kind[f]])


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
