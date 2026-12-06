"""kitlib.stage: The render stage: the Stage (rig, pieces, voxel hats/capes/props, lights, camera), id passes, the mannequin, and
the contact-sheet compositing (labels in a pixel font).

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import math
import os

import bpy
import numpy as np
from mathutils import Matrix, Vector
from .rig import CF, CLASS_ORDER, GEAR, HALVES, SKINS, class_of, rb_to_bl
from .paint import load_png, save_png
from .export import atlas_material, to_object




# ─── Bitmap font and sheet helpers ───────────────────────────────────────────

FONT = {
    "A": " ### #   ##   #######   ##   ##   #", "B": "#### #   ##   ##### #   ##   ##### ", "C": " ### #   ##    #    #    #   # ### ",
    "D": "#### #   ##   ##   ##   ##   ##### ", "E": "######    #    #### #    #    #####", "F": "######    #    #### #    #    #    ",
    "G": " ### #   ##    # ####   ##   # ####", "H": "#   ##   ##   #######   ##   ##   #", "I": " ###   #    #    #    #    #   ### ",
    "J": "  ###   #    #    #    # #  #  ##  ", "K": "#   ##  # # #  ##   # #  #  # #   #", "L": "#    #    #    #    #    #    #####",
    "M": "#   ### ### # ## # ##   ##   ##   #", "N": "#   ###  ## # ##  ###   ##   ##   #", "O": " ### #   ##   ##   ##   ##   # ### ",
    "P": "#### #   ##   ##### #    #    #    ", "Q": " ### #   ##   ##   ## # ##  #  ## #", "R": "#### #   ##   ##### # #  #  # #   #",
    "S": " #####    #     ###     #    ##### ", "T": "#####  #    #    #    #    #    #  ", "U": "#   ##   ##   ##   ##   ##   # ### ",
    "V": "#   ##   ##   ##   ##   # # #   #  ", "W": "#   ##   ##   ## # ## # ## # # # # ", "X": "#   ##   # # #   #   # # #   ##   #",
    "Y": "#   ##   # # #   #    #    #    #  ", "Z": "#####    #   #   #   #   #    #####", "0": " ### #   ##  ### # ###  ##   # ### ",
    "1": "  #   ##    #    #    #    #   ### ", "2": " ### #   #    #   #   #   #   #####", "3": "#####   #   #     #     ##   # ### ",
    "4": "   #   ##  # # #  # #####   #    # ", "5": "######    ####     #    ##   # ### ", "6": "  ##  #   #    #### #   ##   # ### ",
    "7": "#####    #   #   #   #    #    #   ", "8": " ### #   ##   # ### #   ##   # ### ", "9": " ### #   ##   # ####    #   #  ##  ",
    "-": "               #####               ", ".": "                          ##   ##  ", ",": "                     ##    #   #   ",
    ":": "      ##   ##        ##   ##       ", "(": "   #   #   #    #    #     #     # ", ")": " #     #     #    #    #   #   #   ",
    "/": "    #   #    #   #   #    #   #    ", "+": "       #    #  #####  #    #       ", "'": "  #    #   #                       ",
    "%": "##  ###  #   #   #   #   #  ###  ##", " ": "                                   ", "_": "                              #####",
    "#": " # # ##### # # ##### # #           ", "=": "          #####     #####          ", "x": "     #   # # #   #   # # #   #     ",
}


def text_px(text, scale=3, colour=(1, 1, 1), shadow=(0.1, 0.1, 0.12)):
    """A label as an RGBA array, drawn with the 5 x 7 bitmap font above (capitals), one dark outline pixel."""
    text = text.upper()
    w = (len(text) * 6 + 1) * scale + 2
    h = 9 * scale + 2
    a = np.zeros((h, w))
    for i, ch in enumerate(text):
        g = FONT.get(ch, FONT[" "]).ljust(35)[:35]
        for r in range(7):
            for c_ in range(5):
                if g[r * 5 + c_] == "#":
                    y, x = 1 + (r + 1) * scale, 1 + (i * 6 + c_ + 1) * scale
                    a[y : y + scale, x : x + scale] = 1
    o = np.zeros_like(a)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            o = np.maximum(o, np.roll(np.roll(a, dy, 0), dx, 1))
    rgb = np.ones((h, w, 3)) * np.array(shadow)
    rgb[a > 0] = colour
    return np.dstack([rgb, np.maximum(a, o)])


def paste(canvas, img, x, y):
    h, w = img.shape[:2]
    H, W = canvas.shape[:2]
    if x >= W or y >= H:
        return
    x0, y0 = max(0, x), max(0, y)
    w2, h2 = min(w - (x0 - x), W - x0), min(h - (y0 - y), H - y0)
    if w2 <= 0 or h2 <= 0:
        return
    src = img[y0 - y : y0 - y + h2, x0 - x : x0 - x + w2]
    if img.shape[2] == 4:
        al = src[..., 3:4]
        canvas[y0 : y0 + h2, x0 : x0 + w2] = canvas[y0 : y0 + h2, x0 : x0 + w2] * (1 - al) + src[..., :3] * al
    else:
        canvas[y0 : y0 + h2, x0 : x0 + w2] = src[..., :3]


def label(canvas, text, x, y, scale=3, colour=(1, 1, 1), centre_w=None):
    t = text_px(text, scale, colour)
    if centre_w:
        x += max(0, (centre_w - t.shape[1]) // 2)
    paste(canvas, t, x, y)


def flatten(img, bg=(0.33, 0.33, 0.36)):
    if img.shape[2] == 4:
        return img[..., :3] * img[..., 3:4] + np.array(bg) * (1 - img[..., 3:4])
    return img[..., :3]


def sheet(panels, cols, pw, ph, labels, path, title=None, label_h=44, bg=(0.16, 0.16, 0.18), scale=3, footer=None):
    rows = (len(panels) + cols - 1) // cols
    top = 56 if title else 0
    foot = 40 if footer else 0
    H, W = top + rows * (ph + label_h) + foot, cols * pw
    canvas = np.ones((H, W, 3)) * np.array(bg)
    if title:
        label(canvas, title, 12, 14, scale=3, colour=(1.0, 0.86, 0.55))
    for i, img in enumerate(panels):
        r, c = i // cols, i % cols
        x, y = c * pw, top + r * (ph + label_h)
        paste(canvas, flatten(img), x, y)
        if labels[i]:
            label(canvas, labels[i], x, y + ph + 8, scale=scale, centre_w=pw)
    if footer:
        label(canvas, footer, 12, H - 34, scale=2, colour=(0.8, 0.8, 0.8))
    save_png(canvas, path)
    return canvas.shape


# ─── The render stage ────────────────────────────────────────────────────────


class Stage:
    """The render scene: the rig, the gear objects, the hats, capes and props, lights and a camera."""

    def __init__(self, scene, poser, pieces, sheet_imgs, vox_mod, vox_models, inv, atlas_mod):
        self.scene, self.poser, self.pieces, self.inv, self.atlas_mod = scene, poser, pieces, inv, atlas_mod
        self.gmat = {k: atlas_material("GearSheetRender%d" % k, img) for k, img in sheet_imgs.items()}
        self.objs = {}
        for key, P in pieces.items():
            ob = to_object(P, self.gmat[P.sheet], weld=True, name="Still_" + key)
            scene.collection.objects.link(ob)
            ob.hide_render = True
            self.objs[key] = ob
        mat_ = vox_mod.render_material(os.path.join(vox_mod.OUT, "voxel_palette.png"))
        pal = vox_mod.Palette(vox_models)
        self.vox = {}
        want = set(inv["heads"]) | {"CapeMesh_Starter", "CapeMesh_Knight"} | {"Item_" + inv["classes"][c]["kit"][0] for c in CLASS_ORDER}
        for k in sorted(want):
            ob = vox_mod.build_mesh(vox_models[k], pal, mat_, scene)
            ob.color = (1, 1, 1, 1)
            ob.hide_render = True
            self.vox[k] = ob
        self.cam = bpy.data.objects.new("GearCam", bpy.data.cameras.new("GearCam"))
        scene.collection.objects.link(self.cam)
        scene.camera = self.cam
        self.lights = []
        self.light()

    def light(self):
        sc = self.scene
        engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
        for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
            if name in engines:
                sc.render.engine = name
                break
        sc.view_settings.view_transform = "Standard"
        sc.view_settings.look = "None"
        world = sc.world or bpy.data.worlds.new("GearWorld")
        world.use_nodes = True
        sc.world = world
        self.bg = world.node_tree.nodes.get("Background")
        # Theme.Voxel3D's viewport light: LightColor #FFF6E6 from (-1, -1.6, 0.8), Ambient #9C9CA8
        d = Vector(rb_to_bl((-1, -1.6, 0.8))).normalized()
        for name, direction, energy, colour, shadow in (("GearKey", d, 3.2, (1.0, 0.965, 0.9), True),
                                                       ("GearFill", Vector(rb_to_bl((1.2, -0.3, -0.6))).normalized(), 0.8, (0.85, 0.9, 1.0), False),
                                                       ("GearRim", Vector(rb_to_bl((0.3, -0.4, 1.2))).normalized(), 0.9, (1.0, 0.95, 0.88), False)):
            L = bpy.data.lights.new(name, "SUN")
            L.energy, L.color, L.use_shadow = energy, colour, shadow
            L.angle = math.radians(12)
            ob = bpy.data.objects.new(name, L)
            sc.collection.objects.link(ob)
            ob.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
            self.lights.append(ob)

    def settings(self, w, h, samples=32, transparent=False, bg=(0.33, 0.33, 0.36)):
        r = self.scene.render
        r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100
        r.film_transparent = transparent
        r.image_settings.file_format = "PNG"
        r.image_settings.color_mode = "RGBA"
        if hasattr(self.scene.eevee, "taa_render_samples"):
            self.scene.eevee.taa_render_samples = samples
        self.bg.inputs[0].default_value = (*bg, 1)
        self.bg.inputs[1].default_value = 1.0

    def hide_all(self):
        for ob in list(self.objs.values()) + list(self.vox.values()):
            ob.hide_render = True
        self.poser.rig.hide()

    def dress(self, cid, clip=None, head=True, hat=None, cape=None, prop=False, hair=None, parts=None, frame=0, gear=True, pose=None, head_yaw=0.0):
        """Shows the class on the rig: skin and class band (hair under the hair rule), its pieces, a hat, a cape, its prop."""
        inv = self.inv
        row = inv["classes"][cid]
        band = tuple(int(row["torso"][i : i + 2], 16) for i in (1, 3, 5))
        hides = hat is not None or (gear and head and any(g[7] for g in GEAR if class_of(g[0]) == cid and g[1] == "Head"))
        self.poser.rig.wear(composed_hair(self.atlas_mod, row["skin"], hair, band, hides))
        self.poser.rig.show(parts or ["Head", "Torso", "RightArm", "LeftArm", "RightLeg", "LeftLeg"], clip=None)
        if clip:
            self.poser.set_action(clip)
            bpy.context.scene.frame_set(int(frame))
        else:
            self.poser.set_action(None)
            for pb in self.poser.arm.pose.bones:
                pb.matrix_basis = Matrix.Identity(4)
        if head_yaw:
            hb = self.poser.arm.pose.bones["Head"]
            hb.rotation_mode = "XYZ"
            hb.rotation_euler = (0.0, math.radians(head_yaw), 0.0)
        pose = self.poser._read()
        for key, P in self.pieces.items():
            ob = self.objs[key]
            on = gear and P.cls == cid and (head or P.slot != "Head") and not (hat and P.slot == "Head")
            ob.hide_render = not on
            if on:
                self.poser.place(ob, P.part, CF(p=tuple(P.offset)), pose)
        for k, ob in self.vox.items():
            ob.hide_render = True
        if hat:
            self.poser.place(self.vox[hat], "Head", inv["heads"][hat], pose)
            self.vox[hat].hide_render = False
        if cape:
            self.poser.place(self.vox[cape], "Torso", inv["cape_c0"] * inv["capes"][cape.replace("CapeMesh_", "Cape_")].inv(), pose)
            self.vox[cape].hide_render = False
        if prop:
            item = row["kit"][0]
            key = "Item_" + item
            pr = inv["prop"]
            flat = inv["models"][key]["sizeStuds"][2] < pr["flat_depth"]
            s = pr["flat_scale"] if flat else pr["block_scale"]
            cf = CF(p=(0, -1.125, -pr["forward"])) * (pr["flat"] if flat else pr["block"]) * CF(R=np.eye(3) * s)
            self.poser.place(self.vox[key], "Right Arm", cf, pose)
            self.vox[key].hide_render = False
        return pose

    def aim(self, pos_rb, look_rb, fov_deg=None, ortho=None):
        cam = self.cam.data
        if ortho:
            cam.type, cam.ortho_scale = "ORTHO", ortho
        else:
            cam.type = "PERSP"
            cam.sensor_fit = "VERTICAL"
            cam.angle_y = math.radians(fov_deg or 28)
        cam.clip_start, cam.clip_end = 0.05, 500
        p, t = Vector(rb_to_bl(pos_rb)), Vector(rb_to_bl(look_rb))
        self.cam.location = p
        self.cam.rotation_euler = (t - p).to_track_quat("-Z", "Y").to_euler()

    def card_camera(self):
        """Theme.Voxel3D.PortraitCamera, root at the origin: the rig's root stands 3.25 above its feet."""
        pc = self.inv["portrait"]
        root = 2.25 + 1.0
        yaw = math.radians(pc["Yaw"])
        pos = (math.sin(yaw) * pc["Distance"], pc["Height"] + root, -math.cos(yaw) * pc["Distance"])
        self.aim(pos, (0, pc["LookY"] + root, 0), fov_deg=self.inv["fov"])
        return pos

    def render(self, path):
        self.scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        return load_png(path)


