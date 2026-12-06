"""Independent GLB check (plain python3, no Blender):  python3 verify_glbs.py
Parses every fish GLB and checks the HD contract: one node/mesh/material named like the file, tris
12k-18k, base colour + normal textures embedded at 1024x1024, no vertex colours, 4.0 studs along the
front axis (glTF Z), bbox centred on the origin and manifest agreement. (Head direction = eyes at
Blender -Y is asserted by build_fish.py at build time.)
"""
import json, os, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
FISH = os.path.dirname(HERE)
GLB = os.path.join(FISH, 'glb')


def read_glb(path):
    data = open(path, 'rb').read()
    magic, ver, total = struct.unpack_from('<III', data, 0)
    assert magic == 0x46546C67 and total == len(data)
    off, js, binc = 12, None, b''
    while off < len(data):
        ln, typ = struct.unpack_from('<II', data, off)
        chunk = data[off + 8: off + 8 + ln]
        if typ == 0x4E4F534A:
            js = json.loads(chunk)
        elif typ == 0x004E4942:
            binc = chunk
        off += 8 + ln
    return js, binc


def main():
    man = {e['name']: e for e in json.load(open(os.path.join(FISH, 'manifest.json')))}
    bad = 0
    print('%-28s %6s %5s %5s %-22s %-24s %s' % ('name', 'tris', 'mesh', 'imgs', 'size xyz (studs)', 'centre', 'checks'))
    for fn in sorted(os.listdir(GLB)):
        if not fn.endswith('.glb'):
            continue
        name = fn[:-4]
        js, binc = read_glb(os.path.join(GLB, fn))
        prims = [p for m in js['meshes'] for p in m['primitives']]
        tris = sum(js['accessors'][p['indices']]['count'] // 3 for p in prims)
        pos = js['accessors'][prims[0]['attributes']['POSITION']]
        mn, mx = pos['min'], pos['max']
        size = [b - a for a, b in zip(mn, mx)]
        ctr = [(a + b) / 2 for a, b in zip(mn, mx)]
        imgs = []
        for im in js.get('images', []):
            bv = js['bufferViews'][im['bufferView']]
            raw = binc[bv.get('byteOffset', 0): bv.get('byteOffset', 0) + bv['byteLength']]
            imgs.append(struct.unpack('>II', raw[16:24]))
        mat = js['materials'][0]
        checks = []
        if len(js['nodes']) != 1 or js['nodes'][0].get('name') != name:
            checks.append('NODE')
        if len(js['meshes']) != 1 or len(prims) != 1 or len(js['materials']) != 1:
            checks.append('COUNT')
        if not 12000 <= tris <= 18000:
            checks.append('TRIS')
        if len(imgs) != 2 or any(wh != (1024, 1024) for wh in imgs):
            checks.append('IMG')
        if 'baseColorTexture' not in mat.get('pbrMetallicRoughness', {}) or 'normalTexture' not in mat:
            checks.append('MAT')
        if any(k.startswith('COLOR') for k in prims[0]['attributes']):
            checks.append('VCOL')
        if abs(size[2] - 4.0) > 0.01 or max(size[0], size[1]) > 4.0:
            checks.append('SIZE')
        if any(abs(c) > 1e-3 for c in ctr):
            checks.append('CENTRE')
        m = man.get(name)
        if not m or m['tris'] != tris or m.get('texture') != [1024, 1024] or not m.get('normalMap') or \
                any(abs(a - b) > 0.002 for a, b in zip(m['size'], size)):
            checks.append('MANIFEST')
        bad += bool(checks)
        print('%-28s %6d %5d %5d %-22s %-24s %s' % (name.replace('Fish_', ''), tris, len(js['meshes']), len(imgs),
                                                   ' '.join('%.2f' % s for s in size),
                                                   ' '.join('%.4f' % c for c in ctr), ','.join(checks) or 'OK'))
    print('FAILED' if bad else 'ALL OK', bad)
    return bad


if __name__ == '__main__':
    sys.exit(1 if main() else 0)
