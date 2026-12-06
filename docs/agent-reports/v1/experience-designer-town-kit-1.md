=== EXPERIENCE REPORT ===
Run: voxelwars polish round, slice 5 phase three (hub v3: the town), step 4, kit run 1 (everything outside the rooms)
Studio: none (Blender only, headless; no Studio call, no upload, no insert)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-town-kit-1.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md (sections 1, 2, 8) + reports/v1/world-builder-town-greybox.md + world/70_town_*.luau (the greybox's numbers)
Mode: build

SUMMARY: The whole town outside the rooms now exists as kit at the greybox's numbers, in the Forge's style: 96 new pieces (99 meshes) in
batches 13-16. The other five buildings have their shells, towers, boards, shutters and porches; the town has its plaza, terrace,
portal, river, bridges, Hall of Fame, yard gate, lookout, trees and island rim. There are six placement JSONs. As placed so far, the town is
198,415 triangles of 350,000, and every zone is inside its section 8 cap. Batches 1-12, world_atlas.png, world/49 and forge-placement.json are
untouched (proved by digests and file sha1s). world_atlas_2.png gained one cell, and a third 1024 sheet holds the outdoor cells.

BUILT:
- Files (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\):
  - tools\world\make_world_kit.py (9,392 lines; run 1 adds about 2,560).
  - art\world\batch-13.fbx (33 meshes), batch-14.fbx (45), batch-15.fbx (11), batch-16.fbx (10).
  - art\world\manifest.json: 219 rows (99 new). New rows carry atlas 2 or 3, plus atlas3Sha1, cells3 and kit3Since.
  - art\world\world_atlas_2.png (shutters2 added) and art\world\world_atlas_3.png (new).
  - Placements: art\world\library-placement.json, classes-placement.json, locker-placement.json, shop-placement.json,
    vault-placement.json and town-placement.json.
  - Stills: art\world\town-kit-1-plaza.png and town-kit-2-classes.png (1600 x 900, 64 samples).
  - Contact sheets: art\world\contact-sheet-town-2.png (batch 13, 2160 x 2160) and contact-sheet-town-3.png (batches 14-16, 2520 x 3240).
- ScreenGuis: none (no Studio in this run). Elements: 0. FX templates: 0. Templates edited: none.
- Mobile check: not applicable (no GUI). Console clean: not applicable. Run log: exit 0, no stop.

PIECES (key, kind, triangles counted / budget, batch; one of each, panes not counted):
- Batch 13, the rest of the building kit (sheet 2; the two canopies on sheet 3):
  - Wall_Ground_Door_12 room 302/800: the 12 door, the Forge door's build; 10.4 clear inside the 12 gap.
  - Wall_Ground_Door_12_Stone room 298/800: the Vault; quoins, a flat arch and a keystone.
  - Wall_Ground_Plain_7 room 222/800: closes the Classes front, 23 = 7 + 8 + 8.
  - Wall_Ground_Window_8_Barred room 384/800.
  - Wall_Upper_Plain_7 room 132/800.
  - Wall_Upper_Window_8_Green, _Blue and _Ochre, room 228/800 each.
  - Wall_Upper_Window_8_Barred room 224/800.
  - Wall_Attic_Plain_8 and Wall_Attic_Plain_6 room 132/800 each; Wall_Attic_Window_8 room 228/800; Corner_Post_Attic room 82/800.
  - Roof_Slope_14 room 226/800; Roof_Slope_Upper_12 room 40/800 (the roof behind a tower); Roof_Ridge_14 room 130/800.
  - Gable_End_44_Turret_R and Gable_End_44_Turret_L room 274/800 each.
  - Turret_Lower_10 tower 398/1600; Turret_Upper_10 tower 568/1600; Turret_Frieze_10 room 232/800; Turret_Spire_10 tower 652/1600.
  - Gate_Tower_Lower_12 tower 432/1600; Gate_Tower_Mid_12 tower 330/1600; Gate_Tower_Top_12 tower 1424/1600; Spire_12 tower 716/1600.
  - Sign_Board_18, Sign_Board_21 and Sign_Board_25 building 180/560 each; Sign_Board_28 building 212/560.
  - Canopy_Striped_12_Green and Canopy_Striped_12_Blue building 308/560 each.
  - Door_Hood_12 building 154/560.
- Batch 14, the plaza and town (sheet 3):
  - 24 Pave_* slabs, kind paving (budget 1200), 20 to 492 each:
    - Plaza: Pave_Plaza_Square 492 (flagstones with a sett lane and a sett apron round the fountain), Pave_Plaza_West 128,
      Pave_Plaza_East_N 80, Pave_Plaza_East_S 32, Pave_Plaza_NorthW 42, Pave_Plaza_NorthE 42, Pave_Plaza_StairW 20,
      Pave_Plaza_StairE 20, Pave_Plaza_Court_W 80, Pave_Plaza_Court_E 80.
    - Promenades and lanes: Pave_Promenade_S 224, Pave_Promenade_N 172, Pave_BackLane_W 224, Pave_BackLane_E 224.
    - Alleys: Pave_Alley_WN 64, Pave_Alley_WS 64, Pave_Alley_EN 84, Pave_Alley_ES 84.
    - Bridge heads: Pave_BridgeHead_NW 40, Pave_BridgeHead_NE 40.
    - The rest: Pave_Terrace 116, Pave_Hall 140, Pave_Lookout 56, Pave_YardPath 36.
  - Terrace_Wall_10 34, Terrace_Wall_42 114 and Terrace_Wall_60 144, building/560.
  - Stairs_Grand_40 288 and Stairs_Side_12 144, building/560.
  - Balustrade_8 230 and Balustrade_9 254, building/560; Balustrade_Post 50, prop/320.
  - Terrace_Medallion 24, prop/320.
  - Fountain_Town 908, landmark/2000 (632 for the stone, plus Fountain_Town_Water 276).
  - Portal_Dais 114, landmark/2000; Portal_Pillar 256, building/560; Portal_Lintel 430, landmark/2000.
  - Planter_Stone 237, prop/320.
  - Hall_Wall_80 278, landmark/2000.
  - Arch_Yard_Gate 316, building/560 (sheet 2).
  - Fence_Timber_4 136, building/560 (sheet 1).
  - Telescope_Brass 154, prop/320.
  - Flagpole_Pennant 94, building/560 (sheet 1; its cloth is its own mesh with a Hinge point).
- Batch 15, the river and bridges (sheet 3):
  - River_Water_262 34 and River_Water_206 26, water/600.
  - Kerbs, kerb/400: Kerb_64 52, Kerb_77 64, Kerb_82 70, Kerb_112 88, Kerb_125 100, Kerb_204 160, Kerb_230 178.
  - Bridge_Stone_12 362, bridge/1200.
  - Waterfall_Rim 230, water/600.
- Batch 16, nature and the island:
  - Tree_Small_Green 1239/1500 (trunk 192 on sheet 1; Tree_Small_Green_CanopyLow 1047 on sheet 2).
  - Tree_Far_Green 344/360 (one mesh, sheet 3).
  - Bush_Green 194/320 and Hedge_Green_6 318/320 (sheet 2's leaf_green).
  - Outcrop_Rock_NE 1764/2000, landmark (sheet 1).
  - Island_Underside 1176/3000, island (sheet 1).
  - Cliff_Rim_60 320/700, Cliff_Rim_30 160/700 and Cliff_Rim_Corner 160/700, cliff (sheet 1).
- Totals: 96 pieces, 99 meshes, 23,866 triangles counted.
- New budget kinds:
  - tower 1600 (four framed faces in one mesh);
  - paving 1200 (one greybox slab);
  - kerb 400;
  - bridge 1200;
  - water 600;
  - landmark 2000 (fountain, outcrop, portal lintel, Hall wall);
  - island 3000.
- The run stops over any of them, as before. VW_WORLD_BUDGET_SCALE still proves the stop.

THE FIVE BUILDINGS AS PLACED (outside only; each JSON also gives byFolder and what is left for run 2):

| Building (zone) | Rows | MeshParts | Triangles | Cap | Left for run 2 |
|---|---|---|---|---|---|
| Library (IndexLibrary) | 71 | 75 | 16,205 | 30,000 / 230 | 13,795 tris, 155 parts |
| Classes hall (ClassesHall) | 116 | 122 | 24,772 | 36,000 / 300 | 11,228 tris, 178 parts |
| Locker (LockerBooth) | 74 | 78 | 16,096 | 26,000 / 220 | 9,904 tris, 142 parts |
| Shop (ShopStall) | 72 | 76 | 15,315 | 28,000 / 220 | 12,685 tris, 144 parts |
| Vault (CrateStage) | 69 | 73 | 15,868 | 24,000 / 240 | 8,132 tris, 167 parts |

How each building is told apart (one palette, as Aiden picked):
- Library: blue shutters, a tiled door hood on carved consoles, the north-front turret, INDEX on a 21 board, blue banners.
- Shop: green shutters, a green-and-cream canopy, a chimney, SHOP on an 18 board, green banners.
- Locker: ochre shutters, two dormers over the end windows, a blue-and-cream canopy, a chimney, LOCKER on a 25 board, gold banners.
- Vault: iron-barred windows on both storeys, a rusticated stone doorway with a keystone, the south-back turret, CHESTS on a 25 board,
  gold banners.
- Classes hall: an attic storey, a gate tower jettied 2 over the door (two tall windows, then a belfry with louvred round-headed
  openings and a round window, a 12-tall spire to 282), CLASSES at full scale on a 28 board bolted to the tower and stayed back to the
  facade, blue and gold banners.

Runs (they close the greybox's 3-stud bands exactly):
- 44 front: 8 | 8w | D12 | 8w | 8.
- Classes front: 7 | 8w | 8 | D12 | 8 | 8w | 7. The door sits exactly under the tower (z 6..18).
- Turret corners: 10 x 10 turrets stand flush on the two end walls (the greybox's x -70..-60, z -80..-70 and x 94..104, z 94..104).
  - The upper runs stop at their faces: 37 = 7 + 8 + 8 + 6 + 8 and 31 = 7 + 8 + 8 + 8.
  - The roof behind each turret is Roof_Slope_Upper_12, with 14 + 14 + 14 beside it.
  - The gable on the turret's end is the cut variant.
- Classes roof: 68 long (18 + 18 + 18 + 14 at the back; 14 + 14 + Upper_12 + 14 + 14 at the front, behind the tower).
- Heights are exact:
  - eaves 236.5, and 248.5 on the Classes hall;
  - ridges 250.4 and 262.36;
  - turrets to 252 and 250, spires to 262 and 260;
  - gate tower to 270, spire to 282.

TOWN AS PLACED (art/world/town-placement.json, 237 rows; triangles include kept kit pieces the greybox already places):

| Zone | MeshParts | Triangles | Cap (parts / tris) |
|---|---|---|---|
| Plaza | 56 | 19,668 (incl. 6 statues 4,668) | 330 / 34,000 |
| Walkways | 26 | 2,874 | 230 / 22,000 |
| Spine | 5 | 976 | 70 / 8,000 |
| SpawnPad | 41 | 5,394 | 110 / 10,000 |
| ArenaPortal | 8 | 3,014 (incl. Word_PLAY 1,382) | 70 / 8,000 |
| LeaderboardRow | 10 | 1,874 | 160 / 8,000 |
| TrainingYard | 20 | 5,151 (incl. Word_TRAINING 1,263) | 150 / 12,000 |
| Decor | 56 | 22,591 | 230 / 24,000 |
| Garden | 26 | 13,491 | 180 / 22,000 |
| HubIsland | 31 | 10,630 | 80 / 14,000 |
| UpgradesStall (Forge, unchanged) | 165 | 24,496 | 250 / 30,000 |
| Five buildings (above) | 424 | 88,256 | |
| Town so far | 868 | 198,415 | 350,000 |

- Run 2's room budgets are the "left for run 2" column above. Filling them all would end the town at about 254,000 triangles.
- Texture memory: one more 1024 sheet, about 5 MB (about 94 of 160 MB with sheets 1-3).

REUSED, NOT REBUILT:
- Building shells:
  - Wall modules: Wall_Ground_Plain_8/6, Wall_Ground_Window_8, Corner_Post_Ground, Wall_Upper_Plain_8/6, Wall_Upper_Window_8 (the Classes
    hall's red shutters), Corner_Post_Upper.
  - Roof: Roof_Slope_18, Roof_Ridge_18, Gable_End_44.
  - Dormer_A (Locker), Chimney_Stack and Chimney_Top (Shop, Locker).
  - Dressing: Lantern_Hanging_A (door jambs), Banner_Blue, Banner_Green and Banner_Gold.
  - Words: Word_INDEX, Word_SHOP, Word_LOCKER, Word_CHESTS, Word_CLASSES at full scale.
- Town:
  - Lantern_Post_A for every lamp: 12 in the plaza, 4 at the Hall. It is 9.6 tall against the greybox's 9.5 post and head.
  - Bench_Wood x12, Brazier_A x2 (portal), Fence_Timber x17 (yard; one Fence_Timber_4 closes the 36 east run).
  - Rock_Boulder x4 and Rock_Medium x4 (bands), Cliff_Hanging_A/B/C x6 (stalactites under Island_Underside).
  - Tree_Large_Green x8, Word_PLAY (kept), Word_TRAINING (kept, moved onto the gate's board).
- Not reused, and why:
  - Arch_Timber: 7.1 clear against the yard gap's 8.8, and no place for TRAINING.
  - Awning_Striped and Building_Timber_*: 12-stud bay frames.
  - Pillar_Stone: 11.8 tall; the portal needs 4 x 26.
  - Bush_Round, Hedge_Block and Tree_Far: autumn olive and orange.
  - Cliff_Edge_A: the rim is now one continuous face.
  - Path_Stones.

ATLAS:
- world_atlas.png: byte-identical, file sha1 4e6e0a10250fdbe513a95c4ae677be69737dd10c before and after.
- world_atlas_2.png: grew one cell, shutters2 (blue and ochre, 128 x 64), in its free right-hand column at (832, 496).
  - No other rect moved, so the Forge's UVs hold.
  - Generator sha1 927f56705524995f28f8f699eb55ccaf1ed529e4; file sha1 76da548808ee4f7e271b816c9f63b6780150beed; 82.5% used.
- world_atlas_3.png (new, 1024): 16 cells, 58.7% used, generator sha1 23a51d0b257c37542e69b06f56b8145810939cc5, file sha1
  691caf1a2b3f63a4543609697b3e096ea3761043.
  - Floors: paving (flagstones, 10 x 10 studs a cell, joints on every edge) and setts (6 x 6).
  - Water: river (16 x 16, tileable both ways) and waterfall.
  - Stone: stone3 and coping.
  - Wood and metal: timber3, iron3, brass3 and endgrain3.
  - Cloth: canopy_green and canopy_blue.
  - Nature: bark3, leaf_green3 and soil3.
  - medallion.
  - Room is left for run 2.
- Decision: a third 1024 sheet, not a 2048 re-pack of sheet 2. Why:
  1. Sheet 2 had about 10% free.
  2. 1024 uploads are proven twice; a 2048 one is not, and Roblox may serve it at 1024 (half the texel density everywhere on it).
  3. Sheet 2's Forge rects stay exactly where Gate S rendered them.
  4. The cost is about 5 MB more texture memory.
- A mesh still takes one sheet; the run stops on a mesh that mixes them. The outdoor pieces get their own stone, timber and iron cells,
  painted by the same painters with their own seeds.
- Neither sheet 2 nor sheet 3 is uploaded. Freeze CELLS2 and CELLS3 at upload, as FROZEN_CELLS was.

CHECKS RUN:
- Frozen kit:
  - check_frozen: the 37 Gate B meshes keep their digests.
  - check_town_frozen (new): all 120 meshes of batches 1-12 keep the digests the old manifest recorded; the run stops otherwise.
  - Not rewritten: batch-1 to batch-12. Unchanged: world/49_file_worldkit.luau, art/world/forge-placement.json and art/world/sky/*.png.
    These were sha1-compared before and after; the only difference is world_atlas_2.png, by design.
- Re-import: all 99 meshes of batch-13 to batch-16 come back in a clean Blender. Names match the manifest keys, triangle counts and
  sizes match, UVs lie within 0..1, scale is 1.0000, none is missing, and there are 0 problems.
- Weld simulation (merge equal positions, average normals). Share of face area over 1 sq stud bent more than 10 degrees:
  - Stays flat:
    - Pave_Plaza_Square 0.3%, Pave_Promenade_S 0.9%, Pave_Terrace 1.1%, River_Water_262 0%.
    - Stairs_Grand_40 0%, Stairs_Side_12 0%.
    - Portal_Dais 2.0%, Portal_Pillar 3.3%, Portal_Lintel 6.8%.
  - Fixed this run: skirts, risers, stair ends and dais faces now stop 0.015 short of the tiles' edges. The tower plaster stops short of
    its corners. The fountain's flats are quad_flat.
  - Soft on purpose (copings, quoins, pedestals, tile courses):
    - Turret_Upper_10 11.1%, Gate_Tower_Top_12 12.8%, Hall_Wall_80 9.7%.
    - Terrace_Wall_60 21.7%, Bridge_Stone_12 23.0%.
    - Wall_Ground_Door_12 18.7% (the Forge door's own build), Wall_Ground_Door_12_Stone 30.7%.
    - Fountain_Town 37.5% (its bowl and finial are round).
- Collision against the greybox (town-placement boxes placed, then sampled):
  - Exact match: every kerb (14), all three bridges (deck and parapets), the four fountain rims and column, the dais body and two steps,
    both portal pillars, the Hall's back wall and the NE outcrop.
  - Balustrades: the seven bands are fully covered; the 1 x 1 posts reach 0.2 to 0.4 past them.
  - Yard fences: Fence_Timber's own box is 0.75 thick and 3.6 tall (greybox 1.0 and 3). See issue #2.
  - New solids where the greybox had none: Bench_Wood (see #1), Brazier_A on the dais, Bush_Green on the flower beds, the decor rocks, and
    the yard gate's posts (outside the 8.8 gap).
- Names: 99 new keys; none is a kept name, starts with Board_ or Bay_, ends with PromptAnchor, or contains Lamp (C43).
- Filing preview (VW_WORLD_FILING_PREVIEW2, ids 0, refuses to run):
  - 67 rows with atlas = 2 and 56 with atlas = 3.
  - The TextureID line switches across three sheets.
  - Selene (T-Interactive/pipeline/vendor/selene.exe, gamemaster/selene.toml): 0 errors, 0 warnings, 0 parse errors.
- I looked at both stills at full size and at 2x crops (tower and board; plaza centre), at both contact sheets, and at 20 draft
  close-ups:
  - each building's front and the two turret corners;
  - a north bridge, the terrace side, the portal, the west river, the Hall;
  - the outcrop and its falls from outside the island, the fountain, the island's edge.
- New framing aid: VW_WORLD_LOOK="name:x,y,z:ax,ay,az|...". It renders drafts of the whole town into VW_WORLD_LOOK_DIR (outside the repo).

WHERE THE STILLS FLATTER ROBLOX:
1. No weld in the stills. Copings, quoins, tile courses and pedestals shade softer in Roblox. The floors, steps, dais, river and plaster
   stay flat, as measured above.
2. The render's ground is a flat green plane over the island's footprint. In game it is the kept GrassTop with its own texture. The
   river bed is a flat sand colour.
3. Water is opaque here. In game the water pieces should take Transparency 0.15 to 0.3 (the greybox had 0.4), and no shimmer moves in
   a still.
4. Crisp sun shadows, 64-sample anti-aliasing, and full-resolution sheets.
5. The kept parts are not drawn: the PortalFace (the portal opening is empty here), the Hall boards and podiums, the class bays, the
   chests, the SpawnLocation, Juniper, Maple and Bram, and the rooms (run 2).
6. Three default characters stand in for players.
7. The sky is the Gate S daylight gradient with procedural clouds, not the engine sky.

CHOICES YOU DID NOT GIVE ME:
- The turrets stand flush on the end walls, as on the greybox. The Library's turret is half-timbered like the house, so the town stays
  one palette; it is not stone. It rises out of the roof on a drip moulding with windows on all four faces. The Library's has a 2-tall
  frieze so its spire stands at the greybox's 252.
- The CLASSES board is wider than the 12 tower (28 against 12). It is bolted to the tower on two brackets and held by iron stays back to
  the facade 2 behind. The gate tower's jetty rests on a bressummer and three brackets over the door's header.
- The Vault's door is stone: rusticated quoins and a flat arch of seven voussoirs with a proud keystone. It is still an open arch (no
  door leaf), so walking in is unchanged.
- Locker dormers sit at z 61 and 97, over the upper end windows as on the Forge. The greybox had 65 and 93 (moved 4).
- Paving:
  - Flagstones on the plaza, promenades, terrace, Hall and lookout.
  - Darker setts on the alleys, back lanes, bridge heads, the yard path and the bridge decks.
  - The processional lane (x -12..12) is setts from the stair foot to the dais, widening to a 28 x 28 apron round the fountain.
  - Tiles are cut on the world grid, so the 10 plaza slabs meet on the same joints.
- The spawn's gold tile becomes Terrace_Medallion: a 10-across eight-point star of ochre and cream stone in slate rings. The player
  lands on it.
- The fountain is an octagon 20 across its flats with eight water jets arcing from the bowl. A full ring of falling water read as a glass
  drum.
- The bridges' arch is drawn in the parapets, as the architecture decided. Each parapet has a camelback coping rising from 3 to 3.8, and
  a segmental ring of nine voussoirs with its shadow on the outer face. The deck stays flat at 201.9.
- The outcrop is a displaced box in the island rim's strata:
  - its top is 0.3 to 4.9 over the box everywhere, so there is no invisible floor;
  - its west face is up to 1 inside the box against the fence;
  - 16 boulders break its outline.
  Two Waterfall_Rim pieces pour from it over the north and east edges.
- The island rim starts flush with the grass's edge, with no grass lip. The first version's lip was sheet 1's autumn grass and showed as
  a yellow line.

PRINCIPLES CHECK:
- 1 World first: PASS. Each station reads from the plaza by its word, board, shutters, porch, tower or stone door. From the spawn
  medallion, the sett lane leads the eye past the fountain to PLAY on the portal.
- 2 Show, don't tell: PASS. No new words. The Vault is told by bars and stone, the Library by its hood and turret, the Classes hall by its
  gate tower and belfry, the Shop and Locker by canopy colours.
- 3 Every action answers back: RISK. This is a static kit. The hooks are ready: the fountain and falls as their own water meshes,
  Flagpole_Pennant_Cloth with a Hinge, canopy cloth, and _CanopyLow on the new trees. Their motion is code still to come.
- 4 One clear goal: PASS. From the spawn the lane runs straight to PLAY. The PromptAnchor (0, 204.5, -66) sits on Portal_Dais at the
  greybox's heights.
- 5 The fair is alive: RISK. Water, jets, falls, flag, lamps and amber leaf accents are in place, but nothing moves in a still. Shimmer,
  splash, sway and LeafFall carry it in game.
- 6 Players' words: PASS. Only the kit words: SHOP, INDEX, LOCKER, CHESTS, CLASSES, UPGRADES, PLAY, TRAINING.
- 7 Phone first: RISK. 198,415 placed triangles so far against 350,000; 868 kit MeshParts; one more 1024 sheet; small props cast no
  shadows. Not measured on a phone (open risk V9). Decor sits at 22,591 of 24,000.
- 8 Calm, kind and honest: PASS. A sunny market town: practice weapons only, friendly lamps and water. The list above says where the
  stills flatter Roblox.
- 9 Test hooks never shape the UI: PASS. Keys avoid every kept name. Where art replaces a greybox solid, its boxes are that solid's exact
  box, so HubWalks and the door walks see the same solids (except the benches; see #1).

HANDOFF:
- Files: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\town-placement.json plus
  library-, classes-, locker-, shop- and vault-placement.json (build). 639 rows (237 town + 402 building); 0 moments; 3 open questions.
- Game Master, before anything reaches Studio:
  1. Upload world_atlas_2.png and world_atlas_3.png. If the Forge's sheet-2 upload already happened against the Gate S sha1, upload
     sheet 2 again: shutters2 is new.
  2. Add WorldAtlas2 (sha1 927f56705524995f28f8f699eb55ccaf1ed529e4) and WorldAtlas3 (sha1 23a51d0b257c37542e69b06f56b8145810939cc5)
     rows to art/uploaded-world.json.
  3. Rerun make_world_kit.py. world/49 then gains the town rows (atlas = 2 / 3) and the three-way TextureID switch. With only sheet 2's
     id, pieces with any mesh on sheet 3 are left out.
  4. Import batch-10 to batch-16 with the Gate B settings (Scale Unit Stud, Merge Meshes off), then run 49.
- Placing: each row is ServerStorage.WorldKit.<key>:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)), into
  ServerStorage.MapTown.<zone> (the building rows into that zone's Building model, by folder).
- Town zones: town-placement.json lists, per zone, which greybox parts go invisible, which go, and which stay. In short:
  - Pave_* <- the greybox slab of the same footprint. Make the slab Transparency 1 and CastShadow false; it stays the collision and keeps
    its material for footsteps. The tile tops sit 0.03 over it | motion none | sound none | fx none
  - River_Water_262 x2, River_Water_206 x2 <- Walkways.Water.River_* : CanCollide, CanQuery and CanTouch false; Transparency 0.15-0.3.
    RiverBeds stay (invisible or as they are). The bed shows through only at that transparency | motion water shimmer (HubFx, optional)
    | sound river bed later | fx none
  - Kerb_<length> x14 <- Kerbs.Kerb* : each carries the kerb's exact box. Remove the greybox kerbs | motion none | sound none | fx none
  - Bridge_Stone_12 x3 <- BridgeNW.*, BridgeNE.*, BridgeSouth.* : carries the deck and both parapet boxes exactly | motion none | sound
    none | fx none
  - Terrace pieces:
    - Pave_Terrace, Terrace_Wall_10/42/60, Stairs_Grand_40 (yaw 180), Stairs_Side_12 (yaws 270 and 90) <- Terrace_Core and Terrace_Top
      (make them invisible) and the *_Step_1..12 (remove; the invisible *_Ramp stay the collision).
    - Terrace_Medallion <- SpawnTile (remove).
    - Balustrade_8, Balustrade_9 and Balustrade_Post <- Balustrades.* (remove; their boxes cover the bands).
    - motion none | sound none | fx none
  - Fountain_Town <- Fountain.* : carries the four rim boxes and the column box. Fountain_Town_Water: no collide, no query, Transparency
    about 0.2 | motion water shimmer optional | sound a fountain spot ambience (Balance.Audio, Roblox-authored library audio) | fx a small
    splash emitter at the eight jets' feet, optional
  - Portal_Dais, Portal_Pillar x2 and Portal_Lintel <- Dais.*, Gate.* (Word_PLAY, PortalFace and PromptAnchor stay). Brazier_A x2 <-
    Braziers.* ; light its Fire attachment with the existing brazier flame | motion none | sound existing fire | fx existing brazier
    flame
  - Hall_Wall_80 <- HallOfFame_BackWall. Lantern_Post_A x16 <- PostLight_*. Move each TownLight PointLight (Range 16, Brightness 1, no
    shadows) onto its Lantern_Post_A_Pane, keeping the name TownLight, not Glow, as the greybox did | motion none | sound none | fx none
  - Arch_Yard_Gate <- Arch.* ; move Word_TRAINING per moves[0] (scale 0.7, (79.28, 210.988, -111), yaw 270).
    - Fences: Fence_Timber x17 and Fence_Timber_4 <- Fence.* (remove).
    - Pave_YardPath <- YardPath (invisible).
    - motion none | sound none | fx none
  - Lookout:
    - Telescope_Brass, Flagpole_Pennant and Bench_Wood x2 <- Lookout.* (remove).
    - Balustrade_8/9 and posts <- LookoutRail (remove).
    - Pave_Lookout <- Lookout_Paving (invisible).
    - motion Flagpole_Pennant_Cloth sways from its Hinge (BannerSway) | sound none | fx none
  - Trees:
    - In the bands: Tree_Large_Green x4, Tree_Small_Green x6 and Tree_Far_Green x8 <- Trees.TreeWest_* / TreeEast_*.
    - In the plaza: Tree_Large_Green x2 and Tree_Small_Green x2.
    - In the garden: Tree_Large_Green x3 and Tree_Small_Green x5.
    - motion LeafFall from *_CanopyLow (amber leaves) | sound none | fx LeafFall
  - Outcrop_Rock_NE <- Outcrop.NE_Outcrop (remove; the piece carries the same box). Waterfall_Rim x2 on its north and east faces: no
    collide or query | motion foam and spray emitters at the lip and foot, optional | sound a waterfall spot ambience, later | fx WaterSpray
    (new, optional)
  - Island_Underside, Cliff_Rim_60 x18, Cliff_Rim_30 x2 and Cliff_Rim_Corner x4, plus 6 Cliff_Hanging_* <- Underside.Underside_1..5
    (remove). None is solid; CastShadow false; GrassTop and EdgeWalls stay | motion none | sound none | fx leaves drifting past the rim
    (existing)
- Building shells (each building's JSON):
  - Walls rows <- Building.Walls.Wall_Back/North/South/Front_A/Front_B/Front_Header (remove). Collision.*, Floor, Ceiling, InteriorVolume
    and Interior stay for run 2.
  - Upper rows <- Upper.* : the UpperWall_*, AtticWall_*, Window_*, Roof_*, Gable*, Turret_*, Tower_* and Dormer_* boxes (remove). The
    kit Word_<X> moves onto its board (its row). Upper fades while indoors (InteriorFade) as on the Forge.
  - Facade rows (Lantern_Hanging_A, banners, canopy or hood) <- Facade.DoorJamb_A/B, DoorLintel (remove; the door module has its own
    jambs and lintel) | motion banner and canopy sway optional | sound none | fx the lanterns' pane Glow (existing)
- world-builder lib: add the 96 new pieces' triangle counts to V2.TRIS, from the manifest's tris.
- Open questions:
  - Should water stay transparent? (I suggest 0.15-0.3 so it reads as blue.)
  - Bench collision off in the town: yes, unless the architect wants solid benches and moves the walks.
  - Upload sheet 2 again: yes, if it was already uploaded.

ISSUES:
- #1 [MEDIUM]: Solid kit benches cut intended bot walks
  - Location: town-placement.json, Bench_Wood rows: Plaza (x +-36, z 17 and -9), Lookout (x -8, z 140), Garden.
  - Expected: benches not solid, as the greybox's V2.bench parts were. Actual: Bench_Wood is filed with a 5 x 1.6 x 1.5 collision box.
  - Impact: HubWalks (V2.verifyTown) would find walks 2-7, 3-8, 4-9 and 5-10 blocked by the plaza benches, and 35-36 grazed by the
    lookout bench.
  - Fix: world-builder. After placing each MapTown Bench_Wood, set its collision box's CanCollide false (or delete the box), then rerun
    verifyTown. The rule is written into town-placement.json's greybox lists.
- #2 [LOW]: Yard fences are 0.75 thick
  - Location: TrainingYard rows Fence_Timber and Fence_Timber_4.
  - Expected: the greybox's 1-thick, 3-tall solid. Actual: Fence_Timber's box is 0.75 x 3.6.
  - Impact: none for play; the walls are 0.125 thinner each side and 0.6 taller. The yard gap and its walk are unchanged.
  - Fix: none needed; world-builder re-verifies.
- #3 [LOW]: The fountain's rim boxes are square, the art octagonal
  - Location: Fountain_Town boxes (the greybox's four rim boxes, kept exactly).
  - Expected: collision that follows the octagon. Actual: at the four diagonals an invisible corner stands up to 2.9 outside the stone.
  - Impact: a player brushing the fountain's diagonal bumps air. Bot walks are unchanged, which is why the square boxes stay.
  - Fix: architect / luau-scripter, only if wanted: add four 45-degree boxes. The filing chunk has no box rotation today.
- #4 [LOW]: Door visuals sit 0.8 inside the 12 gap
  - Location: Wall_Ground_Door_12 and _Stone (10.4 clear inside the greybox's 12 door gap, as the Forge's 14.4 sits in its 16).
  - Expected: none. Actual: the jamb posts overhang the walkable gap by 0.8 each side (not solid).
  - Impact: a player hugging a jamb walks through the post's edge.
  - Fix: none (consistent with the passed Forge door).
- #5 [LOW]: Roof ends beside the turrets
  - Location: Library and Vault turret corners.
  - Expected: none. Actual: the 2-stud eave strip of the 14 slope next to each turret ends open (tile-course ends show); the gable's
    verge runs 2 past the turret's face.
  - Impact: seen only from above or behind, 30 or more up.
  - Fix: experience-designer, if it reads badly in Studio: a small eave end-cap piece.
- #6 [MEDIUM]: Weld softening shown only by simulation
  - Location: batch-13 to batch-16.fbx.
  - Expected: flat floors, steps, dais and plaster. Actual: proved by the re-import weld check (numbers above), not yet seen in Studio.
  - Fix: Game Master. After import, look at one Pave_Plaza_Square, Stairs_Grand_40 and Gate_Tower_Top_12 under the SunnyDay sun before
    run 2 builds on them.
- #7 [LOW]: Decor is near its cap
  - Location: Decor zone, 22,591 of 24,000 triangles.
  - Impact: about 1,400 left for later dressing.
  - Fix: architect / experience-designer. Swap band trees to Tree_Far_Green (895 saved each) if more Decor is needed.
- #8 [LOW]: Atlas rects not frozen
  - Location: CELLS2 (now with shutters2) and CELLS3 in make_world_kit.py.
  - Fix: Game Master. Freeze them at upload, as FROZEN_CELLS was.

WAITING ON AIDEN:
- None (no new gate). Gate H, the art pass's own gate, follows once run 2 and the integration are in.

READY FOR REVIEW
