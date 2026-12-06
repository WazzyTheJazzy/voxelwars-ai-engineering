"""proof_sheet.py: before and after renders of frame A rigs in the wave and mid-stride, and their faces, on one sheet.

    python -P proof_sheet.py <before models dir> <after models dir> <out dir> [Theo,Hattie,Child]

The wave is the pose fitted to the world-builder's in-play measurements of Roblox's wave (507770239) on Theo (report
203: the four arm-to-head minima of report 199 within 0.02 stud), seen from the waving side with the head and hat
see-through and every arm voxel whose centre is inside them in red. The stride is the pose whose old foot dips 0.185
below the ground, as report 199 measured in the walk, seen from the right over a see-through ground, with every foot
voxel that has a corner more than 0.02 below it in red. The child renders at 0.8, as it is built.
"""
import itertools
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pose_check as PC  # noqa: E402
import rig_render as RR  # noqa: E402

RED = "#e0262b"
ARM_PARTS = ("LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand")


def cells(model, name):
    """A part's built voxels: rig-space cell centres."""
    vs, org = model["voxelSize"], np.array(model["origin"])
    p = next(q for q in model["parts"] if q["name"] == name)
    off = np.array(p["offset"])
    out = []
    for k, x, y, z, sx, sy, sz in p["boxes"]:
        for i, j, l in itertools.product(range(sx), range(sy), range(sz)):
            out.append(org + (off + np.array([x + i, y + j, z + l]) + 0.5) * vs)
    return np.array(out)


def markers(path, pose, scale, kind):
    """Red markers: (clip) the arm voxels whose centre is inside the head or the hat; (dip) the foot voxels with a
    corner more than 0.02 stud below the ground. Returns (boxes for rig_render, count)."""
    m, _ = PC.load(path)
    W = PC.world(m["rig"], pose)
    vs = m["voxelSize"]
    found = []
    if kind == "clip":
        solid = set()
        for name in ("Head", "Hat"):
            if any(p["name"] == name for p in m["parts"]):
                for c in cells(m, name):
                    solid.add(tuple(np.floor(c / vs + 1e-6).astype(int)))
        Rh, th = W["Head"]
        for arm in ARM_PARTS:
            R, t = W[arm]
            for c in cells(m, arm):
                w = R @ c + t
                h = Rh.T @ (w - th)  # back into the head's rest frame (the hat rides on the head)
                if tuple(np.floor(h / vs + 1e-6).astype(int)) in solid:
                    found.append(w)
    else:
        for foot in ("LeftFoot", "RightFoot"):
            R, t = W[foot]
            for c in cells(m, foot):
                corners = np.array([c + vs / 2 * np.array(d) for d in itertools.product((-1, 1), repeat=3)])
                if float((corners @ R.T + t)[:, 1].min()) < -0.02:
                    found.append(R @ c + t)
    half = vs * 0.53 * scale  # a touch bigger than the voxel, so the marker shows outside the part's own faces
    boxes = [{"min": (np.array(w) * scale - half).tolist(), "max": (np.array(w) * scale + half).tolist(),
              "color": RED} for w in found]
    return boxes, len(found)

WAVE = {"LeftShoulder": [["z", -30], ["x", 30], ["y", -30]], "LeftElbow": [["x", 60], ["z", -60]]}
STRIDE = {"RightHip": [["x", 25]], "RightKnee": [["x", -10]], "RightAnkle": [["x", -10]],
          "LeftHip": [["x", -25]], "LeftKnee": [["x", -10]], "LeftAnkle": [["x", -10]],
          "RightShoulder": [["x", -20]], "LeftShoulder": [["x", 20]]}
SCALE = {"Child": 0.8}
CELL = (300, 380)


def render(model, pose, cam, scale, ground, ghost, mark, out):
    boxes, count = markers(model, pose, scale, mark) if mark else ([], None)
    if ground:  # see-through, so a foot below it shows
        boxes.append({"min": [-4, -0.6, -4], "max": [4, 0, 4], "color": "#8fae6a", "alpha": 0.55})
    scene = {"camera": dict(cam, w=CELL[0], h=CELL[1]), "ss": 2, "bg": "#e9e2d3",
             "rigs": [{"model": model, "pos": [0, 0, 0], "yaw": 0, "scale": scale, "pose": pose, "alpha": ghost}],
             "boxes": boxes}
    RR.render(scene, out)
    return Image.open(out).convert("RGB"), count


def views(scale):
    """view: (camera, pose, ground, see-through parts, red markers). The wave is seen from the waving side with the
    head and the hat see-through and the arm voxels inside them in red; the stride from the right, low, with a
    see-through ground and the foot voxels below it in red."""
    s = scale
    return {
        "wave": ({"pos": [-4.6 * s, 6.4 * s, -6.2 * s], "look": [-0.6 * s, 4.4 * s, 0], "fov": 40}, WAVE, False,
                 {"Head": 0.3, "Hat": 0.3}, "clip"),
        "stride": ({"pos": [6.2 * s, 1.1 * s, -1.6 * s], "look": [0, 0.8 * s, -0.2 * s], "fov": 40}, STRIDE, True,
                   {}, "dip"),
        "face": ({"pos": [0, 5.25 * s, -7.0 * s], "look": [0, 5.2 * s, 0], "fov": 30}, {}, False, {}, None),
    }


NOTE = {"clip": "arm voxels in the head: {}", "dip": "foot voxels below ground: {}"}


def main():
    before, after, out = sys.argv[1:4]
    names = (sys.argv[4] if len(sys.argv) > 4 else "Theo,Hattie,Child").split(",")
    os.makedirs(out, exist_ok=True)
    cols = [("wave", "before"), ("wave", "after"), ("stride", "before"), ("stride", "after"),
            ("face", "before"), ("face", "after")]
    pad, head, side = 10, 34, 86
    sheet = Image.new("RGB", (side + len(cols) * (CELL[0] + pad) + pad, head + len(names) * (CELL[1] + pad) + pad),
                      "#f6f1e6")
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("arial.ttf", 17)
    except OSError:
        font = ImageFont.load_default()
    for c, (view, when) in enumerate(cols):
        d.text((side + pad + c * (CELL[0] + pad) + 6, 9), f"{view}, {when}", fill="#3a2917", font=font)
    for r, name in enumerate(names):
        scale = SCALE.get(name, 1.0)
        d.text((8, head + r * (CELL[1] + pad) + CELL[1] // 2 - 8), name, fill="#3a2917", font=font)
        for c, (view, when) in enumerate(cols):
            cam, pose, ground, ghost, mark = views(scale)[view]
            folder = before if when == "before" else after
            img, count = render(os.path.join(folder, f"{name}_A.json"), pose, cam, scale, ground, ghost, mark,
                                os.path.join(out, f"{name}_{view}_{when}.png"))
            x, y = side + pad + c * (CELL[0] + pad), head + r * (CELL[1] + pad)
            sheet.paste(img, (x, y))
            if mark:
                text = NOTE[mark].format(count)
                d.rectangle((x, y + CELL[1] - 26, x + CELL[0], y + CELL[1]), fill="#f6f1e6")
                d.text((x + 6, y + CELL[1] - 23), text, fill=RED if count else "#3a2917", font=font)
                print(f"{name} {view} {when}: {text}")
    path = os.path.join(out, "proof-sheet.png")
    sheet.save(path)
    print(path, sheet.size)


if __name__ == "__main__":
    main()
