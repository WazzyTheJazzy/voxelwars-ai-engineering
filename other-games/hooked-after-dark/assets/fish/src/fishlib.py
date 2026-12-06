"""Shared geometry helpers for the HD brainrot fish (Blender 4.0, headless).

Parts are built as vertex/face lists in design space (modifiers applied at add-time). Each part
carries a *paint* (palette key or numpy painter, see texlib) evaluated per texel at bake time, a
local frame (for eyes / fins) and a texel-density weight. Builder.finalize() merges everything into
ONE mesh object; bakelib turns it into a UV-unwrapped, texture-baked single-material asset.
"""
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree
import texlib as T

# global resolution multiplier (build_fish tunes it per fish to land in the tri budget)
Q = [1.0]


def q(n, lo=3):
    return max(lo, int(round(n * Q[0])))


# ----------------------------------------------------------------- math utils
def V(*a):
    return Vector(a[0]) if len(a) == 1 else Vector(a)


def M(loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    """Matrix from location, euler rotation in DEGREES (XYZ) and scale."""
    if isinstance(scale, (int, float)):
        scale = (scale, scale, scale)
    r = Euler([math.radians(a) for a in rot], 'XYZ').to_matrix().to_4x4()
    s = Matrix.Diagonal((scale[0], scale[1], scale[2], 1))
    return Matrix.Translation(loc) @ r @ s


def look(loc, z_dir, up=(0, 0, 1)):
    """Matrix placing local +Z along z_dir, local +Y roughly toward `up`."""
    z = Vector(z_dir).normalized()
    up = Vector(up)
    if abs(z.dot(up.normalized())) > 0.99:
        up = Vector((0, 1, 0)) if abs(z.y) < 0.9 else Vector((1, 0, 0))
    x = up.cross(z).normalized()
    y = z.cross(x).normalized()
    m = Matrix((x, y, z)).transposed().to_4x4()
    m.translation = Vector(loc)
    return m


def catmull(pts, res, closed=False):
    pts = [tuple(p) for p in pts]
    n = len(pts)
    if n < 2:
        return pts
    out = []
    segs = n if closed else n - 1
    for i in range(segs):
        p0 = pts[(i - 1) % n] if closed else pts[max(i - 1, 0)]
        p1 = pts[i % n]
        p2 = pts[(i + 1) % n] if closed else pts[min(i + 1, n - 1)]
        p3 = pts[(i + 2) % n] if closed else pts[min(i + 2, n - 1)]
        for k in range(res):
            t = k / res
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 +
                                    (-a + 3 * b - 3 * c + d) * t3)
                             for a, b, c, d in zip(p0, p1, p2, p3)))
    if not closed:
        out.append(pts[-1])
    return out


def lerp(a, b, t):
    return a + (b - a) * t


def smoothstep(e0, e1, x):
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


# ------------------------------------------------------------- raw primitives
def _sec6(s):
    s = list(s)
    return s + [0, 0, 2][len(s) - 3:] if len(s) < 6 else s[:6]


def loft(sections, n=24, caps=True, rfn=None, scale_n=True):
    """Loft along +Y. sections: tuples (y, w, h, zc=0, xc=0, p=2). rfn(y, angle, i, j) -> radial scale."""
    n = q(n, 6) if scale_n else n
    verts, faces = [], []
    for i, s in enumerate(sections):
        y, w, h, zc, xc, p = _sec6(s)
        for j in range(n):
            a = 2 * math.pi * j / n
            c, sn = math.cos(a), math.sin(a)
            k = 1.0 if rfn is None else rfn(y, a, i, j)
            x = xc + k * w / 2 * math.copysign(abs(c) ** (2 / p), c)
            z = zc + k * h / 2 * math.copysign(abs(sn) ** (2 / p), sn)
            verts.append((x, y, z))
    ns = len(sections)
    for i in range(ns - 1):
        for j in range(n):
            a = i * n + j
            b = i * n + (j + 1) % n
            faces.append((a, b, b + n, a + n))
    if caps:
        for idx, ring in ((0, 0), (ns - 1, (ns - 1) * n)):
            y, w, h, zc, xc, p = _sec6(sections[idx])
            verts.append((xc, y, zc))
            pole = len(verts) - 1
            for j in range(n):
                faces.append((pole, ring + j, ring + (j + 1) % n))
    return verts, faces


