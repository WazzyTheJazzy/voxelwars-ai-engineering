# Hold Fast — Architecture Document
Cycle: 3 | Studio: 82314721-60c8-4931-bbb0-8aab7da281e5 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-003/roblox-architect.md
Architecture: inline below | Task: Continue the cycle-3 voxel re-spec of Hold Fast (TYPE B, full updated document). The architecture named above is your own round-3 draft from this cycle. Fix every finding in C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/a21bee03-065d-4500-af83-4e4174e5be54/scratchpad/respec_findings_r3.json with severity high or medium, and the low ones where cheap, applying the Game Master decisions below. Keep everything else as it is. Return the complete corrected document; it is filed verbatim over gamemaster/architecture.md.
Task type: B | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
HOOK: Your ship is your base and nobody can ever take it, but the treasure in your hold is fair game until you sail it home and bank it.
ORIGINALITY CHECK: PASS
Originality source: online (roblox.com games API, 2026-09-24) plus rows carried from cycle 2 (rblxdb.com, roblox.com)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 0 Hold Fast parts, plus 665 temporary parts that Build Order step 0 removes)

## Core Concept
You build up one ship like a tycoon base in a safe harbor, sail it yourself, and fill its open cargo racks with treasure. Anything built onto the ship is permanent. Cargo is safe only once you bank it at an outpost. The genre gives us a steerable ship, crews and ship-vs-ship fights. The hook adds a steal layer that can take only what is in your hold. A player can always lower the risk by banking early, and the ship itself (the base) can never be stolen. The world is a chunky voxel toy harbor where every visible object is built from grid-aligned cubes.

Notes for the Game Master:
- **Place state.** The HOLD FAST place (placeId 111785691949117) holds only `Workspace.Baseplate`, the stock `Workspace.SpawnLocation` and `Workspace.VoxelShowcase` (13 models, 663 parts, attribute `Temporary`). It has no scripts, so nothing collides with this design's paths. Build Order step 0 clears it.
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout, and the changelog lists them under "Departures" (your round-6 decisions D5-D9 are under "Round 6"):
  - floor unions;
  - script-facing unions;
  - the queued voxel-kit task;
  - this document wins over stale model notes.
  
  Nothing is left to decide before Build Order step 2. Step 2 waits only for the step-0a assets.

## Voxel re-spec (cycle 3)
This section lists what changed from the cycle-2 document, and why; the last bullet lists round 6. Gameplay rules, remotes and their validation, the data schema and the walkthrough goal are unchanged unless a bullet here lists the change. The walkthrough steps changed as listed under "Walkthrough" and "Round 6".

- **Art path.** Every visible object is either a voxel model from `T-Interactive/shared-assets/voxel/models/hold-fast/` or a grid-aligned box Part.
  - Generated meshes drop from 10 planned to 0. The wheel, anchor, gull, barrel, crate, cannon, dolphin, turtle, palm and chest are all voxel models now. Aiden decided this on 2026-09-24 (decisions.md).
  - "LOW: art path" leaves the Risk list, because nothing is imported and no upload key is needed.
- **Terrain policy.** Terrain is Water only, because swimming, buoyancy and the water surface need it.
  - The seabed, beach, shore steps and cove arms are Parts on the 1-stud grid, in the new zone `Workspace.Map.Shore`.
  - Four invisible edge walls keep swimmers inside the water fill. In cycle 2 a player could walk off the beach at z 400 and fall.
  - The water fill grows to x -800..800, z -1100..400. `World.HarborBounds` keeps x ±560 and z -860..360 and gains a south cap: beyond the cove arms (|x| > 260) the bound is z 160. This is a round-6 change: open water there runs to the wall at z 400, only 40 studs past z 360. Every bound with open water behind it now sits 240 studs inside the walls, so a ship that crosses it turns back before it meets an invisible wall. Inside |x| 260 the beach closes the south.
  - M5 `World.OpenSeaBounds` moves to 200 studs inside the M5 walls on the west, east and north ({±1800, -2800}) and uses the same south cap.
- **Pier.** The pier is now 12 `PierSection` tiles covering z 100..244. Cycle 2 had one 24x1x123 `PierDeck` at z 120..243 plus 8 cylinder pilings.
  - The tiles are 12 studs long.
  - `PierSection.mjs` is re-authored so `Pilings` splits into `PilingPort` and `PilingStarboard`. A single Box union of both would be a wall 24 studs wide.
- **Berths.** Berth1/2 move from z 205 to 200, and Berth3/4 from z 135 to 110.
  - The voxel Sloop is 79 studs long (bowsprit tip at z -43, rudder at z +36). At the cycle-2 spacing, the Berth1 bowsprit ran through Berth3's stern rail.
  - Rudders now sit 8 studs off the beach front.
  - New `World.BerthOrder` fills 1, 2, 3, 4 in M1 and 1, 2, 5, 6, 7, 8, 3, 4 from M5. Berth3/4 sit in Berth1/2's lanes, so they fill last (cycle 2 filled the lowest free berth first).
  - Main makes `Ships` non-colliding with `Ships`, so a moored ship can never box in the ship behind it (see Risk: harbor lanes).
- **Bollard.** Now 3x3x3 (cycle 2 used a 2x2x2 cylinder). It is built in union mode and then flattened, so `Berth<N>.Bollard` is always the one-box core Part.
  - The core carries the tags `Berth` + `Interactable` and the `BoardPrompt`.
  - It is CanCollide false and CanQuery true. `BollardTrim` is the collider. The core sits inside the trim, so it follows the two-class rule for tagged prompt holders and the trim does the blocking.
- **Gangplank.** New model, `Gangplank.json`. Cycle 2 had a 7x0.6x8 Part at x ±(10..17).
  - The walk surface is one 6x1x8 box at x ±(8.5..14.5), top Y 5.0.
  - It overlaps the pier by 3.5 studs and stops 0.5 stud short of the hull line. That leaves a 0.5-stud step-over at the same Y 5, and a ship leaving Berth1/2 clears Berth3/4's plank by 0.5 stud.
  - `GangplankTrim` does not collide, because a Box union of both rails would cover the walk.
- **Ladders.** TrussPart (2,10,2) at local (±11,-1,0), spanning y -6..4, so they sit under the gangplank and the deck top. Cycle 2 had (2,12,2) at (±11,0,0), which poked through the gangplank.
  - They are explicitly CanCollide true, because a truss must collide to be climbed.
- **BerthSign.** Now a Model: `Board` (holds the SurfaceGui `BerthGui`) and `Post`.
- **LampPost.** The light sits at Y 10.0, 6.0 above the pier (it was 10.6). Posts stand at z 238 and z 124.
- **Harbormaster hut.**
  - Its `Counter` is the shipwright counter; the name `ShipwrightCounter` is retired.
  - `Walls` and `Roof` are non-colliding unions. Three invisible colliders carry the collision. They are widened to cover the sills and shutters that stand 1 stud outside the wall line.
  - `Floor` is a union.
- **Lighthouse.** Built in union mode, with no access.
  - The gallery is only 1 stud wide at the corners, so it is not walkable. The door is painted on.
  - The SpotLight `BeamLight` sits on `LighthouseLamp.BeamAttachment`, and ShipVisuals spins that attachment. Spinning the 4x4 lamp cube itself would clip its frame posts.
  - The lamp is now 4x3x4 (it was 3x3x3).
- **Buoys.** Each buoy is a Model: a `Float` union plus a `Lamp` Part, which is a 2-stud Neon cube (it was a ball). Buoys stream as `Atomic`.
- **Finish flags.** New model, `FinishFlag.json`. The burst plays at `FlagLeft|FlagRight.Flag.BurstAttachment.Burst`.
- **BuoyCourse.**
  - Its width grows from 200 to 240 (x -120..120). This is a correction: Gate2's left buoy sits at x -110.
  - The turn text is corrected. Each leg is within 27° of north, and the heading changes by 43° at Gate2 and 38° at Gate3.
- **Names.** The world-builder's zone audit flags any instance named after its ClassName, with no exemptions, so:
  - SpawnLocation becomes `HarborSpawn`;
  - the NamePlate SurfaceGui becomes `NameGui`;
  - lights and guis get descriptive names (`LampLight`, `BeamLight`, `LanternLight`, `BerthGui`, `SignGui`).
- **CameraPoints.** One per zone, per world-builder step 6. Each is a Part tagged `CameraPoint` with ZoneName, FieldOfView and LookAt, because the world-builder's visual check and screen captures frame each zone from it: ShoreCamera, HarborCamera, CourseCamera [M1], IsleCamera [M4], OpenSeaCamera [M5]. They add 5 parts, taken from the reserve.
- **Sloop.** 42 parts become 158 BaseParts: 153 voxel plus 5 functional.
  - `HullBody` is a Model of 78 Parts.
  - Seven named parts are Box unions: Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped.
  - Every named-part Model gets a `PrimaryPart`, so `GetPivot()` follows the ship while it sails.
  - `BoardPoint` moves to (0,8.5,5), clear of the mast.
  - `Wake` moves to `HullRoot.WakeAttachment` at (0,0,37), aft of the rudder, so new particles are not hidden inside it.
  - The template stores the spawn state: SailFurled, AnchorDropped and AnchorRope visible.
  - MastFlag is (2,3,5) and flies aft. The Keel is 2 studs wide. BowLantern is Neon with no light.
  - Every RootWeld is parented to its Part1, so a destroyed part takes its weld with it.
  - HelmPedestal and the ladders are explicitly CanCollide true. This overrides the world-builder's two-class rule, which makes tagged Interactables non-colliding: the pedestal is a solid you walk around, and a truss must collide to be climbed.
