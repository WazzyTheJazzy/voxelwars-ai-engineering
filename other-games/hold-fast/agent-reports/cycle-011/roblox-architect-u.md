=== CYCLE 11 U PATCHES ===

### U1 — resolveTreasure rule 2b: a lost precondition is guided as the step that restores it (luau-scripter-b ISSUES #1)
<<<<<<< FIND
2. Wait when there is no ship, no character, or the ship is Sinking.
=======
2. Wait when there is no ship, no character, or the ship is Sinking.
  2b. **A lost precondition (cycle 11 U1; luau-scripter-b ISSUES #1).** Before rule 3, with `noChest` = not carrying and `cargoCount < 1`:
     - Stow with `noChest` (the chest was dropped, or floated after a death) is resolved as Chest;
     - then Chest with `noChest` while `mooredAt ~= "Isle"` (the anchor was raised, the ship sailed off, or it respawned at its berth) is resolved as Isle. HelmPrompt serves (rule 3). The helm gives anchor and sail prep, then AnchorToggle in range (rule 4). Aboard, the cue is World:HelmPedestal (rule 5), and off the ship it is `resolveOffShip(s)` (rule 6). So "👣 Go ashore" is never cued in the harbor at step 3, and the helm never answers LeaveHelm for a ship anchored away from the isle;
     - only the cue changes. TreasureStep never regresses, and GuideFlow keeps the step's own Guide. resolveTreasureAtHelm is unchanged: after 2b, Chest reaches rule 4 only while moored at the isle (a carrier cannot hold the helm), and Stow reaches it only with a chest;
     - CourseService's CompassTarget uses the same test (U2), so a Wait at the helm always has the compass arrow. The M2 checks carry the U3 rows and a loop check: at the helm in steps 3-4, LeaveHelm shows only while moored at the isle.
>>>>>>> REPLACE

### U2 — CourseService: steps 3-4 without a chest point back at the isle
<<<<<<< FIND
TreasureComplete is not true and TreasureStep is 1 or 2 → `laneExitPoint(ship, position) or Landing.IsleMoorPoint`, target "Isle";
=======
TreasureComplete is not true, and either TreasureStep is 1 or 2, or [cycle 11 U2] TreasureStep is 3 or 4 while the owner is not `Carrying`, the ship's `CargoCount < 1` and its `MooredAt ~= "Isle"` (GuideRules rule 2b's test) → `laneExitPoint(ship, position) or Landing.IsleMoorPoint`, target "Isle". A kid whose ship left the isle before a chest was aboard is pointed back there (up the berth lane first after a berth respawn). Moored at the isle, step 3 points nowhere, as before;
>>>>>>> REPLACE