def sections_smooth(ctrl, res=4):
    full = [tuple(_sec6(c)) for c in ctrl]
    return catmull(full, q(res, 1))


def ellipsoid(r=(1, 1, 1), seg=16, rings=10):
    if isinstance(r, (int, float)):
        r = (r, r, r)
    seg, rings = q(seg, 6), q(rings, 4)
    verts, faces = [], []
    verts.append((0, 0, -r[2]))
    for i in range(1, rings):
        th = math.pi * i / rings - math.pi / 2
        for j in range(seg):
            ph = 2 * math.pi * j / seg
            verts.append((r[0] * math.cos(th) * math.cos(ph), r[1] * math.cos(th) * math.sin(ph), r[2] * math.sin(th)))
    verts.append((0, 0, r[2]))
    top = len(verts) - 1
    for j in range(seg):
        faces.append((0, 1 + (j + 1) % seg, 1 + j))
    for i in range(rings - 2):
        for j in range(seg):
            a = 1 + i * seg + j
            b = 1 + i * seg + (j + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    base = 1 + (rings - 2) * seg
    for j in range(seg):
        faces.append((base + j, base + (j + 1) % seg, top))
    return verts, faces


def torus(R=1, r=0.3, seg=32, rseg=12, rfn=None):
    seg, rseg = q(seg, 8), q(rseg, 5)
    verts, faces = [], []
    for i in range(seg):
        u = 2 * math.pi * i / seg
        for j in range(rseg):
            v = 2 * math.pi * j / rseg
            k = 1.0 if rfn is None else rfn(u, v)
            rr = r * k
            verts.append(((R + rr * math.cos(v)) * math.cos(u), (R + rr * math.cos(v)) * math.sin(u), rr * math.sin(v)))
    for i in range(seg):
        for j in range(rseg):
            a = i * rseg + j
            b = i * rseg + (j + 1) % rseg
            c = ((i + 1) % seg) * rseg + (j + 1) % rseg
            d = ((i + 1) % seg) * rseg + j
            faces.append((a, b, c, d))
    return verts, faces


def cylinder(r=1, h=1, seg=16, r_top=None):
    seg = q(seg, 6)
    r_top = r if r_top is None else r_top
    verts, faces = [], []
    for z, rr in ((-h / 2, r), (h / 2, r_top)):
        for j in range(seg):
            a = 2 * math.pi * j / seg
            verts.append((rr * math.cos(a), rr * math.sin(a), z))
    for j in range(seg):
        faces.append((j, (j + 1) % seg, seg + (j + 1) % seg, seg + j))
    faces.append(tuple(reversed(range(seg))))
    faces.append(tuple(range(seg, 2 * seg)))
    return verts, faces


def cone(r=1, h=1, seg=8):
    seg = q(seg, 5)
    verts = [(r * math.cos(2 * math.pi * j / seg), r * math.sin(2 * math.pi * j / seg), 0) for j in range(seg)]
    verts.append((0, 0, h))
    faces = [(j, (j + 1) % seg, seg) for j in range(seg)]
    faces.append(tuple(reversed(range(seg))))
    return verts, faces


def fang(r=0.06, h=0.18, seg=8):
    """Rounded cartoon tooth along +Z (base at z=0)."""
    return tube([(0, 0, -r * 0.5), (0, 0, h * 0.45), (0, 0, h * 0.85), (0, 0, h)], [r, r * 0.8, r * 0.38, r * 0.12],
                seg=seg, res=2)


def box(size=(1, 1, 1)):
    x, y, z = [s / 2 for s in size]
    verts = [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)]
    faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    return verts, faces


def prism(outline, thick=0.1, z0=None):
    n = len(outline)
    lo = -thick / 2 if z0 is None else z0
    hi = lo + thick
    verts = [(u, v, lo) for u, v in outline] + [(u, v, hi) for u, v in outline]
    faces = [tuple(reversed(range(n))), tuple(range(n, 2 * n))]
    for j in range(n):
        faces.append((j, (j + 1) % n, n + (j + 1) % n, n + j))
    return verts, faces


