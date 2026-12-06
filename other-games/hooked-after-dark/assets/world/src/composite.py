"""Review-only render: Lurker_Head with two Lurker_Eye placed at the manifest offsets."""
import sys, os, json
sys.path.append('/tmp/blender_py312')
import bpy
from mathutils import Vector
W = '/work/HookedAfterDark/assets/world'
sys.argv = [sys.argv[0], '--', 'Lurker_Head']
exec(open(W + '/src/render.py').read().split('for n in names:')[0])
ex = json.load(open(W + '/src/extra_notes.json'))['Lurker_Head']['eyeOffsets']
for view, tag in ((Vector((0.75, -1.25, 0.75)), ''), (Vector((0.1, -1, 0.15)), '_front')):
    sc = setup()
    bpy.ops.import_scene.gltf(filepath=f'{W}/glb/Lurker_Head.glb')
    for e in ex:
        bpy.ops.import_scene.gltf(filepath=f'{W}/glb/Lurker_Eye.glb')
        o = bpy.context.selected_objects[0]
        o.location = (e[0], e[2], e[1])   # roblox (x,y,z) with front -Z == blender (x, z_r, y_r)
    for o in sc.objects:
        if o.type == 'MESH':
            for m in o.data.materials:
                if not m.get('_g'):
                    glowify(m, 'Lurker_Eye' if 'Eye' in o.name else 'Lurker_Head'); m['_g'] = 1
    cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
    d = view.normalized(); co.location = d * 62
    co.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    add_light(sc, 'key', 'SUN', 2.6, (50, 0, 35), 0.15)
    add_light(sc, 'rim', 'SUN', 1.6, (-60, 0, -150), 0.3)
    add_light(sc, 'fill', 'SUN', 0.6, (70, 0, -60), 0.5)
    sc.render.filepath = f'{W}/preview/_Lurker_assembled{tag}.png'
    bpy.ops.render.render(write_still=True)
