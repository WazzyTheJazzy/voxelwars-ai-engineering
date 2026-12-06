=== CYCLE 4 PATCHES ===
### P1 — header echoes cycle 4 (TYPE C, feature line)
<<<<<<< FIND
Cycle: 3 | Studio: 82314721-60c8-4931-bbb0-8aab7da281e5 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-003/roblox-architect.md
Architecture: inline below | Task: Continue the cycle-3 voxel re-spec of Hold Fast (TYPE B, full updated document). The architecture named above is your own round-3 draft from this cycle. Fix every finding in C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/a21bee03-065d-4500-af83-4e4174e5be54/scratchpad/respec_findings_r3.json with severity high or medium, and the low ones where cheap, applying the Game Master decisions below. Keep everything else as it is. Return the complete corrected document; it is filed verbatim over gamemaster/architecture.md.
Task type: B | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
=======
Cycle: 4 | Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-004/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C for M1 "Sail": re-decide the ship motion model after the play-test proved it unworkable (bug #14), fold in bugs #9-#13 and the queued corrections, as patches to the cycle-3 document.
Task type: C-SYSTEMIC | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
Feature: M1 motion model and deck replication lag (collision split, lag-tolerant aboard checks, helm exit, measured Speed)
>>>>>>> REPLACE
### P2 — originality carried forward (TYPE C)
<<<<<<< FIND
Originality source: online (roblox.com games API, 2026-09-24) plus rows carried from cycle 2 (rblxdb.com, roblox.com)
=======
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycle 4 changes no loop, metadata or place structure
>>>>>>> REPLACE
### P3 — part budget actuals
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 0 Hold Fast parts, plus 665 temporary parts that Build Order step 0 removes)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 4 adds 0)
>>>>>>> REPLACE
### P4 — place state is now built
<<<<<<< FIND
- **Place state.** The HOLD FAST place (placeId 111785691949117) holds only `Workspace.Baseplate`, the stock `Workspace.SpawnLocation` and `Workspace.VoxelShowcase` (13 models, 663 parts, attribute `Temporary`). It has no scripts, so nothing collides with this design's paths. Build Order step 0 clears it.
=======
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done.
>>>>>>> REPLACE
### P5 — cycle 4 changelog
<<<<<<< FIND
## Originality Check
=======
## Cycle 4 (M1 motion fix, TYPE C-SYSTEMIC)
M1 was built to the cycle-3 text: world 156 parts, Sloop 158, 16 scripts; review PASS, structural playtest 8/8, mirror gate clean. The computer-player could not finish the walkthrough. The Game Master's play sessions found why (reports in `gamemaster/reports/cycle-004/`). This revision changes 0 parts.
- **Motion model (bug #14, CRITICAL).**
  - Measured in Studio at 12 studs/s: the server's copy of a standing, client-owned character sits 3.3-4.5 studs aft of where its client holds it (0.27-0.38 s × speed), with or without DeckFollow. On its own client, the engine's platform carry alone holds it (0.00 drift in 5 s).
  - A copy displaced into aft-facing geometry is an immovable obstacle to the server solver. It shoved a hull with Speed 0 from z 86 to z -120 in about 10 s, and it put players near the stern outside AboardVolume.
  - Decision: keep the Dynamic, server-owned hull and take characters out of the server's ship physics:
    - collision group `Characters` (every character part, set by the server) does not collide with `Ships`;
    - each client puts only its own character in `LocalCharacter`, which does collide with `Ships`;
    - `BoardingService.isAboard` and `inReach` also test the copy moved forward by the deck velocity × `Boarding.LagLeadSeconds`;
    - a positive aboard read holds for `Boarding.AboardGraceSeconds`.
  - The Kinematic fallback and `Deck.FollowMode = "Delta"` are retired. Reasons and rejected options: Risk Areas, "HIGH: walking on a moving deck".
- **Helm exit (bug #10).** HelmSeat becomes CanCollide/CanQuery false. The deferred hand-back works in three steps:
  1. it waits for the SeatWeld to go;
  2. it places the character at `Helm.ExitOffset` (3, 8, 29.5) plus its stand height, with the deck's velocity;
  3. it hands the root back.
  - The synchronous `placeAtHelmExit` tried this cycle failed its guards in play and is replaced.
- **DeckFollow as built (bug #9).** Idle means no input and no active walk-to. The lock is taken only while standing and settled. The correction is horizontal only. New rows: `Deck.WalkToArriveStuds`, `Deck.SettledSpeed`. DeckFollow also sets the local collision group.
- **`Speed` is measured (bug #13).** A ship pinned on a buoy reads 0.
- **Buoy pins stay by design (item 3).** A bow 20 studs wide, steering at the next gate's centre, can pin on a passed gate's buoy. The HUD shows Speed 0, and the walkthrough's steering chunk turns away.
  - Round 2's Issue #3 (SeaHold's stale X/Z target) is not a cause: SeaHold has no X/Z force (`MaxAxesForce = (0, HoldForceY, 0)`).
- **UI (bug #11).** SailColumn moves to (0.72,0.20) and ReturnButton to (0.41,0.46), out of the desktop chat corner.
- **Ladder reach (bug #12): by design.** A character who climbs the truss steps onto the deck through the gangway gap, and that completes the Overboard step. The walkthrough swims to a water point instead of navigating to the ladder.
- **Walkthrough.**
  - The steering chunk (Client, with pin recovery) is a designed test transport.
  - The Under-way walk now runs on the Client.
  - Steps 3 and 5-10 follow the helm exit.
  - New checks: the collision groups, and a bug #14 regression check.
- **Folded in as built:** `Prompts.ServerSlackStuds`, `Boarding.ClimbMaxRootAboveHullY`, the HullBody friction rows, and Content's `HelmCommandIndex`/`TutorialStepIndex`/`MessageIndex`.
- **Corrections.**
  - The five M1 voxel assets exist (measured in Studio 2026-09-25) and lose "(to author)".
  - `UnionAsync` copies CanCollide only.

## Originality Check
>>>>>>> REPLACE
### P6 — Main registers the character groups
<<<<<<< FIND
  2. Register the collision groups `Ships` and `Gangplanks` idempotently (`IsCollisionGroupRegistered`). Then call `CollisionGroupSetCollidable("Ships","Gangplanks",false)` and `CollisionGroupSetCollidable("Ships","Ships",false)`; see Risk: harbor lanes.
=======
  2. Register the collision groups idempotently (`IsCollisionGroupRegistered`): `Ships`, `Gangplanks`, `Characters` and `LocalCharacter`. Then call `CollisionGroupSetCollidable(..., false)` for three pairs:
     - `("Ships","Gangplanks")` and `("Ships","Ships")` (see Risk: harbor lanes);
     - `("Characters","Ships")` (cycle 4, bug #14): on the server no character touches a ship. Each client's own character is `LocalCharacter`, which keeps every default and collides with ships.
>>>>>>> REPLACE
### P7 — Main binds characters
<<<<<<< FIND
- `PlayerAdded` calls `ShipRegistry.spawnFor`, `CourseService.reset` and `TutorialService.start`. After connecting, Main iterates `Players:GetPlayers()` for anyone already in. PlayerAdded fires before CharacterAdded, so every service guards a missing character.
=======
- `PlayerAdded` calls `ShipRegistry.spawnFor`, `CourseService.reset` and `TutorialService.start`.
  - It also connects `player.CharacterAdded` to `BoardingService.bindCharacter` (cycle 4), and runs it at once for a character already present. The connection is kept per player and dropped in PlayerRemoving.
  - After connecting, Main iterates `Players:GetPlayers()` for anyone already in. PlayerAdded fires before CharacterAdded, so every service guards a missing character.
>>>>>>> REPLACE
### P8 — ShipController: characters never touch ships on the server
<<<<<<< FIND
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
=======
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
- **Characters never touch ships on the server (cycle 4, bug #14).**
  - Why: the server's copy of a standing client-owned character trails a moving deck by speed × about 0.3-0.4 s. A copy displaced into a rail, lantern, pedestal or ramp is an immovable obstacle to the server solver; it shoved a stopped hull 200 studs.
  - How: on the server every character part is in `Characters` (`BoardingService.bindCharacter`), which does not collide with `Ships`. Each client moves only its own character to `LocalCharacter` (DeckFollow), which does.
  - Result: decks stay solid for the player who walks them. On the server a hull answers only to Helm_Command notches and to the world it hits (buoys, pier, arms, shore, EdgeWalls).
  - Ship-vs-ship contact stays one collision-group switch (`Ships`/`Ships`, off by design).
>>>>>>> REPLACE
### P9 — Speed is measured (bug #13)
<<<<<<< FIND
  7. Publish `Speed` and `HeadingDeg` at `Ship.AttributeHz`.
=======
  7. Publish at `Ship.AttributeHz`:
     - `HeadingDeg`, from the state;
     - `Speed`, the measured horizontal speed `(HullRoot.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude`, never the commanded `speed` (cycle 4, bug #13). A ship pinned on a buoy reads 0, so the HUD, the wake and the tutorial see the stop.
>>>>>>> REPLACE
### P10 — Kinematic fallback retired
<<<<<<< FIND
- Pre-designed fallback: `Ship.MotionMode = "Kinematic"`. The hull is anchored and the server `PivotTo`s it every Heartbeat from the same state, and DeckFollow switches to `"Delta"`. It is a contained TYPE C swap of ShipController and DeckFollow only, not built in M1. Its cost is visible stepping at the replication rate.
=======
- No fallback motion model (cycle 4). The Kinematic hull was retired, for four reasons:
  - it steps on every client at the property replication rate;
  - the engine's platform carry does not ride an anchored part moved by `PivotTo`;
  - it collides with nothing, so every buoy, pier, arm and shore contact would need server shapecasts;
  - it would not remove the replica lag from aboard checks.
  - See Risk Areas.
>>>>>>> REPLACE
### P11 — isAboard with lag lead and grace
<<<<<<< FIND
- `isAboard(player, ship)`: after the guard, `local seat = humanoid.SeatPart; return (seat ~= nil and VoxelParts.shipOf(seat) == ship) or ShipMath.inBox(ship.AboardVolume, root.Position)`.
=======
- `isAboard(player, ship)` (cycle 4, bug #14), after the guard:
  1. **Seated on this ship** (`seat ~= nil and VoxelParts.shipOf(seat) == ship`): true. A seated character is welded into the server-owned ship, so its server position is exact.
  2. **Standing.** The server's copy of a client-owned character trails a moving deck by speed × about 0.3-0.4 s. Test `ShipMath.inBox(ship.AboardVolume, p)` at two points; either one inside counts as aboard:
     - `p = root.Position`;
     - the lead point `p = root.Position + HullRoot:GetVelocityAtPosition(root.Position) * Boarding.LagLeadSeconds`.
     - On a stopped ship the two points coincide.
  3. **Grace.** A true result records `(ship, now)` for the player. A false result still returns true for that ship while both hold:
     - `now - at <= Boarding.AboardGraceSeconds`;
     - the root is at or above `World.SeaLevelY + Tutorial.OverboardY` (no grace in the water).
     - `clear(player)` drops the record.
>>>>>>> REPLACE
### P12 — inReach with lead, bindCharacter
<<<<<<< FIND
- `countAboard(ship)`: the owner in M1, the crew from M5.
=======
- `countAboard(ship)`: the owner in M1, the crew from M5.
- `inReach(root, holder, maxDistance)`: the server re-check in every prompt handler.
  - True when the root, or its lead point `root.Position + holder:GetVelocityAtPosition(root.Position) * Boarding.LagLeadSeconds`, is within `maxDistance + Prompts.ServerSlackStuds` of `holder.Position`.
  - Anchored holders (the pier bollards) have no velocity, so nothing changes for them (cycle 4).
- `bindCharacter(character)` (cycle 4, bug #14):
  - sets `CollisionGroup = "Characters"` on every BasePart of the character, and on each BasePart added later;
  - Main calls it on `CharacterAdded`.
  - On the server, no character can touch a ship, however far its copy trails the deck.
>>>>>>> REPLACE
### P13 — HelmSeat does not collide
<<<<<<< FIND
  - `HelmSeat:Sit(humanoid)`. HelmSeat has `CanTouch = false`, so touching it never seats anyone.
=======
  - `HelmSeat:Sit(humanoid)`. HelmSeat has `CanTouch = false`, so touching it never seats anyone. It is also CanCollide/CanQuery false (cycle 4), so nobody stands on its block. `Sit` seats the character regardless.
>>>>>>> REPLACE
### P14 — helm exit sequence (bug #10)
<<<<<<< FIND
- `HelmSeat:GetPropertyChangedSignal("Occupant")`: when the occupant leaves, it clears both attributes and **hands the character back**:
=======
- `HelmSeat:GetPropertyChangedSignal("Occupant")`: when the occupant leaves, it clears both attributes and runs the **helm exit** (cycle 4, bug #10). The exit is one deferred thread: `task.defer`, then one try per Heartbeat for up to `Helm.ExitRetrySeconds`.
  1. **Wait for the weld.** Proceed only once all of these hold:
     - `player.Parent` is set and the character guard passes;
     - the Humanoid is the one that sat, and `humanoid.SeatPart == nil`;
     - the state is not Dead;
     - `root:IsDescendantOf(workspace)` and `root.AssemblyRootPart == root`.
     - Why: when `Occupant` clears, the SeatWeld can still join the character to the ship. That is why the synchronous `placeAtHelmExit` in the Occupant handler (built in cycle 4) never ran. Remove it.
  2. **Place.**
     - `local exit = HullRoot.CFrame * CFrame.new(Balance.Helm.ExitOffset + Vector3.new(0, standHeight, 0))`, where standHeight = `HipHeight + root.Size.Y / 2` (plus the `Left Leg` height on R6).
     - `character:PivotTo(exit)`, then `root.AssemblyLinearVelocity = HullRoot:GetVelocityAtPosition(exit.Position)`.
     - The character faces the bow, on the quarterdeck starboard of HelmPedestal.
  3. **Hand back** in the same step, with the as-built guards below. In the exit this code runs inside the thread above, not in its own `task.defer`:
>>>>>>> REPLACE
### P15 — helm exit edge cases
<<<<<<< FIND
  Without this, the character stays server-owned after LeaveHelm: the player's input stops moving it, and DeckFollow's writes are ignored. Space, the mobile jump button and `LeaveHelm` all end up here.
=======
  Without this, the character stays server-owned after LeaveHelm: the player's input stops moving it, and DeckFollow's writes are ignored. Space, the mobile jump button and `LeaveHelm` all end up here.
  - If the guards never pass in time: no placement, and no hand-back unless the root heads its own assembly (never hand the ship to a client). Warn once.
  - Not placed: death, CharacterRemoving, respawn, PlayerRemoving, ship despawn and the refused-Sit undo. These clear the claim before the seat empties (as built).
  - Under way, the server places the character in its own ship frame, and the owner's view of the ship trails that frame. The owner therefore sees the character up to about 8 studs forward at 22 studs/s (about 4.5 at 12). That is still on the quarterdeck (z 18..32) in the ramp column x 2..4, clear of the pedestal and the rail blocks. The HelmWheel does not collide.
>>>>>>> REPLACE
### P16 — course credit uses the tolerant aboard rule
<<<<<<< FIND
- The course credits a player only when the hull is in the trigger AND that player is aboard. This is the M1 proof.
=======
- The course credits a player only when the hull is in the trigger AND that player is aboard. `BoardingService.isAboard` is exact while seated at the helm and lag-tolerant while standing (cycle 4). This is the M1 proof.
>>>>>>> REPLACE
### P17 — DeckFollow as built plus local collision
<<<<<<< FIND
- The engine's moving-platform support carries walking characters. `IdleLock` stops the slow slide while standing still, which is the failure players notice most.
- It runs on `RunService.PreSimulation` when `Deck.FollowMode == "IdleLock"`, the Humanoid is alive, `SeatPart == nil` and `FloorMaterial ~= Air`:
  1. Raycast down `Deck.GroundRayLength`. The `RaycastParams` exclude the character and set `RespectCanCollide = true`, so sails, anchors and non-colliding decor never count.
  2. If `result == nil` (for example on a deck edge while FloorMaterial is still not Air), clear the lock and return. Otherwise `local ship = VoxelParts.shipOf(result.Instance)`. The hit is usually a Part nested in `HullBody`, `Quarterdeck` or `QuarterdeckRamp`, which carry no tag. If there is a ship, `deck = ship.HullRoot`.
  3. Store and compare the lock by ship, never by hit part:
     - Idle (`MoveDirection.Magnitude < Deck.IdleMoveThreshold`) with a lock on this ship: `expected = deck.CFrame * stored`. If the drift is above `DriftToleranceStuds` and below `MaxSnapStuds`, set `root.CFrame = expected` and `root.AssemblyLinearVelocity = deck.AssemblyLinearVelocity`.
     - Idle with no lock on this ship: store `deck.CFrame:ToObjectSpace(root.CFrame)`.
     - Moving: clear the lock.
- `"Engine"` turns the assist off.
=======
- Two jobs: the local collision group (always) and the IdleLock (when `Deck.FollowMode == "IdleLock"`). It only ever moves or regroups the local character.
- **Local collision (cycle 4, bug #14).**
  - On `CharacterAdded`, and at once for a character already present, set `CollisionGroup = "LocalCharacter"` on every BasePart of the local character. Do the same for each BasePart added later (`DescendantAdded`).
  - Each part re-asserts the group on `GetPropertyChangedSignal("CollisionGroup")`, because the server's `Characters` write can arrive after the client's.
  - It runs in every FollowMode.
- **IdleLock (as built for bug #9).** The engine's platform carry moves walking and standing characters. The lock stops the slow slide of a standing character on a turning deck. Each `RunService.PreSimulation`, the lock is cleared and the step returns unless all four checks pass:
  1. **Standing.** The Humanoid is alive, `SeatPart == nil`, `FloorMaterial ~= Air`, and the state is Running, RunningNoPhysics or Landed.
  2. **Not walking.** `MoveDirection.Magnitude < Deck.IdleMoveThreshold`, and no walk-to is active.
     - A walk-to starts when `WalkToPoint` or `WalkToPart` changes. Sources: a server or client `Humanoid:MoveTo`, `character_navigation`, ClickToMove. None of them sets MoveDirection.
     - It ends on `MoveToFinished`, or 8 s after the last goal (the engine's MoveTo window). `MoveToFinished` is ignored in the frame a new goal was set, because ClickToMove chains waypoints.
     - Within `Deck.WalkToArriveStuds` of the goal (horizontal; a `WalkToPart` goal is taken in that part's space), it still counts as walking while the root moves at `Deck.SettledSpeed` or more relative to the deck.
  3. **On a ship.** A ray down `Deck.GroundRayLength` (excluding the character, `RespectCanCollide = true`) hits a part that `VoxelParts.shipOf` resolves to a ship. Then `deck = ship.HullRoot`.
  4. **Settled.** The root's vertical speed relative to `deck:GetVelocityAtPosition(root.Position)` is under `Deck.SettledSpeed`.
  - With no lock on this ship: store `deck.CFrame:ToObjectSpace(root.CFrame)`.
  - With a lock: measure the drift in the deck's X and Z only.
    - At `Deck.MaxSnapStuds` or more, re-lock where the root stands.
    - Above `Deck.DriftToleranceStuds`, set `root.CFrame = deck.CFrame * CFrame.new(stored.X, current.Y, stored.Z) * stored.Rotation`, and set the root velocity to the deck's X and Z with the root's own Y.
    - Height and vertical speed stay with physics, so a character always lands.
- Measured (cycle 4): the root settles at local Y 8.63 on the main deck; a server MoveTo walks 5.27 studs in 3 s; idle drift is 0.11 studs in 5 s moored.
- `"Engine"` turns the IdleLock off. The local collision stays.
>>>>>>> REPLACE
### P18 — M2 CannonSeat follows the helm exit
<<<<<<< FIND
  - When a CannonSeat occupant leaves, the character is handed back to its player (the HelmService rule, with the same deferred guard and `pcall`).
=======
  - When a CannonSeat occupant leaves, the HelmService exit applies (cycle 4). CannonSeat is CanCollide/CanQuery false. The deferred thread waits for the weld, places the character at the cannon's exit point with the deck's velocity (`Cannon.ExitOffset`, set by the M2 TYPE C), then hands the root back with the same guards and `pcall`.
>>>>>>> REPLACE
### P19 — as-built hull friction rows
<<<<<<< FIND
| Ship.HullDensity [M1] | number | 0.5 | ShipRegistry | set on HullBody's BaseParts only; floats near the waterline |
=======
| Ship.HullDensity [M1] | number | 0.5 | ShipRegistry | set on HullBody's BaseParts only; floats near the waterline |
| Ship.HullFriction / HullElasticity / HullFrictionWeight / HullElasticityWeight [M1] | number | 0.5 / 0 / 1 / 1 | ShipRegistry | the rest of HullBody's PhysicalProperties (as built) |
>>>>>>> REPLACE
### P20 — MotionMode row
<<<<<<< FIND
| Ship.MotionMode [M1] | string | "Dynamic" | ShipController | "Kinematic" is the unbuilt fallback |
=======
| Ship.MotionMode [M1] | string | "Dynamic" | ShipController | the only motion model; "Kinematic" was retired in cycle 4 (Risk: walking on a moving deck); any other value warns and runs Dynamic |
>>>>>>> REPLACE
### P21 — FollowMode row
<<<<<<< FIND
| Deck.FollowMode [M1] | string | "IdleLock" | DeckFollow | "Engine" turns the assist off |
=======
| Deck.FollowMode [M1] | string | "IdleLock" | DeckFollow | "Engine" turns the IdleLock off; the local collision group applies in every mode ("Delta" retired in cycle 4) |
>>>>>>> REPLACE
### P22 — Deck and Helm rows as built
<<<<<<< FIND
| Deck.IdleMoveThreshold [M1] | number | 0.1 | DeckFollow | idle vs walking |
| Helm.PromptMaxDistance [M1] | number | 10 | HelmService | reach |
=======
| Deck.IdleMoveThreshold [M1] | number | 0.1 | DeckFollow | idle vs walking by input |
| Deck.WalkToArriveStuds [M1] | number | 1.5 | DeckFollow | a MoveTo goal this close (horizontal) ends the walk once the root has settled (cycle 4, bug #9) |
| Deck.SettledSpeed [M1] | number | 1 | DeckFollow | studs/s relative to the deck; no lock while landing (vertical) or still arriving (horizontal) (cycle 4, bug #9) |
| Helm.PromptMaxDistance [M1] | number | 10 | HelmService | reach |
| Helm.ExitOffset [M1] | Vector3 | (3, 8, 29.5) | HelmService | quarterdeck top starboard of HelmPedestal; every seat exit stands the character here, plus its stand height (cycle 4, bug #10) |
| Helm.ExitRetrySeconds [M1] | number | 0.5 | HelmService | the exit waits up to this long for the SeatWeld to go before it places and hands back |
>>>>>>> REPLACE
### P23 — ladder reach stays (bug #12)
<<<<<<< FIND
| Boarding.ClimbPromptMaxDistance [M1] | number | 8 | BoardingService | reach from the water |
=======
| Boarding.ClimbPromptMaxDistance [M1] | number | 8 | BoardingService | reach from the water, measured from the ladder centre (y -1); a character who climbs the truss steps onto the deck through the gangway gap instead (bug #12, by design) |
>>>>>>> REPLACE
### P24 — lag and as-built boarding rows
<<<<<<< FIND
| Boarding.AboardCheckHz [M1] | number | 10 | BoardingService | freshness |
=======
| Boarding.AboardCheckHz [M1] | number | 10 | BoardingService | freshness |
| Boarding.ClimbMaxRootAboveHullY [M1] | number | 5 | BoardingService | ClimbPrompt works only while the root is below HullRoot Y + this: a rescue from the water, not a deck teleport (as built) |
| Boarding.LagLeadSeconds [M1] | number | 0.6 | BoardingService | isAboard and inReach also test the character moved forward by deck velocity × this; the server's copy trails a moving deck by 0.27-0.38 s in Studio (cycle 4, bug #14), plus about 0.2 s for live ping |
| Boarding.AboardGraceSeconds [M1] | number | 1 | BoardingService | a positive aboard read holds this long (never below the water line), so one late copy never clears AboardShipId or starts StopWhenEmpty |
| Prompts.ServerSlackStuds [M1] | number | 6 | BoardingService.inReach | server re-check of prompt reach: MaxActivationDistance + this (as built) |
>>>>>>> REPLACE
### P25 — Content reverse lookups as built
<<<<<<< FIND
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
=======
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
- Reverse lookups built from the rows (as built; not tables of their own): `HelmCommandIndex`, `TutorialStepIndex` and `MessageIndex` (Id → row index). Every `Ui_Notify` sender and the steering chunk use them.
>>>>>>> REPLACE
### P26 — union props sentence corrected
<<<<<<< FIND
- **Union props.** A union inherits CanCollide, CanQuery and Massless from its first box. After the union exists, set explicitly each prop the tables below name.
=======
- **Union props.** `UnionAsync` copies CanCollide from the first box, but not CanQuery, CanTouch or Massless: the new UnionOperation starts at the engine defaults for those. After the union exists, set explicitly each prop the tables below name:
  - `unionNamed` applies its `props`;
  - step 3 "Finally" sets CanTouch false under `Workspace.Map`;
  - ShipRegistry sets Massless on ship unions at spawn.
>>>>>>> REPLACE
### P27 — Gangplank and BerthSign exist
<<<<<<< FIND
| Berth<N>.Gangplank + GangplankTrim | Gangplank.json (to author) | union, flattened | 2 | Berth table |
| Berth<N>.BerthSign (Board, Post) | BerthSign.json (to author) | parts | 2 | Berth table |
=======
| Berth<N>.Gangplank + GangplankTrim | Gangplank.json | union, flattened | 2 | Berth table |
| Berth<N>.BerthSign (Board, Post) | BerthSign.json | parts | 2 | Berth table |
>>>>>>> REPLACE
### P28 — FinishFlag and Boulder exist
<<<<<<< FIND
| FinishGate.FlagLeft / FlagRight | FinishFlag.json (to author) | union (every named part is one box, so 3 Parts) | 3 each = 6 | `CFrame.new(-56,0,-600) * CFrame.Angles(0, math.pi, 0)`; `CFrame.new(56,0,-600)` |
| Shore.Boulder1..6 | Boulder.json (to author) | union, 1 each | 6 | Shore Key objects |
=======
| FinishGate.FlagLeft / FlagRight | FinishFlag.json | union (every named part is one box, so 3 Parts) | 3 each = 6 | `CFrame.new(-56,0,-600) * CFrame.Angles(0, math.pi, 0)`; `CFrame.new(56,0,-600)` |
| Shore.Boulder1..6 | Boulder.json | union, 1 each | 6 | Shore Key objects |
>>>>>>> REPLACE
### P29 — M1 asset specs delivered
<<<<<<< FIND
- **M1:**
=======
- **M1** (all five exist: authored in the cycle-4 voxel-kit task and measured in Studio on 2026-09-25; the box specs below stay the contract for any rebuild):
>>>>>>> REPLACE
### P30 — Shore assets
<<<<<<< FIND
- **Part count:** 30. **Voxel assets:** Boulder (to author). **Assets:** none.
=======
- **Part count:** 30. **Voxel assets:** Boulder. **Assets:** none.
>>>>>>> REPLACE
### P31 — HarborCove assets
<<<<<<< FIND
- **Voxel assets:** PierSection, Bollard, LampPost, HarbormasterHut, Lighthouse, Barrel, Crate. To author: Gangplank, BerthSign (see above). **Assets:** none.
=======
- **Voxel assets:** PierSection, Bollard, LampPost, HarbormasterHut, Lighthouse, Barrel, Crate, Gangplank, BerthSign. **Assets:** none.
>>>>>>> REPLACE
### P32 — BuoyCourse assets
<<<<<<< FIND
- **Part count:** 27. **Voxel assets:** Buoy; to author: FinishFlag. **Assets:** none.
=======
- **Part count:** 27. **Voxel assets:** Buoy, FinishFlag. **Assets:** none.
>>>>>>> REPLACE
### P33 — template HelmSeat props (world-builder)
<<<<<<< FIND
  - `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), facing -Z. Transparency 1, CanTouch false, Massless.
=======
  - `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), facing -Z. Transparency 1, **CanCollide false, CanQuery false** (cycle 4, bug #10: an exiting character stood on the colliding block; `Sit()` seats regardless), CanTouch false, Massless.
>>>>>>> REPLACE
### P34 — ReturnButton out of the chat corner
<<<<<<< FIND
  ReturnButton    TextButton Pos (0.02,0.12) Size (0.16,0.12)  "⤴ Ship"
=======
  ReturnButton    TextButton Pos (0.41,0.46) Size (0.18,0.13)  "⤴ Ship"   (cycle 4: out of the desktop chat corner, above ActionButton)
>>>>>>> REPLACE
### P35 — SailColumn moved right (bug #11)
<<<<<<< FIND
    SailColumn    Frame Pos (0.02,0.20) Size (0.11,0.42)
=======
    SailColumn    Frame Pos (0.72,0.20) Size (0.11,0.42)   (cycle 4, bug #11: the desktop chat window covered it at (0.02,0.20))
>>>>>>> REPLACE
### P36 — CoreGui keep-out zones
<<<<<<< FIND
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
=======
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **CoreGui corners (cycle 4, bug #11).** Nothing interactive sits in these two areas:
  - x < 0.30 and y < 0.45 (the desktop TextChatService window, top-left);
  - x > 0.80 and y < 0.12 (the player list and menu, top-right).
  - The ui-designer checks both moved elements at 1651x1153 on desktop and on a phone.
>>>>>>> REPLACE
### P37 — Script Modifications for cycle 4
<<<<<<< FIND
Nothing is built yet, so "CURRENTLY" means the cycle-2 design.
=======
**Cycle 4** (M1 is built; CURRENTLY = the as-built mirror of 2026-09-25).
- **Main.**
  - CURRENTLY: registers `Ships` and `Gangplanks`; no character hook.
  - CHANGE: also registers `Characters` and `LocalCharacter`, with Characters-Ships non-colliding; `CharacterAdded` → `BoardingService.bindCharacter`.
  - EDGE CASES: groups already registered in Edit are skipped; a character present before the hook is bound at once.
- **BoardingService.**
  - CURRENTLY: `isAboard` = seat or raw `inBox`; `inReach` = raw distance + ServerSlackStuds.
  - CHANGE: the lead point and the grace in `isAboard`; the lead point in `inReach`; new `bindCharacter`.
  - READS: Boarding.LagLeadSeconds, Boarding.AboardGraceSeconds, Prompts.ServerSlackStuds, World.SeaLevelY, Tutorial.OverboardY.
  - EDGE CASES:
    - a stopped ship makes both points one;
    - there is no grace in the water;
    - `clear(player)` drops the grace record;
    - anchored holders have no lead.
- **HelmService.**
  - CURRENTLY: the deferred hand-back, plus the unreviewed synchronous `placeAtHelmExit` in Studio.
  - CHANGE: the three-step helm exit in one deferred thread. Reuse `placeAtHelmExit`'s stand-height math; delete its synchronous call.
  - READS: Helm.ExitOffset, Helm.ExitRetrySeconds.
  - EDGE CASES:
    - death or removal never places;
    - a weld that never clears is never handed back;
    - a moored exit lands at the same point, with no fling.
- **ShipController.**
  - CHANGE: `Speed` is measured (bug #13). The MotionMode warning stays.
  - EDGE CASES: a pinned ship reads 0 with the sails set, so the wake stops and WalkUnderWay does not count.
- **DeckFollow.** CHANGE: the local collision block. The IdleLock stays as built (bug #9).
- **HudController.** CHANGE: the SailColumn and ReturnButton positions (UI Brief).
- **Balance.** The cycle-4 rows in Config.
- **Unchanged code:** CourseService, TutorialService, ShipRegistry, ShipVisuals, Content, ShipMath, VoxelParts, RateLimiter.
  - CourseService's owner-aboard rule and TutorialService's checks pick up the tolerant `isAboard` and the measured `Speed` through the calls they already make.

**Cycle 3 (historical):** "CURRENTLY" meant the cycle-2 design.
>>>>>>> REPLACE
### P38 — Build Order step 1 groups
<<<<<<< FIND
   - the collision groups `Ships` and `Gangplanks`, registered in Edit, with Ships-Gangplanks and Ships-Ships non-colliding.
=======
   - the collision groups `Ships`, `Gangplanks`, `Characters` and `LocalCharacter`, registered in Edit. Ships-Gangplanks, Ships-Ships and Characters-Ships are non-colliding. Cycle 4 added the two character groups.
>>>>>>> REPLACE
### P39 — Build Order step 4.4 HelmSeat
<<<<<<< FIND
      Set HelmPedestal to CanCollide true and CanQuery true.
=======
      Set HelmPedestal to CanCollide true and CanQuery true, and HelmSeat to CanCollide false and CanQuery false (cycle 4, bug #10).
>>>>>>> REPLACE
### P40 — cross-check the groups
<<<<<<< FIND
   - `Lighting.Brightness > 0`.
=======
   - `Lighting.Brightness > 0`.
   - Collision groups (cycle 4):
     - `PhysicsService:CollisionGroupsAreCollidable("Characters", "Ships")` is false;
     - `("LocalCharacter", "Ships")` is true;
     - `("Ships", "Ships")` and `("Ships", "Gangplanks")` are false;
     - the template `HelmSeat` is CanCollide false and CanQuery false.
>>>>>>> REPLACE
### P41 — M1 fix round build order
<<<<<<< FIND
**Later milestones (each a TYPE C unless noted)**
=======
**M1 fix round (cycle 4, C-SYSTEMIC; 0 parts)**
1. **world-builder (Edit):**
   - register `Characters` and `LocalCharacter`, and set Characters-Ships non-colliding;
   - on `ServerStorage.ShipTemplates.Sloop.HelmSeat`, set CanCollide false and CanQuery false.
   - Nothing else in the world changes.
2. **luau-scripter:** Balance (the cycle-4 rows), Main, BoardingService, HelmService, ShipController, DeckFollow and HudController, per Script Modifications (cycle 4).
3. **luau-reviewer**, then **ui-designer** (the two moved elements, on desktop and phone), then **roblox-playtester** with the step-7 collision-group line.
4. **Game Master bug #14 reproduction**, before the computer-player:
   - At half sail, leave the helm. Run the Under-way walk (Client) to (0, 11, 30.5), next to SternLantern, and stand still for 10 s. Expect the Server's hull speed at 12 ± 1.5 and `AboardShipId` set at every read.
   - Retake the helm, drop anchor, leave the helm, and stand at the same spot for 10 s. Expect the hull's horizontal speed under 1.
5. **computer-player** with the updated walkthrough.

**Later milestones (each a TYPE C unless noted)**
>>>>>>> REPLACE
### P42 — Part Budget actuals
<<<<<<< FIND
Existing actuals before this cycle: Shore 0, HarborCove 0, BuoyCourse 0. Nothing is built for Hold Fast. The place holds 665 temporary parts (Baseplate 1, SpawnLocation 1, VoxelShowcase 663), all removed in step 0. Counts are BaseParts after the listed unions.
=======
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks. Cycle 4 changes no part. Counts are BaseParts after the listed unions.
>>>>>>> REPLACE
### P43 — server snippet reads a trailing copy
<<<<<<< FIND
Deck-local position and ownership (steps 1, 3, 6 and 8):
=======
Deck-local position and ownership, Server view (steps 1, 3, 6 and 8). Under way, the Server's copy of a standing character trails the deck by speed × about 0.4 s (bug #14). Use this snippet for ownership, mass and speed, and use the Client snippet below for deck positions:
>>>>>>> REPLACE
### P44 — Client deck-local snippet
<<<<<<< FIND
Ship-relative world point, **for a moored or anchored ship only** (steps 2 and 8). Replace `<x>`, `<y>`, `<z>`, then pass the result to `AgentControl.moveTo` as a Vector3:
=======
Deck-local position, Client (`datamodel_type: "Client"`; steps 2, 6 and 8), in the owner's own view of the ship:
```lua
local p = game:GetService("Players").LocalPlayer
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if not (ship and root and hum) then return "missing ship or character" end
local l = ship.HullRoot.CFrame:PointToObjectSpace(root.Position)
return string.format("client local=(%.2f,%.2f,%.2f) state=%s group=%s aboard=%s", l.X, l.Y, l.Z,
	hum:GetState().Name, root.CollisionGroup, tostring(p:GetAttribute("AboardShipId")))
```

Ship-relative world point, **for a moored or anchored ship only** (steps 2 and 8). Replace `<x>`, `<y>`, `<z>`, then pass the result to `AgentControl.moveTo` as a Vector3:
>>>>>>> REPLACE
### P45 — Under-way walk runs on the Client
<<<<<<< FIND
Under-way walk, **for a moving ship** (steps 6 and 7), and for short deck legs on an anchored ship (step 8). Run it with `execute_luau`, `datamodel_type: "Server"`, after editing `LEGS`. Each leg is a ship-local Vector3 or the name of a ship Part. A named leg that is missing or is not a BasePart is reported and skipped.
=======
Under-way walk, **for a moving ship** (steps 6 and 7), and for short deck legs on an anchored ship (step 8). Run it with `execute_luau`, `datamodel_type: "Client"` (cycle 4), after editing `LEGS`.
- The owning client walks its own character and measures arrival in its own view of the ship. On the Server the character's copy trails a moving deck (bug #14), so a server-side arrival check never registers under way.
- Each leg is a ship-local Vector3 or the name of a ship Part. A named leg that is missing or is not a BasePart is reported and skipped.
>>>>>>> REPLACE
### P46 — transport note
<<<<<<< FIND
- It is the designed transport for a moving deck; report its use.
=======
- It is the designed transport for a moving deck; report its use. Never run it alongside a steering chunk call.
>>>>>>> REPLACE
### P47 — walk chunk: step-6 legs, LocalPlayer
<<<<<<< FIND
local LEGS: { any } = { Vector3.new(3, 11, 29.5), Vector3.new(3, 11, 24), Vector3.new(0, 8, 14), Vector3.new(4, 8, -8) }
local p = game:GetService("Players"):GetPlayers()[1]
=======
local LEGS: { any } = { Vector3.new(3, 11, 24), Vector3.new(0, 8, 14), Vector3.new(4, 8, -8) }
local p = game:GetService("Players").LocalPlayer
>>>>>>> REPLACE
### P48 — steering rule points at the chunk
<<<<<<< FIND
- **Steering rule.** Read the ship attribute `NextGateRelDeg`, and stay at half sail (notch 1, 12 studs/s). Set the rudder by pressing RudderRight or RudderLeft until the ship's `RudderNotch` matches:
=======
- **Steering rule.** The steering chunk below applies this rule; follow it by hand only as a fallback. Read the ship attribute `NextGateRelDeg`, and stay at half sail (notch 1, 12 studs/s). Set the rudder by pressing RudderRight or RudderLeft until the ship's `RudderNotch` matches:
>>>>>>> REPLACE
### P49 — steering chunk as a designed test transport
<<<<<<< FIND
  Before Gate1, while HullRoot z > 60, the attribute points up the berth lane (the lane exit) and reads about 0.
=======
  Before Gate1, while HullRoot z > 60, the attribute points up the berth lane (the lane exit) and reads about 0.
- **Steering chunk (a designed test transport, like the Under-way walk; cycle 4).**
  - Why: an agent's 10-25 s round trip per correction swings the heading 60-150° at half sail (about 6°/s at full rudder). The rule cannot be followed by hand.
  - How to run: `execute_luau`, `datamodel_type: "Client"`, while `AtHelm` is true. Every 0.2 s it applies the rule and presses `Remotes.Helm_Command` through `Content.HelmCommandIndex`, exactly as the HelmPanel buttons do, so the server path is a player's. Report every use.
  - Modes:
    - `MODE = "aim"` (step 6): centres the rudder and returns "aimed" once `NextGateRelDeg` has held within ±5 for 1 s.
    - `MODE = "gate"` (steps 5 and 10): returns "gate reached" at `CourseGate >= UNTIL_GATE` or `CourseComplete`.
  - Pin recovery: with the sails set and the anchor up, a hull slower than 1.5 studs/s for 2 s is pinned (a buoy, the pier or an arm stops a ship by design).
    - The chunk then turns hard away from the nearest buoy within 40 studs for 5 s, or toward the next gate's side if no buoy is that close. Then it resumes the rule.
    - The fourth recovery in one call returns "stuck". Report it with the output.
  - One chunk at a time:
    - each call writes a new `SteerRun` attribute on the local player, and an older call that is still looping ends ("superseded");
    - press no helm key while a call runs. All Helm_Command indices share one 0.15 s rate-limit key, so interleaved presses drop each other. This may explain round 2's control lockout.
```lua
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10); call again on "timeout"
local UNTIL_GATE = 4
local SECONDS = 45
local PIN_SPEED, PIN_SECONDS, RECOVER_SECONDS, BUOY_NEAR, MAX_RECOVERIES = 1.5, 2, 5, 40, 3
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local helm = ReplicatedStorage.Remotes.Helm_Command
local lp = Players.LocalPlayer
local ships = workspace:FindFirstChild("Ships")
local ship = ships and ships:FindFirstChild("Ship_" .. lp.UserId)
if not ship then return "no ship" end
if lp:GetAttribute("AtHelm") ~= true then return "not at helm" end
local hull = ship:WaitForChild("HullRoot")
local index = Content.HelmCommandIndex
local gap = Balance.RemoteCooldowns.Helm_Command + 0.1
local run = (lp:GetAttribute("SteerRun") or 0) + 1
lp:SetAttribute("SteerRun", run) -- an older call still looping sees this and stops
local function wanted(rel)
	if rel > 20 then return 2 elseif rel > 5 then return 1 elseif rel >= -5 then return 0 elseif rel >= -20 then return -1 end
	return -2
end
local function press(id)
	helm:FireServer(index[id])
	task.wait(gap)
end
local function steerTo(target)
	local notch = ship:GetAttribute("RudderNotch") or 0
	if target == notch then return false end
	press(if target == 0 then "RudderCenter" elseif target > notch then "RudderRight" else "RudderLeft")
	return true
end
local function awayFromPin() -- +2 turns to starboard
	local best, bestDistance = nil, BUOY_NEAR
	for _, buoy in CollectionService:GetTagged("Buoy") do
		if buoy:IsA("Model") then
			local position = buoy:GetPivot().Position
			local distance = (position - hull.Position).Magnitude
			if distance < bestDistance then best, bestDistance = position, distance end
		end
	end
	if best then return if hull.CFrame:PointToObjectSpace(best).X < 0 then 2 else -2 end
	return if (ship:GetAttribute("NextGateRelDeg") or 0) < 0 then -2 else 2
end
local started, presses, recoveries, result = os.clock(), 0, 0, "timeout"
local aimedSince, stillSince, recoverUntil, recoverNotch = nil, nil, nil, 0
while os.clock() - started < SECONDS do
	if lp:GetAttribute("SteerRun") ~= run then result = "superseded" break end
	if lp:GetAttribute("AtHelm") ~= true then result = "left helm" break end
	if MODE == "gate" and (lp:GetAttribute("CourseComplete") == true or (lp:GetAttribute("CourseGate") or 0) >= UNTIL_GATE) then
		result = "gate reached"
		break
	end
	local now = os.clock()
	local sailing = (ship:GetAttribute("SailNotch") or 0) >= 1 and ship:GetAttribute("AnchorDown") ~= true
	local flat = (hull.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	stillSince = if sailing and flat < PIN_SPEED then (stillSince or now) else nil
	if recoverUntil == nil and stillSince ~= nil and now - stillSince >= PIN_SECONDS then
		recoveries += 1
		if recoveries > MAX_RECOVERIES then result = "stuck" break end
		recoverUntil, recoverNotch, stillSince, aimedSince = now + RECOVER_SECONDS, awayFromPin(), nil, nil
	end
	local target
	if recoverUntil ~= nil and now < recoverUntil then
		target = recoverNotch
	else
		recoverUntil = nil
		local rel = ship:GetAttribute("NextGateRelDeg") or 0
		if MODE == "aim" and math.abs(rel) <= 5 then
			aimedSince = aimedSince or now
			if now - aimedSince >= 1 then
				press("RudderCenter")
				presses += 1
				result = "aimed"
				break
			end
		elseif MODE == "aim" then
			aimedSince = nil
		end
		target = wanted(rel)
	end
	if steerTo(target) then presses += 1 else task.wait(0.2) end
end
return string.format("steer %s: %s after %.0f s, presses=%d, recoveries=%d, CourseGate=%s CourseComplete=%s NextGateRelDeg=%.1f RudderNotch=%s Speed=%.1f",
	MODE, result, os.clock() - started, presses, recoveries, tostring(lp:GetAttribute("CourseGate")),
	tostring(lp:GetAttribute("CourseComplete")), ship:GetAttribute("NextGateRelDeg") or 0,
	tostring(ship:GetAttribute("RudderNotch")), ship:GetAttribute("Speed") or 0)
```
>>>>>>> REPLACE
### P50 — navigation targets
<<<<<<< FIND
  - Navigate only to these BaseParts: `HelmPedestal`, `LadderPort`, `LadderStarboard`, `Berth<N>.Bollard`, `Berth<N>.Gangplank`. Otherwise use ship-relative points.
  - `character_navigation` and `AgentControl.moveTo` are for a moored or anchored ship only: steps 2, 3 and 9, the overboard point in step 8, and step 10 before the anchor rises. Under way (steps 6 and 7) and for the helm exit legs in step 8, use the Under-way walk chunk. moveTo counts arrival at a 3D distance of 4, which is too coarse for legs about 3 studs long.
  - Every quarterdeck-to-main-deck leg passes (0, 8, 14). The QuarterdeckRails front blocks leave only the ramp opening at x -4..4, and HelmPedestal (x -1..1, z 26..28) collides, so a leg from the helm first sidesteps to (±3, 11, 29.5), then goes to (±3, 11, 24).
=======
  - Navigate only to these BaseParts: `Berth<N>.Bollard`, `Berth<N>.Gangplank`. Everything else is a ship-relative point:
    - the helm approach (3, 11, 24): HelmPedestal collides, so navigating to it reports Path Blocked;
    - the ladder water points (∓13, 0, 0): navigating to a ladder climbs the truss.
  - `character_navigation` and `AgentControl.moveTo` are for a moored or anchored ship only: steps 2, 3 and 9, the overboard point in step 8, and step 10 before the anchor rises.
    - Under way (steps 6 and 7), and for the deck legs in step 8, use the Under-way walk (Client).
    - moveTo counts arrival at a 3D distance of 4, which is too coarse for legs about 3 studs long.
  - Every quarterdeck-to-main-deck leg passes (0, 8, 14). The QuarterdeckRails front blocks leave only the ramp opening at x -4..4, and HelmPedestal (x -1..1, z 26..28) collides. The helm exit stands you at (3, ~11.6, 29.5), so legs from the helm start with (3, 11, 24).
>>>>>>> REPLACE
### P51 — buoy pin hazard
<<<<<<< FIND
- `Workspace.Map.BuoyCourse`: open water. Hitting a cove arm or a buoy stops the ship; steer away.
=======
- `Workspace.Map.BuoyCourse`: open water. Hitting a cove arm or a buoy stops the ship; steer away.
  - A ship steering at the next gate's centre from near a passed gate can pin its bow (20 wide) on that gate's buoy. In round 2 it pinned on Gate2 BuoyRight (-10,0,-200) on the way to Gate3.
  - `Speed` then reads 0 with the sails set, and the steering chunk turns away after 2 s. This is not a bug.
>>>>>>> REPLACE
### P52 — step 2 group checks
<<<<<<< FIND
   - Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
=======
   - Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
   - Collision groups (bug #14):
     - the Client snippet shows `group=LocalCharacter`;
     - on the Server, `p.Character.HumanoidRootPart.CollisionGroup == "Characters"` and `PhysicsService:CollisionGroupsAreCollidable("Characters", "Ships") == false`.
>>>>>>> REPLACE
### P53 — step 3 navigates to the helm approach point
<<<<<<< FIND
3. Navigate to `Workspace.Ships.Ship_<UserId>.HelmPedestal` (moored). You arrive on the quarterdeck in front of it, through the ramp opening. Press E, or click `ShipHud.ActionButton`. Expect:
=======
3. Navigate to the ship-relative point (3, 11, 24) on the quarterdeck (moored), about 4.5 studs from `Workspace.Ships.Ship_<UserId>.HelmPedestal`, arriving through the ramp opening. The pedestal itself collides, so navigating to it reports Path Blocked. Press E, or click `ShipHud.ActionButton`. Expect:
>>>>>>> REPLACE
### P54 — steps 5-10 for the new transports and helm exit
<<<<<<< FIND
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
=======
5. Leave the lane and pass Gate1.
   - Run the steering chunk with `MODE = "gate"`, `UNTIL_GATE = 1`. In the berth lane `NextGateRelDeg` reads about 0 (the lane exit), so the chunk holds the rudder centred until z 60, then steers to Gate1.
   - Expect `CourseGate=1` within 60 s of step 4, and `TutorialStep=5`.
6. Walk the deck under way.
   - Still at the helm, run the steering chunk with `MODE = "aim"`. It returns "aimed" once `NextGateRelDeg` has held within ±5 for 1 s, with the rudder centred.
   - The ship then runs unattended at 12 studs/s on Gate2's centre line for 40-70 s, clear of every buoy; the finish flags do not collide. It may cross Gate2 with you aboard, so `CourseGate` may read 2 by step 7.
   - Click `LeaveHelmButton`. Within 1 s expect:
     - `AtHelm=false`, and ship `Speed` 12 ± 1.5 (the sails stay set);
     - Server snippet: `charOwner=<player name>` and `owner=nil`;
     - Client snippet: local x 3 ± 1, y 11..12.5, z 24..30.5 (the exit point, seen up to about 5 studs forward on the owner's screen); state Running or Landed, never Freefall for more than 1 s.
   - Read `AboardShipId` three times over 3 s. Expect `Ship_<UserId>` every time.
   - Run the Under-way walk (Client) with `LEGS = { (3, 11, 24), (0, 8, 14), (4, 8, -8) }`. The legs go forward past the pedestal's starboard side, down the ramp, then starboard of the mast and aft of the Capstan: about 38 studs of deck travel. Expect `TutorialStep=6` and `AboardShipId` unchanged.
   - The deck test: stand still for 10 s and read the Client snippet twice, 10 s apart. Expect a horizontal change under 1.0 stud. Meanwhile the Server reads ship `Speed` 12 ± 1.5 and `AboardShipId` set at every read. This is the bug #14 regression check: a character's copy must not push the hull.
7. Run the Under-way walk (Client) with `LEGS = { (0, 8, 14), (3, 11, 24) }` (the ship is still moving). Press E (HelmPrompt; the pedestal is about 4.5 studs away) and expect `AtHelm=true`. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, and `TutorialStep=7`.
8. Go overboard (the ship is anchored).
   - Click `LeaveHelmButton`. The Client snippet shows about (3, 11.6, 29.5).
   - Run the Under-way walk (Client) with `LEGS = { (3, 11, 24), (0, 8, 14), (-6, 8, 3) }`: forward past the pedestal, down the ramp, then into the port gangway gap, clear of LadderPort at local z -1..1.
   - Do not use `AgentControl.moveTo` for these legs: it counts arrival at a 3D distance of 4.
   - Compute the ship-relative point (-16, 5, 3), past the deck edge in the gap, with the moored/anchored snippet. Call `AgentControl.moveTo(<name>, point, 4)` (a 4 s timeout). The character drops into the water.
     - Expect root Y < 0 and `InWater=true` within 3 s.
     - The anchored hull's horizontal speed stays below 1 throughout.
   - If the character cannot leave the deck in 2 tries, use `AgentControl.teleport(name, (ship.LadderPort.CFrame * CFrame.new(-4, -3, 0)).Position)` and report it as a fallback.
9. Swim back.
   - Navigate to the ship-relative water point (-13, 0, 0) beside `LadderPort` (moored/anchored snippet). Press E (ClimbPrompt), or click `ShipHud.ActionButton`.
   - If navigation climbs the truss instead, navigate to the ship-relative (-6, 8, 0) through the port gangway gap. Being aboard again completes the step either way (bug #12).
   - Expect `AboardShipId` set and `TutorialStep=8`.
10. Finish the course.
    - Navigate to the ship-relative (3, 11, 24) (anchored ship, as in step 3), then press E.
    - Click `AnchorButton` (raise). `SailNotch` survives anchoring, so aim for notch 1: click `SailUpButton` only if it reads 0, and `SailDownButton` if it reads 2.
    - Run the steering chunk with `MODE = "gate"`, `UNTIL_GATE = 4`. Call it again on "timeout" (each call runs at most 45 s), up to 180 s in all.
      - The distance from the step-7 anchorage varies. If `CourseGate` already reads 2 or 3, the ship may first turn back.
      - The chunk recovers pins on a passed gate's buoy.
    - Expect `CourseGate` to reach 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
>>>>>>> REPLACE
### P55 — aborts: drive failure only in the lane; push regression
<<<<<<< FIND
- `SailNotch >= 1` and `AnchorDown=false`, but `Speed` stays 0 for 10 s;
=======
- `SailNotch >= 1` and `AnchorDown=false` in the berth lane (steps 4-5, before Gate1), but `Speed` stays 0 for 10 s. Nothing pins a ship there, so the drive is broken;
- the hull's horizontal speed stays above 1.5 for 5 s while `AnchorDown=true`, or it runs above 14 studs/s at `SailNotch` 1. A character is pushing it: bug #14 is back;
>>>>>>> REPLACE
### P56 — Risk: the motion decision
<<<<<<< FIND
- **HIGH: walking on a moving deck.**
  - Decision: a server-owned constraint ship with engine platform support, plus the client IdleLock (DeckFollow, keyed by `VoxelParts.shipOf`). Speeds are at most 22 studs/s and turn rates at most 10°/s.
  - The voxel deck is 78 Parts + 1 union + 3 Parts in one welded assembly. The plank tops are coplanar at Y 5 and Y 8, so the seams are flat.
  - Proof: walkthrough step 6.
  - Fallback: `Ship.MotionMode = "Kinematic"` and `Deck.FollowMode = "Delta"`, a TYPE C confined to 2 scripts. Its cost is visible stepping at the replication rate.
=======
- **HIGH: walking on a moving deck (re-decided in cycle 4, bug #14).**
  - Measured in Studio at 12 studs/s:
    - on its own client, the engine's platform carry holds a standing character (0.00 drift in 5 s);
    - the server's copy trails the deck by 3.3-4.5 studs (0.27-0.38 s × speed; about 8 studs at 22), with or without DeckFollow;
    - a copy inside aft-facing geometry (stern rail, SternLantern, HelmPedestal, the seat block, ramp faces, Capstan, mast) is an immovable obstacle to the server solver. It shoved a hull with Speed 0 about 200 studs, and it put players near the stern outside AboardVolume.
  - Decision: the hull stays Dynamic and server-owned (speeds at most 22 studs/s, turns at most 10°/s), and characters leave the server's ship physics:
    - `Characters` (server-set on every character part) does not collide with `Ships`;
    - `LocalCharacter` (each client's own character only) does;
    - aboard checks and prompt reach test the lead point (deck velocity × `Boarding.LagLeadSeconds`) as well as the root, with `Boarding.AboardGraceSeconds` of hold;
    - DeckFollow keeps the as-built IdleLock.
  - Rejected:
    - **Kinematic** (anchored hull, server `PivotTo` each Heartbeat). It steps on every client at the replication rate, and the platform carry does not ride it. It collides with nothing: buoys, pier, arms, shore and later ships would each need server shapecasts and swept-rotation checks. It also leaves the lag in aboard checks.
    - **Per-part CanCollide false.** Every aft face can push, and clients need those faces solid.
    - **Server Authority** (`Workspace.AuthorityMode = Server`, [released July 2026](https://about.roblox.com/newsroom/2026/07/creating-responsive-cheat-resistant-games-roblox-server-authority)). The server would simulate characters with client prediction. But every gameplay script moves into `RunService:BindToSimulation` and all input into the Input Action System ([docs](https://create.roblox.com/docs/projects/server-authority)), which is a rewrite of all 16 scripts. The docs also say nothing about Humanoids on moving platforms. Revisit as a spike before M5.
    - No other engine setting replicates characters relative to a platform; the measured offset shows world-space replication.
  - Costs:
    - On the server a character never touches a ship, so a swimmer cannot block a hull. That is also an anti-exploit gain.
    - `boardTo` and the helm exit place in the server's ship frame, so under way the owner sees the character a few studs forward. BoardPoint is 6 studs aft of the mast, and the exit stays on the quarterdeck.
  - Proof: walkthrough steps 2 (groups), 6 (exit, AboardShipId held, deck test with steady hull speed) and 8 (the anchored hull stays put); Build Order M1 fix round step 4.
>>>>>>> REPLACE
### P57 — Risk: seat hand-back now includes placement
<<<<<<< FIND
  - Because the SeatWeld joins the character to the ship, HelmService hands the character's root back (`SetNetworkOwner(player)`, deferred) when the occupant leaves. The M2 CannonSeat and the M2 sinking unseat do the same.
=======
  - Because the SeatWeld joins the character to the ship, HelmService's deferred helm exit runs three steps: wait for the weld to go, place the character at `Helm.ExitOffset` with the deck's velocity, then hand the root back (`SetNetworkOwner(player)`) (bug #10, cycle 4). The M2 CannonSeat and the M2 sinking unseat do the same.
>>>>>>> REPLACE
### P58 — Risk: harbor lanes wording
<<<<<<< FIND
    - Characters (Default group) still collide with ships, and cannonball raycasts still hit hulls.
=======
    - Each client's own character (`LocalCharacter`) still collides with every ship on that client, and cannonball raycasts still hit hulls. On the server no character touches a ship (cycle 4).
>>>>>>> REPLACE
### P59 — Risk: agent steering latency
<<<<<<< FIND
  - Decision: gates 100 wide and 200 apart, half sail, `NextGateRelDeg` published on the ship, and the two-level rudder rule (±2 above 20°).
  - Gates count in order, so a missed gate is recoverable, and step 10 allows 180 s.
  - Walking under way uses the ship-anchored `Humanoid:MoveTo` goal, never a world point computed in a separate call.
=======
  - Decision:
    - gates 100 wide and 200 apart;
    - half sail;
    - `NextGateRelDeg` published on the ship;
    - the two-level rudder rule (±2 above 20°);
    - the steering chunk (Client), which applies the rule every 0.2 s through the HelmPanel's own remote. By hand, the agent's round trip swung the heading 60-150°.
  - Gates count in order, so a missed gate is recoverable, and step 10 allows 180 s. A passed gate's buoy can pin the bow; the chunk turns away after 2 s.
  - Walking under way uses the ship-anchored `Humanoid:MoveTo` goal from the owning Client, never a world point or a server-side arrival check.
>>>>>>> REPLACE
### P60 — Risk: server authority gains
<<<<<<< FIND
  - The `OwnerOnly` prompt filter is cosmetic; every trigger is validated on the server.
=======
  - The `OwnerOnly` prompt filter is cosmetic; every trigger is validated on the server.
  - No character can push, stop or steer a hull on the server: `Characters` never collide with `Ships` (cycle 4). So a client cannot move a ship by placing its character against it.
>>>>>>> REPLACE
### P61 — Game Master note: voxel-kit task done
<<<<<<< FIND
- Queue the voxel-kit task from Build Order step 0a (decision 3). World-builder step 2 waits for its M1 entries.
=======
- Done in cycle 4: the voxel-kit task delivered the five M1 assets (the PierSection re-author, Gangplank, BerthSign, Boulder, FinishFlag), measured in Studio on 2026-09-25.
>>>>>>> REPLACE
=== DECISION SUMMARY ===
- **Motion model.** Keep the Dynamic, server-owned constraint hull (Drive, SeaHold, Attitude unchanged) and take characters out of the server's ship physics with a collision-group split:
  - `Characters` is set by the server on every character part and never collides with `Ships`.
  - Each client moves only its own character to `LocalCharacter`, which does collide with `Ships`.
- **Why it works.** Players keep solid decks and the engine platform carry that already measured 0.00 drift. On the server, no trailing copy can push, stop or steer a hull, which also closes a "push someone's ship" exploit. Buoys, pier, arms, shore and EdgeWalls still stop ships physically. Ship-vs-ship contact stays one group switch for M5. Cannons, AI ships and carried cargo are unaffected.
- **Rejected:**
  - Kinematic: it steps on clients, the platform carry does not ride it, it needs per-Heartbeat shapecasts for every obstacle, and it keeps the lag in aboard checks.
  - Per-part CanCollide false: every aft face can push, and clients need those faces solid.
  - Server Authority: a rewrite of all 16 scripts; revisit before M5.
- **Lag in the rules.** BoardingService.isAboard and inReach also test the root moved forward by deck velocity × Boarding.LagLeadSeconds (0.6). A positive aboard read holds for Boarding.AboardGraceSeconds (1), never in the water. CourseService and TutorialService need no code change, and seated helmsmen stay exact.
- **HelmService (#10).** HelmSeat becomes CanCollide/CanQuery false. The deferred exit waits for the SeatWeld to go, places the character at Helm.ExitOffset (3,8,29.5) plus its stand height with the deck's velocity, then hands the root back. The synchronous placeAtHelmExit is removed.
- **Other scripts:**
  - ShipController publishes the measured Speed (#13).
  - Main registers the groups and binds characters.
  - DeckFollow adds the local group on top of the as-built IdleLock (#9).
  - HudController moves SailColumn to (0.72,0.20) and ReturnButton to (0.41,0.46) (#11).
  - #12 is by design.
- **world-builder.** In Edit: register Characters and LocalCharacter (Characters-Ships off), and set the template HelmSeat to CanCollide/CanQuery false. 0 parts.
- **Walkthrough.**
  - The steering chunk (Client, the HelmPanel's own remote, pin recovery, one run at a time) and the Under-way walk (now on the Client) are designed test transports.
  - Steps 3 and 5-10 use the helm exit and the ship-relative helm and ladder points.
  - Step 2 checks the groups; steps 6 and 8 check for a bug #14 regression.
  - The win signal is unchanged: CourseComplete = true while aboard.
=== WAITING ON AIDEN ===
- None
PATCHES COMPLETE
