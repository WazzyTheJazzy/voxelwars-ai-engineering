=== ROUND 6 PATCHES ===
### P1 — F8
<<<<<<< FIND
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout, and the changelog lists them under "Departures":
=======
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout, and the changelog lists them under "Departures" (your round-6 decisions D5-D9 are under "Round 6"):
>>>>>>> REPLACE
### P2 — F8
<<<<<<< FIND
This section lists what changed from the cycle-2 document, and why. Gameplay rules, remotes, the data schema and the walkthrough goal are unchanged unless listed here.
=======
This section lists what changed from the cycle-2 document, and why; the last bullet lists round 6. Gameplay rules, remotes and their validation, the data schema and the walkthrough goal are unchanged unless a bullet here lists the change. The walkthrough steps changed as listed under "Walkthrough" and "Round 6".
>>>>>>> REPLACE
### P3 — F4
<<<<<<< FIND
  - The water fill grows to x -800..800, z -1100..400. `World.HarborBounds` is unchanged, so it now sits 240 studs inside the walls. A ship that crosses the bound turns back before it meets an invisible wall.
  - M5 `World.OpenSeaBounds` moves to 200 studs inside the M5 walls ({±1800, -2800}).
=======
  - The water fill grows to x -800..800, z -1100..400. `World.HarborBounds` keeps x ±560 and z -860..360 and gains a south cap: beyond the cove arms (|x| > 260) the bound is z 160. This is a round-6 change: open water there runs to the wall at z 400, only 40 studs past z 360. Every bound with open water behind it now sits 240 studs inside the walls, so a ship that crosses it turns back before it meets an invisible wall. Inside |x| 260 the beach closes the south.
  - M5 `World.OpenSeaBounds` moves to 200 studs inside the M5 walls on the west, east and north ({±1800, -2800}) and uses the same south cap.
>>>>>>> REPLACE
### P4 — F8
<<<<<<< FIND
  - New `World.BerthOrder` fills 1, 2, 3, 4 in M1 and 1, 2, 5, 6, 7, 8, 3, 4 from M5.
=======
  - New `World.BerthOrder` fills 1, 2, 3, 4 in M1 and 1, 2, 5, 6, 7, 8, 3, 4 from M5. Berth3/4 sit in Berth1/2's lanes, so they fill last (cycle 2 filled the lowest free berth first).
>>>>>>> REPLACE
### P5 — F8
<<<<<<< FIND
  - It is CanCollide false and CanQuery true. `BollardTrim` is the collider.
=======
  - It is CanCollide false and CanQuery true. `BollardTrim` is the collider. The core sits inside the trim, so it follows the two-class rule for tagged prompt holders and the trim does the blocking.
>>>>>>> REPLACE
### P6 — F8
<<<<<<< FIND
- **CameraPoints.** One per zone, per world-builder step 6: ShoreCamera, HarborCamera, CourseCamera [M1], IsleCamera [M4], OpenSeaCamera [M5]. They add 5 parts, taken from the reserve.
=======
- **CameraPoints.** One per zone, per world-builder step 6. Each is a Part tagged `CameraPoint` with ZoneName, FieldOfView and LookAt, because the world-builder's visual check and screen captures frame each zone from it: ShoreCamera, HarborCamera, CourseCamera [M1], IsleCamera [M4], OpenSeaCamera [M5]. They add 5 parts, taken from the reserve.
>>>>>>> REPLACE
### P7 — F8
<<<<<<< FIND
  - HelmPedestal and the ladders are explicitly CanCollide true.
=======
  - HelmPedestal and the ladders are explicitly CanCollide true. This overrides the world-builder's two-class rule, which makes tagged Interactables non-colliding: the pedestal is a solid you walk around, and a truss must collide to be climbed.
>>>>>>> REPLACE
### P8 — F15
<<<<<<< FIND
     - Condition: Build Order checks that each union's bounding box equals the floor's box to 0.01 stud (steps 3 and 4.7). The same check applies later to the JettySection Deck [M4], HatchCoaming [M4] and StallFloor [M6].
