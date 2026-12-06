"""Render previews from the exported GLBs (also validates the GLB round-trip).
blender -b -P render.py -- Name1 Name2 ...   (no names = every glb in glb/)"""
import sys as _s
# Blender 4.0 here runs on system Python 3.12 without numpy (needed by the glTF add-on):
#   python3.12 -m pip install --target /tmp/blender_py312 numpy
if '/tmp/blender_py312' not in _s.path: _s.path.append('/tmp/blender_py312')
import bpy, sys, os, math
from mathutils import Vector, Matrix

W = os.environ.get('GROUP', '/work/HookedAfterDark/assets/vertical')
argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
names = argv or sorted(f[:-4] for f in os.listdir(W + '/glb') if f.endswith('.glb'))


DETAIL = os.environ.get('DETAIL') == '1'
CAMROLL = {'Rod_': -28}
CAMDIR = {'Rod_': (1.0, -0.3, 0.55)}


def setup():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = 40
    sc.cycles.use_denoising = False
    try:
        sc.cycles.denoiser = 'OPENIMAGEDENOISE'
    except Exception:
        pass
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.render.film_transparent = False
    sc.view_settings.view_transform = 'Standard'
    sc.view_settings.look = 'None'
    w = bpy.data.worlds.new('w'); sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs[0].default_value = (0.42, 0.45, 0.5, 1)
    if os.environ.get('BG'):
        bg.inputs[0].default_value = tuple(float(a) for a in os.environ['BG'].split(',')) + (1,)
    bg.inputs[1].default_value = 0.9
    return sc


def add_light(sc, name, typ, energy, rot, size=None, loc=(0, 0, 0)):
    l = bpy.data.lights.new(name, typ)
    l.energy = energy
    if size is not None:
        if typ == 'SUN':
            l.angle = size
        else:
            l.size = size
    o = bpy.data.objects.new(name, l)
    o.rotation_euler = [math.radians(a) for a in rot]
    o.location = loc
    sc.collection.objects.link(o)
    return o


def glowify(mat, name):
    """Preview-only: glow parts emit (mask baked by hd.py into tex/<name>_glowmask.png, not exported).
    In the game these become Neon parts / lights."""
    gm = f'{W}/tex/{name}_glowmask.png'
    if not os.path.exists(gm):
        return
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    tex = next((n for n in nt.nodes if n.type == 'TEX_IMAGE' and n.image and n.image.colorspace_settings.name != 'Non-Color'), None)
    if tex is None:
        return
    g = nt.nodes.new('ShaderNodeTexImage')
    g.image = bpy.data.images.load(gm)
    g.image.colorspace_settings.name = 'Non-Color'
    uv = tex.inputs['Vector'].links[0].from_socket if tex.inputs['Vector'].links else None
    if uv:
        nt.links.new(uv, g.inputs['Vector'])
    nt.links.new(tex.outputs['Color'], bsdf.inputs['Emission Color'])
    k = nt.nodes.new('ShaderNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = GLOW_K
    nt.links.new(g.outputs['Color'], k.inputs[0])
    nt.links.new(k.outputs[0], bsdf.inputs['Emission Strength'])


GLOW_K = float(os.environ.get('GLOW_K', '0.7'))


for n in names:
    sc = setup()
    bpy.ops.import_scene.gltf(filepath=f'{W}/glb/{n}.glb')
    objs = [o for o in sc.objects if o.type == 'MESH']
    for o in objs:
        for m in o.data.materials:
            if m and m.use_nodes and not m.get('_g'):
                glowify(m, n); m['_g'] = 1
    pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    ctr = (mn + mx) / 2
    # 3/4 view from front-right, slightly above (front = -Y)
    d = Vector((0.75, -1.25, 0.75))
    for k, v in CAMDIR.items():
        if n.startswith(k):
            d = Vector(v)
    if os.environ.get('VIEW'):
        d = Vector([float(a) for a in os.environ['VIEW'].split(',')])
    d = d.normalized()
    fwd = -d
    right = fwd.cross(Vector((0, 0, 1))).normalized()
    up = right.cross(fwd)
    roll = 0.0
    for k, v in CAMROLL.items():
        if n.startswith(k):
            roll = math.radians(v)
    right, up = right * math.cos(roll) + up * math.sin(roll), up * math.cos(roll) - right * math.sin(roll)
    if DETAIL and n.startswith('Rod_'):
        # close-up of the back (handle/reel) end: frame only points with y > ymax - 2.6
        ymax = max(p.y for p in pts)
        bb = [p for p in pts]
        mn2 = Vector((mn.x, ymax - 2.6, mn.z)); mx2 = mx.copy()
        pts = [Vector((x, y, z)) for x in (mn2.x, mx2.x) for y in (mn2.y, mx2.y) for z in (mn2.z, mx2.z)]
        ctr = (mn2 + mx2) / 2
    cam = bpy.data.cameras.new('cam'); cam.lens = 50; cam.sensor_width = 36
    co = bpy.data.objects.new('cam', cam); sc.collection.objects.link(co); sc.camera = co
    t = math.tan(cam.angle / 2) * 0.86
    dist = 0
    for p in pts:
        r = p - ctr
        f = r.dot(fwd)
        dist = max(dist, abs(r.dot(right)) / t - f, abs(r.dot(up)) / t - f)
    co.location = ctr + d * dist
    co.rotation_euler = Matrix((right, up, -fwd)).transposed().to_euler()
    cam.clip_end = dist * 10
    size = (mx - mn).length
    add_light(sc, 'key', 'SUN', 2.6, (50, 0, 35), 0.15)
    add_light(sc, 'rim', 'SUN', 1.6, (-60, 0, -150), 0.3)
    add_light(sc, 'fill', 'SUN', 0.6, (70, 0, -60), 0.5)
    if os.environ.get('ZOOM'):
        co.location = ctr + Vector([float(a) for a in os.environ.get('AIM', '0,0,0').split(',')]) + d * dist / float(os.environ['ZOOM'])
    if os.environ.get('OUTDIR'):
        os.makedirs(os.environ['OUTDIR'], exist_ok=True)
        sc.render.filepath = f"{os.environ['OUTDIR']}/{n}{os.environ.get('TAG', '')}.png"
    elif True:
        sc.render.filepath = f'{W}/preview/{n}.png'
    else:
        sc.render.filepath = f'{W}/preview/{n}.png' if not DETAIL else f'/tmp/wdetail/{n}{os.environ.get("TAG", "")}.png'
    bpy.ops.render.render(write_still=True)
    print('[render]', n)
