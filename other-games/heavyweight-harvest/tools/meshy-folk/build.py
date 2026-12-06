"""build.py: rebuild the fair's people (models/giant-pumpkin/meshy-folk) from their Meshy GLBs.

    python -P build.py <folder with the GLBs> [--blender <blender.exe>] [--work <folder>] [--only Hattie,Pip]
           [--no-bake] [--out <models folder>]

--out writes the models somewhere other than models/giant-pumpkin/meshy-folk (to compare a rebuild first).

1. bake_character.py in headless Blender: each GLB -> <work>/<Name>.npz (a fine voxel grid with the texture's colour
   on every surface voxel) and <work>/<Name>_raw.png (a textured render of Meshy's mesh).
2. character.py: frame A (today's joints, a 2-stud head), frame A with the Halloween hat, and frame B (chibi), with
   cast.py's palettes, hats, props and faces (faces.json) and landmarks.json.
3. Each model is written with its rig under "rig" (pivot, parent and joint per part), so a reader of *.json parts
   (d5-17, voxlib) never meets a rig-only file. marmalade.py writes the cat: sitting (Marmalade, Drop 4.1.3) and
   walking (Marmalade_Walk, report 206).
4. d5-17's overlap, z-fight and floater check on the folder.

Run it from anywhere; paths are found from this file. The GLBs are Meshy's output and stay outside git (README.md
lists each one's task id).
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
VOXEL = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
MODELS = os.path.join(VOXEL, "models", "giant-pumpkin", "meshy-folk")
D517 = os.path.abspath(os.path.join(VOXEL, "..", "..", "games", "giant-pumpkin", "world", "d5-17-voxel-models.mjs"))
NAMES = ["Hattie", "Pip", "Fern", "Theo", "Mabel", "Board", "Rosie", "Bert", "Parent", "Child"]
sys.path.insert(0, HERE)


def arg(flag, default=None):
    return sys.argv[sys.argv.index(flag) + 1] if flag in sys.argv else default


def main():
    glbs = sys.argv[1]
    blender = arg("--blender", os.environ.get("BLENDER", r"C:/Program Files/Blender Foundation/Blender 5.1/blender.exe"))
    work = arg("--work", os.path.join(os.environ.get("TEMP", "/tmp"), "meshy-folk-work"))
    only = arg("--only")
    names = only.split(",") if only else NAMES
    models = os.path.abspath(arg("--out", MODELS))
    os.makedirs(work, exist_ok=True)
    os.makedirs(models, exist_ok=True)
    if "--no-bake" not in sys.argv:
        for name in names + ["Marmalade"]:
            glb = os.path.join(glbs, name + ".glb")
            if not os.path.exists(glb):
                print("missing", glb)
                continue
            r = subprocess.run([blender, "--background", "--factory-startup", "--python",
                                os.path.join(HERE, "bake_character.py"), "--", glb, os.path.join(work, name + ".npz"),
                                os.path.join(work, name + "_raw.png")], capture_output=True, text=True)
            print("bake", name, "exit", r.returncode)
    # the specs: cast.py merges landmarks.json and faces.json
    specs_path = os.path.join(work, "cast_specs.json")
    subprocess.run([sys.executable, "-P", os.path.join(HERE, "cast.py"), os.path.join(HERE, "landmarks.json"),
                    specs_path], check=True)
    import character as C
    from frames import FRAMES
    with open(specs_path, encoding="utf-8") as f:
        specs = json.load(f)
    for name in names:
        spec = specs[name]
        src = C.Source(os.path.join(work, name + ".npz"), spec)
        for frame, out, hat in (("A2", f"{name}_A", None), ("A2", f"{name}_A_Halloween", spec.get("halloween")),
                                ("B", f"{name}_B", None)):
            if out.endswith("Halloween") and not hat:
                continue
            C.make(src, spec, frame, out, work, hat_override=hat)
            mp = os.path.join(work, out + ".json")
            with open(mp, encoding="utf-8") as f:
                m = json.load(f)
            with open(mp.replace(".json", ".rig.json"), encoding="utf-8") as f:
                m["rig"] = json.load(f)
            if m["rig"].get("frame") == "A2":
                m["rig"]["frame"] = "A"
            with open(os.path.join(models, out + ".json"), "w", encoding="utf-8", newline="\n") as f:
                json.dump(m, f, indent=1)
    _ = FRAMES
    subprocess.run([sys.executable, "-P", os.path.join(HERE, "marmalade.py"), os.path.join(models, "Marmalade.json")],
                   check=True)
    # report 206: the walking Marmalade (Drop 4.1.4), eight parts with its rig
    subprocess.run([sys.executable, "-P", os.path.join(HERE, "marmalade.py"), "--walk",
                    os.path.join(models, "Marmalade_Walk.json")], check=True)
    subprocess.run(["node", D517, models])


if __name__ == "__main__":
    main()
