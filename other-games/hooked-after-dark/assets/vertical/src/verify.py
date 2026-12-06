"""Numeric checks on the EXPORTED GLBs (plain python3, no Blender).
  python3 verify.py      -> prints results and writes measured values to verify_report.json

Coordinates: glTF (= Roblox before the pack merger's 180 deg yaw). Heights (Y) are unaffected by the yaw.
DropRing   : deck top height (ray casts straight down onto the planks), open-hole inner radius
             (min distance of any vertex / edge from the ring axis), railing gap direction.
Cliff_Ledge: walkable top height (ray casts over the shelf), pool floor height, pool opening size.
"""
import json, struct, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glbtools import load_tris

V = '/work/HookedAfterDark/assets/vertical'


def load(name):
    b = open(f'{V}/glb/{name}.glb', 'rb').read()
    cl = struct.unpack('<I', b[12:16])[0]
    js = json.loads(b[20:20 + cl])
    off = 20 + cl
    bl = struct.unpack('<I', b[off:off + 4])[0]
    bin_ = b[off + 8:off + 8 + bl]
    prim = js['meshes'][0]['primitives'][0]

    def acc(i):
        a = js['accessors'][i]
        bv = js['bufferViews'][a['bufferView']]
        o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        n = a['count']
        if a['type'] == 'VEC3':
            return [struct.unpack_from('<3f', bin_, o + 12 * k) for k in range(n)]
        fmt = {5123: '<H', 5125: '<I', 5121: '<B'}[a['componentType']]
        sz = struct.calcsize(fmt)
        return [struct.unpack_from(fmt, bin_, o + sz * k)[0] for k in range(n)]
    P = acc(prim['attributes']['POSITION'])
    I = acc(prim['indices'])
    T = [(P[I[k]], P[I[k + 1]], P[I[k + 2]]) for k in range(0, len(I), 3)]
    return P, T


def ray_down(T, x, z):
    """Highest surface hit by a vertical ray at (x, z); returns y or None."""
    best = None
    for a, b, c in T:
        if max(a[0], b[0], c[0]) < x or min(a[0], b[0], c[0]) > x:
            continue
        if max(a[2], b[2], c[2]) < z or min(a[2], b[2], c[2]) > z:
            continue
        d = (b[0] - a[0]) * (c[2] - a[2]) - (c[0] - a[0]) * (b[2] - a[2])
        if abs(d) < 1e-12:
            continue
        u = ((x - a[0]) * (c[2] - a[2]) - (c[0] - a[0]) * (z - a[2])) / d
        v = ((b[0] - a[0]) * (z - a[2]) - (x - a[0]) * (b[2] - a[2])) / d
        if u < -1e-9 or v < -1e-9 or u + v > 1 + 1e-9:
            continue
        y = a[1] + u * (b[1] - a[1]) + v * (c[1] - a[1])
        best = y if best is None else max(best, y)
    return best


def seg_dist0(p, q):
    """distance from the Y axis to segment pq in the XZ plane"""
    px, pz, qx, qz = p[0], p[2], q[0], q[2]
    dx, dz = qx - px, qz - pz
    L = dx * dx + dz * dz
    t = 0 if L == 0 else max(0, min(1, -(px * dx + pz * dz) / L))
    return math.hypot(px + t * dx, pz + t * dz)


def bbox(P):
    mn = [min(p[i] for p in P) for i in range(3)]
    mx = [max(p[i] for p in P) for i in range(3)]
    return mn, mx


