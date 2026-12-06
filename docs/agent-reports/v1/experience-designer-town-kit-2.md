=== EXPERIENCE REPORT ===
Run: voxelwars polish round, slice 5 phase three (hub v3: the town), step 4, kit run 2 (the five rooms' interiors and shared furniture)
Studio: none (Blender only, headless; no Studio call, no upload, no insert, no Meshy)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-town-kit-2.md (filed by the Game Master from the agent's final message, verbatim)
Architecture: T-Interactive/games/voxelwars/architecture-town.md (sections 1, 2, 3, 8) + reports/v1/world-builder-town-greybox.md + world/70_town_*.luau and world/50_v2_lib.luau (V2.room, V2.TOWN)
Mode: build

SUMMARY: All five rooms are now modelled in the Forge's style, at the greybox's numbers. That is 36 new pieces (37 meshes) in batches 17-19, plus heavy reuse of the existing kit.
- The Shop is a general store, the Vault a strongroom, the Locker a tailor's, the Classes hall a guild hall and the Library a book room.
- Every greybox solid a piece replaces is carried exactly. All 91 intended bot walks and all five door walks are open. Every anchor, keeper spot, inside waypoint and probe stand keeps 3 studs clear.
- The town now stands at 227,333 of 350,000 triangles and 71 of 120 Glow lights.
- Batches 1-16 (219 meshes), world_atlas.png and world_atlas_2.png are untouched. world_atlas_3.png only gained cells in its free space.

BUILT:
- Files, all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\:
  - tools\world\make_world_kit.py: 11,133 lines. Run 2 adds about 1,740 lines: painters, pieces, room layouts, placement writing, the sheet-3 proof, room stills.
  - art\world\batch-17.fbx (12 meshes), batch-18.fbx (11), batch-19.fbx (14).
  - art\world\manifest.json: 256 rows (37 new).
  - art\world\world_atlas_3.png: 12 new cells.
  - Placements: art\world\library-, classes-, locker-, shop- and vault-placement.json. Each gains the room's rows, marked "interior": true.
  - Stills, 1600 x 900, 64 samples: art\world\town-room-1-shop.png, town-room-2-vault.png, town-room-3-locker.png, town-room-4-classes.png, town-room-5-library.png.
  - Contact sheet: art\world\contact-sheet-town-4.png (2160 x 2160).
- Not changed (sha1 compared before and after):
  - batch-1 to batch-16.fbx, world_atlas.png, world_atlas_2.png, sky\*.png.
  - forge-placement.json, town-placement.json, world\49_file_worldkit.luau.
- A second full run rewrote nothing, so the output is deterministic.
- ScreenGuis: none. Elements: 0. FX templates: 0. Templates edited: none.
- Mobile check: not applicable (no GUI). Console clean: not applicable. Run log: exit 0, no stop.

PIECES (key, kind, triangles / budget, sheet; panes not counted):
- Batch 17, the shared room kit:
  - Floor_Planks_8x16: room, 4/800, sheet 2. Top 0.03 over its origin, like Floor_Slate_8x16.
  - Ceiling_Oculus_16: room, 96/800, sheet 2. A 16 x 16 ceiling section with a 5.2-square well round the Vault's kept Beam.
  - Table_Trestle_5x3: furniture, 108/400, sheet 2. Carries the greybox table's box.
  - Chair_Wood: prop, 86/320, sheet 2. No box.
  - Stool_Wood: prop, 72/320, sheet 2. No box.
  - Barrel_Cradle: furniture, 299/400, sheet 1.
  - Painting_Hills, Painting_Peaks, Painting_Ship, Painting_Portrait: prop, 98/320 each, sheet 3.
  - Rug_Woven_10: prop, 18/320, sheet 3.
  - Carpet_Runner_28: prop, 18/320, sheet 3. Its field repeats every 10 studs without a seam.
- Batch 18, the Shop and the Vault:
  - Counter_Shop: furniture, 337/400, sheet 2.
  - Scales_Brass: prop, 224/320, sheet 2.
  - Shelf_Goods_11_A and Shelf_Goods_11_B: furniture, 218/400 each, sheet 3.
  - Display_Goods_A 238/320 and Display_Goods_B 163/320: prop, sheet 1.
  - Plinth_Chest_Wood 194/400 and Plinth_Chest_Gem 202/400: furniture, sheet 3.
  - Vault_Door_Round: building, 362/560, sheet 3.
  - Gold_Pile: furniture, 300/400, sheet 3.
  - Strongbox_Iron: prop, 161/320, sheet 2.
- Batch 19, the Locker and the Library:
  - Counter_Tailor: furniture, 330/400, sheet 2.
  - Cloth_Stack: prop, 64/320, sheet 1.
  - Wardrobe_8: furniture, 356/400, sheet 2. The first build was 436; I trimmed the door frames to bevel-free.
  - Mirror_Wall: prop, 122/320, sheet 3.
  - Dress_Form_Blue and Dress_Form_Red: prop, 222/320 each, sheet 1.
  - Dressing_Panel: furniture, 172/400, sheet 1.
  - Fabric_Rack: furniture, 360/400, sheet 1.
  - Desk_Index: furniture, 333/400, sheet 1. Plus Desk_Index_Pane, Neon with no light.
  - Bookcase_Window_24_A and Bookcase_Window_24_B: room, 562/800 each, sheet 1. B is A mirrored.
  - Globe_Floor: prop, 232/320, sheet 3.
  - Ladder_Library: prop, 170/320, sheet 1.
- Totals: 36 pieces, 37 meshes, 7,417 triangles (one of each). No new budget kinds. Every mesh uses one sheet; the run stops on a mixed mesh.

THE ROOMS AS PLACED (interior rows only; "left by run 1" is the cap minus the outside):

| Building (zone) | Rows | MeshParts | Triangles | Left by run 1 | Building total / cap | Glow (cap, section 8) |
|---|---|---|---|---|---|---|
| Library (IndexLibrary) | 66 | 73 | 7,469 | 13,795 / 155 | 23,674 / 30,000; 148 / 230 parts | 8 of 8 |
| Classes hall (ClassesHall) | 67 | 78 | 6,150 | 11,228 / 178 | 30,922 / 36,000; 200 / 300 | 9 of 10 |
| Locker (LockerBooth) | 55 | 61 | 5,354 | 9,904 / 142 | 21,450 / 26,000; 139 / 220 | 8 of 8 |
| Shop (ShopStall) | 60 | 66 | 5,597 | 12,685 / 144 | 20,912 / 28,000; 142 / 220 | 8 of 8 |
| Vault (CrateStage) | 49 | 57 | 4,348 | 8,132 / 167 | 20,216 / 24,000; 130 / 240 | 8 of 8 |

- The five rooms add 297 rows, 335 MeshParts and 28,918 triangles, plus 38 kit collision boxes (Collision_*).
- Town after run 2:
  - 227,333 of 350,000 triangles.
  - 1,203 kit MeshParts, plus collision boxes and the kept and greybox parts, against the 3,500 part cap.
  - 71 of 120 Glow lights:
    - Plaza 12, LeaderboardRow 4, ArenaPortal 2.
    - UpgradesStall 12 (see #3).
    - The five buildings: 8, 9, 8, 8 and 8.
- Only Chandelier_1 in each room is marked to cast shadows.
- No new 1024 sheet, so texture memory is unchanged at about 94 of 160 MB. Sheet 3 is now 82.5% used.
- Each room, against section 2:
  - Every room has its floor (planks, slate in the Vault), 15 or 20 ceiling panels, tie beams, Chandelier_1 and Chandelier_2 (Chandelier_3 too in the Classes hall), and sconces.
  - Shop:
    - Counter_Shop on the Counter's box.
    - Scales_Brass on the counter.
    - Four Shelf_Goods_11 (A B A B) tile Shelves_Back.
    - Two Table_Trestle_5x3 carry Display_Goods_A and B.
    - On the north wall: Block_Crate x3 (one stacked) and Sack_Grain x2.
    - A barrel, Barrel_Cradle and a stool, Carpet_Gold, Painting_Ship and Painting_Hills.
  - Vault:
    - Slate floor and Ceiling_Oculus_16 over the Beam; no tie beam at z 79.
    - Plinth_Chest_Wood and Plinth_Chest_Gem.
    - Vault_Door_Round at (101, 207.5, 79).
    - Gold_Pile in the north-east and south-east corners.
    - Strongbox_Iron x2, Banner_Gold x2 beside the door, Painting_Portrait, Painting_Peaks, Carpet_Gold.
  - Locker:
    - Counter_Tailor with two Cloth_Stack on it.
    - Wardrobe_8 x3.
    - Mirror_Wall on the north wall, with a stool.
    - Dress_Form_Blue and Dress_Form_Red at (-89, 96) and (-95, 96).
    - Dressing_Panel, Rug_Woven_10, Fabric_Rack.
    - Bench_Wood (box off), a portrait and a landscape.
  - Classes hall:
    - Carpet_Runner_28 from the door to the bays.
    - Brazier_A at (-70, -12) and (-70, 36).
    - Weapon_Rack x6, three a side wall.
    - Banner_Blue and Banner_Gold x2 each.
    - Shields in the back corners, two paintings, two benches (box off).
    - The bays are untouched.
  - Library:
    - Desk_Index on the Desk's box.
    - Seven Bookshelf_Tall on the back wall.
    - Bookcase_Window_24_A and _B on the side walls, each with a window seat under the existing window.
    - Two reading tables, each with Candle_Cluster, Book_Stack and two chairs.
    - Globe_Floor, Ladder_Library x2, Lectern_Open, floor book stacks, Carpet_Gold, Painting_Peaks, Painting_Portrait.

REUSED, NOT REBUILT:
- Shell: Floor_Slate_8x16 (the Vault), Ceiling_Panel_8x16 x88, Ceiling_Beam_40 x14.
- Lights: Chandelier_Iron x11, Sconce_Candle x16, Candle_Cluster x2 (Library), Brazier_A x2 (Classes).
- Dressing:
  - Bookshelf_Tall x7, Book_Stack x4, Lectern_Open.
  - Bench_Wood x3, all with their box off.
  - Barrel, Sack_Grain x2, Block_Crate x3.
  - Carpet_Gold x3, Banner_Blue / Banner_Gold x6, Weapon_Rack x6.
  - Shield_Wall_Round and Shield_Wall_Heater.
- Inner wall faces: not rebuilt. Every run-1 ground module (plain, window, barred, door) already has its finished inside: stone skirting, posts and rails over ochre plaster, framed window openings with sills.
- Not reused, and why:
  - Counter_Forge: it carries the smith's ingots and hammer.
  - Curtain_Drape: it would collide with the vault door's ring.
  - Block_CrateStack: two loose crates match the greybox boxes exactly.
  - Tool_Wall: it is smithy-specific.

ATLAS:
- world_atlas.png: byte-identical, file sha1 4e6e0a10250fdbe513a95c4ae677be69737dd10c.
- world_atlas_2.png: byte-identical, file sha1 76da548808ee4f7e271b816c9f63b6780150beed. No cells added.
- world_atlas_3.png:
  - 28 cells (12 new), 82.5% used. Generator sha1 c5b856f2bb852584593bfb1602ea9d63cb81ae59; file sha1 51c9c293f14aec9cb02c4beed0cf517a92756241.
  - New cells, all in run 1's free space: mirror3, gems3, painting_portrait, runner3, goods3, vault3, coins3, painting_hills, painting_ship, rug3, painting_peaks, globe3.
  - prove_sheet3 shows three things:
    1. Painting only run 1's 16 cells gives run 1's sheet (generator sha1 23a51d0b...).
    2. Every run-1 cell, gutters included, holds the same values and the same PNG bytes.
    3. All 250,240 changed pixels lie inside the new cells' padded rects.
- No fourth sheet was needed.
- The four paintings are original: hills with a river and windmill, peaks over a lake, a three-masted ship, and a blocky founder in our own style. No letters anywhere.

CHECKS RUN:
- Frozen:
  - check_frozen: the 37 Gate B meshes keep their digests.
  - check_town_frozen, extended: all 219 meshes of batches 1-16 (120 + 99) keep their manifest digests and batches; the run stops otherwise.
- Re-import: all 37 meshes of batch-17 to batch-19 come back in a clean Blender. Names, triangle counts and sizes match the manifest, UVs lie within 0..1, scale is 0.9999, and there are 0 problems.
- Weld simulation (share of face area over 1 sq stud bent more than 10 degrees):
  - Flat: Floor_Planks 0%, Shelf_Goods 0%, Table 0%, Rug 0%, Vault_Door 0%, paintings 0%, Dressing_Panel 0%, Strongbox 0%.
  - Near flat: Runner 2.8%, Desk 3.2%, plinths 3.9%, counters 4.3-4.9%, Wardrobe 8.1%.
  - Soft on purpose: Bookcase_Window 12.4% and Mirror_Wall 20.7% (bevelled timbers and moulding).
  - Ceiling_Oculus_16 60.2%: all of it is bevel-free joist and header faces, as on the approved Ceiling_Panel_8x16 (which reads 100% for its own joists). Its boards are flat.
  - Fixed this run:
    - The well's boards shared corners with the joist and trimmer faces (78%).
    - The desk's end panels shared corners with its front (43%).
    - The strongbox's faces welded at every edge (100%).
    - The wardrobe's door frames lay in the door boards' plane.
- Room check (scratch tool check_rooms.py, against world/70_town_*.luau, V2.room and V2.TOWN):
  1. All 18 replaced greybox solids are carried EXACTLY: sampled coverage 8,405 of 8,405, nothing reaching past. The Shop's Shelves_Back is tiled exactly by four Shelf_Goods_11 boxes. The Library's Shelves_Back stays as the collision.
  2. HubWalks: all 91 intended walks open, 0 blocked. That includes 14-15, 16-17, 18-19, 19-20, 19-21, 20-21, 24-25 and 26-27.
  3. All five 10-wide door walks are open.
  4. Clearance, flat distance to the nearest MapTown solid between 0.5 and 6 over the floor:
     - Anchors and NpcSpots at the counters and desk stay at 3.00, as the greybox has them.
     - The other points keep 6.04 or more.
  5. Door aisles: clear, apart from the flat rugs and the kept counters and desk.
  6. Keeper zones: clear (Shop x 83.5..97.5, Locker -96.5..-83.5).
  7. Over the Classes bays: clear.
  8. Containment: every piece stays inside its room, apart from slivers of 0.01-0.12 at the floor (legs, coin edges) and the shelf crowns, which reach 0.05 into the side walls.
  9. Names: 37 keys, none kept or patterned (no Bay_, Board_, Screen, Lamp, NpcSpot, PromptAnchor, Mannequin_). No Seat, prompt or script anywhere in the kit.
- Filing preview (VW_WORLD_FILING_PREVIEW2): 70 rows with atlas = 3 and 77 with atlas = 2. Selene (pipeline\vendor\selene.exe, std roblox): 0 errors, 0 warnings, 0 parse errors. No Luau was touched.
- Seen: all five stills at full size, with 2x crops of the vault door and plinths, the Locker's counter and dress forms, and the Library's desk. Also draft looks of all five and the contact sheet.
  - The Library desk's reading slope faced the wall; it is flipped so the book faces the visitor.
  - The Shop's scales hid Maple's face; they moved 2.2 along the counter.

WHERE THE STILLS FLATTER ROBLOX:
1. No weld in the stills. The bevelled timbers, joists and moulding shade softer in Roblox (numbers above). Floors, shelves, counters and paintings stay flat.
2. Stand-ins for kept things the kit does not model:
   - Maple and Juniper are the default character.
   - The chest displays are plain coloured boxes.
   - The eight bays are coloured blocks with no class mannequins.
   - The Beam is not drawn (it is Transparency 1 until a big roll).
3. Each building's upper storey and roof are left out, as InteriorFade fades them while you are inside. That is why the Vault's well shows sky and lets the sun in. Roblox does the same only while the fade is applied.
4. Every Glow is on. In game they follow HubLighting (the filing makes them disabled). Point lights here are soft, and only Chandelier_1 shadows. The sconce and candle Glows cast no shadows, so in Roblox their light passes through walls.
5. One flat ambient for the whole shot (Ambient #7C808A). Roblox decides indoor versus outdoor per voxel.
6. The mirror is painted silvering and reflects nothing. The paintings, goods and books are painted, so lower mips lose detail.
7. Crisp sun shadows through the lattices, 64-sample anti-aliasing, a painted sky gradient, and Blender's bloom.

CHOICES YOU DID NOT GIVE ME:
- Glow lights:
  - I held each building to its section 8 cap (8, or 10 for the Classes hall), which includes the 2 door lanterns.
  - Rooms: 2 chandeliers and 4 sconces; the Library 2 sconces and the 2 reading-table Candle_Cluster; the Classes hall 3 chandeliers, 2 braziers and 2 door sconces.
  - Desk_Index's candle flame is Neon with no light, so the Library stays at 8.
- Library walls:
  - The back wall reuses seven Bookshelf_Tall at a 6.3 pitch, boxes off. The greybox Shelves_Back stays as the exact collision, renamed Collision_ShelvesBack.
  - The side walls are new built-in runs. The greybox's 9-tall shelf boxes ran across the windows, so each run has a low window seat under its window (a book row and a red velvet cushion) and stays clear above 3.
  - The runs keep the greybox's full 24 x 9 x 1.5 box. Names avoid "Bay": Bookcase_Window_24_A and _B.
- The Vault's ceiling:
  - A well (Ceiling_Oculus_16) replaces two panels round the kept Beam.
  - There is no tie beam at z 79; the beams are at 66 and 92 under the chandeliers.
  - The door is shut steel in a ring of 16 voussoirs, with no collision, as the greybox's.
  - Gold piles are walk-through, as the greybox's were.
- The Locker's mannequins are dress forms (Dress_Form_Blue and _Red), so no piece is named Mannequin_* like the runtime class mannequins. The tunics use the banner cloths, with the lozenge on the chest.
- Beams and chandeliers: chandeliers stay at the greybox's positions, and tie beams sit over them.
  - Shop and Library: beams at zc-11, zc and zc+11.
  - Locker: zc-13, zc and zc+13. Vault: zc-13 and zc+13.
  - Classes: beams at -4, 12 and 28.
  - The Classes hall's 64 = 4 x 16 floor and ceiling run under the end walls to their outer faces, hidden in the wall.
- Visible cases are shallower than their boxes where the walls' posts and rails stand: Shelf_Goods 2.4 against 3, Wardrobe 3.4 against 4.
- New solids against the walls, all proved clear of every walk and point: Brazier_A x2, Weapon_Rack x6, Sack_Grain x2, Barrel, Barrel_Cradle, a third Block_Crate, Strongbox x2, Fabric_Rack, Lectern_Open.
- Scales_Brass sits 2.2 along the counter (z -52.8), off Maple's line from the door.

PRINCIPLES CHECK:
- 1 World first: PASS. Each room says what it sells or does from the door: goods shelves and scales, chests on plinths before a vault door, wardrobes, a mirror and dress forms, a runner to the bays, a desk with an open book among shelves. Prompts stay at the counters.
- 2 Show, don't tell: PASS. No text anywhere: goods, books, labels and paintings are all wordless. Rooms are told apart by props and colour (green goods, gold, tailoring cloths, banners, books).
- 3 Every action answers back: RISK. This is a static kit. The hooks are in place (banner cloths with a Hinge, Brazier_A Fire, the candle panes, the Vault's well for the Beam), but motion and sound are code still to come.
- 4 One clear goal: PASS. Every door aisle is clear to the keeper or desk. Rugs and runners lead the eye from the door to the prompt. In the Classes hall the runner points at the bays.
- 5 The fair is alive: RISK. Candles, braziers and keepers are in place, but nothing moves in a still.
- 6 Players' words: PASS. No new words.
- 7 Phone first: RISK. The town is at 227,333 of 350,000 triangles and 1,203 kit MeshParts, with no new sheet. Small props cast no shadows and floor tiles are instanced. Not measured on a phone (open risk V9).
- 8 Calm, kind and honest: PASS. Practice weapons only, warm candlelight, friendly faces. The gem plinth and gold are decoration; nothing is sold here. The flatter list above is explicit.
- 9 Test hooks never shape the UI: PASS. Every replaced solid keeps its exact box, so HubWalks, the door walks and the clearance checks see the same solids. No kept name is used. Chandelier names (Chandelier_n) are given per row for C43.

HANDOFF:
- Files: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\library-placement.json, classes-placement.json, locker-placement.json, shop-placement.json and vault-placement.json (build). 297 interior rows, 0 moments, 3 open questions.
- Game Master, before anything reaches Studio:
  1. Upload world_atlas_3.png, the new file. If run 1's sheet 3 was already uploaded, upload it again.
  2. Set the WorldAtlas3 row in art/uploaded-world.json to sha1 c5b856f2bb852584593bfb1602ea9d63cb81ae59. Sheet 2 is unchanged by run 2.
  3. Rerun make_world_kit.py, so world/49 gains the run-2 rows.
  4. Import batch-17 to batch-19 with the Gate B settings (Scale Unit Stud, Merge Meshes off), then run 49.
  5. Freeze CELLS3 at upload.
- Placing: each row is ServerStorage.WorldKit.<key>:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)) into the Building's folder. Interior and Ceiling are already named in the rows.
- Row fields:
  - "name": rename the model (Chandelier_1..3).
  - "shadow": that Glow's Shadows = true.
  - "replaces": the greybox part to remove.
  - "boxes": "off": delete the model's Collision_* parts.
  - Each JSON's greyboxRoom lists what goes, what turns invisible and what stays.
- Floor_Planks_8x16 / Floor_Slate_8x16 <- greybox Floor (Transparency 1, CastShadow false; it stays the collision and the footsteps) | motion none | sound existing footsteps by material | fx none
- Ceiling_Panel_8x16, Ceiling_Oculus_16, Ceiling_Beam_40 <- Ceiling.CeilingSlab and CeilingBeam_1..4 (remove) : CastShadow true; InteriorFade's camera-height rule as today | motion none | sound none | fx none. The Vault Beam rises through the well on a big roll (existing Rewards flash).
- Chandelier_Iron (named Chandelier_n) <- greybox Chandelier_n : the Glow on Chandelier_Iron_Pane replaces the TownLight (Range 24, Brightness 1.4, #FFD9A0); Shadows on Chandelier_1 only | motion none | sound none | fx CandleGlow wobble
- Sconce_Candle, Candle_Cluster <- new : Glow Range 10 / 8, no shadows; add their Glows to HubLighting's list | motion none | sound none | fx CandleGlow wobble
- Counter_Shop, Counter_Tailor, Desk_Index, Shelf_Goods_11_A/B, Table_Trestle_5x3, Wardrobe_8, Dressing_Panel, Plinth_Chest_Wood/Gem, Bookcase_Window_24_A/B, Block_Crate <- the greybox solid named in "replaces" (remove; the kit box is exact). The kept chest displays stay on the plinth tops at 205.0 | motion none | sound none | fx none
- Bookshelf_Tall x7 <- Library Interior.Shelves_Back: rename the greybox part Collision_ShelvesBack (Transparency 1, CanQuery false) and delete the shelves' Collision_* | motion none | sound none | fx none
- Bench_Wood x3 (Classes x2, Locker) <- new : delete their Collision_* (run 1 issue #1) | motion none | sound none | fx none
- Brazier_A x2 (Classes) <- Brazier_North / Brazier_South (remove) : light its Fire attachment as the portal braziers do | motion none | sound existing brazier fire | fx existing brazier flame
- Banner_Blue / Banner_Gold (Classes x4, Vault x2) <- greybox banners (remove) | motion BannerSway from the cloth's Hinge | sound none | fx none
- Vault_Door_Round, Gold_Pile x2 <- VaultDoor, VaultDoor_Hub, GoldPile_North/South, plus WindowPanel_* and WindowBar_* (remove; the barred wall modules are finished inside) | motion none | sound none | fx a gold sparkle on the piles, optional
- Mirror_Wall, Dress_Form_Red/Blue, Rug_Woven_10, Carpet_Runner_28, Globe_Floor, Ladder_Library, Scales_Brass <- Mirror, Mannequin_1/2, Rug, Carpet, Globe, Ladder, Scales (remove; none were solid) | motion none | sound none | fx none
- world-builder lib: add the 36 new pieces' triangle counts to V2.TRIS, from the manifest's tris.
- Open questions:
  - Invisible greybox solids (see #1): rename them Collision_*, or exempt them in verifyTown?
  - Is the Forge's Glow over its zone cap acceptable (see #3)?
  - Should gold piles stay walk-through?

ISSUES:
#1 [MEDIUM]: Invisible greybox solids trip verifyTown's rule
Location: each Building's Floor (all five) and IndexLibrary Interior.Shelves_Back
Expected: invisible solids are Collision_* boxes only.   Actual: the plan keeps the Floor and the Library's Shelves_Back as invisible collision, as the Forge's Floor already is.
Impact: V2.verifyTown flags "invisible solid that is not a Collision box or a Ramp"; nothing a player feels.
Fix: world-builder — rename Shelves_Back to Collision_ShelvesBack (CanQuery false). For the floors, follow whatever the Forge's integration settles: rename to Collision_Floor if standTop and footsteps allow, or exempt Floor in verifyTown.

#2 [MEDIUM]: Weld softening shown only by simulation
Location: batch-17.fbx to batch-19.fbx
Expected: flat boards, shelves, counters and paintings.   Actual: proved by the re-import weld check (numbers above), not yet seen in Studio.
Impact: if Roblox rounds more than the simulation, counters and frames could look pillowy.
Fix: Game Master — after import, look at one Counter_Shop, Wardrobe_8 and Ceiling_Oculus_16 under the SunnyDay sun.

#3 [LOW]: The Forge is over its section 8 Glow cap
Location: UpgradesStall (Gate S): 12 Glows against 8. Town 71 of 120.
Expected: per-zone caps hold.   Actual: the Forge's 6 sconces, 2 chandeliers, hearth, candle and 2 lanterns.
Impact: none on the town cap. Run 2's rooms all fit their own caps.
Fix: architect — raise the Forge's cap to 12 (one row in section 8), or trim two Forge sconces.

#4 [LOW]: New solids where the greybox had none
Location: Brazier_A x2, Weapon_Rack x6, Sack_Grain x2, Barrel, Barrel_Cradle, a third Block_Crate, Strongbox_Iron x2, Fabric_Rack, Lectern_Open
Expected: none.   Actual: their own boxes, all against walls.
Impact: none on bots. All walks, door walks, aisles, keeper zones and points were re-proved.
Fix: none needed; world-builder re-runs verifyTown after placing.

#5 [LOW]: Some cases sit shallower than their boxes
Location: Shelf_Goods_11 (visible 2.4, box 3), Wardrobe_8 (3.4, box 4), the Library back shelves (1.65 under the greybox's 2)
Expected: none.   Actual: the last 0.35-0.6 of each box, against the wall, is invisible.
Impact: a player cannot reach it; the walls' posts and rails stand there.
Fix: none.

#6 [LOW]: Gold piles are walk-through
Location: Gold_Pile x2 in the Vault corners
Expected: as the greybox (not solid).   Actual: same.
Impact: a player in the corner wades through coins.
Fix: architect or experience-designer, only if wanted — a low 4 x 1.2 x 4 box.

#7 [LOW]: Sheet 3 must be uploaded again
Location: art/world/world_atlas_3.png (new sha1), CELLS3
Expected: the uploaded sheet matches the manifest's atlas3Sha1.   Actual: run 2 added 12 cells; no run-1 rect moved.
Fix: Game Master — upload it, record the row, freeze CELLS3.

WAITING ON AIDEN:
- None. Gate H, the art pass's own gate, follows once the rooms are integrated in Studio.

READY FOR REVIEW
