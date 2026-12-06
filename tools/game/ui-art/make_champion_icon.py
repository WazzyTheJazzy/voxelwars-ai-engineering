"""VoxelWars Champion Bundle product icon (experience-designer, Slice 10 step E3, 2026-11-15).

The developer product Champion Bundle (MetaConfig Products.Packs.Bundle_Champion, id 3730470072) grants 250 Gems, the
Champion Hat and the Champion Cape. Its icon shows the two items as they are in the game: rendered from the approved item
files art/kit/wear/hats/items/W1_Hat_ChampionHat.fbx + .png and art/kit/wear/capes/items/W1_Cape_Champion.fbx + .png (each
PNG checked against its manifest pngSha1), in the icon atlas's light (make_atlas.py's suns and material), then laid on the
store icons' plate (tools/ui-art/make_store_icons.py: the full-bleed rounded square, its rays and glow, the thick dark
outline, the soft drop shadow and the two sparkles). The cape is seen from its back (its outside, the gold sun), as the
atlas's cape cells; the hat from the front three-quarter, as the atlas's hat cells, standing in front of the cape's foot.
A small pile of three of the game's gems at the cape's other foot says the bundle comes with Gems (Aiden, 2026-11-15: "Add
the Gems"): the cut and facet colours of Icon_PurpleGem, as the Starter icon draws its gem (make_store_icons.starter). The
250 is the store copy's job, not the picture's. No text, no number, no price, no Robux mark (Roblox rejects images resembling a Robux offer); every subject stays inside the inscribed
circle, since Roblox may crop product icons to a circle (check_safe stops the run otherwise).

Two stages, both from the game folder T-Interactive/games/voxelwars:
  1. "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python-exit-code 1
       --python tools/ui-art/make_champion_icon.py -- --layers <working folder>
     renders hat.png and cape.png (RGBA, transparent, LAYER px square) into the working folder.
  2. python tools/ui-art/make_champion_icon.py --layers <working folder> [--preview <folder>]
     writes art/kit/wear/product/champion-bundle-icon.png (512 x 512 RGBA) and prints its file and pixel sha1.
     --preview <folder> also writes champion-icon-contact.png there: the icon at 512, at 150 px as a square and as a
     circle, and at 64 and 44 px, on a light and on a dark ground.
Re-running gives the same pixels. Stage 2 needs Pillow and numpy.
"""
import argparse
import hashlib
import importlib.util
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
WEAR = os.path.join(GAME, "art", "kit", "wear")
OUT = os.path.join(WEAR, "product", "champion-bundle-icon.png")
# name: (family, group, azimuth, elevation). The atlas cells' angle is az 32, el 26 (make_atlas AZ, EL); the icon looks
# lower and straighter, so the cape hangs full width with its sun in view and the hat shows its gold band and plume.
ITEMS = {"hat": ("hats", "W1_Hat_ChampionHat", 30, 14), "cape": ("capes", "W1_Cape_Champion", 16, 10)}
LAYER = 1600  # the render's side in px; the 2048 px compose grid scales it down, never up

# The plate: a crimson the Champion's royal blue and gold stand out on, and not one of the store's other three plates
# (orange Starter, purple VIP, green Gold2x).
STOPS = ("#FF7B6B", "#EE3340", "#AE0F2E")
SHADOW = "#5E0418"
# Placement on the store icons' 1024 grid: (left, top, height) of each layer's opaque box after its tilt (degrees,
# anticlockwise). The cape leans back behind the hat, as the Starter icon's cloak; the hat sits over its lower right.
CAPE_BOX, CAPE_TILT = (210, 168, 596), 4
HAT_BOX, HAT_TILT = (392, 505, 340), 0
SPARKLES = ((836, 230, 62), (898, 448, 34))
# The gem pile, back to front: (centre x, centre y, scale, tilt in degrees) for make_store_icons.gem_points, whose cut is
# 800 x 700 at scale 1 on the 1024 grid (the Starter icon's gem is scale 0.52).
GEMS = ((214, 700, 0.18, 14), (350, 726, 0.18, -16), (282, 778, 0.25, -4))
# Icon_PurpleGem's cut and facet colours, as make_store_icons.starter draws them.
GEM_CUT = {"tl": (290, 206), "tr": (734, 206), "gl": (112, 412), "gr": (912, 412), "b": (512, 906),
           "g1": (332, 412), "g2": (512, 412), "g3": (692, 412), "m": (512, 206)}
GEM_FACETS = ((("gl", "g1", "b"), "#C321DE"), (("g1", "g2", "b"), "#E23DF2"), (("g2", "g3", "b"), "#B216D2"),
              (("g3", "gr", "b"), "#8A10B6"), (("tl", "gl", "g1"), "#F07BFB"), (("tl", "g1", "m"), "#FFA8FF"),
              (("m", "g1", "g2"), "#F663FB"), (("m", "g2", "g3"), "#F884FD"), (("m", "g3", "tr"), "#E94EF6"),
              (("tr", "g3", "gr"), "#C92ADF"))
