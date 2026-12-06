"""marmalade.py: Marmalade the fair cat, hand-built on the 0.25-stud grid from Meshy's concept (a plump ginger tabby,
cream chest, muzzle and paws, a white tail tip, green eyes, a pink nose, a red collar with a gold bell). The front is
-Z (z index 0), as every model here. Two models:

- Marmalade (Drop 4.1.3, what stands in Studio now): sitting, with the tail curled round the front paws. Three parts, so
  the tail can flick and the head can turn: Body, Head, Tail.
- Marmalade_Walk (Drop 4.1.4 "Marmalade's rounds", report 206): the same cat standing, so he can walk, jump and be
  petted. Eight parts: Body, Head, Eyes, Tail and four legs (LegFL, LegFR, LegHL, LegHR), each turning about its own
  pivot. The same head and colours, with the eyes two voxels wide: the Eyes part holds their green top row, so the
  eyes close when that one part takes the fur's colour (UsePartColor), leaving the dark row as the lid line. Its rig
  (pivot, parent, joint per part, in model studs with y 0 at the paws and the origin at the four paws' centre) is
  written into the file under "rig", as character.py does for the people. Built at 0.8 (0.2-stud voxels).

    python -P marmalade.py <out.json>            the sitting cat (Drop 4.1.3)
    python -P marmalade.py --walk <out.json>     the walking cat (report 206)
"""
import json
import sys

PAL = {"O": "#e8862c", "S": "#c0570d", "C": "#f6e3c0", "W": "#ffffff", "G": "#7fc04a", "E": "#2a1a10",
       "N": "#f2a7b0", "R": "#c8473a", "Y": "#f2c230", "I": "#f4b8b8"}


def box(cells, x0, x1, y0, y1, z0, z1, key):
    for x in range(x0, x1):
        for y in range(y0, y1):
            for z in range(z0, z1):
                cells[(x, y, z)] = key


def build():
    body, head, tail = {}, {}, {}
    # the body, sitting: wide at the bottom, narrower at the shoulders (x 0..9, z 1..9)
    box(body, 0, 9, 0, 3, 2, 9, "O")
    box(body, 1, 8, 3, 5, 2, 8, "O")
    box(body, 2, 7, 5, 7, 3, 7, "O")
    # the cream chest and belly at the front, and the front legs and paws
    box(body, 2, 7, 1, 6, 1, 3, "C")
    box(body, 1, 3, 0, 2, 0, 2, "C")
    box(body, 6, 8, 0, 2, 0, 2, "C")
    # tabby stripes on the back and the sides
    for y in (1, 3, 5):
        for x in range(0, 9):
            for z in range(2, 9):
                k = (x, y, z)
                if k in body and body[k] == "O" and (z >= 6 or x in (0, 8)):
                    body[k] = "S"
    # the collar with its bell
    box(body, 2, 7, 6, 7, 3, 7, "R")
    body[(4, 6, 2)] = "Y"
    body[(4, 5, 2)] = "Y"
    # the head: forward over the chest
    box(head, 1, 8, 7, 12, 1, 6, "O")
    box(head, 2, 7, 12, 13, 2, 5, "O")
    for x in range(1, 8):  # stripes on the crown
        if x % 2 == 0:
            head[(x, 12, 3)] = "S" if (x, 12, 3) in head else head.get((x, 12, 3))
            head[(x, 11, 5)] = "S"
    head = {k: v for k, v in head.items() if v}
    # ears with a pink inside
    for (ex, inner) in ((1, 2), (6, 6)):
        box(head, ex, ex + 2, 12, 13, 2, 4, "O")
        head[(ex if ex == 1 else ex + 1, 13, 2)] = "O"
        head[(ex if ex == 1 else ex + 1, 13, 3)] = "O"
        head[(inner, 12, 1)] = "I"
    # the face on the front (z 1): cream muzzle, green eyes with dark pupils, pink nose
    box(head, 3, 6, 7, 9, 0, 1, "C")
    for (x, y, k) in ((2, 10, "G"), (2, 9, "E"), (6, 10, "G"), (6, 9, "E"), (4, 9, "N")):
        head[(x, y, 1 if (x, y, 0) not in head else 0)] = k
        head.pop((x, y, 0), None)
    head[(4, 8, 0)] = "N"
    # the tail: from the back round the right side to the front paws, a white tip
    for z in range(2, 10):
        tail[(9, 0, z)] = "O" if z % 2 else "S"
        tail[(9, 1, z)] = "O"
    for (x, y, z, k) in ((9, 0, 1, "O"), (9, 1, 1, "W"), (9, 0, 0, "W"), (8, 0, 0, "W")):
        tail[(x, y, z)] = k
    tail = {k: v for k, v in tail.items() if k not in body}
    return {"Body": body, "Head": head, "Tail": tail}


