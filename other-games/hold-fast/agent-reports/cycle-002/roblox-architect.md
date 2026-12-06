# Hold Fast — Architecture Document
Cycle: 2 | Studio: not provided (list_roblox_studios returned no instances at 2026-09-23 16:40 EDT; the Game Master retries later — you make no Studio calls either way) | Report path: gamemaster/reports/cycle-002/roblox-architect.md
Architecture: none | Task: Design a new game, TYPE A, as a full architecture document. Scope the whole game, but slice the Build Order into milestones and make milestone 1 (M1, defined below) the part this cycle's builders execute: every World Layout zone, script, remote, tag and Balance key must say which milestone it belongs to (write "[M1]", "[M2]" etc. after the name), and the PLAY-TEST WALKTHROUGH must be M1's walkthrough. Later milestones are specified precisely enough that a TYPE C cycle can build them without redesign, but they are not built now.
Task type: A | Genre: Sea of Thieves-style naval adventure with a steal layer (Aiden's genre, chosen 2026-09-23)
HOOK: Your ship is your base and nobody can ever take it, but the treasure in your hold is fair game until you sail it home and bank it.
ORIGINALITY CHECK: PASS
Originality source: online (rblxdb.com, roblox.com)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2000 (hard limit 3000; actual before this cycle 0)

## Core Concept
You build up one ship like a tycoon base in a safe harbor, sail it yourself, and fill its open cargo racks with treasure. Anything built onto the ship is permanent. Cargo is only safe once you bank it at an outpost. The genre gives us a steerable ship, crews and ship-vs-ship fights. The hook adds a steal layer that can only take what is in your hold. A player can always choose less risk by banking early, and the ship itself (the base) can never be stolen.

Note for the Game Master: the Studio place that is open still holds the cycle-1 smoke build (9 parts, 6 scripts). Its `ReplicatedStorage.Shared.Config.Balance` and `ServerScriptService.Services.RateLimiter` sit at the same paths this design uses. See Build Order step 0.

## Originality Check
Roblox games API data, 2026-09-23, given as playing now / lifetime visits.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Steal An Egg (1,217,712 playing / 4.95B; #2 on rblxdb) | Steal eggs from guardians and from other players' base plots on foot, hatch them, earn idle income, train speed | Nothing on the base can be stolen. Only cargo in transit can be taken, and only at sea, and you control the risk by banking. The base moves and you steer it. | No "Steal a", no eggs or pets. Icon is a small sloop at sea with glowing chests on open racks. Keywords: ship, sail, harbor, cargo, bank, crew | Ocean map: harbor cove, buoy course, islands, outposts. No row of static base plots |
| Build A Boat For Treasure (14,773 / 5.20B) | Build a boat freely from blocks, float down a linear river of obstacles, collect gold at the end | One fixed hull template with slot swaps and no free-form building. You steer with sail and rudder notches on open water. There is a bank-or-risk cargo choice and PvP | No "Build a Boat", no "for Treasure". Title is two words about holding on | Cove plus open sea with no linear stages. No team build plots |
| Pirate Simulator! (45.9M, ~0 playing) | Sail, collect cargo, raid ships and other players' land bases, build a land base | There is no land base, and nothing permanent can be raided. The loss surface is only unbanked cargo, and it has softeners. You graduate from a solo harbor | No "pirate", no "simulator", no base-raiding keywords | No land base plots. The harbor is a safe zone |
| Pirate Legends (9.1M, 4 playing) | Crew roles, cannon battles, boarding, swords and axes | Crews never damage avatars (Minimal). Progression comes from banked cargo, and ship upgrades are permanent | No "pirate", no "legends", no weapon imagery | Solo harbor first, then the open sea. Pirate Legends drops you straight into the open sea |
| [UPD] Steal a Boat (485,188 / 0 playing) | Buy boats that earn income at your port, sneak into rival ports to steal their boats, rebirth | Boats can never be stolen. You sail your boat, and only its voyage cargo is at risk | No "Steal a", no rebirth or income-boat wording | Moving ships at sea. Not a lineup of static ports |

Also checked: Tradelands (53.4M, 69 playing) and Arcane Odyssey (155M, 446 playing) are naval RPGs with nations or magic. We have neither and no RPG layer. The title "Hold Fast" only collides with a small devforum melee game called "HOLDFAST", which is a different genre. "Sea of Thieves" and its names and art are never used.
Verdict: PASS. None of the listed games has a self-steered ship that serves as a permanent, unstealable base with a bank-or-risk cargo layer. The two steal games take the base's own assets. Our metadata avoids "Steal a", "Pirate" and "Build a Boat".

## Content Label
Minimal. What we will not put in:
- No blood and no avatar violence. `Humanoid.Health` is never changed by the game. Cannons hit ships only, cannonball raycasts exclude characters, and "overboard" means swimming, never dying.
- No fear. No ghost or skeleton crews, no drowning, no night storms. Sinking is a cartoon settle with bubbles.
- No gambling look. No crates, spins or odds displays, and no paid random items. Chests are found free in the world and come in fixed, visible tiers.
- No romance and no crude humour (no "booty" jokes).
- No free-form text or drawing. Ships are never named by players: the name plate shows the Roblox display name. Crew invites are pick-from-list, and TextChatService is the only chat.
- No media feed.

PolicyService descriptors Aiden declares: none. There are no paid random items and no paid trading. Stolen cargo is always earned in play and never bought with Robux. Crew melee against avatars stays out unless Aiden opens it; it is a questionnaire gate.

## Kit Composition
Base: none. Reused: nothing. We reuse the *pattern* of the StealAPet/StealAGolem steal flow, not their code: hold-prompt grab, visible carry, drop on hit, victim alert, timed shield with cooldown, online only.
Rewritten: that whole pattern, in M4/M5, with escrow by construction:
- Cargo items live only in server memory.
- An item object has exactly one holder at a time, whether that is a ship rack, a carrier or floating loot.
- Banking is the only write to a profile.

This makes the kits' dupe impossible (delivery grants to the thief while skipping removal from the victim's save): the victim's save never contained the item.

Hazards to avoid, from kit-hazards.md:
- no second `ProcessReceipt` (there is exactly one, in M6)
- no custom trade or chat channel
- no `Permissions.UsePermissions` or admin flags
- no PROFILE_KEY-style store renames (the store name is versioned once)
- no unauthorized kit audio (M1 ships no audio)
- no laser doors or kill bricks (the kits set `Health = 0`)

## Retention Design
- **First 60 s (bounce).** You spawn on the pier facing north. Your own ship is 27 studs ahead with a bouncing arrow over its mast. The gangplank leads aboard, the wheel has a glowing E prompt, and one sail button makes the ship surge forward. The tutorial panel uses an icon per step, so no reading is needed.
- **Visible progress every 30 s.**
  - M1: the tutorial step counter (1/8 to 8/8), buoy gates turning green, and the speed readout.
  - M4 on: the cargo rack visibly filling and doubloons ticking up at the bank.
  - M3 on: a new hull colour or cannon as soon as you can afford it.
- **D1 return reason.** M4 adds a Daily Chart: a new treasure isle row each UTC day. A login streak (up to 7 days) puts a Streak Chest in your hold on the first voyage. It starts unbanked, so it also teaches the bank decision. Your loadout persists from M3.
- **Weekly live-ops slot.** Saturday is a "Golden Tide" row from `Content.TideEvents` (chest value multiplier plus an earnable flag). The row rotates weekly as config content, not code. Tuesday is "Convoy Day" from M5: AI merchant ships carrying cargo.

## Core Loop
The full game loop, step by step:
1. **Customize in the harbor** (M3). You feel ownership. The server checks that the slot option is owned.
2. **Sail out.** You feel mastery of the notches. The server computes all motion from the notches.
3. **Find chests** on isles, AI ships and floating loot (M4). You feel discovery. The server checks the prompt distance and that you carry nothing.
4. **Stow in the hold.** Visible racks mean greed and exposure. The server checks that it is your own ship and that a rack slot is free.
5. **Choose:** bank now at an outpost (safe), or keep going for more (risk of a raid or a sinking). The tension is the point.
6. **Bank.** Doubloons are written in one DataStore update, and that is the only persistence write.
7. **Spend** on sidegrades and cosmetics, then repeat.

M5 adds a steal branch: ship vs ship, splash to make carriers drop, grab from racks. Every softener applies.

M1 loop (the tutorial): board, take the helm, raise the anchor and set sail, steer through buoy gates, walk the moving deck, drop anchor, go overboard and climb back, finish the course. The server checks every step (TutorialService).

## Service Architecture
```
ServerScriptService
  Main                      (Script) [M1]         boot, collision groups, Workspace.Ships, player lifecycle
  Services                  (Folder) [M1]
    RateLimiter             (ModuleScript) [M1]
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups
    ShipController          (ModuleScript) [M1]  motion state, constraints, anchor, bounds
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship
    HelmService             (ModuleScript) [M1]  helm prompt, seat, Helm_Command
    CourseService           (ModuleScript) [M1]  buoy gates, CourseComplete
    TutorialService         (ModuleScript) [M1]  8-step tutorial state
    ProjectileService       (ModuleScript) [M2]  server-stepped cannonballs
    CannonService           (ModuleScript) [M2]  cannon seats, Cannon_Command
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking
    AiShipService           (ModuleScript) [M2]  AI sloop on config routes
    PlayerData              (ModuleScript) [M3]  profile load/save, SCHEMA_VERSION, session lock
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship
    ShipwrightService       (ModuleScript) [M3]  Shipwright_Equip, Shipwright_Buy [M4]
    CargoService            (ModuleScript) [M4]  chests, carry, stow, drop, floating loot (memory only)
    TreasureSpawner         (ModuleScript) [M4]  chest spawns from Content.TreasureTypes
    BankService             (ModuleScript) [M4]  the only doubloon writer
    MatchmakingService      (ModuleScript) [M5]  server mode, reserved harbor, teleports
    CrewService             (ModuleScript) [M5]  crews, invites
    StealService            (ModuleScript) [M5]  steal rules, softeners, splash
    ShopService             (ModuleScript) [M6]  doubloon purchases
    ReceiptService          (ModuleScript) [M6]  the ONE ProcessReceipt
ServerStorage
  ShipTemplates             (Folder) [M1]
    Sloop                   (Model, PrimaryPart HullRoot, 42 parts) [M1]  (+cannons M2, +HoldHatch/CargoRack M4)
  ShipParts                 (Folder) [M3]  Figureheads.<Id> MeshParts for swaps
  LootModels                (Folder) [M4]  ChestSmall, ChestCaptain, ChestGilded
ReplicatedStorage
  Shared                    (Folder) [M1]
    Config                  (Folder) [M1]
      Balance               (ModuleScript) [M1]  every tunable
      Content               (ModuleScript) [M1]  row tables (HelmCommands, TutorialSteps, CourseGates, Messages; later milestones add tables)
    ShipMath                (ModuleScript) [M1]  pure helpers shared by server and HUD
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
  ShipwrightGui             (ScreenGui) [M3]   ShopGui [M6]   CrewGui [M5]
StarterPlayer.StarterPlayerScripts
  DeckFollow                (LocalScript) [M1]
  ShipVisuals               (LocalScript) [M1]
Workspace
  Map.HarborCove [M1]  Map.BuoyCourse [M1]  Map.TreasureIsle [M4]  Map.OpenSea.* [M5]
  Ships                     (Folder, created by Main) [M1]
  Terrain                   water, seabed, beach, cove arms [M1]
```

### Scripts Detail
**Balance (ModuleScript) — ReplicatedStorage.Shared.Config.Balance [M1]**
- Purpose: the frozen table of every tunable (see Config).
- Depends on: nothing.
- Read by: every script.

**Content (ModuleScript) — ReplicatedStorage.Shared.Config.Content [M1]**
- Purpose: frozen row tables. New content is a row.
- M1 tables: `HelmCommands`, `TutorialSteps`, `CourseGates`, `Messages`.
- Later milestones append tables. Rows are keyed by string `Id`. Saved data stores Ids, never indexes.

**ShipMath (ModuleScript) — ReplicatedStorage.Shared.ShipMath [M1]**
- `forward(headingRad): Vector3` returns `(sin h, 0, -cos h)`. Heading 0 = north (-Z), 90 = east (+X).
- `bearingDeg(from: Vector3, to: Vector3)` returns `deg(atan2(dx, -dz)) % 360`.
- `relDeg(a, b)` wraps to -180..180.
- `inBox(part: BasePart, point: Vector3): boolean` checks `part.CFrame:PointToObjectSpace(point)` against the half-size on all axes.
- `turnRate(rudderNotch, speed)`: see ShipController.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter [M1]**
- The luau-notes template, keyed by remote name.
- `allow(player, key): boolean`, `clear(player)`.

**Main (Script) — ServerScriptService.Main [M1]**
- Purpose: boot and lifecycle.
- Startup, in order:
  1. Assert `Balance` and `Content` load.
  2. Register collision groups idempotently (`IsCollisionGroupRegistered`): `Ships` and `Gangplanks`, with `CollisionGroupSetCollidable("Ships","Gangplanks",false)`.
  3. Create `Workspace.Ships` if it is missing.
  4. Set the `ReplicatedStorage` attribute `ServerMode = Balance.World.DefaultServerMode`.
  5. Assert that the three M1 remotes exist.
  6. `init()` the services in order: ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService.
- `PlayerAdded`: `ShipRegistry.spawnFor`, `CourseService.reset`, `TutorialService.start`. After connecting, iterate `Players:GetPlayers()` for anyone already in.
- `PlayerRemoving`: `RateLimiter.clear`, then every service's `clear(player)`, then `ShipRegistry.despawn`.

**ShipRegistry (ModuleScript) [M1]**
- Purpose: one ship per player, at a berth.
- `spawnFor(player)`:
  1. Take the lowest free `BerthIndex` among `Berth`-tagged bollards. If none is free, send `Ui_Notify(HarborFull)` and return.
  2. Clone `ServerStorage.ShipTemplates.Sloop` as `Ship_<UserId>`.
  3. Tag it `Ship` and set attributes (Tags table).
  4. Put the owner's `DisplayName` on `NamePlate.SurfaceGui.NameLabel`.
  5. Set `CollisionGroup = "Ships"` on every BasePart.
  6. `HullBody.CustomPhysicalProperties = PhysicalProperties.new(Balance.Ship.HullDensity, 0.5, 0, 1, 1)`. Set `Massless = true` on every other part except `HullRoot`.
  7. `PivotTo(BerthN.ShipPivot.CFrame)`.
  8. Parent to `Workspace.Ships`.
  9. `ModelStreamingMode = PersistentPerPlayer`, then `AddPersistentPlayer(owner)`.
  10. Unanchor all parts, then `HullRoot:SetNetworkOwner(nil)`.
  11. `ShipController.attach(ship, 0)`, `BoardingService.bindShip(ship)`, `HelmService.bindShip(ship)`.
- Also: `despawn(player)` (destroy, free berth), `getShip(player)`, `getShipById(id)`, `getShipFromPart(part)` (walks ancestors to a `Ship`-tagged model), `getOwner(ship)`, `berthPivot(index)`.
- Depends on: Balance, CollectionService.

**ShipController (ModuleScript) [M1]**
- Purpose: authoritative motion, answering risks a, b and d.
- Movement model decision: one unanchored, server-owned assembly (`HullRoot`, `RootPriority = 127`; every other part welded to it with WeldConstraints in the template). `attach()` creates three constraints on `HullRoot.DriveAttachment`:
  - `Drive` (LinearVelocity): `VelocityConstraintMode = Plane`, `RelativeTo = World`, `PrimaryTangentAxis = (1,0,0)`, `SecondaryTangentAxis = (0,0,1)`, `MaxForce = Ship.DriveMaxForce`. Horizontal only.
  - `SeaHold` (AlignPosition): `Mode = OneAttachment`, `ForceLimitMode = PerAxis`, `MaxAxesForce = (0, Ship.HoldForceY, 0)`, `Position.Y = World.SeaLevelY + Ship.RideHeight`, `Responsiveness = Ship.HoldResponsiveness`. Vertical only.
  - `Attitude` (AlignOrientation): `Mode = OneAttachment`, `MaxTorque = Ship.AttitudeMaxTorque`, `Responsiveness = Ship.AttitudeResponsiveness`.
- Per-ship state: `sailNotch 0..(#SailSpeeds-1)`, `rudderNotch -RudderNotchMax..+RudderNotchMax`, `anchorDown` (true at spawn), `anchorBusyUntil`, `speed`, `heading` (radians), `emptySince`.
- Each `Heartbeat(dt)`, per ship:
  1. `target = anchorDown and 0 or Ship.SailSpeeds[sailNotch+1]`. Force `target = 0` if `Ship.StopWhenEmpty` and `BoardingService.countAboard(ship) == 0` for longer than `Ship.EmptyGraceSeconds`.
  2. Move `speed` toward `target` at `Ship.Acceleration`. When slowing, use `Ship.Deceleration`, or `Anchor.Deceleration` while anchored.
  3. `turn = rad(Ship.MaxTurnDegPerSec) * rudderNotch/RudderNotchMax * clamp(speed / Ship.SailSpeeds[#SailSpeeds], Ship.MinTurnFactor, 1)`. Set `turn = 0` while anchored. Add `heading += turn*dt`.
  4. Out of bounds (the HullRoot position is outside `World.HarborBounds`): override `turn` toward the bearing to (0,0,0) at the maximum rate, and cap speed at `World.OutOfBoundsMaxSpeed`.
  5. `Drive.PlaneVelocity = Vector2.new(sin h * speed, -cos h * speed)`.
  6. `Attitude.CFrame = CFrame.Angles(0, -h, 0) * CFrame.Angles(pitch, 0, roll)`, where:
     - `roll = rad(RollAmplitudeDeg) * sin(2πt/RockPeriodSeconds) - rad(BankPerTurnDeg) * turn/maxTurn`
     - `pitch = rad(PitchAmplitudeDeg) * cos(2πt/RockPeriodSeconds)`
  7. Publish the attributes `Speed` and `HeadingDeg` at `Ship.AttributeHz`, not every frame.
- Buoyancy decision: the ocean is Terrain water (players must swim). Terrain buoyancy on the hull is not relied on. It is overpowered by `SeaHold`, whose Y force limit (5e6) is about 3x the assembly weight. It is lowered further by `HullDensity 0.5`, which floats near the waterline on its own. No part of the ship has an interior below the waterline, because Terrain water cannot be kept out of a moving hull. That is why the M4 hold is an open deck rack. No gameplay waves: `WaterWaveSize 0.1` is visual only.
- `applyCommand(ship, index)`:
  - `SailUp`/`SailDown`: ±1 notch, clamped.
  - `RudderLeft`/`RudderRight`: ±1, clamped.
  - `RudderCenter`: 0.
  - `AnchorToggle`: dropping is instant (`anchorDown = true`). Raising sets `anchorBusyUntil = now + Anchor.RaiseSeconds`, then `anchorDown = false`.
- It writes the attributes `SailNotch`, `RudderNotch` and `AnchorDown`.
- `setNetworkOwnerCheck(ship)` re-asserts `SetNetworkOwner(nil)`. HelmService calls it after every `Sit`, because a seated occupant normally takes ownership. `SetNetworkOwner(nil)` also turns auto-ownership off.
- Depends on: Balance, ShipMath, BoardingService (`countAboard`).
- Pre-designed fallback if the M1 deck test fails: `Ship.MotionMode = "Kinematic"`. The hull is anchored, the server `PivotTo`s it every Heartbeat from the same state, and DeckFollow switches to `"Delta"`. This is a contained TYPE C swap of ShipController and DeckFollow only. It is not built in M1 (see Risk Areas).

**BoardingService (ModuleScript) [M1]**
- Purpose: who is aboard, getting aboard, and getting back.
- `isAboard(player, ship)`: true if `Humanoid.SeatPart` is a descendant of the ship, or the root is inside `ShipMath.inBox(ship.AboardVolume, root.Position)`.
- At `Boarding.AboardCheckHz` it writes player attributes:
  - `AboardShipId`: the ship's `ShipId`, or "".
  - `InWater`: root Y is below `World.SeaLevelY + Tutorial.OverboardY` and the player is not aboard.
  - `InWaterSeconds`.
- `countAboard(ship)`: M1 counts the owner only. From M5 it counts the crew.
- `boardTo(player, ship)`: `character:PivotTo(ship.HullRoot.BoardPoint.WorldCFrame)`.
- Server triggers:
  - `Berth.Bollard.BoardPrompt.Triggered` → `boardTo`, if the berth's ship owner is this player and the ship's HullRoot is within `Boarding.MooredMaxDistance` of that berth's `ShipPivot`.
  - `LadderPort` and `LadderStarboard` `ClimbPrompt.Triggered` → `boardTo`, if the owner is this player (M1; M5 opens this to anyone at sea) and the root Y is below the deck's world Y (`HullRoot.Position.Y + 5`).
- `Ship_ReturnRequest` handler: see Data Flow.
- Depends on: ShipRegistry, ShipMath, RateLimiter.

**HelmService (ModuleScript) [M1]**
- Purpose: the helm, answering risk c.
- `HelmPedestal.HelmPrompt.Triggered` checks, in order:
  1. The player owns the ship (M1; crew from M5).
  2. `HelmSeat.Occupant == nil`.
  3. The Humanoid is alive and has no `SeatPart`.
  4. The player carries no cargo (M4).
- Then:
  - `HelmSeat:Sit(humanoid)`. `HelmSeat.CanTouch = false`, so touching the seat never sits anyone.
  - Set ship `Helmsman = UserId` and player `AtHelm = true`.
  - Call `ShipController.setNetworkOwnerCheck`.
- `HelmSeat:GetPropertyChangedSignal("Occupant")` clears both attributes. Space, the mobile jump button or `LeaveHelm` all end up here.
- `Helm_Command` handler: see Data Flow. `LeaveHelm` destroys `HelmSeat.SeatWeld`.
- Sail and rudder notches persist after leaving, so the ship keeps sailing while you walk the deck.

**CourseService (ModuleScript) [M1]**
- Purpose: the buoy course.
- `init()` collects `CourseGate`-tagged triggers sorted by `GateIndex` and warns if the count differs from `#Content.CourseGates`.
- At `Course.CheckHz`, per ship:
  - `owner`, `next = owner.CourseGate + 1`.
  - If `ShipMath.inBox(gate[next], HullRoot.Position)` and `BoardingService.isAboard(owner, ship)`:
    - set `CourseGate = next` and send `Ui_Notify(GatePassed, next)`;
    - if `IsFinish`: set `CourseComplete = true` and `CourseTimeSeconds = now - courseStart`.
  - Write ship attributes `NextGateIndex`, `NextGateBearingDeg` and `NextGateRelDeg` (relative to `HeadingDeg`) for the HUD and the computer-player.
- `courseStart` is set the first time `AnchorDown` turns false.
- `reset(player)`.
- The course credits a player only when the hull is in the trigger AND that player is aboard: this is the M1 proof.

**TutorialService (ModuleScript) [M1]**
- Purpose: the 8 steps in `Content.TutorialSteps`, polled at `Tutorial.CheckHz`.
- It writes `TutorialStep` (1..9) and `TutorialComplete`.
- Checks, by step:
  1. `Board`: `isAboard(own ship)`.
  2. `TakeHelm`: `AtHelm`.
  3. `SetSail`: `not AnchorDown and SailNotch >= 1`.
  4. `Gate1`: `CourseGate >= 1`.
  5. `WalkUnderWay`: not at the helm, aboard, ship `Speed >= Tutorial.WalkMinSpeed`, and the summed horizontal change of `HullRoot.CFrame:PointToObjectSpace(root.Position)` between polls reaches `Tutorial.WalkDistanceStuds`. The sum resets when the player is not aboard.
  6. `DropAnchor`: `AnchorDown and Speed < Tutorial.AnchoredMaxSpeed`.
  7. `Overboard`: a `wasOverboard` flag is set while `InWater`. The step completes when the player is aboard again.
  8. `Finish`: `CourseComplete`.
- Sends `Ui_Notify(StepDone)` on each step.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
- Wires the UI Brief.
- HelmPanel is visible while `AtHelm`. While at the helm it binds `ContextActionService` with High priority and sinks the input: W=SailUp, S=SailDown, A=RudderLeft, D=RudderRight, C=RudderCenter, R=AnchorToggle. It unbinds when you leave the helm.
- Each button fires `Helm_Command:FireServer(index)`.
- `ActionButton` follows `ProximityPromptService.PromptShown/PromptHidden` (nearest shown prompt). Its text is `prompt.ActionText`. `Activated` calls `prompt:InputHoldBegin()`, then `InputHoldEnd()` after `HoldDuration + Ui.ActionHoldPad`.
- `ReturnButton` is visible when `InWaterSeconds >= Boarding.ReturnInWaterSeconds`, or when not aboard and farther than `Boarding.ReturnMinDistance` from your ship. It fires `Ship_ReturnRequest:FireServer()`.
- Locally disables prompts on berths and ships you do not own (`prompt.Enabled = false` on the client only).
- Also drives the tutorial panel, the compass (own ship attributes), `Ui_Notify` toasts (after checking the index range), and the `OwnShipMarker` BillboardGui on your ship's `MastFlag`.

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
- Deck decision (risk a): the engine's moving-platform support carries walking characters, including floor velocity and rotation. DeckFollow adds `IdleLock` to stop slow slide while standing still. That is the failure players notice most.
- On each `RunService.PreSimulation`, if `Deck.FollowMode == "IdleLock"`, the Humanoid is alive, `SeatPart == nil` and `FloorMaterial ~= Air`, it raycasts down `Deck.GroundRayLength` (excluding the character). If the hit's ancestor model is tagged `Ship`, let `deck = HullRoot`. Then:
  - If `MoveDirection.Magnitude < Deck.IdleMoveThreshold`:
    - if the stored lock is on this ship: `expected = deck.CFrame * stored`. If the drift is above `DriftToleranceStuds` and below `MaxSnapStuds`, set `root.CFrame = expected` and `root.AssemblyLinearVelocity = deck.AssemblyLinearVelocity`.
    - otherwise store `deck.CFrame:ToObjectSpace(root.CFrame)`.
  - If the player is moving, clear the stored lock.
- `"Engine"` turns the assist off for A/B testing.

**ShipVisuals (LocalScript) — StarterPlayer.StarterPlayerScripts.ShipVisuals [M1]**
- Streaming-safe: uses `CollectionService` added/removed signals on the `Ship` and `Buoy` tags.
- `SailNotch` 0/1/2 shows only `SailFurled`/`SailHalf`/`SailFull` (Transparency toggle; the sail parts are Massless and non-colliding).
- `AnchorDown` swaps `AnchorRaised` with `AnchorDropped` + `AnchorRope`.
- `HullRoot.Wake` ParticleEmitter rate is `Speed * Ui.WakePerStud`.
- Buoys bob locally with `PivotTo` (sine, `Ui.BuoyBobStuds`).
- Gate lamp colours follow the local player's `CourseGate`: next gate amber #FFB43B, passed green #38D16A, others white.
- The lighthouse lamp rotates.

**Later scripts (specified for TYPE C; not built in M1)**

M2, fight:
- **ProjectileService**: server-stepped balls. Per step it raycasts `pos + vel*dt` with gravity, excludes every character, and caps balls at `Cannon.MaxBallsInFlight`. A hit on a `Ship` part goes to `HullService.hit`.
- **CannonService**: each cannon has a `CannonSeat` (Seat, CanTouch false) and a `CannonPrompt` "Man cannon". It handles `Cannon_Command` (Aim ±, Load, Fire). Yaw and pitch are clamped from Balance, reload comes from the `CannonTypes` row, and the muzzle velocity is computed on the server.
- **HullService**:
  - `HullHealth` (starts at `Hull.MaxHealth`). Each `Hull.HoleThresholdDamage` of damage opens a hole at the nearest free `HoleSlot` Attachment (6 per ship). The hole is a `HolePatch` part with a `RepairPrompt`.
  - `WaterLevel` rises by `Hull.WaterPerHolePerSecond` per hole and lowers `SeaHold` by `WaterLevel * Hull.SinkDepthAtFull`.
  - `BailPrompt` on the `BailHatch` part lowers `WaterLevel` by `Hull.BailAmount`.
  - At `WaterLevel >= 1`: `Sinking` state. The target Y slides down over `Sink.Seconds`, occupants are unseated to swim, and M4 cargo becomes floating loot. The ship respawns at its berth after `Sink.RespawnSeconds`.
  - No damage inside `SafeZone` boxes (M5).
- **AiShipService**: one `AiShip`-tagged Sloop driven by ShipController through server intents along `Content.AiRoutes` waypoints (`Ai.ThinkHz`). It fires when the player's ship is within `Ai.FireRange` and inside the cannon arc. When it sinks, the player attribute `ShipsSunk` goes up by 1.

M3, customize:
- **PlayerData**: the Player Data section below. Lazy store in a `pcall`, in-memory fallback in Studio, `UpdateAsync` session lock, `BindToClose`.
- **LoadoutService** `apply(ship, loadout)`:
  - hull stripe colour from `HullPaints`
  - `SailFull`/`SailHalf`/`SailFurled` colour from `SailPatterns`
  - figurehead swap by cloning `ServerStorage.ShipParts.Figureheads.<Id>` onto the `Figurehead` weld
  - `MastFlag` colour from `Flags`
  - `CannonType` attribute on each cannon from `CannonTypes`
- **ShipwrightService**: the `Shipwright_Equip`/`Buy` handlers. `ShipwrightPrompt` at the hut counter sets the player attribute `ShipwrightOpen`, which clears beyond `Shipwright.MaxDistance`.

M4, treasure:
- **CargoService**:
  - It holds `_carried[player]`, `_shipCargo[ship]` (a list of CargoItem) and `_floating` (a list of FloatingLoot). A CargoItem is `{ uid, typeId, value, originUserId, stolen }`, and each one has exactly one holder.
  - `PickupPrompt` (hold `Cargo.PickupHoldSeconds`) → carry. The chest is welded to `RightHand`, walk speed × `Cargo.CarrySpeedFactor`, and helm and ladder prompts are refused while carrying.
  - `HoldHatch.StowPrompt` → the ship's rack, capped at `Cargo.MaxSlots`.
  - `Cargo_Drop`, a splash hit or a sinking turns the item into floating loot: an anchored chest at sea level with a bobbing beacon and its own PickupPrompt, removed after `Cargo.FloatingLootLifetimeSeconds`.
  - When the owner leaves, the ship's cargo becomes floating loot.
- **TreasureSpawner**: fills the `ChestSpawn` points from weighted `TreasureTypes` rows (free finds, `Treasure.MaxActive`).
- **BankService**:
  - `HoldHatch.BankPrompt` works only if the HullRoot is inside a `BankZone` box, the ship is anchored, and the player is the owner or crew.
  - One `PlayerData.update` adds the doubloons and stats, then the rack clears.
  - The value paid for an item is `value * tide multiplier * (stolen and lowTarget and Steal.LowTargetPayoutFactor or 1)`.
  - This is the only doubloon writer (M6 shop spends go through `PlayerData.update` too).

M5, open sea:
- **MatchmakingService**:
  - In a reserved server (`game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0`) the mode is `Harbor`. In a public server it is `OpenSea`. In Studio it is `Dev.StudioServerMode`.
  - Public server + not graduated → a custom loading screen, then `ReserveServer` + `TeleportAsync` with `ReservedServerAccessCode` into a solo harbor.
  - `Voyage_Request(1)` from the harbor → `TeleportAsync` to public servers with the crew. `Voyage_Request(2)` → back to a reserved harbor.
  - Save and release the lock before every teleport.
- **CrewService**: crews up to `Crew.MaxSize`. The captain is the ship owner. Crew members do not spawn their own ship, and bank payouts are split evenly.
- **StealService**: every rule in the Monetization-independent Steal Rules below.
- **CrewSplash**: part of StealService. A carrier hit by a splash drops their cargo.

M6:
- **ShopService**: doubloon purchases of `ShopItems` rows.
- **ReceiptService**: the single `MarketplaceService.ProcessReceipt`, with the ledger in `profile.receipts`. Grants cosmetics only.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Helm_Command [M1] | RemoteEvent | client -> server | `commandIndex: number` (into `Content.HelmCommands`, 1-7) | 1) `RateLimiter.allow(player,"Helm_Command")` 2) `typeof == "number"`, integer, not NaN 3) `1..#Content.HelmCommands` 4) Humanoid alive; `ship = ShipRegistry.getShipFromPart(humanoid.SeatPart)` exists 5) state: `HelmSeat.Occupant == humanoid` and ship `Helmsman == player.UserId`; SailUp only below the max notch, SailDown only above 0, rudder within ±RudderNotchMax, AnchorToggle ignored while `anchorBusyUntil > now`; not `Sinking` [M2]. Silent on failure | `ShipController.applyCommand` or `LeaveHelm` (destroy SeatWeld) |
| Ship_ReturnRequest [M1] | RemoteEvent | client -> server | none (extra arguments ignored) | 1) rate limit 2) per-player `Boarding.ReturnCooldownSeconds` 3) own ship exists; character and root alive 4) not aboard own ship AND (`InWaterSeconds >= ReturnInWaterSeconds` OR distance to HullRoot `> ReturnMinDistance`); ship not `Sinking` [M2]; not carrying cargo [M4] | `BoardingService.boardTo(player, ship)` |
| Ui_Notify [M1] | RemoteEvent | server -> client | server sends `messageIndex: number, arg: number?` | no OnServerEvent handler exists; the client range-checks the index | toast |
| Cannon_Command [M2] | RemoteEvent | client -> server | `commandIndex` (into `Content.CannonCommands`: AimLeft, AimRight, AimUp, AimDown, Load, Fire) | rate limit; integer in range; player seated in a `CannonSeat` of a ship they own or crew; Load only when unloaded; Fire only when loaded and reload elapsed (`CannonTypes` row); aim clamped to `Cannon.YawLimitDeg`, `PitchMinDeg..PitchMaxDeg`; not in a SafeZone [M5]; not a Protected shooter against players [M5] | ProjectileService.spawn(server muzzle CFrame, row speed) |
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex, optionIndex` | rate limit; both integers; slot `1..#LoadoutSlots`; option `1..#rows of that slot`; option Id owned; `ShipwrightOpen == true`; ServerMode Harbor or inside a SafeZone | profile.loadout update (PlayerData.update); LoadoutService.apply |
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | as Equip, plus: not owned; row `priceDoubloons > 0`; `doubloons >= price` inside the same UpdateAsync | deduct and add to owned, in one update |
| Cargo_Drop [M4] | RemoteEvent | client -> server | none | rate limit; player carries an item | item becomes floating loot at the server-computed character position |
| Voyage_Request [M5] | RemoteEvent | client -> server | `destinationIndex` (1 OpenSea, 2 Harbor) | rate limit; integer in range; OpenSea requires `graduated`; caller is the captain or solo; not carrying; ship not Sinking; cooldown | save + unlock, then TeleportAsync of the crew |
| Crew_Invite [M5] | RemoteEvent | client -> server | `targetUserId` (picked from a player list) | rate limit; integer; target is in this server, not self, not in a crew; caller is captain; crew below `Crew.MaxSize`; `Crew.InviteCooldownSeconds` | pending invite with TTL; Ui_Notify to target |
| Crew_Respond [M5] | RemoteEvent | client -> server | `accept: boolean` | rate limit; boolean; a pending, unexpired invite exists | join the crew or clear the invite |
| Crew_Splash [M5] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea and not in a SafeZone; the server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing | target knocked back at `Splash.KnockbackSpeed` (no damage); if carrying, the item drops |
| Shop_Buy [M6] | RemoteEvent | client -> server | `itemIndex` (into `ShopItems`) | rate limit; integer in range; row is doubloon-priced; not owned; enough doubloons inside UpdateAsync | grant cosmetic Id |