GEM_SHINE = ((300, 226), (428, 226), (316, 386), (226, 386))


def load(path):
    spec = importlib.util.spec_from_file_location(os.path.splitext(os.path.basename(path))[0], path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


# ─── Stage 1: the renders (Blender) ──────────────────────────────────────────


def render_layers(out_dir):
    import bpy
    from mathutils import Matrix

    ma = load(os.path.join(GAME, "tools", "models", "make_atlas.py"))  # import_item, setup_cell, the suns; main() is not run
    vox = ma.vox
    os.makedirs(out_dir, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    ma.setup_cell(scene)
    scene.render.resolution_x = scene.render.resolution_y = LAYER
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 64
    rz = Matrix.Rotation(3.141592653589793, 4, "Z")
    report = {}
    for name, (fam, group, az, el) in ITEMS.items():
        man = json.load(open(os.path.join(WEAR, fam, "wear-%s-manifest.json" % fam), encoding="utf-8"))
        obs = ma.import_item(scene, fam, group, man["items"][group])
        if fam == "capes":
            for o in obs:
                o.matrix_world = rz @ o.matrix_world  # its outside, as the atlas's cape cells
        pts = ma.object_points(obs)
        d, q, right, up = vox.view_axes(az, el)
        us = [p.dot(right) for p in pts]
        vs = [p.dot(up) for p in pts]
        span = max(max(us) - min(us), max(vs) - min(vs))
        target = right * ((max(us) + min(us)) / 2) + up * ((max(vs) + min(vs)) / 2)
        vox.get_camera(scene, span / 0.94, d, q, target)
        vox.add_sun(scene, "Key", d + right * -0.7 + up * 0.8, 2.6, angle=24)
        vox.add_sun(scene, "Fill", d + right * 1.1 + up * -0.2, 0.55, angle=40, shadow=False)
        bpy.context.view_layer.update()
        path = os.path.join(out_dir, name + ".png")
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        ma.drop(obs)
        report[name] = {"group": group, "view": [az, el], "sha1": hashlib.sha1(open(path, "rb").read()).hexdigest()}
        print("LAYER %s: %s, %d px, view az %d el %d, sha1 %s" % (name, group, LAYER, az, el, report[name]["sha1"]))
    with open(os.path.join(out_dir, "layers.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(report, f, indent=1)


# ─── Stage 2: the icon (Pillow) ──────────────────────────────────────────────


def compose(layer_dir, preview_dir=None):
    import numpy as np
    from PIL import Image

    si = load(os.path.join(HERE, "make_store_icons.py"))
    ui, N, K = si.ui, si.N, si.K
    with open(os.path.join(layer_dir, "layers.json"), encoding="utf-8") as f:
        made = json.load(f)
    for name, (_fam, group, _az, _el) in ITEMS.items():
        got = hashlib.sha1(open(os.path.join(layer_dir, name + ".png"), "rb").read()).hexdigest()
        if made.get(name, {}).get("group") != group or made[name].get("sha1") != got:
            print("STOPPED: %s.png in %s is not stage 1's render of %s (layers.json); nothing written" % (name, layer_dir, group), flush=True)
            raise SystemExit(2)

    def placed(name, box, tilt):
        """The layer, tilted, its opaque box scaled to box (left, top, height) on the 1024 grid: (rgb 0..255, alpha 0..1)
        at N. Every resample is premultiplied, so no dark fringe."""
        pm = np.asarray(Image.open(os.path.join(layer_dir, name + ".png")).convert("RGBA"), dtype=np.float32) / 255.0
        pm[..., :3] *= pm[..., 3:4]

        def each(fn):
            return np.clip(np.dstack([np.asarray(fn(Image.fromarray(np.ascontiguousarray(pm[..., i]), mode="F")), dtype=np.float32)
                                      for i in range(4)]), 0, 1)

        if tilt:
            pm = each(lambda ch: ch.rotate(tilt, Image.BICUBIC, expand=True))
        ys, xs = np.nonzero(pm[..., 3] > 1 / 255.0)
        pm = pm[ys.min() : ys.max() + 1, xs.min() : xs.max() + 1]
        left, top, height = box
        h = int(round(height * K))
        w = int(round(pm.shape[1] * h / pm.shape[0]))
        pm = each(lambda ch: ch.resize((w, h), Image.LANCZOS))
        rgb = np.zeros((N, N, 3), dtype=np.float32)
        al = np.zeros((N, N), dtype=np.float32)
        x0, y0 = int(round(left * K)), int(round(top * K))
        al[y0 : y0 + h, x0 : x0 + w] = pm[..., 3]
        rgb[y0 : y0 + h, x0 : x0 + w] = pm[..., :3] / np.maximum(pm[..., 3:4], 1e-4) * 255
        return rgb, al, (x0 / K, y0 / K, (x0 + w) / K, (y0 + h) / K)

    def gem_at(ox, oy, scale, tilt):
        """One gem of the pile: (its silhouette, a function giving a facet's mask), on the N grid."""
        t = si.gem_points(scale, ox, oy, tilt)

        def facet(*names):
            return ui.poly_mask(N, N, [(x * K, y * K) for x, y in (t(*GEM_CUT[n] if isinstance(n, str) else n) for n in names)])

        return ui.rounded(facet("tl", "tr", "gr", "b", "gl"), max(3.0, 12 * scale / 0.52) * K), facet

    c, body = si.plate(STOPS)
    cape_rgb, cape_a, cape_box = placed("cape", CAPE_BOX, CAPE_TILT)
    hat_rgb, hat_a, hat_box = placed("hat", HAT_BOX, HAT_TILT)
    gems = [gem_at(*g) for g in GEMS]
    cape_sil = (cape_a > 0.5).astype(np.float32)
    hat_sil = (hat_a > 0.5).astype(np.float32)
    sil = np.maximum(cape_sil, hat_sil)
    for gem_sil, _facet in gems:
        sil = np.maximum(sil, gem_sil)
    outlined = si.lay_outline(c, body, sil, SHADOW)
    c.over(cape_rgb, cape_a)
    c.over(ui.OUTLINE, si.grow(hat_sil, 20) * outlined)  # the hat's own edge where it overlaps the cape, as the Starter's gem
    c.over(hat_rgb, hat_a)
    for gem_sil, facet in gems:  # back to front, each with its own dark edge over what it covers
        c.over(ui.OUTLINE, si.grow(gem_sil, 14) * outlined)
        for names, col in GEM_FACETS:
            c.over(ui.rgb(col), facet(*names) * gem_sil)
        c.over((255, 255, 255), facet(*GEM_SHINE) * gem_sil, 0.6)
    si.sparkles(c, *SPARKLES)
    try:
        si.check_safe("Champion", [si.grow(sil, si.OUTLINE_R)] + [si.star(x, y, r) for x, y, r in SPARKLES])
    except AssertionError as e:  # a subject outside the circle Roblox may crop to
        print("STOPPED: %s; nothing written" % e, flush=True)
        raise SystemExit(2)
    im = si.finish(c, STOPS)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    im.save(OUT, optimize=True)
    px = hashlib.sha1(np.ascontiguousarray(np.asarray(im.convert("RGBA"), dtype=np.uint8)).tobytes()).hexdigest()
    print("CHAMPION ICON %s: %dx%d %s, %d bytes, file sha1 %s, pixel sha1 %s; cape box %s, hat box %s (1024 grid); layers %s" % (
        os.path.relpath(OUT, GAME).replace(os.sep, "/"), im.width, im.height, im.mode, os.path.getsize(OUT),
        hashlib.sha1(open(OUT, "rb").read()).hexdigest(), px,
        tuple(round(v) for v in cape_box), tuple(round(v) for v in hat_box), {k: v["sha1"][:8] for k, v in made.items()}))
    if preview_dir:
        os.makedirs(preview_dir, exist_ok=True)
        sizes = [("square", 150), ("circle", 150), ("square", 64), ("square", 44)]
        width = 16 + 512 + sum(24 + s for _k, s in sizes) + 16
        sheet = Image.new("RGBA", (width, 2 * (512 + 32)), (232, 234, 240, 255))  # a light ground over a dark one
        sheet.alpha_composite(Image.new("RGBA", (width, 512 + 32), (27, 36, 48, 255)), (0, 512 + 32))
        for row in (0, 1):
            y = 16 + row * (512 + 32)
            sheet.alpha_composite(im, (16, y))
            x = 16 + 512
            for kind, size in sizes:
                x += 24
                small = im.resize((size, size), Image.LANCZOS)
                sheet.alpha_composite(si.circle_crop(small) if kind == "circle" else small, (x, y + 256 - size // 2))
                x += size
        path = os.path.join(preview_dir, "champion-icon-contact.png")
        sheet.convert("RGB").save(path, optimize=True)
        print("CONTACT %s: %dx%d, %d bytes" % (path, sheet.width, sheet.height, os.path.getsize(path)))


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
    ap = argparse.ArgumentParser()
    ap.add_argument("--layers", required=True)
    ap.add_argument("--preview")
    args = ap.parse_args(argv)
    if importlib.util.find_spec("bpy") is None:  # stage 2 runs outside Blender
        return compose(args.layers, args.preview)
    return render_layers(args.layers)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except BaseException:  # Blender exits 0 on a traceback: an unexpected stop must fail the run
        import traceback

        traceback.print_exc()
        print("STOPPED: unexpected error (exit 3); see the traceback", flush=True)
        raise SystemExit(3)
