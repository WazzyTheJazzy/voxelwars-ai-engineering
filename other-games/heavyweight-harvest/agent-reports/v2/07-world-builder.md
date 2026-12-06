=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 1 (one-shot folder mode), build steps 2b + 3b in one run (world-builder part A and part B)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/07-world-builder.md
Task: build the world-builder items of architecture-v2.md (C2 Props, C3, C4, C5, D steps 2b and 3b): flat Rosette pin, raised ScaleDisplay on a ScaleTower, WeighCameraMark, per-patch ArrivalPoint / SpawnCameraMark / HostMark, rotated price signs, Custom prompts, Assets.Props, 6 R15 people with voxel accessories, counter crates and CustomerMark, SeedCart and CartRoute, LeafSources, FreeDecor x6

BUILD TYPE: addition
LIGHTING: skipped (live game; the task says never touch Lighting and architecture-v2 C3 says unchanged). Found and left as ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128 (v1 golden-hour values; ClockTime is 0.5 above the generic 10-16 band, an architecture value)

ZONES BUILT:
- Map/Hub: 148 parts (v1 35 + 113 new), 6 lights (v1 lanterns, none added), openings: none, CameraPoint: yes (v1, unchanged). New: WeighStage.ScaleDisplay raised and widened, WeighStage.ScaleTower (2), WeighStage.WeighCameraMark; SeedStall.Crates.Crate1-4 and SeedStall.CustomerMark; People (6 R15 rigs, 104 parts, 90 of them the R15 body MeshParts); LeafSource; SeedStall.Counter.ShopPrompt set to Style Custom.
- Map/FairPaths: 22 parts (v1 3 + SeedCart 10 + CartRoute 7 waypoints + LeafSourceWest and LeafSourceEast 2), 0 lights, openings: none, CameraPoint: yes (v1, unchanged)
- Map/Patches: 223 parts (v1 181 + FreeDecor 6 x 5 + HostMark 6 + SpawnCameraMark 6), 12 lights (v1 lanterns, none added), openings: none (gates unchanged), CameraPoint: yes (v1, unchanged). Per patch: ArrivalPoint moved, SpawnCameraMark, HostMark, PriceSign + PriceSignStakes of slots 2-5 rotated with SignGui.Face = Front, the 15 slot prompts set to Style Custom, FreeDecor.
- Map/Ground: 2 parts, unchanged. Map/Perimeter: 55 parts, unchanged.
- Outside Map: ServerStorage.Templates.Pumpkin.Rosette rebuilt and ReplicatedStorage.Assets.PumpkinPreview.Rosette added as the flat pin (template and preview stay at 6 BaseParts each); ReplicatedStorage.Assets.Props created (WateringCan_Tin, WateringCan_Brass, GlowRing, TrailDot).