Server-side prompts (no remote; the engine enforces `MaxActivationDistance`):
- M1: `HelmPrompt`, `BoardPrompt`, `ClimbPrompt`
- M2: `CannonPrompt`, `RepairPrompt`, `BailPrompt`
- M3: `ShipwrightPrompt`
- M4: `PickupPrompt`, `StowPrompt`, `BankPrompt`
- M5: `StealPrompt`

Each Triggered handler runs the same shape: rate limit, ownership or crew, state.

Robux purchases (M6): the client calls only `PromptProductPurchase`. Grants happen in ReceiptService's `ProcessReceipt`. Nothing runs on `PromptPurchaseFinished`.

Server -> client pushes: `Ui_Notify` on gate passed, step done, harbor full and anchor raising. Everything else replicates as attributes: ship attributes, and the player attributes `AboardShipId`, `InWater`, `InWaterSeconds`, `AtHelm`, `TutorialStep`, `TutorialComplete`, `CourseGate`, `CourseComplete`, `CourseTimeSeconds`. Later: `Doubloons` [M4], `ShipsSunk` [M2], `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].

**Steal rules [M5]** (StealService, all server-side):
- **Where stealing is possible:** OpenSea mode only. The target ship's HullRoot and the thief must be outside every `SafeZone`. The target is not Protected and has not passed `ShieldUntil`, and the thief is not in the victim's crew.
- **Grab:** `StealPrompt` on the victim's `CargoRack` (hold `Steal.GrabHoldSeconds`) moves the top CargoItem from the victim's `_shipCargo` to `_carried[thief]` (same object, one holder). The victim's crew gets `Ui_Notify(Raided)`, and the thief's ship becomes `RevengeTargetShipId` for them for `Steal.RevengeMarkerSeconds`.
- **Drop:** a splash or a cannon hit on the carrier's ship makes it float.
- **Stow by a different crew:** the item is marked `stolen`. The origin owner, if still in the server, gets a salvage bank write of `floor(value * Steal.SalvageShare)` to their own profile, made by this server (additive only). Their shield starts (`ShieldUntil = now + Steal.ShieldSeconds`).
- **Low-renown victim:** if the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's, the bank payout is multiplied by `Steal.LowTargetPayoutFactor`.
- **Never stealable:** ships, slots, cosmetics, Robux items, doubloons, progression. None of them are cargo.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default [M1] | number | 0.2 | RateLimiter | fallback gap |
| RemoteCooldowns.Helm_Command [M1] | number | 0.15 | RateLimiter | about 6 button presses a second |
| RemoteCooldowns.Ship_ReturnRequest [M1] | number | 1.0 | RateLimiter | spam guard (real cooldown below) |
| World.SeaLevelY [M1] | number | 0 | ShipController, BoardingService, TutorialService | Terrain water surface |
| World.DefaultServerMode [M1] | string | "Harbor" | Main | M1 is always the harbor |
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360} | ShipController | solo sailing area, inside the water fill |
| World.OutOfBoundsMaxSpeed [M1] | number | 12 | ShipController | the sea gently turns you back |
| Ship.SailSpeeds [M1] | {number} | {0, 12, 22} | ShipController, HUD | notches 0/half/full, studs/s |
| Ship.Acceleration [M1] | number | 3 | ShipController | studs/s², about 7 s to full |
| Ship.Deceleration [M1] | number | 4 | ShipController | coasting stop |
| Ship.MaxTurnDegPerSec [M1] | number | 10 | ShipController | radius about 69 studs at half sail |
| Ship.RudderNotchMax [M1] | number | 2 | ShipController, HelmService, HUD | rudder -2..+2 |
| Ship.MinTurnFactor [M1] | number | 0.3 | ShipController | a stopped ship can still turn slowly |
| Ship.RideHeight [M1] | number | 0 | ShipController | HullRoot sits at the waterline |
| Ship.HoldForceY [M1] | number | 5000000 | ShipController | about 3x the weight; beats buoyancy |
| Ship.HoldResponsiveness [M1] | number | 20 | ShipController | firm sea-level hold |
| Ship.DriveMaxForce [M1] | number | 1000000 | ShipController | reaches the target speed without overshoot |
| Ship.AttitudeMaxTorque [M1] | number | 100000000 | ShipController | keeps the deck level under characters |
| Ship.AttitudeResponsiveness [M1] | number | 12 | ShipController | smooth heading |
| Ship.RollAmplitudeDeg [M1] | number | 1.0 | ShipController | life without tipping walkers |
| Ship.PitchAmplitudeDeg [M1] | number | 0.5 | ShipController | as above |
| Ship.RockPeriodSeconds [M1] | number | 8 | ShipController | slow swell |
| Ship.BankPerTurnDeg [M1] | number | 3 | ShipController | lean into turns |
| Ship.HullDensity [M1] | number | 0.5 | ShipRegistry | floats near the waterline naturally |
| Ship.StopWhenEmpty [M1] | boolean | true | ShipController | no runaway ships; kid-friendly |
| Ship.EmptyGraceSeconds [M1] | number | 5 | ShipController | jumping off doesn't stop the ship at once |
| Ship.AttributeHz [M1] | number | 5 | ShipController, CourseService | limits replication traffic |
| Ship.MotionMode [M1] | string | "Dynamic" | ShipController | "Kinematic" is the pre-designed fallback (not built) |
| Anchor.RaiseSeconds [M1] | number | 2 | ShipController | a small beat of effort |
| Anchor.Deceleration [M1] | number | 8 | ShipController | an anchor stops fast |
| Deck.FollowMode [M1] | string | "IdleLock" | DeckFollow | "Engine" turns the assist off |
| Deck.DriftToleranceStuds [M1] | number | 0.05 | DeckFollow | ignore noise |
| Deck.MaxSnapStuds [M1] | number | 3 | DeckFollow | never teleport far |
| Deck.GroundRayLength [M1] | number | 8 | DeckFollow | root to deck |
| Deck.IdleMoveThreshold [M1] | number | 0.1 | DeckFollow | idle vs walking |
| Helm.PromptMaxDistance [M1] | number | 10 | HelmService (sets the prompt) | reach |
| Boarding.BoardPromptMaxDistance [M1] | number | 10 | BoardingService | reach |
| Boarding.MooredMaxDistance [M1] | number | 30 | BoardingService | BoardPrompt only while the ship is at its berth |
| Boarding.ClimbPromptHoldSeconds [M1] | number | 0.3 | BoardingService | deliberate, not accidental |
| Boarding.ClimbPromptMaxDistance [M1] | number | 8 | BoardingService | reach from the water |
| Boarding.ReturnCooldownSeconds [M1] | number | 20 | BoardingService | a rescue, not free travel |
| Boarding.ReturnMinDistance [M1] | number | 60 | BoardingService, HUD | button only when truly stranded |
| Boarding.ReturnInWaterSeconds [M1] | number | 15 | BoardingService, HUD | or when swimming long |
| Boarding.AboardCheckHz [M1] | number | 10 | BoardingService | aboard attribute freshness |
| Course.CheckHz [M1] | number | 10 | CourseService | a gate is 16 deep; at 22 studs/s the hull spends 0.7 s inside |
| Tutorial.CheckHz [M1] | number | 4 | TutorialService | cheap |
| Tutorial.WalkMinSpeed [M1] | number | 8 | TutorialService | "while under way" |
| Tutorial.WalkDistanceStuds [M1] | number | 20 | TutorialService | proves real deck walking |
| Tutorial.OverboardY [M1] | number | -1 | BoardingService, TutorialService | root below the water surface |
| Tutorial.AnchoredMaxSpeed [M1] | number | 1 | TutorialService | "stopped" |
| Ui.ToastSeconds [M1] | number | 3 | HudController | |
| Ui.ActionHoldPad [M1] | number | 0.05 | HudController | the hold completes cleanly |
| Ui.WakePerStud [M1] | number | 2 | ShipVisuals | wake intensity |
| Ui.BuoyBobStuds [M1] | number | 0.4 | ShipVisuals | ambient life |
| RemoteCooldowns.Cannon_Command [M2] | number | 0.15 | RateLimiter | |
| Cannon.YawLimitDeg / PitchMinDeg / PitchMaxDeg / AimStepDeg [M2] | number | 30 / -5 / 20 / 3 | CannonService | broadside arc |
| Cannon.LoadSeconds / MaxBallsInFlight / BallMaxLifeSeconds [M2] | number | 1.5 / 24 / 6 | CannonService, ProjectileService | pacing, caps |
| Hull.MaxHealth / HoleThresholdDamage / HolesMax [M2] | number | 100 / 15 / 6 | HullService | about 5 hits to sink an unrepaired ship |
| Hull.WaterPerHolePerSecond / BailAmount / SinkDepthAtFull / RepairHealth [M2] | number | 0.01 / 0.08 / 6 / 15 | HullService | about 17 s to sink with 6 holes; bailing buys time |
| Hull.RepairHoldSeconds / BailHoldSeconds [M2] | number | 1.5 / 1.0 | HullService | prompt holds |
| Sink.Seconds / Sink.RespawnSeconds [M2] | number | 8 / 20 | HullService | short loss, fast return |
| Ai.FireRange / FireArcDeg / Health / RespawnSeconds / ThinkHz [M2] | number | 180 / 25 / 60 / 45 / 2 | AiShipService | a beatable sparring partner |
| RemoteCooldowns.Shipwright_Equip [M3] | number | 0.3 | RateLimiter | |
| Shipwright.MaxDistance [M3] | number | 14 | ShipwrightService | UI is valid only at the counter |
| Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds [M3] | number | 3 / 1 / 120 / 300 / 10 | PlayerData | luau-notes pattern plus session lock |
| RemoteCooldowns.Shipwright_Buy / Cargo_Drop [M4] | number | 0.5 / 0.5 | RateLimiter | |
| Cargo.MaxSlots / CarrySpeedFactor / PickupHoldSeconds / StowHoldSeconds [M4] | number | 6 / 0.8 / 0.5 / 0.3 | CargoService | a visible, finite hold |
| Cargo.FloatingLootLifetimeSeconds / FloatingLootMax [M4] | number | 180 / 20 | CargoService | part caps |
| Treasure.MaxActive / RespawnSeconds [M4] | number | 6 / 90 | TreasureSpawner | |
| Bank.HoldSeconds [M4] | number | 1 | BankService | |
| Streak.MaxDays [M4] | number | 7 | BankService/PlayerData | D1 return |
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5] | number | 4 / 60 / 10 | CrewService | |
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds / RevengeMarkerSeconds [M5] | number | 2 / 0.25 / 300 / 180 | StealService | rage budget softeners |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little |
| Splash.Range / ConeDeg / CooldownSeconds / KnockbackSpeed [M5] | number | 10 / 60 / 4 / 20 | StealService | non-damaging "hit" |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService | first 3 open-sea voyages are safe; attacking or stealing ends protection |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingService | the open sea needs the tutorial plus one solo bank |
| Server.OpenSeaMaxShips [M5] | number | 8 | ShipRegistry | part budget |
| Dev.StudioServerMode [M5] | string | "Harbor" | MatchmakingService | Studio has no reserved servers |
| World.OpenSeaBounds [M5] | table | {MinX=-2000, MaxX=2000, MinZ=-3000, MaxZ=360} | ShipController | public map |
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
- `CourseGates` [M1], `{Index, Name, IsFinish}`: 1 Gate1, 2 Gate2, 3 Gate3, 4 FinishGate (true). Positions live in the world, never in config.
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown.
- `CannonCommands` [M2]: AimLeft, AimRight, AimUp, AimDown, Load, Fire.
- `AiRoutes` [M2]: `{Id="Sparring", Waypoints={(-300,0,-200),(-300,0,-500),(-150,0,-650),(-150,0,-300)}}`.
- `CannonTypes` [M3], sidegrades with DPS within ±15% at their preferred range:
  - Standard: damage 20, reload 4, speed 160
  - Long: 16, 5, 230 (range)
  - Swivel: 8, 1.6, 140 (short)
- `LoadoutSlots` [M3]: HullPaint, SailPattern, Figurehead, Flag, CannonType.
- `HullPaints` [M3]: HarborBlue #2E6FB5 (free), CoralRed #D9534F, KelpGreen #3E8E5E, SunGold #E0A526. Each row is `{Id, Color, PriceDoubloons}`; prices are 0 in M3 and set in M4.
- `SailPatterns` [M3]: Canvas #F2EBDD (free), Sky #BFE3F5, Sunset #F6B38A.
- `Figureheads` [M3]: Gull (free), Dolphin, Turtle.
- `Flags` [M3]: Crew #2E6FB5 (free), Star, Wave.
- `TreasureTypes` [M4]: Small value 50 weight 70, Captain 150 weight 25, Gilded 400 weight 5.
- `RenownTiers` [M4]: thresholds on `stats.valueBanked`: 0, 500, 2000, 6000, 15000.
- `DailyCharts` [M4]: rows of `{DayMod, IsleId, BonusTypeId}`.
- `TideEvents` [M4/M5]: `{Id="GoldenTide", Weekday=7, ChestMultiplier=1.5, FlagId="Star"}`, `{Id="ConvoyDay", Weekday=3, AiConvoy=true}`.
- `Voyages` [M5]: OpenSea, Harbor.
- `ShopItems` / `Products` [M6]: see Monetization.

## Player Data
- **Store:** `HoldFastPlayer_v1` (created in M3), key `u_<UserId>`, `UpdateAsync` only. M1 and M2 are session-only with no DataStore.
- **Schema v1:**
  - `SCHEMA_VERSION: number = 1`
  - `doubloons: number = 0`
  - `tutorialComplete: boolean = false`
  - `graduated: boolean = false`
  - `loadout = { hullPaint = "HarborBlue", sails = "Canvas", figurehead = "Gull", flag = "Crew", cannonType = "Standard" }`
  - `ownedCosmetics: {[string]: true} = {HarborBlue, Canvas, Gull, Crew}`
  - `ownedWeapons = {Standard = true}`
  - `stats = { voyagesBanked = 0, chestsBanked = 0, valueBanked = 0, timesRobbed = 0, robberies = 0, shipsSunk = 0, protectedVoyagesLeft = 3 }`
  - `loginDay: number = 0`, `loginStreak: number = 0`
  - `receipts: {[string]: number} = {}` (M6 ledger)
  - `_lock: {jobId: string, at: number}?`

  Every field through M6 exists in v1, so later milestones need no migration.
- **Hard rule:** unbanked cargo, carried items and floating loot never appear in any profile. BankService, ShipwrightService, ShopService and ReceiptService are the only writers. Every write adds to or spends from the writer's own session's profile. A salvage credit is an additive write to the victim's own profile, made by the server holding their session.
- **Migration:** none (new store). When M3 lands, the Game Master sets `gamemaster/foreman.json` `dataSchemaFile` to `src-mirror/ServerScriptService/Services/PlayerData.luau`.
- **Unsure:** no.

## Monetization (design only, M6)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| Hull paint (per row in ShopItems with `productKey`) | Developer product | if not in `receipts[purchaseId]`: add paint Id to `ownedCosmetics` and write the ledger in the same UpdateAsync | R$ TBD | none |
| Sail pattern (per row) | Developer product | same | R$ TBD | none |
| Figurehead (per row) | Developer product | same | R$ TBD | none |
| Flag bundle | Developer product | same | R$ TBD | none |
| Private server (friends' open sea) | Roblox private servers | engine. MatchmakingService treats `PrivateServerOwnerId ~= 0` as OpenSea | R$ TBD | none |

All prices are R$ TBD (pricing gate). There are no paid random items, no paid currency and no gameplay advantage for sale. Robux items are cosmetic and can never be stolen. Product ids must be real before M6 builds: content-lint C1 blocks id 0.

## World Layout
Ground plane: the sea surface is at Y=0 (`World.SeaLevelY`), and the pier and beach tops are at Y=4.

**Streaming:** on (`StreamingEnabled = true`, `StreamingMinRadius 256`, `StreamingTargetRadius 1024`), chosen now because M5's open sea needs it:
- Player ships use `PersistentPerPlayer`, persistent for their owner.
- Other ships are Atomic.
- Clients only use CollectionService signals and `WaitForChild`.

**Lighting (global, M1):**
- `ClockTime 14.5`, `Brightness 2.5`, `Ambient #6E7A87`, `OutdoorAmbient #9AAFC2`, `EnvironmentDiffuseScale 1`, `EnvironmentSpecularScale 0.6`, `GlobalShadows true`
- Atmosphere: `Density 0.28`, `Offset 0.15`, `Color #C9E3F2`, `Decay #7FA6C0`, `Glare 0.2`, `Haze 1.2`
- Terrain water: `WaterColor #1C7C8C`, `WaterTransparency 0.4`, `WaterReflectance 0.35`, `WaterWaveSize 0.1`, `WaterWaveSpeed 6`
- Palette: sand #E8D39A, rock #7D7F7A, grass #6FA84F, deck planks #A8743F, hull wood #6B3F22, rails #5A3A22, sails #F2EBDD, stripe #2E6FB5, buoy red #E8483B / white #F5F5F5, lamps #FFD27A.

