Filed by the Game Master from the agent's final message (its harness forbids report files). Game Master check: sha1 of make_gear.py 8d6624e5, gear-2.fbx 5fd1485b, gear_atlas_1.png ef57546e, gear_atlas_2.png 5269a4f5, gear-7-closeups.png 9ae1d82b, world/42 de8ed22b match the report; world_atlas 1-4, atlas-v4 and every earlier world batch unchanged against HEAD; gear-7-closeups.png looked at in full: the Knight shield has a straight top and closed rim, the Tank pauldron dome covers the arm.

=== EXPERIENCE REPORT ===
Run: voxelwars polish round, Slice 7 (class gear), REVISION 2 polish fix
Studio: none (I used headless Blender 5.1.1 only: no Studio, upload, Meshy or Blender MCP GUI)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-gear-r2-fix.md
Architecture: T-Interactive/games/voxelwars/architecture-gear.md (REVISION 2)
Mode: build

SUMMARY:
- Both faults you found are fixed at their root.
  - Shield flap: `heater_pts` dropped the top-left corner, so the outline's top ran on a diagonal. The body (built along -SH_U) and the rim (built along +SH_U) mirrored that diagonal in opposite ways. A blue flap stood 0.369 past the rim at one top corner, and the oak brace showed at the other.
  - Tank "grey plate": this was the arm block, not a stray face. The ellipsoid dome is too low to reach the arm's front, back and outer top edges, so the arm's corner stood out of the dome. The Knight Pauldron and Forager LeafMantle had the same fault.