def tube(points, radius=0.1, seg=8, res=3, caps=True, cap_round=True):
    """Sweep a circle along a Catmull-Rom smoothed polyline. radius: float or per-point list."""
    seg, res = q(seg, 8), q(res, 1)
    rads = radius if isinstance(radius, (list, tuple)) else [radius] * len(points)
    data = catmull([tuple(p) + (r,) for p, r in zip(points, rads)], res)
    P = [Vector(d[:3]) for d in data]
    R = [d[3] for d in data]
    n = len(P)
    Tn = []
    for i in range(n):
        if i == 0:
            t = P[1] - P[0]
        elif i == n - 1:
            t = P[-1] - P[-2]
        else:
            t = P[i + 1] - P[i - 1]
        Tn.append(t.normalized())
    ref = Vector((0, 0, 1)) if abs(Tn[0].z) < 0.9 else Vector((1, 0, 0))
    N = Tn[0].cross(ref).normalized()
    verts, faces = [], []
    for i in range(n):
        if i > 0:
            axis = Tn[i - 1].cross(Tn[i])
            if axis.length > 1e-8:
                ang = Tn[i - 1].angle(Tn[i])
                N = Matrix.Rotation(ang, 3, axis.normalized()) @ N
        Bv = Tn[i].cross(N)
        for j in range(seg):
            a = 2 * math.pi * j / seg
            off = N * math.cos(a) + Bv * math.sin(a)
            verts.append(tuple(P[i] + off * R[i]))
    for i in range(n - 1):
        for j in range(seg):
            a = i * seg + j
            b = i * seg + (j + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    if caps:
        for end, sgn in ((0, -1), (n - 1, 1)):
            ring = end * seg
            if cap_round:
                # two-step dome so caps are round, not pointy
                base = len(verts)
                for j in range(seg):
                    v = Vector(verts[ring + j]) - P[end]
                    verts.append(tuple(P[end] + v * 0.72 + Tn[end] * sgn * R[end] * 0.5))
                for j in range(seg):
                    a0, b0 = ring + j, ring + (j + 1) % seg
                    a1, b1 = base + j, base + (j + 1) % seg
                    faces.append((a0, b0, b1, a1) if sgn > 0 else (b0, a0, a1, b1))
                verts.append(tuple(P[end] + Tn[end] * sgn * R[end] * 0.72))
                pole = len(verts) - 1
                for j in range(seg):
                    faces.append((pole, base + j, base + (j + 1) % seg))
            else:
                verts.append(tuple(P[end]))
                pole = len(verts) - 1
                for j in range(seg):
                    faces.append((pole, ring + j, ring + (j + 1) % seg))
    return verts, faces


def smooth_outline(pts, res=4):
    return catmull(pts, q(res, 1), closed=True)


def densify(pts, step):
    out = []
    n = len(pts)
    for i in range(n):
        a, b = Vector(pts[i]), Vector(pts[(i + 1) % n])
        k = max(1, int(math.ceil((b - a).length / step)))
        for j in range(k):
            out.append(tuple(a.lerp(b, j / k)))
    return out


# ------------------------------------------------------------------- builder
class Builder:
    def __init__(self, name):
        self.name = name
        self.parts = []

    def add(self, geo, color, mat=None, mods=None, smooth=True, recalc=True, sub=0, tw=1.0, local=None, label=''):
        """color: palette key or texlib painter f(X)->(rgb,h). local: matrix whose inverse gives X.L
        (defaults to mat). tw: texel density weight for UV packing. sub: subdivision levels."""
        verts, faces = geo
        mods = list(mods or [])
        if sub:
            mods.append(('SUBSURF', dict(levels=sub, render_levels=sub, quality=3)))
        if mods:
            me = bpy.data.meshes.new('tmp')
            me.from_pydata([tuple(v) for v in verts], [], [tuple(f) for f in faces])
            me.update()
            ob = bpy.data.objects.new('tmp', me)
            bpy.context.scene.collection.objects.link(ob)
            for mtype, props in mods:
                md = ob.modifiers.new(mtype, mtype)
                for k, v in props.items():
                    setattr(md, k, v)
            dg = bpy.context.evaluated_depsgraph_get()
            ev = ob.evaluated_get(dg)
            me2 = bpy.data.meshes.new_from_object(ev)
            verts = [v.co.copy() for v in me2.vertices]
            faces = [tuple(p.vertices) for p in me2.polygons]
            bpy.data.objects.remove(ob)
            bpy.data.meshes.remove(me)
            bpy.data.meshes.remove(me2)
        m = mat if mat is not None else Matrix.Identity(4)
        wv = [m @ Vector(v) for v in verts]
        if recalc:
            wv, faces = _recalc(wv, faces)
        lm = local if local is not None else m
        part = dict(verts=wv, faces=[tuple(f) for f in faces], smooth=smooth, tw=tw,
                    local_inv=lm.inverted_safe(), label=label)
        self.parts.append(part)
        self.paint(len(self.parts) - 1, color)
        return len(self.parts) - 1

    def paint(self, idx, color):
        if isinstance(color, (tuple, list)):
            rgb = color
            color = lambda X: T.solid(X, rgb)
        if isinstance(color, str):
            T.C(color) if color not in T.MATS else None
        elif not callable(color):
            raise TypeError('paint must be a key or callable')
        self.parts[idx]['paint'] = color

    def deform(self, fn, parts=None):
        """fn(Vector) -> Vector applied to all (or given) parts' vertices. Paint uses pre-deform positions."""
        for i, p in enumerate(self.parts):
            if parts is None or i in parts:
                p.setdefault('rest', [v.copy() for v in p['verts']])
                p['verts'] = [fn(v.copy()) for v in p['verts']]

    def bvh(self, idx):
        p = self.parts[idx]
        return BVHTree.FromPolygons(p['verts'], p['faces'])

    def ray(self, idx, origin, direction, dist=100.0):
        hit = self.bvh(idx).ray_cast(Vector(origin), Vector(direction).normalized(), dist)
        return hit[0], hit[1]

    def surf(self, idx, origin, direction):
        loc, nrm = self.ray(idx, origin, direction)
        if loc is None:
            return Vector(origin), -Vector(direction).normalized()
        return loc, nrm

    def inside_out(self):
        bad = []
        for i, p in enumerate(self.parts):
            vol = 0.0
            for f in p['faces']:
                a = p['verts'][f[0]]
                for k in range(1, len(f) - 1):
                    vol += a.dot(p['verts'][f[k]].cross(p['verts'][f[k + 1]])) / 6.0
            if vol < -1e-7:
                bad.append((i, p['label'], vol))
        return bad

    def floating(self, tol=0.02):
        """Parts that neither overlap nor touch any other part (would float when the fish wiggles)."""
        trees = [self.bvh(i) for i in range(len(self.parts))]
        # union-find over touching parts; everything must connect to part 0's group
        parent = list(range(len(self.parts)))

        def find(a):
            while parent[a] != a:
                parent[a] = parent[parent[a]]
                a = parent[a]
            return a
        boxes = []
        for p in self.parts:
            vs = p['verts']
            boxes.append((Vector([min(v[k] for v in vs) - tol for k in range(3)]),
                          Vector([max(v[k] for v in vs) + tol for k in range(3)])))
        for i in range(len(self.parts)):
            for j in range(i + 1, len(self.parts)):
                a, b = boxes[i], boxes[j]
                if any(a[1][k] < b[0][k] or b[1][k] < a[0][k] for k in range(3)):
                    continue
                if find(i) == find(j):
                    continue
                touch = bool(trees[i].overlap(trees[j]))
                if not touch:
                    # near contact: any vertex of the smaller part within tol of the other
                    small, big = (i, j) if len(self.parts[i]['verts']) < len(self.parts[j]['verts']) else (j, i)
                    for v in self.parts[small]['verts'][::3]:
                        hit = trees[big].find_nearest(v, tol)
                        if hit[0] is not None:
                            touch = True
                            break
                if touch:
                    parent[find(i)] = find(j)
        groups = {}
        for i in range(len(self.parts)):
            groups.setdefault(find(i), []).append(i)
        main = max(groups.values(), key=lambda g: sum(len(self.parts[i]['faces']) for i in g))
        return [(i, self.parts[i]['label']) for g in groups.values() if g is not main for i in g]

    def tris(self):
        return sum(len(f) - 2 for p in self.parts for f in p['faces'])

    def finalize(self, length=4.0, auto_smooth=62):
        verts, rest, faces, pid, smooth = [], [], [], [], []
        for k, p in enumerate(self.parts):
            off = len(verts)
            verts.extend(p['verts'])
            rest.extend(p.get('rest', p['verts']))
            for f in p['faces']:
                faces.append(tuple(i + off for i in f))
                pid.append(k)
                smooth.append(p['smooth'])
        mn = Vector([min(v[k] for v in verts) for k in range(3)])
        mx = Vector([max(v[k] for v in verts) for k in range(3)])
        s = length / (mx.y - mn.y) if length else 1.0
        ctr = (mn + mx) / 2
        self.norm = (s, ctr.copy())
        fverts = [(v - ctr) * s for v in verts]
        self.eye_y = [((Vector(e) - ctr) * s).y for e in getattr(self, 'eye_pos', [])]
        me = bpy.data.meshes.new(self.name)
        me.from_pydata([tuple(v) for v in fverts], [], faces)
        me.update()
        a = me.attributes.new('part', 'INT', 'FACE')
        a.data.foreach_set('value', pid)
        r = me.attributes.new('rest', 'FLOAT_VECTOR', 'POINT')
        r.data.foreach_set('vector', [c for v in rest for c in v])
        for poly, sm in zip(me.polygons, smooth):
            poly.use_smooth = sm
        if hasattr(me, 'use_auto_smooth'):
            me.use_auto_smooth = True
            me.auto_smooth_angle = math.radians(auto_smooth)
        me.validate()
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def _face_normal(pts):
    n = Vector()
    for i in range(len(pts)):
        a, b = pts[i], pts[(i + 1) % len(pts)]
        n.x += (a.y - b.y) * (a.z + b.z)
        n.y += (a.z - b.z) * (a.x + b.x)
        n.z += (a.x - b.x) * (a.y + b.y)
    return n.normalized() if n.length > 1e-12 else Vector((0, 0, 1))


def _recalc(verts, faces):
    bm = bmesh.new()
    bv = [bm.verts.new(v) for v in verts]
    for f in faces:
        try:
            bm.faces.new([bv[i] for i in f])
        except ValueError:
            pass
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bad = [f for f in bm.faces if f.calc_area() < 1e-10]
    if bad:
        bmesh.ops.delete(bm, geom=bad, context='FACES')
    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context='VERTS')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.verts.index_update()
    nv = [v.co.copy() for v in bm.verts]
    nf = [tuple(v.index for v in f.verts) for f in bm.faces]
    bm.free()
    return nv, nf


