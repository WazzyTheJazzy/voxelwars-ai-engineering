=== EXPERIENCE REPORT ===
Run: VoxelWars polish round, slice 5 (world), phase two: the rest of the hub
Studio: none (Blender only, headless; Studio not touched)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-polish-hub-kit.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md ("After your yes": the rest of the hub, 6 mode statues), plus the coordinator's brief
Mode: build (a Blender kit extension; no Studio)

SUMMARY: The kit now covers the rest of the hub. That is 43 new pieces (48 meshes, 19,440 triangles counted against
budgets) in six new batches (batch-4 to batch-9):
- six gold words
- six mode statues on one plinth design
- library, hall, garden, shop, forge, stage, yard and walkway dressing
- three hanging cliffs, roots and rim rocks
All 37 untouched Gate B meshes keep their digests, batch-1 and batch-2 are byte-identical, and the 22 old atlas cells
are byte-identical in the new PNG.
- T39: fixed (the manifest is now in the filed +Z frame).
- T40: fixed by a UV-only change to one mesh, which imports alone from fix-t40.fbx.

IMAGES (I looked at both):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\statues-still-1.png
  The six statues in a row on a plaza floor at dusk: 7 studs apart, camera at eye level 5.4, 25 studs back, FOV 70.
  Lantern posts and braziers stand at the ends and the character is beside them for scale.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\contact-sheet-2.png
  All 43 new pieces at true scale beside the character, labelled by key, neutral grey.
- What I changed after the first look:
  - Duels: the swords hid behind the shield, so they now cross in front of it with broader blades.
  - Spleef: the shovel was too thin to read at 40 studs; it is now bigger and leans further.
  - Sheet framing: the hanging cliffs were cut off; the sheet now frames what hangs below a piece's origin.

T39 (front and centres), fixed:
- What Studio shows: a filed model's pivot is its main mesh's pivot, and Model.WorldPivot is ignored once a PrimaryPart
  is set. That pivot sits at the origin turned half about Y.
- So PivotTo(identity) turns the stored parts (front -Z) into a piece whose front, and a word's readable face, is +Z,
  with its right-hand side (seen from the front) at +X. That matches everything Gate B showed: awnings in front of the
  bays, End_R at the right end of the run, words readable from +Z.
- The likely cause: Import 3D leaves each MeshPart's PivotOffset at the file origin, and 49's half turn carries it.
  This is inferred, not watched; the new 49 reports every model's pivot.
- manifest.json is now version 3, with "front": "+Z", "right": "+X", "frame": "pivot". Every centre, box and point is
  in that frame: authored (x, y, z) becomes (x, z, -y), so the old centres have x and z negated. Rows default to
  front "+Z" ("any" is unchanged).
- The docstrings in make_world_kit.py now say the same. I also corrected the stale "(the manifest says -Z)" line in
  world/README.md.
