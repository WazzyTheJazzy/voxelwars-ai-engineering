#!/bin/bash
# Rebuild every Group C (vertical) asset, previews, review renders, checks, contact sheet and manifest.
# Prereq (Blender 4.0 on system Python 3.12 lacks numpy for the glTF add-on):
#   python3.12 -m pip install --target /tmp/blender_py312 numpy
set -e
cd "$(dirname "$0")"
rm -f extra_notes.json
for s in build_drop.py build_hazards.py build_decor.py build_cliff.py build_raid.py; do
  blender -b -P $s 2>&1 | grep -E "finalize|Traceback|Error:" | grep -v Draco || true
done
blender -b -P render.py > /tmp/vertical_render.log 2>&1
blender -b -P composite.py >> /tmp/vertical_render.log 2>&1
python3 tools.py check
python3 verify.py
python3 tools.py manifest
python3 tools.py sheet
