"""python3 tools.py check|manifest|sheet  (plain python3, no Blender)
check    : read bounds/tris back from every GLB (Roblox axes = glTF axes)
manifest : write ../manifest.json
sheet    : contact sheet preview/_sheet.png
"""
import json, struct, sys, os, glob

W = '/work/HookedAfterDark/assets/world'

# name -> (category, spec size [x,y,z] roblox, notes)
SPEC = {
    'Rod_Twig': ('rod', [0.5, 0.5, 7], 'Tip toward front (-Z), handle/reel at +Z end.'),
    'Rod_Oak': ('rod', [0.5, 0.6, 7], 'Tip toward front (-Z), handle/reel at +Z end.'),
    'Rod_Fiberglass': ('rod', [0.5, 0.6, 7], 'Tip toward front (-Z), handle/reel at +Z end.'),
    'Rod_Carbon': ('rod', [0.5, 0.6, 7], 'Tip toward front (-Z), handle/reel at +Z end.'),
    'Rod_Lantern': ('rod', [0.6, 0.8, 7], 'Tip toward front (-Z). Lantern glass is glow_yellow (make Neon / add PointLight near tip).'),
    'Rod_Abyss': ('rod', [0.6, 0.9, 7.5], 'Tip toward front (-Z). Reel eye + tip orb are glow_cyan.'),
    'Lurker_Head': ('monster', [26, 22, 28], ''),
    'Lurker_Eye': ('monster', [6, 6, 3], 'Pupil slit faces front (-Z). Origin = bbox center.'),
    'Dock_Deck': ('dock', [10, 1, 10], 'Tiles seamlessly on a 10x10 grid (planks run along X, half-gaps at the Z edges). Top surface at +0.5.'),
    'Dock_Post': ('dock', [1.4, 20, 1.4], 'Origin center. Rope wrap near the top.'),
    'Dock_Railing': ('dock', [10, 3, 0.6], 'Segment spans X; posts at both ends (shared when tiled 10 apart).'),
    'Stall_Market': ('building', [14, 11, 10], ''),
    'Stall_RodShop': ('building', [14, 11, 10], ''),
    'Beacon': ('prop', [3, 7, 3], 'Origin center. Fire bowl open at the top; add flame at the top center.'),
    'Leaderboard_Board': ('prop', [12, 14, 1], ''),
    'Aquarium_Pedestal': ('aquarium', [6, 3, 6], 'Round base/column with a rounded-square 5.2 top (so the 5x5 tank corners do not overhang). Top surface at +1.5 from origin; Aquarium_Glass sits on it.'),
    'Aquarium_Glass': ('aquarium', [5, 5, 5], 'Open top. Glass panes = ice color, rim/base = brass.'),
    'CollectPad': ('aquarium', [8, 1, 8], 'Coin symbol + center disc are glow_yellow / gold.'),
    'Plot_Floor': ('aquarium', [40, 1, 30], 'Plank surface at +0.49 from origin (brass corner caps overhang 0.15, bbox 40.3 x 30.3).'),
    'Tree_Pine': ('nature', [8, 22, 8], 'Origin = bbox center (base is at -11).'),
    'Tree_Round': ('nature', [12, 18, 12], 'Origin = bbox center (base is at -9).'),
    'Bush': ('nature', [6, 4, 6], ''),
    'Rock_A': ('nature', [6, 4, 5], 'Spec says 3-10 studs.'),
    'Rock_B': ('nature', [9, 5, 7], 'Spec says 3-10 studs.'),
    'Rock_C': ('nature', [3.5, 3, 3], 'Spec says 3-10 studs.'),
    'Reeds': ('nature', [4, 6, 4], ''),
    'Cattails': ('nature', [3, 6, 3], ''),
    'LilyPad': ('pond', [4, 0.2, 4], ''),
    'LilyFlower': ('pond', [1.5, 1.2, 1.5], ''),
    'Log': ('pond', [10, 2, 2], 'Long axis = X.'),
    'Buoy': ('pond', [2.5, 5, 2.5], 'Flat white sign plate for the zone name faces front (-Z): face center (0, 0.8, -0.29) from origin, 2.2 x 0.95 studs (dark red border). Top lamp is glow_yellow.'),
    'Boat': ('prop', [6, 3, 14], 'Bow toward front (-Z).'),
    'Lantern': ('prop', [1, 2, 1], 'Hanging ring at top. Glass core is glow_yellow; add the light at the center.'),
    'Bobber': ('prop', [0.7, 1.2, 0.7], 'Antenna up.'),
    'Crate': ('prop', [3, 3, 3], ''),
    'Barrel': ('prop', [2.5, 3.5, 2.5], ''),
}
EXTRA = {}
if os.path.exists(W + '/src/extra_notes.json'):
    EXTRA = json.load(open(W + '/src/extra_notes.json'))