**Terrain [M1]** (`Workspace.Terrain:FillBlock`, world-builder, in this order):
1. Water CFrame (0,-24,-250) Size (1200,48,1300): x -600..600, z -900..400, y -48..0.
2. Seabed Sand (0,-52,-250) Size (1200,8,1300).
3. Beach Sand (0,-8,320) Size (520,24,160): top Y=4, z 240..400.
4. WestArm Rock (-200,-4,160) Size (120,48,200): x -260..-140, z 60..260, top Y=20. Grass cap (-200,18,160) Size (100,4,160).
5. EastArm: the same, mirrored at x = +200.

The cove mouth is x -140..140 at z = 60.

### HarborCove [M1]  (Workspace.Map.HarborCove)
- **Position:** Vector3(0, 4, 180) center. **Dimensions:** 280x40x240 studs (arms to beach).
- **Floor / walls / accent:**
  - Pier: WoodPlanks #A8743F. Pilings: Wood #5A3A22.
  - Hut: WoodPlanks #C99A62 walls, Slate #4F6D8A roof.
  - Bollards: Metal #3A3F45. Lamps: Neon #FFD27A.
  - Beach and rocks: terrain.
- **Lighting:** 4 lamp PointLights (Range 20, Brightness 1.5, #FFD27A) at (-11,10.6,240), (11,10.6,240), (-11,10.6,124), (11,10.6,124). Lighthouse SpotLight (Range 60, Angle 30) at (180,38.5,80).
- **Part count:** ~53. **Meshes:** 2 generated (barrel, crate; low-poly, bright). **Assets:** none.
- **Connections:**
  - The beach joins the pier at z 240..243 (3-stud overlap, both tops at Y=4).
  - The cove mouth opens to BuoyCourse at z = 60 (280 wide, water).
  - Berth gangplanks lead onto ships (the Berth rows below).
- **Key objects:**
  - `PierDeck`: Part (24,1,123) at (0,3.5,181.5), top Y=4, z 120..243.
  - `Piling1-8`: cylinders 2 dia x 10 tall at x ±11, z 230/200/160/125, y -6..4.
  - `Berth1..4` (Model each), containing:
    - `ShipPivot`: Part 1x1x1, Transparency 1, CanCollide/CanQuery false, at y 0, Orientation (0,0,0), so the bow points north.
    - `Bollard`: cylinder 2x2x2, tag `Berth` and `Interactable`, child `BoardPrompt`: ActionText "Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
    - `Gangplank`: Part (7,0.6,8), top Y=5.0, CollisionGroup `Gangplanks`, tag `Gangplank`.
    - `BerthSign`: Part (0.4,3,4) with a SurfaceGui big numeral facing the pier centerline.

    | Berth | ShipPivot | Bollard | Gangplank | Sign |
    |---|---|---|---|---|
    | 1 | (-25,0,205) | (-10,5,197) | (-13.5,4.7,205) | (-11.5,6.5,213) |
    | 2 | (25,0,205) | (10,5,197) | (13.5,4.7,205) | (11.5,6.5,213) |
    | 3 | (-25,0,135) | (-10,5,127) | (-13.5,4.7,135) | (-11.5,6.5,143) |
    | 4 | (25,0,135) | (10,5,127) | (13.5,4.7,135) | (11.5,6.5,143) |

  - `LampPost1-4`: post (0.6,6,0.6) and lamp (1.2 cube), at the lighting positions above.
  - `HarbormasterHut` (M3 adds the shipwright inside): floor (16,1,12) at (-60,4.5,290); back wall (1,10,12) at (-68,10,290); north and south walls (16,10,1) at (-60,10,284)/(-60,10,296); 2 roof WedgeParts; counter (1,3,8) at (-55,6.5,290). The open east front is 12 wide.
  - `Lighthouse`: base cylinder 8x16 at (180,28,80), gallery (10,1,10) at y 36.5, `LighthouseLamp` Neon 3x3x3 at (180,38.5,80), roof at y 41.
  - `Decor`: 4 barrels and 4 crates at (±9..11, 5, 236..242) and around the hut. Keep a 6-stud clear circle around SpawnLocation.
- **Character:** a sunny toy harbor where the only obvious path is the pier toward your own ship.
- **Life:** ambient, the lighthouse lamp turns and lamps glow. Reactive, your berth's BoardPrompt and the arrow over your ship appear only for you.

### BuoyCourse [M1]  (Workspace.Map.BuoyCourse)
- **Position:** Vector3(0, 0, -300) center. **Dimensions:** 200x30x640 studs (z 20..-620).
- **Materials:** buoy floats SmoothPlastic #E8483B (left) and #F5F5F5 (right); lamps Neon (client-coloured); finish flags Fabric #2E6FB5.
- **Lighting:** none added (daylight). The lamps are Neon.
- **Part count:** ~22. **Meshes:** 0. **Assets:** none.
- **Connections:** the cove mouth at z = 60 (open water, 280 wide) to Gate1 at z = 0.
- **Key objects:** each of `Gate1`, `Gate2`, `Gate3` and `FinishGate` is a Model containing:
  - `BuoyLeft` and `BuoyRight` (Models, tag `Buoy`, attribute `GateIndex`). Each has `Float` (cylinder 4 dia x 6 tall, y -3..3) and `Lamp` (Neon ball 2, y 4).
  - `GateTrigger`: Part (100,30,16), Transparency 1, CanCollide/CanTouch false, CanQuery false, Anchored. Tags `CourseGate` (attributes `GateIndex`, `IsFinish`) plus `Checkpoint` (Gates 1-3) or `Goal` (FinishGate).

  | Gate | Center | Buoys at |
  |---|---|---|
  | Gate1 | (0,10,0) | x ±50 |
  | Gate2 | (-60,10,-200) | x -110 / -10 |
  | Gate3 | (40,10,-400) | x -10 / 90 |
  | FinishGate | (0,10,-600) | x ±50, plus `FlagLeft`/`FlagRight` poles (1,14,1) topped with flags |

  Buoys sit at the gate's z. The relative turns between gates are at most 27°, and the gates are 100 wide and 200 apart.
- **Character:** a friendly slalom out to sea.
- **Life:** ambient, the buoys bob. Reactive, the next gate's lamps glow amber and passed gates go green (per player, client-side).

### Ship template: Sloop [M1]  (ServerStorage.ShipTemplates.Sloop; runtime Workspace.Ships.Ship_<UserId>)
- **Position:** built by world-builder at pivot (300,0,0) in open water with everything Anchored, welded, then parented to `ServerStorage.ShipTemplates`.
- **Dimensions:** 20 (beam, x) x 47 (keel to flag) x 64 (length, z; bow at local -Z).
- **Frame:** local origin = HullRoot = waterline midship. The deck top is local Y=5 and the quarterdeck top Y=8.
- **Part count:** 42.
- **Meshes:** 3 generated: ship's wheel, anchor, gull figurehead.
- **Parts** (Size, local position; all CollisionGroup `Ships`):
  - `HullRoot`: (2,2,2) at (0,0,0), Transparency 1, CanCollide false. It holds Attachments `DriveAttachment` (0,0,0) and `BoardPoint` (0,8.5,0), plus the ParticleEmitter `Wake` (foam, Rate 0).
  - `HullBody`: (20,9,48) at (0,0.5,8), y -4..5. WoodPlanks #A8743F; its top is the main deck.
  - `BowPort`: WedgePart (9,10,16) at (-5,0.5,-24), Orientation (0,0,90). `BowStarboard`: (5,0.5,-24), Orientation (0,0,-90). Together they make the pointed bow: full at z -16, point at z -32. Verify the taper points -Z.
  - `Keel`: (1,2,60) at (0,-5,2). `HullStripePort` / `HullStripeStarboard`: (0.4,2,48) at (∓10.2,3,8), #2E6FB5 (paint slot M3).
  - `Quarterdeck`: (20,3,14) at (0,6.5,25). `QuarterdeckRamp`: WedgePart (8,3,6) at (0,6.5,15), rising toward +Z (8-wide walkway).
  - Rails (height 3):
    - `RailPortFore` (1,3,11) at (-9.5,6.5,-10.5); `RailPortAft` (1,3,13) at (-9.5,6.5,11.5); the starboard pair at x = +9.5. This leaves 10-wide gangway gaps at z -5..5 on both sides.
    - `RailBowPort` (1,3,18.9) at (-5,6.5,-24), Orientation (0,-32,0); `RailBowStarboard` at (5,6.5,-24), Orientation (0,32,0).
    - `QRailPort` / `QRailStarboard` (1,3,14) at (∓9.5,9.5,25); `QRailStern` (20,3,1) at (0,9.5,31.5); `QRailFrontPort` / `QRailFrontStarboard` (6,3,1) at (∓7,9.5,18.5).
  - `MainMast`: cylinder 36 long, 2 dia, vertical, at (0,23,-2). `MainYard`: cylinder 22 long, 1.2 dia, athwartship, at (0,38,-2.5).
  - Sails, all Fabric #F2EBDD, CanCollide/CanQuery false, Massless: `SailFull` (18,26,0.4) at (0,24.5,-3.2); `SailHalf` (18,13,0.4) at (0,31,-3.2), Transparency 1; `SailFurled` (18,1.6,1.6) at (0,37,-3.2).
  - `Bowsprit`: cylinder 14 long from (0,5.5,-30) to (0,9,-43). `Figurehead`: MeshPart about (3,4,4) at (0,4,-33). `MastFlag`: (4,2.5,0.2) at (0,42.5,-2).
  - `HelmPedestal`: (2,3,2) at (0,9.5,27), tags `Interactable` (InteractKind "Helm"). Child `HelmPrompt`: ActionText "Take helm", E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.
  - `HelmWheel`: MeshPart (4,4,0.6) at (0,11.5,26.2), facing -Z. `HelmSeat`: Seat (2,1,2) at (0,8.5,29.5), facing -Z, CanTouch false.
  - `RudderBlade`: (1,8,4) at (0,-1,34). `Capstan`: cylinder 3 dia x 2 tall, vertical, at (0,6,-12).
  - Anchor, all CanCollide/CanQuery false, Massless: `AnchorRaised` MeshPart at (-10.8,3,-18); `AnchorDropped` MeshPart at (-10.8,-10,-18), Transparency 1; `AnchorRope` cylinder 14 long, 0.4 dia, vertical, at (-10.8,-3,-18), Transparency 1.
  - `LadderPort` / `LadderStarboard`: TrussPart (2,12,2) at (∓11,0,0), tag `Interactable` (InteractKind "Climb"). Child `ClimbPrompt`: ActionText "Climb aboard", E, HoldDuration 0.3, MaxActivationDistance 8, RequiresLineOfSight false.
  - `SternLantern`: Neon (1.2,1.6,1.2) at (0,12,32) with PointLight Range 16. `BowLantern`: at (0,7,-30).
  - `NamePlate`: (8,1.6,0.3) at (0,3,32.2), SurfaceGui Face Back with `NameLabel`.
  - `AboardVolume`: (20,16,64) at (0,13,0), Transparency 1, CanCollide/CanTouch/CanQuery false, Massless.
- **Welds:** every part except HullRoot has a WeldConstraint named `RootWeld` to HullRoot. Template parts are stored Anchored; ShipRegistry unanchors them after `PivotTo`.
- **Connections:** the gangway gaps (10 wide) meet the berth gangplanks at local z 0. The ladders sit in the gangway gaps.
- **Character:** a chunky toy sloop, readable from 100 studs.
- **Life:** ambient, the rocking roll and the wake. Reactive, sails and anchor swap with your commands and the lanterns glow.

Later zones (layout fixed now; interiors belong to their TYPE C):
- **SparringWaters [M2]:** no parts. AI route in `Content.AiRoutes`, west of the course, x -300..-150, z -200..-650. The template gains 4 cannons: `CannonPort1/2` and `CannonStarboard1/2` at local (∓9,6.5,-6) and (∓9,6.5,6), each with a barrel MeshPart, a carriage, a `CannonSeat` and a `CannonPrompt`. It also gains 6 `HoleSlot` Attachments (local x ±10, y 1..3, z -12/4/20) and a `BailHatch` Part (4,0.4,4) at (0,5.2,10) with `BailPrompt`. That makes about +16 parts per ship. There is 1 generated cannon mesh.
- **HarborCove additions [M3]:** `ShipwrightCounter` with `ShipwrightPrompt` at (-55,6.5,290), `FigureheadDisplay` MeshParts. About +6 parts. 2 generated meshes (dolphin, turtle).
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, center (-380,4,-760)):
  - Terrain: Sand FillCylinder (-380,-22,-760) h48 r70, and a Grass cap at y 2..6 r50.
  - `LandingJetty` (8,1,30) at (-380,3.5,-680).
  - 8 `ChestSpawn` parts (2,1,2, Transparency 1) in a 30-stud ring at y 6.
  - 6 palm MeshParts (1 generated mesh), rocks.
  - About 40 parts.
  - The Harbor `BankZone` Part (Transparency 1, non-colliding, tags `BankZone` and `SafeZone`) is (100,40,160) at (0,10,170), covering the berths.
  - The template gains `HoldHatch` (4,0.4,4) at (0,5.2,-8) with Stow/Bank/Steal prompts, plus a `CargoRack` (16,2,3) at (0,6,-20) with 6 slot Attachments. About +2 parts. The chest mesh is generated.
