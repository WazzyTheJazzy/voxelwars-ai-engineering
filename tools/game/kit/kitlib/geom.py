"""kitlib.geom: Kit-quality geometry: Piece and comp (named components with roles), convex solids cut for Roblox's vertex weld
(WELD_GAP), the primitives (obox, prism, rod, blob, plate, frustum, lame, domes, shells), body rings and straps,
the trims (to the part, buried faces) and the normals.

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import math

import numpy as np
from mathutils import Matrix, Vector
from .rig import SIDE_N, SIDE_NEXT, cape_cut, side_of

RIGHT_BELT_MAX = 0.015
WELD_GAP = 0.015


# ─── The convex kernel (T64's weld cut; after make_world_kit.py sp_convex) ───

ROLES = ("SHELL", "TRIM", "FASTENING", "DETAIL")


class Piece:
    """One gear mesh under construction, in its part's frame: vertices, faces and their components, and its solids."""

    def __init__(self, key):
        self.key = key
        self.v = []
        self.f, self.fpoly, self.fn, self.fgroup, self.frank, self.fcomp, self.fsolid, self.fmat = [], [], [], [], [], [], [], []
        self.solids = []  # (planes (M, 4): n.x n.y n.z d, so n.p <= d inside; lo, hi; comp)
        self.solid_pts = []  # per solid, every corner of the polygons it made (before any trim): check 16's thickness
        self.comps = []
        self.cur = None
        self.flat_tags = {}

    def vert(self, p):
        self.v.append(Vector(p))
        return len(self.v) - 1

    @property
    def tris(self):
        return sum(len(f) - 2 for f in self.f)


class comp:
    """A named component of a piece: with comp(P, "rim", "TRIM", "blued", ...): every solid made inside belongs to it.
    stack: repeated hardware with one shape shares one set of charts (frame = (origin, x, y, z) of this instance).
    stitch: stitch rows 0.04 in from its faces' edges. decal: fn(pos, nrm) -> (rgb, alpha) painted on its texels.
    grain: a wood or brushed-steel direction. bevel: the chamfer its hard edges carry (check 13). wrap: (part, y) when it
    closes round a limb. relief: 'free' for a piece that stands on nothing (a hanging hammer, a brim)."""

    def __init__(self, P, name, role, mat, **kw):
        if role not in ROLES:
            raise RuntimeError("%s: role %s" % (name, role))
        self.P, self.row = P, dict(name=name, role=role, mat=mat, **kw)

    def __enter__(self):
        P = self.P
        self.prev = P.cur
        self.row["index"] = len(P.comps)
        self.row["faces"], self.row["solids"] = [], []
        P.comps.append(self.row)
        P.cur = self.row["index"]
        return self.row

    def __exit__(self, *a):
        self.P.cur = self.prev
        return False


def _basis(n):
    n = Vector(n).normalized()
    a = Vector((0.0, 1.0, 0.0)) if abs(n.y) < 0.9 else Vector((0.0, 0.0, -1.0))
    e1 = a.cross(n).normalized()
    e2 = n.cross(e1).normalized()
    return e1, e2


def _clip(poly, n, d):
    out = []
    m = len(poly)
    for i in range(m):
        a, b = poly[i], poly[(i + 1) % m]
        da, db = n.dot(a) - d, n.dot(b) - d
        if da <= 0.0:
            out.append(a)
        if (da < 0.0 < db) or (db < 0.0 < da):
            out.append(a + (b - a) * (da / (da - db)))
    clean = []
    for p in out:
        if not clean or (p - clean[-1]).length > 1e-7:
            clean.append(p)
    if len(clean) > 1 and (clean[0] - clean[-1]).length <= 1e-7:
        clean.pop()
    return clean


_GROUP = [0]


def new_group():
    _GROUP[0] += 1
    return _GROUP[0]


def gap_for(half_min):
    """The weld gap a solid of this smallest half size carries: WELD_GAP, or for small hardware a fifth of its half size
    and never under 0.004 (forty times the 1e-4 the weld merges at), so a rivet or a lace keeps its size."""
    return min(WELD_GAP, max(0.004, 0.2 * half_min))


