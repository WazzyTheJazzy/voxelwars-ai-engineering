"""cast.py: the fair's people as character.py specs (palettes, hats, props, faces), merged with landmarks.json, written
to specs.json. Colours are the Meshy textures' own (cast_colours.py), with the growers' shirts kept close to theirs.

    python -P cast.py <landmarks.json> <specs.json>

Face maps: one string per row, top row first, columns as seen from the front. Keys: '.' keep the texture's colour,
's' skin, 'h' hair, E eye, W white, M mouth, P cheek, G glasses; anything else is a palette key. Frame A's head is
6 x 6, frame B's 8 x 8.
"""
import json
import sys

PAINT = ["E", "M", "W", "P"]
FACE_COLOURS = {"E": "#2a1a10", "M": "#7a2e22", "W": "#fff8ec", "P": "#f0928a"}
# Report 203 (199 #4): in the fair's low afternoon sun (ClockTime 16.5, Brightness 2.2) the Bloom (threshold 2) haloed
# the brightest face colours, the eye whites and teeth (W, pure white then) and the palest skins (Theo's #fccdb0).
# The colours shown on a face stay at or below these relative luminances (linear sRGB, 0..1). The skin, most of the
# face, drops to 0.55 (the six palest; the other four are darker already). The whites (now a warm white) drop to
# 0.69, one OKLab lightness step (0.06, the voxel README's shade() step) above the capped skin: lower and they read as
# grey patches, not whites. Snapping still uses each texture's own skin colour (palette); only the colour written to
# the model moves (palette_out).
FACE_CAPS = {"skin": 0.55, "W": 0.69}


def _lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def _gam(c):
    c = min(max(c, 0.0), 1.0)
    return c * 12.92 if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055