def composed_hair(atlas_mod, skin, hair, band, hides):
    """make_atlas.composed_skin with the hair rule: no side hair (Left, Right) under a hat or a HidesHair piece."""
    atlas = atlas_mod.composed_skin(skin, band=band)
    if hair:
        strip = atlas_mod.load_rgba(os.path.join(SKINS, hair + ".png"))
        w = strip.shape[1] // 6
        c = atlas.shape[0] // 8
        for i, face in enumerate(atlas_mod.BFACES):
            if face == "-Z" or (hides and face in ("+X", "-X")):
                continue
            cx, cy = atlas_mod.cell_of("Head", face)
            ly = strip[:, i * w : (i + 1) * w]
            if ly.shape[0] != c:
                idx = (np.arange(c) * (ly.shape[0] / c)).astype(int)
                ly = ly[idx][:, idx]
            region = atlas[cy * c : (cy + 1) * c, cx * c : (cx + 1) * c]
            al = ly[..., 3:4]
            region[..., :3] = region[..., :3] * (1 - al) + ly[..., :3] * al
    return atlas


def id_material(name, colour):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    e = nt.nodes.new("ShaderNodeEmission")
    e.inputs[0].default_value = (*colour, 1)
    nt.links.new(e.outputs[0], out.inputs[0])
    return m