=======
     - Condition: Build Order checks that each union's bounding box equals the floor's box to 0.01 stud (steps 3 and 4.7).
     - D8 (round 6) applies this by class: every walkable solid-rectangle floor is a box-checked union under the same bbox rule. Later that means the JettySection Deck [M4] (8x1x10), HatchCoaming with HoldHatch [M4] (the coaming's box is exactly 6x1x6, flush over the hatch) and StallFloor [M6].
>>>>>>> REPLACE
### P9 — F14
<<<<<<< FIND
- **Leaving the berth.** Before Gate1, CourseService now aims `NextGate*` at a lane-exit point (the berth's x, at z `Course.LaneExitZ` = 60) until the hull clears the cove mouth. The rule is stateless.
=======
- **Leaving the berth.** Before Gate1, while HullRoot z > `Course.LaneExitZ` (60, the cove mouth), CourseService aims `NextGate*` at a lane-exit point on the berth's x at z `Course.LaneExitZ - Course.LaneExitLeadStuds` (0). At z ≤ 60 it aims at Gate1. The rule is stateless. Round 6 moved the aim point from z 60 to z 0. At z 60 it sat almost under the bow near the switch, and a stud of drift swung `NextGateRelDeg` by tens of degrees.
>>>>>>> REPLACE
### P10 — F8, F12
<<<<<<< FIND
  - `spawnAi` never claims a berth (`BerthIndex = 0`). It starts at its route's first waypoint and is capped by the new `Ai.MaxShips`.
=======
  - `spawnAi` never claims a berth (`BerthIndex = 0`) and names its clone `Ai_<n>` (ShipId `Ai_<n>`, `OwnerUserId = 0`; round 6). It starts at its route's first waypoint and is capped by the new `Ai.MaxShips`. Reason: an AI ship must never take a player's berth or count toward `Server.OpenSeaMaxShips`, and it has no UserId to be named by.
>>>>>>> REPLACE
### P11 — F8
<<<<<<< FIND
  - Server loops guard a missing character and a nil SeatPart, and run each player's or ship's body inside `pcall`.
=======
  - Server loops guard a missing character and a nil SeatPart, and run each player's or ship's body inside `pcall`. Helm_Command and Cannon_Command [M2] reject a nil SeatPart before any lookup. Reason: most players are standing (SeatPart nil), a joining player has no character yet, and one thrown error kills a loop thread for good (Risk: nil SeatPart).
>>>>>>> REPLACE
### P12 — F8
<<<<<<< FIND
  - ShipController applies StopWhenEmpty to player ships only.
  - HelmService hands the character's root back to its player (`SetNetworkOwner(player)`) when the player leaves the helm. The same applies to the M2 CannonSeat and the M2 sinking unseat.
=======
  - ShipController applies StopWhenEmpty to player ships only. Nobody boards an AI ship, so the rule would freeze it; AiShipService stops its own ships.
  - HelmService hands the character's root back to its player (`SetNetworkOwner(player)`) when the player leaves the helm. The same applies to the M2 CannonSeat and the M2 sinking unseat. Reason: the SeatWeld made the character server-owned, so without the hand-back the player's input stops moving it. Round 6 guards the deferred call and wraps it in `pcall`.
>>>>>>> REPLACE
### P13 — F8
<<<<<<< FIND
  - Every quarterdeck-to-main-deck leg sidesteps the colliding HelmPedestal and passes (0, 8, 14).
=======
  - Every quarterdeck-to-main-deck leg sidesteps the colliding HelmPedestal and passes (0, 8, 14).
  - Step 3 navigates to HelmPedestal on the moored ship (arriving through the ramp opening) and checks that HullRoot stays server-owned after the Sit.
>>>>>>> REPLACE
### P14 — F8
<<<<<<< FIND
    - Pickup unanchors the Base before the carry weld.
=======
    - Pickup runs `releasePart`, unanchors the Base, then creates `CarryWeld` (hand to Base, parented to Base), all in one frame. A stow destroys `CarryWeld` before `adoptPart`. Released chests and floating loot live in the new `Workspace.Loot`, which Main creates. Reason: anchoring a chest that is still RootWelded anchors the ship, and a weld to an anchored Base anchors the carrier.
>>>>>>> REPLACE
### P15 — F4, F14, F3
<<<<<<< FIND
  - Changed rationales: `Ship.HoldForceY` is now about 5x the weight, because only HullBody has mass. `Ship.MaxTurnDegPerSec` now reads about 126 studs of turn radius at half sail and full rudder. `World.HarborBounds` now gives the 240-stud margin.
  - New rows:
    - M1: `World.BerthCount`, `World.BerthOrder`, `Course.LaneExitZ`, `Ui.BuoyBobPeriodSeconds`, `Ui.LighthouseSpinDegPerSec`, `Ui.FinishBurstCount`;
    - M2: `Ai.MaxShips`;
    - M4: `Bank.LidOpenDeg`/`LidBeatSeconds`.
  - `World.OpenSeaBounds` [M5] changes to {±1800, -2800}.
=======
  - Changed rationales: `Ship.HoldForceY` is now about 5x the weight, because only HullBody has mass. `Ship.MaxTurnDegPerSec` now reads about 126 studs of turn radius at half sail and full rudder. `World.HarborBounds` now gives a 240-stud margin wherever open water lies behind it, with the south cap beyond the arms (`ArmSpanX`, `OutsideArmsMaxZ`).
  - New rows:
    - M1: `World.BerthCount`, `World.BerthOrder`, `Course.LaneExitZ`, `Course.LaneExitLeadStuds`, `Ui.BuoyBobPeriodSeconds`, `Ui.LighthouseSpinDegPerSec`, `Ui.FinishBurstCount`, `Ui.WakeLifetimeSeconds`, `Ui.FinishBurstSeconds`, `Ui.FinishBurstSpeed`;
    - M2: `Ai.MaxShips`, `Ui.SinkBubbleRate`;
    - M4: `Bank.LidOpenDeg`/`LidBeatSeconds`.
  - `World.OpenSeaBounds` [M5] changes to {±1800, -2800} with the same south cap.
>>>>>>> REPLACE
### P16 — F8 (round-6 changelog)
<<<<<<< FIND
- **For the Game Master.** `state.json` `next_planned` still says "prefer a fresh Baseplate". Build Order step 0 now clears the HOLD FAST place instead.
=======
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
>>>>>>> REPLACE
### P17 — F2
<<<<<<< FIND
  VoxelKit                  (Folder, BUILD TIME ONLY: installed in step 0, removed by the world-builder before the first mirror)
=======
  VoxelKit                  (Folder, BUILD TIME ONLY: the Game Master installs it at step 0c and removes it at step 4.9, before the first mirror; D7)
>>>>>>> REPLACE
### P18 — F17
<<<<<<< FIND
  - A Model without a PrimaryPart has a fixed `WorldPivot` that physics never moves. Every named-part Model in the Sloop gets a PrimaryPart (Build Order step 4.3).
=======
  - A Model without a PrimaryPart has a fixed `WorldPivot` that physics never moves. Every named-part Model gets a PrimaryPart: VoxelBuilder sets its first box (D9), and Build Order step 4.3 confirms it for the Sloop.
>>>>>>> REPLACE
### P19 — F12
<<<<<<< FIND
  - It never claims a berth. It sets `OwnerUserId = 0`, `BerthIndex = 0`, the `AiShip` tag and `Route`.
=======
  - It never claims a berth. Step 2 clones the template as `Ai_<n>`, where n is the first free index in 1..`Ai.MaxShips` (AI ships have no UserId). Step 3 sets `ShipId = "Ai_<n>"`, `OwnerUserId = 0`, `BerthIndex = 0`, the `AiShip` tag and `Route`.
>>>>>>> REPLACE
### P20 — F4
<<<<<<< FIND
  4. Out of bounds (HullRoot outside `World.HarborBounds`, or `World.OpenSeaBounds` in OpenSea [M5]): steer toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
=======
  4. Out of bounds means HullRoot x or z is outside `World.HarborBounds` (`World.OpenSeaBounds` in OpenSea [M5]), or `math.abs(x) > ArmSpanX` and `z > OutsideArmsMaxZ`. The second test is the south cap beyond the cove arms, where open water runs to the wall at z 400. Out of bounds, steer toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
>>>>>>> REPLACE
### P21 — F20
<<<<<<< FIND
  	local hrp = player.Parent and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  	if hrp and hrp:CanSetNetworkOwnership() then hrp:SetNetworkOwner(player) end
=======
  	local root = player.Parent and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  	if player.Parent and root and root.Parent and root:IsDescendantOf(workspace) and root:CanSetNetworkOwnership() then
  		pcall(root.SetNetworkOwner, root, player)
  	end
>>>>>>> REPLACE
### P22 — F14
<<<<<<< FIND
    - Lane exit (stateless): while `gate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, the target is instead `Vector3.new(ShipRegistry.berthPivot(ship:GetAttribute("BerthIndex") :: number).X, 0, Course.LaneExitZ)`. That points straight up the berth lane to the cove mouth, so the HUD arrow and the steering rule never point a berthed ship into the pier, which is 1 stud off its hull.
=======
    - Lane exit (stateless): while `gate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, the target is instead `Vector3.new(ShipRegistry.berthPivot(ship:GetAttribute("BerthIndex") :: number).X, 0, Course.LaneExitZ - Course.LaneExitLeadStuds)`, 60 studs past the cove mouth. That points straight up the berth lane, so the HUD arrow and the steering rule never point a berthed ship into the pier, which is 1 stud off its hull. The aim point stays at least 60 studs ahead until the switch, so a stud of drift moves `NextGateRelDeg` by about 1°. Once HullRoot z ≤ `Course.LaneExitZ`, the target is Gate1.
>>>>>>> REPLACE
### P23 — F3
<<<<<<< FIND
- **Wake:** `ship.HullRoot.WakeAttachment.Wake.Rate = Speed * Ui.WakePerStud`.
=======
- **Particles (D6).** The place stores no ParticleEmitter. The world-builder places the Attachments, and ShipVisuals creates each emitter in code under them, with these names. Every property not listed keeps the engine default; the Phase-2 vfx-designer tunes the look.
  - `Wake`: on each `Ship` added, `WaitForChild("HullRoot")`, then `WaitForChild("WakeAttachment")`, then create `Wake` there: Color #F5F5F5 (a one-key ColorSequence), Lifetime `NumberRange.new(Ui.WakeLifetimeSeconds)`, Rate 0. On each `Speed` change, set `Wake.Rate = Speed * Ui.WakePerStud`.
  - `Bubbles` [M2]: created the same way under `HullRoot.BubblesAttachment` (Color #F5F5F5, Rate `Ui.SinkBubbleRate`, Enabled false). `Enabled` follows the ship attribute `Sinking`.
  - `Burst`: see Finish.
>>>>>>> REPLACE
### P24 — F18
<<<<<<< FIND
  - `WaitForChild("Float")` and `WaitForChild("Lamp")`, then store `base = buoy:GetPivot()`. The buoys are anchored, so WorldPivot is valid.
=======
  - `WaitForChild("Float")` and `WaitForChild("Lamp")`, then at once call `VoxelParts.setColor(buoy.Lamp, lampColor(buoy))`, so a buoy that streams back in shows the local player's current `CourseGate` state. Then store `base = buoy:GetPivot()`. The buoys are anchored, so WorldPivot is valid.
>>>>>>> REPLACE
### P25 — F18
<<<<<<< FIND
  - `VoxelParts.setColor(buoy.Lamp, color)` follows the local player's `CourseGate`: the next gate is amber #FFB43B, passed gates are green #38D16A, and all others are white #F5F5F5.
=======
  - `lampColor(buoy)` is the one colour function. It is used on stream-in and by the `CourseGate` change handler, which recolours every streamed-in buoy through `VoxelParts.setColor`. From the buoy's `GateIndex` and the local player's `CourseGate`: the next gate is amber #FFB43B, passed gates are green #38D16A, and all others are white #F5F5F5.
>>>>>>> REPLACE
### P26 — F3
<<<<<<< FIND
- **Finish:** when the local player's `CourseComplete` turns true, look up `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment.Burst` (and the same path under `FlagRight`) with a `FindFirstChild` chain at that moment. Call `Emit(Ui.FinishBurstCount)` on each one found, and skip quietly if one is not streamed in. The Atomic flags stand 800 studs from the harbor, so a startup `WaitForChild` would yield until the player sails there.
=======
- **Finish:** when the local player's `CourseComplete` turns true, look up `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment` (and the same path under `FlagRight`) with a `FindFirstChild` chain at that moment.
  - On each one found, use its child `Burst`, or create it if missing: a ParticleEmitter with Enabled false, Color #E0A526, Lifetime `NumberRange.new(Ui.FinishBurstSeconds)`, Speed `NumberRange.new(Ui.FinishBurstSpeed)`, and SpreadAngle (180, 180) so it fans out in every direction. Then call `Emit(Ui.FinishBurstCount)`.
  - Skip quietly if a flag is not streamed in. The Atomic flags stand 800 studs from the harbor, so a startup `WaitForChild` would yield until the player sails there.
>>>>>>> REPLACE
### P27 — F20
<<<<<<< FIND
  - When a CannonSeat occupant leaves, the character is handed back to its player (the HelmService rule).
=======
  - When a CannonSeat occupant leaves, the character is handed back to its player (the HelmService rule, with the same deferred guard and `pcall`).
>>>>>>> REPLACE
### P28 — F3, F20
<<<<<<< FIND
    - the target Y slides down over `Sink.Seconds`, with a `Bubbles` ParticleEmitter on HullRoot;
    - occupants are unseated to swim, and each character is handed back to its player;
=======
    - the target Y slides down over `Sink.Seconds`. HullService sets the ship attribute `Sinking = true`, and ShipVisuals enables the `Bubbles` emitter it created under `HullRoot.BubblesAttachment` (D6);
    - occupants are unseated to swim, and each character is handed back to its player with the HelmService guard and `pcall`;
>>>>>>> REPLACE
### P29 — F4
<<<<<<< FIND
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360} | ShipController | solo sailing area; 240 studs inside the edge walls, room for the out-of-bounds turn (bow 32 + about 42 slowing + a 126-stud turn) |
=======
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} | ShipController | solo sailing area, 240 studs inside the edge walls wherever open water lies behind the bound: x ±800, z -1100, and beyond the cove arms (\|x\| > ArmSpanX) the south cap against the wall at z 400; inside the arms the beach closes the south. That leaves room for the out-of-bounds turn (bow 32 + about 42 slowing + a 126-stud turn) |
>>>>>>> REPLACE
### P30 — F14
<<<<<<< FIND
| Course.LaneExitZ [M1] | number | 60 | CourseService | before Gate1, NextGate* aims straight up the berth lane to the cove mouth; the pier is 1 stud off a berthed hull |
=======
| Course.LaneExitZ [M1] | number | 60 | CourseService | before Gate1, NextGate* aims straight up the berth lane to the cove mouth; the pier is 1 stud off a berthed hull |
| Course.LaneExitLeadStuds [M1] | number | 60 | CourseService | the lane-exit aim point sits this far past LaneExitZ (at z 0), so near the switch a stud of drift moves NextGateRelDeg by about 1° |
>>>>>>> REPLACE
### P31 — F3
<<<<<<< FIND
| Ui.FinishBurstCount [M1] | number | 40 | ShipVisuals | finish-flag particle burst |
=======
| Ui.FinishBurstCount [M1] | number | 40 | ShipVisuals | finish-flag particle burst |
| Ui.WakeLifetimeSeconds [M1] | number | 1.5 | ShipVisuals | Wake particle lifetime, about an 18-stud foam trail at half sail |
| Ui.FinishBurstSeconds [M1] | number | 2 | ShipVisuals | Burst particle lifetime (the 2 s finish moment) |
| Ui.FinishBurstSpeed [M1] | number | 12 | ShipVisuals | Burst spreads about 24 studs, readable from the deck |
>>>>>>> REPLACE
### P32 — F3
<<<<<<< FIND
| Ai.MaxShips [M2] | number | 1 (2 from M5) | AiShipService | part budget: 2 x 180 at peak; Convoy Day never exceeds it |
=======
| Ai.MaxShips [M2] | number | 1 (2 from M5) | AiShipService | part budget: 2 x 180 at peak; Convoy Day never exceeds it |
| Ui.SinkBubbleRate [M2] | number | 30 | ShipVisuals | Bubbles per second while the ship attribute Sinking is true |
>>>>>>> REPLACE
### P33 — F4
<<<<<<< FIND
| World.OpenSeaBounds [M5] | table | {MinX=-1800, MaxX=1800, MinZ=-2800, MaxZ=360} | ShipController | public map; 200 studs inside the M5 edge walls |
=======
| World.OpenSeaBounds [M5] | table | {MinX=-1800, MaxX=1800, MinZ=-2800, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} | ShipController | public map; 200 studs inside the M5 edge walls on the west, east and north, and 240 on the south beyond the arms (the HarborBounds cap) |
>>>>>>> REPLACE
### P34 — F3 (D5)
<<<<<<< FIND
**Lighting (global, M1):**
=======
**Lighting (global, M1):**
- The world-builder sets only `ClockTime`, `Brightness`, `Ambient` and `OutdoorAmbient` (Build Order step 1). The rest of this block is set by the Game Master environment step 1b (D5): EnvironmentDiffuseScale, EnvironmentSpecularScale, GlobalShadows, the Atmosphere `SeaAtmosphere` and the Terrain water properties. The Phase-2 lighting-director takes over that step once it exists.
>>>>>>> REPLACE
### P35 — F4
<<<<<<< FIND
- `World.HarborBounds` sits 240 studs inside the edge walls, so a ship turns back before it reaches them (see Risk: out-of-bounds margin).
=======
- `World.HarborBounds` sits 240 studs inside the edge walls wherever open water lies behind it: x ±560 vs ±800, z -860 vs -1100, and beyond the cove arms (|x| > 260) the south cap, z 160 vs 400. Inside |x| 260 the beach and arms close the south long before MaxZ 360. A ship turns back before it reaches a wall (see Risk: out-of-bounds margin).
>>>>>>> REPLACE
### P36 — F2
<<<<<<< FIND
- **Kit and builder.** Models are installed as `ServerStorage.VoxelKit` (step 0) and built with `VoxelBuilder.build(model, { parent, pivot, mode, variant })` through `execute_luau` in Edit.
=======
- **Kit and builder.** The Game Master installs the models as `ServerStorage.VoxelKit` (step 0c) and removes it at step 4.9 (D7); the world-builder never deletes it. Models are built with `VoxelBuilder.build(model, { parent, pivot, mode, variant })` through `execute_luau` in Edit.
>>>>>>> REPLACE
### P37 — F6, F16
<<<<<<< FIND
  - `Gangplank`: CanCollide true (the walk surface).
=======
  - `Gangplank`: CanCollide true (the walk surface).
  - `BerthSign.Board`/`Post` and `FinishFlag` `Pole`/`Flag`/`Cap`: CanCollide false, CanQuery false. They are decor; the buoys mark the finish gate, so a ship never pins itself on a flag pole.
>>>>>>> REPLACE
### P38 — F22
<<<<<<< FIND
  - SurfaceGuis: `NameGui`, `BerthGui`, `SignGui`, `StallGui` [M6];
=======
  - SurfaceGuis: `NameGui`, `BerthGui`, `SignGui`, `StallGui` [M6], each holding one TextLabel: `NameLabel`, `BerthLabel`, `SignLabel`, `StallLabel` [M6];
>>>>>>> REPLACE
### P39 — F1, F9
<<<<<<< FIND
- **Fallbacks.** Report every world-piece union that falls back to parts, with its part count. A Sloop, cannon or chest union is rebuilt instead (step 4.7).
=======
- **Fallbacks.** Report every world-piece union under `Workspace.Map` (steps 2-3) that falls back to parts, with its part count. Every union under `ServerStorage.ShipTemplates`, `ShipParts` and `LootModels` is rebuilt instead and never shipped as a fallback: the Sloop's 7 (step 4.7), the cannon Carriage/Barrel [M2], the figurehead and FlagEmblem unions [M3], and HatchCoaming, RackFrame and the chest Base/Lid [M4]. The ServerStorage count check (Build Order, M2) proves it at M2-M4.
>>>>>>> REPLACE
### P40 — F3
<<<<<<< FIND
  - ParticleEmitters: Wake, Burst, Bubbles [M2].
=======
  - ParticleEmitters: Wake, Burst, Bubbles [M2]. ShipVisuals creates them in code under the Attachments the world-builder places (D6); the place stores none.
>>>>>>> REPLACE
### P41 — F4
<<<<<<< FIND
  - HarborBounds (x ±560, z -860..360) sits 240 studs inside the walls.
=======
  - HarborBounds (x ±560, z -860..360, and z ≤ 160 beyond |x| 260) sits 240 studs inside the walls wherever there is open water behind it.
>>>>>>> REPLACE
### P42 — F22, F6
<<<<<<< FIND
      - `Board` (Part) holds the SurfaceGui `BerthGui`, with a big numeral facing the pier centreline: Face Right on Berth1/3, Face Left on Berth2/4.
      - `Post` (Part).
=======
      - `Board` (Part, CanCollide false, CanQuery false: decor) holds the SurfaceGui `BerthGui`, which faces the pier centreline (Face Right on Berth1/3, Face Left on Berth2/4). `BerthGui` holds the TextLabel `BerthLabel`, which shows the berth numeral in big type. The world-builder sets its Text in Edit; no client or player writes it.
      - `Post` (Part, CanCollide false, CanQuery false: decor).
>>>>>>> REPLACE
### P43 — F22
<<<<<<< FIND
    - `Sign`: Part at world x -52..-51, y 14..17, z 286..294, with an optional SurfaceGui `SignGui` "SHIPWRIGHT".
=======
    - `Sign`: Part at world x -52..-51, y 14..17, z 286..294, with an optional SurfaceGui `SignGui` holding the TextLabel `SignLabel` (Text "SHIPWRIGHT", set in Edit by the world-builder; no client or player writes it).
>>>>>>> REPLACE
### P44 — F6
<<<<<<< FIND
    - `Gallery`, `LampFrame` and `Roof`: unions, each CanCollide false and CanQuery false. The zone audit may list `Gallery` under `phantomSlab`; it is decoration by design, so name it under VERIFICATION.
=======
    - `Gallery`, `LampFrame` and `Roof`: unions, each CanCollide false and CanQuery false (decoration). None qualifies for the zone audit's `phantomSlab` list, which needs a thinnest axis of 2 or less: Gallery is 10x3x10, LampFrame 6x3x6 and Roof 6x5x6.
>>>>>>> REPLACE
### P45 — F3, F16, F6
<<<<<<< FIND
    - Each holds `Pole`, `Flag` and `Cap` Parts.
    - `Flag` holds `BurstAttachment`, which holds `Burst` (ParticleEmitter, Enabled false).
=======
    - Each holds `Pole`, `Flag` and `Cap` Parts, all CanCollide false and CanQuery false. They are decor (the buoys mark the gate), so a ship sailing unattended through the flag line never pins itself on a pole.
    - `Flag` holds only the Attachment `BurstAttachment`, at its centre. ShipVisuals creates the ParticleEmitter `Burst` under it at the finish (D6).
>>>>>>> REPLACE
### P46 — F3
<<<<<<< FIND
    - `WakeAttachment` (0,0,37), just aft of the rudder, holding the ParticleEmitter `Wake` (white foam, Rate 0)
=======
    - `WakeAttachment` (0,0,37), just aft of the rudder. It is an Attachment only; ShipVisuals creates the ParticleEmitter `Wake` under it (D6).
>>>>>>> REPLACE
### P47 — F3 (D6, M2)
<<<<<<< FIND
  - 6 `HoleSlot` Attachments on HullRoot, at (±10.25,1,-12), (±10.25,1,4) and (±10.25,1,20).
=======
  - 6 `HoleSlot` Attachments on HullRoot, at (±10.25,1,-12), (±10.25,1,4) and (±10.25,1,20).
  - `BubblesAttachment` on HullRoot at (0,0,0). It is an Attachment only, with no emitter (ShipVisuals creates `Bubbles`, D6).
>>>>>>> REPLACE
### P48 — F4
<<<<<<< FIND
  - The water fill enlarges to x -2000..2000, z -3000..400. The Seabed becomes 4 tiles (+3) and the EdgeWalls become 8 (+4), all under 2048 studs per axis. `World.OpenSeaBounds` sits 200 studs inside the walls.
=======
  - The water fill enlarges to x -2000..2000, z -3000..400. The Seabed becomes 4 tiles (+3) and the EdgeWalls become 8 (+4), all under 2048 studs per axis. `World.OpenSeaBounds` sits 200 studs inside the walls on the west, east and north. On the south it uses the HarborBounds cap: z 160 beyond |x| 260, 240 studs from the wall at z 400.
>>>>>>> REPLACE
### P49 — F11
<<<<<<< FIND
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
=======
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+4 at M5; +3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
>>>>>>> REPLACE
### P50 — F12, F14
<<<<<<< FIND
| Ship [M1] | Model | Workspace.Ships (runtime) | 0 in Edit; 1 per player | OwnerUserId: number (0 on AI ships); ShipId: string = "Ship_<UserId>"; BerthIndex: number (0 on AI ships); SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number (to the next gate, or to the lane exit before Gate1 while HullRoot z > Course.LaneExitZ); NextGateRelDeg: number | all ship lookups, VoxelParts.shipOf | ShipRegistry |
=======
| Ship [M1] | Model (`Ship_<UserId>`; `Ai_<n>` on AI ships [M2]) | Workspace.Ships (runtime) | 0 in Edit; 1 per player, plus up to `Ai.MaxShips` AI ships [M2] | OwnerUserId: number (0 on AI ships); ShipId: string = "Ship_<UserId>" ("Ai_<n>" on AI ships, n = 1..Ai.MaxShips); BerthIndex: number (0 on AI ships); SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number (to the next gate; before Gate1, while HullRoot z > Course.LaneExitZ, to the lane-exit aim point (berth x, 0, Course.LaneExitZ − Course.LaneExitLeadStuds)); NextGateRelDeg: number; Sinking: boolean = false [M2] | all ship lookups, VoxelParts.shipOf | ShipRegistry (Sinking: HullService) |
>>>>>>> REPLACE
### P51 — F23
<<<<<<< FIND
   - What happens: the furled voxel bundle at the yard gives way to the full voxel sail, the stern wake starts, and the speed readout climbs over about 4 s.
   - Aftermath: the player knows the ship obeys.
   - Built by: ShipVisuals (scripter), the SailFurled/SailFull Parts (world-builder), and a HUD pulse (ui-designer).
=======
   - What happens: the furled voxel bundle at the yard gives way to the half sail (SailHalf); SailFull appears at notch 2. The stern wake starts, and the speed readout climbs over about 4 s.
   - Aftermath: the player knows the ship obeys.
   - Built by: ShipVisuals (scripter; it also creates the `Wake` emitter, D6), the SailFurled/SailHalf/SailFull Parts (world-builder), and a HUD pulse (ui-designer).
>>>>>>> REPLACE
### P52 — F12
<<<<<<< FIND
    - New `adoptPart` (RootWeld parented to Part1; never on a Motor6D Part1) and `spawnAi` [M2]. spawnAi skips steps 1, 4 and 7, uses `BerthIndex = 0`, starts on the route's first waypoint, and is capped by `Ai.MaxShips`.
=======
    - New `adoptPart` (RootWeld parented to Part1; never on a Motor6D Part1) and `spawnAi` [M2]. spawnAi skips steps 1, 4 and 7 and names the clone and its ShipId `Ai_<n>` (n = 1..`Ai.MaxShips`). It uses `OwnerUserId = 0` and `BerthIndex = 0`, starts on the route's first waypoint, and is capped by `Ai.MaxShips`.
>>>>>>> REPLACE
### P53 — F11
<<<<<<< FIND
  - READS: Balance.Ship.HullDensity, Balance.World.BerthCount, Balance.World.BerthOrder, Balance.Server.OpenSeaMaxShips [M5], Content.AiRoutes [M2], VoxelParts, the Berth tag on Parts, the ReplicatedStorage attribute ServerMode.
=======
  - READS: Balance.Ship.HullDensity, Balance.World.BerthCount, Balance.World.BerthOrder, Balance.Server.OpenSeaMaxShips [M5], Balance.Ai.MaxShips [M2], Content.AiRoutes [M2], VoxelParts, the Berth tag on Parts, the ReplicatedStorage attribute ServerMode.
>>>>>>> REPLACE
### P54 — F20
<<<<<<< FIND
  - EDGE CASES: the player leaves while seated, so `player.Parent` is nil and the hand-back is skipped.
=======
  - EDGE CASES:
    - The player leaves while seated, so `player.Parent` is nil and the hand-back is skipped.
    - A character that is reset or destroyed before the deferred call fails the `root.Parent` and `IsDescendantOf(workspace)` checks, and `pcall` catches any remaining throw.
    - CannonService [M2] and HullService's sinking unseat [M2] use the same guard.
>>>>>>> REPLACE
### P55 — F14
<<<<<<< FIND
    - the stateless lane-exit target while `gate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, using `ship:GetAttribute("BerthIndex")`;
=======
    - the stateless lane-exit target (berth x, 0, `Course.LaneExitZ - Course.LaneExitLeadStuds`) while `gate == 0` and `HullRoot.Position.Z > Course.LaneExitZ`, using `ship:GetAttribute("BerthIndex")`; the target is Gate1 once HullRoot z ≤ `Course.LaneExitZ`;
>>>>>>> REPLACE
### P56 — F14
<<<<<<< FIND
  - READS: Course.LaneExitZ, Course.CheckHz, Ship.AttributeHz, `ShipRegistry.berthPivot`.
=======
  - READS: Course.LaneExitZ, Course.LaneExitLeadStuds, Course.CheckHz, Ship.AttributeHz, `ShipRegistry.berthPivot`.
>>>>>>> REPLACE
### P57 — F3, F4, F14
<<<<<<< FIND
  - Balance gains `World.BerthCount`, `World.BerthOrder`, `Course.LaneExitZ` and 3 Ui rows [M1], `Ai.MaxShips` [M2], and the Bank lid rows [M4]. `World.OpenSeaBounds` [M5] moves inside the walls.
=======
  - Balance gains `World.BerthCount`, `World.BerthOrder`, `Course.LaneExitZ`, `Course.LaneExitLeadStuds` and 6 Ui rows [M1]; `Ai.MaxShips` and `Ui.SinkBubbleRate` [M2]; and the Bank lid rows [M4]. `World.HarborBounds` gains the south cap (`ArmSpanX`, `OutsideArmsMaxZ`), and `World.OpenSeaBounds` [M5] moves inside the walls with the same cap.
>>>>>>> REPLACE
### P58 — F3
<<<<<<< FIND
    - `HullRoot.WakeAttachment.Wake` (attachment at z 37);
=======
    - creates `Wake` in code under `HullRoot.WakeAttachment` (at z 37), and `Bubbles` [M2] under `HullRoot.BubblesAttachment` (D6);
>>>>>>> REPLACE
### P59 — F3, F18
<<<<<<< FIND
    - the burst is looked up with `FindFirstChild` on `FlagLeft/FlagRight.Flag.BurstAttachment.Burst` when CourseComplete turns true.
=======
    - when CourseComplete turns true, looks up `FlagLeft/FlagRight.Flag.BurstAttachment` with `FindFirstChild`, creates `Burst` there if it is missing (D6), and emits;
    - re-applies a buoy's lamp colour with `lampColor` as soon as a streamed-in buoy's `Lamp` exists.
>>>>>>> REPLACE
### P60 — F3 (D5)
<<<<<<< FIND
   - Lighting and Atmosphere;
=======
   - base Lighting only: `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, and nothing else on Lighting (D5; step 1b sets the rest);
>>>>>>> REPLACE
### P61 — F3 (D5)
<<<<<<< FIND
   - the collision groups `Ships` and `Gangplanks`, registered in Edit, with Ships-Gangplanks and Ships-Ships non-colliding.
=======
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
>>>>>>> REPLACE
### P62 — F22, F6
<<<<<<< FIND
     - BerthSign in parts mode, with the SurfaceGui `BerthGui` on `Board`.
=======
     - BerthSign in parts mode, with `Board` and `Post` CanCollide false and CanQuery false. The SurfaceGui `BerthGui` on `Board` holds the TextLabel `BerthLabel` (Text = N).
>>>>>>> REPLACE
### P63 — F22
<<<<<<< FIND
     - Put `SignGui` on `Sign`.
=======
     - Put `SignGui` on `Sign`, holding the TextLabel `SignLabel` (Text "SHIPWRIGHT").
>>>>>>> REPLACE
### P64 — F3, F16
<<<<<<< FIND
     - FlagLeft/FlagRight: 3 Parts each, Atomic, with `Flag.BurstAttachment.Burst`.
=======
     - FlagLeft/FlagRight: 3 Parts each (`Pole`, `Flag`, `Cap`, all CanCollide false and CanQuery false), Atomic, with only the Attachment `Flag.BurstAttachment`. ShipVisuals creates `Burst` in code (D6).
>>>>>>> REPLACE
### P65 — F6
<<<<<<< FIND
     - `phantomSlab` may list non-colliding decor unions such as `Lighthouse.Gallery` (decoration by design).
=======
     - `phantomSlab` must be empty. It lists only untagged, visible CanCollide-false parts whose thinnest axis is 2 or less and middle axis 4 or more. No M1 non-colliding part qualifies. The thin ones (FinishFlag `Flag` 4x3x1, `Pole` 1x16x1, BerthSign `Board` 1x3x4) have a middle axis under 4, and the decor unions are thicker (Gallery 10x3x10). An entry there is a build error.
>>>>>>> REPLACE
### P66 — F6
<<<<<<< FIND
     Name both under VERIFICATION. Every other list must be empty.
=======
     Name the `buried` entries under VERIFICATION. Every other list must be empty.
>>>>>>> REPLACE
### P67 — F17
<<<<<<< FIND
   3. On every named-part Model left inside the Sloop (HullBody, Rails, QuarterdeckRails, QuarterdeckRamp), set `m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")`.
=======
   3. Confirm that every named-part Model left inside the Sloop (HullBody, Rails, QuarterdeckRails, QuarterdeckRamp) has a `PrimaryPart`; VoxelBuilder sets it to the first box (D9). Set `m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")` only where one is missing. The step-4.7 `noPrimary=0` proves it.
>>>>>>> REPLACE
### P68 — F3
<<<<<<< FIND
      - the HullRoot Attachments: DriveAttachment, BoardPoint (0,8.5,5), and WakeAttachment (0,0,37) holding Wake;
=======
      - the HullRoot Attachments: DriveAttachment, BoardPoint (0,8.5,5), and WakeAttachment (0,0,37), with no ParticleEmitter (ShipVisuals creates `Wake`, D6);
>>>>>>> REPLACE
### P69 — F9, F5
<<<<<<< FIND
   7. Verify with this chunk. Expect `parts=158 rootWelds=157 badWeld=0 noPrimary=0 badShape=0`, Quarterdeck size (20,3,14) and centre (0,6.5,25), each axis within 0.01:
=======
   7. Verify with this chunk. Expect `parts=158 rootWelds=157 badWeld=0 noPrimary=0 badShape=0 wheel=false qd ok`. `qd ok` means the Quarterdeck is size (20,3,14) with centre (0,6.5,25), each axis within 0.01. `wheel=false` means the HelmWheel union does not collide:
>>>>>>> REPLACE
### P70 — F9, F5
<<<<<<< FIND
      local q = sloop:FindFirstChild("Quarterdeck")
      local qd = if q and q:IsA("BasePart") then string.format("qdSize=%s qdCentre=%s", tostring(q.Size), tostring(sloop.HullRoot.CFrame:PointToObjectSpace(q.Position))) else "qd=NOT A UNION"
      return string.format("parts=%d rootWelds=%d badWeld=%d noPrimary=%d badShape=%d %s", parts, welds, badWeld, noPrimary, badShape, qd)
=======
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
>>>>>>> REPLACE
### P71 — F9, F3, F1
<<<<<<< FIND
      - Every Attachment, Light, ParticleEmitter, ProximityPrompt and SurfaceGui must also pass the parent check in step 7.
      - **The template must be exactly 158 BaseParts with 157 RootWelds.** If any `unionNamed` call returned FALLBACK, destroy that named-part Model and rebuild it (VoxelBuilder parts mode for that part only, or rebuild the template). Re-run `unionNamed` until all 7 return "union". Only world pieces (step 3) may carry reported fallback extras.
=======
      - Every Attachment, Light, ProximityPrompt and SurfaceGui must also pass the step-7 parent check, and the template holds no ParticleEmitter (D6). That chunk's roots include `Workspace.TemplateBuild` while it exists, so it can run here as well as at step 7.
      - **The template must be exactly 158 BaseParts with 157 RootWelds.** If any `unionNamed` call returned FALLBACK, destroy that named-part Model and rebuild it (VoxelBuilder parts mode for that part only, or rebuild the template). Re-run `unionNamed` until all 7 return "union". Only world pieces under `Workspace.Map` (steps 2-3) may carry reported fallback extras.
>>>>>>> REPLACE
### P72 — F2 (D7)
<<<<<<< FIND
   8. Move the Sloop to `ServerStorage.ShipTemplates.Sloop` and destroy `Workspace.TemplateBuild`. Remove `ServerStorage.VoxelKit` before the Game Master's first mirror: it is a build tool, never mirrored or shipped, and later cycles reinstall it.
=======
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
>>>>>>> REPLACE
### P73 — F2
<<<<<<< FIND
   - `Workspace.VoxelShowcase`, `Workspace.Baseplate` and `ServerStorage.VoxelKit` are gone.
=======
   - `Workspace.VoxelShowcase` and `Workspace.Baseplate` are gone, and the step-4.9 check read `VoxelKit gone, 0 stray` (D7).
>>>>>>> REPLACE
### P74 — F9
<<<<<<< FIND
   - The step-3 floor box check and the step-4.7 Quarterdeck check both read "ok".
=======
   - Every line of the step-3 floor box check reads "ok", and the step-4.7 chunk reads `wheel=false qd ok`.
>>>>>>> REPLACE
### P75 — F21
<<<<<<< FIND
   - A downward raycast (RespectCanCollide true) at each `Gangplank` centre hits `Gangplank` at Y 5.0, and a character can walk each gangplank onto its ship.
=======
   - Gangplanks: ships exist only at runtime, and a solo harbor fills only Berth1, which walkthrough step 2 walks. So for each Berth<N>, run two downward raycasts (RespectCanCollide true), one at the `Gangplank` centre and one 0.25 stud inside its outer end (|x| 14.25). Both must hit `Gangplank` at Y 5.0, and its outer edge (|x| 14.5) must stop 0.5 stud short of the hull line (|ShipPivot.X| − 10 = 15).
>>>>>>> REPLACE
### P76 — F3, F9
<<<<<<< FIND
   - Parent check, which must return 0:
     ```lua
     local bad = {}
     for _, root in { workspace.Map, game:GetService("ServerStorage").ShipTemplates } do
     	for _, d in root:GetDescendants() do
     		if d:IsA("Attachment") or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("ProximityPrompt") or d:IsA("SurfaceGui") then
=======
   - Parent check, which must return 0. Run it after step 4.8. While `Workspace.TemplateBuild` exists its roots include it, so step 4.7 can run it too. Any ParticleEmitter under these roots is an error (D6):
     ```lua
     local bad = {}
     for _, root in { workspace.Map, game:GetService("ServerStorage"):FindFirstChild("ShipTemplates"), workspace:FindFirstChild("TemplateBuild") } do
     	for _, d in root:GetDescendants() do
     		if d:IsA("ParticleEmitter") then
     			table.insert(bad, d:GetFullName() .. " (ShipVisuals creates emitters, D6)")
     		elseif d:IsA("Attachment") or d:IsA("Light") or d:IsA("ProximityPrompt") or d:IsA("SurfaceGui") then
>>>>>>> REPLACE
### P77 — F1
<<<<<<< FIND
  - Rebuild the template (+17, to 175). No RootWeld goes on the Barrels, and the trunnion recipe and Muzzle are set at build time.
=======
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
>>>>>>> REPLACE
### P78 — F1
<<<<<<< FIND
  - Build `ShipParts.Figureheads`: the Gull cloned from the template's union with every WeldConstraint and JointInstance destroyed, wrapped in a Model whose WorldPivot is the template's HullRoot CFrame. Build `ShipParts.FlagEmblems` the same way.
=======
  - Build `ShipParts.Figureheads`: the Gull cloned from the template's union with every WeldConstraint and JointInstance destroyed, wrapped in a Model whose WorldPivot is the template's HullRoot CFrame. Build `ShipParts.FlagEmblems` the same way. Every Figurehead and Emblem must be a real union. The ServerStorage count check reads `ShipParts parts=5 unions=5 joints=0`, with the Sloop unchanged at 175.
>>>>>>> REPLACE
### P79 — F1
<<<<<<< FIND
    - the BankZone and `Workspace.Loot`.
=======
    - the BankZone and `Workspace.Loot`.
    - The ServerStorage count check reads `Sloop parts=179 unions=17 joints=178` (HatchCoaming and RackFrame added; 174 RootWelds + 4 AimMotors). It also reads `LootModels parts=6 unions=6 joints=3` (a Base and a Lid union per chest, and 3 LidMotors).
>>>>>>> REPLACE
### P80 — F4
<<<<<<< FIND
    - the enlarged water with 4 seabed tiles and 8 edge walls, and `World.OpenSeaBounds` 200 studs inside them;
=======
    - the enlarged water with 4 seabed tiles and 8 edge walls, and `World.OpenSeaBounds` 200 studs inside them (the south uses the arm cap, 240 studs);
>>>>>>> REPLACE
### P81 — F7
<<<<<<< FIND
- **Without any unions,** a ship would cost 237 parts at M5 (180 + 57). The world would also cost +48 for the pier pilings, plus more for decor.
=======
- **Without the 7 Sloop unions,** a ship would cost 237 parts at M5 (180 + 57). The M2-M4 unions (cannon Carriage/Barrel, emblem, HatchCoaming, RackFrame) save more once they are authored. The world would also cost +48 for the pier pilings, plus more for decor.
>>>>>>> REPLACE
### P82 — F10, F19
<<<<<<< FIND
Under-way walk, **for a moving ship** (steps 6 and 7). Run it with `execute_luau`, `datamodel_type: "Server"`, after editing `LEGS`. Each leg is a ship-local Vector3 or the name of a ship Part.
=======
Under-way walk, **for a moving ship** (steps 6 and 7), and for short deck legs on an anchored ship (step 8). Run it with `execute_luau`, `datamodel_type: "Server"`, after editing `LEGS`. Each leg is a ship-local Vector3 or the name of a ship Part. A named leg that is missing or is not a BasePart is reported and skipped.
>>>>>>> REPLACE
### P83 — F19
<<<<<<< FIND
	local part = if typeof(leg) == "string" then ship:FindFirstChild(leg) else nil
	local stopAt = if part then 4 else 2
=======
	local part = if typeof(leg) == "string" then ship:FindFirstChild(leg) else nil
	if typeof(leg) == "string" and not (part and part:IsA("BasePart")) then
		table.insert(out, string.format("leg%d %s not a BasePart", i, leg))
		continue
	end
	local stopAt = if part then 4 else 2
>>>>>>> REPLACE
### P84 — F10
<<<<<<< FIND
  - `character_navigation` and `AgentControl.moveTo` are for a moored or anchored ship only (steps 2, 3, 8, 9, and step 10 before the anchor rises). Under way (steps 6 and 7), use the Under-way walk chunk.
=======
  - `character_navigation` and `AgentControl.moveTo` are for a moored or anchored ship only: steps 2, 3 and 9, the overboard point in step 8, and step 10 before the anchor rises. Under way (steps 6 and 7) and for the helm exit legs in step 8, use the Under-way walk chunk. moveTo counts arrival at a 3D distance of 4, which is too coarse for legs about 3 studs long.
>>>>>>> REPLACE
### P85 — F16
<<<<<<< FIND
   - Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and ship `Speed >= 8`, because the sails stay set.
=======
   - Still at the helm after Gate1, keep steering by the rule until `NextGateRelDeg` is within ±5 (aimed at Gate2's centre). The ship then runs unattended at 12 studs/s for 40-70 s on that line, which clears every buoy, and the finish flags do not collide. It may cross Gate2 with you aboard, so `CourseGate` may read 2 by step 7.
   - Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and ship `Speed >= 8`, because the sails stay set.
>>>>>>> REPLACE
### P86 — F10
<<<<<<< FIND
   - Move through the ship-relative points (-3, 11, 29.5), (-3, 11, 24), (0, 8, 14), then (-6, 8, 3), which is inside the port gangway gap and clear of LadderPort at local z -1..1. Recompute each point before its `moveTo`.
   - Then `moveTo` the ship-relative point (-16, 5, 3), past the deck edge in the gap, with a 4 s timeout. The character drops into the water. Expect root Y < 0 and `InWater=true` within 3 s.
=======
   - Run the Under-way walk chunk (it works on an anchored ship too) with `LEGS = { (-3, 11, 29.5), (-3, 11, 24), (0, 8, 14), (-6, 8, 3) }`. The legs go off the seat, port of the pedestal, down the ramp, then into the port gangway gap, clear of LadderPort at local z -1..1.
   - Do not use `AgentControl.moveTo` for these legs. It counts arrival at a 3D distance of 4, so the first leg (about 3 studs) returns at once and the next cuts across the colliding HelmPedestal.
   - Then compute the ship-relative point (-16, 5, 3), past the deck edge in the gap, with the moored/anchored snippet. Call `AgentControl.moveTo(<name>, point, 4)` (a 4 s timeout). The character drops into the water. Expect root Y < 0 and `InWater=true` within 3 s.
>>>>>>> REPLACE
### P87 — F13, F16
<<<<<<< FIND
    - Steer by the rule through Gate2, Gate3 and FinishGate: about 630 studs, about 60 s at half sail.
    - Expect `CourseGate` to go 2, 3, 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
=======
    - Steer by the rule through the remaining gates. Gate1 to the finish is about 630 studs (about 60 s at half sail), but the distance from the step-7 anchorage varies. If `CourseGate` already reads 2, the ship may first have to turn back toward Gate3. Allow up to 180 s for `CourseGate = 4`.
    - Expect `CourseGate` to reach 4 (from 1 or 2), and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
>>>>>>> REPLACE
### P88 — F17
<<<<<<< FIND
  - VoxelBuilder and `unionNamed` keep the parts and warn when `UnionAsync` fails. The fallback carries the same props and gets a PrimaryPart.
=======
  - VoxelBuilder and `unionNamed` keep the parts and warn when `UnionAsync` fails. The fallback carries the same props, and its Model's PrimaryPart is its first box (VoxelBuilder since D9; `unionNamed` sets it as well).
>>>>>>> REPLACE
### P89 — F1
<<<<<<< FIND
  - The Sloop's 7 unions, the M2 Carriage/Barrel and the M4 chest Base/Lid are rebuilt until they are real unions (step 4.7), never shipped as a fallback.
=======
  - Only world pieces under `Workspace.Map` (steps 2-3) may ship as a reported fallback. Every union under `ServerStorage.ShipTemplates`, `ShipParts` and `LootModels` is rebuilt until it is real: the Sloop's 7 (step 4.7), the M2 Carriage/Barrel, the M3 figurehead and FlagEmblem unions, the M4 HatchCoaming and RackFrame, and the M4 chest Base/Lid. The ServerStorage count check (Build Order M2-M4) proves each milestone.
>>>>>>> REPLACE
### P90 — F5
<<<<<<< FIND
    - Float: collides 5 wide around a 4-wide body, which only affects ships.
  - Unions whose box would cover a path do not collide: GangplankTrim, the hut Walls/Roof, the Lighthouse upper parts, RackFrame [M4], Fronds [M4], and StallFrame/Awning [M6].
=======
    - Float: collides 5 wide around a 4-wide body, which only affects ships.
    - BollardTrim (3x3x3), the LampPost `Post` (2x5x2) and `LanternFrame`: they stand on the pier edges (BollardTrim x ±(8.5..11.5), posts x ±(10..12), LanternFrame above head height). They are beside the walk down the pier centre and clear of the gangplanks.
    - Barrel (3x3x3): decor beside the walk paths (pier edges at x ±(7.5..10.5), and beside and behind the hut). The pier walk between the edge pieces stays at least 15 studs wide.
  - Unions whose box would cover a path do not collide: GangplankTrim, the hut Walls/Roof, the Lighthouse upper parts, the Sloop's `HelmWheel`, `Bowsprit` and `Figurehead`, RackFrame [M4], Fronds [M4], and StallFrame/Awning [M6]. The HelmWheel box (x -3..3, y 8..14, z 25..26) covers the x ±3 helm legs; step 4.7 reads `wheel=false`. The FinishFlag and BerthSign Parts are non-colliding decor as well.
>>>>>>> REPLACE
### P91 — F21
<<<<<<< FIND
  - The playtester raycasts every gangplank and walks it.
=======
  - The playtester raycasts every gangplank (step 7). Walkthrough step 2 walks Berth1's, the only berth a solo harbor fills.
>>>>>>> REPLACE
### P92 — F4
<<<<<<< FIND
  - M1: HarborBounds sits 240 studs inside the edge walls (x ±560 vs ±800; z -860 vs -1100).
  - M5: OpenSeaBounds sits 200 studs inside the M5 walls.
=======
  - M1: HarborBounds sits 240 studs inside the edge walls (x ±560 vs ±800; z -860 vs -1100). On the south, open water reaches the wall at z 400 only beyond the cove arms (|x| > 260), so the bound there is z 160 (`ArmSpanX`, `OutsideArmsMaxZ`). Inside |x| 260 the beach closes the south. MaxZ 360 alone left 40 studs there.
  - A ship caught by the cap beside an arm's outer face (x ±260..280) turns toward (0,0,0) and may slide along the rock at 12 studs/s; nothing is harmed.
  - M5: OpenSeaBounds sits 200 studs inside the M5 walls on the west, east and north, and uses the same south cap.
>>>>>>> REPLACE
### P93 — F6
<<<<<<< FIND
  - The step-8 zone audit lists `Berth<N>.Bollard` under `buried` (inside BollardTrim), and may list non-colliding decor unions such as `Lighthouse.Gallery` under `phantomSlab`. Both are by design and go under VERIFICATION.
=======
  - The step-8 zone audit lists `Berth<N>.Bollard` under `buried` (inside BollardTrim). That is by design and goes under VERIFICATION. `phantomSlab` must be empty in M1: no M1 non-colliding part is 2 studs thin or less and 4 or more on its middle axis.
>>>>>>> REPLACE
=== NOT PATCHED ===
- none. F17: I patched only the text D9 makes wrong or redundant (the VoxelParts note, Build Order step 4.3 and the union-fallback risk). The `unionNamed` fallback still sets PrimaryPart itself; that line is redundant but harmless, so it stays.
=== WAITING ON AIDEN ===
- None
PATCHES COMPLETE