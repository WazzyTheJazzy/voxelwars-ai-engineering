#!/bin/bash
# Rebuild every Group D (story) asset, previews, review renders, checks, contact sheet and manifest.
# Prereq (Blender 4.0 on system Python 3.12 lacks numpy for the glTF add-on + the bake combine):
#   python3.12 -m pip install --target /tmp/blender_py312 numpy
# hd.py / lib.py / vparts.py / glbtools.py are copies of assets/vertical/src (HD bake pipeline).
set -e
cd "$(dirname "$0")"
rm -f extra_notes.json
for s in build_debris.py build_meteor_sign.py; do
  blender -b -P $s 2>&1 | grep -E "\[hd\] [A-Z]|Traceback|Error:" | grep -v Draco || true
done
blender -b -P render.py > /tmp/story_render.log 2>&1
blender -b -P composite.py >> /tmp/story_render.log 2>&1
python3 tools.py check
python3 verify.py
python3 tools.py manifest
python3 tools.py sheet
