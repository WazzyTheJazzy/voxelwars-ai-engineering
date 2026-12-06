=== CYCLE 9 PATCHES ===
Cycle: 9 | Studio: not provided | Report path: gamemaster/reports/cycle-009/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M2 Fight" for Hold Fast, as a patch list against the CURRENT file (cycle-8 text not patched) | Genre: naval | Kits: T-Interactive/kits/README.md (none used) | Content label target: Minimal

Every FIND below is exact text from the current architecture.md. Each one occurs once, and no earlier REPLACE re-creates a later FIND. Patches apply in order, M1 to M109.

### M1 — Header echo (cycle 9, TYPE B)
<<<<<<< FIND
Cycle: 8 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-008/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C "M1 LOW batch" (cycle 8). Aiden asked (2026-09-26) to fix the seven open LOW items, #21-#27, then move to M2. Cycle 7's task was TYPE C "Guide trail" for M1: make the tutorial guide as visible as Aiden's reference image (reports/cycle-007/aiden-reference-trail.png) with an on-the-ground arrow trail from the player to the current world target. It is decided from three explored designs and two judgings, folds in LOW #19 and #20, and comes as patches to the cycle-6 document. Round 2 (2026-09-26, after the first rendered frames) makes the trail read from the default follow camera and folds the reviewed code into the spec. It counts only chevrons you can see, adds a one-shot look-down tilt on the spawn and boarding legs (Aiden's choice, 2026-09-26), never draws a chevron cut by the screen edge or too close to the camera, and uses opaque 5/3/1 arrowheads.
Task type: C-SYSTEMIC | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
Feature: M1 LOW batch (cycle 8). It fixes seven items with 0 parts, 0 remotes, 0 new scripts and no server change:
- the edge arrow on very short layers (#21);
- swim routes round the rudder (#22);
- world rays that skip every character (#23);
- deterministic cell-edge heights (#24);
- a held target ladder (#25);
- a reachable ride-probe pass line (#26);
- 4/2.5/1 arrowheads whose wings never pass a padded face (#27).

Cycle 7's feature: Guide trail. A voxel ground trail of marching Neon chevrons from your feet to the current world target, pink-red to yellow, that rides the ship. The edge arrow yields to it. Bugs #19 and #20 are folded in. 0 place parts (24 client-only runtime parts), 0 remotes, 2 new ModuleScripts. Round 2 (0 parts, 0 remotes, 0 new scripts):
- chevrons your avatar hides no longer count as on screen;
- on the spawn and boarding legs (tutorial steps 1-2, Aiden's choice), the camera eases once to a 50° look-down and gives your own angle back at the helm;
- chevrons that are off screen or too close to the camera are not drawn;
- the arrowheads are never translucent: 5/3/1 in round 2, 4/2.5/1 from cycle 8.
=======
Cycle: 9 | Studio: not provided (cycle 8's: 0f455378-7797-40b0-8f0a-ac40443baa41, place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-009/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M2 Fight" (cycle 9): turn the [M2] spec into a build-ready revision against the as-built M1 code. It covers the Sloop re-author and template patch, SparringWaters, SeatStation, CannonMath, ProjectileService, CannonService, HullService, AiShipService, the ShipRegistry and ShipController APIs, the cannon HUD, the fight guide chain, Balance and Content rows, the M2 walkthrough and the kid-safety proof. The M1 cycles 4-8 are in the changelog.
Task type: B | Genre: naval (Aiden's: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable)
>>>>>>> REPLACE

### M2 — Markers: originality source and part budget
<<<<<<< FIND
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycles 4-8 change no loop, metadata or place structure
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycles 7 and 8 add 0 place parts, and the guide trail's 24 are client-only runtime parts)
=======
Originality source: online (web search 2026-09-26: Battleship Battle, Naval Warfare, Sink a Ship; a TYPE B re-check of the cannon-combat games) plus rows carried from cycle 3 (roblox.com games API 2026-09-24) and cycle 2
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage (world-builder, cycle 4; cycles 5-8 added 0 place parts); cycle 9 adds 3 in Workspace (159) and patches the template to 175; the guide trail's 24 are client-only runtime parts)
>>>>>>> REPLACE

### M3 — Notes for the Game Master: place state
<<<<<<< FIND
Cycle 8 adds no script and no part (20 scripts; Build Order, "M1 LOW round (cycle 8)").
=======
Cycle 8 adds no script and no part (20 scripts; Build Order, "M1 LOW round (cycle 8)"). Cycle 9 (M2) does the following (Build Order, "M2 Fight (cycle 9)"):
  - adds 3 Workspace parts (SparringWaters, 159 in all);
  - patches the template to 175;
  - adds 6 scripts (26 in all) and 1 remote (Cannon_Command).
>>>>>>> REPLACE

### M4 — Changelog: Cycle 9 (M2 Fight, TYPE B)
<<<<<<< FIND
## Originality Check
The figures come from the Roblox games API
=======
## Cycle 9 (M2 Fight, TYPE B)
M1 is built, reviewed and staged (HOLD FAST v55; cycle 8 committed at 3e1fc9e). This revision makes M2 buildable against the as-built M1 code in `gamemaster/src-mirror/`:
- Workspace goes from 156 to 159 parts.
- The template goes from 158 to 175 parts.
- Scripts go from 20 to 26, and remotes from 3 to 4.

**Where you fight.** `Workspace.Map.SparringWaters` is a 150-stud circle at (-360, 0, -360).
- It holds one SparringBuoy, which does not collide, plus SparringCamera.
- It is at least 147 studs from every course buoy.
- The old route (x -300..-150) passed 40 studs from Gate2, with a 180-stud fire range.

**Who can be hit, by construction.**
- Cannonball rays run in the new `Cannonballs` collision group, which never collides with `Characters` or `LocalCharacter`, and they exclude the firing ship.
- No script creates a blast object or a burning effect, or writes Health. Greps prove this.
- Before M5, a player's ball damages only an AI ship, and an AI's ball damages only the ship it duels (HullService.applyHit).

**The practice ship.**
- It patrols a hexagon of radius 130.
- It engages only an anchored ship inside SparringWaters whose owner finished the tutorial.
- It comes alongside 70 studs off and anchors.
- It fires only after that ship's owner hits it, and holds fire while that ship has 2 open holes.
- It has a red-and-white livery and "Practice Ship" plank pips.
- If its approach takes more than 90 s, it respawns at the duel point.

**Winnable numbers.** M2 gets its own Cannon rows; CannonTypes stays M3.
- Speed 160, own gravity 60, damage 20, a 3 s reload and a 1 s auto-load.
- From the 6-stud muzzle, pitch 0 lands 71.6 studs out. At the 70-stud duel, every pitch from −3° to +6° hits.
- Three hits sink the practice ship.
- Your ship has 100 health.
- Water is capped at 0.8 until your fight is complete, so the first fight never sinks you by water.

**Hull rules, defined once in HullService.**
- Health 0 sinks the ship at once, and so does water at 1.
- Holes come from a damage credit.
- A patch closes one hole and heals 15. Bailing lowers water only.

**Sinking.**
- The ship halts and joins the `SinkingShips` group, which collides with no character, ship or ball.
- Seats are released claim first.
- The ship settles 7 studs over 8 s, with bubbles and a fade.
- A player ship then returns to the same berth after 8 s and boards you. Nothing earned is lost.

**Seats.**
- The new `SeatStation` carries HelmService's proven seat protocol, keyed by seat, for the four CannonSeats.
- HelmService keeps its own copy and gains `forceRelease`.

**Registry and motion.**
- `ShipRegistry` gains:
  - AI-ship bookkeeping: release, a Destroying hook and getShipById;
  - held berths and a respawn;
  - an `adoptPart` that re-asserts ownership itself, with no require cycle.
- `ShipController` gains `setAiIntent`, `setHalted`, `setRideOffset` and `count`.

**Template.** It is patched in place, with a backup:
- Rails with 4 gun ports;
- the BailHatch;
- 4 cannons (2 UnionAsync calls);
- HoleSlots at y 3;
- BubblesAttachment on the deck.

**Client.**
- CannonPanel in the helm's slots, and HullGauge.
- The prompt-filter attributes `AfterTutorial` and `WhenLeaking`.
- A 5-step fight chain in the guide, with a pure aim coach and trail stand points at the aft cannons (inboard detours).
- Effects that ride a ball attribute, with no new remote.

**Proof.** The M1 walkthrough runs first as a regression, then the Fight walkthrough in the same session.
- The goal is `ShipsSunk >= 1`.
- At every read, Humanoid.Health equals MaxHealth and there are 0 blast objects, through a win and a loss.

**Verifier round 1.** All 31 findings are folded in. The narrowed ones are listed in reports/cycle-009/roblox-architect.md.

## Originality Check
The figures come from the Roblox games API
>>>>>>> REPLACE

### M5 — Originality: cannon-combat rows (TYPE B re-check)
<<<<<<< FIND
| Moving ships at sea, not a lineup of static ports |
=======
| Moving ships at sea, not a lineup of static ports |
| Battleship Battle (109M visits, web search 2026-09-26) | Two teams bombard each other's battleships with turrets, machine guns and cannons | No teams and no PvP in M2. You learn cannons on a friendly practice ship that fires back only after you hit it. Ships are permanent bases, and unbanked cargo is the loss surface | No "Battle", "Battleship", "warfare" or "bombard". The icon is a voxel sloop with cargo, never a turret | A harbor, a buoy course and a practice ring, not a two-base battle map |
| Naval Warfare (web search 2026-09-26) | Team naval war with ship classes, hull breaches and flooding | Holes and water are a patch-and-bail chore on one sloop, with a mercy rule. The goal is banking cargo, not winning a war | No "Naval", "Warfare" or class names | Harbor, course, practice ring, then isles and outposts, not two navies' bases |
| Sink a Ship (web search 2026-09-26) | Sink enemy ships, capture points, buy and upgrade ships | No capture points and no buying power. One template ship with cosmetic slots | No "Sink a". Our description never leads with sinking | No capture-point map |
>>>>>>> REPLACE

### M6 — Originality: verdict
<<<<<<< FIND
Verdict: PASS. No listed game combines a steerable, permanent, unstealable base ship with a bank-or-risk cargo layer. The voxel restyle changes only our icon concept, and that concept still avoids Build A Boat's building look.
=======
Verdict: PASS. No listed game combines a steerable, permanent, unstealable base ship with a bank-or-risk cargo layer. The voxel restyle changes only our icon concept, and that concept still avoids Build A Boat's building look. The cycle-9 re-check of the cannon-combat games holds: M2's cannons are a learning drill against a practice ship, and the metadata keeps fight words out.
>>>>>>> REPLACE

### M7 — Content Label: cannons and sinking, by construction
<<<<<<< FIND
- **No blood and no avatar violence.** The game never changes `Humanoid.Health`. Cannons hit ships only, and cannonball raycasts exclude characters. "Overboard" means swimming, never dying.
- **No fear.** No ghost or skeleton crews, no drowning, no night storms. Sinking is a cartoon settle with bubbles.
=======
- **No blood and no avatar violence.**
  - The game never changes `Humanoid.Health`. No script writes Health or MaxHealth, calls TakeDamage or BreakJoints, forces the Dead state, or creates a blast object or a burning effect. The greps in Build Order M2 step 3 prove it.
  - Cannons hit ships only. Cannonball rays run in the `Cannonballs` collision group, which collides with no character, so a ball passes through every avatar.
  - Before M5, a player's ball damages only the practice ship, and the practice ship's ball damages only the ship it is duelling.
  - "Overboard" means swimming, never dying.
- **No fear.**
  - No ghost or skeleton crews, no drowning, no night storms.
  - Sinking is a cartoon settle: 7 studs over 8 s, with bubbles and a fade. A sinking hull collides with no character (`SinkingShips`), and your ship returns to its berth with you aboard.
  - The practice ship is red-and-white and friendly. It fires only after you hit it, only at an anchored ship in SparringWaters, and it holds fire while you have 2 open holes.
  - Words are "practice ship", "hit" and "sunk"; never kill, dead, enemy or destroy.
>>>>>>> REPLACE

### M8 — Retention: M2 progress
<<<<<<< FIND
- From M3: a new hull stripe colour, sail colour, figurehead, flag emblem or cannon, applied the moment you equip it.
=======
- M2: the practice ship's plank pips drop with each hit, the fight counter runs 1/5 to 5/5, and the FIRE button's reload fill grows.
  - From M3: a new hull stripe colour, sail colour, figurehead, flag emblem or cannon, applied the moment you equip it.
>>>>>>> REPLACE

### M9 — Core Loop: the M2 loop
<<<<<<< FIND
The M1 loop is the tutorial: board, take the helm, raise the anchor and set sail, steer through the buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. TutorialService checks every step on the server.
=======
The M1 loop is the tutorial: board, take the helm, raise the anchor and set sail, steer through the buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. TutorialService checks every step on the server.

The M2 loop is the fight: sail to the practice buoy, anchor, man a cannon, aim and fire until the practice ship sinks, and patch or bail when it fires back. The server checks each step (TutorialService's fight chain), computes every shot (CannonService, ProjectileService), and decides every hit (HullService.applyHit).
>>>>>>> REPLACE

### M10 — Service tree: Main
<<<<<<< FIND
boot, collision groups (Ships-Gangplanks and Ships-Ships off), Workspace.Ships, player lifecycle
=======
boot, collision groups (Ships-Gangplanks, Ships-Ships and Characters-Ships off; M2 adds Cannonballs and SinkingShips), Workspace.Ships and Workspace.Projectiles [M2], player lifecycle
>>>>>>> REPLACE

### M11 — Service tree: TutorialService
<<<<<<< FIND
8-step tutorial state
=======
8-step tutorial state, then the 5-step fight chain [M2]
>>>>>>> REPLACE

### M12 — Service tree: ProjectileService
<<<<<<< FIND
server-stepped cannonballs
=======
server-stepped cannonballs (the Cannonballs ray group; hits decided by who fired)
>>>>>>> REPLACE

### M13 — Service tree: CannonService, SeatStation
<<<<<<< FIND
cannon seats, AimMotor, Cannon_Command
=======
cannon seats (through SeatStation), AimMotor, Cannon_Command
    SeatStation             (ModuleScript) [M2]  the helm's seat protocol keyed by seat: claim, watch, exit, hand-back, forceRelease
>>>>>>> REPLACE

### M14 — Service tree: AiShipService
<<<<<<< FIND
AI sloops on config routes (Ai.MaxShips)
=======
the practice sloop: patrol, approach, duel, respawn (Ai.MaxShips)
>>>>>>> REPLACE

### M15 — Service tree: Sloop template line
<<<<<<< FIND
(Model, PrimaryPart HullRoot, 158 BaseParts = 153 voxel + 5 functional) [M1]  (+17 M2, +4 M4: 179 stored at M5; the M3 emblem, +1, is adopted at spawn)
=======
(Model, PrimaryPart HullRoot; 175 BaseParts from M2 = 158 voxel + 5 functional + 12 cannon parts; 158 in M1) [M1]  (+4 M4: 179 stored at M5; the M3 emblem, +1, is adopted at spawn)
>>>>>>> REPLACE

### M16 — Service tree: ProjectileParts
<<<<<<< FIND
Cannonball (Part), HolePatch (Part)
=======
Cannonball (Part), HolePatch (Part, holding RepairPrompt)
>>>>>>> REPLACE

### M17 — Service tree: CannonMath
<<<<<<< FIND
pure ground-trail rules: routes, vias, window, march, fades, obstacle rule (cycle 7)
=======
pure ground-trail rules: routes, vias, window, march, fades, obstacle rule (cycle 7)
    CannonMath              (ModuleScript) [M2]  pure ballistics: step, muzzleCFrame, flatRange, solvePitchDeg, aimAt
>>>>>>> REPLACE

### M18 — Service tree: CannonPanel, HullGauge
<<<<<<< FIND
guide overlay: TargetMarker, EdgeArrow, GuidePointer, GuideHalo (UI Brief; cycle 5)
=======
guide overlay: TargetMarker, EdgeArrow, GuidePointer, GuideHalo (UI Brief; cycle 5)
    CannonPanel             (Frame) [M2]  cannon controls, visible while AtCannon (UI Brief)
    HullGauge               (Frame) [M2]  your hull and water (UI Brief)
>>>>>>> REPLACE

### M19 — Service tree: SparringWaters folder
<<<<<<< FIND
OpenSea [M5]   (Folders)
=======
OpenSea [M5]   (Folders)
    SparringWaters          (Folder) [M2]  SparringBuoy, SparringCamera
>>>>>>> REPLACE

### M20 — Service tree: Workspace.Projectiles
<<<<<<< FIND
released chests and floating loot
=======
released chests and floating loot
  Projectiles               (Folder, created by Main) [M2]  cannonballs in flight (ProjectileService)
>>>>>>> REPLACE

### M21 — VoxelParts: M2 parts touched directly
<<<<<<< FIND
  - The functional parts: HullRoot, AboardVolume, HelmSeat, LadderPort, LadderStarboard.
=======
  - The functional parts: HullRoot, AboardVolume, HelmSeat, LadderPort, LadderStarboard.
  - From M2:
    - CannonSeat, BailHatch (one box) and each HolePatch clone;
    - the cannon `Carriage`/`Barrel` unions, for AimMotor writes only;
    - a cannon Model's pivot, through `VoxelParts.pivotOf`.
>>>>>>> REPLACE

### M22 — Content (Scripts Detail): M2 tables
<<<<<<< FIND
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`. Later milestones append tables.
=======
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`. Later milestones append tables.
- M2 adds:
  - the tables `CannonCommands`, `FightSteps` and `AiRoutes`;
  - 8 Messages rows and 6 GuideButtons rows;
  - the lookups `CannonCommandIndex` and `FightStepIndex` (Config).
>>>>>>> REPLACE

### M23 — Main: M2 startup
<<<<<<< FIND
  6. Call `init()` in this order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
=======
  6. Call `init()` in this order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
- **M2 (cycle 9)**, in the same startup:
  - **Step 2.** Also register `Cannonballs` and `SinkingShips`, and set these pairs non-colliding:
    - Cannonballs with Characters, LocalCharacter, SinkingShips and Gangplanks;
    - SinkingShips with Characters, LocalCharacter, Ships, SinkingShips and Gangplanks.
    - `Cannonballs` keeps colliding with `Default` and `Ships`, so balls splash on the map and hit hulls. So a ball ray can never stop on an avatar, and a sinking hull pushes no character, ship or ball.
  - **Step 3.** Also create `Workspace.Projectiles`.
  - **Step 5.** Also assert `Cannon_Command`.
  - **Step 6.** The order becomes ShipRegistry, ShipController, BoardingService, HelmService, HullService, CannonService, ProjectileService, CourseService, TutorialService, AiShipService.
    - Spawn listeners then run attach, Boarding, Helm, Hull and Cannon, in that order.
    - AiShipService spawns the practice ship in a deferred thread after every init.
  - **Require graph (no cycle):**
    - SeatStation → BoardingService, ShipController, ShipRegistry.
    - HullService → ShipRegistry, ShipController, HelmService, BoardingService, RateLimiter.
    - CannonService → SeatStation, ProjectileService, HullService.
    - ProjectileService → HullService, ShipRegistry.
    - AiShipService → ProjectileService, HullService, ShipController, ShipRegistry.
    - HullService reaches CannonService and AiShipService only through its `onHit`, `onSinking` and `onSunk` listeners.
>>>>>>> REPLACE

### M24 — Main: M2 PlayerRemoving order
<<<<<<< FIND
- `PlayerRemoving` calls `RateLimiter.clear`, then every service's `clear(player)` (CargoService first from M4, which releases rack cargo), then `ShipRegistry.despawn`.
=======
- `PlayerRemoving` calls `RateLimiter.clear`, then every service's `clear(player)` (CargoService first from M4, which releases rack cargo), then `ShipRegistry.despawn`.
  - From M2 the clear order is TutorialService, CourseService, CannonService (releases a cannon claim), HelmService, HullService, AiShipService, BoardingService.
  - Then `ShipRegistry.despawn`, which also cancels a pending respawn and frees a berth held for the player.
>>>>>>> REPLACE

### M25 — ShipRegistry: spawnAi and release for AI ships
<<<<<<< FIND
- `spawnAi(routeId)` [M2] follows spawnFor **except steps 1, 4 and 7**:
  - It never claims a berth. Step 2 clones the template as `Ai_<n>`, where n is the first free index in 1..`Ai.MaxShips` (AI ships have no UserId). Step 3 sets `ShipId = "Ai_<n>"`, `OwnerUserId = 0`, `BerthIndex = 0`, the `AiShip` tag and `Route`.
  - Step 8 pivots to `CFrame.lookAt(Waypoints[1], Waypoints[2])` from `Content.AiRoutes[routeId]`.
  - Step 9 sets `ModelStreamingMode = Atomic` before parenting, and there is no `AddPersistentPlayer`.
  - Step 12 is `ShipController.attach(ship, rad(ShipMath.bearingDeg(Waypoints[1], Waypoints[2])))` only, with no Boarding or Helm binding.
  - AiShipService refuses to spawn beyond `Ai.MaxShips`.
=======
- `spawnAi(routeId, pivot: CFrame?): Model?` [M2] follows spawnFor, except for the berth, the owner and step 7:
  - n is the first free index in 1..`Ai.MaxShips`; with none free it returns nil.
  - Step 2 clones the template as `Ai_<n>`.
  - Step 3 sets:
    - `ShipId = "Ai_<n>"`, `OwnerUserId = 0`, `BerthIndex = 0`;
    - the tags `Ship` and `AiShip`;
    - `Route = routeId` and `AiState = "Patrol"`.
    - It then strips the clone: every ProximityPrompt descendant is destroyed and every `Interactable` tag removed, so an AI ship never shows a prompt or a marker.
  - Step 4:
    - `NamePlate.NameGui.NameLabel.Text` = the route row's `DisplayName`;
    - the row's `Livery` goes on through `VoxelParts.setColor`: Sail on SailFull, SailHalf and SailFurled; Stripe on HullStripePort, HullStripeStarboard and MastFlag.
  - Steps 5-6 are as in spawnFor.
  - Step 8 pivots to `pivot`, or to `CFrame.lookAt(Waypoints[1], Waypoints[2])` from `Content.AiRoutes[routeId]`.
  - Step 9 sets `ModelStreamingMode = Atomic` before parenting. There is no `AddPersistentPlayer`.
  - It records `_aiShips[ship] = n` and connects `_destroyingConnections[ship] = ship.Destroying:Connect(function() release(ship) end)`.
  - Steps 11-12 are as in spawnFor:
    - unanchor and assert;
    - `SetNetworkOwner(nil)` in pcall; a failure aborts the spawn;
    - the spawn listeners, with the pivot's heading.
  - Every spawn listener except ShipController.attach and HullService.bindShip returns at once when `OwnerUserId == 0`.
- `release(ship)` (file-local, as built):
  - It treats a ship as known when it is in `_ownerByShip`, `_berthByShip` or `_aiShips`.
  - It runs the despawn listeners for all three, and clears `_aiShips[ship]` last.
  - As built (ShipRegistry.luau:115-119) it returned at once for an ownerless ship with no berth, so every AI despawn would leak ShipController and CourseService state.
>>>>>>> REPLACE

### M26 — ShipRegistry: adoptPart re-asserts ownership itself
<<<<<<< FIND
  5. If the ship is live (HullRoot unanchored), finish with `ShipController.setNetworkOwnerCheck(ship)`.
=======
  5. If the ship is live (HullRoot unanchored and in Workspace), re-assert ownership in place: `pcall(hullRoot.SetNetworkOwner, hullRoot, nil)`. adoptPart never calls ShipController, because ShipController requires ShipRegistry and the require would be a cycle (cycle 9).
>>>>>>> REPLACE

### M27 — ShipRegistry: lookups, held berths, respawn
<<<<<<< FIND
  - `despawn(player)`: destroy the ship and free the berth. It runs after `CargoService.clear`, so rack cargo has already been released as floating loot.
  - `getShip(player)`, `getShipById(id)`, `getOwner(ship)` (nil for AI ships).
=======
  - `despawn(player)`: destroy the ship and free the berth. It runs after `CargoService.clear`, so rack cargo has already been released as floating loot.
    - From M2 it first cancels the player's pending respawn (`task.cancel`) and frees a berth held for them. Only then does it return if the player has no ship.
  - `getShip(player)`, `getShipById(id)` (player and, from M2, AI ships), `getOwner(ship)` (nil for AI ships), and `getAiShips(): { Model }` [M2].
  - `spawnFor(player, preferredBerth: number?)` [M2]:
    - A preferred berth held for this player is taken first.
    - The berth loop skips any berth in `_heldBerth` that is held for someone else.
  - `sinkDespawn(ship, respawnSeconds)` [M2]. HullService calls it at the end of a player ship's settle. It:
    - sets `_heldBerth[berth] = owner`;
    - releases and destroys the ship;
    - sets `_respawnThreads[owner] = task.delay(respawnSeconds, …)`. That thread clears the hold, calls `spawnFor(owner, berth)` if the owner is still in the game, and fires the `onShipRespawned(player, ship)` listeners.
  - `onShipRespawned(listener)` [M2]: BoardingService boards the owner (see BoardingService).
>>>>>>> REPLACE

### M28 — ShipController: M2 API
<<<<<<< FIND
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`, which also turns auto-ownership off. HelmService calls it after every `Sit`, because a seated occupant normally takes ownership.
=======
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`, which also turns auto-ownership off. HelmService calls it after every `Sit`, because a seated occupant normally takes ownership. From M2, SeatStation calls it after every cannon Sit.
- **M2 (cycle 9).** The state gains `seaHold` (the AlignPosition from attach), `rideOffset = 0` and `halted = false`.
  - `setAiIntent(ship, sailNotch, rudderNotch, anchorDown)`:
    - AI ships only; a player ship (`isPlayerShip`) is ignored.
    - It clamps like applyCommand, anchors and raises at once (no Anchor.RaiseSeconds), and publishes the notches.
    - AiShipService is its only caller.
  - `setHalted(ship, halted)`: while halted, the target speed is 0 (Anchor.Deceleration) and the turn is 0, whatever the notches. HullService halts a Sinking ship.
  - `setRideOffset(ship, dy)`:
    - `seaHold.Position = Vector3.new(x, World.SeaLevelY + Ship.RideHeight − dy, z)`; only Y acts.
    - ShipController stays SeaHold's only writer. HullService's water and settle call it.
  - `count(): number`: the number of attached ships, for the playtester's leak check.
>>>>>>> REPLACE

### M29 — BoardingService: M2
<<<<<<< FIND
- `Ship_ReturnRequest` handler: see Data Flow.
=======
- `Ship_ReturnRequest` handler: see Data Flow.
- **M2 (cycle 9).**
  - `isAboard(player, ship)` returns false at once when `ship:GetAttribute("Sinking") == true`. A character inside a settling hull's AboardVolume is in the water: InWater is true, and the usual ReturnButton rules apply.
  - `bindShip(ship)` returns at once when `OwnerUserId == 0`.
  - `init` registers an `onShipRespawned(player, ship)` listener:
    - Unless the player is aboard another ship or has no character, it calls `boardTo(player, ship)` and then `Ui_Notify(ShipBack)`.
    - A missing or dead character is not boarded. The ship waits at its berth, and the usual paths apply.
>>>>>>> REPLACE

### M30 — HelmService: M2
<<<<<<< FIND
- Sail and rudder notches persist after leaving the helm, so the ship keeps sailing while you walk the deck.
=======
- Sail and rudder notches persist after leaving the helm, so the ship keeps sailing while you walk the deck.
- **M2 (cycle 9).**
  - `forceRelease(ship)`: if the helm is claimed, it calls `releaseHelm(ship)` first (claim cleared, attributes cleared, deferred hand-back, never placed), then unseats HelmSeat. With no helmsman it does nothing. HullService calls it when a sink starts.
  - `onHelmPrompt` refuses a Sinking ship, right after the rate limit.
  - `onOccupantChanged` unseats instead of re-claiming for the owner while the ship is Sinking.
  - `bindShip` returns at once, with no warning, when `OwnerUserId == 0`: spawnAi strips the HelmPrompt.
  - SeatStation carries this protocol for the cannons. HelmService keeps its own proven copy until next_planned moves it.
>>>>>>> REPLACE

### M31 — CourseService: M2
<<<<<<< FIND
- The course credits a player only when the hull is in the trigger AND that player is aboard. `BoardingService.isAboard` is exact while seated at the helm and lag-tolerant while standing (cycle 4). This is the M1 proof.
=======
- The course credits a player only when the hull is in the trigger AND that player is aboard. `BoardingService.isAboard` is exact while seated at the helm and lag-tolerant while standing (cycle 4). This is the M1 proof.
- **M2 (cycle 9).**
  - A ship whose `Sinking` is true is skipped.
  - After the course (`gate >= #gates`), while the owner's FightStep is 1..#FightSteps and FightComplete is not true, NextGateBearingDeg and NextGateRelDeg point at the practice buoy:
    - the lane-exit point, as for gate 0, while HullRoot z > `Course.LaneExitZ` (a ship back at its berth after a sink);
    - otherwise `Balance.Sparring.Center`.
  - NextGateIndex keeps its value. The compass GateArrow and the steering chunk's `spar` mode read these.
>>>>>>> REPLACE

### M32 — TutorialService: the fight chain
<<<<<<< FIND
- Sends `Ui_Notify(StepDone)` on each step.
=======
- Sends `Ui_Notify(StepDone)` on each step.
- **Fight chain (M2, cycle 9).**
  - `start(player)` also sets `FightStep = 0`, `FightComplete = false`, `PracticeHits = 0` and `ShipsSunk = 0`. All four are session-only.
  - Once TutorialComplete is true, `Content.FightSteps` runs instead:
    - FightStep goes from 0 to 1 in the same tick that TutorialComplete is set.
    - Each tick checks the row's Check. A pass sets the next step and sends `Ui_Notify(FightStepDone, step)`.
    - Past the last row, `FightComplete = true`.
    - One step per tick, and the character guard applies.
  - Checks:
    - `InSparring`: your ship's HullRoot is within `Sparring.RadiusStuds` (flat) of `Sparring.Center`, and you are aboard or at the helm;
    - `AnchoredInSparring`: AnchoredStopped and InSparring;
    - `AtCannon`: the player attribute;
    - `FirstHit`: `PracticeHits >= 1`;
    - `SankPractice`: `ShipsSunk >= 1`.
  - `init` warns for a FightSteps row with no check.
>>>>>>> REPLACE

### M33 — HudController: M2
<<<<<<< FIND
  - **Reduced motion, live.** The one `ReducedMotionEnabled` connection made in startFinderBob now calls `applyReducedMotion()`. It runs applyFinderBob. Then, if reduced motion is on, it cancels a running pulse or slide and rests them (Scale 1, `toastRest`).
=======
  - **Reduced motion, live.** The one `ReducedMotionEnabled` connection made in startFinderBob now calls `applyReducedMotion()`. It runs applyFinderBob. Then, if reduced motion is on, it cancels a running pulse or slide and rests them (Scale 1, `toastRest`).
- **M2 (cycle 9).** New state lives in one `_cannon` table and new constants in a frozen `CANNON` table. The file stays under 190 top-level locals; the scripter compiles it with loadstring plus 10 extra.
  - **CannonPanel.** It is visible while `AtCannon`.
    - While visible it binds the CannonCommands keys, except LeaveCannon's Space, at High priority, sinking input.
    - Buttons and keys fire `Cannon_Command:FireServer(index)` through `Content.CannonCommandIndex`.
    - Aim repeats every `Ui.AimRepeatSeconds` while held; Fire fires once per press.
    - The keys are unbound when AtCannon clears or the character goes.
  - **The seated cannon** is `humanoid.SeatPart.Parent` when the SeatPart is named CannonSeat. YawMarker, PitchMarker and ReloadFill follow its `AimYawDeg`, `AimPitchDeg` and `Loaded` (UI Brief).
  - **ActionButton and ReturnButton** are hidden while `AtCannon`. ReturnButton is also hidden while your ship is `Sinking`.
  - **HullGauge** follows your ship's `HullHealth`, `MaxHealth` and `WaterLevel` (UI Brief).
  - **GateArrow.** The compass arrow shows while CourseComplete is not true, or while FightStep is 1..#FightSteps without FightComplete.
  - **TutorialPanel.**
    - Once TutorialComplete, while FightStep is 1..#FightSteps and FightComplete is not true, it shows `Content.FightSteps[FightStep]`: Icon, Hint and n/#FightSteps.
    - At FightComplete it hides after `Ui.ToastSeconds`.
    - `onUiNotify` fills `{fightsteps}`, and plays the step pulse for FightStepDone as for StepDone.
  - **Prompt filter attributes.** These are cosmetic: the server refuses in every handler and never writes `Enabled` on a flagged prompt.
    - `AfterTutorial == true` hides a prompt until the local TutorialComplete.
    - `WhenLeaking == true` hides a prompt unless your ship's WaterLevel > 0.
    - `refilterAll` runs on a TutorialComplete change and on the own-ship leaking edge (WaterLevel crossing 0), never on every WaterLevel tick.
>>>>>>> REPLACE

### M34 — GuideRules: required keys
<<<<<<< FIND
`REQUIRED_GUIDE_KEYS`: all 47 Guide rows of Config
=======
`REQUIRED_GUIDE_KEYS`: all 50 Guide rows of Config (47 before cycle 9)
>>>>>>> REPLACE

### M35 — GuideRules: the fight chain and aimCoach
<<<<<<< FIND
- **`bounce(t, period)`** = |sin(π t / period)|.
=======
- **`bounce(t, period)`** = |sin(π t / period)|.
- **Fight chain (M2, cycle 9).**
  - **Snapshot** gains:
    - `fight: boolean`, `fightStep: number?`, `fightComplete`, `atCannon`, `inSparring`, `sinking`, `loaded`, `wrongCannon: boolean`;
    - `aimHint: string?`, a CannonCommands Id or "Fire";
    - `cannonTarget: string`, CannonPort2 or CannonStarboard2.
    - `gateTarget` may also be "SparringBuoy".
  - **FLOWS** gains Spar, Cannon and Fire (10 in all). FightSteps rows use Spar, Anchor, Cannon and Fire.
  - **`resolve`.** When `complete`, the fight branch replaces Off. It runs only while Guide.Enabled and `Guide.FightEnabled` hold, `fightStep` is an integer in 1..#FightSteps, and `fightComplete` is false; otherwise Off. The first match wins:
    1. No ship or no character → Wait. `sinking` → Wait.
    2. `atCannon`:
       - not inSparring, not anchorDown, or fightStep ≤ 2 → LeaveCannonButton;
       - fightStep 3 → Wait;
       - `wrongCannon` → LeaveCannonButton;
       - not `loaded` → Wait;
       - aimHint "Fire" → FireButton; an aim Id → its CannonCommands Button; nil → Wait.
    3. The flow is:
       - Spar when not inSparring;
       - otherwise Anchor when fightStep is 2 or the anchor is up;
       - otherwise FightSteps[fightStep].Guide.
    4. Off the ship (not aboard, not at the helm) → the M1 off-ship rules.
    5. At the helm:
       - Spar → the M1 helm rules with that flow: sail prep, pin, the coach hint, then World:<gateTarget>;
       - Anchor → the M1 Anchor rule;
       - Cannon or Fire → LeaveHelmButton.
    6. Standing aboard:
       - Spar or Anchor → the M1 standing rules for that flow;
       - Cannon or Fire → ActionButton when actionPrompt is CannonPrompt, else World:<cannonTarget>.
  - **`commandCue`** looks up HelmCommandIndex, then CannonCommandIndex. The two tables share no Id.
  - **`aimCoach(rightDeg, upDeg, yawDeg, pitchDeg): string?`** is pure. rightDeg is how far the target lies right of the barrel; upDeg is the solution pitch minus the current pitch. The first match wins:
    1. |rightDeg| > `Guide.AimYawToleranceDeg`:
       - rightDeg > 0 → AimRight, or nil at the right limit (yawDeg ≤ −Cannon.YawLimitDeg + 0.01);
       - otherwise AimLeft, or nil at yawDeg ≥ YawLimitDeg − 0.01.
    2. |upDeg| > `Guide.AimPitchToleranceDeg`:
       - upDeg > 0 → AimUp, or nil at PitchMaxDeg − 0.01;
       - otherwise AimDown, or nil at PitchMinDeg + 0.01.
    3. Otherwise "Fire".
    - Positive yaw turns the barrel left, so AimRight lowers AimYawDeg.
  - **`validate()`** also lists:
    - a FightSteps row whose Guide is not a flow;
    - a GuideButtons row with both Command and CannonCommand;
    - a CannonCommand that is not in CannonCommandIndex, or whose row's Button differs from the row's Id;
    - a missing Guide key. REQUIRED_GUIDE_KEYS gains FightEnabled, AimYawToleranceDeg and AimPitchToleranceDeg (50).
>>>>>>> REPLACE

### M36 — GuideView: compile check count
<<<<<<< FIND
  - The scripter's VERIFICATION compiles the Source with loadstring plus 12 extra top-level locals.
=======
  - The scripter's VERIFICATION compiles the Source with loadstring plus 12 extra top-level locals (plus 11 from cycle 9).
>>>>>>> REPLACE

### M37 — GuideView: local count from cycle 9
<<<<<<< FIND
The count stays at 187.
=======
The count stays at 187.
  - Cycle 9 adds exactly two: the table `_fight` (state and helpers) and the frozen table `FIGHT` (constants). That makes 189.
>>>>>>> REPLACE

### M38 — GuideView: the fight chain
<<<<<<< FIND
**GuideTrailRules (ModuleScript) — ReplicatedStorage.Shared.GuideTrailRules [M1, cycle 7]**
=======
- **Fight chain (M2, cycle 9).** It uses the same tick, snapshot and cue machinery.
  - **Fight mode** holds when TutorialComplete, `Guide.FightEnabled`, FightStep in 1..#FightSteps and FightComplete not true all hold. Then:
    - `flowOf` reads FightSteps, and GuideStep is FightStep;
    - the new GuideLayer attribute `GuideChain` is "Fight" ("Tutorial" otherwise; removed when Off);
    - the tick keeps running after TutorialComplete and idles at FightComplete (Off).
    - GuideView now counts as Done at FightComplete, or at TutorialComplete when the fight chain is off.
  - **Snapshot fields:**
    - fight and fightStep; fightComplete;
    - atCannon (the AtCannon attribute);
    - sinking (your ship's Sinking);
    - inSparring: your HullRoot's flat distance to `Sparring.Center` ≤ `Sparring.RadiusStuds`.
  - **The practice ship** is the `AiShip`-tagged Model nearest your ship, found at the tick (GetTagged, never per frame).
  - **`cannonTarget`:**
    - CannonPort2 while the practice ship's X, local to your HullRoot, is below −Guide.SideHysteresisStuds;
    - CannonStarboard2 above +SideHysteresisStuds;
    - held in between. It starts as CannonPort2, and with no practice ship it keeps its value.
  - **Seated at a cannon** (the SeatPart is a CannonSeat on your ship):
    - `loaded` is the cannon's Loaded;
    - `wrongCannon`: the cannon's side (Port or Starboard in its name) differs from cannonTarget's;
    - `aimHint = GuideRules.aimCoach(AimYawDeg − yaw, pitch − AimPitchDeg, AimYawDeg, AimPitchDeg)`, where (yaw, pitch) = `CannonMath.aimAt(VoxelParts.pivotOf(cannon), aiHullRoot.Position + Vector3.new(0, Cannon.AimLiftStuds, 0), Cannon.BallSpeed, Cannon.BallGravity)`;
    - with a nil pitch or no practice ship, aimHint is nil.
  - **Gate target.** In the Spar flow, gateTarget is:
    - "LaneExit" (the M1 lane-exit rule) while HullRoot z > `Course.LaneExitZ`;
    - otherwise "SparringBuoy", with `_aimFixed = Sparring.Center`.
    - `_gateDistance` is the flat distance to that point, so rudderCoach and the pin rule work unchanged. The ▼ sits at (Center.X, gateMarkerY, Center.Z).
  - **Ship targets.** SHIP_TARGETS gains CannonPort2 and CannonStarboard2, each read at `<name>.CannonSeat` (the seat centre in HullRoot space). The marker sits MarkerLiftStuds above the seat.
  - **KeyCap and GuideKey** come from HelmCommands[Command].Key or from CannonCommands[CannonCommand].Key.
  - **Refresh.**
    - PLAYER_ATTRIBUTES gains FightStep, FightComplete and AtCannon.
    - SHIP_ATTRIBUTES gains Sinking.
    - The seated cannon's attributes are read at the tick (Guide.RefreshHz).
  - **Kill switch.** `Guide.FightEnabled = false` gives Off after the tutorial, which is cycle 8's behaviour.

**GuideTrailRules (ModuleScript) — ReplicatedStorage.Shared.GuideTrailRules [M1, cycle 7]**
>>>>>>> REPLACE

### M39 — GuideTrailRules: key count
<<<<<<< FIND
(49 rows from cycle 8)
=======
(49 rows from cycle 8; 50 from cycle 9 with CannonStandStuds)
>>>>>>> REPLACE

### M40 — GuideTrailRules: cannon stand points and inboard detours
<<<<<<< FIND
**GuideTrail (ModuleScript) — StarterGui.ShipHud.GuideTrail [M1, cycle 7]**
=======
- **M2 (cycle 9).**
  - **`shipEnd`.** A target whose name starts with "Cannon" stands at (localPoint.X, localPoint.Z − sign(localPoint.Z) × `Trail.CannonStandStuds`), where localPoint is the seat centre. That is 4 studs from the seat toward midships: (∓5.5, ±5).
  - **Inboard detours.** shipRoute passes `awayFrom` for every ObstacleNames box whose padded box reaches past `shape.deckHalfX` (the cannons).
    - The awayFrom box spans x from s × deckHalfX to s × (deckHalfX + 2), over the obstacle's own z span, where s = sign(box centre X).
    - A detour along Z then takes the inboard side.
    - A detour along X keeps the ordinary rule, because the centre offset on Z is 0.
    - The other-side fallback is off, as for swim obstacles.
    - No via ever leaves the deck.
  - KEY_TYPES and POSITIVE_KEYS gain CannonStandStuds.
  - Every M1 check row is unchanged, because their shapes hold no cannon box. The M2 checks (walkthrough) pin the stand points and the inboard route `Feet>CannonPort2A>BoardPoint`, 13.0.

**GuideTrail (ModuleScript) — StarterGui.ShipHud.GuideTrail [M1, cycle 7]**
>>>>>>> REPLACE

### M41 — GuideTrail: M2
<<<<<<< FIND
**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
=======
- **M2 (cycle 9).**
  - ensureShape skips an ObstacleNames part the ship lacks, as it does for SwimObstacleNames, instead of leaving the shape incomplete.
  - A cannon Model boxes with its seat to x ∓(4.5..9.5), z ±(8..10), inside the hull box.
  - Cannon targets are "Ship" world targets (GuideView's shipLocals hold the seat), so a standing trail to World:CannonPort2 or World:CannonStarboard2 ends at the cannon stand point.
  - The tilt is never eligible while `snapshot.fight` is true: TiltSteps name TutorialSteps, and FightSteps 1-2 must not tilt.
  - World:SparringBuoy is a gate-kind target at the helm, so it draws no trail.

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
>>>>>>> REPLACE

### M42 — DeckFollow: M2
<<<<<<< FIND
- `"Engine"` turns the IdleLock off. The local collision stays.
=======
- `"Engine"` turns the IdleLock off. The local collision stays.
- **M2 (cycle 9).** The step clears its lock and returns when the ray's ship has `Sinking == true`. The settling hull is in `SinkingShips`, which never collides with `LocalCharacter`, so the character drops into the water. The lock must not hold them to the deck.
>>>>>>> REPLACE

### M43 — ShipVisuals: M2 visuals
<<<<<<< FIND
  - `Bubbles` [M2]: created the same way under `HullRoot.BubblesAttachment` (Color #F5F5F5, Rate `Ui.SinkBubbleRate`, Enabled false). `Enabled` follows the ship attribute `Sinking`.
=======
  - `Bubbles` [M2]: created the same way under `HullRoot.BubblesAttachment` at (0,5.5,0) (Color #F5F5F5, Rate `Ui.SinkBubbleRate`, Enabled false). `Enabled` follows the ship attribute `Sinking`.
- **M2 visuals (cycle 9).** Colours are UPPER_SNAKE art constants; every count and time is a Balance.Ui row. There is no fire, flash, smoke column or blast look anywhere.
  - **Sink fade.** Over the last `Ui.SinkFadeSeconds` of `Sink.Seconds` after Sinking turns true, every BasePart's `LocalTransparencyModifier` eases from 0 to 1. This is client-only; the server destroys the ship at the end.
  - **Practice ship** (a Ship with OwnerUserId 0):
    - PracticeGui sits on MastFlag (UI Brief), with pips from HullHealth and MaxHealth.
    - When its Sinking turns true, `Confetti` bursts at MastFlag: #E0A526, `Ui.ConfettiCount`, SpreadAngle 180.
  - **Effects.**
    - One pooled Attachment each under `workspace.Terrain` (`FxPuff`, `FxSplash`, `FxChips`) holds the emitters:
      - `Puff`: #C8CCD0, `Ui.PuffCount`;
      - `Splash`: #F5F5F5, `Ui.SplashCount`;
      - `Chips`: #A8743F, `Ui.ChipCount`.
    - All are Enabled false, with Lifetime `Ui.EffectSeconds` and Speed `Ui.EffectSpeed`. The attachment moves to the point, then `Emit` runs.
    - A ball added to `Workspace.Projectiles` puffs at its first position.
    - A ball's `Impact` attribute emits Splash (Water), Chips (Hull) or Puff (World) at its position.
  - **SparringBuoy.** `lampColor` returns amber #FFB43B for a buoy with `Sparring == true` while the local FightStep is 1 or 2, else #F5F5F5. It recolours on FightStep changes.
>>>>>>> REPLACE

### M44 — Scripts Detail: the M2 services (replaces the old M2 sketch)
<<<<<<< FIND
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
  - When a CannonSeat occupant leaves, the HelmService exit applies (cycle 4). CannonSeat is CanCollide/CanQuery false. The deferred thread waits for the weld, places the character at the cannon's exit point with the deck's velocity (`Cannon.ExitOffset`, set by the M2 TYPE C), then hands the root back with the same guards and `pcall`.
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
=======
M2, fight (built in cycle 9; the M2 changes to the M1 scripts are listed under each script above):

**CannonMath (ModuleScript) — ReplicatedStorage.Shared.CannonMath [M2]**
- Pure: it requires nothing, and callers pass the Balance numbers. ProjectileService, CannonService, AiShipService and GuideView share one ballistics.
- Constants from the Cannon.json contract: `TRUNNION_Y = 1`, `MUZZLE_LENGTH = 1.5`.
- `step(position, velocity, gravity, dt): (Vector3, Vector3)` returns p + v·dt − (0, g·dt²/2, 0) and v − (0, g·dt, 0).
- `muzzleCFrame(pivot: CFrame, yawLeftDeg, pitchDeg): CFrame` = `pivot * CFrame.new(0, TRUNNION_Y, 0) * CFrame.fromOrientation(rad(pitch), rad(yaw), 0) * CFrame.new(0, 0, -MUZZLE_LENGTH)`. Positive yaw turns the barrel to the gunner's left, and positive pitch raises it. This is the AimMotor convention.
- `flatRange(muzzle: CFrame, speed, gravity, targetY): number?`: the flat distance at which a ball fired along muzzle.LookVector descends through targetY. nil if it never gets there.
- `solvePitchDeg(speed, gravity, distance, dy): number?`: the low-arc pitch that reaches (distance, dy). nil when out of range.
- `aimAt(pivot, target, speed, gravity): (number, number?)`, in pivot space:
  - yawLeftDeg = deg(atan2(−x, −z));
  - distance = the flat distance from (0, TRUNNION_Y, 0) to the target, minus MUZZLE_LENGTH;
  - dy = y − TRUNNION_Y;
  - pitch = solvePitchDeg(speed, gravity, distance, dy).
- The M2 checks pin it (walkthrough): flatRange 58.4 / 71.6 / 97.2, solvePitchDeg −0.47, aimAt 18.43° and 4.16°.

**SeatStation (ModuleScript) — ServerScriptService.Services.SeatStation [M2]**
- HelmService's seat protocol (cycles 4-6), keyed by seat. HelmService keeps its own copy until next_planned moves it; the reviewer diffs the two.
- `bind(seat: Seat, ship: Model, opts: { exitCFrame: () -> CFrame?, onClaim: (Player) -> (), onRelease: (Player) -> () })` connects Occupant.
- `sit(seat, player, parts): boolean`:
  - It refuses when the seat has an occupant or a claim, or when `parts.humanoid.SeatPart ~= nil`.
  - Otherwise it claims: onClaim, then a watch on Died and CharacterRemoving that releases first and then unseats.
  - Then `seat:Sit`, then `ShipController.setNetworkOwnerCheck(ship)`, then a deferred undo if the engine refused the Sit.
- **Occupant handler:**
  - nil → release, with the exit below;
  - the claimed humanoid → setNetworkOwnerCheck;
  - anyone else → the owner re-claims when there is no claim and the ship is not Sinking; otherwise unseat.
- **Exit.** The helm exit's three steps, in one deferred thread, one try per Heartbeat for up to `Helm.ExitRetrySeconds`:
  - It ends unplaced on the helm's guards (the player left, the same Humanoid re-claimed this seat, the guard fails, the Humanoid is Dead or not in Workspace), and also when the ship is Sinking.
  - It waits while SeatPart ~= nil or root.AssemblyRootPart ~= root.
  - It places the character at `opts.exitCFrame() * CFrame.new(0, standHeight, 0)` with the deck's velocity.
  - It then calls `handBackNow`, with the same guard and pcall.
  - Warnings: `SeatStation: the <seat> exit for <player> placed, not handed back` and `SeatStation: the <seat> exit for <player> timed out; not placed`.
- `unseat(seat)` destroys the SeatWeld, and the Occupant handler runs the exit.
- `forceRelease(seat)`: the claim first (onRelease, a deferred hand-back, never placed), then unseat.
- `occupantOf(seat): Player?`, `unbind(seat)`, and `clear(player)`, which releases that player's claims and never places.
- Depends on BoardingService (getCharacter), ShipController and ShipRegistry.

**ProjectileService (ModuleScript) — ServerScriptService.Services.ProjectileService [M2]**
- `spawn(firingShip: Model, shooter: Player?, muzzle: CFrame, speed: number, damage: number): boolean`:
  - It returns false and fires nothing at `Cannon.MaxBallsInFlight`.
  - It clones `ServerStorage.ProjectileParts.Cannonball` into `Workspace.Projectiles` at the muzzle: Anchored; CanCollide, CanQuery and CanTouch false; CollisionGroup `Cannonballs`; attribute `FromShipId`.
- **One record per ball:** position; velocity = muzzle.LookVector × speed; born; firingShip; shooter; damage.
- **Each ball's RaycastParams:** FilterType Exclude, FilterDescendantsInstances = { firingShip, Workspace.Projectiles }, CollisionGroup `Cannonballs`, IgnoreWater false, RespectCanCollide true. So a ray never stops on an avatar (the group) or on your own ship (the filter), at any yaw.
- **Heartbeat:**
  - CannonMath.step with `Cannon.BallGravity`, never workspace.Gravity;
  - one `workspace:Raycast` per ball per step;
  - one BulkMoveTo for all balls;
  - a ball past `Cannon.BallMaxLifeSeconds` is destroyed silently.
- **Impact:**
  - result.Material Water → "Water".
  - Otherwise `ShipRegistry.getShipFromPart(result.Instance)`:
    - a ship, and `HullService.applyHit(ship, position, damage, shooter, firingShip)` returns true → "Hull";
    - a ship and false → "World";
    - no ship → "World".
  - The ball moves to the impact point, sets its attribute `Impact`, goes to Transparency 1 and leaves the record. It is destroyed `Cannon.ImpactHoldSeconds` later. ShipVisuals draws the effect from the attribute.
- Depends on Balance, CannonMath, ShipRegistry and HullService.

**CannonService (ModuleScript) — ServerScriptService.Services.CannonService [M2]**
- **Cannon Models** (`CannonPort1/2`, `CannonStarboard1/2`; World Layout, Sloop) each hold:
  - Carriage: a union with a RootWeld; it is the PrimaryPart, with the pivot at the deck-top origin;
  - Barrel: a union with no RootWeld, holding the Muzzle Attachment;
  - AimMotor;
  - CannonSeat: a Seat tagged Interactable;
  - CannonPrompt, on CannonSeat.
  - The template patch sets the trunnion recipe (Build Order, M2 step 1c).
- **`bindShip(ship)`** is a spawn listener; it returns at once when `OwnerUserId == 0`. Per cannon:
  - `baseC0 = AimMotor.C0`;
  - attributes Loaded false, AimYawDeg 0, AimPitchDeg 0, Gunner 0;
  - CannonPrompt MaxActivationDistance `Cannon.PromptMaxDistance`, RequiresLineOfSight false;
  - `SeatStation.bind(seat, ship, { exitCFrame = function() return VoxelParts.pivotOf(cannon) * CFrame.new(Balance.Cannon.ExitOffset) end, onClaim, onRelease })`.
- **`CannonPrompt.Triggered`** checks, in order:
  1. RateLimiter `CannonPrompt`;
  2. the character guard;
  3. the owner (crew [M5]);
  4. the ship is not Sinking;
  5. `TutorialComplete == true`;
  6. SeatPart is nil, and the seat has no occupant and no claim;
  7. `BoardingService.inReach(root, seat, MaxActivationDistance)`.
  - Then `SeatStation.sit`.
- **onClaim:** player `AtCannon = true`; cannon `Gunner = UserId` and Loaded false; Loaded true after `Cannon.LoadSeconds` if the claim still holds.
- **onRelease:** `AtCannon = false`, `Gunner = 0`, Loaded false.
- **Cannon_Command** validates in the Data Flow row's order.
  - **Aim:**
    - ± `Cannon.AimStepDeg`, clamped to ±`YawLimitDeg` and `PitchMinDeg..PitchMaxDeg`;
    - `AimMotor.C0 = baseC0 * CFrame.fromOrientation(rad(pitch), rad(yaw), 0)`;
    - the AimYawDeg and AimPitchDeg attributes.
  - **Fire:**
    - `ProjectileService.spawn(ship, player, CannonMath.muzzleCFrame(VoxelParts.pivotOf(cannon), yaw, pitch), Cannon.BallSpeed, Cannon.Damage)`. The server computes the muzzle; it never trusts the replicated Muzzle.
    - If a ball fired: Loaded false and readyAt = now + `Cannon.ReloadSeconds`. Loaded goes true then, if the same player still holds the claim.
  - **LeaveCannon:** `SeatStation.unseat`.
- It subscribes to `HullService.onSinking` and runs `SeatStation.forceRelease` on the ship's 4 seats.
- `unbindShip`, and `clear(player)` (SeatStation.clear).
- Depends on Balance, Content, CannonMath, VoxelParts, RateLimiter, BoardingService, ShipRegistry, SeatStation, ProjectileService and HullService.

**HullService (ModuleScript) — ServerScriptService.Services.HullService [M2]**
- **`bindShip(ship)`** is a spawn listener for every ship:
  - MaxHealth = `Ai.Health` when OwnerUserId == 0, else `Hull.MaxHealth`;
  - attributes MaxHealth, HullHealth, WaterLevel 0, Holes 0 and Sinking false;
  - state { holeCredit = 0, slots, patches };
  - on player ships, `BailHatch.BailPrompt` gets HoldDuration `Hull.BailHoldSeconds`, MaxActivationDistance `Hull.BailPromptMaxDistance` and RequiresLineOfSight false.
- **`applyHit(ship, position, damage, shooter: Player?, firingShip: Model): boolean`.** The first match wins:
  1. not bound, or Sinking → false;
  2. inside a SafeZone [M5] → false;
  3. a player's ball (shooter is a Player) → false unless `ship:GetAttribute("OwnerUserId") == 0`, an AI ship (until M5's rules);
  4. an AI's ball (firingShip has OwnerUserId 0) → false unless the ship's OwnerUserId equals firingShip's `DuelTargetUserId`, and that id is not 0;
  5. otherwise apply the hit and return true:
     - HullHealth −= damage, floored at 0; holeCredit += damage;
     - while holeCredit ≥ `Hull.HoleThresholdDamage`, Holes < `Hull.HolesMax` and HullHealth > 0: open a hole, and holeCredit −= threshold;
     - fire `onHit(ship, shooter, firingShip)`;
     - HullHealth 0 → beginSinking.
- **Holes:**
  - The slot is the free `HoleSlot<i>` on the hit's side (the sign of the hit's HullRoot-local X) nearest along Z, else the nearest free slot.
  - A clone of `ProjectileParts.HolePatch` is pivoted to the slot's WorldCFrame, gets the attribute `HoleSlot = i`, and is adopted with `ShipRegistry.adoptPart`.
  - On AI ships its RepairPrompt is destroyed.
  - On player ships the RepairPrompt gets HoldDuration `Hull.RepairHoldSeconds`, MaxActivationDistance `Hull.RepairPromptMaxDistance` and RequiresLineOfSight false.
  - The first hole on a player ship sends `Ui_Notify(Leak)`.
- **AI hit by a player:**
  - record `_hitters[ai][player] = now`;
  - the player's `PracticeHits += 1`;
  - `Ui_Notify(PracticeHit, math.ceil(HullHealth / Cannon.Damage))` while HullHealth > 0.
- **Water**, at `Hull.CheckHz`:
  - WaterLevel += Holes × `WaterPerHolePerSecond` × dt;
  - capped at `Hull.PracticeWaterCap` while the owner's FightComplete is not true;
  - `ShipController.setRideOffset(ship, WaterLevel × SinkDepthAtFull)`;
  - published rounded to 0.01, on change;
  - at 1 or more → beginSinking.
- **RepairPrompt.Triggered** (per patch) and **BailPrompt.Triggered** check:
  - RateLimiter `RepairPrompt` / `BailPrompt` (the cooldowns equal the holds);
  - the character guard;
  - the owner;
  - the ship is not Sinking;
  - `BoardingService.isAboard(player, ship)`, so nobody patches from the water;
  - `inReach(root, holder, MaxActivationDistance)`.
  - **Repair:** destroy the patch, free its slot, Holes −1, HullHealth + `RepairHealth` (capped at MaxHealth), `Ui_Notify(HolePatched)`.
  - **Bail:** only while WaterLevel > 0; WaterLevel −`BailAmount`, floored at 0.
- **`beginSinking(ship)`** runs once:
  1. Sinking = true;
  2. `ShipController.setHalted(ship, true)`;
  3. every BasePart's CollisionGroup = `SinkingShips`;
  4. `HelmService.forceRelease(ship)`;
  5. fire `onSinking(ship)`: CannonService releases the cannon seats, and AiShipService is told;
  6. [M4] cargo floats first;
  7. a player ship's owner gets `Ui_Notify(ShipSinking, Sink.Seconds + Sink.RespawnSeconds)`;
  8. an AI ship: every player in `_hitters` within `Ai.SinkCreditSeconds` gets `ShipsSunk += 1` and `Ui_Notify(PracticeSunk)`.
  - A thread then eases the ride offset from its current value to `Sink.DepthStuds` over `Sink.Seconds`, with setRideOffset each Heartbeat.
  - At the end, if the ship still exists: a player ship → `ShipRegistry.sinkDespawn(ship, Sink.RespawnSeconds)`; an AI ship → fire `onSunk(ship)`, then `ship:Destroy()`.
  - A hit on a Sinking ship never lands: rule 1 refuses it, and `Cannonballs` does not collide with `SinkingShips`.
- **Listeners** `onHit`, `onSinking` and `onSunk`, so HullService requires neither CannonService nor AiShipService. `unbindShip`, and `clear(player)` drops `_hitters` entries.
- Depends on Balance, Content, ShipRegistry, ShipController, HelmService, BoardingService, RateLimiter and VoxelParts.

**AiShipService (ModuleScript) — ServerScriptService.Services.AiShipService [M2]**
- **init.** After every init, `task.defer` spawns `Ai.MaxShips` ships with `ShipRegistry.spawnAi("Sparring")`.
  - Through `ShipRegistry.onShipDespawning`, any AI ship released for any reason (a sink or a destroy) respawns after `Ai.RespawnSeconds`, with `Ui_Notify(PracticeBack)` to every player whose FightStep ≥ 1.
- **Think**, at `Ai.ThinkHz`, each ship's body in pcall. `AiState` is Patrol, Approach, Duel or Sinking.
- **Steering is by heading:**
  - rel = ShipMath.relDeg(HeadingDeg, the bearing to the carrot);
  - |rel| ≤ `Ai.SteerCenterDeg` → rudder 0; > `Ai.SteerHardDeg` → ±2; otherwise ±1;
  - then `ShipController.setAiIntent(ship, Ai.PatrolSailNotch, rudder, false)`.
- **A valid target** is a player ship whose owner has `TutorialComplete == true`, whose HullRoot is within `Sparring.RadiusStuds` (flat) of `Sparring.Center`, with `AnchorDown == true` and not Sinking. M2 runs in Harbor mode only.
- **Patrol.**
  - The carrot is the next `Content.AiRoutes.Sparring.Waypoints` point.
  - It advances within `Ai.ArriveStuds`, or once the waypoint is more than 100° off the bow within 252 studs (2R).
  - Beyond `Ai.LeashStuds` from the centre, the carrot is the centre.
  - The nearest valid target becomes `DuelTargetUserId`, and the state goes to Approach.
- **Approach.**
  - The duel point P = target HullRoot CFrame * (s × `Ai.DuelRangeStuds`, 0, 0), where s puts P nearer Sparring.Center.
  - The entry point E = P ± target forward × `Ai.DuelLeadStuds`: whichever end is nearer the AI and within LeashStuds of the centre. If neither is, there is no E.
  - The carrot:
    - while the AI's X in the target's frame has |X| < `Ai.KeepAwayStuds` + 10, a side step at target CFrame * (s × (DuelRangeStuds + KeepAwayStuds), 0, AI local Z);
    - otherwise E, until within ArriveStuds or passed;
    - then P.
  - Within ArriveStuds of P: `setAiIntent(ship, 0, 0, true)`, and the state goes to Duel.
  - After `Ai.ApproachTimeoutSeconds` in Approach, it destroys the AI and calls `spawnAi("Sparring", a CFrame at P with the target's heading)`, going straight to Duel.
- **Duel.**
  - It holds anchored.
  - `Provoked` becomes true only when HullService.onHit reports a ball from the duel target's owner. A ball from any other player counts only for the sink credit.
  - If the AI has no duel target, a hitter whose ship is a valid target becomes the target, with Provoked true.
  - While Provoked, every `Ai.FireIntervalSeconds`, unless the target has `Ai.MercyHoles` or more open holes:
    - it picks the cannon on the target's side nearest the target;
    - it aims at the target HullRoot + (0, `Cannon.AimLiftStuds`, 0), plus a random offset in a flat disc of radius `Ai.AimErrorStuds`;
    - `CannonMath.aimAt` is clamped to the cannon limits, and AimMotor.C0 is set for the look;
    - it fires `ProjectileService.spawn(ai, nil, CannonMath.muzzleCFrame(...), Cannon.BallSpeed, Ai.Damage)`.
  - When the target stops being valid (weighs anchor, leaves the zone, sinks, or its owner leaves): DuelTargetUserId 0, Provoked false, anchor up, and back to Patrol.
- **onSinking(AI)** sets AiState Sinking. `clear(player)` sends an AI duelling that player's ship back to Patrol.
- Depends on Balance, Content, ShipMath, CannonMath, VoxelParts, ShipRegistry, ShipController, ProjectileService and HullService.
>>>>>>> REPLACE

### M45 — Data Flow: Cannon_Command row
<<<<<<< FIND
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex` (into `Content.CannonCommands`) | rate limit; integer in range; character guard passes and `humanoid.SeatPart ~= nil` (rejected before any lookup), named `CannonSeat`, on a ship they own or crew; Load only when unloaded; Fire only when loaded and reload elapsed; aim clamped to `Cannon.YawLimitDeg`, `PitchMinDeg..PitchMaxDeg`; not in a SafeZone [M5]. A Protected shooter may fire; the hit decides (Steal rules) | ProjectileService.spawn(`Barrel.Muzzle.WorldCFrame`, row speed) |
=======
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex: number` (into `Content.CannonCommands`, 1-6: AimLeft, AimRight, AimUp, AimDown, Fire, LeaveCannon) | 1) `RateLimiter.allow(player,"Cannon_Command")` (the flood guard) 2) `typeof == "number"`, integer, not NaN, `1..#Content.CannonCommands` 3) the kind's key: `Cannon_Fire` for Fire, else `Cannon_Aim` 4) the character guard passes and `humanoid.SeatPart ~= nil` (rejected before any lookup); the SeatPart is a CannonSeat bound in CannonService's seat table; `seat.Occupant == humanoid` and `SeatStation.occupantOf(seat) == player` 5) the ship: the player owns it (crew [M5]); not `Sinking`; the player's `TutorialComplete == true` 6) state: Aim only inside the limits; Fire only when `Loaded` and `now >= readyAt`; not in a SafeZone [M5]. A Protected shooter may fire; the hit decides (Steal rules). Silent on failure | Aim: AimMotor.C0 and AimYawDeg/AimPitchDeg. Fire: `ProjectileService.spawn(ship, player, CannonMath.muzzleCFrame(pivot, yaw, pitch), Cannon.BallSpeed, Cannon.Damage)`; the server computes position and velocity. LeaveCannon: `SeatStation.unseat` |
>>>>>>> REPLACE

### M46 — Data Flow: M2 pushes
<<<<<<< FIND
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising. The client also uses the AnchorRaising index to open the tutorial guide's raise window (cycle 5; no new remote).
=======
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising. The client also uses the AnchorRaising index to open the tutorial guide's raise window (cycle 5; no new remote). From M2 it also carries FightStepDone, PracticeHit, PracticeSunk, PracticeBack, Leak, HolePatched, ShipSinking and ShipBack (Content.Messages), each to the player it concerns.
>>>>>>> REPLACE

### M47 — Data Flow: M2 attributes
<<<<<<< FIND
  - later: `ShipsSunk` [M2], `Doubloons` [M4], and `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
=======
  - M2:
    - the player attributes `AtCannon`, `FightStep`, `FightComplete`, `PracticeHits` and `ShipsSunk`;
    - the ship attributes `HullHealth`, `MaxHealth`, `WaterLevel` (0.01 steps), `Holes` and `Sinking`, plus `AiState`, `DuelTargetUserId` and `Provoked` on AI ships;
    - the cannon attributes `Loaded`, `AimYawDeg`, `AimPitchDeg` and `Gunner`;
    - a cannonball's `FromShipId` and `Impact`.
  - later: `Doubloons` [M4], and `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
>>>>>>> REPLACE

### M48 — Config: M2 Guide rows
<<<<<<< FIND
key letters from HelmCommands.Key while PreferredInput is KeyboardAndMouse |
=======
key letters from HelmCommands.Key while PreferredInput is KeyboardAndMouse |
| Guide.FightEnabled [M2] | boolean | true | GuideRules | kill switch for the fight chain's cues (cycle 9). False gives exactly cycle 8's Off after the tutorial |
| Guide.AimYawToleranceDeg / AimPitchToleranceDeg [M2] | number | 8 / 2 | GuideRules.aimCoach | the coach says FIRE inside these. 8° is well inside the ±28° a 64-stud hull spans at 60 studs. 2° is above half the 3° step, so FIRE is always reachable |
>>>>>>> REPLACE

### M49 — Config: Trail ObstacleNames and CannonStandStuds
<<<<<<< FIND
| {string} | {"MainMast", "Capstan", "HelmPedestal"} | GuideTrail, GuideTrailRules | own-ship parts that routes go around; M2 adds its cannons as rows |
=======
| {string} | {"MainMast", "Capstan", "HelmPedestal", "CannonPort1", "CannonPort2", "CannonStarboard1", "CannonStarboard2"} (the 4 cannons from cycle 9) | GuideTrail, GuideTrailRules | own-ship parts that routes go around. A cannon Model boxes with its seat to x ∓(4.5..9.5), z ±(8..10). Its padded box passes the deck edge, so its detour always takes the inboard side. A part the ship lacks is skipped |
| Guide.Trail.CannonStandStuds [M2] | number | 4 | GuideTrailRules.shipEnd | a cannon's stand point: 4 studs from its seat toward midships, at (∓5.5, ±5). That is outside the padded box, and 4-5 studs from the CannonPrompt |
>>>>>>> REPLACE

### M50 — Config: MaxVertices
<<<<<<< FIND
| Guide.Trail.OnScreenMinChevrons / MaxVertices [M1] | number | 2 / 10 |
=======
| Guide.Trail.OnScreenMinChevrons / MaxVertices [M1] | number | 2 / 14 (10 before cycle 9: the 4 cannon detours add up to 4 vias) |
>>>>>>> REPLACE

### M51 — Config: the M2 rows
<<<<<<< FIND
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
=======
| RemoteCooldowns.Cannon_Command [M2] | number | 0.08 | RateLimiter (CannonService) | a flood guard, checked before the per-kind key |
| RemoteCooldowns.Cannon_Aim / Cannon_Fire [M2] | number | 0.1 / 0.3 | RateLimiter (CannonService) | one key per kind, so an aim press never eats a Fire. The client repeats aim every Ui.AimRepeatSeconds |
| RemoteCooldowns.CannonPrompt / RepairPrompt / BailPrompt [M2] | number | 0.5 / 1.5 / 1.0 | RateLimiter (CannonService, HullService) | RepairPrompt and BailPrompt equal their holds, so skipping the hold gains nothing |
| Cannon.YawLimitDeg / PitchMinDeg / PitchMaxDeg / AimStepDeg [M2] | number | 24 / -5 / 12 / 3 | CannonService, AiShipService, GuideRules | the barrel stays near its 2-wide gun port, and 3° steps reach the duel window in one or two presses |
| Cannon.BallSpeed / BallGravity [M2] | number | 160 / 60 | CannonService, ProjectileService, AiShipService, GuideView (CannonMath) | ProjectileService's own gravity, so workspace.Gravity and jumps are untouched. From the 6-stud muzzle, pitch 0 lands 71.6 studs out and +3° lands 97. At the 70-stud duel, every pitch from −3° to +6° hits |
| Cannon.Damage / LoadSeconds / ReloadSeconds [M2] | number | 20 / 1 / 3 | CannonService, HullService (pips, toasts) | 3 hits sink the practice ship (Ai.Health 60). It auto-loads after you sit, then reloads in 3 s. M3's Standard CannonTypes row is seeded from these |
| Cannon.MaxBallsInFlight / BallMaxLifeSeconds / ImpactHoldSeconds [M2] | number | 24 / 6 / 0.2 | ProjectileService | caps. A ball lingers, invisible, at its impact point long enough for the Impact attribute to replicate |
| Cannon.PromptMaxDistance / AimLiftStuds [M2] | number | 8 / 2 | CannonService; AiShipService, GuideView | CannonPrompt reach from the stand point (about 5 studs); aim at the target hull 2 studs above its waterline |
| Cannon.ExitOffset [M2] | Vector3 | (0, 0, 4) | CannonService (SeatStation exit) | cannon-local, inboard of the seat: ship (∓4, 5, ±9) plus stand height, clear of the Capstan and the BailHatch |
| Hull.MaxHealth / HoleThresholdDamage / HolesMax [M2] | number | 100 / 15 / 6 | HullService | a player ship takes 10 practice hits; one hole per 15 damage |
| Hull.WaterPerHolePerSecond / BailAmount / SinkDepthAtFull / RepairHealth [M2] | number | 0.01 / 0.1 / 3 / 15 | HullService | 2 open holes fill the hold in 50 s. The deck stays 2 studs above the sea at full water. A patch heals one and a half practice hits |
| Hull.PracticeWaterCap [M2] | number | 0.8 | HullService | while the owner's FightComplete is false, water never sinks the ship, so the first fight is lost only by health, which the mercy rule protects |
| Hull.RepairHoldSeconds / BailHoldSeconds / RepairPromptMaxDistance / BailPromptMaxDistance / CheckHz [M2] | number | 1.5 / 1.0 / 12 / 10 / 5 | HullService | deliberate holds. A patch at HoleSlot y 3 is about 7 studs from the deck |
| Sink.Seconds / DepthStuds / RespawnSeconds [M2] | number | 8 / 7 / 8 | HullService, ShipRegistry (hold), ShipVisuals | a cartoon settle that ends with the deck top 2 studs under the surface. Your ship is back at its berth 16 s after the settle began |
| Sparring.Center / RadiusStuds [M2] | Vector3 / number | (-360, 0, -360) / 150 | TutorialService, CourseService, AiShipService, GuideView, the steering chunk | the practice zone, at least 147 studs from every course buoy and inside HarborBounds |
| Ai.MaxShips [M2] | number | 1 (2 from M5) | AiShipService, ShipRegistry | part budget: 2 x 180 at peak; Convoy Day never exceeds it |
| Ai.Health / Damage / RespawnSeconds / ThinkHz [M2] | number | 60 / 10 / 15 / 4 | HullService, AiShipService | 3 player hits sink it; its hit costs a player ship a tenth of its health; back 15 s after it goes |
| Ai.PatrolSailNotch / ArriveStuds / LeashStuds [M2] | number | 1 / 40 / 220 | AiShipService | half sail (12 studs/s, turn radius 126); a waypoint counts within 40; beyond 220 from the centre it heads back |
| Ai.DuelRangeStuds / DuelLeadStuds / KeepAwayStuds / ApproachTimeoutSeconds [M2] | number | 70 / 130 / 40 / 90 | AiShipService | parks 70 off your beam, where a pitch-0 shot hits; runs in parallel from 130 fore or aft; never closer than 40 across your beam; an approach slower than 90 s respawns it at the duel point |
| Ai.SteerHardDeg / SteerCenterDeg [M2] | number | 20 / 5 | AiShipService | the walkthrough's two-level rudder rule, by heading |
| Ai.FireIntervalSeconds / AimErrorStuds / MercyHoles / SinkCreditSeconds [M2] | number | 6 / 14 / 2 / 30 | AiShipService, HullService | slow, forgiving return fire, only after you hit it; most shots land near; it holds fire while its target has 2 open holes; everyone who hit it in the last 30 s gets the sink |
| Ui.SinkBubbleRate / SinkFadeSeconds [M2] | number | 30 / 2 | ShipVisuals | Bubbles per second while Sinking; the fade over the settle's last 2 s |
| Ui.PuffCount / SplashCount / ChipCount / ConfettiCount [M2] | number | 8 / 20 / 12 / 40 | ShipVisuals | the muzzle puff, the water splash, the hull chips and the first-sink confetti |
| Ui.EffectSeconds / EffectSpeed / AimRepeatSeconds [M2] | number | 1 / 10 / 0.15 | ShipVisuals; HudController | particle lifetime and speed; aim buttons and keys repeat while held, above the Cannon_Aim gap |
>>>>>>> REPLACE

### M52 — Content: Messages rows
<<<<<<< FIND
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
=======
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown. M2 adds 8 rows (14 in all). The words are kind: never kill, dead, enemy or destroy.
  7. FightStepDone "Fight step {arg}/{fightsteps} done" (HudController fills `{fightsteps}` = #FightSteps)
  8. PracticeHit "Hit! {arg} more to go"
  9. PracticeSunk "Practice ship sunk! ⚓"
  10. PracticeBack "The practice ship is back!"
  11. Leak "Leak! Patch the hole"
  12. HolePatched "Hole patched!"
  13. ShipSinking "Your ship will be back in {arg} s ⚓" (arg = Sink.Seconds + Sink.RespawnSeconds)
  14. ShipBack "Your ship is back!"
>>>>>>> REPLACE

### M53 — Content: GuideButtons rows
<<<<<<< FIND
    8. RudderRightButton, AboveRow, RudderRight
=======
    8. RudderRightButton, AboveRow, RudderRight
    9. FireButton, Top, CannonCommand Fire [M2]
    10. AimLeftButton, AboveRow, CannonCommand AimLeft [M2]
    11. AimRightButton, AboveRow, CannonCommand AimRight [M2]
    12. AimUpButton, Top, CannonCommand AimUp [M2]
    13. AimDownButton, Bottom, CannonCommand AimDown [M2]
    14. LeaveCannonButton, Bottom, CannonCommand LeaveCannon [M2]
  - From M2 the row type gains `CannonCommand: string?`, a CannonCommands Id. Its Key feeds the KeyCap, and its row's Button must equal Id. A row carries Command or CannonCommand, never both.
>>>>>>> REPLACE

### M54 — Content: CannonCommands, FightSteps, AiRoutes, CannonTypes seed
<<<<<<< FIND
- `CannonCommands` [M2]: AimLeft, AimRight, AimUp, AimDown, Load, Fire.
- `AiRoutes` [M2]: `{Id="Sparring", Waypoints={(-300,0,-200),(-300,0,-500),(-150,0,-650),(-150,0,-300)}}`.
- `CannonTypes` [M3]: sidegrades whose DPS is within ±15% at each one's preferred range.
  - Standard: damage 20, reload 4, speed 160
=======
- `CannonCommands` [M2], rows `{Id, Key, Button}`, like HelmCommands (lookup `CannonCommandIndex`):
  1. AimLeft, A, AimLeftButton
  2. AimRight, D, AimRightButton
  3. AimUp, W, AimUpButton
  4. AimDown, S, AimDownButton
  5. Fire, F, FireButton
  6. LeaveCannon, Space (engine), LeaveCannonButton
  - There is no Load row: CannonService loads on sitting and after each reload.
- `FightSteps` [M2], rows `{Id, Check, Icon, Hint, Guide}`, like TutorialSteps (lookup `FightStepIndex`). TutorialService runs them after TutorialComplete:
  1. SailToSpar, InSparring, "⛵→◎", "Sail to the practice buoy", Spar
  2. AnchorSpar, AnchoredInSparring, "⚓", "Drop anchor", Anchor
  3. ManCannon, AtCannon, "🪑", "Man a cannon", Cannon
  4. FirstHit, FirstHit, "🎯", "Aim and fire", Fire
  5. SinkPractice, SankPractice, "🏁", "Sink the practice ship", Fire
- `AiRoutes` [M2]: `{Id = "Sparring", DisplayName = "Practice Ship", Livery = {Sail = "E8483B", Stripe = "F5F5F5"}, Waypoints = {(-360,0,-490), (-247,0,-425), (-247,0,-295), (-360,0,-230), (-473,0,-295), (-473,0,-425)}}`.
  - The route is a clockwise hexagon of radius 130 round Sparring.Center: legs of 130, 60° corners.
  - The livery is Sloop.json's `Sparring` variant, colours no player can equip.
- `CannonTypes` [M3]: sidegrades whose DPS is within ±15% at each one's preferred range.
  - Standard: damage 20, reload 3, speed 160, seeded from the M2 Cannon rows (gravity 60). M3 re-derives Long and Swivel against gravity 60.
>>>>>>> REPLACE

### M55 — Player Data: M2 attributes session-only
<<<<<<< FIND
M1 and M2 are session-only.
=======
M1 and M2 are session-only: M2's FightStep, FightComplete, PracticeHits and ShipsSunk too. M3 can save `tutorialComplete` and `stats.shipsSunk`, which are already in schema v1.
>>>>>>> REPLACE

### M56 — Streaming: SparringBuoy Atomic
<<<<<<< FIND
- Every Buoy Model and FinishFlag Model is `Atomic`.
=======
- Every Buoy Model and FinishFlag Model is `Atomic`, the SparringBuoy [M2] included.
>>>>>>> REPLACE

### M57 — Explicit collision: M2 parts
<<<<<<< FIND
  - `BerthSign.Board`/`Post` and `FinishFlag` `Pole`/`Flag`/`Cap`: CanCollide false, CanQuery false. They are decor; the buoys mark the finish gate, so a ship never pins itself on a flag pole.
=======
  - `BerthSign.Board`/`Post` and `FinishFlag` `Pole`/`Flag`/`Cap`: CanCollide false, CanQuery false. They are decor; the buoys mark the finish gate, so a ship never pins itself on a flag pole.
  - [M2] Cannon parts and the BailHatch:
    - cannon `Carriage`: CanCollide true, CanQuery true, a solid you walk around (Box collision, x ∓(6.5..9));
    - cannon `Barrel`: CanCollide and CanQuery false, so it never shoves a character as it turns;
    - `CannonSeat`: CanCollide and CanQuery false;
    - `BailHatch`: CanCollide true, CanQuery true, a 1-stud step.
  - [M2] `SparringBuoy` Float and Lamp: CanCollide false and CanQuery false, so no ship pins on it.
>>>>>>> REPLACE

### M58 — Exceptions to pure voxel: M2 emitters
<<<<<<< FIND
  - ParticleEmitters: Wake, Burst, Bubbles [M2]. ShipVisuals creates them in code under the Attachments the world-builder places (D6); the place stores none.
=======
  - ParticleEmitters: Wake, Burst, Bubbles, Confetti, Puff, Splash and Chips (the last five M2). ShipVisuals creates them all in code: Wake, Burst and Bubbles under the Attachments the world-builder places (D6), and the M2 effects under pooled Attachments below `workspace.Terrain`. The place stores none.
>>>>>>> REPLACE

### M59 — Exceptions to pure voxel: PracticeGui
<<<<<<< FIND
the floating-loot beacon [M4], the revenge marker [M5].
=======
the practice ship's PracticeGui [M2] (ShipVisuals, runtime), the floating-loot beacon [M4], the revenge marker [M5].
>>>>>>> REPLACE

### M60 — Voxel asset map: Sloop, SparringBuoy, ProjectileParts
<<<<<<< FIND
| ServerStorage.ShipTemplates.Sloop | Sloop.json | parts + 7 selective unions | 153 voxel + 5 functional = 158 | built at `CFrame.new(300, 0, 0)` |
=======
| ServerStorage.ShipTemplates.Sloop | Sloop.json (M2 re-author: Rails 44, BailHatch) + Cannon.json x 4 [M2] | parts + 7 selective unions; cannons in union mode (M2 step 1c) | 158 voxel + 5 functional + 12 cannon parts = 175 (158 in M1) | built at `CFrame.new(300, 0, 0)` |
| Map.SparringWaters.SparringBuoy [M2] | Buoy.json (default variant) | union: Float union + Lamp Part | 2 | `CFrame.new(-360, 0, -360)` |
| ServerStorage.ProjectileParts [M2] | Cannonball.json, HolePatch.json | parts | 2 | built at `CFrame.new(300, 80, 0)`, then moved |
>>>>>>> REPLACE

### M61 — Voxel assets to author: M2 (done and the re-author spec)
<<<<<<< FIND
- **M2:**
  - **Cannon.json** (0.5-stud prop, about 2x1.5x3; origin = centre of the carriage base; the barrel points -Z):
    - `Carriage` and `Barrel` are separate named parts, each a union. A fallback is rebuilt, never shipped.
    - The trunnion axis runs along model X at local (0, 1, 0). The barrel mouth is at local (0, 1, -1.5).
  - **Cannonball.json** (0.5-stud grid): one 1x1x1 box.
  - **HolePatch.json** (0.5-stud grid): one 0.5x2x2 box, key h.
  - **Sloop.mjs re-author:**
    - 4 gun ports in `Rails`: post gaps at z -10..-8 and 8..10 on both sides, with the cap rail kept and keys R/q only. This splits 4 R boxes, so Rails goes from 40 to 44 parts.
    - `BailHatch`: a one-box named part at x -2..2, y 5..6, z 8..12, key q.
=======
- **M2** (cycle 9):
  - **Cannon.json, Cannonball.json, HolePatch.json** exist; check-specs passes. Their box specs stay the contract:
    - Cannon: 2x1.5x3. Carriage x -1..1, y 0..1.5, z -1..1.5; Barrel x -0.5..0.5, y 0.5..1.5, z -1.5..1. Trunnion at (0,1,0), mouth at (0,1,-1.5). Carriage and Barrel are each a union, and a fallback is rebuilt, never shipped.
    - Cannonball: one 1x1x1 box, key M.
    - HolePatch: one 0.5x2x2 box, key h.
  - **Sloop.mjs re-author.** Not done before cycle 9; Build Order M2 step 0 does it.
    - a. After `const STRIPE_Y`, add `const PORTS = [[-10, -9], [8, 9]]; const inPort = (z) => PORTS.some(([a, b]) => z >= a && z <= b);`. These are voxel z indices, so the ports cover studs z -10..-8 and 8..10.
    - b. In the Rails loop, use `if (!inPort(z)) p.box(x, 5, z, x, 6, z, 'R');` and keep `p.set(x, 7, z, 'q')`.
      - The cap rail runs over each port, and mirrorX opens the starboard ports too.
      - Each port is x ±(9..10), y 5..7, 2 studs long.
    - c. After QuarterdeckRails, add `parts.push(new Part('BailHatch').box(-2, 5, 8, 1, 5, 11, 'q').out());`.
      - That is studs x -2..2, y 5..6, z 8..12, key q.
      - It sits on the deck planks and replaces none; its top (6) is flush with ramp step 1.
      - HullBody and its mass are unchanged.
    - Measured on a scratch copy (2026-09-26):
      - Rails goes from 40 to 44 boxes, and the Sloop from 210 to 215.
      - The palette stays at 12 keys.
      - Voxel BaseParts after the 7 unions go from 153 to 158.
    - d. Sloop.mjs's generated notes gain the M2 counts: 175 BaseParts, 170 RootWelds + 4 AimMotors. `hold-fast-assets.md` marks the M2 re-author done.
    - e. check-specs.mjs gains a Sloop block:
      - BailHatch `box: [-2,5,8,2,6,12], one: true, keys: 'q'`, and Rails `keys: 'Rq'`;
      - no Rails voxel in x ±(9..10), y 5..7, z ±(8..10), with the q cap at y 7..8 over each port;
      - Rails 44 boxes and the Sloop 215, with at most 12 keys;
      - a placement check: the Cannon voxels at the 4 cannon frames, plus a 2x1x2 seat at cannon-local (0,0.5,2.5), share no voxel with the Sloop. It reads 16 overlaps on the M1 Sloop.
    - f. Render Sloop.png for review, and commit Sloop.json with LF endings.
>>>>>>> REPLACE

### M62 — World Layout: the SparringWaters zone
<<<<<<< FIND
### Ship template: Sloop [M1]
=======
### SparringWaters [M2]  (Workspace.Map.SparringWaters, a Folder)
- **Position:** Vector3(-360, 0, -360) centre (`Balance.Sparring.Center`).
- **Dimensions:** open water, a circle of radius 150 (`Sparring.RadiusStuds`): x -510..-210, z -510..-210. The practice ship's patrol hexagon has radius 130.
- **Floor / Walls / Accent:** Terrain water only. Buoy float #E8483B. The lamp is Neon, coloured on the client: amber #FFB43B while your FightStep is 1 or 2, else #F5F5F5.
- **Lighting:** none added.
- **Part count:** 3. **Voxel assets:** Buoy (default variant). **Assets:** none.
- **Connections:** open water only (Connection Point, M2).
  - From the FinishGate (0,0,-600) to the circle edge near (-235,0,-443) is about 283 studs.
  - From the cove mouth (0,0,60) it is about 540 studs.
- **Key objects:**
  - `SparringBuoy`: a Model (Buoy.json in union mode: Float union + Lamp Part).
    - Pivot `CFrame.new(-360, 0, -360)`, `ModelStreamingMode Atomic`.
    - Tag `Buoy`, attribute `Sparring = true`, and no GateIndex.
    - Float and Lamp have CanCollide, CanQuery and CanTouch false.
  - `SparringCamera`: Part (1,1,1) at (-360, 80, -200). Transparency 1; CanCollide, CanQuery and CanTouch false; Anchored; SmoothPlastic. Tag `CameraPoint`, ZoneName "SparringWaters", FieldOfView 70, LookAt (-360, 0, -360).
- **Clearances:**
  - At least 147 studs from every BuoyCourse buoy. The nearest, Gate2 BuoyLeft (-110,0,-200), is 297 from the centre.
  - The patrol's worst drift, about 170 from the centre (x ≥ -530), stays inside HarborBounds (MinX -560).
  - TreasureIsle [M4] (-380,-760) is 400 away.
- **Character:** an open practice ring, marked by one buoy that glows amber while you are headed there.
- **Life:** ambient, the red-and-white practice ship patrols its hexagon. Reactive, it comes alongside your anchored ship, holds 70 studs off, and its plank pips drop with each hit.

### Ship template: Sloop [M1]
>>>>>>> REPLACE

### M63 — Sloop: part count
<<<<<<< FIND
- **Part count:** 158 BaseParts = 210 voxel boxes − 57 saved by the 7 unions + 5 functional parts. There are 157 RootWelds.
=======
- **Part count:** 175 BaseParts from M2 = 215 voxel boxes − 57 saved by the 7 unions + 5 functional parts + 12 cannon parts (4 × Carriage, Barrel, CannonSeat). There are 170 RootWelds and 4 AimMotors. In M1 it was 158 = 210 − 57 + 5, with 157 RootWelds.
>>>>>>> REPLACE

### M64 — Sloop: Rails with gun ports
<<<<<<< FIND
    - `Rails`: 40 parts, y 5..8, z -31..18, gangway gaps at z -5..5.
=======
    - `Rails`: 44 parts from M2 (40 in M1), y 5..8, z -31..18, with gangway gaps at z -5..5 and 4 gun ports (post gaps at x ±(9..10), y 5..7, z ±(8..10); the cap rail runs over them).
>>>>>>> REPLACE

### M65 — Sloop: M2 named parts
<<<<<<< FIND
    - `NamePlate`: x -4..4, y 2..4, z 32..33. It holds the SurfaceGui `NameGui` (Face Back) with `NameLabel`.
=======
    - `NamePlate`: x -4..4, y 2..4, z 32..33. It holds the SurfaceGui `NameGui` (Face Back) with `NameLabel`.
  - **M2 (cycle 9):**
    - The cannons: `CannonPort1` (-8,5,-9), `CannonPort2` (-8,5,9), `CannonStarboard1` (8,5,-9) and `CannonStarboard2` (8,5,9).
      - Each is a Model with frame F = HullRoot * CFrame.new(x,5,z) * CFrame.Angles(0, ±π/2, 0): + on port, − on starboard, so the barrel's -Z faces outboard.
      - `Carriage`: a union and the PrimaryPart, with PivotOffset F. CanCollide true, CanQuery true, CanTouch false. Footprint x ∓(6.5..9), z ±(8..10).
      - `Barrel`: a union with CanCollide, CanQuery and CanTouch false, and no RootWeld. Its Attachment `Muzzle` sits at F * (0,1,-1.5), with LookVector outboard.
      - `AimMotor`: a Motor6D in Carriage, Part0 Carriage, Part1 Barrel, set by the trunnion recipe.
      - `CannonSeat`: a Seat (2,1,2) at F * (0,0.5,2.5), which is ship (∓5.5,5.5,±9), facing outboard. Transparency 1; CanCollide, CanQuery and CanTouch false; Massless; SmoothPlastic. Tag `Interactable`, InteractKind "Cannon".
      - `CannonPrompt` on CannonSeat: ActionText "Man cannon", E, HoldDuration 0, MaxActivationDistance 8, RequiresLineOfSight false. Attributes `OwnerOnly = true` and `AfterTutorial = true`.
      - The Model box, seat included, is x ∓(4.5..9.5), z ±(8..10).
    - `BailHatch`: one box at x -2..2, y 5..6, z 8..12, key q, in front of the ramp with its top flush with ramp step 1.
      - CanCollide true, CanQuery true, CanTouch false. Tag `Interactable`, InteractKind "Bail".
      - `BailPrompt`: ActionText "Bail water", E, MaxActivationDistance 10, RequiresLineOfSight false, `OwnerOnly = true`, `WhenLeaking = true`. HullService sets HoldDuration.
>>>>>>> REPLACE

### M66 — Sloop: M2 HullRoot attachments
<<<<<<< FIND
    - `WakeAttachment` (0,0,37), just aft of the rudder. It is an Attachment only; ShipVisuals creates the ParticleEmitter `Wake` under it (D6).
=======
    - `WakeAttachment` (0,0,37), just aft of the rudder. It is an Attachment only; ShipVisuals creates the ParticleEmitter `Wake` under it (D6).
    - `HoleSlot1`..`HoleSlot6` [M2] at (-10.25,3,-12), (-10.25,3,4), (-10.25,3,20), (10.25,3,-12), (10.25,3,4) and (10.25,3,20).
      - They sit over the blue stripe (y 2..4), clear of the ladders (z -1..1) and the anchors (z -19..-14).
      - A patch there straddles the hull face, about 7 studs from the deck.
    - `BubblesAttachment` [M2] at (0,5.5,0), on the deck. It is an Attachment only; ShipVisuals creates `Bubbles` (D6).
>>>>>>> REPLACE

### M67 — Sloop: welds
<<<<<<< FIND
  - Every BasePart except HullRoot has a WeldConstraint `RootWeld` (Part0 HullRoot, Part1 the part), **parented to its Part1**. There are 157 in all.
=======
  - Every BasePart except HullRoot and the 4 Barrels has a WeldConstraint `RootWeld` (Part0 HullRoot, Part1 the part), **parented to its Part1**. There are 170 from M2 (157 in M1).
>>>>>>> REPLACE

### M68 — Later zones: SparringWaters now specified
<<<<<<< FIND
- **SparringWaters [M2]:** no parts. The AI route is in `Content.AiRoutes` (x -300..-150, z -200..-650). The template gains:
  - 4 cannons: `CannonPort1` (-8,5,-9), `CannonPort2` (-8,5,9), `CannonStarboard1` (8,5,-9), `CannonStarboard2` (8,5,9).
    - Port cannons are rotated `CFrame.Angles(0, math.pi/2, 0)` and starboard cannons `CFrame.Angles(0, -math.pi/2, 0)`, so the barrel's -Z faces outboard.
    - Each is a Model with Carriage, Barrel (+ Muzzle Attachment), AimMotor (trunnion recipe under CannonService), CannonSeat, and CannonPrompt on CannonSeat.
  - 6 `HoleSlot` Attachments on HullRoot, at (±10.25,1,-12), (±10.25,1,4) and (±10.25,1,20).
  - `BubblesAttachment` on HullRoot at (0,0,0). It is an Attachment only, with no emitter (ShipVisuals creates `Bubbles`, D6).
  - A `BailHatch` Part with `BailPrompt`.
  - The Rails gun ports split 4 R boxes (+4).
  - Parts: +17 BaseParts per ship: 12 cannon parts + BailHatch + 4 Rails boxes. The template becomes 175. RootWelds = BaseParts − 1 − 4 (the Barrels ride on AimMotor).
=======
- **SparringWaters [M2]:** specified in cycle 9. See the zone block "SparringWaters" (3 parts) and the Sloop block's M2 entries.
  - The template gains 17 parts: 12 cannon parts, the BailHatch and 4 Rails boxes. It becomes 175.
  - RootWelds = BaseParts − 1 − 4, because the Barrels ride on AimMotor.
>>>>>>> REPLACE

### M69 — Tags: Buoy
<<<<<<< FIND
| Buoy [M1] | Model (BuoyLeft/BuoyRight: Float union + Lamp Part) | BuoyCourse | 8 | GateIndex: number | client bob and lamp colour | world-builder |
=======
| Buoy [M1] | Model (BuoyLeft/BuoyRight/SparringBuoy: Float union + Lamp Part) | BuoyCourse (8), SparringWaters (1) [M2] | 9 from M2 (8 before) | GateIndex: number (course buoys); Sparring: boolean = true (SparringBuoy, no GateIndex) | client bob and lamp colour | world-builder |
>>>>>>> REPLACE

### M70 — Tags: Interactable
<<<<<<< FIND
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+4 at M5; +3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
=======
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) / Seat (CannonSeat, CanCollide false) [M2] / Part (BailHatch, CanCollide true) [M2] | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]) | 12 in Edit from M2 (7 before), counted outside ServerStorage.M2TemplateBackup while it exists; +4 at M5; +8 per spawned player ship, 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" | markers(), playtester | world-builder |
>>>>>>> REPLACE

### M71 — Tags: CameraPoint
<<<<<<< FIND
| CameraPoint [M1] | Part (ShoreCamera, HarborCamera, CourseCamera; IsleCamera [M4]; OpenSeaCamera [M5]) | Shore, HarborCove, BuoyCourse (+TreasureIsle M4, +OpenSea M5) | 3 (+1 at M4, +1 at M5) |
=======
| CameraPoint [M1] | Part (ShoreCamera, HarborCamera, CourseCamera; SparringCamera [M2]; IsleCamera [M4]; OpenSeaCamera [M5]) | Shore, HarborCove, BuoyCourse, SparringWaters [M2] (+TreasureIsle M4, +OpenSea M5) | 4 from M2 (3 before; +1 at M4, +1 at M5) |
>>>>>>> REPLACE

### M72 — Tags: Ship attributes
<<<<<<< FIND
NextGateRelDeg: number; Sinking: boolean = false [M2] | all ship lookups, VoxelParts.shipOf | ShipRegistry (Sinking: HullService) |
=======
NextGateRelDeg: number; Sinking: boolean = false [M2]; MaxHealth, HullHealth: number = 100 (60 on AI ships) [M2]; WaterLevel: number = 0 [M2]; Holes: number = 0 [M2]; AiState: string, DuelTargetUserId: number = 0, Provoked: boolean = false (AI ships) [M2] | all ship lookups, VoxelParts.shipOf | ShipRegistry (Sinking, MaxHealth, HullHealth, WaterLevel, Holes: HullService; AiState, DuelTargetUserId, Provoked: AiShipService) |
>>>>>>> REPLACE

### M73 — Tags: AiShip
<<<<<<< FIND
| AiShip [M2] | Model | Workspace.Ships | 1 (M2); up to Ai.MaxShips = 2 (M5) | Route: string = "Sparring" | AI | AiShipService |
=======
| AiShip [M2] | Model (`Ai_<n>`) | Workspace.Ships | 0 in Edit; 1 at run time in M2; up to Ai.MaxShips = 2 (M5) | Route: string = "Sparring"; AiState: string = "Patrol" | AI ships; no prompt and no Interactable tag (spawnAi strips them) | ShipRegistry.spawnAi |
>>>>>>> REPLACE

### M74 — Prompt attributes: AfterTutorial, WhenLeaking
<<<<<<< FIND
Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt and BankPrompt [M4]. It is never set on StealPrompt, PickupPrompt or ShipwrightPrompt.
=======
Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt and BankPrompt [M4]. It is never set on StealPrompt, PickupPrompt or ShipwrightPrompt.

M2 adds two client-filter attributes. The server never writes Enabled on a flagged prompt, and every handler refuses on its own.
- `AfterTutorial: boolean` on CannonPrompt: hidden until the local TutorialComplete.
- `WhenLeaking: boolean` on BailPrompt: hidden unless your ship's WaterLevel > 0.
>>>>>>> REPLACE

### M75 — UI Brief tree: CannonPanel and HullGauge
<<<<<<< FIND
LeaveHelmButton  Pos (0.86,0.44) Size (0.12,0.12)
=======
LeaveHelmButton  Pos (0.86,0.44) Size (0.12,0.12)
  CannonPanel     Frame Pos (0,0) Size (1,1) BackgroundTransparency 1, Visible false   [M2] (visible while AtCannon; the helm's slots)
    PitchColumn   Frame Pos (0.72,0.20) Size (0.11,0.42)
      AimUpButton "▲" (1,0.36) at (0,0)     PitchGauge (1,0.20) at (0,0.40) with PitchMarker     AimDownButton "▼" (1,0.36) at (0,0.64)
    AimRow        Frame Pos (0.27,0.78) Size (0.46,0.18)
      YawGauge (1,0.25) at (0,0) with YawMarker     AimLeftButton "◀" (0.45,0.70) at (0,0.30)     AimRightButton "▶" (0.45,0.70) at (0.55,0.30)
    FireButton    "FIRE" Pos (0.84,0.27) Size (0.14,0.15); child ReloadFill (Frame, AnchorPoint (0,1), Pos (0,1), Size (1, 0..1))
    LeaveCannonButton "⤵" Pos (0.86,0.44) Size (0.12,0.12)
  HullGauge       Frame Pos (0.84,0.13) Size (0.14,0.05), Visible false, Active false   [M2]
    HullIcon "🛠" (0.2,0.5) at (0,0)     HullBar (0.78,0.4) at (0.22,0.05) > HullFill (Size X = HullHealth / MaxHealth)
    WaterIcon "💧" (0.2,0.5) at (0,0.5)   WaterBar (0.78,0.4) at (0.22,0.55) > WaterFill (Size X = WaterLevel)
>>>>>>> REPLACE

### M76 — UI Brief: cannon pointer placements
<<<<<<< FIND
| RudderLeft/Center/RightButton | AboveRow | y 0.71-0.77 | tip at RudderRow's top, over the button's x; clear of the RudderGauge pips; ActionButton is hidden at the helm |
=======
| RudderLeft/Center/RightButton | AboveRow | y 0.71-0.77 | tip at RudderRow's top, over the button's x; clear of the RudderGauge pips; ActionButton is hidden at the helm |
    | FireButton [M2] | Top | x 0.89-0.93, y 0.19-0.26 | below HullGauge (y ≤ 0.18) |
    | AimUpButton [M2] | Top | x 0.75-0.80, y 0.12-0.19 | the SailUpButton slot |
    | AimDownButton [M2] | Bottom | x 0.75-0.80, y 0.63-0.70 | left of the jump zone |
    | AimLeft/RightButton [M2] | AboveRow | y 0.71-0.77 | the rudder row's slot; ActionButton is hidden at a cannon |
    | LeaveCannonButton [M2] | Bottom | y 0.57-0.63 | the LeaveHelmButton slot |
>>>>>>> REPLACE

### M77 — UI Brief: the M2 fight UI
<<<<<<< FIND
## Signature Moments
=======
- **M2 fight UI (cycle 9).**
  - **CannonPanel** is visible while `AtCannon`. HelmPanel stays hidden, and ActionButton and ReturnButton hide. It reuses the helm's slots, so a thumb already knows where things are.
  - **Keys:** A and D aim left and right, W and S aim up and down, F fires. Space (the engine's jump) leaves the seat, as LeaveCannonButton does. Aim repeats every `Ui.AimRepeatSeconds` while held; FIRE fires once per press.
  - **Gauges.** YawMarker and PitchMarker show AimYawDeg and AimPitchDeg within their limits; left is left on screen. ReloadFill grows from the bottom:
    - from 0 to full over `Cannon.ReloadSeconds` after a shot;
    - over `Cannon.LoadSeconds` after you sit;
    - it stays full while `Loaded`.
  - **HullGauge** is visible while your ship exists and HullHealth < MaxHealth, WaterLevel > 0, or AtCannon.
    - HullFill (#A8743F) and WaterFill (#2E6FB5), with no red and no flashing.
    - A first hole also shows the "Leak! Patch the hole" toast.
  - **TutorialPanel** shows the fight chain after the tutorial: the FightSteps Icon and Hint, and the counter n/5.
  - **PracticeGui** is a runtime BillboardGui built by ShipVisuals; there is no StarterGui instance.
    - It sits on the practice ship's MastFlag: Size 8x2 studs, StudsOffset (0,6,0), AlwaysOnTop false, LightInfluence 0.
    - It holds a TextLabel "Practice Ship" (#F5F5F5 on #3A3F45 at 0.35 transparency) and a row of plank pips (#A8743F, and #5A3A22 when lost).
    - There is one pip per `ceil(MaxHealth / Cannon.Damage)`, and `ceil(HullHealth / Cannon.Damage)` are lit.
  - **Effects** (ShipVisuals): a puff, a splash, chips and confetti. There is no fire, flash, smoke column or blast look.
  - **Script-owned:** CannonPanel and HullGauge Visible, the marker positions, the fill sizes, and PracticeGui.
  - **ui-designer** styles CannonPanel and HullGauge like HelmPanel (UICorner, UIStroke, palette, GothamBold, MinTextSize 14) and proposes Balance.Ui values. The Phase-2 vfx-designer would tune the effects.
  - Every button is at least 0.12 of screen height, and nothing interactive sits in either CoreGui corner. There is no TextBox.

## Signature Moments
>>>>>>> REPLACE

### M78 — Signature Moment 4: First sink
<<<<<<< FIND
## Connection Point
=======
4. **First sink [M2].**
   - Trigger: the practice ship's `Sinking` turns true, when the third hit takes its health to 0.
   - What happens:
     - gold confetti bursts at its mast, and its plank pips empty;
     - the toast "Practice ship sunk! ⚓" shows, and TutorialPanel pulses to 5/5;
     - the ship settles 7 studs over 8 s, with white bubbles and a fade;
     - 15 s later it is back ("The practice ship is back!").
   - Aftermath: the player knows the cannons, and the practice ship waits for a rematch.
   - Built by: HullService, AiShipService and ShipVisuals (scripter), and the template cannons (world-builder).

## Connection Point
>>>>>>> REPLACE

### M79 — Connection Point: M2
<<<<<<< FIND
  - Ships leave the cove mouth at z 60 (x -140..140) and head for BuoyCourse Gate1 at z 0.
=======
  - Ships leave the cove mouth at z 60 (x -140..140) and head for BuoyCourse Gate1 at z 0.
- **M2: BuoyCourse to SparringWaters.**
  - **From:** `Workspace.Map.BuoyCourse.FinishGate` (trigger centre (0,10,-600)).
  - **To:** the SparringWaters edge near (-235, 0, -443), about 283 studs away across open water. The edge is the circle of `Sparring.RadiusStuds` (150) round (-360, 0, -360).
  - **Mechanism:** sailing. There is no wall, door or trigger part.
  - **Trigger:** TutorialService's InSparring check moves FightStep from 1 to 2. At the helm the guide shows World:SparringBuoy, and the compass GateArrow points at the centre (CourseService).
>>>>>>> REPLACE

### M80 — Script Modifications: Cycle 9
<<<<<<< FIND
## Script Modifications
**Cycle 8** (M1 LOW batch;
=======
## Script Modifications
**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts. The rules are in Scripts Detail; this list is the change map.
- **New (6):** CannonMath, SeatStation, ProjectileService, CannonService, HullService, AiShipService. Their edge cases are in Scripts Detail (M2).
- **Balance.**
  - CHANGE:
    - the M2 rows in Config;
    - Guide + FightEnabled, AimYawToleranceDeg, AimPitchToleranceDeg (50 keys);
    - Guide.Trail: ObstacleNames + the 4 cannons, MaxVertices 14, + CannonStandStuds (50 keys);
    - RemoteCooldowns + Cannon_Command, Cannon_Aim, Cannon_Fire, CannonPrompt, RepairPrompt, BailPrompt.
  - EDGE CASES: deep-frozen as before, and every new row has a reader.
- **Content.**
  - CHANGE: CannonCommands (6), FightSteps (5), AiRoutes.Sparring, Messages from 6 to 14, GuideButtons + 6 rows with `CannonCommand`, and the lookups CannonCommandIndex and FightStepIndex.
  - EDGE CASES: indexById asserts unique Ids.
- **Main.**
  - CURRENTLY: 4 groups, 3 pairs, 3 remotes, 6 inits (Main.server.luau:15-31, 93-98).
  - CHANGE: the M2 groups and pairs, Workspace.Projectiles, the Cannon_Command assert, the init order, the PlayerRemoving order (Scripts Detail, Main).
  - EDGE CASES: groups already registered in Edit are skipped, and a failed pair warns.
- **ShipRegistry.**
  - CURRENTLY: release returns early for ownerless ships (ShipRegistry.luau:115-119); getShipById scans owners only (349-356); no spawnAi or adoptPart.
  - CHANGE: `_aiShips`, spawnAi, release, getShipById, getAiShips, adoptPart, spawnFor(player, preferredBerth?), sinkDespawn and held berths, onShipRespawned, and despawn cancelling a pending respawn.
  - EDGE CASES: a player who leaves during the hold frees the berth and cancels the respawn. Three AI respawns leave ShipController.count() equal to the ship count.
- **ShipController.**
  - CURRENTLY: notches change only through applyCommand, and there is no SeaHold handle (ShipController.luau:21-37, 283-300).
  - CHANGE: seaHold in the state; setAiIntent (AI only), setHalted, setRideOffset, count().
  - EDGE CASES: setAiIntent on a player ship is ignored; a halted ship ignores its notches.
- **BoardingService.**
  - CHANGE: isAboard is false on a Sinking ship; bindShip returns for AI ships; the onShipRespawned board and the ShipBack toast.
  - EDGE CASES: no character at respawn means no board.
- **HelmService.**
  - CHANGE: forceRelease; the Sinking guard in onHelmPrompt; the owner re-claim unseats on a Sinking ship; bindShip returns for AI ships with no warning.
  - EDGE CASES: forceRelease with no helmsman does nothing.
- **CourseService.**
  - CHANGE: skips Sinking ships; after the course, the fight-chain aim (the lane exit, then Sparring.Center).
  - EDGE CASES: FightComplete keeps the last values.
- **TutorialService.**
  - CHANGE: the fight attributes at start, the fight chain after TutorialComplete, and 5 new checks.
  - EDGE CASES: one step per tick; with no ship (held during a respawn), every check fails that tick.
- **HudController.**
  - CHANGE: CannonPanel, HullGauge, the filter attributes, the `{fightsteps}` token and pulse, TutorialPanel's fight rows, the ActionButton, ReturnButton and GateArrow rules; `_cannon` and `CANNON`.
  - EDGE CASES: AtCannon with no seat found shows the panel with idle gauges; a respawn unbinds the keys.
- **GuideRules.**
  - CHANGE: snapshot fields, FLOWS + Spar, Cannon, Fire; resolve's fight branch; commandCue for CannonCommands; aimCoach; validate; REQUIRED_GUIDE_KEYS 50.
  - EDGE CASES: `Guide.FightEnabled = false` gives cycle 8's Off after the tutorial.
- **GuideView.**
  - CHANGE: `_fight` and `FIGHT` (189 locals), the fight snapshot, the SparringBuoy gate target, the cannon ship targets, KeyCap from CannonCommands, GuideChain.
  - EDGE CASES: with no practice ship, cannonTarget holds and aimHint is nil (Wait while seated).
- **GuideTrailRules.**
  - CHANGE: the cannon stand point in shipEnd, inboard detours past the deck edge, the CannonStandStuds key.
  - EDGE CASES: every M1 check row is unchanged.
- **GuideTrail.**
  - CHANGE: a missing ObstacleNames part is skipped, and there is no tilt in the fight chain.
- **ShipVisuals.**
  - CHANGE: Bubbles at the new attachment, the sink fade, PracticeGui and confetti, the effects from the ball `Impact`, the SparringBuoy lamp.
- **DeckFollow.**
  - CHANGE: the lock clears on a Sinking ship.
- **Unchanged:** RateLimiter, ShipMath, VoxelParts, UIAnimations.

**Cycle 8** (M1 LOW batch;
>>>>>>> REPLACE

### M81 — Progression Arc: M2
<<<<<<< FIND
- **M2 SparringWaters:** cannons on your sloop; sink an AI sparring sloop.
=======
- **M2 SparringWaters:** cannons on your sloop. You sail out, anchor, man a cannon and sink the practice sloop that comes alongside. It fires back only after you hit it, and a sunk ship comes back to its berth. The escalation is a second verb, aim and fire, on the ship you learned in M1.
>>>>>>> REPLACE

### M82 — Build Order (M1 cross-check): tag counts from M2
<<<<<<< FIND
Buoy 8, Interactable 7 (4 bollards + 3 in the ServerStorage template), CameraPoint 3.
=======
Buoy 8, Interactable 7 (4 bollards + 3 in the ServerStorage template), CameraPoint 3. From M2: Buoy 9, Interactable 12 (the template gains 4 CannonSeats and BailHatch), CameraPoint 4.
>>>>>>> REPLACE

### M83 — Build Order: M2 Fight (cycle 9)
<<<<<<< FIND
**Later milestones (each a TYPE C unless noted)**
=======
**M2 Fight (cycle 9, TYPE B; Workspace +3, template +17)**
0. **Game Master, voxel-kit task** (repo and node, before any Studio step):
   - Apply the Sloop.mjs re-author a-c and regenerate Sloop.json, then d-f ("Voxel assets to author", M2).
   - Verify that `node src/hold-fast/check-specs.mjs` reports 0 FAIL, the new Sloop block included, and that Sloop.json has 215 boxes with Rails 44.
   - Install `ServerStorage.VoxelKit` (step 0c) with VoxelBuilder and the StringValues Sloop (re-authored), Cannon, Cannonball, HolePatch and Buoy.
1. **world-builder**, in Edit. The report reads `TOTAL PART COUNT: 159 / 250`, with the template's 175 reported separately.
   - a. The collision groups (chunk a). Main repeats it at boot.
   - b. `Workspace.Map.SparringWaters`, per its zone block:
     - SparringBuoy: Buoy.json in union mode, renamed, Atomic, tag Buoy, `Sparring = true`, with Float and Lamp CanCollide, CanQuery and CanTouch false;
     - SparringCamera.
     - Check: the SparringBuoy pivot is (-360,0,-360) ± 0.1.
   - c. The template patch: chunk c, in one `execute_luau`.
   - d. The M2 verify (chunk d), while the Sloop is still in `Workspace.TemplateBuild`. Expect `parts=175 rootWelds=170 motors=4 badWeld=0 noPrimary=0 badShape=0 rails=44 interactable=8 wheel=false qd ok | 0 problems`.
   - e. Finish:
     - Run the step-7 parent check: 0 misparented, and no ParticleEmitter.
     - Move the Sloop to `ServerStorage.ShipTemplates` and destroy `Workspace.TemplateBuild`.
     - The ServerStorage count check (Later milestones, M2) must read `Sloop parts=175 unions=15 joints=174 | ShipParts missing | LootModels missing | ProjectileParts parts=2 unions=0 joints=0`.
   - f. If any check fails:
     1. Destroy `Workspace.TemplateBuild` (with the patched Sloop in it) and `ServerStorage.ProjectileParts`.
     2. Move `M2TemplateBackup.Sloop` back to `ShipTemplates`, and destroy the empty backup folder.
     3. Fix the cause and run chunk c again; its asserts refuse a stale state.
     - If the cannon union fails 3 times, stop and report. Never ship a fallback: a Model Barrel cannot be a Motor6D Part1.

Chunk a (collision groups):
```lua
--!strict
local PhysicsService = game:GetService("PhysicsService")
for _, group in { "Cannonballs", "SinkingShips" } do
	if not PhysicsService:IsCollisionGroupRegistered(group) then
		PhysicsService:RegisterCollisionGroup(group)
	end
end
for _, pair in {
	{ "Cannonballs", "Characters" }, { "Cannonballs", "LocalCharacter" }, { "Cannonballs", "SinkingShips" },
	{ "Cannonballs", "Gangplanks" }, { "SinkingShips", "Characters" }, { "SinkingShips", "LocalCharacter" },
	{ "SinkingShips", "Ships" }, { "SinkingShips", "SinkingShips" }, { "SinkingShips", "Gangplanks" },
} do
	PhysicsService:CollisionGroupSetCollidable(pair[1], pair[2], false)
end
return "groups ok"
```

Chunk c (the template patch; it keeps the verified M1 template's unions, functional parts, prompts and fixes):
```lua
--!strict
local CollectionService = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local kit = SS:FindFirstChild("VoxelKit") :: Folder
local VoxelBuilder = require(kit:FindFirstChild("VoxelBuilder") :: ModuleScript) :: any
local sloop = (SS:FindFirstChild("ShipTemplates") :: Folder):FindFirstChild("Sloop") :: Model
assert(sloop:FindFirstChild("CannonPort1") == nil, "Sloop already patched")
assert(SS:FindFirstChild("M2TemplateBackup") == nil, "stale M2TemplateBackup")
assert(workspace:FindFirstChild("TemplateBuild") == nil, "stale Workspace.TemplateBuild")
-- 0. Backup (destroyed at step 8's pre-flight), then work in Workspace: union mode needs a Workspace parent.
local backup = Instance.new("Folder")
backup.Name = "M2TemplateBackup"
backup.Parent = SS
sloop:Clone().Parent = backup
local build = Instance.new("Folder")
build.Name = "TemplateBuild"
build.Parent = workspace
sloop.Parent = build
local root = sloop:FindFirstChild("HullRoot") :: BasePart
local F0 = root.CFrame
assert(F0:FuzzyEq(CFrame.new(300, 0, 0), 1e-3), "HullRoot is not at (300,0,0)")
-- 1. Rails (40 -> 44) and BailHatch from the re-authored Sloop.json, parts mode, same pivot.
local sloopModel = VoxelBuilder.decode((kit:FindFirstChild("Sloop") :: StringValue).Value)
local keep = {}
for _, p in sloopModel.parts do
	if p.name == "Rails" or p.name == "BailHatch" then
		table.insert(keep, p)
	end
end
assert(#keep == 2, "Sloop.json lacks Rails or BailHatch: install the re-authored Sloop (M2 step 0)")
sloopModel.parts = keep
local lifted = VoxelBuilder.build(sloopModel, { parent = build, pivot = F0, mode = "parts" })
;(sloop:FindFirstChild("Rails") :: Instance):Destroy() -- its RootWelds are parented to their Part1s
;(lifted:FindFirstChild("Rails") :: Instance).Parent = sloop
local hatch = lifted:FindFirstChild("BailHatch") :: BasePart
hatch.Parent = sloop
lifted:Destroy()
hatch.CanCollide, hatch.CanQuery, hatch.CanTouch = true, true, false
CollectionService:AddTag(hatch, "Interactable")
hatch:SetAttribute("InteractKind", "Bail")
local bail = Instance.new("ProximityPrompt")
bail.Name = "BailPrompt"
bail.ActionText = "Bail water"
bail.KeyboardKeyCode = Enum.KeyCode.E
bail.HoldDuration = 0 -- HullService sets Hull.BailHoldSeconds at bind
bail.MaxActivationDistance = 10
bail.RequiresLineOfSight = false
bail:SetAttribute("OwnerOnly", true)
bail:SetAttribute("WhenLeaking", true)
bail.Parent = hatch
-- 2. One cannon in union mode (up to 3 tries), cloned three times: 2 UnionAsync calls in all.
local FRAMES: { [string]: CFrame } = {
	CannonPort1 = CFrame.new(-8, 5, -9) * CFrame.Angles(0, math.pi / 2, 0),
	CannonPort2 = CFrame.new(-8, 5, 9) * CFrame.Angles(0, math.pi / 2, 0),
	CannonStarboard1 = CFrame.new(8, 5, -9) * CFrame.Angles(0, -math.pi / 2, 0),
	CannonStarboard2 = CFrame.new(8, 5, 9) * CFrame.Angles(0, -math.pi / 2, 0),
}
local cannonModel = VoxelBuilder.decode((kit:FindFirstChild("Cannon") :: StringValue).Value)
local proto: Model? = nil
for _ = 1, 3 do
	local c = VoxelBuilder.build(cannonModel, { parent = build, pivot = F0 * FRAMES.CannonPort1, mode = "union" })
	local ca, ba = c:FindFirstChild("Carriage"), c:FindFirstChild("Barrel")
	if ca and ca:IsA("UnionOperation") and ba and ba:IsA("UnionOperation") then
		proto = c
		break
	end
	c:Destroy() -- rebuilt, never shipped
end
assert(proto, "Cannon Carriage/Barrel union failed 3 times: stop and report")
local bare = (proto :: Model):Clone()
for name, frame in FRAMES do
	local c = if name == "CannonPort1" then proto :: Model else bare:Clone()
	c.Name = name
	c.Parent = sloop
	c:PivotTo(F0 * frame) -- no PrimaryPart yet: moves by WorldPivot
	local F = F0 * frame -- the explicit frame; never c:GetPivot() once PrimaryPart is set
	local carriage = c:FindFirstChild("Carriage") :: BasePart
	local barrel = c:FindFirstChild("Barrel") :: BasePart
	carriage.CanCollide, carriage.CanQuery, carriage.CanTouch = true, true, false
	barrel.CanCollide, barrel.CanQuery, barrel.CanTouch = false, false, false
	carriage.PivotOffset = carriage.CFrame:ToObjectSpace(F)
	c.PrimaryPart = carriage
	local trunnion = F * CFrame.new(0, 1, 0)
	local motor = Instance.new("Motor6D")
	motor.Name = "AimMotor"
	motor.Part0, motor.Part1 = carriage, barrel
	motor.C0 = carriage.CFrame:ToObjectSpace(trunnion)
	motor.C1 = barrel.CFrame:ToObjectSpace(trunnion)
	motor.Parent = carriage
	local muzzle = Instance.new("Attachment")
	muzzle.Name = "Muzzle"
	muzzle.CFrame = barrel.CFrame:ToObjectSpace(F * CFrame.new(0, 1, -1.5)) -- full CFrame: LookVector is the bore
	muzzle.Parent = barrel
	local seat = Instance.new("Seat")
	seat.Name = "CannonSeat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = F * CFrame.new(0, 0.5, 2.5)
	seat.Transparency = 1
	seat.CanCollide, seat.CanQuery, seat.CanTouch = false, false, false
	seat.Massless = true
	seat.Material = Enum.Material.SmoothPlastic
	seat.Anchored = true
	seat.Parent = c
	CollectionService:AddTag(seat, "Interactable")
	seat:SetAttribute("InteractKind", "Cannon")
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CannonPrompt"
	prompt.ActionText = "Man cannon"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("OwnerOnly", true)
	prompt:SetAttribute("AfterTutorial", true)
	prompt.Parent = seat
end
bare:Destroy()
-- 3. HullRoot Attachments: HoleSlot1..6 over the blue stripe, BubblesAttachment on the deck (no emitters, D6).
for i, position in { Vector3.new(-10.25, 3, -12), Vector3.new(-10.25, 3, 4), Vector3.new(-10.25, 3, 20),
	Vector3.new(10.25, 3, -12), Vector3.new(10.25, 3, 4), Vector3.new(10.25, 3, 20) } do
	local a = Instance.new("Attachment")
	a.Name = "HoleSlot" .. i
	a.Position = position
	a.Parent = root
end
local bubbles = Instance.new("Attachment")
bubbles.Name = "BubblesAttachment"
bubbles.Position = Vector3.new(0, 5.5, 0)
bubbles.Parent = root
-- 4. Every BasePart: CollisionGroup Ships, CanTouch false, Anchored. A RootWeld (parented to its Part1)
--    on every BasePart that lacks one, except HullRoot and a Motor6D Part1 (the 4 Barrels).
local motorPart1: { [Instance]: boolean } = {}
for _, d in sloop:GetDescendants() do
	if d:IsA("Motor6D") and d.Part1 then
		motorPart1[d.Part1] = true
	end
end
for _, d in sloop:GetDescendants() do
	if d:IsA("BasePart") and d ~= root then
		d.CollisionGroup = "Ships"
		d.CanTouch = false
		d.Anchored = true
		if not motorPart1[d] and d:FindFirstChild("RootWeld") == nil then
			local w = Instance.new("WeldConstraint")
			w.Name = "RootWeld"
			w.Part0, w.Part1 = root, d
			w.Parent = d
		end
	end
end
-- 5. ServerStorage.ProjectileParts: Cannonball and HolePatch as single Parts.
local folder = SS:FindFirstChild("ProjectileParts") or Instance.new("Folder")
folder.Name = "ProjectileParts"
folder:ClearAllChildren()
folder.Parent = SS
for _, name in { "Cannonball", "HolePatch" } do
	local model = VoxelBuilder.decode((kit:FindFirstChild(name) :: StringValue).Value)
	local built = VoxelBuilder.build(model, { parent = build, pivot = CFrame.new(300, 80, 0), mode = "parts" })
	local part = built:FindFirstChild(name) :: BasePart
	part.Parent = folder
	built:Destroy()
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	part.Massless = true
	part.Material = Enum.Material.SmoothPlastic
end
local repair = Instance.new("ProximityPrompt")
repair.Name = "RepairPrompt"
repair.ActionText = "Patch hole"
repair.KeyboardKeyCode = Enum.KeyCode.E
repair.HoldDuration = 0 -- HullService sets Hull.RepairHoldSeconds on each clone
repair.MaxActivationDistance = 12
repair.RequiresLineOfSight = false
repair:SetAttribute("OwnerOnly", true)
repair.Parent = folder:FindFirstChild("HolePatch")
return "patched: run chunk d, the step-7 parent check and the ServerStorage count check"
```

Chunk d (the M2 step-4.7 verify; the playtester re-runs it on a clone, Test 4):
```lua
--!strict
local CollectionService = game:GetService("CollectionService")
local sloop = (workspace:FindFirstChild("TemplateBuild") :: Folder):FindFirstChild("Sloop") :: Model
local root = sloop:FindFirstChild("HullRoot") :: BasePart
local problems: { string } = {}
local function bad(s: string) table.insert(problems, s) end
local function lp(v: Vector3): Vector3 return root.CFrame:PointToObjectSpace(v) end
local function near(a: Vector3, b: Vector3): boolean return (a - b).Magnitude < 0.01 end
local motorP1: { [Instance]: boolean } = {}
for _, d in sloop:GetDescendants() do
	if d:IsA("Motor6D") and d.Part1 then motorP1[d.Part1] = true end
end
local parts, welds, motors, badWeld, noPrimary, badShape, tagged = 0, 0, 0, 0, 0, 0, 0
for _, d in sloop:GetDescendants() do
	if CollectionService:HasTag(d, "Interactable") then tagged += 1 end
	if d:IsA("BasePart") then
		parts += 1
		if d:IsA("MeshPart") or d:IsA("WedgePart") or d:IsA("CornerWedgePart") or (d:IsA("Part") and d.Shape ~= Enum.PartType.Block) then badShape += 1 end
		if d ~= root then
			local w = d:FindFirstChild("RootWeld")
			if motorP1[d] and w then bad(d:GetFullName() .. " is a Motor6D Part1 with a RootWeld") end
			if not motorP1[d] and not w then bad(d:GetFullName() .. " has no RootWeld") end
		end
	elseif d:IsA("WeldConstraint") and d.Name == "RootWeld" then
		welds += 1
		if d.Parent ~= d.Part1 or d.Part0 ~= root then badWeld += 1 end
	elseif d:IsA("Motor6D") then
		motors += 1
	elseif d:IsA("Model") and d.PrimaryPart == nil then
		noPrimary += 1
	end
end
for name, s in { CannonPort1 = { -8, -9, -1 }, CannonPort2 = { -8, 9, -1 }, CannonStarboard1 = { 8, -9, 1 }, CannonStarboard2 = { 8, 9, 1 } } do
	local x, z, out = s[1], s[2], s[3]
	local c = sloop:FindFirstChild(name)
	if not (c and c:IsA("Model")) then bad(name .. " missing") continue end
	local ca, ba, seat = c:FindFirstChild("Carriage"), c:FindFirstChild("Barrel"), c:FindFirstChild("CannonSeat")
	if not (ca and ca:IsA("UnionOperation") and ba and ba:IsA("UnionOperation")) then bad(name .. " Carriage/Barrel not unions") continue end
	local m = ca:FindFirstChild("AimMotor")
	if not (m and m:IsA("Motor6D") and m.Part0 == ca and m.Part1 == ba) then bad(name .. " AimMotor") continue end
	if not (ca.CFrame * m.C0 * m.C1:Inverse()):FuzzyEq(ba.CFrame, 1e-3) then bad(name .. " AimMotor would move the Barrel") end
	if not near(lp((ca.CFrame * m.C0).Position), Vector3.new(x, 6, z)) then bad(name .. " trunnion") end
	local want = root.CFrame * CFrame.new(x, 5, z) * CFrame.Angles(0, -out * math.pi / 2, 0)
	if c.PrimaryPart ~= ca or not c:GetPivot():FuzzyEq(want, 1e-3) then bad(name .. " PrimaryPart/pivot") end
	local mz = ba:FindFirstChild("Muzzle")
	if not (mz and mz:IsA("Attachment")) or not near(lp(mz.WorldPosition), Vector3.new(x + out * 1.5, 6, z))
		or root.CFrame:VectorToObjectSpace(mz.WorldCFrame.LookVector).X * out < 0.999 then bad(name .. " Muzzle") end
	if not (seat and seat:IsA("Seat") and near(lp(seat.Position), Vector3.new(x - out * 2.5, 5.5, z)) and not seat.CanCollide and not seat.CanQuery) then bad(name .. " CannonSeat") end
	local p = seat and seat:FindFirstChild("CannonPrompt")
	if not (p and p:IsA("ProximityPrompt") and p:GetAttribute("OwnerOnly") == true and p:GetAttribute("AfterTutorial") == true) then bad(name .. " CannonPrompt") end
	if ba.CanCollide or ba.CanQuery or not ca.CanCollide then bad(name .. " collision flags") end
end
local rails = sloop:FindFirstChild("Rails")
local railCount = 0
if rails then
	for _, b in rails:GetDescendants() do
		if b:IsA("BasePart") then
			railCount += 1
			local c, h = lp(b.Position), b.Size / 2
			for _, port in { { -10, -9, -10, -8 }, { -10, -9, 8, 10 }, { 9, 10, -10, -8 }, { 9, 10, 8, 10 } } do
				if c.X - h.X < port[2] - 0.01 and c.X + h.X > port[1] + 0.01 and c.Y - h.Y < 6.99 and c.Y + h.Y > 5.01
					and c.Z - h.Z < port[4] - 0.01 and c.Z + h.Z > port[3] + 0.01 then bad(b.Name .. " blocks a gun port") end
			end
		end
	end
end
local hatch = sloop:FindFirstChild("BailHatch")
if not (hatch and hatch:IsA("Part") and near(hatch.Size, Vector3.new(4, 1, 4)) and near(lp(hatch.Position), Vector3.new(0, 5.5, 10)) and hatch.CanCollide) then bad("BailHatch box") end
local bp = hatch and hatch:FindFirstChild("BailPrompt")
if not (bp and bp:IsA("ProximityPrompt") and bp:GetAttribute("OwnerOnly") == true and bp:GetAttribute("WhenLeaking") == true) then bad("BailPrompt") end
for i, v in { Vector3.new(-10.25, 3, -12), Vector3.new(-10.25, 3, 4), Vector3.new(-10.25, 3, 20), Vector3.new(10.25, 3, -12), Vector3.new(10.25, 3, 4), Vector3.new(10.25, 3, 20) } do
	local a = root:FindFirstChild("HoleSlot" .. i)
	if not (a and a:IsA("Attachment") and near(a.Position, v)) then bad("HoleSlot" .. i) end
end
local bub = root:FindFirstChild("BubblesAttachment")
if not (bub and bub:IsA("Attachment") and near(bub.Position, Vector3.new(0, 5.5, 0))) then bad("BubblesAttachment") end
local q = sloop:FindFirstChild("Quarterdeck")
local qd = "qd OFF"
if q and q:IsA("BasePart") then
	local ds, dc = q.Size - Vector3.new(20, 3, 14), lp(q.Position) - Vector3.new(0, 6.5, 25)
	if math.max(math.abs(ds.X), math.abs(ds.Y), math.abs(ds.Z), math.abs(dc.X), math.abs(dc.Y), math.abs(dc.Z)) < 0.01 then qd = "qd ok" end
end
local hw = sloop:FindFirstChild("HelmWheel")
local wheel = if hw and hw:IsA("BasePart") then tostring(hw.CanCollide) else "NOT A UNION"
return string.format("parts=%d rootWelds=%d motors=%d badWeld=%d noPrimary=%d badShape=%d rails=%d interactable=%d wheel=%s %s | %d problems %s",
	parts, welds, motors, badWeld, noPrimary, badShape, railCount, tagged, wheel, qd, #problems, table.concat(problems, "; "))
```

2. **Game Master:**
   - Step 4.9 must read `VoxelKit gone, 0 stray`.
   - `ServerStorage.M2TemplateBackup` stays until step 8's pre-flight. It is never staged.
3. **luau-scripter**, in this order (Script Modifications, cycle 9):
   1. Balance, Content, CannonMath.
   2. `ReplicatedStorage.Remotes.Cannon_Command` (a RemoteEvent).
   3. ShipRegistry, ShipController, SeatStation, BoardingService, HelmService, HullService, ProjectileService, CannonService, CourseService, TutorialService, AiShipService, Main.
   4. In Edit, `ShipHud.CannonPanel` and `ShipHud.HullGauge` (UI Brief). Then HudController, GuideRules, GuideView, GuideTrailRules, GuideTrail, ShipVisuals, DeckFollow.
   - Verify:
     - 26 scripts at the Service Architecture paths, each `--!strict`.
     - The GuideRules check, the GuideTrailRules check and the M2 checks (PLAY-TEST WALKTHROUGH, "Fight walkthrough") each return `0 failed`, and both validate() lists are empty.
     - GuideView compiles with loadstring plus 11 extra top-level locals (189 + 11 = 200), and HudController with plus 10.
     - A play session boots with no error. Within 5 s, `Workspace.Ships.Ai_1` exists with:
       - `AiState = "Patrol"`, `OwnerUserId = 0`, `HullRoot:GetNetworkOwner() == nil`;
       - no ProximityPrompt and no Interactable-tagged descendant;
       - SailFull coloured #E8483B.
     - **Kid-safety greps.** `script_grep` takes Luau patterns, not regex (KNOWN GOTCHAS). Run each pattern on its own over every script, and expect 0 hits for each:
       - `Explosion`
       - `Instance%.new%(%s*["']Fire["']`
       - `TakeDamage`
       - `%.Health%s*[%-%+%*/]?=[^=]`
       - `%.MaxHealth%s*=[^=]`
       - `BreakJoints`
       - `ChangeState%(Enum%.HumanoidStateType%.Dead`
       - No comment may spell these API names.
4. **luau-reviewer.** Focus:
   - **Kid safety by construction:**
     - the Cannonballs ray group and filter;
     - no blast object, burning effect or Health write;
     - SinkingShips;
     - applyHit's who-fired rules;
     - the AI's target and fire rules: TutorialComplete, in the zone, anchored, provoked only by that owner, and the mercy rule.
   - **Validation:** Cannon_Command's order and its three keys; the CannonPrompt, RepairPrompt and BailPrompt handlers (aboard, reach, not Sinking).
   - **Seats:** SeatStation against HelmService, line by line; forceRelease's order (the claim first, then the unseat); every hand-back guarded by `AssemblyRootPart == root`.
   - **Ownership:** setNetworkOwnerCheck after every cannon Sit, adoptPart's own re-assert, and spawnAi's assert.
   - **Structure:** no require cycle (the graph under Main) and Main's listener order.
   - **ShipRegistry:** release for AI ships, the Destroying hook, getShipById, held berths, and despawn cancelling a pending respawn.
   - **Sinking:** no double sink, no hit while Sinking, and the settle thread guards a destroyed ship.
   - **Motion:** setAiIntent ignores player ships.
   - **Client:**
     - the one-cue rule in the fight chain and GuideView's 189 locals;
     - the prompt filter never re-enables a prompt it did not hide;
     - no per-frame allocation beyond the ball records and the fade loop.
5. **ui-designer:**
   - Style CannonPanel, HullGauge and TutorialPanel's fight rows like HelmPanel: no red, no flashing, no blast look. Check them at 1651x1153, and at 844x390 if the emulator can be set.
   - Check the touch targets and the pointer placements.
   - PracticeGui and the effects are specified for the scripter (UI Brief). The Phase-2 vfx-designer would tune them here; say so in the report.
6. **roblox-playtester:**
   - **Test 1:**
     - the 6 new scripts and `Remotes.Cannon_Command`;
     - `Workspace.Map.SparringWaters`: SparringBuoy with Float and Lamp, and SparringCamera;
     - `ServerStorage.ProjectileParts`: Cannonball, and HolePatch with RepairPrompt;
     - `Workspace.Projectiles` at run time.
   - **Test 2:** every changed script has substance.
   - **Test 3:**
     - HudController fires Cannon_Command, and CannonService handles it;
     - Content has 14 Messages, 6 CannonCommands, 5 FightSteps and 14 GuideButtons.
   - **Test 4:**
     - The M2 verify on a clone: clone `ShipTemplates.Sloop` into a new Workspace Folder named `TemplateBuild`, run chunk d, then destroy the folder. Do this before Test 7.
     - The SparringBuoy pivot is (-360,0,-360) ± 0.1.
     - The BailHatch top is at y 6.0 in HullRoot space, flush with ramp step 1.
     - The M1 gangplank raycasts are unchanged.
   - **Test 5:**
     - CannonPanel and HullGauge use Scale;
     - every button is at least 0.12 of screen height;
     - nothing interactive sits in the CoreGui corners;
     - there is no TextBox.
   - **Test 6:**
     - Tag counts, excluding descendants of `ServerStorage.M2TemplateBackup`: Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1, Buoy 9, Interactable 12, CameraPoint 4.
     - Balance.Guide has 50 keys (new: FightEnabled, AimYawToleranceDeg, AimPitchToleranceDeg).
     - Guide.Trail has 50 keys (new: CannonStandStuds; ObstacleNames has 7 entries; MaxVertices 14).
     - The M2 rows are at their defaults, and the three checks read `0 failed`.
   - **Test 7:**
     - Workspace holds 159 BaseParts excluding Terrain (a raw count reads 160), and the template holds 175;
     - no audio;
     - the greps are clean.
   - **Test 8:**
     - a clean boot;
     - Ai_1's HullRoot moves at least 20 studs in 5 s;
     - after three `Ai_1:Destroy()` and respawn rounds (a Server chunk, waiting about 15 s each), `ShipController.count()` equals the number of ships in Workspace.Ships;
     - `PhysicsService:CollisionGroupsAreCollidable` is false for (Cannonballs, Characters), (Cannonballs, LocalCharacter), (Cannonballs, SinkingShips), (Cannonballs, Gangplanks), (SinkingShips, Characters), (SinkingShips, LocalCharacter), (SinkingShips, Ships), (SinkingShips, SinkingShips) and (SinkingShips, Gangplanks);
     - it is true for (Cannonballs, Ships) and (Cannonballs, Default).
7. **computer-player:**
   - Round budget: 70 (the M1 regression 30, and M2 40). At the budget, stop play and report the last step reached.
   - Run the M1 walkthrough (steps 1-10 and the Proof read; skip step 11), then the Fight walkthrough, in the same session.
8. **Game Master:**
   - Destroy `ServerStorage.M2TemplateBackup` in step 8's pre-flight.
   - Add to next_planned:
     - move HelmService onto SeatStation;
     - a landing ring and a cannon camera;
     - a Foreman content-lint rule running the kid-safety greps;
     - per-player practice ships (M5);
     - cannon sounds (Phase 2);
     - M3 saves tutorialComplete and the fight flags.

**Later milestones (each a TYPE C unless noted)**
>>>>>>> REPLACE

### M84 — Build Order: the later-milestone M2 entry points to cycle 9
<<<<<<< FIND
- **M2 "Fight"** (C-HYBRID):
  - Waits for the voxel-kit entries Cannon, Cannonball and HolePatch, and the Sloop re-author (Rails gun ports, BailHatch).
  - Rebuild the template (+17, to 175). No RootWeld goes on the Barrels, and the trunnion recipe and Muzzle are set at build time.
=======
- **M2 "Fight"**: built in cycle 9 (TYPE B); the steps are "M2 Fight (cycle 9, TYPE B; Workspace +3, template +17)" above. The ServerStorage count check below is shared by M2-M4.
>>>>>>> REPLACE

### M85 — Build Order: the count check reads ProjectileParts
<<<<<<< FIND
.. " | LootModels " .. count(SS:FindFirstChild("LootModels"))
=======
.. " | LootModels " .. count(SS:FindFirstChild("LootModels")) .. " | ProjectileParts " .. count(SS:FindFirstChild("ProjectileParts"))
>>>>>>> REPLACE

### M86 — Build Order: the M2 expected line
<<<<<<< FIND
    At M2 expect `Sloop parts=175 unions=15 joints=174`: 7 + 4 Carriage + 4 Barrel unions, and 170 RootWelds + 4 AimMotors.
  - Build ProjectileService, CannonService, HullService, AiShipService, `ShipRegistry.adoptPart`/`spawnAi`, and the CannonPanel UI.
  - Proof: `ShipsSunk >= 1`.
=======
    At M2, expect `Sloop parts=175 unions=15 joints=174` and `ProjectileParts parts=2 unions=0 joints=0`. That is 7 + 4 Carriage + 4 Barrel unions, and 170 RootWelds + 4 AimMotors. ShipParts and LootModels read `missing` until M3 and M4.
>>>>>>> REPLACE

### M87 — Part Budget: actuals
<<<<<<< FIND
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks.
=======
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks. Cycle 9 adds SparringWaters (3 parts, 159 in all) and patches the template to 175.
>>>>>>> REPLACE

### M88 — Part Budget: SparringWaters row
<<<<<<< FIND
| BuoyCourse [M1] | 27 | buoys 8 x 2, finish flags 2 x 3, GateTriggers 4, CourseCamera 1 |
=======
| BuoyCourse [M1] | 27 | buoys 8 x 2, finish flags 2 x 3, GateTriggers 4, CourseCamera 1 |
| SparringWaters [M2] | 3 | SparringBuoy (Float union + Lamp) 2, SparringCamera 1 |
>>>>>>> REPLACE

### M89 — Part Budget: reserve row
<<<<<<< FIND
| Reserve | 257 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks |
=======
| Reserve | 254 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (257 before cycle 9's SparringWaters) |
>>>>>>> REPLACE

### M90 — Part Budget: total
<<<<<<< FIND
The total is 2800 of the 2800 budget, including the 257 reserve.
=======
The total is 2800 of the 2800 budget, including the 254 reserve.
>>>>>>> REPLACE

### M91 — Part Budget: M2 slice
<<<<<<< FIND
**M1 slice:**
=======
**M2 slice (cycle 9):**
- **Workspace in Edit:** 159 BaseParts, excluding Terrain (156 + SparringBuoy 2 + SparringCamera 1). The world-builder reports `TOTAL PART COUNT: 159 / 250`.
- **ServerStorage:** the Sloop at 175 (170 RootWelds, 4 AimMotors, 15 unions) and ProjectileParts at 2. `M2TemplateBackup` (158) exists only until step 8.
- **Runtime peak**, with at most 24 balls, up to 6 hole patches per player ship and up to 4 on the practice ship:
  - one player: 159 + 175 (your ship) + 175 (the practice ship) + 24 + 6 + 4 = 543;
  - four berths filled: 159 + 5 × 175 + 24 + 4 × 6 + 4 = 1,086 of 2,800.
- **Client-only, outside the budget:** the trail's 24 parts, the particles and PracticeGui.

**M1 slice:**
>>>>>>> REPLACE

### M92 — Walkthrough: cycle 9 note
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
=======
## PLAY-TEST WALKTHROUGH
**Cycle 9 (M2).** The quality gate runs this M1 walkthrough first, as a regression: steps 1-10 and the Proof read. Skip step 11 entirely: do not drop the anchor or stop play.
- It then runs "Fight walkthrough (M2, cycle 9)", at the end of this section, in the same session.
- The cycle's goal and proof are the M2 ones: `ShipsSunk >= 1`.
- Round budget: 70 (M1 30, M2 40).
- After TutorialComplete the guide continues into the fight chain (GuideChain "Fight"). A read that already shows it is judged against the Fight table's first row.

>>>>>>> REPLACE

### M93 — Walkthrough: the spar mode bullet
<<<<<<< FIND
- `MODE = "gate"` (steps 5 and 10): returns "gate reached" at `CourseGate >= UNTIL_GATE` or `CourseComplete`.
=======
- `MODE = "gate"` (steps 5 and 10): returns "gate reached" at `CourseGate >= UNTIL_GATE` or `CourseComplete`.
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes. It returns "spar reached" at `FightStep >= 2`, or within `Sparring.RadiusStuds - 30` of `Sparring.Center`.
>>>>>>> REPLACE

### M94 — Walkthrough: steering chunk MODE line
<<<<<<< FIND
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10); call again on "timeout"
=======
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10) | "spar" (M2 step 1); call again on "timeout"
>>>>>>> REPLACE

### M95 — Walkthrough: steering chunk gateDistance for spar
<<<<<<< FIND
local function gateDistance() -- flat studs from HullRoot to the next GateTrigger; math.huge = far (the cycle-4 rule)
=======
local function gateDistance() -- flat studs from HullRoot to the next GateTrigger; math.huge = far (the cycle-4 rule)
	if MODE == "spar" then -- M2: CourseService aims NextGate* at the practice buoy
		return ((Balance.Sparring.Center - hull.Position) * Vector3.new(1, 0, 1)).Magnitude
	end
>>>>>>> REPLACE

### M96 — Walkthrough: steering chunk spar exit
<<<<<<< FIND
if MODE == "gate" and (lp:GetAttribute("CourseComplete") == true or (lp:GetAttribute("CourseGate") or 0) >= UNTIL_GATE) then
=======
if MODE == "spar" and ((lp:GetAttribute("FightStep") or 0) >= 2 or gateDistance() < Balance.Sparring.RadiusStuds - 30) then
		result = "spar reached"
		break
	end
	if MODE == "gate" and (lp:GetAttribute("CourseComplete") == true or (lp:GetAttribute("CourseGate") or 0) >= UNTIL_GATE) then
>>>>>>> REPLACE

### M97 — Walkthrough: M2 hazards
<<<<<<< FIND
- Nowhere in M1 can the player die. A death is a bug.
=======
- Nowhere in M1 can the player die. A death is a bug.
- `Workspace.Map.SparringWaters` [M2]:
  - The practice ship's cannonballs hit ships only.
  - Your ship can sink here. In the loss drill that is expected: it is back at its berth 16 s later, with you aboard.
  - Balls pass through avatars by design. A Health drop or a death anywhere is a CRITICAL kid-safety bug.
>>>>>>> REPLACE

### M98 — Walkthrough: Guide table row 11
<<<<<<< FIND
| 11 | 0 | Off | marker, edge, pointer and halo hidden; GuideStep 0 |
=======
| 11 | Fight 1 (cycle 9) | GuideChain Fight: at the helm, sail prep (Button:AnchorButton, then Button:SailUpButton at notch 0), then World:SparringBuoy, or a coach or pin rudder button (row 5's rules) | GuideStep 1. With `Guide.FightEnabled = false`: Off, GuideStep 0, and the marker, edge, pointer and halo hidden |
>>>>>>> REPLACE

### M99 — Walkthrough: Trail table row 11
<<<<<<< FIND
| 11 | Off | trail=Off; no GuideTrail folder under the camera |
=======
| 11 | the fight chain at the helm (cycle 9) | trail=Hidden (a GuideTrail folder may exist). With `Guide.FightEnabled = false`: trail=Off and no GuideTrail folder under the camera |
>>>>>>> REPLACE

### M100 — Walkthrough: Trail table row 8 with the aft cannons
<<<<<<< FIND
route ends `>RampFoot>GapInner>JumpPort` (or Starboard)
=======
route ends `>RampFoot>GapInner>JumpPort` (or Starboard). From cycle 9, one or two aft-cannon vias (`CannonPort2A`/`B` or `CannonStarboard2A`/`B`) may sit between RampFoot and GapInner
>>>>>>> REPLACE

### M101 — Fight walkthrough (M2, cycle 9)
<<<<<<< FIND
## Risk Areas
=======
### Fight walkthrough (M2, cycle 9)
**Goal:** after the M1 tutorial, sail to the practice buoy, anchor, man the cannon facing the practice ship, and sink it.

**Proof:** the player attribute `ShipsSunk` on `Players.<name>`, expected `>= 1` within 2 s of `Workspace.Ships.Ai_1`'s attribute `Sinking` turning true. HullService (ServerScriptService.Services.HullService) sets it.
- Secondary evidence: `FightComplete == true` and `TutorialComplete == true`, with Humanoid.Health equal to MaxHealth at every read.
- Read it with `execute_luau`, `datamodel_type: "Server"`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ai = workspace.Ships:FindFirstChild("Ai_1")
return string.format("ShipsSunk=%s FightComplete=%s FightStep=%s TutorialComplete=%s aiSinking=%s",
	tostring(p:GetAttribute("ShipsSunk")), tostring(p:GetAttribute("FightComplete")), tostring(p:GetAttribute("FightStep")),
	tostring(p:GetAttribute("TutorialComplete")), tostring(ai and ai:GetAttribute("Sinking")))
```

**Abort rules.** From M2 step 1 on, only the M2 Abort list below applies.
- M1's HullRoot-Y/UpVector rule and its "no Ship_<UserId>" rule are suspended for your ship while `Sinking` is true and during the 16 s respawn.
- They never apply to `Ai_1`.

Fight snippet (Server), used at every M2 read:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ships = workspace:FindFirstChild("Ships")
local ai = ships and ships:FindFirstChild("Ai_1")
local own = ships and ships:FindFirstChild("Ship_" .. p.UserId)
local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local function a(inst, name) return if inst then tostring(inst:GetAttribute(name)) else "-" end
local dist = "-"
if ai and own then dist = string.format("%.0f", ((ai.HullRoot.Position - own.HullRoot.Position) * Vector3.new(1, 0, 1)).Magnitude) end
local booms = 0
for _, d in workspace:GetDescendants() do if d:IsA("Explosion") then booms += 1 end end
local slots = {}
if own then for _, d in own:GetChildren() do if d.Name == "HolePatch" then table.insert(slots, tostring(d:GetAttribute("HoleSlot"))) end end end
return string.format("FightStep=%s FightComplete=%s ShipsSunk=%s PracticeHits=%s AtCannon=%s | ai=%s state=%s duel=%s health=%s/%s sinking=%s dist=%s | own health=%s/%s water=%s holes=%s patches=%s sinking=%s berth=%s | hp=%s/%s explosions=%d balls=%d",
	a(p, "FightStep"), a(p, "FightComplete"), a(p, "ShipsSunk"), a(p, "PracticeHits"), a(p, "AtCannon"),
	tostring(ai ~= nil), a(ai, "AiState"), a(ai, "DuelTargetUserId"), a(ai, "HullHealth"), a(ai, "MaxHealth"), a(ai, "Sinking"), dist,
	a(own, "HullHealth"), a(own, "MaxHealth"), a(own, "WaterLevel"), a(own, "Holes"), table.concat(slots, ","), a(own, "Sinking"), a(own, "BerthIndex"),
	if hum then tostring(hum.Health) else "-", if hum then tostring(hum.MaxHealth) else "-", booms, #workspace.Projectiles:GetChildren())
```

Bearing snippet (Server; step 1). It uses ShipMath's convention, `deg(atan2(dx, -dz)) % 360`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local c = require(game:GetService("ReplicatedStorage").Shared.Config.Balance).Sparring.Center
local h = ship.HullRoot.Position
return string.format("bearing=%.1f NextGateBearingDeg=%.1f", math.deg(math.atan2(c.X - h.X, -(c.Z - h.Z))) % 360,
	ship:GetAttribute("NextGateBearingDeg") or -1)
```

Aim snippet (Client), used while seated:
```lua
local lp = game:GetService("Players").LocalPlayer
local hud = lp.PlayerGui:FindFirstChild("ShipHud")
local layer = hud and hud:FindFirstChild("GuideLayer")
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
local seat = hum and hum.SeatPart
local cannon = seat and seat.Parent
local panel = hud and hud:FindFirstChild("CannonPanel")
return string.format("cue=%s chain=%s step=%s seat=%s loaded=%s yaw=%s pitch=%s panel=%s",
	tostring(layer and layer:GetAttribute("GuideCue")), tostring(layer and layer:GetAttribute("GuideChain")),
	tostring(layer and layer:GetAttribute("GuideStep")), if seat then seat:GetFullName() else "none",
	tostring(cannon and cannon:GetAttribute("Loaded")), tostring(cannon and cannon:GetAttribute("AimYawDeg")),
	tostring(cannon and cannon:GetAttribute("AimPitchDeg")), tostring(panel and panel.Visible))
```

M2 checks (`execute_luau`). Run them in a play session, or in Edit against unparented clones, as with the GuideRules check. Expect `0 failed`:
```lua
local Shared = game:GetService("ReplicatedStorage").Shared
local R = require(Shared.GuideRules)
local C = require(Shared.CannonMath)
local T = require(Shared.GuideTrailRules)
local fails = {}
local B = { step = 9, complete = true, hasShip = true, hasCharacter = true, aboard = true, atHelm = false, inWater = false,
	sawWater = false, returnShown = false, moored = false, onGangplank = false, anchorDown = false, raising = false,
	sailNotch = 1, rudderNotch = 0, pinned = false, stalled = false, courseDone = true, gateTarget = "SparringBuoy",
	nearLadder = "LadderPort", jumpSide = "JumpPort", walkTarget = "Capstan", fight = true, fightStep = 1, fightComplete = false,
	atCannon = false, inSparring = false, sinking = false, wrongCannon = false, loaded = false, cannonTarget = "CannonPort2" }
local function s(t) local c = table.clone(B) for k, v in t do c[k] = v end return c end
local Z = { inSparring = true, anchorDown = true }
local function z(t) local c = s(Z) for k, v in t do c[k] = v end return c end
for i, c in {
	{ s({ atHelm = true }), "World:SparringBuoy" },
	{ s({ atHelm = true, anchorDown = true }), "Button:AnchorButton" },
	{ s({ atHelm = true, fightStep = 2, inSparring = true }), "Button:AnchorButton" },
	{ z({ fightStep = 2 }), "Wait" },
	{ z({ fightStep = 3, atHelm = true }), "Button:LeaveHelmButton" },
	{ z({ fightStep = 3 }), "World:CannonPort2" },
	{ z({ fightStep = 3, actionPrompt = "CannonPrompt" }), "Button:ActionButton" },
	{ z({ fightStep = 3, atCannon = true }), "Wait" },
	{ z({ fightStep = 4, atCannon = true, loaded = true, aimHint = "Fire" }), "Button:FireButton" },
	{ z({ fightStep = 4, atCannon = true, loaded = true, aimHint = "AimRight" }), "Button:AimRightButton" },
	{ z({ fightStep = 4, atCannon = true, aimHint = "Fire" }), "Wait" },
	{ z({ fightStep = 4, atCannon = true, loaded = true, aimHint = "Fire", wrongCannon = true }), "Button:LeaveCannonButton" },
	{ z({ fightStep = 4, atCannon = true, loaded = true }), "Wait" },
	{ z({ fightStep = 4, anchorDown = false }), "World:HelmPedestal" },
	{ s({ fightStep = 5, atHelm = true }), "World:SparringBuoy" },
	{ s({ fightStep = 5, sinking = true }), "Wait" },
	{ s({ fightStep = 4, aboard = false, inWater = true }), "World:LadderPort" },
	{ s({ atCannon = true }), "Button:LeaveCannonButton" },
	{ s({ fightComplete = true }), "Off" },
	{ s({ fightStep = 0 }), "Off" },
} do
	local got = R.key(R.resolve(c[1]))
	if got ~= c[2] then table.insert(fails, string.format("fight %d: %s ~= %s", i, got, c[2])) end
end
for i, c in { { 20, 0, 0, 0, "AimRight" }, { -20, 0, 0, 0, "AimLeft" }, { 20, 0, -24, 0 }, { 5, 10, 0, 0, "AimUp" },
	{ 5, -10, 0, 0, "AimDown" }, { 5, -10, 0, -5 }, { 5, 1, 0, 0, "Fire" }, { 20, 10, 0, 0, "AimRight" } } do
	if R.aimCoach(c[1], c[2], c[3], c[4]) ~= c[5] then table.insert(fails, "coach " .. i) end
end
local function close(a, b, e) return a ~= nil and math.abs(a - b) <= e end
local m = CFrame.new(0, 6, 0)
if not (close(C.flatRange(m, 160, 60, 2), 58.4, 0.2) and close(C.flatRange(m, 160, 60, 0), 71.6, 0.2)
	and close(C.flatRange(m * CFrame.Angles(math.rad(3), 0, 0), 160, 60, 0), 97.2, 0.5)
	and close(C.solvePitchDeg(160, 60, 55, -4), -0.47, 0.05)) then table.insert(fails, "CannonMath range") end
local yaw, pitch = C.aimAt(CFrame.new(), Vector3.new(-20, 1, -60), 160, 60)
if not (close(yaw, 18.43, 0.05) and close(pitch, 4.16, 0.1)) then table.insert(fails, "CannonMath aimAt") end
if not C.muzzleCFrame(CFrame.new(), 0, 0).Position:FuzzyEq(Vector3.new(0, 1, -1.5), 1e-6) then table.insert(fails, "muzzleCFrame") end
local shape = { deckHalfX = 10, hull = { minX = -10, maxX = 10, minZ = -32, maxZ = 32 }, ramp = { minX = -4, maxX = 4, minZ = 12, maxZ = 18 },
	quarterMinZ = 18, obstacles = { CannonPort2 = { minX = -9.5, maxX = -4.5, minZ = 8, maxZ = 10 } } }
local ax, az = T.shipEnd(shape, "CannonPort2", Vector3.new(-5.5, 5.5, 9))
local fx, fz = T.shipEnd(shape, "CannonStarboard1", Vector3.new(5.5, 5.5, -9))
if not (close(ax, -5.5, 1e-6) and close(az, 5, 1e-6) and close(fx, 5.5, 1e-6) and close(fz, -5, 1e-6)) then table.insert(fails, "cannon stand point") end
local r = T.newRoute()
T.shipRoute(r, shape, -8, 13, 0, 5, nil, "BoardPoint")
local names = table.concat(r.name, ">", 1, r.count)
local outboard = false
for i = 1, r.count do if math.abs(r.x[i]) > 10 then outboard = true end end
if names ~= "Feet>CannonPort2A>BoardPoint" or outboard or not close(r.length, 13.0, 0.2) then table.insert(fails, "inboard detour: " .. names) end
for _, list in { R.validate(), T.validate() } do
	if #list > 0 then table.insert(fails, "validate: " .. table.concat(list, "; ")) end
end
return #fails .. " failed " .. table.concat(fails, "; ")
```
- The playtester also sweeps ship routes over the cannon shape: the four cannon boxes, x ∓(4.5..9.5), z ±(8..10), added to the check's shape.
  - The feet start from every whole-stud deck point.
  - The targets are HelmPedestal, Capstan, BoardPoint, JumpPort/JumpStarboard and the two aft stand points.
  - Expect no segment through a padded cannon box (touching counts as clear), no via with |x| > 10, and 0 routes longer than MaxVertices.

**Controls (M2):**
- **E** triggers the nearest prompt: Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`.
- **At a cannon:** A aim left, D aim right, W aim up, S aim down, F fire, Space leave.
- **Buttons**, under `Players.<name>.PlayerGui.ShipHud.CannonPanel`:
  - `AimRow.AimLeftButton`, `AimRow.AimRightButton`
  - `PitchColumn.AimUpButton`, `PitchColumn.AimDownButton`
  - `FireButton`, `LeaveCannonButton`
- **Navigation:** ship-relative points only. CannonSeat is a Seat, so never navigate onto it.
  - The stand points are (sx × 5.5, 8, 5), with sx = −1 for CannonPort2 and +1 for CannonStarboard2.
  - A patch stand point is (±6, 8, slot z), or (±6, 11, 20) on the quarterdeck. Slots 1-3 are port, at z −12, 4 and 20; slots 4-6 are starboard.
  - The bail stand point is (3, 8, 7).

**Steps:**
1. **Sail to the practice buoy.** Continue from M1 step 10, at the helm with the course done; do not stop play.
   - Fight snippet: `FightStep=1`. Guide snippet: GuideCue World:SparringBuoy, or a sail-prep or coach button.
   - If `AnchorDown` reads true, click `HelmPanel.AnchorButton` and wait 3 s. Hold `SailNotch` 1: click SailUpButton at 0, or SailDownButton at 2.
   - The Bearing snippet reads within ±3° of `NextGateBearingDeg`, wrapping at 360.
   - Run the steering chunk with `MODE = "spar"`. Call it again on "timeout", up to 180 s in all.
   - Expect "spar reached" and `FightStep` ≥ 2.
2. **Anchor.** Click `HelmPanel.AnchorButton`.
   - Within 6 s: `AnchorDown=true`, `Speed < 1`, `FightStep=3`, and GuideCue Button:LeaveHelmButton.
   - Within 100 s of the anchor, the Fight snippet reads `state=Duel`, `duel=<UserId>` and `dist` 60..85. After Ai.ApproachTimeoutSeconds the practice ship respawns at the duel point.
   - Otherwise, report a HIGH issue (the AI approach) with 3 reads taken 10 s apart, and continue with step 3 against wherever it is.
3. **Man the cannon.**
   - Click `LeaveHelmButton`, and expect `AtHelm=false`. GuideCue is World:CannonPort2 or World:CannonStarboard2, for the side the practice ship is on.
   - Run the Under-way walk (Client) with `LEGS = { Vector3.new(3, 11, 24), Vector3.new(0, 8, 14), Vector3.new(sx * 5.5, 8, 5) }`.
   - Expect ActionButton "Man cannon" and GuideCue Button:ActionButton. Press E, or click `ShipHud.ActionButton`.
   - Within 1 s expect:
     - `SeatPart` = `Workspace.Ships.Ship_<UserId>.CannonPort2.CannonSeat` (or CannonStarboard2);
     - `AtCannon=true`, `CannonPanel.Visible=true`, `HelmPanel.Visible=false`, and ActionButton hidden;
     - `FightStep=4`, and `HullRoot:GetNetworkOwner()` nil.
4. **First shot.**
   - Wait for the cannon's `Loaded=true` (2 s at most), then read the Aim snippet.
   - While the cue names an aim button, click it once per read, until the cue is Button:FireButton.
   - Click `CannonPanel.FireButton`. Expect:
     - a ball in `Workspace.Projectiles` within 0.3 s, and `Loaded=false`;
     - within 2 s: the AI's health at 40/60, `PracticeHits=1`, `FightStep=5`, and the toast "Hit! 2 more to go".
   - A miss (no drop): wait for Loaded and repeat. Six misses in a row, with cue Button:FireButton at dist 60..85, is a HIGH issue.
5. **Sink it.** Repeat Loaded → FireButton until the AI reads `sinking=true`. That is nominally 3 hits; allow up to 12 shots or 120 s.
   - From your first hit, the practice ship fires back about every 6 s. Your ship's health may drop.
   - `holes` stays at 2 or fewer (the mercy rule), and `water` stays at 0.8 or less (the practice cap).
   - Every read: `hp` equals MaxHealth and `explosions=0`.
6. **Proof.** Within 2 s of the AI's `Sinking`, run the Proof snippet. Expect `ShipsSunk >= 1`, `FightComplete=true` and `TutorialComplete=true`.
   - Take a screen_capture of the settling practice ship: confetti and empty pips.
   - The Guide snippet reads Off within 1 s. TutorialPanel hides within 4 s.
7. **Leave the cannon.** Click `CannonPanel.LeaveCannonButton`. Within 1 s:
   - `AtCannon=false`, and SeatPart nil;
   - the Server deck-local snippet reads `charOwner=<name>` and local (sx × 4, 8.6 ± 0.6, 9 ± 0.6);
   - the console has no SeatStation `placed, not handed back` or `timed out` line.
8. **It comes back.** Within 28 s of the AI's Sinking (Sink.Seconds 8 + Ai.RespawnSeconds 15 + 5):
   - `Workspace.Ships.Ai_1` exists again, with health 60/60;
   - `state` is Patrol, Approach or Duel;
   - the toast reads "The practice ship is back!".
9. **Loss drill** (time box 300 s). A failure here is a MEDIUM issue, not an abort.
   1. Stay anchored. Once the AI is in Duel, man the cannon again and fire until one hit lands. Then leave the cannon and stand still at the stand point.
   2. Expect the AI to fire about every 6 s. `holes` reaches 1, then 2, then holds at 2 across 3 reads over 15 s: the mercy rule.
   3. Run the Under-way walk to a patch's stand point and press E ("Patch hole"). Expect `holes` −1, health +15, and the toast "Hole patched!".
   4. With `water` > 0, run the Under-way walk to (3, 8, 7) and press E ("Bail water"). Expect `water` to drop by 0.1.
   5. Stand still until your ship reads `sinking=true`, from water or health. Expect:
      - you are in the water, with `hp` at max and `InWater` true;
      - ReturnButton hidden;
      - the toast "Your ship will be back in 16 s ⚓".
   6. Within 19 s of Sinking, expect:
      - a new `Ship_<UserId>` at the same `berth`;
      - `AboardShipId = Ship_<UserId>`;
      - `ShipsSunk` and `FightComplete` unchanged;
      - the toast "Your ship is back!".
10. Stop play.

**M2 Guide reads** (the Guide snippet and the Aim snippet; judge each read by GuideChain and GuideStep):

| Step | GuideChain / GuideStep | GuideCue, in order | Also expect |
|---|---|---|---|
| 1 | Fight 1 | sail prep → World:SparringBuoy, or a coach or pin button (row 5's rules) | GuideWorldPoint (-360, 8, -360) ± 1; trail=Hidden |
| 2 | Fight 2 → 3 | Button:AnchorButton → Wait while the ship stops → Button:LeaveHelmButton | |
| 3 | Fight 3 → 4 | standing: World:CannonPort2 or World:CannonStarboard2 → Button:ActionButton → seated: Wait for up to one tick | route ends `>CannonPort2` (or `>CannonStarboard2`); GuideTrailEndLocal (sx × 5.5, y any, 5) ± 0.7; GuideShipLocal (sx × 5.5, 10.5, 9) ± 0.5 |
| 4 | Fight 4 → 5 | Wait while loading → one aim button per read until the coach says FIRE → Button:FireButton | in=FireButton on the Button cue |
| 5-6 | Fight 5 → Off | Button:FireButton, or Wait while reloading → Off at FightComplete | |
| 7-9 | Off | Off | the fight is complete |

**Abort if** any of these happens (a build failure, not a player failure):
- CannonPrompt triggers but `SeatPart` stays nil, or `AtCannon` stays true with SeatPart nil for more than 1 s.
- Humanoid.Health is below MaxHealth at any read, the humanoid is Dead, or `explosions > 0`. These are CRITICAL kid-safety failures.
- `Remotes.Cannon_Command` is missing, or `Ai_1` does not exist within 10 s of play start.
- `HullRoot:GetNetworkOwner()` returns a Player on either ship.
- Any ship other than your own and the practice ship changes `HullHealth`.
- The console shows a script error at server start, or any repeating error from a server loop.

## Risk Areas
>>>>>>> REPLACE

### M102 — Risk Areas: seat ownership sentence
<<<<<<< FIND
The M2 CannonSeat and the M2 sinking unseat do the same.
=======
The M2 CannonSeats do the same through SeatStation, whose exit is at `Cannon.ExitOffset`. The M2 sinking release hands back without placing: the claim first, then the unseat.
>>>>>>> REPLACE

### M103 — Risk Areas: reserve count
<<<<<<< FIND
and a 257 reserve.
=======
and a 254 reserve (257 before cycle 9).
>>>>>>> REPLACE

### M104 — Risk Areas: the M2 risks
<<<<<<< FIND
- **LOW [M6]: C1 blocks product id 0.** Build no purchase paths until real products exist.
=======
- **LOW [M6]: C1 blocks product id 0.** Build no purchase paths until real products exist.
- **HIGH [M2]: cannon combat and the Minimal label (gate #7).**
  - Decisions:
    - rays in `Cannonballs`, which never stop on an avatar, and exclude the firing ship;
    - no blast object, burning effect or Health write in any script;
    - `SinkingShips` collides with no character;
    - applyHit's who-fired rules, so there is no PvP before M5;
    - the AI engages only anchored, post-tutorial ships in the zone, fires only after that owner hits it, and holds at 2 open holes;
    - kind words and a cartoon settle.
  - Proof: the scripter's and playtester's greps, and the walkthrough's `hp` and `explosions` reads through a win and a loss.
- **HIGH [M2]: the practice ship's approach.** A 126-stud turn radius, a moving target and open water can leave the AI circling.
  - Decisions:
    - heading-based steering, with the duel point on the zone side;
    - the entry point and the side step;
    - the leash and the passed-waypoint rule;
    - a respawn at the duel point after `Ai.ApproachTimeoutSeconds`;
    - a SparringBuoy that does not collide.
  - Proof: M2 walkthrough step 2 (Duel within 100 s).
- **MEDIUM [M2]: sinking interplay.**
  - Seats release the claim first; balls pass through sinking ships; Ship_ReturnRequest is refused and its button hidden; isAboard is false on a sinking ship.
  - The berth is held. A respawn is cancelled on leave, and despawn frees the hold. DeckFollow drops its lock.
  - Proof: walkthrough step 9.
- **MEDIUM [M2]: M1 regression.**
  - CannonPrompts are hidden and refused until TutorialComplete, and BailPrompt is hidden while the hold is dry.
  - BailHatch is a 1-stud step on the leg (0,8,14)→(4,8,-8) and at RampFoot, flush with ramp step 1.
  - The trail detours the aft cannons at step 8.
  - At step 11 the guide continues into the fight chain; `Guide.FightEnabled = false` restores Off.
  - Proof: the M1 walkthrough runs first, in the same session.
- **MEDIUM [M2]: the template patch in place.** The backup, the HullRoot assert, the stale-state asserts, 2 UnionAsync calls, the verify chunk, the count check and the restore path (Build Order M2 step 1f).
- **MEDIUM [M2]: GuideView's local ceiling.** Exactly 2 new top-level locals (189); the compile check adds 11.
- **MEDIUM [M2]: two copies of the seat protocol.** SeatStation and HelmService carry the same code until HelmService moves (next_planned). The reviewer diffs them.
- **LOW [M2]: balls step at the replication rate.** Server-moved anchored balls look steppy. The muzzle puff and the splash mark each shot; the vfx-designer may add client interpolation.
- **LOW [M2]: the barrel clips the carriage cheeks and the port posts at full yaw.** Visual only: the Barrel does not collide, and the ray excludes your own ship. A CannonTypes pass may narrow the cheeks.
- **LOW [M2]: fight progress is session-only.** A returning player replays M1 before the fight until M3 saves it. There is no skip button, so untaught players never reach the cannons.
- **LOW [M2]: one practice ship for up to four players.** It duels one anchored ship at a time. Everyone who hit it in the last 30 s gets the sink.
- **LOW [M2]: no sound.** M2 ships no audio, because kit audio is often unauthorized. The Phase-2 sound-designer adds licensed library effects at moderate volume.
>>>>>>> REPLACE

### M105 — Mobile Checklist: touch path
<<<<<<< FIND
The tutorial guide adds no touch target, and its pointers stay outside both CoreGui corners.
=======
The tutorial guide adds no touch target, and its pointers stay outside both CoreGui corners. M2's CannonPanel reuses the helm's slots, with every button at least 0.12 of screen height; the jump button or LeaveCannonButton leaves the seat.
>>>>>>> REPLACE

### M106 — Mobile Checklist: reserve
<<<<<<< FIND
The full game is 2800 including a 257 reserve
=======
The full game is 2800 including a 254 reserve (M2: 159 in Workspace in Edit; 1,086 at the 4-berth peak with the practice ship)
>>>>>>> REPLACE

### M107 — WAITING ON AIDEN: cycle 9
<<<<<<< FIND
## WAITING ON AIDEN
- None
=======
## WAITING ON AIDEN
- None (cycle 9 raises no new gate)

Cycle 9 (M2 Fight) restates open gate #7 (questionnaire) with the facts behind it. The gate itself is unchanged and not duplicated, so Aiden can answer it before Hold Fast goes public. A private stage does not wait for it.
- Cannon combat damages ships only:
  - cannonball rays cannot stop on an avatar (collision group `Cannonballs`);
  - no script creates a blast object or a burning effect, or writes Humanoid.Health (the greps);
  - a sinking ship never collides with a character.
- Before M5, a player's ball damages only the practice ship, and the practice ship's ball damages only the ship it is duelling.
- The practice ship fires only after you hit it, only at an anchored ship inside SparringWaters whose owner finished the tutorial, and it holds fire while you have 2 open holes.
- Sinking is a cartoon settle: 7 studs over 8 s, with bubbles and a fade. Your ship returns to its berth 8 s later with you aboard, and nothing you earned is lost.
- This cycle's evidence: the Fight walkthrough reads Humanoid.Health = MaxHealth and 0 blast objects at every read, through a win and a loss.
>>>>>>> REPLACE

### M108 — Sources: cycle 9
<<<<<<< FIND
Sources:
- This cycle:
=======
Sources:
- Cycle 9 (TYPE B re-check, 2026-09-26):
  - [Battleship Battle](https://www.roblox.com/games/504090542/Battleship-Battle)
  - [Battleship Battle (Rolimon's)](https://www.rolimons.com/game/504090542)
  - [Naval Warfare](https://www.roblox.com/games/2210085102/Naval-Warfare)
  - [Sink a Ship](https://www.roblox.com/games/80001058621521/Sink-a-Ship)
- Cycle 3:
>>>>>>> REPLACE

### M109 — Files read: cycle 9
<<<<<<< FIND
Files read:
- C:
=======
Files read (cycle 9):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md (the whole cycle-8 file)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\ (Main, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, RateLimiter, Balance, Content, GuideRules, ShipVisuals; GuideView, GuideTrail, GuideTrailRules and HudController in part)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md (SERVER AUTHORITY PATTERNS, KID SAFETY, AIDEN'S GATES, MIRROR AND GATES, AGENT HELPERS, KNOWN GOTCHAS)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\shared-assets\voxel\ (Cannon.mjs, cannonParts.mjs, Cannonball.mjs, HolePatch.mjs, check-specs.mjs, Sloop.mjs liveries, lib/VoxelBuilder.luau)
- The scratchpad m2design drafts: sloop-m2.diff, m2-template-patch.luau, m2-template-verify.luau

Files read (cycle 3):
- C:
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**Scope and count.** This is a TYPE B expansion of the current (cycle-8) architecture, written as 109 patches. The full list is re-sent because the last draft reached the verifiers cut off. No cycle-8 text is patched.
- Workspace: 156 → 159 parts.
- Template: 158 → 175 (170 RootWelds, 4 AimMotors, 15 unions).
- Scripts: 20 → 26. Remotes: 3 → 4.
- Reserve: 254. The M2 runtime peak is 1,086 of 2,800.

**Verified against the files.**
- **Main** (src-mirror Main.server.luau:15-31) registers only the M1 collision groups and pairs.
- **ShipRegistry:**
  - `release` returns early for ownerless ships (ShipRegistry.luau:115-119);
  - `getShipById` scans owners only (349-356);
  - a spawn listener runs attach, then the binds (323-331).
- **HelmService:** the exit, claim and hand-back functions are file-local, and `onHelmPrompt` has no Sinking guard (HelmService.luau:246-280).
- **Rate limiting:** RateLimiter keeps one timestamp per key, which is why there are separate Cannon_Aim and Cannon_Fire keys.
- **Guide key counts:** the committed cycle-8 Balance has Guide 47 and Guide.Trail 49. The new keys are listed by name: FightEnabled, AimYawToleranceDeg, AimPitchToleranceDeg, CannonStandStuds.
- **Cannon.json:** the carriage spans cannon-local z −1..1.5, so the ship x is ∓(6.5..9). The seat box is ∓(4.5..6.5).
- **`script_grep` takes Luau patterns, not regex** (luau-notes, KNOWN GOTCHAS).
- **Hand-checked numbers:** the ballistics (58.4 / 71.6 / 97.2 studs, −0.47°, 18.43° / 4.16°), the count arithmetic (175 / 170 / 174 / 15), and the inboard detour route `Feet>CannonPort2A>BoardPoint`, 13.0.

**Verifier findings, all 31 folded. Five are narrowed, with the reason:**
- **#5 and #18, the greps:**
  - They are written as Luau patterns, not regex.
  - `HumanoidStateType.Dead` became `ChangeState%(Enum%.HumanoidStateType%.Dead`, because HelmService legitimately reads `HumanoidStateType.Dead`.
  - `MaxHealth =` became `%.MaxHealth%s*=[^=]`, because Balance has a `MaxHealth = 100` row.
  - A bare "Fire" pattern is dropped: it would match the Fire cannon command. `Instance.new("Fire")` is still grepped.
- **#3 and #27, the tag counts:** tags are counted excluding `M2TemplateBackup`. I did not strip the backup's tags, because a restored template would then lose them.
- **#21, the practice fight:** accepted as `Hull.PracticeWaterCap 0.8` and `SinkDepthAtFull 3`. I did not adopt "patch a hole before firing" in step 5; with the mercy rule and the cap it is not needed.
- **#24, the own-rail hit:** both fixes apply: the firing ship is excluded from the ray, and YawLimitDeg drops to 24.
- **#16, collision:** all nine non-colliding pairs are adopted. `Cannonballs` still collides with `Default`, so balls splash on the map.

**Survey proposals I rejected:**
- a per-player practice ship in M2 (it moves to M5, next_planned);
- an `Fx_Impact` remote (a ball attribute is enough, and it adds no surface);
- a 2x2x2 ball and an aim-preview ring or cannon camera (next_planned);
- lowering Trail.StepMaxStuds (the cannons are obstacles, and the treads are unchanged);
- `Cannon.ExitOffset (0,0,2.5)` (I chose (0,0,4), which clears the Capstan and the BailHatch);
- a Studio-only completeTutorial helper (the M1 regression plays the tutorial for real).

**Next steps for the Game Master:**
- Run the voxel-kit re-author (Build Order M2 step 0) before any world-builder call.
- Keep `M2TemplateBackup` until step 8's pre-flight.
- Add the next_planned items from step 8.

**Guardrails honoured:** no Studio MCP call, no git write, and no repo edit. The scratch drafts stay under scratchpad/m2design.

Sources:
- [Battleship Battle](https://www.roblox.com/games/504090542/Battleship-Battle)
- [Battleship Battle (Rolimon's)](https://www.rolimons.com/game/504090542)
- [Naval Warfare](https://www.roblox.com/games/2210085102/Naval-Warfare)
- [Sink a Ship](https://www.roblox.com/games/80001058621521/Sink-a-Ship)

=== WAITING ON AIDEN ===
- None (no new gate). Open gate #7 (questionnaire, 2026-09-23) is restated in M107 with the evidence this cycle produces. It is not a new entry.

PATCHES COMPLETE