MEASURED VALUES FOR HANDOFF (the numbers the Game Master and the scripter read):
- Rosette top: 4.5 template studs, so Visual.RosetteTopStuds = 4.5 (the v1 bow's top was 8.0). Template frame: pivot (0, 0, 0), pumpkin base at y 0, Body y 0..5, Stem y 4.5..6.5, so the pin's top meets the stem's base. The Rosette is one UnionOperation, centre (0, 2.75, -3.75), size 3 x 3.5 x 0.5 (x -1.5..1.5, y 1.0..4.5, z -4.0..-3.5), Transparency 1, UsePartColor true, colour #f2c230, CanCollide / CanQuery / CanTouch false. Identical in ReplicatedStorage.Assets.PumpkinPreview.Rosette. It scales with ScaleTo.
- ArrivalPoint, all six patches: moved 4 studs deeper into the patch than v1 (u 4 -> u 8, so x = +-44 instead of +-40), onto the aisle centreline (z = the patch centre), directly across the aisle from Slot1's and Slot2's soil centres (same x), y 4 unchanged. It faces Slot1's soil, yawed 20 degrees toward the patch interior (Orientation Y +20 on west patches 1-3, -20 on east patches 4-6). Absolute: Patch1 (-44, 4, -40), Patch2 (-44, 4, 0), Patch3 (-44, 4, 40), Patch4 (44, 4, -40), Patch5 (44, 4, 0), Patch6 (44, 4, 40). The standing-character volume at each overlaps no collidable part.
- SpawnCameraMark (Gate.SpawnCameraMark, inert 1 x 1 x 1, Transparency 1): 2.0 studs inside the gate line, 10.4 studs toward the plot-2 side of the aisle, 9.14 up. Patch1 (-37.99, 9.14, -29.59), Patch2 (-37.99, 9.14, 10.41), Patch3 (-37.99, 9.14, 50.41), Patch4 (37.99, 9.14, -29.59), Patch5 (37.99, 9.14, 10.41), Patch6 (37.99, 9.14, 50.41). Look: 30 degrees off the -z axis toward the interior, pitched 16 degrees down: the pose the default camera settles into 12.5 studs behind the arriving character's head. In an 844 x 390 capture Slot1's pumpkin lands at (0.58, 0.48) on patches 1-3 and (0.42, 0.48) on 4-6 (see #5), the HostMark at (0.61, 0.57) / (0.39, 0.57).
- HostMark (Gate.HostMark, inert 2 x 0.2 x 2, flat on the aisle at y 1.1, rotated to face the arrival point): 4.5 studs inside the gate line and 3.0 toward Slot1's side of the aisle. Patch1 (-40.5, 1.1, -43), Patch2 (-40.5, 1.1, -3), Patch3 (-40.5, 1.1, 37), Patch4 (40.5, 1.1, -43), Patch5 (40.5, 1.1, -3), Patch6 (40.5, 1.1, 37).
- PriceSign + PriceSignStakes, slots 2-5 on all six patches (24 signs): each stands in the gate-side half of its plot, rotated so its Front looks at the gate centre (dot with the gate direction 1.00, with the arrival point 0.84-1.00); SignGui.Face = Front on all 24. Sign centres from the patch centre, as (studs inside the gate line, z offset): slot 2 (5.5, +13.5), slot 3 (20, -11), slot 4 (20, +14), slot 5 (36, -11); signs at y 3.5, stakes at y 1.5. The south-row signs sit behind the spawn camera so they never crowd the first view.
- ScaleDisplay: 14 x 6 x 1 at (0, 20, 25.5), bottom y 17.00 = ScalePlatform top (4.00) + 13.00 (C3 needs at least 12 + 1), CanCollide false; DisplayGui kept (Front, PixelsPerStud 64, NameLabel and WeightLabel, ready for KindLabel). ScaleTower (Model, 2 unions, non-colliding): TowerLegs 8 x 9 x 1 at (0, 11.5, 25.5), y 7..16, standing on the scale house roof; TowerFrame 16 x 8 x 1 at (0, 20, 25.5), y 16..24, a ring that holds the display.
- WeighCameraMark: inert 1 x 1 x 1 at (0, 14, -8), look (0, -0.033, 0.999): 19 studs in front of the deck's front edge, 27 from the platform centre. A capture from it holds a 4-, 8- or 12-stud pumpkin and the display in 844 x 390 and in 390 x 844 (worst NDC at D 12: 0.74 landscape, 0.90 portrait) with a clear line of sight. See #1 about the B4 pull-back.
- Seed cart, parked at the route start: FairPaths.SeedCart (Model, 10 parts, all Anchored, no collide, query or touch), no PrimaryPart, WorldPivot = the cart's ground centre (-30.5, 1, 57.5), front = -Z. CartBody 4 x 3 x 12 (8-long bed plus 4 of shafts), Canopy 5 x 1 x 8, WheelLeft and WheelRight 0.5 x 3 x 3, CartCrate1-3 1.5 x 1.5 x 2, Pony: PonyBody 2 x 2 x 4.5, PonyMane 1 x 2 x 4, PonyLegs 2 x 1.5 x 3.5. Overall bounds 5 x 5 x 15 with Turnip. CartRoute (Folder, 7 inert parts): Waypoint01 (-30.5, 1, 57.5) the parked start beyond WestPath's far end; Waypoint02 (-30.5, 1, -5) the turn after running down WestPath's centre past the three west gates; Waypoint03-06 (-29.97, 1, -7.68), (-28.45, 1, -9.95), (-26.18, 1, -11.47), (-23.5, 1, -12) the arc onto the plaza; CartStop (-22, 1, -12). Extra, not in the C5 table: each route part carries a number attribute RouteIndex 1-7 (CartStop = 7) so the order never depends on name sorting (CartStop sorts before Waypoint01 alphabetically); ignore or delete it if unwanted.
- People (Hub.People, Models, tag FairNpc, anchored HumanoidRootPart, Humanoid EvaluateStateMachine false / HealthDisplayType AlwaysOff / BreakJointsOnDeath false, Animator present, engine default face, no Animate script, no catalog clothing): Host (DisplayName "Hattie Marrow", Role Host, Home Stage) root (-8, 6.19, 13.4), feet on the deck at y 3.0 beside the platform on the side away from the Records Board, facing -Z, BoaterHat + BowTie; Keeper ("Pip Furrow", Role Keeper, Home Stall) root (0, 4.19, -17.5) behind the counter facing +Z, StrawHat + Apron; Fairgoer1 (-12.5, 4.19, 6.0) KnitHat, Home StageFront; Fairgoer2 (12.5, 4.19, -4.5) FlatCap, Home StageFront; Fairgoer3 (17.5, 4.19, -5.0) Beret, Home Board, facing +X at the Records Board; Fairgoer4 (-16.5, 4.19, -5.5) Scarf, Home Square near the scarecrow. Host and Keeper show their names within 40 studs (DisplayDistanceType Viewer); the fairgoers show none.
- Stall: SeedStall.Crates.Crate1-4 (UnionOperation 1.5 x 1.5 x 2, y 4.0..5.5 on the counter top, z -16..-14) at x -2.25, -0.75, 0.75, 2.25, CanCollide false, CanQuery true so a tap reaches them; SeedStall.CustomerMark (0, 1.1, -11) 3 x 0.2 x 3, inert.
- Leaf sources (inert, Transparency 1): Hub.LeafSource 50 x 0.5 x 50 at (0, 30, 0); FairPaths.LeafSourceWest 14 x 0.5 x 100 at (-30.5, 28, 0); FairPaths.LeafSourceEast at (30.5, 28, 0).
- FreeDecor (Model per patch, tag FreePatchDecor, PatchIndex 1-6, 5 unions, no collide or query): ShowPumpkin1-3 (7 x 6.5 x 7, seated on the soil tops of Slot1-3, Patch / Sugar Pie / Atlantic palettes), Scarecrow on Slot4's soil, HayBale inside the fence by the gate at (+-38.6, 2.62, cz - 13.75); nothing in the aisle or gate.
- Prompts: all 91 ProximityPrompts under Map are Style Custom (ActionPrompt E x30, WaterPrompt R x30, BoostPrompt F x30, ShopPrompt E x1); keys unchanged. See #2.
- Props (ReplicatedStorage.Assets.Props, all inert, Anchored): WateringCan_Tin and WateringCan_Brass (Model, 1 union each, 8.5 x 6.5 x 4, base at y 0, pivot at the union centre (-0.5, 3.25, 0), colours #8da0af / #c19622), GlowRing (Model, 1 Neon union 8 x 0.5 x 8, #ffd27a, pivot (0, 0.25, 0)), TrailDot (Part 0.5 cube, Neon #ffd27a).
- Part Budget by zone: Ground 2 / 2, FairPaths 22 / 27, Hub 148 / 152, Patches 223 / 223, Perimeter 55 / 55.

TAGGED OBJECTS:
- FairNpc: 6 (Model; Role string Host / Keeper / Fairgoer x4; Home string Stage, Stall, StageFront x2, Board, Square) new this cycle
- FreePatchDecor: 6 (Model; PatchIndex number 1-6) new this cycle
- Patch: 6, PatchSlot: 30, SeasonalDecor: 75 (v1; counts re-verified, untouched)
- CameraPoint: 5 (one per zone folder, v1, untouched)

ASSETS INSERTED:
- None from the Creator Store or the catalog: no insert_asset, no generate_mesh / generate_procedural_model / generate_material call, nothing priced, no asset id chosen by me.
- Six R15 rigs created with Players:CreateHumanoidModelFromDescription from an empty HumanoidDescription with body colours (Animate LocalScripts stripped: 0 scripts left under Map; no clothing, Shirt, Pants or CharacterMesh). The engine fills in Roblox's own default R15 avatar assets, listed for the Game Master's media check (each set repeats on all six rigs): the 14 body-part MeshIds https://assetdelivery.roblox.com/v1/asset/?id= 7430070991, 7430070997, 7430071005, 7430071013, 7430071038, 7430071039, 7430071041, 7430071044, 7430071049, 7430071065, 7430071082, 7430071105, 7430071109, 7430071119; on each Head the MeshId 123480233606534 with TextureID 111092388570647 and the default face Decal rbxasset://textures/face.png. No other Sound, Decal or Texture is in the rigs.
- Local voxel models (shared-assets/voxel/models/giant-pumpkin/*.json, built with the pasted VoxelBuilder, union mode, no union fell back to several parts): RosettePin -> Templates.Pumpkin.Rosette and Assets.PumpkinPreview.Rosette (1 union each); WateringCan -> Assets.Props.WateringCan_Tin / _Brass; GlowRing and TrailDot -> Assets.Props; ScaleTower -> Hub.WeighStage.ScaleTower (2 unions); FairCrate -> Hub.SeedStall.Crates.Crate1-4 and FairPaths.SeedCart.CartCrate1-3 (7 unions); SeedCart, CartWheel x2, CartPony -> FairPaths.SeedCart (10 parts); BoaterHat, BowTie, StrawHat, Apron, KnitHat, FlatCap, Beret, Scarf -> the 8 accessories on Hub.People; Pumpkin (existing model, three palettes) -> FreeDecor ShowPumpkin1-3; Scarecrow and HayBale in FreeDecor are clones of the hub prototypes.

VERIFICATION:
- Unanchored parts: 0 outside the six NPC rigs (98 rig limb and accessory-handle parts report Anchored=false by design: the 6 HumanoidRootParts are anchored as C3 asks and the limbs hang from them on Motor6D so the local Animator can move them; every NPC part is CanCollide=false); default-named instances: 1 outside the rigs (Hub.SpawnLocation, the v1 spawn that C4 keeps unchanged, see #10) and 66 engine-created inside the rigs (Humanoid, Animator, HumanoidDescription, BodyPartDescription x6, FaceControls and Status per rig)
- Decorative or thin parts with CanCollide=true: 0 (60 CanCollide parts under Map, all v1; nothing built this cycle collides; no solid is thinner than 1 stud)
- Untagged slabs with CanCollide=false: 5, all decoration by design: Hub.PlazaBorder (v1 trim); FairPaths.SeedCart.Canopy (inert cart roof); Hub.WeighStage.ScaleDisplay (14 x 6 x 1 at y 17..23, out of reach, so it does not need to collide; v1 had it solid at y 7..12); Hub.WeighStage.ScaleTower.TowerLegs and .TowerFrame (posts and frame at y 7..24 above the scale house roof, out of reach)
- Interactive objects inside solid geometry: 0 (character volume at each of the six ArrivalPoints, the six HostMarks, CustomerMark, WeighCameraMark and Crate2/Crate3 overlap no collidable part; Crate1 and Crate4 sit flush against the v1 StallBody's counter-end crates, whose inner faces are at x = -3.000 and +3.000 exactly, no volume overlap, see #7)
- Sealed openings: 0 (no walls or passages were built or changed; PathfindingService from the spawn succeeds to CustomerMark, the stage steps, the Records Board front and all six ArrivalPoints, run earlier in this run)
- Tag counts match the tags table: yes (Patch 6, PatchSlot 30, SeasonalDecor 75, CameraPoint 5, FairNpc 6, FreePatchDecor 6; Role / Home / PatchIndex present on every one)
- Console errors or warnings after build: 4 distinct lines, none caused by a world chunk: (1) "AssistantCommand:109: invalid argument #2 to 'insert' (number expected, got string)" is my own earlier read-only verify chunk (gsub returns two values), fixed and re-run clean, it wrote nothing; (2) "ServerScriptService.ScripterLoadTest.Services.GardenService:1636: Out of local registers when trying to allocate setDecorShown: exceeded limit 200" belongs to the scripter (#3); (3) "Font family rbxasset://fonts/families/NoSuchFamily.json failed to load: Temp read failed." and (4) "VirtualInput::SendMousePosition: position (321.3, 194.1) hits CoreGUI" come from Studio and its Assistant test layer (this run sent no mouse or keyboard input)
- Screenshot: Studio's screen_capture returned a blank white 3D viewport on every attempt (the UI overlay drew, the world did not; not a timeout), so no human-readable picture of the world exists from this run. Replaced by one-ray-per-pixel renders (v2-97, 120 x 56, FOV 70, 844 x 390 proportions, one letter per class of thing hit) and projection maths (v2-98, v2-99d): the Patch1 spawn view (lower left clean, Slot1's soil right of the avatar, gate arch large at the right edge, lantern band right of centre, north-row signs upper centre); the Patch4 mirror (arch at the left, Slot1's soil centre-left, one lantern post lower left); the weigh-in frame with a temporary 12-stud showcase pumpkin (display above the pumpkin with the pin on its face, stage and Host at the deck corner, bunting both sides); the stall front (keeper and hat behind the four crates, v1 goods at both ends)
- Scripts under Map: 0. Lighting untouched. No play session started (start_stop_play never called). Nothing saved, published or sent to Game Settings.
- Reach and fit (earlier in this run, chunks v2-99 and v2-99b): the SeedCart swept along CartRoute in 88 poses overlaps no solid and no decor (precise GetPartsInPart); NPC clearance from the spawn-to-gate, stall and steps routes: Fairgoer1 5.2, Fairgoer2 4.5, Fairgoer3 5.0, Fairgoer4 5.5, Keeper 6.5, Host 3.1 (see #8); marks, crates and the tower overlap no collidable part
- Scratch objects: V2Build_Temp, V2Probe_Temp, AvatarStandIn_Temp, ShowcaseTemp, V2FinalProbe_Temp, V2CrateProbe_Temp and V2VerifyProbe_Temp were created and destroyed inside the run; Workspace holds Map, Terrain, Camera only; ServerStorage holds Templates only; ReplicatedStorage.Assets holds PumpkinPreview, Fx, Ui, Props

TOTAL PART COUNT: 450 / 520
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0) (v1, unchanged; the only SpawnLocation in the place, enabled, Neutral, anchored, walkable)

REMOVED: ServerStorage.Templates.Pumpkin.Rosette (the v1 bow: a two-bar union 2.5 x 2.5 x 0.5 at (0, 6.75, -0.75), top y 8.0) was destroyed and rebuilt as the flat pin, as C3 orders. No other pre-existing instance was removed or renamed.

ROLLBACK:
- Nothing here is saved or published: the changes live in the open Studio session and published v39 still holds the v1 values, so closing Studio without saving, or restoring v39 from Version History, undoes everything. Instance by instance:
- Destroy: Workspace.Map.Hub.People; Workspace.Map.Hub.LeafSource; Workspace.Map.Hub.SeedStall.CustomerMark and .Crates; Workspace.Map.Hub.WeighStage.ScaleTower and .WeighCameraMark; Workspace.Map.FairPaths.SeedCart, .CartRoute, .LeafSourceWest, .LeafSourceEast; per patch Gate.SpawnCameraMark, Gate.HostMark and PatchN.FreeDecor (6 patches); ReplicatedStorage.Assets.Props; ReplicatedStorage.Assets.PumpkinPreview.Rosette
- Restore v1 values: ScaleDisplay 10 x 5 x 1 at (0, 9.5, 25.5) with CanCollide true (world/03a-hub-core.luau line 138); Gate.ArrivalPoint at (+-40, 4, cz) looking at Slot1's soil centre (+-44, 4, cz - 11) (world/04-patches.luau lines 266-268); PriceSign and PriceSignStakes of slots 2-5 back to the slot's soil x with z = cz - 7 for slots 3 and 5 (SignGui.Face Back) and z = cz + 7 for slots 2 and 4 (Face Front), unrotated, sign y 3.5, stakes y 1.5 (world/04-patches.luau lines 298-323); ProximityPrompt Style = Default on the 91 prompts; Templates.Pumpkin.Rosette recreated from the Rosette block of world/01b-template-extras.luau (lines 23-62) only
- Lighting before this cycle (unchanged): ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128

ISSUES:
#1 [MEDIUM]: Weigh-in camera pull-back (B4) puts the camera behind the stall
Location: Workspace.Map.Hub.WeighStage.WeighCameraMark; Balance rows WeighIn.CameraBaseStuds (16) and WeighIn.CameraPerDiameterStuds (1.5); architecture-v2.md B4 against C3
Expected: a Scriptable weigh camera that frames a pumpkin of diameter D and the raised display with a clear line of sight (C3: a capture must show a 12-stud showcase pumpkin and the display both in frame)
Actual: the mark is already a framing pose (27 studs from the platform centre): from it D 4 and D 12 both fit in both orientations (worst NDC 0.62 / 0.87 at D 4, 0.74 / 0.90 at D 12). B4 then pulls it back a further 16 + 1.5 D along its look: the camera lands at z -30 for D 4 (everything inside 0.31 / 0.43 of the frame, small) and z -42 for D 12, where the line to the pumpkin is blocked by Hub.SeedStall.StallBody (v2-98)
Impact: at the default Balance values the weigh-in, the title moment, shows a small pumpkin and, for the biggest ones, the stall roof across the bottom of the frame
Fix: architect / luau-scripter - set WeighIn.CameraBaseStuds = 0 and WeighIn.CameraPerDiameterStuds <= 0.5 (clear and in frame in both orientations for pulls up to 1.0 x D, table in world/v2-99d-crate-contact-and-pullback.luau), or give me the intended camera distance and I will move the mark

#2 [MEDIUM]: ProximityPrompt Style = Custom needs the client prompt renderer before any build ships
Location: Workspace.Map.Patches.Patch1-6.Slot1-5.PromptAnchor.{ActionPrompt, WaterPrompt, BoostPrompt} (90) and Workspace.Map.Hub.SeedStall.Counter.ShopPrompt (1)
Expected: a custom prompt UI drawn from ProximityPromptService.PromptShown / PromptHidden by the client half
Actual: all 91 prompts are Style Custom (keys E, R, F, E unchanged), so the default billboard no longer draws for them; no script in the place draws a replacement yet
Impact: if this Map is staged or published before the client half ships, planting, watering, boosting and buying show no prompt (the keys still trigger, nothing tells the player)
Fix: luau-scripter - ship the prompt renderer in the client half; Game Master - do not stage this Map without it (revert: Style = Default on the 91 prompts)

#3 [MEDIUM]: Compile error in the scripter's GardenService copy, seen in the console
Location: ServerScriptService.ScripterLoadTest.Services.GardenService, line 1636
Expected: the module compiles
Actual: "Out of local registers when trying to allocate setDecorShown: exceeded limit 200" (setDecorShown is the function that shows and hides the FreePatchDecor models this run built and tagged)
Impact: if it is the shipped GardenService the module never loads and the services that need it never start; it may be work in progress from the scripter that is still running. I did not touch any script
Fix: luau-scripter - cut the number of locals in that scope (move them into tables or sub-functions), then re-check the console

#4 [LOW]: The flat Rosette pin covers most of the Jack-o'-Lantern face
Location: ServerStorage.Templates.Pumpkin.Rosette and ReplicatedStorage.Assets.PumpkinPreview.Rosette
Expected: C3: a pin about 3 x 3.5 x 0.5 pinned flat on the front (-Z) face just below the stem
Actual: built as specified (x -1.5..1.5, y 1.0..4.5, z -4.0..-3.5; its top meets the stem's base at 4.5). The template's Face union (the carved front boss, 4 x 2.5 at y 1.5..4.0) lies directly behind it, so from 2,000 lbs the pin hides the middle 3 of the face's 4 studs and all of its height
Impact: a heavy jack-o'-lantern's glowing face is mostly covered by its ribbon; other mutations are unaffected (their Face is body-coloured)
Fix: architect - accept, or move the pin below or beside the carving, or shrink it (I will rebuild from RosettePin.mjs and report the new top)

#5 [LOW]: Slot1 reads middle-left, not middle-right, on the three east patches
Location: Workspace.Map.Patches.Patch4-6.Gate.SpawnCameraMark
Expected: C3: Slot1 middle-right in an 844 x 390 capture on every patch
Actual: the east patches mirror the west ones, so the same pose puts Slot1's pumpkin at (0.42, 0.48) on patches 4-6 and (0.58, 0.48) on patches 1-3; the sightlines to Slot1's centre, pumpkin height and prompt anchor are clear on all six
Impact: cosmetic: the first view on the east side is the mirror image
Fix: architect - accept the mirror, or say which composition the east patches should show

#6 [LOW]: v1 LanternPost_02 brushes one near sightline to Slot1's soil on every patch
Location: Workspace.Map.Patches.Patch1-6.Decor.LanternPost_02.Post
Expected: C3: no post or sign blocking Slot1 in the spawn capture
Actual: of 7 sightlines from the SpawnCameraMark (soil centre, pumpkin height, prompt anchor, four soil corners) the post blocks 1 (a near soil corner); centre, pumpkin height and prompt anchor are clear, and no sign is in view in the lower half
Impact: a lantern post stands in front of a corner of Slot1's soil in the first view; the pumpkin itself is clear
Fix: architect - accept, or allow moving the v1 post (decor I did not touch)

#7 [LOW]: Counter crates are 1.5 wide, not 2, and the outer two touch the v1 stall goods
Location: Workspace.Map.Hub.SeedStall.Crates.Crate1-4
Expected: C3: 2 x 1.5 x 2 studs along the counter top
Actual: 1.5 x 1.5 x 2 at x -2.25, -0.75, 0.75, 2.25 (y 4.0..5.5, z -16..-14). Four 2-wide crates need 8 studs but the free counter between the v1 StallBody's counter-end crates (x -6..-3 and 3..6, world/03b-hub-unions.luau lines 131-139) is 6. Rays put those goods' inner faces at x = -3.000 and +3.000 exactly, equal to Crate1's and Crate4's outer faces: they touch, they do not intersect (a GetPartsInPart probe still reports the contact until it is inset by 0.1)
Impact: none in play (non-colliding decor, CanQuery true so taps reach them); the CrateGui faces are 1.5 wide
Fix: architect - accept, or approve rebuilding StallBody without those v1 end crates so the four can be 2 wide

#8 [LOW]: Two NPC homes bend the "4 studs from every walk line" rule
Location: Workspace.Map.Hub.People.Host and .Fairgoer2
Expected: A7: Fairgoers at least 4 studs from every walk line; Host at the deck corner beside the platform; two fairgoers in front of the stage on either side of the steps
Actual: PathfindingService ignores NPCs, so its routes are the real walk lines. Clearances: Fairgoer1 5.2 (west of the steps), Fairgoer2 4.5 at (12.5, -4.5), Fairgoer3 5.0, Fairgoer4 5.5, Keeper 6.5; the Host is 3.1 from the diagonal route to Patch3 over the deck's south-west corner (4.7 from every straight line). No spot east of the steps in front of the stage is further than 3.2 from the east lane, so Fairgoer2 stands south-east of the spawn (Home stays "StageFront" for the FairLife script)
Impact: none physical: every NPC part is CanCollide=false, so nobody is body-blocked
Fix: architect - accept, or relax the 4-stud rule for the Host

#9 [LOW]: CartStop is 14 studs west of the stall, not beside it
Location: Workspace.Map.FairPaths.CartRoute.CartStop at (-22, 1, -12)
Expected: C3: the last waypoint beside the stall's west side, clear of the counter front, the CustomerMark and the path mouth
Actual: the strip nearest the stall's west wall holds v1 decor (HayBaleStack_04 and CornStalks_01 stopped the first, closer route in the sweep); the nearest stop where cart and pony (5 x 15) clear every solid and decor over 88 swept poses is the plaza's west edge, 14 studs from the wall and 22 from the CustomerMark
Impact: the unloading cart is visible from the counter, but not at it
Fix: architect - accept, or approve moving those two v1 pieces so the stop can come closer

#10 [LOW]: The v1 spawn keeps the engine default name
Location: Workspace.Map.Hub.SpawnLocation
Expected: descriptive names for every instance
Actual: named SpawnLocation (class SpawnLocation); C4 says it stays unchanged and the place is live; script_grep finds no script that names it
Impact: none
Fix: architect - decide whether to rename it MainSpawn (one property; no script change needed)

#11 [LOW]: No human-readable capture of the world exists from this run
Location: Studio viewport (screen_capture)
Expected: a visual check of the spawn zone
Actual: every capture showed a blank white 3D viewport (UI drew, world did not); raycast renders and projection maths stand in for it (see VERIFICATION)
Impact: nobody has looked at the built map with eyes yet
Fix: Game Master - retake captures at the release review once the viewport draws, or have a human glance at the spawn views

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Parts A and B exist only in the open Studio session of place 94361761899405 (not saved, not published; the MCP cannot save). Saving and Alt+P belong to the drop-1 release review, after the scripter's client half, review and playtest have passed.", "since": "2026-10-11" }

FILES (absolute; nothing committed, left for the Game Master's step 7):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\07-world-builder.md (this report)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\world\ v2-01-rosette-pin, v2-02-stage, v2-03-patch-marks, v2-04-prompts-custom, v2-05-props, v2-06-people, v2-06b-people-nudge, v2-07-stall, v2-08-cart, v2-08c-route, v2-09-leaf-sources, v2-10-freedecor (.luau, the build chunks) and v2-97-raycast-render, v2-98-verify-part-a, v2-99-verify, v2-99b-verify-precise, v2-99c-final-snapshot, v2-99d-crate-contact-and-pullback (.luau, read-only checks)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\src\giant-pumpkin\ (worldKit.mjs and 16 generators), ...\voxel\models\giant-pumpkin\ (16 new model JSON), ...\voxel\renders\giant-pumpkin\ (previews)

READY FOR REVIEW
