=== EXPERIENCE REPORT ===
Run: voxelwars polish round, slice 5 phase three (hub v3: the town), step 3 (Gate S style check)
Studio: none (board; Blender only, headless; Studio not touched)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-town-style.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md (sections 2 and 8) + C:\Users\aiden\.claude\plans\start-the-world-cryptic-firefly.md (steps 3-4)
Mode: board

SUMMARY: The Forge is built from a new hand-modelled kit at the greybox's exact numbers and rendered by day, outside and
inside, plus the two tree palettes and a contact sheet. It reads as a half-timbered town house: cream plaster, dark
frame, terracotta pan tiles, two dormers and a chimney; UPGRADES stands on a carved board over a red-and-cream canopy.
Inside it is a warm smithy: an ochre timber-framed room on slate, ring chandeliers, Bram's counter and the glowing hearth.
As placed, the Forge is 24,496 triangles (cap 30,000) and 165 MeshParts. world_atlas.png and the frozen batches 1-9 are
untouched.

BOARD:
- File: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\gate-s-1-forge-outside.png   Frames: 4   Directions: single (Forge style); A and B (trees)
- gate-s-1-forge-outside.png (1600 x 900): the Forge from the plaza, camera at (-6, 226.5, -22), 25 studs over the
  floor, FOV 70. In view: the courtyard with the character, the door, the canopy, the sign, both storeys, the roof with
  two dormers, the chimney crown over the ridge. The Shop and the Vault stand either side as the same shell, for context.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\gate-s-2-forge-inside.png:
  the room from just inside the door, where the indoor camera (zoom 12) sits behind a player at the prompt (75.5, z 9).
  In view: the counter, Bram's spot (the default character stands in for him), the hearth with the kept Coals glowing,
  both chandeliers, the beams and boards, sconces, shields, the tool wall, a lattice window with daylight.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\gate-s-3-trees.png:
  Tree_Large_Orange (left, approved autumn) beside Tree_Large_Green (right), by day, with a bench pair, a lantern post,
  the character and a strip of plaza paving in front.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\contact-sheet-town-1.png
  (2160 x 2160): all 31 new pieces at true scale beside the character, labelled by key, on neutral grey.
- I looked at every image at full size, and at 2x crops of the facade and the room.

