"""Slice 8a proof: a make_gear.py source reproduces the gear byte for byte (piece digests, both sheets' pixel and file sha1).

Run headless, once for each source, then compare the two JSON files (or one against the committed manifest):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/kit/proof_gear.py -- \\
      --src <make_gear.py to test> --out <result.json> --png-dir <folder for the two sheets>

The source is executed with __file__ = tools/models/make_gear.py (its paths and make_atlas import resolve as in a real run)
and __name__ != "__main__" (its main() never runs). The harness then runs main()'s own sequence up to the sheets: check 16
on a first build, scene A (make_atlas's rig, the Poser, the card views, check 15), a second build, then per class the
layout, raster, edge maps, AO bake, paint and dilation, the 0..255 rounding, the pixel sha1, the manifest rows, checks 2
and 3, and the PNG written with the source's own save_png to --png-dir (never art/gear). Nothing under art/ is written:
the frozen-file hashes are taken before and after and the run fails if one changed.

--compare <manifest.json> [--uploaded <uploaded-gear.json>] also checks the result against a committed manifest (every
row's digest, tris, size, centre) and the uploaded sheets' sha1 and fileSha1.
"""
import hashlib
import json
import math
import os
import sys

import bpy
import numpy as np

sys.dont_write_bytecode = True
KIT = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(KIT, "..", ".."))
GEAR_PATH = os.path.join(GAME, "tools", "models", "make_gear.py")


def args():
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    out = {}
    i = 0
    while i < len(a):
        out[a[i].lstrip("-")] = a[i + 1]
        i += 2
    return out


def sha1_file(path):
    h = hashlib.sha1()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


WATCHED = ("art/gear", "art/icons", "art/kit")  # what make_gear, make_atlas and the kit recipes can write (other sessions edit art/anim)


def art_hashes():
    out = {}
    for root, _dirs, files in (w for d in WATCHED for w in os.walk(os.path.join(GAME, d))):
        for n in files:
            p = os.path.join(root, n)
            out[os.path.relpath(p, GAME).replace("\\", "/")] = (os.path.getsize(p), os.path.getmtime(p))
    return out


def run(src_path, png_dir):
    ns = {"__name__": "gear_under_proof", "__file__": GEAR_PATH}
    code = compile(open(src_path, encoding="utf-8").read(), GEAR_PATH, "exec")
    exec(code, ns)
    g = ns.get
    c16 = g("check_clean")(g("build_all")())
    inv = g("parse_inputs")()
    _px, rig_parts = g("parse_rig")()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    atlas_mod = g("import_module")("make_atlas_for_gear", os.path.join(g("HERE"), "make_atlas.py"))
    poser = g("Poser")(atlas_mod, scene, rig_parts)
    pc = inv["portrait"]
    yaw = math.radians(pc["Yaw"])
    cam = (math.sin(yaw) * pc["Distance"], pc["Height"] + 3.25, -math.cos(yaw) * pc["Distance"])
    CLASS_ORDER, GEAR, CELL, SHEET_W, CLASS_SHEET, HALVES = (g(k) for k in ("CLASS_ORDER", "GEAR", "CELL", "SHEET_W", "CLASS_SHEET", "HALVES"))
    views = {c: (poser.pose(g("card_clip")(inv, c), 0), cam) for c in CLASS_ORDER}
    poser.pose(None)
    c15 = g("card_clip_check")(poser, inv)
    pieces = g("build_all")()
    sheets = {1: np.zeros((SHEET_W, SHEET_W, 3)), 2: np.zeros((SHEET_W, SHEET_W, 3))}
    layouts, card_faces = {}, {}
    log = lambda *a: print(*a, flush=True)  # noqa: E731
    for cls in CLASS_ORDER:
        ps = [pieces[gg[0]] for gg in GEAR if g("class_of")(gg[0]) == cls]
        rec, _charts, sw_uv = g("layout_class")(cls, ps, HALVES, log=log, view=views[cls])
        for i, P in enumerate(ps):
            P._pi = i
        R = g("raster_cell")(cls, ps)
        flags = {P.key: g("edge_flags")(P, HALVES[P.part]) for P in ps}
        D, AL, ST, VX = g("edge_maps")(R, ps, flags)
        occ = g("bake_ao")(R, ps, HALVES)
        col, valid, maps = g("paint_cell")(cls, ps, R, D, AL, ST, VX, occ, rec["pxPerStud"], sw_uv)
        for P in ps:
            g("paint_stats_piece")(P, cls, col, R, maps, occ)
            card_faces[P.key] = {fi for fi in range(len(P.f)) if fi not in P.hidden and g("card_facing")(P, views[cls], fi)}
        col = g("dilate")(col, valid, g("DILATE_PX"))
        sh, cx, cy = CLASS_SHEET[cls]
        sheets[sh][cy : cy + CELL, cx : cx + CELL] = col
        layouts[cls] = rec
    sheets = {k: np.round(np.clip(v, 0, 1) * 255) / 255 for k, v in sheets.items()}
    pix = {k: g("pixels_sha")(sheets[k]) for k in sheets}
    rows = []
    for key, slot, part, off, box, centre, target, hair, fn in GEAR:
        P = pieces[key]
        lo, hi = g("bounds")(g("seat_verts")(P))
        size, cen = (hi - lo), (hi + lo) / 2
        rows.append({"key": key, "tris": P.tris, "digest": g("piece_digest")(P), "size": [round(float(v), 4) for v in size],
                     "centre": [round(float(v), 4) + 0.0 for v in cen], "sheet": P.sheet})
    tex = g("check_texels")(pieces, card_faces)
    c3 = g("check_weld")(pieces)
    os.makedirs(png_dir, exist_ok=True)
    files = {}
    for k in (1, 2):
        p = os.path.join(png_dir, "gear_atlas_%d.png" % k)
        g("save_png")(sheets[k], p)
        files[k] = sha1_file(p)
        if g("pixels_sha")(g("load_png")(p)[..., :3]) != pix[k]:
            raise RuntimeError("sheet %d on disk does not hold the painted pixels" % k)
    digest_all = hashlib.sha1(("".join(r["digest"] for r in rows) + pix[1] + pix[2]).encode()).hexdigest()
    return {"source": src_path, "sourceSha1": sha1_file(src_path), "digestAll": digest_all, "rows": rows,
            "sheets": {str(k): {"pixelSha1": pix[k], "fileSha1": files[k]} for k in (1, 2)},
            "layouts": layouts, "check16": c16, "check15": c15, "check2Texels": tex, "check3Weld": c3}