def luminance(hexc):
    r, g, b = (_lin(int(hexc[i:i + 2], 16) / 255) for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _oklab(hexc):
    r, g, b = (_lin(int(hexc[i:i + 2], 16) / 255) for i in (1, 3, 5))
    l_ = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m_ = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s_ = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return (0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
            1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
            0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_)


def _hex(L, a, b):
    l_ = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
    m_ = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
    s_ = (L - 0.0894841775 * a - 1.2914855480 * b) ** 3
    r = 4.0767416621 * l_ - 3.3077115913 * m_ + 0.2309699292 * s_
    g = -1.2684380046 * l_ + 2.6097574011 * m_ - 0.3413193965 * s_
    bb = -0.0041960863 * l_ - 0.7034186147 * m_ + 1.7076147010 * s_
    return "#" + "".join(f"{round(_gam(v) * 255):02x}" for v in (r, g, bb))


def cap_luminance(hexc, limit):
    """The colour, darkened along OKLab lightness (hue and chroma kept) until its luminance is at most limit."""
    if luminance(hexc) <= limit:
        return hexc
    L, a, b = _oklab(hexc)
    lo, hi = 0.0, 1.0
    for _ in range(40):
        mid = (lo + hi) / 2
        if luminance(_hex(L * mid, a, b)) > limit:
            hi = mid
        else:
            lo = mid
    return _hex(L * lo, a, b)


def bell():
    c = [[0, -1, 0, "N"]]
    for y, r in ((-2, 1), (-3, 2)):
        for x in range(-r, r):
            for z in range(-r, r):
                if r == 2 and abs(x + 0.5) > 1 and abs(z + 0.5) > 1:
                    continue
                c.append([x, y, z, "g"])
    c.append([-1, -4, -1, "N"])
    return c


def sack():
    c = [[0, -1, 0, "d"], [-1, -1, 0, "d"]]
    for y in (-2, -3, -4):
        for x in (-2, -1, 0, 1):
            for z in (-2, -1, 0, 1):
                if y == -2 and (x in (-2, 1) or z in (-2, 1)):
                    continue
                c.append([x, y, z, "q"])
    return c


def mug():
    c = []
    for y in (-1, -2):
        for x in (-1, 0):
            for z in (-1, 0):
                c.append([x, y, z, "u" if y == -2 else "w"])
    c += [[1, -1, 0, "u"], [1, -2, 0, "u"]]
    return c


def can():
    c = []
    for y in (-2, -3, -4):
        for x in (-1, 0, 1):
            for z in (-1, 0):
                c.append([x, y, z, "v"])
    c += [[0, -1, -1, "v"], [0, -1, 0, "v"]]                        # the handle under the hand
    c += [[0, -3, -2, "x"], [0, -3, -3, "x"], [0, -2, -3, "x"], [0, -2, -4, "x"]]  # the spout, forward and up
    return c


def clipboard():
    c = []
    for y in (-1, -2, -3, -4):
        for z in (-1, 0, 1):
            c.append([0, y, z, "j" if y < -1 else "j"])
            c.append([1, y, z, "k" if (y < -1 and z != 1) else "j"])
    c.append([1, -1, 0, "x"])
    return c


def notebook():
    c = []
    for y in (-1, -2, -3):
        for z in (-1, 0):
            c.append([0, y, z, "n"])
            c.append([1, y, z, "k" if y > -3 else "n"])
    return c


def basket():
    c = []
    for y in (-3, -4):
        for x in (-1, 0, 1):
            for z in (-1, 0):
                c.append([x, y, z, "q" if (x + y) % 2 else "d"])
    c += [[-1, -2, 0, "d"], [1, -2, 0, "d"], [-1, -1, 0, "d"], [0, -1, 0, "d"], [1, -1, 0, "d"]]
    c += [[0, -2, -1, "r"], [-1, -2, -1, "k"]]  # a cloth peeking out
    return c


def pinwheel():
    c = [[1, y, 0, "d"] for y in range(0, 5)]
    for (x, y, k) in ((0, 5, "r"), (1, 5, "y"), (2, 5, "v"), (0, 6, "u"), (1, 6, "w"), (2, 6, "r"), (0, 4, "y"),
                      (2, 4, "u")):
        c.append([x, y, -1, k])
    return c


def ukulele():
    """On the back of the upper torso, from its bottom centre: the body low on the left, the neck up to the right."""
    c = []
    for y in (0, 1, 2):
        for x in (-3, -2, -1):
            c.append([x, y, 2, "o" if not (x == -2 and y == 1) else "N"])
    for i, (x, y) in enumerate(((0, 3), (1, 4), (2, 5))):
        c.append([x - 1, y, 2, "d"])
    c.append([1, 6, 2, "d"])
    return c


CAST = {
    "Hattie": {
        "meshy": "01a15f6d-4e9a-7763-8bd4-ce9ba99737b7",
        "palette": {"S": "#f6c1a2", "H": "#a3460f", "Y": "#e7bb73", "R": "#b3202a", "C": "#f7efcf", "K": "#674731",
                    "B": "#5e2b0f", "N": "#2a0f08", "g": "#d9a21b"},
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": {"type": "boater", "brim": 2, "crown": 2, "keys": {"brim": "Y", "crown": "Y", "band": "R"}},
        "halloween": {"type": "starry", "brim": 2, "keys": {"brim": "v", "crown": "v", "star": "y"}},
        "props": [{"attach": "RightHand", "cells": bell()}],
        "face": {"A": ["hhhhhh", "hsssss", "sEssEs", "PssssP", "sMWWMs", "ssMMss"],
                 "B": ["hhhhhhhh", "hhhsssss", "hsssssss", "sEEssEEs", "sEWssEWs", "PPssssPP", "ssMWWMss", "sssMMsss"]},
    },
    "Pip": {
        "meshy": "01a15f6d-51ce-770c-923f-5a962a7034a0",
        "palette": {"S": "#f7bc9f", "H": "#b05a19", "Y": "#dbb26d", "D": "#5c2a14", "A": "#568051", "C": "#f8f1d7",
                    "T": "#522817", "B": "#6b381c", "N": "#260d08", "F": "#d68a62", "q": "#b08a5a", "d": "#6e4527"},
        "paint_only": ["F", "q", "d"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": {"type": "straw", "brim": 2, "crown": 2, "keys": {"brim": "Y", "crown": "Y", "band": "D"}},
        "halloween": {"type": "straw", "brim": 3, "crown": 3, "ragged": True, "keys": {"brim": "Y", "crown": "Y", "band": "u"}},
        "props": [{"attach": "RightHand", "cells": sack()}],
        "face": {"A": ["hhhhhh", "hhsshh", "sEssEs", "sFssFs", "sMWWMs", "ssMMss"],
                 "B": ["hhhhhhhh", "hhsshhsh", "hsssssss", "sEEssEEs", "sEWssEWs", "sFsssFss", "ssMWWMss", "sssMMsss"]},
    },
    "Theo": {
        "meshy": "01a15f6d-5528-7131-8181-9a76866f1afa",
        "palette": {"S": "#fccdb0", "H": "#7c491d", "O": "#6f8f3a", "L": "#a3b27a", "T": "#3a2917", "K": "#130908",
                    "Y": "#f1d620", "B": "#2e1e19", "G": "#b08a4a", "j": "#8f6345", "k": "#f3ecd6", "x": "#9aa0a6"},
        "paint_only": ["G", "j", "k", "x"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "K",
        "mirror": {"LeftUpperArm": "RightUpperArm", "LeftLowerArm": "RightLowerArm"},
        "hat": {"type": "flatcap", "peak": 2, "keys": {"crown": "O", "peak": "O"}},
        "halloween": {"type": "pumpkin", "keys": {"crown": "u", "stem": "x", "rib": "z"}},
        "props": [{"attach": "LeftHand", "cells": clipboard()}],
        "face": {"A": ["hhhhhh", "hhhhsh", "GEGGEG", "PssssP", "sMWWMs", "ssMMss"],
                 "B": ["hhhhhhhh", "hhhhhssh", "hsssssss", "GEEGGEEG", "GEWGGEWG", "PssssssP", "sMWWWWMs", "ssMMMMss"]},
    },
    "Fern": {
        "meshy": "01a15f6e-faad-76ac-b920-b9a1b546d311",
        "palette": {"S": "#855741", "H": "#1a1414", "U": "#c8653a", "C": "#f4e6cd", "T": "#2b1710", "o": "#a46b42",
                    "B": "#683e27", "N": "#2d1910", "d": "#5a3a24"},
        "paint_only": ["o", "d"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": {"type": "beanie", "down": 2, "keys": {"crown": "U", "band": "C", "pom": "C"}},
        "halloween": {"type": "ears", "keys": {"band": "u", "ear": "u", "inner": "p"}},
        "props": [{"attach": "UpperTorso", "cells": ukulele()}],
        "face": {"A": ["hhhhhh", "hhhhhh", "hEssEh", "hPssPh", "hsMMsh", "hssssh"],
                 "B": ["hhhhhhhh", "hhhhhhhh", "hssssssh", "hEEssEEh", "hssssssh", "hPPssPPh", "hssMMssh", "hssssssh"]},
    },
    "Mabel": {
        "meshy": "01a15e-fdcd (01a15f6e-fdcd-76ac-9cff-02368c96ef1d)",
        "palette": {"S": "#b07f58", "H": "#9a9ea1", "Y": "#d9b84a", "Q": "#34432f", "K": "#4a2f1f", "B": "#472817",
                    "N": "#291d16", "R": "#3f5fa8", "G": "#c9a46a"},
        "paint_only": ["G"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "mirror": {"LeftUpperArm": "RightUpperArm", "LeftLowerArm": "RightLowerArm"},
        "hat": {"type": "bun", "back": 0, "r": 1, "keys": {"crown": "H"}},
        "halloween": {"type": "starry", "brim": 2, "keys": {"brim": "u", "crown": "u", "star": "y"}},
        "face": {"A": ["hhhhhh", "hsssss", "GEGGEG", "PssssP", "sMMMMs", "ssssss"],
                 "B": ["hhhhhhhh", "hhssssss", "hsssssss", "GEEGGEEG", "GEWGGEWG", "PssssssP", "ssMMMMss", "ssssssss"]},
    },
    "Bert": {
        "meshy": "01a15f6f-0105-72b5-a264-b93c1dd076a1",
        "palette": {"S": "#e2a576", "H": "#abacae", "U": "#366695", "T": "#c9a46a", "D": "#6b4a2e", "K": "#6d4a2f",
                    "B": "#6e4621", "N": "#382214", "u": "#4a6fa5", "w": "#f3e3c3"},
        "paint_only": ["u", "w"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": {"type": "flatcap", "peak": 2, "keys": {"crown": "U", "peak": "U"}},
        "halloween": {"type": "ears", "keys": {"band": "y", "ear": "y", "inner": "p"}},
        "props": [{"attach": "RightHand", "cells": mug()}],
        "face": {"A": ["hhhhhh", "hsssss", "sEssEs", "PhhhhP", "sshhss", "ssssss"],
                 "B": ["hhhhhhhh", "hsssssss", "hsssssss", "sEEssEEs", "ssssssss", "PhhhhhhP",
                       "sshMMhss", "ssssssss"]},
    },
    "Rosie": {
        "meshy": "01a15f6f-e435-7558-99ce-751b2a684776",
        "palette": {"S": "#f9c9ac", "H": "#d0915f", "C": "#faedd1", "R": "#e3699b", "Q": "#e3699b", "q": "#f6cbde",
                    "D": "#5e768a", "B": "#533420", "N": "#2d1a0e", "v": "#5c9a3c", "x": "#3f7d3a"},
        "paint_only": ["v", "x"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": {"type": "sun", "brim": 3, "crown": 2, "keys": {"brim": "C", "crown": "C", "band": "R"}},
        "halloween": {"type": "starry", "brim": 2, "keys": {"brim": "R", "crown": "R", "star": "y"}},
        "props": [{"attach": "RightHand", "cells": can()}],
        "face": {"A": ["hhhhhh", "hsssss", "sEssEs", "PssssP", "sMMMMs", "ssssss"],
                 "B": ["hhhhhhhh", "hsssssss", "hsssssss", "sEEssEEs", "sEWssEWs", "PPssssPP", "ssMMMMss", "ssssssss"]},
    },
    "Board": {
        "meshy": "01a15f6f-e77b-7012-9841-af244cabe998",
        "palette": {"S": "#fac79e", "H": "#603b27", "J": "#63737e", "R": "#902227", "C": "#f5e1c3", "K": "#835b36",
                    "B": "#6f442c", "N": "#392111", "n": "#c8473a", "k": "#f3ecd6"},
        "paint_only": ["n", "k"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": None,
        "halloween": {"type": "ears", "keys": {"band": "v", "ear": "v", "inner": "p"}},
        "props": [{"attach": "RightHand", "cells": notebook()}],
        "face": {"A": ["ssssss", "ssssss", "sEssEs", "hssssh", "hhMMhh", "hhhhhh"],
                 "B": ["ssssssss", "ssssssss", "ssssssss", "sEEssEEs", "sEWssEWs", "hssssssh", "hhhMMhhh", "hhhhhhhh"]},
    },
    "Parent": {
        "meshy": "01a15f6f-ea83-7279-a751-18e101c82725",
        "palette": {"S": "#e0a973", "H": "#3a1410", "V": "#6a2256", "O": "#bb4922", "D": "#2a1418",
                    "K": "#42434e", "B": "#5f3c24", "N": "#30170b", "q": "#c99a5a", "d": "#a8783e", "r": "#c8473a",
                    "k": "#f3ecd6"},
        "paint_only": ["q", "d", "r", "k"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "B", "sole_key": "N",
        "hat": {"type": "beret", "tilt": 1, "keys": {"crown": "V", "button": "g"}},
        "halloween": {"type": "starry", "brim": 2, "keys": {"brim": "x", "crown": "x", "star": "y"}},
        "props": [{"attach": "RightHand", "cells": basket()}],
        "face": {"A": ["hhhhhh", "hhsssh", "hEssEh", "hPssPh", "hsMMsh", "hssssh"],
                 "B": ["hhhhhhhh", "hhhsssss", "hsssssss", "hEEssEEh", "hEWssEWh", "hPssssPh", "hssMMssh", "hssssssh"]},
    },
    "Child": {
        "meshy": "01a15f6f-ed97-73b9-82eb-7cd842a41651",
        "child": True,
        "palette": {"S": "#f6c3aa", "H": "#67220b", "T": "#14797b", "C": "#fdf9dd", "Y": "#f8d20d", "L": "#256995",
                    "l": "#71a9d4", "R": "#d50810", "N": "#9e0b0d", "d": "#8a5a35", "r": "#c8473a", "y": "#f2c230",
                    "v": "#3fa7a0", "u": "#4f7fc4", "w": "#ffffff"},
        "paint_only": ["d", "r", "y", "v", "u", "w"],
        "skin": "S", "hair": "H", "hand_key": "S", "boot_key": "R", "sole_key": "N",
        "hat": {"type": "beanie", "down": 2, "keys": {"crown": "T", "band": "C", "pom": "C"}},
        "halloween": {"type": "pumpkin", "keys": {"crown": "u", "stem": "x", "rib": "z"}},
        "props": [{"attach": "RightHand", "cells": pinwheel()}],
        "face": {"A": ["hhhhhh", "hhhhhh", "sEssEs", "PssssP", "sMWWMs", "ssMMss"],
                 "B": ["hhhhhhhh", "hhhhhhhh", "hsssssss", "sEEssEEs", "sEWssEWs", "PPssssPP", "ssMWWMss", "sssMMsss"]},
    },
}

# Texture shades that mean a kept colour (the growers' shirts stay exactly Content.FairFolk's shirtHex, which Drop 5's
# racers read), and per-region key lists so a shade never lands on the wrong garment.
EXTRA = {
    "Fern": {"aliases": {"U": ["#a1491f", "#9f461c", "#a24a20", "#9e471d"]},
             "region_keys": {"UpperTorso": "UHC", "LowerTorso": "UTC", "UpperArm": "UH", "LowerArm": "US"}},
    "Theo": {"aliases": {"O": ["#75733a", "#76753c", "#77773b"], "L": ["#a09b73", "#a8a67c", "#95936e"]}},
    "Mabel": {"aliases": {"Y": ["#d7993a", "#dda143", "#d39639", "#db9c3d"], "H": ["#7c7f82", "#606366"]},
              "region_keys": {"UpperTorso": "YQR", "LowerTorso": "YKQ"}},
    "Rosie": {"aliases": {"Q": ["#e799b4", "#eda1ba", "#d46288", "#e0819b"]}},
    "Bert": {"aliases": {"T": ["#d1b794", "#d4b790", "#d3b791", "#cdb592"]}},
}

# Halloween and shared keys every spec may use
SHARED = {"v": "#6a3d9a", "y": "#f2c230", "u": "#e07a14", "p": "#f2a7b0", "x": "#3f7d3a", "z": "#c0570d",
          "g": "#d9a21b"}


def main():
    with open(sys.argv[1], encoding="utf-8") as f:
        lms = json.load(f)
    import os
    faces_path = os.path.join(os.path.dirname(os.path.abspath(sys.argv[1])), "faces.json")
    if os.path.exists(faces_path):
        with open(faces_path, encoding="utf-8") as f:
            for name, fc in json.load(f).items():
                CAST[name]["face"] = fc
    specs = {}
    for name, c in CAST.items():
        spec = dict(c)
        pal = dict(FACE_COLOURS)
        for k, v in SHARED.items():
            pal.setdefault(k, v)
        pal.update(c["palette"])
        spec["palette"] = pal
        own = set(c["palette"]) - set(c.get("paint_only", []))
        spec["paint_only"] = sorted(set(pal) - own)
        spec["landmarks"] = lms[name]
        extra = EXTRA.get(name, {})
        spec["aliases"] = extra.get("aliases", {})
        spec["region_keys"] = {"Head": c["skin"] + c["hair"], **extra.get("region_keys", {})}
        spec["face"] = {f: {"rows": rows} for f, rows in c["face"].items()}
        if spec.get("hat") is None:
            spec.pop("hat", None)
        out = {}
        for key, limit in ((c["skin"], FACE_CAPS["skin"]), ("W", FACE_CAPS["W"])):
            capped = cap_luminance(pal[key], limit)
            if capped != pal[key]:
                out[key] = capped
        spec["palette_out"] = out
        specs[name] = spec
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
        json.dump(specs, f, indent=1)
    print("wrote", sys.argv[2], len(specs), "characters")


if __name__ == "__main__":
    main()