# The walking cat (report 206). Cell coordinates: a cell (x, y, z) fills [x, x+1] x [y, y+1] x [z, z+1]; the front is
# z 0. Legs y 0..3, body y 4..7, head y 8..13 with the ears at 13..14 (today's head, one row up). The four paws' centre
# is the model origin: x 4.5 (body x 1..7), z 8.5 (front legs z 5..6, hind legs z 10..11).
WALK_ORIGIN = (4.5, 0.0, 8.5)
WALK_LEGS = {"LegFL": (1, 5), "LegFR": (6, 5), "LegHL": (1, 10), "LegHR": (6, 10)}  # (x0, z0) of each 2 x 2 leg
WALK_PIVOTS = {  # cell-edge points each part turns about
    "Body": (4.5, 4.0, 11.0),   # the hind hips: the sit tips the body up about this line
    "Head": (4.5, 8.0, 5.0),    # the neck: the head's bottom, over the body's front
    "Eyes": (4.5, 8.0, 5.0),    # rigid with the head
    "Tail": (4.5, 7.5, 13.0),   # the tail's root at the back of the body
    "LegFL": (2.0, 4.0, 6.0), "LegFR": (7.0, 4.0, 6.0),  # the shoulders
    "LegHL": (2.0, 4.0, 11.0), "LegHR": (7.0, 4.0, 11.0),  # the hips
}
WALK_JOINTS = {"Body": ("Root", None), "Head": ("Neck", "Body"), "Eyes": (None, "Head"), "Tail": ("Tail", "Body"),
               "LegFL": ("FrontLeft", "Body"), "LegFR": ("FrontRight", "Body"), "LegHL": ("HindLeft", "Body"),
               "LegHR": ("HindRight", "Body")}


