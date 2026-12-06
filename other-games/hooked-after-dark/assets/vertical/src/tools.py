"""python3 tools.py check|manifest|sheet  (plain python3, no Blender)
check    : read every GLB back: name, 1 mesh/1 primitive/1 material, tris within the HD budget class, embedded PNG
           base colour (+ normal) texture of the right size, no vertex colours, bbox size/centre vs spec
manifest : write ../manifest.json
sheet    : contact sheet preview/_sheet.png
"""
import json, struct, sys, os, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

W = '/work/HookedAfterDark/assets/vertical'

# name -> (category, spec size [x,y,z] roblox, notes)
SPEC = {
    'DropRing': ('drop', [92, 2, 92], 'Annulus dock, planks radial. Origin = ring centre = bbox centre. Deck top at Y=+1 (measured: see deckTopY). Open hole, inner radius 34 (measured: holeInnerRadius). Rope railing on the outer edge only, 10-stud gap at -Z for the pier. Bbox is taller than 2 because the railing rises above the deck; the pilings below are mirrored to the railing height so the bbox stays centred on the ring centre even if Studio recentres the mesh. HD: plank tops are flat at exactly Y=+1 with 2-segment bevelled edges (0.07); square nail heads sit 0.01 above the deck; 1024 baked texture with per-plank tone variation + AO, plus a normal map.'),
    'Sinkhole_Rim': ('drop', [76, 6, 76], 'Ring of mossy rocks + 4 rune stones (glow_cyan glyphs face the hole). Origin = ring centre = bbox centre.'),
    'Kelp': ('decor', [3, 24, 3], 'Layer: Kelp Forest. Origin = bbox centre (base at Y=-12).'),
    'Coral_A': ('decor', [6, 5, 6], 'Layer: Twilight. Branching coral on a small seabed rock.'),
    'Coral_B': ('decor', [6, 4, 6], 'Layer: Twilight. Brain coral + sea fans + tube sponges.'),
    'GlowMushroom': ('decor', [4, 5, 4], 'Layer: Midnight. Caps are glow_cyan (Neon-able).'),
    'Crystal_Abyss': ('decor', [6, 9, 6], 'Layer: Abyss.'),
    'Crystal_Rainbow': ('decor', [7, 11, 7], 'Layer: Brainrot Core. Every crystal a different rainbow colour.'),
    'Bones': ('decor', [8, 3, 4], 'Layer: Abyss. Fish skeleton on a sand patch; long axis X, skull at -X.'),
    'Anchor': ('decor', [4, 7, 2], 'Layer: Midnight. Rusty anchor standing upright, arms/stock span X. Depth kept at the v5 size (1.14, the anchor is flat).'),
    'Hazard_Jellyfish': ('hazard', [3, 4.5, 3], 'Face toward -Z. Smooth (subdivided) bell, pink gradient to pale tentacle tips; dome spots painted bright cyan/ice (Neon-able).'),
    'Hazard_SpikeRock': ('hazard', [4, 4, 4], 'Dark purple-charcoal core with glowing red crack lines; spikes graded dark -> hot red with glowing tips.'),
    'Lurker_Tentacle': ('hazard', [5, 30, 5], 'Origin at the BASE centre (bottom of bbox), points up +Y; the bbox centre is at Y=+15 from the origin. Suckers face front (-Z); the tip curls sideways into a hook (toward -X after the pack yaw) so the question-mark silhouette reads from the front. Same palette as Lurker_Head (dark_teal, teal crest fins, charcoal warts, glow_cyan spots).'),
    'Cliff_Ledge': ('waterfall', [18, 5, 14], 'Flat walkable top at Y=+2.5 from the origin (origin = bbox centre). Pool opening 8x6 (rounded corners r=1, walls vertical), floor at Y=+1.5; see poolCenter. Back (+Z) face is flat. Bbox is taller than 5 because the reeds rise ~2.4 above the top; the rock underside tapers down by the same amount so the bbox centre stays at the origin.'),
    'Cliff_Chunk_A': ('waterfall', [20, 16, 18], ''),
    'Cliff_Chunk_B': ('waterfall', [14, 22, 14], ''),
    'Waterfall_Lip': ('waterfall', [16, 6, 10], ''),
    'Summit_Shrine': ('waterfall', [10, 12, 10], 'Pillar rune bands and the altar bowl are glow_cyan. Rainbow crystal on top.'),
    'Raid_Chest': ('raid', [5, 4.5, 3.5], 'Lock (Lurker tooth on a dark-teal plate) faces front (-Z).'),
}
# HD budget classes (asset_spec_hd.md): hero = Lurker parts / DropRing (12k-18k, 1024 tex),
# medium props (4k-10k), scatter = nature props instanced dozens of times (<= 3k).  Cliff_Ledge gets 1024 tex.
BUDGET = {'hero': (12000, 18000), 'medium': (4000, 10000), 'scatter': (0, 3000)}
CLASS = {'DropRing': 'hero', 'Lurker_Tentacle': 'hero',
         'Kelp': 'scatter', 'Coral_A': 'scatter', 'Coral_B': 'scatter', 'GlowMushroom': 'scatter',
         'Crystal_Abyss': 'scatter', 'Crystal_Rainbow': 'scatter', 'Cliff_Chunk_A': 'scatter', 'Cliff_Chunk_B': 'scatter'}
