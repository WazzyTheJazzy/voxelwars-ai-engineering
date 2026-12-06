"""Merge every asset GLB into one pack for a single Roblox 3D-Importer import.

Usage:  blender -b -P assets/merge_pack.py
Output: assets/HookedAssets.glb  (+ assets/pack_report.json)

Each asset stays a separate top-level mesh object named exactly like its file, so the
importer creates one MeshPart per asset with the names the game code looks for.
"""
import bpy, os, json, glob

HERE = os.path.dirname(os.path.abspath(__file__))
GROUPS = os.environ.get("MERGE_GROUPS", "fish,world,vertical,story").split(",")
OUT = os.environ.get("MERGE_OUT", os.path.join(HERE, "HookedAssets.glb"))
REPORT = os.environ.get("MERGE_REPORT", os.path.join(HERE, "pack_report.json"))

bpy.ops.wm.read_factory_settings(use_empty=True)
report = {"assets": [], "problems": []}

for group in GROUPS:
    for path in sorted(glob.glob(os.path.join(HERE, group, "glb", "*.glb"))):
        name = os.path.splitext(os.path.basename(path))[0]
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=path)
        new = [o for o in bpy.data.objects if o not in before]
        meshes = [o for o in new if o.type == "MESH"]
        if len(meshes) != 1:
            report["problems"].append(f"{name}: expected 1 mesh object, got {len(meshes)}")
        if not meshes:
            continue
        # join if the GLB unexpectedly contains several meshes, then name it after the file
        bpy.ops.object.select_all(action="DESELECT")
        for o in meshes:
            o.select_set(True)
        bpy.context.view_layer.objects.active = meshes[0]
        if len(meshes) > 1:
            bpy.ops.object.join()
        obj = bpy.context.view_layer.objects.active
        # drop parents/empties but keep the world transform
        if obj.parent:
            mw = obj.matrix_world.copy()
            obj.parent = None
            obj.matrix_world = mw
        for o in new:
            if o != obj and o.name in bpy.data.objects and o.type != "MESH":
                bpy.data.objects.remove(o, do_unlink=True)
        obj.name = name
        obj.data.name = name
        # The spec put the asset front on Blender -Y, which the glTF exporter writes as +Z.
        # Roblox's importer keeps glTF axes and Roblox's forward is -Z, so turn every asset 180
        # degrees about the up axis and bake it into the mesh.
        # (If Studio's importer flips axes itself, set Config.ASSET_YAW_DEGREES = 180 instead.)
        # NOTE: the glTF importer leaves objects in QUATERNION rotation mode, so editing
        # rotation_euler alone does nothing (that bug shipped in every pack before v5.2). Switch to
        # Euler, turn, bake, then check a vertex really moved to where a 180-degree turn puts it.
        import math
        from mathutils import Matrix
        probe = (obj.matrix_world @ obj.data.vertices[0].co) if obj.data.vertices else None
        pivot = obj.matrix_world.translation.copy()
        obj.rotation_mode = "XYZ"  # converts the import's quaternion, so nothing is lost
        obj.rotation_euler[2] += math.pi
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        # object-level apply also turns the imported custom (split) normals with the mesh
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        if probe is not None:
            expected = pivot + Matrix.Rotation(math.pi, 3, "Z") @ (probe - pivot)
            after = obj.matrix_world @ obj.data.vertices[0].co
            if (after - expected).length > 1e-3:
                report["problems"].append(f"{name}: the 180-degree pack yaw did not apply")
        tris = sum(len(p.vertices) - 2 for p in obj.data.polygons)
        dims = list(obj.dimensions)
        report["assets"].append({"name": name, "group": group, "tris": tris, "blender_dims": [round(d, 3) for d in dims]})
        if tris > 20000:
            report["problems"].append(f"{name}: {tris} tris exceeds Roblox's 20k MeshPart limit")

# JPEG textures keep the pack small enough to download/import (PNG made it ~100 MB)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_yup=True, export_apply=True, export_image_format=os.environ.get("MERGE_IMAGE_FORMAT", "JPEG"), export_jpeg_quality=int(os.environ.get("MERGE_JPEG_QUALITY", "88")))
json.dump(report, open(REPORT, "w"), indent=1)
print(f"PACK: {len(report['assets'])} assets -> {OUT}; problems: {len(report['problems'])}")
for p in report["problems"]:
    print("  !", p)
