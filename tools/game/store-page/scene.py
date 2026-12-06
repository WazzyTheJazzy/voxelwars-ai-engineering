"""Store-page key art, step 2: stage a Bed Wars clash from the game's own block textures, character atlases and item
sprites, and render transparent layers.  blender -b --python tools/store-page/scene.py -- <shot,...>
Units: 1 = one block. A character is 2 blocks tall (32 skin px), faces -Y, right arm at -X."""
import json, math, os, sys
import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORK = os.path.join(ROOT, 'art', 'store-page', 'work')
TEX = os.path.join(ROOT, 'art', 'textures', '512')
PX = 1 / 16
SHOTS = (sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else 'hero,icon').split(',')

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
COL = scene.collection

FACE = {  # name: (normal, right, up) seen from outside
    'Front': ((0, -1, 0), (1, 0, 0), (0, 0, 1)), 'Back': ((0, 1, 0), (-1, 0, 0), (0, 0, 1)),
    'Left': ((1, 0, 0), (0, 1, 0), (0, 0, 1)), 'Right': ((-1, 0, 0), (0, -1, 0), (0, 0, 1)),
    'Top': ((0, 0, 1), (-1, 0, 0), (0, -1, 0)), 'Bottom': ((0, 0, -1), (1, 0, 0), (0, -1, 0)),
}
PARTS = ['Torso', 'Head', 'RightArm', 'LeftArm', 'RightLeg', 'LeftLeg']
FACES = ['Left', 'Right', 'Back', 'Front', 'Top', 'Bottom']
_mats = {}