- **OpenSea [M5]:** the water fill is enlarged to x -2000..2000, z -3000..400.
  - `OutpostEast` (1200,4,-1600) and `OutpostWest` (-1200,4,-2200): about 120 parts each, with dock, BankZone, SafeZone, shipwright stall.
  - `IsleNorth` (0,4,-2600) and `IsleEast` (900,4,-900): about 40 each.
  - HarborCove gains `Pier2` at x 80 with Berth5-8 (about 22 parts).
- **ShopStall [M6]:** HarborCove at (40,4,290), about 12 parts.

### SpawnLocation
`Workspace.Map.HarborCove.SpawnLocation` at Vector3(0, 4.5, 232), Size (6,1,6), `Neutral = true`, `Duration = 0`, **Orientation (0,0,0)**, so the default LookVector points -Z. The player faces north up the pier. Berths 1 and 2 are 27 studs ahead, left and right, and the owned ship carries the arrow marker. Verify `dot(spawn.CFrame.LookVector, (Berth1.ShipPivot.Position - spawn.Position).Unit) > 0.7`.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Berth [M1] | Part (Bollard) | HarborCove | 4 | BerthIndex: number = 1..4 | berth assignment, BoardPrompt | world-builder |
| Gangplank [M1] | Part | HarborCove | 4 | BerthIndex: number = 1..4 | collision-group check | world-builder |
| CourseGate [M1] | Part (GateTrigger) | BuoyCourse | 4 | GateIndex: number = 1..4; IsFinish: boolean = false (true on FinishGate) | gate boxes | world-builder |
| Checkpoint [M1] | Part (GateTrigger) | BuoyCourse | 3 (Gate1-3) | — | GameStateBridge markers() | world-builder |
| Goal [M1] | Part (FinishGate.GateTrigger) | BuoyCourse | 1 | — | markers() | world-builder |
| Buoy [M1] | Model | BuoyCourse | 8 | GateIndex: number | client bob and lamp colour | world-builder |
| Interactable [M1] | Part | HarborCove Bollards (4) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard) | 7 in Edit (+3 per spawned ship) | InteractKind: string = "Board" / "Helm" / "Climb" | markers(), playtester | world-builder |
| Ship [M1] | Model | Workspace.Ships (runtime) | 0 in Edit; 1 per player | OwnerUserId: number; ShipId: string = "Ship_<UserId>"; BerthIndex: number; SailNotch: number = 0; RudderNotch: number = 0; AnchorDown: boolean = true; Speed: number = 0; HeadingDeg: number = 0; Helmsman: number = 0; NextGateIndex: number = 1; NextGateBearingDeg: number; NextGateRelDeg: number | all ship lookups | ShipRegistry |
| AiShip [M2] | Model | Workspace.Ships | 1 | Route: string = "Sparring" | AI | AiShipService |
| ChestSpawn [M4] | Part | TreasureIsle | 8 | — | chest points | world-builder |
| BankZone [M4] | Part | HarborCove (+Outposts M5) | 1 (+2) | — | banking area | world-builder |
| SafeZone [M5] | Part | HarborCove, Outposts | 3 | — | no steal, no damage | world-builder |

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
      RudderGauge (1,0.25) at (0,0) with Pip-2..Pip2 (named PipL2, PipL1, PipC, PipR1, PipR2)
      RudderLeftButton (0.30,0.70) at (0,0.30)  RudderCenterButton (0.30,0.70) at (0.35,0.30)  RudderRightButton (0.30,0.70) at (0.70,0.30)
    AnchorButton     Pos (0.86,0.28) Size (0.12,0.13)
    LeaveHelmButton  Pos (0.86,0.44) Size (0.12,0.12)
  HudController   LocalScript
