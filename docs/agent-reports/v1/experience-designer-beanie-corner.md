=== EXPERIENCE REPORT ===
Run: VoxelWars post-Release-3 fix, Head_Beanie corner poke-through
Studio: none (Studio not touched, by instruction; studio_id 43697cd7-1b65-4c63-a916-b959bd245ebe not used)
Report path: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\reports\v1\experience-designer-beanie-corner.md
Architecture: inline (the Game Master's task brief; plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon-agent-a2e809f4c519aec0d.md)
Mode: build

SUMMARY: The beanie's red crown no longer shows through the white cuff's corners. The crown now sits 0.0116 studs inside
the cuff at the four corners and 0.0106 on the sides (it was 0.00001, which is coplanar). It leaves no see-through hole,
and its open bottom edge is fully hidden. The look is otherwise the approved one: same ribs, same silhouette, same box,
777 triangles. The fix is two numbers in p_hat_beanie_story: r_side 0.34 -> 0.368 and the cut 0.42 -> 0.577. The
suggested r_side 0.38 alone fixed the flicker but tore the corner shading and opened pinholes (below), so it was not
kept. The item image changed, so a new image upload is needed before Studio can take the new mesh.

DIAGNOSIS (verified on the exported mesh)
- The Game Master's figure is right, and once the weld gaps are applied the faces are even closer. convex() builds every
  face its weld gap inside its plane: 0.015 for the crown, 0.0144 for the cuff.
  - Built faces: the crown's 45-degree upright face at 1.088675 and the cuff's chamfer face at 1.088686, so 0.000011 apart.
  - They overlap from the crown's bottom (y 0.435, head frame; 0.42 + gap) to the cuff top (0.6256). Roblox z-fights
    them there.
  - That matches f00.png exactly: red over the top of the chamfer strip, white below 0.435 where there is no crown.
  - The committed card render shows the same red patch on the cuff's front corner (beanie-card-pair.png, left).
- Flat faces: crown 0.865 against cuff 0.8756, 0.0106 inside. Fine, as the Game Master said.

THE FIX AND WHY IT IS TWO NUMBERS
1. r_side 0.368 moves only the crown's corner faces inward. The built 45-degree face goes to 1.077077, 0.0116 inside the cuff.
   - The usable r_side window is 0.3642 .. 0.3721.
   - At least 0.3642 keeps 0.01 or more inside the cuff.
   - At most 0.3721 keeps the crown covering the inner corner where the cuff's four slabs meet (x = z = 0.7604). Past
     that a sliver opens to the ground. With r_side 0.38, 144 of 699,840 straight-down rays went through it at the four
     corners.
   - "About 0.015 inside" needs r_side 0.3762 or more, which is inside the pinhole range. With the cuff unchanged, 0.015
     and no hole cannot both hold. 0.0116 is more than the 0.0106 the flat faces have always had without flicker.
2. Cut 0.577 (crown bottom edge at y 0.592, head frame) keeps kitlib's trim_buried from slicing the crown.
   - Once the crown is truly inside the cuff, trim_buried slices the crown's flat sides at the cuff top. It leaves the
     45-degree faces whole, because they would split into more than max_pieces 3.
   - The corner vertices then stop being shared and the welded normals tear: two bright stripes per corner in the r_side
     0.38 stills (beanie-corner-pair-r038-rejected.png).
   - With the bottom edge at 0.592, no crown corner counts as buried: the depth under the bevel trim plane is 0.00086,
     against an eps of 0.002.
   - The edge stays 0.0026 under the cuff's top bevel. The window is 0.5904 .. 0.5946.
   - Only geometry hidden inside the cuff is removed. Nothing visible moves.
3. The UV layout reshuffles with any geometry change; the chart probe showed every variant in the window changes some
   charts. I rendered 8 variants and kept the one whose stills match the approved look:
   - r_side 0.37 at cut 0.577 turned the front shoulder's ribs sideways and left an orange tick;
   - r_side 0.365 drew an orange edge line;
   - r_side 0.368 at cut 0.577 matches in the head, back and card views (var-row1.png, var-row2.png).

PROOF (scratch measure_beanie.py over the exported item FBX, head frame, band y 0.42..0.64 = seat frame -0.33..-0.11;
the cuff boundary is read from the cuff's own faces: flat sides 0.8756, corner faces 1.088686)
| mesh | crown band points | worst outside the cuff | flat | 45 degrees | result |
|---|---|---|---|---|---|
| before: committed FBX (r_side 0.34, cut 0.42) | 8 vertices at y 0.435, 336 section points | -0.000011 | -0.0106 | -0.000011 | FAIL |
| before: scratch --merge of the unchanged recipe | same | -0.000011 | -0.0106 | -0.000011 | FAIL |
| after: repo FBX (r_side 0.368, cut 0.577) | 8 vertices at y 0.592, 80 section points | -0.0106 | -0.0106 | -0.011609 | PASS (<= -0.01) |
Further checks on the final mesh:
- See-through, 699,840 rays (straight down and 60 degrees) over the four corners: 0 holes. Before: 0. r_side 0.38: 144.
- Crown bottom edge hidden: from 1,440 points round the crown just above its edge, 220,320 rays over the outward
  hemisphere, 0 escape.
- Corner topology: the flat and 45-degree faces share their corner vertices (v22, v23, v41); no trim slices. 777 triangles,
  the same as before (r_side 0.38 had 785).
- Head corner: the built crown face is 0.0164 over the head's upright corner edge.

REPRODUCIBILITY: before the edit, the unchanged recipe run as `--merge` into a scratch copy of art/kit/wear/hats
reproduced the uploaded image exactly: pngSha1 473fb292 (byte-identical PNG), pixelSha1 76d6a652, digest 6f88dd21. So the
pixel change below comes only from this fix. (An --only --out run restarts at cell 0,0 and does not reproduce it.)

RUNS (Blender 5.1.1 headless, --factory-startup --background --python-exit-code 1)
1. The brief's command was split in two: `--merge` refuses `--stills` (make_wear.py:4615-4617, exit 5).
2. `--family hats --only W0B_Hat_Beanie --merge` (real, art/kit/wear):
   - first run: exit 4 at the freeze, nothing written ("pixel sha1 76d6a652..., would be 052f6181..." for r_side 0.38);
   - G2 applied: the W0B_Hat_Beanie entry moved under "retired" in uploaded-wear.json, whole, with retiredOn 2026-11-24
     and the reason; every other byte unchanged;
   - rerun with r_side 0.38: exit 0;
   - after the shading tear and pinholes showed, rerun with the final recipe: exit 0, "frozen files: 48 changed: []".
3. `--boxes-only --family hats`: exit 0.
   - 24 meshBoxes, 16 pixelSha1; item FBX read back worst 0.00000; frozen files unchanged.
   - The four Beanie record files were byte-identical before and after.
4. Stills (`--only W0B_Hat_Beanie --stills --out <scratch>`) ran through a scratch wrapper with in-memory patches only:
   - Cos_Title_* (16 keys) dropped from make_voxels' wanted keys;
   - the Champion and PlaidCloak cape styles borrowed;
   - the palette's frozen.json write redirected to a scratch copy.

RECORD (W0B_Hat_Beanie, art/kit/wear/hats/wear-hats-manifest.json)
- Item FBX: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\kit\wear\hats\items\W0B_Hat_Beanie.fbx
  41,308 bytes (was 41,292), sha1 639e62a2263559e0be1c6b355d10dcdbce502021, one mesh "W0B_Hat_Beanie".
- Item image: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\kit\wear\hats\items\W0B_Hat_Beanie.png
  - 313,449 bytes, 512 x 512.
  - pngSha1 65898c66fea258e2e3401a06b6e751223e8eea17 (was 473fb292a38013e0f0e156b081195ee85c17aeb1).
  - pixelSha1 5e41133b5572fcc5102724efedb6c86a18b00ad7 (was 76d6a6520df85a828e6143f1dcb1bb4a692a186d).
- digest 38274303045b7572367dfbc2e36e537ebd9b9444 (was 6f88dd2127d15c69126fb384e71f06adb4bf2a52).
- meshBoxes, size and centre are unchanged: size [1.7512, 1.3142, 2.0674], centre [0.0, 0.1415, 0.1581] (seat frame).
- tris 777, cell sheet 1 (512, 0).
- Layout: pxPerStud 105.0 (was 100.9), 33 charts (was 32), areaCard 11.02 (was 12.88), areaOther 2.94 (was 2.19).
- sheetsLag ["W0B_Hat_Beanie"]: a later full hats run refreshes wear_hats_1.png and the family FBX.
- THE IMAGE CHANGED: a new upload of items/W0B_Hat_Beanie.png is needed. The Game Master asks Aiden; I never upload.

CHECKS (art/kit/wear/hats/wear-hats-checks.json, Beanie row; family summary all PASS)
- 16 clean geometry: PASS.
  - Islands 0, single-sided 0, thin 0, flipped 0, degenerate 0, inverted shading 0; box excess -0.1244.
  - Cover: 304 samples, 0 uncovered, worst -0.0314 (0.031 inside; needs 0.004). It was -0.043.
- Budget: 777 / 1,500 PASS.
- Glow: 0 / 0 PASS.
- Texels: minCard 105.0, minOther 90.0 PASS.
- Weld: bentShare 0 PASS.
- itemTexels: 90.0 PASS.
- Sources: PASS.
- Frozen files: 48, none changed.

PICTURES (scratchpad, C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\beanie-fix\)
- beanie-corner-pair.png: the contact pair.
  - Grey bar = before, green bar = after.
  - Top row: the front three-quarter head close-up.
  - Bottom row: the front-right corner at 3.2x.
- beanie-card-pair.png: the card camera at 3x. Before shows the red patch on the cuff corner; after it is clean white.
- beanie-headback-pair.png: the back close-up, before | after.
- Stills: stills-before\hats\stills\W0B_Hat_Beanie-{head,headback,card}.png and stills-after\hats\stills\W0B_Hat_Beanie-{head,headback,card}.png.
- Rejected variants, for the record:
  - beanie-corner-pair-r038-rejected.png (the r_side 0.38 stripes);
  - stills-v2-r037-rejected\;
  - var-row1.png / var-row2.png (the 8-variant sweep);
  - crop3.png (before | 0.38 | 0.37).
- Scripts (read-only over the files): measure_beanie.py, seethrough.py, edge_hidden.py, dump_corner.py, chart_probe.py, stills_wrapper.py, compose_pair.py.

FILES CHANGED (git status: exactly these 6, plus this report; LF, no CR in any text file)
- tools/kit/make_wear.py: line 841 only, `cuts=(((0, -1, 0), (0, 0.577, 0), True),), r_side=0.368)`.
- art/kit/wear/uploaded-wear.json: W0B_Hat_Beanie moved under "retired" (G2). The Beanie now has no top-level entry until
  the new upload is recorded, so make_filing emits 0 for it and the Studio chunk refuses. It fails closed.
- art/kit/wear/hats/items/W0B_Hat_Beanie.png and W0B_Hat_Beanie.fbx.
- art/kit/wear/hats/wear-hats-manifest.json: the Beanie rows and sheetsLag.
- art/kit/wear/hats/wear-hats-checks.json: the Beanie rows.
- Not committed, not uploaded, Studio not touched.

TWO SLIPS, BOTH REPAIRED BEFORE THE FINAL RUN
1. The first wrapper stills run let make_voxels' Palette append 8 colour cells to art/models/frozen.json.
   - Cause: the borrowed cape colours were new to the palette.
   - Restored from HEAD; the blob hash 08721120 was verified.
   - The wrapper now writes that file to a scratch copy.
2. A sed in the variant loop matched 14 rounded_cap lines (other hats' recipes), not just the beanie's.
   - It was caught by the match count.
   - make_wear.py was restored from HEAD (blob 64fc0e93 verified) and the one beanie line re-applied with an exact edit.
   - Nothing was built from the altered recipes: those runs were --only W0B_Hat_Beanie into scratch.

PRINCIPLES CHECK:
- 1 World first: PASS — a worn mesh fix; no UI.
- 2 Show, don't tell: PASS — the beanie reads as a red crown in a white cuff from every angle; the corner flicker is gone (card and head pairs).
- 3 Every action answers back: PASS — not affected.
- 4 One clear goal: PASS — not affected.
- 5 The fair is alive: PASS — not affected.
- 6 Players' words: PASS — not affected.
- 7 Phone first: PASS — the fix holds at every resolution. The corner margin (0.0116) is larger than the flat faces' 0.0106, which never flickered.
- 8 Calm, kind and honest: PASS — the item now looks like its card, and the card itself is cleaner.
- 9 Test hooks never shape the UI: PASS — not affected.

HANDOFF:
- art/kit/wear/hats/items/W0B_Hat_Beanie.fbx + .png (build, offline): 1 element, 0 moments, 1 open question (the upload).
- ServerStorage.KitArt.Wearables.Head_Beanie <- E4 steps 5-9 (Game Master):
  - upload the new item image (Aiden's ask), then record the new top-level entry with its id, sha1 5e41133b and fileSha1 65898c66, keeping the retired one;
  - make_filing --file and --check;
  - re-import this one item FBX;
  - per-template checks: TextureID = the new id, Sizes = the meshBoxes above (unchanged), KitDigest = 38274303;
  - then 48, a save and re-stills.
  - Until the upload lands, Studio keeps the OLD mesh with the OLD texture: the new FBX's charts do not match the old image.

ISSUES:
#1 [MEDIUM]: make_wear --stills is broken for every family, and its voxel step can write a repo file
Location: tools/models/make_voxels.py:2036-2087 (build_models), reached from tools/kit/make_wear.py:4381
Expected: --stills renders, and writes only its --out folder.   Actual:
- RuntimeError "no builder for" the 16 Cos_Title_* keys, then "Cape_ rows in MetaConfig differ from CAPE_STYLES" (Champion and PlaidCloak);
- exit 7.
- Patched round in memory, the run made Palette append new colour cells to art/models/frozen.json.
Impact: no wear item can get its E4 re-stills without a workaround. A naive patch can change an append-only frozen palette file.
Fix: architect — decide:
- whether title cosmetics skip the voxel builder;
- how CAPE_STYLES gains the W1 capes;
- whether the stills path may ever write frozen.json.
Then the art session applies it. This run used the in-memory scratch wrapper with the write redirected.
#2 [LOW]: The brief's command combines --merge with --stills
Location: tools/kit/make_wear.py:4615-4617
Expected: one run.   Actual: refused with exit 5, by design.
Impact: none; split into two runs here.
Fix: architect — none needed; E4 already lists the merge and the re-stills as separate steps.
#3 [LOW]: kitlib trim_buried tears shading when it slices one face of a smooth group but keeps its neighbour whole
Location: tools/kit/kitlib/geom.py:1142-1201 (max_pieces keeps the corner face whole; _rebuild keys new slice vertices per source face)
Expected: a crown sliced at its band keeps shared corner vertices.   Actual: with the crown just inside the cuff, the
flat sides were sliced and the 45-degree faces were not, which left T-junction vertices and two bright stripes per
corner (r_side 0.38).
Impact: none in the shipped fix (the cut keeps the crown out of the trim). Other recipes with a crown under a band could hit it.
Fix: architect — consider sharing slice vertices by position within a smooth group, or slicing all of a group's faces or none (a kitlib change, out of scope here).

WAITING ON AIDEN:
- studio_ui: one new item image upload for W0B_Hat_Beanie (art/kit/wear/hats/items/W0B_Hat_Beanie.png, pixelSha1 5e41133b5572fcc5102724efedb6c86a18b00ad7). The Game Master asks; then E4 steps 5-9.

READY FOR REVIEW
