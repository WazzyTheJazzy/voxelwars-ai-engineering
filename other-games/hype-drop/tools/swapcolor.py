"""Make an outfit GLB: a processed GLB with its base colour image swapped for another one on the same UV layout.

    python swapcolor.py <base.glb> <colour.glb | colour image> <out.glb> [--size 512]

Phase 3 outfits (report 06 D3): FanRig_B..D reuse FanRig_A's mesh, skin, normal and roughness maps, and only the colour map
changes (a meshy_retexture with enable_original_uv). The colour comes from the retexture's own GLB (its base colour image)
or from an image file. It is resized to --size (Lanczos) and stored as JPEG quality 90. Every other bufferView is copied
byte for byte (glbshrink._repack), so geometry, UVs and the skin never change. The base GLB is never modified.
Run glbcheck.py on the output afterwards. Exit 0 = written, 1 = error.
"""
import argparse
import io
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "shared-assets", "meshy", "tools"))
import glbio as g  # noqa: E402
import glbshrink  # noqa: E402
from PIL import Image  # noqa: E402


def base_colour_image(gltf):
    """Index of the base colour image of the only material."""
    mats = gltf.get("materials", [])
    if len(mats) != 1:
        raise ValueError(f"expected 1 material, found {len(mats)}")
    ti = mats[0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    return gltf["textures"][ti]["source"]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("base")
    ap.add_argument("colour")
    ap.add_argument("out")
    ap.add_argument("--size", type=int, default=512)
    a = ap.parse_args(argv)
    if os.path.abspath(a.out) in (os.path.abspath(a.base), os.path.abspath(a.colour)):
        print("refusing to overwrite an input", file=sys.stderr)
        return 1
    if a.colour.lower().endswith(".glb"):
        cg, cb = g.read_glb(a.colour)
        src = g.open_image(g.image_bytes(cg, cb, base_colour_image(cg)))
    else:
        src = Image.open(a.colour)
    gltf, bin_ = g.read_glb(a.base)
    im = gltf["images"][base_colour_image(gltf)]
    if "bufferView" not in im:
        print("base colour image is not embedded", file=sys.stderr)
        return 1
    buf = io.BytesIO()
    src.convert("RGB").resize((a.size, a.size), Image.Resampling.LANCZOS).save(buf, "JPEG", quality=90)
    im["mimeType"] = "image/jpeg"
    new_bin, _ = glbshrink._repack(gltf, bin_, {im["bufferView"]: buf.getvalue()})
    g.write_glb(a.out, gltf, new_bin)
    print(f"wrote {a.out}: colour {src.size[0]}x{src.size[1]} -> {a.size}x{a.size} JPEG, {len(buf.getvalue())} bytes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
