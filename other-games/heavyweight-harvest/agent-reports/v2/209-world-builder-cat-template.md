=== WORLD BUILT ===
Cycle: giant-pumpkin v2 ("Heavyweight Harvest"; live v686 = Drop 4.1.3), Drop 4.1.4 "Marmalade's rounds", step 3: the world (report 209)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/209-world-builder-cat-template.md (this text is for the GM to file; I wrote nothing there and committed nothing)
Task: build the walking Marmalade template, the 21 CatMarks and #109's seven Host marks, then park today's 3-part Map cat as the last write, with the proofs and the census.

BUILD TYPE: detail
LIGHTING: skipped (not this cycle; Lighting untouched: ClockTime 16.5, Brightness 2.2)

SUMMARY: All four steps are built, verified, digest-proved and left coherent. The template stands at ReplicatedStorage.Assets.People.Marmalade, the 21 CatMarks sit under the floors, the seven Host marks stand at centre y 0.90 (top 1.00), and the old 3-part cat is parked whole at ServerStorage.D414Stage.Superseded.Marmalade. The Hub is 197 of 205 and the Map 844 of 900; the census reads PASS; every proof passes. The park was the last write; everything after it was read-only (census, proofs, readbacks). Studio drew 0 frames, so there is no capture: the colours were checked by construction (below).

ZONES BUILT:
- ReplicatedStorage/Assets/People/Marmalade: Model, 8 UnionOperations, 7 Attachments (15 descendants), 0 lights, openings none, CameraPoint n/a (a client template, not a zone)
- Map/Hub: 197 parts (was 200), the 21 CatMark Attachments (WestYard 12, GreenFloor 7, Counter 2: no part), the 7 Host marks lowered; openings none; CameraPoint untouched
- Map/Patches/Patch1..6/Gate/HostMark and Map/Hub/Podium/PodiumMark: 7 invisible marks moved down 0.2
- ServerStorage/D414Stage/Superseded/Marmalade: the parked cat, 3 parts + 2 Attachments

TAGGED OBJECTS:
- CatMark: 21 Attachments, attribute MarkId (string) only: CAT_SEAT, CAT_LOAF (under Hub.SeedStall.Counter); CAT_A1..A7 (Hub.GreenFloor); CAT_LAND, CAT_TAKEOFF, CAT_B1..B6, CAT_C1, KEEPER_LANE_HOME, KEEPER_LANE_END, KEEPER_PET (Hub.WestYard). Each is named by its MarkId. Placed vs marks.json: 21 compared, 0 differ (max position difference 0.00000, max yaw difference 0.00001 deg).
- FolkMark unchanged (83), CameraPoint unchanged. No tag, attribute or script on the template (FairFolk.init asserts none on Assets.People children).

ASSETS INSERTED:
- None (no Creator Store, no generate_*). Built from T-Interactive/shared-assets/voxel/models/giant-pumpkin/meshy-folk/Marmalade_Walk.json at 0.8. The repo's VoxelBuilder has no scale option and ServerStorage.VoxelKit is not installed, so the install carries a port of its union mode with a scale (as d413-90 did): boxes, then UnionAsync(Box, Precise), UsePartColor false.

THE TEMPLATE, READ BACK (Edit):
- Model ReplicatedStorage.Assets.People.Marmalade, PrimaryPart Body, pivot (-39, 4, 5), LookVector (1, 0, 4e-8) = CAT_SEAT's frame (CFrame.new(-39, 4, 5) * Angles(0, rad(-90), 0)); Body.PivotOffset (0, -1.2, 0.1). The paws' middle is model (0, 0), their bottoms y 0. 8 children in this order: Body, Head, Eyes, Tail, LegFL, LegFR, LegHL, LegHR; 15 descendants; 0 tags, 0 attributes.
- Every part: UnionOperation, Anchored true, CanCollide false, CanQuery false, CanTouch false, CastShadow true, UsePartColor false, Plastic, Transparency 0, Reflectance 0, CollisionFidelity Box, RenderFidelity Precise, Locked false, Massless false.
- Size and centre in model studs (equal to the README table and to the boxes, within 0.002):
  - Body 1.4 x 0.8 x 2.0 at (0, 1.2, -0.1)
  - Head 1.4 x 1.4 x 1.2 at (0, 2.3, -1.1)
  - Eyes 1.0 x 0.2 x 0.2 at (0, 2.3, -1.4)
  - Tail 0.2 x 1.4 x 0.6 at (0, 2.1, 1.0)
  - each leg 0.4 x 0.8 x 0.4 at (+-0.5, 0.4, +-0.5): FL (-0.5, -0.5), FR (0.5, -0.5), HL (-0.5, 0.5), HR (0.5, 0.5)
