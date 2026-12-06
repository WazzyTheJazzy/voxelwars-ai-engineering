=== CYCLE 13 PATCHES ===
The patches are in file order and apply one after another. Each FIND is copied from the current `gamemaster/architecture.md` (11,835 lines) and occurs there exactly once. Revision 2 changes from the draft:
- It folds 35 of the 36 verifier findings. #14 is folded with corrected reachability; the DECISION SUMMARY gives the reason.
- It adds five patches: two for the superseded ChartService spec lines, one for the HudController edge-case line, and one for the Charts Controls E line. Those are L27, L28, L29 and L58.
- It renumbers every patch after L26.

The `### L<n>` headings number the patches. The drill series is separate: L-drills L0-L11, defined in patch L38.

### L1 — header: cycle echo
<<<<<<< FIND
Cycle: 12 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-012/roblox-architect.md
=======
Cycle: 13 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-013/roblox-architect.md
>>>>>>> REPLACE

### L2 — header: task echo
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "Charts" (cycle 12). This revision makes the Charts notes build-ready against the as-built M4 code.
=======
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "Post-Charts LOW batch" (cycle 13). This revision folds the items still open after Charts into the as-built Charts code: mirror 12b, 38 scripts, identical to 720c09b, staged as HOLD FAST v147, schema baseline v2 36631f4f719c5d56. The decision for each item is in the changelog, "Cycle 13 (Post-Charts LOW batch, TYPE C)". The batch adds 0 parts, 0 scripts and 0 remotes, and makes no schema change.

Cycle 12's revision ("Charts", C-HYBRID) made the Charts notes build-ready against the as-built M4 code.
>>>>>>> REPLACE

### L3 — header: changelog pointer
<<<<<<< FIND
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10) and M4 (cycle 11) are in the changelog.
=======
M1 (cycles 4-8), M2 (cycle 9), M3 (cycle 10), M4 (cycle 11), Charts (cycle 12) and the Post-Charts LOW batch (cycle 13) are in the changelog.
>>>>>>> REPLACE

### L4 — header: feature line
<<<<<<< FIND
Feature: Charts (cycle 12)
=======
Feature: Post-Charts LOW batch (cycle 13)
>>>>>>> REPLACE

### L5 — header: originality source
<<<<<<< FIND
No web check was run in cycle 12.
=======
No web check was run in cycle 12. Cycle 13 changes no loop, title, icon, keyword or zone layout. It changes one copy word on the board, one label's sizing, guide cues and drills, so the verdict carries again. No web check was run in cycle 13.
>>>>>>> REPLACE

### L6 — header: part budget actuals
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 215 in Workspace (world-builder, cycle 11: TOTAL PART COUNT 215 / 250; state.json stats.total_parts 215) plus
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 221 in Workspace (world-builder, cycle 12: TOTAL PART COUNT 221 / 250; state.json stats.total_parts 221). Cycle 13 adds 0 parts anywhere: its only world change is three property writes on ChartGui.ChestLabel. Before cycle 12: 215 in Workspace (world-builder, cycle 11: TOTAL PART COUNT 215 / 250; state.json stats.total_parts 215) plus
>>>>>>> REPLACE

### L7 — Notes for the Game Master: cycle 13
<<<<<<< FIND
  - it sets and clears DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset.
=======
  - it sets and clears DevSeedJson, DevDataMode, DevStoreTag and DevDayOffset.
- **Cycle 13 (Post-Charts LOW batch)** (Build Order, "Post-Charts LOW batch (cycle 13)"):
  - 0 parts; 38 scripts (6 changed, 1 comment-only); 7 remotes; no schema or Content change;
  - the world-builder makes three property writes on `HarborCove.ChartBoard.Board.ChartGui.ChestLabel` (bug #41);
  - the Game Master runs L0 and L1's bite proof in Edit (step 0), L1 after the scripter (step 2), and L2-L7 in two play sessions: seed `S` in step 4b (after the reviewer's PASS) and seed `P` in step 7a. Every play session opens with the render gate. The computer-player's call 3 carries L8-L11. The Treasure and Charts Part A runs happen only if an L-drill misses;
  - #38 and #39 were already fixed in cycle 12. The Game Master moves them to FIXED and cleans `next_planned` (step 8).
>>>>>>> REPLACE

### L8 — changelog: Cycle 13 section
<<<<<<< FIND
    - The Treasure Part A runs again only if a regression drill misses.
=======
    - The Treasure Part A runs again only if a regression drill misses.

## Cycle 13 (Post-Charts LOW batch, TYPE C)
Flavour C-HYBRID. Charts is built, reviewed and staged: HOLD FAST v147, mirror 12b (38 scripts, identical to 720c09b), PlayerSchema v2 baseline 36631f4f719c5d56. Aiden's "continue" started the batch cycle 12's report named. Four surveys were checked against this document, the mirror, luau-notes and the cycle 8-12 reports: guide and HUD code, visuals and copy, walkthrough and tooling, and a server simulation. Three verifiers then reviewed the patch list.

The counts:
- 0 parts (Workspace stays 221), 0 new scripts (38), 0 remotes (7), no schema change and no Content change.
- Six scripts change:
  - Balance (+1 key, `Guide.IsleNearStuds`);
  - GuideRules;
  - GuideView (one statement);
  - ChartService;
  - ShipwrightController;
  - ShipVisuals.
- ChartController changes one comment line.
- These stay byte-identical: HudController, CourseService, BoardingService, HelmService, HullService, TutorialService, CargoService, BankService, GuideTrail, GuideTrailRules, both UIAnimations and PlayerSchema.
- Top-level local headroom, measured read-only in Studio by the review with the cycle-8 loadstring method:
  - GuideView stays at 191/200 (still compiles with loadstring plus 9);
  - GuideRules gains 0 (headroom +110);
  - ChartService goes 81 → 80, ShipwrightController 112 → 115, ShipVisuals 96 → 97;
  - HudController is untouched (+37).
- The brief preferred "GuideView untouched". R1 needs one GuideView statement, because only GuideView builds the snapshot. The statement adds no local, and #36 opens the guide to review anyway.

