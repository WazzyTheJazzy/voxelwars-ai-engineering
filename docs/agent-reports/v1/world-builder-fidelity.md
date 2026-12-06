=== WORLD BUILT ===
Cycle: voxelwars v1, fidelity build 1 (track W1)
Studio: d8f5f14a-4fd7-42ac-8d89-ae4aefaf9985 (place "VoxelWars", placeId 102398406188704; the id in the task, 1ba306bb..., was no longer connected, the only instance listed matched the place name and every write chunk asserted GameId 10773531246 and PlaceId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-fidelity.md
Task: props detail pass to the zone caps, CastShadow and light-shadow discipline, 3-grid wall check, HubNpcSpot look attributes, 5 hats and 6 capes on the 3/16 grid.

BUILD TYPE: detail (additions to 16 existing zones)
LIGHTING: skipped (task: Lighting is not mine; ClockTime 14.5, Brightness 3 untouched)

ZONES CHANGED (parts after / cap / added this cycle):
- HubIsland 110 / 110 / +80: 26 hanging root voxels, 2 skirt-step layers under the grass lip on 4 sides, 2-layer grass tufts (skipped 2 tuft parts at the cap)
- SpawnPad 59 / 60 / +32: 0.5 trim ring + corner caps, 4 lamp bases, 16 lantern cage posts, gold tile bevel
- Spine 30 / 30 / +20: curbs, 12 curb posts, lamp bases, end blocks
- Walkways 79 / 90 / +42: edge curbs + curb posts on all 4 walkways, 8 lamp bases
- Plaza 135 / 140 / +84: bench armrests/back posts/top rails/centre legs, lamp cages + bases + finials, pumpkin leaves + ridges, bevelled floor ring + corner blocks/steps
- ArenaPortal 111 / 120 / +78: arch in 3 stepped depth layers (rear, front A, front B; columns as alternating-offset courses, 3-step lintels), 11 Neon #B26CFF rune/trim strips (opening kept 10 wide by 14 tall), bevelled base step, keystone frame, plinth caps
- LeaderboardRow 125 / 130 / +75: board frame corner blocks and inner bevels, 3-tier side steps per podium, podium caps, title caps, 4 hanging banners, floor trim ring
- ClassesHall 207 / 230 / +117: bay frame beams, pedestal caps, class banners (8 colours), divider bases/caps, 4 pillars (base, shaft, cap ring, cap top), cross beams, corbels, plinths, cornices, door jamb trims, door step, roof eaves/ridge, lantern cages
- IndexLibrary 200 / 200 / +112: 3 windows (frame, pane, mullions, 0.4-deep insets), stools, table runners, rug fringe, lectern stand, chandelier arms + candles, roof eaves/ridge/lips, book-spine voxels in 5 colours as far as the cap allowed (13 spine parts skipped at the cap)
- Garden 109 / 110 / +62: planter trims on 6 beds, 6-pumpkin patch with stems and leaves, 12 stepping stones, bench legs/arms, sign frame
- ShopStall 156 / 170 / +81: valance flaps, third awning row + poles, 3 crate stacks with bands/corners, 6 sacks, keeper mat, counter bands, shelf brackets, plinths, roof eaves, lantern cage
- UpgradesStall 113 / 140 / +74: second anvil (5 stacked boxes on a stump), tool rack (hammers, blades), forge corners/embers/hood steps, chimney bands, bellows, barrels, log stack, valance, keeper mat, counter ingots, plinths, eaves
- LockerBooth 98 / 120 / +68: 2 wardrobes (body, doors, handles, cornice, feet), mirror studs/finial, cape hooks and rack trims, keeper mat, clothes crates with bands, hat stands, rug border, plinths, cornices, eaves, lantern cage, cape display plinth
- CrateStage 110 / 130 / +68: 12 alternating-depth (0.5) curtain folds + valance/trim/pole/ties, crate corner trims + lid studs + raised clasp frames, pedestal trims, gem shards, sign frame + post bases/caps, extra stage step, stage trims and corners, inlay corner tiles
- TrainingYard 120 / 120 / +53: straw tufts, arm straw, neck bind, eyes and waist rope on each of the 4 dummies (inside the Dummy models, CanQuery false so HitBox/hover are unaffected), 3 target boards (frame, face, ring, bull), hay bale bands (3 skipped at the cap)
- Decor 260 / 260 / +111: per tree (10): 4 root-flare voxels, 2 offset canopy blobs, 3 droop voxels; 3 two-layer rocks with pebbles; fence-post caps (10 skipped at the cap)
- HubWaypoints 12 / 12 / 0 (untouched)
All new parts: Anchored, CanCollide false, CanQuery false, descriptive names, textured where the palette has a block variant (BlockType + PaletteKey like the rest), SmoothPlastic palette hex for accents, Neon only for the portal runes, forge embers, crate gem shards and the flame halo.

TAGGED OBJECTS (unchanged counts):
- HubStation 15, ClassPedestal 8, LeaderboardBoard 3, LeaderboardStatueSlot 3, CrateDisplay 2, HubNpcSpot 3, TrainingDummy 4, HubWaypoint 12, CameraPoint 16
- HubNpcSpot now also has LookSkin, LookHair, LookEyes (strings): Maple/Shop = Skin_Clay, Hair_CurlyBrown, Eyes_WideHazel; Bram/Upgrades = Skin_Ash, Hair_BuzzDark, Eyes_NarrowGrey; Juniper/Locker = Skin_Frost, Hair_LongBlonde, Eyes_RoundBlue (the rows in the rev 1 Config table)

CASTSHADOW AND LIGHT SHADOWS:
- CastShadow set false on 118 parts: every part under 1 stud in all three dimensions, HubIsland Stone1-3, and fully transparent parts
- PointLight.Shadows true on the 4 Plaza lamp lanterns only; every other PointLight in Map has Shadows false (0 needed changing, none were on)

COSMETICS RE-AUTHORED (ServerStorage.Cosmetics, grid 1 px = 0.1875 stud, Anchored, CanCollide false):
- Head slot, AttachPart "Head", AttachOffset = handle-relative CFrame (head half 0.75 + 0.05 gap + lift + handle half height, x/z from the union centre), every hat is one union Handle:
  - Head_PumpkinHat 1.875 x 1.5 x 2.062 (10x8x11 px)
  - Head_Beanie 1.875 x 1.5 x 1.875
  - Head_KnightHelm 1.875 x 1.875 x 2.062 (crest and visor)
  - Head_Crown 1.875 x 0.9375 x 1.875 (4 prongs, purple gem)
  - Head_FlameHalo 2.25 x 0.9375 x 1.875, Neon, lifted 3 px above the head (floats)
- Cape slot, AttachPart "Torso", AttachOffset CFrame(0, -0.375, 0.47) (equals the Config CapeOffset fallback): 6 models Cape_Red, Cape_Autumn, Cape_Knight, Cape_Emerald, Cape_Phoenix, Cape_Starfall. Each is Handle 1.875 x 3.0 x 0.1875 (10x16x1 px) plus a Trim hem 1.875 x 0.375 x 0.375 (Neon on Phoenix and Starfall). Names, model attributes Slot/AttachPart/AttachOffset and the Handle/Trim part names are unchanged, so the colour per id and the CosmeticService lookups hold.
- 5 Head models + 6 Cape models = 5 + 12 = 17 parts, all in ServerStorage (not in the Map count).

ASSETS INSERTED: None. Generated: none.

VERIFICATION:
- Unanchored parts: 0; default-named instances: 1 (Map.SpawnPad.SpawnLocation, the architecture's own spawn name, pre-existing)
- Decorative or thin parts with CanCollide=true: 0 added (every new part is CanCollide false)
- Untagged slabs with CanCollide=false flagged by the check: 90, all decoration and named: the pre-existing inlays, mats, tree canopies, crate lids/bands and Forge.Coals, plus this cycle's trims and caps (PlinthCap, PodiumCap, PedestalCap, PedestalTrim, RoofRidgeCap, WindowPane, WardrobeCornice, HoodStep, ChimneyCap, KeeperMat). None is a floor, wall or platform.
- Interactive objects inside solid geometry: 0 (buried check over all tagged non-collide parts)
- Sealed openings: 0 (nothing solid was added; the portal arch opening stays 10 x 14, the ClassesHall doorway is untouched, the new door step is non-colliding)
- Tag counts match the tags table: yes (see TAGGED OBJECTS)
- Part caps: all 16 zones at or under their cap (overCap list empty)
- Console errors or warnings from these chunks: 0 (one print "trees found 10 fence posts 22"; the other output is the scripter's mirror dump and Material Manager plugin noise)
- Screenshot: not taken. screen_capture needs a capture_id argument this session did not have, and the Edit viewport has returned white in earlier cycles; geometry was checked by point tests and counts only.
- 3-grid wall scan (read-only): 5 textured wall parts still have a length that is not a multiple of 3: ClassesHall NorthWall and SouthWall 40 x 18 x 2, EastWall_North and EastWall_South 2 x 18 x 14, EastWall_Header 2 x 6 x 16. Left as is: snapping the 40-stud walls to 39 or 42 leaves a 1-stud stub or gap at a building corner, and the 14 and 16 spans define the 16-stud doorway (clear width 16, kept). Texture tiling is world-anchored, so the cost is a cut tile at one end, not a seam.

TOTAL PART COUNT: 2034 / 2172 (the architecture's static Map cap; budget line 2770 includes runtime rigs; was 877 at the start)
SPAWN: Map/SpawnPad/SpawnLocation at (0, 201.6, 56), unchanged and the only SpawnLocation (enabled)

REMOVED: None (the old 5 hat and 6 cape models were destroyed and rebuilt in place by name, which is the re-authoring the task asked for)

ROLLBACK:
- Added parts: every added part is a child of an existing zone folder and every name is listed in the chunk files world/31 to world/34. To undo a zone, delete the added parts (all new parts have CanQuery false and none are tagged); the original hub chunks 10, 11, 12 and 20 rebuild the original 877 parts.
- CastShadow and light changes: 35_shadows_npc_gridscan.luau; set CastShadow true again on the 118 parts if needed. No light changed value.
- HubNpcSpot: remove the attributes LookSkin, LookHair, LookEyes from the 3 spots.
- Cosmetics: the old hat and cape models are in git only through world/12_training_decor_cosmetics.luau; re-run its "ServerStorage.Cosmetics" block to restore them.
- Lighting: not touched (ClockTime 14.5, Brightness 3).

ISSUES:
#1 [MEDIUM]: HubNpcSpot TorsoColor and LegsColor not retired yet
Location: Workspace.Map.ShopStall.NpcSpot, UpgradesStall.NpcSpot, LockerBooth.NpcSpot
Expected: TorsoColor and LegsColor retired (architecture section 3)   Actual: kept, because ServerScriptService.Server.Services.LobbyService line 265 still reads TorsoColor and the scripter's S2 track has not landed
Impact: none now; removing them first would break the keeper rigs
Fix: luau-scripter — after LobbyService reads LookSkin/LookHair/LookEyes, tell world-builder to clear the two attributes (a one-line execute_luau)
#2 [LOW]: NpcLooks rows come from revision 1
Location: the three HubNpcSpot look attributes
Expected: rows from Meta.Character.NpcLooks (revision 2 says they are re-picked)   Actual: Meta.Character.NpcLooks is not in the place yet and revision 2 gives no new row ids, so I used the revision 1 Config table ids (Skin_Clay, Skin_Ash, Skin_Frost and so on)
Impact: if S1 renames the skin/hair/eye ids, the keepers fall back to the default look
Fix: luau-scripter — LobbyService should resolve the look from NpcLooks by Role, or tell world-builder the final ids to rewrite
#3 [LOW]: Caps reached in 5 zones, a few listed details dropped
Location: HubIsland (2 tuft parts), IndexLibrary (13 book spines), TrainingYard (3 hay bale bands), Decor (10 fence-post caps)
Expected: full detail list   Actual: stopped at the zone cap, not over it
Impact: cosmetic only
Fix: architect — raise those caps if the missing details matter
#4 [LOW]: Hat pivot assumption
Location: ServerStorage.Cosmetics.Head.*
Expected: CosmeticService places Handle.CFrame = Head.CFrame * AttachOffset   Actual: offsets computed on that assumption (as the earlier hats were); not exercised in a play session by me
Impact: if the service welds by another pivot the hats sit off; the playtester's C43(d) check (Handle centre above the Head centre) would show it
Fix: luau-scripter — none unless C43(d) fails

WAITING ON AIDEN:
- None

READY FOR REVIEW