- **Departures (Game Master decisions, cycle 3):**
  1. **Walkable floors as unions: accepted.**
     - PierSection `Deck` (24x1x12), hut `Floor` (16x1x12) and Sloop `Quarterdeck` (20x3x14) are solid rectangles. A union with CollisionFidelity Box collides exactly like the floor.
     - Condition: Build Order checks that each union's bounding box equals the floor's box to 0.01 stud (steps 3 and 4.7).
     - D8 (round 6) applies this by class: every walkable solid-rectangle floor is a box-checked union under the same bbox rule. Later that means the JettySection Deck [M4] (8x1x10), HatchCoaming with HoldHatch [M4] (the coaming's box is exactly 6x1x6, flush over the hatch) and StallFloor [M6].
     - Every other walkable floor stays Parts: HullBody, QuarterdeckRamp, and Rails (whose union box would cover the deck).
     - The task's "210 per ship" assumed parts mode. `Server.OpenSeaMaxShips = 8` and the 2800 budget follow from accepting.
  2. **Script-facing unions: accepted** where scripts only hide, weld, motor or attach to the piece:
     - `AnchorRaised`/`AnchorDropped` (hidden and shown);
     - `Figurehead` (swapped);
     - chest `Base` and `Lid` [M4];
     - cannon `Barrel` and `Carriage` [M2];
     - flag `Emblem` [M3].
     
     A UnionOperation is one BasePart carrying the part's name, so the rule "parts scripts touch stay whole" holds. Anything a script **recolours** stays a single-key Part: HullStripePort/Starboard, MastFlag, SailFull/SailHalf/SailFurled and the buoy `Lamp`. `VoxelParts.setColor` refuses a union, because recolouring a multi-colour union would flatten it. This decision saves 22 parts per ship.
  3. **Model re-authoring is a separate voxel-kit task**, queued by the Game Master for the next cycle. It covers the PierSection PilingPort/PilingStarboard split, Gangplank, BerthSign, Boulder and FinishFlag (M1), the Sloop gun ports and BailHatch (M2), and the rest of the to-author list. The entries keep exact size, grid and part names. World-builder step 2 waits for the M1 entries.
  4. **This document wins over stale model notes** (Sloop.json, Bollard.json, Lighthouse.json, PierSection.json, HarbormasterHut.json). Build Order step 0a says so once, and the Game Master refreshes the notes.
- **Leaving the berth.** Before Gate1, while HullRoot z > `Course.LaneExitZ` (60, the cove mouth), CourseService aims `NextGate*` at a lane-exit point on the berth's x at z `Course.LaneExitZ - Course.LaneExitLeadStuds` (0). At z ≤ 60 it aims at Gate1. The rule is stateless. Round 6 moved the aim point from z 60 to z 0. At z 60 it sat almost under the bow near the switch, and a stud of drift swung `NextGateRelDeg` by tens of degrees.
  - Cycle 2 aimed at Gate1 from the start. From Berth1 that bearing is +7° and grows, which steers a ship that is 1 stud off the pier into the pier for about 130 studs.
  - The walkthrough holds the rudder at centre until z 60.
- **Scripts.**
  - New module `ReplicatedStorage.Shared.VoxelParts`:
    - `pivotOf` uses `GetPivot` only on a Model that has a PrimaryPart;
    - `shipOf(nil)` returns nil;
    - `setColor` refuses unions.
  - `ShipRegistry.spawnFor` is rewritten:
    - density on HullBody's BaseParts, Massless on every other BasePart, CanTouch false;
    - streaming mode set before parenting;
    - unanchor all, assert, then `SetNetworkOwner`;
    - berths taken in `World.BerthOrder`;
    - the OpenSea cap counts player ships only;
    - `OwnerOnly` is set on the ClimbPrompts.
  - `spawnAi` never claims a berth (`BerthIndex = 0`) and names its clone `Ai_<n>` (ShipId `Ai_<n>`, `OwnerUserId = 0`; round 6). It starts at its route's first waypoint and is capped by the new `Ai.MaxShips`. Reason: an AI ship must never take a player's berth or count toward `Server.OpenSeaMaxShips`, and it has no UserId to be named by.
  - `adoptPart` never RootWelds a Motor6D `Part1` (the chest Lid, the cannon Barrel). The new `releasePart` undoes an adopt before any drop, sink, grab or owner-leave.
  - Server loops guard a missing character and a nil SeatPart, and run each player's or ship's body inside `pcall`. Helm_Command and Cannon_Command [M2] reject a nil SeatPart before any lookup. Reason: most players are standing (SeatPart nil), a joining player has no character yet, and one thrown error kills a loop thread for good (Risk: nil SeatPart).
  - CourseService reads `CourseGate` and `BerthIndex` as attributes and skips AI ships.
  - ShipController applies StopWhenEmpty to player ships only. Nobody boards an AI ship, so the rule would freeze it; AiShipService stops its own ships.
  - HelmService hands the character's root back to its player (`SetNetworkOwner(player)`) when the player leaves the helm. The same applies to the M2 CannonSeat and the M2 sinking unseat. Reason: the SeatWeld made the character server-owned, so without the hand-back the player's input stops moving it. Round 6 guards the deferred call and wraps it in `pcall`.
  - HudController's owned-prompt filter now uses an explicit, new `OwnerOnly` prompt attribute, so the M5 StealPrompt, the M5 open ClimbPrompt and crew prompts keep working. Crew membership uses the new player attribute `CrewShipId` [M5].
  - DeckFollow and HudController resolve ships with `VoxelParts.shipOf`, and DeckFollow clears its lock when the ray misses.
  - ShipVisuals uses the new paths and looks up the finish burst at the moment it fires.
  - `LoadoutService.apply` runs at spawn and also on the live ship, so Shipwright_Equip applies at once, as in cycle 2.
  - CourseService restores `CourseTimeSeconds = now - courseStart`, which the first cycle-3 draft dropped.
  - MatchmakingService keeps cycle 2's `ReservedServerAccessCode` teleport.
- **Walkthrough.**
  - Step 1 spawns at `HarborSpawn` and adds an AssemblyMass check (4,900..5,500). A new abort fires above 6,500. Both catch a density or Massless loop that missed parts.
  - Step 2 targets the gangplank world point, then a ship-relative deck point, with the Berth1 BoardPrompt as a designed fallback. Cycle 2 targeted MainMast, whose centre is 15 studs above the root, so arrival never registered.
  - Step 5 holds the rudder at centre until z 60, and the steering rule gains a second level (rudder ±2 above 20°).
  - Steps 6 and 7 walk the moving deck with a Server-side `Humanoid:MoveTo(point, HullRoot)` chunk that keeps the goal fixed in ship space. With stale world points, the character walked toward the stern.
  - Every quarterdeck-to-main-deck leg sidesteps the colliding HelmPedestal and passes (0, 8, 14).
  - Step 3 navigates to HelmPedestal on the moored ship (arriving through the ramp opening) and checks that HullRoot stays server-owned after the Sit.
  - Step 6 checks that the player owns the character's root after LeaveHelm.
  - Step 8 leaves the deck by a ship-relative point instead of "hold W".
  - Step 10 walks to the HelmPedestal before pressing E.
  - A "Navigation targets" rule is added: Models are never targets.
  - The hazards list gains the pier scrape and the edge walls.
- **M2.**
  - Cannons sit at (∓8,5,±9) on the deck top, in new Rails gun ports. Cycle 2 had them at (∓9,6.5,±6).
  - `HoleSlot`s sit at x ±10.25, y 1, just outside the voxel hull face. Cycle 2 had x ±10, y 1..3.
  - `CannonPrompt` ("Man cannon") moves to `CannonSeat`, which is a Part in every build. Balls leave from a `Barrel.Muzzle` Attachment, and `AimMotor` gets a trunnion recipe.
  - Template additions change from +16 to +17: 13 new parts (there is no cannon mesh) plus 4 Rails boxes that the gun ports split.
  - **Protected shooters.** Cycle 2's "not a Protected shooter against players" is clarified. The server cannot know the target at Fire time, so protection is resolved when the ball hits: no damage to a player ship, and the shooter's protection ends.
- **M3.**
  - Figurehead swaps are voxel unions attached through `adoptPart`. The copies in `ShipParts` have their welds stripped and pivot through a Model.
  - **Flag emblems are new content in cycle 3** (+1 part per ship). With decals excluded, Star and Wave would otherwise differ from Crew only by colour.
  - **Hull paint becomes Hull stripe** (Content `HullStripes`, slot `HullStripe`, M6 product "Hull stripe"). LoadoutService recolours only the two 1x2x48 stripe Parts, and a paid item named "Hull paint" would promise more than it changes. The profile field `hullPaint` keeps its name.
  - `FigureheadDisplay` is a 14x3x6 plinth holding three figurehead copies: +5 parts (about +6 with meshes).
- **M4.**
  - `TreasureIsle` changes from a Terrain FillCylinder to 12 axis-aligned `IsleTier` box Parts, plus `IsleUnderJetty` and `IsleStep`. IsleStep is a 1-stud route from the jetty up to Tier3.
  - `LandingJetty` changes from one (8,1,30) Part to 3 `JettySection`s. The deck spans z -703..-673, flush with IsleTier2.
  - The isle goes from about 40 parts to 48 (including IsleCamera).
  - Chests are voxel unions with a `LidMotor` hinge, and the lid beat plays after the bank write.
    - Pickup runs `releasePart`, unanchors the Base, then creates `CarryWeld` (hand to Base, parented to Base), all in one frame. A stow destroys `CarryWeld` before `adoptPart`. Released chests and floating loot live in the new `Workspace.Loot`, which Main creates. Reason: anchoring a chest that is still RootWelded anchors the ship, and a weld to an anchored Base anchors the carrier.
    - The carry hand is `RightHand` (R15) or `Right Arm` (R6).
    - A spawned chest's base sits on the tier top.
  - The hold is `HoldHatch` + `HatchCoaming` + `RackBase` + `RackFrame`: +4 per ship (was +2), with sizes specified.
  - A `Streak` TreasureTypes row gives the Streak Chest a model (the ChestCaptain visual).
- **M5.**
  - Outposts drop from about 120 parts to 50 each, and isles from about 40 to 27, because voxel pieces union. The OpenSea total drops from 320 to 155 including OpenSeaCamera.
  - IsleNorth and IsleEast use tier tops 1/2/3, so a swimmer walks up 1-stud risers from the water, at 0 extra parts.
  - Ships are 79 studs long, so Pier2 now carries only Berth5-6. A mirrored `Pier3` (Berth7-8) keeps 8 berths for `OpenSeaMaxShips = 8`. Cycle 2 had Berth5-8 on one pier.
  - Their gangplanks shift 0.5 stud toward the pier, like Berth1-4.
  - The shore steps shrink to x ±(118..140), and the BankZone widens to 260.
  - Outpost bollards are decor and carry no `Berth` tag.
- **M6.** The ShopStall drops from about 12 parts to 5.
- **Balance.**
  - Changed rationales: `Ship.HoldForceY` is now about 5x the weight, because only HullBody has mass. `Ship.MaxTurnDegPerSec` now reads about 126 studs of turn radius at half sail and full rudder. `World.HarborBounds` now gives a 240-stud margin wherever open water lies behind it, with the south cap beyond the arms (`ArmSpanX`, `OutsideArmsMaxZ`).
  - New rows:
    - M1: `World.BerthCount`, `World.BerthOrder`, `Course.LaneExitZ`, `Course.LaneExitLeadStuds`, `Ui.BuoyBobPeriodSeconds`, `Ui.LighthouseSpinDegPerSec`, `Ui.FinishBurstCount`, `Ui.WakeLifetimeSeconds`, `Ui.FinishBurstSeconds`, `Ui.FinishBurstSpeed`;
    - M2: `Ai.MaxShips`, `Ui.SinkBubbleRate`;
    - M4: `Bank.LidOpenDeg`/`LidBeatSeconds`.
  - `World.OpenSeaBounds` [M5] changes to {±1800, -2800} with the same south cap.
  - `Server.OpenSeaMaxShips` stays 8.
- **Budget.**
  - Total: 2000 with a 785 reserve becomes 2800 with a 257 reserve.
  - Per ship: 60 becomes 180 at M5.
  - M1 Workspace in Edit: 75 becomes 156.
  - Runtime loose objects: 140 becomes 288. A voxel chest is 2 unions, and carried and isle chests are now counted.
- **Originality.** The rows were re-checked on 2026-09-24.
  - Pirate Mayhem and Ship. [AGE OF STEEL] are added as the closest loop and metadata matches.
  - Pirate Simulator! and Pirate Legends move to "also checked".
  - The verdict is unchanged.
- **Risk list.**
  - Removed: "smoke place collides on paths" (the HOLD FAST place has no scripts) and "art path".
  - Added: nil SeatPart and missing character, voxel part budget, union fallback, Box-collision unions, cargo leaving a ship, pier scrape, harbor lanes, out-of-bounds margin, hut shell, z-fighting, isle tier ledges, exceptions to pure voxel, stale model notes, world-builder audit.
- **Gates.** No new gate. #9 (16 players, 8 ships) still holds: Pier1-3 give 8 berths, and 8 ships fit the budget with the accepted unions.
- **For the Game Master.** `state.json` `next_planned` still says "prefer a fresh Baseplate". Build Order step 0 now clears the HOLD FAST place instead.
- **Round 6 (Game Master decisions D5-D9, verifier fixes):**
  - D5: the world-builder sets only ClockTime, Brightness, Ambient and OutdoorAmbient. The other Lighting properties, the Atmosphere and the Terrain water properties move to a Game Master environment step (Build Order 1b). The values stay in the Lighting block.
  - D6: the world-builder places only Attachments (`WakeAttachment`, `BurstAttachment`, `BubblesAttachment` [M2]). ShipVisuals creates `Wake`, `Burst` and `Bubbles` [M2] in code, using the new rows `Ui.WakeLifetimeSeconds`, `Ui.FinishBurstSeconds`, `Ui.FinishBurstSpeed` and `Ui.SinkBubbleRate` [M2]. HullService publishes the ship attribute `Sinking` [M2] so the client can show the bubbles.
  - D7: the Game Master installs `ServerStorage.VoxelKit` (step 0c), removes it (step 4.9), then checks for stray scripts.
  - D8: decision 1 applies by class (see Departures). D9: VoxelBuilder gives every multi-box named-part Model a PrimaryPart, so step 4.3 now confirms one instead of setting it.
  - Every union under ServerStorage is rebuilt until it is real, with count checks at M2-M4. Step 4.7 now prints `wheel=false qd ok`.
  - Bounds: a south cap beyond the cove arms (see Terrain policy).
  - Lane exit: the aim point moves 60 studs past the cove mouth (see "Leaving the berth").
  - AI ships are named `Ai_<n>`.
  - FinishFlag and BerthSign Parts are non-colliding decor, so an unattended ship cannot pin itself on a flag pole, and `phantomSlab` must be empty in M1. BollardTrim, Barrel and the LampPost unions join the accepted Box-collision list. HelmWheel, Bowsprit and Figurehead join the non-colliding list.
  - The berth and hut SurfaceGui labels are named `BerthLabel` and `SignLabel`.
  - The helm, cannon and sinking hand-backs guard the deferred `SetNetworkOwner` and wrap it in `pcall`. ShipVisuals re-colours a buoy lamp when the buoy streams back in.
  - Walkthrough:
    - Step 6 aims at Gate2's centre before leaving the helm.
    - Step 8 leaves the helm with the walk chunk, because moveTo's 4-stud arrival is too coarse for those legs. It then uses `moveTo` with a 4 s timeout.
    - Step 10 allows 180 s and expects `CourseGate` to reach 4 from either 1 or 2.
    - The walk chunk skips a named leg that is not a BasePart.
    - Step 7 raycasts the Berth2-4 gangplanks instead of walking them.

## Originality Check
The figures come from the Roblox games API, given as playing now / lifetime visits. Each row shows its date.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Steal An Egg (1,844,548 / 5.08B, 2026-09-24) | Steal eggs from guardians and from other players' base plots on foot, hatch them, earn idle income, upgrade the base | Nothing on the base can be stolen. Only cargo in transit can be taken, only at sea, and you control the risk by banking. The base moves and you steer it | No "Steal a", no eggs or pets. The icon is a voxel sloop at sea with glowing chests on open racks. Keywords: ship, sail, harbor, cargo, bank, crew | An ocean map (harbor cove, buoy course, isles, outposts), not a row of static base plots |
| Build A Boat For Treasure (14,773 / 5.20B, cycle 2) | Build a boat freely from blocks, float down a linear river of obstacles, collect gold at the end | One fixed hull template with slot swaps and no free-form building. You steer with sail and rudder notches on open water. There is a bank-or-risk cargo choice and PvP | No "Build a Boat" or "for Treasure". Our voxel look is closest to its blocks, so our icon shows one finished voxel sloop sailing, with no build grid, block palette or river | Cove plus open sea, no linear stages, no team build plots |
| Pirate Mayhem (85 / 25.5M, 2026-09-24) | Team pirate deathmatch: fire cannons, board the enemy ship, sink it | No avatar combat and no deathmatch teams. Ships are permanent bases, the loss surface is unbanked cargo, and you learn in a solo harbor first | No "Pirate", "Mayhem", "battle" or "deathmatch". The icon shows cargo and banking, not a fight | Harbor, course, isles and outposts, not a two-team arena |
| Ship. [AGE OF STEEL] (162 / 2.15M, 2026-09-24) | Steer a ship on an open ocean, upgrade it, fight pirates and sea creatures | No creatures, no age or steel tiers. Progress comes from banked cargo, with a steal layer on unbanked cargo only | Its description opens "Hold on tight to the wheel", close to our title. Our description never says "hold on tight" or "rough sea" and leads with "bank your treasure" | A solo harbor, then outposts with banks, not a boundless ocean |
| [UPD] Steal a Boat (485,188 visits, 0 playing, cycle 2) | Buy boats that earn income at your port, sneak into rival ports to steal their boats, rebirth | Boats can never be stolen. You sail your own boat, and only its voyage cargo is at risk | No "Steal a", no rebirth or income-boat wording | Moving ships at sea, not a lineup of static ports |

Also checked:
- Pirate Simulator! (45.9M), Pirate Legends (9.1M), Tradelands (53.4M) and Arcane Odyssey (155M, 462 playing). None has a self-steered, unstealable base ship with bank-or-risk cargo.
- The title "Hold Fast" collides only with a small devforum melee game, "HOLDFAST".
- "Sea of Thieves" names and art are never used.

Verdict: PASS. No listed game combines a steerable, permanent, unstealable base ship with a bank-or-risk cargo layer. The voxel restyle changes only our icon concept, and that concept still avoids Build A Boat's building look.

## Content Label
Minimal. What we will not put in:
- **No blood and no avatar violence.** The game never changes `Humanoid.Health`. Cannons hit ships only, and cannonball raycasts exclude characters. "Overboard" means swimming, never dying.
- **No fear.** No ghost or skeleton crews, no drowning, no night storms. Sinking is a cartoon settle with bubbles.
- **No gambling look.** No crates, spins or odds displays, and no paid random items. Voxel chests are found free in the world and come in fixed, visible tiers. The Barrel and Crate models are decor only and never open.
- **No romance and no crude humour** (no "booty" jokes).
- **No free-form text or drawing.** Players never name ships: the NamePlate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
- **No media feed.**

PolicyService descriptors Aiden declares: none.
- There are no paid random items and no paid trading.
- Stolen cargo is always earned in play, never bought with Robux.
- Crew melee against avatars stays out unless Aiden opens it (a questionnaire gate).

## Kit Composition
Base: none. Reused: nothing from the petsim kits.

We reuse only the *pattern* of the StealAPet/StealAGolem steal flow, not their code: hold-prompt grab, visible carry, drop on hit, victim alert, a timed shield with cooldown, online victims only.

Rewritten: that whole pattern, in M4/M5, with escrow by construction:
- Cargo items live only in server memory.
- An item has exactly one holder at a time: a ship rack, a carrier or floating loot.
- Banking is the only write to a profile.

This makes the kits' dupe impossible. In the kits, delivery grants the item to the thief but skips removing it from the victim's save. Here the victim's save never contained the item.

The art source is the in-house voxel kit (`T-Interactive/shared-assets/voxel/`: VoxelBuilder plus the model JSONs). It is not a purchased kit.

Hazards to avoid (kit-hazards.md):
- no second `ProcessReceipt` (exactly one, in M6)
- no custom trade or chat channel
- no `Permissions.UsePermissions` or admin flags
- no PROFILE_KEY-style store renames (the store name is versioned once)
- no unauthorized kit audio (M1 ships no audio)
- no laser doors or kill bricks (the kits set `Health = 0`)

## Retention Design
- **First 60 s (bounce).** You spawn on the pier facing north.
  - Your own voxel sloop is about 32 studs ahead, with a bouncing arrow over its mast.
  - A gangplank with rope rails leads aboard, and the wheel has a glowing E prompt.
  - One sail button drops the furled canvas into a full sail, and the ship surges.
  - The tutorial panel uses an icon for each step, so nothing needs reading.
- **Visible progress every 30 s.**
  - M1: the tutorial counter (1/8 to 8/8), buoy lamps turning green, and the speed readout.
  - From M3: a new hull stripe colour, sail colour, figurehead, flag emblem or cannon, applied the moment you equip it.
  - From M4: the cargo rack visibly filling, and doubloons ticking up at the bank as each chest lid pops.
- **D1 return reason.**
  - M4 adds a Daily Chart: a new treasure isle row each UTC day.
  - A login streak (up to 7 days) puts a Streak Chest in your hold on the first voyage. The chest is TreasureTypes row `Streak`, with the ChestCaptain visual. It starts unbanked, so it also teaches the bank decision.
  - Your loadout persists from M3.
- **Weekly live-ops slot.** Each event is a config row that rotates weekly, not code.
  - Saturday: "Golden Tide", a row from `Content.TideEvents` with a chest value multiplier and an earnable flag.
  - Tuesday, from M5: "Convoy Day", with AI merchant sloops (up to `Ai.MaxShips`).

## Core Loop
The full game loop:
1. **Customize in the harbor** (M3). The player feels ownership. The server checks that the option is owned.
2. **Sail out.** The player feels mastery of the notches. The server computes all motion from them.
3. **Find chests** on isles, AI ships and floating loot (M4). The player feels discovery. The server checks prompt distance and that the player carries nothing.
4. **Stow in the hold.** The racks are visible, so greed means exposure. The server checks that it is the player's own ship and that a rack slot is free.
5. **Choose.** Bank now at an outpost (safe), or push on and risk a raid or a sinking.
6. **Bank.** One DataStore update, which is the only persistence write.
7. **Spend** on sidegrades and cosmetics, then repeat.

M5 adds a steal branch: ship-vs-ship fights, a splash that makes carriers drop cargo, and grabs from racks. Every softener applies.

The M1 loop is the tutorial: board, take the helm, raise the anchor and set sail, steer through the buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. TutorialService checks every step on the server.

## Service Architecture
```
ServerScriptService
  Main                      (Script) [M1]         boot, collision groups (Ships-Gangplanks and Ships-Ships off), Workspace.Ships, player lifecycle
  Services                  (Folder) [M1]
    RateLimiter             (ModuleScript) [M1]
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, adoptPart [M2], releasePart [M4]
    ShipController          (ModuleScript) [M1]  motion state, constraints, anchor, bounds
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship
    HelmService             (ModuleScript) [M1]  helm prompt, seat, Helm_Command, ownership hand-back
    CourseService           (ModuleScript) [M1]  buoy gates, lane exit, CourseComplete
    TutorialService         (ModuleScript) [M1]  8-step tutorial state
    ProjectileService       (ModuleScript) [M2]  server-stepped cannonballs
    CannonService           (ModuleScript) [M2]  cannon seats, AimMotor, Cannon_Command
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking
    AiShipService           (ModuleScript) [M2]  AI sloops on config routes (Ai.MaxShips)
    PlayerData              (ModuleScript) [M3]  profile load/save, SCHEMA_VERSION, session lock
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship (at spawn and live)
    ShipwrightService       (ModuleScript) [M3]  Shipwright_Equip, Shipwright_Buy [M4]
    CargoService            (ModuleScript) [M4]  chests, carry, stow, drop, floating loot (memory only)
    TreasureSpawner         (ModuleScript) [M4]  chest spawns from Content.TreasureTypes
    BankService             (ModuleScript) [M4]  the only doubloon writer, lid beat
    MatchmakingService      (ModuleScript) [M5]  server mode, reserved harbor, teleports
    CrewService             (ModuleScript) [M5]  crews, invites, CrewShipId
    StealService            (ModuleScript) [M5]  steal rules, softeners, splash
    ShopService             (ModuleScript) [M6]  doubloon purchases
    ReceiptService          (ModuleScript) [M6]  the ONE ProcessReceipt
ServerStorage
  ShipTemplates             (Folder) [M1]
    Sloop                   (Model, PrimaryPart HullRoot, 158 BaseParts = 153 voxel + 5 functional) [M1]  (+17 M2, +4 M4: 179 stored at M5; the M3 emblem, +1, is adopted at spawn)
  ProjectileParts           (Folder) [M2]  Cannonball (Part), HolePatch (Part)
  ShipParts                 (Folder) [M3]
    Figureheads             (Folder)  Gull, Dolphin, Turtle: Model each holding union "Figurehead" (no welds), WorldPivot = Sloop frame
    FlagEmblems             (Folder)  Star, Wave: Model each holding union "Emblem" (no welds), WorldPivot = Sloop frame
  LootModels                (Folder) [M4]  ChestSmall, ChestCaptain, ChestGilded: Model each (PrimaryPart Base; Base union, Lid union, LidMotor)
  VoxelKit                  (Folder, BUILD TIME ONLY: the Game Master installs it at step 0c and removes it at step 4.9, before the first mirror; D7)
ReplicatedStorage
  Shared                    (Folder) [M1]
    Config                  (Folder) [M1]
      Balance               (ModuleScript) [M1]  every tunable
      Content               (ModuleScript) [M1]  row tables
    ShipMath                (ModuleScript) [M1]  pure helpers shared by server and HUD
    VoxelParts              (ModuleScript) [M1]  named-part access for voxel models (BasePart, union or Model)
  Remotes                   (Folder) [M1]
    Helm_Command            (RemoteEvent) [M1]
    Ship_ReturnRequest      (RemoteEvent) [M1]
    Ui_Notify               (RemoteEvent) [M1]  server -> client only
    Cannon_Command          (RemoteEvent) [M2]
    Shipwright_Equip        (RemoteEvent) [M3]
    Shipwright_Buy          (RemoteEvent) [M4]
    Cargo_Drop              (RemoteEvent) [M4]
    Voyage_Request          (RemoteEvent) [M5]
    Crew_Invite             (RemoteEvent) [M5]
    Crew_Respond            (RemoteEvent) [M5]
    Crew_Splash             (RemoteEvent) [M5]
    Shop_Buy                (RemoteEvent) [M6]
  (attribute ServerMode: string = "Harbor" [M1])
StarterGui
  ShipHud                   (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true) [M1]
    HudController           (LocalScript) [M1]
  ShipwrightGui [M3]   CrewGui [M5]   ShopGui [M6]   (ScreenGuis)
StarterPlayer.StarterPlayerScripts
  DeckFollow                (LocalScript) [M1]
  ShipVisuals               (LocalScript) [M1]
Workspace
  Map                       (Folder) [M1]
    Shore                   (Model, ModelStreamingMode Persistent) [M1]  seabed, beach, shore steps, cove arms, boulders, edge walls, ShoreCamera
    HarborCove              (Folder) [M1]
    BuoyCourse              (Folder) [M1]
    TreasureIsle [M4]   OpenSea [M5]   (Folders)
  Ships                     (Folder, created by Main) [M1]
  Loot                      (Folder, created by Main) [M4]  released chests and floating loot
  Terrain                   Water only [M1]
```

### Scripts Detail
**Balance (ModuleScript) — ReplicatedStorage.Shared.Config.Balance [M1]**
- Purpose: the frozen table of every tunable (see Config). It depends on nothing, and every script reads it.

**Content (ModuleScript) — ReplicatedStorage.Shared.Config.Content [M1]**
- Purpose: frozen row tables. New content is a row.
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`. Later milestones append tables.
- Rows are keyed by a string `Id`. Saved data stores Ids, never indexes.

**ShipMath (ModuleScript) — ReplicatedStorage.Shared.ShipMath [M1]**
- `forward(headingRad): Vector3` returns `(sin h, 0, -cos h)`. Heading 0 is north (-Z) and heading 90 is east (+X).
- `bearingDeg(from: Vector3, to: Vector3)` returns `deg(atan2(dx, -dz)) % 360`.
- `relDeg(a, b)` wraps to -180..180.
- `inBox(part: BasePart, point: Vector3): boolean` checks `part.CFrame:PointToObjectSpace(point)` against the half-size. It is only called on functional box Parts (GateTrigger, AboardVolume, BankZone, SafeZone), which are never voxel.
- `turnRate(rudderNotch, speed)`: see ShipController.

**VoxelParts (ModuleScript) — ReplicatedStorage.Shared.VoxelParts [M1]**
- Purpose: one safe way to touch a named part of a voxel model. A named part is either a BasePart (one box, or a union) or a Model (several boxes, or a union that fell back).
- `baseParts(inst: Instance): {BasePart}` returns `{inst}` for a BasePart, otherwise every BasePart descendant.
- `pivotOf(inst: Instance): CFrame` returns:
  - `inst.CFrame` for a BasePart;
  - for a Model, `m.PrimaryPart and m:GetPivot() or (m:GetBoundingBox())`.
  - A Model without a PrimaryPart has a fixed `WorldPivot` that physics never moves. Every named-part Model gets a PrimaryPart: VoxelBuilder sets its first box (D9), and Build Order step 4.3 confirms it for the Sloop.
- `setTransparency(inst: Instance, value: number)` sets the value on every BasePart from `baseParts`.
- `setColor(inst: BasePart, color: Color3)` first asserts `not inst:IsA("UnionOperation")`, then sets `.Color`. Recolouring a multi-colour union would flatten it (decision 2).
  - Its only callers are the single-key parts: `Buoy.Lamp` (ShipVisuals, M1), and HullStripePort/HullStripeStarboard, SailFull/SailHalf/SailFurled and MastFlag (LoadoutService, M3).
- `shipOf(inst: Instance?): Model?` returns nil for nil input, then walks up the ancestors:
  ```lua
  if inst == nil then return nil end
  local m = inst:FindFirstAncestorWhichIsA("Model")
  while m and not CollectionService:HasTag(m, "Ship") do
  	m = m:FindFirstAncestorWhichIsA("Model")
  end
  return m
  ```
- `anyAnchored(inst: Instance): boolean` returns true if any BasePart descendant is Anchored.
- Depends on: CollectionService.
- Read by: ShipRegistry, BoardingService, HelmService, CourseService, DeckFollow, ShipVisuals, HudController; later ProjectileService, HullService, LoadoutService, CargoService, StealService.
- **Rule for every script:** never read or write `.Position`, `.CFrame`, `.Transparency`, `.Color` or `.Massless` on a voxel named part directly; go through VoxelParts. These parts may be touched directly:
  - The single-box named parts, which are always BaseParts: HullStripePort, HullStripeStarboard, Keel, MainMast, MainYard, SailFull, SailHalf, SailFurled, MastFlag, HelmPedestal, RudderBlade, AnchorRope, SternLantern, BowLantern, NamePlate. Recolours still go through `setColor`.
  - The functional parts: HullRoot, AboardVolume, HelmSeat, LadderPort, LadderStarboard.
  - In the world: `Berth<N>.Bollard`, `Berth<N>.Gangplank`, `BerthSign.Board`, `Buoy.Lamp`, `LampPost.Lamp`, `LighthouseLamp`, `FinishFlag.Flag`, `HarbormasterHut.Counter`, `FigureheadPlinth.Plinth` [M3].

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter [M1]**
- The luau-notes template, keyed by remote name: `allow(player, key): boolean`, `clear(player)`.

**Main (Script) — ServerScriptService.Main [M1]**
- Startup, in order:
  1. Assert that `Balance`, `Content` and `VoxelParts` load.
  2. Register the collision groups `Ships` and `Gangplanks` idempotently (`IsCollisionGroupRegistered`). Then call `CollisionGroupSetCollidable("Ships","Gangplanks",false)` and `CollisionGroupSetCollidable("Ships","Ships",false)`; see Risk: harbor lanes.
  3. Create `Workspace.Ships` if it is missing, and from M4 also `Workspace.Loot`.
  4. Set the `ReplicatedStorage` attribute `ServerMode = Balance.World.DefaultServerMode`.
  5. Assert that the three M1 remotes exist.
  6. Call `init()` in this order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
- `PlayerAdded` calls `ShipRegistry.spawnFor`, `CourseService.reset` and `TutorialService.start`. After connecting, Main iterates `Players:GetPlayers()` for anyone already in. PlayerAdded fires before CharacterAdded, so every service guards a missing character.
- `PlayerRemoving` calls `RateLimiter.clear`, then every service's `clear(player)` (CargoService first from M4, which releases rack cargo), then `ShipRegistry.despawn`.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
- Purpose: one ship per player, at a berth.
- `init()` warns in two cases:
  - `#CollectionService:GetTagged("Berth") ~= Balance.World.BerthCount`. That count is 4 in M1 and 8 from M5, in every ServerMode, because the map is the same place.
  - `#Balance.World.BerthOrder ~= Balance.World.BerthCount`.
- `spawnFor(player)`:
  1. Take the first free berth in `Balance.World.BerthOrder`. Each berth is a `Berth`-tagged Part, `Workspace.Map.HarborCove.Berth<N>.Bollard`, whose `Parent` is the Berth Model.
     - In OpenSea mode [M5], also refuse once the ships in `Workspace.Ships` with `OwnerUserId ~= 0` reach `Server.OpenSeaMaxShips`. AI ships never count.
     - If no berth is free, send `Ui_Notify(HarborFull)` and return.
  2. Clone `ServerStorage.ShipTemplates.Sloop` as `Ship_<UserId>`.
  3. Tag it `Ship` and set the attributes from the Tags table. Set the attribute `OwnerOnly` on both `ClimbPrompt`s to `ServerMode == "Harbor"`. HelmPrompt's `OwnerOnly = true` comes from the template.
  4. `ship.NamePlate.NameGui.NameLabel.Text = player.DisplayName`.
  5. On every BasePart in `ship:GetDescendants()`: `CollisionGroup = "Ships"`, `CanTouch = false`.
  6. Hull density:
     - `local hp = PhysicalProperties.new(Balance.Ship.HullDensity, 0.5, 0, 1, 1)`.
     - For each `p` in `VoxelParts.baseParts(ship.HullBody)`: `p.CustomPhysicalProperties = hp; p.Massless = false`.
     - Every other BasePart descendant except `HullRoot` gets `Massless = true`.
     - Never set `CustomPhysicalProperties` on `HullBody` itself: it is a Model.
  7. [M3] `LoadoutService.apply(ship, profile.loadout)`. Swapped parts go through `adoptPart`.
  8. `ship:PivotTo(berthModel.ShipPivot.CFrame)`.
  9. `ship.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer`. This comes before parenting, so the ship never streams non-atomically.
  10. Parent the ship to `Workspace.Ships`, then call `ship:AddPersistentPlayer(player)`.
  11. Unanchor every BasePart descendant.
      - If `VoxelParts.anyAnchored(ship)`: warn, destroy the ship, free the berth and return. One Anchored part left in a nested Model would anchor the whole welded assembly and make `SetNetworkOwner` throw.
      - Otherwise call `ship.HullRoot:SetNetworkOwner(nil)`.
  12. `ShipController.attach(ship, 0)`, `BoardingService.bindShip(ship)`, `HelmService.bindShip(ship)`.
- `spawnAi(routeId)` [M2] follows spawnFor **except steps 1, 4 and 7**:
  - It never claims a berth. Step 2 clones the template as `Ai_<n>`, where n is the first free index in 1..`Ai.MaxShips` (AI ships have no UserId). Step 3 sets `ShipId = "Ai_<n>"`, `OwnerUserId = 0`, `BerthIndex = 0`, the `AiShip` tag and `Route`.
  - Step 8 pivots to `CFrame.lookAt(Waypoints[1], Waypoints[2])` from `Content.AiRoutes[routeId]`.
  - Step 9 sets `ModelStreamingMode = Atomic` before parenting, and there is no `AddPersistentPlayer`.
  - Step 12 is `ShipController.attach(ship, rad(ShipMath.bearingDeg(Waypoints[1], Waypoints[2])))` only, with no Boarding or Helm binding.
  - AiShipService refuses to spawn beyond `Ai.MaxShips`.
- `adoptPart(ship, inst, opts?)` [M2, used by M3/M4] attaches `inst` (a BasePart or a Model) to a ship:
  1. Collect `motorDriven[m.Part1] = true` for every Motor6D descendant of `inst` (including `inst` itself).
  2. For each BasePart `p` in `VoxelParts.baseParts(inst)`:
     - set `CollisionGroup "Ships"`, `Massless true`, `CanTouch false`;
     - set `CanCollide/CanQuery false`, unless `opts.collide`;
     - then add a WeldConstraint `RootWeld` (Part0 = `ship.HullRoot`, Part1 = `p`), **parented to `p`**, **except when `motorDriven[p]`**. A Motor6D Part1 (the chest `Lid`, the cannon `Barrel`) never gets a RootWeld: it rides its motor, and two rigid joints would fight.
  3. Parent `inst` into the ship.
  4. Set `Anchored` on every BasePart to match `ship.HullRoot.Anchored`.
  5. If the ship is live (HullRoot unanchored), finish with `ShipController.setNetworkOwnerCheck(ship)`.
- `releasePart(ship, inst)` [M4] is the inverse of adoptPart, used before every drop, sink, grab and owner-leave:
  - For each BasePart `p` in `VoxelParts.baseParts(inst)`, destroy the child WeldConstraint named `RootWeld` and set `CollisionGroup = "Default"`. Motor6Ds are untouched.
  - Then parent `inst` to `Workspace.Loot`.
  - The caller anchors or welds it in the same frame.
- Also:
  - `despawn(player)`: destroy the ship and free the berth. It runs after `CargoService.clear`, so rack cargo has already been released as floating loot.
  - `getShip(player)`, `getShipById(id)`, `getOwner(ship)` (nil for AI ships).
  - `getShipFromPart(part)`: `VoxelParts.shipOf(part)`.
  - `berthPivot(index)`: `Berth<index>.ShipPivot.CFrame`.
- Depends on: Balance, Content, ShipMath, VoxelParts, CollectionService.

**ShipController (ModuleScript) — ServerScriptService.Services.ShipController [M1]**
- Purpose: authoritative motion (risks a, b and d).
- Movement model: one unanchored, server-owned assembly. `HullRoot` has `RootPriority = 127`, and every other BasePart is welded to it by a template WeldConstraint `RootWeld`. `attach(ship, headingRad)` creates three constraints on `HullRoot.DriveAttachment`:
  - `Drive` (LinearVelocity), horizontal only: `VelocityConstraintMode = Plane`, `RelativeTo = World`, `PrimaryTangentAxis = (1,0,0)`, `SecondaryTangentAxis = (0,0,1)`, `MaxForce = Ship.DriveMaxForce`.
  - `SeaHold` (AlignPosition), vertical only: `Mode = OneAttachment`, `ForceLimitMode = PerAxis`, `MaxAxesForce = (0, Ship.HoldForceY, 0)`, `Position.Y = World.SeaLevelY + Ship.RideHeight`, `Responsiveness = Ship.HoldResponsiveness`.
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
- Per-ship state: `sailNotch 0..(#SailSpeeds-1)`, `rudderNotch -RudderNotchMax..+RudderNotchMax`, `anchorDown` (true at spawn), `anchorBusyUntil`, `speed`, `heading` (radians), `emptySince`.
- Each `Heartbeat(dt)`, per ship:
  1. `target = anchorDown and 0 or Ship.SailSpeeds[sailNotch+1]`. On player ships only (`ship:GetAttribute("OwnerUserId") ~= 0`), force `target = 0` if `Ship.StopWhenEmpty` is set and `BoardingService.countAboard(ship) == 0` for longer than `Ship.EmptyGraceSeconds`. AiShipService stops its own ships (route end, sinking).
  2. Move `speed` toward `target` at `Ship.Acceleration`. When slowing, use `Ship.Deceleration`, or `Anchor.Deceleration` while anchored.
  3. `turn = rad(Ship.MaxTurnDegPerSec) * rudderNotch/RudderNotchMax * clamp(speed / Ship.SailSpeeds[#SailSpeeds], Ship.MinTurnFactor, 1)`. Set `turn = 0` while anchored. Then `heading += turn*dt`.
  4. Out of bounds means HullRoot x or z is outside `World.HarborBounds` (`World.OpenSeaBounds` in OpenSea [M5]), or `math.abs(x) > ArmSpanX` and `z > OutsideArmsMaxZ`. The second test is the south cap beyond the cove arms, where open water runs to the wall at z 400. Out of bounds, steer toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
  5. `Drive.PlaneVelocity = Vector2.new(sin h * speed, -cos h * speed)`.
  6. `Attitude.CFrame = CFrame.Angles(0, -h, 0) * CFrame.Angles(pitch, 0, roll)`, where:
     - `roll = rad(RollAmplitudeDeg)*sin(2πt/RockPeriodSeconds) - rad(BankPerTurnDeg)*turn/maxTurn`
     - `pitch = rad(PitchAmplitudeDeg)*cos(2πt/RockPeriodSeconds)`
  7. Publish `Speed` and `HeadingDeg` at `Ship.AttributeHz`.
- Buoyancy decision: the ocean is Terrain water (players swim), and the design does not rely on Terrain buoyancy.
  - `SeaHold`'s Y limit (5e6) is about 5x the assembly weight. Only HullBody has mass: about 10,370 stud³ at density 0.5, so about 5,190 mass. Every other part is Massless.
  - The submerged half of HullBody nearly floats the ship on its own.
  - No part of the ship has an interior below the waterline, because Terrain water cannot be kept out of a moving hull. That is why the M4 hold is an open deck rack.
  - There are no gameplay waves. `WaterWaveSize 0.1` is visual only.
- `applyCommand(ship, index)`:
  - `SailUp`/`SailDown`: ±1 notch, clamped.
  - `RudderLeft`/`RudderRight`: ±1, clamped.
  - `RudderCenter`: 0.
  - `AnchorToggle`: dropping is instant. Raising sets `anchorBusyUntil = now + Anchor.RaiseSeconds`, then `anchorDown = false`.
  - It writes `SailNotch`, `RudderNotch` and `AnchorDown`.
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`, which also turns auto-ownership off. HelmService calls it after every `Sit`, because a seated occupant normally takes ownership.
- Depends on: Balance, ShipMath, BoardingService.
- Pre-designed fallback: `Ship.MotionMode = "Kinematic"`. The hull is anchored and the server `PivotTo`s it every Heartbeat from the same state, and DeckFollow switches to `"Delta"`. It is a contained TYPE C swap of ShipController and DeckFollow only, not built in M1. Its cost is visible stepping at the replication rate.

**BoardingService (ModuleScript) — ServerScriptService.Services.BoardingService [M1]**
- **Character guard.** Every server path here that reads a character starts with this guard. Main spawns the ship on PlayerAdded, before CharacterAdded, and the character is also missing after `LoadCharacter` or a reset.
  ```lua
  local character = player.Character
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  local root = character and character:FindFirstChild("HumanoidRootPart")
  if not (humanoid and root and humanoid.Health > 0) then return false end
  ```
- `isAboard(player, ship)`: after the guard, `local seat = humanoid.SeatPart; return (seat ~= nil and VoxelParts.shipOf(seat) == ship) or ShipMath.inBox(ship.AboardVolume, root.Position)`.
- Aboard loop, at `Boarding.AboardCheckHz`. Each player's body runs inside `pcall`, so one bad player never kills the loop thread:
  - If the guard fails: write `AboardShipId = ""` and `InWater = false`, leave `InWaterSeconds` as it is, and skip the player this tick.
  - Otherwise write:
    - `AboardShipId`: the ShipId of the ship the player is aboard (own ship in M1, any ship from M5), or "";
    - `InWater`: root Y below `World.SeaLevelY + Tutorial.OverboardY` while not aboard;
    - `InWaterSeconds`: accumulates while `InWater`, 0 otherwise.
- `countAboard(ship)`: the owner in M1, the crew from M5.
- `boardTo(player, ship)`: after the guard, `character:PivotTo(ship.HullRoot.BoardPoint.WorldCFrame)`. BoardPoint is at local (0,8.5,5).
- Server triggers:
  - Each `Berth`-tagged Part's `BoardPrompt.Triggered` calls `boardTo` when the berth's ship belongs to this player and its HullRoot is within `Boarding.MooredMaxDistance` of that berth's `ShipPivot`.
  - `LadderPort`/`LadderStarboard` `ClimbPrompt.Triggered` calls `boardTo` when the root Y is below `HullRoot.Position.Y + 5` and the player may climb. In Harbor mode only the owner may climb; in OpenSea [M5], anyone at sea.
- `Ship_ReturnRequest` handler: see Data Flow.
- Depends on: ShipRegistry, ShipMath, VoxelParts, RateLimiter.

**HelmService (ModuleScript) — ServerScriptService.Services.HelmService [M1]**
- `HelmPedestal.HelmPrompt.Triggered` checks:
  1. the player owns the ship (crew from M5);
  2. `HelmSeat.Occupant == nil`;
  3. the character guard passes and the Humanoid has no `SeatPart`;
  4. the player carries no cargo [M4].
- If all pass:
  - `HelmSeat:Sit(humanoid)`. HelmSeat has `CanTouch = false`, so touching it never seats anyone.
  - Remember `_helmsman[ship] = player`, and set the ship's `Helmsman = UserId` and the player's `AtHelm = true`.
  - Call `ShipController.setNetworkOwnerCheck`. This also makes the seated character server-owned for as long as the SeatWeld joins it to the ship.
- `HelmSeat:GetPropertyChangedSignal("Occupant")`: when the occupant leaves, it clears both attributes and **hands the character back**:
  ```lua
  task.defer(function()
  	local root = player.Parent and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  	if player.Parent and root and root.Parent and root:IsDescendantOf(workspace) and root:CanSetNetworkOwnership() then
  		pcall(root.SetNetworkOwner, root, player)
  	end
  end)
  ```
  Without this, the character stays server-owned after LeaveHelm: the player's input stops moving it, and DeckFollow's writes are ignored. Space, the mobile jump button and `LeaveHelm` all end up here.
- `Helm_Command` handler: see Data Flow. `LeaveHelm` destroys `HelmSeat.SeatWeld`.
- Sail and rudder notches persist after leaving the helm, so the ship keeps sailing while you walk the deck.

**CourseService (ModuleScript) — ServerScriptService.Services.CourseService [M1]**
- `init()` collects the `CourseGate`-tagged GateTrigger Parts sorted by `GateIndex`, and warns if the count differs from `#Content.CourseGates`.
- At `Course.CheckHz`, for each ship in `Workspace.Ships`, the body runs inside `pcall`:
  - Skip the ship when `ship:GetAttribute("OwnerUserId") == 0` (an AiShip) or `ShipRegistry.getOwner(ship)` is nil. This check comes before any owner attribute is read and before `berthPivot` is called.
  - `local gate = (owner:GetAttribute("CourseGate") :: number?) or 0` and `local nextIndex = gate + 1`. When `gate >= #gates`, the course is done: skip the check and keep the last `NextGate*` values.
  - If `ShipMath.inBox(gates[nextIndex], HullRoot.Position)` and `BoardingService.isAboard(owner, ship)`:
    - set `CourseGate = nextIndex` and send `Ui_Notify(GatePassed, nextIndex)`;
    - if that gate is `IsFinish`, set `CourseComplete = true` and `CourseTimeSeconds = now - courseStart`.
  - Write the ship attributes `NextGateIndex`, `NextGateBearingDeg` and `NextGateRelDeg` (relative to `HeadingDeg`), throttled to `Ship.AttributeHz`.
    - The bearing target is `gates[nextIndex].Position`.
    - Lane exit (stateless): while `gate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, the target is instead `Vector3.new(ShipRegistry.berthPivot(ship:GetAttribute("BerthIndex") :: number).X, 0, Course.LaneExitZ - Course.LaneExitLeadStuds)`, 60 studs past the cove mouth. That points straight up the berth lane, so the HUD arrow and the steering rule never point a berthed ship into the pier, which is 1 stud off its hull. The aim point stays at least 60 studs ahead until the switch, so a stud of drift moves `NextGateRelDeg` by about 1°. Once HullRoot z ≤ `Course.LaneExitZ`, the target is Gate1.
- `courseStart` is set the first time `AnchorDown` turns false.
- `reset(player)`.
- The course credits a player only when the hull is in the trigger AND that player is aboard. This is the M1 proof.

**TutorialService (ModuleScript) — ServerScriptService.Services.TutorialService [M1]**
- Runs the 8 steps of `Content.TutorialSteps`, polled at `Tutorial.CheckHz`. It writes `TutorialStep` (1..9) and `TutorialComplete`.
- A player without a loaded character (the BoardingService guard fails) is skipped for that tick. No step reads `root` without the guard.
- Checks, by step:
  1. `Board`: `isAboard`.
  2. `TakeHelm`: `AtHelm`.
  3. `SetSail`: `not AnchorDown and SailNotch >= 1`.
  4. `Gate1`: `CourseGate >= 1`.
  5. `WalkUnderWay`: the player is not at the helm, is aboard, `Speed >= Tutorial.WalkMinSpeed`, and the summed horizontal change of `HullRoot.CFrame:PointToObjectSpace(root.Position)` reaches `Tutorial.WalkDistanceStuds`. The sum resets whenever the player is not aboard.
  6. `DropAnchor`: `AnchorDown and Speed < Tutorial.AnchoredMaxSpeed`.
  7. `Overboard`: `wasOverboard` is set while `InWater`, and the step completes when the player is aboard again.
  8. `Finish`: `CourseComplete`.
- Sends `Ui_Notify(StepDone)` on each step.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
- Wires the UI Brief.
- HelmPanel is visible while `AtHelm`. At the helm it binds `ContextActionService` (High priority, sinks input): W=SailUp, S=SailDown, A=RudderLeft, D=RudderRight, C=RudderCenter, R=AnchorToggle. It unbinds when the player leaves.
- Each button fires `Helm_Command:FireServer(index)`.
- `ActionButton` follows `ProximityPromptService.PromptShown/PromptHidden` (the nearest shown prompt) and shows `prompt.ActionText`. `Activated` calls `prompt:InputHoldBegin()`, then `InputHoldEnd()` after `HoldDuration + Ui.ActionHoldPad`.
- `ReturnButton` is visible when `InWaterSeconds >= Boarding.ReturnInWaterSeconds`, or when the player is not aboard and is farther than `Boarding.ReturnMinDistance` from their ship. It fires `Ship_ReturnRequest`.
- **Owned-prompt filter.** It runs on the client only (`prompt.Enabled = false`) and is cosmetic; the server validates every trigger.
  - Only prompts with the attribute `OwnerOnly == true` are filtered:
    - HelmPrompt and BoardPrompt;
    - ClimbPrompt, whose flag ShipRegistry sets true only in Harbor mode;
    - CannonPrompt, RepairPrompt and BailPrompt [M2];
    - StowPrompt and BankPrompt [M4].
  - StealPrompt, PickupPrompt and ShipwrightPrompt never carry the flag.
  - A flagged ship prompt stays enabled when the `ShipId` of `VoxelParts.shipOf(prompt.Parent)` is `Ship_<LocalPlayer.UserId>` or the player attribute `CrewShipId` [M5].
  - A flagged berth prompt (its Part is tagged `Berth`) stays enabled when its `BerthIndex` equals your ship's `BerthIndex`.
  - Prompts that stream in later are filtered when they show (PromptShown).
- Also: the tutorial panel, the compass, `Ui_Notify` toasts (index range-checked), and the `OwnShipMarker` BillboardGui adorned to your ship's `MastFlag` (a single Part).

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
- The engine's moving-platform support carries walking characters. `IdleLock` stops the slow slide while standing still, which is the failure players notice most.
- It runs on `RunService.PreSimulation` when `Deck.FollowMode == "IdleLock"`, the Humanoid is alive, `SeatPart == nil` and `FloorMaterial ~= Air`:
  1. Raycast down `Deck.GroundRayLength`. The `RaycastParams` exclude the character and set `RespectCanCollide = true`, so sails, anchors and non-colliding decor never count.
  2. If `result == nil` (for example on a deck edge while FloorMaterial is still not Air), clear the lock and return. Otherwise `local ship = VoxelParts.shipOf(result.Instance)`. The hit is usually a Part nested in `HullBody`, `Quarterdeck` or `QuarterdeckRamp`, which carry no tag. If there is a ship, `deck = ship.HullRoot`.
  3. Store and compare the lock by ship, never by hit part:
     - Idle (`MoveDirection.Magnitude < Deck.IdleMoveThreshold`) with a lock on this ship: `expected = deck.CFrame * stored`. If the drift is above `DriftToleranceStuds` and below `MaxSnapStuds`, set `root.CFrame = expected` and `root.AssemblyLinearVelocity = deck.AssemblyLinearVelocity`.
     - Idle with no lock on this ship: store `deck.CFrame:ToObjectSpace(root.CFrame)`.
     - Moving: clear the lock.
- `"Engine"` turns the assist off.

**ShipVisuals (LocalScript) — StarterPlayer.StarterPlayerScripts.ShipVisuals [M1]**
- Streaming-safe: it uses `CollectionService` added and removed signals for `Ship` and `Buoy`, and calls `WaitForChild` for every named child before first use.
- **Sails:** `SailNotch` 0/1/2 shows only `SailFurled`/`SailHalf`/`SailFull`, via `VoxelParts.setTransparency`. These are single Parts, Massless and non-colliding.
- **Anchor:** while `AnchorDown` is true, show `AnchorDropped` and `AnchorRope` and hide `AnchorRaised`; otherwise the reverse. Use `VoxelParts.setTransparency`, because the anchors are unions (or Models if a union fell back).
- **Particles (D6).** The place stores no ParticleEmitter. The world-builder places the Attachments, and ShipVisuals creates each emitter in code under them, with these names. Every property not listed keeps the engine default; the Phase-2 vfx-designer tunes the look.
  - `Wake`: on each `Ship` added, `WaitForChild("HullRoot")`, then `WaitForChild("WakeAttachment")`, then create `Wake` there: Color #F5F5F5 (a one-key ColorSequence), Lifetime `NumberRange.new(Ui.WakeLifetimeSeconds)`, Rate 0. On each `Speed` change, set `Wake.Rate = Speed * Ui.WakePerStud`.
  - `Bubbles` [M2]: created the same way under `HullRoot.BubblesAttachment` (Color #F5F5F5, Rate `Ui.SinkBubbleRate`, Enabled false). `Enabled` follows the ship attribute `Sinking`.
  - `Burst`: see Finish.
- **Buoys:**
  - `WaitForChild("Float")` and `WaitForChild("Lamp")`, then at once call `VoxelParts.setColor(buoy.Lamp, lampColor(buoy))`, so a buoy that streams back in shows the local player's current `CourseGate` state. Then store `base = buoy:GetPivot()`. The buoys are anchored, so WorldPivot is valid.
  - Each RenderStepped: `buoy:PivotTo(base * CFrame.new(0, Ui.BuoyBobStuds * sin(2πt/Ui.BuoyBobPeriodSeconds + phase), 0))`.
  - `lampColor(buoy)` is the one colour function. It is used on stream-in and by the `CourseGate` change handler, which recolours every streamed-in buoy through `VoxelParts.setColor`. From the buoy's `GateIndex` and the local player's `CourseGate`: the next gate is amber #FFB43B, passed gates are green #38D16A, and all others are white #F5F5F5.
- **Lighthouse:** on the client, rotate `Workspace.Map.HarborCove.Lighthouse.LighthouseLamp.BeamAttachment` about Y at `Ui.LighthouseSpinDegPerSec`. The SpotLight `BeamLight` is its child, and the lamp cube stays still.
- **Finish:** when the local player's `CourseComplete` turns true, look up `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment` (and the same path under `FlagRight`) with a `FindFirstChild` chain at that moment.
  - On each one found, use its child `Burst`, or create it if missing: a ParticleEmitter with Enabled false, Color #E0A526, Lifetime `NumberRange.new(Ui.FinishBurstSeconds)`, Speed `NumberRange.new(Ui.FinishBurstSpeed)`, and SpreadAngle (180, 180) so it fans out in every direction. Then call `Emit(Ui.FinishBurstCount)`.
  - Skip quietly if a flag is not streamed in. The Atomic flags stand 800 studs from the harbor, so a startup `WaitForChild` would yield until the player sails there.

**Later scripts (specified for TYPE C; not built in M1)**

M2, fight:
- **ProjectileService**:
  - Balls are clones of `ServerStorage.ProjectileParts.Cannonball`, a single Block Part from `Cannonball.json`. They are Anchored, CanCollide/CanQuery/CanTouch false, and moved by the server.
  - Each step raycasts `pos + vel*dt` with gravity. `RaycastParams`: `FilterType = Exclude`, `FilterDescendantsInstances = { firingShip, every character }`, `RespectCanCollide = true`, so balls pass through sails and non-colliding decor.
  - Caps: `Cannon.MaxBallsInFlight`, `Cannon.BallMaxLifeSeconds`.
  - A hit resolves `ShipRegistry.getShipFromPart(result.Instance)`:
    - If it returns nil, it is a world hit (rock, pier, EdgeWalls, hut colliders): the ball ends and deals no damage.
    - If the shooter is Protected [M5] and the ship is another player's (`OwnerUserId ~= 0`, not the shooter's crew): no damage, and `StealService.endProtection(shooter)`. The target is known only now, never at Fire.
    - Otherwise call `HullService.hit(ship, result.Position)`.
- **CannonService**:
  - Each cannon Model (`CannonPort1/2`, `CannonStarboard1/2`) holds:
    - `Carriage` (union, RootWeld);
    - `Barrel` (union, no RootWeld, holding a `Muzzle` Attachment);
    - `AimMotor` (Motor6D, parented to Carriage, Part0 Carriage, Part1 Barrel);
    - `CannonSeat` (Seat, Transparency 1, CanTouch false, Massless, SmoothPlastic);
    - `CannonPrompt` (ActionText "Man cannon", `OwnerOnly = true`), parented to **`CannonSeat`**, which is a Part in every build.
  - Carriage and Barrel must be real unions: a fallback is rebuilt, never shipped.
  - **Trunnion recipe.** This is set at template build time, like the lid hinge. Never use model-local numbers directly, because a union's CFrame is its bounds centre.
    - `local trunnion = cannon:GetPivot() * CFrame.new(0, 1, 0)`. Cannon.json puts the trunnion axis along model X at local (0,1,0).
    - `AimMotor.C0 = Carriage.CFrame:ToObjectSpace(trunnion)` and `AimMotor.C1 = Barrel.CFrame:ToObjectSpace(trunnion)`.
    - `Muzzle.Position = Barrel.CFrame:PointToObjectSpace(cannon:GetPivot() * Vector3.new(0, 1, -1.5))`, which is the barrel mouth.
  - At bind, CannonService stores `baseC0 = AimMotor.C0`. Aiming sets `AimMotor.C0 = baseC0 * CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), 0)`, with yaw and pitch clamped from Balance.
  - `Cannon_Command` (Aim ±, Load, Fire):
    - a nil `SeatPart` is rejected before any lookup;
    - reload comes from the `CannonTypes` row;
    - the server computes the muzzle velocity, and balls leave from `Barrel.Muzzle.WorldCFrame`.
  - When a CannonSeat occupant leaves, the character is handed back to its player (the HelmService rule, with the same deferred guard and `pcall`).
- **HullService**:
  - `HullHealth` starts at `Hull.MaxHealth`.
  - Every `Hull.HoleThresholdDamage` of damage opens a hole at the free `HoleSlot` nearest to `HullRoot.CFrame:PointToObjectSpace(hitPosition)`. The 6 HoleSlots are Attachments on HullRoot.
  - The hole is a `HolePatch` Part clone (SmoothPlastic, with a `RepairPrompt`, `OwnerOnly = true`), attached with `ShipRegistry.adoptPart`.
  - `WaterLevel` rises by `Hull.WaterPerHolePerSecond` per hole and lowers `SeaHold` by `WaterLevel * Hull.SinkDepthAtFull`.
  - `BailPrompt` (`OwnerOnly = true`) on the `BailHatch` Part lowers it by `Hull.BailAmount`.
  - At `WaterLevel >= 1` the ship enters the `Sinking` state:
    - the target Y slides down over `Sink.Seconds`. HullService sets the ship attribute `Sinking = true`, and ShipVisuals enables the `Bubbles` emitter it created under `HullRoot.BubblesAttachment` (D6);
    - occupants are unseated to swim, and each character is handed back to its player with the HelmService guard and `pcall`;
    - M4 cargo becomes floating loot (`releasePart` first);
    - the ship respawns at its berth after `Sink.RespawnSeconds`.
  - No damage inside `SafeZone` boxes [M5].
- **AiShipService**:
  - Runs up to `Ai.MaxShips` `AiShip`-tagged Sloops from the same template, spawned with `ShipRegistry.spawnAi`. ShipController drives them through server intents along the `Content.AiRoutes` waypoints (`Ai.ThinkHz`). AiShipService stops its own ships, and StopWhenEmpty never applies to them.
  - It fires when the player's ship is within `Ai.FireRange` and inside the arc.
  - When an AI ship sinks, the player attribute `ShipsSunk` goes up by 1.

M3, customize:
- **PlayerData**: see Player Data. The store is resolved lazily inside a `pcall`, with an in-memory Studio fallback, an `UpdateAsync` session lock and `BindToClose`.
- **LoadoutService** `apply(ship, loadout)` has two callers: spawnFor step 7 (ship still anchored) and ShipwrightService after an equip (live ship, applied at once, no respawn).
  - `VoxelParts.setColor` on `HullStripePort`/`HullStripeStarboard` from `HullStripes`, and on `SailFull`/`SailHalf`/`SailFurled` from `SailPatterns`. All are single Parts.
  - Figurehead swap:
    1. `local old = ship:FindFirstChild("Figurehead"); if old then old:Destroy() end`. Its RootWeld is parented to it and goes with it.
    2. `local src = ShipParts.Figureheads:FindFirstChild(id)`; skip the swap if it is nil. `local m = src:Clone(); m:PivotTo(ship.HullRoot.CFrame)`. The Model's WorldPivot is the Sloop frame, and PivotTo and the weld land in the same server frame.
    3. `ShipRegistry.adoptPart(ship, m.Figurehead)`, which re-asserts network ownership on a live ship.
    4. Destroy `m`.
  - `VoxelParts.setColor(ship.MastFlag, row.Color)` from `Flags`. `local oldEmblem = ship:FindFirstChild("Emblem"); if oldEmblem then oldEmblem:Destroy() end`. A flag row with an `EmblemId` clones `ShipParts.FlagEmblems:FindFirstChild(emblemId)` the same way and adopts its `Emblem` union.
  - `CannonType` attribute on each cannon.
  - Every content row is a Color3 or a model Id only. No Decal or Texture is ever used.
- **ShipwrightService**: the `Shipwright_Equip`/`Buy` handlers.
  - It binds every ProximityPrompt named `ShipwrightPrompt` under `Workspace.Map`: `HarbormasterHut.Counter.ShipwrightPrompt` and `FigureheadDisplay.FigureheadPlinth.Plinth.ShipwrightPrompt`.
  - Triggering one sets the player attribute `ShipwrightOpen` and remembers that prompt's parent Part. The attribute clears when the player moves beyond `Shipwright.MaxDistance` of that Part.

M4, treasure:
- **CargoService**:
  - It holds `_carried[player]`, `_shipCargo[ship]` (a list of CargoItem) and `_floating`. A CargoItem is `{ uid, typeId, value, originUserId, stolen }`, with exactly one holder.
  - A chest visual is a clone of `ServerStorage.LootModels.<Type>`: a `Base` union, a `Lid` union and a `LidMotor`. See LootModels [M4] for the hinge.
  - **Pickup** (`PickupPrompt` on `Base`, hold `Cargo.PickupHoldSeconds`). A StealService grab uses the same order. Everything happens in one frame:
    1. If the chest is on a ship, call `ShipRegistry.releasePart(ship, chest)`.
    2. `Base.Anchored = false`. Lid is already unanchored on LidMotor. A CarryWeld to an anchored Base would anchor the carrier's whole character.
    3. On Base and Lid: `Massless = true`, and CanCollide, CanQuery and CanTouch false.
    4. `chest:PivotTo(hand.RightGripAttachment.WorldCFrame)`, where `hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")`. This covers R15 and R6; the avatar type is not pinned, because that is a Game Settings action.
    5. Create `CarryWeld` (WeldConstraint, Part0 = hand, Part1 = Base), parented to Base.
    - Then add the PointLight `ChestGlow` on Base and multiply walk speed by `Cargo.CarrySpeedFactor`. Helm and ladder prompts are refused while carrying.
  - **Stow** (`HoldHatch.StowPrompt`, `OwnerOnly = true`), in one frame:
    1. Destroy `CarryWeld`.
    2. PivotTo the next free `RackBase.Slot<n>` Attachment.
    3. `ShipRegistry.adoptPart(ship, chest)`. Only `Base` gets a RootWeld; `Lid`, as the Motor6D Part1, stays on `LidMotor`.
    - The rack is capped at `Cargo.MaxSlots`.
  - **Floating loot** comes from `Cargo_Drop`, a splash hit, a sinking, or the owner leaving (`clear(player)` runs before despawn):
    - First `releasePart` for a rack chest, or destroy `CarryWeld` for a carried one.
    - Then an anchored `Base` at sea level, gently bobbing (server `PivotTo`).
    - `ChestGlow` and a `LootBeacon` BillboardGui on `Lid`.
    - Its own PickupPrompt.
    - Removed after `Cargo.FloatingLootLifetimeSeconds`, and capped at `Cargo.FloatingLootMax`.
  - **Streak chest:** on the first voyage of a login-streak day, CargoService stows a `Streak` CargoItem (ChestCaptain visual) into the rack through the stow path. It is unbanked like any other cargo.
