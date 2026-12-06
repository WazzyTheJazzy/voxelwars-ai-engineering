"""kitlib.uv: Charts and packing: edge-unfolded charts with no stretch, the per-cell layout at the highest texel density that
fits (PX_STUD_CARD on card-facing faces, the low tier elsewhere), stacked charts for repeated hardware.
The cell table (CLASS_SHEET: cell key -> (sheet, x, y)) is the recipe's: kitlib.configure sets it.

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import hashlib
import heapq
import math

import numpy as np
from mathutils import Vector
from .geom import face_axes, hidden_faces, poly_area

CLASS_SHEET = {}  # the recipe's roster: kitlib.configure sets it
PX_STUD_CARD = 110
PX_STUD_MIN = 90
GUTTER_PX = 8


SHEET_W = 1024
CELL, INSET = 512, 8


def _rodrigues(axis, ang):
    k = np.array(axis, dtype=float)
    k /= np.linalg.norm(k)
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    return np.eye(3) + math.sin(ang) * K + (1 - math.cos(ang)) * (K @ K)


def _sat_overlap(p, q, tol):
    """Two convex 2D polygons overlap by more than tol along every separating axis."""
    for poly in (p, q):
        m = len(poly)
        for i in range(m):
            e = poly[(i + 1) % m] - poly[i]
            ax = np.array([-e[1], e[0]])
            L = np.linalg.norm(ax)
            if L < 1e-9:
                continue
            ax /= L
            a, b = p @ ax, q @ ax
            if min(a.max(), b.max()) - max(a.min(), b.min()) <= tol:
                return False
    return True


def hull2(pts):
    pts = sorted(set((round(float(x), 7), round(float(y), 7)) for x, y in pts))
    if len(pts) < 3:
        return np.array(pts)

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0:
            lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cross(up[-2], up[-1], p) <= 0:
            up.pop()
        up.append(p)
    return np.array(lo[:-1] + up[:-1])


CHART_MAX, CHART_FILL = 1.8, 0.55
TIER_LOW = PX_STUD_MIN / PX_STUD_CARD


def unfold(P, fids, key=None):
    """Edge unfolding of one component's visible faces into charts: each face is turned about the edge it shares with a
    placed neighbour into that neighbour's plane (no stretch), unless it would overlap the chart or make it sprawl."""
    fids = list(fids)
    if not fids:
        return []
    E = []
    for fi in fids:
        poly = P.fpoly[fi]
        m = len(poly)
        for k in range(m):
            E.append((fi, np.array(tuple(poly[k])), np.array(tuple(poly[(k + 1) % m]))))
    A = np.array([e[1] for e in E])
    B = np.array([e[2] for e in E])
    F = np.array([e[0] for e in E])
    D = B - A
    L = np.maximum(np.linalg.norm(D, axis=1), 1e-9)
    U = D / L[:, None]
    M = (A + B) / 2
    dm = np.linalg.norm(M[:, None, :] - M[None, :, :], axis=2)
    cand = np.argwhere((np.abs(U @ U.T) > 0.99) & (dm < (np.maximum(L[:, None], L[None, :]) / 2 + 0.04)) & (F[:, None] != F[None, :]))
    adj = {fi: [] for fi in fids}
    for i, j in cand:
        if i >= j:
            continue
        if key is not None and key(F[i]) != key(F[j]):
            continue
        w = A[j] - A[i]
        d1 = np.linalg.norm(w - U[i] * w.dot(U[i]))
        w2 = B[j] - A[i]
        d2 = np.linalg.norm(w2 - U[i] * w2.dot(U[i]))
        if max(d1, d2) > 0.035:
            continue
        t1, t2 = (A[j] - A[i]).dot(U[i]), (B[j] - A[i]).dot(U[i])
        ov = min(max(t1, t2), L[i]) - max(min(t1, t2), 0.0)
        if ov < max(0.003, 0.4 * min(L[i], L[j])):
            continue
        adj[F[i]].append((ov, F[j], i))
        adj[F[j]].append((ov, F[i], j))
    area = {fi: poly_area(P.fpoly[fi]) for fi in fids}
    placed = {}
    charts = []
    order = sorted(fids, key=lambda f: -area[f])
    for root in order:
        if root in placed:
            continue
        r, u = face_axes(P.fn[root])
        Ar = np.array([tuple(r), tuple(u)])
        cr = -Ar @ np.array(tuple(P.fpoly[root][0]))
        ch = {"faces": [root], "A": {root: (Ar, cr)}}
        p2 = {root: np.array([Ar @ np.array(tuple(p)) + cr for p in P.fpoly[root]])}
        placed[root] = ch
        tot = area[root]
        heap = [(-ov, nb, ei, root) for ov, nb, ei in adj[root]]
        heapq.heapify(heap)
        while heap:
            negov, fb, ei, fa = heapq.heappop(heap)
            if fb in placed:
                continue
            Aa, ca = ch["A"][fa]
            na, nb_ = np.array(tuple(P.fn[fa])), np.array(tuple(P.fn[fb]))
            t = U[ei] if F[ei] == fa else -U[ei]
            if F[ei] != fa:  # the edge belongs to fb: find fa's matching edge for the hinge point
                cands = [k for k in range(len(E)) if F[k] == fa and abs(U[k].dot(U[ei])) > 0.99]
                if not cands:
                    continue
                k = min(cands, key=lambda k_: np.linalg.norm(M[k_] - M[ei]))
                h, t = A[k], U[k]
            else:
                h = A[ei]
            ang = math.atan2(np.cross(nb_, na).dot(t), nb_.dot(na))
            Rm = _rodrigues(t, ang)
            Ab = Aa @ Rm
            cb = Aa @ (h - Rm @ h) + ca
            q = np.array([Ab @ np.array(tuple(p)) + cb for p in P.fpoly[fb]])
            if any(_sat_overlap(q, p2[g], 0.022) for g in ch["faces"]):
                continue
            allp = np.vstack([q] + [p2[g] for g in ch["faces"]])
            ext = allp.max(axis=0) - allp.min(axis=0)
            if max(ext) > CHART_MAX or (len(ch["faces"]) >= 2 and (tot + area[fb]) / max(ext[0] * ext[1], 1e-9) < CHART_FILL):
                continue
            ch["faces"].append(fb)
            ch["A"][fb] = (Ab, cb)
            p2[fb] = q
            tot += area[fb]
            placed[fb] = ch
            for ov, nb2, ei2 in adj[fb]:
                if nb2 not in placed:
                    heapq.heappush(heap, (-ov, nb2, ei2, fb))
        # the rotation that gives the chart its smallest box, then its box at the origin
        allp = np.vstack([p2[g] for g in ch["faces"]])
        hull = hull2(allp)
        best = (None, np.eye(2))
        cand_angles = [0.0]
        for i in range(len(hull)):
            e = hull[(i + 1) % len(hull)] - hull[i]
            cand_angles.append(-math.atan2(e[1], e[0]))
        for a in cand_angles:
            Rr = np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])
            q = allp @ Rr.T
            ext = q.max(axis=0) - q.min(axis=0)
            if best[0] is None or ext[0] * ext[1] < best[0] - 1e-9:
                best = (ext[0] * ext[1], Rr)
        Rr = best[1]
        q = allp @ Rr.T
        lo = q.min(axis=0)
        for g in ch["faces"]:
            Ag, cg = ch["A"][g]
            ch["A"][g] = (Rr @ Ag, Rr @ cg - lo)
        ext = q.max(axis=0) - lo
        ch["w"], ch["h"] = float(ext[0]), float(ext[1])
        ch["area"] = tot
        charts.append(ch)
    return charts


