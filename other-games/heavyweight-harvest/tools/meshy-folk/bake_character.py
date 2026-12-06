"""bake_character.py: a Meshy character GLB -> a fine solid voxel grid with the texture's colour on every surface voxel,
plus a textured render of the raw mesh. Runs in headless Blender:

    blender --background --factory-startup --python bake_character.py -- <in.glb> <out.npz> <raw.png>
        [--tall 160] [--yaw 0] [--view front|three]

The mesh is turned to Roblox axes the way tools/voxelize_mesh.py does (+Y up, the front at -Z, the character's right
hand at +X), scaled to a height of 1.0, centred on x = z = 0 and stood on y = 0. The grid is --tall voxels high.
Solid voxelization and texture reading reuse voxelize_mesh.py's own functions (solid_mask, MeshData, _image_rgb).
"""
import argparse
import math
import os
import runpy
import sys

import numpy as np
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
VOX_TOOL = os.environ.get("VOXELIZE_MESH") or os.path.join(HERE, "..", "..", "..", "tools", "voxelize_mesh.py")
T = runpy.run_path(VOX_TOOL, run_name="voxelize_mesh")
MeshData, TempImport, colour_source = T["MeshData"], T["TempImport"], T["colour_source"]
image_rgb, solid_mask, VoxelGrid, neighbour_all = T["_image_rgb"], T["solid_mask"], T["VoxelGrid"], T["_neighbour_all"]


def to_srgb8(lin):
    lin = np.clip(lin, 0.0, 1.0)
    s = np.where(lin <= 0.0031308, 12.92 * lin, 1.055 * np.power(lin, 1 / 2.4) - 0.055)
    return np.clip(np.round(s * 255), 0, 255).astype(np.uint8)