def read_glb(path):
    b = open(path, 'rb').read()
    magic, ver, ln = struct.unpack('<III', b[:12])
    cl, ct = struct.unpack('<II', b[12:20])
    js = json.loads(b[20:20 + cl])
    mn = [1e9] * 3; mx = [-1e9] * 3; tris = 0
    nodes = js.get('nodes', [])
    meshnodes = [n for n in nodes if 'mesh' in n]
    for n in meshnodes:
        for k in ('translation', 'rotation', 'scale', 'matrix'):
            if k in n and k != 'rotation' or (k == 'rotation' and n.get(k, [0, 0, 0, 1]) != [0, 0, 0, 1]):
                print('  WARN node has', k, n[k], path)
    for m in js['meshes']:
        for p in m['primitives']:
            a = js['accessors'][p['attributes']['POSITION']]
            for i in range(3):
                mn[i] = min(mn[i], a['min'][i]); mx[i] = max(mx[i], a['max'][i])
            if 'indices' in p:
                tris += js['accessors'][p['indices']]['count'] // 3
    # embedded image sizes (PNG IHDR / JPEG SOF)
    binstart = 20 + cl + 8
    isz = []
    for im in js.get('images', []):
        bv = js['bufferViews'][im['bufferView']]
        o = binstart + bv.get('byteOffset', 0)
        data = b[o:o + bv['byteLength']]
        if data[:8] == b'\x89PNG\r\n\x1a\n':
            isz.append(list(struct.unpack('>II', data[16:24])))
        else:
            isz.append(['?', im.get('mimeType')])
    mat = js.get('materials', [{}])[0] if js.get('materials') else {}
    has_n = 'normalTexture' in mat
    has_c = 'baseColorTexture' in mat.get('pbrMetallicRoughness', {})
    uvsets = sum(1 for k in js['meshes'][0]['primitives'][0]['attributes'] if k.startswith('TEXCOORD'))
    vcols = any(k.startswith('COLOR') for k in js['meshes'][0]['primitives'][0]['attributes'])
    return dict(objects=len(meshnodes), names=[n.get('name') for n in meshnodes],
                meshes=len(js['meshes']), mats=len(js.get('materials', [])), prims=len(js['meshes'][0]['primitives']),
                imgs=len(js.get('images', [])), isz=isz, normal=has_n, color=has_c, uvsets=uvsets, vcols=vcols,
                tris=tris, min=mn, max=mx,
                size=[round(mx[i] - mn[i], 2) for i in range(3)],
                center=[round((mx[i] + mn[i]) / 2, 3) for i in range(3)])