```
- **luau-scripter wires:** creates every instance above at these Scale sizes, sets the glyph text (▲▼ ◀ ● ▶ ⚓ ⤵), and handles visibility, attributes and remotes as in HudController.
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, colours from the palette, and one `UIAnimations` LocalScript (step-done pulse, gate-passed toast slide).
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the mobile thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **Text input:** there is no TextBox anywhere. M3 ShipwrightGui, M5 CrewGui (a player list) and M6 ShopGui are all pick-from-list.

## Signature Moments
1. **First sail.** Trigger: the first `SailNotch` 0 to 1. The furled bundle drops into a full sail, the wake foam starts and the speed readout climbs over about 4 s. After that the player knows the ship obeys the buttons. Built by ShipVisuals (scripter) and the sail parts (world-builder); ui-designer adds a HUD pulse.
2. **Buoy line.** Trigger: the hull enters the next GateTrigger while you are aboard. The lamps flip amber to green, a toast shows "Gate 2/4", and at the finish the flags pop with a ParticleEmitter burst at `FinishGate` (client, 2 s). The tutorial reaches 8/8. Built by CourseService (scripter), the buoys and flags (world-builder) and the toast animation (ui-designer).
3. **The raid [M5].** Trigger: a 2 s StealPrompt hold. The chest leaves the victim's rack and rides on the thief's shoulder with a glow, the victim sees a red revenge marker for 3 min, and a splash knocks the chest into the sea where it bobs with a beacon. Built by StealService and CargoService (scripter) and the chest mesh (world-builder).

## Build Order
**M1 "Sail" (this cycle)**

0. **Game Master:** prefer a fresh empty place. If the smoke place is reused, first delete `Workspace.Map.ClickRoom`, `ServerScriptService.ClickServer`, `ServerScriptService.Services` (smoke ClickService and RateLimiter), `ReplicatedStorage.Shared` (smoke Balance), `ReplicatedStorage.Remotes.Click_Request` and `StarterGui.ClickGui`. They survive in git (cycle-1 mirror). This avoids path collisions and an R1 gate finding.
1. **luau-scripter:** `Balance`, `Content` and `ShipMath` first; everything reads them. In parallel, **world-builder:** Lighting, Atmosphere, Terrain (the fill order above), and the collision groups `Ships`/`Gangplanks` registered in Edit and set non-colliding.
2. **world-builder:** HarborCove (pier, 4 Berth models with ShipPivot, Bollard + BoardPrompt, Gangplank, signs, lamps, hut shell, lighthouse, decor), SpawnLocation, BuoyCourse, all M1 tags. Generate 5 meshes: wheel, anchor, gull, barrel, crate.
3. **world-builder:** the Sloop at (300,0,0): 42 parts, prompts, attachments, Wake, RootWelds, all Anchored. Then parent it to `ServerStorage.ShipTemplates.Sloop` (PrimaryPart HullRoot).
4. **luau-scripter:** `ReplicatedStorage.Remotes` with the 3 M1 remotes; RateLimiter, then ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, Main.
5. **luau-scripter:** ShipHud structure and HudController, then DeckFollow and ShipVisuals.
6. **Cross-check:** each remote the client fires matches its handler's payload. `Ui_Notify` has no server handler. Tag counts match the Tags table.

**Later milestones (each a TYPE C)**
- **M2 "Fight"** (C-HYBRID): cannon parts on the template, ProjectileService, CannonService, HullService, AiShipService, CannonPanel UI. Proof: `ShipsSunk >= 1`.
- **M3 "Customize"** (C-HYBRID): PlayerData (schema v1), LoadoutService, ShipwrightService + ShipwrightGui, figurehead meshes. Proof: loadout persists across a rejoin.
- **M4 "Treasure"** (C-HYBRID): TreasureIsle, CargoService, TreasureSpawner, BankService, HoldHatch/CargoRack, prices on shipwright rows, Daily Chart, streak. Proof: `Doubloons > 0` after banking.
- **M5 "Open Sea"** (B-sized): MatchmakingService, CrewService, StealService, OpenSea zones, Pier2. Needs the universe (Aiden) and multi-client tests.
- **M6 "Cosmetics & economy"** (C-SYSTEMIC): ShopService and ReceiptService. Blocked on the pricing gate and real product ids.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| HarborCove [M1] | 53 | M1 build |
| BuoyCourse [M1] | 22 | M1 build |
| HarborCove additions [M3 6, M5 Pier2 22, M6 stall 12] | 40 | later |
| TreasureIsle [M4] | 40 | later |
| OpenSea outposts x2 + isles x2 [M5] | 320 | later |
| Player ships at peak (8 x 60: 42 base [M1] + 16 cannons/hatch [M2] + 2 hold [M4]) | 480 | Server.OpenSeaMaxShips = 8; the M1 harbor peaks at 4 x 42 = 168 |
| AI ships at peak (2 x 60) [M2/M5] | 120 | |
| Runtime loose objects (racks 48, floating loot 20, balls 24, hole patches 48) | 140 | capped by Balance |
| Reserve | 785 | |

Total 2000 of the 2000 budget; the reserve is 785. Hard limit 3000.

**M1 slice:** 75 parts in Workspace in Edit (the 42-part Sloop sits in ServerStorage). Runtime is 117 with one player and 243 at 4 berths. The M1 world-builder budget is 250.

## PLAY-TEST WALKTHROUGH
**Goal:** as a solo player, board your ship, sail it through all four buoy gates while aboard, walk the deck while under way, and climb back from the water.

**Proof:** player attribute `Players.<name>` `CourseComplete`, expected `true` within 5 seconds of the hull crossing `Workspace.Map.BuoyCourse.FinishGate.GateTrigger`. Read it with `execute_luau`, `datamodel_type: "Server"`:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
return string.format("CourseComplete=%s TutorialComplete=%s TutorialStep=%s CourseGate=%s",
	tostring(p:GetAttribute("CourseComplete")), tostring(p:GetAttribute("TutorialComplete")),
	tostring(p:GetAttribute("TutorialStep")), tostring(p:GetAttribute("CourseGate")))
```
Secondary evidence: `TutorialComplete == true`, `TutorialStep == 9`, `CourseGate == 4`. CourseService only sets `CourseComplete` while the player is aboard, so it cannot be earned from the pier.

