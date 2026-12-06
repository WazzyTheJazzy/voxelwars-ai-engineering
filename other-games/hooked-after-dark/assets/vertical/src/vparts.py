"""Extra helpers for Group C (vertical).  Builds on lib.py (copied from assets/world/src,
only WORLD -> assets/vertical and the numpy path changed)."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *

EXTRA_PATH = WORLD + '/src/extra_notes.json'


def note(name, **kw):
    """Store extra manifest fields for an asset (merged by tools.py manifest)."""
    ex = json.load(open(EXTRA_PATH)) if os.path.exists(EXTRA_PATH) else {}
    ex.setdefault(name, {}).update(kw)
    json.dump(ex, open(EXTRA_PATH, 'w'), indent=1)


def hull(points, color='gray'):
    """Convex hull of a point cloud -> faceted rock chunk."""
    bm = bmesh.new()
    for p in points:
        bm.verts.new(p)
    r = bmesh.ops.convex_hull(bm, input=bm.verts)
    # drop interior leftovers
    for v in [v for v in bm.verts if not v.link_faces]:
        bm.verts.remove(v)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return from_bm(bm, color)


def rock_points(sx, sy, sz, n=18, seed=0, flat_bottom=True, top_jag=0.0):
    """Random points on a squashed superellipsoid -> good chunky hull rock."""
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        u = rnd.uniform(0, 2 * math.pi)
        v = rnd.uniform(-1, 1)
        w = math.sqrt(max(0, 1 - v * v))
        k = rnd.uniform(0.8, 1.0)
        x, y, z = math.cos(u) * w * k, math.sin(u) * w * k, v * k
        # boxier than a sphere
        x = math.copysign(abs(x) ** 0.7, x); y = math.copysign(abs(y) ** 0.7, y); z = math.copysign(abs(z) ** 0.8, z)
        pts.append(Vector((x * sx / 2, y * sy / 2, z * sz / 2)))
    if flat_bottom:
        for c in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            pts.append(Vector((c[0] * sx * 0.38 * rnd.uniform(0.8, 1), c[1] * sy * 0.38 * rnd.uniform(0.8, 1), -sz / 2)))
    if top_jag:
        for i in range(2):
            pts.append(Vector((rnd.uniform(-0.2, 0.2) * sx, rnd.uniform(-0.2, 0.2) * sy, sz / 2 + top_jag * rnd.uniform(0.5, 1))))
    return pts


def color_faces(o, fn):
    """fn(face) -> color name (face normals are valid)."""
    bm = bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    color_bm(bm, fn)
    bm.to_mesh(o.data); bm.free()
    return o


def rock_colors(moss_thr=0.62, moss='moss', top='light_gray', side='gray', under='dark_gray', seed=0, noise_amt=0.0):
    def f(face):
        n = face.normal
        c = face.calc_center_median()
        nz = n.z + noise_amt * noise.noise(c * 0.4 + Vector((seed, seed, 0)))
        if moss and nz > moss_thr:
            return moss
        if n.z > 0.35:
            return top
        if n.z < -0.35:
            return under
        return side
    return f


def union_all(objs):
    base = objs[0]
    for o in objs[1:]:
        m = base.modifiers.new('u', 'BOOLEAN'); m.operation = 'UNION'; m.object = o; m.solver = 'EXACT'
        apply_mods(base)
        bpy.data.objects.remove(o, do_unlink=True)
    return base


def bbox(objs):
    pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return mn, mx


def fit(objs, roblox_size, uniform=False):
    """Scale parts (about their bbox center) so the bbox matches roblox (x, y_up, z) size."""
    mn, mx = bbox(objs)
    d = mx - mn
    c = (mn + mx) / 2
    s = Vector((roblox_size[0] / d.x, roblox_size[2] / d.y, roblox_size[1] / d.z))
    if uniform:
        k = min(s); s = Vector((k, k, k))
    M = Matrix.Translation(c) @ Matrix.Diagonal((s.x, s.y, s.z, 1)) @ Matrix.Translation(-c)
    for o in objs:
        o.data.transform(M)
        if s.x * s.y * s.z < 0:
            o.data.flip_normals()
        o.data.update()
    return s


def crystal(r, h, tip, loc, tilt=(0, 0), color='purple', side2=None, seg=6, spin=0, base_sink=0.6):
    """Hexagonal crystal: prism + pointed tip, alternate facet colors for a cut-gem look."""
    bm = bmesh.new()
    ring0, ring1 = [], []
    for k in range(seg):
        a = 2 * math.pi * k / seg + D(spin)
        ring0.append(bm.verts.new((r * 0.92 * math.cos(a), r * 0.92 * math.sin(a), -base_sink)))
        ring1.append(bm.verts.new((r * math.cos(a), r * math.sin(a), h)))
    apex = bm.verts.new((0, 0, h + tip))
    kind = {}
    for k in range(seg):
        k1 = (k + 1) % seg
        kind[bm.faces.new((ring0[k], ring0[k1], ring1[k1], ring1[k]))] = k % 2
        kind[bm.faces.new((ring1[k], ring1[k1], apex))] = 2 + k % 2
    bm.faces.new(list(reversed(ring0)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    c2 = side2 or color

    def cf(f):
        kk = kind.get(f, 0)
        return color if kk in (0, 3) else c2
    o = from_bm(bm, cf)
    o.data.transform(Matrix.Translation(loc) @ Euler((D(tilt[0]), D(tilt[1]), 0)).to_matrix().to_4x4())
    return o


def eye(r, loc, look=(0, -1, 0), pupil=0.55, color_sclera='white'):
    """Cartoon eye (sclera + pupil + highlight) facing `look`."""
    look = Vector(look).normalized()
    q = look.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    parts = []
    s = sphere((r, r, r * 0.6), color=color_sclera, seg=14, rings=8)
    p = sphere((r * pupil, r * pupil, r * 0.35), loc=(0, 0, r * 0.38), color='black', seg=12, rings=6)
    h = sphere((r * 0.2, r * 0.2, r * 0.1), loc=(r * 0.2, r * 0.25, r * 0.6), color='white', seg=8, rings=4)
    for o in (s, p, h):
        o.data.transform(Matrix.Translation(loc) @ q)
        parts.append(o)
    return parts


def facet_rock(sx, sy, sz, seed=0, n=30, cuts=1, amt=0.07, loc=(0, 0, 0), rotz=0.0, flat_bottom=True, top_jag=0.0):
    """Angular hull, subdivided once and noise-displaced -> chunky low-poly rock with many facets."""
    pts = rock_points(sx, sy, sz, n=n, seed=seed, flat_bottom=flat_bottom, top_jag=top_jag)
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    bmesh.ops.convex_hull(bm, input=bm.verts)
    for v in [v for v in bm.verts if not v.link_faces]:
        bm.verts.remove(v)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    if cuts:
        bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
        bmesh.ops.triangulate(bm, faces=bm.faces)
    off = Vector((seed * 3.7, seed * 1.3, seed * 0.7))
    S = Vector((sx, sy, sz))
    m = min(sx, sy, sz)
    zmin = -sz / 2
    for v in bm.verts:
        d = noise.noise_vector(v.co * (2.2 / m) + off)
        k = 0.0 if (flat_bottom and v.co.z < zmin + 1e-3) else 1.0
        v.co += Vector((d.x * sx, d.y * sy, d.z * sz * k)) * amt
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = from_bm(bm, 'gray')
    o.data.transform(Matrix.Translation(loc) @ Matrix.Rotation(D(rotz), 4, 'Z'))
    return o
