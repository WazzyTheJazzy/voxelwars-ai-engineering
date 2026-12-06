"""Regenerate all HD brainrot fish:
    blender -b -P build_fish.py -- [--only Name1,Name2] [--norender] [--samples 40] [--closeup]

Per fish: build parts (tuning the resolution multiplier into the 12k-18k tri budget), merge into one
mesh, Smart-UV unwrap, bake AO in Cycles, paint the 1024 base colour + height->normal map per texel
(texlib), multiply AO in, assign one Principled material, export GLB, re-read the GLB and verify,
render a 512 preview. Writes glb/<Name>.glb, preview/<Name>.png, preview/_sheet.png, manifest.json.
Textures are also written to src/../tex/ for inspection (not used by the game).
"""
import sys, os, json, importlib, subprocess, time, math
SRC = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SRC)
try:
    import numpy  # glTF exporter + texture painting need numpy
except ImportError:
    # one-time: python3.12 -m pip install --target /tmp/blender_py312 numpy
    sys.path.append(os.environ.get('BLENDER_NUMPY_DIR', '/tmp/blender_py312'))
    import numpy
import bpy
import fishlib as L
import bakelib as BK
import fish_common, fish_rare, fish_top

FISH = fish_common.FISH + fish_rare.FISH + fish_top.FISH
FISH_DIR = os.path.dirname(SRC)
GLB = os.path.join(FISH_DIR, 'glb')
PREV = os.path.join(FISH_DIR, 'preview')
TEX = os.environ.get('FISH_TEX_DIR', '/tmp/fish_hd_tex')
MANIFEST = os.path.join(FISH_DIR, 'manifest.json')
TEX_SIZE = 1024
TRI_LO, TRI_HI, TRI_TARGET = 13000, 17800, 16200

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
only = set(argv[argv.index('--only') + 1].split(',')) if '--only' in argv else None
norender = '--norender' in argv
samples = int(argv[argv.index('--samples') + 1]) if '--samples' in argv else 40
for d in (GLB, PREV, TEX):
    os.makedirs(d, exist_ok=True)

manifest = {}
if os.path.exists(MANIFEST):
    for e in json.load(open(MANIFEST)):
        manifest[e['name']] = e


def build(fn, name, qv):
    L.reset_scene()
    L.Q[0] = qv
    B = L.Builder(name)
    fn(B)
    return B


problems = []
for name, tier, fn, notes in FISH:
    if only and name not in only:
        continue
    t0 = time.time()
    qv = 1.0
    for it in range(6):
        B = build(fn, name, qv)
        tris = B.tris()
        if TRI_LO <= tris <= TRI_HI:
            break
        qv *= math.sqrt(TRI_TARGET / tris) * (0.97 if tris > TRI_HI else 1.0)
    print('BUILD %s q=%.3f tris=%d parts=%d (%.1fs)' % (name, qv, tris, len(B.parts), time.time() - t0))
    if '--parts' in argv:
        pt = sorted(((sum(len(f) - 2 for f in p['faces']), i, p['label']) for i, p in enumerate(B.parts)), reverse=True)
        print('PARTS', name, pt[:14])
    bad = B.inside_out()
    if bad:
        print('INSIDE-OUT', name, bad[:8])
    flo = B.floating()
    if flo:
        print('FLOATING', name, flo)
    ob = B.finalize(length=4.0)
    BK.unwrap(ob, B.parts)
    ao = BK.bake_ao(ob, TEX_SIZE, samples=40, distance=0.45 / B.norm[0] * B.norm[0])
    img, nmap, cov = BK.paint_texture(ob, B.parts, TEX_SIZE, ao=ao, ao_strength=0.45)
    alb = BK.save_png(img, os.path.join(TEX, name + '_albedo.png'), 'sRGB')
    nrm = BK.save_png(nmap, os.path.join(TEX, name + '_normal.png'), 'Non-Color')
    BK.save_png(ao[..., None].repeat(3, 2), os.path.join(TEX, name + '_ao.png'), 'Non-Color')
    BK.make_material(ob, name + '_Mat', alb, nrm)
    BK.strip_bake_attrs(ob)
    path = os.path.join(GLB, name + '.glb')
    BK.export_glb(ob, path)
    if not norender:
        BK.render_preview(ob, os.path.join(PREV, name + '.png'), samples=samples)
        if '--closeup' in argv:
            # close-up on the head/eye from the front-left
            ex = [e for e in B.eye_y] or [-1.2]
            BK.render_preview(ob, os.path.join(TEX, name + '_close.png'), samples=samples,
                              cam_dir=(1.0, -1.1, 0.35), zoom=2.4, target=(0.2, min(ex), 0.1))
    info = BK.read_glb(path)
    gx, gy, gz = info['size']  # glTF: x, y(up), z (front axis)
    eye_front = bool(B.eye_y) and max(B.eye_y) < 0.0
    imgs_ok = len(info['images']) >= 1 and all(w == TEX_SIZE and h == TEX_SIZE for _, w, h, _ in info['images'])
    ok = (info['meshes'] == 1 and info['nodes'] == [name] and abs(gz - 4.0) < 0.01
          and all(abs(c) < 1e-3 for c in info['center']) and 12000 <= info['tris'] <= 18000
          and info['materials'] == 1 and imgs_ok and info['has_basecolor_tex'] and eye_front
          and 'COLOR_0' not in info['attributes'] and not flo)
    if not ok:
        problems.append((name, info, flo))
    manifest[name] = {
        'name': name,
        'category': 'fish',
        'tier': tier,
        'tris': info['tris'],
        'size': [round(gx, 3), round(gy, 3), round(gz, 3)],  # Roblox X, Y(up), Z
        'texture': [TEX_SIZE, TEX_SIZE],
        'normalMap': bool(info['has_normal_tex']),
        'notes': notes,
    }
    print('FISH %-30s tris=%5d size(gltf xyz)=%.2f %.2f %.2f center=%s images=%s eyes_y=%s ok=%s  %.1fs' % (
        name, info['tris'], gx, gy, gz, [round(c, 4) for c in info['center']], info['images'],
        [round(e, 2) for e in B.eye_y], ok, time.time() - t0))

order = [f[0] for f in FISH]
json.dump([manifest[n] for n in order if n in manifest], open(MANIFEST, 'w'), indent=1)
if not norender:
    subprocess.run(['python3', os.path.join(SRC, 'sheet.py')], check=False)
print('PROBLEMS', problems)
