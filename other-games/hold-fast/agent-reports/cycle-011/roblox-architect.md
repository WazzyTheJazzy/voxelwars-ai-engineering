=== CYCLE 11 PATCHES ===
Cycle: 11 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-011/roblox-architect.md
Architecture: gamemaster/architecture.md (patched in place) | Task: TYPE C (C-HYBRID) "M4 Treasure" for Hold Fast
Task type: C-HYBRID | Genre: naval | Kits: T-Interactive/kits/README.md (KITS USED: none) | Content label target: Minimal
Base: the CURRENT gamemaster/architecture.md (7,413 lines, cycle 10). Apply P1 to P92 in order. Each FIND is copied verbatim and occurs once.

Where the facts come from:
- This run had Read, Grep, Glob and web tools only. I had no Studio MCP, so every Studio fact comes from the surveys' read-only Edit reads: template 175/15/174, Workspace 164, streaming on, RespawnTime 3.
- Mirror facts are from `gamemaster/src-mirror/` at d12aecc. I re-read these for this revision:
  - BoardingService.luau:101-207 (getCharacter, isAboard, boardTo) and :291-397 (the berth BoardPrompt, ClimbPrompt, onReturnRequest) and :478-488 (onShipRespawned);
  - GuideRules.luau:359-370 (resolveFight) and GuideView.luau:840-841 (`s.moored`);
  - PlayerData.luau:822-903 (runSave, autosaveThread, the autosave tick);
  - Content.luau:333-405 (13 M3 rows, the price assert; Content requires no Balance).
- The committed schema baseline `gamemaster/releases/.schema-snapshot.json` reads version 1, hash da333170be26db25, stageVersion 105, stagedCommit d12aecc (commit f7d84f7).
- Voxel facts are from `T-Interactive/shared-assets/voxel/src/hold-fast/` and the scratch diffs `m4design/sloop-m4.diff` and `m4design/check-specs-m4.diff`.

### P1 — Header: cycle 11 echo
<<<<<<< FIND
Cycle: 10 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-010/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "M3 Customize" (cycle 10). This revision makes the [M3] spec build-ready against the as-built M2 code. It covers:
- PlayerData: schema v1 with fightComplete, the per-load session lock, the lazy store and the Studio Memory mode;
- the returning-player restore;
- LoadoutService, through a pre-live spawn hook;
- ShipwrightService, Shipwright_Equip, and ShipwrightGui with its ship preview;
- the shipwright beacon;
- ShipParts and FigureheadDisplay;
- Balance and Content rows;
- the M3 walkthrough (Game Master data drills, a computer-player part on the Memory store, a DataStore rejoin part, and the unseeded M1 + Fight regression) and the kid-safety proof.
=======
Cycle: 11 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-011/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "M4 Treasure" (cycle 11). This revision makes the [M4] spec build-ready against the as-built M3 code (commit d12aecc, staged as HOLD FAST v105). It covers:
- the Sloop HoldHatch/HatchCoaming re-author, the in-place template patch (179 parts), LootModels and the Seahorse figurehead;
- TreasureIsle with its landing, the whole-cove BankZone, and the "go ashore / board" landing verb (the home verb M3 deferred);
- CargoService, TreasureSpawner, BankService and Shipwright_Buy, against the as-built APIs;
- the doubloon economy: values, prices, the save-soon rule, the gift chest and its streak. PlayerSchema is unchanged (v1, byte-identical);
- the treasure chain in the guide, the HUD wallet and cargo, and the Shipwright's buy flow;
- the M4 walkthrough: Game Master drills, a computer-player part on the Memory store, a DataStore rejoin part, and the unseeded M1 + Fight regression.
>>>>>>> REPLACE

### P2 — Header: changelog pointer
<<<<<<< FIND
M1 (cycles 4-8) and M2 (cycle 9) are in the changelog.
=======
M1 (cycles 4-8), M2 (cycle 9) and M3 (cycle 10) are in the changelog.
>>>>>>> REPLACE

### P3 — Header: feature line
<<<<<<< FIND
Feature: M3 Customize (cycle 10)
=======
Feature: M4 Treasure (cycle 11)
>>>>>>> REPLACE

### P4 — Header: originality source
<<<<<<< FIND
Originality source: carried from cycle 9. That check was online (web search 2026-09-26: Battleship Battle, Naval Warfare, Sink a Ship), plus rows from cycle 3 (roblox.com games API 2026-09-24) and cycle 2. M3 adds the customization counter that was always planned, so it changes no loop, metadata or place structure.
=======
Originality source: carried from cycle 9. That check was online (web search 2026-09-26: Battleship Battle, Naval Warfare, Sink a Ship), plus rows from cycle 3 (roblox.com games API 2026-09-24) and cycle 2. M4 builds the find-stow-bank loop and TreasureIsle that the checked design has always named, so it changes no loop, metadata or place structure beyond what was checked. No web check was run this cycle.
>>>>>>> REPLACE

### P5 — Header: part budget
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 159 in Workspace plus the 175-part Sloop template in ServerStorage (world-builder, cycle 9); cycle 10 adds 5 in Workspace (164, FigureheadDisplay) and 5 ShipParts unions in ServerStorage; a player ship is 175, or 176 with a flag emblem; the guide trail's 24 are client-only runtime parts)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 164 in Workspace plus the 175-part Sloop template and 5 ShipParts unions in ServerStorage (world-builder, cycle 10; Studio read 2026-09-28). Cycle 11 adds 51 in Workspace (215: TreasureIsle 50, BankZone 1), patches the template to 179, and adds LootModels 6 and ShipParts +1 (Seahorse) in ServerStorage. A player ship is 179, or 180 with a flag emblem, plus 2 per stowed chest; the guide trail's 24 are client-only runtime parts)
>>>>>>> REPLACE

### P6 — Notes for the Game Master: cycle 11 place state
<<<<<<< FIND
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout, and the changelog lists them under "Departures" (your round-6 decisions D5-D9 are under "Round 6"):
=======
- **Cycle 11 (M4)** (Build Order, "M4 Treasure (cycle 11)"):
  - the voxel-kit task comes first: the Sloop.mjs HoldHatch/HatchCoaming re-author gives 220 boxes, and check-specs reads 140/140;
  - adds 51 Workspace parts (TreasureIsle 50, BankZone 1; 215 in all) and patches the template to 179, with a backup;
  - adds `ServerStorage.LootModels` (6 unions) and `ShipParts.Figureheads.Seahorse` (1 union);
  - adds 4 scripts (36 in all) and 2 remotes (Shipwright_Buy, Cargo_Drop; 7 in all);
  - leaves PlayerSchema byte-identical (v1). The committed schema snapshot (`gamemaster/releases/.schema-snapshot.json`, v1, hash da333170be26db25, recorded for v105 at f7d84f7) makes S2/S3 live, and they must pass with no bump;
  - the Game Master runs the M4 drills, and sets and clears the Studio-only ServerStorage attributes DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset.
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout, and the changelog lists them under "Departures" (your round-6 decisions D5-D9 are under "Round 6"):
>>>>>>> REPLACE

### P7 — Changelog: Cycle 11
<<<<<<< FIND
## Originality Check
The figures come from the Roblox games API, given as playing now / lifetime visits. Each row shows its date.
=======
## Cycle 11 (M4 Treasure, TYPE C-HYBRID)
M3 is built, reviewed and staged (HOLD FAST v105, commit d12aecc). This revision makes M4 buildable against that code. Four surveys (spec-vs-as-built, economy-and-data, player-experience, build-pipeline) and two verifier passes were checked against the mirror, the voxel kit, luau-notes, the schema snapshot and the cycle-10 reports.
- Workspace goes from 164 to 215 parts (TreasureIsle 50, BankZone 1).
- The template goes from 175 to 179 (HoldHatch, HatchCoaming, RackBase, RackFrame).
- ServerStorage gains LootModels (6 unions) and ShipParts.Figureheads.Seahorse (ShipParts 5 to 6).
- Scripts go from 32 to 36 (DayMath, CargoService, TreasureSpawner, BankService). Remotes go from 5 to 7 (Shipwright_Buy, Cargo_Drop).
- PlayerSchema does not change.

**What a kid gets.**
- A 6-step treasure chain right after the practice fight: sail to Treasure Isle, drop anchor by the jetty, go ashore and pick up a chest, board and stow it at the hatch, sail home, then drop anchor anywhere in the harbor and bank.
- Each chest's value shows before you pick it up. At the bank the lids pop and the wallet counts up.
- The first bank lights the Shipwright, where new looks cost plain, earned doubloons.
- From the next day, a gift chest waits on your ship each time you join, until you bank it.