Deck-local position (steps 6 and 8):
```lua
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
return tostring(ship.HullRoot.CFrame:PointToObjectSpace(root.Position)) .. " speed=" .. tostring(ship:GetAttribute("Speed")) .. " owner=" .. tostring(ship.HullRoot:GetNetworkOwner())
```

**Controls:**
- **E** triggers the nearest prompt: Board (berth bollard), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
- **At the helm:** W sail up, S sail down, A rudder left, D rudder right, C rudder center, R anchor toggle, Space leave helm.
- **Buttons** under `Players.<name>.PlayerGui.ShipHud.HelmPanel`:
  - `SailColumn.SailUpButton`, `SailColumn.SailDownButton`
  - `RudderRow.RudderLeftButton`, `RudderRow.RudderCenterButton`, `RudderRow.RudderRightButton`
  - `AnchorButton`, `LeaveHelmButton`
- **Rescue:** `ShipHud.ReturnButton`.
- **Steering rule:** read the ship attribute `NextGateRelDeg`. If it is above 5, set rudder +1 (one RudderRight from center). If it is below -5, set rudder -1. Within ±5, press RudderCenter. Stay at half sail (notch 1, 12 studs/s) so each poll covers little distance.
- Do not click world parts with the mouse (a cycle-1 tooling limit). Every world action here is a prompt.

