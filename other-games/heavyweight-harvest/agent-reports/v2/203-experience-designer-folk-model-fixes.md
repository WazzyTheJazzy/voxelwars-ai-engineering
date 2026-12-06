=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2, Drop 4.1.3 "The fair's people": meshy-folk model fixes before the world-builder builds the other nine (report 203)
Studio: none (offline: no Studio reads or writes, no Meshy spend)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/203-experience-designer-folk-model-fixes.md (returned as text; the GM files it)
Architecture: reports/v2/199-world-builder-theo-first.md and its captures; the meshy-folk pipeline and README; the voxel README; the board (art/board-characters/)
Mode: build

SUMMARY: All seven fixes are in the pipeline and in every frame A rig and costume, and the 31 models are rebuilt. Feet are 1.0 long. The jaw steps in from the shoulders, so the wave clash is halved: the upper arm now sits 0.17 stud inside the head at worst (was 0.34 to 0.48), and the arm and head no longer touch at rest. Layers now equal boxes, d5-17 reads 31 models with 0 overlaps, 0 Z-fights and 0 floaters, and no eye, mouth, cheek or glasses voxel was lost. The palest skins and the eye whites and teeth are lowered for the Bloom. Rule 6 now says Plastic for characters. The rest of the wave clash comes from the arms' own top row. Cutting it closes the clash but lowers the shoulders 0.25, so I left it as an option for Aiden.

SPEC: none