**Decisions.**
1. **The landing verb (the blocker).**
   - Your ship is `MooredAt` a landing while it is anchored:
     - Isle: within `Landing.MoorStuds` (80) of `Landing.IsleMoorPoint` (-380,0,-630), 43 studs south of the jetty head;
     - Harbor: with its HullRoot inside the BankZone, which now covers the whole cove.
   - Three verbs, all prompts:
     - the HoldHatch's "👣 Go ashore" puts you on the landing's AshorePoint: on the isle end of the jetty (outside the bollard's reach, so landing never offers "Board"), or on HarborSpawn;
     - IsleLanding.Bollard's "⚓ Board" puts you on your deck;
     - your own berth's bollard boards you while your ship is moored anywhere in the harbor.
   - All three are server-attachment teleports, gated on your own anchored ship. No ship ever docks alongside, and no mooring physics is added. The jetty survey showed that a 79-stud hull cannot come alongside an 8-stud jetty.
   - This is the home verb M3 deferred. The ladder ClimbPrompt also works while you carry a chest. The isle path never depends on the ladder, so bug #32 does not block M4.
2. **Carrying** is a player attribute that only CargoService writes.
   - HelmService refuses the helm while you carry, and HudController, GuideView and TutorialService read the attribute.
   - Only BankService, TreasureSpawner and Main require CargoService. This removes the HelmService → CargoService → HullService require cycle.
   - `boardTo` gains `allowCarry`. The location-bound prompts pass it: the berth BoardPrompt, the ClimbPrompt and the IsleLanding BoardPrompt. Ship_ReturnRequest and the sink-respawn board do not, so boardTo refuses a carrier there.
3. **Cargo lifecycle (Harbor mode, all of M4).**
   - A carried chest is welded to the HumanoidRootPart and held in front (`Cargo.CarryOffset`). It is not welded to a grip, so R15 and R6 carry it the same way.
   - A rack chest has no PickupPrompt, so nobody can lift it in M4.
   - Drop:
     - onto your own deck, it stows;
     - on land, it sits on the ground;
     - at sea, it floats at sea level.
     - Floating loot can be picked up only by its carrier.
   - Death has its own rule that never refuses and always ends the carry. It stows onto your own deck when the stow rules pass. Otherwise the chest floats outboard of the hull, sits on the ground, or floats where you were.
   - A sink keeps your cargo: CargoService holds it through `ShipRegistry.onShipDespawning` and restores it through `onShipPreparing`.
   - A leave destroys all of the player's cargo, so there is no drop-for-a-friend channel.
   - Anti-teleport: a chest can be stowed only while the ship's HullRoot is within `Cargo.MaxStowFromPickupStuds` of where the chest was first picked up from its spawn point. A floating chest keeps that point, and ships move only on the server.
4. **Bank.** It runs as one synchronous block:
   1. validate;
   2. `BankService.credit` (one in-memory `PlayerData.update`);
   3. only if that returns true, the items leave `_shipCargo` in the same frame;
   4. then the lids pop.
   - A leave or despawn during the pop finds nothing to float or bank again.
   - An unsaved session cannot bank (NotSavingBank), and the cargo stays on the rack.
   - The payout is Σ value, with no multiplier in M4.
5. **Economy.**
   - Chest values stay 50/150/400 with weights 70/25/5, an expected value of 92.5 per chest.
   - The new look rows cost 50/150/400 ("a Small chest buys a colour"). The first bank always affords a look, and all 7 new rows take about 11 chests (about 4 runs).
   - The 13 M3 rows stay free forever, so no equipped look loses ownership and nothing needs grandfathering.
   - A buy both buys and equips, in one update.
   - BankService is the only doubloon writer (credit and spend). ShipwrightService's ownership grant runs only inside `spend`'s mutator.
   - Doubloon prices are game balance, not the pricing gate: doubloons are earned only, and M4 has no Robux path.
6. **Saving money.**
   - `PlayerData.update` refuses any draft with a non-finite, negative or fractional number.
   - An economy change pulls the next save to `Data.EconomySaveDelaySeconds` (6) later ("save-soon"). A failed save retries after `Data.EconomyRetrySeconds` (30), not the full 120. No store call sits on a remote path, and saveNow is dropped.
   - The re-weigh of the 25 s take-over keeps LockWaitSeconds 25 and AutosaveSeconds 120. A refused late release now loses at most the last ~6 s of economy changes (~30 s after a failed write). A spend and its grant always travel in one snapshot, so a loss is consistent and never a dupe.
7. **The gift chest (the D1 hook)** replaces "a streak chest on the first voyage", which was undefined because voyages are M5.
   - After TreasureComplete, each join on a UTC day later than `loginDay` puts a Streak chest (100..250) on your rack.
   - Banking it sets `loginDay` and `loginStreak` in the same update. BankService is their only writer.
   - `loginDay` doubles as the claim day, so the schema does not change.
8. **Deferred to M5** (M4 has one isle and no voyages): DailyCharts, RenownTiers, TideEvents/Golden Tide, AI-ship cargo, cargo floating on a sink, building `ShipRegistry.releasePart` (M4 moves no live chest off a rack), and client bobbing of floating loot.
9. **The treasure chain** is `Content.TreasureSteps` (6 rows).
   - TreasureComplete is derived from `stats.chestsBanked >= 1`, so no flag is saved.
   - The Shipwright toast and beacon move from FightComplete to TreasureComplete. This avoids two invitations in opposite directions.
   - `resolveFight` hands off to `resolveTreasure` first, before its Off test.
   - GuideView gains 2 top-level locals (191).
10. **HarborBounds MinZ** goes from -860 to -900. That is still the 200-stud out-of-bounds margin, and the out-of-bounds turn now ends before a bow can touch the isle's north face (the pin trap).
11. **Kid safety.** Nothing is paid, random-for-money or tradeable.
    - Chest tiers are fixed and shown before pickup, all with one glow colour. The lid pop only confirms a known value.
    - Prices are plain earned numbers, with no sale, timer or lock.
    - Streak copy is positive only.
    - M5's steal layer is out of scope.
12. **Walkthrough.**
    - The Game Master runs drills T1-T11.
    - computer-player Part A plays the full kid path on the Memory store as a seeded returning player. Its proof is `Doubloons == CargoValue > 0` after the bank, plus a real earned buy.
    - Part B proves the bank, the buy and the gift claim across a Stop and Play on a Studio DataStore (tag c11r1).
    - Call 3 is the unseeded M1 + Fight regression, with the moved beacon read.

## Originality Check
The figures come from the Roblox games API, given as playing now / lifetime visits. Each row shows its date.
>>>>>>> REPLACE

### P8 — Content Label: gambling look (M4)
<<<<<<< FIND
- **No gambling look.** No crates, spins or odds displays, and no paid random items. Voxel chests are found free in the world and come in fixed, visible tiers. The Barrel and Crate models are decor only and never open.
=======
- **No gambling look.** No crates, spins or odds displays, and no paid random items. Voxel chests are found free in the world and come in fixed, visible tiers. The Barrel and Crate models are decor only and never open.
  - [M4] A chest's tier (model) and value show from the moment it appears: its PickupPrompt reads "Captain's chest · 150 🪙".
  - Every tier has the same glow colour. There are no "rare", "lucky" or "mystery" words, no shake or suspense delay, and no tier-specific effects.
  - The bank's lid pop confirms a value already shown and never reveals one.
  - The gift chest's copy is positive only ("Day 3 ⭐"), never "don't lose your streak" or a countdown.
>>>>>>> REPLACE

### P9 — Content Label: Shipwright prices (M4)
<<<<<<< FIND
  - There is no price, currency or sale cue.
  - Nothing is sold or traded in M3.
=======
  - [M3] There was no price or currency. From M4 (cycle 11), a look you do not own shows its real swatch or glyph plus a plain doubloon price. Doubloons are earned in play, never bought. There is no sale, discount, timer, "limited", lock, "?" or silhouette cue.
  - Nothing is traded, and nothing is sold for Robux (M6 decides Robux items under the pricing gate).
>>>>>>> REPLACE

### P10 — Retention Design: M4 progress, D1 and weekly slot
<<<<<<< FIND
  - From M4: the cargo rack visibly filling, and doubloons ticking up at the bank as each chest lid pops.
- **D1 return reason.**
  - M4 adds a Daily Chart: a new treasure isle row each UTC day.
  - A login streak (up to 7 days) puts a Streak Chest in your hold on the first voyage. The chest is TreasureTypes row `Streak`, with the ChestCaptain visual. It starts unbanked, so it also teaches the bank decision.
  - From M3 your loadout persists, and so do your tutorial and your first fight: a returning kid starts where they left off.
- **Weekly live-ops slot.** Each event is a config row that rotates weekly, not code.
  - Saturday: "Golden Tide", a row from `Content.TideEvents` with a chest value multiplier and an earnable flag.
  - Tuesday, from M5: "Convoy Day", with AI merchant sloops (up to `Ai.MaxShips`).
=======
  - From M4:
    - the treasure chain counter (1/6 to 6/6);
    - the cargo rack visibly filling (CargoLabel "🧰 2/6 · 🪙 200");
    - at the bank, each chest lid popping while the wallet counts up;
    - then a new look to buy.
- **D1 return reason.**
  - From M4 (cycle 11), the gift chest. After your first bank, on each UTC day later than your last claimed gift, a Streak chest (TreasureTypes row `Streak`, ChestCaptain visual) waits on your rack when you join. It is worth 100 on day 1, then +25 per consecutive day, up to 250 on day 7 (`Streak.MaxDays`).
  - It is claimed only by banking it, so it also teaches the bank decision. If it is not banked, it comes back at your next join that day.
  - The Daily Chart moves to M5, when there are 3 isles and a ChartBoard to show them.
  - From M3 your loadout persists, and so do your tutorial and your first fight: a returning kid starts where they left off. From M4 your doubloons and bought looks persist too.
- **Weekly live-ops slot.** Each event is a config row that rotates weekly, not code. None runs in M4.
  - From M5, Saturday: "Golden Tide", a `Content.TideEvents` row with a chest value multiplier, taken at bank time (UTC weekday).
  - From M5, Tuesday: "Convoy Day", with AI merchant sloops (up to `Ai.MaxShips`).
>>>>>>> REPLACE

### P11 — Core Loop: steps 3-7 as built in M4
<<<<<<< FIND
3. **Find chests** on isles, AI ships and floating loot (M4). The player feels discovery. The server checks prompt distance and that the player carries nothing.
4. **Stow in the hold.** The racks are visible, so greed means exposure. The server checks that it is the player's own ship and that a rack slot is free.
5. **Choose.** Bank now at an outpost (safe), or push on and risk a raid or a sinking.
6. **Bank.** One DataStore update, which is the only persistence write.
7. **Spend** on sidegrades and cosmetics, then repeat.
=======
3. **Find chests** on TreasureIsle (M4); from M5 also on AI ships and floating loot. The player feels discovery: each chest's value shows before pickup.
   - To land: anchor by the jetty, then press "👣 Go ashore".
   - The server checks prompt reach, that you carry nothing, and that the chest is a spawn chest or your own floating chest.
4. **Stow in the hold.** Board with "⚓ Board" at the jetty head (it works while carrying), then press "📦 Stow" at the hatch. The racks are visible, so greed means exposure.
   - The server checks that it is your own ship, that you are aboard, that a slot is free, and that the ship is within `Cargo.MaxStowFromPickupStuds` of where the chest was first picked up.
5. **Choose.** Bank now (safe), or push on for more chests. From M5 you also risk a raid or a sinking.
6. **Bank.** Anchor anywhere in the harbor and press "🪙 Bank".
   - One in-memory `PlayerData.update` adds the doubloons. The save-soon rule writes the store about 6 s later, never on the kid's path.
   - The lids pop only after the update returns true.
7. **Spend** earned doubloons on looks at the Shipwright (buy and equip in one tap). M5 adds sidegrades. Then repeat.
>>>>>>> REPLACE

### P12 — Service tree: ShipRegistry and BoardingService lines
<<<<<<< FIND
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, adoptPart [M2], releasePart [M4]
    ShipController          (ModuleScript) [M1]  motion state, constraints, anchor, bounds
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship
=======
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, adoptPart [M2], releasePart [M5; specified in cycle 11]
    ShipController          (ModuleScript) [M1]  motion state, constraints, anchor, bounds
    BoardingService         (ModuleScript) [M1]  aboard checks, Board/Climb prompts, return-to-ship; [M4] MooredAt/LandingInRange, AshorePrompt, the IsleLanding BoardPrompt, the harbor-moored berth board
>>>>>>> REPLACE

### P13 — Service tree: M4 services
<<<<<<< FIND
    ShipwrightService       (ModuleScript) [M3]  ShipwrightPrompts, ShipwrightOpen, Shipwright_Equip (Shipwright_Buy is M4)
    CargoService            (ModuleScript) [M4]  chests, carry, stow, drop, floating loot (memory only)
    TreasureSpawner         (ModuleScript) [M4]  chest spawns from Content.TreasureTypes
    BankService             (ModuleScript) [M4]  the only doubloon writer, lid beat
=======
    ShipwrightService       (ModuleScript) [M3]  ShipwrightPrompts, ShipwrightOpen, Shipwright_Equip; [M4] Shipwright_Buy (through BankService.spend)
    CargoService            (ModuleScript) [M4]  cargo items and their one holder (memory only): spawn chests, carry, stow, drop, death, floating loot, sink hold/restore, gift chest; writes Carrying, CargoCount, CargoValue
    TreasureSpawner         (ModuleScript) [M4]  fills the ChestSpawn points from Content.TreasureTypes (weighted, fixed visible tiers)
    BankService             (ModuleScript) [M4]  BankPrompt; the only doubloon writer (credit, spend); loginDay/loginStreak; the lid pop
>>>>>>> REPLACE

### P14 — Service tree: Sloop template line
<<<<<<< FIND
    Sloop                   (Model, PrimaryPart HullRoot; 175 BaseParts from M2 = 158 voxel + 5 functional + 12 cannon parts; 158 in M1) [M1]  (+4 M4: 179 stored at M5; the M3 emblem, +1, is adopted at spawn)
=======
    Sloop                   (Model, PrimaryPart HullRoot; 179 BaseParts from M4 = 160 voxel + 5 functional + 12 cannon parts + RackBase + RackFrame; 175 in M2-M3, 158 in M1) [M1]  (the M3 emblem, +1, is adopted at spawn; each stowed chest adds 2 at run time)
>>>>>>> REPLACE

### P15 — Service tree: ShipParts figureheads
<<<<<<< FIND
    Figureheads             (Folder)  Gull, Dolphin, Turtle: Model each holding union "Figurehead" (no welds), WorldPivot = Sloop frame
=======
    Figureheads             (Folder)  Gull, Dolphin, Turtle, Seahorse [M4]: Model each holding union "Figurehead" (no welds), WorldPivot = Sloop frame
>>>>>>> REPLACE

### P16 — Service tree: ServerStorage dev attributes
<<<<<<< FIND
  (attribute PlayerDataMode: string = "Memory" | "DataStore", set by PlayerData at run time [M3]. The Edit-only test attributes DevSeedJson, DevDataMode and DevStoreTag exist only while the Game Master runs the M3 walkthrough, and are read only under RunService:IsStudio())
=======
  (attribute PlayerDataMode: string = "Memory" | "DataStore", set by PlayerData at run time [M3]. The Edit-only test attributes DevSeedJson, DevDataMode, DevStoreTag and [M4] DevDayOffset (an integer day shift for PlayerData.today) exist only while the Game Master runs a walkthrough, and are read only under RunService:IsStudio())
  M4TemplateBackup          (Folder, cycle 11 build only; destroyed in the step-8 pre-flight, never staged) [M4]
>>>>>>> REPLACE

### P17 — Service tree: DayMath
<<<<<<< FIND
    CannonMath              (ModuleScript) [M2]  pure ballistics: step, muzzleCFrame, flatRange, solvePitchDeg, aimAt
=======
    CannonMath              (ModuleScript) [M2]  pure ballistics: step, muzzleCFrame, flatRange, solvePitchDeg, aimAt
    DayMath                 (ModuleScript) [M4]  pure UTC day helper: utcDay(t) = floor(t / 86400)
>>>>>>> REPLACE

### P18 — Service tree: remotes
<<<<<<< FIND
    Shipwright_Buy          (RemoteEvent) [M4]  not created before M4 (remote-audit R1)
    Cargo_Drop              (RemoteEvent) [M4]
=======
    Shipwright_Buy          (RemoteEvent) [M4]  fired only by ShipwrightController (BuyButton); created in Edit when its handler lands (R1)
    Cargo_Drop              (RemoteEvent) [M4]  fired only by HudController (DropButton); created with its handler (R1)
>>>>>>> REPLACE

### P19 — Service tree: ShipHud additions
<<<<<<< FIND
    HullGauge               (Frame) [M2]  your hull and water (UI Brief)
=======
    HullGauge               (Frame) [M2]  your hull and water (UI Brief)
    DoubloonLabel           (TextLabel) [M4]  your wallet, from the Doubloons attribute (UI Brief)
    CargoLabel              (TextLabel) [M4]  unbanked cargo on your rack (UI Brief)
    DropButton              (TextButton) [M4]  drops a carried chest (the ReturnButton slot)
>>>>>>> REPLACE

### P20 — Service tree: ShipwrightGui additions
<<<<<<< FIND
  ShipwrightGui             (ScreenGui, Enabled false) [M3]  Panel (ShipPreview, SlotTabs, Options, StatusIcon), ShipwrightController (LocalScript), UIAnimations (ui-designer)
=======
  ShipwrightGui             (ScreenGui, Enabled false) [M3]  Panel (ShipPreview, SlotTabs, Options, StatusIcon; [M4] WalletLabel, BuyButton), ShipwrightController (LocalScript), UIAnimations (ui-designer)
>>>>>>> REPLACE

### P21 — Service tree: TreasureIsle folder
<<<<<<< FIND
    TreasureIsle [M4]   OpenSea [M5]   (Folders)
=======
    TreasureIsle            (Folder) [M4]  12 tier boxes, IsleUnderJetty, IsleStep, JettySection1-3, IsleLanding (Model), PalmTree1-6, IsleBoulder1-4, ChestSpawn1-8, IsleCamera (50 parts)
    OpenSea [M5]   (Folder)
>>>>>>> REPLACE

### P22 — Scripts Detail: Content gains M4
<<<<<<< FIND
  - CannonTypes waits for M5.
- Rows are keyed by a string `Id`. Saved data stores Ids, never indexes.
=======
  - CannonTypes waits for M5.
- M4 adds (cycle 11):
  - the tables `TreasureSteps` (6) and `TreasureTypes` (4, keyed by Id);
  - the lookup `TreasureStepIndex`;
  - 7 priced look rows;
  - 8 Messages rows (24 in all);
  - the price and treasure asserts listed under Config.
  - DailyCharts, RenownTiers and TideEvents wait for M5.
- Rows are keyed by a string `Id`. Saved data stores Ids, never indexes.
>>>>>>> REPLACE

### P23 — Scripts Detail: VoxelParts touch rule (M4 parts)
<<<<<<< FIND
    - a cannon Model's pivot, through `VoxelParts.pivotOf`.
=======
    - a cannon Model's pivot, through `VoxelParts.pivotOf`.
  - From M4:
    - HoldHatch and RackBase (one box each), and RackBase's `Slot1..6` Attachments;
    - `IsleLanding.Bollard` and the `AshorePoint` Attachments;
    - a chest Model, moved only by `chest:PivotTo` (PrimaryPart Base), with the Base's Anchored flag and its `CarryWeld` (CargoService);
    - `Base.LidMotor.C0` (BankService only). A chest union is never recoloured.
>>>>>>> REPLACE

### P24 — Main: leave order (M4)
<<<<<<< FIND
- `PlayerRemoving` calls `RateLimiter.clear`, then every service's `clear(player)` (CargoService first from M4, which releases rack cargo), then `ShipRegistry.despawn`.
=======
- `PlayerRemoving` calls `RateLimiter.clear`, then every service's `clear(player)`, then `ShipRegistry.despawn`. From M4, `CargoService.clear` runs first. It destroys the leaving player's carried, rack, held and floating cargo, so nothing of theirs is left for anyone else.
>>>>>>> REPLACE

### P25 — Main: the M4 startup, lifecycle and DevHooks
<<<<<<< FIND
    - Any other op returns `"unknown op"`.
=======
    - Any other op returns `"unknown op"`.
- **M4 (cycle 11)**, in the same startup and lifecycle:
  - **Step 3.** Also create `Workspace.Loot` (a Folder) for spawned, carried and floating chests. This replaces the comment at Main.server.luau:98-99.
  - **Step 5.** `REQUIRED_REMOTES` gains `Shipwright_Buy` and `Cargo_Drop`.
  - **Step 6.** The init order becomes ShipRegistry, PlayerData, ShipController, BoardingService, HelmService, HullService, CannonService, ProjectileService, CourseService, TutorialService, LoadoutService, CargoService, TreasureSpawner, BankService, ShipwrightService, AiShipService.
    - CargoService registers `onShipPreparing` after LoadoutService, so a restored rack is added after the look.
    - TreasureSpawner starts its fill tick in init, so the first chests appear within `1 / Treasure.CheckHz` s.
  - **Require graph (no cycle):**
    - DayMath requires nothing, and PlayerData gains DayMath.
    - CargoService → ShipRegistry, BoardingService, PlayerData, RateLimiter, VoxelParts.
    - TreasureSpawner → CargoService.
    - BankService → CargoService, BoardingService, ShipRegistry, PlayerData, RateLimiter.
    - ShipwrightService gains BankService.
    - BoardingService, HelmService, CourseService, TutorialService, HudController and GuideView require nothing new. They only read the attributes `Carrying`, `CargoCount`, `MooredAt`, `LandingInRange`, `TreasureStep` and `ChestsBanked`.
    - ShipRegistry requires none of the new modules. CargoService reaches it only through its listeners.
  - **joinData.**
    - Step 3's `progress` carries `treasureComplete`, and TutorialService.start uses it.
    - After step 5's markReady, and only while `player.Parent == Players`: `safeCall("CargoService.offerGift", CargoService.offerGift, player)`.
  - **leave.** Call `safeCall("CargoService.clear", CargoService.clear, player)` right after `RateLimiter.clear` and before `TutorialService.clear`. This replaces the comment at Main.server.luau:223. The other clears keep their order.
  - **DevHooks** gains two ops, each of which returns `"no player"` for a bad name:
    - `"Cargo", playerName`: the read-only JSON from `CargoService.devState(player)`;
    - `"UpdateProbe", playerName, kind`: forwards `PlayerData.dev("UpdateProbe", player, kind)`.
    - Rejoin's leave now destroys the player's cargo, as a real leave does. Respawn (despawn, then spawnFor) keeps the rack through CargoService's hold and restore.
>>>>>>> REPLACE

### P26 — ShipRegistry: releasePart (spec final, built in M5) and despawn
<<<<<<< FIND
- `releasePart(ship, inst)` [M4] is the inverse of adoptPart, used before every drop, sink, grab and owner-leave:
  - For each BasePart `p` in `VoxelParts.baseParts(inst)`, destroy the child WeldConstraint named `RootWeld` and set `CollisionGroup = "Default"`. Motor6Ds are untouched.
  - Then parent `inst` to `Workspace.Loot`.
  - The caller anchors or welds it in the same frame.
- Also:
  - `despawn(player)`: destroy the ship and free the berth. It runs after `CargoService.clear`, so rack cargo has already been released as floating loot.
=======
- `releasePart(ship, inst)` is the inverse of the as-built adoptPart (ShipRegistry.luau:546-592).
  - **It is built with its first caller, M5's StealService grab.** No M4 path moves a live chest off a rack: the bank destroys the chests in place after the pop, a despawn destroys them with the ship, and a sink or respawn re-creates them from `_held` data. The spec below is final:
    1. `assert(workspace:FindFirstChild("Loot"), ...)`;
    2. return unless `inst:IsDescendantOf(ship)`;
    3. for each BasePart `p` in `VoxelParts.baseParts(inst)`, destroy its child WeldConstraint `RootWeld` and set `CollisionGroup = "Default"`. Motor6Ds (a chest's LidMotor) are untouched. CanCollide, CanQuery and Massless stay as adoptPart left them, and the caller's pickup order sets them again;
    4. parent `inst` to `Workspace.Loot`;
    5. the caller unanchors and welds, or anchors, in the same frame. releasePart never anchors.
  - When it is built, the header comment at ShipRegistry.luau:7-8 changes to "[M5] releasePart".
- Also:
  - `despawn(player)`: destroy the ship and free the berth. It runs after `CargoService.clear`, so rack cargo has already been destroyed [M4]. A despawn that clear did not precede (a sink settle, a DevHooks Respawn, an abort) reaches CargoService's `onShipDespawning` hold instead.
>>>>>>> REPLACE

### P27 — HelmService: carry refusal
<<<<<<< FIND
  4. the player carries no cargo [M4].
=======
  4. [M4] the player attribute `Carrying` is not true. CargoService is its only writer, and HelmService requires nothing new. This replaces the comment at HelmService.luau:279.
>>>>>>> REPLACE

### P28 — HudController: owned-prompt list
<<<<<<< FIND
    - StowPrompt and BankPrompt [M4].
=======
    - StowPrompt, BankPrompt and AshorePrompt [M4]. Their filter attributes are listed under HudController [M4]. The IsleLanding BoardPrompt carries a filter, not the flag.
>>>>>>> REPLACE

### P29 — HullService: step 6
<<<<<<< FIND
  6. [M4] cargo floats first;
=======
  6. [M4] nothing here. Rack cargo rides the settle, and CargoService holds it for the respawn through `ShipRegistry.onShipDespawning` (Harbor mode). Only the comment at HullService.luau:406 changes, to "-- [M4] nothing here: CargoService keeps rack cargo through ShipRegistry.onShipDespawning."; HullService requires nothing new;
>>>>>>> REPLACE

### P30 — PlayerData.update: validation, save-soon, retry and the wallet
<<<<<<< FIND
- **update(player, mutator: (Profile) -> ()): boolean** works in memory and never yields.
  - It returns false unless the session is loaded and writable and not releasing (`session.releasing`).
  - Otherwise it deep-copies the profile, runs the mutator in pcall, reconciles the result, commits it and marks it dirty. If the loadout changed, it republishes `Loadout<SlotId>`.
  - When the commit turns `tutorialComplete` or `fightComplete` from false to true, it sets `session.lastSaveAt = -math.huge`, so the next autosave tick saves that milestone at once (still one save at a time).
  - Only the writers on the Player Data list may call it.
=======
- **update(player, mutator: (Profile) -> ()): boolean** works in memory and never yields.
  - It returns false unless the session is loaded and writable and not releasing (`session.releasing`).
  - Otherwise it deep-copies the profile and runs the mutator in pcall.
  - **[M4] Before reconcile, it validates the draft.** The top-level `doubloons`, `loginDay` and `loginStreak`, and every number in `stats`, must be finite, whole (`x % 1 == 0`) and at least 0.
    - Otherwise it warns "update refused: <field>", returns false and leaves the profile unchanged.
    - The load-time clamp in reconcile stays, for stored data only. This way a NaN payout never wipes a wallet, an overdraft never becomes a free item, and a negative price never mints doubloons.
  - It then reconciles the result, commits it and marks it dirty. If the loadout changed, it republishes `Loadout<SlotId>`.
  - [M4] If `doubloons`, `stats.chestsBanked` or the `ownedCosmetics` key set changed, it republishes the wallet attributes (`publishWallet`).
  - When the commit turns `tutorialComplete` or `fightComplete` from false to true, it sets `session.lastSaveAt = -math.huge`, so the next autosave tick saves that milestone at once (still one save at a time).
  - **[M4] Save-soon.** When the commit changes `doubloons`, `loginDay`, `loginStreak`, `stats.chestsBanked` or the `ownedCosmetics` key set, it sets `session.lastSaveAt = math.min(session.lastSaveAt, os.clock() - Data.AutosaveSeconds + Data.EconomySaveDelaySeconds)`.
    - The first autosave tick at least `EconomySaveDelaySeconds` (6) later writes the change. A burst coalesces into one write.
    - A change made during an in-flight save is picked up by the next tick, because a save stamps `lastSaveAt` when it starts (PlayerData.luau:900) and runSave keeps `dirty` when `changes` moved (:860-862).
    - No remote path ever waits on a store call, and there is no `saveNow`.
  - **[M4] Retry.** In `autosaveThread` (PlayerData.luau:873-879), when `runSave` returns "failed" or throws and `session.dirty` is true, set `session.lastSaveAt = os.clock() - Data.AutosaveSeconds + Data.EconomyRetrySeconds`.
    - A failed write then retries within about 30 s instead of 120. withRetry has already spent its attempts.
  - Only the writers on the Player Data list may call it.
>>>>>>> REPLACE

### P31 — ShipwrightService: Buy pointer
<<<<<<< FIND
- There is no Shipwright_Buy handler, remote or stub until M4: remote-audit R1 fails any handler that no client fires.
=======
- [M4] The Shipwright_Buy handler is under "M4, treasure" (ShipwrightService [M4]). Equip is unchanged: an unowned priced row fails its check 7.
>>>>>>> REPLACE

### P32 — ShipwrightController: M3 tile rule pointer
<<<<<<< FIND
  - In M3 every row is available: no lock, no price, no currency, no "?" tile.
=======
  - In M3 every row is available: no lock, no price, no currency, no "?" tile. [M4] An unowned priced row shows its real look, a plain price and the Buy flow (ShipwrightController [M4]). There is still no lock, "?" or silhouette tile.
>>>>>>> REPLACE

### P33 — ShipwrightController: beacon condition moves to TreasureComplete
<<<<<<< FIND
    - `FightComplete == true`;
=======
    - `TreasureComplete == true` [M4]. It was `FightComplete` in M3; the invitation moved to the first bank;
>>>>>>> REPLACE

### P34 — ShipwrightController: beacon look rule
<<<<<<< FIND
    - every `Loadout<SlotId>` equals its slot's Default.
=======
    - every `Loadout<SlotId>` equals its slot's Default, or [M4] `Doubloons` is at least the cheapest price among the priced rows not owned. Ownership is the exact-token test under ShipwrightController [M4] (display only).
>>>>>>> REPLACE

### P35 — ShipwrightController: live edge
<<<<<<< FIND
  - A live FightComplete edge is one where FightComplete turns true while the client already reads DataState Ready or Unsaved. After such an edge, the first enable waits `Shipwright.ReadyToastDelaySeconds`, so the beacon lands with its toast and not with the first-sink moment. A restored FightComplete enables it at once.
=======
  - A live TreasureComplete edge [M4] is one where TreasureComplete turns true while the client already reads DataState Ready or Unsaved (it was FightComplete in M3). After such an edge, the first enable waits `Shipwright.ReadyToastDelaySeconds`, so the beacon lands with its toast and not with the bank moment. A restored TreasureComplete enables it at once.
>>>>>>> REPLACE

### P36 — Scripts Detail: the M4 block, build-ready
<<<<<<< FIND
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
=======
M4, treasure (build-ready in cycle 11, against the d12aecc mirror):

**Harbor rule.** M4 runs only in `ServerMode == "Harbor"`, and every cargo rule below is the Harbor rule. M5 (OpenSea) revisits floating on a sink, grabs, crews, `stolen` and the low-target factor.

**DayMath (ModuleScript) — ReplicatedStorage.Shared.DayMath [M4]**
- Pure; requires nothing. `DayMath.utcDay(t: number): number` returns `math.floor(t / 86400)`. 86400 is a named constant, not a tunable.
- Callers pass only the server's `os.time()`. No client time is ever used.

**CargoService (ModuleScript) — ServerScriptService.Services.CargoService [M4]**
- **Purpose.** It holds every cargo item and its one holder, in server memory only.
- **Requires** ShipRegistry, BoardingService, PlayerData, RateLimiter, VoxelParts, Balance and Content.
- **Only writer of:**
  - the player attribute `Carrying`;
  - the ship attributes `CargoCount` and `CargoValue`;
  - the chest-Base attributes `TypeId`, `Value`, `Holder` and `Uid`;
  - the `Chest` tag.
- **CargoItem** is `{ uid: number, typeId: string, value: number, originUserId: number, holder: string, model: Model?, slot: number?, pointIndex: number?, pickupPos: Vector3?, floatUntil: number? }`.
  - `holder` is one of "spawn", "carried", "rack", "floating", "held" or "banked", and it is the only authority. A model's parent or prompt state never is.
  - `pickupPos` is set once, at the first pickup from a spawn point, and never moves after that.
  - The tables:
    - `_items[uid]`;
    - `_carried[player]`;
    - `_shipCargo[ship] = { CargoItem }`;
    - `_held[player] = { CargoItem }` (data only, between a despawn and the next spawnFor);
    - `_floating` (oldest first);
    - `_watch[player]` (the Died and CharacterRemoving connections).
- **`cloneChest(typeId)`** clones `ServerStorage.LootModels[row.Model]`, where `row = Content.TreasureTypes[typeId]`. Under Base it adds:
  - `ChestGlow`, a PointLight: #FFD27A for every type, Range `Cargo.GlowRange`, Brightness `Cargo.GlowBrightness`, Shadows false;
  - `LootBeacon`, a BillboardGui: `UDim2.fromOffset(40, 40)`, StudsOffset (0,3,0), AlwaysOnTop true, LightInfluence 0, MaxDistance `Cargo.BeaconMaxStuds`.
    - It holds the TextLabel `BeaconGlyph` "🧰" (Size (1,1), BackgroundTransparency 1, TextScaled).
    - It is Enabled only for the holders "spawn" and "floating".
  - the tag `Chest` and the four attributes.
  - The clone keeps LootModels' `ModelStreamingMode Atomic`.
- **`makePickupPrompt(item)`** puts the ProximityPrompt `PickupPrompt` on Base:
  - ActionText "🧰 Pick up", and ObjectText `row.DisplayName .. " · " .. item.value .. " 🪙"`, so the value is known before pickup;
  - E, HoldDuration `Cargo.PickupHoldSeconds`, MaxActivationDistance `Cargo.PickupPromptMaxDistance`, RequiresLineOfSight false;
  - the attribute `WhenEmptyHanded = true`, and on floating loot also `ForUserId = item.originUserId`;
  - never `OwnerOnly`. Triggered calls `onPickup`.
- **`spawnChest(row, pointIndex, cframe): CargoItem`** is TreasureSpawner's only entry. It:
  - runs cloneChest and `chest:PivotTo(cframe)`;
  - sets Base Anchored, holder "spawn" and `originUserId = 0`;
  - adds the PickupPrompt, turns the beacon on, and parents the chest to `Workspace.Loot`.
- **`onSpawnTaken(listener: (pointIndex: number) -> ())`** is a listener list, so CargoService never requires TreasureSpawner.
- **Pickup** (`onPickup(player, item, prompt)`). The checks run in order and are silent on failure:
  1. `RateLimiter.allow(player, "PickupPrompt")`;
  2. `BoardingService.getCharacter(player)` passes, the humanoid is alive and `SeatPart == nil`;
  3. `_carried[player] == nil`;
  4. `_items[item.uid] == item`, and `item.holder` is "spawn" or "floating". For "floating", `item.originUserId == player.UserId` (in M4 nobody takes another player's cargo);
  5. `BoardingService.inReach(root, Base, prompt.MaxActivationDistance)`.

  Then, in the same frame with no yield:
  1. Destroy the PickupPrompt. For "spawn", fire the spawn-taken listeners with `pointIndex`. For "floating", remove the item from `_floating`.
  2. Set `holder = "carried"` and `originUserId = player.UserId`. Set `item.pickupPos = item.pickupPos or Base.Position`. It is recorded once, at the pickup from a spawn point. A floating chest keeps its first point, so a drop or a death anywhere never moves the stow anchor.
  3. Set `Base.Anchored = false` first, because a weld to an anchored Base anchors the carrier. Then, on Base and Lid, set Massless true and CanCollide, CanQuery and CanTouch false. Set LootBeacon.Enabled false.
  4. `chest:PivotTo(root.CFrame * Balance.Cargo.CarryOffset)`, where root is the HumanoidRootPart. The chest is held upright in front with the lock forward, the same on R15 and R6, with no grip-attachment rotation.
  5. Create `CarryWeld` (a WeldConstraint, Part0 = HumanoidRootPart, Part1 = Base), parented to Base. Every `character:PivotTo` (boardTo, the ashore teleport) then moves the chest with the character's assembly.
  6. Set `_carried[player] = item` and `Carrying = true`. Set `humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed * Cargo.CarrySpeedFactor`, never a multiple of the current value.
  7. Watch `humanoid.Died` and `player.CharacterRemoving` in `_watch[player]`.
- **Stow** (`HoldHatch.StowPrompt`).
  - CargoService's onShipSpawned listener binds it on player ships only: HoldDuration `Cargo.StowHoldSeconds`, MaxActivationDistance `Cargo.StowPromptMaxDistance`.
  - The checks run in order:
    1. rate limit "StowPrompt";
    2. the character guard, the humanoid alive, SeatPart nil;
    3. `ShipRegistry.getOwner(ship) == player` (in M4 only the owner stows);
    4. the ship is not Sinking;
    5. `_carried[player]` exists;
    6. `BoardingService.isAboard(player, ship)`;
    7. `inReach(root, HoldHatch, max)`;
    8. a free slot exists, else `Ui_Notify(RackFull)`;
    9. **anti-teleport:** the flat distance from the ship's HullRoot to `item.pickupPos` is at most `Cargo.MaxStowFromPickupStuds`. Ships move only on the server, so a character teleported home with a chest cannot stow it.
  - **`stowInto(ship, item, slot)`** then runs in one frame:
    1. destroy `CarryWeld` if it exists;
    2. `chest:PivotTo(RackBase["Slot" .. slot].WorldCFrame)`. The slots face aft, so the lock faces the hatch;
    3. `ShipRegistry.adoptPart(ship, chest)`:
       - Base gets a RootWeld, and Lid, the LidMotor Part1, rides its motor;
       - both parts become Ships, Massless and CanCollide/CanQuery/CanTouch false, with Anchored equal to HullRoot.Anchored;
       - ownership is re-asserted on a live ship;
    4. set `holder = "rack"` and `slot`, and turn the beacon off. A rack chest has no PickupPrompt; M5's StealPrompt is the only other way off a rack;
    5. only when `_carried[player] == item`, clear the carry:
       - `_carried[player] = nil` and `Carrying = false`;
       - WalkSpeed back to `StarterPlayer.CharacterWalkSpeed`, on the same humanoid and only if it is alive;
       - unwatch.
       
       Then, always, `publishCargo(ship)`. A gift or a restore never touches a carry in progress.
  - Slots 1..`Cargo.MaxSlots` fill lowest first.
- **`dropPoint(root)`**, used by Drop and by death:
  - It casts a ray from `root.Position` down `Cargo.DropRayStuds`, with RaycastParams Exclude {Workspace.Loot, every player's character} and IgnoreWater true. The hit's ship is `VoxelParts.shipOf(result.Instance)`.
  - **Drop** (`Cargo_Drop`, Data Flow; the player is alive):
    - a hit on your own ship auto-stows through Stow checks 3-9, without the hatch reach. If that is refused, the chest stays carried (with RackFull when the rack is full);
    - a hit on another ship refuses the drop;
    - a hit on the map sets the chest on the hit point (base bottom), turned to the root's yaw;
    - no hit (swimming) puts it at `(root.X, World.SeaLevelY, root.Z)`.
  - **Death** (`humanoid.Died`, or `player.CharacterRemoving` while `_carried[player]` is still this item) never refuses.
    - It never calls getCharacter, isAboard or inReach, because a dead humanoid fails all three (BoardingService.luau:108, :159).
    - Let `item = _carried[player]`, `root = character:FindFirstChild("HumanoidRootPart")` and `base = item.model and item.model:FindFirstChild("Base")`.
    1. If `root` is nil, or `base` is not a descendant of `workspace`: destroy `item.model` if it exists, remove the item from `_items`, and go to step 4.
    2. Cast the dropPoint ray from `root.Position`. If all of these hold, run `stowInto(ship, item, slot)`:
       - it hits your own ship (`ShipRegistry.getOwner(ship) == player`);
       - the ship is not Sinking;
       - a slot is free;
       - the flat distance from HullRoot to `item.pickupPos` is at most `Cargo.MaxStowFromPickupStuds`.
    3. Otherwise, run `floatItem` at:
       - any ship hit (your own with the stow refused, or another ship): `HullRoot.CFrame * CFrame.new(side * Cargo.OutboardStuds, 0, localZ)` with Y set to `World.SeaLevelY`. side (±1) and localZ come from the root in HullRoot space;
       - a map hit: the hit point;
       - no hit: `(root.X, World.SeaLevelY, root.Z)`.
    4. In every branch: `_carried[player] = nil`, `Carrying = false` while `player.Parent == Players`, and disconnect `_watch[player]`. WalkSpeed is left alone: the humanoid is dead, and the next character starts at the default.
  - **`floatItem`** turns a placed chest into floating loot:
    - destroy CarryWeld, `chest:PivotTo(cf)`, Base Anchored;
    - holder "floating", `floatUntil = now + Cargo.FloatingLootLifetimeSeconds`, and `pickupPos` unchanged;
    - a new PickupPrompt with `ForUserId`, and the beacon on;
    - append to `_floating`. While `#_floating > Cargo.FloatingLootMax`, destroy the oldest and drop its item;
    - then, only when `_carried[player] == item`, clear the carry as in stowInto step 5.
    - It never bobs: a server PivotTo every frame costs bandwidth. Bobbing is a later client vfx job.
  - A Heartbeat at `Cargo.CheckHz` destroys expired floating loot.
- **Ship lifecycle** (listeners; ShipRegistry requires none of this).
  - `onShipDespawning(ship)`: `local items = _shipCargo[ship]; _shipCargo[ship] = nil`.
    - If the owner (`ShipRegistry.getOwner`, still set while the listeners run) is in the game, the items become `_held[owner]`, with holder "held" and model nil. The visuals go with the ship.
    - Otherwise they are forgotten.
    - This covers `sinkDespawn`'s settle end, a DevHooks Respawn and an abort.
  - `onShipPreparing(ship, player)` (spawnFor step 7, on the anchored clone):
    - if `_held[player]`, take `local held = _held[player]; _held[player] = nil`. Then, for each item: `item.model = cloneChest(item.typeId)`, and re-create it at its old slot through stowInto;
    - adoptPart works on the anchored clone, and step 8's PivotTo carries the chests;
    - set holder "rack", run `publishCargo`, and `task.defer` a `Ui_Notify(CargoSaved)`.
    - A harbor sink therefore keeps your cargo.
- **`clear(player)`** runs first in Main's leave. It:
  - destroys the carried chest and every rack chest of the player's ship (then `_shipCargo[ship] = nil`);
  - drops `_held[player]`;
  - destroys every floating item whose `originUserId` is the player's;
  - disconnects `_watch[player]`;
  - sets `Carrying = false` while `player.Parent == Players` (a DevHooks Rejoin).
- **`offerGift(player)`** (Main's joinData, after markReady) runs only when all of these hold:
  - `PlayerData.canWrite(player)`;
  - the profile has `fightComplete` and `stats.chestsBanked >= 1` (TreasureComplete);
  - `profile.loginDay < PlayerData.today()`;
  - no `Streak` item of theirs exists in any holder;
  - their ship exists, is not Sinking and has a free slot.

  Then:
  - `nextStreak = if profile.loginDay == today - 1 then math.min(profile.loginStreak + 1, Streak.MaxDays) else 1`;
  - `value = math.floor(TreasureTypes.Streak.Value * (1 + (nextStreak - 1) * Streak.DayBonusFactor))`, which gives 100, 125 and so on, up to 250;
  - a `Streak` item (ChestCaptain visual, `originUserId` the player, no pickupPos) goes on the rack through stowInto;
  - `Ui_Notify(GiftChest, nextStreak)` follows after `Streak.GiftToastDelaySeconds`.
  - It writes nothing. The gift is claimed only by banking it. A rejoin before banking offers it again (the old one went with the leave), and nothing is credited twice.
- **Also:**
  - `rackItems(ship)` returns a copy of the list;
  - `takeForBank(ship, items): {Model}` is BankService-only and synchronous. It removes each item from `_shipCargo[ship]` and `_items`, sets holder "banked" (and the Base `Holder` attribute), runs `publishCargo(ship)` and returns the models;
  - `isCarrying(player)`;
  - `devState(player)` is for Studio DevHooks only. It returns JSON `{ carrying = {typeId, value}?, rack = {{typeId, value, slot}}, held = n, floatingOwn = n, spawn = n }`;
  - `publishCargo(ship)` sets `CargoCount = #items` and `CargoValue = Σ item.value`.

**TreasureSpawner (ModuleScript) — ServerScriptService.Services.TreasureSpawner [M4]**
- Requires CargoService, Balance and Content.
- `init()` collects the `ChestSpawn`-tagged Parts (it warns unless there are 8), registers `CargoService.onSpawnTaken`, and starts a Heartbeat at `Treasure.CheckHz`.
- **Each tick** fills one free point whose `readyAt <= now`, while fewer than `Treasure.MaxActive` points hold a chest.
  - The point is chosen at random, with a server `Random.new()`.
  - The row is chosen by `Weight` among the `TreasureTypes` rows with `Weight > 0` (Streak has 0).
  - The type is fixed and visible from the moment the chest appears.
- **The pivot.** `base = spawn.CFrame * CFrame.new(0, -spawn.Size.Y / 2, 0)` puts the base bottom on the tier top at Y 6. The chest turns in yaw only, toward `Treasure.FacePoint`: `CFrame.lookAt(base.Position, Vector3.new(FacePoint.X, base.Position.Y, FacePoint.Z))`. The lock then faces the path up from the jetty.
- A point's timer starts at pickup: `readyAt = now + Treasure.RespawnSeconds`.
- Spawned chests never expire. With 6 of 8 points active, two are always free.
- AI ships carry no cargo, and the practice ship never drops loot (M5).

**BankService (ModuleScript) — ServerScriptService.Services.BankService [M4]**
- Requires CargoService, BoardingService, ShipRegistry, PlayerData, RateLimiter, Balance and Content.
- **`init()` asserts** (a bad row stops the boot; Content requires no Balance, so these live here):
  - `Bank.MaxPayout >= Cargo.MaxSlots * math.max(maxSpawnValue, TreasureTypes.Streak.Value * (1 + (Streak.MaxDays - 1) * Streak.DayBonusFactor))`, where maxSpawnValue is the highest Value among the rows with Weight > 0;
  - every PriceDoubloons is at most `Bank.MaxPayout`.
- **It is the only module that writes `doubloons`.** It also writes `stats.voyagesBanked`, `stats.chestsBanked`, `stats.valueBanked`, `loginDay` and `loginStreak`.
- **BankPrompt** (HoldHatch). Its onShipSpawned listener binds it with HoldDuration `Bank.HoldSeconds` and MaxActivationDistance `Bank.PromptMaxDistance`. The checks run in order and are silent unless noted:
  1. rate limit "BankPrompt";
  2. the character guard, alive, SeatPart nil;
  3. the player is the ship's owner (M4 has no crew);
  4. not Sinking;
  5. not `_bankBusy[ship]`;
  6. the player's `Carrying` is not true (stow first);
  7. `isAboard`;
  8. `inReach(root, HoldHatch, max)`;
  9. `BoardingService.landingOf(ship) == "Harbor"`, computed fresh: anchored, with HullRoot inside a BankZone;
  10. `items = CargoService.rackItems(ship)` is not empty;
  11. `PlayerData.canWrite(player)`, else `Ui_Notify(NotSavingBank)`, and the cargo stays;
  12. every `value` is a whole number above 0, and `payout = Σ value <= Bank.MaxPayout`; else warn and refuse. A config bug never reaches a profile.
- **Then one synchronous block, with no yield:**
  1. `ok = BankService.credit(player, items, payout)`;
  2. if not ok: `Ui_Notify(NotSavingBank)` and return, with the cargo unchanged;
  3. `models = CargoService.takeForBank(ship, items)`. The items leave `_shipCargo` in the same frame the profile changed, so a leave, a despawn or a second prompt during the pop finds nothing to float, hold or bank again;
  4. set `_bankBusy[ship] = true`, send `Ui_Notify(Banked, payout)`, and `task.spawn(lidBeat, ship, models)`.
- **`credit(player, items, payout): boolean`** is one `PlayerData.update`. It reads `today = PlayerData.today()` before the call. The mutator:
  - adds `payout` to `doubloons` and to `stats.valueBanked`;
  - adds `#items` to `stats.chestsBanked`, and 1 to `stats.voyagesBanked`;
  - when an item is a `Streak`: `if draft.loginDay < today then draft.loginStreak = if draft.loginDay == today - 1 then math.min(draft.loginStreak + 1, Streak.MaxDays) else 1; draft.loginDay = today end`.
  - M4 has no tide or chart multiplier.
- **`spend(player, price, grant: (draft) -> boolean): boolean`**:
  - starts with `local applied = false`;
  - calls `PlayerData.update` with a mutator that returns unless `draft.doubloons >= price`, returns unless `grant(draft)` is true, and then runs `draft.doubloons -= price; applied = true`;
  - returns `updated and applied`.
  - The price check sits inside the mutator, so no race can overdraw, and a second buy sees the first one's ownership.
- **`lidBeat(ship, models)`.**
  - For chest k, after `(k - 1) * Bank.LidStaggerSeconds`, and only if its model still has a Parent: `LidMotor.C0 = LidMotor.C0 * CFrame.Angles(0, 0, math.rad(Bank.LidOpenDeg))`. That is one server write, which replicates as a pop. There is no tween, because a server C0 tween replicates in steps.
  - After the last pop it waits `Bank.LidBeatSeconds`, destroys every model whose Parent is not nil (its RootWeld goes with it), and clears `_bankBusy[ship]`.
  - `onShipDespawning` also clears `_bankBusy[ship]`.
  - The pop confirms a value already shown; it never reveals one.

**BoardingService [M4 changes]** (it requires nothing new)
- **`landingOf(ship): string`**:
  - "" unless it is a player ship that is not Sinking and has `AnchorDown == true`;
  - "Harbor" when HullRoot is inside any `BankZone`-tagged Part (`ShipMath.inBox`);
  - "Isle" when the flat distance from HullRoot to `Landing.IsleMoorPoint` is at most `Landing.MoorStuds`;
  - otherwise "".
  - `rangeOf(ship)` is the same without the anchor test.
- **The aboard loop** also writes, on each player's own ship, `MooredAt = landingOf(ship)` and `LandingInRange = rangeOf(ship)`, setting each only when it changed. BoardingService is their only writer.
- **`boardTo(player, ship, allowCarry: boolean?)`.** After the Sinking backstop, it refuses when `player:GetAttribute("Carrying") == true` and `allowCarry` is not true.
  - The berth BoardPrompt, the ladder ClimbPrompt and the IsleLanding BoardPrompt pass true. You stand beside your own moored ship or its ladder, or at a landing, so the chest cannot skip the voyage.
  - Ship_ReturnRequest and the sink-respawn board pass nothing, because a teleport from anywhere would carry a chest home for free.
- **The berth BoardPrompt [M4].** In onBoardPrompt (BoardingService.luau:320), replace the `MooredMaxDistance` test with `if (hullRoot.Position - pivot.Position).Magnitude > Balance.Boarding.MooredMaxDistance and BoardingService.landingOf(ship) ~= "Harbor" then return end`, then call `boardTo(player, ship, true)`.
  - Your own ship, anchored anywhere in the BankZone, counts as moored for your own berth's bollard. The BerthIndex check is unchanged.
  - After "Go ashore" in the harbor, a kid walks to their bollard and boards. No ladder or swim is needed.
- **The IsleLanding BoardPrompt** (a `Landing`-tagged Part with `LandingId`) is bound like a berth, from init and the tag signals, with MaxActivationDistance `Boarding.BoardPromptMaxDistance` and RequiresLineOfSight false. Its handler:
  1. rate limit "BoardPrompt";
  2. the guard, SeatPart nil;
  3. your ship exists and is not Sinking;
  4. `inReach(root, bollard, max)`;
  5. `landingOf(ship) == bollard:GetAttribute("LandingId")`;
  6. then `boardTo(player, ship, true)`.
- **AshorePrompt** (on HoldHatch). It is bound in `bindShip` with the ladders: HoldDuration `Landing.AshoreHoldSeconds`, MaxActivationDistance `Landing.AshorePromptMaxDistance`, RequiresLineOfSight false. Its handler:
  1. rate limit "AshorePrompt";
  2. the guard, SeatPart nil;
  3. the player is the ship's owner;
  4. not Sinking;
  5. not Carrying;
  6. `isAboard`;
  7. `inReach(root, HoldHatch, max)`;
  8. `landing = landingOf(ship)` is "Isle" or "Harbor";
  9. then `character:PivotTo(point.WorldCFrame)`, and the root's velocity is set to zero.
  - `point` is `Workspace.Map.TreasureIsle.IsleLanding.Bollard.AshorePoint` for Isle, or `Workspace.Map.HarborCove.HarborSpawn.AshorePoint` for Harbor.
  - Both are resolved once at init, with a warning if missing. The only destinations are these server attachments.
- **Ship_ReturnRequest and onShipRespawned are unchanged in code** (BoardingService.luau:359-397, :478-488). Both call `boardTo(player, ship)` with no `allowCarry`, so the new Carrying test inside boardTo refuses a carrier.
  - onReturnRequest then does not stamp `_lastReturn`, because boardTo returned false.
  - HudController hides the ReturnButton while carrying.
  - A carrier left in the water after a sink drops the chest (DropButton), then uses the ReturnButton, or swims to the ladder (ClimbPrompt allows carrying).

**PlayerData [M4 changes]** (PlayerSchema.luau is not touched)
- It requires DayMath as well.
- **`publishWallet(player, profile)`** sets:
  - `Doubloons = profile.doubloons`;
  - `ChestsBanked = profile.stats.chestsBanked`;
  - `OwnedCosmetics` = the sorted keys of `ownedCosmetics`, joined with ",".
  - It runs wherever publishLoadout runs for a resolved session (the end of load, failSession, and the not-initialised Failed path). It also runs from update when one of the three changed (see update).
- **`getProgress`** adds `treasureComplete = profile.stats.chestsBanked >= 1`. The `Progress` type gains the field.
- **`today(): number`** (server) is `DayMath.utcDay(os.time()) + offset`.
  - The offset is the ServerStorage attribute `DevDayOffset`. It is read only under `RunService:IsStudio()`, and only when it is a whole number; otherwise the offset is 0, with one warning.
  - Live servers never read it.
- **`mergeSeed`** (Studio only; DevSeedJson and dev Seed) also merges `doubloons`, `loginDay`, `loginStreak`, `ownedCosmetics` (a table of Id → true), `stats.chestsBanked`, `stats.valueBanked` and `stats.voyagesBanked`. reconcile checks their types.
- **devSession's JSON** adds `doubloons`, `ownedCosmetics`, `loginDay`, `loginStreak`, `chestsBanked`, `valueBanked` and `voyagesBanked`.
- **dev `"UpdateProbe", player, kind`** (Studio only) runs update with a mutator that sets `doubloons` to `0/0` ("nan"), `-1` ("negative") or `0.5` ("fraction").
  - It returns "refused" when update returned false. Otherwise it returns "applied", which is a finding.
- The header's writer comment becomes "ShipwrightService (loadout), TutorialService, HullService, BankService (the economy, credit and spend) from M4".

**ShipwrightService [M4 changes]**
- It requires BankService as well.
- It connects, written exactly so: `Remotes.Shipwright_Buy.OnServerEvent:Connect(function(player: Player, slotIndex: unknown, optionIndex: unknown)`.
  - R1 pairs this with ShipwrightController's `Remotes.Shipwright_Buy:FireServer(`.
  - The parameter names carry no R3 reward word.
- The checks are the Data Flow row's, in order.
- **On success:**
  - `BankService.spend(player, price, grant)`. `grant(draft)` returns false if `draft.ownedCosmetics[row.Id] == true`. Otherwise it sets `draft.ownedCosmetics[row.Id] = true` and `draft.loadout[slot.Field] = row.Id`, and returns true;
  - then, if the ship exists and is not Sinking, `pcall(LoadoutService.applySlot, ship, slot.Id, row.Id)`;
  - then `Ui_Notify(Bought)`.
  - A buy both buys and equips, in one tap on BuyButton.
- The grant is the only `ownedCosmetics` write, and it runs only inside `spend`'s update.

**TutorialService [M4 changes]** (it requires nothing new)
- **`start(player, progress)`**:
  - if `progress.treasureComplete`: `TreasureStep = #TreasureSteps + 1` and `TreasureComplete = true`;
  - else if `progress.fightComplete`: `TreasureStep = 1` and `TreasureComplete = false`;
  - else `TreasureStep = 0` and `TreasureComplete = false`.
- **The live FightComplete tick** also sets `TreasureStep = 1`. It no longer schedules ShipwrightReady.
- **`tickTreasure`** runs once TutorialComplete and FightComplete are true.
  - It advances one step per tick, with `Ui_Notify(TreasureStepDone, stepIndex)` on each step.
  - Past the last step: `TreasureComplete = true`, then ShipwrightReady after `Shipwright.ReadyToastDelaySeconds`.
  - Nothing is saved. TreasureComplete is derived from the bank's `stats.chestsBanked`.
- **New checks**:
  - `NearIsle`: your ship's HullRoot is within `Treasure.IsleWatersStuds` (flat) of `Landing.IsleMoorPoint`, and you are at the helm or aboard;
  - `MooredAtIsle`: your ship's `MooredAt == "Isle"`;
  - `HasChest`: `Carrying == true`, or your ship's `CargoCount >= 1`;
  - `ChestStowed`: your ship's `CargoCount >= 1`;
  - `MooredAtHarbor`: `MooredAt == "Harbor"`;
  - `Banked`: the player attribute `ChestsBanked >= 1`.
- init warns for any TreasureSteps row whose check is missing.

**CourseService [M4 changes]** (it requires nothing new)
- Once the course is done and the fight chain is not running, CourseService writes the ship attribute `CompassTarget` (it is its only writer) and publishes NextGate* to the target:
  - TreasureComplete is not true and TreasureStep is 1 or 2 → `laneExitPoint(ship, position) or Landing.IsleMoorPoint`, target "Isle";
  - `MooredAt ~= "Harbor"`, and either TreasureComplete is not true with TreasureStep 5 or 6, or TreasureComplete is true with `CargoCount > 0` → `Landing.HarborMoorPoint`, target "Home";
  - otherwise "", and nothing is published.
- The line from the isle to the HarborMoorPoint crosses the cove mouth at x ≈ -100 and clears every course buoy (checked at z 0, -200 and -400).

**HudController [M4 changes]**
- **Locals.** New constants go in one frozen `CARGO` table. State and GUI references go in one `_cargo` table, with helper functions as fields of `_cargo`. That is at most 2 new top-level locals (about 163), and the compile check with loadstring plus 10 extra still passes.
- **Wallet and cargo.**
  - DoubloonLabel, CargoLabel and DropButton follow the UI Brief (M4).
  - DropButton fires, written exactly so, `Remotes.Cargo_Drop:FireServer()`.
  - ReturnButton is hidden while `Carrying`: the onHeartbeat rule gains `and localPlayer:GetAttribute("Carrying") ~= true`.
- **Filter attributes** (cosmetic; every handler refuses on its own):
  - `WhenCarrying` (StowPrompt): shown only while carrying;
  - `WhenBankable` (BankPrompt): shown only while not carrying, with your ship's `MooredAt == "Harbor"` and `CargoCount > 0`;
  - `WhenAshore` (AshorePrompt): shown only while not carrying, with `MooredAt ~= ""` and not bankable;
  - `WhenMooredAt: string` (the IsleLanding BoardPrompt): shown only while your ship's `MooredAt` equals the value;
  - `WhenEmptyHanded` (PickupPrompt): shown only while not carrying;
  - `ForUserId: number` (PickupPrompt on floating loot): shown only for that UserId.
  - The three hatch prompts are therefore never shown together, which closes bug #33's ambiguity class for them.
  - `considerPrompt` tracks every prompt that carries any of these attributes.
  - `refilterAll` runs on the `Carrying` edge and on your ship's `CargoCount` and `MooredAt` edges.
  - HudController has no berth-moored filter (checked), so the berth rule change needs no HUD edit.
- **Compass.** `gateArrow.Visible` also turns on while your ship's `CompassTarget ~= ""`, and a `CompassTarget` change runs refreshCompass.
- **TutorialPanel.**
  - After FightComplete, `_cargo.refreshTreasureRow()` shows `Content.TreasureSteps[TreasureStep]` (Icon, Hint, n/6) while the chain runs. At a live TreasureComplete it hides after `Ui.ToastSeconds`.
  - refreshTutorial tries it before refreshFightRow.
  - The DataState branch shows the panel while `TutorialComplete ~= true or fightRunning() or treasureRunning()`.
  - `onUiNotify` fills `{treasuresteps}` and pulses on TreasureStepDone, with the fight's no-overwrite rule.
- **Toasts.** The new Messages rows arrive through Ui_Notify as before.

**ShipwrightController [M4 changes]**
- **Owned** (display only) means any of:
  - `row.Id == slot.Default`;
  - `row.PriceDoubloons == 0`;
  - `table.find(string.split(localPlayer:GetAttribute("OwnedCosmetics") or "", ","), row.Id) ~= nil`. This is an exact token match, never `string.find`: Sunset, SunGold and Sunrise share prefixes.
  - The beacon rule and the buy-pending clear use the same test.
- **An owned tile** behaves as in M3: a tap equips.
- **An unowned tile** shows its real Swatch or Glyph, plus `PriceLabel` "🪙 <price>".
  - A tap selects it (`SelectedRing`). For a colour row, it also recolours only the preview clone's stripe, sail or flag Parts (client-only; the real ship is untouched). An unowned figurehead row has no preview change, because the client cannot reach ServerStorage.
  - BuyButton then shows "Buy 🪙 <price>" when `Doubloons >= price` and DataState is Ready. Otherwise it shows "Find <n> more 🪙", with Interactable false and its Dim visible.
- **A BuyButton tap**:
  - fires, written exactly so, `Remotes.Shipwright_Buy:FireServer(slotIndex, optionIndex)`, and shows the pending ring;
  - clears the selection once `Loadout<SlotId> == row.Id` and the owned test passes;
  - snaps back after `Shipwright.PendingSeconds`.
  - One buy is in flight at a time.
- **WalletLabel** shows `Doubloons`.
- **The beacon** follows the patched conditions: TreasureComplete, and the look/affordability rule.
- It still never decides ownership.

**GuideRules / GuideView [M4 changes]** (one cue at a time)
- **GuideRules:**
  - `FLOWS` gains Isle, Chest, Stow, Home and Bank (Anchor already exists);
  - `REQUIRED_GUIDE_KEYS` gains `TreasureEnabled`;
  - validate checks every `TreasureSteps.Guide`;
  - the snapshot gains `treasureStep`, `treasureComplete`, `carrying`, `mooredAt`, `landingInRange`, `cargoCount` and `bankable`;
  - `resolveFight` (GuideRules.luau:359-370) begins with `if s.fightComplete == true then return resolveTreasure(s) end`, before the `FightEnabled` / `isFightStepIndex` test.
    - A restored player's FightStep is #FightSteps + 1, which that test would turn into Off.
    - The existing Off condition drops its `or s.fightComplete == true` term.
    - From then on only `Guide.TreasureEnabled` switches the treasure cues off; `Guide.FightEnabled` does not.
- **`resolveTreasure(s)`**: the first rule that matches wins.
  1. Off when `Guide.TreasureEnabled` is false, the step is outside 1..#TreasureSteps, or TreasureComplete is true.
  2. Wait when there is no ship, no character, or the ship is Sinking.
  3. **Button:ActionButton** when the action prompt serves the step's flow:
     - Isle, Anchor and Home: HelmPrompt;
     - Chest: AshorePrompt or PickupPrompt;
     - Stow: StowPrompt, or BoardPrompt or ClimbPrompt while carrying;
     - Bank: BankPrompt.
  4. **At the helm:**
     - flows Chest or Stow, or Bank while `mooredAt == "Harbor"`: LeaveHelm when anchored, else AnchorToggle;
     - otherwise the wanted landing is "Isle" for Isle and Anchor, and "Harbor" for Home and Bank. If `landingInRange` equals it: AnchorToggle when the anchor is up, else LeaveHelm;
     - otherwise: AnchorToggle if the anchor is down and not raising, else SailUp if the sail is 0, else Wait (the compass arrow shows the way).
  5. **Standing aboard:**
     - Chest: World:HoldHatch when `mooredAt == "Isle"`, else World:HelmPedestal;
     - Stow: World:HoldHatch while carrying, else Wait;
     - Bank and bankable: World:HoldHatch;
     - anything else: World:HelmPedestal.
  6. **Off the ship:**
     - Chest: World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead, and the ship finder shows;
     - Stow while carrying: World:<nearLadder> in the water. On land with `mooredAt == "Isle"`, World:IsleLanding (GuideView resolves it as `Workspace.Map.TreasureIsle.IsleLanding.Bollard` through `TREASURE.LandingTarget`, and hides it while not streamed). Otherwise Wait;
     - otherwise `resolveOffShip(s)`.
- **GuideView:**
  - constants go in one frozen `TREASURE` table and state in one `_treasure` table: exactly 2 new top-level locals (191). The compile check becomes loadstring plus 9 extra (200);
  - `SHIP_TARGETS` gains `TREASURE.HatchTarget = "HoldHatch"`. GuideTrailRules.shipEnd already uses a target's own point;
  - `TREASURE.LandingTarget` names the isle bollard's path, found with FindFirstChild at the moment of use;
  - `SHIP_ATTRIBUTES` gains `CargoCount`, `MooredAt` and `LandingInRange`. The player listeners gain `Carrying`, `TreasureStep` and `TreasureComplete`;
  - `s.moored` (GuideView.luau:840-841) also reads true when your ship's `MooredAt == "Harbor"`. This matches the berth BoardPrompt rule; it is an expression change with no new local;
  - `_treasure.update(s, ship)` fills the snapshot fields;
  - GuideChain "Treasure", with GuideStep = TreasureStep.
- GuideTrail and GuideTrailRules are unchanged.
>>>>>>> REPLACE

### P37 — Data Flow: Shipwright_Buy and Cargo_Drop rows
<<<<<<< FIND
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex, optionIndex` | Equip checks 1-6, plus: not owned under `isOwned`; row `PriceDoubloons > 0`; `doubloons >= price`. Not created before M4: no instance, no handler, no stub (R1) | deduct the price and add to the owned set in one `PlayerData.update`, then an immediate save (M4 adds `PlayerData.saveNow` for bank and buy writes, one per key per `Data.AutosaveSeconds` window at most. Like dev SaveNow, it never starts a store call while `session.saving` or `session.releasing` is set, and M4 decides whether such a save queues. M4 re-states it) |
| Cargo_Drop [M4] | RemoteEvent | client -> server | none | rate limit; player carries an item | floating loot at the server-computed character position |
=======
| Shipwright_Buy [M4] | RemoteEvent | client -> server | `slotIndex: number`, `optionIndex: number` (the Equip indices); extra arguments ignored | In order, silent unless noted: 1) `RateLimiter.allow(player, "Shipwright_Buy")` first, on the raw payload 2) both numbers, `x == x`, `x % 1 == 0`, in range (Equip check 2) 3) character guard, alive, `SeatPart == nil` 4) `_openAt[player]` exists and the root is within `Shipwright.MaxDistance` of it now 5) `ServerMode == "Harbor"` 6) `PlayerData.canWrite(player)` 7) `row.PriceDoubloons` is a whole number above 0 (a default or free row is never bought) 8) not `PlayerData.isOwned(profile, slot, row)` (a double tap cannot charge twice) 9) `profile.doubloons >= price`, else `Ui_Notify(NeedDoubloons, price - doubloons)` 10) own ship not `Sinking`. The client never sends a price, an amount or an Id | `BankService.spend(player, price, grant)`: one `PlayerData.update` whose mutator re-checks the price and ownership, then sets `ownedCosmetics[row.Id] = true`, `loadout[slot.Field] = row.Id` and `doubloons -= price`. It never yields; save-soon writes the store about `Data.EconomySaveDelaySeconds` later. Then `pcall(LoadoutService.applySlot, ship, slot.Id, row.Id)` and `Ui_Notify(Bought)` |
| Cargo_Drop [M4] | RemoteEvent | client -> server | none (extra arguments ignored) | 1) `RateLimiter.allow(player, "Cargo_Drop")` 2) `_carried[player]` exists 3) character guard, alive 4) the server computes the drop point from its own root position (`CargoService.dropPoint`); a hit on another ship refuses, and a refused own-deck stow keeps the chest carried | own deck: auto-stow (Stow's checks); the map: the chest sits on the ground; water: at sea level. Floating loot keeps its first `pickupPos`, is pickable only by its carrier in M4, and lives `Cargo.FloatingLootLifetimeSeconds` |
>>>>>>> REPLACE

### P38 — Data Flow: Shop_Buy wording
<<<<<<< FIND
| Shop_Buy [M6] | RemoteEvent | client -> server | `itemIndex` (into `ShopItems`) | rate limit; integer in range; row is doubloon-priced; not owned; enough doubloons inside UpdateAsync | grant cosmetic Id |
=======
| Shop_Buy [M6] | RemoteEvent | client -> server | `itemIndex` (into `ShopItems`) | rate limit; integer in range; row is doubloon-priced; not owned; enough doubloons checked inside the `PlayerData.update` mutator (`BankService.spend`, as Shipwright_Buy) | grant cosmetic Id |
>>>>>>> REPLACE

### P39 — Data Flow: server-side prompts (M4)
<<<<<<< FIND
- M4: `PickupPrompt`, `StowPrompt`, `BankPrompt`
=======
- M4: `PickupPrompt` (on a chest's Base), `StowPrompt`, `BankPrompt` and `AshorePrompt` (on HoldHatch), and the IsleLanding `BoardPrompt`
>>>>>>> REPLACE

### P40 — Data Flow: M4 pushes
<<<<<<< FIND
  - later: `Doubloons` [M4], and `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
=======
  - M4:
    - the player attributes `Doubloons`, `ChestsBanked` and `OwnedCosmetics` (PlayerData), `Carrying` (CargoService), and `TreasureStep` and `TreasureComplete` (TutorialService);
    - the ship attributes `CargoCount` and `CargoValue` (CargoService), `MooredAt` and `LandingInRange` (BoardingService), and `CompassTarget` (CourseService);
    - the chest-Base attributes `TypeId`, `Value`, `Holder` and `Uid` (CargoService);
    - `Ui_Notify` gains TreasureStepDone, Banked, NotSavingBank, RackFull, GiftChest, CargoSaved, Bought and NeedDoubloons.
    - Each has one server writer. The client never infers ownership, cargo or money.
  - later: `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
>>>>>>> REPLACE

### P41 — Config: HarborBounds MinZ -900
<<<<<<< FIND
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-860, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} | ShipController | solo sailing area, 240 studs inside the edge walls wherever open water lies behind the bound: x ±800, z -1100, and beyond the cove arms (\|x\| > ArmSpanX) the south cap against the wall at z 400; inside the arms the beach closes the south. That leaves room for the out-of-bounds turn (bow 32 + about 42 slowing + a 126-stud turn) |
=======
| World.HarborBounds [M1] | table | {MinX=-560, MaxX=560, MinZ=-900, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} (MinZ -860 before cycle 11) | ShipController | solo sailing area: 240 studs inside the edge walls on the west, east and south cap (x ±800; beyond the cove arms (\|x\| > ArmSpanX) the south cap against the wall at z 400; inside the arms the beach closes the south), and 200 on the north (z -1100), the M5 margin. That leaves room for the out-of-bounds turn (bow 32 + about 42 slowing + a 126-stud turn). [M4] MinZ -900 sits 70 studs past TreasureIsle's north edge (z -830), more than the 43-stud bow, so an out-of-bounds turn toward the origin ends before a bow can pin on the isle |
>>>>>>> REPLACE

### P42 — Config: the M4 rows
<<<<<<< FIND
| RemoteCooldowns.Shipwright_Buy / Cargo_Drop [M4] | number | 0.5 / 0.5 | RateLimiter | |
| Cargo.MaxSlots / CarrySpeedFactor / PickupHoldSeconds / StowHoldSeconds [M4] | number | 6 / 0.8 / 0.5 / 0.3 | CargoService | a visible, finite hold |
| Cargo.FloatingLootLifetimeSeconds / FloatingLootMax [M4] | number | 180 / 20 | CargoService | part caps |
| Treasure.MaxActive / RespawnSeconds [M4] | number | 6 / 90 | TreasureSpawner | |
| Bank.HoldSeconds [M4] | number | 1 | BankService | |
| Bank.LidOpenDeg / LidBeatSeconds [M4] | number | 100 / 0.6 | BankService | lid pop after the write lands; negate LidOpenDeg if the Studio check shows the lid swinging into the base |
| Streak.MaxDays [M4] | number | 7 | BankService/PlayerData | D1 return |
=======
| RemoteCooldowns.Shipwright_Buy / Cargo_Drop [M4] | number | 0.5 / 0.5 | RateLimiter (ShipwrightService, CargoService) | one buy or drop per half second; the client sends one per tap |
| RemoteCooldowns.PickupPrompt / StowPrompt / BankPrompt / AshorePrompt [M4] | number | 0.4 / 0.25 / 0.8 / 0.5 | RateLimiter (CargoService, BankService, BoardingService) | about 0.8 × each hold (0.5 / 0.3 / 1.0), as for the M2 holds; Ashore is a teleport, one per half second. The IsleLanding BoardPrompt uses the existing BoardPrompt key (Default 0.2) |
| Cargo.MaxSlots / CarrySpeedFactor / PickupHoldSeconds / StowHoldSeconds [M4] | number | 6 / 0.8 / 0.5 / 0.3 | CargoService | a visible, finite hold (the rack's 6 slots); carrying slows you to 12.8 studs/s, so a carrier is visibly burdened but not stuck |
| Cargo.PickupPromptMaxDistance / StowPromptMaxDistance [M4] | number | 8 / 8 | CargoService | reach; the hatch stand point (3,8,-2) is 6.3 from the HoldHatch centre, and the bail stand point (0,8,3.5) is 10.8, so the hatch prompts never reach it |
| Cargo.CarryOffset [M4] | CFrame | CFrame.new(0, -1, -2.25) | CargoService | the chest's pivot (base-bottom centre) relative to the HumanoidRootPart: base bottom about 2 studs above the feet, held in front, lock forward; the same on R15 and R6. The ui-designer judges it on one R15 and one R6 capture |
| Cargo.MaxStowFromPickupStuds [M4] | number | 250 | CargoService (Stow check 9, death stow) | anti-teleport: the farthest spawn from `Landing.IsleMoorPoint` is 160, plus MoorStuds 80 = 240. Measured from the first spawn-point pickup, which a drop never moves |
| Cargo.DropRayStuds / OutboardStuds [M4] | number | 12 / 12 | CargoService | the drop ray from the root reaches any floor you stand on, never the seabed (-48); a death chest off a ship lands 12 studs from the hull centre line (hull half-beam 10) |
| Cargo.FloatingLootLifetimeSeconds / FloatingLootMax [M4] | number | 180 / 20 | CargoService | part caps (20 × 2 = 40 parts); the oldest goes first |
| Cargo.BeaconMaxStuds / GlowRange / GlowBrightness / CheckHz [M4] | number | 300 / 8 / 1.5 / 1 | CargoService | the "🧰" beacon reads across the isle; one glow for every tier; the floating-lifetime tick |
| Treasure.MaxActive / RespawnSeconds / CheckHz [M4] | number | 6 / 60 / 1 | TreasureSpawner | 6 of 8 points, so a second kid always finds chests; a point refills 60 s after its pickup; one fill per tick |
| Treasure.IsleWatersStuds [M4] | number | 200 | TutorialService (NearIsle) | TreasureStep 1 → 2 on approach, so "drop anchor by the jetty" shows before you arrive |
| Treasure.FacePoint [M4] | Vector3 | (-380, 6, -713) | TreasureSpawner | the IsleStep top: every chest's lock faces the path up from the jetty |
| Landing.IsleMoorPoint / HarborMoorPoint [M4] | Vector3 | (-380, 0, -630) / (-80, 0, 110) | BoardingService, TutorialService, CourseService, GuideRules, the steering chunk | the isle mooring water, 43 studs south of the jetty head (z -673); the home compass point, in the west cove clear of the pier (x ±12) and the berth footprints (\|x\| 13..37), inside the BankZone |
| Landing.MoorStuds / ArriveStuds [M4] | number | 80 / 40 | BoardingService (landingOf, rangeOf); the steering chunk | anchored within 80 of the isle point counts as moored at the isle (a 40-stud stop plus an 18-stud glide at half sail); the chunk stops within 40 |
| Landing.AshoreHoldSeconds / AshorePromptMaxDistance [M4] | number | 0.3 / 8 | BoardingService | a deliberate short hold; the same reach as Stow |
| Bank.HoldSeconds / PromptMaxDistance [M4] | number | 1 / 8 | BankService | a deliberate bank; the hatch reach |
| Bank.LidOpenDeg / LidStaggerSeconds / LidBeatSeconds [M4] | number | 80 / 0.3 / 0.6 | BankService | each lid pops open in turn (one C0 write each, 0.3 s apart), and all go 0.6 s after the last. 80 keeps a Gilded lid ahead of the rack's aft rail (cycle-11 LOW); the LootModels sign check proves +80 lifts the lid |
| Bank.MaxPayout [M4] | number | 2400 | BankService (check 12; init assert) | `Cargo.MaxSlots` × the highest possible chest value (6 × 400; a day-7 gift is 250); a larger payout is a config bug and is refused. BankService.init asserts it covers the rows and every price |
| Streak.MaxDays / DayBonusFactor / GiftToastDelaySeconds [M4] | number | 7 / 0.25 / 4 | CargoService (offerGift), BankService (credit) | the gift chest is worth 100 on day 1 and 250 on day 7 and after; its toast waits for the join toasts |
| Data.EconomySaveDelaySeconds [M4] | number | 6 | PlayerData (update, save-soon) | an economy change is written about 6 s later: the per-key write pacing, which coalesces a burst of banks. Invariant 3: 6 <= EconomySaveDelaySeconds < LockWaitSeconds < AutosaveSeconds. The cycle-11 re-weigh keeps LockWaitSeconds 25 and AutosaveSeconds 120: a refused late release loses at most about 6 s of economy changes (about 30 s after a failed write), never a dupe |
| Data.EconomyRetrySeconds [M4] | number | 30 | PlayerData (autosaveThread) | a failed save of a dirty session retries after this long instead of AutosaveSeconds; invariant: EconomySaveDelaySeconds < EconomyRetrySeconds < AutosaveSeconds |
| Ui.CountUpSeconds [M4] | number | 1 | HudController | the wallet counts up to a new total (reduced motion: it jumps) |
| Guide.TreasureEnabled [M4] | boolean | true | GuideRules | kill switch for the treasure chain's cues; false gives Off after FightComplete, as in M3 |
>>>>>>> REPLACE

### P43 — Content: Messages 17-24
<<<<<<< FIND
  16. NotSaved "Your progress won't be saved this time" [M3]. PlayerData sends it from markReady for an unsaved session, or when a save finds the lock missing or taken.
=======
  16. NotSaved "Your progress won't be saved this time" [M3]. PlayerData sends it from markReady for an unsaved session, or when a save finds the lock missing or taken.
  17. TreasureStepDone "Treasure step {arg}/{treasuresteps} done" [M4] (TutorialService; HudController fills `{treasuresteps}` = #TreasureSteps).
  18. Banked "+{arg} 🪙 banked!" [M4] (BankService, arg = payout).
  19. NotSavingBank "Can't bank right now: your progress isn't saving" [M4] (BankService).
  20. RackFull "Your rack is full. Bank first!" [M4] (CargoService).
  21. GiftChest "A gift chest is on your ship! Day {arg} ⭐" [M4] (CargoService, arg = the streak day).
  22. CargoSaved "Your crew saved your treasure! 🧰" [M4] (CargoService, after a sink or respawn).
  23. Bought "New look! 🎨" [M4] (ShipwrightService).
  24. NeedDoubloons "Find {arg} more 🪙" [M4] (ShipwrightService, arg = the shortfall).
  - ShipwrightReady (15) keeps its text. From M4, TutorialService sends it after a live TreasureComplete, not after FightComplete.
>>>>>>> REPLACE

### P44 — Content: prices, asserts, TreasureSteps and TreasureTypes
<<<<<<< FIND
- Every M3 row has `PriceDoubloons = 0`. M4 sets prices and deletes the last assert below.
- Content asserts at require time. A bad row stops the boot, and the playtester's Test 8 sees it:
  - each LoadoutSlots row has a non-empty `LoadoutOptions[slot.Id]` that contains its Default;
  - Ids are unique across the four option lists (TideEvents already names the flag "Star");
  - every Color matches `^%x%x%x%x%x%x$`;
  - every PriceDoubloons is 0 [M3 only].
- `TreasureTypes` [M4]: Small (value 50, weight 70), Captain (150, 25), Gilded (400, 5), Streak (100, weight 0: placed in the hold only on the first voyage of a streak day, never spawned). The visuals are `LootModels.ChestSmall/ChestCaptain/ChestGilded`; Streak uses ChestCaptain.
- `RenownTiers` [M4]: thresholds on `stats.valueBanked` of 0, 500, 2000, 6000, 15000.
- `DailyCharts` [M4]: rows `{DayMod, IsleId, BonusTypeId}`.
- `TideEvents` [M4/M5]: `{Id="GoldenTide", Weekday=7, ChestMultiplier=1.5, FlagId="Star"}`, `{Id="ConvoyDay", Weekday=3, AiConvoy=true}`.
=======
- **The 13 M3 rows stay `PriceDoubloons = 0` forever** (the starter set). No equipped look ever loses ownership, so nothing is grandfathered and the schema is untouched.
- **M4 appends 7 priced rows** to the end of each list, so the M3 option indices are unchanged:
  - HullStripes: Mint "Mint" 7FD6B0 (50); Plum "Plum" 8E5AA8 (50); Midnight "Midnight" 2B3A67 (150).
  - SailPatterns: Lemon "Lemon" F7E08A (50); Lilac "Lilac" C9B6E4 (150).
  - Figureheads: Seahorse "Seahorse" 🐴 (400). The model is `ShipParts.Figureheads.Seahorse`, from FigureheadSeahorse.json: a union (4,5,5) at (0,4.5,-34.5).
  - Flags: Sunrise "Sunrise" ☀ F6B38A (150), with no emblem.
  - Prices mirror the chest tiers: a Small chest buys a colour, a Captain buys a premium colour or flag, and a Gilded buys the Seahorse. All 7 rows total 1,000 doubloons: about 11 chests (EV 92.5), or about 4 runs of 3 chests. The first bank always affords a 50 row.
  - Every look uses only animals, stars, waves or plain colours, and no colour matches an AI livery (E8483B/F5F5F5).
- Content asserts at require time. A bad row stops the boot, and the playtester's Test 8 sees it:
  - each LoadoutSlots row has a non-empty `LoadoutOptions[slot.Id]` that contains its Default;
  - Ids are unique across the four option lists;
  - every Color matches `^%x%x%x%x%x%x$`;
  - [M4] every PriceDoubloons is a finite whole number of at least 0; each slot's Default costs 0; and each Id in the frozen list `M3_FREE_IDS` (the 13 M3 Ids) costs 0. This replaces the M3 "every price is 0" assert at Content.luau:404;
  - [M4] every TreasureTypes Value is a whole number above 0 and every Weight a whole number of at least 0; at least one Weight is above 0; `Streak` exists with Weight 0; and every Model is one of ChestSmall, ChestCaptain or ChestGilded;
  - [M4] every TreasureSteps Check is one of TutorialService's check names (TutorialService.init warns), and its Guide is a GuideRules flow (validate).
  - The Balance-dependent asserts (MaxPayout covers the rows and every price) are in BankService.init, because Content requires no Balance.
- `TreasureSteps` [M4]: rows `{Id, Check, Icon, Hint, Guide}` like FightSteps, with the lookup `TreasureStepIndex`. TutorialService runs them after FightComplete:
  1. SailToIsle, NearIsle, "⛵→🏝", "Sail to Treasure Isle", Isle
  2. MoorIsle, MooredAtIsle, "⚓", "Drop anchor by the jetty", Anchor
  3. FindChest, HasChest, "🧰", "Go ashore, find a chest", Chest
  4. StowChest, ChestStowed, "📦", "Stow it at the hatch", Stow
  5. SailHome, MooredAtHarbor, "🏠", "Sail home, drop anchor", Home
  6. BankIt, Banked, "🪙", "Bank your treasure", Bank
- `TreasureTypes` [M4]: rows `{Id, DisplayName, Model, Value, Weight}`, keyed by Id (`assertKeyedById`):
  - Small "Small chest" ChestSmall 50 70;
  - Captain "Captain's chest" ChestCaptain 150 25;
  - Gilded "Gilded chest" ChestGilded 400 5;
  - Streak "Gift chest" ChestCaptain 100 0 (never spawned; CargoService.offerGift places it).
  - The expected value of a spawned chest is 92.5.
- Deferred to M5 (cycle 11), because M4 has one isle, no voyages and no steal:
  - `RenownTiers` (thresholds on `stats.valueBanked` of 0, 500, 2000, 6000, 15000);
  - `DailyCharts` (rows `{DayMod, IsleId, BonusTypeId}`, with a visible, deterministic bonus);
  - `TideEvents` (`{Id="GoldenTide", Weekday=7, ChestMultiplier=1.5}`, whose free "Star" flag grant is dropped; `{Id="ConvoyDay", Weekday=3, AiConvoy=true}`).
>>>>>>> REPLACE

### P45 — Player Data: what M4 saves
<<<<<<< FIND
  - M3 saves `tutorialComplete`, `fightComplete`, `stats.shipsSunk` and `loadout`. FightStep, PracticeHits and the ShipsSunk attribute stay session-only.
=======
  - M3 saves `tutorialComplete`, `fightComplete`, `stats.shipsSunk` and `loadout`. FightStep, PracticeHits and the ShipsSunk attribute stay session-only.
  - M4 saves:
    - `doubloons`;
    - `ownedCosmetics` (the bought rows);
    - `stats.voyagesBanked` (+1 per bank), `stats.chestsBanked` and `stats.valueBanked`;
    - `loginDay` (the UTC day of the last banked gift chest) and `loginStreak`.
  - TreasureStep, Carrying and every cargo item stay session-only. TreasureComplete is derived from `stats.chestsBanked >= 1`.
>>>>>>> REPLACE

### P46 — Player Data: writes
<<<<<<< FIND
- **Writes:** in memory through `PlayerData.update`, which never yields. The store is written only at join (the acquire), every `Data.AutosaveSeconds`, on leave (after the despawn), in BindToClose, and on the next autosave tick after tutorialComplete or fightComplete first turns true (PlayerData.update).
=======
- **Writes:** in memory through `PlayerData.update`, which never yields. The store is written only:
  - at join (the acquire);
  - every `Data.AutosaveSeconds`;
  - on leave (after the despawn);
  - in BindToClose;
  - on the next autosave tick after tutorialComplete or fightComplete first turns true;
  - [M4] `Data.EconomySaveDelaySeconds` after an economy change (doubloons, the ownedCosmetics keys, loginDay, loginStreak, stats.chestsBanked). This is save-soon: coalesced, one save at a time, and never on a remote handler's path;
  - [M4] `Data.EconomyRetrySeconds` after a failed save of a dirty session.
  - A crash loses at most about 6 s plus one UpdateAsync of economy changes (about 30 s after a failed write). A spend and its grant, or a bank and its gift claim, sit in one snapshot, so a loss is consistent and never a dupe. A lost bank also loses its chests, which were only in memory.
>>>>>>> REPLACE

### P47 — Player Data: writer list
<<<<<<< FIND
    - BankService from M4, and ShopService and ReceiptService from M6.
=======
    - BankService from M4, through `credit` and `spend` only. It writes `doubloons`, `stats.voyagesBanked`, `stats.chestsBanked`, `stats.valueBanked`, `loginDay` and `loginStreak`.
      - ShipwrightService's buy grant (`ownedCosmetics` and `loadout`) runs only inside `BankService.spend`'s mutator.
      - The reviewer greps `doubloons` assignments (BankService only), as well as the `PlayerData.update` call sites;
    - ShopService and ReceiptService from M6.
>>>>>>> REPLACE

### P48 — Player Data: client view
<<<<<<< FIND
- **Client view:** the player attributes `DataState` and `Loadout<SlotId>` only, for display. Ownership is never replicated or trusted in M3; the server's `isOwned` is the authority.
=======
- **Client view:** the player attributes `DataState` and `Loadout<SlotId>`, and from M4 `Doubloons`, `ChestsBanked` and `OwnedCosmetics` (a comma-joined, sorted list of the owned-set Ids, matched by exact token), for display only. PlayerData is their only writer. The server's `isOwned` and the session profile stay the authority; a client that edits its copy changes nothing.
>>>>>>> REPLACE

### P49 — Player Data: M4 unsure statement
<<<<<<< FIND
  The Game Master records this in decisions.md. From the first live join on, any shape change needs SCHEMA_VERSION 2 and `MIGRATIONS[1]`.
=======
  The Game Master records this in decisions.md. From the first live join on, any shape change needs SCHEMA_VERSION 2 and `MIGRATIONS[1]`.

  **M4 (cycle 11): PlayerSchema does not change, and I am sure.**
  - Every field M4 uses is in v1: `doubloons`, `ownedCosmetics`, `stats.voyagesBanked/chestsBanked/valueBanked`, `loginDay` and `loginStreak`.
  - The 13 M3 rows stay free forever. No equipped look ever loses ownership, whether in reconcile at load or in any update, so nothing needs grandfathering.
  - `loginDay` doubles as the gift claim day, so no new field is needed.
  - If v105 created Aiden's real `HoldFastPlayer_v1` profile, it loads unchanged: its looks are free rows and its doubloons are 0.
  - `PlayerSchema.luau` stays byte-identical to d12aecc: the scripter never opens it.
  - **The proof:**
    - schema-guard reports no S0-S3 finding. S2/S3 compare against the committed snapshot `gamemaster/releases/.schema-snapshot.json` (version 1, hash da333170be26db25, recorded for v105 at f7d84f7);
    - the reviewer also runs `git diff --exit-code d12aecc -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau`.
  - Migration: none.
  - Any later shape change is SCHEMA_VERSION 2 plus `MIGRATIONS[1]`, checked against that snapshot. v1 servers then show v2 profiles as Newer and never write them.
>>>>>>> REPLACE

### P50 — Monetization: doubloon prices are not Robux
<<<<<<< FIND
All prices are R$ TBD (pricing gate).
=======
All prices are R$ TBD (pricing gate).
- [M4] The Shipwright's doubloon prices (50/150/400) are game balance, not this gate. Doubloons are earned only: there is no Robux-to-doubloon path, no paid currency, and no row priced in both.
- M6 must keep Robux rows separate from doubloon rows. A row sold for both would set a Robux exchange rate, which is Aiden's pricing gate.
>>>>>>> REPLACE

### P51 — World Layout: terrain policy bound
<<<<<<< FIND
- `World.HarborBounds` sits 240 studs inside the edge walls wherever open water lies behind it: x ±560 vs ±800, z -860 vs -1100, and beyond the cove arms (|x| > 260) the south cap, z 160 vs 400. Inside |x| 260 the beach and arms close the south long before MaxZ 360. A ship turns back before it reaches a wall (see Risk: out-of-bounds margin).
=======
- `World.HarborBounds` sits inside the edge walls wherever open water lies behind it:
  - 240 studs at x ±560 vs ±800;
  - 200 studs at z -900 vs -1100 (M4; it was -860 before cycle 11, and moved so the out-of-bounds turn clears TreasureIsle);
  - 240 studs beyond the cove arms (|x| > 260), with the south cap at z 160 vs 400.
  - Inside |x| 260 the beach and arms close the south long before MaxZ 360. A ship turns back before it reaches a wall (see Risk: out-of-bounds margin).
>>>>>>> REPLACE

### P52 — Voxel asset map: M4 rows
<<<<<<< FIND
| ServerStorage.ProjectileParts [M2] | Cannonball.json, HolePatch.json | parts | 2 | built at `CFrame.new(300, 80, 0)`, then moved |
=======
| ServerStorage.ProjectileParts [M2] | Cannonball.json, HolePatch.json | parts | 2 | built at `CFrame.new(300, 80, 0)`, then moved |
| Sloop HoldHatch + HatchCoaming [M4] | Sloop.json (cycle-11 re-author) | union (lifted by chunk m4c) | 2 | template frame (HullRoot at (300,0,0)) |
| Sloop RackBase + RackFrame [M4] | CargoRack.json | union: RackBase Part + RackFrame union | 2 | template frame |
| ServerStorage.LootModels.ChestSmall/Captain/Gilded [M4] | ChestSmall.json, ChestCaptain.json, ChestGilded.json | union: Base + Lid unions, LidMotor | 2 each = 6 | built at `CFrame.new(300, 60, 20k)` in `Workspace.LootBuild`, then moved |
| ServerStorage.ShipParts.Figureheads.Seahorse [M4] | FigureheadSeahorse.json | union | 1 | template HullRoot CFrame (like the M3 figureheads) |
| TreasureIsle.JettySection1..3 [M4] | JettySection.json | union, built once and cloned | 3 each = 9 | `CFrame.new(-380, 0, z)`, z = -698, -688, -678 |
| TreasureIsle.PalmTree1..6 [M4] | PalmTree.json | union, built once and cloned | 2 each = 12 | TreasureIsle block |
| TreasureIsle.IsleBoulder1..4 [M4] | Boulder.json | union, built once and cloned | 1 each = 4 | TreasureIsle block |
| TreasureIsle.IsleLanding [M4] | Bollard.json | union, flattened into IsleLanding | 2 | `CFrame.new(-382.5, 4, -676)` |
>>>>>>> REPLACE

### P53 — Voxel assets to author: M4
<<<<<<< FIND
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
=======
- **M4.** CargoRack, JettySection, PalmTree, Boulder, Bollard, the three chests and FigureheadSeahorse all exist and pass check-specs. Only the Sloop re-author is new.
  - **CargoRack.json** (1-stud grid, Sloop frame; exists):
    - `RackBase`: one box x -6..6, y 5..6, z -24..-16, key q.
      - The template patch adds the Attachments `Slot1..6` in 2 rows of 3 at x -4/0/4, top Y 6: Slot1-3 at z -18 (the aft row, nearest the hatch) and Slot4-6 at z -22.
      - Each slot is turned 180° about Y, so a chest's lock faces aft.
      - It will also hold the `StealPrompt` [M5].
    - `RackFrame`: keys R/q, corner posts plus a top rail inside x -6..6, y 6..9, z -24..-16. It is a non-colliding union.
  - **Sloop.mjs re-author** (cycle 11; prototyped in scratch as `m4design/sloop-m4.diff` and `check-specs-m4.diff`, 140/140 ok):
    - a. After the BailHatch line (Sloop.mjs:175), add:
      - `parts.push(new Part('HoldHatch').box(-2, 5, -9, 1, 5, -6, 'q').out());`. That is studs x -2..2, y 5..6, z -9..-5: 1 box, key q.
      - `{ const p = new Part('HatchCoaming'); p.box(-3, 5, -10, 2, 5, -5, 'R'); p.box(-2, 5, -9, 1, 5, -6, EMPTY); parts.push(p.out()); }`. That is a ring at studs x -3..3, z -10..-4, y 5..6, key R: 20 voxels in 4 boxes.
      - Both sit on the deck planks and replace no voxel, so HullBody keeps 78 boxes and Rails keeps 44.
      - The coaming touches the Capstan's aft face (z -10) and ends 1 stud before the MainMast (z -3). The cannon seats are at |x| >= 4.5.
    - b. In the notes block:
      - `UNIONS` gains `'HatchCoaming'` (8 unions);
      - the singles list names `HoldHatch (the StowPrompt, BankPrompt and AshorePrompt holder)`;
      - add `RACK = 2` (CargoRack.json's RackBase Part and RackFrame union) to the ship-part and RootWeld sums, which then print 179 BaseParts and 174 RootWelds plus 4 AimMotors.
    - c. In check-specs.mjs:
      - change "Sloop 215 boxes" (check-specs.mjs:212) to 220;
      - add the M4 block of 6 checks before `console.log(results.join('\n'))`: the HoldHatch bounds; one q box; the HatchCoaming bounds and key R; the ring plus the hatch filling exactly 6x1x6 (36 cells, ring 20); HullBody at 78 boxes; and no voxel shared with the other Sloop parts. The kit then has 140 checks.
    - d. Regenerate Sloop.json (220 boxes, palette still 12 keys) with LF endings, render Sloop.png for review, and update hold-fast-assets.md ("134 checks" becomes "140"; the M4 re-author is done).
    - Counts:
      - Sloop.json: 220 boxes; 160 voxel BaseParts after its 8 unions;
      - the ship: 160 + 5 functional + 12 cannon + 2 rack = 179 BaseParts, with 17 unions and 174 RootWelds + 4 AimMotors = 178 joints.
  - **JettySection.json** (1-stud grid, 8 wide x 10 long, deck top Y 4 at pivot Y 0): `Deck` (an exact 8x1x10 box; the box check applies), `PilingPort`, `PilingStarboard`.
  - **PalmTree.json** (1-stud grid, about 6x12x6): `Trunk` (a colliding union; its 3x9x2 box is an accepted invisible corner) and `Fronds` (a non-colliding union). Rotation 0 leans +X.
  - Chest hinge: see LootModels under Later zones.
>>>>>>> REPLACE

### P54 — Ship template: part count
<<<<<<< FIND
- **Part count:** 175 BaseParts from M2 = 215 voxel boxes − 57 saved by the 7 unions + 5 functional parts + 12 cannon parts (4 × Carriage, Barrel, CannonSeat). There are 170 RootWelds and 4 AimMotors. In M1 it was 158 = 210 − 57 + 5, with 157 RootWelds.
=======
- **Part count:** 179 BaseParts from M4 = 220 voxel boxes − 60 saved by the 8 unions + 5 functional parts + 12 cannon parts (4 × Carriage, Barrel, CannonSeat) + RackBase + RackFrame. There are 174 RootWelds and 4 AimMotors. It was 175 in M2-M3 (215 − 57 + 5 + 12, with 170 RootWelds) and 158 in M1 (210 − 57 + 5, with 157).
>>>>>>> REPLACE

### P55 — Ship template: M4 named parts
<<<<<<< FIND
      - `BailPrompt`: ActionText "Bail water", E, MaxActivationDistance 10, RequiresLineOfSight false, `OwnerOnly = true`, `WhenLeaking = true`. HullService sets HoldDuration.
=======
      - `BailPrompt`: ActionText "Bail water", E, MaxActivationDistance 10, RequiresLineOfSight false, `OwnerOnly = true`, `WhenLeaking = true`. HullService sets HoldDuration.
  - **M4 (cycle 11):**
    - `HoldHatch`: one box, a Part (4,1,4) at local (0,5.5,-7), key q.
      - CanCollide true, CanQuery true, CanTouch false. Tag `Interactable`, InteractKind "Hold".
      - It holds three ProximityPrompts. Each has E, HoldDuration 0 (the services set it from Balance), MaxActivationDistance 8, RequiresLineOfSight false and `OwnerOnly = true`:
        - `StowPrompt` "📦 Stow" with `WhenCarrying = true` (CargoService);
        - `BankPrompt` "🪙 Bank" with `WhenBankable = true` (BankService);
        - `AshorePrompt` "👣 Go ashore" with `WhenAshore = true` (BoardingService).
      - The filters make the three mutually exclusive on the client.
    - `HatchCoaming`: a union (6,1,6) at (0,5.5,-7), key R, flush with the hatch top (Y 6). CanCollide true, CanQuery true, CanTouch false. It is box-checked (D8). The M1 capstan stand point (0,-8) now stands on it, one stud up; the trail's StepMaxStuds 1.5 already walks it.
    - `RackBase`: a Part (12,1,8) at (0,5.5,-20). CanCollide true, CanQuery true, CanTouch false. It holds `Slot1..6` (see the CargoRack block).
    - `RackFrame`: a union (12,3,8) at (0,7.5,-20). CanCollide, CanQuery and CanTouch false.
>>>>>>> REPLACE

### P56 — Ship template: welds
<<<<<<< FIND
  - Every BasePart except HullRoot and the 4 Barrels has a WeldConstraint `RootWeld` (Part0 HullRoot, Part1 the part), **parented to its Part1**. There are 170 from M2 (157 in M1). Destroying a part removes its weld, so the invariant RootWelds = BaseParts − 1 − (Motor6D Part1s) holds on live ships.
=======
  - Every BasePart except HullRoot and the 4 Barrels has a WeldConstraint `RootWeld` (Part0 HullRoot, Part1 the part), **parented to its Part1**. There are 174 from M4 (170 in M2-M3, 157 in M1). Destroying a part removes its weld, so the invariant RootWelds = BaseParts − 1 − (Motor6D Part1s) holds on live ships. A stowed chest adds a Base (with a RootWeld) and a Lid (a LidMotor Part1), so a live ship reads `welds = parts − 5 − rackChests`.
>>>>>>> REPLACE

### P57 — Later zones: HarborCove and template (M4)
<<<<<<< FIND
- **HarborCove additions [M4]:** the Harbor `BankZone` Part (100,40,160) at (0,10,170), Transparency 1, non-colliding, tags `BankZone` and `SafeZone`. +1 part.
- **Template additions [M4]:** +4 per ship; the template becomes 179.
  - `HoldHatch` (Part; StowPrompt and BankPrompt, both `OwnerOnly = true`);
  - `HatchCoaming` (union, box-checked);
  - `RackBase` (Part holding `Slot1..6` and `StealPrompt`);
  - `RackFrame` (non-colliding union).
=======
- **HarborCove additions [M4]:**
  - The `BankZone` Part, directly under HarborCove: (280,40,190) at (0,10,155), so x -140..140, y -10..30, z 60..250.
    - That is the whole cove inside the arms, covering Berth1-4, their lanes and HarborSpawn.
    - Transparency 1; CanCollide, CanQuery and CanTouch false; Anchored; SmoothPlastic.
    - Tag `BankZone` only; `SafeZone` joins it at M5.
    - BoardingService and BankService poll it with `ShipMath.inBox`, never Touched.
    - +1 part.
  - `HarborSpawn.AshorePoint`: an Attachment at local (0,3.5,0), world (0,8,232), facing -Z. It is where "Go ashore" places you in the harbor. 0 parts.
- **Template additions [M4]:** +4 per ship; the template becomes 179. See the Sloop block's M4 entries.
  - `HoldHatch` (a Part holding StowPrompt, BankPrompt and AshorePrompt, all `OwnerOnly = true`, each with its filter attribute);
  - `HatchCoaming` (union, box-checked);
  - `RackBase` (a Part holding `Slot1..6`; the `StealPrompt` is M5);
  - `RackFrame` (non-colliding union).
>>>>>>> REPLACE

### P58 — Later zones: LootModels sign check and TreasureIsle layout
<<<<<<< FIND
  - Stored state: `Base` Anchored; `Lid` unanchored and Massless (it rides LidMotor). Pickup unanchors Base before the carry weld (CargoService).
  - Studio check at build time: tween C0 by `Bank.LidOpenDeg`. If the lid swings into the base, negate the Balance default.
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, all tiers centred on x -380, z -760):
  - `IsleTier1..3`: 12 Parts, 4 per tier. Every one is an axis-aligned box (Orientation (0,0,0)) with integer extents, from Y -48. The rounded outline is a 4-box staircase: a plus shape (A, B) plus two stepped rectangles (C, D). Every box is centred on the tier centre.
=======
  - Stored state: `Base` Anchored; `Lid` unanchored and Massless (it rides LidMotor). Pickup unanchors Base before the carry weld (CargoService).
  - Both unions: CanCollide, CanQuery and CanTouch false; UsePartColor false (a chest union is never recoloured); CollisionGroup Default. The Model has `ModelStreamingMode = Atomic`, which clones inherit.
  - The Studio check at build time is analytic (chunk m4v). Edit runs no physics, so a C0 tween would prove nothing. With `closed = Base.CFrame * LidMotor.C0 * LidMotor.C1:Inverse()` and `opened = Base.CFrame * (LidMotor.C0 * CFrame.Angles(0, 0, math.rad(80))) * LidMotor.C1:Inverse()`:
    - `closed` FuzzyEq `Lid.CFrame` (the motor does not move a closed lid);
    - `opened.Position.Y > Lid.Position.Y + 0.4` (the lid rises);
    - `Base.CFrame:PointToObjectSpace(opened.Position).Z > Base.CFrame:PointToObjectSpace(Lid.Position).Z` (it swings back over the hinge).
    - A failure means the hinge recipe was mis-built: rebuild it. Never negate the Balance row to hide it.
- **TreasureIsle [M4]** (Workspace.Map.TreasureIsle, a Folder, all tiers centred on x -380, z -760; 50 parts):
  - `IsleTier1..3`: 12 Parts named `IsleTier<t><Box>` (IsleTier1A..IsleTier3D), 4 per tier. Every one is an axis-aligned box (Orientation (0,0,0)) with integer extents, from Y -48. The rounded outline is a 4-box staircase: a plus shape (A, B) plus two stepped rectangles (C, D). Every box is centred on the tier centre.
>>>>>>> REPLACE

### P59 — TreasureIsle: jetty, landing, palms, boulders, spawns, camera
<<<<<<< FIND
  - `LandingJetty`: 3 JettySections at (-380,0,-698), (-380,0,-688) and (-380,0,-678). The deck spans x -384..-376, z -703..-673, top Y 4, flush with IsleTier2. 9 parts.
  - `IsleUnderJetty`: (8,51,6) at (-380,-22.5,-703): x -384..-376, z -706..-700, top Y 3. It sits under the jetty's first 3 studs and inside IsleTier2, like BeachUnderPier. 1 part.
  - `IsleStep`: (8,53,6) at (-380,-21.5,-710): x -384..-376, z -713..-707, top Y 5, sand. It is a 1-stud route from the jetty and Tier2 (Y 4) up to Tier3 (Y 6), where every ChestSpawn sits. 1 part.
  - 6 PalmTrees (12 parts) and 4 Boulders (4 parts), on IsleTier2/3. Their positions are set by the M4 TYPE C: at least 6 studs from any ChestSpawn, and off the jetty line x -384..-376.
  - 8 `ChestSpawn` Parts: (2,1,2), Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored, SmoothPlastic. Centre Y 6.5 at (-380+dx, 6.5, -760+dz) for (dx,dz) in {(±30,0), (0,±30), (±21,±21)}. TreasureSpawner puts each chest's base on Y 6.
  - `IsleCamera`: Part (1,1,1) at (-380,40,-640), tag `CameraPoint`, ZoneName "TreasureIsle", FieldOfView 70, LookAt (-380,6,-760). 1 part.
  - Total: 48 parts.
=======
  - `JettySection1..3` (the LandingJetty): Models at (-380,0,-698), (-380,0,-688) and (-380,0,-678), each with `ModelStreamingMode Atomic`. Build one section in union mode, box-check it, then clone it twice.
    - The decks span x -384..-376, z -703..-673, top Y 4, flush with IsleTier2. Each Deck union is exactly (8,1,10) at (-380,3.5,z).
    - 9 parts.
  - `IsleUnderJetty`: (8,51,6) at (-380,-22.5,-703): x -384..-376, z -706..-700, top Y 3. It sits under the jetty's first 3 studs and inside IsleTier2, like BeachUnderPier. 1 part.
  - `IsleStep`: (8,53,6) at (-380,-21.5,-710): x -384..-376, z -713..-707, top Y 5, sand. It is a 1-stud route from the jetty and Tier2 (Y 4) up to Tier3 (Y 6), where every ChestSpawn sits. 1 part.
  - `IsleLanding` [M4 cycle 11]: a Model (Atomic) at the jetty head. 2 parts.
    - Bollard.json in union mode at `CFrame.new(-382.5, 4, -676)`, flattened like a berth. `IsleLanding.Bollard` is the 2x2x1 core Part at (-382.5,5,-676), and `IsleLanding.BollardTrim` is the collider (x -384..-381, z -677.5..-674.5).
    - `Bollard`: CanCollide false, CanQuery true. Tags `Landing` (attribute `LandingId = "Isle"`) and `Interactable` (InteractKind "Board").
    - Child `BoardPrompt`: ActionText "⚓ Board", ObjectText "Your ship", E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false, attribute `WhenMooredAt = "Isle"`, and no `OwnerOnly`.
    - Child Attachment `AshorePoint` at world (-380,7.5,-697), facing -Z toward the isle. It is the "Go ashore" point on JettySection1's deck, 21.3 studs from the Bollard, outside the BoardPrompt's reach (10 + ServerSlackStuds). Landing therefore never offers "Board".
    - `BollardTrim`: CanCollide true.
    - The isle's mooring water is `Balance.Landing.IsleMoorPoint` (-380,0,-630), 43 studs south of the jetty head. It is a Balance row, not a part.
  - `PalmTree1..6`: 12 parts. Build one PalmTree in union mode and clone it; each Model is Atomic.
    - Pivots (the trunk base, Y 6 on IsleTier3):
      - (-345,6,-745) and (-345,6,-775), rotation 0;
      - (-415,6,-745) and (-415,6,-775), rotation 180°;
      - (-365,6,-795), rotation 0;
      - (-395,6,-795), rotation 180°.
      - Rotation 0 leans +X.
    - Each trunk and its 8x8 frond footprint lies on Tier3 box C or D. Each is at least 15 studs from any ChestSpawn, and the jetty side (+Z) stays open. Rotate only in 90° steps.
    - Fronds: CanCollide, CanQuery and CanTouch false. Trunk: CanCollide true.
  - `IsleBoulder1..4`: 4 parts. Build one Boulder in union mode and clone it; each Model is Atomic.
    - Pivots (the base centre, Y 4 on the IsleTier2 sand ring): (-328,4,-760), (-432,4,-760), (-380,4,-812) and (-350,4,-802).
    - All are on Tier2, touching Tier3 at most on an edge. Each is at least 22 studs from any ChestSpawn and at least 16 from any palm.
  - 8 `ChestSpawn1..8` Parts: (2,1,2), Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored, SmoothPlastic, Orientation (0,0,0).
    - Centre Y 6.5 at (-380+dx, 6.5, -760+dz), for (dx,dz) in {(±30,0), (0,±30), (±21,±21)}.
    - TreasureSpawner puts each chest's base on Y 6, turned toward `Treasure.FacePoint`.
  - `IsleCamera`: Part (1,1,1) at (-380,40,-640), tag `CameraPoint`, ZoneName "TreasureIsle", FieldOfView 70, LookAt (-380,6,-760). 1 part.
  - Total: 50 parts (tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 9, IsleLanding 2, palms 12, boulders 4, ChestSpawn 8, IsleCamera 1).
  - Union fallbacks: each model is built once, so a fallback shows once. Destroy it and retry, up to 3 times, then stop and report. A palm fallback alone would cost +30 parts.
  - Streaming: the isle is about 1,060 studs from HarborSpawn, outside the 1,024 target radius at spawn. Clients reach isle parts only through tags and FindFirstChild at the moment of use. The compass uses `Landing.IsleMoorPoint` from Balance, never an isle part.
>>>>>>> REPLACE

### P60 — OpenSea: BankZone line
<<<<<<< FIND
  - The BankZone widens to (260,40,160) at (0,10,170), covering x -130..130 and Berth1-8.
=======
  - The BankZone stays M4's (280,40,190) at (0,10,155), covering x -140..140, and so Berth1-8 and their lanes (to x ±117). It gains the `SafeZone` tag.
>>>>>>> REPLACE

### P61 — HarborSpawn: AshorePoint
<<<<<<< FIND
- It is the only SpawnLocation in Workspace.
=======
- It is the only SpawnLocation in Workspace.
- [M4] It holds the Attachment `AshorePoint` at local (0,3.5,0), world (0,8,232): where "👣 Go ashore" puts you in the harbor. The Counter is about 60 studs west. From here a kid boards at their own berth's bollard while the ship is moored anywhere in the cove.
>>>>>>> REPLACE

### P62 — Tags: Interactable row
<<<<<<< FIND
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) / Seat (CannonSeat, CanCollide false) [M2] / Part (BailHatch, CanCollide true) [M2] / Part (Counter, Plinth; CanCollide true) [M3] | HarborCove Bollards (4, +4 at M5), HarbormasterHut.Counter and FigureheadDisplay.FigureheadPlinth.Plinth [M3] + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]) | 14 in Edit from M3 (12 in M2, 7 before); +4 at M5; +8 per spawned player ship, 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" / "Shipwright" [M3] | markers(), playtester | world-builder |
=======
| Interactable [M1] | Part (Bollard, CanCollide false) / Part (HelmPedestal, CanCollide true) / TrussPart (ladders, CanCollide true) / Seat (CannonSeat, CanCollide false) [M2] / Part (BailHatch, CanCollide true) [M2] / Part (Counter, Plinth; CanCollide true) [M3] / Part (HoldHatch, IsleLanding.Bollard) [M4] | HarborCove Bollards (4, +4 at M5), HarbormasterHut.Counter and FigureheadDisplay.FigureheadPlinth.Plinth [M3], TreasureIsle.IsleLanding.Bollard [M4] + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]; HoldHatch [M4]) | 16 in Edit from M4 (14 in M3, 12 in M2, 7 before); +4 at M5; +9 per spawned player ship from M4 (8 before), 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" / "Shipwright" [M3] / "Hold" [M4] | markers(), playtester | world-builder |
>>>>>>> REPLACE

### P63 — Tags: M4 rows
<<<<<<< FIND
| ChestSpawn [M4] | Part | TreasureIsle (+isles M5) | 8 (+12) | — | chest points | world-builder |
| BankZone [M4] | Part | HarborCove (+Outposts M5) | 1 (+2) | — | banking area | world-builder |
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |
=======
| ChestSpawn [M4] | Part (ChestSpawn1..8) | TreasureIsle (+isles M5) | 8 (+12) | — | chest points | world-builder |
| BankZone [M4] | Part (HarborCove.BankZone, (280,40,190) at (0,10,155), CanCollide/CanQuery/CanTouch false) | HarborCove (+Outposts M5) | 1 (+2) | — | banking and harbor mooring area (BoardingService.landingOf, BankService) | world-builder |
| Landing [M4] | Part (TreasureIsle.IsleLanding.Bollard, CanCollide false) | TreasureIsle | 1 | LandingId: string = "Isle" | the isle landing's BoardPrompt (BoardingService) | world-builder |
| Chest [M4] | Part (a chest's `Base` union) | Workspace.Loot and player ships (runtime) | 0 in Edit; 6 isle chests at run time, plus racks, carried and floating | TypeId: string; Value: number; Holder: string ("spawn" / "carried" / "rack" / "floating" / "banked"); Uid: number | walkthrough reads, playtester Test 8 | CargoService |
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |
>>>>>>> REPLACE

### P64 — Prompt attributes: OwnerOnly list (M4)
<<<<<<< FIND
Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt and BankPrompt [M4]. It is never set on StealPrompt, PickupPrompt or ShipwrightPrompt.
=======
Prompt attribute (not a tag): `OwnerOnly: boolean` on HelmPrompt, BoardPrompt and ClimbPrompt [M1]; CannonPrompt, RepairPrompt and BailPrompt [M2]; StowPrompt, BankPrompt and AshorePrompt [M4]. It is never set on StealPrompt, PickupPrompt, ShipwrightPrompt or the IsleLanding BoardPrompt (a world prompt, filtered by `WhenMooredAt`).
>>>>>>> REPLACE

### P65 — Prompt attributes: M4 filters and M4 ship attributes
<<<<<<< FIND
- `WhenLeaking: boolean` on BailPrompt: hidden unless your ship's WaterLevel > 0.
=======
- `WhenLeaking: boolean` on BailPrompt: hidden unless your ship's WaterLevel > 0.

M4 adds six client-filter attributes. They are cosmetic: every handler refuses on its own, and the server never writes `Enabled` on a flagged prompt.
- `WhenCarrying: boolean` on StowPrompt;
- `WhenBankable: boolean` on BankPrompt: not carrying, with your ship's `MooredAt == "Harbor"` and `CargoCount > 0`;
- `WhenAshore: boolean` on AshorePrompt: not carrying, with `MooredAt ~= ""` and not bankable;
- `WhenMooredAt: string` on the IsleLanding BoardPrompt: your ship's `MooredAt` equals the value;
- `WhenEmptyHanded: boolean` on PickupPrompt;
- `ForUserId: number` on a floating chest's PickupPrompt: shown only to that UserId.

[M4] Ship attributes added to the Ship tag's list: `CargoCount: number = 0` and `CargoValue: number = 0` (CargoService); `MooredAt: string = ""` and `LandingInRange: string = ""` (BoardingService); `CompassTarget: string = ""` (CourseService).
>>>>>>> REPLACE

### P66 — UI Brief: M4 kid-safety line and the M4 treasure UI
<<<<<<< FIND
    - no price, currency, lock, "?" tile, silhouette, odds, spin or reveal animation;
    - an equip shows a tick and the preview, never a flash.

## Signature Moments
=======
    - [M3] no price or currency. From M4, a plain earned-doubloon price is allowed on an unowned tile, with its real swatch or glyph. There is still no lock, "?" tile, silhouette, odds, spin, reveal animation, sale, discount, timer or "limited" cue;
    - an equip shows a tick and the preview, never a flash.

- **M4 treasure UI (cycle 11).**
  ```
  ShipHud (additions)                                                     [M4]
    DoubloonLabel  TextLabel Pos (0.71,0.02) Size (0.085,0.05), Visible false    "🪙 0"; UITextSizeConstraint MinTextSize 14
    CargoLabel     TextLabel Pos (0.71,0.075) Size (0.085,0.04), Visible false   "🧰 2/6 · 🪙 200"; amber #FFB43B text = not banked yet
    DropButton     TextButton Pos (0.61,0.62) Size (0.16,0.13), Visible false    "⬇🧰" (the ReturnButton slot; ReturnButton hides while carrying)
  ShipwrightGui.Panel (additions)                                         [M4]
    WalletLabel    TextLabel Pos (0.16,0.02) Size (0.30,0.10)                    "🪙 250"; MinTextSize 14 (over the preview's top-left, beside StatusIcon)
    BuyButton      TextButton Pos (0.52,0.02) Size (0.46,0.18), Visible false    "Buy 🪙 50" | "Find 30 more 🪙" (0.124 of screen height)
      Dim          Frame Size (1,1), BackgroundColor3 #23262A, BackgroundTransparency 0.5, Active false, Visible false
    Options.OptionTemplate (additions)
      PriceLabel   TextLabel Pos (0,0) Size (0.62,0.26), Visible false           "🪙 50"; MinTextSize 14
      SelectedRing Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false; one UIStroke (Border)
  ```
  - **DoubloonLabel.**
    - It shows `Doubloons` only while DataState is Ready or Unsaved, so a kid never sees a false 0 during Loading. Under Unsaved it reads "🪙 N 💾✕".
    - On an increase it counts up over `Ui.CountUpSeconds`; under reduced motion it jumps.
    - It is display only, so the 0.12 touch rule does not apply.
  - **CargoLabel** is visible while your ship's `CargoCount > 0` or you carry. Its text is "🧰 n/`Cargo.MaxSlots` · 🪙 `CargoValue`", and amber means "not banked".
  - **DropButton** is visible while `Carrying`, when you are not AtHelm or AtCannon, and while the Shipwright is closed. It fires `Remotes.Cargo_Drop:FireServer()`. The guide never cues it.
  - **Bank feedback.** Each rack chest's lid pops in turn (server), the "+N 🪙 banked!" toast shows, and DoubloonLabel counts up. No confetti, shake or tier-specific effect.
  - **Toasts:** TreasureStepDone (with the step pulse), Banked, NotSavingBank, RackFull, GiftChest, CargoSaved, Bought and NeedDoubloons, through the existing Toast.
  - **Compass.** GateArrow also shows while your ship's `CompassTarget` is "Isle" or "Home". At the helm it is the only direction cue, as in M1 and M2.
  - **TutorialPanel** shows the treasure chain: the TreasureSteps Icon, Hint and n/6.
  - **Shipwright buy flow:**
    - tap an unowned tile to select it (SelectedRing); a colour row previews on the clone;
    - BuyButton then shows the price, or a disabled "Find N more 🪙";
    - tap Buy to buy and equip. It takes two taps from a tile, so a stray tap never spends;
    - an owned tile behaves as in M3, and WalletLabel shows `Doubloons`.
  - **Positions.**
    - Every interactive element is at least 0.12 of screen height and outside both CoreGui corners. DoubloonLabel ends at x 0.795 (< 0.80), and CargoLabel ends at y 0.115, above the SailUpButton pointer band (0.12).
    - There is no TextBox.
  - **Script-owned:**
    - the Visible, Text and TextColor3 of DoubloonLabel and CargoLabel, and the count-up;
    - DropButton.Visible;
    - WalletLabel.Text;
    - BuyButton's Visible, Text, Interactable and Dim;
    - PriceLabel and SelectedRing on the tiles;
    - the preview recolour.
  - **The ui-designer** styles the new elements like the M3 panel and the HUD (UICorner, UIStroke, palette, GothamBold, MinTextSize 14). It also:
    - checks the wallet and cargo labels against HullGauge at 844x390;
    - judges `Cargo.CarryOffset` on one R15 and one R6 capture;
    - runs the gambling-look check: no rare/gold-only effects, and plain price text.
  - **Kid safety (M4):**
    - pick-from-list only;
    - no TextBox;
    - prices are plain earned numbers;
    - no odds, "?", reveal, timer, sale or streak-loss copy;
    - one glow colour for all chests.

## Signature Moments
>>>>>>> REPLACE

### P67 — Signature Moments: the raid carry pose
<<<<<<< FIND
   - What happens: a voxel chest leaves the rack and rides on the thief's shoulder with a glow. The victim sees a red revenge marker for 3 min. A splash knocks the chest into the sea, where it bobs with a beacon.
=======
   - What happens: a voxel chest leaves the rack and is held in front of the thief, glowing (the M4 carry pose, `Cargo.CarryOffset`). The victim sees a red revenge marker for 3 min. A splash knocks the chest into the sea, where it floats with a beacon.
>>>>>>> REPLACE

### P68 — Signature Moments: The bank [M4]
<<<<<<< FIND
   - Built by: ShipwrightService and LoadoutService (scripter), ShipwrightController and the preview (scripter; the look is the ui-designer's), and ShipParts and FigureheadDisplay (world-builder).

## Connection Point
=======
   - Built by: ShipwrightService and LoadoutService (scripter), ShipwrightController and the preview (scripter; the look is the ui-designer's), and ShipParts and FigureheadDisplay (world-builder).

6. **The bank [M4].**
   - Trigger: a 1 s "🪙 Bank" hold at the hatch, with your ship anchored anywhere in the harbor and chests on the rack.
   - What happens:
     - the server credits the rack's value in one in-memory update;
     - each chest's lid pops open in turn, 0.3 s apart;
     - "+N 🪙 banked!" shows, and the wallet counts up;
     - 0.6 s after the last pop the chests are gone and the rack is empty.
   - Aftermath: the doubloons are yours (in the store within about 6 s), the treasure chain reads 6/6, and the Shipwright's beacon lights for your first buy.
   - Built by: BankService and CargoService (scripter), HudController's count-up (scripter; the look is the ui-designer's), and LootModels and the rack (world-builder).

## Connection Point
>>>>>>> REPLACE

### P69 — Connection Point: M4 route, and Script Modifications cycle 11
<<<<<<< FIND
  - **Trigger:** TutorialService's InSparring check moves FightStep from 1 to 2. At the helm the guide shows World:SparringBuoy, and the compass GateArrow points at the centre (CourseService) until you enter the zone. HudController hides it inside SparringWaters during the fight chain.

## Script Modifications
**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts. The rules are in Scripts Detail; this list is the change map.
=======
  - **Trigger:** TutorialService's InSparring check moves FightStep from 1 to 2. At the helm the guide shows World:SparringBuoy, and the compass GateArrow points at the centre (CourseService) until you enter the zone. HudController hides it inside SparringWaters during the fight chain.
- **M4: the harbor to TreasureIsle, and back.**
  - **From:** the cove mouth (0,0,60), or SparringWaters after the fight.
  - **To:** the isle mooring water `Landing.IsleMoorPoint` (-380,0,-630), about 750 studs from the cove mouth and 43 south of the jetty head (z -673).
  - **Mechanism:** sailing, then the landing verbs.
    - Anchor within `Landing.MoorStuds` (80) of the point, and the ship reads `MooredAt = "Isle"`.
    - HoldHatch's "👣 Go ashore" puts you on JettySection1's deck at IsleLanding.Bollard.AshorePoint (-380,7.5,-697), facing the isle and outside the bollard's reach.
    - Walk up in 1-stud steps: jetty (top 4), Tier2 (4, flush), IsleStep (5), Tier3 (6), where the chests are.
    - Back at the jetty head (stand within 10 studs of IsleLanding.Bollard, for example at (-378.5,7.5,-680)), "⚓ Board" puts you back on your deck (BoardPoint), carrying or not.
  - **Home:** anchor anywhere inside the BankZone, so `MooredAt = "Harbor"`. Bank, then "👣 Go ashore" puts you on HarborSpawn (0,8,232). Your berth's Bollard boards you again while the ship stays moored anywhere in the cove.
  - **Trigger:**
    - NearIsle (`Treasure.IsleWatersStuds`, 200) moves TreasureStep 1→2, and MooredAtIsle moves it 2→3.
    - The compass points at the isle point, up the berth lane first (CompassTarget "Isle"). It points home at `Landing.HarborMoorPoint` (-80,0,110) while you have cargo or the chain wants it (CompassTarget "Home").
    - The straight line home crosses the cove mouth at x ≈ -100 and clears every course buoy.

## Script Modifications
**Cycle 11** (M4 Treasure, C-HYBRID). CURRENTLY = the cycle-10 mirror at commit d12aecc, 32 scripts. The rules are in Scripts Detail ("M4, treasure"); this list is the change map.
- **New (4):** DayMath, CargoService, TreasureSpawner, BankService (with its init asserts).
- **Balance.**
  - CHANGE: the M4 rows in Config; `World.HarborBounds.MinZ` -900; `Data.EconomySaveDelaySeconds` and `Data.EconomyRetrySeconds`, with invariant 3 in the Data comment; `Guide.TreasureEnabled`; `Ui.CountUpSeconds`; RemoteCooldowns + 6 keys.
  - EDGE CASES: deep-frozen as before; every new row has a reader.
- **Content.**
  - CHANGE: TreasureSteps (6), TreasureTypes (4), TreasureStepIndex, 7 priced option rows appended, Messages 16 → 24, the new asserts (replacing Content.luau:404), and `M3_FREE_IDS`.
  - EDGE CASES: appending keeps the M3 option indices, so an equipped M3 row keeps its tile.
- **PlayerData.**
  - CURRENTLY: update reconciles silently and saves milestones only (PlayerData.luau:996-1034); autosaveThread does not retry a failed save early (873-879); mergeSeed covers 4 fields (298-328); getProgress has 2 fields (1055-1069).
  - CHANGE: validate the draft; save-soon; the failed-save retry; publishWallet; getProgress.treasureComplete; today(); the mergeSeed and devSession fields; dev UpdateProbe.
  - EDGE CASES: a refused update changes nothing and publishes nothing; a save-soon during an in-flight save is picked up by the next tick; a Failed session publishes the default wallet (0).
- **PlayerSchema.** Unchanged, byte-identical.
- **Main.** CHANGE: Workspace.Loot, REQUIRED_REMOTES, the init order, CargoService.clear first in leave, offerGift after markReady, and the DevHooks ops Cargo and UpdateProbe.
- **BoardingService.**
  - CURRENTLY: boardTo has no carry test (191-207); the berth BoardPrompt needs HullRoot within MooredMaxDistance of its pivot (320); onReturnRequest has no carry test (359-397).
  - CHANGE: landingOf and rangeOf; MooredAt and LandingInRange in the aboard loop; boardTo(allowCarry); the berth BoardPrompt accepts `landingOf == "Harbor"`; the IsleLanding BoardPrompt; AshorePrompt.
  - EDGE CASES: a missing AshorePoint warns once and refuses Ashore; a Sinking ship reads ""; ReturnRequest and the sink-respawn board refuse a carrier through boardTo.
- **HelmService.** CHANGE: the Carrying refusal (HelmService.luau:279).
- **HullService.** CHANGE: comment only (HullService.luau:406).
- **ShipwrightService.**
  - CHANGE: Shipwright_Buy (ten checks, BankService.spend, applySlot).
  - EDGE CASES: a double tap is refused by check 8 or by the mutator's grant; a Sinking ship refuses.
- **TutorialService.** CHANGE:
  - TreasureStep and TreasureComplete in start;
  - the live FightComplete sets TreasureStep 1 and no longer sends ShipwrightReady there;
  - tickTreasure and its 6 checks;
  - ShipwrightReady at TreasureComplete.
- **CourseService.** CHANGE: CompassTarget and the treasure bearings after the course and the fight.
- **HudController.** CHANGE:
  - `CARGO` and `_cargo` (at most 2 top-level locals);
  - the wallet, the cargo label and the drop button;
  - the 6 filter attributes;
  - ReturnButton hidden while carrying;
  - GateArrow on CompassTarget;
  - the treasure row and `{treasuresteps}`.
- **ShipwrightController.** CHANGE:
  - owned display from OwnedCosmetics, by exact token;
  - PriceLabel, SelectedRing, BuyButton and WalletLabel;
  - the preview recolour for colour rows;
  - Shipwright_Buy;
  - the beacon on TreasureComplete and affordability.
- **GuideRules / GuideView.** CHANGE:
  - resolveFight dispatches to resolveTreasure first (GuideRules.luau:359-370);
  - the FLOWS and keys, and the snapshot fields;
  - `TREASURE` and `_treasure` (191 locals), with HoldHatch and the IsleLanding bollard as targets;
  - `s.moored` accepts a harbor-moored ship (GuideView.luau:840-841);
  - the new attribute listeners.
- **Unchanged:** RateLimiter, ShipMath, VoxelParts, CannonMath, ShipRegistry (releasePart waits for M5), ShipController, LoadoutService, CannonService, SeatStation, ProjectileService, AiShipService, GuideTrail, GuideTrailRules, ShipVisuals, DeckFollow, both UIAnimations, PlayerSchema.

**Cycle 9** (M2 Fight, TYPE B). CURRENTLY = the cycle-8 mirror at commit 3e1fc9e, 20 scripts. The rules are in Scripts Detail; this list is the change map.
>>>>>>> REPLACE

### P70 — Progression Arc: M4
<<<<<<< FIND
- **M4 TreasureIsle:** find chests, stow them in the open rack, and choose whether to bank or push on.
=======
- **M4 TreasureIsle:** sail to the isle, go ashore, carry a chest back aboard, stow it in the open rack, sail home and bank it, then spend earned doubloons on a new look. The escalation is a third verb (carry and bank), and the first thing you own that can be lost (unbanked cargo), before M5 lets anyone else take it.
>>>>>>> REPLACE

### P71 — Build Order M1 step 4.7: the cycle-11 Sloop.json
<<<<<<< FIND
With the cycle-9 Sloop.json, a from-scratch rebuild reads `parts=163 rootWelds=162` instead: Rails 44 and BailHatch are already in it, and chunk c then skips its lift.
=======
With the cycle-9 Sloop.json, a from-scratch rebuild reads `parts=163 rootWelds=162` instead: Rails 44 and BailHatch are already in it, and chunk c then skips its lift. With the cycle-11 Sloop.json it reads `parts=168 rootWelds=167` (HoldHatch 1 + HatchCoaming 4 before its union). `unionNamed(sloop, "HatchCoaming", {CanTouch=false})` brings it to 165/164 (the 8th union), and chunk m4c then skips its hatch lift.
>>>>>>> REPLACE

### P72 — Build Order: M4 "Treasure" (cycle 11)
<<<<<<< FIND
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
=======
- **M4 "Treasure" (cycle 11, C-HYBRID; Workspace +51, template +4, ServerStorage LootModels +6 and ShipParts +1)**
  0. **Game Master, voxel-kit task** (repo and node, before any Studio step):
     - Apply the Sloop.mjs re-author a-d ("Voxel assets to author", M4) and regenerate Sloop.json.
     - Verify that `node src/hold-fast/check-specs.mjs` (in `T-Interactive/shared-assets/voxel/`) reports 0 FAIL in 140 checks, and that Sloop.json has 220 boxes.
     - Install `ServerStorage.VoxelKit` (step 0c) with VoxelBuilder and the StringValues Sloop (cycle 11), CargoRack, ChestSmall, ChestCaptain, ChestGilded, JettySection, PalmTree, Boulder, Bollard and FigureheadSeahorse.
     - Confirm the schema baseline, read-only: `gamemaster/releases/.schema-snapshot.json` reads `"version": 1` and `"hash": "da333170be26db25"` (stagedCommit d12aecc, recorded at f7d84f7).
       - Do not re-record it this cycle; CLAUDE.md step 8 records a new one only after a new STAGED, and with PlayerSchema unchanged it stays the same.
       - If the file is missing or differs, S2/S3 are not live. The proof then falls back to the `git diff --exit-code d12aecc` check (P49), and the report says so.
     - Read the start state:
       - Workspace 164 BaseParts, excluding Terrain;
       - the ServerStorage count check reads `Sloop parts=175 unions=15 joints=174 | ShipParts parts=5 unions=5 joints=0 | LootModels missing | ProjectileParts parts=2 unions=0 joints=0`;
       - Interactable 14 and Remotes 5;
       - no `M4TemplateBackup`, `TemplateBuild`, `LootBuild` or `ShipPartsBuild`;
       - no Dev attribute on ServerStorage.

  Steps 1 (world-builder) and 2 (luau-scripter) run in parallel. The scripter's play-session checks wait for the world-builder's report, because they need the patched template, LootModels and the isle.

  1. **world-builder**, in Edit. The report reads `TOTAL PART COUNT: 215 / 250`, with the template's 179, LootModels 6 and ShipParts 6 reported separately. `TAGGED OBJECTS:` reads Interactable 16, ChestSpawn 8, BankZone 1, Landing 1 and CameraPoint 5. The Interactable count excludes `ServerStorage.M4TemplateBackup`; a raw count reads 24 while the backup exists.
     - a. **The template patch:** run chunk m4c in one `execute_luau`. Then run chunk m4d while the Sloop is still in `Workspace.TemplateBuild`. Expect exactly `parts=179 rootWelds=174 motors=4 unions=17 badWeld=0 noPrimary=0 badShape=0 interactable=9 HoldHatch ok HatchCoaming ok RackBase ok RackFrame ok slots=6 prompts=3 | 0 problems`.
     - b. **Finish the template:**
       - run the step-7 parent check (0 misparented, no ParticleEmitter);
       - move the Sloop to `ServerStorage.ShipTemplates` and destroy `Workspace.TemplateBuild`;
       - `M4TemplateBackup` stays until step 8's pre-flight.
     - c. **LootModels:** run chunk m4l, then chunk m4v. Expect `ChestSmall ok ChestCaptain ok ChestGilded ok | 0 problems`. On a problem, destroy `ServerStorage.LootModels` and run m4l again, at most twice more, then stop and report. Never ship a fallback.
     - d. **Seahorse:** run chunk m4s (expect "Seahorse union"), then chunk m3b with the row `{ "Figureheads", "Seahorse", "Figurehead", Vector3.new(4, 5, 5), Vector3.new(0, 4.5, -34.5) }` added to `expect`. Expect `6 models ok | 0 problems`.
     - e. The ServerStorage count check must read `Sloop parts=179 unions=17 joints=178 | ShipParts parts=6 unions=6 joints=0 | LootModels parts=6 unions=6 joints=3 | ProjectileParts parts=2 unions=0 joints=0`.
     - f. **TreasureIsle, per its zone block:**
       - the 12 tiers, IsleUnderJetty and IsleStep;
       - JettySection1 in union mode, box-checked at (8,1,10), then cloned twice;
       - PalmTree1 and IsleBoulder1 in union mode, each cloned to its positions;
       - IsleLanding: Bollard.json in union mode at (-382.5,4,-676), flattened, with its tags, `LandingId`, BoardPrompt and AshorePoint at (-380,7.5,-697);
       - the 8 ChestSpawns and IsleCamera;
       - `ModelStreamingMode Atomic` on every JettySection, PalmTree, IsleBoulder and IsleLanding;
       - CanTouch false on every new part.
     - g. **HarborCove:**
       - the `BankZone` Part, per its block;
       - `HarborSpawn.AshorePoint`.
     - h. **Verify:** with no build folder in Workspace, run chunk m4w. Expect exactly `isle=50 total=215 spawns=8 | 0 problems`.
     - i. **If a template check fails:**
       1. Only if `ServerStorage.M4TemplateBackup.Sloop` exists: destroy `Workspace.TemplateBuild` and any Sloop in it, and destroy `ShipTemplates.Sloop` only if it has `RackBase`.
       2. If `ShipTemplates` now holds no Sloop, move the backup Sloop back to it. Then destroy the backup folder.
       3. Fix the cause and run m4c again; its asserts refuse a stale state.
       - With no backup, m4c stopped at an assert before touching the template: leave `ShipTemplates` alone.
       - A HatchCoaming or RackFrame union that fails 3 times means stop and report.
  2. **luau-scripter**, in this order (Script Modifications, cycle 11):
     1. Balance, Content, DayMath.
     2. `ReplicatedStorage.Remotes.Shipwright_Buy` and `Remotes.Cargo_Drop` (RemoteEvents).
     3. PlayerData (not PlayerSchema), BoardingService, HelmService, HullService (comment), CargoService, TreasureSpawner, BankService, ShipwrightService, TutorialService, CourseService, Main.
     4. In Edit: ShipHud's DoubloonLabel, CargoLabel and DropButton; ShipwrightGui's WalletLabel and BuyButton (with Dim); and the OptionTemplate's PriceLabel and SelectedRing (UI Brief, M4). Then HudController, ShipwrightController, GuideRules and GuideView.
     - **Verify:**
       - 36 scripts sit at the Service Architecture paths, each `--!strict`;
       - PlayerSchema.luau is byte-identical to d12aecc;
       - these connections and fires are written exactly so:
         - ShipwrightService connects `Remotes.Shipwright_Buy.OnServerEvent:Connect(`, and ShipwrightController fires `Remotes.Shipwright_Buy:FireServer(`;
         - CargoService connects `Remotes.Cargo_Drop.OnServerEvent:Connect(`, and HudController fires `Remotes.Cargo_Drop:FireServer(`;
       - `doubloons` is assigned only in BankService (script_grep `doubloons %-=` and `doubloons %+=`, and `%.doubloons =` outside PlayerData's mergeSeed and dev probe);
       - HudController compiles with loadstring plus 10 extra top-level locals, and GuideView with plus 9 (191 + 9);
       - after the world-builder's step 1, a play session boots with no error, BankService.init's asserts pass, and within 10 s:
         - `Workspace.Loot` exists and holds 6 `Chest`-tagged spawn chests, each with a PickupPrompt whose ObjectText carries its value;
         - the player reads DataState Ready, TreasureStep 0 and Doubloons 0;
         - your ship has 179 BaseParts, `MooredAt = "Harbor"` (anchored at its berth inside the BankZone) and `CargoCount = 0`;
         - `Ai_1` has 179 parts and no prompt;
       - drills T1-T11 (PLAY-TEST WALKTHROUGH, Treasure walkthrough) each read as written. The scripter reports every drill's line;
       - the M2 checks and the GuideRules check still return `0 failed`, and GuideRules.validate() is empty;
       - **kid-safety greps**, each run on its own, with 0 hits outside comments: `ProcessReceipt`, `MarketplaceService`, `PromptProductPurchase`, `PolicyService`, `TextBox`, `Decal`, `Texture`, `loadstring`, `MemoryStoreService`, and in Content `rare`, `legendary`, `lucky`, `odds`, `mystery` and `spin`. The cycle-9 Health greps stay at 0.
  3. **Game Master:**
     - Step 4.9 must read `VoxelKit gone, 0 stray`.
     - Run the mirror and mirror-gate against the committed schema snapshot. Expect no S0, S1, S2 or S3 finding, because PlayerSchema is unchanged.
     - Pass the reviewer `schema-guard: S0-S3 clean against .schema-snapshot.json v1 da333170be26db25; PlayerSchema unchanged` plus the `git diff --exit-code d12aecc` result.
  4. **luau-reviewer.** Focus:
     - **Money:**
       - `credit` and `spend` are the only doubloon writes;
       - the bank is one synchronous block, and `takeForBank` runs only after update returns true;
       - `_bankBusy`;
       - Σ value is whole, positive and at most `Bank.MaxPayout`, and BankService.init's asserts are present;
       - spend re-checks the price and ownership inside the mutator;
       - Buy's ten checks run in order, with the rate limit first, on the raw payload;
       - a double tap cannot charge twice;
       - update refuses non-finite, negative or fractional numbers before reconcile;
       - save-soon uses `math.min` and never yields;
       - a failed save retries at `EconomyRetrySeconds`;
       - no store call on a remote path;
       - PlayerSchema is byte-identical.
     - **Cargo:**
       - one holder per item, and `holder` is authoritative;
       - pickup unanchors Base before CarryWeld, all in one frame;
       - `pickupPos` is set once (`item.pickupPos or Base.Position`);
       - stow destroys CarryWeld before PivotTo and adoptPart;
       - stowInto and floatItem clear the carry only when `_carried[player] == item`;
       - the anti-teleport stow distance;
       - a rack chest has no PickupPrompt;
       - floating loot is `ForUserId`-only on the server too;
       - death never calls getCharacter, isAboard or inReach, and always clears `_carried` and `Carrying`;
       - WalkSpeed is set from `StarterPlayer.CharacterWalkSpeed`, never multiplied;
       - clear destroys everything of a leaving player;
       - `onShipDespawning` holds, and `onShipPreparing` restores and clears `_held`;
       - offerGift writes nothing and gives at most one Streak item per player.
     - **Landing:**
       - landingOf and rangeOf;
       - Ashore and the isle Board go only to server attachments, with every guard;
       - boardTo's `allowCarry` is passed only by the berth, ladder and isle prompts;
       - the berth BoardPrompt's harbor-moored clause.
     - **Structure:**
       - no require cycle (BoardingService, HelmService, TutorialService and CourseService only read attributes);
       - one writer per attribute (P40's list);
       - the Main init and leave order.
     - **Kid safety:** R1 and R3 are clean; no TextBox; nothing sold for Robux; no PolicyService need; the word and glow rules (Content Label).
     - **Client:**
       - the 6 filters and their edges;
       - DoubloonLabel is hidden while Loading;
       - GuideView at 191 locals;
       - resolveFight dispatches to resolveTreasure first, and resolveTreasure never shows two cues;
       - ShipwrightController never decides ownership: display only, by exact token from OwnedCosmetics.
  5. **ui-designer:** style the M4 elements per the UI Brief at 1651x1153, and at 844x390 if the emulator allows. Judge `Cargo.CarryOffset` on one R15 and one R6 capture, and a Gilded lid pop on a middle rack slot. Run the gambling-look check.
  6. **roblox-playtester:**
     - **Test 1:**
       - the 4 new scripts (36 in all, 37 with the ui-designer's UIAnimations count unchanged);
       - Remotes 7;
       - `ServerStorage.LootModels` (3 Models, each with Base, Lid and LidMotor) and `ShipParts.Figureheads.Seahorse`;
       - the TreasureIsle children by name, `HarborCove.BankZone` and `HarborSpawn.AshorePoint`;
       - the template's HoldHatch (3 prompts), HatchCoaming, RackBase (Slot1..6) and RackFrame;
       - the M4 HUD and ShipwrightGui elements;
       - no VoxelKit, TemplateBuild, LootBuild, ShipPartsBuild or DevHooks in Edit. `M4TemplateBackup` is present until step 8.
     - **Test 2:** substance.
     - **Test 3:**
       - both new remotes, both ways, and REQUIRED_REMOTES names them;
       - Content has 24 Messages, 6 TreasureSteps, 4 TreasureTypes and option rows 7/5/4/4.
     - **Test 4:**
       - chunk m4d on a clone of the template in a temporary `Workspace.TemplateBuild`, destroyed before m4w runs;
       - then chunks m4v and m4w;
       - the M1 gangplank raycasts unchanged.
     - **Test 5:** Scale sizing; BuyButton and DropButton at least 0.12 of screen height; both CoreGui corners clear; no TextBox.
     - **Test 6:**
       - tags: Interactable 16, ChestSpawn 8, BankZone 1, Landing 1, CameraPoint 5, SafeZone 0; Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1 and Buoy 9 unchanged;
       - the hatch prompts' OwnerOnly and filter attributes;
       - the IsleLanding BoardPrompt's `WhenMooredAt = "Isle"`, with no OwnerOnly;
       - the M4 Balance rows at their defaults (by Source text);
       - Content's asserts pass.
     - **Test 7:**
       - Workspace 215, excluding Terrain;
       - the ServerStorage count check (step 1e);
       - the kid-safety greps;
       - mirror-gate PASS with S2 and S3 live;
       - no Dev attribute on ServerStorage.
     - **Test 8:**
       - a clean boot in Memory mode, with DataState Ready within 5 s;
       - within 10 s, 6 `Chest`-tagged chests in `Workspace.Loot` with `Holder = "spawn"`;
       - your ship at 179 parts with `MooredAt = "Harbor"`;
       - the cycle-9 Ai_1 and collision-group checks.
  7. **Walkthrough** ("Treasure walkthrough (M4, cycle 11)" in PLAY-TEST WALKTHROUGH). computer-player and roblox-playtester stay read-only, except for the pure read `Invoke("Session", name)` in Part A step 14 and in call 3. The order is:
     - a. **Game Master: drills T1-T11**, in play sessions on the Memory store, with no Dev attribute set except where a drill sets one. Then stop play. A missed drill is a finding for the luau-scripter.
     - b. **Game Master, in Edit:** set the Part A seed `DevSeedJson = '{"tutorialComplete":true,"fightComplete":true}'`.
     - c. **computer-player call 1: Part A.** Round budget 75, wall clock 50 min.
     - d. **Game Master:**
       - clear DevSeedJson;
       - re-run the read-only DataStore probe on `HoldFastPlayer_v1_Studio_probe`, as in M3;
       - set `DevDataMode = "Store"`, `DevStoreTag = "c11r<n>"` (c11r1 first; never reuse a tag) and the Part B seed.
     - e. **computer-player call 2: Part B session 1.** Round budget 25, wall clock 30 min.
     - f. **Game Master: Part B session 2** (the read-only proof). Then stop play and clear every Dev attribute.
     - g. **computer-player call 3: the M1 + Fight regression**, unseeded, on the Memory store, with the reads below. Round budget 120, wall clock 80 min. A miss is a HIGH finding.
     - The quality gate needs `Level completed: yes` from calls 1 and 3.
  8. **Game Master:**
     - Pre-flight additions:
       - `ServerStorage.M4TemplateBackup` destroyed (and absent);
       - no `TemplateBuild`, `LootBuild` or `ShipPartsBuild`;
       - no `DevDayOffset`, `DevSeedJson`, `DevDataMode` or `DevStoreTag` attribute;
       - the ServerStorage count check.
     - decisions.md:
       - the landing verb, and the harbor-moored berth board;
       - Carrying as an attribute;
       - the Harbor cargo lifecycle and the death rule;
       - the anti-teleport stow and its fixed pickup point;
       - owner-only floating loot;
       - M3 rows free forever, and prices 50/150/400 as game balance;
       - BankService as the only doubloon writer;
       - save-soon, the failed-save retry, and the 25 s take-over re-weighed and kept;
       - the gift chest, with `loginDay` as the claim day;
       - PlayerSchema unchanged;
       - DailyCharts, Renown and TideEvents moved to M5;
       - HarborBounds MinZ -900.
     - next_planned:
       - M5: StealService with `releasePart`, cargo floating on an OpenSea sink, DailyCharts, RenownTiers and TideEvents;
       - vfx: a client bob for floating loot;
       - bug #32's ClimbPrompt reliability (M4 no longer depends on it).

  Chunk m4c (the template patch; Edit; VoxelKit installed):
    ```lua
    --!strict
    local CollectionService = game:GetService("CollectionService")
    local SS = game:GetService("ServerStorage")
    local kit = SS:FindFirstChild("VoxelKit") :: Folder
    local VoxelBuilder = require(kit:FindFirstChild("VoxelBuilder") :: ModuleScript) :: any
    local templates = SS:FindFirstChild("ShipTemplates") :: Folder
    local sloop = templates:FindFirstChild("Sloop") :: Model
    assert(sloop, "ShipTemplates.Sloop missing: restore it from M4TemplateBackup (step 1i)")
    assert(#templates:GetChildren() == 1, "two templates")
    assert(sloop:FindFirstChild("CannonPort1"), "not an M2 template: run M2 chunk c first")
    assert(sloop:FindFirstChild("RackBase") == nil, "Sloop already patched (RackBase present)")
    assert(SS:FindFirstChild("M4TemplateBackup") == nil, "stale M4TemplateBackup")
    assert(workspace:FindFirstChild("TemplateBuild") == nil, "stale Workspace.TemplateBuild")
    -- 0. Backup (destroyed at step 8's pre-flight), then work in Workspace: union mode needs a Workspace parent.
    local backup = Instance.new("Folder")
    backup.Name = "M4TemplateBackup"
    backup.Parent = SS
    sloop:Clone().Parent = backup
    local build = Instance.new("Folder")
    build.Name = "TemplateBuild"
    build.Parent = workspace
    sloop.Parent = build
    local root = sloop:FindFirstChild("HullRoot") :: BasePart
    local F0 = root.CFrame
    assert(F0:FuzzyEq(CFrame.new(300, 0, 0), 1e-3), "HullRoot is not at (300,0,0)")
    -- 1. HoldHatch + HatchCoaming from the cycle-11 Sloop.json, union mode (up to 3 tries). A from-scratch
    --    template (M1 step 4 with this Sloop.json) already has both; there, union a coaming that is still a Model.
    local hold = sloop:FindFirstChild("HoldHatch")
    local coaming = sloop:FindFirstChild("HatchCoaming")
    if hold == nil then
    	assert(coaming == nil, "HatchCoaming without HoldHatch: rebuild the template (M1 step 4)")
    	local sloopModel = VoxelBuilder.decode((kit:FindFirstChild("Sloop") :: StringValue).Value)
    	local keep = {}
    	for _, p in sloopModel.parts do
    		if p.name == "HoldHatch" or p.name == "HatchCoaming" then table.insert(keep, p) end
    	end
    	assert(#keep == 2, "Sloop.json lacks HoldHatch or HatchCoaming: install the cycle-11 Sloop (M4 step 0)")
    	sloopModel.parts = keep
    	for _ = 1, 3 do
    		local lifted = VoxelBuilder.build(sloopModel, { parent = build, pivot = F0, mode = "union" })
    		local h, c = lifted:FindFirstChild("HoldHatch"), lifted:FindFirstChild("HatchCoaming")
    		if h and h:IsA("Part") and c and c:IsA("UnionOperation") then
    			h.Parent = sloop
    			c.Parent = sloop
    			hold, coaming = h, c
    			lifted:Destroy()
    			break
    		end
    		lifted:Destroy() -- rebuilt, never shipped
    	end
    elseif coaming and coaming:IsA("Model") then
    	local boxes = {}
    	for _, c in coaming:GetChildren() do if c:IsA("BasePart") then table.insert(boxes, c) end end
    	local first = table.remove(boxes, 1) :: BasePart
    	local ok, u = pcall(function() return first:UnionAsync(boxes, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise) end)
    	assert(ok and u, "HatchCoaming union failed: stop and report")
    	u.Name = "HatchCoaming"
    	u.UsePartColor = false
    	u.Parent = sloop
    	coaming:Destroy()
    	coaming = u
    end
    assert(hold and hold:IsA("Part"), "no HoldHatch Part")
    assert(coaming and coaming:IsA("UnionOperation"), "HatchCoaming union failed 3 times: stop and report")
    hold.CanCollide, hold.CanQuery, hold.CanTouch = true, true, false
    coaming.CanCollide, coaming.CanQuery, coaming.CanTouch = true, true, false
    -- 2. CargoRack at the same pivot (up to 3 tries): RackBase Part + RackFrame union.
    local rackModel = VoxelBuilder.decode((kit:FindFirstChild("CargoRack") :: StringValue).Value)
    local rackBase: Part? = nil
    for _ = 1, 3 do
    	local r = VoxelBuilder.build(rackModel, { parent = build, pivot = F0, mode = "union" })
    	local b, f = r:FindFirstChild("RackBase"), r:FindFirstChild("RackFrame")
    	if b and b:IsA("Part") and f and f:IsA("UnionOperation") then
    		b.Parent = sloop
    		f.Parent = sloop
    		f.CanCollide, f.CanQuery, f.CanTouch = false, false, false
    		rackBase = b
    		r:Destroy()
    		break
    	end
    	r:Destroy()
    end
    assert(rackBase, "RackFrame union failed 3 times: stop and report")
    local rb = rackBase :: Part
    rb.CanCollide, rb.CanQuery, rb.CanTouch = true, true, false
    -- 3. Slot1..6 on RackBase at ship-local (x, 6, z), turned 180 degrees so a chest's lock faces aft.
    for i, v in { Vector3.new(-4, 6, -18), Vector3.new(0, 6, -18), Vector3.new(4, 6, -18),
    	Vector3.new(-4, 6, -22), Vector3.new(0, 6, -22), Vector3.new(4, 6, -22) } do
    	local a = Instance.new("Attachment")
    	a.Name = "Slot" .. i
    	a.CFrame = rb.CFrame:ToObjectSpace(F0 * CFrame.new(v) * CFrame.Angles(0, math.pi, 0))
    	a.Parent = rb
    end
    -- 4. HoldHatch: the Interactable tag and three prompts (the services set HoldDuration from Balance).
    CollectionService:AddTag(hold, "Interactable")
    hold:SetAttribute("InteractKind", "Hold")
    for _, spec in { { "StowPrompt", "📦 Stow", "WhenCarrying" }, { "BankPrompt", "🪙 Bank", "WhenBankable" },
    	{ "AshorePrompt", "👣 Go ashore", "WhenAshore" } } do
    	local p = Instance.new("ProximityPrompt")
    	p.Name = spec[1]
    	p.ActionText = spec[2]
    	p.ObjectText = ""
    	p.KeyboardKeyCode = Enum.KeyCode.E
    	p.HoldDuration = 0
    	p.MaxActivationDistance = 8
    	p.RequiresLineOfSight = false
    	p:SetAttribute("OwnerOnly", true)
    	p:SetAttribute(spec[3], true)
    	p.Parent = hold
    end
    -- 5. Every BasePart: Ships, CanTouch false, Anchored; a RootWeld (parented to its Part1) where missing,
    --    except HullRoot and a Motor6D Part1. The 4 new parts gain one each: 174 in all.
    local motorPart1: { [Instance]: boolean } = {}
    for _, d in sloop:GetDescendants() do
    	if d:IsA("Motor6D") and d.Part1 then motorPart1[d.Part1] = true end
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
    return "patched: run chunk m4d, the step-7 parent check, then move the Sloop back"
    ```
  Chunk m4d (the M4 template verify; the playtester re-runs it on a clone in a temporary TemplateBuild, Test 4):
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
    local parts, welds, motors, unions, badWeld, noPrimary, badShape, tagged = 0, 0, 0, 0, 0, 0, 0, 0
    for _, d in sloop:GetDescendants() do
    	if CollectionService:HasTag(d, "Interactable") then tagged += 1 end
    	if d:IsA("BasePart") then
    		parts += 1
    		if d:IsA("UnionOperation") then unions += 1 end
    		if d:IsA("MeshPart") or d:IsA("WedgePart") or d:IsA("CornerWedgePart") or (d:IsA("Part") and d.Shape ~= Enum.PartType.Block) then badShape += 1 end
    		if d ~= root then
    			local w = d:FindFirstChild("RootWeld")
    			if motorP1[d] and w then bad(d.Name .. " is a Motor6D Part1 with a RootWeld") end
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
    local function box(name: string, class: string, size: Vector3, at: Vector3, collide: boolean): string
    	local p = sloop:FindFirstChild(name)
    	if not (p and p:IsA(class)) then bad(name .. " not a " .. class) return name .. " BAD" end
    	local b = p :: BasePart
    	if not (near(b.Size, size) and near(lp(b.Position), at)) then bad(name .. " size " .. tostring(b.Size) .. " at " .. tostring(lp(b.Position))) end
    	if b.CanCollide ~= collide or b.CanQuery ~= collide or b.CanTouch then bad(name .. " collision flags") end
    	if b.CollisionGroup ~= "Ships" or not b.Anchored then bad(name .. " group/anchor") end
    	return name .. " ok"
    end
    local s1 = box("HoldHatch", "Part", Vector3.new(4, 1, 4), Vector3.new(0, 5.5, -7), true)
    local s2 = box("HatchCoaming", "UnionOperation", Vector3.new(6, 1, 6), Vector3.new(0, 5.5, -7), true)
    local s3 = box("RackBase", "Part", Vector3.new(12, 1, 8), Vector3.new(0, 5.5, -20), true)
    local s4 = box("RackFrame", "UnionOperation", Vector3.new(12, 3, 8), Vector3.new(0, 7.5, -20), false)
    local slots = 0
    local rack = sloop:FindFirstChild("RackBase")
    for i, v in { Vector3.new(-4, 6, -18), Vector3.new(0, 6, -18), Vector3.new(4, 6, -18),
    	Vector3.new(-4, 6, -22), Vector3.new(0, 6, -22), Vector3.new(4, 6, -22) } do
    	local a = rack and rack:FindFirstChild("Slot" .. i)
    	if a and a:IsA("Attachment") and near(lp(a.WorldPosition), v)
    		and root.CFrame:VectorToObjectSpace(a.WorldCFrame.LookVector):FuzzyEq(Vector3.new(0, 0, 1), 1e-3) then
    		slots += 1
    	else
    		bad("Slot" .. i)
    	end
    end
    local prompts = 0
    local hold = sloop:FindFirstChild("HoldHatch")
    for _, spec in { { "StowPrompt", "WhenCarrying" }, { "BankPrompt", "WhenBankable" }, { "AshorePrompt", "WhenAshore" } } do
    	local p = hold and hold:FindFirstChild(spec[1])
    	if p and p:IsA("ProximityPrompt") and p:GetAttribute("OwnerOnly") == true and p:GetAttribute(spec[2]) == true
    		and not p.RequiresLineOfSight and p.MaxActivationDistance == 8 then
    		prompts += 1
    	else
    		bad(spec[1])
    	end
    end
    if not (hold and CollectionService:HasTag(hold, "Interactable") and hold:GetAttribute("InteractKind") == "Hold") then bad("HoldHatch tag") end
    return string.format("parts=%d rootWelds=%d motors=%d unions=%d badWeld=%d noPrimary=%d badShape=%d interactable=%d %s %s %s %s slots=%d prompts=%d | %d problems %s",
    	parts, welds, motors, unions, badWeld, noPrimary, badShape, tagged, s1, s2, s3, s4, slots, prompts, #problems, table.concat(problems, "; "))
    ```
  Chunk m4l (LootModels build; Edit; VoxelKit installed):
    ```lua
    --!strict
    local SS = game:GetService("ServerStorage")
    local kit = SS:FindFirstChild("VoxelKit") :: Folder
    local VB = require(kit:FindFirstChild("VoxelBuilder") :: ModuleScript) :: any
    assert(SS:FindFirstChild("LootModels") == nil, "LootModels already exists: destroy it first")
    local leftover = workspace:FindFirstChild("LootBuild")
    if leftover then leftover:Destroy() end
    local build = Instance.new("Folder")
    build.Name = "LootBuild"
    build.Parent = workspace
    local out = Instance.new("Folder")
    out.Name = "LootModels"
    local problems = {}
    for i, r in { { "ChestSmall", 0.75 }, { "ChestCaptain", 1 }, { "ChestGilded", 1.25 } } do
    	local name, hz = r[1] :: string, r[2] :: number
    	local chest: Model? = nil
    	for _ = 1, 3 do
    		local m = VB.build(VB.decode((kit:FindFirstChild(name) :: StringValue).Value), { parent = build, pivot = CFrame.new(300, 60, 20 * i), mode = "union" })
    		local b, l = m:FindFirstChild("Base"), m:FindFirstChild("Lid")
    		if b and b:IsA("UnionOperation") and l and l:IsA("UnionOperation") then chest = m break end
    		m:Destroy() -- rebuilt, never shipped
    	end
    	if chest == nil then table.insert(problems, name .. " union failed 3 times") continue end
    	local m = chest :: Model
    	local base = m:FindFirstChild("Base") :: UnionOperation
    	local lid = m:FindFirstChild("Lid") :: UnionOperation
    	local origin = m:GetPivot() -- VoxelBuilder's root pivot: the base-bottom centre
    	local hinge = origin * CFrame.new(0, 1, hz) * CFrame.Angles(0, math.rad(90), 0)
    	local motor = Instance.new("Motor6D")
    	motor.Name = "LidMotor"
    	motor.Part0, motor.Part1 = base, lid
    	motor.C0 = base.CFrame:ToObjectSpace(hinge)
    	motor.C1 = lid.CFrame:ToObjectSpace(hinge)
    	motor.Parent = base
    	lid.PivotOffset = lid.CFrame:ToObjectSpace(hinge)
    	base.PivotOffset = base.CFrame:ToObjectSpace(origin)
    	m.PrimaryPart = base
    	base.Anchored = true
    	lid.Anchored = false
    	lid.Massless = true
    	for _, u in { base, lid } do
    		u.CanCollide, u.CanQuery, u.CanTouch = false, false, false
    		u.UsePartColor = false
    		u.CollisionGroup = "Default"
    	end
    	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
    	m.Parent = out
    end
    if #problems == 0 then out.Parent = SS else out:Destroy() end
    build:Destroy()
    return #problems .. " problems " .. table.concat(problems, "; ") .. " | run chunk m4v"
    ```
  Chunk m4v (LootModels verify, read-only; Game Master, world-builder and playtester):
    ```lua
    --!strict
    local lm = game:GetService("ServerStorage"):FindFirstChild("LootModels")
    if not lm then return "MISSING LootModels" end
    local out, problems = {}, {}
    for _, name in { "ChestSmall", "ChestCaptain", "ChestGilded" } do
    	local m = lm:FindFirstChild(name)
    	local b = m and m:FindFirstChild("Base")
    	local l = m and m:FindFirstChild("Lid")
    	local mo = b and b:FindFirstChild("LidMotor")
    	if not (m and m:IsA("Model") and b and b:IsA("UnionOperation") and l and l:IsA("UnionOperation") and mo and mo:IsA("Motor6D") and m.PrimaryPart == b) then
    		table.insert(problems, name .. " shape")
    		continue
    	end
    	local closed = b.CFrame * mo.C0 * mo.C1:Inverse()
    	local opened = b.CFrame * (mo.C0 * CFrame.Angles(0, 0, math.rad(80))) * mo.C1:Inverse()
    	local okClosed = closed:FuzzyEq(l.CFrame, 1e-3)
    	local up = opened.Position.Y > l.Position.Y + 0.4
    	local back = b.CFrame:PointToObjectSpace(opened.Position).Z > b.CFrame:PointToObjectSpace(l.Position).Z
    	local props = b.Anchored and not l.Anchored and l.Massless and not b.CanCollide and not l.CanCollide
    		and not b.CanQuery and not l.CanQuery and m.ModelStreamingMode == Enum.ModelStreamingMode.Atomic
    	if okClosed and up and back and props then
    		table.insert(out, name .. " ok")
    	else
    		table.insert(problems, string.format("%s closed=%s up=%s back=%s props=%s", name, tostring(okClosed), tostring(up), tostring(back), tostring(props)))
    	end
    end
    return table.concat(out, " ") .. " | " .. #problems .. " problems " .. table.concat(problems, "; ")
    ```
  Chunk m4s (ShipParts.Figureheads.Seahorse; Edit; after m4c has moved the Sloop back):
    ```lua
    --!strict
    local SS = game:GetService("ServerStorage")
    local kit = SS:FindFirstChild("VoxelKit") :: Folder
    local VB = require(kit:FindFirstChild("VoxelBuilder") :: ModuleScript) :: any
    local figs = ((SS:FindFirstChild("ShipParts") :: Folder):FindFirstChild("Figureheads")) :: Folder
    assert(figs:FindFirstChild("Seahorse") == nil, "Seahorse already exists: destroy it first")
    local sloop = (SS:FindFirstChild("ShipTemplates") :: Folder):FindFirstChild("Sloop") :: Model
    local PIVOT = (sloop:FindFirstChild("HullRoot") :: BasePart).CFrame
    local leftover = workspace:FindFirstChild("ShipPartsBuild")
    if leftover then leftover:Destroy() end
    local build = Instance.new("Folder")
    build.Name = "ShipPartsBuild"
    build.Parent = workspace
    local result = "Seahorse fell back 3 times: stop and report"
    for _ = 1, 3 do
    	local m = VB.build(VB.decode((kit:FindFirstChild("FigureheadSeahorse") :: StringValue).Value), { parent = build, pivot = PIVOT, mode = "union" })
    	local u = m:FindFirstChild("Figurehead")
    	if u and u:IsA("UnionOperation") and #m:GetChildren() == 1 then
    		m.Name = "Seahorse"
    		u.CanCollide, u.CanQuery, u.CanTouch, u.Anchored = false, false, false, true
    		u.UsePartColor = false
    		u.CollisionGroup = "Default"
    		m.Parent = figs
    		result = "Seahorse union"
    		break
    	end
    	m:Destroy()
    end
    build:Destroy()
    return result
    ```
  Chunk m4w (the world verify, read-only; world-builder and playtester; run with no build folder in Workspace):
    ```lua
    --!strict
    local CS = game:GetService("CollectionService")
    local map = workspace:FindFirstChild("Map") :: Folder
    local isle = map:FindFirstChild("TreasureIsle")
    if not isle then return "MISSING Workspace.Map.TreasureIsle" end
    local cove = map:FindFirstChild("HarborCove") :: Folder
    local problems: { string } = {}
    local function bad(s: string) table.insert(problems, s) end
    local function near(a: Vector3, b: Vector3, tol: number?): boolean return (a - b).Magnitude <= (tol or 0.05) end
    if workspace:FindFirstChild("TemplateBuild") or workspace:FindFirstChild("LootBuild") or workspace:FindFirstChild("ShipPartsBuild") then bad("a build folder is still in Workspace") end
    local isleParts, total = 0, 0
    for _, d in isle:GetDescendants() do if d:IsA("BasePart") then isleParts += 1 end end
    for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then total += 1 end end
    for k, z in { -698, -688, -678 } do
    	local s = isle:FindFirstChild("JettySection" .. k)
    	local deck = s and s:FindFirstChild("Deck")
    	if not (s and s:IsA("Model") and s.ModelStreamingMode == Enum.ModelStreamingMode.Atomic) then bad("JettySection" .. k .. " model/Atomic") end
    	if not (deck and deck:IsA("BasePart") and near(deck.Size, Vector3.new(8, 1, 10)) and near(deck.Position, Vector3.new(-380, 3.5, z))) then bad("JettySection" .. k .. ".Deck") end
    end
    local spawns = {}
    for _, p in CS:GetTagged("ChestSpawn") do
    	if p:IsA("BasePart") and p:IsDescendantOf(isle) then table.insert(spawns, p) end
    end
    for _, w in { { 30, 0 }, { -30, 0 }, { 0, 30 }, { 0, -30 }, { 21, 21 }, { 21, -21 }, { -21, 21 }, { -21, -21 } } do
    	local found = false
    	for _, p in spawns do
    		if near(p.Position, Vector3.new(-380 + w[1], 6.5, -760 + w[2])) and not p.CanCollide and not p.CanQuery then found = true end
    	end
    	if not found then bad("ChestSpawn " .. w[1] .. "," .. w[2]) end
    end
    for i, w in { { -345, -745 }, { -345, -775 }, { -415, -745 }, { -415, -775 }, { -365, -795 }, { -395, -795 } } do
    	local m = isle:FindFirstChild("PalmTree" .. i)
    	local fr = m and m:FindFirstChild("Fronds")
    	if not (m and m:IsA("Model") and near(m:GetPivot().Position, Vector3.new(w[1], 6, w[2]), 0.1)) then bad("PalmTree" .. i) end
    	if not (fr and fr:IsA("UnionOperation") and not fr.CanCollide and not fr.CanQuery) then bad("PalmTree" .. i .. ".Fronds") end
    end
    for i, w in { { -328, -760 }, { -432, -760 }, { -380, -812 }, { -350, -802 } } do
    	local m = isle:FindFirstChild("IsleBoulder" .. i)
    	if not (m and m:IsA("Model") and near(m:GetPivot().Position, Vector3.new(w[1], 4, w[2]), 0.1)) then bad("IsleBoulder" .. i) end
    end
    local landing = isle:FindFirstChild("IsleLanding")
    local bollard = landing and landing:FindFirstChild("Bollard")
    local trim = landing and landing:FindFirstChild("BollardTrim")
    local board = bollard and bollard:FindFirstChild("BoardPrompt")
    local ashore = bollard and bollard:FindFirstChild("AshorePoint")
    if not (bollard and bollard:IsA("BasePart") and CS:HasTag(bollard, "Landing") and CS:HasTag(bollard, "Interactable")
    	and bollard:GetAttribute("LandingId") == "Isle" and not bollard.CanCollide and bollard.CanQuery) then bad("IsleLanding.Bollard") end
    if not (trim and trim:IsA("BasePart") and trim.CanCollide) then bad("IsleLanding.BollardTrim") end
    if not (board and board:IsA("ProximityPrompt") and board:GetAttribute("WhenMooredAt") == "Isle" and board:GetAttribute("OwnerOnly") == nil) then bad("IsleLanding.BoardPrompt") end
    if not (ashore and ashore:IsA("Attachment") and near(ashore.WorldPosition, Vector3.new(-380, 7.5, -697), 0.1)) then bad("IsleLanding AshorePoint") end
    local zone = cove:FindFirstChild("BankZone")
    if not (zone and zone:IsA("BasePart") and CS:HasTag(zone, "BankZone") and not CS:HasTag(zone, "SafeZone")
    	and near(zone.Size, Vector3.new(280, 40, 190)) and near(zone.Position, Vector3.new(0, 10, 155))
    	and zone.Transparency == 1 and not zone.CanCollide and not zone.CanQuery and not zone.CanTouch and zone.Anchored) then bad("BankZone") end
    local spawnPad = cove:FindFirstChild("HarborSpawn")
    local harborPoint = spawnPad and spawnPad:FindFirstChild("AshorePoint")
    if not (harborPoint and harborPoint:IsA("Attachment") and near(harborPoint.WorldPosition, Vector3.new(0, 8, 232), 0.1)) then bad("HarborSpawn.AshorePoint") end
    return string.format("isle=%d total=%d spawns=%d | %d problems %s", isleParts, total, #spawns, #problems, table.concat(problems, "; "))
    ```
>>>>>>> REPLACE

### P73 — Part Budget: ServerStorage lines
<<<<<<< FIND
- the Sloop template: 158 at M1, 175 at M2, 179 at M5 (180 at runtime with the adopted emblem);
- LootModels 6;
- ShipParts 5 (3 figureheads + 2 emblems);
=======
- the Sloop template: 158 at M1, 175 at M2-M3, 179 from M4 (180 at runtime with the adopted emblem, +2 per stowed chest);
- LootModels 6 [M4];
- ShipParts 6 from M4 (4 figureheads + 2 emblems; 5 in M3);
- M4TemplateBackup (179) exists only during the cycle-11 build, until step 8.
>>>>>>> REPLACE

### P74 — Part Budget: TreasureIsle row, reserve and total
<<<<<<< FIND
| TreasureIsle [M4] | 48 | tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 3 x 3 = 9, palms 6 x 2 = 12, boulders 4, ChestSpawn 8, IsleCamera 1 |
| OpenSea outposts x2 + isles x2 [M5] | 155 | 2 x 50 + 2 x 27 + OpenSeaCamera 1 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 254 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (257 before cycle 9's SparringWaters) |

The total is 2800 of the 2800 budget, including the 254 reserve. The hard limit is 3000. Generated meshes: 0.
=======
| TreasureIsle [M4] | 50 | tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 3 x 3 = 9, IsleLanding 2 (cycle 11), palms 6 x 2 = 12, boulders 4, ChestSpawn 8, IsleCamera 1 |
| OpenSea outposts x2 + isles x2 [M5] | 155 | 2 x 50 + 2 x 27 + OpenSeaCamera 1 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 252 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (254 before cycle 11's IsleLanding; 257 before cycle 9's SparringWaters) |

The total is 2800 of the 2800 budget, including the 252 reserve. The hard limit is 3000. Generated meshes: 0.
>>>>>>> REPLACE

### P75 — Part Budget: M4 slice
<<<<<<< FIND
**M3 slice (cycle 10):**
=======
**M4 slice (cycle 11):**
- **Workspace in Edit:** 215 BaseParts excluding Terrain (164 + TreasureIsle 50 + BankZone 1). The world-builder reports `TOTAL PART COUNT: 215 / 250`.
- **ServerStorage:** the Sloop at 179 (174 RootWelds, 4 AimMotors, 17 unions), LootModels 6, ShipParts 6, ProjectileParts 2.
- **A player ship** is 179, or 180 with an emblem, plus 2 per stowed chest (at most 12). The practice ship is 179.
- **Runtime loose chests:** 6 isle chests × 2 = 12; at most 2 carried per player; at most 20 × 2 = 40 floating.
- **Runtime peak:**
  - one player: 215 + 180 + 12 (a full rack) + 2 (carried) + 179 (practice ship) + 24 (balls) + 6 + 4 (patches) + 12 (isle chests) + 40 (floating) = 674;
  - four berths: 215 + 4 × (180 + 12 + 2) + 179 + 24 + 4 × 6 + 4 + 12 + 40 = 1,274 of 2,800.
- **Client-only, outside the budget:** the trail, the particles, the preview clone and the BillboardGui beacons.
- The 2,800 total holds, with the reserve at 252. The HarborCove additions row already carried the BankZone, and the runtime loose-object row already carried the chests.

**M3 slice (cycle 10):**
>>>>>>> REPLACE

### P76 — Walkthrough: cycle 11 order
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 10 (M3).** The quality gate runs "Customize walkthrough (M3, cycle 10)" at the end of this section, in the order given by Build Order M3 step 7:
=======
## PLAY-TEST WALKTHROUGH
**Cycle 11 (M4).** The quality gate runs "Treasure walkthrough (M4, cycle 11)" at the end of this section, in the order given by Build Order M4 step 7:
- the Game Master's drills T1-T11;
- computer-player Part A on the Memory store;
- Part B, a rejoin on a Studio DataStore;
- computer-player call 3, the unseeded M1 + Fight regression.

The cycle's goal and proof are the M4 ones. The M1 and Fight walkthroughs below run once as a regression. The Customize walkthrough (M3) is not re-run: its part counts are cycle-10 values, and from M4 a ship is 179 or 180, plus 2 per stowed chest.

**Cycle 10 (M3).** The quality gate runs "Customize walkthrough (M3, cycle 10)" at the end of this section, in the order given by Build Order M3 step 7:
>>>>>>> REPLACE

### P77 — Steering chunk: isle and home modes (doc)
<<<<<<< FIND
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes.
=======
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes.
    - `MODE = "isle"` and `MODE = "home"` (M4 Part A steps 3 and 9) steer at `Landing.IsleMoorPoint` and `Landing.HarborMoorPoint`, whose NextGate* CourseService publishes (CompassTarget "Isle" or "Home"). Like spar, they stop within `Landing.ArriveStuds` (40) of the point, and return "isle reached" or "home reached" with the TreasureStep.
>>>>>>> REPLACE

### P78 — Steering chunk: MODE line
<<<<<<< FIND
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10) | "spar" (M2 step 1); call again on "timeout"
=======
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10) | "spar" (M2 step 1) | "isle" / "home" (M4 steps 3 and 9); call again on "timeout"
>>>>>>> REPLACE

### P79 — Steering chunk: distance to the moor points
<<<<<<< FIND
	if MODE == "spar" then -- M2: CourseService aims NextGate* at the practice buoy
		return ((Balance.Sparring.Center - hull.Position) * Vector3.new(1, 0, 1)).Magnitude
	end
=======
	if MODE == "spar" then -- M2: CourseService aims NextGate* at the practice buoy
		return ((Balance.Sparring.Center - hull.Position) * Vector3.new(1, 0, 1)).Magnitude
	end
	if MODE == "isle" then -- M4: CourseService aims NextGate* at the isle mooring water
		return ((Balance.Landing.IsleMoorPoint - hull.Position) * Vector3.new(1, 0, 1)).Magnitude
	end
	if MODE == "home" then -- M4: ... and home, at the west-cove point
		return ((Balance.Landing.HarborMoorPoint - hull.Position) * Vector3.new(1, 0, 1)).Magnitude
	end
>>>>>>> REPLACE

### P80 — Steering chunk: the stop branch
<<<<<<< FIND
	if MODE == "spar" and gateDistance() < Balance.Sparring.RadiusStuds * 0.4 then -- stop near the buoy, so the anchor lands well inside the zone
=======
	if (MODE == "spar" and gateDistance() < Balance.Sparring.RadiusStuds * 0.4) -- stop near the buoy, so the anchor lands well inside the zone
		or ((MODE == "isle" or MODE == "home") and gateDistance() < Balance.Landing.ArriveStuds) then -- M4: stop by the jetty or in the cove
>>>>>>> REPLACE

### P81 — Steering chunk: the stop result
<<<<<<< FIND
		result = "spar reached FightStep=" .. tostring(lp:GetAttribute("FightStep"))
=======
		result = if MODE == "spar" then "spar reached FightStep=" .. tostring(lp:GetAttribute("FightStep"))
			else MODE .. " reached TreasureStep=" .. tostring(lp:GetAttribute("TreasureStep"))
>>>>>>> REPLACE

### P82 — Fight walkthrough: M2 patch legs clear of the coaming and rack
<<<<<<< FIND
    - Slots 1/4: (sx × 7.5, 8, −16.5), 7.3 studs from the patch. Legs `{ (sx × 3.5, 8, 6), (sx × 3.5, 8, −16.5), (sx × 7.5, 8, −16.5) }`.
=======
    - Slots 1/4: (sx × 7.5, 8, −16.5), 7.3 studs from the patch. From M4 (cycle 11) the legs are `{ (sx × 4.5, 8, 6), (sx × 4.5, 8, −15), (sx × 7.5, 8, −16.5) }`. They pass clear of the HatchCoaming (x ±3, z −10..−4) and RackBase (z ≤ −16), and the stand point stays 8.15 studs from the fore CannonSeat. The cycle-9 legs `{ (sx × 3.5, 8, 6), (sx × 3.5, 8, −16.5), … }` would now climb the coaming and the rack.
>>>>>>> REPLACE

### P83 — The Treasure walkthrough (M4, cycle 11)
<<<<<<< FIND
- Humanoid.Health is below MaxHealth, the console shows a script error at server start, or a loop repeats an error.

## Risk Areas
=======
- Humanoid.Health is below MaxHealth, the console shows a script error at server start, or a loop repeats an error.

### Treasure walkthrough (M4, cycle 11)
**Goal:** play a returning kid who has finished the fight:
1. sail to Treasure Isle;
2. go ashore and carry a chest aboard;
3. stow it;
4. sail home and bank it;
5. buy a new look with the doubloons you earned.

The wallet, the bought look and the gift claim must survive a real Stop and Play (Part B).

**Proof (Part A; computer-player's win signal):**
- The player attribute `Players.<name>.Doubloons` equals `V`, the ship's `CargoValue` read just before the bank. V is at least 50, so it is above 0. PlayerData sets the attribute, from BankService.credit.
- It must read so within 3 s of the Bank hold (step 10). Then, within 3 s of the buy (step 12):
  - `Doubloons == V − 50`, `LoadoutHullStripe == "Mint"`, and `OwnedCosmetics` contains the token `Mint`;
  - the live stripes read 7fd6b0.
- GOAL VERIFICATION quotes the step-10 and step-12 Treasure snippet lines verbatim.

Treasure snippet (Server, read-only), used at every M4 read:
```lua
local CS = game:GetService("CollectionService")
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local function a(inst, name) return if inst then tostring(inst:GetAttribute(name)) else "-" end
local char = p.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
local hr = ship and ship:FindFirstChild("HullRoot")
local chests = {}
for _, base in CS:GetTagged("Chest") do
	if base:IsA("BasePart") then
		local where = if ship and base:IsDescendantOf(ship) then "ship" elseif base:IsDescendantOf(workspace.Loot) then "loot" else "other"
		local d = if root then (base.Position - root.Position).Magnitude else -1
		table.insert(chests, string.format("%s/%s/%s/%s@%.0f(%.0f,%.0f,%.0f)%s", a(base, "TypeId"), a(base, "Value"), a(base, "Holder"), where, d,
			base.Position.X, base.Position.Y, base.Position.Z, if base:FindFirstChild("CarryWeld") then "/carry" else ""))
	end
end
local parts, welds = 0, 0
if ship then
	for _, d in ship:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 elseif d:IsA("WeldConstraint") and d.Name == "RootWeld" then welds += 1 end
	end
end
local l = if hr and root then hr.CFrame:PointToObjectSpace(root.Position) else nil
return string.format("data=%s tStep=%s tDone=%s doubloons=%s banked=%s owned=%s carrying=%s walk=%s | moored=%s range=%s anchor=%s cargo=%s value=%s compass=%s | aboard=%s local=%s world=%s | parts=%d welds=%d owner=%s stripe=%s port=%s | chests=%s | health=%s",
	a(p, "DataState"), a(p, "TreasureStep"), a(p, "TreasureComplete"), a(p, "Doubloons"), a(p, "ChestsBanked"), a(p, "OwnedCosmetics"), a(p, "Carrying"),
	if hum then string.format("%.1f", hum.WalkSpeed) else "-",
	a(ship, "MooredAt"), a(ship, "LandingInRange"), a(ship, "AnchorDown"), a(ship, "CargoCount"), a(ship, "CargoValue"), a(ship, "CompassTarget"),
	a(p, "AboardShipId"), if l then string.format("%.1f,%.1f,%.1f", l.X, l.Y, l.Z) else "-",
	if root then string.format("%.1f,%.1f,%.1f", root.Position.X, root.Position.Y, root.Position.Z) else "-",
	parts, welds, if hr then (if hr:GetNetworkOwner() then "player" else "server") else "-", a(p, "LoadoutHullStripe"),
	if ship and ship:FindFirstChild("HullStripePort") then (ship.HullStripePort :: BasePart).Color:ToHex() else "-",
	table.concat(chests, " "), if hum then string.format("%d/%d", hum.Health, hum.MaxHealth) else "-")
```
- The expected ship reads are `parts = 179 + 2 × rack chests`, `welds = parts − 5 − rack chests`, and `owner=server`.

**Controls (M4):**
- **E** triggers the nearest shown prompt: "🧰 Pick up" (0.5 s hold), "📦 Stow" (0.3 s), "🪙 Bank" (1 s), "👣 Go ashore" (0.3 s), "⚓ Board", and the M1 prompts.
- For every hold, read `ShipHud.ActionButton.Text` first, then click `ShipHud.ActionButton`. It holds for HoldDuration + Ui.ActionHoldPad.
- `ShipHud.DropButton` drops a carried chest. Part A does not use it.
- Shipwright: `PlayerGui.ShipwrightGui.Panel.SlotTabs.<Slot>`, `Panel.Options.<RowId>` and `Panel.BuyButton`.
- The helm buttons and the steering chunk work as in M1 and M2.

**Navigation (M4):**
- Aboard, use ship-relative points only, with the walk chunk:
  - the hatch stand point (3, 8, −2): 6.3 from the HoldHatch centre, 2 studs off the mast;
  - from the helm exit, the legs `{ (0, 8, 14), (3, 8, 3), (3, 8, −2) }`;
  - from BoardPoint, `{ (3, 8, 3), (3, 8, −2) }`;
  - to the helm, `{ (3, 8, 3), (0, 8, 14), (3, 11, 24) }`, then E.
- World points on the isle (character_navigation):
  - the Ashore landing (−380, 7.5, −697), on JettySection1's deck, facing the isle;
  - the Board stand point at the jetty head (−378.5, 7.5, −680), 6.2 studs from IsleLanding.Bollard;
  - a chest's stand point: 5 studs from its Base toward `Treasure.FacePoint` (−380, 6, −713), flat. For the (0,+30) spawn that is (−380, 9, −725).
  - The walk goes jetty → Tier2 → IsleStep → Tier3, in 1-stud steps.
- The Counter stand point (−52, 5, 290) from HarborSpawn, as in M3.

**Hazards per zone:**
- Workspace.Map.TreasureIsle: the isle's shore rises 2 studs from the water, so a swimmer who is not carrying uses the ReturnButton. Nothing touches a character.
- Workspace.Map.HarborCove: none.

**Drills (Game Master; the luau-scripter runs them first, in its verification).** They are play sessions on the Memory store. Dev calls go through `ServerStorage.DevHooks:Invoke(...)` (Server), as in M3. `AgentControl` (scripts/, Studio helpers) is allowed for the Game Master's drills only.
- **T1. Fresh boot** (no Dev attribute). Within 10 s:
  - `data=Ready tStep=0 tDone=false doubloons=0 cargo=0 moored=Harbor parts=179`;
  - 6 `Chest` tags in `Workspace.Loot` with `Holder=spawn`, each at a ChestSpawn point with base bottom Y 6 ± 0.05;
  - `Remotes.Shipwright_Buy` and `Remotes.Cargo_Drop` exist.
- **T2. The chain starts.** Rejoin with `{"tutorialComplete":true,"fightComplete":true}`. Within 3 s: `tStep=1 tDone=false`; `compass=Isle` once aboard; Client `ShipwrightBeacon.Enabled = false`; and at the helm GuideCue is not Off.
- **T3. The gift chest.**
  - Rejoin with `{"tutorialComplete":true,"fightComplete":true,"doubloons":120,"stats":{"chestsBanked":1,"valueBanked":120,"voyagesBanked":1}}`.
  - Within 8 s: `tDone=true doubloons=120 cargo=1 value=100`, and the Toast "A gift chest is on your ship! Day 1 ⭐". Dev `Cargo` shows `rack=[{typeId:"Streak",value:100,slot:1}]`.
  - Rejoin with no seed: again `cargo=1 value=100` (unbanked, so offered again) and `doubloons=120`.
- **T4. Buy refusals and the buy.**
  - From the Client, fire `Remotes.Shipwright_Buy:FireServer(...)` with `(9,1)`, `(1,99)`, `(1.5,1)`, `("1",1)`, `(0/0,1)` and `(1,5)` (the panel is closed), 0.6 s apart. After 1 s, `doubloons=120` and `owned` are unchanged.
  - Open the panel: `AgentControl.teleport` to (−52, 5, 290), then Client `InputHoldBegin/End` on `Workspace.Map.HarborCove.HarbormasterHut.Counter.ShipwrightPrompt`.
  - `(1,2)` (CoralRed, free) is refused.
  - `(1,7)` (Midnight, 150) is refused, with the Toast "Find 30 more 🪙".
  - `(1,5)` (Mint, 50) gives `doubloons=70 owned⊇Mint stripe=Mint port=7fd6b0`.
  - `(1,5)` again is refused, and `doubloons=70`.
- **T5. Save-soon.** Within 8 s of T4's buy, `PeekStore` shows `"doubloons":70` and `"Mint":true`, without any SaveNow.
- **T6. Bad numbers.** `UpdateProbe` with `nan`, `negative` and `fraction` each returns "refused", and Session still shows `doubloons 70`.
- **T7. Bank at the berth, and board from land.**
  - The ship spawned anchored inside the BankZone (`moored=Harbor`), holding T3's gift.
  - `AgentControl.teleport` onto BoardPoint and walk to (3, 8, −2). Then, from the Client: `InputHoldBegin`, a 1.1 s wait, and `InputHoldEnd` on `HoldHatch.BankPrompt`.
  - Within 3 s: `doubloons=170 cargo=0 banked=2`, and each chest's `LidMotor.C0` has changed. Within 2 s more, no Chest is on the ship.
  - Session: `loginDay` = today and `loginStreak 1`. `PeekStore` shows them within 8 s.
  - Trigger AshorePrompt the same way. Within 2 s, `world` is within 3 studs of (0, 8, 232).
  - Walk to your berth's `Bollard` and trigger its BoardPrompt: `aboard=Ship_<UserId>` within 2 s.
  - Rejoin: `cargo=0` (no second gift today).
- **T8. An unsaved session refuses the bank.**
  - Set `DevDayOffset = 1`, then Rejoin. The gift reads `value=125` (day 2).
  - Run `SeedLock <UserId> -1`, then `SaveNow`: it returns "refused", and `data=Unsaved`.
  - Trigger BankPrompt as in T7. Expect the Toast "Can't bank right now: your progress isn't saving", with `cargo=1 doubloons=170` unchanged.
  - Rejoin (Ready) and bank it: `doubloons=295 loginStreak=2`.
- **T9. The day rules.**
  - `DevDayOffset = 3` and Rejoin: the gift reads `value=100` (a gap). Bank it: `loginStreak=1`.
  - `DevDayOffset = 0` and Rejoin: `cargo=0` (loginDay is ahead of today, so no gift).
  - Clear `DevDayOffset`.
- **T10. Carry, drop, anti-teleport and death** (with AgentControl):
  - Teleport to (−380, 9, −725) and trigger the nearest chest's PickupPrompt: `carrying=true walk=12.8`, with the chest `Holder=carried /carry` within 3 studs of the root.
  - Fire `Cargo_Drop`: the chest sits on Tier3 (base bottom Y 6 ± 0.5), with `Holder=floating`, and its PickupPrompt carries `ForUserId`. Pick it up again.
  - `AgentControl.teleport` to (0, 8, 232) while carrying, fire `Cargo_Drop`, and pick the chest up again (it now sits by HarborSpawn).
  - Teleport to your ship's BoardPoint in the harbor and walk `{ (3, 8, 3), (3, 8, −2) }` to the hatch stand point. Trigger StowPrompt: it is refused (by `Cargo.MaxStowFromPickupStuds`, from the first isle pickup), and `carrying=true`.
  - Still carrying aboard at the berth, run `AgentControl.resetCharacter`. Within 5 s:
    - `carrying=false`;
    - one chest with `Holder=floating` at base-bottom Y `World.SeaLevelY` ± 0.5, about 12 studs from the HullRoot's centre line (the anti-teleport rule refused the death stow);
    - the new character's WalkSpeed is 16;
    - `DevHooks:Invoke("Cargo", name)` shows no `carrying`.
- **T11. A sink or respawn keeps the rack.**
  - Rejoin with `{"tutorialComplete":true,"fightComplete":true,"doubloons":120,"loginDay":0,"loginStreak":0,"stats":{"chestsBanked":1,"valueBanked":120,"voyagesBanked":1}}`. `DevDayOffset` must already be cleared (T9). Expect `cargo=1 value=100` (not banked).
  - With the character on the pier, run Dev `Respawn`.
  - Within 3 s the new `Ship_<UserId>` reads `cargo=1`, the chest sits at Slot1, and the Toast reads "Your crew saved your treasure! 🧰".
  - Rejoin: that rack is gone and the gift is offered again.

Then stop play and clear DevSeedJson and DevDayOffset. T4, T5, T7, T8 and T10 are HIGH if they miss.

**Steps, Part A (computer-player call 1; Memory store).** Before it, the Game Master has set `DevSeedJson = '{"tutorialComplete":true,"fightComplete":true}'` in Edit. computer-player only reads, navigates, presses keys and clicks.
1. **Start.** Start play. Within 5 s:
   - `data=Ready tStep=1 tDone=false doubloons=0 cargo=0 moored=Harbor parts=179`;
   - Client: `ShipHud.DoubloonLabel.Visible = true`, and its Text contains "0"; `TutorialPanel.StepCounter.Text = "1/6"`; `PlayerGui.ShipwrightBeacon.Enabled = false`.
2. **Board and sail.**
   - Navigate to `Workspace.Map.HarborCove.Berth1.Gangplank` and press E (Board). Walk to the helm and press E.
   - Click `HelmPanel.AnchorButton` and wait 3 s. Click `HelmPanel.SailUpButton` once (SailNotch 1).
   - Expect `compass=Isle`, and `ShipHud.CompassBar.GateArrow.Visible = true`.
3. **Sail to the isle.** Run the steering chunk with `MODE = "isle"`, and again on "timeout", up to 240 s in all. Expect "isle reached", `tStep ≥ 2` and `range=Isle`.
4. **Anchor.** Click `HelmPanel.AnchorButton`. Within 6 s: `anchor=true moored=Isle tStep=3`.
5. **Go ashore.**
   - Click `HelmPanel.LeaveHelmButton`, then walk the legs to (3, 8, −2).
   - Client: `ShipHud.ActionButton.Text = "👣 Go ashore"`. Click ActionButton.
   - Within 2 s: `aboard=""`, and `world` within 3 studs of (−380, 7.5, −697). Client: ActionButton.Text is not "⚓ Board".
6. **Pick up a chest.**
   - Read the snippet's chest list. Take the nearest `Holder=spawn` chest and navigate to its stand point.
   - Client: ActionButton.Text = "🧰 Pick up". Read the prompt's ObjectText and note the value. Click ActionButton.
   - Within 2 s: `carrying=true walk=12.8 tStep=4`; the chest reads `/carry` within 4 studs; Client `DropButton.Visible = true` and `ReturnButton.Visible = false`.
7. **Board with the chest.**
   - Navigate to the jetty head (−378.5, 7.5, −680). Client: ActionButton.Text = "⚓ Board". Click it.
   - Within 2 s: `aboard=Ship_<UserId>`, `carrying=true`, and the chest within 4 studs of the root.
8. **Stow.**
   - Walk `{ (3, 8, 3), (3, 8, −2) }`. Client: ActionButton.Text = "📦 Stow". Click it.
   - Within 2 s: `cargo=1 value=<the noted value> carrying=false walk=16.0 tStep=5`; the chest reads `Holder=rack/ship`; `parts=181 welds=175`.
   - Client: `CargoLabel.Visible = true`.
9. **Sail home.**
   - Walk to the helm and press E. Click AnchorButton, wait 3 s, and click SailUpButton once.
   - Expect `compass=Home`. Run the steering chunk with `MODE = "home"`, and again on timeout, up to 240 s. Expect "home reached".
   - Click AnchorButton. Within 6 s: `moored=Harbor tStep=6`.
10. **Bank (the Proof).**
    - Leave the helm and walk to (3, 8, −2). Client: ActionButton.Text = "🪙 Bank".
    - Record `V = value` and `D0 = doubloons` (0). Click ActionButton.
    - Within 3 s: `doubloons == D0 + V` (≥ 50), `cargo=0 value=0 banked=1`, and the Toast "+V 🪙 banked!".
    - Within `(n−1) × 0.3 + 0.6 + 1` s: no Chest on the ship, and `parts=179`.
    - Within 2 s: `tDone=true`.
    - 5 s after the bank: Client `ShipwrightBeacon.Enabled = true`. Read the Log for `toast:The Shipwright is open! 🎨` at `Shipwright.ReadyToastDelaySeconds` ± 0.5 s after TreasureComplete.
11. **Go ashore at home.** ActionButton.Text = "👣 Go ashore". Click it. Within 2 s, `world` is within 3 studs of (0, 8, 232).
12. **Buy.**
    - Navigate to (−52, 5, 290) and press E. Click `Panel.SlotTabs.HullStripe`, then `Panel.Options.Mint`.
    - Client: `Options.Mint.PriceLabel.Visible = true`; `Panel.BuyButton.Visible = true`, its Text contains "50", and it is Interactable; `WalletLabel.Text` contains V.
    - Click `Panel.BuyButton`. Within 3 s: `doubloons == V − 50`, `owned` contains the token Mint, and `stripe=Mint port=7fd6b0`. Client: `Options.Mint.Check.Visible = true`, and BuyButton is hidden.
13. **Unaffordable.** Click `Panel.SlotTabs.Figurehead`, then `Panel.Options.Seahorse` (400). BuyButton shows "Find … more 🪙", with Interactable false. Click it anyway: after 1 s, `doubloons` is unchanged.
14. **Session read.** Run the one read-only Dev call `Invoke("Session", <name>)` (Server). It shows `"doubloons":V−50`, `"Mint":true` under ownedCosmetics, `"chestsBanked":1`, `"valueBanked":V` and `"voyagesBanked":1`.
15. **Board from land.** Close the panel and navigate to `Workspace.Map.HarborCove.Berth1.Bollard`. Client: ActionButton.Text = "⚓ Board". Click it. Within 2 s: `aboard=Ship_<UserId>` (the ship is still anchored near the HarborMoorPoint, not at its berth).
16. **Kid safety.** `scripts/ClientUiQuery.luau` (Client) finds no TextBox. At every read, `health` is at its max.
17. Stop play.

**Steps, Part B (Studio DataStore, tag c11r<n>).** The Game Master has set `DevDataMode = "Store"`, `DevStoreTag = "c11r<n>"` and `DevSeedJson = '{"tutorialComplete":true,"fightComplete":true,"doubloons":200,"stats":{"chestsBanked":1,"valueBanked":200,"voyagesBanked":1}}'`.
1. **(computer-player call 2, session 1.)** Start play. Within 35 s (normally 8): `data=Ready tDone=true doubloons=200 cargo=1 value=100` (the day-1 gift).
2. Board at Berth1 and walk to (3, 8, −2). Check ActionButton reads "🪙 Bank", then click it. Within 3 s: `doubloons=300 cargo=0 banked=2`.
3. Check ActionButton reads "👣 Go ashore", then click it. Navigate to the Counter and press E. Click the HullStripe tab, then `Options.Midnight`, then BuyButton. Within 3 s: `doubloons=150 stripe=Midnight`. This is call 2's win signal.
4. Stop play (BindToClose releases the session). Wait for Edit.
5. **(Game Master, session 2.)**
   - In Edit, the console shows no `release cut by close`.
   - Start play. Within 35 s: `doubloons=150`, `owned` contains Midnight, `stripe=Midnight`, `banked=2`, `cargo=0` (no second gift today), and Session shows `loginDay` = today with `loginStreak 1`.
   - If it reads `doubloons=300` with Midnight not owned, Studio's Stop did not flush the save and save-soon did not run in time: report a MEDIUM issue.
6. **(Game Master.)** Stop play, clear all four Dev attributes, and confirm they are gone.

**Call 3: the M1 + Fight regression** (unseeded, Memory store). It runs as cycle 10's step 7g, with these reads changed or added:
- at the Fight's live FightComplete: `TreasureStep = 1` within 1 s, with no `ShipwrightReady` toast within 8 s;
- `PlayerGui.ShipwrightBeacon.Enabled == false` at Fight steps 7, 8 and 9 (M3 read true there);
- `TutorialPanel.StepCounter.Text` reads "1/6" once the fight row hides;
- at the helm, GuideCue reads `Button:AnchorButton` or `Button:SailUpButton` (the treasure sail prep), never Off;
- the Fight step 6 Session call adds `"doubloons":0`.

The win signal stays the M2 Proof (`ShipsSunk >= 1`).

**Abort if** any of these happens (a build failure, not a player failure):
- `parts` other than 179 + 2 × rack chests (or +1 with an emblem) while the ship exists, or `welds ~= parts − 5 − rack chests`;
- `owner=player`;
- a chest with no `Chest` tag, or with two holders;
- `doubloons` changes without a bank or a buy;
- the Bank hold succeeds while `moored ~= Harbor`, or a Stow succeeds far from the pickup;
- `carrying=true` persists more than 5 s after a death;
- a DevHooks call errors;
- the snippet reads `mode=DataStore` without `DevDataMode = "Store"`;
- a TextBox appears;
- Health is below max;
- a script error at server start, or a loop repeating an error.

## Risk Areas
>>>>>>> REPLACE

### P84 — Risk: out-of-bounds margin (MinZ -900)
<<<<<<< FIND
  - M1: HarborBounds sits 240 studs inside the edge walls (x ±560 vs ±800; z -860 vs -1100). On the south, open water reaches the wall at z 400 only beyond the cove arms (|x| > 260), so the bound there is z 160 (`ArmSpanX`, `OutsideArmsMaxZ`). Inside |x| 260 the beach closes the south. MaxZ 360 alone left 40 studs there.
=======
  - M1: HarborBounds sits 240 studs inside the edge walls (x ±560 vs ±800). On the north it sits 200 studs inside from M4 (z -900 vs -1100; -860 before cycle 11), the M5 margin. On the south, open water reaches the wall at z 400 only beyond the cove arms (|x| > 260), so the bound there is z 160 (`ArmSpanX`, `OutsideArmsMaxZ`). Inside |x| 260 the beach closes the south. MaxZ 360 alone left 40 studs there.
  - M4: TreasureIsle's north edge (z -830) is 70 studs inside MinZ -900, more than the 43-stud bow. An out-of-bounds turn toward the origin therefore ends (HullRoot back inside) before a bow can touch the isle. At -860, a ship turned back from north of the isle could pin on its north face with the rudder overridden.
>>>>>>> REPLACE

### P85 — Risk: cargo leaving a ship (M4 order)
<<<<<<< FIND
- **MEDIUM: cargo leaving a ship.**
  - Anchoring a chest that is still RootWelded anchors the whole ship. Welding a carried chest into the ship would freeze the carrier under server ownership. Welding a hand to an anchored chest Base would anchor the carrier.
  - Decisions:
    - `releasePart` runs before every drop, sink, grab and owner-leave.
    - A pickup runs releasePart, then unanchors the Base, and only then creates `CarryWeld`.
    - A stow destroys `CarryWeld` before `adoptPart`.
    - Each of these happens in one frame.
    - Every RootWeld is parented to its Part1, so destroyed parts leave no orphan welds.
=======
- **MEDIUM: cargo leaving a ship.**
  - Anchoring a chest that is still RootWelded anchors the whole ship. Welding a carried chest into the ship would freeze the carrier under server ownership. Welding a character to an anchored chest Base would anchor the carrier.
  - Decisions (M4, cycle 11):
    - no M4 path moves a live chest off a rack. The bank destroys the chests in place after the pop, a despawn destroys them with the ship, and a sink or respawn re-creates them from `_held` data. `releasePart` is built with M5's grab;
    - a pickup (spawn or floating chests only) unanchors the Base, and only then creates `CarryWeld` to the HumanoidRootPart;
    - a stow destroys `CarryWeld` before PivotTo and `adoptPart`;
    - a death never refuses and always ends the carry;
    - each of these happens in one frame;
    - every RootWeld is parented to its Part1, so destroyed parts leave no orphan welds.
  - Proof: drills T10 and T11, and Part A steps 6-8.
>>>>>>> REPLACE

### P86 — Risk: the rage budget's lid-beat wording, and cargo duplication (M4)
<<<<<<< FIND
  - banking at every outpost, with the lid beat played only after the write lands.
- **HIGH if violated [M4/M5]: cargo duplication.**
  - Cargo lives only in server memory, with one holder per item, and banking is the only write. Chest Models are visuals of that holder, never data.
  - The kits' "victim left mid-carry" dupe cannot happen here, because there is nothing in the victim's save to fail to remove.
=======
  - banking at every outpost, with the lid beat played only after the in-memory update returns true (BankService).
- **HIGH if violated [M4/M5]: cargo duplication.**
  - Cargo lives only in server memory, with one holder per item, and banking is the only write. Chest Models are visuals of that holder, never data.
  - The kits' "victim left mid-carry" dupe cannot happen here, because there is nothing in the victim's save to fail to remove.
  - M4 rules (cycle 11):
    - the bank's items leave `_shipCargo` in the same frame the update returns true, before the pop;
    - `_bankBusy` refuses a second bank during the pop;
    - a rack chest has no PickupPrompt;
    - floating loot is pickable only by its carrier;
    - a leave destroys all of the player's cargo, and a rejoin starts empty;
    - the gift is credited only by banking it, and banking sets `loginDay`;
    - a despawn holds data, never models, and the restore clears `_held`;
    - a gift or restore never touches a carry in progress;
    - the stow is refused far from the first pickup point (anti-teleport), which a drop never moves.
  - Proof: drills T3, T7, T8, T10 and T11, and the reviewer.
>>>>>>> REPLACE

### P87 — Risk: isle tier ledges (the landing)
<<<<<<< FIND
- **LOW [M4/M5]: isle tier ledges.**
  - TreasureIsle's tier tops rise 2 studs each (2/4/6), and a 2-stud ledge usually needs a jump. IsleStep gives a 1-stud route from the jetty (Y 4) up to Tier3 (Y 6), where every ChestSpawn sits.
  - TreasureIsle's shore still rises 2 studs from the water, so a swimmer there uses the ReturnButton. The landing is the jetty.
=======
- **LOW [M4/M5]: isle tier ledges.**
  - TreasureIsle's tier tops rise 2 studs each (2/4/6), and a 2-stud ledge usually needs a jump. IsleStep gives a 1-stud route from the jetty (Y 4) up to Tier3 (Y 6), where every ChestSpawn sits.
  - TreasureIsle's shore still rises 2 studs from the water. A swimmer there uses the ReturnButton (when not carrying) or swims to the ship's ladder (ClimbPrompt works while carrying). The landing verb (M4: "👣 Go ashore" and "⚓ Board" at the jetty) never needs a swim.
>>>>>>> REPLACE

### P88 — Risk: the home verb is built
<<<<<<< FIND
  - A mooring or home verb belongs with M4's banking (next_planned).
=======
  - [M4] The home verb is built. Anchor anywhere in the cove, bank, then "👣 Go ashore" puts you on HarborSpawn, about 60 studs from the Counter. Your berth's bollard boards you again while the ship stays moored anywhere in the cove.
>>>>>>> REPLACE

### P89 — Risk: M4 prices resolved
<<<<<<< FIND
- **MEDIUM [M3]: M4 prices.**
  - M3 grants nothing. When M4 prices a row, a kid wearing it keeps it only if M4 grandfathers it; otherwise the load reconcile resets that slot to its default, which is always owned.
  - No profile is live before M4, so M4 and its pricing decide.
=======
- **Resolved in M4 (cycle 11): M4 prices.**
  - The premise "no profile is live" is stale: M3 is staged as v105, so Aiden's real profile may exist.
  - M4 prices only new rows. The 13 M3 rows stay free forever (the `M3_FREE_IDS` assert). Reconcile, which also runs on every update, therefore never resets an equipped look, and nothing is grandfathered.
  - Pricing an M3 row later would need SCHEMA_VERSION 2 with a one-time `MIGRATIONS[1]` grant, never a rule in reconcile.
>>>>>>> REPLACE

### P90 — Risk: the M4 risks
<<<<<<< FIND
- **LOW [M2]: no sound.** M2 ships no audio, because kit audio is often unauthorized. The Phase-2 sound-designer adds licensed library effects at moderate volume.

## Mobile Checklist
=======
- **LOW [M2]: no sound.** M2 ships no audio, because kit audio is often unauthorized. The Phase-2 sound-designer adds licensed library effects at moderate volume.
- **HIGH [M4]: doubloons lost or minted.**
  - Decisions:
    - BankService is the only doubloon writer;
    - update refuses non-finite, negative and fractional numbers;
    - the price is re-checked inside the mutator;
    - `Bank.MaxPayout`, with BankService.init's asserts;
    - save-soon (about 6 s) and the failed-save retry (about 30 s). A refused late release after the 25 s take-over loses at most about 6 s of economy changes (about 30 s after a failed write);
    - a spend and its grant, or a bank and its gift claim, share one snapshot, so a loss is consistent and never a dupe;
    - Buy and Bank require `canWrite`.
  - Proof: drills T4-T8 and Part B.
- **HIGH [M4]: a carrier stuck after death.** A dead humanoid fails every live-player guard.
  - Decision: the death rule never calls getCharacter, isAboard or inReach, and always clears `_carried` and `Carrying`.
  - Proof: drill T10, and the Abort line.
- **MEDIUM [M4]: the landing teleports.**
  - "Go ashore", the isle "Board" and the harbor-moored berth board move a character without walking.
  - Decisions:
    - the destinations are server attachments only (AshorePoint, BoardPoint);
    - each needs your own anchored ship at that landing (`landingOf`), a fresh reach check, and the aboard or bollard checks;
    - the isle AshorePoint sits outside the isle bollard's reach, so landing never offers "Board";
    - carrying is allowed only on the location-bound prompts;
    - ReturnButton and the sink-respawn board refuse a carrier;
    - the anti-teleport stow rule makes a character teleport with a chest useless.
- **MEDIUM [M4]: the template patch in place.**
  - Decisions: the backup, the HullRoot and stale-state asserts, 2 union lifts with 3 tries each, chunk m4d, the count check and the step-1i restore path.
  - A missed m4d line stops the cycle.
- **MEDIUM [M4]: the local ceilings.**
  - GuideView goes to 191 of 200 (`TREASURE` and `_treasure` only), compiled with plus 9. HudController takes at most 2 new locals, compiled with plus 10.
  - Any further guide work moves state into GuideTrail or GuideRules first.
- **MEDIUM [M4]: a kid loses unbanked cargo on leave.**
  - This is by design: it teaches M5's bank-or-risk choice.
  - It is legible: the amber CargoLabel, the compass pointing home whenever you have cargo, a bank anywhere in the cove, and a sink that keeps your cargo in the harbor.
- **LOW [M4]: streaming.** The isle is outside the 1,024 radius at spawn, and chest beacons show only once streamed in. Chests, palms, jetty sections and the landing are Atomic. The compass uses Balance points, never isle parts.
- **LOW [M4]: the lid clips the rack.** A Gilded lid on the aft row swings toward the bow row and the rails (visual only; nothing collides). `Bank.LidOpenDeg` is 80, and the ui-designer checks one middle-slot Gilded pop.
- **LOW [M4]: the carry pose.** `Cargo.CarryOffset` is judged on R15 and R6 captures; a clipping avatar is a Balance tweak.
- **LOW [M4]: isle union fallbacks.** Each isle model is built once and cloned. A fallback is retried 3 times, then reported; a palm fallback alone costs +30 parts.
- **LOW [M4]: Studio day.** `DevDayOffset` exists only in Studio drills, and live servers use `os.time()` UTC only. Team Test stays banned on HOLD FAST.

## Mobile Checklist
>>>>>>> REPLACE

### P91 — Mobile checklist: isle touch path
<<<<<<< FIND
  - on TreasureIsle [M4], IsleStep from the jetty up to Tier3 (the isle's shore rises 2 studs from the water, and the ReturnButton rescues swimmers there);
=======
  - on TreasureIsle [M4], "👣 Go ashore" (HoldHatch) and "⚓ Board" (the jetty head) with no swim, then IsleStep from the jetty up to Tier3. The isle's shore rises 2 studs from the water, and the ReturnButton rescues swimmers there who are not carrying;
>>>>>>> REPLACE

### P92 — Mobile checklist M4, and WAITING ON AIDEN (cycle 11)
<<<<<<< FIND
  - Workspace holds 164 parts in Edit, and 1,095 at the four-berth peak.

## WAITING ON AIDEN
- None (cycle 10 raises no new gate)
=======
  - Workspace holds 164 parts in Edit, and 1,095 at the four-berth peak.

- [x] M4 (cycle 11):
  - every M4 action has a touch path: Pick up, Stow, Bank, Go ashore and Board through a tap or the ActionButton; DropButton; BuyButton;
  - every new button is at least 0.12 of screen height, Scale-sized and clear of both CoreGui corners;
  - Workspace holds 215 parts in Edit, and 1,274 at the four-berth peak.

## WAITING ON AIDEN
- None (cycle 11 raises no new gate)

Cycle 11 (M4) raises nothing. For Aiden's information:
- The Shipwright's doubloon prices (50/150/400) are game balance, not the pricing gate. Doubloons are earned only, with no Robux path, no paid currency, and no row priced in both. M6 must keep Robux rows separate from doubloon rows; a row priced in both would set a Robux exchange rate, which is his gate.
- Nothing in M4 is paid, random-for-money or tradeable, so no questionnaire descriptor changes. Chests are free finds in fixed, visible tiers.
- If his real `HoldFastPlayer_v1` profile exists from v105, it loads unchanged: M3 looks stay free and the schema is untouched.
>>>>>>> REPLACE

=== DECISION SUMMARY ===

**How I handled the verifier findings.** I checked each one against the files. I accepted 13, one of them in a different place, and rejected the key claim of one.
- **1 (HIGH), death leaves a chest carried: accepted.**
  - BoardingService.getCharacter returns nil when Health <= 0 (BoardingService.luau:108), and isAboard depends on it (:159). A kid who resets aboard with a chest would be stuck, refused the helm, until they rejoined.
  - Death now has its own rule, which never refuses and always clears the carry. P36, T10 and P90 carry it, and the Abort line catches it.
- **2, drop and re-pickup moved the anti-teleport anchor: accepted.** `pickupPos = item.pickupPos or Base.Position` records the anchor once, at the spawn pickup. T10 now proves the exploit is closed.
- **3, schema baseline: the "not live" claim is rejected; the wording fix is accepted.**
  - Why rejected: `gamemaster/releases/.schema-snapshot.json` exists at HEAD. It reads version 1, hash da333170be26db25, stageVersion 105, stagedCommit d12aecc, and was committed in f7d84f7 ("schema-guard S2/S3 now live"). The verifier's `git ls-files` read predates that commit.
  - So no new record step is added. Step 0 only confirms the file read-only, and CLAUDE.md step 8 records the next one after a STAGED.
  - Accepted: P49 no longer calls S1 a hash check, and it adds the `git diff --exit-code d12aecc` proof plus a fallback if the file is missing.
- **4, resolveFight Off first: accepted.** GuideRules.luau:359-370 does return Off before any fightComplete branch, so the treasure dispatch now goes first.
- **5, stowInto always clearing the carry: accepted.** The clear is now conditional on `_carried[player] == item`, and the restore now clears `_held` and clones the chests.
- **6, T11 seed and T10 reach: accepted.** T11 resets `loginDay` and `loginStreak`, and T10 stands at the hatch stand point.
- **7, stranded after "Go ashore" in the harbor: accepted.**
  - It is confirmed at BoardingService.luau:320 (MooredMaxDistance 30), with ReturnMinDistance 60 on top.
  - The berth BoardPrompt now also accepts `landingOf == "Harbor"`, and GuideView.luau:840-841's `s.moored` matches it.
  - HudController has no berth-moored filter (grep), so the HUD needs no change.
  - The optional next_planned bullet is gone. The case is proven in T7 and Part A step 15.
- **8, the isle AshorePoint inside the bollard's reach: accepted.** It was 6.2 studs from the bollard, inside the 10-stud reach. It moves to (-380,7.5,-697), 21.3 studs away. The Board stand point stays (-378.5,7.5,-680).
- **9, the ~6 s bound ignores failed saves: accepted.** runSave returning "failed" leaves `lastSaveAt` stamped (PlayerData.luau:900). `Data.EconomyRetrySeconds` 30 now pulls the retry forward, and the stated bound is corrected.
- **10, the Ship_ReturnRequest wording: accepted.** onReturnRequest has no carry test (:359-397); the refusal comes from boardTo's new test.
- **11, exact-token OwnedCosmetics: accepted.**
- **12, MaxPayout coverage assert: accepted, but moved to BankService.init.** Content.luau requires no Balance, so the assert cannot live there.
- **13, no guide cue while carrying on the isle: accepted.** It adds `TREASURE.LandingTarget`, a table field, so no new local.
- **14, m4w counts a Test-4 clone: accepted.** The chunks are now ordered, and m4w checks for build folders.

**Landing.** Moored means anchored near a landing: within 80 studs of the isle point, or anywhere inside the whole-cove BankZone.
- "Go ashore" puts you on the isle end of the jetty (outside the bollard's reach) or on HarborSpawn.
- The jetty-head bollard, your own berth's bollard (while your ship is moored in the harbor) and the ladder all board you, carrying or not.
- ReturnButton and the sink-respawn board refuse a carrier, through boardTo.
- There is no docking alongside and no mooring physics, and bug #32 does not block M4.

**Cargo (Harbor mode).**
- **Carrying and stowing:**
  - a chest is welded to the HumanoidRootPart and held in front;
  - a rack chest has no PickupPrompt;
  - a drop onto your own deck stows the chest, a drop on land sets it on the ground, and a drop at sea floats it;
  - only the carrier can pick up floating loot.
- **Death, sink and leave:**
  - a death never refuses: it stows, or floats outboard, on the ground or at sea, and always ends the carry;
  - a sink or respawn keeps the rack;
  - a leave destroys all of your cargo.
- **Anti-teleport:** a stow is refused unless the ship is within 250 studs of the first pickup point.

**Bank.** One synchronous block:
1. validate;
2. `credit`;
3. only on true, the items leave the rack in the same frame;
4. the lids pop as server C0 writes.

A busy flag blocks a second bank, and an unsaved session cannot bank.

**Economy.**
- Chests stay 50/150/400 (EV 92.5).
- The 13 M3 rows stay free forever, so nothing is grandfathered.
- 7 new rows cost 50/150/400 (1,000 in total). A buy also equips.
- BankService is the only doubloon writer.
- Prices are game balance, not the pricing gate.

**Saves.**
- update refuses bad numbers.
- Save-soon writes an economy change within 6 s, and a failed save retries within 30 s. There is no saveNow.
- LockWaitSeconds 25 and AutosaveSeconds 120 are re-weighed and kept.

**PlayerSchema** is unchanged, and I am sure: v1, byte-identical, no migration, checked against the committed snapshot.

**Gift chest (D1).** After your first bank, each join on a new UTC day puts a gift chest on your rack: 100, then +25 per consecutive day, up to 250. It is claimed only by banking it.

**Deferred to M5:** DailyCharts, RenownTiers, TideEvents, AI cargo, floating on a sink, building `releasePart`, and bobbing.

**World.**
- Workspace goes to 215 (+51); the template to 179.
- LootModels 6 and the Seahorse are added.
- HarborBounds MinZ moves to -900.
- The budget stays 2,800, with a 252 reserve. The four-berth peak is 1,274.

**Walkthrough.** Drills T1-T11; Part A, proven by `Doubloons == CargoValue ≥ 50` plus the Mint buy and a board from land; Part B on tag c11r1; and call 3, the regression.

**Scripts and remotes:** 32 → 36 scripts, 5 → 7 remotes.

**Caveat.** This run had no Studio tools. The Studio facts come from the surveys' read-only reads, and the Game Master's step-0 read confirms the start state.

=== WAITING ON AIDEN ===
- None. Cycle 11 raises no new gate.
- For his information, not a gate:
  - doubloon prices are earned-currency game balance;
  - M6 must keep Robux rows separate from doubloon rows;
  - his possible v105 profile loads unchanged.

PATCHES COMPLETE