def convex(P, faces, big=6.0, solid=True, gap=None):
    """faces: dicts n, d, rank, k, skip, group, tag, mat. As make_world_kit.sp_convex: face i lies on its plane moved
    k * WELD_GAP inward and runs to every other face j's plane (j's moved plane when j ranks above i or shares its group,
    its true plane otherwise). Returns the polygons made. Registers the solid (and its component) for the checks."""
    if P.cur is None:
        raise RuntimeError("%s: a solid outside any component" % P.key)
    crow = P.comps[P.cur]
    g = WELD_GAP if gap is None else gap
    planes = [(Vector(f["n"]).normalized(), f["d"]) for f in faces]
    shared, made = {}, {}
    sid = len(P.solids)
    for i, f in enumerate(faces):
        if f.get("skip"):
            continue
        n, d = planes[i]
        di = d - f.get("k", 1) * g
        e1, e2 = _basis(n)
        c = n * di
        poly = [c + (e1 * a + e2 * b) * big for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for j, h in enumerate(faces):
            if j == i:
                continue
            nj, dj = planes[j]
            same = f.get("group") is not None and h.get("group") == f.get("group")
            s = h.get("k", 1) * g if (same or (h["rank"], -j) > (f["rank"], -i)) else 0.0
            poly = _clip(poly, nj, dj - s)
            if len(poly) < 3:
                break
        if len(poly) < 3:
            continue
        area = 0.0
        for q in range(1, len(poly) - 1):
            area += (poly[q] - poly[0]).cross(poly[q + 1] - poly[0]).length / 2
        if area < 1e-6:
            continue
        ids = []
        grp = f.get("group")
        for p in poly:
            if grp is not None:  # one vertex for every corner the group's faces share (merged within 2e-6, not rounded)
                lst = shared.setdefault(grp, [])
                hit = None
                for vid in lst:
                    if (P.v[vid] - p).length < 2e-6:
                        hit = vid
                        break
                if hit is None:
                    hit = P.vert(p)
                    lst.append(hit)
                ids.append(hit)
            else:
                ids.append(P.vert(p))
        keep = [q for q in range(len(ids)) if ids[q] != ids[q - 1]]
        if len(keep) < 3:
            continue
        ids, poly = [ids[q] for q in keep], [P.v[ids[q]].copy() if grp is not None else poly[q] for q in keep]
        if grp is None:
            ids, poly = drop_collinear(ids, poly)
        if len(ids) < 3:
            continue
        P.f.append(tuple(ids))
        P.fpoly.append([Vector(p) for p in poly])
        P.fn.append(n.copy())
        P.fgroup.append(grp)
        P.frank.append(f["rank"])
        P.fcomp.append(P.cur)
        P.fsolid.append(sid)
        P.fmat.append(f.get("mat") or crow["mat"])
        crow["faces"].append(len(P.f) - 1)
        if f.get("tag"):
            P.flat_tags[len(P.f) - 1] = f["tag"]
        made[i] = poly
    if solid:
        arr = np.array([[n.x, n.y, n.z, d] for n, d in planes])
        pts = [p for poly in made.values() for p in poly]
        if pts:
            lo = np.min(np.array([tuple(p) for p in pts]), axis=0)
            hi = np.max(np.array([tuple(p) for p in pts]), axis=0)
            P.solids.append((arr, lo, hi, P.cur, g))
            P.solid_pts.append(np.array([tuple(p) for p in pts]))
            crow["solids"].append(sid)
    return made


def drop_collinear(ids, poly, eps=2e-6):
    """Removes corners that lie on the line of their neighbours (a zero-area sliver once triangulated)."""
    changed = True
    while changed and len(poly) > 3:
        changed = False
        for q in range(len(poly)):
            a, b, c = poly[q - 1], poly[q], poly[(q + 1) % len(poly)]
            if (b - a).cross(c - b).length < eps * max((c - a).length, 1e-9):
                del poly[q]
                del ids[q]
                changed = True
                break
    return ids, poly


def no_weld_bevel(b, gap=WELD_GAP):
    """A chamfer of 1 or 2 x the weld gap puts a face's cut corner on its neighbour's: a shared position (make_world_kit)."""
    for m in (1, 2):
        if b > 0 and abs(b - m * gap) < min(0.0015, gap * 0.3):
            raise RuntimeError("a bevel of %.4f is %d x the weld gap %.4f: the weld would round that corner" % (b, m, gap))


def safe_bevel(b, half_min, gap=None):
    """The largest legal bevel up to b that a solid of this smallest half size can carry."""
    g = gap_for(half_min) if gap is None else gap
    fit = (half_min - g) / 1.8
    b = min(b, fit)
    for m in (2, 1):
        if b > 0 and abs(b - m * g) < min(0.0016, g * 0.32):
            b = m * g - min(0.0035, g * 0.4)
    return round(b, 4) if b >= 0.006 else 0.0


def legal_bevel(b, gap):
    """b moved off 1 and 2 x the gap (the weld rule)."""
    for m in (2, 1):
        if b > 0 and abs(b - m * gap) < min(0.0016, gap * 0.32):
            b = m * gap - min(0.0035, gap * 0.4)
    return round(b, 4) if b >= 0.006 else 0.0


def fc(n, p, rank=10, k=1, skip=False, group=None, mat=None, tag=None):
    n = Vector(n).normalized()
    f = {"n": n, "d": n.dot(Vector(p)), "rank": rank, "k": k, "skip": skip, "group": group, "tag": tag}
    if mat:
        f["mat"] = mat
    return f


def note_bevel(P, b, size):
    """Records a hard-edge chamfer on the current component (check 13 reads the smallest and the size it sat on)."""
    row = P.comps[P.cur]
    row.setdefault("bevels", []).append((round(float(b), 4), round(float(size), 4)))


# ─── Primitives (each one convex solid) ──────────────────────────────────────

BOX_FACES = {"+x": (0, 1), "-x": (0, -1), "+y": (1, 1), "-y": (1, -1), "+z": (2, 1), "-z": (2, -1)}


def chamfer_plane(na, da, nb, db, b):
    """The chamfer plane between faces a and b that cuts b off each (exact for perpendicular faces)."""
    na, nb = Vector(na), Vector(nb)
    s = na + nb
    n = s.normalized()
    return n, (da + db - b) / s.length


def solid(P, planes, bevels=(), corners=True, skip=(), group=None, mats=None, tags=None, ranks=None, extra=(), gap=None):
    """A convex solid from named planes {name: (n, d)} (n out of the solid, n.p <= d inside). bevels: [(a, b, size)]
    chamfers between named faces; where three bevelled faces meet a corner plane is added (weld rule). skip: names not
    built (hidden inside a part). mats/tags/ranks: per name."""
    faces, names = [], {}
    for nm, (n, d) in planes.items():
        n = Vector(n).normalized()
        names[nm] = (n, d)
        faces.append(fc(n, n * d, rank=(ranks or {}).get(nm, 10), skip=nm in skip, group=group, mat=(mats or {}).get(nm),
                        tag=(tags or {}).get(nm)))
    bev = {}
    g_ = WELD_GAP if gap is None else gap
    full = set()
    keys0 = list(names)
    pairset = {frozenset((a, b)) for a, b, s in bevels if s > 0}
    for i in range(len(keys0)):
        for j in range(i + 1, len(keys0)):
            for k in range(j + 1, len(keys0)):
                trio = [frozenset((keys0[i], keys0[j])), frozenset((keys0[j], keys0[k])), frozenset((keys0[i], keys0[k]))]
                if all(t in pairset for t in trio):
                    full.update(trio)
    for idx, (a, b, size) in enumerate(bevels):
        if size <= 0:
            continue
        if frozenset((a, b)) not in full:
            size = legal_bevel(size * (1.0 + 0.07 * idx), g_) or size
        no_weld_bevel(size, g_)
        (na, da), (nb, db) = names[a], names[b]
        n, d = chamfer_plane(na, da, nb, db, size)
        faces.append(fc(n, n * d, rank=5, group=group, skip=(a in skip and b in skip)))
        bev[frozenset((a, b))] = size
    if corners and bev:
        keys = list(names)
        for i in range(len(keys)):
            for j in range(i + 1, len(keys)):
                for k in range(j + 1, len(keys)):
                    a, b, c = keys[i], keys[j], keys[k]
                    trio = [frozenset((a, b)), frozenset((b, c)), frozenset((a, c))]
                    (na_, _x), (nb_, _y), (nc_, _z) = names[a], names[b], names[c]
                    if abs(na_.dot(nb_.cross(nc_))) < 0.2:
                        continue
                    if all(t in bev for t in trio):
                        (na, da), (nb, db), (nc, dc) = names[a], names[b], names[c]
                        s = na + nb + nc
                        if s.length < 1e-6:
                            continue
                        size = max(bev[t] for t in trio)
                        g_ = WELD_GAP if gap is None else gap
                        faces.append(fc(s.normalized(), s.normalized() * ((da + db + dc - 2.0 * size - 2.0 * g_) / s.length),
                                        rank=3, group=group))
    for n, d in extra:
        n = Vector(n).normalized()
        faces.append(fc(n, n * d, rank=8, group=group))
    return convex(P, faces, gap=gap)


def obox(P, c, half, axes=None, bevel=0.0, bev_edges=None, skip=(), group=None, tag=None, mat_faces=None, extra=(), corners=True):
    """An oriented box: centre c, half sizes, axes (three unit vectors, default the part's). Faces "+x" .. "-z" in its own
    axes. bevel chamfers every edge (or only the bev_edges pairs); the size is cut to what the box can carry."""
    c = Vector(c)
    E = [Vector(a).normalized() for a in (axes or ((1, 0, 0), (0, 1, 0), (0, 0, 1)))]
    g = gap_for(min(half))
    if bevel > 0:
        if bev_edges:
            hm = min(half[BOX_FACES[a][0]] for pr in bev_edges for a in pr)
            b2 = legal_bevel(min(bevel, 1.4 * hm - g), g)
        else:
            hm = min(half)
            b2 = safe_bevel(bevel, hm, g)
        if b2 > 0:
            note_bevel(P, b2, 2 * hm)
        bevel = b2
    planes = {}
    for nm, (i, s) in BOX_FACES.items():
        n = E[i] * s
        planes[nm] = (n, n.dot(c) + half[i])
    pairs = []
    if bevel > 0:
        pairs = bev_edges or [(a, b) for a in BOX_FACES for b in BOX_FACES if a < b and BOX_FACES[a][0] != BOX_FACES[b][0]]
    return solid(P, planes, [(a, b, bevel) for a, b in pairs], corners=corners, skip=skip, group=group, mats=mat_faces,
                 tags={k: tag for k in ("-z", "+z", "-x", "+x")} if tag else None, extra=extra, gap=g)


def abox(P, lo, hi, **kw):
    lo, hi = Vector(lo), Vector(hi)
    return obox(P, (lo + hi) / 2, tuple((hi - lo) / 2), **kw)


def prism(P, c, axis, r, half_len, sides=8, phase=0.0, ref=None, caps=(True, True), cap_bevel=0.0, smooth=True, radii=None,
          cap_mat=None, extra=(), tag=None):
    """An n-sided prism round axis (a rod, a disc, a lens): circumscribed on a circle of radius r (or the ellipse radii
    along ref and axis x ref). Sides share their vertices (it shades round) unless smooth is False."""
    g = gap_for(min(r, half_len) if not radii else min(min(radii), half_len))
    cap_bevel = legal_bevel(cap_bevel, g) if cap_bevel > 0 else 0.0
    if cap_bevel > 0:
        note_bevel(P, cap_bevel, min(2 * half_len, 2 * r))
    c, a = Vector(c), Vector(axis).normalized()
    e1 = Vector(ref).normalized() if ref else _basis(a)[0]
    e1 = (e1 - a * e1.dot(a)).normalized()
    e2 = a.cross(e1).normalized()
    ra, rb = radii or (r, r)
    grp = new_group() if smooth else None
    faces, side_d = [], []
    for k in range(sides):
        ang = phase + math.tau * k / sides
        n = e1 * math.cos(ang) + e2 * math.sin(ang)
        h = math.sqrt((ra * math.cos(ang)) ** 2 + (rb * math.sin(ang)) ** 2)
        side_d.append((n, n.dot(c) + h))
        if cap_bevel > 0:
            faces.append(fc(n, n * (n.dot(c) + h), rank=10, group=grp))
        else:  # a rod: its sides rank first and keep the radius, its caps sit the gap in
            faces.append(fc(n, n * (n.dot(c) + h), rank=12, k=0, group=grp))
    for i, s in enumerate((-1, 1)):
        n = a * s
        d = n.dot(c) + half_len
        faces.append(fc(n, n * d, rank=12 if cap_bevel > 0 else 10, skip=not caps[i], mat=cap_mat, tag=tag if s > 0 else None))
        if cap_bevel > 0 and caps[i]:
            for ns, dsd in side_d:
                nb = (n + ns).normalized()
                faces.append(fc(nb, nb * ((d + dsd - cap_bevel) / math.sqrt(2.0)), rank=5, group=grp))
    for n, d in extra:
        n = Vector(n).normalized()
        faces.append(fc(n, n * d, rank=14))
    return convex(P, faces, gap=g)


def rod(P, a, b, r, sides=6, phase=0.0, ref=None, caps=(True, True), extend=0.0, **kw):
    """A prism from point a to point b (a hem roll, a fold ridge, a lace, a handle)."""
    a, b = Vector(a), Vector(b)
    ax = b - a
    return prism(P, (a + b) / 2, ax, r, ax.length / 2 + extend, sides=sides, phase=phase, ref=ref, caps=caps, **kw)


def blob(P, c, radii, axes=None, n_lon=8, n_lat=2, cuts=(), smooth=True, phase=0.0, poles=(True, True)):
    """A rounded lump (a knot, a sack, a dome): tangent planes of an ellipsoid at its poles and n_lat rings of n_lon, one
    smooth group. cuts: extra (normal, point, skip) planes, hard (a flat base, a seam)."""
    c = Vector(c)
    E = [Vector(a).normalized() for a in (axes or ((1, 0, 0), (0, 1, 0), (0, 0, 1)))]
    grp = new_group() if smooth else None
    dirs = []
    if poles[0]:
        dirs.append(Vector((0, 1, 0)))
    if poles[1]:
        dirs.append(Vector((0, -1, 0)))
    for j in range(n_lat):
        lat = -math.pi / 2 + math.pi * (j + 1) / (n_lat + 1)
        for k in range(n_lon):
            lon = phase + math.tau * (k + 0.5 * (j % 2)) / n_lon
            dirs.append(Vector((math.cos(lat) * math.cos(lon), math.sin(lat), math.cos(lat) * math.sin(lon))))
    faces = []
    for dl in dirs:
        n = (E[0] * dl.x + E[1] * dl.y + E[2] * dl.z).normalized()
        h = math.sqrt(sum((radii[i] * n.dot(E[i])) ** 2 for i in range(3)))
        faces.append(fc(n, c + n * h, rank=10, k=0 if smooth else 1, group=grp))
    for cut in cuts:
        n, p = Vector(cut[0]).normalized(), Vector(cut[1])
        faces.append(fc(n, p, rank=2, skip=cut[2]))
    return convex(P, faces, gap=gap_for(min(radii)))


def plate(P, origin, e_u, e_v, outline, q0, q1, bevel=0.0, back_bevel=0.0, skip_back=False, smooth_edges=False, tag=None,
          edge_mat=None, front_mat=None, extra=()):
    """A convex outline (u, v pairs) extruded from q0 to q1 along the front normal n = e_u x e_v: a shield, a leaf, a
    flap, a brim, a buckle. bevel chamfers the front's edges, back_bevel the back's."""
    o, eu, ev = Vector(origin), Vector(e_u).normalized(), Vector(e_v).normalized()
    n = eu.cross(ev).normalized()
    ev = n.cross(eu).normalized()
    pts = [Vector(q) for q in outline]
    area = sum(pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y for i in range(len(pts)))
    if area < 0:
        pts.reverse()
    ext_u = max(p.x for p in pts) - min(p.x for p in pts)
    ext_v = max(p.y for p in pts) - min(p.y for p in pts)
    g = gap_for(min(abs(q1 - q0) / 2, ext_u / 2, ext_v / 2))
    if bevel > 0:
        th = abs(q1 - q0)
        bevel = legal_bevel(min(bevel, max(0.0, (th - g) / 1.6)), g)
        if bevel > 0:
            note_bevel(P, bevel, th)
    back_bevel = legal_bevel(back_bevel, g) if back_bevel > 0 else 0.0
    df = n.dot(o) + q1
    db_ = -(n.dot(o) + q0)
    faces = [fc(n, n * df, rank=12, tag=tag, mat=front_mat), fc(-n, -n * db_, rank=12, skip=skip_back)]
    grp = new_group() if smooth_edges else None
    edges = []
    for i in range(len(pts)):
        a, b = pts[i], pts[(i + 1) % len(pts)]
        d2 = b - a
        if d2.length < 1e-7:
            continue
        m2 = Vector((d2.y, -d2.x)).normalized()
        m = (eu * m2.x + ev * m2.y).normalized()
        dm = m.dot(o + eu * a.x + ev * a.y)
        edges.append((m, dm))
    for i, (m, dm) in enumerate(edges):
        faces.append(fc(m, m * dm, rank=10, group=grp, mat=edge_mat))
        if bevel > 0:  # where two bevelled edges meet a corner plane keeps the corner off its neighbours (the weld rule)
            m1, dm1 = edges[(i + 1) % len(edges)]
            s3 = n + m + m1
            if s3.length > 1e-6 and abs(n.dot(m.cross(m1))) > 0.2:
                faces.append(fc(s3.normalized(), s3.normalized() * ((df + dm + dm1 - 2.0 * bevel - 2.0 * g) / s3.length), rank=3))
        if bevel > 0:
            nb = (n + m).normalized()
            faces.append(fc(nb, nb * ((df + dm - bevel) / math.sqrt(2.0)), rank=5))
        if back_bevel > 0 and not skip_back:
            nb = (-n + m).normalized()
            faces.append(fc(nb, nb * ((db_ + dm - back_bevel) / math.sqrt(2.0)), rank=5))
    for nn, d in extra:
        nn = Vector(nn).normalized()
        faces.append(fc(nn, nn * d, rank=8))
    return convex(P, faces, gap=g)


def frustum(P, y0, y1, b0, b1, skip=(), bevel=0.0, tag=None, arm=None, extra=()):
    """A box whose four sides lean: b0 = (x0, x1, z0, z1) at y0, b1 at y1 (a flared cuff, a basket, a lantern cap).
    Faces "+x" "-x" "+z" "-z" "+y" "-y"; skip names faces not built. arm adds the inner-back cut of that arm."""
    g = gap_for(min(abs(y1 - y0) / 2, (b0[1] - b0[0]) / 2, (b0[3] - b0[2]) / 2))
    bevel = legal_bevel(bevel, g) if bevel > 0 else 0.0
    if bevel > 0:
        note_bevel(P, bevel, abs(y1 - y0))
    faces, sides = [], {}
    for nm, (i_lo, i_hi, ax, s) in {"-x": (0, 0, 0, -1), "+x": (1, 1, 0, 1), "-z": (2, 2, 2, -1), "+z": (3, 3, 2, 1)}.items():
        a0, a1 = b0[i_lo], b1[i_hi]
        dy = y1 - y0
        da = a1 - a0
        n2 = Vector((dy * s, -da * s)).normalized()
        n = Vector((n2.x, n2.y, 0.0)) if ax == 0 else Vector((0.0, n2.y, n2.x))
        p = Vector((a0, y0, 0.0)) if ax == 0 else Vector((0.0, y0, a0))
        d = n.dot(p)
        sides[nm] = (n, d)
        faces.append(fc(n, n * d, rank=10, skip=nm in skip, tag=tag if nm == "-z" else None))
    faces.append(fc((0, 1, 0), (0, y1, 0), rank=12, skip="+y" in skip))
    faces.append(fc((0, -1, 0), (0, y0, 0), rank=12, skip="-y" in skip))
    if arm:
        n, d = cape_cut(arm)
        faces.append(fc(n, n * d, rank=8))
    for n, d in extra:
        n = Vector(n).normalized()
        faces.append(fc(n, n * d, rank=8))
    if bevel > 0:
        for a, b in (("-x", "-z"), ("-x", "+z"), ("+x", "-z"), ("+x", "+z")):
            if a in skip and b in skip:
                continue
            (na, da), (nb, db) = sides[a], sides[b]
            n = (na + nb).normalized()
            faces.append(fc(n, n * ((da + db - bevel) / (na + nb).length), rank=5))
        for nm in ("-x", "+x", "-z", "+z"):
            if nm in skip or "+y" in skip:
                continue
            na, da = sides[nm]
            n = (na + Vector((0, 1, 0))).normalized()
            faces.append(fc(n, n * ((da + y1 - bevel) / (na + Vector((0, 1, 0))).length), rank=5))
        for a, b in (("-x", "-z"), ("-x", "+z"), ("+x", "-z"), ("+x", "+z")):
            if a in skip or b in skip or "+y" in skip:
                continue
            (na, da), (nb, db) = sides[a], sides[b]
            s3 = na + nb + Vector((0, 1, 0))
            faces.append(fc(s3.normalized(), s3.normalized() * ((da + db + y1 - 2.0 * bevel - 2.0 * g) / s3.length), rank=3))
    return convex(P, faces, gap=g)


def lame(P, cx, cy, R, ang0, ang1, nseg, z0, z1, planes=(), mirror=False, zbevel=0.0, rank_planes=9):
    """A shoulder lame: a cylinder round Z at (cx, cy) of radius R, facets from ang0 to ang1 (degrees, 0 = outward along
    the arm's outer face, 90 = up), cut flat at z0, z1 and by planes ((normal, d) in the right arm's frame; mirror flips x
    for the left arm). One smooth group: it shades round."""
    sx = -1.0 if mirror else 1.0
    grp = new_group()
    faces = []
    for k in range(nseg + 1):
        a = math.radians(ang0 + (ang1 - ang0) * k / nseg)
        n = Vector((sx * math.cos(a), math.sin(a), 0.0))
        c = Vector((sx * cx, cy, 0.0))
        faces.append(fc(n, c + n * R, rank=10, group=grp))
    g = gap_for(min((z1 - z0) / 2, R))
    zbevel = legal_bevel(zbevel, g) if zbevel > 0 else 0.0
    if zbevel > 0:
        note_bevel(P, zbevel, z1 - z0)
    for z, s in ((z1, 1), (z0, -1)):
        faces.append(fc((0, 0, s), (0, 0, z), rank=12))
        if zbevel > 0:
            for k in range(nseg + 1):
                a = math.radians(ang0 + (ang1 - ang0) * k / nseg)
                n = Vector((sx * math.cos(a), math.sin(a), 0.0))
                nb = (n + Vector((0, 0, s))).normalized()
                d = (n.dot(Vector((sx * cx, cy, 0.0))) + R + s * z - zbevel) / math.sqrt(2.0)
                faces.append(fc(nb, nb * d, rank=5, group=grp))
    for i, (n, d) in enumerate(planes):
        n = Vector((sx * n[0], n[1], n[2])).normalized()
        faces.append(fc(n, n * d, rank=rank_planes - 0.1 * i))
    return convex(P, faces, gap=g)


def arcbar(P, centre, e1, e2, R, r, a0, a1, segs, sides=6):
    """A round bar bent along an arc (a bail, a handle, a hoop, a ring): a chain of short rods, each its own solid."""
    c, e1, e2 = Vector(centre), Vector(e1).normalized(), Vector(e2).normalized()
    for i in range(segs):
        t0, t1 = a0 + (a1 - a0) * i / segs, a0 + (a1 - a0) * (i + 1) / segs
        p0 = c + (e1 * math.cos(t0) + e2 * math.sin(t0)) * R
        p1 = c + (e1 * math.cos(t1) + e2 * math.sin(t1)) * R
        ax = p1 - p0
        prism(P, (p0 + p1) / 2, ax, r, ax.length / 2 + r * 0.6, sides=sides, ref=e1.cross(e2), caps=(i == 0, i == segs - 1))


def rounded_cap(P, lo, hi, r, cuts=(), fine=True, r_side=None):
    """A soft rounded box (a cap's crown, a bandana, a helmet dome): tangent planes of the box's Minkowski sum with a
    sphere of radius r, one smooth group, so the cloth reads soft. cuts: hard planes (the open bottom). r_side: the
    rounding across the box's upright edges, when it differs from r (an ellipsoid r_side, r, r_side): a crown only a
    little larger than the head needs it small, or the head's corners stand out through it (check 16 "cover")."""
    lo, hi = Vector(lo), Vector(hi)
    c = (lo + hi) / 2
    rs = r if r_side is None else r_side
    b = (hi - lo) / 2 - Vector((rs, r, rs))
    dirs = []
    for x in (-1, 0, 1):
        for y in (-1, 0, 1):
            for z in (-1, 0, 1):
                if (x, y, z) != (0, 0, 0):
                    dirs.append(Vector((x, y, z)).normalized())
    if fine:
        for a in (30, 60):
            for s in (-1, 1):
                ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
                dirs += [Vector((s * ca, sa, 0)), Vector((0, sa, s * ca))]
        for sx in (-1, 1):
            for sz in (-1, 1):
                dirs.append(Vector((sx * 0.5, 0.7, sz * 0.5)).normalized())
    grp = new_group()
    faces = []
    for n in dirs:
        if n.y < -0.2:
            continue
        h = abs(n.x) * b.x + abs(n.y) * b.y + abs(n.z) * b.z + (r if r_side is None else math.sqrt((rs * n.x) ** 2 + (r * n.y) ** 2 + (rs * n.z) ** 2))
        faces.append(fc(n, c + n * h, rank=10, group=grp))
    for cut in cuts:
        faces.append(fc(cut[0], cut[1], rank=20, skip=cut[2]))
    return convex(P, faces)


def rot_y(v, deg):
    a = math.radians(deg)
    return Vector((v[0] * math.cos(a) + v[2] * math.sin(a), v[1], -v[0] * math.sin(a) + v[2] * math.cos(a)))


def rot_x(v, deg):
    a = math.radians(deg)
    return Vector((v[0], v[1] * math.cos(a) - v[2] * math.sin(a), v[1] * math.sin(a) + v[2] * math.cos(a)))


def rot_z(v, deg):
    a = math.radians(deg)
    return Vector((v[0] * math.cos(a) - v[1] * math.sin(a), v[0] * math.sin(a) + v[1] * math.cos(a), v[2]))


def rot_axis(v, axis, deg):
    return Matrix.Rotation(math.radians(deg), 3, Vector(axis).normalized()) @ Vector(v)


# ─── Hardware and bands ──────────────────────────────────────────────────────


def rivet(P, at, normal, r=0.03, h=0.018, mat="steel", n_lon=6, name="rivets", role="FASTENING"):
    """A dome rivet, one stacked set of charts per size and metal in its class."""
    n = Vector(normal).normalized()
    e1, e2 = _basis(n)
    with comp(P, name, role, mat, stack="rivet:%s:%.3f:%.3f:%d" % (mat, r, h, n_lon), frame=(Vector(at), e1, n, e2), relief="free"):
        blob(P, Vector(at), (r, h, r), axes=(e1, n, e2), n_lon=n_lon, n_lat=1, cuts=((-n, Vector(at) - n * 0.004, True),),
             poles=(True, False))


def stud(P, at, normal, r=0.04, h=0.02, mat="steel", name="studs", role="FASTENING", sides=8):
    """A press stud or a screw head: a short bevelled disc, stacked."""
    n = Vector(normal).normalized()
    e1, e2 = _basis(n)
    with comp(P, name, role, mat, stack="stud:%s:%.3f:%.3f:%d" % (mat, r, h, sides), frame=(Vector(at), e1, n, e2), relief="free"):
        prism(P, Vector(at) + n * (h / 2 - 0.004), n, r, h / 2 + 0.004, sides=sides, ref=e1, caps=(False, True),
              cap_bevel=min(0.012, h * 0.45) if h * 0.45 >= 0.007 else 0.0)


# ─── UVs: edge unfolding, stacked hardware, packing ──────────────────────────


def face_axes(n):
    """A face's (right, up): up is +Y on walls; on a top or bottom face, up points to the front (-Z)."""
    n = Vector(n).normalized()
    if abs(n.y) < 0.75:
        up = Vector((0.0, 1.0, 0.0))
    else:
        up = Vector((0.0, 0.0, -1.0)) if n.y > 0 else Vector((0.0, 0.0, 1.0))
    up = (up - n * up.dot(n)).normalized()
    right = up.cross(n).normalized()
    return right, up


def poly_area(poly):
    a = Vector((0.0, 0.0, 0.0))
    for q in range(1, len(poly) - 1):
        a += (poly[q] - poly[0]).cross(poly[q + 1] - poly[0])
    return a.length / 2


def ray_box_hits(pts, n, half, reach):
    """Does every ray p + t n (0 <= t <= reach) meet the box |x| <= half?"""
    for p in pts:
        t0, t1 = 0.0, reach
        ok = True
        for i in range(3):
            if abs(n[i]) < 1e-9:
                if abs(p[i]) > half[i] + 1e-4:
                    ok = False
                    break
                continue
            a, b = (-half[i] - p[i]) / n[i], (half[i] - p[i]) / n[i]
            if a > b:
                a, b = b, a
            t0, t1 = max(t0, a), min(t1, b)
            if t0 > t1:
                ok = False
                break
        if not ok:
            return False
    return True


def solid_depths(P, pts, exclude=None):
    """How deep each point lies inside any solid of P (0 outside), leaving one solid out."""
    best = np.zeros(len(pts))
    for si, (planes, lo, hi, _c, _g) in enumerate(P.solids):
        if si == exclude:
            continue
        sel = np.all((pts >= lo - 1e-3) & (pts <= hi + 1e-3), axis=1)
        if not sel.any():
            continue
        dd = np.min(planes[:, 3][None, :] - pts[sel] @ planes[:, :3].T, axis=1)
        best[sel] = np.maximum(best[sel], np.maximum(dd, 0.0))
    return best


def hidden_faces(P, half):
    """Faces never seen: inside the part the piece rides on, flat against it and facing it, or buried in another solid."""
    half = np.array(half)
    out = set()
    for fi in range(len(P.f)):
        pts = np.array([tuple(p) for p in P.fpoly[fi]])
        n = np.array(tuple(P.fn[fi]))
        probe = np.vstack([pts, (pts + np.roll(pts, -1, axis=0)) / 2, pts.mean(axis=0)[None, :]])
        if (np.abs(probe) <= half + 0.004).all():
            out.add(fi)
            continue
        if ray_box_hits(pts, n, half, 0.07) and float(np.min(np.max(np.abs(pts) - half, axis=1))) < 0.07:
            out.add(fi)
            continue
        inner = (np.min(half[None, :] - np.abs(probe), axis=1) > -0.004)
        dep = solid_depths(P, probe, exclude=P.fsolid[fi])
        if ((dep > 0.002) | inner).all():
            out.add(fi)
    return out


def edge_flags(P, half):
    """Per face, its polygon edges as (a, b, lit, stitch): lit = a real convex edge (not inside a smooth group, not buried
    in another solid or the part); stitch = lit and long enough for a stitch row."""
    count = {}
    for fi, f in enumerate(P.f):
        if P.fgroup[fi] is None:
            continue
        m = len(f)
        for k in range(m):
            key = (min(f[k], f[(k + 1) % m]), max(f[k], f[(k + 1) % m]))
            count[key] = count.get(key, 0) + 1
    half = np.array(half)
    out = []
    for fi, f in enumerate(P.f):
        poly = P.fpoly[fi]
        m = len(poly)
        rows = []
        for k in range(m):
            a, b = poly[k], poly[(k + 1) % m]
            key = (min(f[k], f[(k + 1) % m]), max(f[k], f[(k + 1) % m]))
            smooth = P.fgroup[fi] is not None and count.get(key, 0) >= 2
            probe = np.array([tuple(a + (b - a) * t) for t in (0.25, 0.5, 0.75)])
            buried = bool((solid_depths(P, probe, exclude=P.fsolid[fi]) > 0.003).sum() >= 2)
            inpart = bool((np.min(half[None, :] - np.abs(probe), axis=1) > 0.003).sum() >= 2)
            lit = not smooth and not buried and not inpart
            rows.append((a, b, lit, lit and (b - a).length >= 0.15))
        out.append(rows)
    return out


# ─── Normals ─────────────────────────────────────────────────────────────────


def face_normal(P, f):
    p0 = P.v[f[0]]
    n = Vector((0.0, 0.0, 0.0))
    for i in range(1, len(f) - 1):
        n += (P.v[f[i]] - p0).cross(P.v[f[i + 1]] - p0)
    return n


def vertex_normals(P):
    acc = [Vector((0.0, 0.0, 0.0)) for _ in P.v]
    for f in P.f:
        n = face_normal(P, f)
        if n.length < 1e-12:
            continue
        n = n.normalized()
        m = len(f)
        for i in range(m):
            a, b = P.v[f[i - 1]] - P.v[f[i]], P.v[f[(i + 1) % m]] - P.v[f[i]]
            if a.length > 1e-7 and b.length > 1e-7:
                acc[f[i]] += n * a.angle(b)
    return [a.normalized() if a.length > 1e-9 else Vector((0, 1, 0)) for a in acc]


def weld_normals(P, eps=1e-4):
    """As Roblox shades an imported mesh (make_world_kit.weld_normals): positions within eps merge and average the
    angle-weighted normals of every face touching them."""
    from mathutils import kdtree
    n = len(P.v)
    tree = kdtree.KDTree(n)
    for i, p in enumerate(P.v):
        tree.insert(p, i)
    tree.balance()
    parent = list(range(n))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for i, p in enumerate(P.v):
        for _co, j, _d in tree.find_range(p, eps):
            ra, rb = find(i), find(j)
            if ra != rb:
                parent[ra] = rb
    acc = {}
    for f in P.f:
        fn_ = face_normal(P, f)
        if fn_.length < 1e-12:
            continue
        fn_.normalize()
        m = len(f)
        for i in range(m):
            a, b = P.v[f[i - 1]] - P.v[f[i]], P.v[f[(i + 1) % m]] - P.v[f[i]]
            if a.length > 1e-7 and b.length > 1e-7:
                r = find(f[i])
                acc[r] = acc.get(r, Vector((0.0, 0.0, 0.0))) + fn_ * a.angle(b)
    return [(acc.get(find(i)) or Vector((0, 1, 0))).normalized() for i in range(n)]


def box_ring(P, hx_, hz, y0, y1, outs, a=0.0, b=0.0, bevel=0.026, chamfer=0.05, sink=0.004, extra=(), cape_arm=None, back_z=None,
             ends=None):
    """A band round a box part (half sizes hx_, hz across): one convex slab per side named in outs ({side: proud}),
    its lower edge on y = y0 + a x + b z and its upper on y = y1 + a x + b z (a tilted turn when a or b is set), 45 degree
    chamfered corners, the outward faces' top and bottom edges bevelled. cape_arm keeps the inner-back corner clear (R2
    section 1: the back slab stops 0.185 short of the inner face, the inner slab at z +0.37); back_z ends the side slabs
    (a belt never reaches the torso's back); ends: {side: (plane n, d)} more end planes."""
    H = {"front": hz, "back": hz, "left": hx_, "right": hx_}
    nt, nb = Vector((-a, 1.0, -b)), Vector((a, -1.0, b))
    T, B = (nt.normalized(), y1 / nt.length), (nb.normalized(), -y0 / nb.length)

    def lim(side):
        return H[side] + outs.get(side, 0.0)
    made = []
    for side, o in outs.items():
        n = SIDE_N[side]
        planes = {"F": (n, H[side] + o), "K": (-n, -H[side] + sink), "T": T, "B": B}
        ex = list(extra)
        for s2 in SIDE_NEXT[side]:
            planes["E" + s2] = (SIDE_N[s2], lim(s2) - (0.007 if s2 in outs else 0.0))
            if s2 in outs:
                ch = min(chamfer, 0.8 * (o + outs[s2]))
                if ch > 0.004:
                    ex.append(chamfer_plane(n, H[side] + o, SIDE_N[s2], lim(s2), ch))
        if back_z is not None and side in ("left", "right"):
            planes["Eback"] = (Vector((0, 0, 1)), back_z)
        if cape_arm:
            s = side_of(cape_arm)
            inner = "right" if s > 0 else "left"
            if side == "back":
                ex.append((Vector((s, 0, 0)), 0.185))
            if side == inner:
                planes["Eback"] = (Vector((0, 0, 1)), 0.37)
        if ends and side in ends:
            ex.append(ends[side])
        g = gap_for((o + sink) / 2)
        bv = legal_bevel(min(bevel, o - g - 0.004), g) if bevel > 0 else 0.0
        if bv > 0:
            note_bevel(P, bv, o)
        made.append(solid(P, planes, [("F", "T", bv), ("F", "B", bv)] if bv > 0 else [], corners=False, skip=("K",), extra=ex, gap=g))
    return made


def arm_sides(arm, out, inner, which=("front", "outer", "back", "inner")):
    s = side_of(arm)
    name = {"front": "front", "back": "back", "outer": "left" if s > 0 else "right", "inner": "right" if s > 0 else "left"}
    return {name[w]: (inner if w == "inner" else out) for w in which}


def limb_band(P, arm, y0, y1, out=0.05, inner=0.04, a=0.0, b=0.0, bevel=0.026, chamfer=0.035, which=("front", "outer", "back", "inner")):
    return box_ring(P, 0.375, 0.375, y0, y1, arm_sides(arm, out, inner, which), a=a, b=b, bevel=bevel, chamfer=chamfer, cape_arm=arm)


def limb_cap(P, arm, y, t, out=0.03, inner=0.03, bevel=0.02):
    """A pad over the hand end (below y), as wide as a band out proud."""
    s = side_of(arm)
    lo = (-0.375 - (out if s > 0 else inner), y - t, -0.375 - out)
    hi = (0.375 + (inner if s > 0 else out), y + 0.004, 0.375 + min(out, 0.0))
    return abox(P, lo, hi, bevel=bevel, bev_edges=[("-y", "-z"), ("-y", "-x" if s > 0 else "+x"), ("-y", "+z")], skip=("+y",),
                extra=[cape_cut(arm)])


def belt_ring(P, y0, y1, out=0.06, left=0.04, right=0.012, bevel=0.03, chamfer=0.045):
    """A belt round the torso's front and sides, never the back (the cape's): the left side a hidden sliver, the right a
    painted band at most RIGHT_BELT_MAX proud (R2 section 1)."""
    if right > RIGHT_BELT_MAX:
        raise RuntimeError("belt right side %.3f > %.3f" % (right, RIGHT_BELT_MAX))
    return box_ring(P, 0.75, 0.375, y0, y1, {"front": out, "left": left, "right": right}, bevel=bevel, chamfer=chamfer, back_z=0.37)


def head_ring(P, y0, y1, off=0.05, bevel=0.026, chamfer=0.05, which=("front", "back", "left", "right"), a=0.0, b=0.0):
    return box_ring(P, 0.75, 0.75, y0, y1, {w: off for w in which}, a=a, b=b, bevel=bevel, chamfer=chamfer)


def strap(P, a, b, n, width, thick, sink=0.004, bevel=0.0, ends=True):
    """A flat strap lying on a surface of normal n from point a to point b (their surface points), width across."""
    a, b, n = Vector(a), Vector(b), Vector(n).normalized()
    along = (b - a)
    L = along.length
    along.normalize()
    across = n.cross(along).normalized()
    c = (a + b) / 2 + n * (thick / 2 - sink)
    return obox(P, c, (L / 2, width / 2, thick / 2 + sink / 2), axes=(along, across, n), skip=("-z",),
                bevel=bevel, bev_edges=[("+z", "+y"), ("+z", "-y")] if bevel > 0 else None)


def buckle(P, c, n, up, w, h, bar=0.034, depth=0.03, mat="steel", prong=True, roller=True):
    """A buckle frame lying on a surface (normal n): four bars round a w x h opening, a roller on one side, a prong."""
    c, n, up = Vector(c), Vector(n).normalized(), Vector(up).normalized()
    rt = up.cross(n).normalized()
    base = c + n * (depth / 2 - 0.004)
    for sgn in (-1, 1):
        obox(P, base + up * (sgn * (h / 2 + bar / 2)), (w / 2 + bar, bar / 2, depth / 2), axes=(rt, up, n), skip=("-z",), bevel=0.012,
             bev_edges=[("+z", "+y"), ("+z", "-y")])
        obox(P, base + rt * (sgn * (w / 2 + bar / 2)), (bar / 2, h / 2, depth / 2), axes=(rt, up, n), skip=("-z",), bevel=0.012,
             bev_edges=[("+z", "+x"), ("+z", "-x")])
    if roller:
        prism(P, base + rt * (-(w / 2 + bar / 2)) + n * (depth * 0.35), up, bar * 0.72, h / 2 + bar * 0.9, sides=8, ref=n)
    if prong:
        obox(P, base + n * (depth * 0.5), (w * 0.5, 0.012, 0.012), axes=(rt, up, n), skip=())


def fray(P, root, down, side, n, count=4, w=0.05, L=0.07, t=0.02, seed=1):
    """Frayed tabs at a cloth end: count small plates hanging from root along `side`, each a little longer or shorter."""
    rng = np.random.default_rng(seed)
    root, down, side, n = Vector(root), Vector(down).normalized(), Vector(side).normalized(), Vector(n).normalized()
    for i in range(count):
        o = root + side * ((i - (count - 1) / 2) * w * 1.08)
        ln = L * (0.75 + 0.5 * rng.random())
        tilt = (rng.random() - 0.5) * 0.4
        dv = (down + side * tilt).normalized()
        du = n.cross(dv).normalized()
        plate(P, o, du, dv, [(-w / 2, 0.0), (w / 2, 0.0), (w * 0.32, -ln), (-w * 0.32, -ln)], -t / 2, t / 2)


def lobe(P, c, along, n, length, height, depth, n_lon=8, n_lat=2):
    """An elongated pillow lying on a surface: a twist of rope, a fold, a leaf body."""
    along, n = Vector(along).normalized(), Vector(n).normalized()
    side = n.cross(along).normalized()
    return blob(P, c, (length / 2, depth, height / 2), axes=(along, n, side), n_lon=n_lon, n_lat=n_lat)


KN_CUT_INNER = (-0.075, 1.125)  # right arm: nothing above the arm top inside x -0.075


def shoulder_cuts(right=True, z_back=0.53, roll=50.0):
    """The planes every shoulder piece carries (right arm's frame; the left mirrors x): the swept-helm cut (nothing above
    the arm top in the inner 0.30, rolling down toward the inner side at `roll` degrees), the cape cut, and the inner face."""
    x0, y0 = KN_CUT_INNER
    a = math.radians(roll)
    n1 = Vector((-math.sin(a), math.cos(a), 0.0))
    d1 = n1.dot(Vector((x0, y0, 0.0)))
    n2 = Vector((-1.0, 0.0, 1.0)).normalized()
    d2 = n2.dot(Vector((-0.185, 0.0, 0.37)))
    return [((n1.x, n1.y, n1.z), d1), ((n2.x, n2.y, n2.z), d2), ((-1, 0, 0), 0.33)]


# ─── Shoulder pieces, R2: ellipsoid domes that keep the swept-helm profile ────


def cut_points(planes, mirror=False):
    """shoulder_cuts' (n, d) planes as blob cuts (normal, point, skip=False), x mirrored for the left arm."""
    out = []
    for n, d in planes:
        n = Vector((-n[0] if mirror else n[0], n[1], n[2])).normalized()
        out.append((n, n * d, False))
    return out


def sq_value(d, radii, ex):
    """F of the shoulder superquadric (|x/a|^p + |z/c|^p)^(q/p) + |y/b|^q at offset d from its centre (1 on the surface).
    ex = (p, q): p squares the plan off, q flattens the crest; (2, 2) is the ellipsoid."""
    p_, q_ = ex
    s = (abs(d[0]) / radii[0]) ** p_ + (abs(d[2]) / radii[2]) ** p_
    return s ** (q_ / p_) + (abs(d[1]) / radii[1]) ** q_


def sq_normal(d, radii, ex):
    """The outward normal of the superquadric at offset d from its centre (its gradient; q >= p keeps it finite)."""
    p_, q_ = ex
    ax, ay, az = abs(d[0]) / radii[0], abs(d[1]) / radii[1], abs(d[2]) / radii[2]
    s = ax ** p_ + az ** p_
    k = q_ * s ** (q_ / p_ - 1.0) if s > 1e-12 else 0.0
    g = Vector((math.copysign(k * ax ** (p_ - 1.0) / radii[0], d[0]), math.copysign(q_ * ay ** (q_ - 1.0) / radii[1], d[1]),
                math.copysign(k * az ** (p_ - 1.0) / radii[2], d[2])))
    return g.normalized() if g.length > 1e-12 else Vector((0.0, 1.0 if d[1] >= 0 else -1.0, 0.0))


def sq_ring(radii, y, ex):
    """The plan scale of the superquadric's section at height y above its centre (1 at the centre)."""
    p_, q_ = ex
    return max(0.0, 1.0 - (abs(y) / radii[1]) ** q_) ** (1.0 / q_)


def sq_plan(radii, rho, ang, ex):
    """The (x, z) point of the section of plan scale rho in the polar direction ang (radians, 0 = +x, 90 = +z)."""
    p_ = ex[0]
    cx, cz = math.cos(ang), math.sin(ang)
    r = ((abs(cx) / radii[0]) ** p_ + (abs(cz) / radii[2]) ** p_) ** (-1.0 / p_)
    return rho * r * cx, rho * r * cz


def sq_blob(P, c, radii, ex, n_lon=14, n_lat=4, cuts=(), phase=0.0):
    """blob() for the shoulder superquadric: the tangent planes at its poles and at n_lat rings of n_lon parametric points,
    one smooth group (it shades round), plus hard cuts. Its plan is squarer and its crest flatter than the ellipsoid, so
    the dome reaches over the arm's top edges inside the same box (R2 fix, gear-7: the arm's corner stood out of the
    Tank dome)."""
    c = Vector(c)
    p_, q_ = ex
    grp = new_group()
    faces = [fc((0, 1, 0), c + Vector((0, radii[1], 0)), rank=10, k=0, group=grp), fc((0, -1, 0), c - Vector((0, radii[1], 0)), rank=10, k=0, group=grp)]
    for j in range(n_lat):
        eta = -math.pi / 2 + math.pi * (j + 1) / (n_lat + 1)
        se, ce = math.sin(eta), math.cos(eta)
        y = radii[1] * math.copysign(abs(se) ** (2.0 / q_), se)
        rho = abs(ce) ** (2.0 / q_)
        for k in range(n_lon):
            om = phase + math.tau * (k + 0.5 * (j % 2)) / n_lon
            co, so = math.cos(om), math.sin(om)
            d = Vector((radii[0] * rho * math.copysign(abs(co) ** (2.0 / p_), co), y, radii[2] * rho * math.copysign(abs(so) ** (2.0 / p_), so)))
            faces.append(fc(sq_normal(d, radii, ex), c + d, rank=10, k=0, group=grp))
    for cut in cuts:
        n, p = Vector(cut[0]).normalized(), Vector(cut[1])
        faces.append(fc(n, p, rank=2, skip=cut[2]))
    return convex(P, faces, gap=gap_for(min(radii)))


def dome(P, c, radii, y_lo, y_hi=None, planes=(), mirror=False, n_lon=14, n_lat=4, x_in=None, ex=None):
    """An ellipsoid dome over a shoulder (centre c, radii), cut flat at y_lo (and y_hi), by the shoulder planes, and at
    x_in on the inner side (a plate's inner end). Its front and back stay round, so it never reads as a tent. ex = (p, q)
    makes it the shoulder superquadric (sq_blob)."""
    sx = -1.0 if mirror else 1.0
    c = Vector((sx * c[0], c[1], c[2]))
    cuts = [((0, -1, 0), (0, y_lo, 0), False)]
    if y_hi is not None:
        cuts.append(((0, 1, 0), (0, y_hi, 0), False))
    cuts += cut_points(planes, mirror)
    if x_in is not None:
        cuts.append(((-sx, 0, 0), (sx * x_in, 0, 0), False))
    if ex is not None:
        return sq_blob(P, c, radii, ex, n_lon=n_lon, n_lat=n_lat, cuts=cuts)
    return blob(P, c, radii, n_lon=n_lon, n_lat=n_lat, cuts=cuts)


def on_dome(c, radii, d, mirror=False, ex=None):
    """The point of an ellipsoid surface in direction d from its centre, and the surface normal there (ex: of the
    superquadric)."""
    sx = -1.0 if mirror else 1.0
    c = Vector((sx * c[0], c[1], c[2]))
    d = Vector((sx * d[0], d[1], d[2])).normalized()
    if ex is not None:
        t = sq_value(d, radii, ex) ** (-1.0 / ex[1])
        return c + d * t, sq_normal(d * t, radii, ex)
    t = 1.0 / math.sqrt(sum((d[i] / radii[i]) ** 2 for i in range(3)))
    p = c + d * t
    q = p - c
    n = Vector((q.x / radii[0] ** 2, q.y / radii[1] ** 2, q.z / radii[2] ** 2)).normalized()
    return p, n


def surface_frame(n, down=(0, -1, 0)):
    """(e_u, e_v) on a surface of normal n with e_v running down it, so e_u x e_v = n."""
    n = Vector(n).normalized()
    ev = Vector(down) - n * Vector(down).dot(n)
    if ev.length < 1e-6:
        ev = Vector((0, 0, 1)) - n * n.z
    ev.normalize()
    eu = ev.cross(n).normalized()
    return eu, ev


def shell_band(P, c, radii, y0, y1, a0, a1, segs, t=0.035, bevel=0.012, mirror=False, overlap=1.2, ex=None):
    """A thin curved plate lying on an ellipsoid (centre c, radii) round the outer side: segs flat facets from azimuth a0 to
    a1 (degrees: 0 points out of the arm, +90 to the back), y0..y1 high, t thick, its outer top and bottom edges bevelled.
    A lame, an edge band: thin, so no texture goes on a solid's insides."""
    sx = -1.0 if mirror else 1.0
    cc = Vector((sx * c[0], c[1], c[2]))
    ym = (y0 + y1) / 2
    for i in range(segs):
        b0 = math.radians(a0 + (a1 - a0) * i / segs - overlap)
        b1 = math.radians(a0 + (a1 - a0) * (i + 1) / segs + overlap)
        am = (b0 + b1) / 2
        if ex is not None:  # on the shoulder superquadric (sq_blob): the facet at polar angle am, between its E planes
            px, pz = sq_plan(radii, sq_ring(radii, ym - c[1], ex), am, ex)
            p = Vector((cc.x + sx * px, ym, cc.z + pz))
            n = sq_normal(p - cc, radii, ex)
        else:
            k = math.sqrt(max(0.0, 1 - ((ym - c[1]) / radii[1]) ** 2))
            p = Vector((cc.x + sx * radii[0] * k * math.cos(am), ym, cc.z + radii[2] * k * math.sin(am)))
            q = p - cc
            n = Vector((q.x / radii[0] ** 2, q.y / radii[1] ** 2, q.z / radii[2] ** 2)).normalized()
        e0 = Vector((sx * math.sin(b0), 0.0, -math.cos(b0)))
        e1 = Vector((-sx * math.sin(b1), 0.0, math.cos(b1)))
        planes = {"F": (n, n.dot(p) + t * 0.35), "K": (-n, -(n.dot(p) - t * 0.65)), "T": (Vector((0, 1, 0)), y1), "B": (Vector((0, -1, 0)), -y0),
                  "E0": (e0, e0.dot(cc)), "E1": (e1, e1.dot(cc))}
        g = gap_for(t / 2)
        bv = legal_bevel(min(bevel, t - g - 0.004), g) if bevel > 0 else 0.0
        if bv > 0:
            note_bevel(P, bv, t)
        solid(P, planes, [("F", "T", bv), ("F", "B", bv)] if bv > 0 else [], corners=False, gap=g)


def dome_strap(P, c, radii, zz, y0, y1, w=0.045, out=0.012, mirror=False, planes=()):
    """A leather strap lying over a dome's outer side at z = zz: the dome a little larger, sliced thin in z."""
    sx = -1.0 if mirror else 1.0
    r2 = (radii[0] + out, radii[1] + out, radii[2] + out)
    cc = Vector((sx * c[0], c[1], c[2]))
    cuts = [((0, -1, 0), (0, y0, 0), False), ((0, 1, 0), (0, y1, 0), False), ((0, 0, -1), (0, 0, zz - w), False),
            ((0, 0, 1), (0, 0, zz + w), False), ((-sx, 0, 0), (sx * 0.15, 0, 0), True)] + cut_points(planes, mirror)
    return blob(P, cc, r2, n_lon=12, n_lat=4, cuts=cuts)


def rim_ring(P, c, radii, y, segs=8, r=0.035, a0=-80, a1=80, mirror=False, ex=None):
    """A rolled edge round a dome's lower outer rim at height y, from the front (a0) round the outer side to the back (a1)
    (ex: round the shoulder superquadric's section)."""
    sx = -1.0 if mirror else 1.0
    k = math.sqrt(max(0.0, 1 - ((y - c[1]) / radii[1]) ** 2))
    pts = []
    for i in range(segs + 1):
        a = math.radians(a0 + (a1 - a0) * i / segs)
        if ex is not None:
            px, pz = sq_plan(radii, sq_ring(radii, y - c[1], ex), a, ex)
            pts.append(Vector((sx * (c[0] + px), y, c[2] + pz)))
            continue
        pts.append(Vector((sx * (c[0] + radii[0] * k * math.cos(a)), y, c[2] + radii[2] * k * math.sin(a))))
    for i in range(segs):
        rod(P, pts[i], pts[i + 1], r, sides=6, extend=r * 0.6, caps=(i == 0, i == segs - 1))


# ─── Trim: no texture or triangle is spent inside the part a piece rides on ──


def _split(poly, n, d, eps=1e-6):
    """A convex polygon cut by the plane n.p = d: (the part below, the part above)."""
    lo, hi = [], []
    m = len(poly)
    for i in range(m):
        a, b = poly[i], poly[(i + 1) % m]
        da, db = n.dot(a) - d, n.dot(b) - d
        if da <= eps:
            lo.append(a)
        if da >= -eps:
            hi.append(a)
        if (da < -eps < eps < db) or (db < -eps < eps < da):
            p = a + (b - a) * (da / (da - db))
            lo.append(p)
            hi.append(p)
    return lo, hi


def trim_buried(P, max_planes=14, min_area=0.004, eps=0.002, slice_area=0.06, max_pieces=3):
    """Face parts buried in another solid of the piece (a belt under its pouch, a band under a hem, a crown under its
    sweatband) are sliced off at that solid's visible surface (its planes moved in by its weld gap) and dropped."""
    removed = sliced = 0
    for si, (planes, lo, hi, ci, gs) in enumerate(P.solids):
        if len(planes) > max_planes:
            continue
        pl = [(Vector(tuple(r[:3])), float(r[3]) - gs - 0.001) for r in planes]
        keep = []
        changed = False
        for fi, poly in enumerate(P.fpoly):
            if P.fsolid[fi] == si or poly_area(poly) < min_area:
                keep.append((fi, poly, list(P.f[fi])))
                continue
            pts = np.array([tuple(p) for p in poly])
            if (pts.max(axis=0) < lo - 0.01).any() or (pts.min(axis=0) > hi + 0.01).any():
                keep.append((fi, poly, list(P.f[fi])))
                continue
            depth = [min(d - n.dot(p) for n, d in pl) for p in poly]
            if not any(d_ > eps for d_ in depth):
                keep.append((fi, poly, list(P.f[fi])))
                continue
            if all(d_ > -eps for d_ in depth):
                removed += 1
                changed = True
                continue
            if poly_area(poly) < slice_area:
                keep.append((fi, poly, list(P.f[fi])))
                continue
            pieces = [list(poly)]
            for n, d in pl:
                nxt = []
                for pc in pieces:
                    v = [n.dot(p) - d for p in pc]
                    if max(v) > eps and min(v) < -eps:
                        a_, b_ = _split(pc, n, d)
                        nxt += [q for q in (a_, b_) if len(q) >= 3]
                    else:
                        nxt.append(pc)
                pieces = nxt
            out = []
            for pc in pieces:
                cen = sum(pc, Vector()) / len(pc)
                if min(d - n.dot(cen) for n, d in pl) > eps:
                    continue
                if poly_area(pc) > 1e-6:
                    out.append(pc)
            if len(out) > max_pieces or (len(out) == 1 and len(out[0]) == len(poly) and all((a - b).length < 1e-7 for a, b in zip(out[0], poly))):
                keep.append((fi, poly, list(P.f[fi])))
                continue
            changed = True
            if not out:
                removed += 1
                continue
            sliced += 1
            for pc in out:
                keep.append((fi, pc, None))
        if changed:
            _rebuild(P, keep)
    return removed, sliced


def _rebuild(P, keep):
    """Replaces the per-face arrays with keep [(source face, polygon, vertex ids or None for a new slice)]."""
    old = {k: getattr(P, k) for k in ("f", "fpoly", "fn", "fgroup", "frank", "fcomp", "fsolid", "fmat")}
    tags = P.flat_tags
    for k in old:
        setattr(P, k, [])
    P.flat_tags = {}
    for row in P.comps:
        row["faces"] = []
    pos_ids = {}
    for fi, pc, ids in keep:
        pc = list(pc)
        if ids is not None:
            ids = list(ids)
            if old["fgroup"][fi] is None:
                ids, pc = drop_collinear(ids, pc)
        else:
            _i, pc = drop_collinear([None] * len(pc), pc)
        if len(pc) < 3:
            continue
        if ids is None:
            ids = []
            for p in pc:
                hit = None
                for i0 in old["f"][fi]:
                    if (P.v[i0] - p).length < 1e-7:
                        hit = i0
                        break
                if hit is None:
                    key = (fi, round(p.x, 6), round(p.y, 6), round(p.z, 6))
                    if key not in pos_ids:
                        pos_ids[key] = P.vert(p)
                    hit = pos_ids[key]
                ids.append(hit)
        P.f.append(tuple(ids))
        P.fpoly.append([Vector(p) for p in pc])
        for k in ("fn", "fgroup", "frank", "fcomp", "fsolid", "fmat"):
            getattr(P, k).append(old[k][fi])
        P.comps[old["fcomp"][fi]]["faces"].append(len(P.f) - 1)
        if fi in tags:
            P.flat_tags[len(P.f) - 1] = tags[fi]
    used = sorted({i for f in P.f for i in f})
    remap = {o: n_ for n_, o in enumerate(used)}
    P.v = [P.v[o] for o in used]
    P.f = [tuple(remap[i] for i in f) for f in P.f]


def trim_to_part(P, half, eps=0.002):
    """Every face that runs into the part's box is sliced at the box's planes and the slices inside dropped; faces wholly
    inside go too. The part is opaque and moves with the piece, so nothing seen changes; the slices share the face's
    plane, so the weld bends no normal."""
    half = np.array(half, dtype=float)
    planes = [(Vector(tuple(s * np.eye(3)[i])), float(half[i])) for i in range(3) for s in (-1.0, 1.0)]

    def inside(p, e=eps):
        return all(abs(p[i]) < half[i] - e for i in range(3))
    keep = []  # (source face, polygon, vertex ids or None)
    removed = sliced = 0
    for fi, poly in enumerate(P.fpoly):
        dep = [min(half[i] - abs(p[i]) for i in range(3)) for p in poly]
        if all(d_ > -eps for d_ in dep):
            removed += 1
            continue
        if not any(d_ > eps for d_ in dep):
            keep.append((fi, poly, list(P.f[fi])))
            continue
        pieces = [list(poly)]
        for n, d in planes:
            nxt = []
            for pc in pieces:
                v = [n.dot(p) - d for p in pc]
                if max(v) > eps and min(v) < -eps:
                    lo, hi = _split(pc, n, d)
                    nxt += [q for q in (lo, hi) if len(q) >= 3]
                else:
                    nxt.append(pc)
            pieces = nxt
        out = [pc for pc in pieces if not inside(sum(pc, Vector()) / len(pc), 0.0)]
        if not out:
            removed += 1
            continue
        sliced += 1
        for pc in out:
            if poly_area(pc) > 1e-6:
                keep.append((fi, pc, None))
    _rebuild(P, keep)
    return removed, sliced


def seat_verts(P):
    return [p - P.offset for p in P.v]


def bounds(pts):
    a = np.array([tuple(p) for p in pts])
    return a.min(axis=0), a.max(axis=0)