# ─── Id renders: check 7 (card read) and check 14 (read at 30 studs) ─────────


def with_ids(stage, fn):
    """Runs fn with the rig red, the gear green, props and hats blue, then puts the materials back."""
    red, green, blue = id_material("IdRig", (1, 0, 0)), id_material("IdGear", (0, 1, 0)), id_material("IdProp", (0, 0, 1))
    rig_mats = {n: list(ob.data.materials) for n, ob in stage.poser.rig.parts.items()}
    saved = {k: list(ob.data.materials) for k, ob in stage.vox.items()}
    gear_mats = {k: ob.data.materials[0] for k, ob in stage.objs.items()}
    for ob in stage.poser.rig.parts.values():
        ob.data.materials[0] = red
    for ob in stage.objs.values():
        ob.data.materials[0] = green
    for ob in stage.vox.values():
        for i in range(len(ob.data.materials)):
            ob.data.materials[i] = blue
    stage.scene.render.filter_size = 0.0
    try:
        return fn()
    finally:
        stage.scene.render.filter_size = 1.5
        for n, ob in stage.poser.rig.parts.items():
            ob.data.materials[0] = rig_mats[n][0]
        for k, ob in stage.objs.items():
            ob.data.materials[0] = gear_mats[k]
        for k, ob in stage.vox.items():
            for i, m_ in enumerate(saved[k]):
                ob.data.materials[i] = m_