# --------------------------------------------------------- shared fish parts
def lid_geo(cover=25.0, side=4.0, roll=0.0, R1=1.08, R0=0.95, seg=30, back=55.0, lower=False):
    """Upper eyelid shell around a unit sphere (eye-local: +Z out, +Y up).
    The lid edge passes the front of the eye at elevation `cover` (deg) and the sides at `side`;
    roll (deg) tilts it (angry / sleepy). lower=True mirrors it into a lower lid."""
    seg = q(seg, 10)
    e, sd = math.radians(cover), math.radians(side)
    ay = 1.0
    az = ay * (math.sin(sd) - math.sin(e)) / max(math.cos(e), 1e-6)
    A = Vector((0, ay, az)).normalized()
    alpha = math.acos(max(-1.0, min(1.0, A.y * math.sin(sd))))
    A = Matrix.Rotation(math.radians(roll), 3, 'Z') @ A
    if lower:
        A = Vector((A.x, -A.y, A.z))
    B1 = A.cross(Vector((0, 0, 1)))
    if B1.length < 1e-6:
        B1 = Vector((1, 0, 0))
    B1.normalize()
    B2 = A.cross(B1).normalized()
    prof = []  # (theta, rho) or explicit point builder
    n_out = q(7, 4)
    for i in range(1, n_out + 1):
        prof.append(('p', alpha * i / n_out, R1))
    w = (R1 - R0) / 2
    Rm = (R1 + R0) / 2
    n_lip = q(6, 4)
    for i in range(1, n_lip):
        prof.append(('lip', math.pi * i / n_lip, None))
    for i in range(4):  # inner surface back to the pole (closed shell, hidden inside the eyeball)
        prof.append(('p', alpha * (1 - i / 4.0) + 0.02 * (i / 4.0), R0))
    verts, faces = [], []
    for kind, a, rho in prof:
        for j in range(seg):
            ph = 2 * math.pi * j / seg
            Bp = B1 * math.cos(ph) + B2 * math.sin(ph)
            if kind == 'p':
                d = A * math.cos(a) + Bp * math.sin(a)
                verts.append(tuple(d * rho))
            else:
                rad = A * math.cos(alpha) + Bp * math.sin(alpha)
                tan = -A * math.sin(alpha) + Bp * math.cos(alpha)
                c = rad * Rm
                p = c + w * (math.cos(a) * rad + math.sin(a) * tan)
                verts.append(tuple(p))
    nr = len(prof)
    for i in range(nr - 1):
        for j in range(seg):
            a0 = i * seg + j
            b0 = i * seg + (j + 1) % seg
            faces.append((a0, b0, b0 + seg, a0 + seg))
    verts.append(tuple(A * R1))
    pole = len(verts) - 1
    for j in range(seg):
        faces.append((pole, j, (j + 1) % seg))
    verts.append(tuple(A * R0))
    pole2 = len(verts) - 1
    last = (nr - 1) * seg
    for j in range(seg):
        faces.append((pole2, last + (j + 1) % seg, last + j))
    return verts, faces


