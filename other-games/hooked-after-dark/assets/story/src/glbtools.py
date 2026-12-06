"""GLB reading helpers shared by tools.py / verify.py (plain python3, no Blender)."""
import json, struct


def parse(path):
    b = open(path, 'rb').read()
    magic, ver, ln = struct.unpack('<III', b[:12])
    assert magic == 0x46546C67, 'not a GLB'
    cl = struct.unpack('<I', b[12:16])[0]
    js = json.loads(b[20:20 + cl])
    off = 20 + cl
    bl = struct.unpack('<I', b[off:off + 4])[0]
    binc = b[off + 8:off + 8 + bl]
    return js, binc


def png_size(data):
    assert data[:8] == b'\x89PNG\r\n\x1a\n', 'image is not PNG'
    w, h = struct.unpack('>II', data[16:24])
    return w, h


def read_glb(path):
    js, binc = parse(path)
    mn = [1e9] * 3; mx = [-1e9] * 3; tris = 0
    nodes = js.get('nodes', [])
    meshnodes = [n for n in nodes if 'mesh' in n]
    warn = []
    for n in meshnodes:
        for k in ('translation', 'scale', 'matrix'):
            if k in n:
                warn.append(f'node has {k}')
        if n.get('rotation', [0, 0, 0, 1]) != [0, 0, 0, 1]:
            warn.append('node has rotation')
    colors = False
    for m in js['meshes']:
        for p in m['primitives']:
            a = js['accessors'][p['attributes']['POSITION']]
            for i in range(3):
                mn[i] = min(mn[i], a['min'][i]); mx[i] = max(mx[i], a['max'][i])
            if 'indices' in p:
                tris += js['accessors'][p['indices']]['count'] // 3
            if any(k.startswith('COLOR_') for k in p['attributes']):
                colors = True
    imgs = []
    for im in js.get('images', []):
        if 'bufferView' not in im:
            imgs.append(dict(embedded=False, uri=im.get('uri')))
            continue
        bv = js['bufferViews'][im['bufferView']]
        data = binc[bv.get('byteOffset', 0):bv.get('byteOffset', 0) + bv['byteLength']]
        w, h = png_size(data)
        imgs.append(dict(embedded=True, mime=im.get('mimeType'), size=[w, h]))
    mats = js.get('materials', [])
    base_tex = normal_tex = None
    if mats:
        m = mats[0]
        pbr = m.get('pbrMetallicRoughness', {})
        if 'baseColorTexture' in pbr:
            base_tex = imgs[js['textures'][pbr['baseColorTexture']['index']]['source']]['size']
        if 'normalTexture' in m:
            normal_tex = imgs[js['textures'][m['normalTexture']['index']]['source']]['size']
    return dict(objects=len(meshnodes), names=[n.get('name') for n in meshnodes], meshes=len(js['meshes']),
                prims=sum(len(m['primitives']) for m in js['meshes']), mats=len(mats), imgs=imgs,
                base_tex=base_tex, normal_tex=normal_tex, vertex_colors=colors, tris=tris, min=mn, max=mx,
                size=[round(mx[i] - mn[i], 2) for i in range(3)],
                center=[round((mx[i] + mn[i]) / 2, 3) for i in range(3)], warn=warn)


def load_tris(path):
    """Positions + triangles of the (single) primitive."""
    js, binc = parse(path)
    prim = js['meshes'][0]['primitives'][0]

    def acc(i):
        a = js['accessors'][i]
        bv = js['bufferViews'][a['bufferView']]
        o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        n = a['count']
        if a['type'] == 'VEC3':
            return [struct.unpack_from('<3f', binc, o + 12 * k) for k in range(n)]
        fmt = {5123: '<H', 5125: '<I', 5121: '<B'}[a['componentType']]
        sz = struct.calcsize(fmt)
        return [struct.unpack_from(fmt, binc, o + sz * k)[0] for k in range(n)]
    P = acc(prim['attributes']['POSITION'])
    I = acc(prim['indices'])
    N = acc(prim['attributes']['NORMAL']) if 'NORMAL' in prim['attributes'] else None
    T = [(P[I[k]], P[I[k + 1]], P[I[k + 2]]) for k in range(0, len(I), 3)]
    return P, T, I, N