- **TreasureSpawner**: fills the `ChestSpawn` points from the weighted `TreasureTypes` rows (weight above 0; `Streak` has 0), up to `Treasure.MaxActive`. These are free finds.
  - `chest:PivotTo(spawn.CFrame * CFrame.new(0, -spawn.Size.Y / 2, 0))`. The chest pivot is its base-bottom centre, so this puts the base on the tier top, not 0.5 stud above it.
- **BankService**:
  - `HoldHatch.BankPrompt` (`OwnerOnly = true`) works only if HullRoot is inside a `BankZone`, the ship is anchored, and the player is the owner or crew.
  - One `PlayerData.update` adds the doubloons and stats. Only after it returns ok does each chest play the lid beat:
    - `local closed = LidMotor.C0`;
    - a TweenService tween of `LidMotor.C0` to `closed * CFrame.Angles(0, 0, math.rad(Bank.LidOpenDeg))` over `Bank.LidBeatSeconds`, which rotates about the joint Z axis (the hinge edge);
    - then the chest is destroyed. Its RootWeld is parented to Base and goes with it.
  - The payout per item is `value * tide multiplier * (stolen and lowTarget and Steal.LowTargetPayoutFactor or 1)`.
  - This is the only doubloon writer. M6 shop spends also go through `PlayerData.update`.

M5, open sea:
- **MatchmakingService**:
  - A reserved server (`PrivateServerId ~= ""` and `PrivateServerOwnerId == 0`) is `Harbor`, and a public server is `OpenSea`. In Studio the mode comes from `Dev.StudioServerMode`.
  - Public server with a player who has not graduated: show the custom loading screen (ReplicatedFirst), then `ReserveServer` and `TeleportAsync` with a `TeleportOptions` whose `ReservedServerAccessCode` is the reserved code, into a solo harbor.
  - `Voyage_Request(1)` sends the crew to public servers. `Voyage_Request(2)` sends them to a reserved harbor, the same way.
  - Save and release the lock before every teleport.
- **CrewService**: crews up to `Crew.MaxSize`.
  - The captain owns the ship. Crew members do not spawn ships, and bank payouts are split evenly.
  - It sets the player attribute `CrewShipId`: the captain's ShipId, or your own for a captain or a solo player. HudController's prompt filter reads it.
- **StealService**: the Steal rules below.
  - `StealPrompt` sits on the victim ship's `RackBase` (a single Part) and never carries `OwnerOnly`.
  - The grab runs CargoService's pickup order, starting with `releasePart`.
  - CrewSplash is part of StealService: a carrier hit by a splash drops their cargo.
  - `endProtection(player)` is called on a grab or on a protected hit.

M6:
- **ShopService**: doubloon purchases of `ShopItems` rows.
- **ReceiptService**: the single `MarketplaceService.ProcessReceipt`, with the ledger in `profile.receipts`. It grants cosmetics only.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Helm_Command [M1] | RemoteEvent | client -> server | `commandIndex: number` (into `Content.HelmCommands`, 1-7) | 1) `RateLimiter.allow(player,"Helm_Command")` 2) `typeof == "number"`, integer, not NaN 3) `1..#Content.HelmCommands` 4) character guard passes and `humanoid.SeatPart ~= nil` (a nil SeatPart is rejected before any lookup); `ship = ShipRegistry.getShipFromPart(humanoid.SeatPart)` (VoxelParts.shipOf) exists 5) state: `HelmSeat.Occupant == humanoid` and ship `Helmsman == player.UserId`; SailUp only below the max notch, SailDown only above 0, rudder within ±RudderNotchMax, AnchorToggle ignored while `anchorBusyUntil > now`; not `Sinking` [M2]. Silent on failure | `ShipController.applyCommand` or `LeaveHelm` (destroy SeatWeld) |
| Ship_ReturnRequest [M1] | RemoteEvent | client -> server | none (extra arguments ignored) | 1) rate limit 2) per-player `Boarding.ReturnCooldownSeconds` 3) own ship exists; character guard passes 4) not aboard own ship AND (`InWaterSeconds >= ReturnInWaterSeconds` OR distance to HullRoot `> ReturnMinDistance`); not `Sinking` [M2]; not carrying [M4] | `BoardingService.boardTo(player, ship)` |
| Ui_Notify [M1] | RemoteEvent | server -> client | server sends `messageIndex: number, arg: number?` | no OnServerEvent handler exists; the client range-checks the index | toast |
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex` (into `Content.CannonCommands`) | rate limit; integer in range; character guard passes and `humanoid.SeatPart ~= nil` (rejected before any lookup), named `CannonSeat`, on a ship they own or crew; Load only when unloaded; Fire only when loaded and reload elapsed; aim clamped to `Cannon.YawLimitDeg`, `PitchMinDeg..PitchMaxDeg`; not in a SafeZone [M5]. A Protected shooter may fire; the hit decides (Steal rules) | ProjectileService.spawn(`Barrel.Muzzle.WorldCFrame`, row speed) |
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex, optionIndex` | rate limit; both integers; slot `1..#LoadoutSlots`; option in range; option Id owned; `ShipwrightOpen == true`; ServerMode Harbor or inside a SafeZone | profile.loadout update (PlayerData.update); then, if the player's ship exists, `LoadoutService.apply(ship, loadout)` on the live ship at once |
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | as Equip, plus: not owned; row `priceDoubloons > 0`; `doubloons >= price` inside the same UpdateAsync | deduct and add to owned in one update |
| Cargo_Drop [M4] | RemoteEvent | client -> server | none | rate limit; player carries an item | floating loot at the server-computed character position |
| Voyage_Request [M5] | RemoteEvent | client -> server | `destinationIndex` (1 OpenSea, 2 Harbor) | rate limit; integer in range; OpenSea requires `graduated`; caller is the captain or solo; not carrying; not Sinking; cooldown | save + unlock, then TeleportAsync of the crew (reserved code for Harbor) |
| Crew_Invite [M5] | RemoteEvent | client -> server | `targetUserId` (picked from a player list) | rate limit; integer; target in this server, not self, not in a crew; caller is captain; crew below `Crew.MaxSize`; `Crew.InviteCooldownSeconds` | pending invite with TTL; Ui_Notify to target |
| Crew_Respond [M5] | RemoteEvent | client -> server | `accept: boolean` | rate limit; boolean; a pending, unexpired invite exists | join the crew (sets `CrewShipId`) or clear the invite |
| Crew_Splash [M5] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea and not in a SafeZone; character guard passes; the server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing | knockback at `Splash.KnockbackSpeed` (no damage); if carrying, the item drops |
| Shop_Buy [M6] | RemoteEvent | client -> server | `itemIndex` (into `ShopItems`) | rate limit; integer in range; row is doubloon-priced; not owned; enough doubloons inside UpdateAsync | grant cosmetic Id |

Server-side prompts (no remote; the engine enforces `MaxActivationDistance`):
- M1: `HelmPrompt`, `BoardPrompt`, `ClimbPrompt`
- M2: `CannonPrompt`, `RepairPrompt`, `BailPrompt`
- M3: `ShipwrightPrompt`
- M4: `PickupPrompt`, `StowPrompt`, `BankPrompt`
- M5: `StealPrompt`

Every Triggered handler has the same shape: rate limit, then the character guard, then ownership or crew, then state. Every prompt has `RequiresLineOfSight = false`, because voxel trim surrounds most prompt holders. The `OwnerOnly` attribute only hides prompts on other clients; the server check is the authority.

Robux purchases (M6): the client calls only `PromptProductPurchase`. Grants happen in ReceiptService's `ProcessReceipt`, and nothing runs on `PromptPurchaseFinished`.