def eye(B, pos, direction, r, pupil=0.58, sclera='sclera', pupil_col='black', hl='white',
        squash=(1.0, 1.1), look_off=(0.0, 0.0), slit=False, up=(0, 0, 1), iris='iris_brown',
        lid=None, lid_cover=24.0, lid_roll=0.0, lid_side=14.0, lower_lid=None, lower_cover=48.0, tw=3.0):
    """Glossy cartoon eye: high-res sclera with a cornea bulge; iris, pupil and highlights are painted
    (baked) in the texture. lid = paint for the upper eyelid shell (None = no lid)."""
    d = Vector(direction).normalized()
    m = look(pos, d, up)
    B.__dict__.setdefault('eye_pos', []).append(Vector(pos))
    if sclera == 'white':
        sclera = 'sclera'
    sq = (squash[0], squash[1])
    rx, ry, rz = r * sq[0], r * sq[1], r * 0.9
    v, f = ellipsoid((rx, ry, rz), 30, 20)
    lo = look_off
    vv = []
    for p in v:
        x, y, z = p
        if z > 0:
            uu, ww = x / rx - lo[0], y / ry - lo[1]
            rho = math.sqrt(uu * uu + ww * ww) / (pupil * 1.05)
            z += r * 0.07 * max(0.0, 1 - rho * rho) ** 1.5
        vv.append((x, y, z))
    B.add((vv, f), T.eye_paint(r, sq, lo, pupil, iris, sclera, slit), m, tw=tw, label='eye')
    if lid is not None:
        lg = lid_geo(lid_cover, lid_side, lid_roll)
        sm = m @ Matrix.Diagonal((rx, ry, rz, 1.0))
        B.add(lg, lid, sm, tw=1.5, label='lid')
    if lower_lid is not None:
        lg = lid_geo(lower_cover, lid_side, 0.0, R1=1.06, back=40.0, seg=24, lower=True)
        sm = m @ Matrix.Diagonal((rx, ry, rz, 1.0))
        B.add(lg, lower_lid, sm, tw=1.2, label='lid_low')
    return m