def check():
    sys.path.insert(0, W + '/src')
    from hd_config import CFG, TEX1024
    base = json.load(open(W + '/src/contract_base.json'))
    ok = True
    for n, (cat, sz, _) in SPEC.items():
        p = f'{W}/glb/{n}.glb'
        if not os.path.exists(p):
            print(f'MISSING {n}'); ok = False; continue
        r = read_glb(p)
        flag = ''
        if r['objects'] != 1 or r['names'] != [n] or r['meshes'] != 1 or r['prims'] != 1: flag += ' OBJ!'
        lo, hi = CFG.get(n, {}).get('budget', (0, 20000))
        if not (lo <= r['tris'] <= hi): flag += f' TRIS({lo}-{hi})!'
        if r['tris'] > 20000: flag += ' >20k!'
        if any(abs(c) > 0.01 for c in r['center']): flag += ' CENTER!'
        want = 1024 if n in TEX1024 else 512
        want = CFG.get(n, {}).get('tex', want)
        if r['mats'] != 1 or not r['color']: flag += ' MAT!'
        if not r['isz'] or r['isz'][0] != [want, want]: flag += f' TEX{r["isz"]}!'
        if r['uvsets'] != 1 or r['vcols']: flag += ' UV/VCOL!'
        old = base[n]['size']
        if any(abs(a - b) > max(0.03 * b, 0.03) for a, b in zip(r['size'], old)):
            flag += f' SIZE-CHANGED(old {old})'
        sdev = max(abs(a - b) / b for a, b in zip(r['size'], sz))
        note = f' (spec dev {sdev:.0%})' if sdev > 0.12 else ''
        print(f"{n:18s} tris={r['tris']:5d} tex={r['isz']} nrm={int(r['normal'])} size={r['size']}{note}{flag}")
        ok = ok and not flag
    # contract numbers
    ex = json.load(open(W + '/src/extra_notes.json'))
    for n in ('Lurker_Head', 'Stall_Market', 'Stall_RodShop', 'Leaderboard_Board'):
        for k in ('eyeOffsets', 'signPanel'):
            if k in base[n]:
                same = ex.get(n, {}).get(k) == base[n][k]
                print(f'contract {n}.{k}: {"unchanged" if same else "CHANGED"} {ex.get(n, {}).get(k)}'
                      + ('' if same else f' (was {base[n][k]})'))
    r = read_glb(f'{W}/glb/Dock_Deck.glb')
    print('Dock_Deck tile x/z =', r['size'][0], r['size'][2], ' top y =', round(r['max'][1], 3))
    r = read_glb(f'{W}/glb/Aquarium_Pedestal.glb')
    print('Aquarium_Pedestal top y =', round(r['max'][1], 3))
    r = read_glb(f'{W}/glb/Plot_Floor.glb')
    print('Plot_Floor size', r['size'], 'max y', round(r['max'][1], 3))
    for t in ('Tree_Pine', 'Tree_Round'):
        r = read_glb(f'{W}/glb/{t}.glb')
        print(t, 'base y =', round(r['min'][1], 2))
    print('ALL OK' if ok else 'ISSUES FOUND')
    return ok


def manifest():
    out = []
    for n, (cat, sz, note) in SPEC.items():
        r = read_glb(f'{W}/glb/{n}.glb')
        notes = ' '.join(x for x in [note, EXTRA.get(n, {}).get('notes', '')] if x)
        e = {'name': n, 'category': cat, 'tris': r['tris'], 'size': r['size'], 'notes': notes,
             'texture': r['isz'][0] if r['isz'] else None, 'normalMap': bool(r['normal'])}
        e.update({k: v for k, v in EXTRA.get(n, {}).items() if k != 'notes'})
        out.append(e)
    json.dump(out, open(W + '/manifest.json', 'w'), indent=1)
    print('wrote manifest', len(out))


def sheet(names=None, out=None, cols=7, th=256):
    from PIL import Image, ImageDraw, ImageFont
    full = names is None
    names = names or list(SPEC)
    if full and os.path.exists(f'{W}/preview/_Lurker_assembled.png'):
        names = names + ['_Lurker_assembled', '_Lurker_assembled_front']
    rows = (len(names) + cols - 1) // cols
    lab = 26
    S = Image.new('RGB', (cols * th, rows * (th + lab)), (40, 42, 48))
    dr = ImageDraw.Draw(S)
    try:
        font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
    except Exception:
        font = ImageFont.load_default()
    for i, n in enumerate(names):
        p = f'{W}/preview/{n}.png'
        x, y = (i % cols) * th, (i // cols) * (th + lab)
        if os.path.exists(p):
            S.paste(Image.open(p).convert('RGB').resize((th, th), Image.LANCZOS), (x, y))
        dp = f'{W}/preview/detail/{n}.png'
        if os.path.exists(dp):
            ds = int(th * 0.5)
            S.paste((235, 235, 235), (x + th - ds - 4, y + th - ds - 4, x + th - 2, y + th - 2))
            S.paste(Image.open(dp).convert('RGB').resize((ds, ds), Image.LANCZOS), (x + th - ds - 3, y + th - ds - 3))
        tris = ''
        g = f'{W}/glb/{n}.glb'
        if os.path.exists(g):
            tris = f"  {read_glb(g)['tris']}t"
        label = n if not n.startswith('_') else '(review) ' + n[1:].replace('_', ' ')
        dr.text((x + 6, y + th + 4), label + tris, fill=(235, 235, 235), font=font)
    out = out or f'{W}/preview/_sheet.png'
    S.save(out)
    print('sheet', out)


if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'check': check()
    elif cmd == 'manifest': manifest()
    elif cmd == 'sheet':
        if len(sys.argv) > 2:
            sheet(sys.argv[2:], out='/tmp/wsheet.png', cols=min(4, len(sys.argv) - 2), th=384)
        else:
            sheet()
