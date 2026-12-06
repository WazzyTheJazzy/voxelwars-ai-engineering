"""Render hero shots of fish (transparent background) for the store icon/thumbnails.
blender -b -P art/render_heroes.py   (needs numpy for glTF import on some installs)"""
import sys, os, math
sys.path.insert(0, "/tmp/blender_py312")
import bpy
HERE = os.path.dirname(os.path.abspath(__file__))
GLB = os.path.join(HERE, "..", "assets", "fish", "glb")
FISH = ["PescatriceSuprema", "TrumpettoSharkatino", "LurkerinoLarvissimo", "TostapaneTunarino", "DiscoballAngleroni", "DonuttoDorado", "BurgerfinBassolini", "ToastiniTroutini"]
for name in FISH:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 64
    scene.cycles.use_denoising = False
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = 768
    bpy.ops.import_scene.gltf(filepath=os.path.join(GLB, f"Fish_{name}.glb"))
    obj = [o for o in bpy.data.objects if o.type == "MESH"][0]
    # 3/4 hero view: fish faces -Y; camera front-left, slightly above
    cam_data = bpy.data.cameras.new("cam"); cam_data.lens = 50
    cam = bpy.data.objects.new("cam", cam_data); scene.collection.objects.link(cam); scene.camera = cam
    cam.location = (5.2, -7.0, 2.4)
    direction = obj.location - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    for loc, energy, size in (((4, -4, 6), 900, 4), ((-5, -2, 3), 350, 6), ((0, 5, 4), 500, 3)):
        ld = bpy.data.lights.new("l", "AREA"); ld.energy = energy; ld.size = size
        lo = bpy.data.objects.new("l", ld); lo.location = loc
        lo.rotation_euler = (obj.location - lo.location).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(lo)
    world = bpy.data.worlds.new("w"); scene.world = world; world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    scene.render.filepath = os.path.join(HERE, "renders", f"{name}.png")
    bpy.ops.render.render(write_still=True)
    print("rendered", name)