DIRECTIONS:
- Forge style (single): half-timbered cream plaster with a dark bevelled frame, terracotta pans, a stone footing; inside
  warm ochre plaster, a stone skirting, slate, boards and beams, iron and candlelight (the tavern picture's palette). The
  forge reads from its canopy, sign, banners, lanterns and chimney (the FORGE picture's dressing), not from a wall colour.
- A "Autumn town" (Tree_Large_Orange, today's trees): the hub keeps its approved harvest identity. Trade-off: orange
  canopies under a blue noon sky read as late autumn, and they fight the terracotta roofs for warmth.
- B "Summer with autumn accents" (Tree_Large_Green: 11 green clusters, 3 amber): reads as a sunny day and frames the
  warm roofs; the amber clusters keep a harvest note. Trade-off: the town's warm, autumnal identity (Gate A/B) gets
  quieter. To keep the falling leaves, HubFx's leaf colour should go to the amber family.

CHOICES FOR AIDEN:
- Trees: A autumn as today | B green with autumn accents (my pick for a bright-day town).
- The sign's word: UPGRADES in the kit's gold, matching the HUD button and the panel (my pick, built) | a new FORGE word
  in white, as in the reference picture (one more word piece, about 1,000 triangles).
- Telling the six buildings apart: one town palette (cream, dark timber, red tiles), each building marked by its word,
  shutters, canopy and dressing (built: the shutters cell already has a red and a green half) | each building keeps its
  greybox colour on its plaster or tiles (about 5 more cells on atlas 2).

SPEC: none (a style check; the Forge's placement table below is the build input)

PIECES (key, kind, triangles counted / budget, batch; panes are not counted, as before):
- Building kit v2, batch 10 (kind room, budget 800 a module):
  - Wall_Ground_Plain_8 222 · Wall_Ground_Plain_6 222 · Wall_Ground_Window_8 456 · Wall_Ground_Door_16 302
  - Corner_Post_Ground 102 · Wall_Upper_Plain_8 132 · Wall_Upper_Plain_6 132 · Wall_Upper_Window_8 228
  - Corner_Post_Upper 82 · Floor_Slate_8x16 2 · Ceiling_Panel_8x16 28 · Ceiling_Beam_40 72
  - Roof_Slope_18 250 · Roof_Ridge_18 154 · Gable_End_44 276 · Chimney_Stack 40 · Chimney_Top 198 · Dormer_A 197
- The Forge's props, batch 11:
  - Counter_Forge furniture 256/400 · Tool_Wall furniture 368/400 · Bellows furniture 254/400
  - Quench_Trough furniture 268/400 · Coal_Pile furniture 188/400
  - Chandelier_Iron light 410/500 (+ Chandelier_Iron_Pane 80) · Sconce_Candle light 128/500 (+ pane 10)
  - Shield_Wall_Round prop 146/320 · Shield_Wall_Heater prop 56/320 · Wall_Low_Stone_10 prop 100/320
  - Sign_Board_Carved building 180/560 · Canopy_Striped_16 building 388/560
- Nature, batch 12: Tree_Large_Green tree 1,756/2,200 (trunk 240 on atlas 1 bark + _CanopyLow 1,516 on atlas 2).
- Totals: 31 pieces, 34 meshes, 7,593 triangles counted (one of each). New budget kinds: room 800, furniture 400.

THE FORGE AS PLACED (art/world/forge-placement.json; the run stops over 30,000):
- 151 pieces, 165 MeshParts, 24,200 triangles counted, 24,496 with the Neon panes.
- By folder:

  | Folder | Triangles | MeshParts |
  |---|---|---|
  | Walls | 6,554 | 25 |
  | Upper | 8,605 | 45 |
  | Ceiling | 636 | 18 |
  | Interior | 5,642 | 52 |
  | Courtyard | 2,231 | 17 |
  | Facade | 828 | 8 |

- Zone check: UpgradesStall's caps are 250 parts and 30,000 triangles. 165 kit parts plus about 12 kept and greybox
  parts (Floor, 5 Collision boxes, InteriorVolume, Coals, PromptAnchor, NpcSpot, CameraPoint) is about 177 parts.
- Shell runs:
  - Front: 6+8w | door 16 | 8w+6.
  - Sides: 8w+8+8w+8+6.
  - Back: 6+8+8+8+8+6.
  - Upper front: 8w+6+8+8+6+8w.
  - Floor and ceiling: 5 x 3 tiles of 8 x 16, plus 4 floor tiles in the courtyard.
  - Roof: 3 slopes a side, 3 ridges, 2 gables.

ATLAS:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\world_atlas_2.png:
  1024 x 1024, 22 cells, 81.4% used with gutters, generator sha1 2aeb48daccdc5813ccac1eb1610df52b50b1bdb4.
- New cells: plaster_out, plaster_in, slate, planks, masonry, plinth, roof_tile, canopy, signboard, shields, shutters,
  leather, coal, glass_window, leaf_green, leaf_amber, plus timber2, iron2, wax2, brass2, endgrain2 and water2.
  The last six use the first sheet's painters with their own seeds.
- Free space: a right-hand column (x 832..1008, y 496..720) and a bottom strip.
- The rects are explicit and checked (check_rects). They are not frozen yet: freeze them as FROZEN_CELLS was, at upload.
- Texture memory: one more 1024 sheet, about 4-5 MB (today 83.8 of 160 MB).
- world_atlas.png is byte-identical (file sha1 4e6e0a10250fdbe513a95c4ae677be69737dd10c, the same before and after). The
  run now skips writing a sheet whose sha1 equals the one the manifest recorded. Before, it re-saved the file with the
  same bytes every run.
- OLD_ATLAS_IDS now holds 98156772186859 (the phase-two upload) next to 102998474751872. The filing chunk leaves out the
  id it files with, so world/49_file_worldkit.luau is unchanged now, and a future third upload of world_atlas.png
  repoints both old ids.

REUSED, NOT REBUILT:
- In the Forge: Forge_Hearth (+ Forge_Hearth_Embers) at (97, 201.5, 12), Anvil, Grindstone, Weapon_Rack x4, Barrel x4,
  Hay_Bale x2, Sack_Grain x2, Lantern_Hanging_A x2, Candle_Cluster, Banner_Red x2, Word_UPGRADES (on the board) and
  Carpet_Gold (the red runner from the door to the counter).
- In the tree still: Tree_Large_Orange, Lantern_Post_A, Bench_Wood x2.
- Not reused:
  - Awning_Striped is sized for a 12-stud bay, so Canopy_Striped_16 is new.
  - Building_Timber_* are 12-stud facade bays with a 4-stud roof, so the rooms needed kit v2.

CHECKS RUN:
- Budget stop: VW_WORLD_BUDGET_SCALE=0.1 exits 1 with BUDGET EXCEEDED before writing anything. The first real run also
  stopped (Quench_Trough 412/400); it was trimmed to 268.
- Frozen kit:
  - "37 Gate B meshes keep their digests" (T40 changed on purpose, as before).
  - The 86 old manifest rows are unchanged.
  - batch-1 to batch-9 were not rewritten.
  - world/49 is unchanged.
  - A second full run rewrote nothing: no FBX and neither atlas.
- Re-import of all 12 batches in a clean Blender: 120 meshes match the manifest by name, triangles and size; UVs are
  within 0..1; none missing.
- Weld simulation (Roblox merges shared vertex positions):
  - Large flat faces stay flat after the fixes: chimney sides 3% bent, low wall 9%, corner quoins 11%, counter 24%,
    tool board 18%, shield faces 0%, sign face 3%, floor 0%.
  - Soft on purpose, as in the Gate B kit: bevelled timbers, tile courses, ridge rolls, cloth and leaves.
- Every mesh uses one sheet; the run stops on a mesh that mixes the two.
- Town filing preview (VW_WORLD_FILING_PREVIEW2, id 0, refuses to run): selene 0 errors, 0 warnings. It has 31 rows with
  atlas = 2 and the one-line TextureID switch.
- Not touched: Studio, uploads, Meshy, ForgeGUI, paid generation, art/blender, art/models, world/. Nothing committed.

WHERE THE STILLS FLATTER ROBLOX:
1. No weld in the stills. In Roblox the bevelled timbers, tile courses, ridge rolls, cloth and canopies shade rounder and
   softer than shown. The plaster, stone, chimney, boards and counter top stay flat (support strips; measured above).
2. Crisp sun shadows, including the lattice patterns on the floor. They are reduced or gone on low-end phones.
3. Soft point lights. Chandelier_1 casts shadows, as C43 allows. The sconces and the hearth's Glow do not, so in Roblox
   their light passes through walls. Their range (8 to 18) mostly stays inside the room.
4. One flat ambient level per shot: OutdoorAmbient outside, the Ambient #7C808A level inside. Roblox decides indoor
   versus outdoor per voxel.
5. The sky is a painted gradient with procedural clouds, not the engine sky and its Clouds.
6. The plaza paving is a procedural brick-bond stand-in in the greybox colour #B8B2A6. Its art comes with the plaza kit.
7. No particles: no forge flame, embers or chimney smoke. In game they come from the hearth's Fire attachment
   (HubWorldFx).
8. 64-sample anti-aliasing and full-resolution sheets. Blender's bloom stands in for Roblox's.
9. The Shop and the Vault are the Forge's shell, for context only. Bram is the default character; his own rig is not
   modelled here.
10. The chimney's crown shows only a few studs over the ridge from the plaza. It is honest to the greybox height (258),
    and less of it shows from lower down.

CHOICES YOU DID NOT GIVE ME:
- Grid: wall modules 6 and 8 long on 2-stud steps close every run of all six buildings (44 = 6+8+16+8+6 with the
  Forge's door, 38 = 4 x 8 + 6, 44 = 4 x 8 + 2 x 6). Every wall module, door and corner is 3 thick.
- Ground storey (21 tall): a stone footing, three framed fields with Λ braces outside, and a stone skirting with posts
  and rails over ochre plaster inside.
- Upper storey: a moulded string course, X-braced panels, and glazed windows with open red shutters.
- Ground windows are open diamond lattices (5 x 8, sill 6). The sun reaches the floor, and the lit room shows from the
  plaza.
- The sign: Word_UPGRADES stands on a 29.4 x 6.4 carved board, at the word's greybox height (centre y 226). The board
  gives the backless word its back. The canopy hangs below it, over the door. This merges the greybox's ForgeBoard and
  word into one sign.
- Roof: pan tiles, a brighter terracotta than the dusk shingles, for daylight. Two dormers sit over the outer upper
  windows. The chimney is a 3 x 3 stone stack in four 10.6 sections from the hearth's top (215.6) to 258, with a crown
  and two clay pots.
- Ceiling: boards with joists every 4. Three tie beams on carved corbels at z -1, 12 and 25. The chandeliers hang from
  the beams at the greybox's (82, -1) and (82, 25), with the ring at y 217.2.
- The Quench_Trough stands at (89.5, 4.5) in place of the greybox's quench barrel. The Bellows feed the hearth's north
  side. The Coal_Pile is south of the hearth. The Tool_Wall is on the back wall over a sconce. Shields hang on the side
  walls; weapon racks hold practice swords only.

PRINCIPLES CHECK:
- 1 World first: PASS. The Forge says what it is from the plaza (canopy, glowing window, sign, chimney) and inside
  (hearth, anvil, tools). The counter is where the prompt is.
- 2 Show, don't tell: PASS. The only word is UPGRADES; the forge is shown by fire, iron, bellows and coal.
- 3 Every action answers back: RISK. Static kit. The hooks are ready (hearth Fire, Glow lights on the panes, the canopy
  and banner cloth), but flame, sway and sound are code still to come.
- 4 One clear goal: PASS. The door and the lit counter pull the eye straight in. The 16-wide door stays an open arch.
- 5 The fair is alive: RISK. Candles, embers and lanterns are lit, but nothing moves in a still. Fire, smoke, banner
  sway and the keeper carry it in game.
- 6 Players' words: PASS. UPGRADES only. The panes, boards and tools carry no text.
- 7 Phone first: RISK. 24,496 triangles and 165 parts for the Forge, one extra 1024 sheet, small props with no shadows.
  Not measured on a phone (open risk V9).
- 8 Calm, kind and honest: PASS. A friendly smithy: practice swords, hammers and tongs, no blades on show. The flatter
  list is spelled out above.
- 9 Test hooks never shape the UI: PASS. Pieces are named by key. No kept name is used (no Coals, Plate, Screen, Beam,
  PromptAnchor), and nothing visual depends on a test.

HANDOFF:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\forge-placement.json (board): 151 placements, 1 moment (Gate S), 3 open questions
- Source: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\tools\world\make_world_kit.py (6,832 lines). It writes world_atlas_2.png, batch-10/11/12.fbx, manifest.json (+34 rows with atlas = 2 where needed, atlas2Sha1, cells2), forge-placement.json and the four images.
- Game Master, before the kit reaches Studio (after Gate S):
  1. Upload world_atlas_2.png.
  2. Add the row { "asset": "WorldAtlas2", "role": "texture", "file": "world/world_atlas_2.png", "id": <id>, "sha1": "2aeb48daccdc5813ccac1eb1610df52b50b1bdb4" } to art/uploaded-world.json.
  3. Rerun make_world_kit.py. world/49 then gains the town rows (atlas = 2) and the ATLAS2_ID switch.
  4. Import batch-10, batch-11 and batch-12 with the Gate B settings (Scale Unit Stud, Merge Meshes off).
  5. Run 49. Expect 104 models (31 new).
- Place each row with ServerStorage.WorldKit.<key>:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)), into the row's folder.
- Wall_* and Corner_* <- Building.Walls (ground) / Building.Upper (upper) : the visible shell. The greybox's visible Walls boxes go; the greybox Collision boxes stay (the modules carry no collision) | motion none | sound none | fx none
- Floor_Slate_8x16 <- Building.Interior (15) and Courtyard (4) : tile tops at y 201.53. Set the greybox Floor to Transparency 1; it stays the collision and keeps Slate footsteps | motion none | sound none | fx none
- Ceiling_Panel_8x16, Ceiling_Beam_40 <- Building.Ceiling : CastShadow true. InteriorFade's camera-height rule stays; the ceiling must keep shadowing the room while Upper fades | motion none | sound none | fx none
- Roof_*, Gable_End_44, Dormer_A, Chimney_Stack 2-4, Chimney_Top, Sign_Board_Carved, Word_UPGRADES <- Building.Upper : faded while inside | motion fade (InteriorFade 0.25 s) | sound none | fx none
- Chimney_Stack 1, Counter_Forge, Forge_Hearth, props <- Building.Interior : the kept Coals stay at (97, 204, 12) inside the hearth's pocket; Forge_Hearth stays tagged AudioFire. Remove the greybox Counter or make it invisible: the kit counter carries its own 18 x 3 x 4 box | motion none | sound Balance.Audio fire bed (existing AudioFire) | fx ForgeFlame / ForgeEmbers on Forge_Hearth.Fire (existing spec)
- Chandelier_Iron x2 <- Building.Interior, models named Chandelier_1 and Chandelier_2 (C43 reads the "Chandelier" prefix) : the Glow on Chandelier_Iron_Pane is Range 24, Brightness 1.4, #FFD9A0, Shadows on Chandelier_1 only | motion none | sound none | fx CandleGlow wobble
- Sconce_Candle x6 <- Building.Interior : Glow on Sconce_Candle_Pane, Range 10, Brightness 1, #FFC46B, Shadows false; new Glow row for HubLighting | motion none | sound none | fx CandleGlow wobble (as Candle_Cluster)
- Canopy_Striped_16, Wall_Low_Stone_10, courtyard props <- Courtyard : the canopy has no collision; its lowest point is the valance at y 214.0, 12.5 over the floor, so the walk 22<->23 through the door, which HubWalks tests up to 6 over the floor, passes under it; the low walls carry 10 x 1 x 1.25 boxes in place of the greybox walls | motion banner-style sway optional | sound none | fx none
- Lantern_Hanging_A x2, Banner_Red x2 <- Facade : the lanterns sit on the door jambs at z 4 and 20 | motion BannerSway (existing) | sound none | fx existing pane Glow
- Tree_Large_Green <- Decor / Plaza / Garden (only if Aiden picks B) : _CanopyLow keeps HubFx's leaf rule | motion LeafFall | sound none | fx LeafFall (amber leaves)
- world-builder lib: add the 31 new pieces' triangle counts to V2.TRIS, from the manifest's tris.
- Open questions (also in CHOICES FOR AIDEN): trees A or B; the word UPGRADES or FORGE; one town palette or greybox colours per building.

ISSUES:
- #1 [MEDIUM]: Weld softening shown only by simulation
  Location: art/world/batch-10.fbx and batch-11.fbx (timbers, tile courses, ridge, canopy)
  Expected: soft timbers and rounded tile courses; flat plaster, stone and boards.   Actual: proven by the re-import weld check, not yet seen in Studio.
  Impact: if Roblox rounds more than the simulation, the frame could look rubbery.
  Fix: Game Master — after the import, look at one Wall_Ground_Window_8 and one Roof_Slope_18 under a crossing sun before the kit grows.
- #2 [MEDIUM]: Faded walls may stop casting shadows
  Location: InteriorFade (Walls at transparency 0.8; Upper at 1)
  Expected: the room stays shadowed while its upper storey fades.   Actual: the ceiling panels cast shadows and stay unless the camera is above 220.5. A wall faded to 0.8 may let sun through in Roblox.
  Impact: patches of sunlight inside where a faded wall stood.
  Fix: luau-scripter — look in the integration play-test (sun at ClockTime 13.5, standing by a south window). If sun spills in, lower InteriorFade.WallTransparency until the faded wall still shadows (one Config row). The collision boxes cannot do it: at Transparency 1 they cast no shadow.
- #3 [LOW]: The chimney barely shows from the plaza
  Location: Chimney_Top at y 258 (greybox height), 15 studs behind the ridge
  Expected: a chimney that reads from the plaza.   Actual: its crown and pots clear the ridge by a few studs from a raised camera.
  Impact: the forge's smoke column will do more for the read than the stack.
  Fix: architect / experience-designer — a fifth stack section (to 268.6) if Aiden wants it to read; one row.
- #4 [LOW]: Atlas 2 rects are not frozen
  Location: CELLS2 in make_world_kit.py
  Fix: Game Master — at upload, freeze them as FROZEN_CELLS was frozen for the first sheet.

WAITING ON AIDEN:
- studio_ui: Gate S (already listed in the architecture). Look at gate-s-1-forge-outside.png, gate-s-2-forge-inside.png and gate-s-3-trees.png, then say yes to the Forge style or what to change, and pick tree palette A (autumn) or B (green with autumn accents). Also pick: UPGRADES or FORGE on the board, and one town palette or greybox colours per building.

READY FOR REVIEW