Server -> client pushes:
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising.
- Everything else replicates as attributes:
  - the ship attributes;
  - the player attributes `AboardShipId`, `InWater`, `InWaterSeconds`, `AtHelm`, `TutorialStep`, `TutorialComplete`, `CourseGate`, `CourseComplete`, `CourseTimeSeconds`;
  - later: `ShipsSunk` [M2], `Doubloons` [M4], and `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].

**Steal rules [M5]** (StealService, all server-side):
- **Where:** OpenSea mode only.
  - The target's HullRoot and the thief are both outside every `SafeZone`.
  - The target is not Protected and is past `ShieldUntil`.
  - The thief is not in the victim's crew.
- **Protection:** a player's first `NewPlayer.ProtectedVoyages` open-sea voyages are Protected (`stats.protectedVoyagesLeft`). No one can grab from or damage a Protected ship.
  - Grabbing cargo ends protection at once.
  - So does a Protected player's cannonball hitting another player's ship. ProjectileService resolves this when the ball lands, because the target is unknown at Fire. The hit deals no damage. Hits on AI ships are normal.
- **Grab:** a `StealPrompt` hold on the victim's `RackBase` (`Steal.GrabHoldSeconds`) moves the top CargoItem from the victim's `_shipCargo` to `_carried[thief]`. It is the same object, still with one holder, and the visual follows the pickup order.
  - The victim's crew gets `Ui_Notify(Raided)`.
  - For them, the thief's ship becomes `RevengeTargetShipId` for `Steal.RevengeMarkerSeconds`.
- **Drop:** a splash or a cannon hit on the carrier's ship makes the item float.
- **Stow by a different crew:** the item is marked `stolen`.
  - If the origin owner is still in the server, they get a salvage bank write of `floor(value * Steal.SalvageShare)`. It is additive and goes to their own profile.
  - Their shield starts: `ShieldUntil = now + Steal.ShieldSeconds`.
- **Low-renown victim:** if the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's, the payout is multiplied by `Steal.LowTargetPayoutFactor`.
- **Never stealable:** ships, slots, cosmetics, Robux items, doubloons and progression. None of them are cargo.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default [M1] | number | 0.2 | RateLimiter | fallback gap |
| RemoteCooldowns.Helm_Command [M1] | number | 0.15 | RateLimiter | about 6 presses a second |
| RemoteCooldowns.Ship_ReturnRequest [M1] | number | 1.0 | RateLimiter | spam guard (real cooldown below) |
| World.SeaLevelY [M1] | number | 0 | ShipController, BoardingService, TutorialService | Terrain water surface |
| World.DefaultServerMode [M1] | string | "Harbor" | Main | M1 is always the harbor |
| World.BerthCount [M1] | number | 4 | ShipRegistry | Berth-tagged Parts expected in the map; M5 sets 8 (Pier2 Berth5-6, Pier3 Berth7-8) |
| World.BerthOrder [M1] | {number} | {1, 2, 3, 4} ({1, 2, 5, 6, 7, 8, 3, 4} from M5) | ShipRegistry | Berth3/4 sit in Berth1/2's lanes, so they fill last; up to 6 ships share no lane |
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} | ShipController | solo sailing area, 240 studs inside the edge walls wherever open water lies behind the bound: x ±800, z -1100, and beyond the cove arms (\|x\| > ArmSpanX) the south cap against the wall at z 400; inside the arms the beach closes the south. That leaves room for the out-of-bounds turn (bow 32 + about 42 slowing + a 126-stud turn) |
| World.OutOfBoundsMaxSpeed [M1] | number | 12 | ShipController | the sea gently turns you back |
| Ship.SailSpeeds [M1] | {number} | {0, 12, 22} | ShipController, HUD | notches 0/half/full, studs/s |
| Ship.Acceleration [M1] | number | 3 | ShipController | about 7 s to full |
| Ship.Deceleration [M1] | number | 4 | ShipController | coasting stop |
| Ship.MaxTurnDegPerSec [M1] | number | 10 | ShipController | turn radius about 126 studs at half sail and full rudder (turn factor 12/22), about 252 at rudder ±1 |
| Ship.RudderNotchMax [M1] | number | 2 | ShipController, HelmService, HUD | rudder -2..+2 |
| Ship.MinTurnFactor [M1] | number | 0.3 | ShipController | a stopped ship still turns slowly |
| Ship.RideHeight [M1] | number | 0 | ShipController | HullRoot at the waterline |
| Ship.HoldForceY [M1] | number | 5000000 | ShipController | about 5x the weight (HullBody about 10,370 stud³ at density 0.5, about 5,190 mass; every other part Massless) |
| Ship.HoldResponsiveness [M1] | number | 20 | ShipController | firm sea-level hold |
| Ship.DriveMaxForce [M1] | number | 1000000 | ShipController | reaches the target speed without overshoot |
| Ship.AttitudeMaxTorque [M1] | number | 100000000 | ShipController | keeps the deck level |
| Ship.AttitudeResponsiveness [M1] | number | 12 | ShipController | smooth heading |
| Ship.RollAmplitudeDeg [M1] | number | 1.0 | ShipController | life without tipping walkers |
| Ship.PitchAmplitudeDeg [M1] | number | 0.5 | ShipController | as above |
| Ship.RockPeriodSeconds [M1] | number | 8 | ShipController | slow swell |
| Ship.BankPerTurnDeg [M1] | number | 3 | ShipController | lean into turns |
| Ship.HullDensity [M1] | number | 0.5 | ShipRegistry | set on HullBody's BaseParts only; floats near the waterline |
| Ship.StopWhenEmpty [M1] | boolean | true | ShipController | no runaway player ships (never applied to AI ships) |
| Ship.EmptyGraceSeconds [M1] | number | 5 | ShipController | jumping off doesn't stop the ship at once |
| Ship.AttributeHz [M1] | number | 5 | ShipController, CourseService | limits replication |
| Ship.MotionMode [M1] | string | "Dynamic" | ShipController | "Kinematic" is the unbuilt fallback |
| Anchor.RaiseSeconds [M1] | number | 2 | ShipController | a small beat of effort |
| Anchor.Deceleration [M1] | number | 8 | ShipController | an anchor stops fast |
| Deck.FollowMode [M1] | string | "IdleLock" | DeckFollow | "Engine" turns the assist off |
| Deck.DriftToleranceStuds [M1] | number | 0.05 | DeckFollow | ignore noise |
| Deck.MaxSnapStuds [M1] | number | 3 | DeckFollow | never teleport far |
| Deck.GroundRayLength [M1] | number | 8 | DeckFollow | root to deck |
| Deck.IdleMoveThreshold [M1] | number | 0.1 | DeckFollow | idle vs walking |
| Helm.PromptMaxDistance [M1] | number | 10 | HelmService | reach |
| Boarding.BoardPromptMaxDistance [M1] | number | 10 | BoardingService | reach |
| Boarding.MooredMaxDistance [M1] | number | 30 | BoardingService | BoardPrompt only at the berth |
| Boarding.ClimbPromptHoldSeconds [M1] | number | 0.3 | BoardingService | deliberate |
| Boarding.ClimbPromptMaxDistance [M1] | number | 8 | BoardingService | reach from the water |
| Boarding.ReturnCooldownSeconds [M1] | number | 20 | BoardingService | a rescue, not travel |
| Boarding.ReturnMinDistance [M1] | number | 60 | BoardingService, HUD | only when truly stranded |
| Boarding.ReturnInWaterSeconds [M1] | number | 15 | BoardingService, HUD | or when swimming long |
| Boarding.AboardCheckHz [M1] | number | 10 | BoardingService | freshness |
| Course.CheckHz [M1] | number | 10 | CourseService | a gate is 16 deep; at 22 studs/s the hull spends 0.7 s inside |
| Course.LaneExitZ [M1] | number | 60 | CourseService | before Gate1, NextGate* aims straight up the berth lane to the cove mouth; the pier is 1 stud off a berthed hull |
| Course.LaneExitLeadStuds [M1] | number | 60 | CourseService | the lane-exit aim point sits this far past LaneExitZ (at z 0), so near the switch a stud of drift moves NextGateRelDeg by about 1° |
| Tutorial.CheckHz [M1] | number | 4 | TutorialService | cheap |
| Tutorial.WalkMinSpeed [M1] | number | 8 | TutorialService | "under way" |
| Tutorial.WalkDistanceStuds [M1] | number | 20 | TutorialService | proves real deck walking |
| Tutorial.OverboardY [M1] | number | -1 | BoardingService, TutorialService | root below the surface |
| Tutorial.AnchoredMaxSpeed [M1] | number | 1 | TutorialService | "stopped" |
| Ui.ToastSeconds [M1] | number | 3 | HudController | |
| Ui.ActionHoldPad [M1] | number | 0.05 | HudController | hold completes cleanly |
| Ui.WakePerStud [M1] | number | 2 | ShipVisuals | wake intensity |
| Ui.BuoyBobStuds [M1] | number | 0.4 | ShipVisuals | ambient life |
| Ui.BuoyBobPeriodSeconds [M1] | number | 4 | ShipVisuals | slow bob (was implicit) |
| Ui.LighthouseSpinDegPerSec [M1] | number | 30 | ShipVisuals | one sweep in 12 s |
| Ui.FinishBurstCount [M1] | number | 40 | ShipVisuals | finish-flag particle burst |
| Ui.WakeLifetimeSeconds [M1] | number | 1.5 | ShipVisuals | Wake particle lifetime, about an 18-stud foam trail at half sail |
| Ui.FinishBurstSeconds [M1] | number | 2 | ShipVisuals | Burst particle lifetime (the 2 s finish moment) |
| Ui.FinishBurstSpeed [M1] | number | 12 | ShipVisuals | Burst spreads about 24 studs, readable from the deck |
| RemoteCooldowns.Cannon_Command [M2] | number | 0.15 | RateLimiter | |
| Cannon.YawLimitDeg / PitchMinDeg / PitchMaxDeg / AimStepDeg [M2] | number | 30 / -5 / 20 / 3 | CannonService | broadside arc |
| Cannon.LoadSeconds / MaxBallsInFlight / BallMaxLifeSeconds [M2] | number | 1.5 / 24 / 6 | CannonService, ProjectileService | pacing, caps |
| Hull.MaxHealth / HoleThresholdDamage / HolesMax [M2] | number | 100 / 15 / 6 | HullService | about 5 hits to sink an unrepaired ship |
| Hull.WaterPerHolePerSecond / BailAmount / SinkDepthAtFull / RepairHealth [M2] | number | 0.01 / 0.08 / 6 / 15 | HullService | about 17 s to sink with 6 holes; bailing buys time |
| Hull.RepairHoldSeconds / BailHoldSeconds [M2] | number | 1.5 / 1.0 | HullService | prompt holds |
| Sink.Seconds / Sink.RespawnSeconds [M2] | number | 8 / 20 | HullService | short loss, fast return |
| Ai.FireRange / FireArcDeg / Health / RespawnSeconds / ThinkHz [M2] | number | 180 / 25 / 60 / 45 / 2 | AiShipService | a beatable sparring partner |
| Ai.MaxShips [M2] | number | 1 (2 from M5) | AiShipService | part budget: 2 x 180 at peak; Convoy Day never exceeds it |
| Ui.SinkBubbleRate [M2] | number | 30 | ShipVisuals | Bubbles per second while the ship attribute Sinking is true |
| RemoteCooldowns.Shipwright_Equip [M3] | number | 0.3 | RateLimiter | |
| Shipwright.MaxDistance [M3] | number | 14 | ShipwrightService | UI valid only at a counter |
| Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds [M3] | number | 3 / 1 / 120 / 300 / 10 | PlayerData | luau-notes pattern plus session lock |
| RemoteCooldowns.Shipwright_Buy / Cargo_Drop [M4] | number | 0.5 / 0.5 | RateLimiter | |
| Cargo.MaxSlots / CarrySpeedFactor / PickupHoldSeconds / StowHoldSeconds [M4] | number | 6 / 0.8 / 0.5 / 0.3 | CargoService | a visible, finite hold |
| Cargo.FloatingLootLifetimeSeconds / FloatingLootMax [M4] | number | 180 / 20 | CargoService | part caps |
| Treasure.MaxActive / RespawnSeconds [M4] | number | 6 / 90 | TreasureSpawner | |
| Bank.HoldSeconds [M4] | number | 1 | BankService | |
| Bank.LidOpenDeg / LidBeatSeconds [M4] | number | 100 / 0.6 | BankService | lid pop after the write lands; negate LidOpenDeg if the Studio check shows the lid swinging into the base |
| Streak.MaxDays [M4] | number | 7 | BankService/PlayerData | D1 return |
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds / RevengeMarkerSeconds [M5] | number | 2 / 0.25 / 300 / 180 | StealService | rage budget softeners |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little |
| Splash.Range / ConeDeg / CooldownSeconds / KnockbackSpeed [M5] | number | 10 / 60 / 4 / 20 | StealService | non-damaging "hit" |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService, ProjectileService | the first 3 open-sea voyages are safe; attacking or stealing ends protection |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingService | tutorial plus one solo bank |
| Server.OpenSeaMaxShips [M5] | number | 8 | ShipRegistry | 8 berths (Berth1-8 on Pier1-3); 8 x 180 plus Ai.MaxShips 2 x 180 fit the 2800 budget with the accepted floor unions |
| Dev.StudioServerMode [M5] | string | "Harbor" | MatchmakingService | Studio has no reserved servers |
| World.OpenSeaBounds [M5] | table | {MinX=-1800, MaxX=1800, MinZ=-2800, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} | ShipController | public map; 200 studs inside the M5 edge walls on the west, east and north, and 240 on the south beyond the arms (the HarborBounds cap) |
| RemoteCooldowns.Shop_Buy [M6] | number | 0.5 | RateLimiter | |

Content tables (rows, not systems; `ReplicatedStorage.Shared.Config.Content`):
- `HelmCommands` [M1], rows `{Id, Key, Button}`:
  1. SailUp, W, SailUpButton
  2. SailDown, S, SailDownButton
  3. RudderLeft, A, RudderLeftButton
  4. RudderRight, D, RudderRightButton
  5. RudderCenter, C, RudderCenterButton
  6. AnchorToggle, R, AnchorButton
  7. LeaveHelm, Space (engine), LeaveHelmButton
- `TutorialSteps` [M1], rows `{Id, Check, Icon, Hint}`:
  1. Board "⚓→" "Board your ship"
  2. TakeHelm "☸" "Take the helm"
  3. SetSail "⛵" "Raise anchor, set sail"
  4. Gate1 "◎" "Sail through the buoys"
  5. WalkUnderWay "👣" "Walk the deck while sailing"
  6. DropAnchor "⚓" "Drop anchor"
  7. Overboard "🪜" "Jump in, climb the ladder"
  8. Finish "🏁" "Finish the course"
- `CourseGates` [M1], rows `{Index, Name, IsFinish}`: 1 Gate1, 2 Gate2, 3 Gate3, 4 FinishGate (IsFinish true). Positions live in the world, never in config.
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
- `CannonCommands` [M2]: AimLeft, AimRight, AimUp, AimDown, Load, Fire.
- `AiRoutes` [M2]: `{Id="Sparring", Waypoints={(-300,0,-200),(-300,0,-500),(-150,0,-650),(-150,0,-300)}}`.
- `CannonTypes` [M3]: sidegrades whose DPS is within ±15% at each one's preferred range.
  - Standard: damage 20, reload 4, speed 160
  - Long: damage 16, reload 5, speed 230 (range)
  - Swivel: damage 8, reload 1.6, speed 140 (short)
- `LoadoutSlots` [M3]: HullStripe, SailPattern, Figurehead, Flag, CannonType.
- `HullStripes` [M3], rows `{Id, Color, PriceDoubloons}`: HarborBlue #2E6FB5 (free), CoralRed #D9534F, KelpGreen #3E8E5E, SunGold #E0A526. Color3 only, applied to the two HullStripe Parts. Prices are 0 in M3 and set in M4.
- `SailPatterns` [M3], rows `{Id, Color, PriceDoubloons}`: Canvas #F2EBDD (free), Sky #BFE3F5, Sunset #F6B38A. A solid Color3 on the sail Parts, with no Decal or Texture.
- `Figureheads` [M3], rows `{Id, PriceDoubloons}`: Gull (free), Dolphin, Turtle. The model is `ServerStorage.ShipParts.Figureheads.<Id>`.
- `Flags` [M3], rows `{Id, Color, EmblemId?, PriceDoubloons}`: Crew #2E6FB5 (free, no emblem), Star (#2E6FB5, emblem Star), Wave (#3E8E5E, emblem Wave). Emblems are voxel unions, never decals.
- `TreasureTypes` [M4]: Small (value 50, weight 70), Captain (150, 25), Gilded (400, 5), Streak (100, weight 0: placed in the hold only on the first voyage of a streak day, never spawned). The visuals are `LootModels.ChestSmall/ChestCaptain/ChestGilded`; Streak uses ChestCaptain.
- `RenownTiers` [M4]: thresholds on `stats.valueBanked` of 0, 500, 2000, 6000, 15000.
- `DailyCharts` [M4]: rows `{DayMod, IsleId, BonusTypeId}`.
- `TideEvents` [M4/M5]: `{Id="GoldenTide", Weekday=7, ChestMultiplier=1.5, FlagId="Star"}`, `{Id="ConvoyDay", Weekday=3, AiConvoy=true}`.
- `Voyages` [M5]: OpenSea, Harbor.
- `ShopItems` / `Products` [M6]: see Monetization.

## Player Data
- **Store:** `HoldFastPlayer_v1` (created in M3), key `u_<UserId>`, `UpdateAsync` only. M1 and M2 are session-only.
- **Schema v1:**
  - `SCHEMA_VERSION: number = 1`
  - `doubloons: number = 0`
  - `tutorialComplete: boolean = false`
  - `graduated: boolean = false`
  - `loadout = { hullPaint = "HarborBlue", sails = "Canvas", figurehead = "Gull", flag = "Crew", cannonType = "Standard" }`. `hullPaint` holds an Id from `Content.HullStripes`; the field keeps its name.
  - `ownedCosmetics: {[string]: true} = {HarborBlue, Canvas, Gull, Crew}`
  - `ownedWeapons = {Standard = true}`
  - `stats = { voyagesBanked = 0, chestsBanked = 0, valueBanked = 0, timesRobbed = 0, robberies = 0, shipsSunk = 0, protectedVoyagesLeft = 3 }`
  - `loginDay: number = 0`, `loginStreak: number = 0`
  - `receipts: {[string]: number} = {}` (the M6 ledger)
  - `_lock: {jobId: string, at: number}?`

  Every field through M6 exists in v1, so later milestones need no migration.
- **Hard rule:**
  - Unbanked cargo, carried items and floating loot never appear in any profile.
  - Only BankService, ShipwrightService, ShopService and ReceiptService write to profiles.
  - Every write adds to, or spends from, the profile of the writer's own session. A salvage credit is an additive write to the victim's own profile, made by the server that holds their session.
- **Migration:** none (new store). When M3 lands, the Game Master sets `gamemaster/foreman.json` `dataSchemaFile` to `src-mirror/ServerScriptService/Services/PlayerData.luau`.
- **Unsure:** no. The voxel re-spec changes no field; the HullStripes rename keeps the field name and the option Ids.

## Monetization (design only, M6)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| Hull stripe (per ShopItems row with `productKey`) | Developer product | if not in `receipts[purchaseId]`: add the Id to `ownedCosmetics` and write the ledger in the same UpdateAsync | R$ TBD | none |
| Sail pattern (per row) | Developer product | same | R$ TBD | none |
| Figurehead (per row) | Developer product | same | R$ TBD | none |
| Flag bundle | Developer product | same | R$ TBD | none |
| Private server (friends' open sea) | Roblox private servers | engine; MatchmakingService treats `PrivateServerOwnerId ~= 0` as OpenSea | R$ TBD | none |

All prices are R$ TBD (pricing gate).
- There are no paid random items, no paid currency and no gameplay advantage for sale.
- Robux items are cosmetic and can never be stolen.
- Product names say exactly what changes. "Hull stripe" recolours the two stripe Parts only.
- Product ids must be real before M6 is built, because content-lint C1 blocks id 0.

## World Layout
**Ground planes.**
- Sea surface: Y 0 (`World.SeaLevelY`).
- Pier and beach tops: Y 4.
- Ship: main deck Y 5, quarterdeck Y 8.
- Cove arms: rock top Y 16, grass top Y 20.
- Seabed top: Y -48.

**Streaming:** on (`StreamingEnabled = true`, `StreamingMinRadius 256`, `StreamingTargetRadius 1024`).
- Player ships are `PersistentPerPlayer` for their owner. Other ships are `Atomic`.
- `Workspace.Map.Shore` (a Model) and `HarborCove.Lighthouse` are `Persistent`: 35 parts (Shore 30 including ShoreCamera, Lighthouse 5).
- Every Buoy Model and FinishFlag Model is `Atomic`.
- Clients use only CollectionService signals, `WaitForChild`, and a `FindFirstChild` lookup at the moment of use.

**Lighting (global, M1):**
- The world-builder sets only `ClockTime`, `Brightness`, `Ambient` and `OutdoorAmbient` (Build Order step 1). The rest of this block is set by the Game Master environment step 1b (D5): EnvironmentDiffuseScale, EnvironmentSpecularScale, GlobalShadows, the Atmosphere `SeaAtmosphere` and the Terrain water properties. The Phase-2 lighting-director takes over that step once it exists.
- `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, `EnvironmentDiffuseScale 1`, `EnvironmentSpecularScale 0.6`, `GlobalShadows true`.
- Atmosphere: `Density 0.28`, `Offset 0.15`, `Color #C9E3F2`, `Decay #7FA6C0`, `Glare 0.2`, `Haze 1.2`.
- Terrain water: `WaterColor #1C7C8C`, `WaterTransparency 0.4`, `WaterReflectance 0.35`, `WaterWaveSize 0.1`, `WaterWaveSpeed 6`.
- Palette: `T-Interactive/shared-assets/voxel/src/hold-fast/palette.mjs`. Base colours:
  - deck planks #A8743F (light #BB8651, dark #95622D); hull #6B3F22; rails #5A3A22;
  - sails #F2EBDD; stripe #2E6FB5;
  - buoy red #E8483B; buoy white #F5F5F5; lamps #FFD27A (Neon);
  - hut walls #C99A62; roof #4F6D8A; iron #3A3F45;
  - sand #E8D39A; rock #7D7F7A; grass #6FA84F; gold #E0A526.

**Terrain policy [M1].** Roblox Terrain is smooth, so the only Terrain is Water.
- `Workspace.Terrain:FillBlock(CFrame.new(0,-24,-350), Vector3.new(1600,48,1500), Enum.Material.Water)` covers x -800..800, z -1100..400, y -48..0. All bounds are multiples of 4, which matches Terrain's grid.
- Everything solid (seabed, beach, shore steps, cove arms) is a grid-aligned Part on the 1-stud grid, with integer extents, SmoothPlastic, in palette colours. The coarse boxes step like voxels.
- An opaque Part hides the water inside its volume.
- `World.HarborBounds` sits 240 studs inside the edge walls wherever open water lies behind it: x ±560 vs ±800, z -860 vs -1100, and beyond the cove arms (|x| > 260) the south cap, z 160 vs 400. Inside |x| 260 the beach and arms close the south long before MaxZ 360. A ship turns back before it reaches a wall (see Risk: out-of-bounds margin).

**Voxel build rules (world-builder):**
- **This document wins.** Where a model JSON's notes and this document differ, follow this document (Build Order step 0a; decision 4).
- **Kit and builder.** The Game Master installs the models as `ServerStorage.VoxelKit` (step 0c) and removes it at step 4.9 (D7); the world-builder never deletes it. Models are built with `VoxelBuilder.build(model, { parent, pivot, mode, variant })` through `execute_luau` in Edit.
  - Union mode needs `parent` inside Workspace. It fuses each multi-box named part into one UnionOperation with `CollisionFidelity.Box`.
  - A named part with a single box always stays a single Part.
