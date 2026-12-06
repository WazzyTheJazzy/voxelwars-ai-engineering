"""Write the untextured Neon meshes of the venues as GLBs, built from tubes and small spheres. Standard library only.

    python neonmesh.py <garage.StringBulbs | club.NeonArch | festival.FestoonLights> <out.glb>

Phase 4 (report 06 C2, route R3): a thin glowing shape (bulbs on a wire, a neon arch tube) comes out of Meshy as a lumpy
blob at 400-800 tris, so these three are made here instead, at 0 credits. Units are studs, +Y up, the front faces +Z.
Each file holds one mesh with POSITION, NORMAL and 16-bit indices and one plain material (baseColorFactor = the Neon
colour); Studio sets Material Neon and Color from the template, so the material is only a preview.

- garage.StringBulbs: one wire sagging 1.5 across 20 studs with 12 bulbs (report 06 C2: y 11..13, #FFD34D).
- festival.FestoonLights: 3 swags across 21 studs, sag 0.45, 6 bulbs each (#FFD34D). Hang it at or above venue y 15.6, or
  inside x 4.4..7.1 below that (report 09 RB12).
- club.NeonArch: a 0.44-thick tube on an arch 9 wide (centreline) and 12.9 tall, measured from the club concept's chrome
  trim (#FF3DA8). World-builder fits it to the shell's alcove in Studio.
Run glbcheck.py on the output afterwards. Exit 0 = written, 1 = error.
"""
import argparse
import math
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "shared-assets", "meshy", "tools"))
import glbio as g  # noqa: E402

FLOAT, USHORT = 5126, 5123
ARRAY_BUFFER, ELEMENT_ARRAY_BUFFER = 34962, 34963

SHAPES = {
    "garage.StringBulbs": {"kind": "festoon", "node": "StringBulbs", "color": "#FFD34D", "width": 20.0, "swags": 1, "sag": 1.5,
                           "bulbs": 12, "bulbRadius": 0.26, "drop": 0.3, "wireRadius": 0.05, "wireSides": 3, "segments": 24},
    "festival.FestoonLights": {"kind": "festoon", "node": "FestoonLights", "color": "#FFD34D", "width": 21.0, "swags": 3, "sag": 0.45,
                               "bulbs": 6, "bulbRadius": 0.24, "drop": 0.28, "wireRadius": 0.05, "wireSides": 3, "segments": 10},
    "club.NeonArch": {"kind": "arch", "node": "NeonArch", "color": "#FF3DA8", "halfWidth": 4.5, "legHeight": 8.4, "tubeRadius": 0.22,
                      "tubeSides": 10, "arcSegments": 24, "legSegments": 2},
}


class Mesh:
    def __init__(self):
        self.positions, self.normals, self.indices = [], [], []

    def vertex(self, p, n):
        self.positions.append(p)
        self.normals.append(n)
        return len(self.positions) - 1

    def tri(self, a, b, c):
        self.indices.extend((a, b, c))


def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _unit(v):
    n = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]) or 1.0
    return (v[0] / n, v[1] / n, v[2] / n)


def tube(mesh, path, radius, sides):
    """An open tube along a polyline that lies in the XY plane (its rings face the path direction)."""
    rings = []
    for i, p in enumerate(path):
        ahead = path[min(i + 1, len(path) - 1)]
        behind = path[max(i - 1, 0)]
        tangent = _unit(_sub(ahead, behind))
        side = _unit(_cross(tangent, (0.0, 0.0, 1.0)))  # in the XY plane, across the path
        up = (0.0, 0.0, 1.0)
        ring = []
        for k in range(sides):
            a = 2 * math.pi * k / sides
            n = tuple(math.cos(a) * side[j] + math.sin(a) * up[j] for j in range(3))
            ring.append(mesh.vertex(tuple(p[j] + radius * n[j] for j in range(3)), n))
        rings.append(ring)
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(sides):
            a, b = r0[k], r0[(k + 1) % sides]
            c, d = r1[k], r1[(k + 1) % sides]
            mesh.tri(a, c, b)
            mesh.tri(b, c, d)


def icosphere(mesh, centre, radius):
    """A 20-triangle sphere (icosahedron), outward winding."""
    t = (1 + math.sqrt(5)) / 2
    raw = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t),
           (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
    faces = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6),
             (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7),
             (9, 8, 1)]
    ids = []
    for v in raw:
        n = _unit(v)
        ids.append(mesh.vertex(tuple(centre[j] + radius * n[j] for j in range(3)), n))
    for a, b, c in faces:
        mesh.tri(ids[a], ids[b], ids[c])


def festoon(mesh, s):
    """Wire swags hanging from attach points at y 0 (the top of the shape), bulbs hanging under the wire."""
    width, swags, sag = s["width"], s["swags"], s["sag"]
    span = width / swags
    path = []
    for w in range(swags):
        for k in range(s["segments"] + (1 if w == swags - 1 else 0)):
            u = k / s["segments"]
            x = -width / 2 + span * (w + u)
            path.append((x, -sag * 4 * u * (1 - u), 0.0))
    tube(mesh, path, s["wireRadius"], s["wireSides"])
    for w in range(swags):
        for b in range(s["bulbs"]):
            u = (b + 0.5) / s["bulbs"]
            x = -width / 2 + span * (w + u)
            y = -sag * 4 * u * (1 - u) - s["drop"]
            icosphere(mesh, (x, y, 0.0), s["bulbRadius"])


def arch(mesh, s):
    """An inverted U: two straight legs from y 0 and a half circle on top, centred on x 0."""
    hw, leg = s["halfWidth"], s["legHeight"]
    path = [(-hw, leg * k / s["legSegments"], 0.0) for k in range(s["legSegments"])]
    for k in range(s["arcSegments"] + 1):
        a = math.pi - math.pi * k / s["arcSegments"]
        path.append((hw * math.cos(a), leg + hw * math.sin(a), 0.0))
    path += [(hw, leg - leg * k / s["legSegments"], 0.0) for k in range(1, s["legSegments"] + 1)]
    tube(mesh, path, s["tubeRadius"], s["tubeSides"])


def to_glb(mesh, node_name, color_hex, path):
    if len(mesh.positions) > 65535:
        raise ValueError("too many vertices for 16-bit indices")
    pos = b"".join(struct.pack("<3f", *p) for p in mesh.positions)
    nrm = b"".join(struct.pack("<3f", *n) for n in mesh.normals)
    idx = struct.pack(f"<{len(mesh.indices)}H", *mesh.indices)
    idx += b"\0" * (-len(idx) % 4)
    bin_ = pos + nrm + idx
    lo = [min(p[j] for p in mesh.positions) for j in range(3)]
    hi = [max(p[j] for p in mesh.positions) for j in range(3)]
    rgb = [int(color_hex[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    gltf = {
        "asset": {"version": "2.0", "generator": "HYPE DROP tools/neonmesh.py"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": node_name, "mesh": 0}],
        "meshes": [{"name": node_name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1}, "indices": 2, "material": 0}]}],
        "materials": [{"name": f"Neon_{color_hex[1:]}", "pbrMetallicRoughness": {
            "baseColorFactor": rgb + [1.0], "metallicFactor": 0.0, "roughnessFactor": 1.0}}],
        "buffers": [{"byteLength": len(bin_)}],
        "bufferViews": [
            {"buffer": 0, "byteOffset": 0, "byteLength": len(pos), "target": ARRAY_BUFFER},
            {"buffer": 0, "byteOffset": len(pos), "byteLength": len(nrm), "target": ARRAY_BUFFER},
            {"buffer": 0, "byteOffset": len(pos) + len(nrm), "byteLength": len(mesh.indices) * 2, "target": ELEMENT_ARRAY_BUFFER},
        ],
        "accessors": [
            {"bufferView": 0, "componentType": FLOAT, "count": len(mesh.positions), "type": "VEC3", "min": lo, "max": hi},
            {"bufferView": 1, "componentType": FLOAT, "count": len(mesh.normals), "type": "VEC3"},
            {"bufferView": 2, "componentType": USHORT, "count": len(mesh.indices), "type": "SCALAR"},
        ],
    }
    g.write_glb(path, gltf, bin_)
    return len(mesh.indices) // 3, [hi[j] - lo[j] for j in range(3)]


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("asset", choices=sorted(SHAPES))
    ap.add_argument("out")
    a = ap.parse_args()
    s = SHAPES[a.asset]
    mesh = Mesh()
    (festoon if s["kind"] == "festoon" else arch)(mesh, s)
    try:
        tris, size = to_glb(mesh, s["node"], s["color"], a.out)
    except (OSError, ValueError) as e:
        print(f"error: {e}", file=sys.stderr)
        return 1
    print(f"wrote {a.out}: {tris} tris, {len(mesh.positions)} vertices, size {size[0]:.2f} x {size[1]:.2f} x {size[2]:.2f} studs")
    return 0


if __name__ == "__main__":
    sys.exit(main())