def fin(B, outline, thick, color, mat, bevel=None, res=3, smooth_pts=True, focus=None, ribs=None,
        edge=None, rib_col=None, scallop=0.05, spots=None, edge_mix=0.35, label='fin'):
    """Ribbed membrane fin. outline (u,v) in the plane of `mat` (local Z = thickness).
    Rays fan out from a focus behind the root edge; ribs follow the rays, edge is scalloped and
    thin, root is thick. color: palette key or painter used as the membrane base."""
    pts = smooth_outline(outline, res) if smooth_pts else densify(outline, 0.08)
    pts = [Vector(p) for p in pts]
    n = len(pts)
    if focus is None:
        # root edge: the outline edge closest to the local origin (ties -> longest)
        best = None
        for i, a in enumerate([Vector(p) for p in outline]):
            b = Vector(outline[(i + 1) % len(outline)])
            ab = b - a
            t = max(0.0, min(1.0, (-a).dot(ab) / max(ab.length_squared, 1e-12)))
            dist = (a + ab * t).length
            key = (round(dist, 4), -ab.length)
            if best is None or key < best[0]:
                best = (key, a, b)
        _, a, b = best
        mid = (a + b) / 2
        cen = sum(pts, Vector((0, 0))) / n
        nrm = Vector((-(b - a).y, (b - a).x)).normalized()
        if nrm.dot(cen - mid) < 0:
            nrm = -nrm
        height = max((p - mid).dot(nrm) for p in pts)
        O = mid - nrm * (0.5 * (b - a).length + 0.25 * height)
    else:
        O = Vector(focus)
    ang = [math.atan2((p - O).y, (p - O).x) for p in pts]
    ref = math.atan2((sum(pts, Vector((0, 0))) / n - O).y, (sum(pts, Vector((0, 0))) / n - O).x)
    ang = [ref + ((x - ref + math.pi) % (2 * math.pi) - math.pi) for x in ang]
    a0, a1 = min(ang), max(ang)
    rmax = max((p - O).length for p in pts)
    span = (a1 - a0) * rmax
    K = max(12, min(72, int(span * 26 * Q[0])))
    S = q(7, 4)
    eps = 1e-4
    a_tab, rin, rout = [], [], []
    for k in range(K + 1):
        a = a0 + eps + (a1 - a0 - 2 * eps) * k / K
        dvec = Vector((math.cos(a), math.sin(a)))
        hits = []
        for i in range(n):
            p, q2 = pts[i], pts[(i + 1) % n]
            e = q2 - p
            den = dvec.x * e.y - dvec.y * e.x
            if abs(den) < 1e-12:
                continue
            w = p - O
            t = (w.x * e.y - w.y * e.x) / den
            s = (w.x * dvec.y - w.y * dvec.x) / den
            if t > 0 and -1e-9 <= s <= 1 + 1e-9:
                hits.append(t)
        if len(hits) < 2:
            hits = [min(hits or [0.0]), max(hits or [0.0])]
        a_tab.append(a)
        rin.append(min(hits))
        rout.append(max(hits))
    # ribs
    nr = ribs if ribs is not None else max(3, min(9, int(round(span / 0.2))))
    rib_a = [a0 + (a1 - a0) * (i + 0.5) / nr for i in range(nr)]
    spacing = (a1 - a0) / nr

    def ridge(a, width):
        return max(math.exp(-(((a - ra) / (spacing * width)) ** 2)) for ra in rib_a)
    verts, faces = [], []
    ht = thick / 2
    for k in range(K + 1):
        a = a_tab[k]
        dvec = Vector((math.cos(a), math.sin(a)))
        kk = k / K
        tk = math.sqrt(max(0.0, 1 - abs(2 * kk - 1) ** 6))
        rg = ridge(a, 0.22)
        sc_ = 1 - scallop * (1 - ridge(a, 0.55))
        r_o = rin[k] + (rout[k] - rin[k]) * sc_
        rout[k] = r_o
        for side in (1, -1):
            for si in range(S + 1):
                s = si / S
                rr = rin[k] + (r_o - rin[k]) * s
                prof = (1 - 0.55 * s) * math.sqrt(max(0.0, 1 - s ** 5))
                z = side * (ht * prof * tk + thick * 0.22 * rg * prof * tk)
                p = O + dvec * rr
                verts.append((p.x, p.y, z))
    stride = 2 * (S + 1)

    def vid(k, side, si):
        return k * stride + (0 if side > 0 else S + 1) + si
    for k in range(K):
        for si in range(S):
            faces.append((vid(k, 1, si), vid(k + 1, 1, si), vid(k + 1, 1, si + 1), vid(k, 1, si + 1)))
            faces.append((vid(k, -1, si), vid(k, -1, si + 1), vid(k + 1, -1, si + 1), vid(k + 1, -1, si)))
        # root wall
        faces.append((vid(k, 1, 0), vid(k, -1, 0), vid(k + 1, -1, 0), vid(k + 1, 1, 0)))
    # weld outer rim (s=1) and the angular ends (both sides coincide there)
    paint = T.fin_paint(color, (O.x, O.y), rib_a, a_tab, rin, rout, edge=edge, rib_col=rib_col,
                        spots=spots, edge_mix=edge_mix)
    return B.add((verts, faces), paint, mat, label=label)


