#!/bin/bash
# Rebuild every Group B asset (HD pass): geometry -> baked textures -> GLB, then previews,
# rod close-ups, Lurker review renders, verification, manifest and the contact sheet.
# Prereq (Blender 4.0 on system Python 3.12 lacks numpy for the glTF add-on):
#   python3.12 -m pip install --target /tmp/blender_py312 numpy
# Single assets:  blender -b -P build_rods.py -- Rod_Oak     (FAST=1 = 256px quick bake for iteration)
set -e
cd "$(dirname "$0")"
for s in build_rods.py build_lurker.py build_nature.py build_aquarium.py build_props.py build_buildings.py; do
  blender -b -P $s 2>&1 | grep -E "finalize|lurker\]|Traceback|Error:|line [0-9]" | grep -v Draco || true
done
blender -b -P render.py > /tmp/world_render.log 2>&1
DETAIL=1 blender -b -P render.py -- Rod_Twig Rod_Oak Rod_Fiberglass Rod_Carbon Rod_Lantern Rod_Abyss >> /tmp/world_render.log 2>&1
blender -b -P composite.py >> /tmp/world_render.log 2>&1
python3 tools.py check
python3 tools.py manifest
python3 tools.py sheet