def comp_frame_map(src, dst):
    """The rigid map taking points of a stacked instance (dst's frame) onto the first instance (src's frame)."""
    o0, *ax0 = src
    o1, *ax1 = dst
    F0 = np.column_stack([np.array(tuple(a)) for a in ax0])
    F1 = np.column_stack([np.array(tuple(a)) for a in ax1])
    Rm = F0 @ F1.T
    t = np.array(tuple(o0)) - Rm @ np.array(tuple(o1))
    return Rm, t


def card_facing(P, view, fi):
    """Does the card camera see this face's front (frame 0 of the class's card clip)? view = (pose, camera position)."""
    if view is None:
        return True
    pose, cam = view
    M = pose[P.part]
    c = np.array(tuple(sum(P.fpoly[fi], Vector()) / len(P.fpoly[fi])))
    w = M[:3, :3] @ c + M[:3, 3]
    n = M[:3, :3] @ np.array(tuple(P.fn[fi]))
    v = np.array(cam) - w
    return float(n @ v) / max(np.linalg.norm(v), 1e-9) > 0.05


def layout_class(cls, pieces, halves, log=None, view=None):
    """Charts for every visible face of the class's pieces, stacked hardware shared, packed into the class's cell at the
    highest density that fits. Fills P.uv (sheet UVs per corner) and returns the layout record."""
    charts, stacks, swatch = [], {}, {}
    for P in pieces:
        hid = hidden_faces(P, halves[P.part])
        P.hidden = hid
        P.face_chart = {}
        P.face_aff = {}
        P.stacked = set()
        for ci, row in enumerate(P.comps):
            vis = [f for f in row["faces"] if f not in hid]
            if not row.get("stack") and not row.get("decal") and row["faces"]:
                pts = np.array([tuple(p) for f in row["faces"] for p in P.fpoly[f]])
                lo = pts.min(axis=0)
                sig = (row["name"], row["mat"], len(row["faces"]), tuple(np.round(pts - lo, 4).ravel().tolist()))
                h_ = hashlib.sha1(repr(sig).encode()).hexdigest()
                row["stack"] = "auto:" + h_
                row["frame"] = (Vector(tuple(lo)), Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))
            key = row.get("stack")
            if key and key in stacks:
                Ps, cs = stacks[key]
                src = Ps.comps[cs]
                if len(src["faces"]) == len(row["faces"]):
                    Rm, t = comp_frame_map(src["frame"], row["frame"])
                    for f0, f1 in zip(src["faces"], row["faces"]):
                        if f0 in Ps.face_aff:
                            A0, c0 = Ps.face_aff[f0]
                            P.face_aff[f1] = (A0 @ Rm, A0 @ t + c0)
                            P.face_chart[f1] = Ps.face_chart[f0]
                            P.stacked.add(f1)
                        else:
                            P.hidden.add(f1)
                    continue
            for ch in unfold(P, vis):
                ch["piece"], ch["comp"] = P, ci
                ch["id"] = len(charts)
                ch["card"] = any(card_facing(P, view, g) for g in ch["faces"])
                ch["tier"] = 1.0 if ch["card"] else TIER_LOW
                for g in ch["faces"]:
                    P.face_chart[g] = ch["id"]
                    P.face_aff[g] = ch["A"][g]
                charts.append(ch)
            if key:
                stacks[key] = (P, ci)
        for fi in P.hidden:
            swatch.setdefault(P.fmat[fi], None)
    rects = [(ch["id"], ch["w"], ch["h"], ch["tier"]) for ch in charts] + [("swatch:" + m, 6 / 400.0, 6 / 400.0) for m in sorted(swatch)]
    fixed = {"swatch:" + m: (6, 6) for m in swatch}
    s, best, _order = pack_best(rects, fixed)
    if best is None:
        big = sorted(charts, key=lambda ch: -max(ch["w"], ch["h"]))[:3]
        raise RuntimeError("cell %s: nothing fits; largest charts %s" % (cls, [(ch["piece"].key, ch["piece"].comps[ch["comp"]]["name"], round(ch["w"], 2), round(ch["h"], 2)) for ch in big]))
    sheet, cx, cy = CLASS_SHEET[cls]
    for ch in charts:
        x, y, rot, w, h = best[ch["id"]]
        ch["px"] = (x, y, rot, w, h)
    sw_uv = {}
    for m in swatch:
        x, y, _r, w, h = best["swatch:" + m]
        sw_uv[m] = ((cx + x + w / 2) / SHEET_W, 1 - (cy + y + h / 2) / SHEET_W)
    for P in pieces:
        P.uv = []
        P.sheet = sheet
        for fi, poly in enumerate(P.fpoly):
            if fi in P.hidden:
                P.uv.append(tuple(sw_uv[P.fmat[fi]] for _ in poly))
                continue
            ch = charts[P.face_chart[fi]]
            A, c = P.face_aff[fi]
            x, y, rot, w, h = ch["px"]
            sc = tier_scale(s, ch["tier"])
            corners = []
            for p in poly:
                u, v = A @ np.array(tuple(p)) + c
                if rot:
                    u, v = v, ch["w"] - u
                px_ = cx + x + 1 + u * sc
                py_ = cy + y + h - 1 - v * sc
                corners.append((px_ / SHEET_W, 1 - py_ / SHEET_W))
            P.uv.append(tuple(corners))
    used = sum((r[3] * r[4]) for r in best.values())
    area_card = sum(ch["area"] for ch in charts if ch["card"])
    area_other = sum(ch["area"] for ch in charts if not ch["card"])
    rec = {"areaCard": round(area_card, 2), "areaOther": round(area_other, 2), "pxPerStud": s, "pxPerStudLow": tier_scale(s, TIER_LOW), "cardCharts": sum(1 for ch in charts if ch["card"]), "charts": len(charts), "swatches": len(swatch), "fill": round(used / float((CELL - 2 * INSET) ** 2), 3),
           "stacked": sum(len(P.stacked) for P in pieces), "hidden": sum(len(P.hidden) for P in pieces)}
    if log:
        log("  layout %-8s areas card %.2f other %.2f studs2" % (cls, area_card, area_other))
        log("  layout %-8s %5.1f px/stud, %d charts, %d stacked faces, %d hidden faces, fill %.2f" % (cls, s, rec["charts"], rec["stacked"], rec["hidden"], rec["fill"]))
    return rec, charts, sw_uv