TEX1024 = {'DropRing', 'Lurker_Tentacle', 'Cliff_Ledge'}
NOCENTER = {'Lurker_Tentacle'}


def budget(n):
    return CLASS.get(n, 'medium')


def texsize(n):
    return 1024 if n in TEX1024 else 512


EXTRA = {}
if os.path.exists(W + '/src/extra_notes.json'):
    EXTRA = json.load(open(W + '/src/extra_notes.json'))


from glbtools import read_glb


def check():
    ok = True
    for n, (cat, sz, _) in SPEC.items():
        p = f'{W}/glb/{n}.glb'
        if not os.path.exists(p):
            print(f'MISSING {n}'); ok = False; continue
        r = read_glb(p)
        flag = ''
        if r['objects'] != 1 or r['names'] != [n] or r['meshes'] != 1 or r['prims'] != 1: flag += ' OBJ!'
        lo, hi = BUDGET[budget(n)]
        if not (lo <= r['tris'] <= hi): flag += f' TRIS({budget(n)} {lo}-{hi})!'
        if r['tris'] > 20000: flag += ' >20k!'
        if any(abs(c) > 0.01 for c in r['center']) and n not in NOCENTER: flag += ' CENTER!'
        if r['mats'] != 1: flag += ' MAT!'
        ts = texsize(n)
        if r['base_tex'] != [ts, ts]: flag += f' TEX{r["base_tex"]}!'
        if not all(i['embedded'] for i in r['imgs']): flag += ' NOT-EMBEDDED!'
        if r['vertex_colors']: flag += ' VCOL!'
        if r['warn']: flag += ' ' + ','.join(r['warn'])
        dev = max(abs(a - b) / b for a, b in zip(r['size'], sz))
        if dev > 0.12: flag += f' SIZE({dev:.0%})'
        ok = ok and not flag.strip('SIZE() 0123456789%')
        print(f"{n:20s} tris={r['tris']:5d} [{budget(n)}] tex={r['base_tex']} nrm={r['normal_tex']} imgs={len(r['imgs'])} "
              f"size={r['size']} spec={sz} ctr={r['center']}{flag}")
    print('ALL OK' if ok else 'PROBLEMS FOUND')
    return ok


def manifest():
    out = []
    MEASURED = json.load(open(W + '/src/verify_report.json')) if os.path.exists(W + '/src/verify_report.json') else {}
    for n, (cat, sz, note) in SPEC.items():
        r = read_glb(f'{W}/glb/{n}.glb')
        notes = ' '.join(x for x in [note, EXTRA.get(n, {}).get('notes', '')] if x)
        e = {'name': n, 'category': cat, 'tris': r['tris'], 'size': r['size'], 'notes': notes,
             'texture': r['base_tex'], 'normalMap': r['normal_tex'] is not None, 'budgetClass': budget(n)}
        e.update({k: v for k, v in EXTRA.get(n, {}).items() if k != 'notes'})
        if n in MEASURED:
            e['measuredFromGLB'] = MEASURED[n]
        out.append(e)
    json.dump(out, open(W + '/manifest.json', 'w'), indent=1)
    print('wrote manifest', len(out))


def sheet(names=None, out=None, cols=6, th=300):
    from PIL import Image, ImageDraw, ImageFont
    full = names is None
    names = names or list(SPEC)
    if full:
        names = names + sorted(f[:-4] for f in os.listdir(W + '/preview') if f.startswith('_review'))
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
            im = Image.open(p).convert('RGB')
            k = min(th / im.width, th / im.height)
            im = im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS)
            S.paste(im, (x + (th - im.width) // 2, y + (th - im.height) // 2))
        tris = ''
        g = f'{W}/glb/{n}.glb'
        if os.path.exists(g):
            tris = f"  {read_glb(g)['tris']}t"
        label = n if not n.startswith('_') else '(review) ' + n[8:].replace('_', ' ')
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
