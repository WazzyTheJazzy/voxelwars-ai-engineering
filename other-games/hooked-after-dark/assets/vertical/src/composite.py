"""Review-only renders (not assets):
  _review_Drop_assembled.png      DropRing over Sinkhole_Rim (deck top at +1 over a rim whose base is at water level)
  _review_Lurker_family.png       Lurker_Tentacle next to the world Lurker_Head (style match), dark water background
  _review_Hazards_on_dark.png     the three climb hazards on the dark-blue shaft colour (front view)
blender -b -P composite.py"""
import sys, os
sys.path.insert(0, '/tmp/blender_py312')
import bpy, math
from mathutils import Vector
V = '/work/HookedAfterDark/assets/vertical'
WG = '/work/HookedAfterDark/assets/world/glb'
sys.argv = [sys.argv[0], '--', 'DropRing']
os.environ['GROUP'] = V
exec(open(V + '/src/render.py').read().split('for n in names:')[0])


def imp(path, loc=(0, 0, 0), rotz=0.0):
    bpy.ops.import_scene.gltf(filepath=path)
    o = bpy.context.selected_objects[0]
    o.location = loc
    o.rotation_euler[2] = rotz
    return o


def glow_all(sc):
    for o in sc.objects:
        if o.type == 'MESH':
            for m in o.data.materials:
                if not m.get('_g'):
                    glowify(m, o.name.split('.')[0]); m['_g'] = 1


def cam_at(sc, loc, target, lens=50):
    cam = bpy.data.cameras.new('c'); cam.lens = lens
    co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
    co.location = loc
    co.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    cam.clip_end = 2000


def lights(sc):
    add_light(sc, 'key', 'SUN', 2.6, (50, 0, 35), 0.15)
    add_light(sc, 'rim', 'SUN', 1.6, (-60, 0, -150), 0.3)
    add_light(sc, 'fill', 'SUN', 0.6, (70, 0, -60), 0.5)


def dark_bg(sc):
    sc.world.node_tree.nodes['Background'].inputs[0].default_value = (0.01, 0.03, 0.09, 1)


# 1. Drop assembled: rim base at water level (z=0) -> rim centre at z=3; deck top at z=4.5 (1.5 above the rim top)
sc = setup()
imp(f'{V}/glb/Sinkhole_Rim.glb', loc=(0, 0, 3.0))
imp(f'{V}/glb/DropRing.glb', loc=(0, 0, 3.5))
bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 0, 1.2))
wm = bpy.data.materials.new('water'); wm.use_nodes = True
wm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.05, 0.25, 0.4, 1)
bpy.context.object.data.materials.append(wm)
bpy.ops.mesh.primitive_circle_add(radius=33.5, fill_type='NGON', location=(0, 0, 1.25))
hm = bpy.data.materials.new('hole'); hm.use_nodes = True
hm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1)
hm.node_tree.nodes['Principled BSDF'].inputs['Emission Color'].default_value = (0.1, 0.6, 0.7, 1)
hm.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value = 0.4
bpy.context.object.data.materials.append(hm)
glow_all(sc); lights(sc)
cam_at(sc, (55, -95, 60), (0, -8, 0))
sc.render.filepath = f'{V}/preview/_review_Drop_assembled.png'
bpy.ops.render.render(write_still=True)

# 2. Lurker family: head + eyes from Group B, three tentacles rising from the water around it
sc = setup(); dark_bg(sc)
import json
head = imp(f'{WG}/Lurker_Head.glb', loc=(0, 0, 11))
ex = json.load(open('/work/HookedAfterDark/assets/world/manifest.json'))
eyes = next(e for e in ex if e['name'] == 'Lurker_Head').get('eyeOffsets', [])
for e in eyes:
    imp(f'{WG}/Lurker_Eye.glb', loc=(e[0], e[2], 11 + e[1]))
for (x, y, rz, s) in [(-22, 4, 0.5, 1.0), (21, 2, 2.6, 0.85), (-11, 14, 0.2, 0.7)]:
    t = imp(f'{V}/glb/Lurker_Tentacle.glb', loc=(x, y, 0), rotz=rz)
    t.scale = (s, s, s)
glow_all(sc); lights(sc)
cam_at(sc, (18, -78, 22), (0, 0, 13))
sc.render.filepath = f'{V}/preview/_review_Lurker_family.png'
bpy.ops.render.render(write_still=True)

# 3. Hazards on the dark shaft colour, front view (what the climbing camera sees)
sc = setup(); dark_bg(sc)
imp(f'{V}/glb/Hazard_Jellyfish.glb', loc=(-5.5, 0, 0))
imp(f'{V}/glb/Hazard_SpikeRock.glb', loc=(0, 0, 0))
t = imp(f'{V}/glb/Lurker_Tentacle.glb', loc=(6.5, 0, -9))
t.scale = (0.4, 0.4, 0.4)
glow_all(sc); lights(sc)
cam_at(sc, (0, -26, 3), (0.5, 0, 0.3))
sc.render.filepath = f'{V}/preview/_review_Hazards_on_dark.png'
bpy.ops.render.render(write_still=True)