PACK_ORDERS = (lambda t: (-max(t[1], t[2]), -min(t[1], t[2]), str(t[0])), lambda t: (-t[1] * t[2], str(t[0])),
               lambda t: (-t[2], -t[1], str(t[0])), lambda t: (-t[1], -t[2], str(t[0])))


def pack_best(rects, fixed):
    """The highest scale any of PACK_ORDERS packs at (a binary search each), and its layout."""
    best = (0.0, None, None)
    for oi, order in enumerate(PACK_ORDERS):
        lo_s, hi_s, got_best = 30.0, 900.0, None
        for _ in range(26):
            mid = (lo_s + hi_s) / 2
            got = pack_rects(rects, mid, fixed=fixed, order=order)
            if got is None:
                hi_s = mid
            else:
                lo_s, got_best = mid, got
        if got_best is not None and lo_s > best[0]:
            best = (lo_s, got_best, oi)
    return best


def tier_scale(s, tier):
    """px a stud for a chart of this tier at card scale s: the card tier at s, the rest at 90/110 of it but never under
    min(s, PX_STUD_MIN)."""
    return s if tier >= 1.0 else max(s * tier, min(s, PX_STUD_MIN))


def pack_rects(rects, s, fixed=None, order=None):
    """rects: [(id, w, h, tier)] in studs -> {id: (x, y, rotated, w px, h px)} in the cell (8 px inset, 8 px gutters), or None."""
    items = []
    for row in rects:
        rid, w, h = row[:3]
        tier = row[3] if len(row) > 3 else 1.0
        if fixed and rid in fixed:
            pw, ph = fixed[rid]
        else:
            sc = tier_scale(s, tier)
            pw, ph = int(math.ceil(w * sc)) + 2, int(math.ceil(h * sc)) + 2
        items.append((rid, pw, ph))
    items.sort(key=order or PACK_ORDERS[0])
    lo, hi = INSET, CELL - INSET
    sky = [[lo, lo, hi - lo]]
    out = {}
    for rid, pw, ph in items:
        best = None
        for rot in ((False, True) if pw != ph else (False,)):
            w, h = (ph, pw) if rot else (pw, ph)
            for i in range(len(sky)):
                x = sky[i][0]
                if x + w > hi:
                    break
                y, j, span = 0, i, 0
                while span < w and j < len(sky):
                    y = max(y, sky[j][1])
                    span += sky[j][2]
                    j += 1
                if span < w or y + h > hi:
                    continue
                score = (y + h, x)
                if best is None or score < best[0]:
                    best = (score, x, y, w, h, rot)
        if best is None:
            return None
        _s, x, y, w, h, rot = best
        out[rid] = (x, y, rot, w, h)
        x1 = x + w + GUTTER_PX
        new = []
        for sx, sy, sw in sky:
            ex = sx + sw
            if ex <= x or sx >= x1:
                new.append([sx, sy, sw])
                continue
            if sx < x:
                new.append([sx, sy, x - sx])
            if ex > x1:
                new.append([x1, sy, ex - x1])
        new.append([x, y + h + GUTTER_PX, min(x1, hi) - x])
        new.sort()
        merged = []
        for q in new:
            if q[2] <= 0:
                continue
            if merged and merged[-1][1] == q[1] and merged[-1][0] + merged[-1][2] == q[0]:
                merged[-1][2] += q[2]
            else:
                merged.append(q)
        sky = merged
    return out