def rbox(B, size, color, mat, bevel=0.1, segs=3, **kw):
    return B.add(box(size), color, mat,
                 mods=[('BEVEL', dict(width=bevel, segments=q(segs + 1, 2), limit_method='NONE'))], **kw)


def rcyl(B, r, h, color, mat, seg=24, bevel=0.05, segs=2, r_top=None, **kw):
    return B.add(cylinder(r, h, seg, r_top), color, mat,
                 mods=[('BEVEL', dict(width=bevel, segments=q(segs + 1, 2), limit_method='ANGLE',
                                      angle_limit=math.radians(40)))], **kw)


def lips(B, pts, r=0.05, lip='lip', inner='mouth', up=(0, 0, 1), seg=10):
    """Mouth: dark crease tube with a plump upper and lower lip over it."""
    upv = Vector(up).normalized()
    n = len(pts)
    rr = [r * (0.55 + 0.45 * math.sin(math.pi * (i + 0.5) / n) ** 0.5) for i in range(n)]
    B.add(tube(pts, [x * 0.75 for x in rr], seg=seg), inner, label='mouth')
    top = [tuple(Vector(p) + upv * r * 0.62) for p in pts]
    bot = [tuple(Vector(p) - upv * r * 0.62) for p in pts]
    B.add(tube(top, [x * 0.8 for x in rr], seg=seg), lip, label='lip')
    B.add(tube(bot, [x * 0.72 for x in rr], seg=seg), lip, label='lip')