def render_raw(scene, path, view, size=900):
    """A textured Workbench render of the imported meshes (in `scene`), framed on their bounds."""
    objs = [o for o in scene.objects if o.type == "MESH"]
    lo = np.array([math.inf] * 3)
    hi = -lo
    for o in objs:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            lo = np.minimum(lo, w)
            hi = np.maximum(hi, w)
    centre = (lo + hi) / 2
    span = float((hi - lo).max())
    cam_data = bpy.data.cameras.new("RawCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = span * 1.08
    cam = bpy.data.objects.new("RawCam", cam_data)
    scene.collection.objects.link(cam)
    # Blender: the glTF front (+Z) imports facing -Y; look at it from -Y (front) or from -Y,-X (three-quarter)
    # the camera stands in front (-Y), a little to the character's right (Blender -X) for "three"
    eye = Vector((0.0, -1.0, 0.0)) if view == "front" else Vector((-0.55, -1.0, 0.18)).normalized()
    cam.location = Vector(centre) + eye * span * 3
    cam.rotation_euler = (-eye).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.display.shading.show_shadows = False
    scene.display.shading.show_cavity = False
    scene.render.film_transparent = True
    scene.render.resolution_x = size
    scene.render.resolution_y = size
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.render.filepath = path
    with bpy.context.temp_override(scene=scene, view_layer=scene.view_layers[0]):
        bpy.ops.render.render(write_still=True, scene=scene.name)


def main(argv):
    p = argparse.ArgumentParser()
    p.add_argument("input")
    p.add_argument("output")
    p.add_argument("raw")
    p.add_argument("--tall", type=int, default=160)
    p.add_argument("--yaw", type=float, default=0.0)
    p.add_argument("--view", default="three")
    a = p.parse_args(argv)
    with TempImport(a.input) as imp:
        objs = sorted((o for o in imp.scene.objects if o.type == "MESH"), key=lambda o: o.name)
        meshes = [md for md in (MeshData(o, imp.depsgraph) for o in objs) if len(md.tri_v)]
        cache = {}
        images = []  # per mesh: per material index, linear rgb (h, w, 3) or None
        for md in meshes:
            row = []
            for mat in md.materials:
                src = colour_source(mat)
                row.append(image_rgb(src[1], imp.is_new, cache) if src and src[0] == "image" else None)
            images.append(row)
        # the raw render, in the import's own scene
        try:
            render_raw(imp.scene, a.raw, a.view)
        except Exception as e:  # the render is a convenience: the bake still runs
            print("raw render failed:", e)

    # Roblox axes: Blender (x, y, z) -> (-x, z, y); then yaw, unit height, centred, standing on y = 0
    yaw = math.radians(a.yaw)
    rot = np.array([[math.cos(yaw), 0.0, math.sin(yaw)], [0.0, 1.0, 0.0], [-math.sin(yaw), 0.0, math.cos(yaw)]])
    rv = [np.stack([-md.verts[:, 0], md.verts[:, 2], md.verts[:, 1]], axis=1) @ rot.T for md in meshes]
    used = np.concatenate([r[np.unique(md.tri_v)] for r, md in zip(rv, meshes)])
    lo, hi = used.min(axis=0), used.max(axis=0)
    scale = 1.0 / float(hi[1] - lo[1])
    shift = np.array([(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2])
    rv = [(r - shift) * scale for r in rv]
    extent = (hi - lo) * scale
    vs = 1.0 / a.tall
    g = VoxelGrid(extent, vs)
    print("grid", g.n, "vs", vs)

    # one BVH over every triangle; remember which mesh and triangle each polygon is
    verts, tris, owner = [], [], []
    base = 0
    for mi, (r, md) in enumerate(zip(rv, meshes)):
        verts.append(r)
        tris.append(md.tri_v + base)
        owner += [(mi, t) for t in range(len(md.tri_v))]
        base += len(r)
    V = np.concatenate(verts)
    F = np.concatenate(tris)
    bvh = BVHTree.FromPolygons(V.tolist(), F.tolist(), all_triangles=True)
    t0, t1, t2 = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]
    orient = -1.0 if np.einsum("ij,ij->i", t0, np.cross(t1, t2)).sum() < 0 else 1.0
    solid, ties = solid_mask(bvh, g, orient)
    # thin pieces (a bell's handle, braid tips): keep surface voxels the centres missed
    surf_hit = T["surface_mask"](V, F, g)
    thin = T["thin_mask"](bvh, surf_hit, solid, g, orient, 1.0 * vs)
    filled = solid | thin
    print("filled", int(filled.sum()), "thin", int(thin.sum()), "ties", ties)

    surface = filled & ~neighbour_all(filled)
    idx = np.argwhere(surface)
    col = np.zeros(g.n + (3,), np.uint8)
    for i, j, k in idx.tolist():
        c = Vector((g.centres[0][i], g.centres[1][j], g.centres[2][k]))
        loc, _nor, pi, _d = bvh.find_nearest(c)
        if loc is None:
            continue
        mi, t = owner[pi]
        md = meshes[mi]
        img = images[mi][md.tri_m[t]] if md.tri_m[t] < len(images[mi]) else None
        if img is None or md.uv is None:
            continue
        a3 = rv[mi][md.tri_v[t]]
        # barycentric weights of loc in the triangle
        v0, v1, v2 = a3[1] - a3[0], a3[2] - a3[0], np.array(loc) - a3[0]
        d00, d01, d11 = v0 @ v0, v0 @ v1, v1 @ v1
        d20, d21 = v2 @ v0, v2 @ v1
        den = d00 * d11 - d01 * d01
        if abs(den) < 1e-18:
            w = np.array([1 / 3, 1 / 3, 1 / 3])
        else:
            vb = (d11 * d20 - d01 * d21) / den
            wb = (d00 * d21 - d01 * d20) / den
            w = np.array([1 - vb - wb, vb, wb])
        uv = (md.uv[md.tri_l[t]] * w[:, None]).sum(axis=0) % 1.0
        h, wd = img.shape[:2]
        px = img[min(h - 1, int(uv[1] * h)), min(wd - 1, int(uv[0] * wd))]
        col[i, j, k] = to_srgb8(px)
    np.savez_compressed(a.output, occ=filled, surf=surface, col=col, vs=vs, lo=np.array(g.lo), n=np.array(g.n),
                        scale=scale, extent=extent)
    print("wrote", a.output, "surface voxels", len(idx))


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