def tex_mat(path, emit=0.0, tint=None):
    key = (path, emit, tint)
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new(os.path.basename(path))
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    t = nt.nodes.new('ShaderNodeTexImage')
    t.image = bpy.data.images.load(path, check_existing=True)
    t.interpolation = 'Closest'
    out = t.outputs['Color']
    if tint:
        mx = nt.nodes.new('ShaderNodeMix')
        mx.data_type, mx.blend_type = 'RGBA', 'MULTIPLY'
        mx.inputs[0].default_value = 1.0
        nt.links.new(out, mx.inputs[6])
        mx.inputs[7].default_value = tuple((v / 255) ** 2.2 for v in tint) + (1,)
        out = mx.outputs[2]
    nt.links.new(out, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 1.0
    b.inputs['Specular IOR Level'].default_value = 0.0
    if emit:
        nt.links.new(t.outputs['Color'], b.inputs['Emission Color'])
        b.inputs['Emission Strength'].default_value = emit
    _mats[key] = m
    return m


def flat_mat(rgb, emit=0.0, rough=1.0, metal=0.0):
    key = (tuple(rgb), emit, rough, metal)
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new('flat')
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    c = tuple((v / 255) ** 2.2 for v in rgb) + (1,)
    b.inputs['Base Color'].default_value = c
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    b.inputs['Specular IOR Level'].default_value = 0.0 if rough == 1.0 else 0.5
    if emit:
        b.inputs['Emission Color'].default_value = c
        b.inputs['Emission Strength'].default_value = emit
    _mats[key] = m
    return m


def box(name, size, center, mats, uv, parent=None):
    """mats: face -> material. uv: face -> (u0, v0, u1, v1)."""
    verts, faces, uvs, mi, slots = [], [], [], [], []
    h = Vector(size) / 2
    for f, (n, r, u) in FACE.items():
        n, r, u = Vector(n), Vector(r), Vector(u)
        hn, hr, hu = abs(n.dot(h)), abs(r.dot(h)), abs(u.dot(h))
        c = Vector(center) + n * hn
        i = len(verts)
        verts += [c - r * hr - u * hu, c + r * hr - u * hu, c + r * hr + u * hu, c - r * hr + u * hu]
        faces.append((i, i + 1, i + 2, i + 3))
        a = uv[f] if isinstance(uv, dict) else uv
        if a == 'tile':
            a = (0, 0, 2 * hr, 2 * hu)
        uvs += [(a[0], a[1]), (a[2], a[1]), (a[2], a[3]), (a[0], a[3])]
        m = mats[f] if isinstance(mats, dict) else mats
        if m not in slots:
            slots.append(m)
        mi.append(slots.index(m))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    for m in slots:
        me.materials.append(m)
    l = me.uv_layers.new()
    for k, p in enumerate(uvs):
        l.data[k].uv = p
    for k, p in enumerate(me.polygons):
        p.material_index = mi[k]
    ob = bpy.data.objects.new(name, me)
    COL.objects.link(ob)
    if parent:
        ob.parent = parent
    return ob


def empty(name, loc, parent=None):
    e = bpy.data.objects.new(name, None)
    e.location = loc
    COL.objects.link(e)
    if parent:
        e.parent = parent
    return e


def block(name, lo, hi, top, side=None, bottom=None, emit=0.0, tint=None):
    side, bottom = side or top, bottom or side or top
    mats = {f: tex_mat(os.path.join(TEX, side + '.png'), emit, tint) for f in FACE}
    mats['Top'] = tex_mat(os.path.join(TEX, top + '.png'), emit, tint)
    mats['Bottom'] = tex_mat(os.path.join(TEX, bottom + '.png'), emit, tint)
    lo, hi = Vector(lo), Vector(hi)
    return box(name, hi - lo, (lo + hi) / 2, mats, 'tile')


# ── characters ────────────────────────────────────────────────────────────────────────────────
SIZE = {'Torso': (8, 4, 12), 'Head': (8, 8, 8), 'RightArm': (4, 4, 12), 'LeftArm': (4, 4, 12), 'RightLeg': (4, 4, 12),
        'LeftLeg': (4, 4, 12)}
PIVOT = {'Torso': (0, 0, 12), 'Head': (0, 0, 24), 'RightArm': (-6, 0, 22), 'LeftArm': (6, 0, 22), 'RightLeg': (-2, 0, 12),
         'LeftLeg': (2, 0, 12)}
OFFSET = {'Torso': (0, 0, 6), 'Head': (0, 0, 4), 'RightArm': (0, 0, -4), 'LeftArm': (0, 0, -4), 'RightLeg': (0, 0, -6),
          'LeftLeg': (0, 0, -6)}


def character(name, look, loc, yaw, pose, lean=(0, 0, 0)):
    mat = tex_mat(os.path.join(WORK, f'look_{look}.png'))
    root = empty(name, loc)
    root.rotation_euler = (math.radians(lean[0]), math.radians(lean[1]), math.radians(yaw))
    piv = {}
    torso = empty(name + '_TorsoP', Vector(PIVOT['Torso']) * PX, root)
    piv['Torso'] = torso
    for p in PARTS[1:]:
        par = root if 'Leg' in p else torso
        at = Vector(PIVOT[p]) - (Vector(PIVOT['Torso']) if par is torso else Vector((0, 0, 0)))
        piv[p] = empty(f'{name}_{p}P', at * PX, par)
    for p in PARTS:
        uv = {}
        for f in FACES:
            i = PARTS.index(p) * 6 + FACES.index(f)
            cx, cy = i % 8, i // 8
            e = 0.002
            uv[f] = (cx / 8 + e, 1 - (cy + 1) / 8 + e, (cx + 1) / 8 - e, 1 - cy / 8 - e)
        box(f'{name}_{p}', Vector(SIZE[p]) * PX, Vector(OFFSET[p]) * PX, mat, uv, piv[p])
    for p, rot in pose.items():
        piv[p].rotation_euler = tuple(math.radians(a) for a in rot)
    return root, piv


def sprite_item(name, item, parent, loc, rot, scale=1.5, grip=(3, 3), twist=0):
    """A 16x16 item sprite as one-pixel cubes, lying in the YZ plane: sprite right = -Y (forward), sprite up = +Z."""
    px = json.load(open(os.path.join(WORK, item + '.json')))
    holder = empty(name, loc, parent)
    holder.rotation_euler = tuple(math.radians(a) for a in rot)
    holder.scale = (scale,) * 3
    verts, faces, cols, slots, mi = [], [], [], [], []
    for (x, y, r, g, b) in px:
        c = Vector((0, -(x - grip[0]) * PX, (y - grip[1]) * PX))
        m = flat_mat((r, g, b), rough=0.45, metal=0.0)
        if m not in slots:
            slots.append(m)
        h = Vector((PX * 0.6, PX / 2, PX / 2))
        i = len(verts)
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    verts.append(c + Vector((sx * h.x, sy * h.y, sz * h.z)))
        for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
            faces.append(tuple(i + k for k in q))
            mi.append(slots.index(m))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    for m in slots:
        me.materials.append(m)
    for k, p in enumerate(me.polygons):
        p.material_index = mi[k]
    ob = bpy.data.objects.new(name + '_Mesh', me)
    COL.objects.link(ob)
    ob.parent = holder
    ob.rotation_mode = 'AXIS_ANGLE'
    ob.rotation_axis_angle = (math.radians(twist), 0, -0.7071, 0.7071)
    return holder


def crown(parent):
    gold, gem = flat_mat((255, 205, 40), rough=0.35, metal=0.6, emit=0.15), flat_mat((190, 70, 255), emit=1.5)
    for x in range(-4, 5):
        for y in range(-4, 5):
            if max(abs(x), abs(y)) != 4:
                continue
            tall = 3 if (abs(x) == 4 and abs(y) == 4) or 0 in (x, y) else (2 if (x + y) % 2 == 0 else 1)
            for z in range(tall):
                m = gem if (z == 1 and y == -4 and x == 0) else gold
                box('Crown', (PX * 1.12,) * 3, (x * PX * 1.06, y * PX * 1.06, (8 + z + 0.5) * PX), m, (0, 0, 1, 1), parent)


def island(name, cx, cy, top_z, layers, top='GrassTop'):
    for k, (w, d, t, tex) in enumerate(layers):
        z1 = top_z - sum(l[2] for l in layers[:k])
        block(f'{name}_{k}', (cx - w / 2, cy - d / 2, z1 - t), (cx + w / 2, cy + d / 2, z1),
              top if k == 0 else tex, tex)


def bed(name, x, y, z, wool, yaw=0):
    e = empty(name, (x, y, z))
    e.rotation_euler = (0, 0, math.radians(yaw))
    for nm, lo, hi, tex in (('Frame', (-.5, -1, 0.12), (.5, 1, 0.34), 'VW_Planks'), ('Blanket', (-.52, -1.02, 0.34), (.52, 0.45, 0.6), wool),
                            ('Pillow', (-.42, 0.5, 0.34), (.42, 0.95, 0.66), 'VW_Snow'), ('Head', (-.52, 0.96, 0.0), (.52, 1.08, 0.95), 'VW_Planks'),
                            ('LegA', (-.5, -1, 0), (-.36, -.86, .12), 'VW_Log'), ('LegB', (.36, -1, 0), (.5, -.86, .12), 'VW_Log')):
        b = block(f'{name}_{nm}', lo, hi, tex)
        b.parent = e
    return e


def tree(name, x, y, z, leaves='VW_Leaves', h=3, tint=None):
    block(name + '_Trunk', (x - .5, y - .5, z), (x + .5, y + .5, z + h), 'OakLogEnd', 'VW_Log')
    for (r, a, b) in ((2.5, h - 1, h + 1), (1.5, h + 1, h + 2), (0.5, h + 2, h + 3)):
        block(f'{name}_L{r}', (x - r, y - r, z + a), (x + r, y + r, z + b), leaves, tint=tint)


# ── the scene: red raids blue's bed ───────────────────────────────────────────────────────────
DIRT = 'VW_Dirt'
island('Blue', 5.5, 3.5, 0, [(13, 11, 1, 'VW_Grass'), (11, 9, 1, DIRT), (9, 7, 1, DIRT), (6, 5, 1, 'VW_Stone'), (3, 3, 1, 'VW_Stone')])
for i in range(9):  # red's wool bridge, last blocks still stepping up
    block(f'Bridge{i}', (-10 + i, -0.5, -1), (-9 + i, 0.5, 0), 'WoolRed')
block('BridgeTip', (-1, -0.5, -1), (0, 0.5, 0), 'WoolRed')
island('Red', -16, 9, 0, [(9, 9, 1, 'VW_Grass'), (7, 7, 1, DIRT), (5, 5, 1, 'VW_Stone'), (3, 3, 1, 'VW_Stone')])
bed('RedBed', -16, 9, 0, 'WoolRed', 90)
tree('RedTree', -18.5, 11.5, 0, 'LeavesOrange')
island('Mid', -3, 22, 2, [(7, 7, 1, 'VW_Grass'), (5, 5, 1, DIRT), (3, 3, 1, 'VW_Stone')])
block('MidGen', (-3.5, 21.5, 2), (-2.5, 22.5, 3), 'DiamondGenerator', emit=0.6)
island('Far', 19, 26, 3, [(7, 7, 1, 'VW_Grass'), (5, 5, 1, DIRT), (3, 3, 1, 'VW_Stone')])
tree('FarTree', 19, 26, 3, 'LeavesYellow')

bed('BlueBed', 5.6, 1.6, 0, 'WoolBlue', 62)
for (x, y, zt) in ((4.6, 4.0, 2), (5.6, 4.0, 3), (6.6, 4.0, 2), (7.6, 3.4, 2), (7.6, 2.4, 1)):
    block('Def', (x, y, 0), (x + 1, y + 1, zt), 'WoolBlue')  # blue's half-built bed defence
tree('BlueTree', 12.5, 10, 0, 'VW_Leaves', 3, tint=(96, 200, 70))
block('Gen', (1.6, 5.5, 0), (2.6, 6.5, 0.35), 'GoldGenerator', emit=0.5)
block('Tnt', (1.2, 2.4, 0), (2.2, 3.4, 1), 'TntTop', 'TntSide', emit=0.25)

# red raider, mid-leap off the bridge tip, sword overhead
hero, hp = character('Hero', 'hero', (0.7, -0.9, 0.85), 34, lean=(16, 0, 0), pose={
    'Head': (-10, 0, 10), 'RightArm': (-150, 0, -8), 'LeftArm': (-40, 0, 34), 'RightLeg': (-50, 0, 0), 'LeftLeg': (42, 0, 0)})
sprite_item('HeroSword', 'IronSword', hp['RightArm'], (0, -0.02, -10 * PX), (135, 0, 0), 1.35, twist=-65)
crown(hp['Head'])
# blue defender, braced, blade up to block
rival, rp = character('Rival', 'rival', (3.05, -0.5, 0), -48, lean=(-12, 0, 0), pose={
    'Head': (-16, 0, -12), 'RightArm': (-120, 0, 20), 'LeftArm': (-34, 0, -30), 'RightLeg': (26, 0, 0), 'LeftLeg': (-24, 0, 0)})
sprite_item('RivalSword', 'StoneSword', rp['RightArm'], (0, -0.02, -10 * PX), (84, 0, -50), 1.3)
# blue builder walling the bed
bld, bp = character('Builder', 'builder', (7.0, 0.9, 0), -160, pose={
    'Head': (-6, 0, 30), 'RightArm': (-78, 0, 0), 'LeftArm': (16, 0, 0), 'RightLeg': (14, 0, 0), 'LeftLeg': (-14, 0, 0)})
b = block('HeldWool', (-.16, -.16, -.16), (.16, .16, .16), 'WoolBlue')
b.parent = bp['RightArm']
b.location = (0, -0.14, -0.78)
# red ally still running the bridge
ally, ap = character('Ally', 'ally', (-1.4, 0.1, 0), 62, lean=(12, 0, 0), pose={
    'RightArm': (44, 0, 0), 'LeftArm': (-44, 0, 0), 'RightLeg': (-40, 0, 0), 'LeftLeg': (40, 0, 0)})
sprite_item('AllyPick', 'IronPickaxe', ap['RightArm'], (0, -0.02, -10 * PX), (60, 0, 0), 1.3)

# ── light, camera, render ─────────────────────────────────────────────────────────────────────
world = bpy.data.worlds.new('W')
world.use_nodes = True
bg = world.node_tree.nodes['Background']
bg.inputs[0].default_value = (0.62, 0.78, 1.0, 1)
bg.inputs[1].default_value = 0.85
scene.world = world


def light(name, kind, rot, energy, color, loc=(0, 0, 10)):
    d = bpy.data.lights.new(name, kind)
    d.energy, d.color = energy, color
    if kind == 'SUN':
        d.angle = math.radians(3)
    o = bpy.data.objects.new(name, d)
    o.location = loc
    o.rotation_euler = tuple(math.radians(a) for a in rot)
    COL.objects.link(o)
    return o


light('Sun', 'SUN', (48, 0, -38), 4.2, (1.0, 0.95, 0.84))
light('Rim', 'SUN', (-62, 0, 150), 1.6, (0.7, 0.85, 1.0))


def camera(name, loc, look, lens):
    c = bpy.data.cameras.new(name)
    c.lens, c.clip_end = lens, 500
    o = bpy.data.objects.new(name, c)
    o.location = loc
    COL.objects.link(o)
    o.rotation_euler = (Vector(look) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    return o


r = scene.render
r.engine = 'BLENDER_EEVEE'
r.film_transparent = True
r.image_settings.file_format = 'PNG'
r.image_settings.color_mode = 'RGBA'
scene.view_settings.view_transform = 'Standard'
scene.view_settings.look = 'None'
try:
    scene.eevee.taa_render_samples = 64
    scene.eevee.use_shadows = True
except Exception as e:
    print('eevee opt', e)

CAMS = {
    'hero': (camera('CamHero', (1.0, -7.6, 0.7), (2.5, 0.0, 1.55), 25), 1920, 1080),
    'icon': (camera('CamIcon', (2.3, -4.6, 1.9), (0.72, -0.9, 2.5), 40), 1024, 1024),
}
for shot in SHOTS:
    cam, w, h = CAMS[shot]
    scene.camera = cam
    for o in bpy.data.objects:
        top = o
        while top.parent:
            top = top.parent
        o.hide_render = shot == 'icon' and top.name != 'Hero'
    r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100
    r.filepath = os.path.join(WORK, f'render_{shot}.png')
    bpy.ops.render.render(write_still=True)
    print('RENDERED', r.filepath)
