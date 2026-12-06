# Hold Fast — Architecture Document
Cycle: 10 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-010/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "M3 Customize": a build-ready M3 revision of architecture.md, written as a patch list against the current file
Task type: C-HYBRID | Genre: naval
Feature: M3 Customize (cycle 10)
HOOK: Your ship is your base and nobody can ever take it, but the treasure in your hold is fair game until you sail it home and bank it.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle 9 (M3 adds a customization counter that was already planned; it changes no loop, metadata or place structure)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 159 in Workspace plus the 175-part Sloop template; cycle 10 adds 5 in Workspace and 5 ServerStorage unions)

=== CYCLE 10 PATCHES ===

### P1 — Header echo
<<<<<<< FIND
Cycle: 9 | Studio: not provided (cycle 8's: 0f455378-7797-40b0-8f0a-ac40443baa41, place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-009/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M2 Fight" (cycle 9): turn the [M2] spec into a build-ready revision against the as-built M1 code. It covers the Sloop re-author and template patch, SparringWaters, SeatStation, CannonMath, ProjectileService, CannonService, HullService, AiShipService, the ShipRegistry and ShipController APIs, the cannon HUD, the fight guide chain, Balance and Content rows, the M2 walkthrough and the kid-safety proof. The M1 cycles 4-8 are in the changelog.
=======
Cycle: 10 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-010/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "M3 Customize" (cycle 10). This revision makes the [M3] spec build-ready against the as-built M2 code. It covers:
- PlayerData: schema v1 with fightComplete, the per-load session lock, the lazy store and the Studio Memory mode;
- the returning-player restore;
- LoadoutService, through a pre-live spawn hook;
- ShipwrightService, Shipwright_Equip, and ShipwrightGui with its ship preview;
- the shipwright beacon;
- ShipParts and FigureheadDisplay;
- Balance and Content rows;
- the M3 walkthrough (Game Master data drills, a computer-player part on the Memory store, and a DataStore rejoin part) and the kid-safety proof.

M1 (cycles 4-8) and M2 (cycle 9) are in the changelog.
>>>>>>> REPLACE

### P2 — Task type
<<<<<<< FIND
Task type: B | Genre: naval (Aiden's
=======
Task type: C-HYBRID | Genre: naval (Aiden's
>>>>>>> REPLACE

### P3 — Feature line
<<<<<<< FIND
only unbanked voyage cargo is stealable)
HOOK: Your ship is your base
=======
only unbanked voyage cargo is stealable)
Feature: M3 Customize (cycle 10)
HOOK: Your ship is your base
>>>>>>> REPLACE

### P4 — Originality source
<<<<<<< FIND
Originality source: online (web search 2026-09-26: Battleship Battle, Naval Warfare, Sink a Ship; a TYPE B re-check of the cannon-combat games) plus rows carried from cycle 3 (roblox.com games API 2026-09-24) and cycle 2
=======
Originality source: carried from cycle 9. That check was online (web search 2026-09-26: Battleship Battle, Naval Warfare, Sink a Ship), plus rows from cycle 3 (roblox.com games API 2026-09-24) and cycle 2. M3 adds the customization counter that was always planned, so it changes no loop, metadata or place structure.
>>>>>>> REPLACE

### P5 — Part budget marker
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage (world-builder, cycle 4; cycles 5-8 added 0 place parts); cycle 9 adds 3 in Workspace (159) and patches the template to 175; the guide trail's 24 are client-only runtime parts)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 159 in Workspace plus the 175-part Sloop template in ServerStorage (world-builder, cycle 9); cycle 10 adds 5 in Workspace (164, FigureheadDisplay) and 5 ShipParts unions in ServerStorage; a player ship is 175, or 176 with a flag emblem; the guide trail's 24 are client-only runtime parts)
>>>>>>> REPLACE

### P6 — Game Master notes
<<<<<<< FIND
  - adds 6 scripts (26 in all) and 1 remote (Cannon_Command).
=======
  - adds 6 scripts (26 in all) and 1 remote (Cannon_Command).
