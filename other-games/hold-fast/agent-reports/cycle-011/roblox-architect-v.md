=== CYCLE 11 V PATCHES ===

### V1 — Changelog decision 9: the carrier clause
<<<<<<< FIND
   - [cycle 11 U] A step whose precondition the kid undid (the chest dropped, or the ship gone from the isle) is guided and pointed as the step that restores it. The step itself never goes back.
=======
   - [cycle 11 U] A step whose precondition the kid undid (the chest dropped, or the ship gone from the isle) is guided and pointed as the step that restores it. The step itself never goes back.
   - [cycle 11 V] A chest in hand is guided as Stow at every step: to the hatch aboard, and ashore to the isle bollard's "⚓ Board". It is never guided to the helm, which refuses a carrier, or to the ladder from land.
>>>>>>> REPLACE

### V2 — Changelog item 15: Cycle 11 V
<<<<<<< FIND
    - The milestone order is in the Progression Arc.
=======
    - The milestone order is in the Progression Arc.
15. **Cycle 11 V (review round 1 fixes).** Three luau-reviewers read mirror 11a (commit ed5239e). Money: PASS. Cargo: PASS with 2 LOW. Client: NEEDS FIXES with 1 MEDIUM and 1 LOW. All four are fixed in one round, and each removes a silent failure mode. The code is in Script Modifications, "Cycle 11 V".
    - GuideRules (MEDIUM, client #1): rule 2b's first remap guides a chest in hand as Stow at every step. A second chest at steps 5-6 is then taken to the hatch, never to the helm or the ladder. 8 check rows join the U3 block of the M2 checks, and Part A step 8b plays the path.
    - HudController (LOW, client #2): the ship finder also hides at StowChest while you are not carrying and your ship is moored at the isle with `CargoCount < 1`. That is a chest dropped ashore, which rule 2b guides as FindChest. The marker also refreshes on the CargoCount edge.
    - CourseService (LOW, cargo #1): the compass keys on the step row's Guide flow, the same key GuideRules dispatches on, and has no step-number constants. The output is unchanged for today's rows.
    - TreasureSpawner (LOW, cargo #2): init warns at boot for any ChestSpawn whose flat distance from `Landing.IsleMoorPoint` is more than `Cargo.MaxStowFromPickupStuds - Landing.MoorStuds`.
    - GuideView, GuideTrail and ShipwrightController stay byte-identical. There is no new top-level local, remote, Balance key, Content row, part, tag or schema change.
>>>>>>> REPLACE

### V3 — TreasureSpawner Scripts Detail: the stow-reach boot warning
<<<<<<< FIND
- `init()` collects the `ChestSpawn`-tagged Parts (it warns unless there are 8), registers `CargoService.onSpawnTaken`, and starts a Heartbeat at `Treasure.CheckHz`.
=======
- `init()` collects the `ChestSpawn`-tagged Parts (it warns unless there are 8), registers `CargoService.onSpawnTaken`, and starts a Heartbeat at `Treasure.CheckHz`.
- **Stow-reach boot warning [cycle 11 V; review c11 cargo #2].**
  - Right after the count warning, init warns once for each point whose flat distance from `Landing.IsleMoorPoint` is more than `Cargo.MaxStowFromPickupStuds - Landing.MoorStuds` (250 - 80 = 170).
  - Why: a chest from such a point could never be stowed from a ship moored at the isle. Stow check 9 would refuse it silently and hold the chain at StowChest.
  - Today the farthest point is ChestSpawn4 (-380, 6.5, -790), 160 studs away, so a correct build prints nothing.
  - It only warns and changes no spawn. It reads Balance only, which TreasureSpawner already requires. The code is in Script Modifications, "Cycle 11 V".
>>>>>>> REPLACE

### V4 — CourseService Scripts Detail: the isle and home tests on the Guide flow
<<<<<<< FIND
  - TreasureComplete is not true, and either TreasureStep is 1 or 2, or [cycle 11 U2] TreasureStep is 3 or 4 while the owner is not `Carrying`, the ship's `CargoCount < 1` and its `MooredAt ~= "Isle"` (GuideRules rule 2b's test) → `laneExitPoint(ship, position) or Landing.IsleMoorPoint`, target "Isle". A kid whose ship left the isle before a chest was aboard is pointed back there (up the berth lane first after a berth respawn). Moored at the isle, step 3 points nowhere, as before;
  - `MooredAt ~= "Harbor"`, and either TreasureComplete is not true with TreasureStep 5 or 6, or TreasureComplete is true with `CargoCount > 0` → `Landing.HarborMoorPoint`, target "Home";
=======
  - TreasureComplete is not true, and either the step's flow (below) is Isle or Anchor, or [cycle 11 U2] it is Chest or Stow while the owner is not `Carrying`, the ship's `CargoCount < 1` and its `MooredAt ~= "Isle"` (GuideRules rule 2b's test) → `laneExitPoint(ship, position) or Landing.IsleMoorPoint`, target "Isle". A kid whose ship left the isle before a chest was aboard is pointed back there (up the berth lane first after a berth respawn). Moored at the isle, FindChest points nowhere, as before;
  - `MooredAt ~= "Harbor"`, and either TreasureComplete is not true with the flow Home or Bank, or TreasureComplete is true with `CargoCount > 0` → `Landing.HarborMoorPoint`, target "Home";
>>>>>>> REPLACE

### V5 — CourseService Scripts Detail: the flow key
<<<<<<< FIND
  - otherwise "", and nothing is published.
=======
  - otherwise "", and nothing is published.
- **The flow key [cycle 11 V; review c11 cargo #1].**
  - The flow is `Content.TreasureSteps[TreasureStep].Guide`, the same key GuideRules.resolveTreasure dispatches on (rule 2b included). It is "" when the step has no row (0, or past the last row).
  - CourseService has no step-number constants. The sets `ISLE_FLOWS` {Isle, Anchor}, `CHEST_FLOWS` {Chest, Stow} and `HOME_FLOWS` {Home, Bank} replace `ISLE_STEP_LAST`, `HOME_STEP_FIRST`, `CHEST_STEP` and `STOW_STEP`. A new or reordered TreasureSteps row therefore never splits the compass from the guide.
  - Today's rows are 1-2 Isle/Anchor, 3-4 Chest/Stow and 5-6 Home/Bank, so the output is unchanged for every step. The code is in Script Modifications, "Cycle 11 V".
- The rule 2b carrier clause (cycle 11 V) needs no compass change. A carrier's compass keeps its step's bearing, and a carrier never holds the helm, so no helm Wait arises for one.
>>>>>>> REPLACE

### V6 — HudController Scripts Detail: the ship finder at StowChest
<<<<<<< FIND
  - refreshMarker also hides OwnShipMarker while `TreasureStep == 3`, you are not carrying, and your ship's `MooredAt == "Isle"`. It uses a `_cargo` helper, so there is no new local. On the isle the chest beacons are then the only cue.
  - It refreshes on the TreasureStep, Carrying and MooredAt edges.
=======
  - refreshMarker also hides OwnShipMarker while you are not carrying, your ship's `MooredAt == "Isle"`, and one of these holds:
    - `TreasureStep == 3` (FindChest);
    - [cycle 11 V; review c11 client #2] `TreasureStep == 4` (StowChest) with your ship's `CargoCount < 1`. The chest was dropped ashore, and rule 2b guides that as FindChest.
  - It uses `_cargo.hideFinder`, with the step ids `CARGO.FindChestStepId` and `CARGO.StowChestStepId` read through `Content.TreasureStepIndex`, so there is no new local. On the isle the chest beacons are then the only cue.
  - It refreshes on the TreasureStep, Carrying and MooredAt edges. [cycle 11 V] It also refreshes on your ship's CargoCount edge: onOwnShipAttribute calls refreshMarker after refilterAll.
>>>>>>> REPLACE

### V7 — GuideRules rule 2b: the carrier clause first
<<<<<<< FIND
  2b. **A lost precondition (cycle 11 U1; luau-scripter-b ISSUES #1).** Before rule 3, with `noChest` = not carrying and `cargoCount < 1`:
     - Stow with `noChest` (the chest was dropped, or floated after a death) is resolved as Chest;
=======
  2b. **A chest in hand, then a lost precondition (cycle 11 V, review c11 client #1; cycle 11 U1, luau-scripter-b ISSUES #1).** Before rule 3, in this order, with `noChest` = not carrying and `cargoCount < 1`:
     - [V] a chest in hand is guided as Stow at every step (carrying → Stow, whatever the step's Guide). The helm refuses a carrier: HelmService refuses it, and the template HelmPrompt is WhenEmptyHanded, so HudController hides it. Ashore, the IsleLanding bollard's "⚓ Board" boards a carrier with no swim. So a second chest at steps 5-6 is taken to the hatch:
       - aboard: World:HoldHatch, or Button:ActionButton on StowPrompt (rules 3 and 5);
       - on land while moored at the isle: World:IsleLanding, or Button:ActionButton on the bollard's BoardPrompt (rules 3 and 6);
       - in the water: World:<nearLadder>.
       - It is never cued to the helm, or to the ladder from land;
     - otherwise, Stow with `noChest` (the chest was dropped, or floated after a death) is resolved as Chest;
>>>>>>> REPLACE

### V8 — GuideRules rule 2b: what reaches the helm rules, and the check rows
<<<<<<< FIND
     - only the cue changes. TreasureStep never regresses, and GuideFlow keeps the step's own Guide. resolveTreasureAtHelm is unchanged: after 2b, Chest reaches rule 4 only while moored at the isle (a carrier cannot hold the helm), and Stow reaches it only with a chest;
     - CourseService's CompassTarget uses the same test (U2), so a Wait at the helm always has the compass arrow. The M2 checks carry the U3 rows and a loop check: at the helm in steps 3-4, LeaveHelm shows only while moored at the isle.
=======
     - only the cue changes. TreasureStep never regresses, and GuideFlow keeps the step's own Guide (applyCue reads `_treasure.flowOf()`). resolveTreasureAtHelm is unchanged. After 2b:
       - a carrier is always Stow, and a carrier cannot hold the helm anyway;
       - Chest reaches rule 4 only while moored at the isle, or at step 3 with a chest already on the rack (until the next tickTreasure moves the step on through HasChest);
       - Stow reaches rule 4 only with a chest in hand or on the rack;
     - CourseService's CompassTarget uses the same lost-precondition test (U2) on the same Guide flows (cycle 11 V), so a Wait at the helm always has the compass arrow. The carrier clause needs no compass change, because a carrier never holds the helm.
     - The M2 checks carry the U3 rows and a loop check: at the helm in steps 3-4, LeaveHelm shows only while moored at the isle. The 8 V rows follow the U3 rows, so the treasure table holds 28 rows. 7 of the V rows pin the carrier clause at steps 2, 5 and 6, and 1 keeps an empty-handed step 5 at World:HelmPedestal.
>>>>>>> REPLACE

### V9 — GuideRules rule 6: the finder note
<<<<<<< FIND
     - Chest: World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead. The ship finder shows, except on the isle: HudController hides it while TreasureStep == 3, you are not carrying, and `MooredAt == "Isle"` (round 2);
=======
     - Chest: World:<nearLadder> in the water, else Wait. The chest beacons and prompts lead. The ship finder shows, except on the isle: HudController hides it while you are not carrying and `MooredAt == "Isle"`, and either TreasureStep == 3 (round 2) or [cycle 11 V] TreasureStep == 4 with your ship's `CargoCount < 1` (the Stow step guided as Chest);
>>>>>>> REPLACE

### V10 — Balance row Cargo.MaxStowFromPickupStuds: the boot warning
<<<<<<< FIND
| Cargo.MaxStowFromPickupStuds [M4] | number | 250 | CargoService (Stow check 9, death stow) | anti-teleport: the farthest spawn from `Landing.IsleMoorPoint` is 160, plus MoorStuds 80 = 240. Measured from the first spawn-point pickup, which a drop never moves |
=======
| Cargo.MaxStowFromPickupStuds [M4] | number | 250 | CargoService (Stow check 9, death stow); TreasureSpawner (the boot warning, cycle 11 V) | anti-teleport: the farthest spawn from `Landing.IsleMoorPoint` is 160, plus MoorStuds 80 = 240. Measured from the first spawn-point pickup, which a drop never moves. TreasureSpawner warns at boot if broken: any ChestSpawn farther, flat, than this minus `Landing.MoorStuds` from `Landing.IsleMoorPoint` |
>>>>>>> REPLACE

### V11 — Balance rows Landing.*: TreasureSpawner as a reader
<<<<<<< FIND
| Landing.IsleMoorPoint / HarborMoorPoint [M4] | Vector3 | (-380, 0, -630) / (-80, 0, 110) | BoardingService, TutorialService, CourseService, GuideRules, the steering chunk | the isle mooring water, 43 studs south of the jetty head (z -673); the home compass point, in the west cove clear of the pier (x ±12) and the berth footprints (\|x\| 13..37), inside the BankZone |
| Landing.MoorStuds / ArriveStuds [M4] | number | 80 / 40 | BoardingService (landingOf, rangeOf); the steering chunk | anchored within 80 of the isle point counts as moored at the isle (a 40-stud stop plus an 18-stud glide at half sail); the chunk stops within 40 |
=======
| Landing.IsleMoorPoint / HarborMoorPoint [M4] | Vector3 | (-380, 0, -630) / (-80, 0, 110) | BoardingService, TutorialService, CourseService, GuideRules, TreasureSpawner (IsleMoorPoint, the boot warning; cycle 11 V), the steering chunk | the isle mooring water, 43 studs south of the jetty head (z -673); the home compass point, in the west cove clear of the pier (x ±12) and the berth footprints (\|x\| 13..37), inside the BankZone |
| Landing.MoorStuds / ArriveStuds [M4] | number | 80 / 40 | BoardingService (landingOf, rangeOf); TreasureSpawner (MoorStuds, the boot warning; cycle 11 V); the steering chunk | anchored within 80 of the isle point counts as moored at the isle (a 40-stud stop plus an 18-stud glide at half sail); the chunk stops within 40 |
>>>>>>> REPLACE

### V12 — Script Modifications, CourseService: U2 constants superseded
<<<<<<< FIND
  - Cycle 11 U2: "Isle" also at steps 3-4 while the owner is not `Carrying`, `CargoCount < 1` and `MooredAt ~= "Isle"`. It adds three constants (`LANDING_ISLE`, `CHEST_STEP = 3`, `STOW_STEP = 4`), and the CargoCount read moves above the isle test. EDGE CASES: TreasureComplete is never affected; a carrier or a stocked rack never points at the isle.
=======
  - Cycle 11 U2: "Isle" also at steps 3-4 while the owner is not `Carrying`, `CargoCount < 1` and `MooredAt ~= "Isle"`. It added three constants (`LANDING_ISLE`, `CHEST_STEP = 3`, `STOW_STEP = 4`), and the CargoCount read moved above the isle test. EDGE CASES: TreasureComplete is never affected; this clause never points a carrier or a stocked rack at the isle.
  - Cycle 11 V (review c11 cargo #1): the four step-number constants (`ISLE_STEP_LAST`, `HOME_STEP_FIRST`, `CHEST_STEP`, `STOW_STEP`) become the Guide-flow sets `ISLE_FLOWS`, `CHEST_FLOWS` and `HOME_FLOWS`, and treasureTarget reads the flow from `Content.TreasureSteps[step].Guide` ("Cycle 11 V" below). The output is unchanged for today's rows.
>>>>>>> REPLACE

### V13 — Script Modifications, HudController: the V line
<<<<<<< FIND
  - WhenAshore needs FightComplete, and refreshMarker hides the finder on the isle during FindChest (round 2).
=======
  - WhenAshore needs FightComplete, and refreshMarker hides the finder on the isle during FindChest (round 2);
  - cycle 11 V (review c11 client #2): `CARGO.StowChestStepId`. The finder also hides at StowChest while your ship's `CargoCount < 1`, and refreshMarker also runs on the CargoCount edge ("Cycle 11 V" below).
>>>>>>> REPLACE

### V14 — Script Modifications, GuideRules / GuideView: the byte-identical statement
<<<<<<< FIND
  - cycle 11 U1 (GuideRules only): rule 2b, the lost-precondition remap at the top of resolveTreasure, with no new top-level local. GuideView, HudController and GuideTrail stay byte-identical (GuideView 191).
=======
  - cycle 11 U1 (GuideRules only): rule 2b, the lost-precondition remap at the top of resolveTreasure, with no new top-level local. GuideView and GuideTrail stay byte-identical (GuideView 191);
  - cycle 11 V (review c11 client #1; GuideRules only): rule 2b's carrier clause (a chest in hand → Stow) runs first, with no new top-level local. GuideView and GuideTrail stay byte-identical. HudController changes only by its own V fix ("Cycle 11 V" below).
>>>>>>> REPLACE

### V15 — Script Modifications: the Cycle 11 V change map and code
<<<<<<< FIND
- **Unchanged:** RateLimiter, ShipMath, VoxelParts, CannonMath, ShipRegistry (releasePart waits for M5), ShipController, LoadoutService, SeatStation, ProjectileService, AiShipService, GuideTrail, GuideTrailRules, ShipVisuals, DeckFollow, both UIAnimations.
=======
- **Unchanged:** RateLimiter, ShipMath, VoxelParts, CannonMath, ShipRegistry (releasePart waits for M5), ShipController, LoadoutService, SeatStation, ProjectileService, AiShipService, GuideTrail, GuideTrailRules, ShipVisuals, DeckFollow, both UIAnimations.

**Cycle 11 V** (review round 1 fixes, C-SYSTEMIC). CURRENTLY = mirror 11a (commit ed5239e, 36 scripts).
- Four scripts change. Each uses its reviewer's proven code, pasted as given.
- There is no new top-level local, remote, Balance key, Content row, part, tag or schema change.
- GuideView, GuideTrail, GuideTrailRules and ShipwrightController stay byte-identical.

- **GuideRules** (luau-scripter B; review c11 client #1, MEDIUM).
  - CURRENTLY: resolveTreasure's U1 block (GuideRules.luau:457-467) remaps only Stow and Chest. A carrier at steps 1, 2, 5 and 6 falls through to the ordinary rules:
    - aboard, World:HelmPedestal, although the helm refuses a carrier;
    - ashore on the isle, World:LadderPort, although the bollard's Board is in reach.
  - CHANGE: replace lines 457-467 with the block below (plain find, one match). The top-level local count is unchanged. The M2 checks gain the 8 V rows (Fight walkthrough, after the U3 rows).
  - READS: the snapshot's `carrying`, `cargoCount` and `mooredAt` (already there).
  - EDGE CASES:
    - TreasureStep never regresses, and GuideFlow keeps the step's own Guide;
    - a carrier in the water still gets World:<nearLadder>;
    - a carrier on land whose ship is not moored at the isle gets Wait (rule 6, as at step 4 before V);
    - Off (rule 1) and Wait (rule 2) still come first.
```lua
	-- [U1] A step whose precondition the kid undid is guided as the step that restores it; the step
	-- itself never goes back. No chest in hand or on the rack: Stow is guided as Chest, and Chest
	-- while your ship is not moored at the isle as Isle (CourseService points "Isle" on this test).
	-- [review c11 #1] A chest in hand is guided as Stow at every step: the helm refuses a carrier
	-- (HelmPrompt is WhenEmptyHanded), and ashore the IsleLanding bollard boards a carrier with no
	-- swim. So a second chest at steps 5-6 is taken to the hatch, never to the helm or the ladder.
	local carrying = s.carrying == true
	local noChest = not carrying and (s.cargoCount or 0) < 1
	if carrying then
		flow = FLOW_STOW
	elseif flow == FLOW_STOW and noChest then
		flow = FLOW_CHEST
	end
	if flow == FLOW_CHEST and noChest and s.mooredAt ~= LANDING_ISLE then
		flow = FLOW_ISLE
	end
```
- **HudController** (luau-scripter B; review c11 client #2, LOW).
  - CURRENTLY: `_cargo.hideFinder` (HudController.client.luau:488-494) keys on the FindChest step only. onOwnShipAttribute's CargoCount branch (:1616-1618) does not refresh the marker.
  - CHANGE:
    - add the CARGO field after `FindChestStepId` (:385);
    - replace hideFinder;
    - add `refreshMarker()` to the CargoCount branch, as below.
    - There is no new top-level local: loadstring plus 34 extra still compiles, with a peak of 166. Run StyLua on the result.
  - READS: TreasureStep and Carrying (player); your ship's CargoCount and MooredAt.
  - EDGE CASES:
    - at StowChest with a chest in hand or on the rack, the finder is unchanged;
    - aboard, it stays hidden (isAboardOwnShip), as before;
    - a reset ashore at step 4 also hides it at HarborSpawn (Risk Areas, "a kid far from the ship"). The ReturnButton still boards the kid.
```lua
	FindChestStepId = "FindChest", -- the TreasureSteps row where the chest beacons lead
	StowChestStepId = "StowChest", -- [review c11 #2] with no chest, rule 2b guides it as FindChest
```
```lua
	-- On the isle, looking for a chest: the chest beacons are the only cue, so the finder hides.
	-- [review c11 #2] Also at StowChest once the chest has left your hands and none is on the rack
	-- (dropped ashore): GuideRules rule 2b guides that as FindChest.
	hideFinder = function(): boolean
		local step = localPlayer:GetAttribute(CARGO.TreasureStepAttribute)
		local lookingForChest = step == Content.TreasureStepIndex[CARGO.FindChestStepId]
			or (
				step == Content.TreasureStepIndex[CARGO.StowChestStepId]
				and _cargo.shipNumber(CARGO.CargoCountAttribute) < 1
			)
		return lookingForChest
			and not _cargo.carrying()
			and _cargo.shipText(CARGO.MooredAtAttribute) == CARGO.LandingIsle
	end,
```
```lua
	elseif name == CARGO.CargoCountAttribute then
		_cargo.refreshCargo() -- [M4]
		refilterAll() -- the WhenBankable and WhenAshore edge
		refreshMarker() -- [review c11 #2] the finder's StowChest test reads CargoCount
```
- **CourseService** (luau-scripter A; review c11 cargo #1, LOW).
  - CURRENTLY: CourseService.luau:35-40 declares `LANDING_HARBOR`, `ISLE_STEP_LAST = 2`, `HOME_STEP_FIRST = 5`, `LANDING_ISLE`, `CHEST_STEP = 3` and `STOW_STEP = 4`. treasureTarget (:175-201) compares step numbers.
  - CHANGE: replace lines 35-40 with the first block, and treasureTarget with the second. That is one top-level local fewer.
  - READS: TreasureStep, TreasureComplete and Carrying (owner); CargoCount and MooredAt (ship); `Content.TreasureSteps[step].Guide`.
  - EDGE CASES:
    - a step with no row (0, or 7 after the last) reads flow "". It points nowhere, except Home when TreasureComplete is true with cargo;
    - a non-number TreasureStep reads 0;
    - with today's rows, every step gives the old output.
```lua
local LANDING_HARBOR = "Harbor"
local LANDING_ISLE = "Isle" -- [U2] the MooredAt value of the isle landing (BoardingService)
-- [M4] The compass keys on the Content.TreasureSteps Guide flow, the same key that
-- GuideRules.resolveTreasure dispatches on (rule 2b). A new or reordered row then never splits the
-- compass from the guide.
local ISLE_FLOWS: { [string]: boolean } = { Isle = true, Anchor = true } -- sail there, moor there
local CHEST_FLOWS: { [string]: boolean } = { Chest = true, Stow = true } -- [U2] rule 2b's steps
local HOME_FLOWS: { [string]: boolean } = { Home = true, Bank = true } -- sail home, bank
```
```lua
-- [M4] The treasure compass target after the course and the fight: its CompassTarget name and
-- world point, or COMPASS_NONE and nil. The step's Guide flow decides, as in GuideRules.
local function treasureTarget(owner: Player, ship: Model, position: Vector3): (string, Vector3?)
	local stepValue = owner:GetAttribute("TreasureStep")
	local step = if typeof(stepValue) == "number" then stepValue else 0
	local row = Content.TreasureSteps[step]
	local flow = if row then row.Guide else ""
	local complete = owner:GetAttribute("TreasureComplete") == true
	local cargoValue = ship:GetAttribute("CargoCount")
	local cargo = if typeof(cargoValue) == "number" then cargoValue else 0
	-- [U2] Chest and Stow with no chest in hand or on the rack point back at the isle until the
	-- ship is moored there: GuideRules guides them as the Isle step on the same test (rule 2b).
	local lostIsle = CHEST_FLOWS[flow] == true
		and owner:GetAttribute("Carrying") ~= true
		and cargo < 1
		and ship:GetAttribute("MooredAt") ~= LANDING_ISLE
	if not complete and (ISLE_FLOWS[flow] == true or lostIsle) then
		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
	end
	if
		ship:GetAttribute("MooredAt") ~= LANDING_HARBOR
		and ((not complete and HOME_FLOWS[flow] == true) or (complete and cargo > 0))
	then
		return COMPASS_HOME, Balance.Landing.HarborMoorPoint
	end
	return COMPASS_NONE, nil
end
```
- **TreasureSpawner** (luau-scripter A; review c11 cargo #2, LOW).
  - CURRENTLY: init warns only on the point count (TreasureSpawner.luau:123-131).
  - CHANGE: replace that block with the one below: the count warning, then the stow-reach warning.
  - READS: `Balance.Cargo.MaxStowFromPickupStuds`, `Balance.Landing.MoorStuds` and `Balance.Landing.IsleMoorPoint` (Balance is already required), and each `_points[i].part`.
  - EDGE CASES:
    - it only warns, once per point at boot, and never stops the boot or skips a point;
    - today's farthest point is 160 of 170, so a correct build prints nothing.
```lua
	if #_points ~= EXPECTED_POINTS then
		warn(
			string.format(
				"TreasureSpawner: %d ChestSpawn-tagged Parts, expected %d",
				#_points,
				EXPECTED_POINTS
			)
		)
	end
	-- A chest from a point farther than Cargo.MaxStowFromPickupStuds - Landing.MoorStuds (flat) from
	-- the isle mooring could never be stowed from a ship moored there: the anti-teleport check would
	-- refuse it silently and hold the chain at StowChest. Say so at boot.
	local stowReach = Balance.Cargo.MaxStowFromPickupStuds - Balance.Landing.MoorStuds
	for _, point in _points do
		local offset = (point.part.Position - Balance.Landing.IsleMoorPoint) * Vector3.new(1, 0, 1)
		if offset.Magnitude > stowReach then
			warn(
				string.format(
					"TreasureSpawner: %s is %.0f studs from Landing.IsleMoorPoint, beyond the %.0f a moored ship can stow from",
					point.part.Name,
					offset.Magnitude,
					stowReach
				)
			)
		end
	end
```
>>>>>>> REPLACE

### V16 — Build Order M4 step 2 Verify: the V rows
<<<<<<< FIND
       - the M2 checks (with the cycle-11 U3 treasure rows and loop check) and the GuideRules check still return `0 failed`, and GuideRules.validate() is empty;
=======
       - the M2 checks (with the cycle-11 U3 treasure rows, the 8 cycle-11 V carrier rows and the loop check) and the GuideRules check still return `0 failed`, and GuideRules.validate() is empty;
>>>>>>> REPLACE

### V17 — Build Order M4 step 4, reviewer focus (Cargo): the boot warning
<<<<<<< FIND
       - the anti-teleport stow distance;
=======
       - the anti-teleport stow distance, and [cycle 11 V] TreasureSpawner.init's stow-reach boot warning (flat distance from `Landing.IsleMoorPoint` against `Cargo.MaxStowFromPickupStuds - Landing.MoorStuds`);
>>>>>>> REPLACE

### V18 — Build Order M4 step 4, reviewer focus (Client): U and V
<<<<<<< FIND
       - [cycle 11 U] rule 2b's test (not carrying and `cargoCount < 1`, plus `mooredAt ~= "Isle"` for Chest) matches CourseService's U2 test for steps 3-4, so every Wait at the helm has the compass arrow. resolveTreasureAtHelm, treasurePromptServes, GuideView and HudController are unchanged;
=======
       - [cycle 11 U, V] rule 2b's lost-precondition test (not carrying and `cargoCount < 1`, plus `mooredAt ~= "Isle"` for Chest) matches CourseService's U2 test on the Chest/Stow flows, so every Wait at the helm has the compass arrow.
         - The V carrier clause (a chest in hand → Stow) runs first.
         - CourseService keys on the Guide flow, with no step-number constants.
         - resolveTreasureAtHelm, treasurePromptServes, GuideView and GuideTrail are unchanged.
         - HudController changes only in `CARGO.StowChestStepId`, hideFinder and the CargoCount-edge refreshMarker (V);
>>>>>>> REPLACE

### V19 — Build Order M4 step 7c: Part A round budget for step 8b
<<<<<<< FIND
     - c. **computer-player call 1: Part A.** Round budget 85: the round-1 plan of 75, plus 2 for step 12b's clicks, 1 for step 9's overlap read (round 3), 1 of slack, and 6 for step 4b's four clicks and two reads (cycle 11 U4). The step-4, step-6 and step-12 reads ride existing rounds. Wall clock 54 min.
=======
     - c. **computer-player call 1: Part A.** Round budget 103:
       - the round-1 plan of 75;
       - 2 for step 12b's clicks;
       - 1 for step 9's overlap read (round 3);
       - 1 of slack;
       - 6 for step 4b's four clicks and two reads (cycle 11 U4);
       - 18 for step 8b's second chest (cycle 11 V): four clicks, four ActionButton reads, four moves (the isle walk counts as two), four snippet reads and two GuideCue reads.
       - The step-4, step-6 and step-12 reads ride existing rounds. Wall clock 66 min: 54, plus about 12 for step 8b.
>>>>>>> REPLACE

### V20 — M2 checks: the 8 V rows after the U3 rows
<<<<<<< FIND
	{ w({ treasureStep = 4, atHelm = true, anchorDown = true }), "Button:AnchorButton" },
=======
	{ w({ treasureStep = 4, atHelm = true, anchorDown = true }), "Button:AnchorButton" },
	-- [review c11 #1] a chest in hand outside steps 3-4 is guided as Stow
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HoldHatch" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "StowPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:IsleLanding" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle", actionPrompt = "BoardPrompt" }), "Button:ActionButton" },
	{ w({ treasureStep = 5, carrying = true, cargoCount = 1, aboard = false, inWater = true, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:LadderPort" },
	{ w({ treasureStep = 6, carrying = true, cargoCount = 1, anchorDown = true, mooredAt = "Harbor", landingInRange = "Harbor" }), "World:HoldHatch" },
	{ w({ treasureStep = 2, carrying = true }), "World:HoldHatch" },
	{ w({ treasureStep = 5, cargoCount = 1, anchorDown = true, mooredAt = "Isle", landingInRange = "Isle" }), "World:HelmPedestal" }, -- empty-handed: unchanged
>>>>>>> REPLACE

### V21 — Treasure walkthrough Part A: step 8b, a second chest (reviewer check a)
<<<<<<< FIND
   - Client: `CargoLabel.Visible = true`.
=======
   - Client: `CargoLabel.Visible = true`.
8b. **A second chest (cycle 11 V; review c11 client #1).** You are still at (3, 8, −2), moored at the isle, with `tStep=5`.
   - Client: ActionButton.Text = "👣 Go ashore". Click ActionButton. Within 2 s: `aboard=""`, and `world` within 3 studs of (−380, 7.5, −697).
   - Take the nearest `Holder=spawn` chest from the snippet's chest list and navigate to its stand point. Client: ActionButton.Text = "🧰 Pick up". Note the ObjectText value, then click ActionButton.
   - Within 2 s: `carrying=true tStep=5 cargo=1`. Client: GuideLayer's GuideCue reads "World:IsleLanding". Before V, the as-built code read "World:LadderPort".
   - Navigate to the jetty head (−378.5, 7.5, −680). Client: ActionButton.Text = "⚓ Board". Click it. Within 2 s: `aboard=Ship_<UserId>` and `carrying=true`.
   - Take one Client read at BoardPoint, before walking. BoardPoint is 12.4 studs from the HoldHatch centre, outside the 8-stud StowPrompt reach. GuideCue reads "World:HoldHatch". Before V, it read "World:HelmPedestal".
   - Walk `{ (3, 8, 3), (3, 8, −2) }`. Client: ActionButton.Text = "📦 Stow". Click it. Within 2 s: `cargo=2 value=<the two noted values summed> carrying=false walk=16.0 tStep=5`, and `parts=183 welds=176`.
   - Either GuideCue miss is a MEDIUM finding for the luau-scripter (V's rule 2b carrier clause not in effect), not an abort. Continue with step 9 either way. Step 10's V is then the two-chest value (at least 100), and its lid pop takes (2−1) × 0.3 + 0.6 + 1 = 1.9 s.
>>>>>>> REPLACE

### V22 — Risk Areas: the finder at step 4
<<<<<<< FIND
  - Rule 6 then gives Wait. At step 3, HudController hides the ship finder, because it keys on `MooredAt == "Isle"`, not on where the kid stands.
=======
  - Rule 6 then gives Wait. HudController hides the ship finder at step 3 and, from cycle 11 V, at step 4 with no chest in hand or on the rack. It keys on `MooredAt == "Isle"`, not on where the kid stands.
>>>>>>> REPLACE

CONCERNS:
- **LOW: the V carrier clause gives Wait on land when the ship is not moored at the isle.** The fix is not changed.
  - At steps 1-2 and 5-6, a carrier on land whose ship is not moored at the isle now gets Wait (rule 6, "Stow while carrying … Otherwise Wait"). Before V those steps fell through to `resolveOffShip(s)`, which cues World:<nearLadder> from land.
  - Step 4 already gives this same Wait on the same path.
  - It is reachable only by swimming onto the isle with the ship anchored outside `Landing.MoorStuds`, or through a sink respawn while ashore.
  - The ReturnButton is hidden while carrying. The kid's way back is a swim (the ladder is cued once in the water) or Drop then Return.
  - Candidate for next_planned, with the existing LOW "a kid far from the ship": in rule 6, Stow while carrying on land and not moored at the isle → `resolveOffShip(s)`.
- **LOW, accepted: HudController #2 widens the documented LOW risk.** "A kid far from the ship during steps 3-4" now also covers step 4 with no chest. A reset ashore at step 4 leaves the chest on the ground, and the kid is at HarborSpawn with the finder hidden, because the ship is still moored at the isle. The ReturnButton still boards them. V22 updates the Risk text, and the fix stays in next_planned.
- **Document precision, fixed in V8 with no code impact.** The old sentence "Chest reaches rule 4 only while moored at the isle" missed one case: step 3 with a chest already on the rack. That lasts until the next tickTreasure (HasChest). The "(a carrier cannot hold the helm)" clause is also restated, because after V a carrier is Stow, never Chest.
- **Placement of reviewer check (a).**
  - Part A is the only call that reaches step 5 moored at the isle. No DevHooks op moves a ship, so a Game Master drill would have to sail there itself. The check therefore rides Part A as step 8b.
  - Cost: +18 rounds (85 → 103) and about +12 min (54 → 66).
  - Side effects in Part A:
    - V becomes a two-chest value. The Proof's "V is at least 50" still holds.
    - Step 10's lid pop takes 1.9 s.
    - Step 8b reads parts 183 and welds 176.
  - Part B, call 3 and drills T0-T14 are unchanged.
- **Compass and cue for a carrier at steps 1-2 and 5-6.** CourseService keeps the step's bearing (Isle or Home) while the cue points at the hatch. That is a bearing, not a second guide cue. An empty-handed step 5 already works this way today (compass Home, cue World:HelmPedestal). The one-cue rule holds, and nothing changes.
- **No U3 row count to update.** The document never states one: a grep for "20", "U3 rows" and "treasure rows" finds no count. So nothing was changed to 28; V8 now states 28.

Verify (luau-scripter; the Game Master checks):
- **Scripter B, GuideRules.**
  - The V block replaces GuideRules.luau:457-467 by plain find, with exactly one match. `--!strict` stays line 1.
  - The M2 checks, with the 8 V rows appended (V20), run in Edit against unparented clones with the live Balance and Content. Expect `0 failed` over the fight rows, the 28 treasure rows (20 U3 + 8 V), the treasure loop check, coach, cannonSide, CannonMath and the inboard route.
  - GuideRules.validate() and GuideTrailRules.validate() are empty. The GuideRules check returns `0 failed`.
  - loadstring still compiles GuideRules with +110 extra top-level locals.
- **Scripter B, HudController.**
  - CARGO gains `StowChestStepId = "StowChest"`.
  - hideFinder and the CargoCount branch match the V block. script_grep finds `refreshMarker() -- [review c11 #2]` exactly once.
  - loadstring compiles it with +34 extra top-level locals (peak 166; the Build Order floor of +10 holds).
- **Scripter A, CourseService.**
  - script_grep for `ISLE_STEP_LAST|HOME_STEP_FIRST|CHEST_STEP|STOW_STEP` returns 0 hits.
  - `ISLE_FLOWS`, `CHEST_FLOWS` and `HOME_FLOWS` are each declared once, and `--!strict` stays.
  - Re-run the M2 checks (the GuideRules side is unchanged) as its lockstep read.
- **Scripter A, TreasureSpawner.**
  - The block matches the V code.
  - Run a read-only Edit chunk over `CollectionService:GetTagged("ChestSpawn")`. The max flat distance from `Balance.Landing.IsleMoorPoint` must be 160 (ChestSpawn4), which is at most 170 (250 − 80).
- **Both scripters.**
  - `stylua --check` and Selene are clean on the 4 touched files.
  - There is no `wait(`, `spawn(` or `TODO`.
  - The 4 scripts that must stay identical (GuideView, GuideTrail, GuideTrailRules, ShipwrightController) still match mirror 11a's `.mirror-manifest.json` hashes.
- **Game Master.**
  - Mirror 11b and mirror-gate must PASS:
    - no S0-S3 finding (the schema is untouched);
    - remote-audit still has 6 handlers and 6 callers (no remote is touched).
  - Boot a play session on the Memory store with no Dev attribute. get_console_output must show no error and no `TreasureSpawner:` line.
  - The re-review scope is the four diffs against mirror 11a plus this patch list: client scope for scripter B, cargo scope for scripter A.
  - Part A step 8b (step 7c) proves #1 in play.
  - The compass reads prove CourseService's output is unchanged: Part A steps 2, 4, 4b and 9, and drill T2.

Routing:
- luau-scripter B: GuideRules (the V15 GuideRules block; the V20 rows are in the M2 checks it runs) and HudController (the three V15 HudController blocks).
- luau-scripter A: CourseService (the two V15 CourseService blocks) and TreasureSpawner (the V15 TreasureSpawner block).
- The two scripters touch different files and can run in parallel. After them comes the luau-reviewer re-review, and then the playtester's GuideRules and M2 checks, unchanged apart from the 8 rows. No world-builder or ui-designer work is needed.
- Report path: gamemaster/reports/cycle-011/roblox-architect-v.md (the Game Master files this message verbatim).

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