def gill(B, body, y, z0, z1, color, bow=0.08, r=0.032, mirror=True, n=5):
    """Raised gill-cover ridge arcs on the body flanks (ray-cast)."""
    for sx in ((1, -1) if mirror else (1,)):
        pts = []
        for i in range(n):
            t = i / (n - 1)
            z = z0 + (z1 - z0) * t
            yy = y + bow * math.sin(math.pi * t)
            loc, nrm = B.ray(body, (sx * 5, yy, z), (-sx, 0, 0))
            if loc is not None:
                pts.append(tuple(loc - nrm * r * 0.35))
        if len(pts) >= 3:
            B.add(tube(pts, [r * 0.6] + [r] * (len(pts) - 2) + [r * 0.6], seg=8, res=3), color, label='gill')


def brow(B, pts, r=0.06, color='charcoal'):
    n = len(pts)
    rads = [r * (0.55 + 0.45 * math.sin(math.pi * i / (n - 1))) for i in range(n)]
    return B.add(tube(pts, rads, seg=10, res=3), color, label='brow')


# ------------------------------------------------------------ more helpers
def plane_yz(loc=(0, 0, 0)):
    """Local (u,v,w) -> world (x=w, y=u, z=v): 2D outlines drawn in side view (u=+Y back, v=up)."""
    return Matrix(((0, 0, 1, loc[0]), (1, 0, 0, loc[1]), (0, 1, 0, loc[2]), (0, 0, 0, 1)))


MIRROR_X = Matrix.Diagonal((-1, 1, 1, 1))


def add_mirror(B, geo, color, mat, **kw):
    a = B.add(geo, color, mat, **kw)
    b = B.add(geo, color, MIRROR_X @ mat, **kw)
    return a, b


def offset_outline(pts, d):
    n = len(pts)
    out = []
    for i in range(n):
        p0, p1, p2 = Vector(pts[i - 1]), Vector(pts[i]), Vector(pts[(i + 1) % n])
        t = (p2 - p0)
        if t.length < 1e-9:
            out.append(pts[i]); continue
        t.normalize()
        nrm = Vector((-t.y, t.x))
        out.append(tuple(p1 + nrm * d))
    return out


def surface_points(B, idx, origins, direction, inset=0.0):
    pts = []
    for o in origins:
        loc, nrm = B.ray(idx, o, direction)
        if loc is not None:
            pts.append(tuple(loc - nrm * inset))
    return pts


def stud(B, idx, origin, direction, geo, color, sink=0.3, scale_along=1.0, spin=0.0, **kw):
    loc, nrm = B.ray(idx, origin, direction)
    if loc is None:
        return None
    m = look(loc - nrm * sink, nrm) @ M(rot=(0, 0, spin))
    return B.add(geo, color, m, **kw)


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
