"""Review-only renders for Group D (not assets):
  _review_Debris_on_water.png   all debris floating on lake water, seen from ~40 studs like a player on the dock
  _review_Debris_vs_fish.png    each debris piece next to the brainrot fish it fused with (assets/fish, read-only)
  _review_Meteor_dark.png       the meteor at the bottom of the dark sinkhole, seen from above (dive camera)
blender -b -P composite.py"""
import sys, os
sys.path.insert(0, '/tmp/blender_py312')
import bpy, math
from mathutils import Vector
S = '/work/HookedAfterDark/assets/story'
FG = '/work/HookedAfterDark/assets/fish/glb'
os.environ['GROUP'] = S
sys.argv = [sys.argv[0], '--', 'Debris_Toast']
exec(open(S + '/src/render.py').read().split('for n in names:')[0])


def imp(path, loc=(0, 0, 0), rotz=0.0, scale=1.0):
    bpy.ops.import_scene.gltf(filepath=path)
    o = bpy.context.selected_objects[0]
    o.location = loc
    o.rotation_euler[2] = rotz
    o.scale = (scale, scale, scale)
    for m in o.data.materials:
        if m and not m.get('_g'):
            glowify(m, o.name.split('.')[0]); m['_g'] = 1
    return o


def cam_at(sc, loc, target, lens=50):
    cam = bpy.data.cameras.new('c'); cam.lens = lens
    co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
    co.location = loc
    co.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    cam.clip_end = 3000


def lights(sc):
    add_light(sc, 'key', 'SUN', 2.6, (50, 0, 35), 0.15)
    add_light(sc, 'rim', 'SUN', 1.6, (-60, 0, -150), 0.3)
    add_light(sc, 'fill', 'SUN', 0.6, (70, 0, -60), 0.5)


def water(sc, z=0.0, col=(0.05, 0.25, 0.4, 1)):
    bpy.ops.mesh.primitive_plane_add(size=600, location=(0, 0, z))
    wm = bpy.data.materials.new('water'); wm.use_nodes = True
    b = wm.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = col
    b.inputs['Roughness'].default_value = 0.15
    bpy.context.object.data.materials.append(wm)


DEB = ['Debris_Toast', 'Debris_Sneaker', 'Debris_Cup', 'Debris_PizzaBox', 'Debris_Donut', 'Debris_RubberDuck',
       'Debris_Sock', 'Debris_Trumpet']

# 1. debris on water, 30-60 studs away (player on the dock)
sc = setup()
water(sc)
for i, n in enumerate(DEB):
    x = (i % 4 - 1.5) * 7.0
    y = 32 + (i // 4) * 16 + (i % 2) * 3
    imp(f'{S}/glb/{n}.glb', loc=(x, y, 0.15), rotz=0.6 * i)
lights(sc)
cam_at(sc, (0, -6, 16), (0, 40, 0), lens=70)
sc.render.filepath = f'{S}/preview/_review_Debris_on_water.png'
bpy.ops.render.render(write_still=True)

# 2. debris vs. the fish they fused with
PAIRS = [('Debris_Toast', 'Fish_ToastiniTroutini'), ('Debris_Sneaker', 'Fish_SneakerinoSalmone'),
         ('Debris_Cup', 'Fish_CappuccinoCatfisho'), ('Debris_PizzaBox', 'Fish_PizzarelliPikeroni'),
         ('Debris_Donut', 'Fish_DonuttoDorado'), ('Debris_Sock', 'Fish_SockeyeSockaroni'),
         ('Debris_Trumpet', 'Fish_TrumpettoSharkatino')]
sc = setup()
for i, (d, f) in enumerate(PAIRS):
    x = (i - 3) * 4.6
    imp(f'{S}/glb/{d}.glb', loc=(x, 0, 2.6))
    if os.path.exists(f'{FG}/{f}.glb'):
        imp(f'{FG}/{f}.glb', loc=(x, 0, -0.9), rotz=math.radians(-35))
lights(sc)
cam_at(sc, (0, -44, 7), (0, 0, 0.9), lens=50)
sc.render.resolution_x = 1600; sc.render.resolution_y = 560
sc.render.filepath = f'{S}/preview/_review_Debris_vs_fish.png'
bpy.ops.render.render(write_still=True)

# 3. meteor in the dark pit, from above (the dive camera looking down)
sc = setup()
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (0.005, 0.01, 0.03, 1)
sc.world.node_tree.nodes['Background'].inputs[1].default_value = 0.6
imp(f'{S}/glb/Brainrot_Meteor.glb', loc=(0, 0, 0))
add_light(sc, 'key', 'SUN', 0.8, (30, 0, 35), 0.15)
add_light(sc, 'rim', 'SUN', 0.5, (-60, 0, -150), 0.3)
cam_at(sc, (14, -30, 48), (0, 0, 0), lens=40)
sc.render.filepath = f'{S}/preview/_review_Meteor_dark.png'
bpy.ops.render.render(write_still=True)