THIRTY_VIEWS = {"front": 0.0, "front-right": 35.0, "side": 90.0}


def thirty_cam(stage, yaw_deg):
    a = math.radians(yaw_deg)
    stage.aim((math.sin(a) * 30, 4.6, -math.cos(a) * 30), (0, 3.0, 0), fov_deg=70)


def mannequin(stage, P):
    """A matte grey block where the piece's part is, for a storefront close-up (the piece's seat frame, export pose)."""
    name = "Mannequin_" + P.part
    ob = bpy.data.objects.get(name)
    if ob is None:
        me = bpy.data.meshes.new(name)
        h = HALVES[P.part]
        vs = [rb_to_bl((sx * h[0], sy * h[1], sz * h[2])) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        me.from_pydata(vs, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        me.update()
        m_ = bpy.data.materials.new(name + "Mat")
        m_.use_nodes = True
        bsdf = m_.node_tree.nodes.get("Principled BSDF")
        bsdf.inputs["Base Color"].default_value = (0.42, 0.42, 0.44, 1)
        bsdf.inputs["Roughness"].default_value = 0.8
        me.materials.append(m_)
        ob = bpy.data.objects.new(name, me)
        stage.scene.collection.objects.link(ob)
    ob.location = Vector(rb_to_bl(tuple(-P.offset)))
    ob.hide_render = False
    return ob