BUILT:
- ScreenGuis: none (offline model run)   Elements: 0   FX templates: 0   Templates edited: 31 voxel model files (below)
- Mobile check: not applicable (no GUI)   Console clean: not applicable (no Studio)
- Reproducibility first: before any edit, a rebuild from the cached bakes reproduced all 31 committed models exactly (31 of 31 identical). So every diff now in models/ comes from these fixes.
- Fix 1, feet:
  - frames.py frame A toe 0.25 -> 0: each foot is 1.0 x 0.5 x 1.0 (4 voxels long; today's MeshPart is 1.009 x 0.312 x 1.001). Joints are unchanged.
  - In an approximate stride (hips 25 degrees, knees -10, ankles -10) that reproduces report 199's -0.185 dip on the old foot, the new foot reads -0.009. Report 199's replay of the real walk on a 1.0 foot read -0.036, the same as today's foot.
- Fix 2, head against the shoulders:
  - The cause: the upper arm's top stands 0.21 stud above the shoulder joint. Today's head is 1.16 wide and cleared it by 0.079 in the wave. The 2-stud head is 0.42 wider per side, which matches the measured -0.34.
  - character.py has a new jaw_rule (frames.py "jaw": rows 2, side_rows 4). It removes the head's outer voxel column in its lowest 2 rows, plus any voxel outside the head box sideways (hair, ear, beard) in its lowest 4 rows. It runs after the face is painted.
  - This applies to all ten people: every frame A head sits on the shoulder line.
  - Why 2 rows, not 1: one row only took the overlap from -0.37 to -0.30. A third row would cut the cheek blush on 6 of the 10 faces.
  - Face check (visible voxels only, flood-filled from outside): each head loses 32 to 47 visible skin, hair or beard voxels. No E, W, M, P or G voxel was removed, and 0 visible voxels changed colour.
- Fix 3, layers equal boxes:
  - character.py write_model and marmalade.py now write the layers from the merged boxes, so d5-17 checks what is built. The merge had left out up to 70 hidden inner voxels a rig (46 on Theo), which the old layers still held.
  - inspect after: Theo and Marmalade show 0 missing, 0 extra and 0 repainted voxels in every part.
  - d5-17: 31 folk models, 0 OVERLAP, 0 ZFIGHT, 0 FLOATERS. On all 135 giant-pumpkin models it flags 21 other models, none of them folk and none touched by this run.
- Fix 4, frame A's boxes: confirmed as intended, joints untouched.
  - Today's MeshParts overlap at the joints (the upper leg mesh is 1.36 tall across a 0.92 hip-to-knee span), so the voxel parts tile today's body on the grid instead of copying each box. The outline stays within about a quarter stud: torsos 2.0 wide (1.94-1.99 today) and 1.0 deep like today's.
  - The 2.0 x 1.5 x 1.25 UpperTorso is Theo's own chest: one overflow row (0.25), which 8 of the 10 have at the front, the back or both. The collision box (Box fidelity) is therefore up to 0.25 deeper; report 199 measured no change in blocking (#64).
  - The only box change this run is the foot. frames.py's docstring and the README now say this instead of "keeps today's box".
- Fix 5, material:
  - The voxel README's rule 6 now says characters are Plastic, with the report 199 reason. Its "In Studio" note says the same.
  - Marmalade's contract now says Plastic. Her table shows built counts (Body 312, Head 206, Tail 20). Her boxes are unchanged; she is otherwise untouched.
- Fix 6, the glow:
  - cast.py has new FACE_CAPS, applied through a new palette_out. Snapping still uses each texture's own colours; only the colour written to the model moves.
  - Six palest skins drop to luminance 0.55 (were 0.58-0.675):
    - Theo and Rosie #fccdb0 and #f9c9ac -> #e9ba9e
    - Hattie #f6c1a2 -> #edb89a
    - Pip #f7bc9f -> #f1b79a
    - the regular #fac79e -> #ecba91
    - the child #f6c3aa -> #ebb9a0
  - Fern, Mabel, Bert and the parent keep their skins (0.12-0.46).
  - Eye whites and teeth (W) go from #ffffff (1.0) to a warm #ded7cc (0.69).
  - Why not lower: that is as far as readability allows. W stays one OKLab lightness step (0.06) above the capped skin. At 0.60 it would sit 0.02 above the skin and read as grey patches.
- Fix 7, proof (offline renderer):
  - proof-sheet.png shows Theo, Hattie and the child (at 0.8), before and after, in the wave, mid-stride and the face. Red markers count arm voxels inside the head (1 before, 0 after) and foot voxels below the ground (4 before, 0 after), and the sheet shows the jaw notch and the new colours.
  - arm-cap-option.png shows before, now, and the arm-cap option.
- Gaps after the fixes, measured with pose_check.py (the play kit's oriented-box test), all 20 frame A rigs and costumes, before > after:
  - at rest: 0.000 > +0.250
  - fitted wave, upper arm against the head: -0.34 to -0.48 > -0.17
  - waving forearm and hand against the head and hat: +0.05 to +0.21 > +0.39
  - head turns of 30-60 degrees with a 6-degree arm sway: -0.08 > -0.07
- The wave pose: Roblox's keyframes for 507770239 were not available offline. Reading Roblox's local cache was refused as credential exploration, and I did not work around it. Instead I fitted shoulder and elbow rotations to report 199's four in-play wave minima on today's Theo (error 0.021). The ten best fits all agree on the numbers above. The real check is the play kit's chunk 2c in run 2.

Model files changed (new size in bytes; built voxels before -> after; boxes before -> after). The 21 that ship:
- Hattie_A 22061 (1634 -> 1607; 159 -> 159); Hattie_A_Halloween 24057 (1682 -> 1655; 168 -> 168)
- Pip_A 22371 (1659 -> 1610; 164 -> 161); Pip_A_Halloween 25681 (1757 -> 1708; 198 -> 195)
- Fern_A 25823 (1623 -> 1575; 210 -> 210); Fern_A_Halloween 24623 (1427 -> 1379; 206 -> 206)
- Theo_A 21415 (1660 -> 1585; 147 -> 146); Theo_A_Halloween 22512 (1730 -> 1655; 157 -> 156)
- Mabel_A 20636 (1364 -> 1328; 156 -> 150); Mabel_A_Halloween 23513 (1660 -> 1624; 168 -> 162)
- Board_A 17558 (1394 -> 1336; 117 -> 112); Board_A_Halloween 18732 (1434 -> 1376; 126 -> 121)
- Rosie_A 25400 (1677 -> 1652; 201 -> 199); Rosie_A_Halloween 27167 (1673 -> 1648; 210 -> 208)
- Bert_A 22237 (1596 -> 1492; 162 -> 161); Bert_A_Halloween 21987 (1433 -> 1329; 164 -> 163)
- Parent_A 23065 (1527 -> 1486; 178 -> 176); Parent_A_Halloween 25321 (1642 -> 1601; 189 -> 187)
- Child_A 23976 (1598 -> 1550; 174 -> 174); Child_A_Halloween 24157 (1628 -> 1580; 179 -> 179)
- Marmalade 8122 (538 -> 538; 68 -> 68: only her layers and notes changed)
- Frame A boxes in all: 3433 -> 3393.
- The 10 frame B files (not shipped) changed only in layers and capped colours; their sizes are unchanged.

PRINCIPLES CHECK:
- 1 World first: PASS — this run touches only the people; nothing moved into a panel.
- 2 Show, don't tell: PASS — every eye, mouth, cheek and pair of glasses survives the jaw notch (0 feature voxels lost), and the faces still read in the renders.
- 3 Every action answers back: PASS — the wave still lands. The waving hand now clears the head and hat by 0.39 instead of brushing them.
- 4 One clear goal: PASS — no change.
- 5 The fair is alive: PASS — walkers' feet no longer sink in the stride, and the wave clips half as deep.
- 6 Players' words: PASS — no text.
- 7 Phone first: RISK — the face colours are capped for the Bloom, but how they look in the 16.5 sun is not yet seen in play. It needs one arrival capture.
- 8 Calm, kind and honest: PASS — friendly faces unchanged. Each person keeps their own skin hue; only the six palest get a little deeper.
- 9 Test hooks never shape the UI: PASS — no UI. Part names, joints and attachments are unchanged.

HANDOFF:
- inline (build, offline model fixes): 0 elements, 0 moments, 2 open questions
- world-builder, run 2:
  - Pack the 20 frame A files: `node tools/d413-pack-folk.mjs Hattie_A Hattie_A_Halloween Pip_A Pip_A_Halloween Fern_A Fern_A_Halloween Theo_A Theo_A_Halloween Mabel_A Mabel_A_Halloween Board_A Board_A_Halloween Rosie_A Rosie_A_Halloween Bert_A Bert_A_Halloween Parent_A Parent_A_Halloween Child_A Child_A_Halloween`. Add Marmalade if your install builds her from the registry; otherwise use the README contract.
  - Rebuild Theo too. The applied Hub.People.Fairgoer2 and the current world/d413-22-folk-models.luau both hold report 198's Theo: 5-voxel feet, the old jaw, the old colours.
  - Keep Plastic.
  - After building, run chunk 2c (the real wave) on one rig. Expect the upper arm about 0.17 inside the head (was 0.34). Also take one arrival capture at ClockTime 16.5 to judge the face glow.
- Open question 1: the arm cap. Cutting the upper arm's top row (frames.py ua (3.25, 4.25) -> (3.25, 4.0), then a rebuild) closes the rest of the clash: wave -0.01, turns +0.18. But the arms then sit 0.25 below the torso's top, a shoulder shape Aiden has not seen (arm-cap-option.png). It is Aiden's call.
- Open question 2: if a halo remains in play, the next candidates are the cream hats right by the faces: Rosie's sun hat (0.86), the child's beanie band (0.94) and Fern's beanie band (0.80). The cap mechanism already exists.

ISSUES:
- #1 [MEDIUM]: Theo in Studio and the packed registry are now stale
  Location: Workspace.Map.Hub.People.Fairgoer2 (applied in report 199); T-Interactive/games/giant-pumpkin/world/d413-22-folk-models.luau
  Expected: Theo built from the fixed Theo_A and Theo_A_Halloween   Actual: report 198's model (1.25 feet, full jaw, #fccdb0 skin, #ffffff whites)
  Impact: if Aiden publishes before run 2, Theo ships with the stride dip and the brighter face, unlike the other nine
  Fix: world-builder — re-pack (HANDOFF) and re-apply Theo in run 2
- #2 [LOW]: the wave still clips 0.17 stud
  Location: every frame A rig's LeftUpperArm against Head during the wave (and RightUpperArm against Head on head turns, 0.07)
  Expected: no overlap   Actual: -0.17 in the fitted wave; -0.07 on head turns with an arm sway
  Impact: the arm's top sinks into the jaw for a moment, mostly hidden behind the raised arm
  Fix: architect or experience-designer — Aiden decides on the arm-cap option, or accepts
- #3 [LOW]: the wave check used a reconstructed pose
  Location: pose_check.py and proof_sheet.py (WAVE)
  Expected: the keyframes of 507770239   Actual: a pose fitted to report 199's four in-play minima (error 0.02); the keyframes were not readable offline
  Impact: the -0.17 figure is a model's prediction until it is measured in play
  Fix: world-builder — run chunk 2c on one rebuilt rig in run 2
- #4 [LOW]: the eye whites may still sparkle in direct low sun
  Location: W #ded7cc, luminance 0.69
  Expected: no halo   Actual: not yet seen in play; 0.69 is about where the old skin (0.675) haloed, but W covers only 2-8 voxels a face
  Impact: a small glint in the eyes and teeth in the afternoon sun, if any
  Fix: world-builder — one arrival capture; experience-designer — lower FACE_CAPS or cap the cream hats if needed
- #5 [LOW]: the world's SmoothPlastic unions were not judged in afternoon light (199 #1's second half)
  Location: the Map's 493 SmoothPlastic unions
  Expected: colours read true at ClockTime 16.5   Actual: unchecked (offline run)
  Impact: possible bleaching on other sun-facing voxel pieces; report 199 saw Mabel's and Fern's hats read pinker
  Fix: experience-designer — a look pass on play captures in that light

WAITING ON AIDEN:
- None

Files (absolute):
- Pipeline (modified): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-folk\ — frames.py, character.py, cast.py, marmalade.py, build.py (new --out flag), rig_render.py (reads the embedded rig, new alpha option), README.md (report 203 section; Marmalade contract updated)
- New in the same folder: pose_check.py, proof_sheet.py
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\README.md (rule 6)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\models\giant-pumpkin\meshy-folk\ (31 models)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\203-folk-renders\proof-sheet.png and arm-cap-option.png
- Nothing committed.

READY FOR REVIEW
