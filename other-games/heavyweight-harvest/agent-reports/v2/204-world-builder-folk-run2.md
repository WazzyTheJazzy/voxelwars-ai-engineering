=== WORLD BUILT ===
Cycle: none given (report 204, run 2a)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405; GameId 10770294697 asserted on every chunk)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/204-world-builder-folk-run2.md (text returned, not written; the GM files it)
Task: run 2a. The other nine rigs, StallBody's goods subtract, Marmalade and Theo rebuilt, all from the fixed models (report 203). Edit work and Edit proofs only. No play, no captures.

BUILD TYPE: detail (a staged, reversible swap of twelve existing units; no new zone)
LIGHTING: skipped (not this run's; ClockTime 16.5 as found, nothing on Lighting touched)

RESULT IN ONE LINE
All twelve units stand in the Edit place and every one verifies clean. The ten rigs, the stall and the cat were built off the Map, staged, and swapped in one non-yielding block (Theo first by the new one-call rebuild mode, then the other eleven together). Undo is exact by digest. The proofs that need a drawn Studio viewport are NOT done (the viewport is not drawing); the kit for them is ready and the chunks are named below.

ZONES BUILT (units; originals parked whole at ServerStorage.D413Stage.Superseded.<unit>)
- Map/Hub/People: Host (Hattie_A, BoaterHat, BowTie left on the parked original), Keeper (Pip_A, StrawHat, Apron left), Fairgoer1 (Fern_A, KnitHat), Fairgoer2 (Theo_A, FlatCap; rebuilt from the fixed model, report 198's model undone and its staged copy destroyed), Fairgoer3 (Mabel_A, Beret), Fairgoer4 (Board_A, no cap, Scarf left). Each: 16 BaseParts incl. the root, 15 body UnionOperations, +1 cap union; the six new CostumeHats sit in ServerStorage.SeasonParked (ParkedFrom/ShowWhen kept). FairNpc tag restored on each model.
- ReplicatedStorage/Assets/People: Rosie (Rosie_A, SunHat), Bert (Bert_A, FlatCap), FolkParent (Parent_A, Beret), FolkChild (Child_A at 0.8, KnitHat). Each keeps its <Name>CostumeHat beside it with a fresh HeadOffset and AccessoryRigidConstraint; attributes FolkTemplate, PivotAboveFeet, WalkStudsPerSecond kept; AnimationController+Animator, anchored root, no tags.
- Map/Hub/SeedStall/StallBody: the Drop 1 counter goods at the +Z end (world x -40..-39, y 4..6, z 3..6) cut out by one SubtractAsync (0 parts); original parked; the two side-sign SurfaceGuis cloned onto the new union.
- Map/Hub/SeedStall/Marmalade: Model, PrimaryPart Body, pivot (-39,4,5) facing +X, Body/Head/Tail unions (Plastic, UsePartColor false, Anchored, CanCollide/CanQuery/CanTouch false, CastShadow true), Head.NeckPivot and Tail.TailPivot.
openings: none. CameraPoint: none new (nine existing untouched).

TAGGED OBJECTS
- FairNpc: 6 (the six Hub.People models, each a Model with a Humanoid; same as before)
- CameraPoint: 9, untouched. Tagged instances under ServerStorage and under Assets.People: 0 (parked tags live in the D413Tags attribute). The templates carry no tag.

ASSETS INSERTED
- None. No insert_asset, no generate_*. Geometry is voxel boxes from the packed registry.

VERIFICATION
- Registry: 22 entries (21 models + the one shared joint table), 1,878 boxes, 31,566 bytes in ONE chunk (was 65,395 B: boxes are now 7-character strings, the rig table once). The Studio decoder printed text-hash, length and canon-hash for every entry; all 22 equal tools/d413-pack-folk.mjs's table. The tool also proved each Halloween file's body equals its everyday body (all ten).
- Builds: each rig 0.3 s, stall 0.6 s, cat 0.1 s. Stall proofs at build: the cutter removed exactly x -40..-39, y 4..6, z 3..6 (IntersectAsync), mass 4.20 of 306.60 (= 6 studs3 x 0.7); 2,069 rays: 0 differ outside the box, 28 inside.
- Apply: Theo by `rebuild` (undo, the originals' digest kept, build, apply: verify clean). The other eleven in ONE block, 0.7 s, 0.6 s settle, verify clean on all. A first try of that block rolled back by itself on Marmalade's overlap check (see issue 2); the cast passed through all-new and back inside one call (about 1.3 s), then the fixed engine applied cleanly.
- verify (final engine) 12/12 clean: attributes, tags, descendant counts by relative path with Attachments/constraints, 15 unions with flags equal to the originals, Plastic, UsePartColor false, joint Enabled/class/ends, soles, each part's pose against the boxes (0.002), joints against the model table (0.02, measured 0.003), head attachments, accessory counts, cap/costume unions, template HeadOffset and RigidConstraint ends.
- Digests (djb2/instances, rig | costume), originals taken before anything was built; "after undo" = all twelve undone in one block:
  Host 1291591080/231 | 2456750395/4; Keeper 3046410166/231 | 463444134/4; Fairgoer1 3359809076/226 | 2504191331/4; Fairgoer2 2707883545/226 | 2679957053/4; Fairgoer3 3300859584/226 | 506681743/4; Fairgoer4 1282756847/226 | 4000985914/4; Rosie 3211785239/211 | 340472495/4; Bert 200767534/211 | 2993227571/4; FolkParent 3684433652/211 | 1305628849/4; FolkChild 2935584560/211 | 3587709368/4; StallBody 2078543629/29; Marmalade absent. After undo: all 12 EQUAL.
  Applied: Host 2098378168/208 | 2899334338/4; Keeper 1864861309/208 | 2416201998/4; Fairgoer1 3443241740/208 | 945847689/4; Fairgoer2 2982879051/208 | 1860784917/4; Fairgoer3 1817252973/208 | 3569124648/4; Fairgoer4 1928551751/203 | 3525812007/4; Rosie 1723791300/194 | 2814410774/4; Bert 3101434150/194 | 2129762893/4; FolkParent 1346705017/194 | 4193949145/4; FolkChild 358661551/194 | 2567759245/4; StallBody 3647959782/29; Marmalade 1434283545/6. Re-apply after the round trip: all 12 EQUAL to the first apply. Rebuilding Fairgoer4, FolkChild, Marmalade, Host and the stall one at a time with the final engine reproduced the same digests (the build is deterministic).
- Soles: new = original on all ten (Host 3.0000, Keeper and Fairgoers 1.0000, templates 0.0000, child 0.0000); HumanoidRootPart moved 0.0000. Head tops (= HatAttachment y): Host 9.250, hub 7.250, templates 6.250, child 5.000 (0.8 x 6.250). Head sizes: 2.0-2.5 wide hub/templates, child 1.6 x 1.6 x 1.8 (0.8 of the parent's 2.0 x 2.0 x 2.25).
- Template HeadOffset (new vs old): Rosie (0,2.000,-0.250) vs (0,1.640,0); Bert (0,1.125,-0.250) vs (0,1.115,0); FolkParent (0,2.000,-0.125) vs (0,1.640,0); FolkChild (0,1.300,-0.100) vs (0,1.232,-0.040). FairFolk.putOn simulated in Edit on a clone of each template: costume HatAttachment to the clone's head attachment 0.00000 studs, constraint ends right, handle CanCollide false; the everyday cap gap 0.00000; the template Handle equals head x HeadOffset (0.00000).
- Halloween dress, Edit, both ways: dress halloween (7 parked, 14 shown): every hub rig wears only its CostumeHat, handle attachment to head attachment 0.0000 studs, AccessoryRigidConstraint made by the engine, CanCollide false; dress preopen (14 parked, 7 shown): caps back (Fairgoer4 none), the dressing signature identical to before (21 entries, same hash); `hats` mode (a copy of d5-90's hats(), same logic) had to set six Handles false; all 12 digests EQUAL afterwards.
- Marmalade: GetPartsInPart on Body, Head and Tail themselves meets 0 parts of Workspace.Map; Body x -39.8..-38.0, y 4.0..5.4, z 4.0..5.8; Head x -39.2..-38.0, y 5.4..6.8, z 4.2..5.6; Tail x -40.0..-38.0, y 4.0..4.4, z 5.6..6.0; lowest y 4.0000, front-most x -38.0000; NeckPivot (-38.9,5.4,4.9), TailPivot (-39.9,4.2,5.9), looks +X (her front). ShopPrompt untouched (Enabled, 'Shop' / 'Seed Stall', 15 studs, no line of sight needed; the mark is 4.24 studs from the counter; the first hit from above the mark is the Counter; the cat has CanQuery false).
- Stall: new union mass 302.40 vs 306.60, same size/position/fidelity (PreciseConvexDecomposition/Precise), UsePartColor false, children SideGuiSouth and SideGuiNorth; rays through the goods box empty; the mirror goods at z -6..-3 stand (x -40.00).
- Part census d5-74 (STAGE A1): PASS. Hub 200 / line 205, Map 847 / line 900 (expected 847), tags 0 under Boundary and ServerStorage.
- Scripts: 53, 1,341,926 source bytes, djb2 sum 102,285,578,391 = the figure at the start of the run. None touched; no Dev*, AgentHelpers or D413 script.
- Console: no error from this work (only Studio's own UIBlox "FoundationProvider not found" warnings).
- Voxel-level check beyond the brief: the Keeper's 65 head boxes meet 0 stall parts (a bounding-box probe of her head hits StallBody's convex hull; not a real overlap). Other five rigs: 0 overlaps with the Map.
- Hygiene at the end: `_G` empty, workspace.D413Temp nil, DevPlayLock nil (read nil at every engine call), ReplicatedStorage.D413Boxes nil, LayoutProof and Drop5Stage kept, D413Stage holds the 11 originals (Superseded) and nothing staged, camera untouched. Marks left on purpose: D413 on the 12 units and 10 costume hats (8 Workspace, 8 ReplicatedStorage, 6 SeasonParked), D413From on the 11 parked originals, D413Tags on the 6 hub originals.
- Screenshot: not taken (see issue 1).

TOTAL PART COUNT: 847 / 900 (Hub 200 / 205). Net zero: BowTie, Apron and Scarf (3) leave with the parked originals, Marmalade adds 3.
SPAWN: untouched.

REMOVED
- Nothing deleted this run except my own stale Theo build from run 1 (rebuild mode destroyed its staged copy) and scratch (D413Temp).
- Parked, not deleted: the ten original rigs and their costume hats, the original StallBody, at ServerStorage.D413Stage.Superseded.<unit>.

ROLLBACK
- Exact undo of all twelve in one block (proven): load the registry and engine (below) and run `_G.D413Install.run("undo")`; the new units go to D413Stage.New.
- By hand, per unit: strip the new rig's FairNpc tag into D413Tags, move it to D413Stage.New.<unit>; move D413Stage.Superseded.<unit>.<unit> back to its home (Hub.People or Assets.People), restore its tags from D413Tags, clear D413From/D413Tags; swap the costume hats the same way (hub: SeasonParked; templates: beside the rig); StallBody from Superseded.StallBody; move Marmalade out to ServerStorage.
- Lighting before: untouched (ClockTime 16.5). Whole-place rollback is Studio version history (Aiden's).
- Not done, for after acceptance: a finalize that destroys D413Stage and clears the D413 marks.

ISSUES
#1 [MEDIUM]: The Studio viewport is not drawing, so no play proof and no capture was possible
Location: the open Studio session
Expected: RenderStepped fires (the folk logic runs in the render step)   Actual: camera.ViewportSize reads 1651x1153 but RenderStepped fired 0 times in 1 s
Impact: wave, feet, Say hello, badge, face glow, load read and the template clones cannot be proved until a window draws
Fix: GM — ask Aiden to click the Studio window, then run the playtester with the kit below. I did not use any fronting, resizing or PrintWindow script.
#2 [LOW]: Findings that changed the engine, for luau-notes
- WorldRoot:GetPartBoundsInBox tests bounding boxes only (the hub's BuntingPoleColliders, 134x16x79, "meets" everything); use GetPartsInPart with a probe part for a real overlap.
- A boolean between nearly equal solids (original minus result) leaves slivers: bounding box 13x8x7 and a 3.1 mass piece for a 4.2 cut. Use IntersectAsync with the cutter for the removed volume and UnionOperation.Mass (exact, volume x density) to account for the rest.
- Mass works on a part that is parked in ServerStorage.
#3 [LOW]: Apron (Pip), BowTie (Hattie), Scarf (the regular) are painted into the new bodies and stay only on the parked originals — as decided; confirm.
#4 [LOW]: FolkChild PivotAboveFeet attribute reads 2.57, the root is 2.554 above the sole (unchanged from the original rig).
#5 [INFO]: StallBody is a CSG result and Marmalade stands on its counter: neither was seen by a camera. Capture the stall end in the rendered session.

WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Click the Studio window so its viewport draws (RenderStepped fires 0 times a second now); the playtester then runs the folk play kit (one rendered session).", "since": "2026-10-21" }
- { "gate": "studio_ui", "ask": "The twelve swaps live only in the open Studio session: save and stage (Alt+P) are Aiden's; nothing is saved by the MCP.", "since": "2026-10-21" }

REPO FILES (all under T-Interactive/games/giant-pumpkin/; nothing committed; git shows 4 modified, 1 new)
- world/d413-90-folk-install.luau, 80,994 B: the engine (twelve units, modes status, models, build, apply, undo, rebuild, verify, hats, dress, snapshot, compare). One file; split for pasting.
- tools/d413-split-engine.mjs, 6,066 B (new): `node tools/d413-split-engine.mjs --out <dir>` cuts the engine at "-- ==== PART 2 ====" into part1 (31,485 B, djb2 943119893) and part2 (37,726 B, djb2 768394415), comments and indentation stripped, locals bridged through _G.D413Core. These are the two parts pasted. Selene 0 errors on both; StyLua parses.
- world/d413-22-folk-models.luau, 31,566 B, and tools/d413-pack-folk.mjs, 10,148 B (also `--kit` for the kit's mini registry).
- world/d413-91-folk-play-kit.luau, 37,331 B. d413-92 and d413-93 (.ps1) unchanged.
Loading: registry chunk, then part1, then part2 (edit MODE/ONLY/STATE/LABEL at the top of part2); afterwards `_G.D413Install.run("<mode>", {units}, state, label)`. Clear _G.D413Models, D413Core, D413Install, D413Snaps when done.

PLAY KIT CHUNKS FOR THE PLAYTESTER (world/d413-91-folk-play-kit.luau; one rendered session; DevPlayLock protocol; captures only by MCP screen_capture, one at a time, retry once)
0 (Edit) self-contained boxes attribute D413Boxes (tested here: set 19,065 characters, cleared) | 1 (Client) load probe: LoadingPhase log, Scriptable camera, clock = LOAD READ and cold-arrival read | 2 (Client) kit, defines _G.D413T | 2a rigTest("<rig>") for Host, Keeper, Fairgoer1-4: tags, idle FEET, walk-track FEET, BADGE, DRESS | 2b collide({14,20,26}) and sayHello(<rig>, 5.0, true) = SAY HELLO | 2c the WAVE per arm part (RIG at the top; cap found automatically) | 3 rota walk and Halloween clocks | 4 template clones in ClientFx.People (state, feet, badge; Rosie, Bert, parent, child at 0.8) | 5 face camera for MCP capture = FACE GLOW | 6 FairNpc = 6 tags read. All chunks parse (Selene 0 errors); the client chunks were not run (no frames).

DISCLOSURES
- During setup an early `find` from the worktree root listed two file names under the top-level gamemaster/ (stylua.toml, selene.toml). I opened, read and grepped nothing there and used games/giant-pumpkin/stylua.toml and selene.toml.
- The registry and engine paste chunks write only _G, so they carry the GameId assert; every chunk that wrote the place ran through the engine's guard (GameId, not running, DevPlayLock) or began with the three checks. A few read-only probes created temporary parts in workspace.D413Temp and destroyed them in the same call.
- Mixed states a publish could have seen: Theo rebuilt first (Theo new, the other nine original, the same kind of state as received), then all twelve new; late single-unit rebuild proofs (Fairgoer4, FolkChild, Marmalade, Host, StallBody) each left one original at home for under a second inside one call. Every call ended whole.
- The stall's first build ran as a standalone copy of the final function (the first engine paste had unusable boolean checks); the engine was then re-pasted from the final parts and rebuilt the stall to the same digest.

READY FOR REVIEW