- **CanTouch off.** After each build, set `CanTouch = false` on every Part and union under `Workspace.Map`, except `HarborSpawn`. No M1-M6 system uses Touched: every zone check polls `inBox`, and seats are CanTouch false.
- **Union props.** A union inherits CanCollide, CanQuery and Massless from its first box. After the union exists, set explicitly each prop the tables below name.
- **Explicit collision.** This document states CanCollide for every tagged or scripted part. Where it differs from the world-builder's two-class rule, this document wins:
  - `Berth<N>.Bollard`: CanCollide false, CanQuery true (the tagged prompt holder).
  - `BollardTrim`: CanCollide true (the post's collider).
  - `HelmPedestal`: CanCollide true (the solid pedestal).
  - `LadderPort`/`LadderStarboard`: CanCollide true (a truss must collide to be climbed).
  - `Gangplank`: CanCollide true (the walk surface).
  - `BerthSign.Board`/`Post` and `FinishFlag` `Pole`/`Flag`/`Cap`: CanCollide false, CanQuery false. They are decor; the buoys mark the finish gate, so a ship never pins itself on a flag pole.
- **Material.** Every functional Part, Seat and TrussPart the world-builder adds gets `Material = Enum.Material.SmoothPlastic`. This covers HullRoot, AboardVolume, HelmSeat, the ladders, ShipPivot, GateTrigger, the hut colliders, EdgeWalls, HarborSpawn, the CameraPoints, ChestSpawn [M4], CannonSeat [M2] and HolePatch [M2]. Seats and TrussParts do not inherit VoxelBuilder's default.
- **Descriptive names.** No instance is named after its ClassName, because the world-builder's `defaultNames` audit has no exemptions. The names are:
  - `HarborSpawn` (SpawnLocation);
  - lights: `LampLight`, `BeamLight`, `LanternLight`;
  - SurfaceGuis: `NameGui`, `BerthGui`, `SignGui`, `StallGui` [M6], each holding one TextLabel: `NameLabel`, `BerthLabel`, `SignLabel`, `StallLabel` [M6];
  - `ChestGlow` and `LootBeacon` [M4].
- **Fallbacks.** Report every world-piece union under `Workspace.Map` (steps 2-3) that falls back to parts, with its part count. Every union under `ServerStorage.ShipTemplates`, `ShipParts` and `LootModels` is rebuilt instead and never shipped as a fallback: the Sloop's 7 (step 4.7), the cannon Carriage/Barrel [M2], the figurehead and FlagEmblem unions [M3], and HatchCoaming, RackFrame and the chest Base/Lid [M4]. The ServerStorage count check (Build Order, M2) proves it at M2-M4.
- **Selective-union snippet.** Used on the Sloop and as the fallback path for any union, on a model built in parts mode:
  ```lua
  local function unionNamed(parent: Instance, name: string, props: { [string]: any }): string
  	local group = parent:FindFirstChild(name)
  	if not (group and group:IsA("Model")) then return name .. ": skipped (not a Model)" end
  	local boxes = {}
  	for _, c in group:GetChildren() do if c:IsA("BasePart") then table.insert(boxes, c) end end
  	local first = table.remove(boxes, 1) :: BasePart
  	local ok, union = pcall(function()
  		return first:UnionAsync(boxes, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
  	end)
  	if not ok or not union then
  		for _, c in group:GetDescendants() do
  			if c:IsA("BasePart") then for k, v in props do (c :: any)[k] = v end end
  		end
  		group.PrimaryPart = group:FindFirstChildWhichIsA("BasePart")
  		return name .. ": FALLBACK, kept " .. (#boxes + 1) .. " parts"
  	end
  	union.Name = name
  	union.UsePartColor = false
  	union.Anchored = true
  	for k, v in props do (union :: any)[k] = v end
  	union.Parent = parent
  	group:Destroy()
  	return name .. ": union"
  end
  ```
- **Flatten.** Used for Bollard and Gangplank, whose root Model and core Part share a name:
  1. Rename the built root to `_Flatten`.
  2. Reparent its children to `Berth<N>`.
  3. Destroy `_Flatten`.
  4. Verify that exactly one child of `Berth<N>` is named `Bollard` and that it `IsA("BasePart")`. Do the same for `Gangplank`.
- **Exceptions to pure voxel, all named:**
  - TrussPart ladders (engine climbing).
  - Invisible Seats and functional boxes: HullRoot, AboardVolume, ShipPivot, GateTrigger, hut colliders, EdgeWalls, CameraPoints, ChestSpawn, BankZone/SafeZone.
  - The HarborSpawn box, and Terrain water.
  - SurfaceGui text: NamePlate, BerthSign, hut Sign, StallSign [M6].
  - BillboardGui markers: OwnShipMarker (the arrow over your mast), the floating-loot beacon [M4], the revenge marker [M5].
  - ParticleEmitters: Wake, Burst, Bubbles [M2]. ShipVisuals creates them in code under the Attachments the world-builder places (D6); the place stores none.
  - Lights: PointLight (lamps, SternLantern, the glow on carried and floating chests [M4]) and SpotLight (lighthouse).
  - Runtime rotation of whole voxel sub-parts: the lighthouse `BeamAttachment` (client), the cannon `Barrel` via `AimMotor` [M2], and the chest `Lid` via a `LidMotor` C0 tween [M4].
  - Nothing else: no Beam, Decal, Texture, MeshPart, WedgePart, CornerWedgePart, or cylinder or ball Part.
- **Palette cap.** At most 12 keys per model. The Sloop uses all 12 (P p q H h R S B W M Y L). Re-authors reuse existing keys; for example, the M2 Rails gun ports use R and q.

**Voxel asset map [M1].** Pivots are in world studs. Model origins follow the asset table: props at the centre of the base, world pieces as noted.

| Object (path) | Model | Mode | Parts | Pivot CFrame |
|---|---|---|---|---|
| HarborCove.Pier.PierSection01..12 | PierSection.json (re-authored: Deck, PilingPort, PilingStarboard) | union | 3 each = 36 | `CFrame.new(0, 0, 106 + 12*(k-1))`, k = 1..12 → z 100..244, deck top Y 4 |
| Berth<N>.Bollard + BollardTrim | Bollard.json | union, flattened | 2 | Berth table |
| Berth<N>.Gangplank + GangplankTrim | Gangplank.json (to author) | union, flattened | 2 | Berth table |
| Berth<N>.BerthSign (Board, Post) | BerthSign.json (to author) | parts | 2 | Berth table |
| LampPost1..4 | LampPost.json | union: Post union + Lamp Part + LanternFrame union | 3 each = 12 | (-11,4,238), (11,4,238), (-11,4,124), (11,4,124) |
| HarbormasterHut | HarbormasterHut.json | union: Floor, Walls, Roof unions + Counter, Sign Parts; + 3 colliders | 8 | `CFrame.new(-60, 4, 290)` (floor top Y 5, open front +X) |
| Lighthouse | Lighthouse.json | union | 5 | `CFrame.new(180, 20, 80)` (LighthouseLamp centre (180,38.5,80)) |
| Decor.Barrel1..4, Crate1..4 | Barrel.json, Crate.json | union, 1 each | 8 | HarborCove Key objects |
| BuoyCourse.<Gate>.BuoyLeft / BuoyRight | Buoy.json (BuoyRight: variant `White`) | union: Float union + Lamp Part | 2 each = 16 | `CFrame.new(x, 0, gateZ)` |
| FinishGate.FlagLeft / FlagRight | FinishFlag.json (to author) | union (every named part is one box, so 3 Parts) | 3 each = 6 | `CFrame.new(-56,0,-600) * CFrame.Angles(0, math.pi, 0)`; `CFrame.new(56,0,-600)` |
| Shore.Boulder1..6 | Boulder.json (to author) | union, 1 each | 6 | Shore Key objects |
| ServerStorage.ShipTemplates.Sloop | Sloop.json | parts + 7 selective unions | 153 voxel + 5 functional = 158 | built at `CFrame.new(300, 0, 0)` |

Functional boxes (not voxel, listed in their zones): Seabed, beach, steps and arms, EdgeWalls, ShipPivot x4, GateTrigger x4, the hut colliders, HarborSpawn, and the CameraPoints ShoreCamera, HarborCamera and CourseCamera.

**Voxel assets to author.** These form a separate voxel-kit task that the Game Master queues for the next cycle (decision 3). Each asset needs a generator in `src/hold-fast/<Name>.mjs` (voxlib), a JSON in `models/hold-fast/`, and a reviewed render. The box spec below is the contract: exact size, grid and part names. **World-builder step 2 waits for the M1 entries**, and each later milestone's build waits for its own.

- **M1:**
  - **PierSection re-author** (1-stud grid):
    - Split `Pilings` into `PilingPort` (x -12..-10) and `PilingStarboard` (x 10..12), each z -1..1, y -6..3, keeping the same 3 bands.
    - Each unions to an exact 2x9x2 box.
  - **Gangplank.json** (1-stud grid; bounds x -3..3, y 0..3, z -5..5; origin = centre of the plank bottom):
    - `Gangplank`: one box, key P, x -3..3, y 0..1, z -4..4. Pivoted at Y 4, its top is Y 5.0.
    - `GangplankTrim`, keys R (posts) and q (rails):
      - 4 posts, each x ±(2..3), y 0..2, z ±(4..5);
      - 2 rope rails, each x -3..3, y 2..3, z ±(4..5).
    - Box spec: the same 7 boxes.
  - **BerthSign.json** (0.5-stud prop; origin = centre of base):
    - `Board`: one box, key B, x -0.5..0.5, y 2..5, z -2..2.
    - `Post`: one box, key R, x -0.5..0.5, y 0..2, z -0.5..0.5.
  - **Boulder.json** (1-stud grid; bounds x -3..3, y 0..4, z -3..3; keys K/k; one named part `Boulder`).
    - Box spec: 6x3x6 at y 0..3 plus 4x1x4 at y 3..4, unioned.
    - The Box collision adds an invisible 1-stud rim at y 3..4. This is accepted: the boulders are decor beside the walk paths.
  - **FinishFlag.json** (1-stud grid; origin = pole centre at the waterline):
    - `Pole`: key R, x -0.5..0.5, y -2..14, z -0.5..0.5.
    - `Flag`: key B, x 0.5..4.5, y 10..13, z -0.5..0.5.
    - `Cap`: key Y, x -0.5..0.5, y 14..15, z -0.5..0.5.
    - Box spec: the same 3 boxes.
- **M2:**
  - **Cannon.json** (0.5-stud prop, about 2x1.5x3; origin = centre of the carriage base; the barrel points -Z):
    - `Carriage` and `Barrel` are separate named parts, each a union. A fallback is rebuilt, never shipped.
    - The trunnion axis runs along model X at local (0, 1, 0). The barrel mouth is at local (0, 1, -1.5).
  - **Cannonball.json** (0.5-stud grid): one 1x1x1 box.
  - **HolePatch.json** (0.5-stud grid): one 0.5x2x2 box, key h.
  - **Sloop.mjs re-author:**
    - 4 gun ports in `Rails`: post gaps at z -10..-8 and 8..10 on both sides, with the cap rail kept and keys R/q only. This splits 4 R boxes, so Rails goes from 40 to 44 parts.
    - `BailHatch`: a one-box named part at x -2..2, y 5..6, z 8..12, key q.
- **M3:**
  - **FigureheadDolphin.json, FigureheadTurtle.json** (1-stud grid, in the Sloop frame with origin = HullRoot): inside x -2..2, y 2..7, z -37..-32 like the Gull, with the named part `Figurehead`.
  - **FigureheadPlinth.json** (1-stud grid; origin = centre of base):
    - `Plinth`: one box 14x3x6 (x -7..7, y 0..3, z -3..3), key H. This is the prompt holder.
    - `PlinthTrim`: one box 16x1x8 (x -8..8, y 0..1, z -4..4), key q, a skirt.
  - **FlagStar.json, FlagWave.json** (1-stud grid, Sloop frame): the named part `Emblem`, boxes 1 stud proud of the MastFlag faces (x -2..-1 and 1..2, y 41..44, z -2..2).
- **M4:**
  - **CargoRack.json** (1-stud grid, Sloop frame):
    - `RackBase`: one box x -6..6, y 5..6, z -24..-16, key q. It holds the Attachments `Slot1..6` in 2 rows of 3 at x -4/0/4, z -22/-18, top Y 6, and the `StealPrompt` [M5].
    - `RackFrame`: keys R/q, corner posts plus a top rail inside x -6..6, y 6..9, z -24..-16. It is a non-colliding union.
  - **Sloop.mjs re-author:**
    - `HoldHatch`: one box at x -2..2, y 5..6, z -9..-5, key q.
    - `HatchCoaming`: 1-stud grid, key R, a ring x -3..3, y 5..6, z -10..-4 around the hatch (hole x -2..2, z -9..-5). As a Box union it is a flat 6x1x6 flush with the hatch top, so it may collide. The box check applies.
  - **JettySection.json** (1-stud grid, 8 wide x 10 long, deck top Y 4 at pivot Y 0): `Deck` (an exact 8x1x10 box; the box check applies), `PilingPort`, `PilingStarboard`.
  - **PalmTree.json** (1-stud grid, about 6x12x6): `Trunk` (colliding union) and `Fronds` (non-colliding union).
  - Chest hinge: see LootModels under Later zones.
- **M6:**
  - **ShopStall.json** (1-stud grid, about 10x9x8):
    - `StallFloor` (an exact box; the box check applies), plus `StallFrame` and `Awning` (non-colliding unions);
    - `StallCounter`: one box, the prompt holder;
    - `StallSign`: one box, with the SurfaceGui `StallGui`.

### Shore [M1]  (Workspace.Map.Shore, a Model, ModelStreamingMode Persistent)
- **Position:** Vector3(0, -14, 220) center (beach and arms).
- **Dimensions:** 520x68x360 studs (x -260..260, y -48..20, z 40..400). The Seabed and EdgeWalls span the whole water fill (x -802..802, z -1102..402).
- **Floor / Walls / Accent:** sand #E8D39A, rock #7D7F7A, grass #6FA84F. All SmoothPlastic, Anchored, CanTouch false.
- **Lighting:** none added.
- **Part count:** 30. **Voxel assets:** Boulder (to author). **Assets:** none.
- **Connections:**
  - The pier's south end (deck top 4, ends at z 244) meets BeachMain (top 4, front at z 244) flush. `BeachUnderPier` (top 3) sits under the deck joint.
  - Swimmers leave the water by ShoreStepWest1..3 and ShoreStepEast1..3 (1-stud risers).
  - The cove mouth opens to BuoyCourse at z 60, x -140..140 (water).
- **Key objects** (Size; y ranges from the bottom):

  | Part | Size (x,y,z) | Centre | Top Y | Extents |
  |---|---|---|---|---|
  | Seabed | (1600,4,1500) | (0,-50,-350) | -48 | x -800..800, z -1100..400; colour #E8D39A |
  | BeachMain | (280,52,156) | (0,-22,322) | 4 | x -140..140, z 244..400 |
  | BeachUnderPier | (24,51,6) | (0,-22.5,244) | 3 | x -12..12, z 241..247 (under the deck and inside BeachMain) |
  | BeachWest / BeachEast | (120,52,140) | (∓200,-22,330) | 4 | x ±(140..260), z 260..400 |
  | ShoreStepWest1 / East1 | (100,51,4) | (∓90,-22.5,242) | 3 | x ±(40..140), z 240..244 |
  | ShoreStepWest2 / East2 | (100,50,4) | (∓90,-23,238) | 2 | z 236..240 |
  | ShoreStepWest3 / East3 | (100,49,4) | (∓90,-23.5,234) | 1 | z 232..236 |
  | WestArmRock / EastArmRock | (120,64,200) | (∓200,-16,160) | 16 | x ±(140..260), z 60..260; rock |
  | WestArmGrass / EastArmGrass | (100,4,180) | (∓200,18,160) | 20 | x ±(150..250), z 70..250; grass |
  | WestArmTip / EastArmTip | (100,56,20) | (∓200,-20,50) | 8 | x ±(150..250), z 40..60; rock |
  | WestArmLedge / EastArmLedge | (8,50,152) | (∓136,-23,156) | 2 | x ±(132..140), z 80..232; rock (a voxel step at the waterline; it ends where ShoreStepWest3/East3 begin, so no two tops share a plane) |
  | EdgeWallNorth / EdgeWallSouth | (1600,200,2) | (0,52,-1101) / (0,52,401) | 152 | Transparency 1, CanCollide true; queryable, so raycasts and cannonballs stop on them (a world hit) |
  | EdgeWallWest / EdgeWallEast | (2,200,1500) | (∓801,52,-350) | 152 | as above |
  | Boulder1..6 (Boulder.json, union) | 6x4x6 | pivots (-110,4,262), (-95,4,300), (100,4,264), (120,4,320), (-200,20,120), (200,20,200) | base on the beach or grass | rock; accepted 1-stud collision rim at y 3..4 |
  | ShoreCamera | (1,1,1) | (0,40,380) | — | Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored; tag `CameraPoint`, ZoneName "Shore", FieldOfView 70, LookAt (0,4,244) |

- **Clearances:**
  - Nothing solid stands at z < 242 within |x| 13..37, the M1 berth ship lanes (rudders reach z 236).
  - M5 shrinks the shore steps to x ±(118..140), which clears the M5 lanes at |x| 43..67 and 93..117.
  - The Seabed top (-48) is far below the dropped anchor (y -13).
  - HarborBounds (x ±560, z -860..360, and z ≤ 160 beyond |x| 260) sits 240 studs inside the walls wherever there is open water behind it.
- **Character:** a warm sand beach closed in by stepped voxel cliffs.
- **Life:** ambient, the lighthouse beam sweeps over the east arm. Reactive, a swimmer can climb the shore steps anywhere along their 100-stud fronts.

### HarborCove [M1]  (Workspace.Map.HarborCove, a Folder)
- **Position:** Vector3(0, 4, 180) center.
- **Dimensions:** 280x40x240 studs (cove x -140..140, z 60..300). The Lighthouse child stands outside those extents, on EastArmGrass at x 175..185, y 20..45.
- **Floor / Walls / Accent:** pier planks #A8743F / #BB8651 / #95622D, pilings #5A3A22, hut walls #C99A62, roof #4F6D8A, iron #3A3F45, lamps #FFD27A (Neon). All come from the voxel models.
- **Lighting:**
  - 4 PointLights named `LampLight` (Range 20, Brightness 1.5, #FFD27A), one in each `LampPost<N>.Lamp` Part, at (-11,10,238), (11,10,238), (-11,10,124) and (11,10,124).
  - 1 SpotLight named `BeamLight` (Range 60, Angle 30, Brightness 3, #FFD27A) under `Lighthouse.LighthouseLamp.BeamAttachment`, at (180,38.5,80).
- **Part count:** 99 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, HarborSpawn 1, HarborCamera 1).
- **Voxel assets:** PierSection, Bollard, LampPost, HarbormasterHut, Lighthouse, Barrel, Crate. To author: Gangplank, BerthSign (see above). **Assets:** none.
- **Connections:**
  - The pier (x -12..12, z 100..244, top 4) meets the Shore at z 244 (see Connection Point).
  - The cove mouth leads to BuoyCourse at z 60.
  - Gangplanks lead onto ships through the 10-wide gangway gaps (ship-local z -5..5).
- **Key objects:**
  - **`Pier`** (Folder): `PierSection01..12`, as in the asset map.
    - Unions: `Deck` (Box collision, exactly 24x1x12, walkable), `PilingPort`, `PilingStarboard`.
    - Build Order step 3 box-checks every Deck and piling union.
  - **`Berth1..4`** (a Model each), each holding 7 BaseParts:
    - `ShipPivot`: Part 1x1x1, Transparency 1, CanCollide/CanQuery false. Orientation (0,0,0), so the bow points north.
    - `Bollard`: Part, the 2x2x1 core at y 4..6. **CanCollide false, CanQuery true.**
      - Tags `Berth` + `Interactable`; attributes `BerthIndex = N`, `InteractKind = "Board"`.
      - Child `BoardPrompt`: ActionText "Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false, attribute `OwnerOnly = true`.
    - `BollardTrim`: union, 3x3x3. **CanCollide true** (the post's collider).
      - The step-8 zone audit reports `Berth<N>.Bollard inside BollardTrim` under `buried`. This is by design (RequiresLineOfSight false). List it under VERIFICATION and move neither part.
    - `Gangplank`: Part, 6x1x8, top Y 5.0, CanCollide true. Tag `Gangplank` with `BerthIndex = N`; CollisionGroup `Gangplanks`.
    - `GangplankTrim`: union. CanCollide, CanQuery and CanTouch false; CollisionGroup `Gangplanks`.
    - `BerthSign`: Model.
      - `Board` (Part, CanCollide false, CanQuery false: decor) holds the SurfaceGui `BerthGui`, which faces the pier centreline (Face Right on Berth1/3, Face Left on Berth2/4). `BerthGui` holds the TextLabel `BerthLabel`, which shows the berth numeral in big type. The world-builder sets its Text in Edit; no client or player writes it.
      - `Post` (Part, CanCollide false, CanQuery false: decor).

    | Berth | ShipPivot | Bollard pivot | Gangplank pivot (walk x range) | BerthSign pivot |
    |---|---|---|---|---|
    | 1 | (-25,0,200) | (-10,4,192) | (-11.5,4,200) (x -14.5..-8.5) | (-11,4,208) |
    | 2 | (25,0,200) | (10,4,192) | (11.5,4,200) (x 8.5..14.5) | (11,4,208) |
    | 3 | (-25,0,110) | (-10,4,102) | (-11.5,4,110) (x -14.5..-8.5) | (-11,4,118) |
    | 4 | (25,0,110) | (10,4,102) | (11.5,4,110) (x 8.5..14.5) | (11,4,118) |

    - **Gangplank fit.**
      - The plank overlaps the pier deck by 3.5 studs.
      - Its outer end stops at x ±14.5, 0.5 stud short of the hull line (the ship hull spans x ±15..±35). The step-over gap is 0.5 stud at the same Y 5.
      - It passes over the pier-side ladder (top Y 4).
      - A ship leaving Berth1/2 clears Berth3/4's plank and trim by 0.5 stud.
    - **Step.** Walking from the pier onto the plank is a 1-stud step up.
    - **Clearance.** The trim stays clear of the Bollard (z ≤ 193.5) and the BerthSign (z ≥ 206).
    - **Ship footprint.** Each ship occupies |x| 13..37 (hull, anchor and ladders). Bowsprit tip to rudder runs z −43..+36 around its pivot. The pier-side ladder sits 1 stud off the pilings.
  - **`LampPost1..4`**: see the asset map. The lamp centre is at Y 10.0, 6.0 above the pier top.
  - **`HarbormasterHut`** (Model at (-60,4,290)):
    - `Floor`: union, walkable, exactly 16x1x12, top Y 5 (box-checked).
    - `Walls` and `Roof`: unions, each CanCollide false and CanQuery false.
    - `Counter`: Part at world x -56..-55, y 5..8, z 286..294 (centre (-55.5,6.5,290)), CanCollide true. The M3 `ShipwrightPrompt` is parented here.
    - `Sign`: Part at world x -52..-51, y 14..17, z 286..294, with an optional SurfaceGui `SignGui` holding the TextLabel `SignLabel` (Text "SHIPWRIGHT", set in Edit by the world-builder; no client or player writes it).
    - 3 invisible colliders (Transparency 1, CanCollide true; queryable). They cover the Walls union's inner layer and the sills and shutters 1 stud outside it (world y 8..12):
      - `HutColliderBack` (2,10,14) at (-68,10,290): x -69..-67, z 283..297;
      - `HutColliderSouth` (16,10,2) at (-60,10,284): x -68..-52, z 283..285;
      - `HutColliderNorth` (16,10,2) at (-60,10,296): x -68..-52, z 295..297.
    - The Counter closes the open +X front, leaving 1-stud gaps at each side (z 285..286 and 294..295), so players stand outside at x -55..-51.
  - **`Lighthouse`** (Model at (180,20,80), Persistent), on EastArmGrass:
    - `Tower`: union, collides.
    - `Gallery`, `LampFrame` and `Roof`: unions, each CanCollide false and CanQuery false (decoration). None qualifies for the zone audit's `phantomSlab` list, which needs a thinnest axis of 2 or less: Gallery is 10x3x10, LampFrame 6x3x6 and Roof 6x5x6.
    - `LighthouseLamp`: Part, 4x3x4, Neon. It holds `BeamAttachment` at its centre, which holds the SpotLight `BeamLight` (Face Front).
    - No access: there are no stairs, the door is painted on, and the gallery (1 stud wide at the corners) is not walkable.
  - **`Decor`** (Folder), each item a union:
    - `Barrel1` (-9,4,242), `Crate1` (9,4,242)
    - `Barrel4` (-9,4,160), `Crate4` (9,4,160)
    - `Barrel2` (-47,4,283), `Crate2` (-47,4,297)
    - `Barrel3` (-73,4,286), `Crate3` (-73,4,294)
    - All keep a 6-stud clear circle around HarborSpawn.
  - **`HarborSpawn`**: see below.
  - **`HarborCamera`**: Part (1,1,1) at (0,30,262), Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored. Tag `CameraPoint`, ZoneName "HarborCove", FieldOfView 70, LookAt (0,4,180).
- **Character:** a sunny voxel toy harbor where the obvious path is the pier toward your own ship.
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, your berth's BoardPrompt and the arrow over your ship appear only for you.

### BuoyCourse [M1]  (Workspace.Map.BuoyCourse, a Folder)
- **Position:** Vector3(0, 0, -300) center. **Dimensions:** 240x30x640 studs (x -120..120, z 20..-620).
- **Materials:** buoy floats #E8483B / #F5F5F5 (BuoyRight uses variant `White`), lamps Neon (coloured on the client), flags #2E6FB5.
- **Lighting:** none added.
- **Part count:** 27. **Voxel assets:** Buoy; to author: FinishFlag. **Assets:** none.
- **Connections:** the cove mouth at z 60 (open water, 280 wide) leads to Gate1 at z 0.
- **Key objects.** `Gate1`, `Gate2`, `Gate3` and `FinishGate` are each a Model containing:
  - `BuoyLeft` and `BuoyRight`: Models with `ModelStreamingMode Atomic`, tag `Buoy`, attribute `GateIndex`. Each holds:
    - `Float`: union, a 5x6.5x5 box at y -3..3.5, collides.
    - `Lamp`: Part, a 2-stud Neon cube at y 3.5..5.5 (recoloured through `VoxelParts.setColor`).
  - `GateTrigger`: Part (100,30,16) at the gate centre.
    - Transparency 1, CanCollide/CanTouch/CanQuery false, Anchored.
    - Tag `CourseGate` (attributes `GateIndex`, `IsFinish`), plus `Checkpoint` (Gates 1-3) or `Goal` (FinishGate).
  - FinishGate only: `FlagLeft` and `FlagRight` (Models, Atomic).
    - Each holds `Pole`, `Flag` and `Cap` Parts, all CanCollide false and CanQuery false. They are decor (the buoys mark the gate), so a ship sailing unattended through the flag line never pins itself on a pole.
    - `Flag` holds only the Attachment `BurstAttachment`, at its centre. ShipVisuals creates the ParticleEmitter `Burst` under it at the finish (D6).

  | Gate | Trigger center | Buoy pivots (y 0) |
  |---|---|---|
  | Gate1 | (0,10,0) | (-50,0,0) / (50,0,0) |
  | Gate2 | (-60,10,-200) | (-110,0,-200) / (-10,0,-200) |
  | Gate3 | (40,10,-400) | (-10,0,-400) / (90,0,-400) |
  | FinishGate | (0,10,-600) | (-50,0,-600) / (50,0,-600); flags at (∓56,0,-600) |

  - Each leg is within 27° of north (-16.7°, +26.6° and -11.3°). The heading changes by 43° at Gate2 and 38° at Gate3; at full rudder and half sail that takes about 95 studs of arc.
  - The gates are 100 wide and 200 apart.
  - `CourseCamera`: Part (1,1,1) at (0,60,40), Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored. Tag `CameraPoint`, ZoneName "BuoyCourse", FieldOfView 80, LookAt (0,0,-300).
- **Character:** a friendly voxel slalom out to sea.
- **Life:** ambient, the buoys bob. Reactive, the next gate's lamps glow amber and passed gates go green (per player, client-side), and the flags burst at the finish.

### Ship template: Sloop [M1]  (ServerStorage.ShipTemplates.Sloop; runtime Workspace.Ships.Ship_<UserId>)
- **Position:** built at pivot `CFrame.new(300,0,0)` in `Workspace.TemplateBuild`, in open water, with everything Anchored. It is then moved to `ServerStorage.ShipTemplates`.
- **Dimensions:** 22 (x, yard -11..11) x 57 (y -13..44) x 79 (z -43..36). The hull is 20 x 9 x 64, and the bow is at local -Z.
- **Frame:** local origin = HullRoot = waterline midship. Main deck top Y 5, quarterdeck top Y 8.
- **Part count:** 158 BaseParts = 210 voxel boxes − 57 saved by the 7 unions + 5 functional parts. There are 157 RootWelds.
- **Floor / Walls / Accent:** decks #A8743F/#BB8651/#95622D, hull #6B3F22, rails #5A3A22, sails #F2EBDD, stripe and flag #2E6FB5, lanterns #FFD27A Neon (the voxel model's palette).
- **Lighting:** the PointLight `LanternLight` in `SternLantern` (Range 16, Brightness 1.5, #FFD27A). BowLantern is Neon only.
- **Voxel asset:** Sloop.json. **Assets:** none. 0 generated meshes.
- **Named parts** (local bounds from the asset table; CollisionGroup `Ships` and CanTouch false on every BasePart):
  - **Models kept in parts mode.** Each gets `PrimaryPart` = its first BasePart, so `GetPivot()` follows the sailing ship.
    - `HullBody`: 78 parts, x -10..10, y -4..5, z -32..32. The walkable deck layer. Density goes here only.
    - `Rails`: 40 parts, y 5..8, z -31..18, gangway gaps at z -5..5.
    - `QuarterdeckRails`: 10 parts, y 8..11. Solid front blocks at x -10..-4 and 4..10, z 18..19, leave the ramp opening at x -4..4.
    - `QuarterdeckRamp`: 3 steps with tops 6/7/8, x -4..4, z 12..18.
  - **Unions** (selective-union snippet; Box collision):
    - `Quarterdeck`: exactly 20x3x14 at y 5..8, z 18..32 (box-checked in step 4.7). Walkable. Props `{CanTouch=false}`.
    - `Capstan`: x -2..2, y 5..7, z -14..-10. Props `{CanTouch=false}`.
    - `Bowsprit`, `Figurehead` (voxel gull) and `HelmWheel`: props `{CanCollide=false, CanQuery=false, CanTouch=false}`.
    - `AnchorRaised`: x -11..-10, y 0..7, z -19..-14. Props `{CanCollide=false, CanQuery=false, CanTouch=false, Massless=true, Transparency=1}`.
    - `AnchorDropped`: y -13..-6. The same props, but with `Transparency=0`.
  - **Single Parts:**
    - `HullStripePort` / `HullStripeStarboard`: x ∓(9..10), y 2..4, z -16..32. Recoloured by LoadoutService [M3].
    - `Keel`: 2 wide, y -6..-4.
    - `MainMast`: x -1..1, y 5..41, z -3..-1.
    - `MainYard`.
    - Sails, all CanCollide/CanQuery false and Massless: `SailFull` y 12..37, `SailHalf` y 25..37, `SailFurled` y 35..37.
    - `MastFlag`: (2,3,5), y 41..44, z -3..2, flies aft.
    - `HelmPedestal`: x -1..1, y 8..11, z 26..28. **CanCollide true, CanQuery true.** Tag `Interactable` (InteractKind "Helm"). Child `HelmPrompt`: ActionText "Take helm", E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false, attribute `OwnerOnly = true`.
    - `RudderBlade`: y -5..2, z 32..36.
    - `AnchorRope`: CanCollide/CanQuery false, Massless.
    - `SternLantern` (holds `LanternLight`), `BowLantern`.
    - `NamePlate`: x -4..4, y 2..4, z 32..33. It holds the SurfaceGui `NameGui` (Face Back) with `NameLabel`.
- **Functional parts** (world-builder, not voxel; all `Material = SmoothPlastic`):
  - `HullRoot`: (2,2,2) at (0,0,0). Transparency 1, CanCollide/CanQuery/CanTouch false, RootPriority 127. Attachments:
    - `DriveAttachment` (0,0,0)
    - `BoardPoint` (0,8.5,5)
    - `WakeAttachment` (0,0,37), just aft of the rudder. It is an Attachment only; ShipVisuals creates the ParticleEmitter `Wake` under it (D6).
  - `AboardVolume`: (20,16,64) at (0,13,0). Transparency 1, CanCollide/CanTouch/CanQuery false, Massless.
  - `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), facing -Z. Transparency 1, CanTouch false, Massless.
  - `LadderPort` / `LadderStarboard`: TrussPart (2,10,2) at (∓11,-1,0), spanning y -6..4.
    - Colour #5A3A22, **CanCollide true**, CanQuery true, CanTouch false, Massless.
    - Tag `Interactable` (InteractKind "Climb").
    - Child `ClimbPrompt`: ActionText "Climb aboard", E, HoldDuration 0.3, MaxActivationDistance 8, RequiresLineOfSight false, attribute `OwnerOnly = true` (spawnFor sets it false in OpenSea).
- **Spawn-state visuals stored in the template:** SailFurled Transparency 0, SailFull 1, SailHalf 1; AnchorDropped 0, AnchorRope 0, AnchorRaised 1. This matches `SailNotch 0` and `AnchorDown true`.
- **Welds:**
  - Every BasePart except HullRoot has a WeldConstraint `RootWeld` (Part0 HullRoot, Part1 the part), **parented to its Part1**. There are 157 in all. Destroying a part removes its weld, so the invariant RootWelds = BaseParts − 1 − (Motor6D Part1s) holds on live ships.
  - A Motor6D Part1 never gets a RootWeld. There are none in M1; M2 adds the 4 Barrels.
  - The template is stored Anchored, and ShipRegistry unanchors it after `PivotTo`.
- **Connections:** the gangway gaps (local z -5..5, 10 wide) meet the berth gangplanks at local z 0. The ladders sit in the gaps under the deck edge.
- **Character:** a chunky voxel toy sloop, readable from 100 studs.
- **Life:** ambient, the rocking roll and the stern wake. Reactive, the sails and anchor swap with your commands, and the lanterns glow.

Later zones (layout fixed now; interiors belong to their TYPE C):
- **SparringWaters [M2]:** no parts. The AI route is in `Content.AiRoutes` (x -300..-150, z -200..-650). The template gains:
  - 4 cannons: `CannonPort1` (-8,5,-9), `CannonPort2` (-8,5,9), `CannonStarboard1` (8,5,-9), `CannonStarboard2` (8,5,9).
    - Port cannons are rotated `CFrame.Angles(0, math.pi/2, 0)` and starboard cannons `CFrame.Angles(0, -math.pi/2, 0)`, so the barrel's -Z faces outboard.
    - Each is a Model with Carriage, Barrel (+ Muzzle Attachment), AimMotor (trunnion recipe under CannonService), CannonSeat, and CannonPrompt on CannonSeat.
  - 6 `HoleSlot` Attachments on HullRoot, at (±10.25,1,-12), (±10.25,1,4) and (±10.25,1,20).
  - `BubblesAttachment` on HullRoot at (0,0,0). It is an Attachment only, with no emitter (ShipVisuals creates `Bubbles`, D6).
  - A `BailHatch` Part with `BailPrompt`.
  - The Rails gun ports split 4 R boxes (+4).
  - Parts: +17 BaseParts per ship: 12 cannon parts + BailHatch + 4 Rails boxes. The template becomes 175. RootWelds = BaseParts − 1 − 4 (the Barrels ride on AimMotor).
- **HarborCove additions [M3]:** `FigureheadDisplay` (a Model) holding a `FigureheadPlinth` pivoted at `CFrame.new(-47,4,305)` (plinth top Y 7, x -54..-40, z 302..308).
  - `Plinth` holds the `ShipwrightPrompt`.
  - Three display figureheads (Gull, Dolphin, Turtle): clone each `ServerStorage.ShipParts.Figureheads.<Id>` **Model** and call `PivotTo` on the Model (never on the bare union) at `CFrame.new(-47 + dx, 5, 339.5)` for dx = -5, 0, 5.
    - The Model's WorldPivot is the Sloop frame, so the figurehead (Sloop-frame y 2..7, z -37..-32) lands at y 7..12, z 302.5..307.5 on the plinth.
    - They face -Z, toward the pier, and stay anchored.
  - Total: +5 parts.
- **ShipParts [M3]** (ServerStorage):
  - `Figureheads.Gull` is cloned from the template's `Figurehead` union. Every `WeldConstraint` and `JointInstance` descendant is destroyed, because the cloned RootWeld would still point at the template's HullRoot. The union is then wrapped in a Model whose `WorldPivot` is the template HullRoot CFrame.
  - Dolphin, Turtle and the `FlagEmblems` Star and Wave are built from their JSONs in the Sloop frame at the template build pivot, unioned, and wrapped the same way.
- **HarborCove additions [M4]:** the Harbor `BankZone` Part (100,40,160) at (0,10,170), Transparency 1, non-colliding, tags `BankZone` and `SafeZone`. +1 part.
- **Template additions [M4]:** +4 per ship; the template becomes 179.
  - `HoldHatch` (Part; StowPrompt and BankPrompt, both `OwnerOnly = true`);
  - `HatchCoaming` (union, box-checked);
  - `RackBase` (Part holding `Slot1..6` and `StealPrompt`);
  - `RackFrame` (non-colliding union).
- **Template additions [M3]:** the flag emblem adds +1 per ship when equipped. It is adopted at spawn, not stored in the template, and is budgeted for every player ship (180 at runtime).
- **LootModels [M4]:** ChestSmall, ChestCaptain and ChestGilded are built in union mode in a temporary Workspace folder, then moved to `ServerStorage.LootModels`.
  - Each has a `Base` union and a `Lid` union. Both must be real unions: a fallback is rebuilt, never shipped.
  - Hinge (the back top edge of the base, at +Z; the lock is at -Z). Set this before setting `PrimaryPart`:
    - `local origin = chest:GetPivot()`. The VoxelBuilder root pivot is the model origin, the centre of the base bottom.
    - `local hinge = origin * CFrame.new(0, 1, hz) * CFrame.Angles(0, math.rad(90), 0)`, with hz = 0.75 (Small), 1 (Captain) or 1.25 (Gilded). The rotation lays the joint's Z axis along the model X axis, which is the hinge edge.
    - `LidMotor` (Motor6D, parented to Base, Part0 Base, Part1 Lid): `C0 = Base.CFrame:ToObjectSpace(hinge)`, `C1 = Lid.CFrame:ToObjectSpace(hinge)`. These are relative, so they survive cloning. Never use model-local numbers directly, because a union's CFrame is its bounds centre.
    - `Lid.PivotOffset = Lid.CFrame:ToObjectSpace(hinge)`, for anchored display chests.
    - `Base.PivotOffset = Base.CFrame:ToObjectSpace(origin)`, then `chest.PrimaryPart = Base`. GetPivot then stays at the model origin (the base-bottom centre) and follows the chest.
  - Stored state: `Base` Anchored; `Lid` unanchored and Massless (it rides LidMotor). Pickup unanchors Base before the carry weld (CargoService).
  - Studio check at build time: tween C0 by `Bank.LidOpenDeg`. If the lid swings into the base, negate the Balance default.
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, all tiers centred on x -380, z -760):
  - `IsleTier1..3`: 12 Parts, 4 per tier. Every one is an axis-aligned box (Orientation (0,0,0)) with integer extents, from Y -48. The rounded outline is a 4-box staircase: a plus shape (A, B) plus two stepped rectangles (C, D). Every box is centred on the tier centre.

    | Tier | Top Y, colour | A (x × z half-extents) | B | C | D | Size Y, centre Y |
    |---|---|---|---|---|---|---|
    | IsleTier1 | 2, sand #E8D39A | ±70 × ±20 | ±20 × ±70 | ±60 × ±40 | ±40 × ±60 | 50, -23 |
    | IsleTier2 | 4, sand #E8D39A | ±57 × ±16 | ±16 × ±57 | ±48 × ±33 | ±33 × ±48 | 52, -22 |
    | IsleTier3 | 6, grass #6FA84F | ±47 × ±13 | ±13 × ±47 | ±40 × ±27 | ±27 × ±40 | 54, -21 |

    - Boxes of one tier share a top colour, so their coplanar overlap does not show.
    - IsleTier2's +Z edge (box B) is exactly z -703, and IsleTier3's +Z edge is z -713.
  - `LandingJetty`: 3 JettySections at (-380,0,-698), (-380,0,-688) and (-380,0,-678). The deck spans x -384..-376, z -703..-673, top Y 4, flush with IsleTier2. 9 parts.
  - `IsleUnderJetty`: (8,51,6) at (-380,-22.5,-703): x -384..-376, z -706..-700, top Y 3. It sits under the jetty's first 3 studs and inside IsleTier2, like BeachUnderPier. 1 part.
  - `IsleStep`: (8,53,6) at (-380,-21.5,-710): x -384..-376, z -713..-707, top Y 5, sand. It is a 1-stud route from the jetty and Tier2 (Y 4) up to Tier3 (Y 6), where every ChestSpawn sits. 1 part.
  - 6 PalmTrees (12 parts) and 4 Boulders (4 parts), on IsleTier2/3. Their positions are set by the M4 TYPE C: at least 6 studs from any ChestSpawn, and off the jetty line x -384..-376.
  - 8 `ChestSpawn` Parts: (2,1,2), Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored, SmoothPlastic. Centre Y 6.5 at (-380+dx, 6.5, -760+dz) for (dx,dz) in {(±30,0), (0,±30), (±21,±21)}. TreasureSpawner puts each chest's base on Y 6.
  - `IsleCamera`: Part (1,1,1) at (-380,40,-640), tag `CameraPoint`, ZoneName "TreasureIsle", FieldOfView 70, LookAt (-380,6,-760). 1 part.
  - Total: 48 parts.
- **OpenSea [M5]** (Workspace.Map.OpenSea, a Folder):
  - The water fill enlarges to x -2000..2000, z -3000..400. The Seabed becomes 4 tiles (+3) and the EdgeWalls become 8 (+4), all under 2048 studs per axis. `World.OpenSeaBounds` sits 200 studs inside the walls on the west, east and north. On the south it uses the HarborBounds cap: z 160 beyond |x| 260, 240 studs from the wall at z 400.
  - `OutpostEast` (1200,4,-1600) and `OutpostWest` (-1200,4,-2200), 50 parts each:
    - 4 PierSections (12);
    - 2 Bollards (4): mooring decor only, with no `Berth` tag and no ShipPivot. Ships never spawn at outposts; they bank while anchored inside the BankZone.
    - a HarbormasterHut (8), whose Counter is the shipwright stall;
    - 8 land tier boxes, using the IsleTier recipe (tops 2/4, flush with the pier deck);
    - 4 LampPosts (12);
    - a BankZone Part and a SafeZone Part (2);
    - 4 decor unions.
  - `IsleNorth` (0,4,-2600) and `IsleEast` (900,4,-900), 27 parts each:
    - the 12-box tier recipe with **tops 1/2/3** (Size Y 49/50/51, centre Y -23.5/-23/-22.5), so a swimmer walks up 1-stud risers from the water;
    - 3 palms (6), 3 boulders, 6 ChestSpawn (centre Y 3.5).
  - `OpenSeaCamera`: Part (1,1,1) at (0,300,-1200), tag `CameraPoint`, ZoneName "OpenSea", FieldOfView 90, LookAt (0,0,-1800). 1 part.
  - HarborCove gains two mirrored piers, each built like Pier1. Their gangplanks sit 0.5 stud toward the pier, like Berth1-4:
    - `Pier2` (deck x 68..92, z 172..244): 6 PierSections at pivots (80,0,178+12k), k 0..5 (18 parts).
      - `Berth5`: ShipPivot (55,0,200), lane x 43..67. Bollard (70,4,192), gangplank (68.5,4,200) with walk x 65.5..71.5, sign (69,4,208) Face Right.
      - `Berth6`: ShipPivot (105,0,200), lane x 93..117. Bollard (90,4,192), gangplank (91.5,4,200) with walk x 88.5..94.5, sign (91,4,208) Face Left.
      - 7 parts per berth (14). LampPost5/6 at (69,4,238) and (91,4,238) (6). `BeachUnderPier2` at x 68..92, z 241..247, top 3 (1).
    - `Pier3` (deck x -92..-68): 6 PierSections at pivots (-80,0,178+12k) (18 parts).
      - `Berth7`: ShipPivot (-55,0,200), lane x -67..-43. Bollard (-70,4,192), gangplank (-68.5,4,200) with walk x -71.5..-65.5, sign (-69,4,208) Face Left.
      - `Berth8`: ShipPivot (-105,0,200), lane x -117..-93. Bollard (-90,4,192), gangplank (-91.5,4,200) with walk x -94.5..-88.5, sign (-91,4,208) Face Right.
      - 14 berth parts. LampPost7/8 at (-69,4,238) and (-91,4,238) (6). `BeachUnderPier3` at x -92..-68 (1).
    - Berth5..8 are Models directly under `Workspace.Map.HarborCove`, like Berth1..4.
  - ShoreStepWest1..3 and ShoreStepEast1..3 shrink to x ±(118..140), which clears the new lanes (0 parts).
  - The BankZone widens to (260,40,160) at (0,10,170), covering x -130..130 and Berth1-8.
  - `Balance.World.BerthCount` becomes 8, and `World.BerthOrder` becomes {1, 2, 5, 6, 7, 8, 3, 4}.
- **ShopStall [M6]:** ShopStall.json at pivot (40,4,290) on BeachMain, 5 parts (StallFloor box-checked; `StallGui` on StallSign).

### HarborSpawn
`Workspace.Map.HarborCove.HarborSpawn` (a SpawnLocation) at Vector3(0, 4.5, 232), on the PierSection11/12 joint (both tops Y 4).
- Size (6,1,6), `Neutral = true`, `Duration = 0`, colour #95622D, SmoothPlastic, no decal.
- **Orientation (0,0,0).** The default LookVector points -Z, so the player faces north up the pier. Berths 1 and 2 are about 32 studs ahead, to the left and right, and the owned ship carries the arrow marker.
- Verify `dot(spawn.CFrame.LookVector, (Berth1.ShipPivot.Position - spawn.Position).Unit) > 0.7` (expected 0.78).
- It is the only SpawnLocation in Workspace.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Berth [M1] | Part (Berth<N>.Bollard, the flattened core; CanCollide false) | HarborCove | 4 (+4 at M5: Berth5-6 on Pier2, Berth7-8 on Pier3; outpost bollards are never tagged) | BerthIndex: number = 1..4 (5..8 at M5) | berth assignment, BoardPrompt | world-builder |
| Gangplank [M1] | Part (Berth<N>.Gangplank) | HarborCove | 4 (+4 at M5) | BerthIndex: number = 1..4 (5..8 at M5) | collision-group check | world-builder |
| CourseGate [M1] | Part (GateTrigger) | BuoyCourse | 4 | GateIndex: number = 1..4; IsFinish: boolean = false (true on FinishGate) | gate boxes | world-builder |
| Checkpoint [M1] | Part (GateTrigger) | BuoyCourse | 3 (Gate1-3) | — | GameStateBridge markers() | world-builder |
| Goal [M1] | Part (FinishGate.GateTrigger) | BuoyCourse | 1 | — | markers() | world-builder |
| Buoy [M1] | Model (BuoyLeft/BuoyRight: Float union + Lamp Part) | BuoyCourse | 8 | GateIndex: number | client bob and lamp colour | world-builder |
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+4 at M5; +3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
| CameraPoint [M1] | Part (ShoreCamera, HarborCamera, CourseCamera; IsleCamera [M4]; OpenSeaCamera [M5]) | Shore, HarborCove, BuoyCourse (+TreasureIsle M4, +OpenSea M5) | 3 (+1 at M4, +1 at M5) | ZoneName: string = the zone name; FieldOfView: number (per zone block); LookAt: Vector3 (per zone block) | world-builder visual check and screen_capture framing | world-builder |
| Ship [M1] | Model (`Ship_<UserId>`; `Ai_<n>` on AI ships [M2]) | Workspace.Ships (runtime) | 0 in Edit; 1 per player, plus up to `Ai.MaxShips` AI ships [M2] | OwnerUserId: number (0 on AI ships); ShipId: string = "Ship_<UserId>" ("Ai_<n>" on AI ships, n = 1..Ai.MaxShips); BerthIndex: number (0 on AI ships); SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number (to the next gate; before Gate1, while HullRoot z > Course.LaneExitZ, to the lane-exit aim point (berth x, 0, Course.LaneExitZ − Course.LaneExitLeadStuds)); NextGateRelDeg: number; Sinking: boolean = false [M2] | all ship lookups, VoxelParts.shipOf | ShipRegistry (Sinking: HullService) |
| AiShip [M2] | Model | Workspace.Ships | 1 (M2); up to Ai.MaxShips = 2 (M5) | Route: string = "Sparring" | AI | AiShipService |
| ChestSpawn [M4] | Part | TreasureIsle (+isles M5) | 8 (+12) | — | chest points | world-builder |
| BankZone [M4] | Part | HarborCove (+Outposts M5) | 1 (+2) | — | banking area | world-builder |
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |

Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt and BankPrompt [M4]. It is never set on StealPrompt, PickupPrompt or ShipwrightPrompt.

## UI Brief
```
ShipHud (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true)          [M1]
  TutorialPanel   Frame  Pos (0.30,0.02) Size (0.40,0.09)  StepIcon, StepText, StepCounter (TextLabels)
  CompassBar      Frame  Pos (0.35,0.12) Size (0.30,0.05)  HeadingLabel, GateArrow (TextLabel "▲", Rotation = NextGateRelDeg), SpeedLabel
  Toast           TextLabel Pos (0.30,0.19) Size (0.40,0.06)
  ReturnButton    TextButton Pos (0.02,0.12) Size (0.16,0.12)  "⤴ Ship"
  ActionButton    TextButton Pos (0.41,0.62) Size (0.18,0.13)  text = prompt.ActionText
  HelmPanel       Frame Pos (0,0) Size (1,1) BackgroundTransparency 1, Visible false
    SailColumn    Frame Pos (0.02,0.20) Size (0.11,0.42)
      SailUpButton   (1,0.36) at (0,0)      SailGauge (1,0.20) at (0,0.40) with Pip0..Pip2     SailDownButton (1,0.36) at (0,0.64)
    RudderRow     Frame Pos (0.27,0.78) Size (0.46,0.18)
      RudderGauge (1,0.25) at (0,0) with PipL2, PipL1, PipC, PipR1, PipR2
      RudderLeftButton (0.30,0.70) at (0,0.30)  RudderCenterButton (0.30,0.70) at (0.35,0.30)  RudderRightButton (0.30,0.70) at (0.70,0.30)
    AnchorButton     Pos (0.86,0.28) Size (0.12,0.13)
    LeaveHelmButton  Pos (0.86,0.44) Size (0.12,0.12)
  HudController   LocalScript
```
- **luau-scripter wires:** creates every instance above at these Scale sizes, sets the glyphs (▲▼ ◀ ● ▶ ⚓ ⤵), and handles visibility, attributes, remotes and the `OwnerOnly` prompt filter as described under HudController.
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, palette colours, and one `UIAnimations` LocalScript (step-done pulse, gate-passed toast slide). The voxel rules apply to the world, not the UI.
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **Text input:** there is no TextBox anywhere.
  - ShipwrightGui [M3], CrewGui [M5] (a player list) and ShopGui [M6] are pick-from-list.
  - The world SurfaceGuis (`NamePlate.NameGui`, `BerthSign.Board.BerthGui`, the hut `Sign.SignGui`, and `StallGui` [M6]) show only text the server sets.

## Signature Moments
1. **First sail.**
   - Trigger: the first `SailNotch` change from 0 to 1.
   - What happens: the furled voxel bundle at the yard gives way to the half sail (SailHalf); SailFull appears at notch 2. The stern wake starts, and the speed readout climbs over about 4 s.
   - Aftermath: the player knows the ship obeys.
   - Built by: ShipVisuals (scripter; it also creates the `Wake` emitter, D6), the SailFurled/SailHalf/SailFull Parts (world-builder), and a HUD pulse (ui-designer).
2. **Buoy line.**
   - Trigger: the hull enters the next GateTrigger while you are aboard.
   - What happens: the buoy Lamp cubes flip from amber to green, and a toast shows "Gate 2/4". At the finish, `FlagLeft.Flag` and `FlagRight.Flag` burst (`Ui.FinishBurstCount` particles, client, 2 s), and the tutorial reaches 8/8.
   - Built by: CourseService and ShipVisuals (scripter), the buoys and flags (world-builder), and the toast (ui-designer).
3. **The raid [M5].**
   - Trigger: a 2 s StealPrompt hold at the victim's RackBase.
   - What happens: a voxel chest leaves the rack and rides on the thief's shoulder with a glow. The victim sees a red revenge marker for 3 min. A splash knocks the chest into the sea, where it bobs with a beacon.
   - Built by: StealService and CargoService (scripter), and the chest models (voxel, world-builder).

## Connection Point
- **From:** Workspace.Map.HarborCove.Pier.PierSection12. Its Deck union spans x -12..12, z 232..244, top Y 4.
- **To:** Workspace.Map.Shore.BeachMain, front face at z 244, top Y 4. The joint is flush, with no step.
- **Mechanism:** walking. `Shore.BeachUnderPier` (x -12..12, z 241..247, top Y 3) sits under the deck's last 3 studs and inside BeachMain. Nothing can fall through the seam, and no two tops share a plane.
- **Trigger:** none.
- **Spawn:** `HarborCove.HarborSpawn` (0,4.5,232) stands on the PierSection11/12 joint, 12 studs north of this joint, facing north up the pier.
- **Secondary exits:**
  - From the water onto `ShoreStepWest1..3` / `ShoreStepEast1..3`: tops 1, 2 and 3 above the surface, at z 232..244 along x ±(40..140).
  - Ships leave the cove mouth at z 60 (x -140..140) and head for BuoyCourse Gate1 at z 0.

## Script Modifications
Nothing is built yet, so "CURRENTLY" means the cycle-2 design.

- **VoxelParts (new) [M1].**
  - CHANGE: see Scripts Detail.
  - READS: CollectionService.
  - EDGE CASES:
    - A union that fell back is a Model.
    - A named part missing from a streamed-in ship returns `{}`; callers `WaitForChild` first.
    - `pivotOf` on a Model without a PrimaryPart uses its bounding box, never a stale WorldPivot.
    - `shipOf(nil)` returns nil (a standing player's SeatPart).
    - `setColor` on a union errors by design.
    - Character not loaded: callers run the BoardingService guard before passing a character part.
  - INTERACTION: every script that touches ship or world voxel parts.
- **Main.**
  - CURRENTLY: registered `Ships` and `Gangplanks` and set them non-colliding.
  - CHANGE: also sets `Ships` non-colliding with `Ships`, asserts VoxelParts, and creates `Workspace.Loot` [M4].
  - EDGE CASES: PlayerAdded fires before CharacterAdded, so every service guards a missing character.
- **ShipRegistry.**
  - CURRENTLY:
    - step 6 set `HullBody.CustomPhysicalProperties`;
    - step 10 unanchored "all parts";
    - `getShipFromPart` walked ancestors;
    - the streaming mode was set after parenting;
    - berths filled lowest first.
  - CHANGE:
    - The 12-step spawnFor in Scripts Detail: density on HullBody's BaseParts; Massless and CanTouch on the rest; streaming mode before parenting; unanchor all; assert; then SetNetworkOwner.
    - Step 1 takes the first free berth in `World.BerthOrder`. The OpenSea cap counts only ships with `OwnerUserId ~= 0`.
    - Step 3 sets `OwnerOnly` on the ClimbPrompts by ServerMode. Step 4 writes `NamePlate.NameGui.NameLabel`.
    - The init check reads `World.BerthCount` and `#World.BerthOrder`.
    - `getShipFromPart = VoxelParts.shipOf`.
    - New `adoptPart` (RootWeld parented to Part1; never on a Motor6D Part1) and `spawnAi` [M2]. spawnAi skips steps 1, 4 and 7 and names the clone and its ShipId `Ai_<n>` (n = 1..`Ai.MaxShips`). It uses `OwnerUserId = 0` and `BerthIndex = 0`, starts on the route's first waypoint, and is capped by `Ai.MaxShips`.
    - New `releasePart` [M4].
  - READS: Balance.Ship.HullDensity, Balance.World.BerthCount, Balance.World.BerthOrder, Balance.Server.OpenSeaMaxShips [M5], Balance.Ai.MaxShips [M2], Content.AiRoutes [M2], VoxelParts, the Berth tag on Parts, the ReplicatedStorage attribute ServerMode.
  - EDGE CASES:
    - A nested Anchored Part: the assert destroys the ship and frees the berth.
    - A missing flattened Bollard: the init warning.
    - A live-ship adopt re-asserts network ownership.
    - A released chest leaves no orphan weld, because every RootWeld lives on its Part1.
    - The player leaves: `CargoService.clear` releases rack cargo before `despawn`.
  - INTERACTION: ShipController, BoardingService, HelmService, CourseService, LoadoutService [M3], HullService [M2], CargoService [M4], StealService [M5].
- **ShipController.**
  - CURRENTLY: StopWhenEmpty applied to every ship.
  - CHANGE: StopWhenEmpty applies only when `OwnerUserId ~= 0`; AiShipService stops AI ships. `attach(ship, headingRad)` takes the start heading. The HoldForceY rationale is now 5x.
  - READS: Balance.Ship.*, Balance.World.*.
  - EDGE CASES:
    - AssemblyMass should read about 5,190. A value near 7,300 means the density or Massless loop missed parts.
    - An owner with no character yet: countAboard returns 0 while the ship is still anchored, which is harmless.
  - INTERACTION: AiShipService [M2].
- **BoardingService.**
  - CURRENTLY: `Berth.Bollard.BoardPrompt` on a cylinder; BoardPoint at (0,8.5,0); no character guard.
  - CHANGE:
    - binds prompts through the `Berth`-tagged Part;
    - BoardPoint is (0,8.5,5);
    - the character guard runs before every read;
    - `isAboard` checks `seat ~= nil` before `VoxelParts.shipOf`;
    - the 10 Hz loop runs each player's body inside `pcall` and writes `AboardShipId = ""` / `InWater = false` when the character is missing.
  - READS: VoxelParts, ShipMath, Balance.Boarding.*, Balance.Tutorial.OverboardY.
  - EDGE CASES:
    - Character not loaded (join, LoadCharacter, reset): the guard returns false and the tick is skipped.
    - At a berth, the ladder top (Y 4) sits under the gangplank. The ClimbPrompt `boardTo` is the designed path, not truss climbing.
  - INTERACTION: TutorialService (Board, Overboard), ShipController (countAboard).
- **HelmService.**
  - CURRENTLY: the occupant cleared the attributes only.
  - CHANGE: it remembers the seated player and, when the occupant leaves, hands the character's root back (`SetNetworkOwner(player)`, deferred). The HelmPrompt carries `OwnerOnly = true`. The trigger runs the character guard. HelmPedestal is a single Part (CanCollide true), and HelmSeat a functional Seat.
  - EDGE CASES:
    - The player leaves while seated, so `player.Parent` is nil and the hand-back is skipped.
    - A character that is reset or destroyed before the deferred call fails the `root.Parent` and `IsDescendantOf(workspace)` checks, and `pcall` catches any remaining throw.
    - CannonService [M2] and HullService's sinking unseat [M2] use the same guard.
  - INTERACTION: DeckFollow (client-owned root), walkthrough step 6.
- **CourseService.**
  - CURRENTLY: `NextGate*` aimed at gate[next] from the start; `next = owner.CourseGate + 1`.
  - CHANGE:
    - `local gate = (owner:GetAttribute("CourseGate") :: number?) or 0; local nextIndex = gate + 1`;
    - the stateless lane-exit target (berth x, 0, `Course.LaneExitZ - Course.LaneExitLeadStuds`) while `gate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, using `ship:GetAttribute("BerthIndex")`; the target is Gate1 once HullRoot z ≤ `Course.LaneExitZ`;
    - AI ships and ownerless ships are skipped first;
    - a finished course (`gate >= #gates`) is skipped;
    - `CourseTimeSeconds = now - courseStart`;
    - each ship's body runs inside `pcall`.
  - READS: Course.LaneExitZ, Course.LaneExitLeadStuds, Course.CheckHz, Ship.AttributeHz, `ShipRegistry.berthPivot`.
  - EDGE CASES:
    - A ship that drifts inside its lane is steered back to the lane's centre x.
    - The rule is stateless: if a ship sails back into the cove above z 60 before Gate1, the arrow points up its berth lane again, which is still the way out.
  - INTERACTION: HudController's GateArrow, walkthrough step 5.
- **TutorialService.**
  - CHANGE: skips a tick for a player without a loaded character (the guard), so `InWater` and `WalkUnderWay` never read a nil root.
- **RateLimiter, Balance, Content, ShipMath.** Unchanged, except:
  - Balance gains `World.BerthCount`, `World.BerthOrder`, `Course.LaneExitZ`, `Course.LaneExitLeadStuds` and 6 Ui rows [M1]; `Ai.MaxShips` and `Ui.SinkBubbleRate` [M2]; and the Bank lid rows [M4]. `World.HarborBounds` gains the south cap (`ArmSpanX`, `OutsideArmsMaxZ`), and `World.OpenSeaBounds` [M5] moves inside the walls with the same cap.
  - Content renames `HullPaints` to `HullStripes` (slot `HullStripe`), adds the `Streak` TreasureTypes row, and the Figureheads and Flags rows reference voxel model Ids.
- **HudController.**
  - CURRENTLY: an ancestor walk that disabled every prompt on a ship that was not yours.
  - CHANGE: only prompts with `OwnerOnly == true` are filtered. Ship prompts compare the ShipId of `VoxelParts.shipOf(prompt.Parent)` with your ship and `CrewShipId` [M5]; berth prompts compare `BerthIndex`. The OwnShipMarker is adorned to `MastFlag` (a single Part).
  - EDGE CASES: prompts that stream in later go through PromptShown, so the filter runs when they show. StealPrompt and the M5 ClimbPrompt are never hidden.
- **DeckFollow.**
  - CURRENTLY: "if the hit's ancestor model is tagged Ship".
  - CHANGE: a nil raycast result clears the lock and returns; then `VoxelParts.shipOf(result.Instance)`, `RespectCanCollide = true`, and the lock keyed by ship.
  - EDGE CASES: hits on the quarterdeck union and on nested HullBody Parts both resolve to the ship. The ramp steps are separate Parts of the same assembly. A deck-edge miss no longer throws.
  - INTERACTION: the walkthrough step-6 deck test; HelmService's ownership hand-back (a server-owned root ignores client writes).
- **ShipVisuals.**
  - CURRENTLY: toggled sail and anchor parts, `HullRoot.Wake`, a rotated `LighthouseLamp`, and a finish burst at `FinishGate`.
  - CHANGE:
    - VoxelParts setters for sails and anchors, and `setColor` for the buoy Lamp;
    - creates `Wake` in code under `HullRoot.WakeAttachment` (at z 37), and `Bubbles` [M2] under `HullRoot.BubblesAttachment` (D6);
    - spins `LighthouseLamp.BeamAttachment` (holding `BeamLight`) instead of the lamp;
    - `WaitForChild("Float"/"Lamp")` before the first bob;
    - when CourseComplete turns true, looks up `FlagLeft/FlagRight.Flag.BurstAttachment` with `FindFirstChild`, creates `Burst` there if it is missing (D6), and emits;
    - re-applies a buoy's lamp colour with `lampColor` as soon as a streamed-in buoy's `Lamp` exists.
  - READS: the new Ui rows.
  - EDGE CASES: Atomic buoys arrive whole. If a buoy streams out, its pivot is re-captured when it is re-added. Flags that are not streamed in are skipped quietly.
- **Later (M2-M5).** Details are in Scripts Detail.
  - ProjectileService: excludes the firing ship; RespectCanCollide; a non-ship hit is a world hit; Protected hits are resolved on impact.
  - CannonService: CannonPrompt on CannonSeat; the trunnion recipe (`baseC0`); `Barrel.Muzzle` from `PointToObjectSpace`; a nil SeatPart is rejected first; ownership hand-back.
  - HullService: HoleSlots on HullRoot; `adoptPart`; hand-back on unseat; `releasePart` before cargo floats.
  - AiShipService: `Ai.MaxShips`; stops its own ships.
  - LoadoutService: `setColor` on single Parts; `FindFirstChild` before destroying Figurehead or Emblem; Model clones pivoted then adopted; runs at spawn and on the live ship.
  - ShipwrightService: two ShipwrightPrompts; Equip applies live.
  - CargoService: LootModels; the pickup order (releasePart, unanchor, then CarryWeld on RightHand or Right Arm); stow; RackBase slots; only Base is RootWelded; the Streak chest.
  - TreasureSpawner: base-on-tier pivot.
  - BankService: tweens `LidMotor.C0` after the write.
  - MatchmakingService: `ReservedServerAccessCode` teleports; `Dev.StudioServerMode` in Studio.
  - CrewService: `CrewShipId`.
  - StealService: StealPrompt on RackBase; protection rules; the grab uses the pickup order.

## Progression Arc
- **M1 HarborCove + BuoyCourse:** a solo voxel harbor where you learn to sail, walk a moving deck and climb back aboard.
- **M2 SparringWaters:** cannons on your sloop; sink an AI sparring sloop.
- **M3 Shipwright:** make the ship yours with a hull stripe, sails, figurehead, flag and cannon type. It persists.
- **M4 TreasureIsle:** find chests, stow them in the open rack, and choose whether to bank or push on.
- **M5 OpenSea:** outposts, isles, other crews, and the steal layer on unbanked cargo.
- **M6 Cosmetics shop:** cosmetic spending only.

The voxel re-spec changes the look, not the escalation: each step still adds one new verb.

## Build Order
**M1 "Sail" (next build cycle)**

0. **Game Master, HOLD FAST place** (studio 82314721-60c8-4931-bbb0-8aab7da281e5, placeId 111785691949117):
   - a. **Voxel assets: a separate voxel-kit task (repo, node), queued for the next cycle (decision 3).**
     - Re-author `PierSection.mjs` (PilingPort/PilingStarboard). Author `Gangplank`, `BerthSign`, `Boulder` and `FinishFlag` to the box specs under "Voxel assets to author", and render each for review.
     - Refresh the notes in Sloop.json, Bollard.json, Lighthouse.json, PierSection.json and HarbormasterHut.json (decision 4; the note texts are under WAITING ON AIDEN, "For the Game Master").
     - **Where a model JSON's notes contradict this document, this document wins.** The world-builder follows this document, never a stale note.
     - **World-builder step 2 waits until the five M1 assets exist.** Later milestones wait for their own entries.
   - b. **Clear the place.**
     - Confirm `Workspace.VoxelShowcase:GetAttribute("Temporary") == true`, then destroy `Workspace.VoxelShowcase`, `Workspace.Baseplate` and the stock `Workspace.SpawnLocation`.
     - Confirm that no `LuaSourceContainer` exists in the place.
   - c. **Install `ServerStorage.VoxelKit`:** the `VoxelBuilder` ModuleScript from `lib/VoxelBuilder.luau`, plus one StringValue per needed model JSON, named after the model. This is how VoxelShowcase was built.
   - d. **Confirm the universe id.** Run `execute_luau` (Edit) with `return game.GameId, game.PlaceId`. Expect 10767863521 and 111785691949117, and record them in `state.json.game`. (`list_roblox_studios` returns the place, not the universe.)
   - e. The cycle-3 decisions are already recorded in the changelog (Departures). Nothing else is needed before step 2.
1. **luau-scripter:** `Balance`, `Content`, `ShipMath` and `VoxelParts` first, because everything reads them. In parallel, **world-builder:**
   - base Lighting only: `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, and nothing else on Lighting (D5; step 1b sets the rest);
   - the Terrain water fill, `FillBlock(CFrame.new(0,-24,-350), Vector3.new(1600,48,1500), Water)` (the only Terrain);
   - the collision groups `Ships` and `Gangplanks`, registered in Edit, with Ships-Gangplanks and Ships-Ships non-colliding.

1b. **Game Master environment step (D5)**, right after step 1. Run one `execute_luau` in Edit. It sets only the Lighting and Terrain properties the world-builder does not own, using the values in the World Layout Lighting block. The Phase-2 lighting-director owns this step once that agent exists.
   ```lua
   local L = game:GetService("Lighting")
   L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale, L.GlobalShadows = 1, 0.6, true
   local a = L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
   a.Name = "SeaAtmosphere"
   a.Density, a.Offset, a.Glare, a.Haze = 0.28, 0.15, 0.2, 1.2
   a.Color, a.Decay = Color3.fromHex("C9E3F2"), Color3.fromHex("7FA6C0")
   a.Parent = L
   local t = workspace.Terrain
   t.WaterColor, t.WaterTransparency, t.WaterReflectance = Color3.fromHex("1C7C8C"), 0.4, 0.35
   t.WaterWaveSize, t.WaterWaveSpeed = 0.1, 6
   return "environment ok"
   ```
2. **world-builder, `Workspace.Map.Shore`** (a Model, `ModelStreamingMode = Persistent`), 30 parts. This step waits for step 0a.
   - 23 box Parts from the Shore table: Seabed 1, ShoreStepWest1..3 + ShoreStepEast1..3 (6), 4 beach parts including BeachUnderPier, 8 cove-arm parts, and the 4 EdgeWalls at the new fill edge.
   - Boulder1..6 in union mode, 1 part each (6).
   - `ShoreCamera` (1).
   - Check every top against the table: steps 1/2/3, beach 4, BeachUnderPier 3, arm rock 16, grass 20, tip 8, ledge 2, seabed -48. The ledges end at z 232.
3. **world-builder, `Workspace.Map.HarborCove`:**
   - `Pier`: 12 PierSections in union mode, 3 parts each.
   - `Berth1..4`, per the Berth table:
     - ShipPivot.
     - Bollard (union mode, then flattened). The `Bollard` Part gets CanCollide false, CanQuery true, the tags `Berth` + `Interactable`, `BerthIndex`, `InteractKind`, and `BoardPrompt` with `OwnerOnly = true`. `BollardTrim` gets CanCollide true.
     - Gangplank (union mode, then flattened), pivot (∓11.5,4,z):
       - `Gangplank` CanCollide true, with the tag `Gangplank`;
       - CollisionGroup `Gangplanks` on both Gangplank and GangplankTrim;
       - GangplankTrim CanCollide/CanQuery/CanTouch false.
     - BerthSign in parts mode, with `Board` and `Post` CanCollide false and CanQuery false. The SurfaceGui `BerthGui` on `Board` holds the TextLabel `BerthLabel` (Text = N).
   - `LampPost1..4` in union mode: Post union + Lamp Part + LanternFrame union, 3 parts each. The PointLight `LampLight` goes in `Lamp`.
   - `HarbormasterHut` in union mode.
     - Set `Walls` and `Roof` to CanCollide/CanQuery false, and the Counter to CanCollide true.
     - Add the 3 widened colliders (queryable).
     - Put `SignGui` on `Sign`, holding the TextLabel `SignLabel` (Text "SHIPWRIGHT").
   - `Lighthouse` in union mode, Persistent. Gallery, LampFrame and Roof get CanCollide/CanQuery false. `BeamAttachment` plus the SpotLight `BeamLight` go on `LighthouseLamp`.
   - `Decor`: 4 Barrels and 4 Crates in union mode, 1 UnionOperation each.
   - `HarborSpawn` and `HarborCamera`.
   - **Floor box check (decision 1).** Run this chunk; every line must read "ok":
     ```lua
     local function box(u: Instance?, size: Vector3, centre: Vector3): string
     	if not (u and u:IsA("BasePart")) then return "missing" end
     	local ds, dc = u.Size - size, u.Position - centre
     	local worst = math.max(math.abs(ds.X), math.abs(ds.Y), math.abs(ds.Z), math.abs(dc.X), math.abs(dc.Y), math.abs(dc.Z))
     	return if worst < 0.01 then "ok" else ("off by " .. worst)
     end
     local out = {}
     local pier = workspace.Map.HarborCove.Pier
     for k = 1, 12 do
     	local s = pier:FindFirstChild(string.format("PierSection%02d", k))
     	local z = 106 + 12 * (k - 1)
     	table.insert(out, string.format("S%02d deck %s port %s stbd %s", k,
     		box(s and s:FindFirstChild("Deck"), Vector3.new(24, 1, 12), Vector3.new(0, 3.5, z)),
     		box(s and s:FindFirstChild("PilingPort"), Vector3.new(2, 9, 2), Vector3.new(-11, -1.5, z)),
     		box(s and s:FindFirstChild("PilingStarboard"), Vector3.new(2, 9, 2), Vector3.new(11, -1.5, z))))
     end
     table.insert(out, "hut floor " .. box(workspace.Map.HarborCove.HarbormasterHut:FindFirstChild("Floor"), Vector3.new(16, 1, 12), Vector3.new(-60, 4.5, 290)))
     return table.concat(out, "\n")
     ```
   - Then **`Workspace.Map.BuoyCourse`**:
     - 8 Buoys in union mode (BuoyRight with variant `White`), renamed, Atomic, tagged `Buoy` with `GateIndex`.
     - FlagLeft/FlagRight: 3 Parts each (`Pole`, `Flag`, `Cap`, all CanCollide false and CanQuery false), Atomic, with only the Attachment `Flag.BurstAttachment`. ShipVisuals creates `Burst` in code (D6).
     - 4 GateTriggers tagged `CourseGate` plus `Checkpoint` or `Goal`.
     - `CourseCamera`.
   - Finally:
     - set `CanTouch = false` on every BasePart under `Workspace.Map` except HarborSpawn;
     - set `Material = SmoothPlastic` on every functional Part;
     - confirm no instance is named after its ClassName;
     - report every union that fell back, with its part count.
   - **Step-8 audit expectations:**
     - `buried` lists `Berth1..4.Bollard inside BollardTrim` (by design);
     - `phantomSlab` must be empty. It lists only untagged, visible CanCollide-false parts whose thinnest axis is 2 or less and middle axis 4 or more. No M1 non-colliding part qualifies. The thin ones (FinishFlag `Flag` 4x3x1, `Pole` 1x16x1, BerthSign `Board` 1x3x4) have a middle axis under 4, and the decor unions are thicker (Gallery 10x3x10). An entry there is a build error.
     
     Name the `buried` entries under VERIFICATION. Every other list must be empty.
4. **world-builder, the Sloop template**, in `Workspace.TemplateBuild` at `CFrame.new(300,0,0)`:
   1. `VoxelBuilder.build(Sloop, { parent = workspace.TemplateBuild, pivot = CFrame.new(300,0,0), mode = "parts" })`.
   2. Run `unionNamed` with the props from the Sloop block on: Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped.
   3. Confirm that every named-part Model left inside the Sloop (HullBody, Rails, QuarterdeckRails, QuarterdeckRamp) has a `PrimaryPart`; VoxelBuilder sets it to the first box (D9). Set `m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")` only where one is missing. The step-4.7 `noPrimary=0` proves it.
   4. Add the 5 functional parts (`Material = SmoothPlastic`; the ladders are TrussParts coloured #5A3A22, CanCollide true). Also add:
      - the HullRoot Attachments: DriveAttachment, BoardPoint (0,8.5,5), and WakeAttachment (0,0,37), with no ParticleEmitter (ShipVisuals creates `Wake`, D6);
      - HelmPrompt and both ClimbPrompts, each with the attribute `OwnerOnly = true`;
      - `NamePlate.NameGui` (SurfaceGui, Face Back) with `NameLabel`;
      - `SternLantern.LanternLight` (PointLight).
      
      Set HelmPedestal to CanCollide true and CanQuery true.
   5. Set the spawn-state visuals: SailFull 1, SailHalf 1, SailFurled 0; AnchorRaised 1, AnchorDropped 0, AnchorRope 0.
   6. On every BasePart, set CollisionGroup `Ships` and `CanTouch = false`. Add a `RootWeld` (Part0 HullRoot) to every BasePart except HullRoot and any Motor6D Part1 (none in M1), **parented to its Part1**. Tag the 3 Interactable parts, set `PrimaryPart = HullRoot`, and anchor everything.
   7. Verify with this chunk. Expect `parts=158 rootWelds=157 badWeld=0 noPrimary=0 badShape=0 wheel=false qd ok`. `qd ok` means the Quarterdeck is size (20,3,14) with centre (0,6.5,25), each axis within 0.01. `wheel=false` means the HelmWheel union does not collide:
      ```lua
      local sloop = workspace.TemplateBuild.Sloop
      local parts, welds, badWeld, noPrimary, badShape = 0, 0, 0, 0, 0
      for _, d in sloop:GetDescendants() do
      	if d:IsA("BasePart") then
      		parts += 1
      		if d:IsA("MeshPart") or d:IsA("WedgePart") or d:IsA("CornerWedgePart") or (d:IsA("Part") and d.Shape ~= Enum.PartType.Block) then badShape += 1 end
      	elseif d:IsA("WeldConstraint") and d.Name == "RootWeld" then
      		welds += 1
      		if d.Parent ~= d.Part1 or d.Part0 ~= sloop.HullRoot then badWeld += 1 end
      	elseif d:IsA("Model") and d.PrimaryPart == nil then noPrimary += 1 end
      end
      local q = sloop:FindFirstChild("Quarterdeck")
      local qd = "qd OFF (not a union)"
      if q and q:IsA("BasePart") then
      	local c = sloop.HullRoot.CFrame:PointToObjectSpace(q.Position)
      	local ds, dc = q.Size - Vector3.new(20, 3, 14), c - Vector3.new(0, 6.5, 25)
      	local worst = math.max(math.abs(ds.X), math.abs(ds.Y), math.abs(ds.Z), math.abs(dc.X), math.abs(dc.Y), math.abs(dc.Z))
      	qd = if worst < 0.01 then "qd ok" else string.format("qd OFF size=%s centre=%s", tostring(q.Size), tostring(c))
      end
      local hw = sloop:FindFirstChild("HelmWheel")
      local wheel = if hw and hw:IsA("BasePart") then tostring(hw.CanCollide) else "NOT A UNION"
      return string.format("parts=%d rootWelds=%d badWeld=%d noPrimary=%d badShape=%d wheel=%s %s", parts, welds, badWeld, noPrimary, badShape, wheel, qd)
      ```
      - Every Attachment, Light, ProximityPrompt and SurfaceGui must also pass the step-7 parent check, and the template holds no ParticleEmitter (D6). That chunk's roots include `Workspace.TemplateBuild` while it exists, so it can run here as well as at step 7.
      - **The template must be exactly 158 BaseParts with 157 RootWelds.** If any `unionNamed` call returned FALLBACK, destroy that named-part Model and rebuild it (VoxelBuilder parts mode for that part only, or rebuild the template). Re-run `unionNamed` until all 7 return "union". Only world pieces under `Workspace.Map` (steps 2-3) may carry reported fallback extras.
   8. Move the Sloop to `ServerStorage.ShipTemplates.Sloop` and destroy `Workspace.TemplateBuild`. The world-builder leaves `ServerStorage.VoxelKit` in place (D7).
   9. **Game Master, not the world-builder (D7):** once the world-builder's report is accepted, destroy `ServerStorage.VoxelKit`. It is a build tool, never mirrored or shipped, and any later build round reinstalls it at step 0c. Do this before the first mirror and before the helper install. Then run this check and expect `VoxelKit gone, 0 stray` (from M5 the scripter also owns ReplicatedFirst; drop it from the list then):
      ```lua
      local stray = {}
      for _, name in { "Workspace", "ServerStorage", "ReplicatedFirst", "Lighting", "SoundService", "Teams", "Chat", "TextChatService" } do
      	local ok, svc = pcall(game.GetService, game, name)
      	if ok and svc then
      		for _, d in svc:GetDescendants() do
      			if d:IsA("LuaSourceContainer") then table.insert(stray, d:GetFullName()) end
      		end
      	end
      end
      local kit = if game:GetService("ServerStorage"):FindFirstChild("VoxelKit") then "VoxelKit PRESENT" else "VoxelKit gone"
      return string.format("%s, %d stray %s", kit, #stray, table.concat(stray, ", "))
      ```
5. **luau-scripter:** `ReplicatedStorage.Remotes` with the 3 M1 remotes. Then RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, and Main.
6. **luau-scripter:** the ShipHud structure and HudController, then DeckFollow and ShipVisuals.
7. **Cross-check** (world-builder report and roblox-playtester):
   - Every remote the client fires matches its handler's payload. `Ui_Notify` has no server handler.
   - Tag counts match the Tags table: Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1, Buoy 8, Interactable 7 (4 bollards + 3 in the ServerStorage template), CameraPoint 3.
   - `#Berth == Balance.World.BerthCount == #Balance.World.BerthOrder` (4).
   - Workspace holds 156 BaseParts excluding `Workspace.Terrain` (a raw `IsA("BasePart")` count reads 157), plus the reported world-piece union-fallback extras.
   - Exactly one SpawnLocation exists in Workspace, and it is `Workspace.Map.HarborCove.HarborSpawn`.
   - `Workspace.VoxelShowcase` and `Workspace.Baseplate` are gone, and the step-4.9 check read `VoxelKit gone, 0 stray` (D7).
   - `Lighting.Brightness > 0`.
   - For each Berth<N>: exactly one child is named `Bollard`, it is a BasePart, and it has CanCollide false. The same holds for `Gangplank` (CanCollide true).
   - `OwnerOnly == true` on each BoardPrompt, on HelmPrompt and on both template ClimbPrompts.
   - Every line of the step-3 floor box check reads "ok", and the step-4.7 chunk reads `wheel=false qd ok`.
   - Gangplanks: ships exist only at runtime, and a solo harbor fills only Berth1, which walkthrough step 2 walks. So for each Berth<N>, run two downward raycasts (RespectCanCollide true), one at the `Gangplank` centre and one 0.25 stud inside its outer end (|x| 14.25). Both must hit `Gangplank` at Y 5.0, and its outer edge (|x| 14.5) must stop 0.5 stud short of the hull line (|ShipPivot.X| − 10 = 15).
   - No instance under `Workspace.Map` or the template is named after its ClassName.
   - Parent check, which must return 0. Run it after step 4.8. While `Workspace.TemplateBuild` exists its roots include it, so step 4.7 can run it too. Any ParticleEmitter under these roots is an error (D6):
     ```lua
     local bad = {}
     for _, root in { workspace.Map, game:GetService("ServerStorage"):FindFirstChild("ShipTemplates"), workspace:FindFirstChild("TemplateBuild") } do
     	for _, d in root:GetDescendants() do
     		if d:IsA("ParticleEmitter") then
     			table.insert(bad, d:GetFullName() .. " (ShipVisuals creates emitters, D6)")
     		elseif d:IsA("Attachment") or d:IsA("Light") or d:IsA("ProximityPrompt") or d:IsA("SurfaceGui") then
     			local p = d.Parent
     			local ok = p ~= nil and (p:IsA("BasePart") or (p:IsA("Attachment") and not d:IsA("Attachment")))
     			if d:IsA("SurfaceGui") and d.Adornee then ok = true end
     			if not ok then table.insert(bad, d:GetFullName()) end
     		end
     	end
     end
     return #bad .. " misparented " .. table.concat(bad, ", ")
     ```

**Later milestones (each a TYPE C unless noted)**
- **M2 "Fight"** (C-HYBRID):
  - Waits for the voxel-kit entries Cannon, Cannonball and HolePatch, and the Sloop re-author (Rails gun ports, BailHatch).
  - Rebuild the template (+17, to 175). No RootWeld goes on the Barrels, and the trunnion recipe and Muzzle are set at build time.
  - **ServerStorage count check** (M2, M3 and M4, after each template, ShipParts or LootModels build). A union that fell back shows as extra parts and missing unions. Rebuild it; never ship it:
    ```lua
    local SS = game:GetService("ServerStorage")
    local function count(root: Instance?): string
    	if not root then return "missing" end
    	local parts, unions, joints = 0, 0, 0
    	for _, d in root:GetDescendants() do
    		if d:IsA("BasePart") then
    			parts += 1
    			if d:IsA("UnionOperation") then unions += 1 end
    		elseif d:IsA("WeldConstraint") or d:IsA("JointInstance") then
    			joints += 1
    		end
    	end
    	return string.format("parts=%d unions=%d joints=%d", parts, unions, joints)
    end
    return "Sloop " .. count(SS.ShipTemplates:FindFirstChild("Sloop")) .. " | ShipParts " .. count(SS:FindFirstChild("ShipParts")) .. " | LootModels " .. count(SS:FindFirstChild("LootModels"))
    ```
    At M2 expect `Sloop parts=175 unions=15 joints=174`: 7 + 4 Carriage + 4 Barrel unions, and 170 RootWelds + 4 AimMotors.
  - Build ProjectileService, CannonService, HullService, AiShipService, `ShipRegistry.adoptPart`/`spawnAi`, and the CannonPanel UI.
  - Proof: `ShipsSunk >= 1`.
- **M3 "Customize"** (C-HYBRID):
  - Waits for FigureheadDolphin/Turtle, FigureheadPlinth and FlagStar/FlagWave.
  - Build `ShipParts.Figureheads`: the Gull cloned from the template's union with every WeldConstraint and JointInstance destroyed, wrapped in a Model whose WorldPivot is the template's HullRoot CFrame. Build `ShipParts.FlagEmblems` the same way. Every Figurehead and Emblem must be a real union. The ServerStorage count check reads `ShipParts parts=5 unions=5 joints=0`, with the Sloop unchanged at 175.
  - Build PlayerData (schema v1), LoadoutService (spawn and live), ShipwrightService + ShipwrightGui, the prompts on `HarbormasterHut.Counter` and `FigureheadDisplay.FigureheadPlinth.Plinth`, and the display figureheads (Model clones, Model `PivotTo`).
  - Proof: the loadout persists across a rejoin, and an equip changes the live ship at once.
- **M4 "Treasure"** (C-HYBRID):
  - Waits for CargoRack, JettySection and PalmTree, plus the HoldHatch/HatchCoaming re-author.
  - Build:
    - LootModels: union chests with the LidMotor hinge recipe and the Studio sign check;
    - the TreasureIsle: tier boxes, IsleUnderJetty, IsleStep, the jetty, IsleCamera; box-check the JettySection Decks and HatchCoaming;
    - `ShipRegistry.releasePart`, CargoService (the pickup order; the carry hand is `RightHand` or `Right Arm`), TreasureSpawner (the base-on-tier pivot), and BankService with the lid beat;
    - the BankZone and `Workspace.Loot`.
    - The ServerStorage count check reads `Sloop parts=179 unions=17 joints=178` (HatchCoaming and RackFrame added; 174 RootWelds + 4 AimMotors). It also reads `LootModels parts=6 unions=6 joints=3` (a Base and a Lid union per chest, and 3 LidMotors).
  - Set prices on the shipwright rows. Add the Daily Chart, the streak and the `Streak` chest.
  - Proof: `Doubloons > 0` after banking.
- **M5 "Open Sea"** (B-sized):
  - Build MatchmakingService (`ReservedServerAccessCode` teleports), CrewService (`CrewShipId`) and StealService.
  - World changes:
    - the OpenSea zones, with IsleNorth/IsleEast tier tops at 1/2/3 and OpenSeaCamera;
    - the enlarged water with 4 seabed tiles and 8 edge walls, and `World.OpenSeaBounds` 200 studs inside them (the south uses the arm cap, 240 studs);
    - Pier2 (Berth5-6) and Pier3 (Berth7-8), with gangplanks shifted 0.5 stud toward the pier;
    - the ShoreStep resizes to x ±(118..140) and the wider BankZone.
  - Set `World.BerthCount = 8`, `World.BerthOrder = {1,2,5,6,7,8,3,4}` and `Ai.MaxShips = 2`.
  - Needs the published universe (10767863521, confirmed in step 0d), multi-client tests, and Aiden's server-size setting (#9).
- **M6 "Cosmetics & economy"** (C-SYSTEMIC): ShopService, ReceiptService and the ShopStall (StallFloor box-checked). Blocked on the pricing gate and real product ids.

## Part Budget
Existing actuals before this cycle: Shore 0, HarborCove 0, BuoyCourse 0. Nothing is built for Hold Fast. The place holds 665 temporary parts (Baseplate 1, SpawnLocation 1, VoxelShowcase 663), all removed in step 0. Counts are BaseParts after the listed unions.

The budget counts Workspace BaseParts only. ServerStorage is reported separately and is not in the total:
- the Sloop template: 158 at M1, 175 at M2, 179 at M5 (180 at runtime with the adopted emblem);
- LootModels 6;
- ShipParts 5 (3 figureheads + 2 emblems);
- ProjectileParts 2.

| Zone or agent | Parts | Notes |
|---|---|---|
| Shore [M1] | 30 | Seabed 1, shore steps 6, beach 4, cove arms 2 x 4, edge walls 4, boulders 6, ShoreCamera 1 |
| HarborCove [M1] | 99 | pier 12 x 3 = 36, berths 4 x 7 = 28 (ShipPivot, Bollard, BollardTrim, Gangplank, GangplankTrim, BerthSign.Board, BerthSign.Post), lamp posts 4 x 3 = 12, hut 8, lighthouse 5, decor 8, HarborSpawn 1, HarborCamera 1 |
| BuoyCourse [M1] | 27 | buoys 8 x 2, finish flags 2 x 3, GateTriggers 4, CourseCamera 1 |
| Player ships at peak [M5] | 1440 | 8 x 180 (158 M1 + 17 M2 + 1 M3 emblem + 4 M4); the M1 harbor peaks at 4 x 158 = 632 |
| AI ships at peak [M2/M5] | 360 | 2 x 180 (Ai.MaxShips 2 from M5; an AI ship carries no emblem, so 179 fits) |
| Runtime loose objects at peak | 288 | rack chests 10 ships x 6 x 2 = 120, carried 16 x 2 = 32, floating loot 20 x 2 = 40, isle chests 6 x 2 = 12, cannonballs 24, hole patches 10 x 6 = 60 |
| HarborCove additions [M3 5, M4 1, M5 78, M6 5] | 89 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; Pier2 39 (6 sections 18, Berth5-6 14, 2 lamps 6, BeachUnderPier2 1) + Pier3 39 (the same, Berth7-8); ShopStall |
| TreasureIsle [M4] | 48 | tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 3 x 3 = 9, palms 6 x 2 = 12, boulders 4, ChestSpawn 8, IsleCamera 1 |
| OpenSea outposts x2 + isles x2 [M5] | 155 | 2 x 50 + 2 x 27 + OpenSeaCamera 1 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 257 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks |

The total is 2800 of the 2800 budget, including the 257 reserve. The hard limit is 3000. Generated meshes: 0.

- **What the accepted departures save (decisions 1 and 2):**
  - Floor unions save at least +639 parts: +19 per ship (+190 at the 10-ship peak), +156 on the harbor pier, +11 on the hut floor, +156 on Pier2/Pier3, +104 on the outpost piers and +22 on the outpost hut floors. Without them, `OpenSeaMaxShips` would have to drop to 6.
  - Script-facing unions save +22 per ship (+220 at the 10-ship peak).
- **Without the 7 Sloop unions,** a ship would cost 237 parts at M5 (180 + 57). The M2-M4 unions (cannon Carriage/Barrel, emblem, HatchCoaming, RackFrame) save more once they are authored. The world would also cost +48 for the pier pilings, plus more for decor.
- **Sloop union fallback.** A fallback adds up to 57 parts per ship (570 at the 10-ship peak), which exceeds the reserve. Step 4.7 therefore rebuilds a fallback and never accepts it; the template is built once.
- **Lever held back.** Re-author `HullBody` as `HullDeck` (walkable Parts) plus `HullSides` (40 boxes to 1, saving 39 per ship).
  - A Box-fidelity HullSides collides as a 20x8x64 box that overfills the bow taper (full beam only from z -19). That affects ship-vs-ship contact and cannonball hits.
  - Use it only with a separate bow part, or accept the invisible bow corners. Decide from the M4 actuals.

**M1 slice:**
- Workspace in Edit: 156 BaseParts (excluding Terrain), plus the 158-part Sloop in ServerStorage.
- Runtime: 314 with one player, 788 with four berths filled.
- The M1 world-builder budget is 250 in Workspace (`TOTAL PART COUNT: n / 250`), with the template reported separately (158).

## PLAY-TEST WALKTHROUGH
**Goal:** as a solo player, board your ship, sail it through all four buoy gates while aboard, walk the deck while under way, and climb back from the water.

**Proof:** the player attribute `Players.<name>` `CourseComplete`, expected `true` within 5 seconds of the hull crossing `Workspace.Map.BuoyCourse.FinishGate.GateTrigger`. CourseService (ServerScriptService.Services.CourseService) sets it. Read it with `execute_luau`, `datamodel_type: "Server"`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
return string.format("CourseComplete=%s TutorialComplete=%s TutorialStep=%s CourseGate=%s",
	tostring(p:GetAttribute("CourseComplete")), tostring(p:GetAttribute("TutorialComplete")),
	tostring(p:GetAttribute("TutorialStep")), tostring(p:GetAttribute("CourseGate")))
```
Secondary evidence: `TutorialComplete == true`, `TutorialStep == 9`, `CourseGate == 4`. CourseService sets `CourseComplete` only while the player is aboard, so it cannot be earned from the pier.

Deck-local position and ownership (steps 1, 3, 6 and 8):
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if not (ship and root) then return "missing ship or character" end
return tostring(ship.HullRoot.CFrame:PointToObjectSpace(root.Position)) .. " speed=" .. tostring(ship:GetAttribute("Speed"))
	.. " owner=" .. tostring(ship.HullRoot:GetNetworkOwner()) .. " charOwner=" .. tostring(root:GetNetworkOwner())
	.. " mass=" .. tostring(ship.HullRoot.AssemblyMass)
```

Ship-relative world point, **for a moored or anchored ship only** (steps 2 and 8). Replace `<x>`, `<y>`, `<z>`, then pass the result to `AgentControl.moveTo` as a Vector3:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
return tostring(ship.HullRoot.CFrame * Vector3.new(<x>, <y>, <z>))
```

Under-way walk, **for a moving ship** (steps 6 and 7), and for short deck legs on an anchored ship (step 8). Run it with `execute_luau`, `datamodel_type: "Server"`, after editing `LEGS`. Each leg is a ship-local Vector3 or the name of a ship Part. A named leg that is missing or is not a BasePart is reported and skipped.
- `Humanoid:MoveTo(point, part)` keeps the goal fixed relative to the moving part, so it never goes stale.
- The chunk polls every 0.2 s and re-issues MoveTo after 6 s, before the engine's 8 s MoveTo timeout.
- A leg ends when the horizontal ship-local distance is under 2 studs (under 4 for a Part).
- If the call times out, run one leg per call.
- It is the designed transport for a moving deck; report its use.
```lua
local LEGS: { any } = { Vector3.new(3, 11, 29.5), Vector3.new(3, 11, 24), Vector3.new(0, 8, 14), Vector3.new(4, 8, -8) }
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local character = p.Character
local hum = character and character:FindFirstChildOfClass("Humanoid")
local root = character and character:FindFirstChild("HumanoidRootPart")
if not (ship and hum and root) then return "missing ship or character" end
local hull = ship.HullRoot
local out = {}
for i, leg in LEGS do
	local part = if typeof(leg) == "string" then ship:FindFirstChild(leg) else nil
	if typeof(leg) == "string" and not (part and part:IsA("BasePart")) then
		table.insert(out, string.format("leg%d %s not a BasePart", i, leg))
		continue
	end
	local stopAt = if part then 4 else 2
	local started, issued, reached = os.clock(), -math.huge, false
	while os.clock() - started < 12 do
		local goal = if part then part.Position else hull.CFrame * leg
		if os.clock() - issued > 6 then
			hum:MoveTo(goal, part or hull)
			issued = os.clock()
		end
		local here = hull.CFrame:PointToObjectSpace(root.Position)
		local there = hull.CFrame:PointToObjectSpace(goal)
		if Vector2.new(here.X - there.X, here.Z - there.Z).Magnitude < stopAt then reached = true break end
		task.wait(0.2)
	end
	table.insert(out, string.format("leg%d %s", i, if reached then "ok" else "timeout"))
end
return table.concat(out, " ")
```

**Controls:**
- **E** triggers the nearest prompt: Board (berth bollard), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
- **At the helm:** W sail up, S sail down, A rudder left, D rudder right, C rudder center, R anchor toggle, Space leave helm.
- **Buttons** under `Players.<name>.PlayerGui.ShipHud.HelmPanel`:
  - `SailColumn.SailUpButton`, `SailColumn.SailDownButton`
  - `RudderRow.RudderLeftButton`, `RudderRow.RudderCenterButton`, `RudderRow.RudderRightButton`
  - `AnchorButton`, `LeaveHelmButton`
- **Rescue:** `ShipHud.ReturnButton`.
- **Steering rule.** Read the ship attribute `NextGateRelDeg`, and stay at half sail (notch 1, 12 studs/s). Set the rudder by pressing RudderRight or RudderLeft until the ship's `RudderNotch` matches:
  - above 20: +2;
  - 5..20: +1;
  - within ±5: press RudderCenter;
  - -20..-5: -1;
  - below -20: -2.
  
  Before Gate1, while HullRoot z > 60, the attribute points up the berth lane (the lane exit) and reads about 0.
- **No mouse clicks on world parts** (a cycle-1 tooling limit). Every world action is a prompt, and nothing uses "hold W".
- **Navigation targets.**
  - Navigate only to these BaseParts: `HelmPedestal`, `LadderPort`, `LadderStarboard`, `Berth<N>.Bollard`, `Berth<N>.Gangplank`. Otherwise use ship-relative points.
  - `character_navigation` and `AgentControl.moveTo` are for a moored or anchored ship only: steps 2, 3 and 9, the overboard point in step 8, and step 10 before the anchor rises. Under way (steps 6 and 7) and for the helm exit legs in step 8, use the Under-way walk chunk. moveTo counts arrival at a 3D distance of 4, which is too coarse for legs about 3 studs long.
  - Every quarterdeck-to-main-deck leg passes (0, 8, 14). The QuarterdeckRails front blocks leave only the ramp opening at x -4..4, and HelmPedestal (x -1..1, z 26..28) collides, so a leg from the helm first sidesteps to (±3, 11, 29.5), then goes to (±3, 11, 24).
  - Never target `MainMast`: its centre is 15 studs above the deck, so arrival never registers.
  - Never target a Model: `HullBody`, `Rails`, `QuarterdeckRails`, `QuarterdeckRamp`, or any union that fell back (see the world-builder report).

**Hazards per zone:**
- `Workspace.Map.HarborCove`:
  - Water beside the pier. Falling in is harmless: swim to `Workspace.Map.Shore.ShoreStepWest3` or `ShoreStepEast3` (top 1 above the water, at x ±(40..140), z 232..236), or use the ReturnButton.
  - A berthed ship's pier side is 1 stud off the pilings. Steering toward the pier before HullRoot z < 60 scrapes along it. This is not deadly, but it slows the ship, so hold RudderCenter out of the lane.
- `Workspace.Map.Shore`:
  - The cove-arm cliffs rise 16 (rock) to 20 (grass) studs above the water and cannot be climbed. Ships that hit them stop.
  - The lighthouse has no access.
  - EdgeWalls (x ±800, z -1100 and 400) stop swimmers at the water's edge. A ship turns back at HarborBounds long before it reaches them.
- `Workspace.Map.BuoyCourse`: open water. Hitting a cove arm or a buoy stops the ship; steer away.
- Nowhere in M1 can the player die. A death is a bug.

**Steps:**
1. Start play and spawn at `Workspace.Map.HarborCove.HarborSpawn` (0,4.5,232). Within 5 s expect:
   - `Workspace.Ships.Ship_<UserId>` exists with `BerthIndex=1`, `AnchorDown=true`, `SailNotch=0`, and HullRoot Y within ±0.5 of 0;
   - `owner=nil` and a `mass` between 4,900 and 5,500 in the deck-local snippet;
   - the player has `TutorialStep=1` and `CourseComplete=false`;
   - `ShipHud.TutorialPanel` is visible.
2. Get aboard (the ship is moored).
   - Navigate to the world point (-11.5, 8, 200), which is standing on `Workspace.Map.HarborCove.Berth1.Gangplank` (a 1-stud step up from the pier).
   - Then navigate to the ship-relative point (0, 8, 5): the main deck beside the gangway, across a 0.5-stud step-over at the same height.
   - If navigation onto the deck fails twice: navigate to (-6, 8, 192) on the pier, within 10 studs of `Workspace.Map.HarborCove.Berth1.Bollard`, and press E (BoardPrompt, a designed path).
   - Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
3. Navigate to `Workspace.Ships.Ship_<UserId>.HelmPedestal` (moored). You arrive on the quarterdeck in front of it, through the ramp opening. Press E, or click `ShipHud.ActionButton`. Expect:
   - Humanoid `SeatPart` = `...HelmSeat`, ship `Helmsman = UserId`, and `AtHelm=true`;
   - `ShipHud.HelmPanel.Visible=true` and `TutorialStep=3`;
   - `HullRoot:GetNetworkOwner()` still nil.
4. Click `HelmPanel.AnchorButton` and wait 3 s; expect `AnchorDown=false`. Click `HelmPanel.SailColumn.SailUpButton` once. Expect `SailNotch=1`, `Speed >= 8` within 6 s, and `TutorialStep=4`.
5. Leave the lane, then steer to Gate1.
   - Hold RudderCenter (heading 0) until HullRoot z < 60. The ship leaves its berth lane straight north: the pier is 1 stud off its starboard side, and `NextGateRelDeg` reads about 0 there.
   - Then steer by the rule toward Gate1, about 60 studs further.
   - Expect `CourseGate=1` within 60 s of step 4, and `TutorialStep=5`.
6. Walk the deck under way.
   - Still at the helm after Gate1, keep steering by the rule until `NextGateRelDeg` is within ±5 (aimed at Gate2's centre). The ship then runs unattended at 12 studs/s for 40-70 s on that line, which clears every buoy, and the finish flags do not collide. It may cross Gate2 with you aboard, so `CourseGate` may read 2 by step 7.
   - Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and ship `Speed >= 8`, because the sails stay set.
   - Within 2 s, the deck-local snippet shows `charOwner=<player name>` and `owner=nil`.
   - Run the Under-way walk with `LEGS = { (3, 11, 29.5), (3, 11, 24), (0, 8, 14), (4, 8, -8) }`: sidestep off the seat, then starboard of the pedestal, then down the ramp, then starboard of the mast and aft of the Capstan. That is about 38 studs of deck-local travel.
   - Expect `TutorialStep=6` and `AboardShipId` unchanged.
   - The deck test: stand still for 10 s and read the deck-local position twice, 10 s apart. Expect the change to be under 1.0 stud.
7. Run the Under-way walk with `LEGS = { (0, 8, 14), "HelmPedestal" }` (the ship is still moving), then press E. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, and `TutorialStep=7`.
8. Go overboard (the ship is anchored).
   - Click `LeaveHelmButton`.
   - Run the Under-way walk chunk (it works on an anchored ship too) with `LEGS = { (-3, 11, 29.5), (-3, 11, 24), (0, 8, 14), (-6, 8, 3) }`. The legs go off the seat, port of the pedestal, down the ramp, then into the port gangway gap, clear of LadderPort at local z -1..1.
   - Do not use `AgentControl.moveTo` for these legs. It counts arrival at a 3D distance of 4, so the first leg (about 3 studs) returns at once and the next cuts across the colliding HelmPedestal.
   - Then compute the ship-relative point (-16, 5, 3), past the deck edge in the gap, with the moored/anchored snippet. Call `AgentControl.moveTo(<name>, point, 4)` (a 4 s timeout). The character drops into the water. Expect root Y < 0 and `InWater=true` within 3 s.
   - If the character cannot leave the deck in 2 tries, use `AgentControl.teleport(name, (ship.LadderPort.CFrame * CFrame.new(-4, -3, 0)).Position)` and report it as a fallback.
9. Swim to `...LadderPort` and press E at its ClimbPrompt, or click `ShipHud.ActionButton`. Expect `AboardShipId` set and `TutorialStep=8`.
10. Finish the course.
    - Navigate to `...HelmPedestal` (anchored ship, as in step 3; from BoardPoint the straight line runs up the ramp at x 0), then press E.
    - Click `AnchorButton` (raise) and `SailUpButton` (notch 1).
    - Steer by the rule through the remaining gates. Gate1 to the finish is about 630 studs (about 60 s at half sail), but the distance from the step-7 anchorage varies. If `CourseGate` already reads 2, the ship may first have to turn back toward Gate3. Allow up to 180 s for `CourseGate = 4`.
    - Expect `CourseGate` to reach 4 (from 1 or 2), and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
11. Read the Proof snippet. Click `AnchorButton` and stop play.

**Abort if** any of these happens (a build failure, not a player failure):
- no `Ship_<UserId>` within 10 s;
- HelmPrompt triggers but `SeatPart` stays nil;
- `SailNotch >= 1` and `AnchorDown=false`, but `Speed` stays 0 for 10 s;
- `HullRoot:GetNetworkOwner()` returns a Player;
- HullRoot Y leaves [-3, 3], or `HullRoot.CFrame.UpVector.Y < 0.9` (sinking, launching or flipping);
- `HullRoot.AssemblyMass` is above 6,500 (the density or Massless loop missed nested parts);
- the character falls through the deck;
- `Remotes.Helm_Command` is missing;
- the console shows a script error at server start, or any repeating error from a server loop.

## Risk Areas
- **HIGH: walking on a moving deck.**
  - Decision: a server-owned constraint ship with engine platform support, plus the client IdleLock (DeckFollow, keyed by `VoxelParts.shipOf`). Speeds are at most 22 studs/s and turn rates at most 10°/s.
  - The voxel deck is 78 Parts + 1 union + 3 Parts in one welded assembly. The plank tops are coplanar at Y 5 and Y 8, so the seams are flat.
  - Proof: walkthrough step 6.
  - Fallback: `Ship.MotionMode = "Kinematic"` and `Deck.FollowMode = "Delta"`, a TYPE C confined to 2 scripts. Its cost is visible stepping at the replication rate.
- **HIGH: buoyancy fighting the controller.**
  - Decision: SeaHold at about 5x the voxel weight; density only on HullBody's Parts, with everything else Massless; no interiors below the waterline; no gameplay waves.
  - Proof: the HullRoot Y and AssemblyMass abort checks.
- **HIGH: a seated player takes network ownership.**
  - A Seat normally hands the assembly to its occupant, which would let the client move the ship.
  - Decision: `SetNetworkOwner(nil)` runs at spawn, after all 158 parts are unanchored and asserted, and turns auto-ownership off. HelmService re-asserts it after every `Sit`, and `adoptPart` re-asserts it after runtime additions.
  - Because the SeatWeld joins the character to the ship, HelmService hands the character's root back (`SetNetworkOwner(player)`, deferred) when the occupant leaves. The M2 CannonSeat and the M2 sinking unseat do the same.
  - Proof: walkthrough steps 1, 3 and 6 (`charOwner`).
- **HIGH: controls for phone and agent.**
  - Decision: persistent notch state from HUD buttons and keys. All world interaction goes through ProximityPrompts (E, tap, or ActionButton via `InputHoldBegin`/`InputHoldEnd`) with `RequiresLineOfSight = false`. There are no clicks on world parts.
  - The walkthrough targets only BaseParts and ship-relative points, walks the moving deck with `Humanoid:MoveTo(point, HullRoot)`, and never uses "hold W".
  - Fallback: if `InputHoldBegin` fails on Default-style prompts, the scripter sets `Style = Custom` and renders them through the same ActionButton.
- **HIGH: a nil SeatPart or a missing character in server loops.**
  - `BoardingService.isAboard` runs at 10 Hz for every player. Most players are standing (`SeatPart` nil), and at join, reset or LoadCharacter there is no character at all. ShipController's StopWhenEmpty check calls it from the first Heartbeat.
  - A thrown error kills the loop thread for good: `AboardShipId` is never written, the tutorial stalls, and StopWhenEmpty stops the ship.
  - Decisions:
    - every character read goes through the BoardingService guard;
    - `VoxelParts.shipOf` returns nil for nil, and `isAboard` checks `seat ~= nil` first;
    - Helm_Command and Cannon_Command reject a nil SeatPart before any lookup;
    - the per-player (BoardingService) and per-ship (CourseService) loop bodies run inside `pcall`;
    - CourseService reads `CourseGate` and `BerthIndex` with `GetAttribute` and skips AI ships;
    - DeckFollow clears its lock when the ray misses.
  - Proof: the step-2 `AboardShipId` check, and the console abort.
- **MEDIUM: voxel part budget.**
  - Ships are 158 parts in M1 and 180 at M5 (42 in cycle 2).
  - Decisions:
    - 7 unions per ship;
    - union mode for static decor and for solid-rectangle floors (accepted by the Game Master in cycle 3, with the box check);
    - Persistent streaming for only 35 parts;
    - `OpenSeaMaxShips = 8` with Pier1-3, `Ai.MaxShips = 2`, and a 257 reserve.
  - Lever held back: the HullDeck/HullSides re-author.
  - Every cycle budgets from the world-builder's `TOTAL PART COUNT`.
- **MEDIUM: union fallback.**
  - VoxelBuilder and `unionNamed` keep the parts and warn when `UnionAsync` fails. The fallback carries the same props, and its Model's PrimaryPart is its first box (VoxelBuilder since D9; `unionNamed` sets it as well).
  - All code goes through `VoxelParts`, so a world-piece fallback Model still works.
  - The M1-M3 prompt holders are one-box Parts: Bollard, HelmPedestal, the ladders, Counter, Plinth, and CannonSeat [M2].
  - Only world pieces under `Workspace.Map` (steps 2-3) may ship as a reported fallback. Every union under `ServerStorage.ShipTemplates`, `ShipParts` and `LootModels` is rebuilt until it is real: the Sloop's 7 (step 4.7), the M2 Carriage/Barrel, the M3 figurehead and FlagEmblem unions, the M4 HatchCoaming and RackFrame, and the M4 chest Base/Lid. The ServerStorage count check (Build Order M2-M4) proves each milestone.
  - The world-builder reports every fallback.
- **MEDIUM: Box-collision unions.** A union collides as its bounding box.
  - Exact solid rectangles collide exactly as drawn, and the box check proves it for the floors: Deck, Floor, Quarterdeck, the re-authored PilingPort/PilingStarboard, and later the JettySection Deck [M4], HatchCoaming [M4] (a flat 6x1x6 flush with the hatch) and StallFloor [M6].
  - For some near-box props the oversized box is accepted:
    - Capstan: invisible 1x2x1 corners on the deck beside it.
    - Boulder: a 1-stud rim at y 3..4 that a character can stand on.
    - Tower: unreachable.
    - Float: collides 5 wide around a 4-wide body, which only affects ships.
    - BollardTrim (3x3x3), the LampPost `Post` (2x5x2) and `LanternFrame`: they stand on the pier edges (BollardTrim x ±(8.5..11.5), posts x ±(10..12), LanternFrame above head height). They are beside the walk down the pier centre and clear of the gangplanks.
    - Barrel (3x3x3): decor beside the walk paths (pier edges at x ±(7.5..10.5), and beside and behind the hut). The pier walk between the edge pieces stays at least 15 studs wide.
  - Unions whose box would cover a path do not collide: GangplankTrim, the hut Walls/Roof, the Lighthouse upper parts, the Sloop's `HelmWheel`, `Bowsprit` and `Figurehead`, RackFrame [M4], Fronds [M4], and StallFrame/Awning [M6]. The HelmWheel box (x -3..3, y 8..14, z 25..26) covers the x ±3 helm legs; step 4.7 reads `wheel=false`. The FinishFlag and BerthSign Parts are non-colliding decor as well.
  - Rails, QuarterdeckRails, QuarterdeckRamp and HullBody stay Parts.
  - The playtester raycasts every gangplank (step 7). Walkthrough step 2 walks Berth1's, the only berth a solo harbor fills.
- **MEDIUM: cargo leaving a ship.**
  - Anchoring a chest that is still RootWelded anchors the whole ship. Welding a carried chest into the ship would freeze the carrier under server ownership. Welding a hand to an anchored chest Base would anchor the carrier.
  - Decisions:
    - `releasePart` runs before every drop, sink, grab and owner-leave.
    - A pickup runs releasePart, then unanchors the Base, and only then creates `CarryWeld`.
    - A stow destroys `CarryWeld` before `adoptPart`.
    - Each of these happens in one frame.
    - Every RootWeld is parented to its Part1, so destroyed parts leave no orphan welds.
- **MEDIUM: pier scrape leaving a berth.**
  - A berthed hull runs about 130 studs beside the pier with 1 stud of clearance at the ladder, and ships cannot reverse.
  - Decision: CourseService aims `NextGate*` up the lane (`Course.LaneExitZ`) until the cove mouth, and the walkthrough holds the rudder centred until z 60.
  - A scrape slides the hull along the pier: the Drive force beats friction, and nothing is harmed.
- **MEDIUM [M5]: harbor lanes.**
  - Berth3/4 (z 110) sit in Berth1/2's lanes: Berth3's rudder (z 146) is 11 studs ahead of Berth1's bowsprit tip (z 157). Ships cannot reverse, and turning in place swings the stern into the pier.
  - OpenSea public servers [M5] berth up to 8 ships in this same cove (spawnFor runs in every ServerMode). A moored or AFK Berth3/4 ship would then box in Berth1/2 in live play.
  - Decision (0 parts): Main sets `CollisionGroupSetCollidable("Ships","Ships",false)`.
    - Ship-vs-ship play is cannon raycasts, prompts and swimming, never ramming, so a departing ship passes through a moored one.
    - Characters (Default group) still collide with ships, and cannonball raycasts still hit hulls.
    - The pass-through is visual only. A character standing on a moored deck while another hull passes may be nudged.
  - `World.BerthOrder` fills 1, 2, 3, 4 in M1 (Harbor servers are solo, so only Berth1 is used live). From M5 it fills 1, 2, 5, 6, 7, 8, 3, 4, so up to 6 ships share no lane.
  - A ship leaving Berth1/2 passes Berth3/4's gangplank with 0.5 stud to spare (hull, rails and stripe).
  - Berth2's raised anchor (world x 14..15, y 0..7) sweeps 0.5 stud through Berth4's plank edge and trim post. The plank ignores Ships and the trim collides with nothing, so this is visual only. Berth1's anchor is on the far side.
  - The pier-side ladder passes under the plank, with the tops touching at Y 4. The ±1° roll can graze it visually, but Ships and Gangplanks never collide.
- **MEDIUM: pathfinding onto an unanchored ship.** Decision: `BoardPrompt` on the berth bollard is a designed second path, and `ReturnButton` rescues stranded swimmers.
- **MEDIUM: agent steering latency.**
  - Decision: gates 100 wide and 200 apart, half sail, `NextGateRelDeg` published on the ship, and the two-level rudder rule (±2 above 20°).
  - Gates count in order, so a missed gate is recoverable, and step 10 allows 180 s.
  - Walking under way uses the ship-anchored `Humanoid:MoveTo` goal, never a world point computed in a separate call.
- **MEDIUM: server authority.**
  - The client sends only command indexes. Speed, heading and position are computed from Balance.
  - The only teleport (`boardTo`) goes to a server attachment.
  - Every remote is rate-limited (E5), every M1 remote has an M1 client firer (R1), and no handler parameter carries a reward word (R3).
  - The `OwnerOnly` prompt filter is cosmetic; every trigger is validated on the server.
- **MEDIUM: streaming.**
  - Own ships are PersistentPerPlayer, with the mode set before parenting. The Shore and the Lighthouse are Persistent. Buoys and flags are Atomic.
  - Every client script uses tag signals and `WaitForChild` before its first use of a part. The finish burst uses a `FindFirstChild` lookup at the moment of use.
  - CourseService runs on the server, which sees everything, so gate detection never depends on streaming.
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.**
  - Universe 10767863521 is confirmed in step 0d. In Studio the mode comes from `Dev.StudioServerMode`.
  - Teleports into a reserved harbor carry the `ReservedServerAccessCode`.
  - A ReplicatedFirst loading screen covers the teleport, and graduated players skip the harbor bounce.
- **MEDIUM [M5]: rage from stealing.** The rage budget holds:
  - only unbanked cargo can be taken, and only at sea, from online victims, outside safe zones, and never from Protected players;
  - protection ends on a grab or on a hit against another player's ship, resolved at hit time;
  - a 25% salvage share, a 5-min shield and a 3-min revenge marker;
  - a low payout for robbing low-renown ships;
  - banking at every outpost, with the lid beat played only after the write lands.
- **HIGH if violated [M4/M5]: cargo duplication.**
  - Cargo lives only in server memory, with one holder per item, and banking is the only write. Chest Models are visuals of that holder, never data.
  - The kits' "victim left mid-carry" dupe cannot happen here, because there is nothing in the victim's save to fail to remove.
- **LOW: out-of-bounds margin.**
  - A ship that crosses its bound needs about 200 studs to turn back: bow 32 + about 42 slowing to 12 studs/s + a 126-stud turn.
  - M1: HarborBounds sits 240 studs inside the edge walls (x ±560 vs ±800; z -860 vs -1100). On the south, open water reaches the wall at z 400 only beyond the cove arms (|x| > 260), so the bound there is z 160 (`ArmSpanX`, `OutsideArmsMaxZ`). Inside |x| 260 the beach closes the south. MaxZ 360 alone left 40 studs there.
  - A ship caught by the cap beside an arm's outer face (x ±260..280) turns toward (0,0,0) and may slide along the rock at 12 studs/s; nothing is harmed.
  - M5: OpenSeaBounds sits 200 studs inside the M5 walls on the west, east and north, and uses the same south cap.
  - Neither the fill nor any Part exceeds 2048 studs on an axis.
- **LOW: hut shell.** The Walls and Roof unions are visual only. The 3 invisible colliders carry the collision, including the outer sills and shutters. The playtester checks both.
- **LOW: z-fighting.**
  - The pier/beach joint uses BeachUnderPier (top 3), and the jetty/isle joint uses IsleUnderJetty (top 3) and IsleStep (top 5).
  - The ledges end where ShoreStepWest3/ShoreStepEast3 begin, and the gangplank stops short of the hull line.
  - Every other overlap hides its top face inside rock or sand, or matches the colour of the face it overlaps.
- **LOW [M4/M5]: isle tier ledges.**
  - TreasureIsle's tier tops rise 2 studs each (2/4/6), and a 2-stud ledge usually needs a jump. IsleStep gives a 1-stud route from the jetty (Y 4) up to Tier3 (Y 6), where every ChestSpawn sits.
  - TreasureIsle's shore still rises 2 studs from the water, so a swimmer there uses the ReturnButton. The landing is the jetty.
  - The M5 isles use tops 1/2/3, so a swimmer walks up 1-stud risers from the water.
- **LOW: exceptions to pure voxel.** All are named in the voxel build rules, including the AimMotor [M2] and LidMotor [M4] rotations, the BillboardGui markers and the StallSign SurfaceGui [M6].
- **LOW: stale model notes.** Model JSON notes contradict this document in places: Sloop.json, Bollard.json, Lighthouse.json, PierSection.json and HarbormasterHut.json. The last says the walls sit inside the floor edge, but its sills and shutters stand 1 stud outside. Step 0a says this document wins, and the Game Master refreshes the notes (decision 4).
- **LOW: world-builder audit.**
  - The step-8 zone audit lists `Berth<N>.Bollard` under `buried` (inside BollardTrim). That is by design and goes under VERIFICATION. `phantomSlab` must be empty in M1: no M1 non-colliding part is 2 studs thin or less and 4 or more on its middle axis.
  - HelmPedestal and the ladders are Interactable-tagged but CanCollide true, because this document overrides the two-class rule for them.
- **LOW [M3]: DataStore in Studio.** Resolve the store lazily inside a `pcall`, with an in-memory fallback.
- **LOW [M6]: C1 blocks product id 0.** Build no purchase paths until real products exist.

## Mobile Checklist
- [x] Every action has a touch path: HUD buttons, tap prompts, ActionButton, the jump button to leave the helm, and ReturnButton. Out of the sea:
  - in the harbor, shore steps with 1-stud risers;
  - on TreasureIsle [M4], IsleStep from the jetty up to Tier3 (the isle's shore rises 2 studs from the water, and the ReturnButton rescues swimmers there);
  - on the M5 isles, tiers with 1-stud risers from the water.
- [x] UI is Scale-based; every button is at least 0.12 of screen height (about 47 pt), clear of the thumbstick and jump zones.
- [x] Parts are under budget: M1 is 156 in Workspace in Edit (slice 250) and 788 at the 4-berth harbor peak. The full game is 2800 including a 257 reserve, under the 3000 hard limit, with 0 generated meshes.

## WAITING ON AIDEN
- None

These entries are still open in state.json from cycle 2 and unchanged; do not add them again:
- #6 and #7 (questionnaire) and #8 (pricing).
- #9 (studio_ui). Its 16 players / 8 ships still holds: Pier1-3 give 8 berths, and 8 ships fit the budget with the accepted unions.

Aiden may mark these resolved:
- #4: Studio is open on the HOLD FAST place with the MCP attached (cycle 3, studio 82314721-60c8-4931-bbb0-8aab7da281e5).
- #5: the task says universe 10767863521 exists. The Game Master confirms it in Build Order step 0d and records it in `state.json.game`.
- #10: voxel models are built from Parts in code, so no upload key is needed.

For the Game Master (not Aiden gates):
- Queue the voxel-kit task from Build Order step 0a (decision 3). World-builder step 2 waits for its M1 entries.
- Refresh the model notes (decision 4), each in its `.mjs` generator, then regenerate:
  - **Sloop.json:**
    - 158 BaseParts and 157 RootWelds, each parented to its Part1;
    - 7 unions (Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped), accessed only through VoxelParts;
    - WakeAttachment at (0,0,37);
    - HelmPedestal and the ladders CanCollide true.
  - **Bollard.json:** `Bollard` is CanCollide false and CanQuery true (the prompt holder), and `BollardTrim` is the collider.
  - **Lighthouse.json:** the gallery is not walkable (1 stud wide at the corners), and the SpotLight is `BeamLight` on `BeamAttachment`.
  - **PierSection.json:** `PilingPort` (x -12..-10) and `PilingStarboard` (x 10..12), each an exact 2x9x2 union, replace `Pilings`.
  - **HarbormasterHut.json:** "Walls' inner layer sits inside the floor edge (back x -8..-7, sides z -6..-5 / 5..6); sills and shutters stand 1 stud outside at x -9..-8 and z ±(6..7), y 4..8; the architecture's 3 colliders cover them."
- Verify this document from a saved copy of this whole message: the round-4 verifiers saw only its tail.

Sources:
- This cycle:
  - [Roblox games API (Pirate Mayhem, Ship., Steal An Egg, Arcane Odyssey)](https://games.roblox.com/v1/games?universeIds=7820099744,10134991876,10563114921,1180269832)
  - [Pirate Mayhem](https://www.roblox.com/games/110823256031006/Pirate-Mayhem)
  - [Ship. [AGE OF STEEL]](https://www.roblox.com/games/72782079601798/Ship)
- Carried from cycle 2:
  - [rblxdb chart](https://rblxdb.com/best-roblox-games)
  - [Steal a Boat](https://www.roblox.com/games/128119503983854/UPD-Steal-a-Boat)
  - [Pirate Simulator](https://www.roblox.com/games/1405116413/Pirate-Simulator)
  - [Pirate Legends](https://www.roblox.com/games/8811261919/Pirate-Legends)
  - [Build A Boat For Treasure (Rolimon's)](https://www.rolimons.com/game/537413528)
  - [Tradelands](https://www.roblox.com/games/198116126/Tradelands)
  - [Steal An Egg](https://www.roblox.com/games/107778070777162/Steal-An-Egg)
  - [Arcane Odyssey](https://www.roblox.com/games/3272915504/Arcane-Odyssey)
  - [Roblox games API (cycle 2 queries)](https://games.roblox.com/v1/games?universeIds=10563114921,1180269832,210851291,92096286)
  - [Roblox games API (cycle 2 queries, Tradelands, Pirate Simulator, Pirate Legends, Steal a Boat)](https://games.roblox.com/v1/games?universeIds=7890785286,560106667,3339075523)
  - [Characters on Moving Platforms](https://devforum.roblox.com/t/characters-on-moving-platforms-now-live/183385)
  - [Characters on moving platforms: undue rotation inheritance](https://devforum.roblox.com/t/characters-on-moving-platforms-undue-rotation-inheritance/1169841)
  - [How to optimize ship physics](https://devforum.roblox.com/t/how-to-optimize-ship-physics/3874468)

Files read:
- C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a21bee03-065d-4500-af83-4e4174e5be54\scratchpad\respec_input_r4.md (the round-3 draft)
- C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a21bee03-065d-4500-af83-4e4174e5be54\scratchpad\respec_findings_r3.json
- C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a21bee03-065d-4500-af83-4e4174e5be54\scratchpad\respec_rounds.json (rounds 1-2)
- C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\a21bee03-065d-4500-af83-4e4174e5be54\scratchpad\v4_tail.md (the round-4 tail)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md (AGENT HELPERS, KNOWN GOTCHAS)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\world-builder.md (construction rules, SpawnLocation and CameraPoint rules, the step-8 zone audit)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\models\hold-fast\ (the notes of Sloop, Bollard, HarbormasterHut, Lighthouse, PierSection, LampPost, Buoy and the chests)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\scripts\AgentControl.luau (moveTo)

ARCHITECTURE COMPLETE