def drop_ring():
    P, T = load('DropRing')
    mn, mx = bbox(P)
    hits = []
    for k in range(72):
        a = 2 * math.pi * (k + 0.5) / 72 + 0.013     # avoid exact plank gaps
        for r in (35.0, 37.5, 40.0, 42.5, 44.5):
            y = ray_down(T, r * math.cos(a), r * math.sin(a))
            if y is not None:
                hits.append(round(y, 4))
    from collections import Counter
    cnt = Counter(hits)
    deck = cnt.most_common(1)[0][0]
    inner_v = min(math.hypot(p[0], p[2]) for p in P)
    inner_e = min(min(seg_dist0(a, b), seg_dist0(b, c), seg_dist0(c, a)) for a, b, c in T)
    centre_hole = ray_down(T, 0.0, 0.0)
    # railing gap: find angles with no geometry above y=1.6 near the outer edge (glTF +Z = Blender -Y = front)
    occupied = [False] * 720
    for tri in T:
        if min(p[1] for p in tri) < 1.4 or min(math.hypot(p[0], p[2]) for p in tri) < 43:
            continue
        angs = sorted(math.degrees(math.atan2(p[2], p[0])) % 360 for p in tri)
        if angs[-1] - angs[0] > 180:      # wraps around 0
            rng = [(angs[-1], 360), (0, angs[0])] if False else [(0, 360)]
            angs2 = sorted((x + 180) % 360 for x in angs)
            rng = [((angs2[0] - 180) % 360, (angs2[-1] - 180) % 360)]
            if rng[0][0] > rng[0][1]:
                rng = [(rng[0][0], 360), (0, rng[0][1])]
        else:
            rng = [(angs[0], angs[-1])]
        for lo, hi in rng:
            for k in range(int(lo * 2), min(720, int(hi * 2) + 1)):
                occupied[k] = True
    # longest free run (circular)
    best, cur, start, bstart = 0, 0, 0, 0
    for k in range(1440):
        if not occupied[k % 720]:
            if cur == 0:
                start = k
            cur += 1
            if cur > best:
                best, bstart = cur, start
        else:
            cur = 0
    gap_deg = best / 2
    gap_mid = ((bstart + best / 2) / 2) % 360
    res = dict(deckTopY=deck, deckTopSamples=len(hits), deckTopShare=round(cnt[deck] / len(hits), 3),
               holeInnerRadius_vertices=round(inner_v, 3), holeInnerRadius_edges=round(inner_e, 3),
               anythingAtCentre=centre_hole, bboxMinY=round(mn[1], 3), bboxMaxY=round(mx[1], 3),
               bboxCentre=[round((a + b) / 2, 3) for a, b in zip(mn, mx)],
               railingGapWidthStuds_at_r45=round(math.radians(gap_deg) * 45.1, 2),
               railingGapCentreDeg_glTF=round(gap_mid, 1),
               railingGapNote='glTF angle 90 deg = +Z in glTF = Blender -Y = Roblox -Z after the pack yaw')
    return res


def cliff_ledge():
    P, T = load('Cliff_Ledge')
    mn, mx = bbox(P)
    ex = json.load(open(V + '/src/extra_notes.json'))['Cliff_Ledge']
    pc = ex['poolCenter']           # roblox axes after the merger yaw: x = -gltf x, z = -gltf z
    cx, cz = -pc[0], -pc[2]         # back to glTF axes
    top, inpool = [], []
    for i in range(-16, 17):
        for j in range(-12, 13):
            x, z = i * 0.5, j * 0.5
            dx, dz = x - cx, z - cz
            y = ray_down(T, x, z)
            if y is None:
                continue
            if abs(dx) < 3.0 and abs(dz) < 2.0:
                inpool.append(round(y, 3))
            elif (abs(dx) > 4.2 or abs(dz) > 3.2) and abs(x) < 6.0 and abs(z) < 5.5:
                top.append(round(y, 3))
    from collections import Counter
    t = Counter(top).most_common(1)[0]
    f = Counter(inpool).most_common(1)[0]
    # opening size along the pool centre lines
    def edge(dxs, axis):
        last = None
        for d in dxs:
            x = cx + (d if axis == 0 else 0); z = cz + (d if axis == 1 else 0)
            y = ray_down(T, x, z)
            if y is not None and y > 2.45:
                return d
        return None
    steps = [k * 0.01 for k in range(0, 700)]
    hx = edge(steps, 0) - 0.005; hz = edge(steps, 1) - 0.005
    hxn = edge([-s for s in steps], 0) + 0.005; hzn = edge([-s for s in steps], 1) + 0.005
    res = dict(ledgeTopY=t[0], ledgeTopShare=round(t[1] / len(top), 3), maxTopSurfaceY=max(top),
               poolFloorY=f[0], poolOpening=[round(hx - hxn, 2), round(hz - hzn, 2)],
               bboxMinY=round(mn[1], 3), bboxMaxY=round(mx[1], 3),
               bboxCentre=[round((a + b) / 2, 3) for a, b in zip(mn, mx)],
               backFaceZ_glTF=round(mn[2], 3))
    return res


if __name__ == '__main__':
    out = {'DropRing': drop_ring(), 'Cliff_Ledge': cliff_ledge()}
    print(json.dumps(out, indent=1))
    json.dump(out, open(V + '/src/verify_report.json', 'w'), indent=1)