- Attachments (model studs; own rotation identity, so no turn of their own): Body.HipPivot (0, 0.8, 0.5); Head.NeckPivot (0, 1.6, -0.7); Tail.TailPivot (0, 1.5, 0.9); LegFL.ShoulderPivot (-0.5, 0.8, -0.5); LegFR.ShoulderPivot (0.5, 0.8, -0.5); LegHL.HipPivot (-0.5, 0.8, 0.5); LegHR.HipPivot (0.5, 0.8, 0.5). They also equal the model file's rig times 0.8 (checked at build).
- The embedded model block is 1347 chars, textDjb2 221590734, canonDjb2 4213941702, equal to what tools/d414-pack-cat.mjs makes from the file (the install's MODE "models" printed the same numbers, twice).
- Colours (the board's renders, read from pose-stand.png, against the build's inputs; per part, voxels by palette key):
  - Body: cream chest #f6e3c0 x120, orange #e8862c x75, dark stripes #c0570d x27, red collar #c8473a x14, gold bell #f2c230 x1
  - Head: orange x170, cream muzzle x5, dark eye row #2a1a10 x16, pink inner ears #f4b8b8 x2, pink nose #f2a7b0 x5, stripes x4
  - Eyes: green #7fc04a x4 (the part is the green top row)
  - Tail: orange x6, stripes x4, white tip #ffffff x4
  - legs: cream paws x4 each, orange; the hind legs have 4 stripe voxels each
  Studio drew 0 frames (see ISSUES #1), so this is by construction: the block's hash equals the model file, and the board's offline renders came from the same file and palette. Note for luau-scripter: the union's own Color is its first box's colour (Eyes green #7fc04a, Head and legs cream, Body and Tail orange). Closing the eyes needs UsePartColor true and Color #e8862c together, as report 206 says.

THE PROOFS (Edit; world/d414-91-cat-proofs.luau, run twice: before and after the park; both runs identical):
1. Floors: all 21 floor rays (d41-90's: y 8 down 20 studs, people left out, CanCollide respected) hit their mark's y: 19 at 1.0000 (GreenFloor 7, WestYard 12) and 2 at 4.0000 on the Counter (CAT_SEAT, CAT_LOAF). Each mark sits under the part its ray hits (or the other overlapping yard floor in x -38..-35, same top).
2. Corridors (206's method: 5 heights y 1.1-4.0 x 5 offsets across 1.4 studs, every part counting, a ray recast past each hit): 17 legs (lantern 8, cornyard 7, wash 2, each from CAT_LAND to CAT_TAKEOFF), 425 rays. They meet only LanternPost_06.Post on lantern A2>A3 (x5, the intended rub) and PlannerGuards.Guard_LanternPost_06 (lantern LAND>A1 x15, A1>A2 x5, A4>A5 x5, and wash LAND>C1 x10). 0 unexpected, no Terrain hit. Two observations: the guard reads CanQuery false yet Edit rays meet it, and the wash leg LAND>C1 grazes its edge (C1 is 0.1 outside the box, so 206's "wash inside_guard []" is right for the mark, the corridor just touches it; the guard only keeps players off). The marks inside the guard at 2 studs up are A1-A6, as 206 says.
3. Clones: a clone of the template at CAT_SEAT, CAT_LAND and CAT_LOAF meets 0 Map parts: GetPartsInPart on 8 probes each (every part's oriented box shrunk 0.05 per face; no GetPartBoundsInBox), plus a separating-axis test against all 168 visible CanQuery-false Map parts: 0. The control (the seat pose sunk 0.5 into the counter) meets the Counter (4 hits), so the test can fail. The clones and probes lived inside one non-yielding block and were destroyed there. After the park nothing at the seat is excluded.
4. Host soles, simulated as FairLife.poseOn (lift 3.1924, from a parentless clone of Hub.People.Host): soles 1.0000 at all seven marks (floor 1.0000, mark top 1.0000). Report 205b measured 1.201.
5. d5-17: node T-Interactive/games/giant-pumpkin/world/d5-17-voxel-models.mjs T-Interactive/shared-assets/voxel/models/giant-pumpkin Marmalade_Walk reads clean: 521 voxels (Body 237, Head 202, Eyes 4, Tail 14, legs 16 each), no OVERLAP, ZFIGHT or FLOATERS.
6. Census (world/d5-74-part-census.luau, updated, run after the park): Hub 197 / line 205, Map 844 / line 900, all 13 folders ok, tagged instances under ServerStorage 0, cat line: at the stall no, parked 3 parts, client template 8 parts, CatMark 21; PART CENSUS: PASS. The update adds CAT_PARKED = true (Hub expected -3), a comment naming Drop 4.1.4, and the cat/CatMark lines.
7. The undo, by digest (snapshot pre = template absent at home, marks absent, Host marks 3470534547, cat home 4254312714/6; snapshot built = template 4104572021/16, marks 862686415, Host marks 2869366767, cat 4254312714/6):
   - undo of template + marks + Host marks (one block): all four EQUAL pre; build again from the staged template (the same instance comes back): all four EQUAL built.
   - park, unpark: all four EQUAL built; park again: all four EQUAL the first parked snapshot (Cat "parked 4254312714/6", the same number as at home because the digest ignores D414From: the park changes nothing but the parent). Hub BaseParts 200 > 197 > 200 > 197 across the round trip.
   The round trip ran in one execute_luau call with no yield between blocks, so no Alt+P could see a middle state.

#109 (the Host marks, read back one by one): Patch1..Patch6 Gate.HostMark and Hub.Podium.PodiumMark are at centre y 0.9000, size.y 0.2000, top 1.0000, x and z unchanged, still invisible, anchored, non-colliding, non-query, and the patch marks keep their roughly 12 degree turn (checked at the move). The floor under each reads 1.0000 (Patchn.Slot2.Soil, Hub.StageYard).

D414 INSTALL (world/d414-90-cat-install.luau, in d413-90's style; self-contained, the model is embedded):
- Modes: status | models (hash of the pasted model block) | build (build the template off the Map if absent and stage it, then in ONE non-yielding block: template into Assets.People, 21 marks, 7 Host marks lowered; settle 0.6 s; verify; any failure swaps the whole block back) | undo (the block reversed: Host marks to 1.10, marks destroyed, the SAME template back to ServerStorage.D414Stage.New.Marmalade; refuses while the cat is parked) | park (needs the replacement applied and verify clean; one block) | unpark | verify | snapshot LABEL | compare LABEL (ONLY = {"Cat"} narrows).
- Re-run in a session where the engine already ran (it still does, this Studio session): return _G.D414Install.run("unpark"), then "park" or "undo". _G.D414Snaps holds pre, built and parkedA.
- Fresh session: node T-Interactive/games/giant-pumpkin/tools/d414-split-install.mjs --out <dir> writes d414-90-cat-install.part1.luau (27,954 bytes, djb2 3785423330) and .part2.luau (14,993 bytes, djb2 1020079299); execute_luau takes about 30 KB, so paste part 1, then part 2 with MODE (and LABEL) edited. Both parts passed selene (0 errors, only the intended _G warnings) and StyLua parse.
- tools/d414-pack-cat.mjs --check world/d414-90-cat-install.luau proves the embedded block equals the model file (it also checks that the boxes make the same voxels as the layers).
- Nothing marks this work in the world: no attribute or tag on the template, the CatMarks or the Host marks, so the preflight has nothing to clear except ServerStorage.D414Stage. The GM destroys it in one line once the rendered checks pass; after that the undo is Version History (v686).

MANIFEST DELTAS FOR THE PLAYTESTER (4.1.4):
- New: ReplicatedStorage.Assets.People.Marmalade (Model, PrimaryPart Body, pivot (-39, 4, 5) yaw -90; 8 UnionOperations Body, Head, Eyes, Tail, LegFL, LegFR, LegHL, LegHR with the flags above; 7 Attachments HipPivot, NeckPivot, TailPivot, 2 x ShoulderPivot, 2 x HipPivot on the legs; no tag or attribute). Assets.People now has 9 children (was 8: four rigs, four costume hats, Marmalade).
- New: 21 CatMark Attachments (tag CatMark, attribute MarkId): WestYard 12, GreenFloor 7, Counter 2; positions and yaws as marks.json. FolkMark stays 83.
- Changed: the seven Host marks at centre y 0.90 (top 1.00), size 2 x 0.2 x 2, Transparency 1.
- Counts: Hub 197 of 205 (was 200); Map 844 of 900 (was 847); Workspace BaseParts 845. Drop 5's A16 (+3) makes 200, so it fits.
- Changed: Hub.SeedStall has no Marmalade child (children now Crates, StallSign, CustomerMark, Counter, StallMat, StallBody). Retire the old checks "Marmalade seated at Hub.SeedStall with 0 overlaps / FairLife found her at boot (CatWatching)" and "Hub 200"; they now fail by design. FairLife's findCat returns silently with no cat (read in the mirror, and _cat nil skips stepCat), so boot stays clean.
- D414Stage contents: ServerStorage.D414Stage > Superseded > Marmalade (Model, attribute D414From = "Map/Hub/SeedStall") > Body, Head > NeckPivot, Tail > TailPivot (7 descendants, 3 BaseParts, 0 tags). D414Stage.New is empty and absent. Tagged instances under ServerStorage: 0.
- Unchanged: spawn (Map/Hub/SpawnLocation at (0, 1.5, 0)), Lighting, scripts (I read FairLife, FairFolk and others with script_read and script_grep only), CameraPoints.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (template, marks and stage are all descriptive names)
- Decorative or thin parts with CanCollide=true: 0 (all eight template parts CanCollide false by contract)
- Untagged slabs with CanCollide=false: 0 (no slab added; the old cat's parts were already non-colliding)
- Interactive objects inside solid geometry: 0 (clones at SEAT, LAND, LOAF meet 0 Map parts)
- Sealed openings: 0 (no opening touched)
- Tag counts match the tags table: yes (CatMark 21; FolkMark unchanged)
- Console errors or warnings after build: 0 from this work (only Studio's own UIBlox "FoundationProvider not found" warnings and the PlayerData Memory line)
- Screenshot: not taken, Studio not drawing (RenderStepped 0, Heartbeat 60 in 1.0 s, viewport 296x481); no window was fronted, resized or captured
- Studio left in Edit, no play session, DevPlayLock nil throughout, no Dev* attribute set, no scratch left (workspace.D414Temp and D414ProofClone absent)

TOTAL PART COUNT: 844 / 900 (Map); Hub 197 / 205
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), unchanged

REMOVED: Workspace.Map.Hub.SeedStall.Marmalade parked, not deleted, at ServerStorage.D414Stage.Superseded.Marmalade (the same instance, home recorded in D414From)

ROLLBACK:
- _G.D414Install.run("unpark"), then _G.D414Install.run("undo"): the old cat comes home, the Host marks return to centre y 1.10, the 21 marks are destroyed and the template goes back to ServerStorage.D414Stage.New.Marmalade (destroy that folder to remove it). Each step is one non-yielding block; the digests prove the return.
- After the GM destroys D414Stage at the preflight: Version History v686.
- Lighting: untouched, nothing to restore.

ISSUES:
#1 [LOW]: No drawn frame of the template
Location: ReplicatedStorage.Assets.People.Marmalade
Expected: a capture against the board's pose-stand.png   Actual: Studio drew 0 frames, so the colours were checked by construction (hash equal to the model file, same palette as the board's renders)
Impact: a wrong face colour would show only in play
Fix: roblox-playtester / experience-designer: look at a clone at the seat in the first rendered check, and say so if Studio still draws 0 frames

#2 [LOW]: Until StallCat is in the published tree the stall has no cat
Location: Workspace.Map.Hub.SeedStall (old cat parked); FairLife.findCat skips quietly
Expected: one cat at every moment   Actual: after the park there is no cat until luau-scripter's StallCat clones the template
Impact: an Alt+P before StallCat ships shows an empty counter end (never two cats, never half a cat)
Fix: GM: publish only with StallCat in the tree, or run unpark first

WAITING ON AIDEN:
- None

DISCLOSURES:
- The first "build" call built and staged the template, then rolled back on its own check and changed nothing in the Map: the Counter is turned a quarter (Size 14 x 3 x 2 but its long side runs along world Z), and my floor test read its plan in world axes. I fixed floorSet to read the point in the part's own axes, reloaded both chunks and built again (second call: applied, verify clean). Between the two, the template sat staged at ServerStorage.D414Stage.New and the place was exactly as before. One earlier test chunk failed to parse and did nothing.
- workspace.D414Temp existed for a few seconds inside the template-building call (unions need the Workspace) and was destroyed in the same call. The proofs' clones and probes lived only inside non-yielding blocks.
- The engine chunks I pasted came from the repo file by the split tool (hashes above); the placed marks were then diffed against marks.json, and the Host-mark and box tables are checked by the install against the live world and the model, so a pasting slip could not hide.
- No gamemaster/ path, HOLD FAST place or universe, window script or computer-use was touched. Nothing was saved, published or committed.

FILES (absolute, in the worktree C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment):
- New: T-Interactive\games\giant-pumpkin\world\d414-90-cat-install.luau, T-Interactive\games\giant-pumpkin\world\d414-91-cat-proofs.luau, T-Interactive\games\giant-pumpkin\tools\d414-pack-cat.mjs, T-Interactive\games\giant-pumpkin\tools\d414-split-install.mjs
- Modified: T-Interactive\games\giant-pumpkin\world\d5-74-part-census.luau
- Scratch paste copies (regenerable): C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\scratchpad\d209\ (d414-90-cat-install.part1.luau, .part2.luau, placed-marks.json)

READY FOR REVIEW