### U3 — The M2 checks gain the treasure rows and the loop check (GuideRules U1)
<<<<<<< FIND
for i, c in { { 20, 0, 0, 0, "AimRight" }, { -20, 0, 0, 0, "AimLeft" }, { 20, 0, -24, 0 }, { 5, 10, 0, 0, "AimUp" },
=======
-- [M4, cycle 11 U3] Treasure steps 3-4 after a lost precondition (GuideRules rule 2b). W is a step-3 snapshot with no chest
-- in hand or on the rack, and the ship anchored away from any landing.
local W = { fight = false, fightComplete = true, treasure = true, treasureStep = 3, treasureComplete = false, carrying = false,
	mooredAt = "", landingInRange = "", cargoCount = 0, bankable = false }
local function w(t) local c = s(W) for k, v in t do c[k] = v end return c end
for i, c in {
	{ w({ atHelm = true, anchorDown = true }), "Button:AnchorButton" }, -- the #1 loop: was LeaveHelm
	{ w({ anchorDown = true }), "World:HelmPedestal" },
	{ w({ atHelm = true, anchorDown = true, raising = true, sailNotch = 0 }), "Button:SailUpButton" },
	{ w({ atHelm = true }), "Wait" }, -- sail set: CompassTarget "Isle" leads (U2)
	{ w({ atHelm = true, landingInRange = "Isle" }), "Button:AnchorButton" },
	{ w({ atHelm = true, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "Button:LeaveHelmButton" },
	{ w({ anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HoldHatch" },
	{ w({ anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "AshorePrompt" }), "Button:ActionButton" },
	{ w({ atHelm = true, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor" }), "Button:AnchorButton" }, -- berth respawn
	{ w({ anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", actionPrompt = "AshorePrompt" }), "World:HelmPedestal" }, -- no Go ashore at home
	{ w({ actionPrompt = "HelmPrompt" }), "Button:ActionButton" },
	{ w({ aboard = false, inWater = true }), "World:LadderPort" },
	{ w({ aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true }), "Wait" }, -- ashore: the beacons lead
	{ w({ aboard = false, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor", moored = true }), "World:Gangplank" },
	{ w({ treasureStep = 4, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", returnShown = true }), "Wait" }, -- dropped ashore
	{ w({ treasureStep = 4, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "PickupPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 4, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HoldHatch" },
	{ w({ treasureStep = 4, carrying = true, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:IsleLanding" },
	{ w({ treasureStep = 4, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "Wait" }, -- the stow tick
	{ w({ treasureStep = 4, atHelm = true, anchorDown = true }), "Button:AnchorButton" },
} do
	local got = R.key(R.resolve(c[1]))
	if got ~= c[2] then table.insert(fails, string.format("treasure %d: %s ~= %s", i, got, c[2])) end
end
for _, st in { 3, 4 } do
	for _, m in { "", "Harbor" } do
		for _, a in { true, false } do
			local got = R.key(R.resolve(w({ treasureStep = st, atHelm = true, anchorDown = a, mooredAt = m, landingInRange = m })))
			if got == "Button:LeaveHelmButton" then table.insert(fails, string.format("treasure loop %d/%s/%s", st, m, tostring(a))) end
		end
	end
end
for i, c in { { 20, 0, 0, 0, "AimRight" }, { -20, 0, 0, 0, "AimLeft" }, { 20, 0, -24, 0 }, { 5, 10, 0, 0, "AimUp" },
>>>>>>> REPLACE

### U4 — Part A: step 4 reads the empty compass, and a new step 4b unmoors and moors again
<<<<<<< FIND
4. **Anchor.** Click `HelmPanel.AnchorButton`. Within 6 s: `anchor=true moored=Isle tStep=3`.
=======
4. **Anchor.** Click `HelmPanel.AnchorButton`. Within 6 s: `anchor=true moored=Isle tStep=3`, and `compass=` is empty (the snippet prints `compass= |`). Moored at the isle, step 3 points nowhere.
4b. **Unmoor and moor again (cycle 11 U1, U2).** Stay at the helm.
   - Click `HelmPanel.SailColumn.SailDownButton` twice. The sail is then furled (a furled sail ignores the click), so the ship stays in range once the anchor is up.
   - Click `HelmPanel.AnchorButton` (raise). Within 6 s: `anchor=false moored= range=Isle tStep=3 compass=Isle`. Client: GuideLayer's GuideCue reads "Button:AnchorButton", and `ShipHud.CompassBar.GateArrow.Visible = true`.
   - Click `HelmPanel.AnchorButton` (drop). Within 6 s: `anchor=true moored=Isle tStep=3`, and `compass=` is empty. Client: GuideCue reads "Button:LeaveHelmButton", and GateArrow.Visible = false.
   - tStep stays 3 throughout.
   - Either of these is a MEDIUM finding for the luau-scripter (U2 or U1 not in effect), not an abort: `compass=` still empty after the raise, or GuideCue "Button:LeaveHelmButton" while `moored=` is empty.
   - If `range` leaves Isle, report it, run the steering chunk with `MODE = "isle"`, and repeat step 4.
>>>>>>> REPLACE

### U5 — Part A round budget covers step 4b
<<<<<<< FIND
Round budget 79 (the round-1 plan of 75, plus 2 for step 12b's clicks, 1 for step 9's overlap read (round 3) and 1 of slack; the step-6 and step-12 reads ride existing rounds), wall clock 50 min.
=======
Round budget 85: the round-1 plan of 75, plus 2 for step 12b's clicks, 1 for step 9's overlap read (round 3), 1 of slack, and 6 for step 4b's four clicks and two reads (cycle 11 U4). The step-4, step-6 and step-12 reads ride existing rounds. Wall clock 54 min.
>>>>>>> REPLACE

### U6 — Scripter Verify names the U3 rows
<<<<<<< FIND
the M2 checks and the GuideRules check still return `0 failed`, and GuideRules.validate() is empty;
=======
the M2 checks (with the cycle-11 U3 treasure rows and loop check) and the GuideRules check still return `0 failed`, and GuideRules.validate() is empty;
>>>>>>> REPLACE

### U7 — Reviewer focus: guide and compass share one test
<<<<<<< FIND
resolveFight dispatches to resolveTreasure first, and resolveTreasure never shows two cues;
=======
resolveFight dispatches to resolveTreasure first, and resolveTreasure never shows two cues;
       - [cycle 11 U] rule 2b's test (not carrying and `cargoCount < 1`, plus `mooredAt ~= "Isle"` for Chest) matches CourseService's U2 test for steps 3-4, so every Wait at the helm has the compass arrow. resolveTreasureAtHelm, treasurePromptServes, GuideView and HudController are unchanged;
>>>>>>> REPLACE

### U8 — Script Modifications: CourseService
<<<<<<< FIND
- **CourseService.** CHANGE: CompassTarget and the treasure bearings after the course and the fight.
=======
- **CourseService.** CHANGE: CompassTarget and the treasure bearings after the course and the fight.
  - Cycle 11 U2: "Isle" also at steps 3-4 while the owner is not `Carrying`, `CargoCount < 1` and `MooredAt ~= "Isle"`. It adds three constants (`LANDING_ISLE`, `CHEST_STEP = 3`, `STOW_STEP = 4`), and the CargoCount read moves above the isle test. EDGE CASES: TreasureComplete is never affected; a carrier or a stocked rack never points at the isle.
>>>>>>> REPLACE

### U9 — Script Modifications: GuideRules
<<<<<<< FIND
  - the new attribute listeners.
=======
  - the new attribute listeners;
  - cycle 11 U1 (GuideRules only): rule 2b, the lost-precondition remap at the top of resolveTreasure, with no new top-level local. GuideView, HudController and GuideTrail stay byte-identical (GuideView 191).
>>>>>>> REPLACE

### U10 — Connection Point: when the compass points at the isle
<<<<<<< FIND
The compass points at the isle point, up the berth lane first (CompassTarget "Isle").
=======
The compass points at the isle point, up the berth lane first (CompassTarget "Isle"). It does so at steps 1-2 and, from cycle 11 U2, at steps 3-4 while you hold no chest and your ship is not moored at the isle.
>>>>>>> REPLACE

### U11 — Decision 9: the principle
<<<<<<< FIND
`resolveFight` hands off to `resolveTreasure` first, before its Off test.
=======
`resolveFight` hands off to `resolveTreasure` first, before its Off test.
   - [cycle 11 U] A step whose precondition the kid undid (the chest dropped, or the ship gone from the isle) is guided and pointed as the step that restores it. The step itself never goes back.
>>>>>>> REPLACE

### U12 — Risk Areas: the residual (LOW, not fixed here)
<<<<<<< FIND
- **LOW [M4]: Studio day.**
=======
- **LOW [M4]: a kid far from the ship during steps 3-4 (cycle 11 U, not fixed).** A character reset while ashore on the isle respawns the kid at HarborSpawn. The ship stays moored at the isle.
  - Rule 6 then gives Wait. At step 3, HudController hides the ship finder, because it keys on `MooredAt == "Isle"`, not on where the kid stands.
  - Nobody is stuck: the ReturnButton shows (the kid is farther than `Boarding.ReturnMinDistance` from the ship) and boards the kid. The guide cannot cue it, though, because `returnShown` can also be true ashore on the isle, where the ReturnButton would skip the chest.
  - A fix needs a "character near the isle" snapshot field (in `_treasure.update`, with no new GuideView local) and the same test in refreshMarker. It goes to next_planned.
- **LOW [M4]: Studio day.**
>>>>>>> REPLACE

=== DECISION SUMMARY ===
Inputs:
- Cycle 11 | Studio: not provided | Report path: gamemaster/reports/cycle-011/roblox-architect-u.md
- Architecture: gamemaster/architecture.md (M4, 32aea21 plus later reports)
- Task type: C-SYSTEMIC | Feature: treasure guide, lost-precondition fix | Genre: naval
- HOOK, originality (carried from cycle 11 round 3; loop, metadata and place are unchanged), Content label Minimal, KITS USED none: all unchanged.
- Part budget impact 0. No new script, remote, tag, Balance row, Content row, schema change or instance.

**Decision: a fix one step more general than the scripter's, and about the same size.**
- **Root cause.** resolveTreasure and CourseService assume the current step's precondition still holds: at step 3 the ship is moored at the isle; at step 4 the chest is in hand. TreasureStep never goes back, so when a kid undoes the precondition, the cues describe a state that no longer exists.
- **The fix is one rule, used in two places.** A step whose precondition is lost is guided, and pointed, as the step that restores it:
  - Chest with no chest, away from the isle, is guided as Isle;
  - Stow with no chest in hand or on the rack is guided as Chest (and so as Isle if the ship is also away).
  - It is applied once, at the top of resolveTreasure (rule 2b). CourseService uses the same test.
- **Why this beats the scripter's rule-4-only change:**
  1. Rule 4 alone fixes the helm, but rule 3 still cues "👣 Go ashore" on a harbor-moored ship at step 3. WhenAshore shows that prompt in the harbor whenever the rack is empty. The kid lands on HarborSpawn with a Wait cue: a dead end instead of a loop (U3 row 10).
  2. Rule 4 alone leaves rules 3, 5 and 6 working on a different flow than rule 4, so the next edit to either side can bring the loop back. With one flow substitution there is one source of truth, and resolveTreasureAtHelm is not touched.
  3. The same pattern breaks step 4. DropButton sits in the ReturnButton's slot. A kid who taps it ashore is cued, as built, to the ReturnButton or World:LadderPort, which boards them without the chest and then leaves them on Wait (U3 rows 15-17). The substitution fixes this at no extra cost.
- **What is kept:**
  - one cue per snapshot;
  - GuideView +0 locals (191, untouched), with HudController, GuideTrail and TutorialService untouched;
  - GuideRules +0 top-level locals; CourseService gets +3 constants;
  - HudController's ship-finder rule (step 3, not carrying, MooredAt Isle) already matches: it hides only while step 3 is a real Chest step on the isle.

**Code change 1: GuideRules** (ReplicatedStorage.Shared.GuideRules; luau-scripter, the part-B file)
- CURRENTLY (scratchpad b/GuideRules.luau:453-463): the flow goes straight from the FLOW_SET guard to treasurePromptServes, and `local carrying = s.carrying == true` sits after the atHelm branch.
- CHANGE: in resolveTreasure, after the FLOW_SET guard and before `treasurePromptServes`:
```lua
	-- [U1] A step whose precondition the kid undid is guided as the step that restores it; the step
	-- itself never goes back. No chest in hand or on the rack: Stow is guided as Chest, and Chest
	-- while your ship is not moored at the isle as Isle (CourseService points "Isle" on this test).
	local carrying = s.carrying == true
	local noChest = not carrying and (s.cargoCount or 0) < 1
	if flow == FLOW_STOW and noChest then
		flow = FLOW_CHEST
	end
	if flow == FLOW_CHEST and noChest and s.mooredAt ~= LANDING_ISLE then
		flow = FLOW_ISLE
	end
```
  - Delete the later `local carrying = s.carrying == true` (as built, line 463), because it moved up.
  - Nothing else changes: treasurePromptServes, resolveTreasureAtHelm, and rules 5-6 stay byte-identical. rule 5's Chest else-branch and rule 6's Chest branch are now reached only while moored at the isle; leave them as they are.
  - You may add one line to the header comment ("a lost precondition is guided as the step that restores it").
- EDGE CASES:
  - The stow tick (Carrying false and CargoCount 1 in the same frame) keeps Stow, so the cue is Wait for at most one tick.
  - A carrier at step 3 (at most one TutorialService tick) keeps Chest.
  - `flow` is `string` (Content.TreasureStep.Guide), so the reassignment is fine under --!strict.

**Code change 2: CourseService** (ServerScriptService.Services.CourseService; luau-scripter, the part-A file)
- CURRENTLY (the Studio dump, scratchpad game/src-mirror CourseService.luau:30-36 and :173-190): only steps 1-2 point "Isle".
- CHANGE: add the constants beside ISLE_STEP_LAST and HOME_STEP_FIRST, in the file's literal style:
```lua
local LANDING_ISLE = "Isle" -- [U2] the MooredAt value of the isle landing (BoardingService)
local CHEST_STEP = 3 -- [U2] treasure step 3 (FindChest)
local STOW_STEP = 4 -- [U2] treasure step 4 (StowChest)
```
  - Then treasureTarget becomes:
```lua
local function treasureTarget(owner: Player, ship: Model, position: Vector3): (string, Vector3?)
	local stepValue = owner:GetAttribute("TreasureStep")
	local step = if typeof(stepValue) == "number" then stepValue else 0
	local complete = owner:GetAttribute("TreasureComplete") == true
	local cargoValue = ship:GetAttribute("CargoCount")
	local cargo = if typeof(cargoValue) == "number" then cargoValue else 0
	-- [U2] Steps 3-4 with no chest in hand or on the rack point back at the isle until the ship is
	-- moored there: GuideRules guides them as the Isle step on the same test (rule 2b).
	local lostIsle = step >= CHEST_STEP
		and step <= STOW_STEP
		and owner:GetAttribute("Carrying") ~= true
		and cargo < 1
		and ship:GetAttribute("MooredAt") ~= LANDING_ISLE
	if not complete and ((step >= 1 and step <= ISLE_STEP_LAST) or lostIsle) then
		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
	end
	local homeStep = step >= HOME_STEP_FIRST and step <= #Content.TreasureSteps
	if
		ship:GetAttribute("MooredAt") ~= LANDING_HARBOR
		and ((not complete and homeStep) or (complete and cargo > 0))
	then
		return COMPASS_HOME, Balance.Landing.HarborMoorPoint
	end
	return COMPASS_NONE, nil
end
```
  - Update the header comment's M4 line to name steps 3-4.
- READS: only attributes (the owner's Carrying, the ship's CargoCount and MooredAt), so there is no new require.
- EDGE CASES: a TreasureComplete player, a carrier or a stocked rack never points at the isle; a Sinking ship is skipped before this, as before.

**Verify (luau-scripter; the Game Master checks):**
- The M2 checks, as patched by U3, return `0 failed`. The M1 GuideRules check reads `0 failed`, and GuideRules.validate() is empty.
- Optional proof that the rows catch the bug: run the patched chunk on the as-built GuideRules (djb2 896147549) before the edit. It returns `15 failed`: treasure rows 1, 3, 4, 9, 10, 11, 14, 15, 16, 17 and 20, plus 4 "treasure loop" lines.
- The scripter's private 34-case table: its cases for Stow without a chest and Chest away from the isle change expectation. U3 is now the reference.
- StyLua and Selene are clean. The djb2 of GuideView (181630877), HudController (216713479) and ShipwrightController do not change.
- The scripter starts no play session. Part A step 4b proves both changes in play.

**Walkthrough and drill lines:**
- Part A step 4 gains the empty-compass read, new step 4b is added (U4), and the round budget goes 79 → 85 (U5).
- These do not change:
  - T2: step 1 still reads `compass=Isle` and the helm's AnchorButton, then SailUpButton;
  - T0-T14: none reads a step-3 or step-4 cue or compass;
  - call 3: step 1 only;
  - the M2 Guide reads rows ("Treasure 1").

**Routing:**
- Fix: luau-scripter — apply code changes 1 and 2 (one call can take both; the A/B split is by file ownership only).
- Then luau-reviewer, with the U7 focus. The rest of the Build Order M4 is unchanged.
- This closes MEDIUM luau-scripter-b #1. The residual goes to next_planned:

#R1 [LOW]: No guide cue back to the ship after a character reset ashore at steps 3-4
Location: ReplicatedStorage.Shared.GuideRules resolveTreasure rule 6; StarterGui.ShipHud.HudController refreshMarker
Expected: a cue back to the ship.   Actual: Wait, and at step 3 the ship finder is hidden; the ReturnButton shows but is not cued.
Impact: a kid who resets on the isle must find the ReturnButton on their own. They are not stuck.
Fix: architect — add a "character near the isle" snapshot field (in `_treasure.update`, no new GuideView local) and use it in rule 6 and refreshMarker (next_planned).

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