def compare(res, manifest_path, uploaded_path):
    m = json.load(open(manifest_path, encoding="utf-8"))
    fails = []
    want = {r["key"]: r for r in m["pieces"]}
    for r in res["rows"]:
        w = want.get(r["key"])
        if not w:
            fails.append("%s: not in the manifest" % r["key"])
            continue
        for k in ("digest", "tris", "size", "centre", "sheet"):
            if r[k] != w[k]:
                fails.append("%s %s: %s vs manifest %s" % (r["key"], k, r[k], w[k]))
    if len(res["rows"]) != len(m["pieces"]):
        fails.append("rows %d vs manifest %d" % (len(res["rows"]), len(m["pieces"])))
    if res["digestAll"] != m["digestAll"]:
        fails.append("digestAll %s vs manifest %s" % (res["digestAll"], m["digestAll"]))
    for k in ("1", "2"):
        for f in ("pixelSha1", "fileSha1"):
            if res["sheets"][k][f] != m["sheets"][k][f]:
                fails.append("sheet %s %s: %s vs manifest %s" % (k, f, res["sheets"][k][f], m["sheets"][k][f]))
    if uploaded_path:
        up = json.load(open(uploaded_path, encoding="utf-8"))
        for k, n in (("1", "GearAtlas1"), ("2", "GearAtlas2")):
            if res["sheets"][k]["pixelSha1"] != up[n]["sha1"]:
                fails.append("sheet %s pixel sha1 %s vs uploaded %s" % (k, res["sheets"][k]["pixelSha1"], up[n]["sha1"]))
            if res["sheets"][k]["fileSha1"] != up[n]["fileSha1"]:
                fails.append("sheet %s file sha1 %s vs uploaded %s" % (k, res["sheets"][k]["fileSha1"], up[n]["fileSha1"]))
    return fails


def main():
    a = args()
    before = art_hashes()
    res = run(a["src"], a["png-dir"])
    after = art_hashes()
    changed = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
    res["artChanged"] = changed
    if "compare" in a:
        res["compare"] = {"manifest": a["compare"], "uploaded": a.get("uploaded"), "fails": compare(res, a["compare"], a.get("uploaded"))}
    with open(a["out"], "w", encoding="utf-8", newline="\n") as f:
        json.dump(res, f, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else (sorted(o) if isinstance(o, set) else str(o)))
    print("PROOF", a["src"], "digestAll", res["digestAll"], "sheets", res["sheets"], "art changed", changed,
          "compare fails", (res.get("compare") or {}).get("fails"), flush=True)
    if changed or (res.get("compare") and res["compare"]["fails"]):
        raise SystemExit(2)


main()