- Check 16 ("clean geometry") is new in make_gear.py. It runs first on all 23 pieces and stops the run (exit 3) before anything is written. It flagged 17 pieces in total, and all are fixed. It passes 23/23 now.
- Re-run of all checks: 1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 15 and 16 pass. Check 5 (sweep) and check 14 (read at 30) still fail, as they did before. However, the fuller shoulder domes make the sweep worse (#1).

FIXES PER PIECE (all in tools/models/make_gear.py):
- Knight Shield
  - `heater_pts` now returns to (-0.55, 0.70), and a mirror-symmetry assertion guards it.
  - The rim boxes are mitered at the corners. The rim's outer top corners were open notches before.
- Shoulder domes: the new superquadric (`sq_blob`, `sq_value`, `sq_normal`, `sq_ring`, `sq_plan`). `dome`, `on_dome`, `rim_ring` and `shell_band` take `ex=(p, q)`.
  - Knight Pauldron: ex (3, 4). The edge band moved 0.012 outward so check 13's relief still passes.
  - Tank PauldronR/L: ex (2, 4). The plan stays round and only the crest flattens; the rim ring and emblem follow it.
  - Forager LeafMantle: ex (3.5, 4) and radii (0.48, 0.42, 0.49). Crest 1.244.
  - All crests stay at or under 1.25, with the same helm, cape and inner cuts.
- Hats: the head's top edge and corners stood out of all three crowns. `rounded_cap` gained `r_side`.
  - Builder Cap: r_side 0.10, and the six seams now follow the new shoulder.
  - Miner HardHat: r_side 0.08 and the crown is 0.09 lower. The ridge, lamp and brim are a size smaller. The side rivets were moved onto the dome; they had floated 0.04 off it.
  - Forager Bandana: r_side 0.11, 0.01 wider and 0.02 taller, with the folds raised to match.
- Brawler Headband: the back-knot tails pointed up into the knot, and their frays floated 0.33 below. The tails now hang down.
- Builder ToolBelt
  - The pouch backs are closed; they were open below the torso.
  - The flap studs moved up 0.02 and the pouch rivets up 0.03; both overhung edges.
- Builder GloveL: both cuff rings are closed underneath.
- Miner OreSack
  - A leather "hanger tab" now joins the belt to the hip ring. The whole sack had floated 0.05 off the belt.
  - The belt top is 0.03 higher, to keep check 7 passing.
- Miner Lantern: two lugs on the frame carry the bail pivots. The lantern had hung free of its bail.
- Scout CompassBracer: the needle is now 0.016 thick. At 0.006 it was thinner than two weld gaps and turned inside out.
- Forager ForageBasket: the lower strap end is closed at the back.
- Medic MedBelt: the pouch back is closed.
- Tank GauntletL: the two rivets now sit on the cuff lame's face; they had floated 0.05 off it.

CHECK 16 (fails the run on this class of fault):
- What it checks:
  - islands: groups of solids touching neither the part nor the rest of the piece.
  - single-sided faces: backward rays escape. Weld-rule lips and grazing slits are excluded. 25 rays per face, threshold 20%.
  - zero thickness: any visible solid under 0.008.
  - normals: flipped winding, degenerate faces, inverted weld shading.
  - declared outline envelopes (`comp(..., envelope=)`): the shield body, rim and chevron use `heater_excess`.
  - R2 box: excess must be ≤ 0.12.
  - cover: a cap (shoulder slot or HidesHair hat) must keep its part's top edges inside, outside the shoulder_cuts openings.
- First pass flagged 17 pieces: Brawler Headband, Builder ToolBelt/GloveL/Cap, Miner OreSack/Lantern/HardHat, Scout CompassBracer, Knight Shield/Pauldron, Forager ForageBasket/LeafMantle/Bandana, Medic MedBelt, Tank PauldronR/L/GauntletL. Now 23/23 PASS.
- Proof: I put back the old `heater_pts` and the ellipsoid domes. The check then fails the Shield ("shield body stands 0.369 past its outline") and all four shoulder pieces ("top edge stands out of the shell", 56-67 of 82 samples).
- `VW_GEAR_CLEAN_ONLY=1` runs check 16 alone in about 10 s.

BUILT:
- ScreenGuis: none. Elements: 23 gear meshes. FX templates: 0.
- The final run took 1241 s with the sweep. Check 1 frozen: 42 files, 0 changed.
- Geometry changed on the 17 pieces above.
- Geometry is byte-identical (vertex and face hash against the committed gear-2.fbx) on 6 pieces: Brawler Sash, Brawler WrapL, Scout Neckerchief, Scout Goggles, Medic ArmBand, Medic HeadMirror.
  - Their UVs still moved: every class has a changed piece, so all 8 cells re-packed and both sheets changed.
- Atlas: `VW_ATLAS_GEAR=1` re-rendered only the 8 Class_ cells. Other pixels changed: 0. atlas-v4 unchanged. icons-v5.json is identical.
- Mobile check: n/a. Console clean: n/a.

FILES WRITTEN (sha1):
- tools/models/make_gear.py 8d6624e513a4018feb6ed12f4258e8b42e7acdcd
- world/42_file_gear.luau de8ed22b8e7a9913c10683e5ea1e740f7435a0a8 (preview, ids 0)
- art/gear/gear-2.fbx 5fd1485bb9b1baf652df816b0485d74fbd0e9839
  - The task named gear-1.fbx. That file is the R1 export, left untouched for archiving (ea314998…). gear-2.fbx is the R2 file that 42 imports.
- art/gear/gear.blend 598748f323fca25e42bea754792e71ed758e04c3
- art/gear/gear_atlas_1.png ef57546e8b2012e6b2a5ee8882d74cb0f60beb51 (pixel d39b117df3d32b27d5c8518bbcc6e27293b62259)
- art/gear/gear_atlas_2.png 5269a4f5bbdf31d07efdd7b29aac0550aa883176 (pixel 617ff3032f75a1c1e72543b10150d56a2915ac21)
- art/gear/gear-manifest.json 5e407198b9d8760ba670ea535beca1788d29f2a8
- art/gear/gear-checks.json a3d36950b2a772652f052daebea788a68c297b13
- Stills:
  - gear-1-portraits ab508b342a6300b7ed1bbb2979b893a7a9d35bf4
  - gear-2-lineup 013ef2d3a90e01f26e2d23fd33db47a2b82d1a52
  - gear-3-back cf2dd84213720236634de89ea225efb810022884
  - gear-4-hats cf486b42b47e13a3e425698796598b4aeb17025f
  - gear-5-contact c66b2434fec6c95f4a48b4fc3f1610c109f4b7c3
  - gear-6-compare fcc7ace094ce46a78909a639f32413bb028d547b
  - gear-7-closeups 9ae1d82bbdd322f6d9473fe37c51148df46a6028
  - gear-8-thirty 04cff49c607552dc502cf3cd59b074d28f1deafb
  - gear-9-before-after 4a7ed4899ab3dccbcb988943e014c7111ba4fdb0
  - gear-10-motion fdb59287fa5d644d196f94572d0076da87e4260f
  - gear-11-sheets 56c8ebaf11ca72ab0d7f457afcdcdd428c181d32
  - knight-card-strip 7812b09b4e24fca839486ad1aadffaa966779d1b
- art/icons/atlas-v5.png 173fcbf847aa78d5f419338af1c7e9fe3fc948b6 (pixel 78eaefce894dd8f4bf94e3787c7d13ac5e9021b2)
- art/icons/atlas-v5-proof.png 7c3da728c2312a28d20347367be2832575bb4256
- Unchanged:
  - tools/models/make_atlas.py 42b50c62856144a81acb642b29b7666a2c223e7b
  - art/icons/icons-v5.json 561e9535e49498b09787ac2861fa3862e469a1f4
- Not touched: tools/world, art/world.

CHECK NUMBERS (before → after):
- Class tris:
  - Builder 2176→2323
  - Miner 2694→2832
  - Knight 2332→2371
  - Forager 2245→2291
  - Tank 2730→2750
  - Scout 2465→2471
  - Medic 2523→2529
- All classes are under the hard limits (3600 per class, 1800 per piece).
- Miner Lantern is 1138 tris against its soft target of 1000, because of the bevelled lugs.
- Texels: the card-110 target is still missed by the same 4 classes. Knight 112.5, Builder 96.7, Miner 102.5, Forager 91.7, Tank 91.2. All stay at or above 90.
- Check 7: Miner bare-of-head 0.509, which passes. The covering hard hat had pushed it to 0.459, so I lowered the hat and raised the belt.
- Check 11: crests ≤ 1.25 and innerTopPoints 0 on all 4 shoulder pieces.
- Check 12 (shield face): card 0.924, lineup 0.922, front 0.910.
- Check 14 fails exactly as before: Brawler 1.26%, Scout 1.08%, Medic 1.14%.

OFFSET CHANGES:
- None. Seats and offsets are unchanged for all 23 keys, and the scripter changes nothing.
- Built size and centre changed for the 17 pieces; the manifest and 42 carry them. The largest changes:
  - HardHat: size (1.70, 0.558, 1.938), centre y -0.164.
  - LeafMantle: z size 1.076.
  - Tank pauldrons: z size 1.136.
  - Headband: y size 0.483.
- Informational centre deltas from R2 that are over 0.06: HardHat 0.061 and ForageBasket 0.061. The Headband dropped off this list.

STILLS: I looked in full, at close range (crops), at gear-7, gear-1, gear-2, gear-9 and knight-card-strip, and also at gear-3, gear-4 and the atlas proof.
- The shield has a straight top and a closed rim, with no flap.
- The Tank dome now covers the arm. Only the designed helm-clearance strip shows.
- The hats cover the head top. The tails hang down, and the sack and lantern are attached.

PRINCIPLES CHECK:
- 1 World first: PASS. The gear is worn on the body; there is no panel.
- 2 Show, don't tell: PASS. Check 7 passes for all 8 classes.
- 3 Every action answers back: RISK. The fuller shoulders clip more in dances (#1).
- 4 One clear goal: PASS. No UI.
- 5 The fair is alive: PASS. Out of scope.
- 6 Players' words: PASS. No text on the gear.
- 7 Phone first: RISK. Check 14 is unchanged: Brawler, Scout and Medic read by colour only (#3).
- 8 Calm, kind and honest: PASS. The free Knight gear stays distinct from the paid helm and cape (check 9 passes). No gold or glow.
- 9 Test hooks never shape the UI: PASS. Names Gear_<Class>_<Piece> are unchanged.

HANDOFF:
- art/gear/gear-manifest.json and world/42_file_gear.luau (build): 23 elements, 0 moments, 2 open questions.
- Game Master:
  - (a) Archive R1 gear-1.fbx and gear_atlas.png.
  - (b) Upload gear_atlas_1/2.png (and atlas-v5.png), using the pixel sha1s above, and write uploaded-gear.json.
  - (c) Re-run make_gear.py; it writes the real 42.
  - (d) File > Import 3D of gear-2.fbx, then run 42 and expect filed 23, missing 0.
  - The R2-report sheet ids are now stale; do not upload the earlier sheets.
- Gear_<Class>_<Piece> ← 42: worn per class | motion none | sound none | fx none.

ISSUES:
#1 [HIGH]: The fuller shoulder domes raise sweep clipping
Location: gear-checks.json "5_sweep"; gear-10-motion.png
Expected: no worse than R2. Actual (strict fails, loose runs over):
- Forager 195/28 → 628/44. Card frame Class_Forager@0: the pad goes into the Head (excess 0.115; was 0.004). The card render looks clean.
- Tank 1212/29 → 1393/57.
- Knight 1667/36 → 1724/60.
- Cape excess rose: Tank 0.074→0.157, Knight 0.053→0.131.
- The other classes are about the same.
Impact: more pauldron and mantle clipping into the Knight helm, the head and the cape in dances and arm-up poses. Covering the arm's top edges and keeping clear of the swept helm pull in opposite directions.
Fix: architect. Rule on the open R2 #1 (helm and shoulder clearance). My proposal: Forager x_in -0.20, plus a flat front and back cut at |z| 0.45 above y 1.0 on all domes. Then experience-designer re-runs the sweep, which takes about 20 minutes.

#2 [MEDIUM]: The hat crowns are boxier and the Miner hard hat sits lower
Location: Builder Cap, Miner HardHat, Forager Bandana
Expected: hats that cover the head. Actual: the side edges round at 0.08-0.11 instead of 0.18-0.36. The hard hat crown is 0.09 lower and its lamp is a size smaller.
Impact: a visible style change at Gate G, though it fits the blocky head.
Fix: Aiden looks at gear-1, gear-2 and gear-4.

#3 [MEDIUM]: The read at 30 studs is unchanged from R2 #2
Location: gear-checks.json "14_thirty". Brawler, Scout and Medic are still under 2.5%.
Fix: architect.

#4 [LOW]: Miner Lantern is over its soft triangle target
Location: Gear_Miner_Lantern. Expected ≤ 1000. Actual 1138 (the lug bevels).
Fix: experience-designer. Set the lugs' bevel to 0 on the next run.

#5 [LOW]: The still captions are still wrong (R2 #6)
Location: gear-8-thirty and gear-10-motion.
Fix: experience-designer, next run.

#6 [LOW]: The task named gear-1.fbx, but I re-exported gear-2.fbx
Location: art/gear/gear-1.fbx is still the R1 file (ea31499865c862a7dea77d803919d7dc0160c1e5).
Fix: Game Master. Confirm, and archive R1.

WAITING ON AIDEN:
- Gate G: re-look at gear-7-closeups, gear-1-portraits, gear-2-lineup, gear-9-before-after, knight-card-strip and gear-4-hats.
- Design question: accept more dance clipping on the Knight, Tank and Forager shoulders in exchange for no arm showing through (#1), or should the architect trade them differently?
- studio_ui: Import 3D of gear-2.fbx (HANDOFF d).

READY FOR REVIEW
