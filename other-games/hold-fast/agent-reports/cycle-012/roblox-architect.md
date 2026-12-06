Cycle: 12 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-012/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C "Charts" for Hold Fast (cycle 12) | Task type: C-HYBRID | Genre: naval | Kits: T-Interactive/kits/README.md (none used) | Content label target: Minimal

=== CYCLE 12 PATCHES ===
Apply the patches in order to `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md` (LF line endings). Each FIND occurs exactly once in the current file, no REPLACE creates a second copy of a later FIND, and no two patches overlap. Patches P7, P25 and P39 are new in this revision; the other patches keep the draft's order, renumbered.

### P1 — Header: cycle 12 echo and task
<<<<<<< FIND
Cycle: 11 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-011/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "M4 Treasure" (cycle 11). This revision makes the [M4] spec build-ready against the as-built M3 code (commit d12aecc, staged as HOLD FAST v105). It covers:
=======
Cycle: 12 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-012/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "Charts" (cycle 12). This revision makes the Charts notes build-ready against the as-built M4 code. The notes are section 3 of Aiden's content-expansion brief and the cycle-11 forward hooks. The M4 code is mirror 11d at commit a8accf9, staged as HOLD FAST v132, with schema baseline v2 36631f4f719c5d56. It covers:
- the ChartBoard (voxel asset #15) on the pier and four DigSpot mounds (new asset #31) on Treasure Isle's Tier3, with their placements, tags and part budget (Workspace 215 → 221);
- ChartService and BankService.grantChart:
  - ChartService runs the board, the session-only map and the hold-prompt dig;
  - grantChart puts the chest straight onto the rack and claims it at grant time in `dailyClaims.Chart`;
  - both are written against the as-built APIs, with no new remote and no schema change;
- the client:
  - ChartController's beacon and "X" (client-only, 0 parts);
  - two HudController prompt filters;
  - one CourseService compass clause;
  - the tutorial guide stays untouched;
- the Balance and Content rows (Charts, DailyCharts, Isles, the Chart chest row and 7 Messages), the economy (a fixed 150) and the UTC day rule;
- the folded bugs #32, #35, #37, #38 and #39;
- the Charts walkthrough:
  - Game Master drills C0-C15, plus the treasure regression drills T1, T3, T7 (read relative) and T11;
  - computer-player Part A on the Memory store;
  - a Part B persistence proof on a Studio DataStore;
  - the M1 + Fight regression.

Cycle 11's revision ("M4 Treasure", C-HYBRID, against the M3 code at commit d12aecc, staged as HOLD FAST v105) covered:
>>>>>>> REPLACE

### P2 — Header: changelog line and Feature
<<<<<<< FIND
M1 (cycles 4-8), M2 (cycle 9) and M3 (cycle 10) are in the changelog.
Task type: C-HYBRID | Genre: naval (Aiden's: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable)
Feature: M4 Treasure (cycle 11)
=======
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10) and M4 (cycle 11) are in the changelog.
Task type: C-HYBRID | Genre: naval (Aiden's: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable)
Feature: Charts (cycle 12)
>>>>>>> REPLACE

### P3 — Header: originality carried forward
<<<<<<< FIND
M4 builds the find-stow-bank loop and TreasureIsle that the checked design has always named, so it changes no loop, metadata or place structure beyond what was checked. No web check was run this cycle.
=======
M4 builds the find-stow-bank loop and TreasureIsle that the checked design has always named, so it changes no loop, metadata or place structure beyond what was checked. No web check was run this cycle. Cycle 12 adds a daily map-and-dig on the isle M4 already built. It is a side reason to sail out and bank, not a new loop, title, icon, keyword or zone layout, so the verdict carries again. No web check was run in cycle 12.
>>>>>>> REPLACE

### P4 — Header: part budget actuals
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 164 in Workspace plus the 175-part Sloop template and 5 ShipParts unions in ServerStorage (world-builder, cycle 10; Studio read 2026-09-28). Cycle 11 adds 51 in Workspace (215: TreasureIsle 50, BankZone 1), patches the template to 179, and adds LootModels 6 and ShipParts +1 (Seahorse) in ServerStorage. A player ship is 179, or 180 with a flag emblem, plus 2 per stowed chest; the guide trail's 24 are client-only runtime parts)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 215 in Workspace (world-builder, cycle 11: TOTAL PART COUNT 215 / 250; state.json stats.total_parts 215) plus the 179-part Sloop template, LootModels 6 and ShipParts 6 in ServerStorage. Cycle 12 adds 6 in Workspace (221: HarborCove.ChartBoard 2, TreasureIsle.DigSpots 4) and nothing in ServerStorage. A Chart chest is 2 runtime parts on a rack, like any chest; the beacon and the X are GUI, 0 parts)
>>>>>>> REPLACE

### P5 — Notes for the Game Master: cycle 12
<<<<<<< FIND
  - the Game Master runs the M4 drills, and sets and clears the Studio-only ServerStorage attributes DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset.
=======
  - the Game Master runs the M4 drills, and sets and clears the Studio-only ServerStorage attributes DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset.
- **Cycle 12 (Charts)** (Build Order, "Charts (cycle 12)"):
  - the glyph capture and the voxel-kit task come first: author DigSpot.mjs (asset #31) and capture 🗺, 📜 and ⛏;
  - adds 6 Workspace parts (HarborCove.ChartBoard 2, TreasureIsle.DigSpots 4; 221 in all) and nothing in ServerStorage;
  - adds 2 scripts (38 in all: ChartService, ChartController) and the Edit BillboardGui `StarterGui.ChartBeacon`. There is no new remote (still 7);
  - PlayerSchema stays byte-identical (v2, baseline 36631f4f719c5d56), because `dailyClaims.Chart` is a new Id in an existing v2 map;
  - folds bugs #32, #35, #37, #38 and #39;
  - the Game Master installs the helpers for its drill sessions (Build Order steps 3, 4b and 7a) and removes them before each mirror;
  - it runs drills C0-C15, plus T1, T3, T7 and T11 as the treasure regression. T7 is read relative, because T4-T6 do not run;
  - it sets and clears DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset.
>>>>>>> REPLACE

### P6 — Changelog: "## Cycle 12 (Charts, TYPE C)"
<<<<<<< FIND
## Originality Check
The figures come from the Roblox games API, given as playing now / lifetime visits. Each row shows its date.
=======
## Cycle 12 (Charts, TYPE C)
Flavour C-HYBRID. M4 is built, reviewed and staged (HOLD FAST v132; mirror 11d at commit a8accf9; PlayerSchema v2 baseline 36631f4f719c5d56). This revision makes Charts buildable against that code.
- Four surveys were checked against the mirror, the voxel kit, luau-notes and the cycle-11 reports: engineering, economy and data safety, player experience, and world assets and tooling.
- Three verifiers then reviewed the draft. Their accepted fixes are folded in:
  - the mounds' pivot;
  - installing the helpers for the step-3 drills;
  - a relative T7;
  - the value in the take prompt;
  - the ChartReady token;
  - the invitation at a day change;
  - corrected clearances and call sites.
- Where the surveys or the verifiers disagreed, the decision and its reason are below.

The counts:
- Workspace goes from 215 to 221 parts (HarborCove.ChartBoard 2, TreasureIsle.DigSpots 4). ServerStorage and the template are unchanged.
- Scripts go from 36 to 38 (ChartService, ChartController). Remotes stay at 7. PlayerSchema stays v2 and byte-identical.
- Content gains the Chart chest row (TreasureTypes 5), `Isles` (1 row), `DailyCharts` (4 rows) and 7 Messages rows (31). Balance gains `Charts` and 2 RemoteCooldowns rows.

**What a kid gets.**
- After their first bank, a notice board beside the spawn shows today's chart: "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡". The take prompt repeats "Chart chest · 150 🟡" in its ObjectText, where a phone can read it.
- A tap on "🗺 Take map" puts a big pink X over Treasure Isle, far away, and the compass arrow points there.
- They sail out, anchor by the jetty, walk up to the X and hold "⛏ Dig". A Chart chest lands on the rack. They sail home and bank it.
- There is one map per UTC day. A returning kid sees a 🗺 over the board and one toast: "A treasure map is waiting at the board! 🗺".

**Decisions.**
1. **Where the map lives.** It is kept in server memory only, as `ChartService._maps[player] = {day, spotId, bonusTypeId}`. It is never a Tool, an instance, or a value the client can write.
   - A leave or a DevHooks Rejoin drops it (`ChartService.clear` in Main's leave). A character reset or a sink keeps it.
   - The claim is saved; the map is not.
2. **The grant.** `BankService.grantChart` keeps BankService the only writer of `dailyClaims` (engineering 1, economy 1).
   - One `PlayerData.update` sets `dailyClaims.Chart = today`, and only when the stored claim is below today (the `applied` flag).
   - In the same frame, the new `CargoService.stowChart` puts the chest on the rack. The stow is typed and the Streak path is untouched, so a chart chest can never read as a Streak item and block a gift.
   - If the stow placed no new chest, the same frame undoes the claim. The test is `CargoService.countOwnItems` before and after, not the typeId, because two chart chests can share one rack across midnight.
   - A full rack grants nothing, writes no claim and keeps the map ("Hold full, bank first").
3. **Anti-teleport for the dig.** The client owns the character's position, so the dig also needs your own ship anchored at the isle: `BoardingService.landingOf(ship) == "Isle"`, computed fresh.
   - The server owns the ship's position, so the ship proves the voyage, as Stow check 9 and Bank check 9 already do (engineering 2).
   - The economy survey's "any ship position" option (a friend ferries you) is rejected. Every kid has their own ship on a Harbor server, and requiring your own ship keeps the invariant M4 was built on.
   - A refusal says "Anchor by the jetty, then dig ⚓".
4. **The post-tutorial gate.** Taking a map and digging both need the profile gate grantGift uses (`fightComplete and stats.chestsBanked >= 1`, read with PlayerData.get), plus `canWrite`.
   - A kid still in the treasure chain never sees the take prompt (`AfterTreasure`, HudController), and the server refuses one anyway.
   - So a chart chest can never skip the chain's HasChest, ChestStowed or Banked steps (engineering 3).
5. **Prompt visibility stays in HudController**, the only writer of `Enabled` (engineering 4, player experience 2).
   - The dig prompt carries `ForChartSpot = <DigSpotId>` and shows only while your `ChartSpot` attribute names that spot. The take prompt carries `AfterTreasure`.
   - Both tags (DigSpot, ChartBoard) are scanned as their parts stream in, so a filtered prompt is hidden before it can show.
   - This adds 0 new top-level locals. GuideView, GuideRules and GuideTrail are untouched.
6. **Every refusal answers with a toast:** anchor first, put the chest down first, not saving, hold full, or today's treasure already found. A wrong mound never shows a prompt, so it needs no toast (player experience 6).
7. **Guidance.**
   - One client BillboardGui (`StarterGui.ChartBeacon`) sits on an Attachment under Terrain, so it adds 0 parts. It shows:
     - the map glyph over the board while a map is on offer;
     - an "X" over your held map's mound while you hold one;
     - nothing otherwise.
   - MaxDistance is 2,000. That covers every HarborBounds corner plus the camera zoom (about 1,575).
   - CourseService gains one clause for a held map with room on the rack:
     - while the ship is not moored at the isle, `CompassTarget = "Isle"`, so the GateArrow the kid already knows points out (player experience 1);
     - while it is moored there, no arrow, whatever the cargo, so the arrow never says Home before the dig (verifier: a racked isle chest used to flip it to Home);
     - once the chest is aboard, the map is gone and the existing rule turns the arrow Home.
   - No guide rule changes.
8. **Discovery without a second invitation.** ChartService sets `ChartState` to "Open" only in two cases:
   - the kid's first bank was restored at join;
   - the UTC day changed while the kid's profile was already past the chain.
   - A kid who finishes the chain later that day stays uninvited until the next join or day (verifier). In the session where the first bank happens live, the Shipwright keeps the one invitation (M4 decision 9), and the board still works if the kid walks up to it.
   - The join toast waits `Charts.ReadyToastDelaySeconds` (8 s), so it comes after the gift toast (engineering 9). Its copy is true for a first map and for one retaken after a rejoin: "A treasure map is waiting at the board! 🗺".
9. **The day rule.** Only `PlayerData.today()` is read, so DevDayOffset drives the drills.
   - A map is taken for today's row (`DayMod == today % #DailyCharts`). It digs its own spot until `Charts.MapGraceDays` (1) more day has passed.
   - The claim is the day of the dig, and every test is `>=`. So there is at most one chart chest per UTC day number, and a map taken at 23:59 still leads to the X it drew.
   - On the 1 Hz tick, a day change refreshes the board text and every kid's state.
10. **Economy.** One weight-0 row: `Chart = {Id="Chart", DisplayName="Chart chest", Model="ChestCaptain", Value=150, Weight=0}`.
    - Every DailyCharts row names it, so every day shows the same fixed value and there is no lucky day.
    - The value is the player experience survey's 150, the Captain tier that the ChestCaptain model already stands for. The economy survey's 200 is rejected so that model and value stay one lesson.
    - It is 1.6× the expected value of a spawned chest (92.5) and below Gilded (400).
    - Fixed daily income becomes 250-400 (gift plus chart), against a 1,000-doubloon catalog. That is less than one full rack of isle chests (about 555): a reason to come back, not an inflation lever.
    - BankService.init's MaxPayout assert now covers every row, weight 0 included. A future bonus row above 400 then stops the boot instead of making a full rack unbankable. MaxPayout stays 2,400.
11. **Places.**
    - The ChartBoard stands at (10, 4, 222), turned 90°, on the pier's east side (PierSection10/11). It faces the centreline and is off the Berth1 tutorial trail.
      - Its Board centre is 14.0 studs (flat) from the HarborSpawn centre and 9.7 from the pad's nearest corner, both outside the take prompt's reach of 8.
    - Four identical mounds (Dig1-Dig4) sit on Tier3 between the IsleStep and the chest ring, so a kid meets the X empty-handed.
      - The world survey verified two more mid-isle spots. They are not used: 4 rows give enough variety, and 2 parts are saved.
    - The dig reach is 6 (6 + 8 < 15.8). ChartService warns at boot if any mound breaks that clearance.
12. **Content.Isles** (one row, TreasureIsle) gives IsleId a reader and a display name. DayMod is defined as `today % #DailyCharts`, and the Content asserts pin the row shape (engineering 8).
13. **No new remote, no schema change.** Both verbs are ProximityPrompts.
    - `dailyClaims` is `{[string]: number}`, and reconcile keeps unknown Ids, so `Chart` needs no version bump. A rollback to v132 keeps the claims.
    - PlayerSchema.luau must stay byte-identical. Schema-guard hashes the whole file, so even a comment there is an S2 CRITICAL, and the gate has no force flag (economy 2).
14. **Folded bugs:**
    - #32: Studio-only diagnostics at each early return in onClimbPrompt, re-run through call 3's M1 step 9;
    - #35: the loss drill's stand point for slots 2/5 (doc only);
    - #37: the four berth BoardPrompts read "⚓ Board" (4 Edit property writes);
    - #38: Treasure Part A arms the recorder at step 1, and its banked counts come from C;
    - #39: the steering chunk furls on an isle or home timeout and raises the sail again on the next call.
    - Deferred:
      - #36 is a GuideRules behaviour change. A kid past the chain never reaches resolveTreasure, and this cycle keeps the guide out of review.
      - The cycle-11 U residual R1 needs GuideRules and GuideView, which sits at 191 of 200.
      - Both wait for a guide cycle (next_planned). #28, #29, #30, #31 and #33 are untouched.
15. **Kid safety.** Nothing is paid, random-for-money or tradeable, and there is no TextBox.
    - The board and the take prompt show the tier and value before the trip, and the mounds are identical.
    - There is no reveal, odds, "?", timer, streak or FOMO copy (Content Label).
16. **Walkthrough.**
    - The Game Master runs drills C0-C15. It then runs the treasure regression T1, T3, T7 and T11. T7 is read relative (D0 + 50), because T4's buy does not run.
    - computer-player call 1 plays Part A on the Memory store (round budget 95).
    - Part B proves the claim across a Stop and Play on a Studio DataStore: call 2 (budget 55), then the Game Master's session 2.
    - Call 3 is the M1 + Fight regression.
    - The Treasure Part A runs again only if a regression drill misses.

## Originality Check
The figures come from the Roblox games API, given as playing now / lifetime visits. Each row shows its date.
>>>>>>> REPLACE

### P7 — M1 guide table: "⚓ Board" (#37)
<<<<<<< FIND
so "Board" ActionButton;
=======
so "⚓ Board" ActionButton (cycle 12, bug #37; "Board" before);
>>>>>>> REPLACE

### P8 — Content Label: Charts
<<<<<<< FIND
  - The gift chest's copy is positive only ("Day 3 ⭐"), never "don't lose your streak" or a countdown.
=======
  - The gift chest's copy is positive only ("Day 3 ⭐"), never "don't lose your streak" or a countdown.
  - [cycle 12] Charts:
    - the board and the take prompt show the isle and the chest's fixed tier and value ("🧰 Chart chest · 150 🟡") before the trip;
    - the four mounds are identical and unlabelled, and the X shows only on the map holder's own screen;
    - the dig confirms a known chest, with no reveal, odds, "?", spin or suspense delay;
    - the copy never says "tomorrow", "hurry" or "don't miss", and there is no streak;
    - nothing is sold, and the map is never an item that can be traded or dropped.
>>>>>>> REPLACE

### P9 — Retention: the daily chart as built
<<<<<<< FIND
  - The Daily Chart moves to cycle 12 "Charts" (Aiden's brief, 2026-09-28): a ChartBoard, today's isle and dig spot, and a fixed bonus chest claimed in `dailyClaims.Chart` at grant time.
=======
  - From cycle 12, the daily chart. After your first bank, the ChartBoard beside the spawn offers one map per UTC day.
    - You sail to Treasure Isle, anchor, and dig at the X. A Chart chest lands on your rack: a fixed 150, shown on the board. It is claimed at grant time in `dailyClaims.Chart`.
    - A returning kid is invited by a 🗺 beacon over the board and one join toast, after the gift toast.
    - There is no streak, countdown or missed-day copy. A map left undug costs nothing.
>>>>>>> REPLACE

### P10 — Service tree: CargoService, BankService, ChartService
<<<<<<< FIND
    CargoService            (ModuleScript) [M4]  cargo items and their one holder (memory only): spawn chests, carry, stow, drop, death, floating loot, sink hold/restore, the gift stow (stowGift); writes Carrying, CargoCount, CargoValue
    TreasureSpawner         (ModuleScript) [M4]  fills the ChestSpawn points from Content.TreasureTypes (weighted, fixed visible tiers)
    BankService             (ModuleScript) [M4]  BankPrompt; the only doubloon writer (credit, spend); the gift grant (grantGift: dailyClaims.Streak, loginDay, loginStreak); the lid pop
=======
    CargoService            (ModuleScript) [M4]  cargo items and their one holder (memory only): spawn chests, carry, stow, drop, death, floating loot, sink hold/restore, the gift stow (stowGift), [cycle 12] the chart stow (stowChart, countOwnItems); writes Carrying, CargoCount, CargoValue
    TreasureSpawner         (ModuleScript) [M4]  fills the ChestSpawn points from Content.TreasureTypes (weighted, fixed visible tiers)
    BankService             (ModuleScript) [M4]  BankPrompt; the only doubloon writer (credit, spend); the gift grant (grantGift: dailyClaims.Streak, loginDay, loginStreak); [cycle 12] the chart grant (grantChart: dailyClaims.Chart); the lid pop
    ChartService            (ModuleScript) [cycle 12]  the ChartBoard's ChartPrompt, the session-only map, the DigPrompts, the board text (ChartGui labels, ChartPrompt.ObjectText) and the day tick; writes ChartState, ChartSpot, ChartPoint; never calls PlayerData.update
>>>>>>> REPLACE

### P11 — Service tree: ChartBeacon
<<<<<<< FIND
  ShipwrightBeacon          (BillboardGui, ResetOnSpawn false) [M3]  the "🎨" landmark over the Counter
=======
  ShipwrightBeacon          (BillboardGui, ResetOnSpawn false) [M3]  the "🎨" landmark over the Counter
  ChartBeacon               (BillboardGui, ResetOnSpawn false) [cycle 12]  the map glyph over the ChartBoard, or the "X" over your held map's mound (ChartController); 0 parts
>>>>>>> REPLACE

### P12 — Service tree: ChartController
<<<<<<< FIND
  ShipVisuals               (LocalScript) [M1]
Workspace
=======
  ShipVisuals               (LocalScript) [M1]
  ChartController           (LocalScript) [cycle 12]  drives ChartBeacon from ChartState, ChartPoint and DataState; no remote, never a prompt
Workspace
>>>>>>> REPLACE

### P13 — Service tree: world objects
<<<<<<< FIND
    HarborCove              (Folder) [M1]
    BuoyCourse              (Folder) [M1]
    TreasureIsle            (Folder) [M4]  12 tier boxes, IsleUnderJetty, IsleStep, JettySection1-3, IsleLanding (Model), PalmTree1-6, IsleBoulder1-4, ChestSpawn1-8, IsleCamera (50 parts)
=======
    HarborCove              (Folder) [M1]  [cycle 12] + ChartBoard (Model, Atomic: Board, Frame)
    BuoyCourse              (Folder) [M1]
    TreasureIsle            (Folder) [M4]  12 tier boxes, IsleUnderJetty, IsleStep, JettySection1-3, IsleLanding (Model), PalmTree1-6, IsleBoulder1-4, ChestSpawn1-8, IsleCamera, [cycle 12] DigSpots (Folder: DigSpot1-4) (54 parts)
>>>>>>> REPLACE

### P14 — Scripts Detail, Content: cycle 12 tables
<<<<<<< FIND
  - DailyCharts waits for cycle 12 Charts, RenownTiers and TideEvents for M5, and HoldUpgrades for after M5. None of these tables exists in M4 (Test 3).
=======
  - RenownTiers and TideEvents wait for M5, and HoldUpgrades for after M5. None of these tables exists (Test 3). DailyCharts landed in cycle 12 (below).
- Cycle 12 adds (Charts):
  - the Chart chest row in `TreasureTypes` (5 rows), the keyed table `Isles` (1 row) and the list `DailyCharts` (4 rows);
  - 7 Messages rows (31 in all);
  - the Charts asserts listed under Config.
>>>>>>> REPLACE

### P15 — Scripts Detail, Main: cycle 12 wiring
<<<<<<< FIND
    - Rejoin's leave now destroys the player's cargo, as a real leave does. Respawn (despawn, then spawnFor) keeps the rack through CargoService's hold and restore.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
=======
    - Rejoin's leave now destroys the player's cargo, as a real leave does. Respawn (despawn, then spawnFor) keeps the rack through CargoService's hold and restore.
- **Cycle 12 (Charts)** plugs into the same startup and lifecycle. The code is in Script Modifications, "Cycle 12", Main.
  - **Step 5.** `REQUIRED_REMOTES` is unchanged, because Charts adds no remote.
  - **Step 6.** `ChartService.init()` runs right after `BankService.init()` and before `ShipwrightService.init()`. It binds the ChartPrompt and the DigPrompts, writes the board text and starts the day tick.
  - **Require graph (no cycle):** ChartService → BankService, BoardingService, ShipRegistry, PlayerData, RateLimiter. Only Main requires ChartService. CourseService reads only its `ChartState` attribute.
  - **joinData.** After `BankService.grantGift`, and only while `player.Parent == Players`: `safeCall("ChartService.onJoin", ChartService.onJoin, player)`.
  - **leave.** `safeCall("ChartService.clear", ChartService.clear, player)` runs right after `CargoService.clear`. A DevHooks Rejoin keeps the Player object, so a map cleared only on PlayerRemoving would survive a simulated rejoin.
  - **DevHooks** gains `"Chart", playerName`: the read-only JSON from `ChartService.devState(player)`.
    - It is the one Charts op, and a pure read, so computer-player may call it through the Chart snippet.
    - DevDayOffset already covers the day override.

**ShipRegistry (ModuleScript) — ServerScriptService.Services.ShipRegistry [M1]**
>>>>>>> REPLACE

### P16 — CargoService detail: nil pickupPos (stale note)
<<<<<<< FIND
That is unreachable in M4, where no rack chest can be lifted, but it becomes live with M5 steal and Charts.
=======
That is unreachable in M4, where no rack chest can be lifted. It becomes live with M5 steal only: Charts (cycle 12) places its chest on the rack and never carries one.
>>>>>>> REPLACE

### P17 — CargoService detail: stowChart, countOwnItems
<<<<<<< FIND
- **`freeSlot(ship): number?`** and **`hasStreakItem(player): boolean`** (in any holder) are read-only helpers for grantGift's pre-checks.
=======
- **`freeSlot(ship): number?`** and **`hasStreakItem(player): boolean`** (in any holder) are read-only helpers for grantGift's pre-checks.
- **`stowChart(player, typeId): boolean`** [cycle 12] has one caller, BankService.grantChart, in the frame in which its update committed.
  - It refuses a typeId whose TreasureTypes row is missing, has Weight above 0, or is `Streak`.
  - It re-checks the player's ship (exists, not Sinking, a free slot).
  - It places one item of that row on the lowest free slot at the row's fixed `Value`, through `placeOnRack`: `originUserId` the player, no `pickupPos`, holder "rack".
  - It writes nothing to the profile and never touches a carry in progress. `stowGift` is unchanged.
- **`countOwnItems(player, typeId): number`** [cycle 12] counts the player's items of that type in any holder (`_items`). grantChart's undo compares it before and after the stow.
>>>>>>> REPLACE

### P18 — BankService detail: init assert over every row
<<<<<<< FIND
  - `Bank.MaxPayout >= Cargo.MaxSlots * math.max(maxSpawnValue, TreasureTypes.Streak.Value * (1 + (Streak.MaxDays - 1) * Streak.DayBonusFactor))`, where maxSpawnValue is the highest Value among the rows with Weight > 0;
=======
  - `Bank.MaxPayout >= Cargo.MaxSlots * math.max(maxValue, TreasureTypes.Streak.Value * (1 + (Streak.MaxDays - 1) * Streak.DayBonusFactor))`. [cycle 12] maxValue is the highest Value among **every** TreasureTypes row, weight 0 included (before, only the rows with Weight > 0). A chart bonus row above 400 therefore stops the boot instead of making a full rack unbankable;
>>>>>>> REPLACE

### P19 — BankService detail: writes and exports
<<<<<<< FIND
  - `dailyClaims.Streak`, `loginDay` and `loginStreak` (grantGift).
- It exports `spend`, `grantGift`, and the Studio-only
=======
  - `dailyClaims.Streak`, `loginDay` and `loginStreak` (grantGift);
  - [cycle 12] `dailyClaims.Chart` (grantChart; Script Modifications, "Cycle 12").
- It exports `spend`, `grantGift`, [cycle 12] `grantChart`, and the Studio-only
>>>>>>> REPLACE

### P20 — BankService detail: RackFull is the normal chart case
<<<<<<< FIND
    - At a real join the rack is empty, so this is the path Charts will use.
=======
    - At a real join the rack is usually empty. [cycle 12] For Charts a full rack is a normal case, because a kid digs mid-trip with isle chests already racked. grantChart grants nothing and writes no claim, and the map stays held (Script Modifications, "Cycle 12").
>>>>>>> REPLACE

### P21 — Scripts Detail: ChartService, ChartController, grantChart pointers
<<<<<<< FIND
**BoardingService [M4 changes]** (it requires nothing new)
=======
**ChartService (ModuleScript) — ServerScriptService.Services.ChartService [cycle 12]**
- Purpose: the daily chart. It covers the ChartBoard's take prompt, the session-only map, the dig prompts, the board text and the day tick.
  - It is the only writer of the player attributes `ChartState`, `ChartSpot` and `ChartPoint`, of `ChartBoard.Board.ChartGui`'s two labels, and of `ChartBoard.Board.ChartPrompt.ObjectText`.
  - It never calls PlayerData.update; BankService.grantChart writes the claim.
- Key functions:
  - exported: `init`, `onJoin`, `clear`, and `devState` (Studio only);
  - module-local: `onChartPrompt`, `onDigPrompt`, `refresh`, `stateFor`, `renderBoard`, `rowFor`, `onHeartbeat`.
- Depends on:
  - BankService (grantChart);
  - BoardingService (getCharacter, inReach, landingOf);
  - ShipRegistry (getShip, serverMode);
  - PlayerData (get, canWrite, today);
  - RateLimiter, Balance.Charts, and Content (DailyCharts, Isles, TreasureTypes, MessageIndex).
- Interacts with:
  - Main: init after BankService, onJoin after grantGift, clear after CargoService.clear, and DevHooks "Chart";
  - HudController (the ForChartSpot filter reads ChartSpot), ChartController (ChartState, ChartPoint) and CourseService (ChartState).
- Rules and code: Script Modifications, "Cycle 12".

**ChartController (LocalScript) — StarterPlayer.StarterPlayerScripts.ChartController [cycle 12]**
- Purpose: the chart beacon. `PlayerGui.ChartBeacon` is adorned to a client Attachment `ChartBeaconPoint` under `workspace.Terrain` (0 parts, never hidden by streaming).
  - It shows the map glyph over `Charts.BoardBeaconPosition` while `ChartState == "Open"` and DataState is Ready.
  - It shows "X" over `ChartPoint + (0, Charts.XLiftStuds, 0)` while `ChartState == "Held"`.
  - Otherwise it is hidden.
- It fires no remote and never touches a prompt. It copies the Attachment pattern of ShipwrightController.client.luau:336-348 and :894-895 (the brief's :205-231 reference is stale).

**BankService.grantChart and CargoService.stowChart [cycle 12]**: see BankService and CargoService above, and Script Modifications, "Cycle 12".

**BoardingService [M4 changes]** (it requires nothing new)
>>>>>>> REPLACE

### P22 — Data Flow: server-side prompts
<<<<<<< FIND
- M4: `PickupPrompt` (on a chest's Base), `StowPrompt`, `BankPrompt` and `AshorePrompt` (on HoldHatch), and the IsleLanding `BoardPrompt`
=======
- M4: `PickupPrompt` (on a chest's Base), `StowPrompt`, `BankPrompt` and `AshorePrompt` (on HoldHatch), and the IsleLanding `BoardPrompt`
- Cycle 12: `ChartPrompt` (on `HarborCove.ChartBoard.Board`, tag ChartBoard) and `DigPrompt` (on each `TreasureIsle.DigSpots.DigSpot<N>`, tag DigSpot). ChartService binds both.
  - There is no remote. The client sends nothing but the engine's trigger; the map, the spot and the grant are all server state.
  - The checks run in order, with the rate limit first (`RemoteCooldowns.ChartPrompt` 0.5, `RemoteCooldowns.DigPrompt` 1.2). They are listed under Script Modifications, "Cycle 12", ChartService.
>>>>>>> REPLACE

### P23 — Data Flow: server-to-client pushes
<<<<<<< FIND
    - Each has one server writer. The client never infers ownership, cargo or money.
=======
    - Each has one server writer. The client never infers ownership, cargo or money.
  - Cycle 12 (Charts):
    - the player attributes, each written only by ChartService:
      - `ChartState` ("" | "Open" | "Held" | "Done");
      - `ChartSpot` (the held map's DigSpotId; "" when none);
      - `ChartPoint` (Vector3, the held map's mound centre; nil when none);
    - the text of the ChartBoard's `ChartGui.IsleLabel` and `ChestLabel`, and `ChartPrompt.ObjectText` (ChartService, at boot and on a UTC day change);
    - `Ui_Notify` gains ChartReady, ChartTaken, ChartDug, ChartDone, ChartAnchorFirst, ChartDropFirst and NotSavingChart. ChartService also sends the existing RackFull.
    - Player attributes replicate to every client, so anyone can read today's spot. That leaks nothing: every kid gets the same spot today, and the server refuses a dig without a held map.
>>>>>>> REPLACE

### P24 — Config (Balance): Charts rows
<<<<<<< FIND
| Guide.TreasureEnabled [M4] | boolean | true | GuideRules | kill switch for the treasure chain's cues; false gives Off after FightComplete, as in M3 |
=======
| Guide.TreasureEnabled [M4] | boolean | true | GuideRules | kill switch for the treasure chain's cues; false gives Off after FightComplete, as in M3 |
| RemoteCooldowns.ChartPrompt / DigPrompt [cycle 12] | number | 0.5 / 1.2 | RateLimiter (ChartService) | the take is a tap, so one per half second; the dig is 0.8 × Charts.DigHoldSeconds, as for the M2 and M4 holds |
| Charts.BoardPromptMaxDistance / DigPromptMaxDistance [cycle 12] | number | 8 / 6 | ChartService (binds both prompts; the server reach adds Prompts.ServerSlackStuds) | the board stand point (6, 7.5, 222) is 3.8 from the Board; the HarborSpawn centre is 14.0 away and the pad's nearest corner 9.7, so the take never shows at the spawn. Dig 6 + Cargo.PickupPromptMaxDistance 8 = 14 < 15.8 (the nearest ChestSpawn to any dig spot), so Pick up and Dig never show together (ChartService boot warning) |
| Charts.DigHoldSeconds [cycle 12] | number | 1.5 | ChartService | a deliberate dig, as long as a patch |
| Charts.MapGraceDays [cycle 12] | number | 1 | ChartService | a map taken on UTC day d still digs its spot through day d + 1, so a map taken just before midnight is not lost mid-voyage (UTC midnight is 17:00-20:00 in the US) |
| Charts.CheckHz [cycle 12] | number | 1 | ChartService | the day tick (board text, invitations, map expiry) and the ChartState refresh |
| Charts.ReadyToastDelaySeconds [cycle 12] | number | 8 | ChartService (init assert: at least Streak.GiftToastDelaySeconds + Ui.ToastSeconds) | "A treasure map is waiting at the board!" waits for the gift toast (4 + 3 + 1), because toasts do not queue |
| Charts.BeaconMaxStuds / BeaconSizePx [cycle 12] | number | 2000 / 56 | ChartController; ChartService (boot warning) | the farthest HarborBounds corner is 1,447 studs from a dig spot; with the 128-stud camera zoom that is about 1,575. A swimmer at the edge-wall corner reaches 1,771. The glyph is 56 px |
| Charts.XLiftStuds / BoardBeaconPosition / XColorHex [cycle 12] | number / Vector3 / string | 4 / (10, 14, 222) / "FF3B6B" | ChartController | the X floats 4 studs above the mound's centre; the map glyph floats 3 studs above the ChartBoard roof (top Y 11); the X uses the trail's pink-red |
>>>>>>> REPLACE

### P25 — Messages row 20: ChartService also sends RackFull
<<<<<<< FIND
and by BankService.grantGift when a gift is due and no slot is free.
=======
and by BankService.grantGift when a gift is due and no slot is free. [cycle 12] ChartService also sends it at a dig with a full rack (nothing granted, no claim, the map stays held).
>>>>>>> REPLACE

### P26 — Content tables: Messages 25-31
<<<<<<< FIND
  - ShipwrightReady (15) keeps its text. From M4, TutorialService sends it after a live TreasureComplete, not after FightComplete.
=======
  25. ChartReady "A treasure map is waiting at the board! 🗺" [cycle 12] (ChartService, when ChartState turns "Open": at join after `Charts.ReadyToastDelaySeconds`, or on a UTC day change). The text is true for a first map and for one retaken after a rejoin.
  26. ChartTaken "Map taken! Sail to the X 🏝" [cycle 12] (ChartService; a second take the same day repeats it).
  27. ChartDug "A chart chest is on your ship! 🧰" [cycle 12] (ChartService, after grantChart returns "granted").
  28. ChartDone "Today's treasure is found! ⭐" [cycle 12] (ChartService, at the board or the mound once today is claimed).
  29. ChartAnchorFirst "Anchor by the jetty, then dig ⚓" [cycle 12] (ChartService: your ship is not anchored at the isle).
  30. ChartDropFirst "Put your chest down, then dig" [cycle 12] (ChartService: carrying).
  31. NotSavingChart "No map right now: your progress isn't saving" [cycle 12] (ChartService: an unsaved session, at the take and at the dig).
  - The map glyph in row 25 is the one the Build Order step-0a capture chooses (🗺, then 📜, then none). The ui-designer checks every new row against the Toast's 338 px at 14 px GothamBold.
  - ShipwrightReady (15) keeps its text. From M4, TutorialService sends it after a live TreasureComplete, not after FightComplete.
>>>>>>> REPLACE

### P27 — Content asserts: Charts
<<<<<<< FIND
  - [M4] every TreasureSteps Check is one of TutorialService's check names (TutorialService.init warns), and its Guide is a GuideRules flow (validate).
=======
  - [M4] every TreasureSteps Check is one of TutorialService's check names (TutorialService.init warns), and its Guide is a GuideRules flow (validate).
  - [cycle 12] `DailyCharts` is not empty. The DayMod values are whole numbers covering 0..#DailyCharts − 1, each exactly once.
  - [cycle 12] Every IsleId is an `Isles` key, and every DigSpotId is a non-empty string.
  - [cycle 12] Every BonusTypeId names a TreasureTypes row with Weight 0 that is not `Streak` (a Streak-typed bonus would trip hasStreakItem and block a gift). The existing Model assert already limits it to the three LootModels.
  - [cycle 12] Every `Isles` row is keyed by its Id (assertKeyedById).
  - [cycle 12] A DigSpotId with no mound in the place is a world fault, not a config fault. ChartService.init warns about it.
>>>>>>> REPLACE

### P28 — Content tables: Chart row, Isles, DailyCharts as built
<<<<<<< FIND
  - Streak "Gift chest" ChestCaptain 100 0 (never spawned; BankService.grantGift claims it and CargoService.stowGift places it).
  - The expected value of a spawned chest is 92.5.
- Deferred in cycle 11, because M4 has one isle, no voyages and no steal: RenownTiers and TideEvents go to M5, DailyCharts to cycle 12, and HoldUpgrades to after M5. None of these tables exists in M4's Content, and Test 3 counts none of them:
  - `RenownTiers` (thresholds on `stats.valueBanked` of 0, 500, 2000, 6000, 15000);
  - `DailyCharts` [cycle 12 "Charts"; Aiden's brief 2c]: rows `{DayMod, IsleId, DigSpotId, BonusTypeId}`, with a visible, deterministic bonus.
    - The shape is fixed now. M4 builds no table and no reader, so the "every new row has a reader" rule is untouched.
    - The claim will be `dailyClaims.Chart`, written at grant time like the Streak gift;
=======
  - Streak "Gift chest" ChestCaptain 100 0 (never spawned; BankService.grantGift claims it and CargoService.stowGift places it).
  - Chart "Chart chest" ChestCaptain 150 0 [cycle 12] (never spawned; BankService.grantChart claims it and CargoService.stowChart places it). It uses the Captain tier's model and value, so the model still reads as its value.
  - The expected value of a spawned chest is 92.5.
- `Isles` [cycle 12]: rows `{Id, DisplayName, Icon}`, keyed by Id.
  - There is one row: `TreasureIsle = {Id="TreasureIsle", DisplayName="Treasure Isle", Icon="🏝"}`.
  - ChartService's board text reads it.
  - At M5 the rows gain the isles' moor points, which live in `Balance.Landing` today.
- `DailyCharts` [cycle 12; Aiden's brief 2c]: rows `{DayMod, IsleId, DigSpotId, BonusTypeId}`. Today's row is the one whose `DayMod == PlayerData.today() % #DailyCharts`:
  1. DayMod 0, TreasureIsle, Dig1, Chart
  2. DayMod 1, TreasureIsle, Dig3, Chart
  3. DayMod 2, TreasureIsle, Dig2, Chart
  4. DayMod 3, TreasureIsle, Dig4, Chart
  - The spot moves each day. The isle, the chest tier and its value never do, so the board shows a fixed value every day. The claim is `dailyClaims.Chart`, written at grant time like the Streak gift.
- Deferred in cycle 11, because M4 has one isle, no voyages and no steal: RenownTiers and TideEvents go to M5, and HoldUpgrades to after M5 (DailyCharts landed in cycle 12, above). None of these tables exists in Content, and Test 3 counts none of them:
  - `RenownTiers` (thresholds on `stats.valueBanked` of 0, 500, 2000, 6000, 15000);
>>>>>>> REPLACE

### P29 — Player Data: what is saved
<<<<<<< FIND
    - [v2] `dailyClaims.Streak`: the UTC day the gift was claimed, at grant time. `upgrades` and `records` stay empty in M4.
=======
    - [v2] `dailyClaims.Streak`: the UTC day the gift was claimed, at grant time. `upgrades` and `records` stay empty in M4.
    - [cycle 12] `dailyClaims.Chart`: the UTC day of the kid's last chart dig, written at grant time by BankService.grantChart. The map itself and ChartState stay session-only.
>>>>>>> REPLACE

### P30 — Player Data: the writer allowlist
<<<<<<< FIND
    - BankService from M4, through `credit`, `spend` and `grantGift` only. It writes `doubloons`, `stats.voyagesBanked`, `stats.chestsBanked` and `stats.valueBanked` (credit), and `dailyClaims.Streak`, `loginDay` and `loginStreak` (grantGift). CargoService never calls update.
=======
    - BankService from M4, through `credit`, `spend`, `grantGift` and, from cycle 12, `grantChart` only.
      - It writes `doubloons`, `stats.voyagesBanked`, `stats.chestsBanked` and `stats.valueBanked` (credit).
      - It writes `dailyClaims.Streak`, `loginDay` and `loginStreak` (grantGift, and its same-frame undo).
      - It writes `dailyClaims.Chart` (grantChart, and its same-frame undo).
      - CargoService and ChartService never call update.
>>>>>>> REPLACE

### P31 — Player Data: cycle 12 does not change the schema
<<<<<<< FIND
  **M4 (cycle 11): PlayerSchema goes to v2, additively, and I am sure (Aiden's brief 2a).**
=======
  **Cycle 12 (Charts): PlayerSchema does not change, and I am sure.**
  - `dailyClaims` is `{[string]: number}` (PlayerSchema v2). `reconcileWholeMap` keeps every non-empty string key whose value is a finite number, unknown Ids included, clamped to a whole number of at least 0 (PlayerData.luau:246-268). A UTC day number such as 20724 passes unchanged.
  - A rollback to v132 therefore keeps every `Chart` claim: v132's reconcile carries the key and ignores it.
  - `economyChanged` already covers every key of a v2 map (PlayerData.luau:574-596), so save-soon writes a claim about 6 s after the dig.
  - **PlayerSchema.luau stays byte-identical.** Schema-guard hashes the whole file, comments included (schema-guard.mjs:70-71). Any edit, even a comment or a typed `Chart` field, is an S2 CRITICAL against baseline v2 36631f4f719c5d56, and the gate has no force flag.
    - The note "dailyClaims.Chart from cycle 12" goes in PlayerData.luau's header, BankService's header and this document, never in PlayerSchema.luau.
  - Proof:
    - `git diff --stat a8accf9 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing;
    - mirror-gate reports no S0-S3;
    - drills C10 and C15, and Part B.

  **M4 (cycle 11): PlayerSchema goes to v2, additively, and I am sure (Aiden's brief 2a).**
>>>>>>> REPLACE

### P32 — HarborCove: part count
<<<<<<< FIND
- **Part count:** 99 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, HarborSpawn 1, HarborCamera 1).
=======
- **Part count:** 99 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, HarborSpawn 1, HarborCamera 1). The additions in the Part Budget row come on top: FigureheadDisplay 5 [M3], BankZone 1 [M4] and [cycle 12] ChartBoard 2.
>>>>>>> REPLACE

### P33 — HarborCove: berth BoardPrompt reads "⚓ Board" (#37)
<<<<<<< FIND
      - Child `BoardPrompt`: ActionText "Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false, attribute `OwnerOnly = true`.
=======
      - Child `BoardPrompt`: ActionText "⚓ Board", ObjectText "Your ship", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false, attribute `OwnerOnly = true`.
        - [cycle 12, bug #37] It read "Board" before. The berths now use the isle bollard's wording, and HudController mirrors ActionText onto ActionButton, so the verb looks the same at home and ashore.
        - ⚓ U+2693 already renders on the isle. GuideRules keys on the prompt name "BoardPrompt", never on its text.
>>>>>>> REPLACE

### P34 — HarborCove: the ChartBoard
<<<<<<< FIND
  - **`HarborSpawn`**: see below.
  - **`HarborCamera`**
=======
  - **`HarborSpawn`**: see below.
  - **`ChartBoard`** [cycle 12] (Model, `ModelStreamingMode Atomic`), 2 parts: ChartBoard.json (asset #15) in union mode at `CFrame.new(10, 4, 222) * CFrame.Angles(0, math.rad(90), 0)`, on PierSection10/11 (deck top Y 4).
    - **Footprint:** x 9..11, z 219..225, y 4..11. It sits 1 stud inside the pier's east edge (x 12).
    - The board faces -X, toward the pier centreline: `Board.CFrame.LookVector` is about (-1, 0, 0), and the Board's centre is (9.75, 7.75, 222).
    - **Clearances** (flat):
      - to the HarborSpawn centre: 14.0 from the Board centre, 11.4 from the footprint;
      - to the pad's nearest corner: 9.7 from the Board centre, 7.2 from the footprint. Both Board-centre distances are outside the take prompt's reach of 8;
      - to Berth2's BerthSign pivot (11, 4, 208): 11 from the footprint edge, 14.0 from the Board;
      - to LampPost2's lamp (11, 10, 238): 13 from the footprint edge.
      - It is about 4 studs clear of the straight walk from HarborSpawn to Berth2's gangplank, and off the Berth1 tutorial trail. A kid still in the tutorial never sees its prompt (`AfterTreasure`).
      - It is clear of a berthed ship (|x| ≥ 13).
      - It stands in the spawn camera's view, about 45° right of north.
    - **`Board`** (one box, 4 x 2.5 x 0.5, key S): CanCollide false, CanQuery true, CanTouch false, Anchored.
      - Tags `ChartBoard` and `Interactable` (`InteractKind = "Chart"`).
      - The zone audit lists `ChartBoard.Board inside Frame` under `buried`. This is by design, like `Berth<N>.Bollard`: list it under VERIFICATION and move neither part.
      - SurfaceGui `ChartGui` (UI Brief, "Charts UI"): Face Front, PixelsPerStud 50, LightInfluence 0, with the TextLabels `IsleLabel` and `ChestLabel` (Text "" in Edit). Only ChartService writes them.
      - Child `ChartPrompt`:
        - ActionText "<map glyph> Take map". The Build Order step-0a capture decides the glyph; the text is "🗺 Take map" when U+1F5FA renders;
        - ObjectText "Today's chart" in Edit. ChartService overwrites it at boot with "Chart chest · 150 🟡", so the value shows in the prompt UI at phone size;
        - KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 8 (`Charts.BoardPromptMaxDistance`), RequiresLineOfSight false;
        - attribute `AfterTreasure = true`, and no `OwnerOnly`.
    - **`Frame`** (a union of the posts, rails, backing, roof and two red pins): CanCollide true (it collides as its 2 x 7 x 6 box), CanTouch false, Anchored.
    - **Walkthrough stand point:** (6, 7.5, 222), 3.8 studs from the Board.
  - **`HarborCamera`**
>>>>>>> REPLACE

### P35 — HarborCove: Life line
<<<<<<< FIND
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, only you see your berth's BoardPrompt, the tutorial guide's amber arrow, and (after the tutorial) the bouncing finder over your mast.
=======
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, only you see your berth's BoardPrompt, the tutorial guide's amber arrow, and (after the tutorial) the bouncing finder over your mast. [cycle 12] After your first bank, the ChartBoard offers "Take map", and on a returning day a 🗺 floats over it for you.
>>>>>>> REPLACE

### P36 — TreasureIsle: DigSpots
<<<<<<< FIND
  - `IsleCamera`: Part (1,1,1) at (-380,40,-640), tag `CameraPoint`, ZoneName "TreasureIsle", FieldOfView 70, LookAt (-380,6,-760). 1 part.
  - Total: 50 parts (tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 9, IsleLanding 2, palms 12, boulders 4, ChestSpawn 8, IsleCamera 1).
=======
  - `IsleCamera`: Part (1,1,1) at (-380,40,-640), tag `CameraPoint`, ZoneName "TreasureIsle", FieldOfView 70, LookAt (-380,6,-760). 1 part.
  - `DigSpots` [cycle 12] (Folder), 4 parts: 4 identical mounds `DigSpot1..4`, from DigSpot.json (asset #31) in union mode.
    - Build `DigSpot1` once, in union mode, with `pivot = CFrame.new(-389, 6, -717)`. The model origin is the base centre.
    - Flatten it into one UnionOperation named `DigSpot1` (4 x 1.5 x 4): move the union out of VoxelBuilder's root Model, then destroy the Model.
    - A flattened union's pivot is its own centre, 0.75 above its base (VoxelBuilder sets `WorldPivot` only on the root Model, VoxelBuilder.luau:207). So place each of the 3 clones by its centre: `clone.CFrame = CFrame.new(base + Vector3.new(0, 0.75, 0))`, where `base` is the row's base centre.
    - Never PivotTo the base centre: that sinks the mound 0.75 into Tier3, and c12w and the zone audit then fail.

    | Mound | DigSpotId | Base centre | Union centre (CFrame) | Nearest ChestSpawn (flat) | Stand point (character_navigation) |
    |---|---|---|---|---|---|
    | DigSpot1 | Dig1 | (-389, 6, -717) | (-389, 6.75, -717) | 15.8, to (-380, 6.5, -730) | (-387.2, 9, -716.2) |
    | DigSpot2 | Dig2 | (-371, 6, -717) | (-371, 6.75, -717) | 15.8, to (-380, 6.5, -730) | (-372.8, 9, -716.2) |
    | DigSpot3 | Dig3 | (-399, 6, -723) | (-399, 6.75, -723) | 16.1, to (-401, 6.5, -739) | (-397.2, 9, -722.1) |
    | DigSpot4 | Dig4 | (-361, 6, -723) | (-361, 6.75, -723) | 16.1, to (-359, 6.5, -739) | (-362.8, 9, -722.1) |

    - **Placement rules** (from the world-assets survey's Studio reads, 2026-09-28, and a verifier's re-measure; chunk c12w re-checks them):
      - each 4 x 4 footprint lies on IsleTier3 at Y 6 at all four corners: box B for Dig1 and Dig2, box D for Dig3 and Dig4;
      - 3-13 studs off the jetty line (x -384..-376);
      - 9.8-21.5 studs (flat) from `Treasure.FacePoint` (-380, 6, -713), at the IsleStep's top edge, so the X comes before the chest ring;
      - more than 14 studs (`Charts.DigPromptMaxDistance` + `Cargo.PickupPromptMaxDistance`) from every ChestSpawn, so Pick up and Dig never show together;
      - a gap of at least 18.9 from any palm's footprint and at least 37 from any boulder;
      - at least 11.6 studs from each other.
      - Every stand point is 2 studs (flat) from its mound toward `Treasure.FacePoint`, and at least 15 from any ChestSpawn.
    - **Each mound:**
      - CanCollide, CanQuery and CanTouch false, and Anchored true. VoxelBuilder applies the spec's GHOST props to the union; confirm them after the flatten. SmoothPlastic; UsePartColor false.
      - It never snags a walker, the guide trail's rays, DeckFollow's ground ray or CargoService's drop ray.
      - Its centre is at Y 6.75, above the Tier3 top, so the zone audit's `buried` stays empty. The `DigSpot` tag keeps it out of `phantomSlab`.
      - Tag `DigSpot`, attribute `DigSpotId = "Dig<N>"`. It has no X, number, label or glow: all four look the same.
      - Child `DigPrompt`:
        - ActionText "⛏ Dig" (the step-0a capture decides; plain "Dig" if U+26CF draws a box), ObjectText "";
        - KeyboardKeyCode E, HoldDuration 1.5 (`Charts.DigHoldSeconds`), MaxActivationDistance 6 (`Charts.DigPromptMaxDistance`), RequiresLineOfSight false;
        - attribute `ForChartSpot = "Dig<N>"` (its own DigSpotId), and no `OwnerOnly`.
    - A union fallback: destroy it and retry, up to 3 times, then stop and report.
    - A single part streams in atomically with its prompt child, so no Model is needed.
  - Total: 54 parts (tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 9, IsleLanding 2, palms 12, boulders 4, ChestSpawn 8, IsleCamera 1, DigSpot 4 [cycle 12]).
>>>>>>> REPLACE

### P37 — HarborSpawn: the ChartBoard beside it
<<<<<<< FIND
moored anywhere in the cove.

### Tags
=======
moored anywhere in the cove.
- [cycle 12] The ChartBoard stands at (10, 4, 222). Its Board centre is 14.0 studs (flat) from the spawn centre, about 45° right of the spawn's facing.
  - Its ChartPrompt (reach 8) never shows on the pad: the pad's nearest corner is 9.7 studs from the Board.
  - It stays hidden from every kid before TreasureComplete (`AfterTreasure`).

### Tags
>>>>>>> REPLACE

### P38 — Tags: ChartBoard and DigSpot rows
<<<<<<< FIND
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |
=======
| ChartBoard [cycle 12] | Part (HarborCove.ChartBoard.Board; CanCollide false, CanQuery true) | HarborCove | 1 | — (it also carries `Interactable` with InteractKind "Chart") | the ChartPrompt holder: ChartService binds it and writes ChartGui and the prompt's ObjectText; HudController scans it as it streams in | world-builder |
| DigSpot [cycle 12] | UnionOperation (TreasureIsle.DigSpots.DigSpot1..4; CanCollide, CanQuery, CanTouch false) | TreasureIsle | 4 | DigSpotId: string = "Dig1" / "Dig2" / "Dig3" / "Dig4" | dig mounds: ChartService binds each DigPrompt and reads its Position (ChartPoint); HudController scans them as they stream in | world-builder |
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |
>>>>>>> REPLACE

### P39 — Tags: the Interactable row (17 in Edit)
<<<<<<< FIND
/ Part (HoldHatch, IsleLanding.Bollard) [M4] | HarborCove Bollards (4, +4 at M5), HarbormasterHut.Counter and FigureheadDisplay.FigureheadPlinth.Plinth [M3], TreasureIsle.IsleLanding.Bollard [M4] + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]; HoldHatch [M4]) | 16 in Edit from M4 (14 in M3, 12 in M2, 7 before); +4 at M5; +9 per spawned player ship from M4 (8 before), 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" / "Shipwright" [M3] / "Hold" [M4] |
=======
/ Part (HoldHatch, IsleLanding.Bollard) [M4] / Part (ChartBoard.Board, CanCollide false) [cycle 12] | HarborCove Bollards (4, +4 at M5), HarbormasterHut.Counter and FigureheadDisplay.FigureheadPlinth.Plinth [M3], TreasureIsle.IsleLanding.Bollard [M4], HarborCove.ChartBoard.Board [cycle 12] + ServerStorage Sloop (HelmPedestal, LadderPort, LadderStarboard; the 4 CannonSeats and BailHatch [M2]; HoldHatch [M4]) | 17 in Edit from cycle 12 (16 in M4, 14 in M3, 12 in M2, 7 before); +4 at M5; +9 per spawned player ship from M4 (8 before), 0 on AI ships | InteractKind: string = "Board" / "Helm" / "Climb" / "Cannon" / "Bail" / "Shipwright" [M3] / "Hold" [M4] / "Chart" [cycle 12] |
>>>>>>> REPLACE

### P40 — Tags notes: cycle 12 attributes
<<<<<<< FIND
[M4] Ship attributes added to the Ship tag's list: `CargoCount: number = 0` and `CargoValue: number = 0` (CargoService); `MooredAt: string = ""` and `LandingInRange: string = ""` (BoardingService); `CompassTarget: string = ""` (CourseService).
=======
[M4] Ship attributes added to the Ship tag's list: `CargoCount: number = 0` and `CargoValue: number = 0` (CargoService); `MooredAt: string = ""` and `LandingInRange: string = ""` (BoardingService); `CompassTarget: string = ""` (CourseService).

[cycle 12] Charts adds:
- **Interactable:** `ChartBoard.Board` (InteractKind "Chart") joins the tag, so the count is 17 in Edit (16 before). The mounds carry only `DigSpot`.
- **Two client-filter attributes**, cosmetic like M4's. ChartService refuses on its own in every handler, and the server never writes `Enabled`.
  - `AfterTreasure: boolean` on ChartPrompt: hidden until your TreasureComplete.
  - `ForChartSpot: string` on each DigPrompt: shown only while your `ChartSpot` equals the value.
- **Player attributes** (ChartService only):
  - `ChartState: string = ""`: "" is no offer, "Open" is a map on offer and invited, "Held" is holding a map, and "Done" means today is claimed;
  - `ChartSpot: string = ""`;
  - `ChartPoint: Vector3?`.
>>>>>>> REPLACE

### P41 — UI Brief: Charts UI
<<<<<<< FIND
    - every glyph renders, and the doubloon is 🟡 (UI Brief, "Glyphs"; cycle 11 W).

## Signature Moments
=======
    - every glyph renders, and the doubloon is 🟡 (UI Brief, "Glyphs"; cycle 11 W).
- **Charts UI (cycle 12).** No ScreenGui, button or text input is added.
  - **`StarterGui.ChartBeacon`** (BillboardGui). Edit properties: Enabled false, ResetOnSpawn false, AlwaysOnTop true, LightInfluence 0, and Size `UDim2.fromOffset(56, 56)` (`Charts.BeaconSizePx`). ChartController sets its MaxDistance and Adornee.
    - Child `Glyph` (TextLabel), in Edit:
      - Size (1,1), BackgroundTransparency 1, GothamBold, TextScaled;
      - TextColor3 #FFFFFF (ChartController reads it as the map colour);
      - Text "";
      - a UIStroke (#23262A, 2 px).
    - ChartController is its only writer at run time:
      - while ChartState is "Open" and DataState is Ready, the map glyph shows over the board (`Charts.BoardBeaconPosition`), in the Edit white;
      - while ChartState is "Held", "X" (U+58) shows over the held map's mound (`ChartPoint + (0, Charts.XLiftStuds, 0)`), in #FF3B6B with the dark stroke;
      - otherwise it is hidden.
    - Its adornee is the client Attachment `ChartBeaconPoint` under `workspace.Terrain`, which adds 0 parts. Streaming never hides it, although the isle is outside the 1,024-stud target radius.
  - **`ChartBoard.Board.ChartGui`** (SurfaceGui): Face Front, SizingMode PixelsPerStud, PixelsPerStud 50, LightInfluence 0.
    - `IsleLabel` sits at Pos (0.05,0.22) Size (0.9,0.36), and `ChestLabel` at Pos (0.05,0.60) Size (0.9,0.34).
    - Both labels: BackgroundTransparency 1, GothamBold, TextScaled, TextColor3 #23262A, Text "" in Edit.
    - ChartService writes only "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡". The top 0.2 stays clear for the frame's red pins.
    - It shows no dig spot, no player name, no per-player status, no timer and no "?". Per-player outcomes go through toasts.
  - **Prompts and toasts.** Both prompts use the engine prompt UI and mirror onto ActionButton:
    - ChartPrompt reads "<map glyph> Take map". Its ObjectText is "Chart chest · 150 🟡", which ChartService writes, so the fixed value is readable on a phone at any distance;
    - DigPrompt reads "⛏ Dig" (a 1.5 s hold).
    - The 7 new Messages rows use the existing Toast.
  - **Who does what.**
    - The luau-scripter creates ChartBeacon and Glyph in Edit and writes ChartController.
    - The world-builder builds ChartGui and its labels.
    - The ui-designer polishes the Glyph's stroke and colour, and judges the board text on the step-4b capture from HarborSpawn and the X on the isle capture.
    - The ui-designer also checks the 7 new toasts' widths: 338 px at 14 px GothamBold, as in M4.
  - **Glyphs.** 🗺 (U+1F5FA) and ⛏ (U+26CF) are new to the game. They pass the Build Order step-0a capture before any string ships.
    - Recorded fallbacks: for the map, 📜 (U+1F4DC), then no glyph; for the dig, plain "Dig".
    - The X is ASCII. 🏝 🧰 🟡 ⭐ ⚓ already render (cycle 11 W).
    - Never use ✕ or ✗ (U+2715, U+2717), or Emoji 13.0 and later.
  - **Kid safety.**
    - The chest's tier and value show on the board and in the prompt before the trip, and every mound is identical and unlabelled.
    - There is no odds display, reveal, spin, countdown, "tomorrow", streak or missed-day copy, and nothing is bought.

## Signature Moments
>>>>>>> REPLACE

### P42 — Signature Moments: the dig
<<<<<<< FIND
   - Built by: BankService and CargoService (scripter), HudController's count-up (scripter; the look is the ui-designer's), and LootModels and the rack (world-builder).

## Connection Point
=======
   - Built by: BankService and CargoService (scripter), HudController's count-up (scripter; the look is the ui-designer's), and LootModels and the rack (world-builder).

7. **The dig [cycle 12].**
   - Trigger: a 1.5 s "⛏ Dig" hold at the X, with your ship anchored by the jetty and the map in hand.
   - What happens:
     - the X disappears;
     - a Captain-sized Chart chest appears on your rack, in the same frame as the claim;
     - the toast "A chart chest is on your ship! 🧰" shows;
     - the compass turns to Home.
   - Aftermath: today's map is done. The chest is banked like any other ("+150 🟡 banked!"), and tomorrow the board shows a new spot.
   - Built by: ChartService, BankService.grantChart and CargoService.stowChart (scripter), ChartController and the beacon (scripter; the look is the ui-designer's), and the ChartBoard and the mounds (world-builder).

## Connection Point
>>>>>>> REPLACE

### P43 — Connection Point and Script Modifications, cycle 12
<<<<<<< FIND
    - The straight line home crosses the cove mouth at x ≈ -100 and clears every course buoy.

## Script Modifications
**Cycle 11** (M4 Treasure, C-HYBRID).
=======
    - The straight line home crosses the cove mouth at x ≈ -100 and clears every course buoy.
- **Cycle 12: the ChartBoard and the X.**
  - **From:** HarborSpawn (0, 4.5, 232) to the ChartBoard stand point (6, 7.5, 222), 11 studs across the pier deck, with no step.
  - **To:** the held map's mound on Tier3, through the M4 route:
    - moor at `Landing.IsleMoorPoint`;
    - go ashore at (-380, 7.5, -697);
    - walk the jetty, IsleStep and Tier3 in 1-stud steps, then 10-22 studs to the X.
  - **Mechanism:** walking and sailing, with the landing verbs. There is no new door, wall or trigger.
  - **Trigger:**
    - Taking the map sets `ChartState = "Held"`, and the X shows over the mound.
      - The compass points at the isle (CourseService's chart clause) until the ship is moored there.
      - While the ship is moored there, the compass is empty.
    - The dig clears the map. The compass then points Home through the existing `complete and cargo > 0` rule.

## Script Modifications
**Cycle 12** (Charts, C-HYBRID). CURRENTLY = mirror 11d at commit a8accf9 (staged as HOLD FAST v132), 36 scripts. This section is the change map and the rules; Scripts Detail points here.
- **New (2):**
  - ChartService (ModuleScript, `ServerScriptService.Services.ChartService`);
  - ChartController (LocalScript, `StarterPlayer.StarterPlayerScripts.ChartController`).
  - That makes 38 scripts, plus the Edit BillboardGui `StarterGui.ChartBeacon`, which is not a script.
- **Changed (8):** Balance, Content, CargoService, BankService, CourseService, Main, HudController, and BoardingService (bug #32, diagnostics only).
- **Comment only:** PlayerData (the header's writer list).
- **Byte-identical.** The reviewer diffs each of these against a8accf9, and any change is a finding:
  - PlayerSchema;
  - GuideRules, GuideView, GuideTrail, GuideTrailRules;
  - TutorialService, TreasureSpawner, ShipwrightService, ShipwrightController, LoadoutService;
  - HelmService, HullService, CannonService, ProjectileService, AiShipService, ShipRegistry, ShipController, SeatStation, RateLimiter;
  - DayMath, ShipMath, VoxelParts, CannonMath, DeckFollow, ShipVisuals, and both UIAnimations.
- **No new remote, no new store, no schema change.** REQUIRED_REMOTES is unchanged, and Remotes stay at 7.
- **Local headroom.**
  - HudController adds 0 top-level locals: every constant goes into `CARGO`, every rule into `_cargo`, and the tag wiring is an inline loop. It must still compile with loadstring plus 10 extra top-level locals, as in cycle 11.
  - GuideView stays at 191 of 200 because nothing touches it.
  - ChartService, ChartController, CourseService (+2 constants), BankService (+6 constants) and BoardingService (+1 helper) are far from the limit.

- **Balance.**
  - `RemoteCooldowns` gains, after `AshorePrompt`:
    ```lua
    	-- [cycle 12] The ChartBoard take (a tap) and the dig hold (0.8 x Charts.DigHoldSeconds).
    	ChartPrompt = 0.5,
    	DigPrompt = 1.2,
    ```
  - A new table after `Streak`:
    ```lua
    	-- [cycle 12] Charts (ChartService, ChartController). Dig reach + Cargo.PickupPromptMaxDistance
    	-- (6 + 8 = 14) stays under 15.8, the nearest ChestSpawn to any dig spot (ChartService warns).
    	Charts = {
    		BoardPromptMaxDistance = 8,
    		DigPromptMaxDistance = 6,
    		DigHoldSeconds = 1.5,
    		MapGraceDays = 1, -- a map taken on UTC day d digs its spot through day d + 1
    		CheckHz = 1, -- the day tick and the ChartState refresh
    		ReadyToastDelaySeconds = 8, -- after the gift toast: Streak.GiftToastDelaySeconds + Ui.ToastSeconds + 1
    		BeaconMaxStuds = 2000, -- the farthest HarborBounds corner to a dig spot (1447) + camera zoom (128), with slack
    		BeaconSizePx = 56,
    		XLiftStuds = 4, -- the X floats this far above the mound's centre
    		BoardBeaconPosition = Vector3.new(10, 14, 222), -- 3 studs above the ChartBoard roof
    		XColorHex = "FF3B6B", -- the trail's pink-red
    	},
    ```
- **Content.**
  - Header comment: "Cycle 12 (Charts): the TreasureTypes Chart row, Isles, DailyCharts, 7 Messages rows and the Charts asserts."
  - New types:
    ```lua
    -- [cycle 12] An isle a chart can name. One row until M5 adds isles (and moves their moor points here).
    export type Isle = {
    	Id: string,
    	DisplayName: string,
    	Icon: string,
    }

    -- [cycle 12] One day's chart: the row whose DayMod equals PlayerData.today() % #DailyCharts.
    export type DailyChart = {
    	DayMod: number,
    	IsleId: string, -- a Content.Isles key
    	DigSpotId: string, -- the DigSpotId attribute of one DigSpot-tagged mound
    	BonusTypeId: string, -- a weight-0 TreasureTypes row, never Streak
    }
    ```
  - `TreasureTypes` gains `Chart = { Id = "Chart", DisplayName = "Chart chest", Model = "ChestCaptain", Value = 150, Weight = 0 }`. Its comment becomes: "Streak and Chart (Weight 0) never spawn; BankService.grantGift / grantChart claim them and CargoService.stowGift / stowChart place them."
  - After `TreasureTypes`:
    ```lua
    local Isles: { [string]: Isle } = {
    	TreasureIsle = { Id = "TreasureIsle", DisplayName = "Treasure Isle", Icon = "🏝" },
    }

    local DailyCharts: { DailyChart } = {
    	{ DayMod = 0, IsleId = "TreasureIsle", DigSpotId = "Dig1", BonusTypeId = "Chart" },
    	{ DayMod = 1, IsleId = "TreasureIsle", DigSpotId = "Dig3", BonusTypeId = "Chart" },
    	{ DayMod = 2, IsleId = "TreasureIsle", DigSpotId = "Dig2", BonusTypeId = "Chart" },
    	{ DayMod = 3, IsleId = "TreasureIsle", DigSpotId = "Dig4", BonusTypeId = "Chart" },
    }
    ```
  - `Messages` appends 7 rows after NeedDoubloons, under the comment "[cycle 12] ChartService (all seven); positive words only, no 'tomorrow', no streak". The texts are in Config, Messages 25-31, with the step-0a map glyph in ChartReady.
  - Inside the asserts' `do` block, after the Streak assert:
    ```lua
    	-- [cycle 12] Charts: DayMod covers 0..#DailyCharts - 1 once each; every IsleId is an Isles key; every
    	-- DigSpotId is a non-empty string; every BonusTypeId is a weight-0 TreasureTypes row that is not Streak.
    	assert(#DailyCharts >= 1, "Content: DailyCharts is empty")
    	local seenMods: { [number]: boolean } = {}
    	for index, row in DailyCharts do
    		assert(
    			isWholeAtLeast(row.DayMod, 0) and row.DayMod < #DailyCharts and not seenMods[row.DayMod],
    			"Content: DailyCharts[" .. index .. "] has a bad or repeated DayMod"
    		)
    		seenMods[row.DayMod] = true
    		assert(Isles[row.IsleId] ~= nil, "Content: DailyCharts[" .. index .. "] names an unknown isle")
    		assert(type(row.DigSpotId) == "string" and row.DigSpotId ~= "", "Content: DailyCharts[" .. index .. "] has no DigSpotId")
    		local bonus = TreasureTypes[row.BonusTypeId]
    		assert(
    			bonus ~= nil and bonus.Weight == 0 and row.BonusTypeId ~= "Streak",
    			"Content: DailyCharts[" .. index .. "] needs a weight-0, non-Streak BonusTypeId"
    		)
    	end
    ```
  - The Content table gains `Isles = assertKeyedById(Isles, function(row: Isle): string return row.Id end)` and `DailyCharts = DailyCharts`.
- **CargoService.**
  - Header: "... the gift stow (stowGift) and [cycle 12] the chart stow (stowChart)".
  - After `hasStreakItem`:
    ```lua
    -- [cycle 12] BankService.grantChart's only helper, in the frame its update committed: one item of a
    -- weight-0, non-Streak TreasureTypes row on the lowest free slot of the player's own ship, at the row's
    -- fixed Value. It re-checks the row, the ship, Sinking and a free slot, writes nothing to the profile,
    -- and never touches a carry in progress.
    function CargoService.stowChart(player: Player, typeId: string): boolean
    	local row = Content.TreasureTypes[typeId]
    	if row == nil or row.Weight ~= 0 or typeId == STREAK_TYPE_ID then
    		return false
    	end
    	local ship = ShipRegistry.getShip(player)
    	if ship == nil or isSinking(ship) then
    		return false
    	end
    	local slot = CargoService.freeSlot(ship)
    	if slot == nil then
    		return false
    	end
    	return placeOnRack(player, ship, row.Id, row.Value, slot)
    end

    -- [cycle 12] The player's items of this type in any holder (grantChart's undo test).
    function CargoService.countOwnItems(player: Player, typeId: string): number
    	local count = 0
    	for _, item in _items do
    		if item.typeId == typeId and item.originUserId == player.UserId then
    			count += 1
    		end
    	end
    	return count
    end
    ```
- **BankService.**
  - The header adds "dailyClaims.Chart (grantChart, cycle 12)" to its writes and "grantChart" to its exports.
  - New constants: `CHART_CLAIM_ID = "Chart"`, and `CHART_GRANTED = "granted"`, `CHART_RACK_FULL = "rackFull"`, `CHART_DONE = "done"`, `CHART_NOT_SAVING = "notSaving"`, `CHART_REFUSED = "refused"`. ChartService compares the same five literal strings.
  - `init`: the loop takes `maxValue = math.max(maxValue, row.Value)` over **every** row (it was `row.Weight > 0` only). The assert text is unchanged.
  - New, after grantGift:
    ```lua
    -- [cycle 12] The daily chart chest, from ChartService's DigPrompt handler (the map, the spot, the reach,
    -- the mooring and the carry are checked there). Synchronous; it never yields. The claim
    -- dailyClaims.Chart = today is written in the same update that decides the grant, and the chest is
    -- stowed in the same frame only when that update applied. A stow that placed no new chest undoes the
    -- claim in the same frame, judged by count (two chart chests can share a rack across midnight).
    function BankService.grantChart(player: Player, typeId: string): string
    	if not PlayerData.canWrite(player) then
    		return CHART_NOT_SAVING
    	end
    	local profile = PlayerData.get(player)
    	if profile == nil or not profile.fightComplete or profile.stats.chestsBanked < 1 then
    		return CHART_REFUSED
    	end
    	if player.Parent ~= Players then
    		return CHART_REFUSED
    	end
    	local row = Content.TreasureTypes[typeId]
    	if row == nil or row.Weight ~= 0 or typeId == STREAK_TYPE_ID then
    		warn("BankService: " .. tostring(typeId) .. " is not a chart bonus row; chart refused")
    		return CHART_REFUSED
    	end
    	local ship = ShipRegistry.getShip(player)
    	if ship == nil or isSinking(ship) then
    		return CHART_REFUSED
    	end
    	if CargoService.freeSlot(ship) == nil then
    		return CHART_RACK_FULL -- nothing granted, no claim written; the map stays held
    	end
    	local today = PlayerData.today()
    	local applied = false
    	local prevClaim: number? = nil
    	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
    		applied = false
    		local claims = draft.dailyClaims
    		if (claims[CHART_CLAIM_ID] or 0) >= today then
    			return
    		end
    		prevClaim = claims[CHART_CLAIM_ID]
    		claims[CHART_CLAIM_ID] = today
    		applied = true
    	end)
    	if not ok then
    		return CHART_NOT_SAVING
    	end
    	if not applied then
    		return CHART_DONE
    	end
    	local before = CargoService.countOwnItems(player, typeId)
    	local placed, stowed = pcall(CargoService.stowChart, player, typeId)
    	if placed and stowed == true then
    		return CHART_GRANTED
    	end
    	if CargoService.countOwnItems(player, typeId) > before then
    		warn("BankService: chart stow errored after placing the chest; claim kept")
    		return CHART_GRANTED
    	end
    	warn("BankService: chart chest not placed; claim undone")
    	PlayerData.update(player, function(undo: PlayerData.Profile)
    		(undo.dailyClaims :: any)[CHART_CLAIM_ID] = prevClaim -- nil when there was none
    	end)
    	return CHART_REFUSED
    end
    ```
  - Invariant for the reviewer: the claim is written in the same update that decides the grant, never at bank time. Any snapshot that holds the banked doubloons also holds the claim. A crash or a refused late release therefore loses both together and never duplicates a chest.
- **ChartService (new).**
  - Header: "ChartService [cycle 12]: the daily chart ... Only writer of ChartState, ChartSpot, ChartPoint, the ChartGui labels and ChartPrompt.ObjectText. It never calls PlayerData.update (BankService.grantChart writes dailyClaims.Chart). No remote. Requires BankService, BoardingService, ShipRegistry, PlayerData, RateLimiter, Balance and Content."
  - Constants:
    - tags and names: `CHART_BOARD_TAG = "ChartBoard"`, `DIG_SPOT_TAG = "DigSpot"`, `CHEST_SPAWN_TAG = "ChestSpawn"`, `CHART_PROMPT_NAME = "ChartPrompt"`, `DIG_PROMPT_NAME = "DigPrompt"`, `CHART_GUI_NAME = "ChartGui"`, `ISLE_LABEL_NAME = "IsleLabel"`, `CHEST_LABEL_NAME = "ChestLabel"`;
    - attributes: `DIG_SPOT_ID_ATTRIBUTE = "DigSpotId"`, `STATE_ATTRIBUTE = "ChartState"`, `SPOT_ATTRIBUTE = "ChartSpot"`, `POINT_ATTRIBUTE = "ChartPoint"`, `CARRYING_ATTRIBUTE = "Carrying"`;
    - rate-limit keys: `CHART_KEY = "ChartPrompt"`, `DIG_KEY = "DigPrompt"`;
    - states: `STATE_NONE = ""`, `STATE_OPEN = "Open"`, `STATE_HELD = "Held"`, `STATE_DONE = "Done"`;
    - others: `CHART_CLAIM_ID = "Chart"`, `LANDING_ISLE = "Isle"`, `HARBOR_MODE = "Harbor"`, `CHEST_GLYPH = "🧰"`, `VALUE_SEPARATOR = " · "`, `VALUE_SUFFIX = " 🟡"`, and the five grantChart results.
  - State:
    ```lua
    type ChartMap = { day: number, spotId: string, bonusTypeId: string }
    local _maps: { [Player]: ChartMap } = {} -- session only; never a Tool, never replicated as authority
    local _invited: { [Player]: boolean } = {} -- restored-complete at join, or complete at a day change
    local _readyToken: { [Player]: number } = {} -- the latest ChartReady toast per player; monotonic per session
    local _spots: { [string]: BasePart } = {} -- DigSpotId -> mound (the server holds the whole map)
    local _board: BasePart? = nil
    local _boardPrompt: ProximityPrompt? = nil
    local _lastDay: number? = nil
    local _accumulator = 0
    local _initialized = false
    ```
  - Helpers:
    - `notify` works as in BankService: `Content.MessageIndex`, `player.Parent == Players`, then `Remotes.Ui_Notify:FireClient`;
    - `setIfChanged(player, name, value)`;
    - `treasureComplete(profile) = profile.fightComplete and profile.stats.chestsBanked >= 1`;
    - `rowFor(day)` returns the DailyCharts row with `row.DayMod == day % #Content.DailyCharts`;
    - `flat(v) = (v * Vector3.new(1, 0, 1)).Magnitude`.
  - `stateFor` and `refresh`:
    ```lua
    local function stateFor(player: Player, today: number): string
    	if _maps[player] ~= nil then
    		return STATE_HELD
    	end
    	local profile = PlayerData.get(player)
    	if profile == nil or not PlayerData.canWrite(player) or not treasureComplete(profile) then
    		return STATE_NONE
    	end
    	if ((profile.dailyClaims :: any)[CHART_CLAIM_ID] or 0) >= today then
    		return STATE_DONE
    	end
    	return if _invited[player] then STATE_OPEN else STATE_NONE
    end

    -- Spot and point first, so the client sees the point when the state turns Held. A turn to Open
    -- schedules one ChartReady toast after Charts.ReadyToastDelaySeconds (the gift toast goes first).
    local function refresh(player: Player, today: number)
    	if player.Parent ~= Players then
    		return
    	end
    	local map = _maps[player]
    	local mound = if map then _spots[map.spotId] else nil
    	setIfChanged(player, SPOT_ATTRIBUTE, if map then map.spotId else "")
    	setIfChanged(player, POINT_ATTRIBUTE, if mound then mound.Position else nil)
    	local before = player:GetAttribute(STATE_ATTRIBUTE)
    	local state = stateFor(player, today)
    	setIfChanged(player, STATE_ATTRIBUTE, state)
    	if state == STATE_OPEN and before ~= STATE_OPEN then
    		local token = (_readyToken[player] or 0) + 1
    		_readyToken[player] = token
    		task.delay(Balance.Charts.ReadyToastDelaySeconds, function()
    			if _readyToken[player] == token and player.Parent == Players
    				and player:GetAttribute(STATE_ATTRIBUTE) == STATE_OPEN then
    				notify(player, "ChartReady")
    			end
    		end)
    	end
    end
    ```
  - `renderBoard(today)`:
    - it reads `row = rowFor(today)`, `isle = Content.Isles[row.IsleId]` and `bonus = Content.TreasureTypes[row.BonusTypeId]`;
    - it sets `IsleLabel.Text = isle.Icon .. " " .. isle.DisplayName` and `ChestLabel.Text = CHEST_GLYPH .. " " .. bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX`. That gives "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡";
    - it sets `_boardPrompt.ObjectText = bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX` ("Chart chest · 150 🟡"), so the fixed value also shows in the prompt UI at phone size;
    - a missing board, ChartGui, label or prompt warns once and returns.
  - **ChartPrompt handler** (the take). The checks run in order and are silent unless noted:
    ```lua
    local function onChartPrompt(player: Player, board: BasePart, prompt: ProximityPrompt)
    	if not RateLimiter.allow(player, CHART_KEY) then return end -- 1) rate limit first
    	local parts = BoardingService.getCharacter(player) -- 2) alive, not seated
    	if not parts or parts.humanoid.SeatPart ~= nil then return end
    	if not BoardingService.inReach(parts.root, board, prompt.MaxActivationDistance) then return end -- 3) server reach
    	if ShipRegistry.serverMode() ~= HARBOR_MODE then return end -- 4) Harbor mode (M5 revisits)
    	if not PlayerData.canWrite(player) then -- 5) a savable session, else the toast
    		notify(player, "NotSavingChart")
    		return
    	end
    	local profile = PlayerData.get(player) -- 6) the profile gate (never the attribute)
    	if profile == nil or not treasureComplete(profile) then return end
    	local today = PlayerData.today()
    	local row = rowFor(today) -- 7) today's row and its mound exist (init warned otherwise)
    	if row == nil or _spots[row.DigSpotId] == nil then return end
    	if ((profile.dailyClaims :: any)[CHART_CLAIM_ID] or 0) >= today then -- 8) today already claimed
    		refresh(player, today)
    		notify(player, "ChartDone")
    		return
    	end
    	local held = _maps[player] -- 9) idempotent the same day; an older day's map is replaced
    	if held == nil or held.day ~= today then
    		_maps[player] = { day = today, spotId = row.DigSpotId, bonusTypeId = row.BonusTypeId }
    	end
    	refresh(player, today)
    	notify(player, "ChartTaken")
    end
    ```
  - **DigPrompt handler** (the dig). `spotId`, `mound` and `prompt` are bound in the closure when the prompt is bound, never read from an attribute at trigger time:
    ```lua
    local function onDigPrompt(player: Player, spotId: string, mound: BasePart, prompt: ProximityPrompt)
    	if not RateLimiter.allow(player, DIG_KEY) then return end -- 1) rate limit first
    	local parts = BoardingService.getCharacter(player) -- 2) alive, not seated
    	if not parts or parts.humanoid.SeatPart ~= nil then return end
    	if ShipRegistry.serverMode() ~= HARBOR_MODE then return end -- 3) Harbor mode
    	local map = _maps[player] -- 4) a held map naming this spot (another spot's prompt never showed)
    	if map == nil or map.spotId ~= spotId then return end
    	local today = PlayerData.today()
    	if map.day < today - Balance.Charts.MapGraceDays then -- 5) an expired map is dropped
    		_maps[player] = nil
    		refresh(player, today)
    		return
    	end
    	if not BoardingService.inReach(parts.root, mound, prompt.MaxActivationDistance) then return end -- 6)
    	if player:GetAttribute(CARRYING_ATTRIBUTE) == true then -- 7) hands free
    		notify(player, "ChartDropFirst")
    		return
    	end
    	local ship = ShipRegistry.getShip(player) -- 8) anti-teleport: your own ship anchored at the isle, fresh
    	if ship == nil or ship:GetAttribute("Sinking") == true or BoardingService.landingOf(ship) ~= LANDING_ISLE then
    		notify(player, "ChartAnchorFirst")
    		return
    	end
    	local result = BankService.grantChart(player, map.bonusTypeId) -- 9) canWrite, gate, free slot, claim, stow
    	if result == CHART_GRANTED then
    		_maps[player] = nil
    		refresh(player, today)
    		notify(player, "ChartDug")
    	elseif result == CHART_RACK_FULL then
    		notify(player, "RackFull") -- nothing granted, no claim; the map stays held
    	elseif result == CHART_DONE then
    		_maps[player] = nil
    		refresh(player, today)
    		notify(player, "ChartDone")
    	elseif result == CHART_NOT_SAVING then
    		notify(player, "NotSavingChart")
    	end -- CHART_REFUSED: silent (BankService warned); the map stays held
    end
    ```
  - **The day tick** (`RunService.Heartbeat`, with an accumulator at `Charts.CheckHz`):
    - `today = PlayerData.today()`.
    - If `today ~= _lastDay`:
      - set `_lastDay = today` and call `renderBoard(today)`;
      - for every player in Players whose `PlayerData.get(player)` is already treasureComplete, set `_invited[player] = true`;
      - a kid who finishes the chain later that day stays uninvited until the next join or day (decision 8).
    - Then, for every player: drop `_maps[player]` when `map.day < today - Charts.MapGraceDays`, and run `pcall(refresh, player, today)`. A failure warns.
    - PlayerData.today() already applies the Studio DevDayOffset, so this tick picks up a drill's offset change. No day DevHook is needed.
  - **`ChartService.onJoin(player)`** (Main's joinData, after grantGift):
    - `local profile = PlayerData.get(player)`;
    - `_invited[player] = profile ~= nil and treasureComplete(profile)`, so a first bank restored at join invites at once;
    - `refresh(player, PlayerData.today())`.
    - A kid whose first bank happens live in this session stays uninvited until the next join or day. The board still works for them.
  - **`ChartService.clear(player)`** (Main's leave, after CargoService.clear):
    - `_maps[player] = nil` and `_invited[player] = nil`;
    - `_readyToken[player] = (_readyToken[player] or 0) + 1`. It is bumped, never reset. A DevHooks Rejoin keeps the Player, so a ChartReady still pending from before the Rejoin can never match the next token (verifier);
    - while `player.Parent == Players` (always in a Rejoin, and harmless in a real leave, because PlayerRemoving fires before the unparent), it sets `ChartSpot = ""`, `ChartPoint = nil` and `ChartState = ""`.
  - **`ChartService.devState(player): string`** (Studio DevHooks "Chart" only). Its first line is `if not RunService:IsStudio() then error("ChartService.devState is Studio only") end`. It returns JSON with:
    - `today`;
    - `rowSpot` (today's row DigSpotId);
    - `state`;
    - `map = {day, spotId}`, or absent;
    - `claim = dailyClaims.Chart or 0` (-1 with no profile);
    - `invited`.
  - **`ChartService.init()`** (idempotent):
    1. `assert(Balance.Charts.ReadyToastDelaySeconds >= Balance.Streak.GiftToastDelaySeconds + Balance.Ui.ToastSeconds, "ChartService: Charts.ReadyToastDelaySeconds would overwrite the gift toast")`.
    2. The board: take the `ChartBoard`-tagged BasePart. It warns unless there is exactly 1, and uses the first.
       - Its `ChartPrompt` becomes `_boardPrompt`, with HoldDuration 0, MaxActivationDistance `Charts.BoardPromptMaxDistance` and RequiresLineOfSight false. `Triggered` connects to onChartPrompt.
       - A missing prompt warns.
    3. The mounds: each `DigSpot`-tagged instance needs a BasePart with a non-empty string `DigSpotId` and a `DigPrompt` child. Otherwise init warns and skips that mound.
       - A duplicate DigSpotId warns and is skipped.
       - Otherwise it sets `_spots[id] = mound`. The prompt gets HoldDuration `Charts.DigHoldSeconds`, MaxActivationDistance `Charts.DigPromptMaxDistance` and RequiresLineOfSight false. `Triggered` connects to onDigPrompt, with id, mound and prompt in the closure.
    4. Boot warnings, in the TreasureSpawner pattern (they warn and never stop the boot):
       - each DailyCharts DigSpotId with no mound;
       - each mound within `Cargo.PickupPromptMaxDistance + Charts.DigPromptMaxDistance` (flat) of a `ChestSpawn`-tagged part;
       - `Charts.BeaconMaxStuds` below the farthest flat distance from a HarborBounds corner to any mound or to `Charts.BoardBeaconPosition`, plus `StarterPlayer.CameraMaxZoomDistance`.
    5. The last steps:
       - `_lastDay = PlayerData.today()`, then `renderBoard(_lastDay)`;
       - connect the Heartbeat tick;
       - connect `Players.PlayerRemoving` to drop `_readyToken[player]` after `Charts.ReadyToastDelaySeconds + 1` s, and only if `player.Parent ~= Players` by then. Any toast still pending is void by that time, so no entry leaks.
- **CourseService.**
  - Header: "[cycle 12] after the chain, a held chart with room on the rack points at the isle until the ship is moored there, and shows no arrow while it is".
  - New constants: `CHART_STATE_ATTRIBUTE = "ChartState"` and `CHART_HELD = "Held"`.
  - In `treasureTarget`, between the `not complete` Isle block and the Home test:
    ```lua
    	-- [cycle 12] A held chart with room on the rack (ChartService writes ChartState): no arrow while the
    	-- ship is moored at the isle (dig first, whatever the cargo), else the isle, up the berth lane first.
    	-- Once the chest is aboard the map is gone, and the Home rule below takes over.
    	if
    		complete
    		and owner:GetAttribute(CHART_STATE_ATTRIBUTE) == CHART_HELD
    		and cargo < Balance.Cargo.MaxSlots
    	then
    		if ship:GetAttribute("MooredAt") == LANDING_ISLE then
    			return COMPASS_NONE, nil
    		end
    		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
    	end
    ```
  - EDGE CASES:
    - A full rack falls through to Home: bank first, and the map stays held.
    - Moored at the isle with a held map and room, the compass is empty whatever the cargo (Part A step 4). Before this clause, isle chests on the rack pointed Home there.
    - With the anchor raised at the isle, the arrow points back at the mooring water nearby. That reads as "anchor here", which is what the dig needs.
    - The clause keys on `MooredAt`, not `LandingInRange`. CourseService publishes no NextGate* while the target is "" (header comment), so an empty compass from 80 studs out would leave the steering chunk on a stale NextGateRelDeg for its last 40 studs. M4's Anchor step keeps the compass on until moored for the same reason.
    - Before TreasureComplete nothing changes, so the tutorial, fight and chain compass are untouched.
    - M5 note: an unclaimed map now outranks unbanked cargo (Isle before Home). Revisit this when cargo at sea becomes stealable.
- **Main.**
  - Header: "[cycle 12] ChartService.onJoin after grantGift; ChartService.clear right after CargoService.clear".
  - Changes:
    - `local ChartService = require(script.Parent.Services.ChartService)` after BankService's require;
    - `ChartService.init() -- [cycle 12] the ChartPrompt, the DigPrompts, the board text and the day tick`, right after `BankService.init()`;
    - in joinData, after the grantGift block: `if player.Parent == Players then safeCall("ChartService.onJoin", ChartService.onJoin, player) end`;
    - in leave, right after `CargoService.clear`: `safeCall("ChartService.clear", ChartService.clear, player) -- [cycle 12] the session-only map (a DevHooks Rejoin keeps the Player)`;
    - in onDevInvoke, add `or op == "Chart"` to the player-resolving op list, plus the branch `elseif op == "Chart" then return callDev(op, function(): string return ChartService.devState(target) end)`, placed before the PopLid fall-through.
- **HudController** (0 new top-level locals).
  - Header: "- Cycle 12: the AfterTreasure and ForChartSpot prompt filters, and the DigSpot/ChartBoard tag scans (constants in CARGO)."
  - `CARGO`, after `ForUserIdAttribute`:
    ```lua
    	-- [cycle 12] Charts: the take-map prompt waits for TreasureComplete; a dig prompt shows only to the
    	-- player whose held map names its spot. ChartService writes ChartSpot; the world-builder tags.
    	AfterTreasureAttribute = "AfterTreasure",
    	ForChartSpotAttribute = "ForChartSpot",
    	ChartSpotAttribute = "ChartSpot",
    	DigSpotTag = "DigSpot",
    	ChartBoardTag = "ChartBoard",
    ```
  - `_cargo.filtered` adds `or prompt:GetAttribute(CARGO.AfterTreasureAttribute) ~= nil or prompt:GetAttribute(CARGO.ForChartSpotAttribute) ~= nil`.
  - `_cargo.promptAllows`, before its final `return true`:
    ```lua
    		-- [cycle 12] AfterTreasure hides the take-map prompt until your TreasureComplete; ForChartSpot shows a
    		-- dig prompt only while your held map names that spot (cosmetic: ChartService refuses on its own).
    		if
    			prompt:GetAttribute(CARGO.AfterTreasureAttribute) == true
    			and localPlayer:GetAttribute(CARGO.TreasureCompleteAttribute) ~= true
    		then
    			return false
    		end
    		local chartSpot = prompt:GetAttribute(CARGO.ForChartSpotAttribute)
    		if chartSpot ~= nil and chartSpot ~= localPlayer:GetAttribute(CARGO.ChartSpotAttribute) then
    			return false
    		end
    ```
  - `onPlayerAttribute`:
    - the `TreasureCompleteAttribute` branch adds `refilterAll() -- [cycle 12] the AfterTreasure edge` after `refreshTutorial()`;
    - a new branch `elseif name == CARGO.ChartSpotAttribute then refilterAll() -- [cycle 12] the ForChartSpot edge`.
  - Wiring, after the `SHIP_TAG` removed-signal line:
    ```lua
    -- [cycle 12] The ChartBoard and the dig mounds are scanned as they arrive (streamed in), so a filtered
    -- prompt is hidden before it can show; PromptShown stays the fallback.
    for _, tag in { CARGO.DigSpotTag, CARGO.ChartBoardTag } do
    	CollectionService:GetInstanceAddedSignal(tag):Connect(scanPrompts)
    	for _, tagged in CollectionService:GetTagged(tag) do
    		scanPrompts(tagged)
    	end
    end
    ```
- **ChartController (new).**
  ```lua
  --!strict
  -- ChartController [cycle 12]: the chart beacon, client-only and 0 parts. PlayerGui.ChartBeacon rides an
  -- Attachment under Terrain (the ShipwrightController pattern, :336-348 and :894-895), so streaming never
  -- hides it. It shows the map glyph over the board while ChartState is "Open" (and DataState Ready), an X
  -- over the held map's mound while ChartState is "Held", and nothing otherwise. It reads the player
  -- attributes ChartState, ChartPoint and DataState (ChartService and PlayerData write them); it fires no
  -- remote and never touches a prompt (HudController owns prompt.Enabled).
  local Players = game:GetService("Players")
  local ReplicatedStorage = game:GetService("ReplicatedStorage")
  local Balance = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))

  local BEACON_NAME = "ChartBeacon"
  local GLYPH_NAME = "Glyph"
  local POINT_NAME = "ChartBeaconPoint"
  local MAP_GLYPH = "🗺" -- the Build Order step-0a capture's choice (📜, or "" when neither renders)
  local X_GLYPH = "X" -- ASCII: safe in GothamBold (never U+2715)
  local STATE_OPEN, STATE_HELD, DATA_READY, DATA_LOADING = "Open", "Held", "Ready", "Loading"

  local localPlayer = Players.LocalPlayer
  local beacon = localPlayer:WaitForChild("PlayerGui"):WaitForChild(BEACON_NAME)
  assert(beacon:IsA("BillboardGui"), "ChartController: PlayerGui.ChartBeacon is not a BillboardGui")
  local glyph = beacon:WaitForChild(GLYPH_NAME)
  assert(glyph:IsA("TextLabel"), "ChartController: ChartBeacon.Glyph is not a TextLabel")
  local mapColor = glyph.TextColor3 -- the Edit colour (#FFFFFF, UI Brief)
  local xColor = Color3.fromHex(Balance.Charts.XColorHex)

  local point = workspace.Terrain:FindFirstChild(POINT_NAME)
  if not (point and point:IsA("Attachment")) then
  	point = Instance.new("Attachment")
  	point.Name = POINT_NAME
  	point.Parent = workspace.Terrain
  end
  beacon.Size = UDim2.fromOffset(Balance.Charts.BeaconSizePx, Balance.Charts.BeaconSizePx)
  beacon.MaxDistance = Balance.Charts.BeaconMaxStuds
  beacon.Adornee = point :: Attachment

  local function refresh()
  	local state = localPlayer:GetAttribute("ChartState")
  	local dataState = localPlayer:GetAttribute("DataState")
  	local chartPoint = localPlayer:GetAttribute("ChartPoint")
  	local wanted = false
  	if state == STATE_OPEN and dataState == DATA_READY then
  		(point :: Attachment).Position = Balance.Charts.BoardBeaconPosition
  		glyph.Text = MAP_GLYPH
  		glyph.TextColor3 = mapColor
  		wanted = MAP_GLYPH ~= ""
  	elseif state == STATE_HELD and dataState ~= DATA_LOADING and typeof(chartPoint) == "Vector3" then
  		(point :: Attachment).Position = chartPoint + Vector3.new(0, Balance.Charts.XLiftStuds, 0)
  		glyph.Text = X_GLYPH
  		glyph.TextColor3 = xColor
  		wanted = true
  	end
  	if beacon.Enabled ~= wanted then
  		beacon.Enabled = wanted
  	end
  end

  localPlayer.AttributeChanged:Connect(function(name: string)
  	if name == "ChartState" or name == "ChartPoint" or name == "DataState" then
  		refresh()
  	end
  end)
  refresh()
  ```
- **Edit instance (luau-scripter):** `StarterGui.ChartBeacon` and `Glyph`, as given in UI Brief, "Charts UI" (Glyph TextColor3 #FFFFFF).
- **BoardingService (bug #32, diagnostics only).**
  - After `isSinking`, add:
    ```lua
    -- [cycle 12, bug #32] Studio only: names the ClimbPrompt gate that refused, so a regression run pins it.
    local function climbRefused(player: Player, gate: string)
    	if RunService:IsStudio() then
    		warn("BoardingService: ClimbPrompt refused (" .. gate .. ") for " .. player.Name)
    	end
    end
    ```
  - In `onClimbPrompt` (BoardingService.luau:402-430; the buglist's :327-355 is stale), call `climbRefused(player, "<gate>")` right before each early return. The gates are "rate", "character", "sinking", "owner", "hullRoot", "height" and "reach".
  - End with `if not BoardingService.boardTo(player, ship, true) then climbRefused(player, "boardTo") end`.
  - No condition, order or return value changes.
  - A refusal that logs nothing means the prompt never triggered. That points at the client (the HudController OwnerOnly filter on the ladders), and call 3 reports it so.
- **PlayerData (comment only).** The header's Writers line becomes "BankService (the economy: credit, spend, grantGift and, from cycle 12, grantChart)". No code changes.
- **Existing system interactions and edge cases.**
  - **CargoService.** A chart chest is an ordinary rack item: holder "rack", `originUserId` the player, `pickupPos` nil.
    - The bank sums it like any chest (typeId is irrelevant to credit).
    - A sink or respawn holds and restores it (CargoSaved).
    - A leave destroys it. The claim stays, so it is gone for the day, like the gift.
    - It never has a PickupPrompt and is never carried in M4, so Stow check 9 and the death stow never see it.
  - **grantGift is unchanged.** `hasStreakItem` ignores Chart items, and a gift and a chart chest can share a rack. The gift's pre-check order is untouched.
  - **TutorialService is unchanged.** The profile gate keeps chart chests out of the chain's steps.
  - **HudController.**
    - CargoLabel, the wallet and the ship finder treat a chart chest like any chest.
    - ActionButton mirrors the nearest shown prompt. With the 14-stud clearance, Dig and Pick up never compete.
    - A kid standing on the spawn pad never sees "Take map".
  - **ShipwrightController is unchanged.** A returning kid can see the 🎨 and 🗺 beacons in the same session, 60 studs apart, with different jobs. This is accepted: the M4 rule is about the live first-bank moment only.
  - **Multiplayer (4 berths).** Every kid's map names the same spot today, and they can dig it together. Each claim is per profile, and each chest goes to its owner's rack.
  - **UTC day change mid-session.** The tick refreshes the board text, the take prompt's ObjectText and the invitations. A held map keeps its spot through the grace day. The next day's claim works from `>=`.
  - **Unsaved session.** The take and the dig both answer with NotSavingChart. An unsaved kid can hold no map, because the take refuses first. A map held when a session turns Unsaved mid-trip stays held, and the dig then answers NotSavingChart.
  - **M5.** `Isles` rows gain moor points, and the dig's `landingOf == "Isle"` check becomes a per-isle landing check. The chart chest becomes stealable cargo with no pickupPos, which the M5 steal and float design must rule on.

**Cycle 11** (M4 Treasure, C-HYBRID).
>>>>>>> REPLACE

### P44 — Progression Arc: fix the contradiction
<<<<<<< FIND
  - A ChartBoard by HarborSpawn shows today's isle, dig spot and fixed bonus chest.
  - You take the map, sail and dig, and the chest goes straight into your rack. It is claimed at grant time in `dailyClaims.Chart`.
=======
  - A ChartBoard by HarborSpawn shows today's isle and the fixed bonus chest ("🧰 Chart chest · 150 🟡"). The dig spot shows only on the map holder's screen, as the X.
  - You take the map, sail to Treasure Isle, anchor, and dig at the X. The chest goes straight onto your rack, is claimed at grant time in `dailyClaims.Chart`, and is banked like any chest.
>>>>>>> REPLACE

### P45 — Build Order: Charts (cycle 12)
<<<<<<< FIND
- **Cycle 12 "Charts"** (TYPE C, right after M4 passes the quality gate; Aiden's brief, 2026-09-28):
  - the ChartBoard (voxel asset #15) near HarborSpawn, showing today's isle and fixed bonus chest (a weight-0 TreasureTypes row);
  - a session-only map, and a ChartController beacon with MaxDistance ≥ 1,200;
  - dig spots on Tier3, and a hold-prompt dig that stows straight into the rack through the gift's stow path, claimed at grant time in `dailyClaims.Chart`;
  - `Content.DailyCharts` rows `{DayMod, IsleId, DigSpotId, BonusTypeId}`;
  - the new writer joins the update allowlist. There is no schema bump, because v2's maps cover it.
=======
- **Charts (cycle 12, C-HYBRID; Workspace +6, 2 scripts, 0 remotes, no schema change)**
  0. **Game Master** (repo and Edit reads, before any build step):
     - a. **Glyph capture** (UI Brief, "Glyphs"; the cycle-11 method in `gamemaster/reports/cycle-011/gamemaster-glyph-check.md`).
       - Draw 🗺 U+1F5FA (alone and with U+FE0F), 📜 U+1F4DC and ⛏ U+26CF in GothamBold at 40 px, capture them, and save `gamemaster/reports/cycle-012/c12-glyph-check.png` with a note.
       - The map glyph is the first of 🗺, 🗺️ and 📜 that renders. If none renders, the texts drop the glyph ("Take map", "A treasure map is waiting at the board!").
       - The dig glyph is ⛏ if it renders; otherwise the ActionText is "Dig".
       - Put the chosen strings in the world-builder's and the scripter's Tasks: the ChartPrompt and DigPrompt ActionTexts, Messages ChartReady, and ChartController's `MAP_GLYPH`.
     - b. **Voxel kit** (`T-Interactive/shared-assets/voxel/`):
       - author `src/hold-fast/DigSpot.mjs` (asset #31);
       - in `src/hold-fast/check-specs.mjs`, insert `checkModel('DigSpot', { parts: { DigSpot: { box: [-2, 0, -2, 2, 1.5, 2], keys: 'Aa', props: GHOST } } });` directly after the ChartBoard check (line 149). It must come after `GHOST` (line 84) and before the results summary (line 248). Appended after `process.exit`, it would never run;
       - run `node src/hold-fast/DigSpot.mjs`, then `node src/hold-fast/check-specs.mjs`. It must report 0 FAIL, and its output must include the `DigSpot parts`, `DigSpot.DigSpot bounds`, `keys` and `props` ok lines;
       - add row #31 to hold-fast-assets.md (`| 31 | DigSpot | Charts (cycle 12) | 1 | 5 box calls, 108 voxels | a 4 x 1.5 x 4 sand mound, GHOST; tagged DigSpot in the place |`);
       - update row #15 and ChartBoard.mjs's header comment to "cycle 12 Charts; ChartGui written by the server only". This is a comment only: ChartBoard.json is not regenerated.
       ```js
       // DigSpot: the Charts dig mound (cycle 12), asset list #31. 0.5-stud prop voxels, 4 x 1.5 x 4 studs.
       // Origin = the centre of the base. All mounds are identical (no X, number or label) and GHOST.
       import { model, writeModel } from '../../lib/voxlib.mjs';
       import { palette, materials } from './palette.mjs';
       import { LocalPart, outPath } from './local.mjs';

       const GHOST = { CanCollide: false, CanQuery: false, CanTouch: false };
       const mound = new LocalPart('DigSpot', { vs: 0.5, half: [2, 2, 2], props: GHOST });
       mound.box(-2, 0, -1.5, 2, 0.5, 1.5, 'a'); // foot, corners cut: the dark-sand ring
       mound.box(-1.5, 0, -2, 1.5, 0.5, 2, 'a');
       mound.box(-1.5, 0.5, -1, 1.5, 1, 1, 'A'); // body
       mound.box(-1, 0.5, -1.5, 1, 1, 1.5, 'A');
       mound.box(-1, 1, -1, 1, 1.5, 1, 'A'); // crown

       writeModel(outPath('DigSpot'), model({
       	name: 'DigSpot', game: 'hold-fast', voxelSize: 0.5, origin: [0, 0, 0], palette, materials,
       	parts: [mound.out()],
       	notes: 'Charts dig mound, 4 x 1.5 x 4 studs, 108 voxels, sand A with a dark-sand foot a. Origin is the ' +
       		'centre of the base. One part, GHOST (never collides or queries). Union mode builds 1 UnionOperation ' +
       		'whose own pivot is its centre, 0.75 above the base; place clones by CFrame = base + (0, 0.75, 0).',
       }));
       ```
     - c. Install `ServerStorage.VoxelKit` (step 0c): the VoxelBuilder ModuleScript plus only the StringValues `ChartBoard` and `DigSpot`.
     - d. Read the start state. It must show:
       - Workspace at 215 BaseParts (Terrain excluded), 36 scripts, Remotes 7 and Interactable 16;
       - no `ChartBoard`, `DigSpots` or `ChartBeacon`;
       - the four berth BoardPrompts reading "Board";
       - no Dev attribute on ServerStorage, and no `AgentHelpers`;
       - `gamemaster/releases/.schema-snapshot.json` reading version 2, hash 36631f4f719c5d56, stagedCommit a8accf9.

  Steps 1 and 2 run in parallel, because the scripter's work needs nothing from the world-builder's. The Game Master's step-3 runtime checks wait for both.

  1. **world-builder**, in Edit. The report reads `TOTAL PART COUNT: 221 / 250`. `TAGGED OBJECTS:` reads Interactable 17, ChartBoard 1, DigSpot 4, ChestSpawn 8, BankZone 1, Landing 1 and CameraPoint 5.
     - a. **The ChartBoard**, per its HarborCove block:
       - build it in union mode at the given CFrame, and flatten it into the Model `Workspace.Map.HarborCove.ChartBoard` (Atomic);
       - set the Board and Frame props, the tags and InteractKind;
       - add ChartGui with IsleLabel and ChestLabel (Text "");
       - add ChartPrompt with the step-0a ActionText, ObjectText "Today's chart" and `AfterTreasure = true`.
     - b. **The DigSpots**, per the TreasureIsle block:
       - build DigSpot1 in union mode with `pivot = CFrame.new(-389, 6, -717)`, flatten it to one UnionOperation, and confirm its props;
       - clone it 3 times and set each clone's `CFrame = CFrame.new(<row base centre> + Vector3.new(0, 0.75, 0))`. Never PivotTo the base centre;
       - set the tag and DigSpotId, and add each DigPrompt with its `ForChartSpot`.
     - c. **Bug #37:** set `Berth1..4.Bollard.BoardPrompt.ActionText = "⚓ Board"`. That is 4 property writes; nothing else on those prompts changes.
     - d. **Zone audit.**
       - Set CanTouch false on every new part.
       - Add `DigSpot = { "DigSpotId" }` and `ChartBoard = {}` to the audit's REQUIRED map.
       - Run the audit on HarborCove and TreasureIsle. `phantomSlab` must be empty. `buried` lists only the declared `Berth<N>.Bollard inside BollardTrim`, `ChartBoard.Board inside Frame` and the IsleLanding bollard.
     - e. **Verify** with chunk c12w (below). Expect exactly `isle=54 total=221 digspots=4 berths=4 | 0 problems`. Chunk m4w now reads `isle=54 total=221 spawns=8 | 0 problems`: its code is unchanged; only the counts moved.
     - f. **Captures:** take a screen_capture from HarborCamera (the board in view) and one from IsleCamera (the four mounds). Save them under `gamemaster/reports/cycle-012/`.
     - The world-builder never deletes VoxelKit; step 4.9 is the Game Master's.
  2. **luau-scripter**, in this order (Script Modifications, "Cycle 12"):
     1. Balance, Content;
     2. CargoService, BankService, CourseService, BoardingService (#32), PlayerData (comment);
     3. ChartService, then Main;
     4. the Edit BillboardGui `StarterGui.ChartBeacon` with `Glyph` (TextColor3 #FFFFFF);
     5. HudController, then ChartController.
     - **Verify:**
       - 38 scripts sit at the Service Architecture paths, each `--!strict`;
       - `PlayerSchema.Source` is byte-equal to the mirror's a8accf9 copy (the same length and hash);
       - REQUIRED_REMOTES is unchanged, and there is no new RemoteEvent;
       - `dailyClaims` is assigned only in BankService (script_grep `dailyClaims`);
       - ChartService and CargoService never call `PlayerData.update` (outside comments);
       - HudController has no new top-level local and compiles with loadstring plus 10 extra top-level locals;
       - GuideRules, GuideView and GuideTrail sources are unchanged;
       - the M4 kid-safety greps show 0 hits outside comments, and ChartService has no `Tool` or `Backpack` outside comments. Its state comment says "never a Tool";
       - drill C0 returns its exact line.
       - The scripter starts no play session (luau-scripter.md:53 and :336).
  3. **Game Master:**
     - Step 4.9: destroy `ServerStorage.VoxelKit`. The stray check reads `VoxelKit gone, 0 stray`.
     - **Runtime checks before the review.** C3, C5 and C6 teleport with AgentControl, so first install the helpers:
       - run `node scripts/build-install.mjs --out <scratch>/install.luau`, then run the output through execute_luau (Edit);
       - verify that `ServerStorage.AgentHelpers` holds both modules.
     - Then start play on the Memory store with no Dev attribute, and arm the Fight recorder. Expect:
       - a clean boot, with no `ChartService:` warning;
       - within 5 s, the board labels read "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡", and ChartPrompt.ObjectText reads "Chart chest · 150 🟡";
       - an unseeded kid reads `ChartState = ""`, and on the Client `ChartBoard.Board.ChartPrompt.Enabled = false`.
       - Then run drills C1-C6. They need no sail; C5 teleports to the isle.
     - Stop play and confirm that `get_studio_state` reads Edit.
     - Run `scripts/Uninstall.luau` (Edit) and verify that `ServerStorage.AgentHelpers` is gone. dump-scripts excludes AgentHelpers, but Test 1 would count 40 scripts.
     - A miss goes back to the luau-scripter before the review.
     - Run the mirror and mirror-gate. Expect no S0-S3 finding, and `git diff --stat a8accf9 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing.
     - Pass the reviewer `schema-guard: clean against v2 36631f4f719c5d56; PlayerSchema byte-identical`.
  4. **luau-reviewer.** Focus:
     - **Money:**
       - grantChart's order: canWrite, the profile gate, the parent, a weight-0 non-Streak row, a ship that is not Sinking, a free slot, then one update with `applied`;
       - the claim is in that same update, and stowChart runs only when it applied, with no yield between them;
       - the undo is decided by `countOwnItems` before and after, never by typeId;
       - a full rack writes nothing;
       - BankService.init's assert covers every row;
       - BankService is the only `dailyClaims` writer (grantGift, grantChart and their undos), and `credit` is untouched.
     - **Exploits:**
       - the dig needs:
         - a held map whose spotId equals the prompt's own closure spotId;
         - a fresh `landingOf(ship) == "Isle"` on your own ship;
         - the server reach, and not carrying;
         - the rate limit first;
       - the take needs the reach, Harbor mode, canWrite and the profile gate;
       - the server never reads ChartSpot, ChartPoint or ChartState back as authority;
       - `_maps` is cleared in Main's leave;
       - devState has the IsStudio guard.
     - **Day rule:**
       - only `PlayerData.today()`; every compare is `>=`; MapGraceDays;
       - the tick refreshes the board, the ObjectText and the states, and at a day change it invites only treasure-complete profiles;
       - the ChartReady token is bumped in clear, never reset, and dropped after a real leave.
     - **Client:**
       - HudController's two filters and their edges (TreasureComplete, ChartSpot), the tag scans, and 0 new top-level locals;
       - ChartController never touches a prompt or fires a remote;
       - GuideView, GuideRules and GuideTrail are unchanged;
       - CourseService's clause is the only compass change: Isle while not moored at the isle, empty while moored there.
     - **Structure:** no require cycle (only Main requires ChartService); the Main init, join and leave order; PlayerSchema is byte-identical.
     - **Kid safety:** no TextBox and no Tool; nothing sold; the glyph rule for every new string; positive copy with no "tomorrow", "hurry", "don't miss", "rare", "lucky" or "mystery".
     - **#32:** the diagnostics are Studio-only and change no gate.
  4b. **Game Master: captures for the ui-designer** (after the reviewer's PASS):
     1. Install the helpers, and verify that `ServerStorage.AgentHelpers` holds both modules.
     2. In Edit, set `DevSeedJson` to the Charts seed `S` (Charts walkthrough, Drills), with `<today>` computed in that same call. Then start play on the Memory store and arm the Fight recorder.
     3. Capture from HarborSpawn with the board in view, showing the 🗺 beacon and the ChartGui text. Save it as `c12-board-spawn.png`.
     4. `AgentControl.teleport` to the stand point (6, 7.5, 222) and trigger the ChartPrompt on the Client (InputHoldBegin/End). Expect `state=Held`.
     5. `AgentControl.teleport` to (-380, 9, -710), over the IsleStep. Aim with the Camera yaw snippet (T12) at the held map's mound (the Chart snippet's `mound=`), and capture the X over it. Save it as `c12-x-isle.png`. No ship is needed for this frame.
     6. Stop play and confirm that `get_studio_state` reads Edit. Clear `DevSeedJson` and confirm that no Dev attribute remains on ServerStorage. Run `scripts/Uninstall.luau` and verify that `AgentHelpers` is gone.
     7. Name both PNGs under `gamemaster/reports/cycle-012/` in the ui-designer's Task.
  5. **ui-designer:**
     - style the Glyph's stroke and colour;
     - judge the board text's readability and the X on the two PNGs;
     - check the toast widths for the 7 new rows at 14 px GothamBold against 338 px;
     - run the glyph rule and the gambling-look check: no glow, reveal or rarity cue on the board or mounds.
  6. **roblox-playtester:**
     - **Test 1:**
       - 38 scripts, among them `ServerScriptService.Services.ChartService` and `StarterPlayer.StarterPlayerScripts.ChartController`;
       - `StarterGui.ChartBeacon` with `Glyph`;
       - `HarborCove.ChartBoard` holding Board (ChartGui with IsleLabel and ChestLabel, ChartPrompt) and Frame;
       - `TreasureIsle.DigSpots.DigSpot1..4`, each holding DigPrompt;
       - Remotes 7;
       - no VoxelKit, AgentHelpers or DevHooks in Edit.
     - **Test 3:**
       - REQUIRED_REMOTES is unchanged;
       - Content has:
         - 31 Messages and 6 TreasureSteps;
         - 5 TreasureTypes (Chart: 150, Weight 0, ChestCaptain);
         - 1 Isles row, and 4 DailyCharts rows with DayMod 0-3;
         - option rows 7/5/4/4;
       - there is no RenownTiers, TideEvents or HoldUpgrades table.
     - **Test 4:** chunks c12w and m4w, as in step 1e.
     - **Test 5:**
       - ChartBeacon is a BillboardGui sized in pixels, the billboard's own unit;
       - Glyph's Edit TextColor3 is #FFFFFF;
       - no TextBox;
       - the cycle-11 glyph scan still reads 0 for its three code points, plus any new code point that the step-0a capture showed as a box.
     - **Test 6:**
       - tags: ChartBoard 1, DigSpot 4 (DigSpotId Dig1..Dig4) and Interactable 17. The others are unchanged;
       - ChartPrompt has `AfterTreasure = true`, HoldDuration 0 and reach 8;
       - each DigPrompt has `ForChartSpot` equal to its mound's DigSpotId, reach 6 and HoldDuration 1.5;
       - the berth BoardPrompts read "⚓ Board";
       - the Charts Balance rows are at their defaults (by Source text);
       - Content's asserts pass.
     - **Test 7:** Workspace 221; the kid-safety greps; mirror-gate PASS with no S2 or S3 finding; no Dev attribute on ServerStorage.
     - **Test 8:** a clean boot with no `ChartService:` warning. Within 5 s, the board labels and ChartPrompt.ObjectText ("Chart chest · 150 🟡") are written.
  7. **Walkthrough** ("Charts walkthrough (cycle 12)" in PLAY-TEST WALKTHROUGH). computer-player and roblox-playtester stay read-only. The exceptions are the pure reads `Invoke("Chart", name)` (the Chart snippet) and `Invoke("Session", name)`.
     - a. **Game Master:** install the helpers (CLAUDE.md step 6), then run drills C0-C15 on the Memory store.
       - Then run the treasure regression drills T1, T3, T7 and T11 (Treasure walkthrough), also on the Memory store.
       - T4-T6 do not run, so T7 reads its balance fresh. Record `D0 = doubloons` just before its bank (120 after T3). Then expect `doubloons == D0 + 50` (170), `cargo=0 banked=2`, and `PeekStore` `"doubloons":D0+50`. T7's other reads are unchanged.
       - T11's precondition (DevDayOffset cleared) holds, because C13 cleared it.
       - A missed drill is a finding for the luau-scripter.
     - b. **Game Master, in Edit:** set the Part A seed.
     - c. **computer-player call 1: Part A.** Round budget 95, itemized as in cycle 11:
       - movement audit 2;
       - steps 0-1: 11;
       - step 2: 9;
       - steps 3-4: 7;
       - steps 5-8: 18;
       - step 9: 14;
       - steps 10-12: 16;
       - captures and console reads every 4 rounds: 12;
       - slack 6.
       - Wall clock 70 min. Cycle 11's Part A used about 119 calls against 103.
     - d. **Game Master:**
       - clear DevSeedJson;
       - re-run the read-only DataStore probe on `HoldFastPlayer_v1_Studio_probe`, as in M3 and M4;
       - set `DevDataMode = "Store"`, `DevStoreTag = "c12r<n>"` (c12r1 first; never reuse a tag) and the Part A seed.
     - e. **computer-player call 2: Part B session 1.** Round budget 55 (Part A steps 0-7), wall clock 45 min.
     - f. **Game Master: Part B session 2** (the read-only proof). Then stop play and clear every Dev attribute.
     - g. **computer-player call 3: the M1 + Fight regression**, unseeded, on the Memory store, with the reads in the Charts walkthrough. Round budget 123, wall clock 80 min. A miss is a HIGH finding.
     - h. **Treasure Part A** (M4) runs again only if T1, T3, T7 (read relative) or T11 misses, or if the reviewer's diff shows a change to TutorialService or a guide module.
     - The quality gate needs `Level completed: yes` from calls 1 and 3.
  8. **Game Master:**
     - **Pre-flight additions:** no VoxelKit and no AgentHelpers; no DevDayOffset, DevSeedJson, DevDataMode or DevStoreTag attribute; mirror-gate reports no S2 or S3.
     - **ROLLBACK line:** "Destroy HarborCove.ChartBoard and TreasureIsle.DigSpots, restore the four berth ActionTexts to 'Board', and revert the mirror commit. Claims written as dailyClaims.Chart stay in profiles, and v132 ignores them (reconcile keeps unknown Ids), so a restore needs no data step. Restoring the stage version also reverts the team's working place (HOLD FAST), which is Aiden's call."
     - **decisions.md:**
       - the grant through BankService.grantChart, with the claim at dig time and an undo judged by count;
       - the dig's anchored-at-the-isle rule;
       - the session-only map;
       - the fixed 150 Chart chest, shown on the board and in the take prompt;
       - the one-invitation discovery rule (a day change invites only kids already past the chain);
       - MapGraceDays 1;
       - no schema change;
       - the four dig spots;
       - "⚓ Board" everywhere;
       - the compass rule (Isle until moored, empty while moored there).
     - **next_planned:**
       - a guide cycle for #36 and the cycle-11 U residual R1;
       - M5's per-isle charts (the Isles moor points, and dig spots on IsleNorth and IsleEast);
       - the chart chest as stealable cargo at M5.

  Chunk c12w (the Charts world verify; read-only; world-builder and playtester; run with no build folder in Workspace):
    ```lua
    --!strict
    local CS = game:GetService("CollectionService")
    local map = workspace:FindFirstChild("Map") :: Folder
    local cove = map:FindFirstChild("HarborCove")
    local isle = map:FindFirstChild("TreasureIsle")
    local problems: { string } = {}
    local function bad(s: string) table.insert(problems, s) end
    local function near(a: Vector3, b: Vector3, tol: number?): boolean return (a - b).Magnitude <= (tol or 0.05) end
    local FLAT = Vector3.new(1, 0, 1)
    local total, isleParts = 0, 0
    for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then total += 1 end end
    if isle then for _, d in isle:GetDescendants() do if d:IsA("BasePart") then isleParts += 1 end end end
    local model = cove and cove:FindFirstChild("ChartBoard")
    local board = model and model:FindFirstChild("Board")
    local frame = model and model:FindFirstChild("Frame")
    local gui = board and board:FindFirstChild("ChartGui")
    local prompt = board and board:FindFirstChild("ChartPrompt")
    if not (model and model:IsA("Model") and model.ModelStreamingMode == Enum.ModelStreamingMode.Atomic and near(model:GetPivot().Position, Vector3.new(10, 4, 222), 0.1)) then bad("ChartBoard model/pivot") end
    if not (board and board:IsA("BasePart") and near(board.Size, Vector3.new(4, 2.5, 0.5)) and board.CFrame.LookVector:Dot(Vector3.new(-1, 0, 0)) > 0.99
    	and not board.CanCollide and board.CanQuery and not board.CanTouch and board.Anchored
    	and CS:HasTag(board, "ChartBoard") and CS:HasTag(board, "Interactable") and board:GetAttribute("InteractKind") == "Chart") then bad("ChartBoard.Board") end
    if not (frame and frame:IsA("UnionOperation") and frame.CanCollide and frame.Anchored) then bad("ChartBoard.Frame") end
    if not (gui and gui:IsA("SurfaceGui") and gui.Face == Enum.NormalId.Front and gui:FindFirstChild("IsleLabel") and gui:FindFirstChild("ChestLabel")) then bad("ChartGui") end
    if not (prompt and prompt:IsA("ProximityPrompt") and prompt:GetAttribute("AfterTreasure") == true and prompt:GetAttribute("OwnerOnly") == nil
    	and not prompt.RequiresLineOfSight and prompt.HoldDuration == 0 and prompt.MaxActivationDistance == 8) then bad("ChartPrompt") end
    local want = { Dig1 = Vector3.new(-389, 6, -717), Dig2 = Vector3.new(-371, 6, -717), Dig3 = Vector3.new(-399, 6, -723), Dig4 = Vector3.new(-361, 6, -723) }
    local seen = 0
    for _, m in CS:GetTagged("DigSpot") do
    	seen += 1
    	local id = m:GetAttribute("DigSpotId")
    	local w = if type(id) == "string" then want[id] else nil
    	local dp = m:FindFirstChild("DigPrompt")
    	if not (m:IsA("UnionOperation") and isle and m:IsDescendantOf(isle) and w and m.Name == "DigSpot" .. string.sub(id, 4)
    		and near(m.Size, Vector3.new(4, 1.5, 4)) and near(m.Position - Vector3.new(0, m.Size.Y / 2, 0), w, 0.1)
    		and not m.CanCollide and not m.CanQuery and not m.CanTouch and m.Anchored) then bad("DigSpot " .. tostring(id)) end
    	if not (dp and dp:IsA("ProximityPrompt") and dp:GetAttribute("ForChartSpot") == id and dp.MaxActivationDistance == 6
    		and dp.HoldDuration == 1.5 and not dp.RequiresLineOfSight and dp:GetAttribute("OwnerOnly") == nil) then bad("DigPrompt " .. tostring(id)) end
    	for _, s in CS:GetTagged("ChestSpawn") do
    		if s:IsA("BasePart") and ((s.Position - m.Position) * FLAT).Magnitude <= 14 then bad(tostring(id) .. " within 14 of " .. s.Name) end
    	end
    	if m.Position.X > -386 and m.Position.X < -374 then bad(tostring(id) .. " on the jetty line") end
    	for _, c in { Vector3.new(-2, 0, -2), Vector3.new(2, 0, -2), Vector3.new(-2, 0, 2), Vector3.new(2, 0, 2) } do
    		local r = workspace:Raycast(Vector3.new(m.Position.X, 20, m.Position.Z) + c, Vector3.new(0, -30, 0))
    		if not (r and string.find(r.Instance.Name, "IsleTier3") and math.abs(r.Position.Y - 6) < 0.05) then bad(tostring(id) .. " corner off Tier3") end
    	end
    end
    if seen ~= 4 then bad("DigSpot count " .. seen) end
    local berths = 0
    for i = 1, 4 do
    	local b = cove and cove:FindFirstChild("Berth" .. i)
    	local bollard = b and b:FindFirstChild("Bollard")
    	local bp = bollard and bollard:FindFirstChild("BoardPrompt")
    	if bp and bp:IsA("ProximityPrompt") and bp.ActionText == "⚓ Board" then berths += 1 end
    end
    if berths ~= 4 then bad("berth ActionText " .. berths .. "/4") end
    return string.format("isle=%d total=%d digspots=%d berths=%d | %d problems %s", isleParts, total, seen, berths, #problems, table.concat(problems, "; "))
    ```
>>>>>>> REPLACE

### P46 — Part Budget: rows, reserve and total
<<<<<<< FIND
| HarborCove additions [M3 5, M4 1, M5 78, M6 5] | 89 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; Pier2 39 (6 sections 18, Berth5-6 14, 2 lamps 6, BeachUnderPier2 1) + Pier3 39 (the same, Berth7-8); ShopStall |
| TreasureIsle [M4] | 50 | tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 3 x 3 = 9, IsleLanding 2 (cycle 11), palms 6 x 2 = 12, boulders 4, ChestSpawn 8, IsleCamera 1 |
| OpenSea outposts x2 + isles x2 [M5] | 155 | 2 x 50 + 2 x 27 + OpenSeaCamera 1 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 252 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (254 before cycle 11's IsleLanding; 257 before cycle 9's SparringWaters) |

The total is 2800 of the 2800 budget, including the 252 reserve. The hard limit is 3000. Generated meshes: 0.
=======
| HarborCove additions [M3 5, M4 1, cycle 12 2, M5 78, M6 5] | 91 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; ChartBoard (Board, Frame) [cycle 12]; Pier2 39 (6 sections 18, Berth5-6 14, 2 lamps 6, BeachUnderPier2 1) + Pier3 39 (the same, Berth7-8); ShopStall |
| TreasureIsle [M4] | 54 | tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 3 x 3 = 9, IsleLanding 2 (cycle 11), palms 6 x 2 = 12, boulders 4, ChestSpawn 8, IsleCamera 1, DigSpot1-4 4 (cycle 12) |
| OpenSea outposts x2 + isles x2 [M5] | 155 | 2 x 50 + 2 x 27 + OpenSeaCamera 1 (breakdown under Later zones) |
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
| Reserve | 246 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (252 before cycle 12's ChartBoard and DigSpots; 254 before cycle 11's IsleLanding; 257 before cycle 9's SparringWaters) |

The total is 2800 of the 2800 budget, including the 246 reserve. The hard limit is 3000. Generated meshes: 0.
>>>>>>> REPLACE

### P47 — Part Budget: Charts slice
<<<<<<< FIND
**M4 slice (cycle 11):**
=======
**Charts slice (cycle 12):**
- **Workspace in Edit:** 221 BaseParts, excluding Terrain (215 + ChartBoard 2 + DigSpot 4). The world-builder reports `TOTAL PART COUNT: 221 / 250`.
- **ServerStorage:** unchanged. The Sloop is 179, LootModels 6, ShipParts 6 and ProjectileParts 2. The Chart chest reuses LootModels.ChestCaptain, because Content allows only the three chest models.
- **Runtime:** a Chart chest is 2 parts on a rack, like any chest, inside the existing loose-object row. The beacon and the X are GUI, 0 parts.
- **Runtime peak:**
  - one player: 221 + 180 + 12 + 2 + 179 + 24 + 6 + 4 + 12 + 40 = 680;
  - four berths: 221 + 4 × (180 + 12 + 2) + 179 + 24 + 4 × 6 + 4 + 12 + 40 = 1,280 of 2,800.
- The 2,800 total holds, with the reserve at 246.

**M4 slice (cycle 11):**
>>>>>>> REPLACE

### P48 — PLAY-TEST WALKTHROUGH: cycle 12 preface
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 11 (M4).** The quality gate runs
=======
## PLAY-TEST WALKTHROUGH
**Cycle 12 (Charts).** The quality gate runs "Charts walkthrough (cycle 12)" at the end of this section, in the order given by Build Order "Charts (cycle 12)" step 7:
- the Game Master's drills C0-C15, then the treasure regression drills T1, T3, T7 and T11:
  - T4-T6 do not run, so T7 reads its balance fresh. Record `D0 = doubloons` before the bank (120 after T3), then expect `doubloons == D0 + 50`, `cargo=0 banked=2`, and `PeekStore` `"doubloons":D0+50`;
- computer-player Part A on the Memory store;
- Part B, a Stop and Play on a Studio DataStore;
- computer-player call 3, the unseeded M1 + Fight regression, with the Charts reads.

The cycle's goal and proof are the Charts ones. The M4 Treasure Part A runs again only as Build Order step 7h says.

**Cycle 11 (M4).** The quality gate runs
>>>>>>> REPLACE

### P49 — M1 Controls: "⚓ Board" (#37)
<<<<<<< FIND
- **E** triggers the nearest prompt: Board (berth bollard), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
=======
- **E** triggers the nearest prompt: "⚓ Board" (the berth bollard; it read "Board" before cycle 12, bug #37), Take helm, Climb aboard. The same action is `Players.<name>.PlayerGui.ShipHud.ActionButton`.
>>>>>>> REPLACE

### P50 — Steering chunk: MODE comment (#39)
<<<<<<< FIND
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10) | "spar" (M2 step 1) | "isle" / "home" (M4 steps 3 and 9); call again on "timeout"
=======
local MODE = "gate" -- "aim" (step 6) | "gate" (steps 5 and 10) | "spar" (M2 step 1) | "isle" / "home" (M4 and Charts Part A); call again on any result that starts with "timeout" (isle/home furl on timeout and re-raise on the next call, bug #39)
>>>>>>> REPLACE

### P51 — Steering chunk: re-raise after a furled timeout (#39)
<<<<<<< FIND
local started, presses, recoveries, result = os.clock(), 0, 0, "timeout"
=======
local started, presses, recoveries, result = os.clock(), 0, 0, "timeout"
-- [cycle 12, bug #39] isle/home: a call after a furled "timeout" raises the sail once (half sail) and goes on.
-- From rest the hull passes PIN_SPEED within about 0.5 s (Ship.Acceleration 3), well inside PIN_SECONDS.
if (MODE == "isle" or MODE == "home") and ship:GetAttribute("AnchorDown") ~= true
	and (ship:GetAttribute("SailNotch") or 0) == 0 and gateDistance() >= Balance.Landing.ArriveStuds then
	press("SailUp")
	presses += 1
end
>>>>>>> REPLACE

### P52 — Steering chunk: furl on timeout (#39)
<<<<<<< FIND
return string.format("steer %s: %s after %.0f s, presses=%d, recoveries=%d, close=%d dist=%.0f, CourseGate=%s CourseComplete=%s NextGateRelDeg=%.1f RudderNotch=%s Speed=%.1f",
=======
-- [cycle 12, bug #39] isle/home: never leave the sail set on a "timeout". The ship coasted at about 12 studs/s
-- through the agent's round trip and overshot. Centre the rudder and furl; the next call raises the sail again.
if (MODE == "isle" or MODE == "home") and result == "timeout" then
	press("RudderCenter")
	presses += 1
	local furlBy = os.clock() + 5
	while (ship:GetAttribute("SailNotch") or 0) > 0 and os.clock() < furlBy do
		press("SailDown")
		presses += 1
	end
	result = "timeout (furled; call again)"
end
return string.format("steer %s: %s after %.0f s, presses=%d, recoveries=%d, close=%d dist=%.0f, CourseGate=%s CourseComplete=%s NextGateRelDeg=%.1f RudderNotch=%s Speed=%.1f",
>>>>>>> REPLACE

### P53 — Fight loss drill: slots 2/5 stand point (#35)
<<<<<<< FIND
    - Slots 2/5: (sx × 7.5, 8, 1.5), 6.2 studs from the patch. Legs `{ (sx × 3.5, 8, 3.5), (sx × 7.5, 8, 1.5) }`.
=======
    - Slots 2/5: (sx × 7.5, 8, 0), 7.0 studs from the patch. Legs `{ (sx × 3.5, 8, 3.5), (sx × 7.5, 8, 0) }`.
      - [cycle 12, bug #35] The point moved from (sx × 7.5, 8, 1.5), which sat 8.15 studs from CannonPort2's and CannonStarboard2's CannonSeat (reach 8). Two arrivals landed inside the cannon prompt there.
      - Distances from the new point, measured from the template (world-assets survey, Studio read):
        - 9.55 from both CannonSeats, a 1.55-stud margin for overshoot;
        - 6.97 from the patch HoleSlot, inside RepairPrompt's 12, so it is the nearest shown prompt;
        - 12.7 from the BailHatch (outside 10), 10.6 from the HoldHatch (outside 8), and 9.66 from the ladder ClimbPrompt (outside 8).
      - This is a doc-only change: no geometry moves.
      - Slots 1/4 keep (sx × 7.5, 8, −16.5), 8.15 studs from the fore CannonSeat. So far no arrival there has landed inside its reach (Risk Areas).
>>>>>>> REPLACE

### P54 — Treasure Part A step 1: arm the recorder (#38)
<<<<<<< FIND
1. **Start.** Start play. Within 5 s:
=======
1. **Start.** Start play. Arm the Fight recorder (Client, verbatim from the Fight walkthrough) before any other read (cycle 12, bug #38). ShipHud has ResetOnSpawn false, so one arming lasts the session, and step 10's Log read needs it. Within 5 s:
>>>>>>> REPLACE

### P55 — Treasure Part A step 10: banked counts from C (#38)
<<<<<<< FIND
    - Record `V = value` and `D0 = doubloons` (0). Click ActionButton.
    - Within 3 s: `doubloons == D0 + V` (≥ 50), `cargo=0 value=0 banked=1`, and the Toast "+V 🟡 banked!".
=======
    - In the same Server read, just before the click, record `V = value`, `C = cargo` and `D0 = doubloons` (0). After step 8b, C is 2, or 1 if 8b took its MEDIUM path. Click ActionButton.
    - Within 3 s: `doubloons == D0 + V` (≥ 50), `cargo=0 value=0 banked=C`, and the recorder logs `Banked:V` (bug #38; before cycle 12 this read expected `banked=1`).
>>>>>>> REPLACE

### P56 — Treasure Part A step 14: chestsBanked C (#38)
<<<<<<< FIND
`"chestsBanked":1`, `"valueBanked":V` and `"voyagesBanked":1`.
=======
`"chestsBanked":C` (step 10's C; bug #38), `"valueBanked":V` and `"voyagesBanked":1` (one bank act).
>>>>>>> REPLACE

### P57 — PLAY-TEST WALKTHROUGH: Charts walkthrough (cycle 12)
<<<<<<< FIND
- Health is below max;
- a script error at server start, or a loop repeating an error.

## Risk Areas
=======
- Health is below max;
- a script error at server start, or a loop repeating an error.

### Charts walkthrough (cycle 12)
**Goal:** play a returning kid who has banked before:
1. find today's map at the ChartBoard;
2. sail to Treasure Isle and anchor by the jetty;
3. dig at the X, so the Chart chest lands on the rack;
4. sail home and bank it.

A second dig the same day is refused, and the claim survives a real Stop and Play (Part B).

**Proof (Part A; computer-player's win signal):**
- (1) Within 3 s of the Dig hold (step 7):
  - the Chart snippet reads `state=Done spot= cargo=1 value=150 chart=150/rack/ship`;
  - its `dev=` JSON reads `"claim":<today>`, where `<today>` is the snippet's own `today=`.
  - This shows the Chart chest is on the rack, and that grantChart wrote `dailyClaims.Chart == today`.
- (2) Within 3 s of the Bank hold (step 10), `doubloons=150 cargo=0 banked=2`. The bank added the chest's value.
- (3) At the board afterwards (step 11), the recorder logs `ChartDone:nil`, `state=Done` holds, and doubloons are unchanged. A same-day second map is refused.
- GOAL VERIFICATION quotes the step-7 and step-10 snippet lines verbatim.

Chart snippet (Server, read-only; it makes the one pure DevHooks read "Chart"):
```lua
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
local function a(inst, name) return if inst then tostring(inst:GetAttribute(name)) else "-" end
local chart = {}
for _, base in CS:GetTagged("Chest") do
	if base:IsA("BasePart") and base:GetAttribute("TypeId") == "Chart" then
		table.insert(chart, string.format("%s/%s/%s", a(base, "Value"), a(base, "Holder"), if ship and base:IsDescendantOf(ship) then "ship" else "other"))
	end
end
local mound = "-"
for _, m in CS:GetTagged("DigSpot") do
	if m:GetAttribute("DigSpotId") == p:GetAttribute("ChartSpot") then mound = string.format("%.1f,%.1f,%.1f", m.Position.X, m.Position.Y, m.Position.Z) end
end
local board = workspace.Map.HarborCove:FindFirstChild("ChartBoard")
local gui = board and board:FindFirstChild("Board") and board.Board:FindFirstChild("ChartGui")
local function label(name) local l = gui and gui:FindFirstChild(name) return if l then l.Text else "-" end
local dev = SS:FindFirstChild("DevHooks")
return string.format("today=%d state=%s spot=%s point=%s mound=%s | data=%s tDone=%s doubloons=%s banked=%s carrying=%s | moored=%s cargo=%s value=%s compass=%s | chart=%s | board=%s / %s | dev=%s",
	math.floor(os.time() / 86400) + (SS:GetAttribute("DevDayOffset") or 0), a(p, "ChartState"), a(p, "ChartSpot"), a(p, "ChartPoint"), mound,
	a(p, "DataState"), a(p, "TreasureComplete"), a(p, "Doubloons"), a(p, "ChestsBanked"), a(p, "Carrying"),
	a(ship, "MooredAt"), a(ship, "CargoCount"), a(ship, "CargoValue"), a(ship, "CompassTarget"),
	table.concat(chart, " "), label("IsleLabel"), label("ChestLabel"),
	if dev then dev:Invoke("Chart", p.Name) else "-")
```
- Use the Treasure snippet for `range`, `anchor`, `aboard`, `world`, `parts` and `welds`. The Chart snippet prints none of them. A ship with one chart chest reads `parts=181 welds=175`.
- `today` is `math.floor(os.time() / 86400)` plus any DevDayOffset, as in the Treasure drills.

**Controls:**
- **E** triggers the nearest shown prompt: "<map glyph> Take map" (tap), "⛏ Dig" (a 1.5 s hold), "👣 Go ashore", "⚓ Board", "🟡 Bank", and the M1 prompts.
- For every prompt, read `ShipHud.ActionButton.Text` first, then click `ShipHud.ActionButton`. It holds for HoldDuration + Ui.ActionHoldPad.
- The helm buttons and the steering chunk work as in M4. The chunk's isle mode follows `NextGateRelDeg`, which CourseService aims at the isle while a map is held and the ship is not moored there.

**Navigation (Charts):**
- The board stand point is (6, 7.5, 222), 3.8 studs from the Board and 11 studs from the spawn.
- The dig stand points (for character_navigation) are listed below. Each is 2 studs from its mound toward `Treasure.FacePoint`, and at least 15 from any ChestSpawn:
  - Dig1 (-387.2, 9, -716.2);
  - Dig2 (-372.8, 9, -716.2);
  - Dig3 (-397.2, 9, -722.1);
  - Dig4 (-362.8, 9, -722.1).
- Today's spot is the snippet's `spot=`. The walk is Ashore landing → jetty → IsleStep → Tier3, as in M4.
- The jetty head Board stand point (−378.5, 7.5, −680) and the hatch stand point (3, 8, −2) are as in M4.

**Hazards per zone:**
- Workspace.Map.TreasureIsle: the shore rises 2 studs from the water, so a swimmer uses the ReturnButton. The mounds never collide. Nothing touches a character.
- Workspace.Map.HarborCove: none.

**Drills (Game Master; Memory store unless noted).**
- The luau-scripter runs only C0 (Edit). The Game Master runs C1-C6 first, in Build Order step 3, then C0-C15 in step 7a.
- Before every drill session the Game Master installs the helpers, and afterwards it removes them (Build Order steps 3 and 7a).
- After each start_stop_play the Game Master arms the Fight recorder before any other read. It judges toasts by the recorder's `Ui_Notify` entries (`<MessageId>:<arg>`).
- `AgentControl` is allowed for the Game Master only. To prove a server refusal, force a hidden prompt on the Client: set its `Enabled = true`, then `InputHoldBegin`, wait HoldDuration + 0.1 s, then `InputHoldEnd`.
- The seed `S` is `{"tutorialComplete":true,"fightComplete":true,"doubloons":0,"dailyClaims":{"Streak":<today>},"stats":{"chestsBanked":1,"valueBanked":50,"voyagesBanked":1}}`, with `<today>` computed in the same call. The Streak claim suppresses the gift, so the Chart chest is the only cargo.
- "Within N s" reads work as in the Treasure drills.
- After C15, the treasure regression T1, T3, T7 and T11 runs as Build Order step 7a says, with T7 read relative (`D0 + 50`).

- **C0. Config, pure** (Edit; the luau-scripter and the Game Master):
  ```lua
  local RS = game:GetService("ReplicatedStorage")
  local C = require(RS.Shared.Config.Content:Clone())
  local B = require(RS.Shared.Config.Balance:Clone())
  local mods, spots, isles, types, maxValue = {}, {}, 0, 0, 0
  for _, r in C.DailyCharts do table.insert(mods, r.DayMod); table.insert(spots, r.DigSpotId .. "/" .. r.IsleId .. "/" .. r.BonusTypeId) end
  for _ in C.Isles do isles += 1 end
  for _, r in C.TreasureTypes do types += 1; maxValue = math.max(maxValue, r.Value) end
  local maxGift = C.TreasureTypes.Streak.Value * (1 + (B.Streak.MaxDays - 1) * B.Streak.DayBonusFactor)
  local ch = C.TreasureTypes.Chart
  return string.format("rows=%d mods=%s spots=%s isles=%d chart=%s/%d/%d/%s messages=%d types=%d payout=%s cool=%s/%s",
  	#C.DailyCharts, table.concat(mods, ","), table.concat(spots, ","), isles, ch.DisplayName, ch.Value, ch.Weight, ch.Model,
  	#C.Messages, types, tostring(B.Bank.MaxPayout >= B.Cargo.MaxSlots * math.max(maxValue, maxGift)),
  	tostring(B.RemoteCooldowns.ChartPrompt), tostring(B.RemoteCooldowns.DigPrompt))
  ```
  Expect exactly `rows=4 mods=0,1,2,3 spots=Dig1/TreasureIsle/Chart,Dig3/TreasureIsle/Chart,Dig2/TreasureIsle/Chart,Dig4/TreasureIsle/Chart isles=1 chart=Chart chest/150/0/ChestCaptain messages=31 types=5 payout=true cool=0.5/1.2`.
- **C1. Fresh boot** (no Dev attribute). Within 5 s:
  - the board reads `🏝 Treasure Isle / 🧰 Chart chest · 150 🟡`;
  - Client `ChartBoard.Board.ChartPrompt.ObjectText == "Chart chest · 150 🟡"`;
  - `state=` is empty;
  - Client `ChartBoard.Board.ChartPrompt.Enabled = false` and `PlayerGui.ChartBeacon.Enabled = false`;
  - the console has no `ChartService:` warning.
- **C2. Invitation.** Rejoin with `S`.
  - Within 3 s: `state=Open`, and Client ChartBeacon.Enabled = true with `Glyph.Text` equal to the map glyph.
  - The recorder logs `ChartReady:nil` 8 ± 1 s after the Rejoin returns, and no second ChartReady.
- **C3. Take.** Teleport to (6, 7.5, 222) and trigger ChartPrompt.
  - Within 2 s: `state=Held`, `spot=` equal to dev `rowSpot`, and `point=` within 0.1 of `mound=`. The recorder logs `ChartTaken:nil`.
  - Client: ChartBeacon.Glyph.Text = "X".
  - Trigger it again: another `ChartTaken:nil`, with the same spot and still Held.
- **C4. The map is session-only.** Rejoin with no seed.
  - Within 3 s: `state=Open spot=` and dev `map` absent. Within 10 s the recorder logs exactly one `ChartReady:nil` for this Rejoin (the token was bumped at clear).
  - Take again, which logs `ChartTaken:nil`.
- **C5. Not moored.** The ship is at its berth. Teleport to today's dig stand point and trigger DigPrompt.
  - The recorder logs `ChartAnchorFirst:nil`. Dev `claim` is 0, `state=Held`, and `cargo=0`.
- **C6. Unsaved.** Run `SeedLock <UserId> -1`, then `SaveNow` ("refused"), then check `data=Unsaved`. Teleport to the board and trigger ChartPrompt.
  - The recorder logs `NotSavingChart:nil`. The map is still held from C4.
  - Rejoin with `S` (Ready): `state=Open`.
- **Sail.** Take the map, board, and sail to the isle with the steering chunk (`MODE = "isle"`). Anchor, so `moored=Isle`, and the compass reads empty.
- **C7. Wrong mound.** Teleport to a stand point of a mound that is not today's. On the Client, that DigPrompt reads Enabled = false. Force it.
  - After 2 s: no Chart entry in the recorder, dev `claim` 0, `state=Held`.
- **C8. Carrying.** Pick up a spawn chest at its stand point (Navigation M4), teleport to today's dig stand point, and trigger DigPrompt.
  - The recorder logs `ChartDropFirst:nil`, and dev `claim` is 0.
  - Fire `Cargo_Drop`; the chest sits on Tier3.
- **C9. A failed stow undoes the claim.** On the Server, rename `ServerStorage.LootModels.ChestCaptain` to `ChestCaptainOff`, then trigger DigPrompt.
  - After 2 s: dev `claim` 0, `state=Held`, `cargo=0`, and the console shows `BankService: chart chest not placed; claim undone`.
  - Rename it back to `ChestCaptain` at once.
- **C10. The grant.** Trigger DigPrompt.
  - Within 3 s: `state=Done spot= cargo=1 value=150 chart=150/rack/ship`, dev `claim` equals today, and the recorder logs `ChartDug:nil`.
  - Within 8 s, `PeekStore`'s dailyClaims holds both `"Chart":<today>` and `"Streak":<today>`, in either key order (save-soon, no SaveNow). JSONEncode does not fix the key order of a map.
- **C11. Same day, again.**
  - Force today's DigPrompt: after 2 s nothing changes (there is no map), `cargo=1`, and `claim` is unchanged.
  - Teleport to the board and trigger ChartPrompt: the recorder logs `ChartDone:nil`, and `state=Done`.
- **C12. A new day, and a full rack.** Set `DevDayOffset = 1`.
  - Within 2 s: `state=Open`, and the recorder logs `ChartReady:nil` within 10 s.
  - Take the map at the board: `spot=` is the row for today + 1. Teleport back to that spot's stand point.
  - Run Dev `GiveChest <name> Small <slot>` for slots 2-6, so `cargo=6`. Trigger DigPrompt.
  - The recorder logs `RackFull:nil`. Dev `claim` still equals the C10 day (not +1), `state=Held`, and `cargo=6`.
- **C13. Grace.** Set `DevDayOffset = 3`.
  - Within 2 s the map is dropped (its day +1 is below today +3 − 1): `state=Open spot=`.
  - Set `DevDayOffset = 0`. Within 2 s, `state=Done`.
  - Clear DevDayOffset.
- **C14. A respawn keeps the Chart chest.** With the character ashore, run Dev `Respawn`.
  - Within 3 s the new ship reads `cargo=6` with `chart=150/rack/ship`, and the recorder logs `CargoSaved:nil`.
  - Stop play and clear the Dev attributes.
- **C15. Greps and schema** (Edit, after the mirror):
  - `dailyClaims` is assigned only in BankService (grantGift, grantChart and their undos). The exceptions are PlayerSchema's DEFAULTS and MIGRATIONS, and PlayerData's reconcile and dev ops.
  - A literal search for `PlayerData.update` (`rg -F "PlayerData.update" gamemaster/src-mirror`) finds exactly these code references (comments excluded; line numbers are at a8accf9):
    - BankService: credit :125, spend :151, grantGift :296 and its undo :323, plus grantChart and its undo;
    - ShipwrightService :157, the equip handler (buys go through BankService.spend);
    - TutorialService :87, as `pcall(PlayerData.update, player, mutator)`;
    - HullService :419, as a pcall argument;
    - PlayerData's own definition (:1171) and devUpdateProbe (:1518).
    - There are none in ChartService or CargoService.
  - `git diff --stat a8accf9 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing.
  - mirror-gate shows no S2 or S3.
- C5, C7, C8, C9, C10, C11, C12 and C15 are HIGH if they miss.

**Steps, Part A (computer-player call 1; Memory store).** Before it, the Game Master has set `DevSeedJson` to `S` in Edit, with `<today>` computed in that Edit call. computer-player only reads, navigates, presses keys and clicks. Its only DevHooks call is the Chart snippet's pure read "Chart".
0. **Start.** Start play and arm the Fight recorder (verbatim from the Fight walkthrough) before any other read.
   - Within 10 s: `data=Ready tDone=true state=Open doubloons=0 cargo=0`, with no `chart=` entry. `cargo=0` holds at every read until step 7: the seeded Streak claim suppressed the gift.
   - Client: `PlayerGui.ChartBeacon.Enabled = true` (the invitation).
   - The recorder is armed after the join, so the ChartReady toast (8 s) may land before it. Record whether `ChartReady:nil` appears, but never fail on its absence: drill C2 proves its timing.
1. **The board.**
   - The snippet's `board=` reads "🏝 Treasure Isle / 🧰 Chart chest · 150 🟡".
   - Navigate to (6, 7.5, 222). Client: ActionButton.Text is the take-map text (Build Order step 0a; "🗺 Take map" when U+1F5FA renders), and `ChartPrompt.ObjectText` reads "Chart chest · 150 🟡". Click ActionButton.
   - Within 2 s: `state=Held`, `spot=Dig<n>`, and `point=` within 0.1 of `mound=`. The recorder logs `ChartTaken:nil`, and on the Client `ChartBeacon.Glyph.Text = "X"`.
2. **Board and sail.**
   - Navigate to `Workspace.Map.HarborCove.Berth1.Gangplank`. ActionButton reads "⚓ Board" (bug #37); press E. Walk to the helm and press E.
   - Click `HelmPanel.AnchorButton` and wait 3 s. Click `HelmPanel.SailUpButton` once.
   - Expect `compass=Isle`, and `ShipHud.CompassBar.GateArrow.Visible = true`.
3. **Sail to the isle.** Run the steering chunk with `MODE = "isle"`. Call it again on any result that starts with "timeout", up to 240 s in all. Expect "isle reached", and `range=Isle` in the Treasure snippet.
4. **Anchor.** Click AnchorButton. Within 6 s: `moored=Isle`, and `compass=` is empty (the snippet prints `compass= |`).
5. **Go ashore.**
   - Click `HelmPanel.LeaveHelmButton` and walk the legs to (3, 8, −2).
   - ActionButton reads "👣 Go ashore"; click it.
   - Within 2 s, the Treasure snippet's `world` is within 3 studs of (−380, 7.5, −697).
6. **To the X.**
   - Do not pick up an isle chest.
   - Navigate to the stand point of `spot=`. Client: ActionButton.Text reads "⛏ Dig" (or "Dig", per step 0a).
   - Client: every other streamed-in `Workspace.Map.TreasureIsle.DigSpots.DigSpot<N>.DigPrompt` reads Enabled = false.
   - Record `cargo=0 value=0`. Click ActionButton, which holds for 1.5 s plus the pad.
7. **PROOF 1.** Within 3 s:
   - the Chart snippet reads `state=Done spot= cargo=1 value=150 chart=150/rack/ship`, and `dev=` shows `"claim":<today>`;
   - the Treasure snippet reads `parts=181 welds=175`;
   - the recorder logs `ChartDug:nil`, and Client ChartBeacon.Enabled = false.
8. **Same-day refusal.** Stay at the mound.
   - Client: that spot's DigPrompt.Enabled = false, and ActionButton.Text is not the dig text.
   - Record the read.
9. **Sail home.**
   - Navigate to the jetty head (−378.5, 7.5, −680). ActionButton reads "⚓ Board"; click it.
   - Walk to the helm and press E. Click AnchorButton, wait 3 s, and click SailUpButton once.
   - Expect `compass=Home`. Run the steering chunk with `MODE = "home"`, calling it again on any timeout, up to 240 s.
   - Click AnchorButton. Within 6 s: `moored=Harbor`.
10. **PROOF 2: bank.**
    - Leave the helm and walk to (3, 8, −2). ActionButton reads "🟡 Bank".
    - Record `V = value` (150), `C = cargo` (1) and `D0 = doubloons` (0). Click it.
    - Within 3 s: `doubloons == D0 + V` (150), `cargo=0 banked=2`, and the recorder logs `Banked:150`.
11. **Same day at the board.**
    - ActionButton reads "👣 Go ashore"; click it. Within 2 s, `world` is within 3 studs of (0, 8, 232).
    - Navigate to (6, 7.5, 222) and click ActionButton (the take-map text).
    - Within 2 s: the recorder logs `ChartDone:nil`, `state=Done`, and `doubloons=150` and `cargo=0` are unchanged.
12. **Kid safety.** `scripts/ClientUiQuery.luau` (Client) finds no TextBox, and `health` is at its max at every read. Stop play.

**Steps, Part B (Studio DataStore, tag c12r<n>).** The Game Master has set `DevDataMode = "Store"`, `DevStoreTag = "c12r<n>"` and `DevSeedJson` to `S`.
1. **(computer-player call 2, session 1.)** Run Part A steps 0-7 exactly, then stop play without banking. Call 2's win signal is step 7's PROOF 1.
2. **(Game Master, session 2.)**
   - In Edit, the console shows no `release cut by close`.
   - Start play, and arm the Fight recorder (Client) before any other read. Within 35 s, expect:
     - `data=Ready state=Done cargo=0 doubloons=0`, and no `chart=` entry (the unbanked chest went with the leave);
     - the Chart snippet's `dev=` shows `"claim":<today>`;
     - `PeekStore` shows `"SCHEMA_VERSION":2`, and its dailyClaims holds both `"Streak":<today>` and `"Chart":<today>`, in either order.
   - With AgentControl, teleport to (6, 7.5, 222) and trigger ChartPrompt. The recorder logs `ChartDone:nil`, and `state=Done`.
   - If session 2 reads `state=Open` with `claim` 0, save-soon did not reach the store before Stop: report a MEDIUM issue.
3. **(Game Master.)** Stop play, clear all four Dev attributes, and confirm they are gone.

**Call 3: the M1 + Fight regression** (unseeded, Memory store). It runs as cycle 11's call 3, with these reads added:
- at M1 step 1, ActionButton reads "⚓ Board" at the gangplank (bug #37);
- at M1 steps 1-3, ActionButton.Text never reads the take-map text (`AfterTreasure`), and `ChartBoard.Board.ChartPrompt.Enabled` is false;
- at M1 steps 1-3 and at the end of the Fight walkthrough, the Chart snippet's `state=` is empty and Client `PlayerGui.ChartBeacon.Enabled` is false. From the recorder's arming (Fight step 3) on, it logs no `ChartReady`. The recorder cannot observe M1, so M1 is judged by these persistent reads only;
- at M1 step 9 (the ladder), copy any `BoardingService: ClimbPrompt refused (<gate>)` console line into Issues. That is bug #32's evidence. A refusal with no line means the prompt never triggered;
- the Fight loss drill uses the moved slots 2/5 stand point (bug #35).
- Round budget 123 (121, plus the two reads above).

**Abort if** any of these happens (a build failure, not a player failure):
- a Chart chest with any holder other than "rack" or "banked";
- a second Chart chest on the same UTC day;
- a claim written with no chest placed (dev `claim` = today while `cargo` did not grow and no `ChartDug` was logged);
- `doubloons` changes without a bank;
- a DigPrompt shows while `spot=` is empty;
- the M4 abort list.

## Risk Areas
>>>>>>> REPLACE

### P58 — Risk Areas: nil pickupPos (stale)
<<<<<<< FIND
  - This is unreachable in M4, where no rack chest can be lifted. It becomes live with M5 steal and Charts.
=======
  - This is unreachable in M4, where no rack chest can be lifted. It becomes live with M5 steal only. Charts (cycle 12) places its chest on the rack and never carries one, so the M5 steal and float design must decide the stow rule for gift and chart chests.
>>>>>>> REPLACE

### P59 — Risk Areas: Charts
<<<<<<< FIND
- **LOW [M4]: Studio day.** `DevDayOffset` exists only in Studio drills, and live servers use `os.time()` UTC only. Team Test stays banned on HOLD FAST.

## Mobile Checklist
=======
- **LOW [M4]: Studio day.** `DevDayOffset` exists only in Studio drills, and live servers use `os.time()` UTC only. Team Test stays banned on HOLD FAST.
- **HIGH [cycle 12]: the chart grant's integrity.** A second writer, or a claim split from its chest, would open a dupe-or-lose path.
  - Decisions:
    - BankService.grantChart is the only `dailyClaims.Chart` writer;
    - the claim and the grant decision share one update, and the stow runs in the same frame only when it applied;
    - the undo is judged by count;
    - a full rack writes nothing.
  - Proof: drills C9, C10, C11, C12 and C15, and Part B.
- **MEDIUM [cycle 12]: teleporting to the X.** The client owns the character's position.
  - Decision: the dig needs your own ship, whose position the server owns, anchored at the isle (`landingOf == "Isle"`, fresh). The server reach check and the closure-bound spotId back it up.
  - Proof: C5 and C7.
- **MEDIUM [cycle 12]: the UTC day boundary.** UTC midnight falls at 17:00-20:00 in the US, when kids are playing.
  - Decisions: a map keeps its spot for `Charts.MapGraceDays` (1) more day; the claim is the dig's day; every compare is `>=`; only `PlayerData.today()` is read.
  - Proof: C12 and C13.
- **MEDIUM [cycle 12]: a full rack far from home.** A kid who fills the rack with isle chests before digging hears "Hold full, bank first" about 1,000 studs from the bank.
  - The mounds sit before the chest ring, so a kid usually meets the X first.
  - The map is kept. The compass turns Home on a full rack, because both chart compass rules need `cargo < Cargo.MaxSlots`.
  - Accepted: the rule is the brief's.
- **LOW [cycle 12]: the compass at the isle.** With a held map and room on the rack, the compass is empty while the ship is moored at the isle. With the anchor up there, it points back at the mooring water nearby.
  - That reads as "anchor here", which the dig needs.
  - Keying on `LandingInRange` instead would blank the arrow from 80 studs out and strand the steering chunk on a stale bearing.
- **LOW [cycle 12]: a one-frame "Dig" flash for a non-holder.** A mound's prompt is scanned when its tag streams in. If a prompt arrives after that signal, PromptShown hides it within the same frame. It is cosmetic, and the server refuses anyway.
- **LOW [cycle 12]: two beacons at a returning join.** 🎨 over the Counter and 🗺 over the board can show together for a kid with default looks. They sit 60 studs apart and do different jobs. Accepted: M4's one-invitation rule covers the live first-bank moment, which Charts keeps.
- **LOW [cycle 12]: an unbanked chart chest is lost at leave, and the claim stays.** This matches the gift. The "on your ship" toast and the Home compass mitigate it.
- **LOW [cycle 12]: glyphs.** 🗺 and ⛏ are new. The step-0a capture decides the strings before any of them ships, with recorded fallbacks. The X is ASCII.
- **LOW [cycle 12]: local headroom.** HudController adds 0 top-level locals and still compiles with +10. GuideView is untouched at 191/200. The next guide work (#36, R1) moves state into GuideRules or GuideTrail first.
- **LOW [cycle 12]: the loss drill's slots 1/4 point** sits 8.15 studs from the fore CannonSeat, the same margin #35 had. No arrival there has landed inside yet. If one does, move the point along its patch the same way (#35).
- **LOW [M5, from cycle 12]: charts on more isles.** `Isles` rows gain moor points, and the dig's landing check becomes per isle. IsleNorth and IsleEast need their own mounds, and the chart chest becomes stealable cargo with no pickupPos.

## Mobile Checklist
>>>>>>> REPLACE

### P60 — Mobile Checklist and WAITING ON AIDEN
<<<<<<< FIND
  - Workspace holds 215 parts in Edit, and 1,274 at the four-berth peak.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "After the Path B publish of the cycle-11 build
=======
  - Workspace holds 215 parts in Edit, and 1,274 at the four-berth peak.

- [x] Charts (cycle 12):
  - "Take map" and "Dig" each have a touch path: a tap, or the ActionButton. No button is added.
  - The beacon is a non-interactive 56-px billboard.
  - The chest's name and value show on the board and in the take prompt's ObjectText ("Chart chest · 150 🟡"), which stays readable on a phone.
  - Workspace holds 221 parts in Edit, and 1,280 at the four-berth peak.

## WAITING ON AIDEN
- None (cycle 12, Charts). Nothing in Charts is paid, priced in Robux, random-for-money or tradeable, so no questionnaire descriptor changes. It spends nothing and needs no new universe or Studio menu action. Staging uses the existing Path B flow.

Cycle 11's entry is already in state.json as #27. It is listed here for reference only; do not add it again:
- { "gate": "studio_ui", "ask": "After the Path B publish of the cycle-11 build
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**The design** (unchanged from the draft):
- **Grant.** `BankService.grantChart` is the only `dailyClaims` writer besides grantGift.
  - It writes the claim in the one update that decides the grant.
  - `CargoService.stowChart` places the chest, typed, so the Streak path is untouched.
  - If the stow places nothing, the claim is undone in the same frame, judged by the `countOwnItems` count.
  - A full rack writes nothing and keeps the map.
- **Dig rule.** The dig needs your own ship anchored at the isle, the held map's spot bound in the closure, server reach, and empty hands.
- **Day rule.** Only `PlayerData.today()`, every compare is `>=`, and a map stays good for 1 grace day.
- **Economy.** A fixed 150 Chart chest on the ChestCaptain model. The MaxPayout assert now covers every row.
- **Discovery.** It is decided on the server, and the join toast comes at 8 s, after the gift toast.
- **Client.** HudController gains the AfterTreasure and ForChartSpot filters with 0 new top-level locals. The guide is untouched.
- **Nothing structural.** No new remote, no schema change, and PlayerSchema stays byte-identical.
- **Bugs.** #32, #35, #37, #38 and #39 are folded. #36 and R1 are deferred to a guide cycle.

**Verifier findings accepted** (each checked against the files):
- **1 and 13: the mounds' pivot.** VoxelBuilder sets `WorldPivot` only on the root Model (VoxelBuilder.luau:207). A flattened union's pivot is its centre, 0.75 above its base.
  - DigSpot1 is now built with `pivot = CFrame.new(-389, 6, -717)`, and each clone is placed with `CFrame = base + (0, 0.75, 0)`.
  - I used finding 1's form rather than 13's PivotOffset: one rule, with nothing left on the part.
- **2 and 26: helpers for the step-3 drills.** Step 3 now installs the helpers for C1-C6 and removes them after Stop.
  - Correction: dump-scripts already excludes AgentHelpers (architecture's cycle-11 step 4b). The real risk was Test 1 counting 40 scripts, not the mirror.
- **3, 12 and 22: the treasure regression.** T7 is read relative (`D0 + 50`, 170), because T4's buy does not run (architecture T4 and T7).
  - Running all of T1-T11 was rejected: T4-T6 and T8-T10 test paths Charts does not change, and C8 already covers carry and drop.
  - T11's DevDayOffset precondition holds, because C13 clears it.
- **4 and 28: missing snippet fields.** `range` and `anchor` come from the Treasure snippet. It prints them (architecture:9161); the Chart snippet does not.
- **5, 16 and 29: C10's PeekStore read.** It is now order-free.
- **6: check-specs insertion point.** It goes after line 149. `GHOST` is at :84 and the summary and exit at :248-250, so a check appended at the end would never run.
- **7 and 19: Glyph colour.** Glyph's Edit TextColor3 is #FFFFFF.
- **8 and 27: step 4b.** It now sets and clears DevSeedJson, and aims with the Camera yaw snippet.
- **9: the day-change invite.** A day change invites only players whose profile is already past the chain.
- **10: comment-safe greps.** The Tool and Backpack grep is limited to code.
- **11, in part:**
  - the Beacon distance reads "about 1,575" (1446.6 + 128);
  - `Treasure.FacePoint` (-380, 6, -713) is named instead of the "IsleStep top", which is Y 5;
  - the palm gap is 18.9 and the mound spacing 11.6.
- **14 and 30: the ChartReady token.** The token is bumped in clear, never reset.
  - Correction: `player.Parent == Players` cannot tell a real leave from a Rejoin, because it is still true during PlayerRemoving. So the entry is dropped by ChartService's own PlayerRemoving handler, after the toast delay plus 1 s.
- **15: C15's call sites.** The list is corrected to the mirror:
  - TutorialService.luau:87 `pcall(PlayerData.update, …)`;
  - HullService.luau:419, as a pcall argument;
  - ShipwrightService.luau:157, the equip handler;
  - BankService :125, :151, :296 and :323;
  - PlayerData :1171 and :1518.
- **17: ChartBoard clearances.** The Board centre (9.75, 7.75, 222) is 14.0 from the spawn centre and 9.7 from the pad corner. The draft's 11.4 and 7.2 were to the footprint; both are now stated. The board sits on PierSection10/11, 11 studs from the BerthSign footprint and about 4 from the Berth2 walk.
- **18: other stale "Board" rows.** Patches P7, P25 and P39 cover the Interactable row (17, "Chart"), the M1 table cell at line 292 and Messages row 20 (RackFull).
- **21: Part A step 0.** It now proves only persistent state. ChartReady is a non-failing note, and C2 proves its timing.
- **24: the value in the prompt.** ChartService writes `ChartPrompt.ObjectText = "Chart chest · 150 🟡"`, and C1, Test 8 and the Mobile Checklist are corrected.
- **25: round budgets.** Call 1 is 95 (itemized) and 70 min; call 2 is 55 and 45 min.
- **31: Part B session 2** arms the recorder first.
- **32: call 3's reads.** Call 3 judges M1 by persistent reads. The recorder only counts from Fight step 3.
- **33: ChartReady copy.** It now reads "A treasure map is waiting at the board! 🗺".

**Verifier findings rejected or changed:**
- **11 (heading):** kept "## Cycle 12 (Charts, TYPE C)". The Task prescribes that exact heading, and the section's first line states C-HYBRID.
- **20 (compass):** partly accepted. The bug was real: moored at the isle with a held map and racked chests, the compass pointed Home.
  - Rejected the `LandingInRange` key. While CompassTarget is "", CourseService publishes no NextGate* (CourseService.luau:17 and :202), so from 80 studs out to 40 the steering chunk would steer on a stale NextGateRelDeg. M4 kept the compass on through the Anchor step for the same reason.
  - The fix used: with a held map and room, the compass is empty while `MooredAt == "Isle"` whatever the cargo, and points at the isle otherwise.
- **23:** its claim that TutorialService and HullService have no update call is wrong; both call it through pcall, as cited above. Its ShipwrightService :157 correction is accepted.

**My own fix:** in the #39 re-raise, the SailUp press now counts in `presses`, because the block moved after the locals.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
