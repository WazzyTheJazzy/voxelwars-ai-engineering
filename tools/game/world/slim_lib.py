#!/usr/bin/env python3
"""slim_lib.py: writes a comment-free, trimmed copy of world/50_v2_lib.luau (only what V2.verifyTown and the art pass need) to the path
given as argv[1] (default: stdout size only). The art pass sends this copy to execute_luau, because the MCP payload is small and the
full lib is 60 KB. Usage: python -I tools/world/slim_lib.py <out.luau>"""
import re, sys, os
src = open(os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "world", "50_v2_lib.luau"), encoding="utf-8").read().split("\n")
DROP = {"group","V2.begin","V2.put","V2.anchor","V2.avoider","V2.scatter","V2.publish","aabb","segHit","walkBoxes","V2.doomed","V2.walkContext","segSquare",
        "V2.nudge","V2.verify","V2.fireStats","V2.verifyStatues","V2.stripBoxes","V2.scaleTo","V2.selfOverlap","V2.summary","V2.boxc","V2.box","V2.tree","V2.lamp",
        "V2.bench","V2.planter","V2.room"}
out, i = [], 0
pat = re.compile(r"^(?:local )?function ([A-Za-z0-9_.]+)\(")
while i < len(src):
    m = pat.match(src[i])
    if m and m.group(1) in DROP:
        while src[i] != "end":
            i += 1
        i += 1
        continue
    out.append(src[i]); i += 1
text = []
for line in out:
    s = line.strip()
    if not s or s.startswith("--"):
        continue
    text.append(re.sub(r"\s+--\s.*$", "", s) if '"' not in s and "'" not in s else s)
res = "\n".join(text) + "\n"
if len(sys.argv) > 1:
    open(sys.argv[1], "w", encoding="utf-8", newline="\n").write(res)
print(len(res))