- 49 keeps the stored, pre-turn numbers its formula has always used, so filing again rebuilds the Gate B models exactly
  (checked: all 152 lines of today's PIECES table reappear verbatim, in order).

T40 (Tree_Small_Yellow's brown patch), fixed with no atlas cell moved:
- The core of the small tree's canopy used one dark texel (leaf_yellow t 0.1). With only 8 clusters it shows through.
  Its core is now painted as shaded gold leaves (leaf_yellow t 0.3 to 0.55, mapped like the clusters).
- Only Tree_Small_Yellow_CanopyLow's UVs change. Its shape, the trunk and both large trees are as uploaded.
- batch-3.fbx is rewritten because it holds that mesh; its other 15 meshes keep their digests. Do not re-import
  batch-3. Import art/world/fix-t40.fbx (that one mesh); 49 replaces the kit's canopy by key.
- The two yellow trees already placed in MapV2.LockerBooth are clones and keep the old canopy until 52_v2_locker is
  re-run (or their canopy is swapped).
- In statues-still-1 the yellow tree behind Duels shows no dark patch.

HOW I PROVED THE FROZEN KIT IS UNCHANGED:
- Meshes:
  - FROZEN_DIGESTS in the script holds the 38 uploaded digests. The run stops on any change except the one named in
    CHANGED_ON_PURPOSE (the T40 canopy), and also stops if that one did not change.
  - Log line: "37 Gate B meshes keep their digests".
- Batches: a batch is exported only when one of its meshes is new or changed and differs from the manifest on disk.
  - batch-1.fbx and batch-2.fbx still hash 52982f39... and dcb64ecb..., as before.
  - A second full run rewrote nothing: every FBX, the manifest and the atlas were byte-identical.
- Atlas, in three steps:
  1. FROZEN_CELLS (pasted from the upload) must equal the Gate B packing, and painting only those cells must give
     sha1 da7ffdcbebc98142f26e695568405dd867c66f9d (the uploaded value). The run stops otherwise; it gave exactly that.
  2. All 22 frozen cells, gutters included, hold identical values in the new atlas.
  3. After saving, the new PNG's bytes in every frozen cell (gutters included) equal the uploaded PNG's. The script
     checks this at run time, and I checked it again with PIL against a backup of the uploaded file: 240,768 pixels
     changed, 0 of them inside a frozen rect.
- Sky faces: verified against the files and never rewritten (largest difference 1/255, PNG rounding).

ATLAS: still 1024 x 1024, now 43 cells: 22 frozen and 21 new, at explicit rects in the free area. check_cells stops
the run if any gutter-padded rect touches another or leaves the sheet.
- New cells:
  - banner cloths: cloth_blue, cloth_green, cloth_gold
  - books, paper, wax, velvet, linen, turf, steel, snow, tnt, felt, glass, water
  - shield, burlap, target, cliff (strata), leaf_olive
  - ashlar (dressed stone, for the plinths and the hearth)
- Free now: about 9% of the sheet (gutters counted). The largest block is 120 x 112 at the bottom right.
- New sha1 35599a0d2056bebf50a13d5a579123d4be500cf2. The Game Master uploads it and writes the WorldAtlas row.
- OLD_ATLAS_IDS = [102998474751872] stays in the script, so 49 knows what to repoint.

PIECES AND TRIANGLES (counted; panes not counted, as before):
- Words (batch-4, kind word, budget 1,500; one bevel step, gold faces flat behind a support loop):

  | Piece | Triangles | Capitals | Size (studs) | Back |
  |---|---|---|---|---|
  | Word_CLASSES | 1,364 | 3.6 | 23.3 x 3.75 | yes |
  | Word_INDEX | 793 | 3.6 | 16.6 | yes |
  | Word_SHOP | 845 | 3.6 | 13.6 | yes |
  | Word_CHESTS | 1,206 | 3.6 | 20.7 | yes |
  | Word_UPGRADES | 1,391 | 3.2 | 25.1 x 3.3 | no |
  | Word_TRAINING | 1,263 | 3.2 | 23.7 x 3.3 | yes |

  - All are 1.2 deep.
  - Why these sizes:
    - LOCKER's 3.6-stud capitals make every stall sign one set, and PLAY (6) stays the largest word in the hub.
    - At 60 studs a 3.6 capital is about 3.4 degrees, about 44 px on a 900-px-tall screen at FOV 70; at 40 studs it is
      about 66 px. A 3.2 capital is about 39 px at 60.
    - The two eight-letter words drop to 3.2 so they stay about 24 to 25 studs on a 30-stud front, with room each side.
  - UPGRADES over budget: with a back it came to 1,608, so it has none. Mount it against a wall or a roof slope, never
    free-standing.
  - New letters: I, H, N, D, U, G, S, T, X, in the same lettering.
  - New words build with fold-safe insets, and their zero-area slivers are removed. PLAY and LOCKER keep the old path,
    so they stay byte-identical.
- Mode statues (batch-5, kind statue, budget 2,200):

  | Piece | Triangles | Height (studs) |
  |---|---|---|
  | ModeStatue_BedWars | 974 | 9.55 |
  | ModeStatue_SkyWars | 874 | 11.19 |
  | ModeStatue_Duels | 796 | 9.22 |
  | ModeStatue_TNTRun | 670 | 9.06 |
  | ModeStatue_Spleef | 508 | 11.31 |
  | ModeStatue_MurderMystery | 846 | 9.70 |

  - Library and hall (batch-6): Bookshelf_Tall 226, Book_Stack 40, Lectern_Open 278, Candle_Cluster 306 (+ pane 36),
    Pillar_Stone 150, Arch_Timber 332, Weapon_Rack 258, Banner_Blue, Banner_Green and Banner_Gold 144 each (rod 72 +
    _Cloth 72).
  - Garden, shop and upgrades (batch-7): Bench_Wood 216, Well_Stone 401, Planter_Box 256, Bush_Round 196,
    Hedge_Block 313, Barrel 204, Sack_Grain 190, Anvil 296, Grindstone 263, Forge_Hearth 240 (+ Forge_Hearth_Embers
    16).
  - Stage, yard and walkways (batch-8): Curtain_Drape 496, Stanchion_Rope 280, Target_Archery 170, Training_Post 188,
    Path_Stones 228, Signpost 68.
  - Island underside (batch-9, kind cliff, budget 700): Cliff_Hanging_A 569, Cliff_Hanging_B 420, Cliff_Hanging_C 378,
    Cliff_Edge_A 340, Roots_Hanging 176 (kind plant).
- Totals: one of each new piece is 19,440 counted (19,492 with the two panes). That is below the 30,000 I had room for.
  I kept it light for phones, and the statues still have about 1,200 triangles each of headroom if Aiden wants them
  richer.

MODE STATUES:
- Plinth: one design for all six.
  - A 5.2-square dressed-stone step, a 4.4-square body, a gold band and a 4.9-square cap, 3.9 tall. Every face is flat
    with a support strip; the weld check gives 0% bend.
  - The plinth front carries nothing. One Collision_1 box (5.2 x 3.9 x 5.2) covers it.
- Sculptures: painted colour, not bronze. The colours come from the game's own mode icons (tools/icons/make_icons.py),
  and colour reads clearly at dusk in the still.
  - Bed Wars: the red bed with a white pillow, tilted up 30 degrees on two gold rests so the cover faces the plaza,
    with an arched headboard and gold knobs.
  - Sky Wars: an island floating 0.4 above the plinth: green turf over earth and rock strata, an orange tree, a chest
    with a gold band.
  - Duels: two broad crossed swords, points up, in front of a round blue shield with a gold ring and boss.
  - TNT Run: the icon's red TNT block with a white band and three dark marks (no letters) and a fuse, on a 3 x 3 floor
    of the game's stone blocks, one tile fallen and one tipping.
  - Spleef: a big shovel (dark handle, steel blade) stuck in a stack of the game's snow blocks, with two snowballs.
  - Murder Mystery: the icon's magnifying glass (steel rim, pale blue lens with a glint, dark handle) standing on its
    handle, with a detective's felt hat at its foot. No weapon.
- Points (filed frame):
  - PromptPoint (0, 2.5, 2.8): the plinth front's centre, 2.5 up, 0.6 in front of the face.
  - LabelPoint (0, top + 1.5, 0). Its y is 11.053, 12.694, 10.718, 10.561, 12.813, 11.2 in the order of the table
    above.
  - Nothing on a statue carries text.

PROPS: PLACEMENT NOTES FOR THE WORLD-BUILDER (filed frame, front +Z):
- Words:
  - Each sits on its origin at its foot line, centred. Put CLASSES, INDEX, SHOP, CHESTS and TRAINING on their fronts or
    ridges like LOCKER.
  - UPGRADES goes against a wall or roof only.
- Library:
  - Bookshelf_Tall: 6 x 9 x 1.6, open back, goes against a wall; the spines are painted with gold bands and no titles.
  - Book_Stack: for desks and shelves.
  - Lectern_Open: 4 tall, with ruled pages and no writing.
  - Candle_Cluster: 1.8 tall, a light only.
- Classes hall:
  - Pillar_Stone: 11.8 tall.
  - Arch_Timber: 12 wide and 11.7 tall overall; the opening is 7.6 x 9.3. It frames a door or a stall.
  - Weapon_Rack: wooden practice swords with round ends and quarterstaffs, nothing sharp.
  - Banner_Blue, Banner_Green and Banner_Gold: the same build and Hinge as Banner_Red.
- Garden:
  - Bench_Wood: 5 wide, seat at 1.6. Its collision covers only the seat block; there is no Seat.
  - Well_Stone: 4.7 across, 7 tall.
  - Planter_Box: 4 x 1.6.
  - Bush_Round: 3.7 x 2.2.
  - Hedge_Block: 6 x 2.7 x 2.1; it steps by 6 along X.
- Shop and upgrades: Barrel, Sack_Grain, Anvil (horn toward +X), Grindstone.
- Forge_Hearth:
  - Its pocket is 5.3 x 5.3 and its floor is HEARTH_FLOOR = 2.0 above the origin.
  - Put the origin at (70, 201.5, 24), 2.0 below the kept Coals' base at y 203.5. The coals' top then stands 0.4 above
    the rim.
  - ForgeBase and its four rims are not kept, and the hearth replaces them. Remove or leave them out, or the pocket
    floor fights with ForgeBase's top.
  - Fire is at (0, 3.25, 0), just above the coals.
  - Forge_Hearth_Embers is a thin Neon ridge in the 0.15 gap round the coals and carries the Glow. I added it so the
    light sits at the coals, not at the hearth's middle 7 studs up.
  - Nothing is named Coals.
- Chest stage:
  - Curtain_Drape: 11.6 wide, 10.5 tall, velvet with a gold fringe, gold tie-backs, two-sided, no collision.
  - Stanchion_Rope: posts 4 apart, rope sagging to 1.8.
- Yard: Target_Archery (4.3 tall, face toward +Z) and Training_Post (6 tall, a pell with straw bands and arms).
- Walkways and spawn:
  - Path_Stones: six stones over 9 studs along Z, tops 0.11 to 0.13 above the floor, no collision; steps by 9.
  - Signpost: three blank arrow boards, no text. Bench_Wood works here too.
- Island underside:
  - Cliff_Hanging_A (37 x 30 x 30, with a spur), _B (19 x 40 x 17) and _C (29 x 22 x 24, two lobes) hang from their
    origin. Set the origin a stud or two up into the stone underside at y 145. CastShadow is off, with no collision.
  - Roots_Hanging hangs the same way, 4 to 9 long; put it under the earth layer's lip or a cliff's.
  - Cliff_Edge_A: 10.6 x 3 x 4.2 rim rocks with one box. Turn their front (+Z) to the void, outside the walkable 160 x
    144.
- Names: no piece or child is named PortalFace, SpawnLocation, Beam, Coals, Bays, Pedestal, Plate, Screen, Statue or
  BoardGui, none ends in PromptAnchor, and none starts with Board_ or Bay_.
- Nothing dropped. Added: Forge_Hearth_Embers (a pane mesh, explained above).

MANIFEST (art/world/manifest.json, version 3): every new row has key, piece, role, main, batch, tris, sizeStuds,
centre, front, castShadow, collide, boxes, neonColour, light, points (Fire, Hinge, PromptPoint, LabelPoint) and digest,
in the pivot frame, plus all 43 cell rects. castShadow follows the 3.5-stud rule, with cliffs, roots, path stones,
candles and the book stack off.

FILING CHUNK (the generator in make_world_kit.py; world/49_file_worldkit.luau is written once uploaded-world.json's
WorldAtlas row has the new id and sha1 35599a0d...):
- Preview with id 0: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\49_preview.luau
  (asserts and stops). selene 0 errors, 0 warnings.
- Files every new piece exactly as today, idempotently. Gate B models are rebuilt with the same numbers and never
  duplicated.
- Fixed a re-run hazard. The search for fresh imports now skips ServerStorage.MapV2 and Workspace.Map, and any MeshPart
  whose MeshId equals the filed kit mesh's. Before, a second run would have pulled MapV2's placed meshes, which are
  named by key, back into the kit.
- Pivot (T39): reads the pivot of a filed Gate B model (Word_PLAY first) and gives any new model, or one whose main mesh
  was re-imported, the same pivot through PrimaryPart.PivotOffset. It never touches a Gate B model; it lists any whose
  pivot differs.
- Repoints TextureID from any OLD_ATLAS_IDS id to the new one on every MeshPart under ServerStorage.WorldKit and
  ServerStorage.MapV2, and counts any left elsewhere.
- Adds PromptPoint and LabelPoint like Fire and Hinge (Visible = false), and the Glow lights (Enabled = false) on
  Candle_Cluster_Pane and Forge_Hearth_Embers.
- Reports models (total and new), meshes filed and kept, missing, copies ignored, containers removed, the pivot source
  and how many pivots it set, attachment counts, and the repoint counts.

IMPORT STEP (Game Master):
1. Upload art/world/world_atlas.png (sha1 35599a0d2056bebf50a13d5a579123d4be500cf2). Write the WorldAtlas row with the
   new id and sha1 and keep the old id's history note. Rerun make_world_kit.py; it now writes world/49 and rewrites no
   FBX.
2. Import 3D with the same settings as Gate B: Scale Unit Stud, Merge Meshes off, everything else default. Do not
   change World Forward or World Up: the shared pivot depends on them.
3. Expected meshes and triangles per file:

   | File | Meshes | Triangles |
   |---|---|---|
   | batch-4.fbx | 6 | 6,862 |
   | batch-5.fbx | 6 | 4,668 |
   | batch-6.fbx | 14 | 2,058 |
   | batch-7.fbx | 11 | 2,591 |
   | batch-8.fbx | 6 | 1,430 |
   | batch-9.fbx | 5 | 1,883 |
   | fix-t40.fbx | 1 | 1,037 |

   That is 48 + 1 meshes. Do not import batch-1, batch-2 or batch-3 again.
4. Run 49 in Edit. Expect:
   - "73 models (43 new)", filed new=49, existing=37, missing=0
   - "pivot: Word_PLAY; set on 0 model(s); differing and left alone: none" (more than 0 set means the importer behaved
     differently, and 49 corrected it)
   - attachments Fire=2 Hinge=4 LabelPoint=6 PromptPoint=6
   - repointed WorldKit=0 (filing already set it) and MapV2 = every placed non-Neon mesh; old id elsewhere=0
5. Checks after import:
   - (a) PLAY and LOCKER in MapV2 look exactly as before on the new atlas.
   - (b) Clone one statue to an identity pivot: the plinth front and the PromptPoint face +Z.
   - (c) Look close at a new word under a crossing sun: gold faces flat, sides soft.
   - (d) The banners' cloths sway.
   - (e) Seat Forge_Hearth over the coals at (70, 201.5, 24).
   - (f) Run 52 again, or swap the two yellow trees' canopies in MapV2.LockerBooth, for T40.

LIGHTS (rows for MetaConfig Glow.Lights, keyed by mesh name like today):

| Mesh | Range | Brightness | Colour | LowEnd | Wobble |
|---|---|---|---|---|---|
| Candle_Cluster_Pane | 8 | 1.2 | #FFC46B | false | true |
| Forge_Hearth_Embers | 18 | 2.2 | #FF9448 | true | true |

EFFECTS SPEC (the same conditions as before: hub only, Polish on, not in a match, Training or CutsceneHidden):

| Effect | Where | Normal | Low-end |
|---|---|---|---|
| ForgeFlame | ParticleEmitter on Forge_Hearth.Fire | Rate 24; Lifetime 0.6 to 1.0; Speed 3 to 6 up; SpreadAngle (35, 35); Size 1.8 > 0.3; LightEmission 1; colour #FFD27A > #FF7A2A > #7A2A10; Transparency 0.15 > 1; ZOffset 0.5 | Rate 12 |
| ForgeEmbers | second emitter on the same Fire | Rate 6; Lifetime 2 to 3.5; Speed 3 to 5; Spread 30; Size 0.14 > 0.05; LightEmission 1; Drag 1.2; Acceleration (0.3, 0.8, 0); colour #FFB04A | Rate 3 |
| ForgeGlow | Glow on Forge_Hearth_Embers | Range 18, Brightness 2.2, the brazier's ±8% wobble | on, no wobble |
| CandleGlow | Glow on Candle_Cluster_Pane | Range 8, Brightness 1.2, ±8% wobble; light only, no particles | off |
| BannerSway | Banner_Blue/Green/Gold_Cloth already match ^Banner_.+_Cloth$ | as for the red banner | off |

- HubWorldFx's Fire.Parent ("Brazier_A") must learn Forge_Hearth too (a list).
- Tag the Forge_Hearth model AudioFire for the crackle.
- The forge adds at most about 40 live particles.
- The statues carry no effect; the prompt and the live count label are code.

CHOICES YOU DID NOT GIVE ME:
- Painted colour from the icons, not bronze.
- One ashlar cell for the plinths and the hearth: the trim-sheet stone blurs on faces wider than a beam.
- Duels has the swords in front of the shield: behind it, only their tips showed.
- UPGRADES has no back face, for budget.
- The gold banner uses a red border and device, so it doesn't vanish into the gold trim.
- Forge_Hearth_Embers carries the forge's light, so the light comes from the coals.
- Hanging pieces have their origin at the top.
- Path_Stones have no collision.
- New words are built fold-safe. I found that the Gate B letters' insets fold too, at the small flared feet; it is
  harmless there (0% bend in the weld check), so they stay as uploaded.
- Batch export skips anything unchanged since the last run, so the rerun after the upload churns nothing.

WHERE THE STILLS FLATTER ROBLOX: everything in the Gate B list still holds: crisp shadows, Blender bloom, soft
unshadowed point lights, 64-sample anti-aliasing, a full-resolution atlas, pure diffuse, fog in place of Atmosphere,
no grade. New this round:
- The lens glint and the steel highlights are painted, so they don't move with the view.
- The forge's Neon embers and the candles' flames are only on in the sheet, not in the still.
- Statues are lit by the still's sun from behind the camera. In the hub, a plinth facing away from the sun shows its
  gold band dark.

CHECKS RUN:
- Budget stop: the first run stopped (exit 1, "BUDGET EXCEEDED: Word_UPGRADES 1608 / 1500; Bench_Wood 456 / 320").
  Both are fixed.
- Deterministic: two consecutive headless runs gave the same atlas, manifest and FBX bytes. This round I did not run it
  in the open (MCP) Blender.
- Re-import and weld simulation (scratchpad\check_kit.py, angle weighted, all 9 batches): 86 meshes OK by name,
  triangles, size and UVs in 0..1.
  - Front faces bent: 0% on all 8 words, the TNT Run and Murder Mystery statues and the plinth. Elsewhere the bend is
    in the soft parts on purpose: bed cover 9%, Duels blades and shield 27%, Spleef 5%.
  - The bookshelf's spine faces still bend about 55%, because its plain quads share corners with the side boards.
    That's acceptable for timber.
- Letter outlines: no self-crossing in any new word with the fold-safe inset.
- selene on the filing preview: 0 errors, 0 warnings.

PRINCIPLES CHECK:
- 1 World first: PASS. Every hub zone now has its gold word on its front and dressing that says what it is: books,
  forge, curtain, targets. The modes are statues in the world, not a menu row.
- 2 Show, don't tell: PASS. Each statue is its mode's icon in 3D and carries no text. Words only confirm the zones.
- 3 Every action answers back: RISK. The kit is static. PromptPoint, LabelPoint, Fire, Hinge and the Glow lights are the
  hooks, and the prompt, count label, flame and sway are code still to come.
- 4 One clear goal: PASS. PLAY stays the largest word (6 against 3.6); the statues sit at eye height with a live count
  above.
- 5 The fair is alive: PASS for the kit, RISK in game. The forge flame, candles and three more swaying banners are
  specified; nothing moves until code.
- 6 Players' words: PASS. Only the game's own zone names; signposts and pages are blank.
- 7 Phone first: RISK. 19,440 triangles for one of each, CastShadow off on small and far pieces, and one atlas. Not
  measured on a phone.
- 8 Calm, kind and honest: PASS. Practice swords on the rack, no blades on the props, a hat and a lens for Murder
  Mystery, harvest not Halloween.
- 9 Test hooks never shape the UI: PASS. Names are by key, no kept names are used, and attachments carry no visuals.

HANDOFF:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\tools\world\make_world_kit.py
  (about 5,000 lines). It writes:
  - art\world\batch-4.fbx to batch-9.fbx and fix-t40.fbx; batch-3.fbx rewritten for T40
  - art\world\manifest.json (version 3)
  - art\world\world_atlas.png
  - art\world\contact-sheet-2.png and statues-still-1.png
  - world\49_file_worldkit.luau, once the atlas is uploaded
- world\README.md: the kit-orientation line is corrected.
- For luau-scripter:
  - the two Glow rows and the effects spec above
  - HubWorldFx learns Forge_Hearth
  - the statues' ProximityPrompt goes on PromptPoint and the live count on LabelPoint, both at run time
- For world-builder: the placement notes above, the T40 re-run of 52, and ForgeBase and its rims replaced by
  Forge_Hearth.
- Open questions: none blocking.

ISSUES:
- #1 [MEDIUM]: The pivot cause is inferred
  Location: ServerStorage.WorldKit, world/49_file_worldkit.luau
  Expected: new models face +Z like the Gate B ones.   Actual: proven only by Gate B's look; 49 now reads the Gate B
  pivot, applies it to new models, and reports.
  Fix: Game Master. After running 49, read the "pivot:" line; then check (b) above.
- #2 [MEDIUM]: MapV2's two yellow trees keep the brown core
  Location: ServerStorage.MapV2.LockerBooth
  Expected: T40 fixed in the sample.   Actual: those clones carry the old MeshId.
  Fix: world-builder. Re-run 52_v2_locker after the import, or swap the two canopies.
- #3 [LOW]: Word_UPGRADES has no back
  Fix: world-builder. Mount it on a wall or a roof, never free-standing.
- #4 [LOW]: Sky Wars (11.2) and Spleef (11.3) are a touch over 11
  Impact: none at 40 studs; their labels sit 1.5 higher.
- #5 [LOW]: Not mine: state.json, ui/CONTRACT-polish.md and reports/v1/luau-scripter-polish-hub-statues.md are changed
  in the working tree by another session. I left them alone.

ROLLBACK: git checkout tools/world/make_world_kit.py, art/world/manifest.json, art/world/world_atlas.png,
art/world/batch-3.fbx and world/README.md. Delete art/world/batch-4..9.fbx, fix-t40.fbx, contact-sheet-2.png and
statues-still-1.png. Studio is untouched.

WAITING ON AIDEN:
- None. The plan's next gate is his look once the rest of the hub is built in Studio. If he wants richer statues, each
  has about 1,200 triangles of headroom.

READY FOR REVIEW
