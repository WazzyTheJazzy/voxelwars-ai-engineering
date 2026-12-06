"""python3 tools.py check|manifest|sheet  (plain python3, no Blender)
check    : read every GLB back: name, 1 mesh/1 primitive/1 material, tris within the HD budget class, embedded PNG
           base colour (+ normal) texture of the right size, no vertex colours, bbox size/centre vs spec
manifest : write ../manifest.json
sheet    : contact sheet preview/_sheet.png
"""
import json, struct, sys, os, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

W = '/work/HookedAfterDark/assets/story'

# name -> (category, spec size [x,y,z] roblox, notes)
SPEC = {
    'Debris_Toast': ('debris', [2.0, 0.48, 2.0], 'Buttered toast (Fish_ToastiniTroutini): crust lip, butter pat + melt puddle. Lies flat as it floats; ~2 studs largest.'),
    'Debris_Sneaker': ('debris', [1.06, 1.09, 2.0], 'Chunky blue sneaker (Fish_SneakerinoSalmone): white sole with orange stripe, white laces, yellow bolt, navy collar. Toe toward -Z.'),
    'Debris_Cup': ('debris', [1.24, 2.0, 1.26], 'Takeaway coffee cup (Fish_CappuccinoCatfisho): white cup, red sleeve, lid with sip slot and a coffee drip. Upright.'),
    'Debris_PizzaBox': ('debris', [1.53, 0.7, 2.0], 'Closed, sagging (soggy) kraft pizza box with a pepperoni slice (Fish_PizzarelliPikeroni) drooping out of the front (-Z) gap.'),
    'Debris_Donut': ('debris', [2.0, 0.69, 2.0], 'Pink-iced ring donut with sprinkles standing off the icing (Fish_DonuttoDorado).'),
    'Debris_RubberDuck': ('debris', [1.26, 1.43, 2.0], 'Classic yellow rubber duck (bonus), beak toward -Z.'),
    'Debris_Sock': ('debris', [1.6, 0.4, 2.0], 'Crumpled striped tube sock (Fish_SockeyeSockaroni): white, red/navy cuff stripes, red heel + toe. Lies flat.'),
    'Debris_Trumpet': ('debris', [0.77, 0.89, 2.0], 'Brass trumpet (Fish_TrumpettoSharkatino): bell toward -Z, three valves with pearl buttons.'),
    'Brainrot_Meteor': ('story', [30, 26, 30], 'Dark cratered space-rock core split by glowing rainbow fissures, rainbow crystals erupting from the fissures. Climax of the deepest dive.'),
    'Lake_Sign': ('story', [7, 9, 1], 'Rustic welcome sign on two log posts, carved board, painted fish carving on top. Flat blank light text panel on the front (-Z).'),
}
# HD budget classes (asset_spec_hd.md): hero = Lurker parts / DropRing (12k-18k, 1024 tex),
# medium props (4k-10k), scatter = nature props instanced dozens of times (<= 3k).  Cliff_Ledge gets 1024 tex.
BUDGET = {'hero': (12000, 18000), 'medium': (4000, 10000), 'scatter': (0, 3000)}
CLASS = {'Brainrot_Meteor': 'hero'}
TEX1024 = {'Brainrot_Meteor'}
NOCENTER = set()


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