- **Cycle 10 (M3)** (Build Order, "M3 Customize (cycle 10)"):
  - adds 5 Workspace parts (FigureheadDisplay; 164 in all) and 5 ShipParts unions in ServerStorage. The template stays at 175;
  - adds 5 scripts (31 in all; 32 with the ui-designer's ShipwrightGui UIAnimations) and 1 remote (Shipwright_Equip);
  - adds the first saved data (PlayerData; store `HoldFastPlayer_v1`);
  - points `gamemaster/foreman.json` `dataSchemaFile` at PlayerSchema once the mirror holds it;
  - runs the M3 data drills itself, because computer-player and roblox-playtester are read-only. It also sets and clears the Studio-only ServerStorage attributes DevSeedJson, DevDataMode and DevStoreTag around the computer-player calls.
>>>>>>> REPLACE

### P7 — Re-spec note: plinth parts
<<<<<<< FIND
  - `FigureheadDisplay` is a 14x3x6 plinth holding three figurehead copies: +5 parts (about +6 with meshes).
=======
  - `FigureheadDisplay` is a 14x3x6 plinth holding three figurehead copies: +5 parts. There are no meshes.
>>>>>>> REPLACE

### P8 — Changelog: Cycle 10
<<<<<<< FIND
**Round 3** (a consistency check of the delta, reports/cycle-009/m2-delta-consistency.md): 6 MEDIUM and 15 LOW, folded in by reports/cycle-009/roblox-architect-round3.md.

## Originality Check
=======
**Round 3** (a consistency check of the delta, reports/cycle-009/m2-delta-consistency.md): 6 MEDIUM and 15 LOW, folded in by reports/cycle-009/roblox-architect-round3.md.

## Cycle 10 (M3 Customize, TYPE C-HYBRID)
M2 is built, reviewed and staged (HOLD FAST v82). This revision makes M3 buildable against the as-built M2 code in `gamemaster/src-mirror/`. Four surveys (reports/cycle-010/) were checked against the mirror, the voxel kit, luau-notes and Foreman's gates, and two verifiers reviewed the draft. The changes:
- Workspace goes from 159 to 164 parts.
- ServerStorage gains ShipParts (5 unions). The template stays at 175.
- Scripts go from 26 to 31.
- Remotes go from 4 to 5. Only Shipwright_Equip is added; Shipwright_Buy stays M4.

**What a kid gets.**
- Four free look slots, at the harbormaster's Counter and at the figurehead Plinth: hull stripe, sails, figurehead and flag.
- Each tap changes the kid's own ship at once, and a preview window in the Shipwright panel shows the ship wherever it is.
- A returning kid keeps the tutorial, the first fight and the look.

**Decisions.**
1. **Ownership in M3.** The rule is `isOwned = row.Id == slot.Default or row.PriceDoubloons == 0 or profile[slot.OwnedSet][row.Id] == true`. A slot's default is always owned. Every M3 row costs 0, so every row can be equipped.
   - An equip writes only `profile.loadout`, never an owned set. A free equip is not a grant and has no ledger, so it gives away nothing M4 will price.
   - When M4 sets prices, the load reconcile resets a slot whose Id is no longer owned to that slot's default. No profile is live yet, and M4 decides any grandfathering.
2. **Schema v1 gains `fightComplete: boolean = false`, and it stays v1.** I am sure this is safe, because the store has never been created:
   - no mirrored script calls a DataStore;
   - the staged v82 saves nothing;
   - the only Studio probe read a never-written key.
3. **Saved progress.** `tutorialComplete`, `fightComplete` and `stats.shipsSunk` are saved. The session attributes PracticeHits and ShipsSunk still start at 0 and are never seeded, so FightStep 5 always needs a real sink.
4. **The saved shape lives in its own module**, `ServerScriptService.Services.PlayerSchema`. It holds `local SCHEMA_VERSION = 1`, DEFAULTS and MIGRATIONS. Schema-guard hashes only this file, so a hash change means a shape change.
5. **No DataStore call on the kid's visual path.**
   - The ship spawns at once with the template look, which is the default loadout. The saved look lands on the live ship when the load does.
   - An equip changes the in-memory profile and the live ship in the same frame.
   - The store is written at join, every `Data.AutosaveSeconds`, on leave, and in BindToClose.
6. **Session lock.**
   - Each load has its own lock id, `SESSION_ID .. ":" .. GUID`. SESSION_ID is a per-server GUID, never `game.JobId` (which is "" in Studio). So two loads of one user in one server never share a lock.
   - A load waits for any release of the same user still running in this server.
   - A held lock is re-read every `Data.LockPollSeconds` and taken over after `Data.LockWaitSeconds` (25 s). That is longer than the worst-case release of a departing server.
   - Every save writes only while the stored lock exists and is this session's. A missing lock counts as taken. A release waits for any autosave still running.
   - A load has five outcomes. Defaults are written only when the store holds nothing.
7. **Studio never touches the launch store.**
   - In Studio, PlayerData uses an in-memory store (JSON-copied, with the same UpdateAsync contract).
   - When the ServerStorage attribute `DevDataMode` is `"Store"`, it uses `HoldFastPlayer_v1_Studio_<tag>` instead.
   - The Studio-only attribute `DevSeedJson` seeds a key that the store does not hold yet. This lets the read-only computer-player start as a returning player.
   - A live server never falls back to memory and never reads a Dev attribute. A failed load there becomes an unsaved session.
8. **The loadout reaches spawnFor through a pre-live hook**, `ShipRegistry.onShipPreparing`, which LoadoutService registers.
   - ShipRegistry never requires LoadoutService, so there is no require cycle.
   - The hook runs in pcall at step 7. A failure keeps the template look and never aborts a spawn or a sink respawn.
   - spawnAi never calls it, so Ai_1 never gets a loadout.
9. **CannonType is deferred to M5.**
   - Every as-built consumer reads Balance.Cannon: CannonService's fire, HullService's hit toast, ShipVisuals' pips, HudController's ReloadFill and GuideView's aim coach.
   - The Long and Swivel rows break their own ±15% rule.
   - A range trade-off means nothing against one friendly target.
   - M3's LoadoutSlots has 4 rows. `loadout.cannonType = "Standard"` and `ownedWeapons` stay in schema v1.
10. **Discovery.**
    - After FightComplete, a "🎨" beacon floats over the Counter. It is client-only, pixel-sized, and visible from SparringWaters. It shows until you open the Shipwright or change your look.
    - The toast "The Shipwright is open! 🎨" also shows.
    - The tutorial guide is untouched: GuideView stays at 189 top-level locals.
    - Getting ashore uses the verbs M1 taught: anchor, jump in, swim to the shore steps, then ReturnButton back aboard. A mooring or home verb is left to M4.
11. **Dev hooks for the proof.** The MCP's execute_luau VM keeps its own copy of every module (cycle 9), so it can never call the game's PlayerData. Main therefore creates `ServerStorage.DevHooks`, a BindableFunction that exists only in Studio play sessions. It offers a simulated rejoin, a respawn, a seeded lock, injected load failures, an immediate save and a store read. Only the Game Master and the luau-scripter call it; computer-player and roblox-playtester stay read-only.
12. **Walkthrough.**
    - The Game Master's data drills prove the Memory-store round trip, the respawn apply, the refusals and the failure paths.
    - computer-player Part A plays the kid path on the Memory store, as a seeded returning player, and is the gate's win signal.
    - Part B proves a real Stop and Play rejoin on a Studio DataStore.
    - waiting_on_aiden #9 records that its DataStore half was resolved on 2026-09-27, so Part B runs this cycle once the Game Master's read-only probe passes. #9 itself stays open for the M5 server size.
13. **Kid safety.** Nothing is sold in M3:
    - no Shipwright_Buy, MarketplaceService or ProcessReceipt, and no price, currency or lock anywhere;
    - no TextBox, no trading, pick-from-list only;
    - animals, stars, waves and plain colours only.

## Originality Check
>>>>>>> REPLACE

### P9 — Content Label: the Shipwright rule
<<<<<<< FIND
- **No media feed.**

PolicyService descriptors Aiden declares: none.
=======
- **No media feed.**
- **No mystery and no pressure in the Shipwright [M3].**
  - Look rows are animals, stars, waves and plain colours only: no skulls, bones, weapons or scary faces.
  - There is no free colour picker and no player-made emblem.
  - There is no random, "?" or locked-silhouette tile, and no odds, spin or reveal animation.
  - There is no price, currency or sale cue.
  - Nothing is sold or traded in M3.
  - The reviewer and the ui-designer enforce this.

PolicyService descriptors Aiden declares: none.
>>>>>>> REPLACE

### P10 — Retention: visible progress
<<<<<<< FIND
  - From M3: a new hull stripe colour, sail colour, figurehead, flag emblem or cannon, applied the moment you equip it.
=======
  - From M3: a new hull stripe colour, sail colour, figurehead or flag emblem. It is applied to your own ship the moment you tap it and shows in the Shipwright's preview window. Cannon types move to M5.
>>>>>>> REPLACE

### P11 — Retention: D1
<<<<<<< FIND
  - Your loadout persists from M3.
=======
  - From M3 your loadout persists, and so do your tutorial and your first fight: a returning kid starts where they left off.
>>>>>>> REPLACE

### P12 — Core Loop step 1
<<<<<<< FIND
1. **Customize in the harbor** (M3). The player feels ownership. The server checks that the option is owned.
=======
1. **Customize in the harbor** (M3). The player feels ownership. The server checks three things: the player is within reach of the Shipwright Part, the option is owned (the slot default, or price 0, which covers every M3 row), and the ship is not sinking. The look changes at once and is saved.
>>>>>>> REPLACE

### P13 — Service tree: M3 services
<<<<<<< FIND
    PlayerData              (ModuleScript) [M3]  profile load/save, SCHEMA_VERSION, session lock
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship (at spawn and live)
    ShipwrightService       (ModuleScript) [M3]  Shipwright_Equip, Shipwright_Buy [M4]
=======
    PlayerSchema            (ModuleScript) [M3]  the saved shape only: SCHEMA_VERSION, DEFAULTS, MIGRATIONS (schema-guard's file)
    PlayerData              (ModuleScript) [M3]  profile load/save, per-load session lock, lazy store, Studio Memory mode, the DataState and Loadout<SlotId> attributes
    LoadoutService          (ModuleScript) [M3]  applies slots to a ship (spawnFor step 7 through onShipPreparing, and live)
    ShipwrightService       (ModuleScript) [M3]  ShipwrightPrompts, ShipwrightOpen, Shipwright_Equip (Shipwright_Buy is M4)
>>>>>>> REPLACE

### P14 — Service tree: DevHooks
<<<<<<< FIND
  VoxelKit                  (Folder, BUILD TIME ONLY: the Game Master installs it at step 0c and removes it at step 4.9, before the first mirror; D7)
=======
  VoxelKit                  (Folder, BUILD TIME ONLY: the Game Master installs it at step 0c and removes it at step 4.9, before the first mirror; D7)
  DevHooks                  (BindableFunction, Studio play sessions only, created by Main at boot; never in Edit, never live) [M3]
  (attribute PlayerDataMode: string = "Memory" | "DataStore", set by PlayerData at run time [M3]. The Edit-only test attributes DevSeedJson, DevDataMode and DevStoreTag exist only while the Game Master runs the M3 walkthrough, and are read only under RunService:IsStudio())
>>>>>>> REPLACE

### P15 — Service tree: Shipwright_Buy
<<<<<<< FIND
    Shipwright_Buy          (RemoteEvent) [M4]
=======
    Shipwright_Buy          (RemoteEvent) [M4]  not created before M4 (remote-audit R1)
>>>>>>> REPLACE

### P16 — Service tree: StarterGui
<<<<<<< FIND
  ShipwrightGui [M3]   CrewGui [M5]   ShopGui [M6]   (ScreenGuis)
=======
  ShipwrightGui             (ScreenGui, Enabled false) [M3]  Panel (ShipPreview, SlotTabs, Options, StatusIcon), ShipwrightController (LocalScript), UIAnimations (ui-designer)
  ShipwrightBeacon          (BillboardGui, ResetOnSpawn false) [M3]  the "🎨" landmark over the Counter
  CrewGui [M5]   ShopGui [M6]   (ScreenGuis)
>>>>>>> REPLACE

### P17 — Content (Scripts Detail)
<<<<<<< FIND
  - the lookups `CannonCommandIndex` and `FightStepIndex` (Config).
- Rows are keyed by a string `Id`. Saved data stores Ids, never indexes.
=======
  - the lookups `CannonCommandIndex` and `FightStepIndex` (Config).
- M3 adds (cycle 10):
  - the tables `LoadoutSlots`, `HullStripes`, `SailPatterns`, `Figureheads` and `Flags`, and the map `LoadoutOptions`;
  - the lookup `LoadoutSlotIndex`;
  - 2 Messages rows (16 in all);
  - the asserts listed under Config.
  - CannonTypes waits for M5.
- Rows are keyed by a string `Id`. Saved data stores Ids, never indexes.
>>>>>>> REPLACE

### P18 — Main: M3 lifecycle
<<<<<<< FIND
  - Then `ShipRegistry.despawn`, which also cancels a pending respawn and frees a berth held for the player.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
=======
  - Then `ShipRegistry.despawn`, which also cancels a pending respawn and frees a berth held for the player.
- **M3 (cycle 10)**, in the same startup and lifecycle:
  - **Step 5.** `REQUIRED_REMOTES` gains `Shipwright_Equip`. No `Shipwright_Buy` instance exists before M4.
  - **Step 6.** The init order becomes ShipRegistry, PlayerData, ShipController, BoardingService, HelmService, HullService, CannonService, ProjectileService, CourseService, TutorialService, LoadoutService, ShipwrightService, AiShipService.
    - PlayerData.init picks the store mode, binds `game:BindToClose` and starts the autosave.
    - LoadoutService.init registers `ShipRegistry.onShipPreparing`.
  - **Require graph (no cycle):**
    - PlayerSchema requires nothing.
    - PlayerData requires PlayerSchema, Balance and Content.
    - LoadoutService requires ShipRegistry, PlayerData and VoxelParts.
    - ShipwrightService requires RateLimiter, BoardingService, ShipRegistry, PlayerData and LoadoutService.
    - TutorialService and HullService gain PlayerData.
    - ShipRegistry requires none of them. Step 7 reaches LoadoutService only through its listener.
  - **Join and leave bodies.** They become two local functions so DevHooks can reuse them:
    - `join(player)`: everything PlayerAdded does after it binds the character.
    - `leave(player, awaitRelease: boolean)`: the whole PlayerRemoving body.
    - PlayerAdded binds the character and then calls `join(player)`. PlayerRemoving calls `leave(player, false)`.
  - **join(player)**, in order:
    - `ShipRegistry.spawnFor(player)`, with the template look and no wait;
    - `CourseService.reset(player)`;
    - `task.spawn(joinData, player)`.

    TutorialService.start moves into joinData, which runs these steps:
    1. `local outcome = PlayerData.load(player)`. It sets `DataState = "Loading"` before its first yield, so the attribute is already set when task.spawn returns.
    2. If `outcome == "Left"` or `player.Parent ~= Players`, return. load has already cleared its lock.
    3. `local progress = PlayerData.getProgress(player)`. It is nil after a Failed load.
       - `safeCall("TutorialService.start", function(p) TutorialService.start(p, progress) end, player)`. The as-built safeCall passes only the player, so the closure carries `progress`.
       - If `progress and progress.tutorialComplete`: `safeCall("CourseService.restoreComplete", CourseService.restoreComplete, player)`.
    4. If `ShipRegistry.getShip(player)` exists and is not `Sinking`, run `pcall(LoadoutService.apply, ship, PlayerData.getLoadout(player))`. A Sinking ship is skipped, because its respawn's step 7 applies the loadout.
    5. Wait one `RunService.Heartbeat`, then call `PlayerData.markReady(player)` if the player is still in the game. Replication is ordered, so every restored attribute reaches the client before the DataState edge.
  - **leave(player, awaitRelease):**
    - the as-built clears, plus `ShipwrightService.clear` right after `TutorialService.clear`;
    - `ShipRegistry.despawn` still runs before any save;
    - last, `PlayerData.release(player)`: in `task.spawn` when awaitRelease is false, so a slow save never keeps a departed player's ship in its berth, and inline when it is true.
  - **Dev hooks (Studio only).** When `RunService:IsStudio()`, Main creates `ServerStorage.DevHooks` (a BindableFunction) at boot. It never exists in Edit or on a live server, and no client can reach it. `OnInvoke(op, ...)` returns a short string:
    - `"Rejoin", playerName, seedJson?`:
      - it returns `"busy"` while the player's DataState is `"Loading"`;
      - otherwise it calls `leave(player, true)`, which waits for the release;
      - if a seed is given, it then calls `PlayerData.dev("Seed", player.UserId, seedJson)`;
      - then it calls `join(player)` and returns `"started"`. By then DataState reads "Loading" or already a loaded value.
    - `"Respawn", playerName`:
      - it returns `"busy"` unless the character's `Humanoid.SeatPart` is nil, `AtHelm` and `AtCannon` are not true, and `AboardShipId` is nil or empty;
      - otherwise it calls `ShipRegistry.despawn(player)`, then `ShipRegistry.spawnFor(player)`, and returns the new ship's name or `"none"`.
    - `"SeedLock", userId, ageSeconds`, `"FailNext", n`, `"SaveNow", playerName`, `"PeekStore", userId` and `"Session", playerName`: forwarded to `PlayerData.dev`.
    - Any other op returns `"unknown op"`.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
>>>>>>> REPLACE

### P19 — ShipRegistry step 7
<<<<<<< FIND
  7. [M3] `LoadoutService.apply(ship, profile.loadout)`. Swapped parts go through `adoptPart`.
=======
  7. [M3] Run the `onShipPreparing(ship, player)` listeners, each in `pcall`. This replaces the as-built placeholder comment at ShipRegistry.luau:393.
     - LoadoutService's listener applies `PlayerData.getLoadout(player)`. That is the session's loadout, or the defaults before the load lands.
     - It runs while the clone is still anchored, unparented and at the template pivot. Swapped parts go through `adoptPart` (anchored, with no ownership call), and step 8's PivotTo carries them.
     - A listener error warns once, and the spawn goes on with the template look. It never aborts a spawn, and a sink respawn (scheduleRespawn) always gets its ship.
     - spawnAi never runs these listeners.
>>>>>>> REPLACE

### P20 — ShipRegistry: the hook API
<<<<<<< FIND
  - `onShipRespawned(listener)` [M2]: BoardingService boards the owner (see BoardingService).
=======
  - `onShipRespawned(listener)` [M2]: BoardingService boards the owner (see BoardingService).
  - `onShipPreparing(listener: (ship: Model, player: Player) -> ())` [M3]: the pre-live hook, for spawnFor step 7 only. ShipRegistry requires nothing new.
>>>>>>> REPLACE

### P21 — CourseService: restoreComplete
<<<<<<< FIND
  - NextGateIndex keeps its value. The compass GateArrow and the steering chunk's `spar` mode read these.

**TutorialService (ModuleScript) — ServerScriptService.Services.TutorialService [M1]**
=======
  - NextGateIndex keeps its value. The compass GateArrow and the steering chunk's `spar` mode read these.
- **M3 (cycle 10).** New function `restoreComplete(player)`:
  - It sets `_courseStart[player] = nil`, `CourseGate = #Content.CourseGates` (4), `CourseComplete = true` and `CourseTimeSeconds = 0`. It sends no Ui_Notify.
  - Main calls it after `reset` when the saved profile has `tutorialComplete`. Tutorial step 8 is the course finish, so the course holds no other state.
  - checkShip then treats the course as done:
    - during a restored fight chain, NextGate* points up the berth lane, then at `Sparring.Center` (CourseService.luau:204-211);
    - after FightComplete it keeps the last values, and HudController's GateArrow stays hidden.
  - Without it, a restored kid would get Gate1 bearings and gate toasts while the guide points at the practice buoy.

**TutorialService (ModuleScript) — ServerScriptService.Services.TutorialService [M1]**
>>>>>>> REPLACE

### P22 — TutorialService: restore and save
<<<<<<< FIND
  - `init` warns for a FightSteps row with no check.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
=======
  - `init` warns for a FightSteps row with no check.
- **M3 (cycle 10).**
  - **`start(player, progress: { tutorialComplete: boolean, fightComplete: boolean }?)`** replaces `start(player)` (TutorialService.luau:259-268).
    - Main calls it only once the profile load has resolved. Until then `_states[player]` is nil, so no step can pass and no "Board your ship 1/8" can show before the restore.
    - It always sets `PracticeHits = 0` and `ShipsSunk = 0`. These are session counters and are never seeded from the profile, so `SankPractice` needs a real sink.
    - With no progress, or `tutorialComplete` false: `TutorialStep = 1`, `TutorialComplete = false`, `FightStep = 0`, `FightComplete = false`, exactly as built.
    - With `tutorialComplete` true: `TutorialStep = #TutorialSteps + 1`, `TutorialComplete = true`, and then:
      - if `fightComplete` is true: `FightStep = #FightSteps + 1` and `FightComplete = true`. `HullService.onFightComplete` is not called, because the ship is fresh;
      - otherwise: `FightStep = 1` and `FightComplete = false`. The chain resumes from the pier (GuideRules.resolveOffShip gives World:Gangplank), as after a sink respawn.
    - A restored step sends no Ui_Notify.
  - **Saving.** These writers are on the Player Data list, and both flags are only ever set true. `update` changes the in-memory profile and never yields.
    - In the tick that sets `TutorialComplete = true`: `pcall(PlayerData.update, player, function(p) p.tutorialComplete = true end)`.
    - In the tick that sets `FightComplete = true`: the same call with `p.fightComplete = true`.
  - **Toast.** At a live FightComplete (never on a restore), `task.delay(Balance.Shipwright.ReadyToastDelaySeconds, ...)` sends `Ui_Notify(ShipwrightReady)` if the player is still in the game. The delay keeps "Practice ship sunk! ⚓" readable for its full 3 s.

**HudController (LocalScript) — StarterGui.ShipHud.HudController [M1]**
>>>>>>> REPLACE

### P23 — HudController: the load gate and the Shipwright panel
<<<<<<< FIND
    - `refilterAll` runs on three edges: a TutorialComplete change, the own-ship leaking edge (WaterLevel crossing 0), and the `_cannon.inSparring` edge. It never runs on every WaterLevel tick or Heartbeat.

**GuideRules (ModuleScript) — ReplicatedStorage.Shared.GuideRules [M1, cycle 5]**
=======
    - `refilterAll` runs on three edges: a TutorialComplete change, the own-ship leaking edge (WaterLevel crossing 0), and the `_cannon.inSparring` edge. It never runs on every WaterLevel tick or Heartbeat.
- **M3 (cycle 10).** HudController gains one top-level local, the state table `_shipwright = { gui = nil :: ScreenGui?, open = false }`. The file stays under 190 top-level locals (159 lines start with `local` today), and the scripter compiles it with loadstring plus 10 extra, as in cycle 9.
  - **Load gate.** "Loaded" means the player attribute `DataState` is `"Ready"` or `"Unsaved"`.
    - TutorialPanel is hidden while the player is not loaded: at start, and as the first line of `refreshTutorial`. This replaces the as-built "keep the first step's static text" (HudController.client.luau:480).
    - `onPlayerAttribute` gains a `DataState` branch. Once loaded, it calls `refreshTutorial()` only while a chain runs (`TutorialComplete ~= true` or `fightRunning()`). Otherwise it sets `tutorialPanel.Visible = false`, so a restored kid never sees 8/8 or 5/5 flash at join. Then it calls `refreshCompass()`.
    - Live edges are unchanged: FightComplete after a real sink still shows 5/5 and hides after Ui.ToastSeconds.
  - **Shipwright panel.** In a `task.spawn` after the wiring, set `_shipwright.gui = playerGui:WaitForChild("ShipwrightGui")`. On each change of its `Enabled`, set `_shipwright.open`, then:
    - hide `ActionButton` and `ReturnButton` while open: `refreshActionButton` and the onHeartbeat ReturnButton rule both gain `and not _shipwright.open`;
    - set `ShipHud.GuideLayer.Visible = not _shipwright.open`. HudController becomes its only writer; GuideView still draws only its children, and GuideView does not change;
    - leave TutorialPanel, Toast, CompassBar and HullGauge alone.
  - ShipwrightPrompt never carries `OwnerOnly`, so the prompt filter leaves it alone and the ActionButton mirrors it (text "🎨 Shipwright").
  - onShipAdded (HudController.client.luau:1207-1217) is unchanged. The preview clone never reaches it, because ShipwrightController strips every tag and the ship attributes before parenting the clone (ShipwrightController, Preview).

**GuideRules (ModuleScript) — ReplicatedStorage.Shared.GuideRules [M1, cycle 5]**
>>>>>>> REPLACE

### P24 — ShipVisuals: restored finish
<<<<<<< FIND
  - Skip quietly if a flag is not streamed in. The Atomic flags stand 800 studs from the harbor, so a startup `WaitForChild` would yield until the player sails there.
=======
  - Skip quietly if a flag is not streamed in. The Atomic flags stand 800 studs from the harbor, so a startup `WaitForChild` would yield until the player sails there.
- **M3 (cycle 10).** `onCourseComplete` returns unless the local `DataState` is `"Ready"` or `"Unsaved"`. A restored CourseComplete (set before the DataState edge) therefore never bursts the finish flags at join, and a live finish is unchanged. No new top-level local.
>>>>>>> REPLACE

### P25 — HullService: the sink credit is saved
<<<<<<< FIND
  8. an AI ship: every player in `_hitters` within `Ai.SinkCreditSeconds` gets `ShipsSunk += 1` and `Ui_Notify(PracticeSunk)`.
=======
  8. an AI ship: every player in `_hitters` within `Ai.SinkCreditSeconds` gets `ShipsSunk += 1` and `Ui_Notify(PracticeSunk)`. [M3] Each credit also runs `pcall(PlayerData.update, player, function(p) p.stats.shipsSunk += 1 end)` (HullService.luau:414). The write is in memory and never yields. HullService now requires PlayerData, with no cycle.
>>>>>>> REPLACE

### P26 — Scripts Detail: the M3 modules
<<<<<<< FIND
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
=======
M3, customize (build-ready in cycle 10):

**PlayerSchema (ModuleScript) — ServerScriptService.Services.PlayerSchema [M3]**
- Holds the saved shape and nothing else, so schema-guard's hash of this file changes only when the shape does. It requires nothing.
- Its version line is exactly `local SCHEMA_VERSION = 1`, untyped. Schema-guard S1 matches `SCHEMA_VERSION\s*=\s*(\d+)` and takes the first match, and a typed `local SCHEMA_VERSION: number = 1` fails it. No other text in the file may read `SCHEMA_VERSION = <digit>`, comments included.
- It defines:
  - `DEFAULTS` (see Player Data). Its version field is written `SCHEMA_VERSION = SCHEMA_VERSION` (the constant), never a digit literal;
  - `MIGRATIONS: { [number]: (any) -> any } = {}`. Entry `[v]` turns a v profile into v+1; the table is empty in v1;
  - `export type Profile` and `export type Loadout`.
- It returns `{ SCHEMA_VERSION = SCHEMA_VERSION, DEFAULTS = DEFAULTS, MIGRATIONS = MIGRATIONS }`, deep-frozen, so a caller that writes into DEFAULTS fails loudly.

**PlayerData (ModuleScript) — ServerScriptService.Services.PlayerData [M3]**
- **Purpose.** It is the only module that reads or writes the store. It holds each player's session profile and publishes the player attributes `DataState` and `Loadout<SlotId>`. It requires PlayerSchema, Balance, Content and Remotes.Ui_Notify, and no service.
- **Mode**, chosen in `init()`:
  - **Live server** (`not RunService:IsStudio()`): always `DataStore` mode. Any store error becomes that player's Failed outcome. There is never a memory fallback outside Studio, and no Dev attribute is ever read.
  - **Studio:** the mode is `ServerStorage:GetAttribute("DevDataMode")` or, when that is absent, `Balance.Dev.StudioDataMode` ("Memory").
    - `"Memory"` uses MemoryStore.
    - `"Store"` uses a real DataStore named `Data.StoreName .. Data.StudioStoreSuffix .. (ServerStorage:GetAttribute("DevStoreTag") or Balance.Dev.StudioStoreTag)`, for example `HoldFastPlayer_v1_Studio_c10r1`. Studio never opens `HoldFastPlayer_v1`.
  - It sets the ServerStorage attribute `PlayerDataMode` to `"Memory"` or `"DataStore"` and warns once with the store name. The attribute is server-only; the playtester and the walkthrough read it.
- **Lazy store.** The first `load` calls `pcall(DataStoreService.GetDataStore, DataStoreService, name)`. It is never called at module scope or in init (KNOWN GOTCHAS). A failed resolve makes every load Failed.
- **MemoryStore** (Studio only), a module-local table:
  - `UpdateAsync = function(_self, key, transform)` and `GetAsync = function(_self, key)` are table fields, called exactly like the real store: `pcall(store.UpdateAsync, store, key, transform)`. Never write `function X:UpdateAsync(`: exploit-lint E4 reads that as an unprotected write.
  - UpdateAsync JSON-decodes the stored string, calls the transform once, and stores `HttpService:JSONEncode(result)` only when the result is not nil. So every save is a real copy, a value that cannot be serialized fails, and a nil result cancels the write, as on a DataStore.
  - It lives for the play session.
- **Lock identity.**
  - **SESSION_ID** = `HttpService:GenerateGUID(false)`, made once per server in init. Never `game.JobId`, which is "" in Studio.
  - **Each load** makes `session.lockId = SESSION_ID .. ":" .. HttpService:GenerateGUID(false)`. The stored `_lock.id` is always a lockId, so two loads of one user in one server never share a lock.
  - Any lock whose id is not this session's lockId is foreign, even when it starts with our SESSION_ID.
- **Store calls.**
  - Every call is `pcall(store.UpdateAsync, store, key, transform)`, with the literal `pcall(` in the same statement for E4.
  - Each runs inside luau-notes' `withRetry` shape, with two changes: there is no wait after the last attempt, and it takes an optional deadline. With `Data.RetryAttempts` 3 and `Data.RetryBaseSeconds` 1, the waits are 1 s and then 2 s. Inside BindToClose, the deadline is the remaining close budget.
  - In DataStore mode, when `DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)` is 0, wait `Data.BudgetWaitSeconds` first, within the same deadline.
  - The key is `"u_" .. userId`.
  - **Transform contract.**
    - A transform never yields. It reads only its argument and upvalues computed before the call, such as the decoded Studio seed.
    - It resets its outcome upvalues at its top. It may run more than once for one UpdateAsync, and only the last run's outcome counts.
    - A transform that throws is caught by the pcall around UpdateAsync, retried by withRetry, and ends as Failed. It never writes.
- **load(player): LoadOutcome** (yields):
  1. Before its first yield, it sets `DataState = "Loading"` and `_sessions[player] = { state = "loading", lockId = <new> }`.
  2. If `_releasing[player.UserId]` is set (a release of this user started in this server and has not finished), it waits on it, polling each Heartbeat, for up to `Data.CloseBudgetSeconds`.
  3. In Studio only, it reads `ServerStorage:GetAttribute("DevSeedJson")` once and decodes it in pcall. Bad JSON warns and is ignored.
  4. The acquire transform decides the outcome:
     - `old == nil`: **New**, a deep copy of DEFAULTS with `_lock = { id = session.lockId, at = os.time() }`. This is the only path that ever writes defaults. In Studio with a seed, the value is `reconcile(<DEFAULTS merged with the seed's tutorialComplete, fightComplete, stats.shipsSunk and loadout.*>)`, locked the same way, and the outcome is **Loaded**. A key the store already holds is never seeded.
     - `old` is not a table: **Failed**. The transform returns nil, so corrupt data is never overwritten.
     - `old.SCHEMA_VERSION` is present but not a finite integer ≥ 1: **Failed** (return nil). A table with no SCHEMA_VERSION is read as v1 and warns.
     - `old.SCHEMA_VERSION > SCHEMA_VERSION`: **Newer**. It returns nil and keeps a reconciled copy for display.
     - `old._lock` is foreign and younger than `Data.LockStaleSeconds`: **Held**. It returns nil, unless this attempt is the take-over.
     - Otherwise (no lock, a stale lock, or the take-over attempt): **Loaded**. It migrates through `MIGRATIONS[v]` while v is below SCHEMA_VERSION; a missing `MIGRATIONS[v]` is **Failed** (return nil), so there is never a loop without progress. Then it reconciles and sets `_lock = { id = session.lockId, at = os.time() }`.
- **A Held lock** is re-read every `Data.LockPollSeconds` until `Data.LockWaitSeconds` (25 s) has passed since the first try. Then one take-over attempt runs and warns "took over a held lock".
  - Taking over is safe because every save checks the lock first, so the old session stops saving.
  - LockWaitSeconds is longer than a departing server's worst-case release (Balance, invariant 2), so a take-over does not cut off a release that is still retrying.
- **Leaving or superseded mid-load.** After every yield, load checks `session.leaving`, `player.Parent ~= Players` and `_sessions[player] ~= session`. If any is true:
  - if this load holds the lock, it clears the lock with one release write (the save transform with `_lock = nil`);
  - it drops the session if it is still ours;
  - it returns **Left**.
- **Session by outcome:**
  - New and Loaded sessions are writable.
  - Failed (every retry errored, a corrupt value, or no store) gets a deep copy of DEFAULTS and is never written. `FailNext` makes acquire attempts fail.
  - Newer gets the reconciled stored copy and is never written.
  - After the outcome, load publishes `Loadout<SlotId>` for each LoadoutSlots row. DataState stays "Loading" until `markReady`.
- **markReady(player)** sets `DataState = "Ready"` for a writable session. Otherwise it sets `"Unsaved"` and sends one `Ui_Notify(NotSaved)`.
- **reconcile(raw): Profile** returns a new table and never mutates `raw`:
  - a DEFAULTS field that is missing or of the wrong type comes from a deep copy of DEFAULTS (warn once per field);
  - numbers must be finite, non-negative integers (`x == x`, `x ~= math.huge`, `x % 1 == 0`, `x >= 0`), else the default;
  - booleans must be booleans;
  - each loadout slot (the LoadoutSlots row's `Field`) must hold a string Id that exists in `Content.LoadoutOptions[slot.Id]` and passes `isOwned`. Otherwise only that one slot resets to `slot.Default`, never the whole loadout;
  - `cannonType` must be a string, else "Standard";
  - `ownedCosmetics` and `ownedWeapons` keep every string key whose value is `true`, unknown Ids included, so a renamed row never deletes something paid for later. `receipts` keeps string keys with number values;
  - unknown top-level keys are kept, for forward compatibility;
  - `SCHEMA_VERSION` is set to the current version;
  - `_lock` is dropped, because only the lock code owns it.
- **isOwned(profile, slot, row): boolean** = `row.Id == slot.Default or row.PriceDoubloons == 0 or profile[slot.OwnedSet][row.Id] == true`.
  - It is the one ownership rule, used by Shipwright_Equip and by reconcile.
  - A slot's default is always owned and never needs an owned-set entry.
  - M3 never writes an owned set.
- **update(player, mutator: (Profile) -> ()): boolean** works in memory and never yields.
  - It returns false unless the session is loaded and writable.
  - Otherwise it deep-copies the profile, runs the mutator in pcall, reconciles the result, commits it and marks it dirty. If the loadout changed, it republishes `Loadout<SlotId>`.
  - Only the writers on the Player Data list may call it.
- **Getters:**
  - `get(player): Profile?` returns a deep copy, or nil until loaded.
  - `getLoadout(player): Loadout` returns a deep copy. It gives DEFAULTS.loadout until loaded, and for a Failed session.
  - `getProgress(player)` returns `{ tutorialComplete, fightComplete }` for New, Loaded and Newer, and nil for Failed.
  - `canWrite(player)` is true when the session is loaded, writable, and `DataState == "Ready"`.
- **Autosave.** A Heartbeat accumulator ticks once a second.
  - Each loaded, writable session whose last save is `Data.AutosaveSeconds` old gets one save thread, dirty or not, so the lock's `at` is refreshed.
  - The thread sets `session.saving` while it runs. One save runs at a time per session, and none starts while the session is releasing.
  - Invariant, commented in Balance: `2 × Data.AutosaveSeconds < Data.LockStaleSeconds` (240 < 300).
- **The save transform** (autosave, SaveNow and release):
  - It writes only when `old` is a table whose `_lock` exists and whose `_lock.id == session.lockId`.
  - Otherwise it returns nil and marks the session lost: writable false, `DataState = "Unsaved"`, one NotSaved toast, and a warning ("lock missing or taken"). A nil lock also counts as taken, because another session has released the key since our last write.
  - The written value is a deep copy of the session profile with `_lock = { id = session.lockId, at = os.time() }`, or `_lock = nil` on release.
- **release(player)** (yields):
  - it sets `_releasing[player.UserId]` when it starts and clears it when it returns;
  - a loading session gets `leaving = true`, and release then waits (Heartbeat poll, within `Data.CloseBudgetSeconds`) until that load has returned. The load clears its own lock;
  - a second call while releasing waits for the first;
  - a writable session first waits for a running save (`session.saving`, within the same deadline), then makes one final save with `_lock = nil`;
  - a session that cannot be written writes nothing;
  - then the session is dropped. release returns only after the lock is cleared, or after the load resolved without one.
- **init()**:
  - chooses the mode;
  - asserts `PlayerSchema.DEFAULTS.loadout[slot.Field] == slot.Default` for every LoadoutSlots row;
  - starts the autosave;
  - binds `game:BindToClose(closeAll)`. closeAll returns at once in Memory mode. Otherwise it starts `release` for every session not already releasing, then waits for all of them up to `Data.CloseBudgetSeconds`. withRetry uses the remaining time as its deadline.
- **dev(op, ...)** is Studio only: it errors unless `RunService:IsStudio()`, and only Main's DevHooks reaches it.
  - `"Seed", userId, json`: merges `tutorialComplete`, `fightComplete`, `stats.shipsSunk` and `loadout.*` from the JSON into the stored profile (DEFAULTS when the store is empty) through the normal UpdateAsync. It runs only while no session exists for that user, and returns "seeded".
  - `"SeedLock", userId, ageSeconds`: for `ageSeconds >= 0`, sets the stored `_lock = { id = "dev-foreign", at = os.time() - ageSeconds }`. For `-1`, sets `_lock = nil`. Returns "locked" or "unlocked".
  - `"FailNext", n`: the next n acquire attempts throw.
  - `"SaveNow", player`: runs one save of that session now, with the autosave transform. Returns "saved", "refused" (lock missing or taken) or "no session".
  - `"PeekStore", userId`: returns the stored value as a JSON string. In Store mode this is a GetAsync in pcall.
  - `"Session", player`: returns `{ state, writable, dirty, outcome, lockId, loadout, tutorialComplete, fightComplete, shipsSunk }` as JSON.

**LoadoutService (ModuleScript) — ServerScriptService.Services.LoadoutService [M3]**
- **`init()`**:
  - registers `ShipRegistry.onShipPreparing(function(ship, player) LoadoutService.apply(ship, PlayerData.getLoadout(player)) end)`;
  - warns for any Figureheads row that has no `ServerStorage.ShipParts.Figureheads.<Id>`, and any Flags `EmblemId` that has no `ShipParts.FlagEmblems.<EmblemId>`.
- **`apply(ship, loadout)`** calls `applySlot` for each LoadoutSlots row with `loadout[slot.Field]`. It has two callers: step 7 (the anchored clone) and Main's joinData (the live ship after the load).
- **`applySlot(ship, slotId, optionId)`** applies one slot. ShipwrightService calls it for the one changed slot.
  - An unknown option Id is ignored with one warning.
  - Colours are `Color3.fromHex(row.Color)`: hex without '#', the AiRoutes convention.
  - **HullStripe:** `VoxelParts.setColor` on `HullStripePort` and `HullStripeStarboard`, single 1x2x48 Parts (checked in Studio).
  - **SailPattern:** the same on `SailFull`, `SailHalf` and `SailFurled`. Only the colour changes; ShipVisuals still owns their Transparency.
  - **Figurehead:** skip when `(ship:GetAttribute("FigureheadId") or slot.Default) == id`, so a default spawn costs nothing. Otherwise, in this order, so a missing source never leaves a ship without a figurehead:
    1. `local src = ShipParts.Figureheads:FindFirstChild(id)`. If it is nil, or it is not a Model holding a `Figurehead` UnionOperation, warn once and return. The ship is untouched.
    2. `local m = src:Clone(); m:PivotTo(ship.HullRoot.CFrame)`. The Model's WorldPivot is the Sloop frame.
    3. `local old = ship:FindFirstChild("Figurehead"); if old then old:Destroy() end`. Its RootWeld is parented to it and goes with it.
    4. `ShipRegistry.adoptPart(ship, m.Figurehead)`, in the same server frame as the PivotTo. adoptPart sets the collision group, Massless, CanCollide, CanQuery and CanTouch false, the RootWeld, Anchored to match HullRoot, and re-asserts ownership on a live ship.
    5. `m:Destroy()`, then `ship:SetAttribute("FigureheadId", id)`.
  - **Flag:** skip when `(ship:GetAttribute("FlagId") or slot.Default) == id`. Otherwise:
    - if the row has an `EmblemId`, resolve and clone `ShipParts.FlagEmblems.<EmblemId>` first. If it is missing or not a Model holding an `Emblem` UnionOperation, warn once and change nothing in this slot;
    - `setColor(ship.MastFlag, Color3.fromHex(row.Color))`;
    - destroy any old `Emblem` child;
    - with an emblem clone: `PivotTo(ship.HullRoot.CFrame)`, adopt its `Emblem` union the same way, and destroy the clone Model;
    - `ship:SetAttribute("FlagId", id)`.
- It never touches cannons, seats, joints, prompts or the hull. A ship keeps `RootWelds = BaseParts − 1 − 4`, with 175 BaseParts, or 176 with an emblem.
- Every row is a colour or a model Id. No Decal or Texture is ever used.

**ShipwrightService (ModuleScript) — ServerScriptService.Services.ShipwrightService [M3]**
- **`init()`**:
  - binds every ProximityPrompt named `ShipwrightPrompt` under `Workspace.Map`: `HarbormasterHut.Counter.ShipwrightPrompt` and `FigureheadDisplay.FigureheadPlinth.Plinth.ShipwrightPrompt`. It warns unless it finds 2;
  - sets `MaxActivationDistance = Shipwright.PromptMaxDistance`, `HoldDuration = 0` and `RequiresLineOfSight = false` on each;
  - connects the Shipwright_Equip handler, written exactly `Remotes.Shipwright_Equip.OnServerEvent:Connect(function(player: Player, slotIndex: unknown, optionIndex: unknown)`, the as-built HelmService and CannonService form. R1 matches the leaf `Shipwright_Equip` against ShipwrightController's `Remotes.Shipwright_Equip:FireServer(...)`; a local alias would read as an orphan handler. The parameter names contain no R3 reward word;
  - connects a Heartbeat poll at `Shipwright.CheckHz`.
- **Triggered**, in the standard prompt shape:
  1. `RateLimiter.allow(player, "ShipwrightPrompt")`;
  2. the BoardingService character guard passes, the humanoid is alive, and `SeatPart == nil`;
  3. `BoardingService.inReach(root, prompt.Parent, prompt.MaxActivationDistance)`;
  4. then `_openAt[player] = prompt.Parent` and the player attribute `ShipwrightOpen = true`. ShipwrightService is that attribute's only writer.
- **Poll.** For every entry in `_openAt`, close when the character guard fails, the humanoid is dead, or the root is farther than `Shipwright.MaxDistance` from that Part.
  - Close means `_openAt[player] = nil` and `ShipwrightOpen = false`.
  - `clear(player)` (called from Main's leave, so also on a DevHooks Rejoin) sets `_openAt[player] = nil` and, if `player.Parent == Players`, sets `ShipwrightOpen = false`. The client then closes the panel, and no stale open state survives a rejoin.
- **Shipwright_Equip** runs the ordered checks in the Data Flow row. The live apply is `pcall(LoadoutService.applySlot, ship, slot.Id, row.Id)`, for the one changed slot.
- There is no Shipwright_Buy handler, remote or stub until M4: remote-audit R1 fails any handler that no client fires.

**ShipwrightController (LocalScript) — StarterGui.ShipwrightGui.ShipwrightController [M3]**
- It wires ShipwrightGui and ShipwrightBeacon (UI Brief). Everything it does is a client-only visual.
  - It fires only `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)`, written exactly so, because R1 matches the remote by its leaf name.
  - It never decides ownership.
  - It requires Balance and Content only.
- **Open** on `ProximityPromptService.PromptTriggered` for a prompt named `ShipwrightPrompt`:
  - set `ShipwrightGui.Enabled = true`;
  - choose the tab from the prompt attribute `ShipwrightTab` (the Plinth's is "Figurehead"), or else the last tab (HullStripe the first time);
  - build the preview;
  - if `ShipwrightOpen` is still not true `Shipwright.OpenConfirmSeconds` later, close, because the server refused.
- **Close** on CloseButton, on `ShipwrightOpen` turning false, on `AtHelm` or `AtCannon` turning true, and on the local character's removal. Close only sets `Enabled = false`, so it needs no remote.
- **Tabs and options.**
  - The four slot tabs and CloseButton are built in Edit (UI Brief). Only the option tiles are cloned at run time.
  - Options is rebuilt per tab from `Content.LoadoutOptions[slot.Id]`: one clone of `OptionTemplate` per row, named by `row.Id`.
  - A row with an `Icon` shows the Glyph, on a Swatch of its `Color` when it has one (Flags) and on the plain tile when it has none (Figureheads). A row with no Icon shows only the Swatch (HullStripes, SailPatterns). Every tile shows the NameLabel (`row.DisplayName`).
  - `Check` ("✓") is visible only on the row that the `Loadout<SlotId>` attribute names.
  - In M3 every row is available: no lock, no price, no currency, no "?" tile.
- **Sending.**
  - A tap on the equipped tile does nothing.
  - Any other tap shows a pending ring and queues the pick as that slot's latest.
  - A sender fires at most one Equip every `Shipwright.SendGapSeconds` (0.35). That is well above the server's 0.2 s cooldown, so network jitter does not drop a paced send.
  - A pick the attribute has not confirmed within `Shipwright.PendingSeconds` snaps back to the ✓.
  - Tiles are dimmed and sending is off while `DataState ~= "Ready"`. `StatusIcon` ("💾✕") shows while `DataState == "Unsaved"`.
- **Preview** (the ShipPreview ViewportFrame, client-only).
  - It rebuilds on open, on a new own ship, and `Shipwright.PreviewRefreshSeconds` after any `Loadout<SlotId>` change.
  - Each rebuild destroys the old clone and clones `Workspace.Ships.Ship_<UserId>`. Your ship is PersistentPerPlayer, so it is always present for you; if it is absent, show nothing.
  - The clone is stripped **before it is parented anywhere**. A Clone() has no parent, so no tag signal has fired yet. In order:
    1. for the clone and every descendant: `for _, tag in inst:GetTags() do inst:RemoveTag(tag) end`. This drops `Ship`, `Interactable` and every other tag, so HudController.onShipAdded, ShipVisuals.bindShip and GuideView never see the preview. Otherwise parenting it would fire `Ship`'s InstanceAdded, and HudController would make it the own ship (HudController.client.luau:1213);
    2. `clone.Name = "PreviewShip"`, then `clone:SetAttribute("OwnerUserId", nil)` and `clone:SetAttribute("ShipId", nil)`;
    3. destroy every ProximityPrompt, BillboardGui, SurfaceGui, ParticleEmitter, Light, JointInstance and WeldConstraint;
    4. show SailFull and hide SailHalf and SailFurled; `PivotTo(CFrame.identity)`; then parent it to ShipPreview.
  - `PreviewCamera.CFrame = CFrame.lookAt(view.From, view.LookAt)`, using `Shipwright.PreviewViews[slot.Id]`, with FieldOfView `Shipwright.PreviewFieldOfView`.
  - The player's own camera is never touched and nothing animates, so reduced motion needs no branch.
- **Beacon.**
  - It creates the Attachment `ShipwrightBeaconPoint` under `workspace.Terrain` at `Shipwright.BeaconPosition` and adorns `PlayerGui.ShipwrightBeacon` to it.
  - `Enabled` is true only when all of these hold: the player is loaded, `FightComplete == true`, the panel is closed, the Shipwright has not been opened this session, and every `Loadout<SlotId>` equals its slot's Default.
  - It is a landmark icon, not a guide arrow.
>>>>>>> REPLACE

### P27 — Data Flow: the Shipwright rows
<<<<<<< FIND
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex, optionIndex` | rate limit; both integers; slot `1..#LoadoutSlots`; option in range; option Id owned; `ShipwrightOpen == true`; ServerMode Harbor or inside a SafeZone | profile.loadout update (PlayerData.update); then, if the player's ship exists, `LoadoutService.apply(ship, loadout)` on the live ship at once |
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | as Equip, plus: not owned; row `priceDoubloons > 0`; `doubloons >= price` inside the same UpdateAsync | deduct and add to owned in one update |
=======
| Shipwright_Equip [M3] | RemoteEvent | client -> server | `slotIndex: number` (into `Content.LoadoutSlots`, 1-4), `optionIndex: number` (into `Content.LoadoutOptions[slot.Id]`); extra arguments ignored | In order, silent on failure: 1) `RateLimiter.allow(player, "Shipwright_Equip")` is the first call, made on the raw payload 2) both values have `typeof == "number"`, `x == x` and `x % 1 == 0` (this rejects NaN and ±inf); slot in `1..#Content.LoadoutSlots`; option in `1..#Content.LoadoutOptions[slot.Id]` 3) the BoardingService character guard passes, the humanoid is alive, and `SeatPart == nil` 4) `_openAt[player]` (the server's own record of the prompt Part) exists, and the root is within `Shipwright.MaxDistance` of it right now. This is a fresh check, never only the attribute. The Counter and Plinth are on land, so no equip can come from the helm, a cannon or the sea 5) `ServerMode == "Harbor"` (the SafeZone branch is M5) 6) `PlayerData.canWrite(player)`: loaded, writable, DataState Ready 7) `PlayerData.isOwned(profile, slot, row)`: the slot default, or price 0 (true for every M3 row), or in the owned set; nothing is granted 8) `profile.loadout[slot.Field] ~= row.Id`, so equipping the equipped option is a no-op 9) the player's own ship (`ShipRegistry.getShip`) is not `Sinking` | `PlayerData.update` sets `loadout[slot.Field] = row.Id` in memory and republishes `Loadout<SlotId>`. It never yields; autosave, leave and BindToClose write the store. Then, if the ship exists, `pcall(LoadoutService.applySlot, ship, slot.Id, row.Id)` changes the live ship at once. With no ship (a respawn is pending), the next spawnFor step 7 applies it |
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | Equip checks 1-6, plus: not owned under `isOwned`; row `PriceDoubloons > 0`; `doubloons >= price`. Not created before M4: no instance, no handler, no stub (R1) | deduct the price and add to the owned set in one `PlayerData.update`, then an immediate save (M4 adds `PlayerData.saveNow` for bank and buy writes, one per key per `Data.AutosaveSeconds` window at most, and re-states it) |
>>>>>>> REPLACE

### P28 — Data Flow: the M3 pushes
<<<<<<< FIND
  - later: `Doubloons` [M4], and `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
=======
  - M3:
    - the player attributes `DataState` ("Loading" | "Ready" | "Unsaved") and `LoadoutHullStripe`, `LoadoutSailPattern`, `LoadoutFigurehead` and `LoadoutFlag` (row Ids). PlayerData is their only writer;
    - the player attribute `ShipwrightOpen` (ShipwrightService);
    - the ship attributes `FigureheadId` and `FlagId` (LoadoutService);
    - `Ui_Notify` gains ShipwrightReady and NotSaved.
    - The client never infers ownership: the GUI marks the equipped tile from these attributes only.
  - later: `Doubloons` [M4], and `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
>>>>>>> REPLACE

### P29 — Balance: the Cannon row's CannonTypes note
<<<<<<< FIND
It auto-loads after you sit, then reloads in 3 s. M3's Standard CannonTypes row is seeded from these |
=======
It auto-loads after you sit, then reloads in 3 s. M5's Standard CannonTypes row is seeded from these (CannonTypes moved from M3 to M5 in cycle 10) |
>>>>>>> REPLACE

### P30 — Balance: the M3 rows
<<<<<<< FIND
| RemoteCooldowns.Shipwright_Equip [M3] | number | 0.3 | RateLimiter | |
| Shipwright.MaxDistance [M3] | number | 14 | ShipwrightService | UI valid only at a counter |
| Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds [M3] | number | 3 / 1 / 120 / 300 / 10 | PlayerData | luau-notes pattern plus session lock |
=======
| RemoteCooldowns.Shipwright_Equip [M3] | number | 0.2 | RateLimiter (ShipwrightService) | about 0.6 × Shipwright.SendGapSeconds, so a jittered pair of paced sends still passes; at most 5 equips a second |
| RemoteCooldowns.ShipwrightPrompt [M3] | number | 0.5 | RateLimiter (ShipwrightService) | prompt spam guard |
| Shipwright.MaxDistance [M3] | number | 14 | ShipwrightService | an equip needs the root this close to the Part that opened the panel. It is 6 studs above PromptMaxDistance, so the panel never opens and closes at once |
| Shipwright.PromptMaxDistance / CheckHz [M3] | number | 8 / 4 | ShipwrightService | ShipwrightPrompt reach (players stand 3-5 studs from the Counter, and 6-7 in front of or behind the Plinth); the close poll |
| Shipwright.OpenConfirmSeconds / SendGapSeconds / PendingSeconds / PreviewRefreshSeconds [M3] | number | 1 / 0.35 / 1.5 / 0.25 | ShipwrightController | close if the server never confirms; one equip per gap, well above the 0.2 s cooldown; an unconfirmed tile snaps back; the preview re-clones once the server's change has replicated |
| Shipwright.ReadyToastDelaySeconds [M3] | number | 4 | TutorialService | "The Shipwright is open! 🎨" waits until "Practice ship sunk! ⚓" (Ui.ToastSeconds 3) has been read |
| Shipwright.BeaconPosition / BeaconMaxStuds [M3] | Vector3 / number | (-55.5, 24, 290) / 1200 | ShipwrightController | above the Counter and the hut roof; SparringWaters is about 715 studs away |
| Shipwright.PreviewFieldOfView [M3] | number | 40 | ShipwrightController | preview lens |
| Shipwright.PreviewViews [M3] | {[string]: {From: Vector3, LookAt: Vector3}} | HullStripe {(-60,14,-18), (0,5,4)}; SailPattern {(30,26,-75), (0,22,0)}; Figurehead {(-14,9,-56), (0,5,-34)}; Flag {(-18,45,-10), (0,42.5,0)} | ShipwrightController | a ship-local camera per tab (the bow is -Z; the sails face ±Z; the flag faces ±X). The ui-designer tunes them on captures |
| Data.StoreName / StudioStoreSuffix [M3] | string | "HoldFastPlayer_v1" / "_Studio_" | PlayerData | the store name is versioned once (kit hazard: PROFILE_KEY renames). Studio's Store mode appends the suffix and a tag, so no Studio session ever writes the launch store |
| Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds [M3] | number | 3 / 1 / 120 / 300 / 25 | PlayerData | the luau-notes retry (waits of 1 s, then 2 s; none after the last attempt) plus the session lock. Invariant 1: 2 × AutosaveSeconds < LockStaleSeconds (240 < 300), because every autosave refreshes the lock. Invariant 2: LockWaitSeconds > BudgetWaitSeconds + the retry waits + RetryAttempts × about 5 s per UpdateAsync (25 > 5 + 3 + 15), so a take-over happens only after a departing server's release has had its full retry window |
| Data.LockPollSeconds / CloseBudgetSeconds / BudgetWaitSeconds [M3] | number | 2 / 25 / 5 | PlayerData | re-read a held lock every 2 s until LockWaitSeconds, then take it over; BindToClose (and a load waiting on a same-server release) waits up to 25 of Roblox's 30 s; a save waits 5 s when the UpdateAsync budget is empty |
| Dev.StudioDataMode / StudioStoreTag [M3] | string | "Memory" / "main" | PlayerData | Studio only, used when ServerStorage has no DevDataMode or DevStoreTag attribute; live servers never read them |
>>>>>>> REPLACE

### P31 — Messages count
<<<<<<< FIND
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown. M2 adds 8 rows (14 in all). The words are kind: never kill, dead, enemy or destroy.
=======
- `Messages` [M1]: GatePassed, StepDone, CourseComplete, AnchorRaising, HarborFull, ReturnCooldown. M2 adds 8 rows (14 in all), and M3 adds 2 more (16). The words are kind: never kill, dead, enemy or destroy.
>>>>>>> REPLACE

### P32 — Messages rows
<<<<<<< FIND
  14. ShipBack "Your ship is back!"
=======
  14. ShipBack "Your ship is back!"
  15. ShipwrightReady "The Shipwright is open! 🎨" [M3]. TutorialService sends it Shipwright.ReadyToastDelaySeconds after a live FightComplete.
  16. NotSaved "Your progress won't be saved this time" [M3]. PlayerData sends it from markReady for an unsaved session, or when a save finds the lock missing or taken.
>>>>>>> REPLACE

### P33 — Content: the M3 tables
<<<<<<< FIND
- `CannonTypes` [M3]: sidegrades whose DPS is within ±15% at each one's preferred range.
  - Standard: damage 20, reload 3, speed 160, seeded from the M2 Cannon rows (gravity 60). M3 re-derives Long and Swivel against gravity 60.
  - Long: damage 16, reload 5, speed 230 (range)
  - Swivel: damage 8, reload 1.6, speed 140 (short)
- `LoadoutSlots` [M3]: HullStripe, SailPattern, Figurehead, Flag, CannonType.
- `HullStripes` [M3], rows `{Id, Color, PriceDoubloons}`: HarborBlue #2E6FB5 (free), CoralRed #D9534F, KelpGreen #3E8E5E, SunGold #E0A526. Color3 only, applied to the two HullStripe Parts. Prices are 0 in M3 and set in M4.
- `SailPatterns` [M3], rows `{Id, Color, PriceDoubloons}`: Canvas #F2EBDD (free), Sky #BFE3F5, Sunset #F6B38A. A solid Color3 on the sail Parts, with no Decal or Texture.
- `Figureheads` [M3], rows `{Id, PriceDoubloons}`: Gull (free), Dolphin, Turtle. The model is `ServerStorage.ShipParts.Figureheads.<Id>`.
- `Flags` [M3], rows `{Id, Color, EmblemId?, PriceDoubloons}`: Crew #2E6FB5 (free, no emblem), Star (#2E6FB5, emblem Star), Wave (#3E8E5E, emblem Wave). Emblems are voxel unions, never decals.
=======
- `CannonTypes` [M5; deferred from M3 in cycle 10]: sidegrades. They are not built in M3, and LoadoutSlots has no CannonType row. Before any build:
  - every reader takes the per-cannon row instead of Balance.Cannon:
    - CannonService's fire: speed, damage, and `readyAt = now + row.ReloadSeconds` from the type in effect at Fire. An equip never shortens a pending reload;
    - HullService's PracticeHit argument;
    - ShipVisuals' pips;
    - HudController's ReloadFill;
    - GuideView's aim coach, inside `_fight` with no new top-level local;
  - the slot stays locked to Standard until FightComplete, so the first fight is the tuned M2 one;
  - Long and Swivel are re-derived against gravity 60, with a stated DPS metric that includes the 3° aim-step window at the duel range and at each preferred range.
    - The cycle-3 numbers fail the ±15% rule: Long 16/5/230 and Swivel 8/1.6/140 give raw DPS 3.2 and 5.0 against Standard's 6.7.
    - Swivel at 140 studs/s lands short of the 70-stud duel;
  - the rows gain `PriceDoubloons`, with ownership in `ownedWeapons`;
  - Standard is seeded from the M2 Cannon rows.
- `LoadoutSlots` [M3], rows `{Id, Field, OwnedSet, Default, Icon}`, with the lookup `LoadoutSlotIndex`.
  - This is the one mapping from a slot to its profile field, owned set and default. ShipwrightService, LoadoutService, PlayerData and ShipwrightController all read it.
  - Rows:
    1. HullStripe, hullPaint, ownedCosmetics, HarborBlue, "🎨"
    2. SailPattern, sails, ownedCosmetics, Canvas, "⛵"
    3. Figurehead, figurehead, ownedCosmetics, Gull, "🐬"
    4. Flag, flag, ownedCosmetics, Crew, "🚩"
- `LoadoutOptions` [M3]: `{ HullStripe = HullStripes, SailPattern = SailPatterns, Figurehead = Figureheads, Flag = Flags }`. These are the same row lists, keyed by slot Id.
  - Every option row has the type `{Id, DisplayName, Color: string?, Icon: string?, EmblemId: string?, PriceDoubloons: number}`.
  - Colours are 6-digit hex without '#', as in AiRoutes.
- `HullStripes` [M3]: HarborBlue "Blue" 2E6FB5; CoralRed "Coral" D9534F; KelpGreen "Kelp" 3E8E5E; SunGold "Gold" E0A526. Colour only (no Icon), applied to the two HullStripe Parts.
- `SailPatterns` [M3]: Canvas "Canvas" F2EBDD; Sky "Sky" 7FC4EC; Sunset "Sunset" F6B38A. Colour only (no Icon).
  - Sky was BFE3F5 before cycle 10, too close to Canvas on a phone. The ui-designer judges the new value on a capture.
  - Each is a solid colour on the three sail Parts, with no Decal or Texture.
- `Figureheads` [M3]: Gull "Gull" 🐦; Dolphin "Dolphin" 🐬; Turtle "Turtle" 🐢. Icon only (no Color).
  - The model is `ServerStorage.ShipParts.Figureheads.<Id>`.
  - FigureheadSeahorse.json exists but has no row in M3.
- `Flags` [M3]: Crew "Plain" 🚩 2E6FB5 (no emblem); Star "Star" ★ 2E6FB5 (EmblemId Star); Wave "Wave" 〰 3E8E5E (EmblemId Wave). Icon and Color: the tile shows the glyph on a swatch of the flag colour, so Crew and Star differ although they share a colour. Emblems are voxel unions, never decals.
- Every M3 row has `PriceDoubloons = 0`. M4 sets prices and deletes the last assert below.
- Content asserts at require time. A bad row stops the boot, and the playtester's Test 8 sees it:
  - each LoadoutSlots row has a non-empty `LoadoutOptions[slot.Id]` that contains its Default;
  - Ids are unique across the four option lists (TideEvents already names the flag "Star");
  - every Color matches `^%x%x%x%x%x%x$`;
  - every PriceDoubloons is 0 [M3 only].
>>>>>>> REPLACE

### P34 — Player Data
<<<<<<< FIND
## Player Data
- **Store:** `HoldFastPlayer_v1` (created in M3), key `u_<UserId>`, `UpdateAsync` only. M1 and M2 are session-only: M2's FightStep, FightComplete, PracticeHits and ShipsSunk too. M3 can save `tutorialComplete` and `stats.shipsSunk`, which are already in schema v1.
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
=======
## Player Data
- **Store:** `HoldFastPlayer_v1` (`Data.StoreName`), key `u_<UserId>`, `UpdateAsync` only.
  - The first M3 join on a live server creates it.
  - Studio uses the in-memory store, or `HoldFastPlayer_v1_Studio_<tag>` in its Store mode. It never uses the launch store (PlayerData, Mode).
  - M3 saves `tutorialComplete`, `fightComplete`, `stats.shipsSunk` and `loadout`. FightStep, PracticeHits and the ShipsSunk attribute stay session-only.
- **Schema v1** (`ServerScriptService.Services.PlayerSchema`, `local SCHEMA_VERSION = 1`):
  - `SCHEMA_VERSION: number = 1` (in DEFAULTS it is written `SCHEMA_VERSION = SCHEMA_VERSION`, never a digit literal)
  - `doubloons: number = 0`
  - `tutorialComplete: boolean = false`
  - `fightComplete: boolean = false` (cycle 10; see Unsure)
  - `graduated: boolean = false`
  - `loadout = { hullPaint = "HarborBlue", sails = "Canvas", figurehead = "Gull", flag = "Crew", cannonType = "Standard" }`.
    - Each of the first four holds an Id from its LoadoutSlots row's options. `hullPaint` keeps its name and holds a `HullStripes` Id.
    - `cannonType` stays "Standard" until CannonTypes lands (M5).
  - `ownedCosmetics: {[string]: true} = {HarborBlue, Canvas, Gull, Crew}`
  - `ownedWeapons = {Standard = true}`
  - `stats = { voyagesBanked = 0, chestsBanked = 0, valueBanked = 0, timesRobbed = 0, robberies = 0, shipsSunk = 0, protectedVoyagesLeft = 3 }`
  - `loginDay: number = 0`, `loginStreak: number = 0`
  - `receipts: {[string]: number} = {}` (the M6 ledger)
  - `_lock: {id: string, at: number}?`. It is not in DEFAULTS, and only the lock code writes it. `id` is the session's lockId, `SESSION_ID .. ":" .. GUID`, made fresh for every load.

  Every field through M6 exists in v1, so later milestones need no migration.
- **Load outcomes** (PlayerData.load):
  - **New:** the store held nothing. This is the only path that writes defaults (in Studio, a DevSeedJson seed instead, as Loaded).
  - **Loaded:** migrate, reconcile, lock.
  - **Failed:** every retry errored, the value was corrupt, its SCHEMA_VERSION was not a positive integer, a migration was missing, or there is no store. The session is unsaved, runs on defaults, and never writes anything.
  - **Newer:** a profile from a newer build. It is shown but never written.
  - **Left:** the player left, or the session was superseded, mid-load. The lock is cleared.
  - A load first waits for any release of the same user still running in this server.
  - A held lock is re-read every `Data.LockPollSeconds` and taken over after `Data.LockWaitSeconds` (25 s). A lock older than `Data.LockStaleSeconds` is taken at once.
- **Session lock:** `_lock = { id = session.lockId, at = os.time() }`.
  - Every autosave refreshes `at`.
  - Every save and release writes only when the stored `_lock` exists and its id equals the session's lockId. A missing lock counts as taken. If the lock is missing or taken, that session stops saving (DataState "Unsaved").
  - A release waits for the session's running save, then makes one final write that clears the lock, so a quick rejoin never waits.
- **Writes:** in memory through `PlayerData.update`, which never yields. The store is written only at join (the acquire), every `Data.AutosaveSeconds`, on leave (after the despawn) and in BindToClose.
- **Hard rule:**
  - Unbanked cargo, carried items and floating loot never appear in any profile.
  - Every profile write goes through `PlayerData.update`, and only these call it:
    - ShipwrightService (`loadout`);
    - TutorialService (`tutorialComplete`, `fightComplete`; set true only, never back);
    - HullService (`stats.shipsSunk += 1` per sink credit);
    - BankService from M4, and ShopService and ReceiptService from M6.
  - The reviewer greps the `PlayerData.update` call sites against this list. PlayerData's own dev ops and the DevSeedJson seed write only in Studio.
  - Every write adds to, or spends from, the profile of the writer's own session. A salvage credit is an additive write to the victim's own profile, made by the server that holds their session.
  - `stats.shipsSunk` is farmable, because the practice ship respawns. It must never feed a reward, a renown tier or a leaderboard until a design says so.
- **Client view:** the player attributes `DataState` and `Loadout<SlotId>` only, for display. Ownership is never replicated or trusted in M3; the server's `isOwned` is the authority.
- **Migration:** none, because this is a new store.
- **Schema-guard:**
  - When the step-4 mirror holds `src-mirror/ServerScriptService/Services/PlayerSchema.luau`, the Game Master sets `gamemaster/foreman.json` `dataSchemaFile` to that path and re-runs mirror-gate, expecting no S0 or S1.
  - Never point it at PlayerData.luau: once a snapshot exists, its lock and retry code would trip S2 on every fix.
  - `mirror-gate` never writes `releases/.schema-snapshot.json`, and Hold Fast stages by Path B, so S2 and S3 stay inert until the Game Master adds a reviewed snapshot step (next_planned). Until then, every cycle report says "schema-guard: S0/S1 only (no snapshot)".
- **Unsure:** no. Adding `fightComplete` to v1 is safe because no v1 profile exists anywhere:
  - no mirrored script has ever called a DataStore (a grep of `gamemaster/src-mirror/` for DataStore finds none);
  - the staged HOLD FAST v82 saves nothing;
  - the one Studio probe (2026-09-27) read a never-written key.

  The Game Master records this in decisions.md. From the first live join on, any shape change needs SCHEMA_VERSION 2 and `MIGRATIONS[1]`.
>>>>>>> REPLACE

### P35 — HarbormasterHut: Counter and Sign
<<<<<<< FIND
    - `Counter`: Part at world x -56..-55, y 5..8, z 286..294 (centre (-55.5,6.5,290)), CanCollide true. The M3 `ShipwrightPrompt` is parented here.
    - `Sign`: Part at world x -52..-51, y 14..17, z 286..294, with an optional SurfaceGui `SignGui` holding the TextLabel `SignLabel` (Text "SHIPWRIGHT", set in Edit by the world-builder; no client or player writes it).
=======
    - `Counter`: Part at world x -56..-55, y 5..8, z 286..294 (centre (-55.5,6.5,290)).
      - CanCollide true. This is an explicit override of the two-class rule, as for HelmPedestal, because the Counter closes the hut front.
      - Tag `Interactable` with `InteractKind = "Shipwright"` [M3].
      - Child `ShipwrightPrompt` [M3]: ActionText "🎨 Shipwright", ObjectText "", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 8 (`Shipwright.PromptMaxDistance`), RequiresLineOfSight false, ClickablePrompt true, with no `OwnerOnly` and no filter attribute.
      - Players stand on the hut floor at x -55..-52, 3-4 studs away.
    - `Sign`: Part at world x -52..-51, y 14..17, z 286..294, with an optional SurfaceGui `SignGui` holding the TextLabel `SignLabel`. Its Text is "🎨 SHIPWRIGHT" (the icon is new in M3), set in Edit by the world-builder; no client or player writes it.
>>>>>>> REPLACE

### P36 — Later zones: FigureheadDisplay and ShipParts
<<<<<<< FIND
- **HarborCove additions [M3]:** `FigureheadDisplay` (a Model) holding a `FigureheadPlinth` pivoted at `CFrame.new(-47,4,305)` (plinth top Y 7, x -54..-40, z 302..308).
  - `Plinth` holds the `ShipwrightPrompt`.
  - Three display figureheads (Gull, Dolphin, Turtle): clone each `ServerStorage.ShipParts.Figureheads.<Id>` **Model** and call `PivotTo` on the Model (never on the bare union) at `CFrame.new(-47 + dx, 5, 339.5)` for dx = -5, 0, 5.
    - The Model's WorldPivot is the Sloop frame, so the figurehead (Sloop-frame y 2..7, z -37..-32) lands at y 7..12, z 302.5..307.5 on the plinth.
    - They face -Z, toward the pier, and stay anchored.
  - Total: +5 parts.
- **ShipParts [M3]** (ServerStorage):
  - `Figureheads.Gull` is cloned from the template's `Figurehead` union. Every `WeldConstraint` and `JointInstance` descendant is destroyed, because the cloned RootWeld would still point at the template's HullRoot. The union is then wrapped in a Model whose `WorldPivot` is the template HullRoot CFrame.
  - Dolphin, Turtle and the `FlagEmblems` Star and Wave are built from their JSONs in the Sloop frame at the template build pivot, unioned, and wrapped the same way.
=======
- **HarborCove additions [M3]:** `FigureheadDisplay`, a Model directly under `Workspace.Map.HarborCove`, with ModelStreamingMode Atomic and WorldPivot `CFrame.new(-47,4,305)`. The world-builder builds it with chunk m3c (Build Order, M3).
  - **Parenting.** FigureheadPlinth and the three display Models are direct children of FigureheadDisplay. The display's WorldPivot is set last, after its children are parented, because a new Model takes its first part's bounding-box centre as its pivot.
  - **`FigureheadPlinth`** (a Model), built from FigureheadPlinth.json in **parts** mode at pivot `CFrame.new(-47,4,305)`:
    - `Plinth`: 14x3x6, x -54..-40, y 4..7, z 302..308. It is the prompt holder;
    - `PlinthTrim`: 16x1x8, x -55..-39, y 4..5, z 301..309;
    - both Anchored, CanCollide true, CanQuery true, and CanTouch false, set by the chunk (parts mode leaves Part defaults).
    - The footprint touches only BeachMain (top Y 4). It clears Crate2 by 2.5 studs and the hut colliders by 4 (checked read-only in Studio).
  - **The Plinth's prompt.** `Plinth` carries the tag `Interactable` (`InteractKind = "Shipwright"`) and a `ShipwrightPrompt` exactly like the Counter's, plus the prompt attribute `ShipwrightTab = "Figurehead"`. The two prompts are 17.3 studs apart, so at most one is in reach.
  - **Three display figureheads**, the Models `DisplayGull`, `DisplayDolphin` and `DisplayTurtle`. Each is a clone of the `ServerStorage.ShipParts.Figureheads.<Id>` **Model**, renamed; the union inside keeps the name `Figurehead`. Call `PivotTo` on the Model (never on the bare union) at `CFrame.new(-47 + dx, 5, 339.5)`, for dx = -5, 0 and 5.
    - The Model's WorldPivot is the Sloop frame, so the unions land centred at (-52,9.5,305), (-47,9.5,305) and (-42,9,305), sizes 4x5x5, 4x5x5 and 4x4x5. They sit on the plinth top (y 7), flush with its ends, facing -Z toward the pier.
    - They are Anchored, with CanCollide, CanQuery and CanTouch false and CollisionGroup Default. Being CanQuery false, they never appear in a spatial query.
  - Total: +5 parts (Workspace 164).
- **ShipParts [M3]** (ServerStorage), built by the world-builder's chunk m3a (Build Order, M3):
  - **`Figureheads.Gull`**: the template's `Figurehead` union, cloned.
    - Every `WeldConstraint` and `JointInstance` descendant is destroyed, because the cloned RootWeld would still point at the template's HullRoot.
    - The union is parented into a new Model named Gull, and the Model's `WorldPivot` is set **after** that. A new Model takes its first part's bounding-box centre as its pivot.
  - **`Figureheads.Dolphin`, `Figureheads.Turtle`, `FlagEmblems.Star` and `FlagEmblems.Wave`** are built with `VoxelBuilder.build(model, { parent = Workspace.ShipPartsBuild, pivot = <template HullRoot CFrame>, mode = "union" })`. The root Model already has `WorldPivot = pivot` and no PrimaryPart (VoxelBuilder.luau:207).
  - **Every Model and union:**
    - no Model has a PrimaryPart;
    - every union has SmoothPlastic keys, UsePartColor false, CanCollide, CanQuery and CanTouch false, Anchored, and CollisionGroup Default;
    - a fallback (a Model named Figurehead or Emblem) is never shipped: the builder destroys the ShipParts attempt and reruns m3a, twice more at most, and then stops and reports.
  - **Expected union boxes** in the Sloop frame:
    - Gull and Dolphin: (4,5,5) at (0,4.5,-34.5);
    - Turtle: (4,4,5) at (0,4,-34.5);
    - Star and Wave: (4,3,4) at (0,42.5,0).
>>>>>>> REPLACE

### P37 — Tags: Interactable
<<<<<<< FIND
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) / Seat (CannonSeat, CanCollide false) [M2] / Part (BailHatch, CanCollide true) [M2] | HarborCove Bollards (4, +4 at M5) + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]) | 12 in Edit from M2 (7 before), counted outside ServerStorage.M2TemplateBackup while it exists; +4 at M5; +8 per spawned player ship, 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" | markers(), playtester | world-builder |
=======
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) / Seat (CannonSeat, CanCollide false) [M2] / Part (BailHatch, CanCollide true) [M2] / Part (Counter, Plinth; CanCollide true) [M3] | HarborCove Bollards (4, +4 at M5), HarbormasterHut.Counter and FigureheadDisplay.FigureheadPlinth.Plinth [M3] + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]) | 14 in Edit from M3 (12 in M2, 7 before); +4 at M5; +8 per spawned player ship, 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" / "Shipwright" [M3] | markers(), playtester | world-builder |
>>>>>>> REPLACE