def build_walk():
    body, head, eyes, tail = {}, {}, {}, {}
    legs = {name: {} for name in WALK_LEGS}
    # four legs, 2 x 4 x 2, cream paws, a stripe round the top of each hind leg
    for name, (x0, z0) in WALK_LEGS.items():
        box(legs[name], x0, x0 + 2, 1, 4, z0, z0 + 2, "O")
        box(legs[name], x0, x0 + 2, 0, 1, z0, z0 + 2, "C")
        if name.startswith("LegH"):
            box(legs[name], x0, x0 + 2, 3, 4, z0, z0 + 2, "S")
    # the body: 7 wide, 4 tall, 9 long (x 1..7, y 4..7, z 4..12)
    box(body, 1, 8, 4, 8, 4, 13, "O")
    box(body, 2, 7, 4, 7, 4, 5, "C")      # the cream chest on its front
    box(body, 2, 7, 4, 5, 5, 12, "C")     # and the belly, seen in a leap
    for z in (7, 9, 11):                  # tabby stripes over the back and down the sides
        for x in range(1, 8):
            body[(x, 7, z)] = "S"
        for y in (5, 6):
            body[(1, y, z)] = "S"
            body[(7, y, z)] = "S"
    for x in range(1, 8):                 # the collar round the neck
        for z in (4, 5):
            body[(x, 7, z)] = "R"
    body[(4, 6, 3)] = "Y"                 # the gold bell, under the collar, in front of the chest
    for z in range(6, 13):                # a rounder back: the top's two long edges go behind the collar
        body.pop((1, 7, z), None)
        body.pop((7, 7, z), None)
    for x in (2, 6):                      # and the rear top corners, so the rump is round too
        body.pop((x, 7, 12), None)
    # the head: today's (marmalade.build's), one row up, the eyes two voxels wide
    box(head, 1, 8, 8, 13, 1, 6, "O")
    box(head, 2, 7, 13, 14, 2, 5, "O")
    for x in range(1, 8):                 # stripes on the crown
        if x % 2 == 0:
            if (x, 13, 3) in head:
                head[(x, 13, 3)] = "S"
            head[(x, 12, 5)] = "S"
    for (ex, inner) in ((1, 2), (6, 6)):  # ears with a pink inside
        box(head, ex, ex + 2, 13, 14, 2, 4, "O")
        head[(ex if ex == 1 else ex + 1, 14, 2)] = "O"
        head[(ex if ex == 1 else ex + 1, 14, 3)] = "O"
        head[(inner, 13, 1)] = "I"
    box(head, 3, 6, 8, 10, 0, 1, "C")     # the cream muzzle
    head[(4, 9, 0)] = "N"                 # the pink nose, on the muzzle and between the eyes
    head[(4, 10, 1)] = "N"
    for x in (2, 3, 5, 6):                # the eyes: dark row in the head, green row in Eyes
        head[(x, 10, 1)] = "E"
        head.pop((x, 11, 1), None)
        eyes[(x, 11, 1)] = "G"
    # the tail: up from the back of the body, 1 wide and 2 deep, a white tip that curls forward
    for y in range(7, 13):
        k = "S" if y in (8, 10) else "O"
        tail[(4, y, 13)] = k
        tail[(4, y, 14)] = k
    tail[(4, 12, 13)] = "W"
    tail[(4, 12, 14)] = "W"
    tail[(4, 13, 13)] = "W"
    tail[(4, 13, 12)] = "W"
    parts = {"Body": body, "Head": head, "Eyes": eyes, "Tail": tail}
    parts.update(legs)
    return parts


def boxes_of(part):
    """voxelize_mesh.py's greedy merge (the one voxlib.mjs makes), for VoxelBuilder."""
    import os
    import runpy
    import numpy as np
    vm = runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "tools",
                                     "voxelize_mesh.py"), run_name="vm")
    keys = sorted({k for layer in part["layers"] for row in layer for k in row if k != "."})
    sx, sy, sz = part["size"]
    arr = np.zeros((sx, sy, sz), np.int16)
    for y, layer in enumerate(part["layers"]):
        for z, row in enumerate(layer):
            for x, k in enumerate(row):
                if k != ".":
                    arr[x, y, z] = keys.index(k) + 1
    boxes = vm["best_boxes"](arr)
    vm["check_boxes"](arr, boxes)
    return [[keys[b[0] - 1], *[int(v) for v in b[1:]]] for b in boxes]


def parts_out(parts):
    """Each part as t-interactive-voxel/1 layers and boxes, offsets from the cells' common minimum (mn)."""
    allk = [k for p in parts.values() for k in p]
    mn = [min(k[i] for k in allk) for i in range(3)]
    out = []
    for name, cells in parts.items():
        g = [(x - mn[0], y - mn[1], z - mn[2], v) for (x, y, z), v in cells.items()]
        o = [min(c[i] for c in g) for i in range(3)]
        s = [max(c[i] for c in g) - o[i] + 1 for i in range(3)]
        grid = [[["."] * s[0] for _ in range(s[2])] for _ in range(s[1])]
        for x, y, z, v in g:
            grid[y - o[1]][z - o[2]][x - o[0]] = v
        part = {"name": name, "size": s, "offset": o, "layers": [["".join(r) for r in layer] for layer in grid]}
        part["boxes"] = boxes_of(part)
        # the layers the boxes build (report 203, as character.py writes them): d5-17 checks what ships
        built = [[["."] * s[0] for _ in range(s[2])] for _ in range(s[1])]
        for k, x, y, z, sx, sy, sz in part["boxes"]:
            for i in range(sx):
                for j in range(sy):
                    for l in range(sz):
                        built[y + j][z + l][x + i] = k
        part["layers"] = [["".join(r) for r in layer] for layer in built]
        out.append(part)
    return out, mn, allk