**Hazards per zone:**
- `Workspace.Map.HarborCove`: water beside the pier. Falling in is harmless: swim, or use the ReturnButton.
- `Workspace.Map.BuoyCourse`: open water. Hitting the cove arms stops the ship; steer away.
- Nowhere in M1 can the player die. A death is a bug.

**Steps:**
1. Start play and spawn at `Workspace.Map.HarborCove.SpawnLocation` (0,4.5,232). Within 5 s expect:
   - `Workspace.Ships.Ship_<UserId>` exists with `BerthIndex=1`, `AnchorDown=true`, `SailNotch=0`, and HullRoot Y within ±0.5 of 0;
   - `GetNetworkOwner()` is nil;
   - player `TutorialStep=1`, `CourseComplete=false`;
   - `ShipHud.TutorialPanel` visible.
2. Navigate to `Workspace.Map.HarborCove.Berth1.Gangplank`, then to `Workspace.Ships.Ship_<UserId>.MainMast`. If navigation onto the deck fails twice, stand at `Workspace.Map.HarborCove.Berth1.Bollard` and press E (BoardPrompt, a designed path). Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
3. Navigate to within 10 studs of `Workspace.Ships.Ship_<UserId>.HelmPedestal` and press E (or click `ShipHud.ActionButton`). Expect:
   - Humanoid `SeatPart` = `...HelmSeat`, ship `Helmsman = UserId`, `AtHelm=true`;
   - `ShipHud.HelmPanel.Visible=true`, `TutorialStep=3`;
   - `HullRoot:GetNetworkOwner()` still nil.