### P38 — Prompt attributes
<<<<<<< FIND
Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt and BankPrompt [M4]. It is never set on StealPrompt, PickupPrompt or ShipwrightPrompt.
=======
Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt and BankPrompt [M4]. It is never set on StealPrompt, PickupPrompt or ShipwrightPrompt. [M3] `ShipwrightTab: string = "Figurehead"` is set on the Plinth's ShipwrightPrompt only, and ShipwrightController opens that tab.
>>>>>>> REPLACE

### P39 — UI Brief: the Shipwright UI
<<<<<<< FIND
  - Every button is at least 0.12 of screen height, and nothing interactive sits in either CoreGui corner. There is no TextBox.

## Signature Moments
=======
  - Every button is at least 0.12 of screen height, and nothing interactive sits in either CoreGui corner. There is no TextBox.

- **M3 Shipwright UI (cycle 10).**
  ```
  ShipwrightGui (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 5)   [M3]
    ShipwrightController  LocalScript
    Panel          Frame Pos (0.31,0.27) Size (0.48,0.69)   (x 0.31..0.79, y 0.27..0.96)
      ShipPreview  ViewportFrame Pos (0,0) Size (1,0.45), Active false   (y 0.27..0.58); child Camera PreviewCamera = its CurrentCamera
      SlotTabs     Frame Pos (0,0.47) Size (1,0.20), UIListLayout Horizontal   (y 0.594..0.732)
        HullStripe, SailPattern, Figurehead, Flag   TextButton Size (0.2,1), Text = the LoadoutSlots Icon (built in Edit, named by slot Id)
        CloseButton  TextButton Size (0.2,1) "✕", LayoutOrder last (built in Edit)
      Options      Frame Pos (0,0.70) Size (1,0.26), UIListLayout Horizontal   (y 0.753..0.932)
        OptionTemplate  TextButton Size (0.25,1), Visible false
          Swatch     Frame Pos (0.1,0.06) Size (0.8,0.55)   (rows with a Color)
          Glyph      TextLabel Pos (0.1,0.06) Size (0.8,0.55), drawn above Swatch   (rows with an Icon: 🐦 🐬 🐢 🚩 ★ 〰)
          NameLabel  TextLabel Pos (0,0.66) Size (1,0.30)   DisplayName; UITextSizeConstraint MinTextSize 14
          Check      TextLabel "✓" Pos (0.68,0) Size (0.32,0.32), Visible false
        <one clone per option row at run time, named by the row Id>
      StatusIcon   TextLabel "💾✕" Pos (0.02,0.02) Size (0.12,0.12), Visible false   (DataState Unsaved)
  ShipwrightBeacon  BillboardGui (StarterGui sibling, ResetOnSpawn false, AlwaysOnTop true, Size UDim2.fromOffset(56,56), LightInfluence 0, Enabled false; MaxDistance = Shipwright.BeaconMaxStuds, set by the controller)
    BeaconGlyph  TextLabel "🎨" Size (1,1), on a disc (UICorner 0.5)
  ```
  - **Sizes.**
    - A tab is 0.096 x 0.138 of the screen, and a tile is 0.12 x 0.18: about 81x54 and 101x70 px at 844x390. Every target is at least 0.12 of screen height.
    - The panel stays clear of both CoreGui corners (x ≥ 0.31, and nothing above y 0.27) and of the jump button (x ≤ 0.79).
    - Landscape only, like the rest of the HUD.
  - **Tiles.** A row with an Icon shows the Glyph, on its Swatch when the row also has a Color (Flags). A row with no Icon shows only the Swatch (stripes, sails). Figureheads have no Color, so their Swatch is hidden.
  - **While Enabled:** HudController hides ActionButton, ReturnButton and GuideLayer; TutorialPanel, Toast, CompassBar and HullGauge stay. The preview sits inside the panel, so the player's camera is never taken.
  - **Script-owned:** Enabled, the option tile clones, Check, the Swatch colour and visibility, the Glyph and NameLabel text, the pending ring, the dimming, StatusIcon.Visible, the preview clone and PreviewCamera, and every ShipwrightBeacon property. The tabs and CloseButton are built in Edit and are never cloned.
  - **ui-designer styles:**
    - the panel (#3A3F45 at 0.2 transparency), UICorner and UIStroke;
    - the selected tab, the equipped tile's amber #FFB43B ring and the pending ring;
    - GothamBold with MinTextSize 14;
    - one `UIAnimations` LocalScript for ShipwrightGui (hover and press only);
    - the ShipPreview's Ambient and LightColor.
    - They also judge the four `Shipwright.PreviewViews` and the Sky swatch on captures, and propose Balance or Content values.
  - **Kid safety:**
    - pick-from-list only: no TextBox and no colour picker;
    - no price, currency, lock, "?" tile, silhouette, odds, spin or reveal animation;
    - an equip shows a tick and the preview, never a flash.

## Signature Moments
>>>>>>> REPLACE

### P40 — Signature Moment 5
<<<<<<< FIND
   - Built by: HullService, AiShipService and ShipVisuals (scripter), and the template cannons (world-builder).

## Connection Point
=======
   - Built by: HullService, AiShipService and ShipVisuals (scripter), and the template cannons (world-builder).

5. **The reveal [M3].**
   - Trigger: a tap on a new option in the Shipwright panel.
   - What happens: within about half a second the ✓ jumps to the tapped tile, your real ship changes (stripes, sails, figurehead or flag emblem), and the preview window redraws it, framed on the part that changed.
   - Aftermath: the ship is yours, and it is still yours next visit.
   - Built by: ShipwrightService and LoadoutService (scripter), ShipwrightController and the preview (scripter; the look is the ui-designer's), and ShipParts and FigureheadDisplay (world-builder).

## Connection Point
>>>>>>> REPLACE

### P41 — Script Modifications: the later list
<<<<<<< FIND
  - LoadoutService: `setColor` on single Parts; `FindFirstChild` before destroying Figurehead or Emblem; Model clones pivoted then adopted; runs at spawn and on the live ship.
  - ShipwrightService: two ShipwrightPrompts; Equip applies live.
=======
  - LoadoutService [M3, cycle 10]: see Scripts Detail (onShipPreparing at step 7, applySlot with the source resolved before the old part is destroyed, FigureheadId and FlagId, never cannons).
  - ShipwrightService [M3, cycle 10]: two ShipwrightPrompts, the nine Equip checks, one applySlot per equip, and clear() writes ShipwrightOpen false.
  - M3 also:
    - adds PlayerSchema, PlayerData and ShipwrightController (Scripts Detail);
    - changes Main, ShipRegistry, TutorialService, CourseService, HullService, HudController and ShipVisuals, as listed under each in Scripts Detail;
    - leaves GuideRules, GuideView and GuideTrail unchanged.
>>>>>>> REPLACE

### P42 — Progression Arc
<<<<<<< FIND
- **M3 Shipwright:** make the ship yours with a hull stripe, sails, figurehead, flag and cannon type. It persists.
=======
- **M3 Shipwright:** make the ship yours with a hull stripe, sails, figurehead and flag emblem, all free and all shown at once. The look persists, and so do your tutorial and your first fight. Cannon types move to M5.
>>>>>>> REPLACE

### P43 — Build Order: M3 Customize
<<<<<<< FIND
- **M3 "Customize"** (C-HYBRID):
  - Waits for FigureheadDolphin/Turtle, FigureheadPlinth and FlagStar/FlagWave.
  - Build `ShipParts.Figureheads`: the Gull cloned from the template's union with every WeldConstraint and JointInstance destroyed, wrapped in a Model whose WorldPivot is the template's HullRoot CFrame. Build `ShipParts.FlagEmblems` the same way. Every Figurehead and Emblem must be a real union. The ServerStorage count check reads `ShipParts parts=5 unions=5 joints=0`, with the Sloop unchanged at 175.
  - Build PlayerData (schema v1), LoadoutService (spawn and live), ShipwrightService + ShipwrightGui, the prompts on `HarbormasterHut.Counter` and `FigureheadDisplay.FigureheadPlinth.Plinth`, and the display figureheads (Model clones, Model `PivotTo`).
  - Proof: the loadout persists across a rejoin, and an equip changes the live ship at once.
=======
- **M3 "Customize" (cycle 10, C-HYBRID; Workspace +5, ServerStorage ShipParts +5, template unchanged)**
  0. **Game Master** (repo, then Studio Edit):
     - Verify that `node src/hold-fast/check-specs.mjs` (in `T-Interactive/shared-assets/voxel/`) reports 0 FAIL in 134 checks.
     - Install `ServerStorage.VoxelKit` (step 0c) with VoxelBuilder and the StringValues FigureheadDolphin, FigureheadTurtle, FigureheadPlinth, FlagStar and FlagWave.
     - Read the start state:
       - Workspace holds 159 BaseParts;
       - the ServerStorage count check reads `Sloop parts=175 unions=15 joints=174 | ShipParts missing | LootModels missing | ProjectileParts parts=2 unions=0 joints=0`;
       - Interactable 12 and Remotes 4;
       - ServerStorage has no `DevSeedJson`, `DevDataMode` or `DevStoreTag` attribute.

  Steps 1 (world-builder) and 2 (luau-scripter) run in parallel. The scripter's play-session checks wait for the world-builder's report, because they need ShipParts.

  1. **world-builder**, in Edit. The report reads `TOTAL PART COUNT: 164 / 250` and `TAGGED OBJECTS:` Interactable 14.
     - a. **ShipParts.** Run chunk m3a in one `execute_luau`; expect `0 problems`. Then run chunk m3b; expect `5 models ok | 0 problems`.
       - Then the ServerStorage count check must read `Sloop parts=175 unions=15 joints=174 | ShipParts parts=5 unions=5 joints=0 | LootModels missing | ProjectileParts parts=2 unions=0 joints=0`.
       - If m3a reports problems or errors: destroy `ServerStorage.ShipParts` and `Workspace.ShipPartsBuild` if present, and run m3a again, twice more at most. Then stop and report. Never ship a fallback.
     - b. **FigureheadDisplay.** Run chunk m3c in one `execute_luau`. Expect exactly:
       - `DisplayGull@-52.00,9.50,305.00 size=4,5,5 | DisplayDolphin@-47.00,9.50,305.00 size=4,5,5 | DisplayTurtle@-42.00,9.00,305.00 size=4,4,5` (each centre ± 0.05);
       - `query=Workspace.Map.HarborCove.FigureheadDisplay.FigureheadPlinth.Plinth` and nothing else. The box `CFrame.new(-47,8.6,305)`, `Vector3.new(16,7,8)` (y 5.1..12.1) only ever returns Plinth: the display unions are CanQuery false, PlinthTrim ends at y 5, and BeachMain's top is y 4;
       - `pivot=-47, 4, 305`.
       - If m3c errors, destroy `Workspace.Map.HarborCove.FigureheadDisplay` if present and run it again once.
     - c. **Prompts and tags.** Add the two ShipwrightPrompts (Counter and Plinth, per their blocks). Tag both holders `Interactable` with `InteractKind = "Shipwright"`, and leave the Counter CanCollide true. Set the SignLabel Text to "🎨 SHIPWRIGHT".
     - d. **Finish.** `Workspace.ShipPartsBuild` is gone, Workspace holds 164, and the Sloop is unchanged.
  2. **luau-scripter**, in this order:
     1. Balance and Content: the M3 rows, with Content's asserts passing.
     2. `ReplicatedStorage.Remotes.Shipwright_Equip` (a RemoteEvent), and nothing else: no Shipwright_Buy.
     3. PlayerSchema, PlayerData, ShipRegistry (onShipPreparing and step 7), LoadoutService, ShipwrightService, TutorialService, CourseService, HullService, Main.
     4. In Edit, `StarterGui.ShipwrightGui` (with its four tabs and CloseButton built in Edit) and `StarterGui.ShipwrightBeacon` (UI Brief). Then ShipwrightController, HudController and ShipVisuals.
     - Report `SCHEMA MODULE: ServerScriptService.Services.PlayerSchema`.
     - Verify:
       - 31 scripts sit at the Service Architecture paths, each `--!strict`;
       - PlayerSchema contains the exact line `local SCHEMA_VERSION = 1` and no other `SCHEMA_VERSION = <digit>` (DEFAULTS uses `SCHEMA_VERSION = SCHEMA_VERSION`);
       - `GetDataStore` appears only inside a PlayerData function body (script_grep), never at module scope;
       - ShipwrightService connects `Remotes.Shipwright_Equip.OnServerEvent:Connect(` and ShipwrightController fires `Remotes.Shipwright_Equip:FireServer(`, both written exactly so;
       - HudController compiles with loadstring plus 10 extra top-level locals, and GuideView, GuideRules and GuideTrail are unchanged (GuideView stays at 189);
       - after the world-builder's step 1, a play session boots with no error. Within 5 s:
         - ServerStorage reads `PlayerDataMode = "Memory"` and `ServerStorage.DevHooks` exists;
         - the player reads `DataState = "Ready"`, `TutorialStep = 1` and `LoadoutHullStripe = "HarborBlue"`;
         - `Ai_1` has no FigureheadId or FlagId attribute and no Emblem;
       - the data drills D1-D8 (PLAY-TEST WALKTHROUGH, Customize walkthrough) each read as written. The scripter reports every drill's line;
       - the M2 checks and the GuideRules check still return `0 failed`;
       - **kid-safety greps**, each pattern on its own (script_grep takes Luau patterns), expecting 0 hits outside comments: `ProcessReceipt`, `MarketplaceService`, `PromptProductPurchase`, `PolicyService`, `Shipwright_Buy`, `TextBox`, `Decal`, `Texture`, `loadstring`. The cycle-9 Health greps stay at 0 too.
  3. **Game Master:**
     - Step 4.9 must read `VoxelKit gone, 0 stray`.
     - Once the step-4 mirror holds `src-mirror/ServerScriptService/Services/PlayerSchema.luau`, set `gamemaster/foreman.json` `dataSchemaFile` to that path and re-run mirror-gate. Expect no S0 and no S1. Pass the reviewer the line `schema-guard: S0/S1 only (no snapshot)`.
  4. **luau-reviewer.** Focus:
     - **Data safety:**
       - the five load outcomes; defaults written only on New; Failed and Newer never written; a non-integer SCHEMA_VERSION and a missing migration are Failed;
       - a fresh lockId per load; a load waits for a same-server release of the same user;
       - the save transform writes only when the stored lock exists and equals the session's lockId (a nil lock is refused);
       - release waits for a running save and for a loading session's load; the take-over only after LockWaitSeconds; the leaving or superseded load clears its lock; autosave refreshes the lock;
       - every transform non-yielding, resetting its outcome at its top, and safe to run more than once; MemoryStore stores only a non-nil result;
       - BindToClose finishing within CloseBudgetSeconds, and a no-op in Memory mode;
       - `pcall(store.UpdateAsync, store, ...)` everywhere (E4), and no DataStore call at module scope;
       - Memory mode, DevSeedJson, DevDataMode and DevStoreTag only under `RunService:IsStudio()`, and Studio never opening `HoldFastPlayer_v1`;
       - deep copies in and out (no aliasing of DEFAULTS or the session), and reconcile per field;
       - `local SCHEMA_VERSION = 1` in PlayerSchema only.
     - **Writers:** every `PlayerData.update` call site against the Player Data writer list; TutorialService sets its flags true only; the ShipsSunk attribute is never seeded.
     - **Shipwright_Equip:** the nine checks in order, with the rate limit first; the fresh distance check against `_openAt`; isOwned with the default rule; the no-op; the Sinking refusal; no ownership write; one `applySlot` per equip.
     - **Structure:**
       - no require cycle (ShipRegistry never requires LoadoutService or PlayerData);
       - step 7 in pcall never aborts a spawn, and spawnAi never runs onShipPreparing;
       - LoadoutService resolves the new source before destroying the old Figurehead or Emblem;
       - Main's join order: spawn first, load in task.spawn, start after the load (the safeCall closures), one Heartbeat, then markReady;
       - Main's leave order: release last, in task.spawn unless awaited;
       - ShipwrightService.clear writes ShipwrightOpen false;
       - DevHooks (with its "busy" guards) and `PlayerData.dev` exist only under IsStudio, and no remote reaches them.
     - **Kid safety:** nothing sold, no buy remote, no TextBox, no price or currency, no random or mystery tile. R1 and R3 are clean.
     - **Client:**
       - HudController's DataState gate (no 8/8 or 5/5 flash on a restore), GuideLayer hidden while the panel is open, and its one new top-level local;
       - ShipVisuals' guard against a restored CourseComplete;
       - the preview clone carries no tag, no OwnerUserId and no ShipId before it is parented, is named PreviewShip, and has no prompts, GUIs or joints.
  5. **ui-designer:**
     - Style ShipwrightGui and ShipwrightBeacon per the UI Brief, at 1651x1153, and at 844x390 if the emulator allows.
     - Check the targets, the corners, the panel against the thumb zones, the preview framings, the Sky swatch against Canvas, the Flag glyphs on their swatches, and the beacon at 60 and at 700 studs.
     - Add ShipwrightGui's UIAnimations.
  6. **roblox-playtester:**
     - **Test 1:**
       - the 5 new scripts;
       - `Remotes.Shipwright_Equip`, and no Shipwright_Buy;
       - `ServerStorage.ShipParts`: Figureheads Gull, Dolphin and Turtle; FlagEmblems Star and Wave;
       - `Workspace.Map.HarborCove.FigureheadDisplay`: FigureheadPlinth with Plinth and PlinthTrim, plus DisplayGull, DisplayDolphin and DisplayTurtle, each holding one `Figurehead` union;
       - both ShipwrightPrompts, `StarterGui.ShipwrightGui` (with SlotTabs.HullStripe, SailPattern, Figurehead, Flag and CloseButton) and `StarterGui.ShipwrightBeacon`;
       - no VoxelKit, no ShipPartsBuild and no DevHooks in Edit.
     - **Test 2:** every new or changed script has substance.
     - **Test 3:**
       - ShipwrightController fires Shipwright_Equip, and ShipwrightService handles it;
       - Main's REQUIRED_REMOTES names it;
       - Content has 16 Messages, 4 LoadoutSlots, and 4/3/3/3 option rows.
     - **Test 4:**
       - chunk m3b;
       - the display unions by their own Position and Size (step 1b values), and `GetPartBoundsInBox(CFrame.new(-47,8.6,305), Vector3.new(16,7,8))` returning exactly Plinth;
       - the Counter still CanCollide true, and the M1 gangplank raycasts unchanged.
     - **Test 5:** ShipwrightGui is Scale-sized; every button is at least 0.12 of screen height and outside both CoreGui corners; there is no TextBox anywhere in StarterGui.
     - **Test 6:**
       - tag counts: Interactable 14, and Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1, Buoy 9 and CameraPoint 4 unchanged;
       - both prompts: ActionText "🎨 Shipwright", HoldDuration 0, MaxActivationDistance 8, RequiresLineOfSight false, no OwnerOnly;
       - the Plinth prompt's `ShipwrightTab = "Figurehead"`;
       - the M3 Balance rows at their defaults, and Content's asserts passing.
     - **Test 7:** Workspace holds 164 BaseParts excluding Terrain; the ServerStorage count check (step 1a); the kid-safety greps; mirror-gate PASS with dataSchemaFile set (no S0 or S1); no `DevSeedJson`, `DevDataMode` or `DevStoreTag` attribute on ServerStorage.
     - **Test 8:**
       - a clean boot in Memory mode: ServerStorage `PlayerDataMode = "Memory"`, and the player's `DataState = "Ready"` within 5 s;
       - the cycle-9 Ai_1 and collision-group checks;
       - `Workspace.Ships.Ai_1` has no Emblem and no FigureheadId.
  7. **Walkthrough** ("Customize walkthrough (M3, cycle 10)" in PLAY-TEST WALKTHROUGH). computer-player and roblox-playtester are read-only: they never invoke DevHooks, fire remotes or set attributes. So the order is:
     - a. **Game Master: data drills D1-D8**, in one play session on the Memory store, with no Dev attribute set. Then stop play. A drill that misses is a finding for the luau-scripter.
     - b. **Game Master, in Edit:** set the Part A seed, `ServerStorage:SetAttribute("DevSeedJson", '{"tutorialComplete":true,"fightComplete":true,"stats":{"shipsSunk":1}}')`.
     - c. **computer-player call 1: Part A**, the kid path on the Memory store. Round budget 40, wall clock 30 min.
     - d. **Game Master, in Edit:** clear DevSeedJson. Re-run the read-only DataStore probe (a GetAsync on a never-written key). If it returns error 7, skip e and f, and the report says "persistence proven on the Memory store only". Otherwise set `DevDataMode = "Store"`, `DevStoreTag = "c10r<n>"` (c10r1 for the first Part B run this cycle, then c10r2 and so on; never reuse a tag, and record it in the report), and the Part B seed in DevSeedJson.
     - e. **computer-player call 2: Part B session 1.** Round budget 20, wall clock 30 min. Its session ends with the Stop that runs BindToClose.
     - f. **Game Master: Part B session 2**, the read-only rejoin proof. Then stop play, clear all three attributes (`SetAttribute(name, nil)`), and confirm they are gone.
     - The M1 and Fight walkthroughs are not re-run as a whole: drill D1 reads the fresh-player start, drill D2 reads the restored fight chain, and the playtester re-runs the M2 checks. The Game Master adds them back if a changed script (TutorialService, CourseService, HullService, Main, HudController) draws a review finding.
  8. **Game Master:**
     - Pre-flight additions, for the roblox-publisher prompt and the step-8 checklist:
       - `ServerStorage.VoxelKit` absent;
       - `Workspace.ShipPartsBuild` absent;
       - the ShipParts count check;
       - `ServerStorage.DevHooks` absent in Edit;
       - no `DevSeedJson`, `DevDataMode` or `DevStoreTag` attribute on ServerStorage.
     - decisions.md: schema v1 gains `fightComplete` before any profile exists; M3's ownership rule (the default and price 0 count as owned, and nothing is granted); CannonType deferred to M5; Studio never writes the launch store; a per-load lock id and LockWaitSeconds 25.
     - next_planned:
       - a reviewed Foreman `schema-snapshot` step after STAGED (with `tests/gates.test.mjs`), so S2 and S3 run from M4;
       - a mooring or home verb (M4, with the bank);
       - CannonTypes (M5) with the named readers;
       - `props: GHOST` on FigureheadDolphin, FigureheadTurtle and FigureheadSeahorse in the voxel kit;
       - GuideTrail's worldRoute routing around named world obstacles such as the plinth and the hut (LOW).

  Chunk m3a (ShipParts; Edit; after VoxelKit is installed):
    ```lua
    local SS = game:GetService("ServerStorage")
    local VB = require(SS.VoxelKit.VoxelBuilder)
    assert(not SS:FindFirstChild("ShipParts"), "ShipParts already exists: destroy it first")
    local leftover = workspace:FindFirstChild("ShipPartsBuild")
    if leftover then leftover:Destroy() end
    local sloop = SS.ShipTemplates.Sloop
    local PIVOT = sloop.HullRoot.CFrame
    local build = Instance.new("Folder")
    build.Name = "ShipPartsBuild"
    build.Parent = workspace
    local root = Instance.new("Folder")
    root.Name = "ShipParts"
    local figs = Instance.new("Folder")
    figs.Name = "Figureheads"
    figs.Parent = root
    local flags = Instance.new("Folder")
    flags.Name = "FlagEmblems"
    flags.Parent = root
    local function finish(u)
    	u.CanCollide = false
    	u.CanQuery = false
    	u.CanTouch = false
    	u.Anchored = true
    	u.CollisionGroup = "Default"
    end
    local gull = sloop.Figurehead:Clone()
    for _, d in gull:GetDescendants() do
    	if d:IsA("WeldConstraint") or d:IsA("JointInstance") then d:Destroy() end
    end
    local gullModel = Instance.new("Model")
    gullModel.Name = "Gull"
    gull.Parent = gullModel
    gullModel.WorldPivot = PIVOT -- after parenting: a new Model takes its first part's box as pivot
    finish(gull)
    gullModel.Parent = figs
    local problems = {}
    for _, r in { { "FigureheadDolphin", "Dolphin", "Figurehead", figs }, { "FigureheadTurtle", "Turtle", "Figurehead", figs },
    	{ "FlagStar", "Star", "Emblem", flags }, { "FlagWave", "Wave", "Emblem", flags } } do
    	local ok, m = pcall(VB.build, VB.decode(SS.VoxelKit[r[1]].Value), { parent = build, pivot = PIVOT, mode = "union" })
    	if not ok then
    		table.insert(problems, r[1] .. " errored: " .. tostring(m))
    	else
    		local u = m:FindFirstChild(r[3])
    		if u and u:IsA("UnionOperation") and #m:GetChildren() == 1 then
    			m.Name = r[2]
    			finish(u)
    			m.Parent = r[4]
    		else
    			table.insert(problems, r[1] .. " fell back")
    			m:Destroy()
    		end
    	end
    end
    root.Parent = SS
    build:Destroy()
    return #problems .. " problems " .. table.concat(problems, "; ")
    ```
  Chunk m3b (ShipParts verify; Edit):
    ```lua
    local SS = game:GetService("ServerStorage")
    local PIVOT = SS.ShipTemplates.Sloop.HullRoot.CFrame
    local sp = SS:FindFirstChild("ShipParts")
    if not sp then return "MISSING ShipParts" end
    local expect = {
    	{ "Figureheads", "Gull", "Figurehead", Vector3.new(4, 5, 5), Vector3.new(0, 4.5, -34.5) },
    	{ "Figureheads", "Dolphin", "Figurehead", Vector3.new(4, 5, 5), Vector3.new(0, 4.5, -34.5) },
    	{ "Figureheads", "Turtle", "Figurehead", Vector3.new(4, 4, 5), Vector3.new(0, 4, -34.5) },
    	{ "FlagEmblems", "Star", "Emblem", Vector3.new(4, 3, 4), Vector3.new(0, 42.5, 0) },
    	{ "FlagEmblems", "Wave", "Emblem", Vector3.new(4, 3, 4), Vector3.new(0, 42.5, 0) },
    }
    local function near(a, b) return (a - b).Magnitude <= 0.01 end
    local problems, ok = {}, 0
    for _, e in expect do
    	local folder = sp:FindFirstChild(e[1])
    	local m = folder and folder:FindFirstChild(e[2])
    	local u = m and m:FindFirstChild(e[3])
    	if not (m and m:IsA("Model") and #m:GetChildren() == 1 and u and u:IsA("UnionOperation")) then
    		table.insert(problems, e[2] .. " shape")
    	else
    		local bad = {}
    		local pv = m.WorldPivot
    		local at = PIVOT:PointToObjectSpace(u.Position)
    		if m.PrimaryPart ~= nil then table.insert(bad, "PrimaryPart") end
    		if not (near(pv.Position, PIVOT.Position) and near(pv.LookVector, PIVOT.LookVector) and near(pv.UpVector, PIVOT.UpVector)) then table.insert(bad, "pivot") end
    		if not near(u.Size, e[4]) then table.insert(bad, "size " .. tostring(u.Size)) end
    		if not near(at, e[5]) then table.insert(bad, "at " .. tostring(at)) end
    		if u.CanCollide or u.CanQuery or u.CanTouch or not u.Anchored or u.UsePartColor then table.insert(bad, "props") end
    		if #u:GetChildren() > 0 then table.insert(bad, "children") end
    		if #bad > 0 then table.insert(problems, e[2] .. ": " .. table.concat(bad, ",")) else ok += 1 end
    	end
    end
    return ok .. " models ok | " .. #problems .. " problems " .. table.concat(problems, "; ")
    ```
  Chunk m3c (FigureheadDisplay build and verify; Edit; after m3a and m3b pass):
    ```lua
    local SS = game:GetService("ServerStorage")
    local VB = require(SS.VoxelKit.VoxelBuilder)
    local cove = workspace.Map.HarborCove
    assert(not cove:FindFirstChild("FigureheadDisplay"), "FigureheadDisplay already exists: destroy it first")
    assert(SS:FindFirstChild("ShipParts"), "run m3a first")
    local PIVOT = CFrame.new(-47, 4, 305)
    local display = Instance.new("Model")
    display.Name = "FigureheadDisplay"
    display.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
    local plinth = VB.build(VB.decode(SS.VoxelKit.FigureheadPlinth.Value), { pivot = PIVOT, mode = "parts" })
    plinth.Name = "FigureheadPlinth"
    for _, name in { "Plinth", "PlinthTrim" } do
    	local p = plinth:FindFirstChild(name)
    	assert(p and p:IsA("BasePart"), name .. " missing")
    	p.Anchored = true
    	p.CanCollide = true
    	p.CanQuery = true
    	p.CanTouch = false -- parts mode leaves the Part default (true)
    end
    plinth.Parent = display
    for i, id in { "Gull", "Dolphin", "Turtle" } do
    	local m = SS.ShipParts.Figureheads[id]:Clone()
    	m.Name = "Display" .. id -- the union inside keeps the name Figurehead
    	m:PivotTo(CFrame.new(-47 + (i - 2) * 5, 5, 339.5)) -- the Model, never the bare union
    	local u = m.Figurehead
    	u.Anchored = true
    	u.CanCollide = false
    	u.CanQuery = false
    	u.CanTouch = false
    	u.CollisionGroup = "Default"
    	m.Parent = display
    end
    display.WorldPivot = PIVOT -- last: a new Model takes its first part's box as pivot
    display.Parent = cove
    local out = {}
    for _, name in { "DisplayGull", "DisplayDolphin", "DisplayTurtle" } do
    	local u = display[name].Figurehead
    	table.insert(out, string.format("%s@%.2f,%.2f,%.2f size=%d,%d,%d", name, u.Position.X, u.Position.Y, u.Position.Z, u.Size.X, u.Size.Y, u.Size.Z))
    end
    local hits = {}
    for _, h in workspace:GetPartBoundsInBox(CFrame.new(-47, 8.6, 305), Vector3.new(16, 7, 8)) do
    	table.insert(hits, h:GetFullName())
    end
    return table.concat(out, " | ") .. " | query=" .. table.concat(hits, ",") .. " | pivot=" .. tostring(display.WorldPivot.Position)
    ```
>>>>>>> REPLACE

### P44 — Part Budget: the M3 slice
<<<<<<< FIND
**M2 slice (cycle 9):**
=======
**M3 slice (cycle 10):**
- **Workspace in Edit:** 164 BaseParts, excluding Terrain (159 + Plinth + PlinthTrim + 3 display figureheads). The world-builder reports `TOTAL PART COUNT: 164 / 250`.
- **ServerStorage:** the Sloop at 175 (unchanged), ShipParts 5 (3 figureheads and 2 emblems, all unions), ProjectileParts 2.
- **A player ship** is 175, or 176 with the Star or Wave emblem, which is adopted at spawn and on equip. A figurehead swap replaces one union with another. The practice ship never gets a loadout, so it stays 175.
- **Runtime peak:**
  - one player: 164 + 176 + 175 + 24 + 6 + 4 = 549;
  - four berths: 164 + 4 × 176 + 175 + 24 + 4 × 6 + 4 = 1,095 of 2,800.
- **Client-only, outside the budget:** the preview clone inside ShipPreview (a ViewportFrame, not the world), the beacon and the trail.
- The 2,800 total and the 254 reserve are unchanged: the HarborCove additions row already carries M3's 5 parts, and the player-ship row already counts the emblem.

**M2 slice (cycle 9):**
>>>>>>> REPLACE

### P45 — Walkthrough: the Cycle 10 note
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 9 (M2).** The quality gate runs this M1 walkthrough first, as a regression: steps 1-10, then the Proof snippet (step 11's first action).
=======
## PLAY-TEST WALKTHROUGH
**Cycle 10 (M3).** The quality gate runs "Customize walkthrough (M3, cycle 10)" at the end of this section, in the order given by Build Order M3 step 7:
- the Game Master's data drills;
- computer-player Part A on the Memory store;
- Part B, a rejoin on a Studio DataStore.

The cycle's goal and proof are the M3 ones. The M1 and Fight walkthroughs below are not re-run as a whole (Build Order M3, step 7).

**Cycle 9 (M2).** The quality gate runs this M1 walkthrough first, as a regression: steps 1-10, then the Proof snippet (step 11's first action).
>>>>>>> REPLACE

### P46 — The M3 walkthrough
<<<<<<< FIND
## Risk Areas
- **HIGH: walking on a moving deck (re-decided in cycle 4, bug #14).**
=======
### Customize walkthrough (M3, cycle 10)
**Goal:** play a returning player who finished the fight. Find the Shipwright, give your ship a new stripe, sails, figurehead and flag, and see each change on the ship at once. The same look must come back after a rejoin: in-server on the Memory store (drill D3), and across a real Stop and Play on a Studio DataStore (Part B).

**Proof (Part A, computer-player's win signal):** the player attributes `LoadoutHullStripe`, `LoadoutSailPattern`, `LoadoutFigurehead` and `LoadoutFlag` on `Players.<name>`.
- Expected values: `CoralRed`, `Sunset`, `Dolphin` and `Star`, within 3 s of the last step (Part A step 10).
- The ship must match:
  - stripes d9534f, and SailFull, SailHalf and SailFurled f6b38a;
  - the Figurehead is a Dolphin union at (0,4.5,-34.5), and there is one Emblem at (0,42.5,0);
  - 176 BaseParts and 171 RootWelds;
  - HullRoot is server-owned.
- PlayerData (ServerScriptService.Services.PlayerData) sets the attributes; LoadoutService sets the ship.
- Persistence proofs: drill D3 (Memory rejoin and respawn), and Part B session 2 (DataStore rejoin), with the same reads for their looks.
- Read everything with the Loadout snippet (`execute_luau`, `datamodel_type: "Server"`). It only reads.

Loadout snippet (Server), used at every M3 read:
```lua
local SS = game:GetService("ServerStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local function a(inst, name) return if inst then tostring(inst:GetAttribute(name)) else "-" end
local function hex(name)
	local part = ship and ship:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part.Color:ToHex() else "-"
end
local parts, welds, motors, figs, emblems, fig, emblem, owner = 0, 0, 0, 0, 0, "-", "-", "-"
if ship then
	local root = ship:FindFirstChild("HullRoot")
	for _, d in ship:GetDescendants() do
		if d:IsA("BasePart") then parts += 1
		elseif d:IsA("WeldConstraint") and d.Name == "RootWeld" then welds += 1
		elseif d:IsA("Motor6D") then motors += 1 end
	end
	for _, c in ship:GetChildren() do
		if c.Name == "Figurehead" then figs += 1 elseif c.Name == "Emblem" then emblems += 1 end
	end
	local f = ship:FindFirstChild("Figurehead")
	if root and f and f:IsA("BasePart") then
		local l = root.CFrame:PointToObjectSpace(f.Position)
		local w = f:FindFirstChild("RootWeld")
		fig = string.format("%s@%.2f,%.2f,%.2f size=%d,%d,%d weld=%s", f.ClassName, l.X, l.Y, l.Z, f.Size.X, f.Size.Y, f.Size.Z,
			tostring(w ~= nil and w:IsA("WeldConstraint") and w.Part0 == root))
	end
	local e = ship:FindFirstChild("Emblem")
	if root and e and e:IsA("BasePart") then
		local l = root.CFrame:PointToObjectSpace(e.Position)
		emblem = string.format("%.2f,%.2f,%.2f", l.X, l.Y, l.Z)
	end
	if root and root:IsA("BasePart") then owner = if root:GetNetworkOwner() then "player" else "server" end
end
local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local health = if hum then string.format("%d/%d", hum.Health, hum.MaxHealth) else "-"
return string.format("mode=%s data=%s | stripe=%s sails=%s figure=%s flag=%s | port=%s stbd=%s sail=%s half=%s furled=%s flagColor=%s figId=%s flagId=%s fig=%s figs=%d emblem=%s emblems=%d | parts=%d welds=%d motors=%d owner=%s | tutStep=%s tut=%s fightStep=%s fight=%s course=%s gate=%s sunkAttr=%s open=%s health=%s",
	tostring(SS:GetAttribute("PlayerDataMode")), a(p, "DataState"),
	a(p, "LoadoutHullStripe"), a(p, "LoadoutSailPattern"), a(p, "LoadoutFigurehead"), a(p, "LoadoutFlag"),
	hex("HullStripePort"), hex("HullStripeStarboard"), hex("SailFull"), hex("SailHalf"), hex("SailFurled"), hex("MastFlag"),
	a(ship, "FigureheadId"), a(ship, "FlagId"), fig, figs, emblem, emblems,
	parts, welds, motors, owner,
	a(p, "TutorialStep"), a(p, "TutorialComplete"), a(p, "FightStep"), a(p, "FightComplete"), a(p, "CourseComplete"), a(p, "CourseGate"), a(p, "ShipsSunk"), a(p, "ShipwrightOpen"), health)
```

**Dev calls** (Server; the Game Master and the luau-scripter only). `ServerStorage.DevHooks` exists only in a Studio play session. Each call is one `execute_luau`, for example:
```lua
local p = game:GetService("Players"):GetPlayers()[1]
return game:GetService("ServerStorage").DevHooks:Invoke("Rejoin", p.Name)
```
- Signatures:
  - `Invoke("Rejoin", p.Name, seedJson?)`, which returns "busy" while DataState is Loading;
  - `Invoke("Respawn", p.Name)`, which returns "busy" while the character is seated, at the helm, at a cannon or aboard;
  - `Invoke("SeedLock", p.UserId, ageSeconds)`, where -1 clears the stored lock;
  - `Invoke("FailNext", n)`;
  - `Invoke("SaveNow", p.Name)`;
  - `Invoke("PeekStore", p.UserId)`;
  - `Invoke("Session", p.Name)`.
- `Rejoin` returns "started". Then poll the Loadout snippet until it reads `data=Ready` or `data=Unsaved`.
- Never `require` PlayerData from execute_luau. The MCP's VM holds its own copy of every module, not the game's.

**Controls (M3):**
- **E** triggers the nearest shown prompt ("🎨 Shipwright"). `ShipHud.ActionButton` does the same.
- **Buttons**, under `Players.<name>.PlayerGui.ShipwrightGui.Panel`:
  - the tabs `SlotTabs.HullStripe`, `SlotTabs.SailPattern`, `SlotTabs.Figurehead` and `SlotTabs.Flag`;
  - `SlotTabs.CloseButton`;
  - the option tiles `Options.<RowId>` (for example `Options.CoralRed`). A tile exists only while its tab is shown.
- **Navigation:**
  - the Counter stand point is (-52, 5, 290), on the hut floor;
  - the far point is (-30, 4, 290), on the beach;
  - the Plinth stand point is (-47, 4, 312), north of the display.
  - character_navigation paths round Barrel2 and Crate2.

**Hazards per zone:** Workspace.Map.HarborCove: none. Nothing in M3 touches a character, and the harbor path is flat and dry.

**Data drills (Game Master; the luau-scripter runs them first in its verification).** One play session on the Memory store, with no Dev attribute set on ServerStorage:
- **D1. Fresh start.** Start play. Within 10 s:
  - the snippet reads `mode=Memory data=Ready`, `tutStep=1 tut=false fight=false`, the loadout HarborBlue/Canvas/Gull/Crew, and `parts=175 figId=nil`;
  - Server: `ReplicatedStorage.Remotes.Shipwright_Equip` is a RemoteEvent, `Remotes:FindFirstChild("Shipwright_Buy")` is nil, and `Workspace.Ships.Ai_1` has no FigureheadId and no Emblem;
  - Client: `ShipHud.TutorialPanel.Visible = true`, with StepCounter "1/8".
- **D2. Returning players.**
  - Call Dev `Rejoin` with the seed `{"tutorialComplete":true,"fightComplete":false}`. Expect `tutStep=9 fightStep=1 fight=false course=true gate=4 sunkAttr=0`, TutorialPanel showing "1/5", GuideCue `World:Gangplank`, and `PlayerGui.ShipwrightBeacon.Enabled = false`.
  - Then call Dev `Rejoin` with `{"fightComplete":true}`. Within 3 s: `data=Ready tutStep=9 tut=true fightStep=6 fight=true course=true gate=4 sunkAttr=0`. Client, 1 s later: TutorialPanel hidden, GuideCue `Off`, the beacon on, and the Toast showing no gate or step text.
- **D3. Persistence on the Memory store.**
  - Call Dev `Rejoin` with `{"loadout":{"hullPaint":"CoralRed","sails":"Sunset","figurehead":"Dolphin","flag":"Star"}}`. Within 3 s the four Loadout attributes read CoralRed/Sunset/Dolphin/Star, and the live ship matches the Proof reads (`parts=176 welds=171 owner=server`). This proves joinData's apply on the live ship.
  - Call Dev `Respawn`. Within 2 s a new `Ship_<UserId>` stands at the same berth with the same look and `parts=176`. This proves spawnFor step 7.
  - Call Dev `Rejoin` with no seed. Within 3 s: `data=Ready`, the same look, and `tut=true fight=true`.
  - Call Dev `PeekStore`. It shows `"hullPaint":"CoralRed"`, `"sails":"Sunset"`, `"figurehead":"Dolphin"`, `"flag":"Star"`, `"tutorialComplete":true` and `"fightComplete":true`, with a `_lock` whose id starts with a GUID and differs from the one before the rejoin (Dev `Session` shows the lockId).
- **D4. Refusals.** From the Client datamodel, fire `Remotes.Shipwright_Equip:FireServer(...)` with `(9, 1)`, `(1, 99)`, `(1.5, 1)`, `("1", 1)`, `(0/0, 1)` and `(1, 3)` (valid, but the panel was never opened), 0.5 s apart. After 1 s the loadout is unchanged.
- **D5. Failed load and recovery.**
  - Call Dev `FailNext 3`, then `Rejoin`. Within 12 s: `data=Unsaved`, the loadout reads the defaults, and the ship shows 2e6fb5 stripes. Dev `Session` shows `writable=false`. Dev `SaveNow` returns "no session" or "refused", and `PeekStore` is unchanged from D3.
  - Call Dev `Rejoin`. Expect `data=Ready` and CoralRed/Sunset/Dolphin/Star again: the failed session wrote nothing.
- **D6. A missing lock.** Call Dev `SeedLock <UserId> -1`, then `SaveNow`. It returns "refused", the snippet reads `data=Unsaved`, and `PeekStore` still has no `_lock` and the D3 look. Then call `Rejoin`: `data=Ready`, with the lock back.
- **D7. Fresh foreign lock.** Call Dev `SeedLock <UserId> 0`, then `Rejoin`.
  - The release refuses to write over the foreign lock, and the console shows a warning.
  - The new load waits: `data=Loading` at +5 s and at +20 s, and `data=Ready` by +35 s.
  - PeekStore's `_lock.id` is no longer "dev-foreign".
- **D8. Stale lock.** Call Dev `SeedLock <UserId> 400`, then `Rejoin`. Expect `data=Ready` within 3 s: a stale lock is taken at once.

Then stop play. Any drill that misses is a finding for the luau-scripter, at the severity of the Risk it covers (D3, D5, D6 and D7 are HIGH).

**Steps, Part A (computer-player call 1; Memory store; the gate).** Before it, the Game Master has set `ServerStorage.DevSeedJson` to `{"tutorialComplete":true,"fightComplete":true,"stats":{"shipsSunk":1}}` in Edit. computer-player only reads, navigates, presses keys and clicks.
1. **Start as a returning player.** Start play. Within 5 s:
   - the snippet reads `mode=Memory data=Ready tutStep=9 tut=true fightStep=6 fight=true course=true gate=4 sunkAttr=0`, the loadout HarborBlue/Canvas/Gull/Crew, and `parts=175`;
   - Client: TutorialPanel is hidden, GuideLayer's GuideCue reads `Off`, and `PlayerGui.ShipwrightBeacon.Enabled = true`.
2. **Find the Shipwright.** Navigate to (-52, 5, 290). Client: ActionButton is visible with Text "🎨 Shipwright".
3. **Open.** Press E. Within 1 s:
   - Server: `open=true`;
   - Client: `ShipwrightGui.Enabled = true`, `ShipHud.ActionButton.Visible = false`, `ShipHud.GuideLayer.Visible = false`, `ShipwrightBeacon.Enabled = false`, and `Panel.Options.HarborBlue.Check.Visible = true`;
   - Client: `Panel.ShipPreview` holds a Model named `PreviewShip` with no tags (`#GetTags() == 0` on it and every descendant) and no `OwnerUserId` attribute, and no instance tagged `Ship` is a descendant of PlayerGui.
   - Take one screen_capture. The panel sits low and centred, and the preview shows your ship's port side.
4. **Stripe.** Click `Panel.Options.CoralRed`. Within 1 s:
   - `stripe=CoralRed port=d9534f stbd=d9534f`;
   - Client: `Options.CoralRed.Check.Visible = true` and `Options.HarborBlue.Check.Visible = false`.
5. **Sails.** Click `Panel.SlotTabs.SailPattern`, then `Panel.Options.Sunset`.
   - Within 1 s: `sails=Sunset sail=f6b38a half=f6b38a furled=f6b38a`.
   - Take one screen_capture: the preview shows the full sail in Sunset.
6. **Figurehead.** Click `Panel.SlotTabs.Figurehead`, then `Panel.Options.Dolphin`. Within 1 s:
   - `figure=Dolphin figId=Dolphin fig=UnionOperation@0.00,4.50,-34.50 size=4,5,5 weld=true figs=1`;
   - `parts=175 welds=170 motors=4 owner=server`.
7. **Flag.** Click `Panel.SlotTabs.Flag`, then:
   - `Options.Star`: `flag=Star flagId=Star flagColor=2e6fb5 emblem=0.00,42.50,0.00 emblems=1 parts=176 welds=171`;
   - `Options.Wave`: `flagColor=3e8e5e emblems=1 parts=176`;
   - `Options.Star` again.
   - Space the clicks at least 1 s apart.
8. **Close and walk away.**
   - Click `Panel.SlotTabs.CloseButton`. Within 0.5 s ShipwrightGui.Enabled is false, ActionButton and GuideLayer are back, and the snippet still reads the real ship (`parts=176`).
   - Navigate to (-30, 4, 290). Within 1 s of arriving, `open=false`.
9. **The Plinth.** Navigate to (-47, 4, 312) and press E. Within 1 s: `open=true`, ShipwrightGui.Enabled is true on the Figurehead tab (`Panel.Options.Dolphin` exists and its `Check.Visible = true`). Click `Panel.SlotTabs.CloseButton`.
10. **Proof read.** Run the snippet: `stripe=CoralRed sails=Sunset figure=Dolphin flag=Star`, the ship as in the Proof, `owner=server`, and `health` equal to its max. Quote it verbatim in GOAL VERIFICATION.
11. **Kid safety.** Run `scripts/ClientUiQuery.luau` (Client): there is no TextBox. At every read, `health` shows Health equal to MaxHealth.
12. Stop play.

**Steps, Part B (Studio DataStore).** waiting_on_aiden #9 records that its DataStore half was resolved on 2026-09-27 (Studio Access to API Services is on). The Game Master's read-only probe must pass first (Build Order M3, step 7d).
1. **(Game Master, not the player; in Edit.)** Set `DevDataMode = "Store"`, `DevStoreTag = "c10r<n>"` (the next unused tag) and `DevSeedJson = '{"tutorialComplete":true,"fightComplete":true,"loadout":{"hullPaint":"KelpGreen","sails":"Sky","figurehead":"Turtle","flag":"Wave"}}'`.
2. **(computer-player call 2, session 1.)** Start play. Within 35 s (normally 5): `mode=DataStore data=Ready tutStep=9 tut=true fight=true`, KelpGreen/Sky/Turtle/Wave, and the ship reads `port=3e8e5e sail=7fc4ec figId=Turtle fig=UnionOperation@0.00,4.00,-34.50 flagColor=3e8e5e emblem=0.00,42.50,0.00 parts=176`. The seed was written through the acquire into `HoldFastPlayer_v1_Studio_c10r<n>`.
3. **(computer-player.)** Navigate to (-52, 5, 290), press E, click `Panel.SlotTabs.HullStripe`, then `Panel.Options.SunGold`. Expect `stripe=SunGold port=e0a526`. This is call 2's win signal.
4. **(computer-player.)** Stop play; BindToClose releases the session. Wait for Edit.
5. **(Game Master, session 2: the Part B proof.)** Start play. Within 35 s (normally 5), before any movement:
   - `mode=DataStore data=Ready tutStep=9 tut=true fight=true course=true`;
   - the loadout reads SunGold/Sky/Turtle/Wave, with `port=e0a526`. The seed was not re-applied, because the store already held the key;
   - Client: TutorialPanel is hidden and GuideCue reads `Off` at the first read.
   - If the stripe reads KelpGreen while the other three are right, Studio's Stop did not run the BindToClose save. Report a MEDIUM issue, and pass Part B on the three seeded values.
   - A read at 5 s that shows `data=Loading` is the lock take-over after a Stop that did not release. It must read Ready by 35 s.
6. **(Game Master, not the player.)** Stop play. In Edit, clear all three attributes (`SetAttribute(name, nil)`) and confirm they are gone.

**Abort if** any of these happens (a build failure, not a player failure):
- the snippet reads `mode=DataStore` in the drills or Part A, or anywhere without `DevDataMode = "Store"`;
- `DataState` is missing, or stays `Loading` for more than 40 s;
- 2 s after a click, an equip has changed the profile but not the ship, or the reverse;
- `owner=player`, `parts` other than 175 or 176, or `welds ~= parts − 5`;
- a DevHooks call errors ("DevHooks" missing means Main did not create it: a scripter fix);
- `Remotes.Shipwright_Buy` exists, or a TextBox appears;
- the preview clone carries a tag or `OwnerUserId`, or the HUD loses the real ship after the panel opens;
- Humanoid.Health is below MaxHealth, the console shows a script error at server start, or a loop repeats an error.

## Risk Areas
- **HIGH: walking on a moving deck (re-decided in cycle 4, bug #14).**
>>>>>>> REPLACE

### P47 — Risk Areas: the M3 data risks
<<<<<<< FIND
- **LOW [M3]: DataStore in Studio.** Resolve the store lazily inside a `pcall`, with an in-memory fallback.
=======
- **HIGH [M3]: player data loss or overwrite.**
  - Decisions:
    - five load outcomes, and defaults are written only when the store holds nothing;
    - Failed and Newer sessions never write, and a corrupt value is never overwritten;
    - every load has its own lockId, and a load waits for a same-server release of the same user;
    - every save and release writes only while the stored lock exists and is this session's (a missing lock counts as taken); autosave refreshes the lock; a release waits for a running save; a held lock is taken over only after LockWaitSeconds (25 s, longer than a departing server's worst-case release);
    - every transform is non-yielding and safe to run more than once;
    - the release runs after the despawn, and BindToClose saves everyone within 25 s;
    - there is no memory fallback outside Studio;
    - every store call is `pcall(store.UpdateAsync, ...)` with retries, and the store is resolved lazily;
    - the saved shape sits in PlayerSchema under schema-guard (S0/S1 now; S2/S3 once a snapshot step exists).
  - Proof: drills D3-D8 (the round trip, injected failures, a missing lock, fresh and stale locks) and Part B (a real Stop and Play).
- **MEDIUM [M3]: Studio writes and walkthrough state.**
  - Studio runs on the Memory store unless ServerStorage says Store, and then on `HoldFastPlayer_v1_Studio_<tag>`. No Studio session writes the launch store, and every M1 and M2 walkthrough starts fresh.
  - Part B uses a new tag. The Game Master clears DevSeedJson, DevDataMode and DevStoreTag afterwards, and the publisher pre-flight checks they are gone.
- **MEDIUM [M3]: schema-guard S2 and S3 are inert on Hold Fast.**
  - mirror-gate never writes `releases/.schema-snapshot.json`, and Hold Fast stages by Path B.
  - Until the Game Master adds a reviewed snapshot step after STAGED (next_planned), a shape change can pass the gate. Meanwhile the reviewer diffs PlayerSchema by hand every cycle, and reports say "schema-guard: S0/S1 only (no snapshot)".
- **MEDIUM [M3]: a kid who just won the fight is about 700 studs out.**
  - The beacon over the Counter and the toast point home.
  - Getting ashore uses M1's verbs: anchor, jump in, swim to the shore steps, then ReturnButton back aboard.
  - A mooring or home verb belongs with M4's banking (next_planned).
  - A returning kid spawns 80 studs from the hut.
- **MEDIUM [M3]: M4 prices.**
  - M3 grants nothing. When M4 prices a row, a kid wearing it keeps it only if M4 grandfathers it; otherwise the load reconcile resets that slot to its default, which is always owned.
  - No profile is live before M4, so M4 and its pricing decide.
- **MEDIUM [M3]: the preview clone.** A clone of your own ship carries the `Ship` and `Interactable` tags and `OwnerUserId`. Parented as is, it would become the HUD's own ship. It is stripped before it is parented, and the reviewer and Part A step 3 check this.
- **LOW [M3]: a slow first load after a crash.** A kid who rejoins while a crashed server's lock is still fresh waits up to 25 s. The ship spawns at once with the template look, and the tutorial panel stays hidden until the load lands.
- **LOW [M3]: Studio's Stop may not finish the BindToClose save.** The next Play then takes the lock over after 25 s, and Part B reports a lost last equip as MEDIUM. Live servers run BindToClose.
- **LOW [M3]: the preview clone's cost.** About 176 parts are cloned into a ViewportFrame on each change, throttled by PreviewRefreshSeconds, on the owner's client only.
- **LOW [M3]: the ground trail can cross the plinth.** GuideTrailRules.worldRoute draws straight to Guide.Trail.PierEntry, so from north of the display it can cross the 3-stud plinth, as it can with Crate2 and the hut. Logged for a worldRoute obstacle list (next_planned).
- **LOW [M3]: stats.shipsSunk is farmable.** It must not feed a reward, a renown tier or a leaderboard until a design says so.
>>>>>>> REPLACE

### P48 — Risk Areas: fight progress
<<<<<<< FIND
- **LOW [M2]: fight progress is session-only.** A returning player replays M1 before the fight until M3 saves it. There is no skip button, so untaught players never reach the cannons.
=======
- **LOW [M2]: fight progress is session-only.** Resolved in M3 (cycle 10): `tutorialComplete` and `fightComplete` are saved and restored, so a returning kid starts at the fight chain or after it (TutorialService.start with progress).
>>>>>>> REPLACE

### P49 — Mobile Checklist and WAITING ON AIDEN
<<<<<<< FIND
## WAITING ON AIDEN
- None (cycle 9 raises no new gate)
=======
- [x] M3 (cycle 10):
  - ShipwrightPrompt has a touch path: a tap, or the ActionButton.
  - Every ShipwrightGui target is at least 0.12 of screen height, Scale-sized and clear of both CoreGui corners.
  - The preview never takes the camera.
  - Workspace holds 164 parts in Edit, and 1,095 at the four-berth peak.

## WAITING ON AIDEN
- None (cycle 10 raises no new gate)

Cycle 10 (M3) restates two points and raises nothing:
- #9 (studio_ui): its DataStore half was resolved by Aiden on 2026-09-27 (Studio Access to API Services is on; a read-only probe returned ok). The entry stays open for the open-sea server size (M5); do not remove it. M3's proof across a real rejoin (Part B) depends on the switch. Before Part B, the Game Master re-runs the read-only probe. If it returns error 7, Part B is skipped and the report says the proof ran on the Memory store only.
- Nothing in M3 is sold, priced, random or traded, so it needs no pricing or questionnaire entry. The M6 pricing entry is unchanged. M4's doubloon prices are economy rows, not Robux.
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**Verifier findings.** I checked all 26 against the files and accepted every one. I extended #3, and I rejected none.
- **#1 (P7 FIND):** confirmed. Line 152 reads "three figurehead copies". The FIND is fixed.
- **#2 (the query box):** confirmed. The display unions are CanQuery false, so the box returns only Plinth. P36, P43 step 1b and Test 4 now check the unions by their own Position and Size.
- **#3 (walkthrough executability):** confirmed, and it goes further than the verifier said. `.claude/agents/computer-player.md` rule 4 says it never edits attributes and makes reads only; roblox-playtester is also read-only. So neither may call DevHooks or fire remotes, not only the Edit attributes. I made three changes:
  - the DevHooks work moved into Game Master data drills D1-D8, which the luau-scripter runs first;
  - computer-player now starts as a returning player from the Studio-only `DevSeedJson` attribute. The Game Master sets it in Edit, and PlayerData applies it only to a key the store does not hold;
  - Part B is split into Game Master step, computer-player session, and Game Master proof read. Budgets are 40 and 20 rounds, 30 min each, and the tag rule `c10r<n>` is defined.
- **#4 and #5:** DEFAULTS uses `SCHEMA_VERSION = SCHEMA_VERSION`; joinData uses safeCall closures (Main.server.luau:146 passes only the player).
- **#6 and #22:** the server handler form is pinned in P26 and checked in step 2.
- **#7:** the Glyph-over-Swatch rule is added, and the tabs are built in Edit.
- **#8 and #20:** `clear()` now writes ShipwrightOpen false.
- **#9:** a Plinth step is added (Part A step 9), and the snippet reads SailHalf, SailFurled and health.
- **#10:** new chunk m3c, which builds the display with the parenting order, the naming and CanTouch false.
- **#11:** new P29 for the Cannon.Damage row (line 2438).
- **#12:** the changelog heading now says TYPE C-HYBRID.
- **#13 (HIGH):** confirmed at HudController.client.luau:1207-1216. The clone's tags are stripped and its ship attributes cleared before it is parented. The clone is renamed and its joints are destroyed.
- **#14, #15, #16 (HIGH/MEDIUM):**
  - the save transform refuses a nil lock;
  - each load has its own lockId;
  - a load waits for a same-server release (`_releasing`);
  - a load drops out when superseded or leaving, and release waits for it;
  - Rejoin returns "busy" while Loading;
  - drill D6 tests the missing lock, and `SaveNow` was added so D6 does not wait out a 120 s autosave.
- **#17:** the transform contract is written out. luau-notes' `withRetry` also waits after the last try (1, 2, 4 s). PlayerData skips that final wait, so the waits are 1 s and then 2 s, and it says so.
- **#18:** LockWaitSeconds is 25, with invariant 2. The drill and Part B timings, and the 40 s abort, follow from it.
- **#19:** the source is resolved before the old figurehead or emblem is destroyed.
- **#21:** the cooldown is 0.2 against the 0.35 send gap.
- **#23:** m3a clears leftovers first and runs each build in pcall.
- **#24:** Respawn is guarded.
- **#25:** the slot default is always owned.
- **#26:** state.json line 151 confirms only the DataStore half of #9 is resolved. The entry stays open, and the probe is re-run before Part B.

**Unchanged from the draft:**
- the ownership rule (no grant on equip);
- `fightComplete` in schema v1, with SCHEMA_VERSION 1 (I am sure; no profile exists);
- PlayerSchema as schema-guard's file;
- onShipPreparing;
- CannonType deferred to M5;
- the beacon and toast, with GuideView untouched;
- the ViewportFrame preview;
- kid safety: nothing sold, no TextBox, no trading.

**Files read:**
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/gamemaster/architecture.md
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/gamemaster/state.json
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/.claude/agents/computer-player.md
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/.claude/agents/roblox-playtester.md
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/.claude/agents/luau-notes.md
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/gamemaster/src-mirror/ServerScriptService/Main.server.luau
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/gamemaster/src-mirror/StarterGui/ShipHud/HudController.client.luau
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau
- C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/shared-assets/voxel/models/hold-fast/FigureheadPlinth.json

=== WAITING ON AIDEN ===
- None new.
- #9 (studio_ui): only its DataStore half is resolved (2026-09-27); the entry stays open for the M5 open-sea server size. M3's persistence proof across a real rejoin (walkthrough Part B) depends on it and runs this cycle once the Game Master's read-only probe passes. If the probe returns error 7, Part B is skipped, and the report records that persistence was proven on the Memory store only (drill D3).

PATCHES COMPLETE