def write(parts, path):
    out, mn, allk = parts_out(parts)
    used = sorted({v for p in parts.values() for v in p.values()})
    nx = max(k[0] for k in allk) - mn[0] + 1
    nz = max(k[2] for k in allk) - mn[2] + 1
    m = {"format": "t-interactive-voxel/1", "name": "Marmalade", "game": "giant-pumpkin", "voxelSize": 0.25,
         "origin": [-nx * 0.125, 0, -nz * 0.125], "palette": {k: PAL[k] for k in used},
         "notes": "Marmalade the fair cat, hand-built from Meshy's concept (task 01a15f6d-26d2-7581-9b12-eaefa7399dca) "
                  "on the 0.25-stud grid: Body, Head (turns to look at you) and Tail (flicks). Report 198's board; "
                  "Aiden picked her alive (Drop 4.1.3). Built at 0.8 from the README's contract (Marmalade in "
                  "Studio). The layers are the boxes (report 203).",
         "parts": out}
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(m, f, indent=1)
    built = {p["name"]: sum(b[4] * b[5] * b[6] for b in p["boxes"]) for p in out}
    print(path, sum(built.values()), "voxels built", built, "| before the merge", {k: len(v) for k, v in parts.items()})


def write_walk(parts, path):
    out, mn, _ = parts_out(parts)
    used = sorted({v for p in parts.values() for v in p.values()})
    ox, oy, oz = WALK_ORIGIN
    vs = 0.25

    def studs(c):  # a cell-edge point in model studs (origin at the paws' centre, y 0 at the paws)
        return [round((c[0] - ox) * vs, 4), round((c[1] - oy) * vs, 4), round((c[2] - oz) * vs, 4)]
    rig = {"frame": "cat", "grid": vs, "scale": 0.8,
           "notes": "Model studs: +X the cat's right, -Z his front, y 0 at the paws, the origin at the four paws' "
                    "centre. Build at 0.8: every figure here times 0.8 in Studio.",
           "parts": {name: {"pivot": studs(WALK_PIVOTS[name]), "parent": WALK_JOINTS[name][1],
                            "joint": WALK_JOINTS[name][0]} for name in parts}}
    m = {"format": "t-interactive-voxel/1", "name": "Marmalade_Walk", "game": "giant-pumpkin", "voxelSize": vs,
         "origin": [round((mn[0] - ox) * vs, 4), round((mn[1] - oy) * vs, 4), round((mn[2] - oz) * vs, 4)],
         "palette": {k: PAL[k] for k in used},
         "notes": "Marmalade the fair cat, standing, for Drop 4.1.4 \"Marmalade's rounds\" (report 206): he jumps off "
                  "the seed stall's counter, walks a round, comes back to Pip to be petted and hops back up. The same "
                  "head and colours as the sitting Marmalade (Drop 4.1.3), the eyes two voxels wide. Eight parts that "
                  "turn about their own pivots (the rig below): Body, Head, Eyes (the eyes' green row: it takes the "
                  "fur's colour to close them), Tail, LegFL, LegFR, LegHL, LegHR. Built at 0.8. The layers are the "
                  "boxes (report 203).",
         "parts": out, "rig": rig}
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(m, f, indent=1)
    built = {p["name"]: sum(b[4] * b[5] * b[6] for b in p["boxes"]) for p in out}
    nboxes = {p["name"]: len(p["boxes"]) for p in out}
    print(path, sum(built.values()), "voxels built", built, "| boxes", nboxes, sum(nboxes.values()))


if __name__ == "__main__":
    if sys.argv[1] == "--walk":
        write_walk(build_walk(), sys.argv[2])
    else:
        write(build(), sys.argv[1])