**Folded** (each is proven by its L-drill in Build Order, "Post-Charts LOW batch (cycle 13)"):
1. **#36, carrier off the ship away from the isle (luau-scripter, GuideRules).**
   - What changes: the cycle-11 reviewer's two blocks (luau-reviewer-client-r2.md #1), re-proved on the live code. Two cases change:
     - a BoardPrompt serves a carrier only where BoardingService boards one: a berth while moored there, or the isle bollard;
     - off the ship, a carrier goes to the IsleLanding bollard only while the ship is moored at the isle. Anywhere else it takes `resolveOffShip`.
   - V1 is reworded to "never to the ladder from land while the isle bollard can board you".
   - Proof: 5 check rows (#36-1 to #36-5), and L7d on the real isle path.
2. **Residual R1, a reset ashore at steps 3-4 (luau-scripter, GuideRules, GuideView, Balance).**
   - GuideView sets `nearIsle` (flat distance to `Landing.IsleMoorPoint` ≤ `Guide.IsleNearStuds`, 400). Rule 6 then cues the shown ReturnButton while `nearIsle == false`.
   - This is checked before the ladder, in resolveOffShip's own order (prompts, then the rescue, then the ladder). A kid with empty hands at HarborSpawn (942 studs away) is never sent on a 900-stud swim.
   - On the isle (farthest edge 201) the beacons still lead, so the rescue never skips the chest.
   - Proof: 6 check rows (R1a-R1f) and L7a-c.
3. **#41, ChestLabel on one line (world-builder).** TextScaled false, TextSize 18, TextWrapped false. IsleLabel stays TextScaled: its one Isles row never changes its Text. Proof: L2.
4. **#42, "worth" copy (luau-scripter, ChartService).**
   - The copy becomes "Chest worth 150 🟡" on the board ("🧰 Chest worth 150 🟡") and in the take prompt's ObjectText.
   - Why: the "· 150 🟡" shape matched the Shipwright's price copy, beside a 0-doubloon wallet. "worth" is a first-reader word with no urgency and no reveal, and it adds no new glyph.
   - The format is `%s` with `tostring`, so a non-integer value can never raise an error in renderBoard.
   - "Chart" is dropped from the line, because it would not fit in 180 px at 18 px. Content's DisplayName and the toast still say "chart chest".
   - This copy call is the architect's, not a gate. Proof: L2.
5. **#40 doc sync, #43 and #44 (architect, doc only).**
   - The UI Brief, Build Order step 5 and Test 5 now describe the as-built Glyph: TextScaled false, TextSize 48, `GlyphStroke` 3 px, and no UITextSizeConstraint.
   - The Beacon snippet gains `bounds=` and prints `action=(hidden)` while ActionButton is hidden. Clearing Text in HudController on hide would make a hidden TextScaled button change Text: the #40 trap, for a test-tool artifact.
   - A `bounds=0x0` counts only with RenderStepped > 0 in the same round, because a sleeping renderer also reads 0x0.
   - C5b pins MooredAt on its own change signal, connected before the raise.
   - Proof: L3 and L4.
6. **#45 (doc).** Exactly one `PracticeBack` within 0.5 s of `added:Ai_1`, in either order. Proof: L11.
7. **#33 (doc; accepted behaviour).**
   - Every E prompt uses Exclusivity OnePerButton, so the engine shows one E prompt at a time and ActionButton mirrors it.
   - At the bail stand point, the RepairPrompts on slots 2 and 5 are 11.42 studs away, inside their reach of 12. No stand point clears them with more than 0.5 stud of margin. Patching first is also the right order for a kid.
   - Step 9.3 now reads a three-way answer, with one capped retry, plus BailPrompt.Enabled to separate the two possible causes.
   - Proof: L9.
8. **#31 (luau-scripter, ShipwrightController).** The open panel disables the ShipwrightPrompts on this client only and gives back exactly those on close. No server script writes their Enabled, and HudController's filter never tracks them. Proof: L5.
9. **#30 (luau-scripter, ShipVisuals).** Each PracticeGui pip gets a 4 px UICorner `PipCorner`. Proof: L8.
10. **Walkthrough and tooling drift (doc):**
    - M1 steps 6, 9 and 10: the course can finish early at an agent's cadence, and the climb then takes TutorialStep to 9;
    - the steering chunk's Modes list is re-nested and records the timeout behaviour. Spar mode takes the buoy's bearing from the hull frame after FightComplete, so a re-staged loss drill can sail back;
    - Treasure Part A: timeout wording, and ShipwrightReady timed from `TreasureStep:7`;
    - the three cycle-12 renderer notes are marked historical: #28 was a screen wake, not a Studio restart;
    - the PracticeGui capture note;
    - the #32 console and ladder-log read is now a permanent part of M1 step 9;
    - a LeaveHelmButton retry-and-record rule (#46);
    - the superseded cycle-12 ChartService spec lines and the Charts E line;
    - ChartController's line-number comment is removed before #31 makes it stale.

**Closed without new work:**
- #38 and #39 were fixed in cycle 12 (P50-P52; Charts Part A: isle 2 calls, home 3, no overshoot). The buglist and `next_planned` still showed them open.
- #28 is accepted.
  - The slab is pale yellow, and GuideTrail paints yellow only at the route's target end (GuideTrail.luau:1437), so it is not a chevron near the feet.
  - Raising NearCameraStuds would hide the goal-end chevron and lower the clear count that gates the edge arrow.
  - It is cosmetic, at step 6 only, and has not been read since cycle 8.
- #29 is accepted (Risk Areas). Overlaps are visual only. Both fixes risk the proven M2 approach: the brake variant stalled 4-21% of approaches into the 90 s respawn. Patrol avoidance moves to next_planned for M5.

**Kept open:**
- #32, downgraded to LOW. Every refused climb in cycles 10-11 came right after a server-side AgentControl move. Cycle 12's four client-moved climbs all boarded.
  - L6 (two climbs after AgentControl, with the Game Master's server hold/trigger observer) and call 3's client ladder log decide it at step 8 by the rule in Build Order step 8.
- #46 is diagnostic. No cause was found in code: the button is interactive, nothing overlays it, the press tween moves it about 3 px, and the rate limit does not fit the timings.
  - L10 logs every LeaveHelm click. The Controls retry rule stops the kid-facing symptom from costing rounds.

**Decided against:**
- a HudController Patch > Bail rule: a hidden prompt never reaches HudController, and the button would disagree with E;
- switching Bail or Repair to AlwaysShow: E would then drive two prompts;
- clearing ActionButton.Text on hide (#43, above);
- NearCameraStuds 11 (#28, above);
- KeepAwayStuds braking in patrol (#29);
- a fixed-size IsleLabel: its Text never changes today;
- a DropButton cue for a carrier whose ship is out of stow range (the cycle-11 r2 reviewer's open question on #36).
  - CargoService's Stow check 9 (`Cargo.MaxStowFromPickupStuds` 250, flat from the pickup) refuses such a stow with no message. The new cues can send that carrier to its far ship, where before it got Wait.
  - It is reachable only by a long swim with a chest:
    - a reset ends the carry (CargoService placeOnDeath);
    - a ship moored at the isle cannot be attacked, because AiShipService's isValidTarget needs the ship anchored inside Sparring;
    - so the case needs a carrier far from the isle, or a ship left in the sparring zone that sinks while its owner is ashore on the isle.
  - A Drop cue needs a GuideButtons row (a Content change) and a snapshot field. It goes to next_planned (Risk Areas);
- Treasure Part A and Charts Part A re-runs:
  - the guide change is pinned by 11 pure rows (7 bite on the old code) and played on the real isle path in L7;
  - the Charts change is one string, read in L2 and C1;
  - either Part A runs only if an L-drill misses.
>>>>>>> REPLACE

### L9 — Content Label: board copy
<<<<<<< FIND
fixed tier and value ("🧰 Chart chest · 150 🟡") before the trip;
=======
fixed tier and value ("🧰 Chest worth 150 🟡"; "worth", never a price shape, cycle 13 bug #42) before the trip;
>>>>>>> REPLACE

### L10 — Scripts Detail (GuideRules M4): V1 reword (#36)
<<<<<<< FIND
       - It is never cued to the helm, or to the ladder from land;
=======
       - It is never cued to the helm, and never to the ladder from land while the isle bollard can board it (cycle 13, bug #36). Away from the isle, a carrier off the ship is guided aboard like anyone else off the ship (rule 6);
>>>>>>> REPLACE

### L11 — Scripts Detail: check-row count
<<<<<<< FIND
so the treasure table holds 28 rows.
=======
so the treasure table holds 28 rows (39 from cycle 13: the 5 #36 rows and the 6 R1 rows follow the V rows as rows 29-39).
>>>>>>> REPLACE

### L12 — Scripts Detail: rule 3 Stow (#36)
<<<<<<< FIND
     - Stow: StowPrompt, or BoardPrompt or ClimbPrompt while carrying;
=======
     - Stow: StowPrompt. While carrying, also ClimbPrompt, or a BoardPrompt that boards you: your ship is moored at a berth (`s.moored`), or `mooredAt == "Isle"` (the IsleLanding bollard). [cycle 13, bug #36] A berth BoardPrompt beside an unmoored ship no longer serves, because BoardingService refuses it;
>>>>>>> REPLACE

### L13 — Scripts Detail: rule 6 Chest (R1)
<<<<<<< FIND
     - Chest: World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead.
=======
     - Chest: [cycle 13, R1] Button:ReturnButton while `returnShown` and `nearIsle == false`: a reset ashore respawned you at HarborSpawn, and the shown ReturnButton boards you. GuideView sets `nearIsle` in buildSnapshot's treasure branch: true when your root is within `Guide.IsleNearStuds` (400) of `Landing.IsleMoorPoint`, flat. The isle's farthest edge is 201 from that point, and HarborSpawn is 942; a nil `nearIsle` reads as near. Otherwise World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead.
>>>>>>> REPLACE

### L14 — Scripts Detail: rule 6 Stow (#36)
<<<<<<< FIND
and hides it while not streamed). Otherwise Wait;
=======
and hides it while not streamed). [cycle 13, bug #36] Otherwise `resolveOffShip(s)`, as for anyone off the ship: the ladder from the water or beside an unmoored ship, and the gangplank or a berth's Board at a harbor mooring. A carrier whose ship is beyond `Cargo.MaxStowFromPickupStuds` of the pickup is still cued there, and its stow is refused (accepted; Risk Areas, "a carrier whose ship is out of stow range");
>>>>>>> REPLACE

### L15 — Config (Balance): Guide.IsleNearStuds
<<<<<<< FIND
| Guide.TreasureEnabled [M4] | boolean | true | GuideRules | kill switch for the treasure chain's cues; false gives Off after FightComplete, as in M3 |
=======
| Guide.TreasureEnabled [M4] | boolean | true | GuideRules | kill switch for the treasure chain's cues; false gives Off after FightComplete, as in M3 |
| Guide.IsleNearStuds [cycle 13] | number | 400 | GuideView (`nearIsle`), GuideRules (REQUIRED_GUIDE_KEYS; rule 6) | Within this distance (flat) of `Landing.IsleMoorPoint`, your character counts as on the isle for the treasure guide. Farther away at FindChest, a shown ReturnButton is cued (R1). The isle's farthest edge is 201 from the point and HarborSpawn is 942, so 400 never cues the rescue on the isle. `Treasure.IsleWatersStuds` (200) is too tight for this |
>>>>>>> REPLACE

### L16 — World Layout: ChartGui label sizing (#41)
<<<<<<< FIND
with the TextLabels `IsleLabel` and `ChestLabel` (Text "" in Edit). Only ChartService writes them.
=======
with the TextLabels `IsleLabel` and `ChestLabel` (Text "" in Edit). Only ChartService writes them. [cycle 13, bug #41] ChestLabel is TextScaled false, TextSize 18 and TextWrapped false, so its one line never wraps.
>>>>>>> REPLACE

### L17 — World Layout: ObjectText copy (#42)
<<<<<<< FIND
ChartService overwrites it at boot with "Chart chest · 150 🟡"
=======
ChartService overwrites it at boot with "Chest worth 150 🟡" (cycle 13, bug #42; it read "Chart chest · 150 🟡" before)
>>>>>>> REPLACE

### L18 — UI Brief: PracticeGui pips (#30)
<<<<<<< FIND
    - It holds a TextLabel "Practice Ship" (#F5F5F5 on #3A3F45 at 0.35 transparency) and a row of plank pips (#A8743F, and #5A3A22 when lost).
=======
    - It holds a TextLabel "Practice Ship" (#F5F5F5 on #3A3F45 at 0.35 transparency) and a row of plank pips (#A8743F, and #5A3A22 when lost).
      - [cycle 13, bug #30] Each pip has a UICorner `PipCorner` of (0, 4), like the HelmPanel and CannonPanel pips. ShipVisuals adds it when it creates the pip.
>>>>>>> REPLACE

### L19 — UI Brief: Shipwright prompts while open (#31)
<<<<<<< FIND
  - **While Enabled:** HudController hides ActionButton, ReturnButton and GuideLayer; TutorialPanel, Toast, CompassBar and HullGauge stay. The preview sits inside the panel, so the player's camera is never taken.
=======
  - **While Enabled:** HudController hides ActionButton, ReturnButton and GuideLayer; TutorialPanel, Toast, CompassBar and HullGauge stay. The preview sits inside the panel, so the player's camera is never taken.
    - [cycle 13, bug #31] ShipwrightController disables the ShipwrightPrompts that are enabled on this client, so their "[E] 🎨 Shipwright" billboards stop drawing behind the panel. closePanel re-enables exactly those. No server script writes their Enabled, and HudController's filter never tracks them.
>>>>>>> REPLACE

### L20 — UI Brief: Glyph (#40 doc sync, 1/3)
<<<<<<< FIND
      - Size (1,1), BackgroundTransparency 1, GothamBold, TextScaled;
=======
      - Size (1,1), BackgroundTransparency 1, GothamBold, TextScaled false, TextSize 48 (cycle 12, bug #40: a TextScaled label whose Text changes while its billboard is off-screen never lays out and reads TextBounds 0,0, so the X never drew; luau-notes KNOWN GOTCHAS, "TextScaled traps");
>>>>>>> REPLACE

### L21 — UI Brief: Glyph stroke (#40 doc sync, 2/3)
<<<<<<< FIND
      - a UIStroke (#23262A, 2 px), Enabled false in Edit.
=======
      - a UIStroke named `GlyphStroke` (#23262A, 3 px, Transparency 0, as built), Enabled false in Edit.
>>>>>>> REPLACE

### L22 — UI Brief: board labels sizing (#41)
<<<<<<< FIND
    - Both labels: BackgroundTransparency 1, GothamBold, TextScaled, TextColor3 #23262A, Text "" in Edit.
=======
    - Both labels: BackgroundTransparency 1, GothamBold, TextColor3 #23262A, Text "" in Edit.
      - IsleLabel is TextScaled.
      - ChestLabel is TextScaled false, TextSize 18 and TextWrapped false (cycle 13, bug #41). TextScaled had wrapped the 🟡 onto a second line. "🧰 Chest worth 150 🟡" measures 172 px at 18 px GothamBold, inside the 180-px label.
      - TextScaled forces TextWrapped, so the writes go in this order: TextScaled, then TextSize, then TextWrapped.
>>>>>>> REPLACE

### L23 — UI Brief: board copy (#42)
<<<<<<< FIND
    - ChartService writes only "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡".
=======
    - ChartService writes only "🏝 Treasure Isle" and "🧰 Chest worth 150 🟡". The copy changed in cycle 13 (bug #42): "worth" says the 150 is what you win. The old "· 150 🟡" had the Shipwright's price shape, beside a 0-doubloon wallet.
>>>>>>> REPLACE

### L24 — UI Brief: take-prompt ObjectText (#42)
<<<<<<< FIND
Its ObjectText is "Chart chest · 150 🟡", which ChartService writes
=======
Its ObjectText is "Chest worth 150 🟡" (cycle 13, bug #42), which ChartService writes
>>>>>>> REPLACE

### L25 — UI Brief: no UITextSizeConstraint (#40 doc sync, 3/3)
<<<<<<< FIND
    - The ui-designer adds a UITextSizeConstraint (MinTextSize 14) to Glyph, as cycle 10 did for BeaconGlyph, so the audit's SMALL TEXT flag clears.
=======
    - Glyph has NO UITextSizeConstraint (cycle 12, bug #40). A UITextSizeConstraint acts only on TextScaled text, and TextSize 48 clears the audit's SMALL TEXT flag by itself. Never turn TextScaled back on for this label.
>>>>>>> REPLACE

### L26 — Script Modifications: Cycle 13
<<<<<<< FIND
## Script Modifications
=======
## Script Modifications
**Cycle 13** (Post-Charts LOW batch, C-HYBRID). CURRENTLY = mirror 12b (38 scripts, identical to 12a / 720c09b; staged as HOLD FAST v147).
- **Changed (6):** Balance, GuideRules, GuideView (one statement), ChartService, ShipwrightController, ShipVisuals.
- **Comment only (1):** ChartController (line 3).
- **Byte-identical.** The reviewer diffs these against 720c09b; any change is a finding:
  - PlayerSchema, Content, Main;
  - HudController, GuideTrail, GuideTrailRules, both UIAnimations;
  - CourseService, BoardingService, HelmService, HullService, TutorialService, CargoService, BankService, TreasureSpawner, ShipwrightService, LoadoutService;
  - every other script.
- **No new remote, store, schema change or Content row.** REQUIRED_REMOTES is unchanged; Remotes stay at 7.
- **Local headroom.** These are top-level locals, measured read-only in Studio by the review read of 2026-09-29 (loadstring with N extra top-level locals after line 1, as in cycle 8). The scripter re-measures and reports any difference.
  - GuideView: 191/200, unchanged. It still compiles with loadstring plus 9 extra top-level locals, and plus 10 fails.
  - GuideRules: 0 new (peak 90, headroom +110).
  - ChartService: 81 → 80.
  - ShipwrightController: 112 → 115 (headroom +88 → +85).
  - ShipVisuals: 96 → 97 (headroom +104 → +103).
  - HudController: untouched (+37).
  - Balance: one table key.
- **Formatting:** every block below is given as StyLua formats it (gamemaster/stylua.toml: column_width 100, tabs). Run `stylua --check` on each changed file.

- **Balance** (luau-scripter).
  - CURRENTLY: `Guide.TreasureEnabled = true` (Balance.luau:298) is the last treasure key before `Trail`.
  - CHANGE: insert after that line (plain find `		TreasureEnabled = true,`, one match):
```lua
		-- [cycle 13 R1] Your character within this (flat) of Landing.IsleMoorPoint is on the
		-- isle for the treasure guide. Farther away at FindChest (HarborSpawn is 942), a shown
		-- ReturnButton is cued. The isle's farthest edge is 201, so 400 never cues it on the isle.
		IsleNearStuds = 400,
```
  - READS: GuideView (`nearIsle`), and GuideRules.validate through REQUIRED_GUIDE_KEYS.
  - EDGE CASES:
    - a missing key is named by validate() ("Balance.Guide.IsleNearStuds is missing") and the guide switches Off, as for every Guide key;
    - Balance deep-freezes its tables (Balance.luau:20), so a test removes the key from a clone's Source, never at run time;
    - `Guide.Trail`, including NearCameraStuds 9, is unchanged (#28 is accepted).

- **GuideRules** (luau-scripter; #36 and R1). Five plain finds, one match each: GuideRules.luau lines 64, 223, 462, 406-407 and 492-502. There is no new top-level local.
  - CURRENTLY:
    - treasurePromptServes serves a carrier any BoardPrompt (:405-407);
    - rule 6 gives a carrier on land Wait unless the ship is moored at the isle (:496-501);
    - Chest off the ship gives Wait on land (:493-494);
    - the Snapshot type has no `nearIsle`;
    - REQUIRED_GUIDE_KEYS ends at `"TreasureEnabled"`.
  - CHANGE 1, the Snapshot type. After `	bankable: boolean?, -- not carrying, moored in the harbor, with cargo on the rack` add:
```lua
	-- [cycle 13 R1] within Guide.IsleNearStuds (flat) of Landing.IsleMoorPoint; nil reads as near
	nearIsle: boolean?,
```
  - CHANGE 2, REQUIRED_GUIDE_KEYS. After `	"TreasureEnabled", -- [M4] the treasure chain's kill switch` add:
```lua
	"IsleNearStuds", -- [cycle 13 R1] GuideView's nearIsle
```
  - CHANGE 3, the rule-2b comment (V1 reword). Replace `	-- swim. So a second chest at steps 5-6 is taken to the hatch, never to the helm or the ladder.` with:
```lua
	-- swim. So a second chest at steps 5-6 is taken to the hatch: never to the helm, and never to the
	-- ladder from land while the isle bollard can board you (cycle 13, bug #36).
```
  - CHANGE 4, treasurePromptServes. Replace
    `		return prompt == STOW_PROMPT` + newline + `			or (s.carrying == true and (prompt == BOARD_PROMPT or prompt == CLIMB_PROMPT))` with:
```lua
		-- [review c11 r2 #1, cycle 13 bug #36] A BoardPrompt serves a carrier only where
		-- BoardingService boards one: a berth while moored there, or the IsleLanding bollard
		-- (shown only while moored at the isle).
		return prompt == STOW_PROMPT
			or (
				s.carrying == true
				and (
					prompt == CLIMB_PROMPT
					or (prompt == BOARD_PROMPT and (s.moored or s.mooredAt == LANDING_ISLE))
				)
			)
```
  - CHANGE 5, rule 6. Replace this block (GuideRules.luau:492-502):
```lua
	-- Off the ship. Looking for a chest on land, the chest beacons and prompts lead.
	if flow == FLOW_CHEST then
		return if s.inWater then worldCue(s.nearLadder) else WAIT_CUE
	end
	if flow == FLOW_STOW and carrying then
		if s.inWater then
			return worldCue(s.nearLadder)
		end
		return if s.mooredAt == LANDING_ISLE then worldCue(TARGET_ISLE_LANDING) else WAIT_CUE
	end
	return resolveOffShip(s)
```
    with:
```lua
	-- Off the ship. Looking for a chest on land, the chest beacons and prompts lead.
	if flow == FLOW_CHEST then
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), a shown
		-- ReturnButton boards you: before the ladder, in resolveOffShip's order. On the isle it
		-- would skip the chest, so there the beacons lead and a swimmer is sent to the ladder.
		if s.returnShown and s.nearIsle == false then
			return buttonCue(RETURN_BUTTON)
		end
		return if s.inWater then worldCue(s.nearLadder) else WAIT_CUE
	end
	-- [review c11 r2 #1, cycle 13 bug #36] A carrier on land beside a ship moored at the isle
	-- walks to the IsleLanding bollard. Anywhere else a carrier is guided back aboard as anyone
	-- off the ship is: the ladder from the water or beside an unmoored ship, the gangplank and a
	-- berth's Board at a harbor mooring.
	if flow == FLOW_STOW and carrying and not s.inWater and s.mooredAt == LANDING_ISLE then
		return worldCue(TARGET_ISLE_LANDING)
	end
	return resolveOffShip(s)
```
  - READS: the snapshot's `carrying`, `moored`, `mooredAt`, `inWater`, `returnShown` and `nearIsle`. `RETURN_BUTTON` (:91), `buttonCue` (:243) and `resolveOffShip` (:278) already sit above resolveTreasure.
  - EDGE CASES:
    - `nearIsle` nil (every existing row, and any non-treasure snapshot) reads as near, so all 28 existing treasure rows are unchanged;
    - a carrier never reaches the R1 branch, because carrying remaps to Stow;
    - HudController hides ReturnButton while Carrying, so `resolveOffShip` never cues it for a carrier;
    - a carrier beside a refused berth Board is sent to the ladder;
    - aboard, a carrier with a BoardPrompt in reach and the ship not moored gets World:HoldHatch (correct);
    - a carrier whose ship is beyond `Cargo.MaxStowFromPickupStuds` of the pickup is cued to its ship, and the stow is refused. This is accepted; Risk Areas explains why only a long swim reaches it;
    - this differs from the survey draft in one place: a far swimmer is cued to the ReturnButton, not to the ladder (row R1e).
  - INTERACTION:
    - The M2 checks gain 11 rows (Fight walkthrough, after "empty-handed: unchanged"; treasure rows 29-39); expect `0 failed`, with validate() empty.
    - On the pre-change code exactly 7 of them fail (#36-1, #36-2, #36-4, #36-5, R1a, R1b, R1e). Build Order step 0e proves it.
    - HudController's finder rule is unchanged: while the guide shows Button:ReturnButton, `_guideActive` hides the finder (HudController:1613-1617), which keeps the one-cue rule.

- **GuideView** (luau-scripter; R1). One statement (two lines once StyLua wraps it), and no new top-level local.
  - CURRENTLY: buildSnapshot ends `elseif s.treasure then _treasure.update(s, ship) end` (GuideView.luau:1231-1234).
  - CHANGE: replace `		_treasure.update(s, ship)` + newline + `	end` + newline + `end` (the last three lines of buildSnapshot; plain find, one match) with:
```lua
		_treasure.update(s, ship)
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), rule 6
		-- cues the rescue.
		s.nearIsle = flatDistance(root.Position, Balance.Landing.IsleMoorPoint)
			<= Balance.Guide.IsleNearStuds
	end
end
```
  - READS: `root`, which is non-nil past the "resolve waits" guard at :1218; `flatDistance` (:453) and `Balance` (:108), both already top-level.
  - EDGE CASES:
    - the persistent snapshot keeps the last value outside the treasure chain, where nothing reads it;
    - with no ship or character, the guard returns first, and rule 2 (Wait) answers.

- **ChartService** (luau-scripter; #42). One constant replaces two, so there is one top-level local fewer.
  - CURRENTLY: `VALUE_SEPARATOR = " · "` and `VALUE_SUFFIX = " 🟡"` (:59-60, used only at :222). renderBoard builds "Chart chest · 150 🟡".
  - CHANGE: replace lines 59-60 with:
```lua
-- [cycle 13, bug #42] The chart chest's value reads as a find you win, never a price.
local WORTH_FORMAT = "Chest worth %s 🟡"
```
    replace line 222 with:
```lua
		local valueText = string.format(WORTH_FORMAT, tostring(bonus.Value))
```
    and replace the comment at :197-198 with:
```lua
-- Today's chart on the board: "🏝 Treasure Isle" / "🧰 Chest worth 150 🟡", and the same value
-- text in the take prompt's ObjectText, where a phone can read it.
```
  - Lines 223-225 stay as they are, so ChestLabel reads "🧰 Chest worth 150 🟡" and ChartPrompt.ObjectText reads "Chest worth 150 🟡".
  - READS: `bonus.Value`. `%s` with `tostring` never raises an error, even on a fractional value (`%d` would).
  - EDGE CASES:
    - CargoService's pickup ObjectText ("X chest · N 🟡", a chest already in hand) is unchanged, and CargoService keeps its own VALUE_SEPARATOR (:49, :322);
    - the new string adds no new code point (🧰 and 🟡 are proven; U+00B7 leaves this string).

- **ShipwrightController** (luau-scripter; #31). Top-level locals go 112 → 115.
  - CURRENTLY: openPanel and closePanel never touch the ShipwrightPrompts, so the engine billboard draws behind the panel.
  - CHANGE 1: after `local _dataStateEvents = 0` (:170) add:
```lua
-- [cycle 13, #31] ShipwrightPrompts the open panel hid
local _hiddenPrompts: { ProximityPrompt } = {}
```
  - CHANGE 2: directly above `local function closePanel()` add:
```lua
-- [cycle 13, #31] While the panel is open, the ShipwrightPrompts' engine billboards hide on this
-- client only (the server never writes their Enabled); the close gives back exactly those it hid.
local function hideShipwrightPrompts()
	local map = workspace:FindFirstChild("Map")
	if map == nil then
		return
	end
	for _, descendant in map:GetDescendants() do
		if
			descendant:IsA("ProximityPrompt")
			and descendant.Name == PROMPT_NAME
			and descendant.Enabled
		then
			descendant.Enabled = false
			table.insert(_hiddenPrompts, descendant)
		end
	end
end

local function restoreShipwrightPrompts()
	for _, prompt in _hiddenPrompts do
		if prompt.Parent then
			prompt.Enabled = true
		end
	end
	table.clear(_hiddenPrompts)
end
```
  - CHANGE 3:
    - in closePanel, replace `	clearPreview()` + newline + `	refreshBeacon()` + newline + `end` with `	clearPreview()` + newline + `	restoreShipwrightPrompts()` + newline + `	refreshBeacon()` + newline + `end`. This three-line anchor matches once (:767-769). `	clearPreview()` alone also matches rebuildPreview (:495);
    - in openPanel, after `	screenGui.Enabled = true` (one match, :777), add `	hideShipwrightPrompts()`.
  - READS: `PROMPT_NAME` (:36). Map has about 325 descendants, so one scan per open is cheap.
  - EDGE CASES:
    - every close path runs closePanel: CloseButton, ShipwrightOpen false, AtHelm or AtCannon, CharacterRemoving, and the refused-open confirm;
    - a close with nothing hidden does nothing;
    - a prompt that streams out and back in returns as a new, Enabled instance, and the stale entry is skipped by the Parent check;
    - a prompt that was already disabled is never touched.

- **ShipVisuals** (luau-scripter; #30). Top-level locals go 96 → 97.
  - CHANGE 1: after `local PIP_FILL = 0.8 -- a pip's share of its slot (the rest is the gap)` (:75) add:
```lua
-- [cycle 13, #30] the game's pip corner (HelmPanel and CannonPanel pips)
local PIP_CORNER = UDim.new(0, 4)
```
  - CHANGE 2: in refreshPips, replace `				newPip.BorderSizePixel = 0` + newline + `				newPip.Parent = pips` (:223-224) with:
```lua
				newPip.BorderSizePixel = 0
				local corner = Instance.new("UICorner")
				corner.Name = "PipCorner"
				corner.CornerRadius = PIP_CORNER
				corner.Parent = newPip
				newPip.Parent = pips
```
  - EDGE CASES: `#pips:GetChildren()` counts only PlankPips' own children, so a UICorner under a pip leaves the loop bound unchanged.

- **ChartController** (comment only). Line 3 becomes:
```lua
-- Attachment under Terrain (the ShipwrightController pattern: beaconPoint() and its beacon.Adornee wiring), so streaming never
```
  The old `:336-348 and :894-895` would go stale with #31's insertions. There is no behaviour change.

>>>>>>> REPLACE

### L27 — Charts ChartService spec: board line superseded (#42)
<<<<<<< FIND
That gives "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡";
=======
That gives "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡" [superseded in cycle 13, bug #42: renderBoard builds `valueText = string.format(WORTH_FORMAT, tostring(bonus.Value))` with WORTH_FORMAT "Chest worth %s 🟡", so the board reads "🧰 Chest worth 150 🟡"; Script Modifications, "Cycle 13"];
>>>>>>> REPLACE

### L28 — Charts ChartService spec: ObjectText superseded (#42)
<<<<<<< FIND
("Chart chest · 150 🟡"), so the fixed value also shows in the prompt UI at phone size;
=======
("Chart chest · 150 🟡"), so the fixed value also shows in the prompt UI at phone size [superseded in cycle 13, bug #42: the ObjectText is the same `valueText`, "Chest worth 150 🟡". Never restore the "· 150 🟡" price shape];
>>>>>>> REPLACE

### L29 — M4 HudController edge case: R1 cross-reference
<<<<<<< FIND
(Risk Areas, "a kid far from the ship"). The ReturnButton still boards the kid.
=======
(Risk Areas, "a kid far from the isle"). The ReturnButton still boards the kid. From cycle 13 the guide also cues it there (R1). HudController is unchanged: while that cue shows, `_guideActive` keeps the finder hidden.
>>>>>>> REPLACE

### L30 — Progression Arc copy (#42)
<<<<<<< FIND
("🧰 Chart chest · 150 🟡"). The dig spot shows only
=======
("🧰 Chest worth 150 🟡"). The dig spot shows only
>>>>>>> REPLACE

### L31 — Build Order Charts step 1a (#41)
<<<<<<< FIND
       - add ChartGui with IsleLabel and ChestLabel (Text "");
=======
       - add ChartGui with IsleLabel and ChestLabel (Text ""). From cycle 13, ChestLabel is TextScaled false, TextSize 18, TextWrapped false (bug #41);
>>>>>>> REPLACE

### L32 — Build Order Charts step 3: renderer note historical
<<<<<<< FIND
     - **Cycle 12 as run: the renderer note.** Studio's renderer is asleep until Aiden restarts Studio (state.json `waiting_on_aiden` #28, `studio_ui`), so no play session or capture runs before that restart.
=======
     - **Cycle 12 as run: the renderer note (historical; #28 resolved 2026-09-29).** Studio's renderer was asleep (state.json `waiting_on_aiden` #28, `studio_ui`), so no play session or capture ran until it woke.
       - It woke without a Studio restart: Aiden turned his screen back on, and Studio painted at once.
       - The steps below record how cycle 12 ran. A later cycle runs step 3's runtime checks before the review, as written further down, behind the render gate (Build Order, "Post-Charts LOW batch (cycle 13)", step 4b).
>>>>>>> REPLACE

### L33 — Build Order Charts step 3: boot copy (#42)
<<<<<<< FIND
       - within 5 s, the board labels read "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡", and ChartPrompt.ObjectText reads "Chart chest · 150 🟡";
=======
       - within 5 s, the board labels read "🏝 Treasure Isle" and "🧰 Chest worth 150 🟡", and ChartPrompt.ObjectText reads "Chest worth 150 🟡" (cycle 13 copy, bug #42);
>>>>>>> REPLACE

### L34 — Build Order Charts step 5 (#40 doc sync)
<<<<<<< FIND
     - add a UITextSizeConstraint (MinTextSize 14) to Glyph, as cycle 10 did for BeaconGlyph. The audit's NO BACKDROP OR STROKE flag on ChartBeacon.Glyph is expected and accepted: the X gets its UIStroke at run time, and the map glyph shows plain. Never set TextStroke*; list the flag under VERIFICATION with this reason;
=======
     - (as built, cycle 12, bug #40) Glyph is TextScaled false with TextSize 48, and has no UITextSizeConstraint: a TextScaled label changed off-screen never lays out. The audit's NO BACKDROP OR STROKE flag on ChartBeacon.Glyph is expected and accepted: the X gets its UIStroke at run time, and the map glyph shows plain. Never set TextStroke*; list the flag under VERIFICATION with this reason;
>>>>>>> REPLACE

### L35 — Build Order Charts step 6 Test 5 (#40 doc sync)
<<<<<<< FIND
       - Glyph's Edit TextColor3 is #FFFFFF, and its UIStroke is Enabled false in Edit (ChartController turns it on for the X);
=======
       - Glyph's Edit TextColor3 is #FFFFFF, and its UIStroke is Enabled false in Edit (ChartController turns it on for the X);
       - Glyph is TextScaled false with TextSize 48, and has no UITextSizeConstraint; GlyphStroke is 3 px (bug #40). A run-time check reads `Glyph.TextBounds`, never TextScaled (the Beacon snippet's `bounds=`);
>>>>>>> REPLACE

### L36 — Build Order Charts Test 8 copy (#42)
<<<<<<< FIND
Within 5 s, the board labels and ChartPrompt.ObjectText ("Chart chest · 150 🟡") are written.
=======
Within 5 s, the board labels and ChartPrompt.ObjectText ("Chest worth 150 🟡" from cycle 13; "Chart chest · 150 🟡" before) are written.
>>>>>>> REPLACE

### L37 — Build Order Charts step 7a: renderer note historical
<<<<<<< FIND
       - Cycle 12 as run: this C-series also carries step 3's pre-review C1-C6 (step 3, the renderer note). C1-C6 run once, here, after Aiden's Studio restart.
=======
       - Cycle 12 as run (historical): this C-series also carried step 3's pre-review C1-C6 (step 3, the renderer note). C1-C6 ran once, here, after the renderer woke. #28 was resolved by a screen wake, not a Studio restart.
>>>>>>> REPLACE

### L38 — Build Order: Post-Charts LOW batch (cycle 13)
<<<<<<< FIND
- **M5 "Open Sea"** (B-sized):
=======
- **Post-Charts LOW batch (cycle 13, C-HYBRID; 0 parts, 0 new scripts, 0 remotes, no schema change)**
  - The Studio MCP is used on the HOLD FAST session, studio c87ff585-7e00-4d85-a79e-58f6e67942be. It is Team Create, and it is also the Private stage place at v147.
  - The L-drills below (L0-L11) are this cycle's series; each proves one folded item. `P` is the seed `{"tutorialComplete":true,"fightComplete":true}` (Treasure Part A). `S` is the Charts seed (Charts walkthrough, Drills). `hull` is `workspace.Ships["Ship_<UserId>"].HullRoot`.
  - **The render gate** (every play session in this batch: 4b, 7a and call 3):
    - Before start_stop_play, start the display hold (T-Interactive/STUDIO.md, Open risks: SetThreadExecutionState) and bring Studio's window to the front.
    - Before the first read, run the Render snippet (Client; PLAY-TEST WALKTHROUGH, Guide checks, "Render check first"). Expect RenderStepped > 0 per second.
    - Run it again in the same round as every `bounds=` read and every capture.
    - With RenderStepped 0, a `bounds=0x0` or a white capture is VOID (a test-environment note), never a HIGH. Bring Studio to the front once and read again. If it stays 0, skip only the render-dependent reads (`bounds=`, captures), and record a `studio_ui` ask for Aiden in the report.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **L0, the start state** (`execute_luau`, Edit, read-only):
```lua
local SS = game:GetService("ServerStorage")
local n, bad = 0, 0
for _, root in { workspace:FindFirstChild("Map"), SS } do
	if root then
		for _, d in root:GetDescendants() do
			if d:IsA("ProximityPrompt") then
				n += 1
				if d.KeyboardKeyCode ~= Enum.KeyCode.E or d.Exclusivity ~= Enum.ProximityPromptExclusivity.OnePerButton then bad += 1 end
			end
		end
	end
end
local parts = 0
for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then parts += 1 end end
local l = workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel
local g = game:GetService("StarterGui").ChartBeacon.Glyph
local stroke = g:FindFirstChild("GlyphStroke")
local dev = 0
for _, k in { "DevSeedJson", "DevDataMode", "DevStoreTag", "DevDayOffset" } do if SS:GetAttribute(k) ~= nil then dev += 1 end end
return string.format("parts=%d prompts=%d notEOnePerButton=%d | chest scaled=%s wrapped=%s size=%d text=%q | glyph scaled=%s size=%d constraint=%s stroke=%s | dev=%d helpers=%s",
	parts, n, bad, tostring(l.TextScaled), tostring(l.TextWrapped), l.TextSize, l.Text,
	tostring(g.TextScaled), g.TextSize, tostring(g:FindFirstChildOfClass("UITextSizeConstraint") ~= nil),
	if stroke then tostring(stroke.Thickness) else "-", dev, tostring(SS:FindFirstChild("AgentHelpers") ~= nil))
```
       - Expect `parts=221 prompts=24 notEOnePerButton=0 | chest scaled=true wrapped=true size=8 text="" | glyph scaled=false size=48 constraint=false stroke=3 | dev=0 helpers=false`.
         - The review read of 2026-09-29 counted 24 prompts: 12 in Workspace.Map and 12 in ServerStorage (Ashore 1, Bail 1, Bank 1, Board 5, Cannon 4, Chart 1, Climb 2, Dig 4, Helm 1, Repair 1, Shipwright 2, Stow 1).
         - Also expect 38 scripts and Remotes 7.
     - b. `git diff --stat 720c09b -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing: mirror 12b (111cfb2) changed only the manifest's `at` timestamp. For each of the seven touched scripts (the six changed, plus ChartController), `#Source` in Studio equals the byte length of its mirror file (GuideRules: 34,114 bytes).
     - c. Headroom baselines. Compile each with loadstring plus N extra top-level locals, as in cycle 8:
       - GuideView: +9 compiles, +10 fails "Out of local registers";
       - HudController: +37 compiles, +38 fails;
       - ShipwrightController: +88 compiles;
       - ShipVisuals: +104 compiles.
       - Record what you measure. A lower figure is a note for the scripter, not a stop.
     - d. `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56.
     - e. **L1's bite proof, before any change** (Edit). Use unparented clones of the LIVE, pre-change Shared.GuideRules, with clones of Config.Balance and Config.Content beside them, as the check block does. Run the M2 checks with L47's 11 cycle-13 rows.
       - Expect exactly 7 failures: `treasure 29`, `treasure 30`, `treasure 32`, `treasure 33`, `treasure 34`, `treasure 35` and `treasure 38` (#36-1, #36-2, #36-4, #36-5, R1a, R1b, R1e). No other row fails.
       - Rows 31 (#36-3), 36 (R1c), 37 (R1d) and 39 (R1f) already pass.
       - Destroy the clones afterwards.
  - Steps 1 and 2 run in parallel; neither depends on the other.
  1. **world-builder** (Edit): three property writes on `Workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel`, in this order: `TextScaled = false`, `TextSize = 18`, `TextWrapped = false`.
     - Nothing else changes: Text stays "", and Position, Size, Font and TextColor3 stay as they are.
     - The report reads `TOTAL PART COUNT: 221 / 250`, with every tag count unchanged.
     - Verify:
       - L0 now reads `chest scaled=false wrapped=false size=18 text=""`;
       - `TextService:GetTextSize("🧰 Chest worth 150 🟡", 18, Enum.Font.GothamBold, Vector2.new(1000, 100))` reads at most 180 wide (the survey measured 172x18).
  2. **luau-scripter**, in this order (Script Modifications, "Cycle 13"): Balance → GuideRules → GuideView → ChartService → ShipwrightController → ShipVisuals → ChartController (comment). Verify:
     - **L1, the pure guide proof** (Edit, against unparented clones of the edited Shared.GuideRules with Config.Balance and Config.Content beside them).
       - The M2 checks (Fight walkthrough, with the 11 cycle-13 rows) and the GuideRules check both return `0 failed`, and GuideRules.validate() is empty.
       - Missing-key check: take a GuideRules clone whose sibling Config.Balance clone has the line `IsleNearStuds = 400,` removed from its Source (string.gsub on the clone's Source; Balance is frozen, so the key cannot be removed at run time). Its validate() names `Balance.Guide.IsleNearStuds is missing`.
       - Step 0e has already proved that the rows bite (7 failures on the pre-change code).
     - GuideView compiles with loadstring plus 9 extra top-level locals (still 191). GuideRules, ChartService, ShipwrightController and ShipVisuals compile, with the local counts in Script Modifications.
     - `stylua --check` (gamemaster/stylua.toml) is clean on the six changed scripts and ChartController.
     - script_grep:
       - `Chest worth` appears exactly twice, both in ChartService (`WORTH_FORMAT` and the renderBoard comment), and in no other script;
       - `VALUE_SEPARATOR` and `VALUE_SUFFIX` appear nowhere in ChartService. CargoService keeps its own (CargoService.luau:49, :322; byte-identical);
       - `PipCorner` appears in ShipVisuals;
       - `hideShipwrightPrompts` and `restoreShipwrightPrompts` appear twice each (definition and call);
       - `nearIsle` appears in GuideRules and GuideView;
       - `wait(`, `spawn(`, `loadstring` and `TODO` have no new hits.
     - Every byte-identical script in Script Modifications matches its mirror length, PlayerSchema above all.
     - The kid-safety greps show 0 hits outside comments.
     - The scripter starts no play session.
  3. **Game Master:** mirror and mirror-gate (pre-review). Expect PASS, no S0-S3 and no F1 finding, and `git diff --stat 720c09b -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing. Pass the reviewer `schema-guard: clean against v2 36631f4f719c5d56; PlayerSchema byte-identical`.
  4. **luau-reviewer.** Focus:
     - **GuideRules:**
       - the two #36 blocks match the cycle-11 r2 proposal, except the R1 ordering, which is intentional and pinned by rows R1e/R1f;
       - `nearIsle == false`, never `not nearIsle`, so nil stays near;
       - 0 new top-level locals;
       - the V1 comment reword;
       - every one of the 28 existing treasure rows unchanged;
       - the accepted #36 residual (a carrier whose ship is out of stow range is cued to it; Risk Areas). Judge it, but do not fix it this cycle.
     - **GuideView:** exactly one added statement (two lines as StyLua wraps it, plus its comment) inside buildSnapshot's treasure branch; `root` is non-nil there; 191/200.
     - **ChartService:** the string only. `%s` with `tostring(bonus.Value)`, and both writes (ChestLabel, ObjectText) still share `valueText`.
     - **ShipwrightController:**
       - hide and restore are client-local;
       - every close path runs closePanel;
       - the restore gives back only what the panel hid;
       - no server script or HudController filter writes a ShipwrightPrompt's Enabled.
     - **ShipVisuals:** the UICorner is parented before the pip; the loop bound is unchanged.
     - **Kid safety:** "worth" copy with no urgency, odds or reveal; no TextBox; no new glyph.
  4b. **Game Master: session S, and captures for the ui-designer** (after the reviewer's PASS).
     - Install the helpers and verify that `ServerStorage.AgentHelpers` holds both modules. In Edit, set `DevSeedJson` to `S`, with `<today>` computed in the same call.
     - Pass the render gate, start play on the Memory store, run the Render snippet, then arm the Fight recorder. The round budget is about 48.
     - **L3a (#40, #43), the map glyph.**
       - Once the Chart snippet reads `data=Ready state=Open`, aim at the Board from HarborSpawn with the Camera yaw snippet (world-target variant, target (10, 8, 222)).
       - Then run the Render snippet and the Beacon snippet in the same round. Pass: `beacon=true`, `glyph=` the map glyph, a non-zero `bounds=` (44x48 in cycle 12), and `action=(hidden)`. The take prompt's reach is 8 and the spawn is 14 away.
       - With RenderStepped > 0, `bounds=0x0` is HIGH (#40 is back). With RenderStepped 0 the read is void.
     - **L2 (#41, #42), the board.** Run `AgentControl.teleport("<name>", Vector3.new(6, 7.5, 222))`, then the yaw variant toward (10, 8, 222), and wait 1 s.
       - Server: the Chart snippet's `board=` reads `🏝 Treasure Isle / 🧰 Chest worth 150 🟡`, and `workspace.Map.HarborCove.ChartBoard.Board.ChartPrompt.ObjectText == "Chest worth 150 🟡"`.
       - Client:
```lua
local l = workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel
return string.format("text=%s bounds=%.0fx%.0f scaled=%s wrapped=%s size=%d", l.Text, l.TextBounds.X, l.TextBounds.Y,
	tostring(l.TextScaled), tostring(l.TextWrapped), l.TextSize)
```
         Pass: `text=🧰 Chest worth 150 🟡`, `bounds` X at most 180 and Y = 18 (one line; 36 would be two), `scaled=false wrapped=false size=18`.
       - The Beacon snippet reads `action=🗺 Take map` (or the step-0a take text).
       - Capture `c13-board-zoom.png`: the whole line, with 🟡 on line 1. Capture `c13-board-prompt.png`: the engine prompt, "Chest worth 150 🟡" above "🗺 Take map". If screen_capture misses the prompt, retry once, then use `T-Interactive/tools/capture-studio.ps1` (PrintWindow).
       - A string miss is MEDIUM for the luau-scripter. Y = 36 (with RenderStepped > 0) is LOW for the world-builder.
     - **L5 (#31), the Shipwright.** Run `AgentControl.teleport("<name>", Vector3.new(-52, 5, 290))`. On the Client, InputHoldBegin/End on `Workspace.Map.HarborCove.HarbormasterHut.Counter.ShipwrightPrompt`. Within 2 s run this read on the Client, and the same snippet on the Server (it prints no `open=` there):
```lua
local out = {}
for _, d in workspace.Map:GetDescendants() do
	if d:IsA("ProximityPrompt") and d.Name == "ShipwrightPrompt" then table.insert(out, d.Parent.Name .. "=" .. tostring(d.Enabled)) end
end
table.sort(out)
local lp = game:GetService("Players").LocalPlayer
local gui = lp and lp:FindFirstChild("PlayerGui")
local sw = gui and gui:FindFirstChild("ShipwrightGui")
return (if sw then "open=" .. tostring(sw.Enabled) .. " | " else "") .. table.concat(out, " ")
```
       - Pass:
         - Client `open=true | Counter=false Plinth=false`: every streamed-in ShipwrightPrompt reads false;
         - Server `Counter=true Plinth=true`;
         - capture `c13-shipwright-open.png`, with no "[E] 🎨 Shipwright" billboard at the panel's left edge.
       - Click `PlayerGui.ShipwrightGui.Panel.SlotTabs.CloseButton`. Within 1 s the Client reads `open=false | Counter=true Plinth=true`, and ActionButton reads "🎨 Shipwright" again at the Counter.
       - Open it once more, then run `AgentControl.resetCharacter("<name>")`. After the respawn, the Client reads `Counter=true` (the CharacterRemoving path).
       - A prompt left disabled after a close is MEDIUM for the luau-scripter (a kid could lose the Shipwright for the session).
     - **The map, and the sail.**
       - Run `AgentControl.teleport("<name>", Vector3.new(6, 7.5, 222))` and trigger ChartPrompt (Client, as C3): `state=Held`.
       - Board, raise the anchor, set `SailNotch` 1, and sail with the steering chunk (`MODE = "isle"`). Call it again on any result that starts with "timeout", up to 240 s. Anchor: `moored=Isle`.
       - Record each isle call's result as #39 evidence (fixed in cycle 12).
     - **L3b (#40), the X.** At the anchorage, run the yaw variant toward the Chart snippet's `mound=`, then the Render snippet and the Beacon snippet in the same round.
       - Pass: `beacon=true glyph=X` with a non-zero `bounds=` (29x48 in cycle 12), `color=ff3b6b` and `stroke=true`.
       - `0x0` with RenderStepped > 0 is HIGH; with RenderStepped 0 it is void.
     - **L4 (#44), C5b** as the Charts walkthrough now writes it: the pin answers `GetAttributeChangedSignal("MooredAt")` and is connected before the raise.
       - Pass: chunk 3 reads `seen=<UserId>@<rowSpot> moored=Isle anchor=false | now moored=Isle anchor=true`, the recorder logs `ChartAnchorFirst:nil`, and dev `claim` is 0.
       - A second `moored=` read is a LOW test-transport note, not a miss.
     - **L3c (#43), C7** as written. Pass: `action=(hidden)` (or a text that is not the dig text) at the wrong mound, plus C7's own pass line.
     - Stop play, and confirm that `get_studio_state` reads Edit. Clear `DevSeedJson`, confirm that no Dev attribute remains, run `scripts/Uninstall.luau`, and verify that AgentHelpers is gone.
  5. **ui-designer** (judgement only; no instance change):
     - `c13-board-zoom.png`: ChestLabel on one line with 🟡 on line 1, under IsleLabel's larger title;
     - `c13-board-prompt.png`: the "worth" copy reads as a value, not a price;
     - `c13-shipwright-open.png`: no Shipwright billboard behind the panel;
     - ShipVisuals' pip corner, by reading the code. The pips are a runtime BillboardGui that the MCP capture has not drawn, and L8 proves them by read.
     - A capture voided by the render gate is judged by its read (L2, L5) and noted as such.
     - Any visual fault goes back to the owner named in Script Modifications, never to an Edit edit.
  6. **roblox-playtester** (deltas from the Charts Build Order step 6):
     - **Test 1:** 38 scripts, Remotes 7, and no AgentHelpers, VoxelKit or Dev attribute.
     - **Test 2:** the six changed scripts are substantive, and ChartController differs only on line 3.
     - **Test 5:**
       - ChestLabel is TextScaled false, TextSize 18, TextWrapped false, Text "" in Edit;
       - Glyph is TextScaled false, TextSize 48, with no UITextSizeConstraint and GlyphStroke 3 px;
       - no TextBox.
     - **Test 6:**
       - `Guide.IsleNearStuds = 400` (by Source text), and `"IsleNearStuds"` is in REQUIRED_GUIDE_KEYS;
       - the GuideRules check and the M2 checks return `0 failed`, with 39 treasure rows;
       - L0's `notEOnePerButton=0`.
     - **Test 7:** Workspace 221, the kid-safety greps, and mirror-gate PASS with no S2, S3 or F1.
     - **Test 8:**
       - a clean boot. Within 5 s the board reads "🏝 Treasure Isle" / "🧰 Chest worth 150 🟡", and ChartPrompt.ObjectText reads "Chest worth 150 🟡";
       - on the Server, `PhysicsService:CollisionGroupsAreCollidable("AiShips", g)` is false for g = Ships, Characters and LocalCharacter. This is the #29 proof (Main.server.luau:58-61).
  7. **Walkthrough.**
     - a. **Game Master: session P.** Install the helpers, set `DevSeedJson = P` in Edit, pass the render gate, start play on the Memory store, run the Render snippet, and arm the Fight recorder. The round budget is about 48.
       - **L6 (#32), the ladder.** The character is on the pier and the ship is anchored at Berth1.
         - Arm the ladder observer (Server variant, the Game Master's; Charts walkthrough, "Call 3, cycle 13"). Expect `armed 2`.
         - Climb A1: `AgentControl.teleport("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-15, 0, 0)))`. Wait 2 s (`InWater=true`). On the Client, `InputHoldBegin` on `Workspace.Ships.Ship_<UserId>.LadderPort.ClimbPrompt`, wait 0.5 s, then `InputHoldEnd`.
         - Climb A2: `AgentControl.teleport("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-35, 0, 0)))`, then `AgentControl.moveTo("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-13, 0, 0)), 15)`, then the same hold. This is the cycle-11 precondition.
         - After each climb, within 2 s, read:
           - `AboardShipId`;
           - `ServerStorage:GetAttribute("C13ClimbLog")`;
           - get_console_output for `BoardingService: ClimbPrompt refused`;
           - on a refusal, the root's distance to the ladder and `root.Y − HullRoot.Y` (Server), and the same distance on the Client.
         - Pass: 2 of 2 board (AboardShipId set within 2 s), and each log shows `holdBegan` and `triggered` for your name. Record `holdEnded` and its order, but do not grade them.
         - Classify any refusal:
           - a `refused (<gate>)` line is a server gate: MEDIUM for the luau-scripter;
           - `triggered` with no line is a new bug (something moved the character);
           - hold events with no `triggered`, or no server events at all, mean the engine or the input dropped it (step 8 rule).
       - **L7 (R1, #36), the isle.** Run Treasure Part A steps 2-5 as the Game Master: board, sail with `MODE = "isle"`, anchor (`moored=Isle tStep=3`), and go ashore.
         - a. Navigate to Tier3 at (−380, 9, −760), at least 60 studs from the hull and about 130 from the mooring point.
           - Pass: Client `ShipHud.ReturnButton.Visible = true`, and `ShipHud.GuideLayer:GetAttribute("GuideCue")` is not "Button:ReturnButton". It reads "Wait", or "Button:ActionButton" if a chest prompt is in reach. On the isle, the rescue is never cued.
           - If ReturnButton is not visible there, move 20 studs further north (−Z, away from the hull) to (−380, 9, −780), and read again. ChestSpawn4 at z −790 stays 10 studs away there, outside PickupPrompt's reach of 8. Without a visible ReturnButton the read is void, not a pass.
         - b. `AgentControl.resetCharacter("<name>")`. The kid respawns at HarborSpawn. Within 3 s of `ReturnButton.Visible = true`, GuideCue reads "Button:ReturnButton", and the Treasure snippet reads `tStep=3 moored=Isle`.
         - c. Click `ShipHud.ReturnButton`. Within 3 s, `aboard=Ship_<UserId>` and GuideCue "World:HoldHatch".
         - d. #36 non-regression on the real path. The away-from-isle cases are proven by rows 29-33. Run Treasure Part A steps 5-7: go ashore and pick up a chest.
           - Within 2 s of `carrying=true`, on land, GuideCue reads "World:IsleLanding" (the rewritten rule-6 branch).
           - At the jetty head (−378.5, 7.5, −680), GuideCue reads "Button:ActionButton" and ActionButton reads "⚓ Board". Click it: `aboard=Ship_<UserId> carrying=true`.
         - A miss in a, b or d is MEDIUM for the luau-scripter. A miss in b alone first gets a re-read of GuideView's added statement.
       - Stop play, confirm Edit, clear `DevSeedJson`, and uninstall the helpers.
     - b. **computer-player call 3: the M1 + Fight regression**, unseeded, on the Memory store.
       - Before the call, the Game Master installs the helpers again (`node scripts/build-install.mjs`, run through `execute_luau`, Edit) and verifies that `ServerStorage.AgentHelpers` holds both modules.
       - Pass the Charts walkthrough's "Call 3, cycle 13" block verbatim. It carries the render gate, L8 (#30 pips), L9 (#33 bail reads), L10 (#46 LeaveHelm log), L11 (#45), and the client ladder log for #32.
       - Round budget 134, wall clock 90 min. A miss of a step's pass line is a HIGH finding, as in cycle 12.
       - After the call reports `PLAY SESSION STOPPED: yes`, the Game Master confirms Edit (`get_studio_state`) and runs `scripts/Uninstall.luau`.
       - The quality gate needs `Level completed: yes` from this call.
     - c. **Treasure Part A** (M4) runs only if L1 or L7 misses. **Charts Part A** runs only if L2, L3 or L4 misses.
  8. **Game Master:**
     - **Pre-flight additions:** no AgentHelpers; no DevSeedJson, DevDataMode, DevStoreTag or DevDayOffset; mirror-gate reports no S2 or S3.
     - **Buglist:**
       - To FIXED:
         - #36 (L1 rows 29-33, L7d);
         - R1 has no buglist row. Record it as a new FIXED line: `- [x] R1 (cycle-11 U residual): the guide cues the ReturnButton after a reset ashore at steps 3-4 — fixed cycle 13 (L1 R1a-R1f, L7)`;
         - #41 and #42 (L2);
         - #43 (L3);
         - #40 stays on its existing FIXED line; append "doc sync cycle 13 (L3)";
         - #44 (L4);
         - #31 (L5);
         - #30 (L8);
         - #45 (L11);
         - #33, "engine exclusivity, documented; step 9.3 three-way read" (L9).
           - It closes on the doc change even when L9 reports "not reached". Record which read call 3 saw, and BailPrompt.Enabled if a "Patch hole" read happened.
           - Only a "Bail water" click whose `water` does not drop reopens it (MEDIUM, luau-scripter);
         - #38 and #39, "fixed cycle 12" (P50-P52, and cycle-12 Charts Part A).
       - Closed as accepted, with the reason (Risk Areas): #28 and #29.
       - #32 (now LOW):
         - if L6 and call 3 board every climb, close it as "not reproduced across <N> climbs with diagnostics (cycle 12: 4; cycle 13: L6 2 + call 3 <k>), the observer armed; a refused line reopens it", with N counted from the reports;
         - if a refusal shows hold events with no `triggered`, close it as a harness artifact ONLY when all three hold:
           - that climb came right after an AgentControl teleport or moveTo;
           - every client-moved climb in call 3 boarded;
           - the refusal's recorded server and client root distances to the ladder differ by more than 1 stud.
           - Then route this KNOWN GOTCHA to luau-notes: "after AgentControl.teleport or moveTo moves a swimmer, a ProximityPrompt hold can be dropped before Triggered; reach prompt stand points by client movement". Otherwise keep #32 open as LOW, with the log;
         - a `refused (<gate>)` line reopens it as MEDIUM for the luau-scripter.
       - #46:
         - 0 misses in call 3: keep it open one more regression;
         - a transport-class miss (no `in`, or `in` with no `down`): close it as an MCP click artifact, and the Controls retry rule stands;
         - an `activated` miss: a next_planned row for the luau-scripter, "a Studio-only refusal warn in HelmService.onHelmCommand".
     - **next_planned:**
       - drop these rows whole: the "Guide follow-ups (roblox-architect -> luau-scripter): a cue back to the ship after a character reset ashore …; bugs #36-#38." row, the "Doc sync (architect, cycle 12 follow-ups)" row, the "World LOW batch: ChartGui ChestLabel on one line (#41 …)" row, and the "Guide cycle for #36 and the cycle-11 U residual R1." row;
       - in the "Tooling: fix the steering chunk's isle/home coast between calls (#39); make the padded …" row, drop the clause "fix the steering chunk's isle/home coast between calls (#39); ". The rest of the row stays;
       - rewrite the "Bugs #32 (ClimbPrompt diagnostics) and #35 (the patch stand point); vfx …" row as "Bug #32 (ClimbPrompt; the cycle-13 close rule); vfx (Phase 2): a client bob for floating loot.", or drop "Bug #32 …;" if #32 closed;
       - add "M5: AI patrol avoidance (bug #29): patrol steers off any ship within Ai.KeepAwayStuds, twin-tested for respawn rate before merge.";
       - add "Guide: cue DropButton for a carrier whose ship is beyond Cargo.MaxStowFromPickupStuds of the pickup (a GuideButtons DropButton row, a snapshot stowReachable field, and a Ui_Notify on CargoService Stow check 9); cycle 13 #36 residual.".
     - **decisions.md:**
       - the "worth" copy (#42);
       - R1's rescue cue and `Guide.IsleNearStuds` 400;
       - #36's carrier rule and its accepted residual;
       - Patch before Bail by engine exclusivity (#33);
       - #28 and #29 accepted;
       - the #32 and #46 close rules;
       - the render gate for every play session.
     - **ROLLBACK line:** "git revert <cycle-13 commit>; in Studio (Edit) set HarborCove.ChartBoard.Board.ChartGui.ChestLabel TextScaled true, TextWrapped true, TextSize 8 (3 property writes), and re-sync the 7 touched scripts from the reverted mirror. No data step: no schema, saved-field or Content change. Restoring the stage version v147 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5 "Open Sea"** (B-sized):
>>>>>>> REPLACE

### L39 — Part Budget: cycle 13 slice
<<<<<<< FIND
**Charts slice (cycle 12):**
=======
**Post-Charts LOW batch slice (cycle 13):**
- **Workspace in Edit:** 221 BaseParts, unchanged. The only world change is three ChestLabel property writes. The world-builder reports `TOTAL PART COUNT: 221 / 250`.
- **ServerStorage and runtime:** unchanged. The pip UICorners are GUI (0 parts), and the rescue cue adds no part.
- The 2,800 total and the 246 reserve hold.

**Charts slice (cycle 12):**
>>>>>>> REPLACE

### L40 — PLAY-TEST WALKTHROUGH: cycle 13 header
<<<<<<< FIND
**Cycle 12 (Charts).** The quality gate runs "Charts walkthrough (cycle 12)" at the end of this section, in the order given by Build Order "Charts (cycle 12)" step 7:
=======
**Cycle 13 (Post-Charts LOW batch).** No walkthrough is new. The quality gate runs only what the batch touches, in the order Build Order "Post-Charts LOW batch (cycle 13)" gives. Every play session passes its render gate first.
- the Game Master's L-drills: L0 and L1's bite proof in Edit (step 0), L1 (step 2), session S (L2-L5, with C5b and C7 as now written) and session P (L6, L7);
- computer-player call 3, the unseeded M1 + Fight regression, with the Charts walkthrough's "Call 3, cycle 13" block (L8-L11 and the client ladder log).
Treasure Part A runs again only if L1 or L7 misses, and Charts Part A only if L2, L3 or L4 misses.

**Cycle 12 (Charts).** The quality gate runs "Charts walkthrough (cycle 12)" at the end of this section, in the order given by Build Order "Charts (cycle 12)" step 7:
>>>>>>> REPLACE

### L41 — M1 Controls: LeaveHelmButton retry rule (#46)
<<<<<<< FIND
- **Rescue:** `ShipHud.ReturnButton`.
=======
- **Rescue:** `ShipHud.ReturnButton`.
- **LeaveHelmButton** (bug #46, cycle 12):
  - After each click, read `AtHelm` within 1 s. If it still reads true, click once more, and note it under Issues with the time since the last helm command. This is a transport retry, not a bug.
  - With the cycle-13 LeaveHelm log armed, also copy its entries since the click.
  - In cycle 12, call 3 saw 2 of 4 first clicks ignored; the second click always worked.
>>>>>>> REPLACE

### L42 — Steering chunk Modes list (re-nested; #39 behaviour)
<<<<<<< FIND
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes.
    - `MODE = "isle"` and `MODE = "home"` (M4 Part A steps 3 and 9) steer at `Landing.IsleMoorPoint` and `Landing.HarborMoorPoint`, whose NextGate* CourseService publishes (CompassTarget "Isle" or "Home"). Like spar, they stop within `Landing.ArriveStuds` (40) of the point, and return "isle reached" or "home reached" with the TreasureStep.
      - Within `Sparring.RadiusStuds * 0.4` (60 studs) of `Sparring.Center` it presses RudderCenter, then SailDown until `SailNotch == 0`, then waits until `Speed < 1` (10 s at most).
      - It then returns "spar reached" with dist and FightStep.
      - It no longer returns at `FightStep >= 2` (cycle 9 delta). That fires at the 150-stud edge, and the AnchorButton click 10-25 s later came 120-300 studs further on, possibly outside the 300-stud zone.
=======
    - `MODE = "spar"` (M2 step 1): steers at the practice buoy, whose NextGate* CourseService publishes while the fight runs.
      - [cycle 13] From FightComplete, CourseService aims NextGate* at the treasure chain (CompassTarget "Isle"). Spar mode then takes the buoy's bearing from the hull's own frame instead, so a re-staged loss drill can sail back (cycle 9 and cycle 12's call 3 could not).
      - Within `Sparring.RadiusStuds * 0.4` (60 studs) of `Sparring.Center` it presses RudderCenter, then SailDown until `SailNotch == 0`, then waits until `Speed < 1` (10 s at most).
      - It then returns "spar reached" with dist and FightStep.
      - It no longer returns at `FightStep >= 2` (cycle 9 delta). That fires at the 150-stud edge, and the AnchorButton click 10-25 s later came 120-300 studs further on, possibly outside the 300-stud zone.
    - `MODE = "isle"` and `MODE = "home"` (M4 and Charts Part A, steps 3 and 9) steer at `Landing.IsleMoorPoint` and `Landing.HarborMoorPoint`, whose NextGate* CourseService publishes (CompassTarget "Isle" or "Home"). Like spar, they stop within `Landing.ArriveStuds` (40) of the point, and return "isle reached" or "home reached" with the TreasureStep.
      - On a 45 s timeout they centre the rudder, furl, and return "timeout (furled; call again)". The next call raises the sail to half and goes on (bug #39, fixed cycle 12). Cycle 12's Charts Part A took 2 isle calls and 3 home calls with no overshoot; Part B session 1 took 2 isle calls.
>>>>>>> REPLACE

### L43 — Steering chunk: spar bearing after FightComplete (tooling)
<<<<<<< FIND
		local rel = ship:GetAttribute("NextGateRelDeg") or 0
		if MODE == "aim" and math.abs(rel) <= 5 then
=======
		local rel = ship:GetAttribute("NextGateRelDeg") or 0
		if MODE == "spar" and lp:GetAttribute("FightComplete") == true then -- [cycle 13] NextGate* now leads the treasure chain; aim at the buoy from the hull frame (bow -Z, +X starboard, ShipMath's sign)
			local l = hull.CFrame:PointToObjectSpace(Balance.Sparring.Center)
			rel = math.deg(math.atan2(l.X, -l.Z))
		end
		if MODE == "aim" and math.abs(rel) <= 5 then
>>>>>>> REPLACE

### L44 — M1 step 6: early course finish
<<<<<<< FIND
   - The ship then runs unattended at 12 studs/s on Gate2's centre line for 40-70 s, clear of every buoy; the finish flags do not collide. It may cross Gate2 with you aboard, so `CourseGate` may read 2 by step 7.
=======
   - The ship then runs unattended at 12 studs/s on Gate2's centre line for 40-70 s, clear of every buoy; the finish flags do not collide. It may cross Gate2 with you aboard, so `CourseGate` may read 2 by step 7.
     - At an agent's 10-25 s round trip, it can run on through Gate3 and the FinishGate. `CourseComplete` may then already be true at TutorialStep 5 (cycles 11 and 12, call 3), because CourseService does not wait for TutorialStep.
     - It may then run into a cove arm and stop (`Speed` 0 with the sail set; Hazards).
     - The deck walk credits TutorialStep 6 only under way. If `Speed < 8`, go back to the helm, run the steering chunk with `MODE = "aim"`, and walk again (cycle 11).
>>>>>>> REPLACE

### L45 — M1 step 9: TutorialStep 9 on an early course, and the permanent #32 read
<<<<<<< FIND
   - Expect `AboardShipId` set and `TutorialStep=8`.
=======
   - Expect `AboardShipId` set and `TutorialStep=8`. If `CourseComplete` already read true (step 6's note), expect `TutorialStep=9` instead: the climb completes steps 8 and 9 in one tick (cycles 11 and 12, call 3). That is not a miss.
   - After each climb attempt, read get_console_output (bug #32; from cycle 12's call-3 block). In a run that armed a ladder log, also read it: `ShipHud:GetAttribute("C13ClimbLog")` (Client) in call 3, or `ServerStorage:GetAttribute("C13ClimbLog")` (Server) in the Game Master's L6.
     - An accepted climb adds no `BoardingService: ClimbPrompt refused` line.
     - A refused one adds exactly one line, `BoardingService: ClimbPrompt refused (<gate>) for <name>`: copy it into Issues.
     - A refusal with no line means the prompt never triggered on the server.
>>>>>>> REPLACE

### L46 — M1 step 10: course already complete
<<<<<<< FIND
    - Expect `CourseGate` to reach 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
=======
    - Expect `CourseGate` to reach 4, and `CourseComplete=true` while `AtHelm=true`. Also expect `TutorialComplete=true` and `TutorialStep=9`.
    - If `CourseComplete` already read true before this step (step 6's note), the climb in step 9 takes TutorialStep from 7 to 9 at once, and step 10 is already met.
      - Skip the steering: take the helm, read the Proof snippet, and go on.
      - The Fight's step 1 then starts from rest: raise the anchor, set `SailNotch` 1, and run the spar chunk (its "Only if … Speed below 1" branch).
>>>>>>> REPLACE

### L47 — M2 checks: 11 cycle-13 rows
<<<<<<< FIND
	{ w({ treasureStep = 5, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HelmPedestal" }, -- empty-handed: unchanged
=======
	{ w({ treasureStep = 5, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HelmPedestal" }, -- empty-handed: unchanged
	-- [cycle 13, bug #36] a carrier off the ship away from the isle is guided aboard as anyone off the ship is (treasure rows 29-33)
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true }), "World:LadderPort" }, -- #36-1
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true }), "World:Gangplank" }, -- #36-2
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true, actionPrompt = "BoardPrompt" }), "Button:ActionButton" }, -- #36-3
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, actionPrompt = "BoardPrompt" }), "World:LadderPort" }, -- #36-4: a refused berth Board is never cued
	{ w({ treasureStep = 4, carrying = true, aboard = false, anchorDown = true }), "World:LadderPort" }, -- #36-5
	-- [cycle 13 R1] a reset ashore at steps 3-4: far from the isle the shown ReturnButton is cued; on the isle the beacons lead (treasure rows 34-39)
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = false }), "Button:ReturnButton" }, -- R1a
	{ w({ treasureStep = 4, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = false }), "Button:ReturnButton" }, -- R1b
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = true }), "Wait" }, -- R1c
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = false, nearIsle = false }), "Wait" }, -- R1d
	{ w({ aboard = false, inWater = true, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = false }), "Button:ReturnButton" }, -- R1e: rescue before a 900-stud swim
	{ w({ aboard = false, inWater = true, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true, nearIsle = true }), "World:LadderPort" }, -- R1f
>>>>>>> REPLACE

### L48 — Fight Controls: E is one per key (#33)
<<<<<<< FIND
- **E** triggers the nearest shown prompt: Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`. It mirrors the nearest shown prompt and holds for HoldDuration + Ui.ActionHoldPad.
=======
- **E** triggers the nearest shown prompt: Man cannon, Patch hole, Bail water. The same action is `ShipHud.ActionButton`. It mirrors the nearest shown prompt and holds for HoldDuration + Ui.ActionHoldPad.
  - [cycle 13, bug #33] Every E prompt has Exclusivity OnePerButton, so the engine shows one E prompt at a time and makes that choice itself (not by distance alone). ActionButton mirrors the prompt the engine shows. A prompt the engine hides never reaches HudController.
>>>>>>> REPLACE

### L49 — Fight Navigation: bail stand point facts (#33)
<<<<<<< FIND
  - **The bail stand point** is (0, 8, 3.5): 7.0 studs from the BailHatch and 8.2 from the nearest CannonSeat. The leg from a cannon stand point is straight. From a patch stand point, walk that slot's legs in reverse to its first leg point, then go straight to (0, 8, 3.5). The straight line from slots 1/4 crosses the fore cannon box (round 3).
=======
  - **The bail stand point** is (0, 8, 3.5): 6.96 studs from the BailHatch (reach 10) and 8.17 from both aft CannonSeats (reach 8). The leg from a cannon stand point is straight. From a patch stand point, walk that slot's legs in reverse to its first leg point, then go straight to (0, 8, 3.5). The straight line from slots 1/4 crosses the fore cannon box (round 3).
    - [cycle 13, bug #33] It is NOT outside every RepairPrompt. HoleSlot2 and HoleSlot5 (±10.2, 3, 4) are 11.42 studs away, inside RepairPrompt's reach of 12 (slots 1/3/4/6 are 19.2-20.1 away).
      - In cycles 10 and 12 the engine showed the RepairPrompt (about 11.1 studs) and not the BailPrompt (6.9-7.3), so ActionButton read "Patch hole".
      - There is no Patch > Bail rule in HudController. No deck point within reach of the BailHatch clears slots 2/5 and the aft seats with more than 0.5 stud of margin.
    - The Under-way walk ends a leg within 2 studs, so an arrival can also land inside an aft CannonSeat's reach. Cycle 12's call 3 stood at (1.29, 8.63, 3.27), 7.8 from CannonStarboard2's seat.
>>>>>>> REPLACE

### L50 — Fight step 4: PracticeGui capture note (#30)
<<<<<<< FIND
   - Take one screen_capture at dist 60..85. The PracticeGui label and pips must be readable (cycle 9 delta, pixel-sized).
=======
   - Take one screen_capture at dist 60..85. The PracticeGui label and pips must be readable (cycle 9 delta, pixel-sized).
     - The MCP screen_capture frame has not drawn BillboardGuis (cycle 12 Part A), and in cycle 12's call 3 its 3D viewport was white. If PracticeGui is not in the frame, write "capture missed"; that is not a failure.
     - [cycle 13, bug #30] Also run the Pip read (Client; Charts walkthrough, "Call 3, cycle 13"). It proves the pip corners by read.
>>>>>>> REPLACE

### L51 — Fight step 8: PracticeBack order (#45)
<<<<<<< FIND
   - Exactly one `PracticeBack` entry follows it. There is none before it, and none without a new ship (cycle 9 delta).
=======
   - Exactly one `PracticeBack` entry lies within 0.5 s of `added:Ai_1`, in either order, and there is none without a new ship (cycle 9 delta).
     - The Ui_Notify remote and the ship's replication reach the client on different channels, so their order is not fixed. Cycle 12's call 3 logged `PracticeBack:nil` 10 ms before `added:Ai_1` (bug #45).
>>>>>>> REPLACE

### L52 — Fight step 9.3: the three-way bail read (#33)
<<<<<<< FIND
   3. **Bail.** Water stays after a patch. While `water` > 0, walk to (0, 8, 3.5) (from a patch stand point, by that slot's legs in reverse; see Navigation), check that ActionButton reads "Bail water", and click it.
      - Expect `water` to drop by 0.1, floored at 0.
      - If the ship sinks before this step, report step 3 as not reached (not a failure) and go on to step 5's reads.
=======
   3. **Bail.** Water stays after a patch. While `water` > 0, walk to (0, 8, 3.5) (from a patch stand point, by that slot's legs in reverse; see Navigation). Read ActionButton, and act on what it reads (cycle 13, bug #33):
      - "Bail water": click it. Expect `water` to drop by 0.1, floored at 0.
      - "Patch hole": a slot-2 or slot-5 hole is open within RepairPrompt's reach (11.4 studs; Navigation). This is the engine's one-E-prompt choice, not a finding.
        - Click it: that patches the hole from here. Expect `holes` −1 and `HolePatched` in the log, and count it under step 2.
        - Then read again. Bail can be isolated only while `patches=` names no slot 2 or 5.
        - With `water` > 0, also read (Client) `Workspace.Ships.Ship_<UserId>.BailHatch.BailPrompt.Enabled`. True means the engine's one-per-key pick hid Bail. False means HudController's WhenLeaking filter hid it (the client's WaterLevel still read 0).
      - "Man cannon": the arrival landed inside an aft CannonSeat's reach (8.17 studs from the stand point, reach 8). Run ONE more Under-way walk leg to (0, 8, 3.5) and read again. If it still reads "Man cannon", report that read with the arrival position and go on to step 5's reads (not a failure).
      - Act on the Fight snippet within one round of each read, and do not stop to read source mid-drill. Cycle 12's call 3 lost the bail window that way.
      - If the ship sinks before a "Bail water" click, report step 3 as not reached (not a failure), say which of the three reads you saw, and go on to step 5's reads. Cycles 9-12 never reached it.
>>>>>>> REPLACE

### L53 — Treasure Part A step 3: timeout wording
<<<<<<< FIND
3. **Sail to the isle.** Run the steering chunk with `MODE = "isle"`, and again on "timeout", up to 240 s in all. Expect "isle reached", `tStep ≥ 2` and `range=Isle`.
=======
3. **Sail to the isle.** Run the steering chunk with `MODE = "isle"`. Call it again on any result that starts with "timeout", up to 240 s in all: the chunk furls on a timeout and raises the sail again on the next call (bug #39). Expect "isle reached", `tStep ≥ 2` and `range=Isle`.
>>>>>>> REPLACE

### L54 — Treasure Part A step 9: timeout wording
<<<<<<< FIND
   - Expect `compass=Home`. Run the steering chunk with `MODE = "home"`, and again on timeout, up to 240 s. Expect "home reached".
=======
   - Expect `compass=Home`. Run the steering chunk with `MODE = "home"`, calling it again on any result that starts with "timeout", up to 240 s. Expect "home reached".
>>>>>>> REPLACE

### L55 — Treasure Part A step 10: ShipwrightReady timing anchor
<<<<<<< FIND
    - Within 7 s of the bank (the 4 s delay, one TutorialService tick, replication, and the read): Client `ShipwrightBeacon.Enabled = true`. Read the Log for `toast:The Shipwright is open! 🎨` at `Shipwright.ReadyToastDelaySeconds` ± 0.5 s after TreasureComplete.
=======
    - Within 7 s of the bank (the 4 s delay, one TutorialService tick, replication, and the read): Client `ShipwrightBeacon.Enabled = true`.
      - Read the Log for `ShipwrightReady:nil` (and `toast:The Shipwright is open! 🎨`) at `Shipwright.ReadyToastDelaySeconds` ± 0.5 s after the `TreasureStep:7` entry.
      - The recorder does not log TreasureComplete. TutorialService sets `TreasureStep = 7` and `TreasureComplete = true` in the same tick (TutorialService:309-312).
>>>>>>> REPLACE

### L56 — Beacon snippet: bounds= and action=(hidden) (#40, #43)
<<<<<<< FIND
return string.format("beacon=%s glyph=%s color=%s stroke=%s points=%d pointPos=%s adornee=%s maxDist=%s | take=%s | digs=%s | data=%s state=%s spot=%s | action=%s",
	tostring(b and b.Enabled), if g then g.Text else "-", if g then g.TextColor3:ToHex() else "-", tostring(s and s.Enabled),
	#points, v(pt and pt.Position), tostring(b ~= nil and pt ~= nil and b.Adornee == pt), tostring(b and b.MaxDistance),
	tostring(take and take.Enabled), table.concat(digs, " "),
	tostring(lp:GetAttribute("DataState")), tostring(lp:GetAttribute("ChartState")), tostring(lp:GetAttribute("ChartSpot")),
	if action then action.Text else "-")
=======
return string.format("beacon=%s glyph=%s bounds=%s color=%s stroke=%s points=%d pointPos=%s adornee=%s maxDist=%s | take=%s | digs=%s | data=%s state=%s spot=%s | action=%s",
	tostring(b and b.Enabled), if g then g.Text else "-", if g then string.format("%.0fx%.0f", g.TextBounds.X, g.TextBounds.Y) else "-",
	if g then g.TextColor3:ToHex() else "-", tostring(s and s.Enabled),
	#points, v(pt and pt.Position), tostring(b ~= nil and pt ~= nil and b.Adornee == pt), tostring(b and b.MaxDistance),
	tostring(take and take.Enabled), table.concat(digs, " "),
	tostring(lp:GetAttribute("DataState")), tostring(lp:GetAttribute("ChartState")), tostring(lp:GetAttribute("ChartSpot")),
	if action == nil then "-" elseif action.Visible then action.Text else "(hidden)") -- [cycle 13, bug #43] HudController keeps the last Text on hide
>>>>>>> REPLACE

### L57 — Beacon snippet notes (#40, #43)
<<<<<<< FIND
- ChartController writes Glyph.Text only in the Open and Held states. In any other state, while `beacon=false`, `glyph=` keeps the last text, so judge a hidden beacon by `beacon=` alone.
=======
- ChartController writes Glyph.Text only in the Open and Held states. In any other state, while `beacon=false`, `glyph=` keeps the last text, so judge a hidden beacon by `beacon=` alone.
- `bounds=` is `Glyph.TextBounds` (cycle 13; bug #40's check).
  - While `beacon=true` and the beacon is on screen, a drawn glyph reads non-zero: cycle 12 read `44x48` for 🗺 and `29x48` for the X at TextSize 48 (drills 7a).
  - `0x0` while `beacon=true`, on screen, and with RenderStepped > 0 in the same round (the Render snippet) is #40's signature (a label that never laid out), and a HIGH finding. With RenderStepped 0 the read is void, because a sleeping renderer lays out nothing.
  - Judge a beacon by `bounds=`, never by `glyph=` alone.
- `action=` prints ActionButton.Text only while the button is Visible, and `(hidden)` otherwise (cycle 13, bug #43).
  - HudController keeps the last Text when it hides the button (`refreshActionButton`).
  - That is how a hidden button read a stale "⛏ Dig" in cycle 12 (drill C7, and Part A step 8).
>>>>>>> REPLACE

### L58 — Charts Controls: E is one per key (#33, #43)
<<<<<<< FIND
- **E** triggers the nearest shown prompt: "<map glyph> Take map" (tap),
=======
- **E** triggers the prompt the engine shows (one E prompt at a time, Exclusivity OnePerButton; cycle 13, bug #33). Read `ShipHud.ActionButton.Visible` before its Text: a hidden button keeps its last Text (bug #43). The prompts: "<map glyph> Take map" (tap),
>>>>>>> REPLACE

### L59 — Charts Drills: renderer note historical
<<<<<<< FIND
  - Cycle 12 as run: the renderer slept until Aiden's Studio restart (state.json `waiting_on_aiden` #28), so step 3's C1-C6 run once, inside step 7a's C-series (Build Order step 3, the renderer note).
=======
  - Cycle 12 as run (historical): the renderer slept until #28 was resolved (by a screen wake, not a Studio restart; state.json `waiting_on_aiden` #28), so step 3's C1-C6 ran once, inside step 7a's C-series (Build Order step 3, the renderer note). From cycle 13, every session passes the render gate first (Build Order, "Post-Charts LOW batch (cycle 13)").
>>>>>>> REPLACE

### L60 — C1 board copy (#42)
<<<<<<< FIND
  - the board reads `🏝 Treasure Isle / 🧰 Chart chest · 150 🟡`;
=======
  - the board reads `🏝 Treasure Isle / 🧰 Chest worth 150 🟡` (cycle 13, bug #42);
>>>>>>> REPLACE

### L61 — C1 ObjectText copy (#42)
<<<<<<< FIND
  - Client `ChartBoard.Board.ChartPrompt.ObjectText == "Chart chest · 150 🟡"`;
=======
  - Client `ChartBoard.Board.ChartPrompt.ObjectText == "Chest worth 150 🟡"`;
>>>>>>> REPLACE

### L62 — C2 bounds read (#40)
<<<<<<< FIND
the Beacon snippet also reads `color=ffffff`, `stroke=false`
=======
the Beacon snippet also reads a non-zero `bounds=` once the board is on screen and RenderStepped > 0 (44x48 for 🗺 in cycle 12; bug #40), `color=ffffff`, `stroke=false`
>>>>>>> REPLACE

### L63 — C3 bounds read (#40)
<<<<<<< FIND
  - The Beacon snippet reads `beacon=true glyph=X color=ff3b6b stroke=true`.
=======
  - The Beacon snippet reads `beacon=true glyph=X color=ff3b6b stroke=true`. Record `bounds=`. It must be non-zero whenever the X is on screen and RenderStepped > 0 (29x48 in cycle 12; `0x0` is bug #40). Session S's L3b reads it at the isle.
>>>>>>> REPLACE

### L64 — C5b chunk 1: services (#44)
<<<<<<< FIND
       local SS = game:GetService("ServerStorage")
       local RunService = game:GetService("RunService")
       local CS = game:GetService("CollectionService")
=======
       local SS = game:GetService("ServerStorage")
       local CS = game:GetService("CollectionService")
>>>>>>> REPLACE

### L65 — C5b chunk 1: the pin on MooredAt's change signal (#44)
<<<<<<< FIND
       ship:SetAttribute("AnchorDown", false) -- the raise, as landingOf reads it; ShipController's own state keeps the hull held
       local pin
       pin = RunService.Heartbeat:Connect(function()
       	if SS:GetAttribute("DrillDigArm") ~= nonce or ship.Parent == nil then
       		pin:Disconnect()
       		return
       	end
       	if ship:GetAttribute("MooredAt") ~= "Isle" then
       		ship:SetAttribute("MooredAt", "Isle") -- the stale cache: BoardingService writes "" at 10 Hz, and this puts "Isle" back
       	end
       end)
       task.delay(20, function() -- a safety lower if chunk 3 never runs
       	if SS:GetAttribute("DrillDigArm") == nonce then
       		SS:SetAttribute("DrillDigArm", nil)
       		ship:SetAttribute("AnchorDown", true)
       	end
       end)
=======
       local pin
       pin = ship:GetAttributeChangedSignal("MooredAt"):Connect(function() -- [cycle 13, bug #44] was a Heartbeat pin, which lost to BoardingService's own Heartbeat write
       	if SS:GetAttribute("DrillDigArm") ~= nonce or ship.Parent == nil then
       		pin:Disconnect()
       		return
       	end
       	if ship:GetAttribute("MooredAt") ~= "Isle" then
       		ship:SetAttribute("MooredAt", "Isle") -- the stale cache: BoardingService's 10 Hz write of "" is undone on that write itself, before any prompt handler runs
       	end
       end)
       ship:SetAttribute("AnchorDown", false) -- the raise, as landingOf reads it; ShipController's own state keeps the hull held. The pin is already connected, so the first "" write is caught
       task.delay(20, function() -- a safety lower if chunk 3 never runs; it always ends the pin
       	pin:Disconnect()
       	if SS:GetAttribute("DrillDigArm") == nonce then
       		SS:SetAttribute("DrillDigArm", nil)
       		ship:SetAttribute("AnchorDown", true)
       	end
       end)
>>>>>>> REPLACE

### L66 — C5b chunk 3 comment (#44)
<<<<<<< FIND
       SS:SetAttribute("DrillDigArm", nil) -- disarms a Once that never fired; the pin ends on the next Heartbeat
=======
       SS:SetAttribute("DrillDigArm", nil) -- disarms a Once that never fired; the pin ends at its next MooredAt change, or at chunk 1's 20 s safety
>>>>>>> REPLACE

### L67 — C5b retry rule (#44)
<<<<<<< FIND
  - If `seen=` shows an empty `moored=`, the trigger landed in the one frame before the pin undid BoardingService's write. The refusal is still right, but it proves nothing about freshness. Retry once from chunk 1. A second such read is a LOW test-transport note, not a miss.
=======
  - If `seen=` shows an empty `moored=`, the pin did not undo BoardingService's write before the trigger. The refusal is still right, but it proves nothing about freshness. Retry once from chunk 1. A second such read is a LOW test-transport note, not a miss.
    - Cycle 12 ran a Heartbeat pin, and 2 of 2 reads were `moored=`: BoardingService's 10 Hz Heartbeat write landed after the pin's (bug #44; gamemaster-drills-7a.md, finding 2).
    - From cycle 13 the pin answers `GetAttributeChangedSignal("MooredAt")`, so it restores "Isle" on the write itself: inline under Immediate signals, or at the end of BoardingService's Heartbeat callback under Deferred. Either way that happens before the prompt's Triggered handlers run.
>>>>>>> REPLACE

### L68 — C7 action read (#43)
<<<<<<< FIND
    - `action=` is not the dig text, so there is no flash of another spot's "⛏ Dig".
=======
    - `action=` reads `(hidden)` or a text that is not the dig text, so there is no flash of another spot's "⛏ Dig". Cycle 12 read the stale hidden text (bug #43).
>>>>>>> REPLACE

### L69 — Charts Part A step 1 board copy (#42)
<<<<<<< FIND
   - The snippet's `board=` reads "🏝 Treasure Isle / 🧰 Chart chest · 150 🟡".
=======
   - The snippet's `board=` reads "🏝 Treasure Isle / 🧰 Chest worth 150 🟡" (cycle 13, bug #42).
>>>>>>> REPLACE

### L70 — Charts Part A step 1 ObjectText copy (#42)
<<<<<<< FIND
and `ChartPrompt.ObjectText` reads "Chart chest · 150 🟡". Click ActionButton.
=======
and `ChartPrompt.ObjectText` reads "Chest worth 150 🟡". Click ActionButton.
>>>>>>> REPLACE

### L71 — Charts Part A step 8 (#43)
<<<<<<< FIND
   - Client: that spot's DigPrompt.Enabled = false, and ActionButton.Text is not the dig text.
=======
   - Client: that spot's DigPrompt.Enabled = false. ActionButton.Visible is false, or, if it is visible, its Text is not the dig text.
     - HudController keeps the last Text on a hidden button, so judge a hidden button by Visible alone (bug #43). Cycle 12 read Visible=false with a stale "⛏ Dig".
>>>>>>> REPLACE

### L72 — Call 3, cycle 13 block (render gate, L8-L11, #32 client log)
<<<<<<< FIND
- Round budget 123 (121, plus the two reads above).
=======
- Round budget 123 (121, plus the two reads above).

**Call 3, cycle 13 (Post-Charts LOW batch)** (unseeded, Memory store). It runs as the cycle-12 call 3 above, with every read above and the walkthrough's cycle-13 lines:
- M1 steps 6, 9 and 10;
- the LeaveHelmButton rule under Controls;
- Fight steps 4, 8 and 9.3.

It adds the following:
- **Render check first** (Guide checks, "Render check first"): run the Render snippet before the first read and again before L8's Pip read. With RenderStepped 0, L8 and every capture read `capture missed` (a test-environment note), not LOW.
- **Arm two client logs** right after M1 step 1's reads. Like the Fight recorder, they are designed transports: connections that write one client-only attribute and change nothing in the game. Report their use.
  - The LeaveHelm log (Client; bug #46):
```lua
local lp = game:GetService("Players").LocalPlayer
local hud = lp:WaitForChild("PlayerGui"):WaitForChild("ShipHud")
local panel = hud:WaitForChild("HelmPanel")
local button = panel:WaitForChild("LeaveHelmButton")
local UIS = game:GetService("UserInputService")
local log = {}
local function add(s)
	table.insert(log, string.format("%s@%.2f", s, os.clock()))
	if #log > 60 then table.remove(log, 1) end
	hud:SetAttribute("C13LeaveLog", table.concat(log, ";"))
end
if _G.C13Leave then for _, c in _G.C13Leave do c:Disconnect() end end
_G.C13Leave = {
	UIS.InputBegan:Connect(function(input, gameProcessed)
		if panel.Visible and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			add("in(gp=" .. tostring(gameProcessed) .. ")")
		end
	end),
	button.MouseButton1Down:Connect(function() add("down") end),
	button.Activated:Connect(function() add("activated") end),
	lp:GetAttributeChangedSignal("AtHelm"):Connect(function() add("AtHelm=" .. tostring(lp:GetAttribute("AtHelm"))) end),
}
return "armed"
```
  - The ladder log, CLIENT variant (the computer-player's, in call 3; bug #32). Expect `armed 2`. Re-arm it after a sink respawn if a later climb needs it, because the ship is replaced.
```lua
local lp = game:GetService("Players").LocalPlayer
local hud = lp:WaitForChild("PlayerGui"):WaitForChild("ShipHud")
local ship = workspace:WaitForChild("Ships"):FindFirstChild("Ship_" .. lp.UserId)
if ship == nil then return "no ship" end
local log = {}
local function add(s)
	table.insert(log, string.format("%s@%.2f", s, os.clock()))
	if #log > 40 then table.remove(log, 1) end
	hud:SetAttribute("C13ClimbLog", table.concat(log, ";"))
end
if _G.C13Climb then for _, c in _G.C13Climb do c:Disconnect() end end
_G.C13Climb = {}
local armed = 0
for _, side in { "LadderPort", "LadderStarboard" } do
	local ladder = ship:FindFirstChild(side)
	local prompt = ladder and ladder:FindFirstChild("ClimbPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then
		armed += 1
		table.insert(_G.C13Climb, prompt.PromptButtonHoldBegan:Connect(function() add(side .. ":holdBegan") end))
		table.insert(_G.C13Climb, prompt.PromptButtonHoldEnded:Connect(function() add(side .. ":holdEnded") end))
		table.insert(_G.C13Climb, prompt.Triggered:Connect(function() add(side .. ":triggered") end))
	end
end
return "armed " .. armed
```
  - The ladder observer, SERVER variant: the Game Master's only, in session P's L6. The computer-player never runs it (computer-player.md rule 4). Expect `armed 2`:
```lua
local SS = game:GetService("ServerStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local ship = workspace.Ships:FindFirstChild("Ship_" .. p.UserId)
if ship == nil then return "no ship" end
local log = {}
local function add(s)
	table.insert(log, string.format("%s@%.2f", s, os.clock()))
	if #log > 40 then table.remove(log, 1) end
	SS:SetAttribute("C13ClimbLog", table.concat(log, ";"))
end
if _G.C13ClimbServer then for _, c in _G.C13ClimbServer do c:Disconnect() end end
_G.C13ClimbServer = {}
local armed = 0
for _, side in { "LadderPort", "LadderStarboard" } do
	local ladder = ship:FindFirstChild(side)
	local prompt = ladder and ladder:FindFirstChild("ClimbPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then
		armed += 1
		table.insert(_G.C13ClimbServer, prompt.PromptButtonHoldBegan:Connect(function(pl) add(side .. ":holdBegan:" .. pl.Name) end))
		table.insert(_G.C13ClimbServer, prompt.PromptButtonHoldEnded:Connect(function(pl) add(side .. ":holdEnded:" .. pl.Name) end))
		table.insert(_G.C13ClimbServer, prompt.Triggered:Connect(function(pl) add(side .. ":triggered:" .. pl.Name) end))
	end
end
return "armed " .. armed
```
- **L10 (#46): every LeaveHelmButton click.** This covers M1 steps 6 and 8, Fight step 3, and any other click.
  - Read `AtHelm` within 1 s, and `ShipHud:GetAttribute("C13LeaveLog")`.
  - On a miss (AtHelm still true after 1 s), copy the log's entries since the click, then click once more (Controls).
  - Classify each miss:
    - no `in`: the MCP injection was lost;
    - `in` with no `down`: the press never reached the button (hit-test or transport);
    - `down` with no `activated`: the press did not complete;
    - `activated` with no `AtHelm=false` within 1 s: the command or HelmService.
  - 0 misses is evidence too.
- **M1 step 9 (#32):** after each climb, besides the console read, read `ShipHud:GetAttribute("C13ClimbLog")` (Client).
  - A boarded climb shows `holdBegan` and `triggered`. Record `holdEnded` and its order, but do not grade them.
  - Classify a refusal (AboardShipId still empty 2 s after a full hold) from the client log and the console, and record the root's distance to the ladder:
    - client `triggered` plus a `refused (<gate>)` line: a server gate (MEDIUM, luau-scripter);
    - client `triggered`, no line, not aboard: either the server never ran the handler, or it boarded you and something moved the character;
    - hold events with no client `triggered`, or no events at all: the input was dropped.
- **L8 (#30), Fight step 4:** the Pip read (Client), at dist 60..85, after the Render snippet:
```lua
local ai = workspace.Ships:FindFirstChild("Ai_1")
local pips = ai and ai:FindFirstChild("PlankPips", true)
local out = {}
if pips then
	for _, c in pips:GetChildren() do
		if c:IsA("Frame") then
			local k = c:FindFirstChildOfClass("UICorner")
			table.insert(out, c.Name .. "=" .. (if k then string.format("%d/%s", k.CornerRadius.Offset, k.Name) else "none"))
		end
	end
end
table.sort(out)
return if pips then table.concat(out, " ") else "no PlankPips (not streamed or not built)"
```
  - Expect `Pip1=4/PipCorner Pip2=4/PipCorner Pip3=4/PipCorner`. Any `none` is a LOW finding for the luau-scripter. The read does not depend on frames, so RenderStepped 0 voids only the capture.
- **L11 (#45), Fight step 8:** exactly one `PracticeBack` within 0.5 s of `added:Ai_1`, in either order.
- **L9 (#33), Fight step 9.3:**
  - report which of the three ActionButton reads you saw, and BailPrompt.Enabled with `water` on each "Patch hole" read;
  - neither "Patch hole" nor a repeated "Man cannon" at the bail point is a failure.
- Round budget 134 (123, plus render checks 2, arming 2, LeaveHelm reads 3, ladder log 1, the Pip read 1, bail reads 2). Wall clock 90 min. Going over the budget with every step completed is a note, not a failure.
>>>>>>> REPLACE

### L73 — Risk Areas: R1 fixed
<<<<<<< FIND
- **LOW [M4]: a kid far from the ship during steps 3-4 (cycle 11 U, not fixed).** A character reset while ashore on the isle respawns the kid at HarborSpawn. The ship stays moored at the isle.
  - Rule 6 then gives Wait. HudController hides the ship finder at step 3 and, from cycle 11 V, at step 4 with no chest in hand or on the rack. It keys on `MooredAt == "Isle"`, not on where the kid stands.
  - Nobody is stuck: the ReturnButton shows (the kid is farther than `Boarding.ReturnMinDistance` from the ship) and boards the kid. The guide cannot cue it, though, because `returnShown` can also be true ashore on the isle, where the ReturnButton would skip the chest.
  - A fix needs a "character near the isle" snapshot field (in `_treasure.update`, with no new GuideView local) and the same test in refreshMarker. It goes to next_planned.
=======
- **LOW [M4, fixed cycle 13 (R1)]: a kid far from the isle during steps 3-4.** A character reset while ashore on the isle respawns the kid at HarborSpawn, 942 studs from `Landing.IsleMoorPoint`. The ship stays moored at the isle.
  - GuideView's `nearIsle` (flat distance ≤ `Guide.IsleNearStuds`, 400) lets rule 6 cue the shown ReturnButton there. On the isle (farthest edge 201) the beacons still lead, so the rescue never skips the chest.
  - HudController's finder rule is unchanged. While the cue shows, `_guideActive` hides the finder, which keeps the one-cue rule.
  - Residual, accepted: a kid who swims more than 400 studs from the mooring point at steps 3-4 is also cued to the ReturnButton, which boards them. The ship is the goal either way.
  - Proof: rows R1a-R1f and L7.
>>>>>>> REPLACE

### L74 — Risk Areas: cycle 13 rows
<<<<<<< FIND
- **LOW [M5, from cycle 12]: charts on more isles.** `Isles` rows gain moor points, and the dig's landing check becomes per isle. IsleNorth and IsleEast need their own mounds, and the chart chest becomes stealable cargo with no pickupPos.
=======
- **LOW [M5, from cycle 12]: charts on more isles.** `Isles` rows gain moor points, and the dig's landing check becomes per isle. IsleNorth and IsleEast need their own mounds, and the chart chest becomes stealable cargo with no pickupPos.
- **LOW [M4, accepted cycle 13]: a carrier whose ship is out of stow range (#36 residual).**
  - Off the ship and away from the isle, rule 6 now guides a carrier to its ship, where it gave Wait before. If that ship is beyond `Cargo.MaxStowFromPickupStuds` (250, flat from the pickup), CargoService Stow check 9 refuses with no message. The ReturnButton stays hidden while carrying, and DropButton ends the carry.
  - It is reachable only by a long swim with a chest:
    - a reset ends the carry (CargoService placeOnDeath);
    - a ship at the isle cannot be attacked, because AiShipService's isValidTarget needs it anchored inside Sparring;
    - so the case needs a carrier far from the isle, or a ship left in the sparring zone that sinks while its owner is ashore on the isle.
  - Fix in next_planned: a GuideButtons `DropButton` row, a snapshot `stowReachable` field, and a Ui_Notify on a check-9 refusal.
- **LOW [M2, accepted cycle 13]: Patch outranks Bail (bug #33).**
  - Every prompt shares E with Exclusivity OnePerButton, so the engine shows one E prompt and ActionButton mirrors it. At the bail point a slot-2/5 patch in reach (11.42 of 12) often wins.
  - Patching first is the right order, because open holes keep refilling the hold. A kid who wants Bail steps aft toward the BailHatch.
  - Rejected:
    - a HudController priority rule: a hidden prompt never reaches it, and the button would disagree with E;
    - AlwaysShow on Bail or Repair: E would drive two prompts;
    - moving the stand point or cutting RepairPrompt to 11: 0.3-0.5 stud margins.
- **LOW [M2, accepted cycle 13]: the practice ship can sail through a hull (bug #29).** AiShips collide with no ship or character, so an overlap is visual only: no damage, no shove, and DeckFollow ignores AiShips.
  - When: about 1 fight in 20 (review twin 4.2-5.5%). It happens when you anchor on or next to its patrol leg and it is already within about 90 studs as the approach starts. At 12 studs/s with a 42-stud turn radius it cannot turn away in time.
  - Patrol also steers by waypoints only, so it passes through any ship it is not duelling.
  - Rejected:
    - KeepAwayStuds braking in patrol: the twin cut overlaps to 1-2%, but stalled 4-21% of approaches into the 90 s respawn;
    - holding the approach within 90 studs: untested, and it changes step 2's 100 s bound.
  - Revisit at M5, where patrol meets many ships (next_planned).
  - Proof that it stays cosmetic: the cycle-13 Test 8 reads `PhysicsService:CollisionGroupsAreCollidable("AiShips", g)` as false for Ships, Characters and LocalCharacter (Main.server.luau:58-61).
- **LOW [M1, accepted cycle 13]: a pale-yellow slab at step 6 (bug #28).** GuideTrail paints yellow only at the route's target end (GuideTrail.luau:1437, ColorSteps 6), so the slab is not a chevron near the feet.
  - NearCameraStuds (9) is the wrong lever: 11-12 would hide the goal-end chevron and lower the clear count that gates the edge arrow.
  - It is cosmetic, at step 6 only, and has not been read since cycle 8. `Guide.Trail.NearCameraStuds` stays 9.
- **LOW [cycle 13]: ladder climb refusals (bug #32).**
  - Cycles 10-11 saw 6 of 7 climbs refused, all right after a server-driven AgentControl move. Cycle 12 saw 4 of 4 board after client movement.
  - BoardingService warns (Studio only) at each of its 8 refusal gates. ReturnButton rescues a stuck swimmer after `Boarding.ReturnInWaterSeconds`, or beyond `ReturnMinDistance`.
  - L6 and call 3 decide it by the Build Order step-8 rule. An "artifact" close needs the three conditions there, because a lagging real kid could show the same signature.
- **LOW [cycle 13]: LeaveHelmButton ignored a first click (bug #46).** No cause was found in code. The Controls retry rule keeps it from costing rounds, and the L10 log classifies each miss.
- **LOW [cycle 13]: ShipwrightPrompt hiding is client-local (#31).** A ShipwrightPrompt that streams in while the panel is open shows its billboard until the next open. That is rare: walking beyond `Shipwright.MaxDistance` closes the panel.
- **LOW [cycle 13]: the board line drops "Chart" (#42).** "🧰 Chest worth 150 🟡" fits 180 px at 18 px; "🧰 Chart chest worth 150 🟡" does not. The board is itself the chart, IsleLabel names the isle, and Content's DisplayName and the toast still say "chart chest".
- **LOW [cycle 13]: a sleeping renderer reads like #40.** TextBounds 0x0 and white captures also come from a monitor that is off or a Studio window behind others. Every cycle-13 session therefore passes the render gate, and a `bounds=0x0` counts only with RenderStepped > 0 in the same round.
- **LOW [cycle 13]: local headroom.** GuideView stays at 191/200: R1 adds one statement and no local. HudController is untouched (+37). ShipwrightController 112 → 115, ShipVisuals 96 → 97, ChartService 81 → 80, all far from the limit.
>>>>>>> REPLACE

### L75 — Mobile Checklist: copy and cycle 13
<<<<<<< FIND
  - The chest's name and value show on the board and in the take prompt's ObjectText ("Chart chest · 150 🟡"), which stays readable on a phone.
  - Workspace holds 221 parts in Edit, and 1,280 at the four-berth peak.
=======
  - The chest's value shows on the board and in the take prompt's ObjectText ("Chest worth 150 🟡" from cycle 13), which stays readable on a phone.
  - Workspace holds 221 parts in Edit, and 1,280 at the four-berth peak.

- [x] Post-Charts LOW batch (cycle 13):
  - No button is added. The R1 rescue cue points at the existing ReturnButton, a touch target of 0.13 of screen height.
  - The board line fits one line at 18 px, and the Shipwright panel no longer has an engine billboard behind it.
  - Workspace holds 221 parts in Edit.
>>>>>>> REPLACE

### L76 — WAITING ON AIDEN: cycle 13
<<<<<<< FIND
- None (cycle 12, Charts). Nothing in Charts is paid,
=======
- None (cycle 13, Post-Charts LOW batch). Nothing in the batch is paid, priced, random or tradeable. It spends nothing, and it needs no universe and no Studio menu action: the ChestLabel writes are MCP Edit property writes. The "worth" copy (#42) is the architect's call, not a gate. Staging uses the existing Path B flow (Aiden's Alt+P, as for v147). A render gate that stays at 0 would add a `studio_ui` ask at run time.

Cycle 12 (Charts) raised none either. Nothing in Charts is paid,
>>>>>>> REPLACE

=== DECISION SUMMARY ===
- #36: FOLD. luau-scripter, GuideRules. The cycle-11 r2 blocks were re-proved on the live code, plus the V1 reword. Proof: rows #36-1 to #36-5 (29-33) and L7d.
- R1 (cycle-11 U residual): FOLD. luau-scripter: GuideRules, one GuideView statement, and Balance `Guide.IsleNearStuds` 400. The rescue cue sits before the ladder, in resolveOffShip's order. 0 new GuideView locals (191/200). Proof: R1a-R1f and L7a-c.
- #41: FOLD. world-builder. ChestLabel TextScaled false, TextSize 18, TextWrapped false, in that order. Proof: L2.
- #42: FOLD. luau-scripter, ChartService. The copy becomes "Chest worth 150 🟡", so it never has a price shape. `%s` with `tostring` replaces the draft's `%d`, which raises an error on a fractional value. 14 architecture copy sites are synced, including the superseded cycle-12 spec lines (L27, L28). Proof: L2. The copy is the architect's decision, not a gate.
- #40 (doc sync): FOLD. architect. UI Brief, Build Order steps 5 and 6 (Test 5), and the Beacon snippet's `bounds=`, graded only with RenderStepped > 0. Proof: L3.
- #43: FOLD. architect (doc). `action=(hidden)` in the snippet, C7, Part A step 8 and the Charts E line. HudController is untouched, to avoid the TextScaled trap. Proof: L3.
- #44: FOLD. architect (doc). The C5b pin answers GetAttributeChangedSignal("MooredAt") and connects before the raise. Proof: L4.
- #45: FOLD. architect (doc). One PracticeBack within 0.5 s of added:Ai_1, in either order. Proof: L11.
- #33: FOLD as doc, ACCEPT the behaviour. architect. Engine OnePerButton exclusivity; a three-way read at step 9.3 with one capped retry, plus BailPrompt.Enabled; an explicit close condition; a Risk row. Proof: L9.
- #31: FOLD. luau-scripter, ShipwrightController. Client-local hide and restore of the ShipwrightPrompts, with a unique three-line closePanel anchor. +3 locals (112 → 115). Proof: L5.
- #30: FOLD. luau-scripter, ShipVisuals. A 4 px `PipCorner` per pip. +1 local (96 → 97). Proof: L8.
- #32: DEFER the close. Game Master. Downgraded to LOW. The server observer runs in L6 (Game Master); call 3 uses a client ladder log. The close rule counts real climbs and needs three conditions for an "artifact" close.
- #46: DEFER (diagnostic). Game Master. No cause in code; the Controls retry rule plus the L10 client log. It is closed or routed by the miss classification.
- #38: ACCEPT as fixed. Game Master (buglist and next_planned). The doc fix landed in cycle 12.
- #39: ACCEPT as fixed. Game Master. The cycle-12 furl-and-re-raise was proven in Charts Part A. The chunk docs are re-nested (L42), and the next_planned clause is removed.
- #28: ACCEPT (close). architect. The slab is the target-end yellow band, NearCameraStuds is the wrong lever, and it is cosmetic. Risk row.
- #29: ACCEPT (close). architect. Visual only, proven by the new Test 8 collision-group read. Risk row; M5 avoidance goes to next_planned.
- #35 in next_planned: ACCEPT as fixed (cycle 12). The Game Master rewrites the row.
- Walkthrough and tooling drift (M1 steps 6, 9 and 10; steering Modes; spar bearing; Treasure Part A wording; renderer notes; PracticeGui capture note; ChartController comment): FOLD. architect (doc), plus a luau-scripter comment line.
- Treasure and Charts Part A re-runs: DEFER. They run only if L1/L7 (treasure) or L2/L3/L4 (charts) miss.
- Verifier findings folded as written: 1 (LocalPlayer guard), 2 (north, −Z, (−380, 9, −780)), 3 (helpers around call 3), 4, 19 and 26 (7-row bite set, row labels, bite proof moved to step 0e), 5 (Balance Source gsub), 6, 22 and 29 (prompts=24), 7 (five finds), 8 and 36 (step 4b), 9 (Test 8 AiShips read), 10 (drop the #39 clause), 11 (the #40 line and the new R1 FIXED line), 13 (full AgentControl calls), 15 and 28 (grep counts), 16 and 27 (exclude the manifest), 17 (the review's measured local counts), 18 (StyLua forms plus `stylua --check`), 21 (closePanel anchor), 23 (TutorialStep 9 at step 9), 24 (client ladder log in call 3; the server observer is the Game Master's only), 25 (the render gate), 30 (#32 close counting and conditions), 31 (holdEnded recorded, not graded), 32 (L7d relabelled, plus the IsleLanding read), 33 (one capped "Man cannon" retry), 34 (#33 close condition), 35 and 12/20 (superseded spec lines; the Charts E line).
- Verifier finding 14: FOLD, with corrected reachability. The "sink or respawn while ashore carrying" path does not exist as stated:
  - CargoService.placeOnDeath ends every carry on death or reset;
  - AiShipService.isValidTarget targets only ships anchored inside Sparring, so a ship moored at the isle cannot sink.
  - The residual needs a long swim with a chest, or a ship left in the sparring zone. It is recorded in "Decided against", a Risk row, the L14 Scripts Detail note, the reviewer focus and next_planned (DropButton cue). A code fix needs a Content row, which the batch forbids.
- Survey proposals not taken:
  - rewording "nearest shown prompt" at the other sites (1760, 5958, 10157, 10165, 10358, 10516). They stay accurate, because HudController picks the nearest among the shown prompts. The Fight and Charts E lines carry the one-per-key explanation.
  - IsleLabel fixed-size: its Text never changes.
  - NearCameraStuds 11 (#28).

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE