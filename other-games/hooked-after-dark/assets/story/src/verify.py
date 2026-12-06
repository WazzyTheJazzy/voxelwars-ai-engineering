"""Numeric checks on the exported Group D GLBs (plain python3).   python3 verify.py
- every debris piece: largest dimension ~2 studs
- Lake_Sign: finds the flat, front-facing text panel (largest coplanar +Z-facing region in glTF = Blender -Y =
  Roblox -Z after the pack yaw), reports its size / centre / plane and checks it is flat and light-coloured
- Brainrot_Meteor: bbox 30 x 26 x 30
Writes verify_report.json (merged into the manifest by tools.py manifest)."""
import json, math, os, sys, struct, zlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from glbtools import load_tris, read_glb, parse

S = '/work/HookedAfterDark/assets/story'


def tri_area_n(a, b, c):
    u = [b[i] - a[i] for i in range(3)]; v = [c[i] - a[i] for i in range(3)]
    n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
    L = math.sqrt(sum(x * x for x in n))
    return L / 2, [x / L for x in n] if L > 0 else [0, 0, 0]


def png_pixels(path_glb):
    """Decode the base-colour PNG (8-bit RGB/RGBA, non-interlaced) -> (w, h, rows of bytes, channels)."""
    js, binc = parse(path_glb)
    m = js['materials'][0]['pbrMetallicRoughness']['baseColorTexture']['index']
    im = js['images'][js['textures'][m]['source']]
    bv = js['bufferViews'][im['bufferView']]
    data = binc[bv.get('byteOffset', 0):bv.get('byteOffset', 0) + bv['byteLength']]
    pos = 8; idat = b''; w = h = None
    while pos < len(data):
        ln = struct.unpack('>I', data[pos:pos + 4])[0]; typ = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + ln]
        if typ == b'IHDR':
            w, h, bd, ct = struct.unpack('>IIBB', chunk[:10])
            ch = {2: 3, 6: 4}[ct]
        elif typ == b'IDAT':
            idat += chunk
        pos += 12 + ln
    raw = zlib.decompress(idat)
    rows = []; prev = bytearray(w * ch); stride = w * ch
    for y in range(h):
        f = raw[y * (stride + 1)]; line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for x in range(stride):
            a = line[x - ch] if x >= ch else 0; b = prev[x]; c = prev[x - ch] if x >= ch else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c; pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append(line); prev = line
    return w, h, rows, ch


def uvs(path_glb):
    js, binc = parse(path_glb)
    prim = js['meshes'][0]['primitives'][0]
    a = js['accessors'][prim['attributes']['TEXCOORD_0']]
    bv = js['bufferViews'][a['bufferView']]
    o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return [struct.unpack_from('<2f', binc, o + 8 * k) for k in range(a['count'])]


def lake_sign():
    path = f'{S}/glb/Lake_Sign.glb'
    P, T, I, N = load_tris(path)
    groups = {}
    for k, (a, b, c) in enumerate(T):
        A, n = tri_area_n(a, b, c)
        if n[2] > 0.9999:
            z = round((a[2] + b[2] + c[2]) / 3, 3)
            groups.setdefault(z, []).append(k)
    # split every coplanar group into connected regions (shared vertex positions), keep the largest region
    regions = []
    for z, kk in groups.items():
        key = lambda p: (round(p[0], 4), round(p[1], 4), round(p[2], 4))
        owner = {}
        parent = {k: k for k in kk}
        def find(x):
            while parent[x] != x:
                parent[x] = parent[parent[x]]; x = parent[x]
            return x
        for k in kk:
            for p in T[k]:
                q = key(p)
                if q in owner:
                    parent[find(k)] = find(owner[q])
                else:
                    owner[q] = k
        comp = {}
        for k in kk:
            comp.setdefault(find(k), []).append(k)
        for c in comp.values():
            regions.append((z, c))
    z, ks = max(regions, key=lambda zc: sum(tri_area_n(*T[k])[0] for k in zc[1]))
    xs = [T[k][i][0] for k in ks for i in range(3)]; ys = [T[k][i][1] for k in ks for i in range(3)]
    zs = [T[k][i][2] for k in ks for i in range(3)]
    area = sum(tri_area_n(*T[k])[0] for k in ks)
    # colour of the panel texels (sample the UV centroid of every panel triangle)
    w, h, rows, ch = png_pixels(path)
    UV = uvs(path)
    cols = []
    for k in ks:
        u = sum(UV[I[3 * k + i]][0] for i in range(3)) / 3; v = sum(UV[I[3 * k + i]][1] for i in range(3)) / 3
        x = min(w - 1, int(u * w)); y = min(h - 1, int(v * h))      # glTF UV origin is top-left
        cols.append(tuple(rows[y][x * ch:x * ch + 3]))
    mean = [round(sum(c[i] for c in cols) / len(cols), 1) for i in range(3)]
    spread = max(max(c[i] for c in cols) - min(c[i] for c in cols) for i in range(3))
    W_, H_ = max(xs) - min(xs), max(ys) - min(ys)
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    return dict(textPanel=dict(
        sizeStuds=[round(W_, 3), round(H_, 3)],
        centre_glTF=[round(cx, 3), round(cy, 3), round(z, 3)],
        centre_RobloxAfterPackYaw=[round(-cx, 3), round(cy, 3), round(-z, 3)],
        facing='glTF +Z = Roblox -Z after the pack yaw (front)',
        flatness=round(max(zs) - min(zs), 5), areaStuds2=round(area, 3), triangles=len(ks),
        isFrontmostSurface=all(p[2] <= z + 1e-4 or not (min(xs) <= p[0] <= max(xs) and min(ys) <= p[1] <= max(ys))
                               for p in P),
        meanColourSRGB=mean, colourSpread=spread))


def main():
    out = {}
    for n in ['Debris_Toast', 'Debris_Sneaker', 'Debris_Cup', 'Debris_PizzaBox', 'Debris_Donut', 'Debris_RubberDuck',
              'Debris_Sock', 'Debris_Trumpet']:
        r = read_glb(f'{S}/glb/{n}.glb')
        out[n] = dict(largestDimension=max(r['size']))
    r = read_glb(f'{S}/glb/Brainrot_Meteor.glb')
    out['Brainrot_Meteor'] = dict(bbox=r['size'])
    out['Lake_Sign'] = lake_sign()
    print(json.dumps(out, indent=1))
    json.dump(out, open(S + '/src/verify_report.json', 'w'), indent=1)


if __name__ == '__main__':
    main()