4. Click `HelmPanel.AnchorButton` and wait 3 s; expect `AnchorDown=false`. Click `HelmPanel.SailColumn.SailUpButton` once; expect `SailNotch=1`, `Speed >= 8` within 6 s, `TutorialStep=4`.
5. Steer by the rule above toward Gate1 (about 210 studs away). Expect `CourseGate=1` within 60 s and `TutorialStep=5`.
6. Click `RudderRow.RudderCenterButton`, then `LeaveHelmButton`. Expect `AtHelm=false` and the ship `Speed >= 8`, because the sails stay set.
   - Walk forward about 30 studs (hold W for 3 s, or navigate to `...MainMast` then `...Capstan`). Expect `TutorialStep=6` and `AboardShipId` unchanged.
   - Stand still for 10 s and read the deck-local position twice, 10 s apart. Expect the change to be under 1.0 stud (the deck test).
7. Navigate back to `...HelmPedestal` and press E. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, `TutorialStep=7`.
8. Click `LeaveHelmButton` and walk out through the port gangway gap next to `...LadderPort`: face -X in ship space and hold W. Expect root Y < 0 and `InWater=true` within 3 s. If the character cannot leave the deck in 2 tries, use `AgentControl.teleport` to LadderPort's position + (-4,-3,0) and report it as a fallback.
9. Swim to `...LadderPort` and press E at its ClimbPrompt (or click `ShipHud.ActionButton`). Expect `AboardShipId` set and `TutorialStep=8`.
10. Take the helm (E), click `AnchorButton` (raise) and `SailUpButton` (notch 1), and steer by the rule through Gate2, Gate3 and FinishGate (about 630 studs, about 60 s at half sail). Expect `CourseGate` to go 2, 3, 4 and `CourseComplete=true` while `AtHelm=true`; also `TutorialComplete=true` and `TutorialStep=9`.
11. Read the Proof snippet. Click `AnchorButton` and stop play.

**Abort if** any of these happens (a build failure, not a player failure):
- no `Ship_<UserId>` within 10 s;
- HelmPrompt triggers but `SeatPart` stays nil;
- `SailNotch >= 1` and `AnchorDown=false` but `Speed` stays 0 for 10 s;
- `HullRoot:GetNetworkOwner()` returns a Player;
- HullRoot Y leaves [-3, 3] or `HullRoot.CFrame.UpVector.Y < 0.9` (sinking, launching or flipping);
- the character falls through the deck;
- `Remotes.Helm_Command` is missing;
- the console shows a script error at server start.

## Risk Areas
- **HIGH: walking on a moving deck.** Decision: server-owned constraint ship (ShipController) with engine platform support plus the client IdleLock (DeckFollow), low speeds (22 max) and turn rates (10°/s). Proof: walkthrough step 6 (drift under 1 stud in 10 s at speed). If it fails, switch `Ship.MotionMode = "Kinematic"` and `Deck.FollowMode = "Delta"` (anchored hull moved by the server, full CFrame-delta follow on the client). This is a TYPE C confined to 2 scripts. The cost is visible stepping at the replication rate.
- **HIGH: buoyancy fighting the controller.** Decision: `SeaHold` Y force about 3x the weight, `HullDensity 0.5`, no interiors below the waterline (Terrain water would flood them), no gameplay waves. Proof: the abort check on HullRoot Y within ±3.
- **HIGH: a seated player takes network ownership.** A Seat normally hands the assembly to its occupant, which lets the client move the ship. Decision: `SetNetworkOwner(nil)` at spawn turns auto-ownership off, and HelmService re-asserts it after every `Sit`. Proof: walkthrough steps 1 and 3.
- **HIGH: controls for phone and agent.** Decision: persistent notch state from HUD buttons and keys, all world interaction through ProximityPrompts (E key, tap, ActionButton via `InputHoldBegin`/`InputHoldEnd`), and no world-part mouse clicks (cycle-1 limit). If `InputHoldBegin` does not trigger a Default-style prompt in testing, the scripter sets the prompts' `Style = Custom` and renders them through the same ActionButton. The key input path is unchanged.
- **MEDIUM: pathfinding onto an unanchored ship.** Decision: `BoardPrompt` on the berth bollard is a designed second path. `ReturnButton` rescues stranded swimmers.
- **MEDIUM: agent steering latency.** Decision: gates 100 wide and 200 apart with small relative turns, half sail, and `NextGateRelDeg` published on the ship. A missed gate is recoverable, since gates count in order.
- **MEDIUM: server authority.** The client sends only command indexes. Speed, heading and position are computed from Balance. The only teleport (`boardTo`) goes to a server attachment. Every remote is rate-limited (E5), every M1 remote has an M1 client firer (R1), and no handler parameter carries a reward word (R3).
- **MEDIUM: streaming.** Own ships are PersistentPerPlayer, and every client script uses tag signals and `WaitForChild`. CourseService runs on the server, which sees everything.
- **MEDIUM: the smoke place collides on paths.** Handled by Build Order step 0.
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.** In Studio the mode comes from `Dev.StudioServerMode`. In live play a custom ReplicatedFirst loading screen covers the teleport, and graduated players skip the harbor bounce.
- **MEDIUM [M5]: rage from stealing.** The rage budget holds:
  - only unbanked cargo, at sea, from online victims, outside safe zones, and never from protected new players;
  - salvage share 25%, 5-min shield, 3-min revenge marker;
  - low payout for robbing low-renown ships;
  - banking is available at every outpost.
- **HIGH if violated [M4/M5]: cargo duplication.** Cargo lives only in server memory, each item has one holder, and banking is the only write. The kits' "victim left mid-carry" dupe cannot happen, because there is nothing in the victim's save to fail to remove.
- **LOW [M3]: DataStore in Studio.** Resolve the store lazily inside a `pcall`, with an in-memory fallback (luau-notes gotcha).
- **LOW [M6]: C1 blocks product id 0.** Do not build purchase paths until Aiden creates real products.
- **LOW: art path.** Parts plus 10 generated meshes and no imports. A Blender import path would need an asset-upload key Aiden has not created; revisit in Phase 2.

## Mobile Checklist
- [x] every action has a touch path: HUD buttons, tap prompts, ActionButton, the jump button leaves the helm, ReturnButton
- [x] UI is Scale-based, and every button is at least 0.12 of screen height (about 47 pt) and clear of the thumbstick and jump zones
- [x] parts under budget: M1 is 75 in Edit and 243 at the harbor peak, against a 250 slice; the full game is 2000 including a 785 reserve

## WAITING ON AIDEN
- { "gate": "universe", "ask": "Create the Hold Fast universe (publish a new experience from the Studio place) once M1 passes; reserved solo-harbor servers (M5) and DataStores (M3) only work in a published game.", "since": "2026-09-23" }
- { "gate": "questionnaire", "ask": "Decide whether crews may ever fight avatars (melee or pistols); the design has none by default and targets Minimal, and adding it likely moves the label to Mild.", "since": "2026-09-23" }
- { "gate": "questionnaire", "ask": "From M2, declare cannon combat that damages ships only (no avatar harm, no blood, cartoon sinking); we believe it fits Minimal, but the declaration is yours.", "since": "2026-09-23" }
- { "gate": "pricing", "ask": "Approve the M6 plan (cosmetic-only developer products for hull paints, sail patterns, figureheads and flags, plus a private-server price; no paid random items, no paid currency), all R$ TBD, and create the products so ids exist.", "since": "2026-09-23" }
- { "gate": "studio_ui", "ask": "After the universe exists: enable Studio Access to API Services (Game Settings > Security) for M3 DataStore tests, and set the open-sea server size (proposed 16 players, 8 ships).", "since": "2026-09-23" }

Sources: [rblxdb chart](https://rblxdb.com/best-roblox-games), [Roblox games API (universe stats)](https://games.roblox.com/v1/games?universeIds=10563114921,1180269832,210851291,92096286), [Roblox games API (steal/pirate games)](https://games.roblox.com/v1/games?universeIds=7890785286,560106667,3339075523), [Steal An Egg](https://www.roblox.com/games/107778070777162/Steal-An-Egg), [Steal a Boat](https://www.roblox.com/games/128119503983854/UPD-Steal-a-Boat), [Pirate Simulator](https://www.roblox.com/games/1405116413/Pirate-Simulator), [Pirate Legends](https://www.roblox.com/games/8811261919/Pirate-Legends), [Build A Boat For Treasure (Rolimon's)](https://www.rolimons.com/game/537413528), [Tradelands](https://www.roblox.com/games/198116126/Tradelands), [Arcane Odyssey](https://www.roblox.com/games/3272915504/Arcane-Odyssey), [Characters on Moving Platforms announcement](https://devforum.roblox.com/t/characters-on-moving-platforms-now-live/183385), [Undue rotation inheritance bug](https://devforum.roblox.com/t/characters-on-moving-platforms-undue-rotation-inheritance/1169841), [Ship physics optimization thread](https://devforum.roblox.com/t/how-to-optimize-ship-physics/3874468).

Files read: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\kits\README.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\policies\kit-hazards.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\policies\audience-gate.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\research\market-2026-09.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\pipeline\lib\gates\remote-audit.mjs, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\pipeline\lib\gates\exploit-lint.mjs, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\pipeline\lib\gates\schema-guard.mjs, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\reports\cycle-001\computer-player.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\reports\cycle-001\computer-player-round2.md

ARCHITECTURE COMPLETE
