=== REVIEW REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-reviewer-r2.md
Architecture: gamemaster/architecture.md (M2 Fight, amended after round 1: Ai.EntryTimeoutSeconds 30, GuideTrailRules M2 inboard-detour text, playtester sweep text)
Task: review round 2 of cycle 9 (M2 Fight). Re-check the five round-1 code fixes (HudController, AiShipService, Balance, HelmService, SeatStation) and judge the scripter's two new observations about AiShipService's Approach (luau-scripter-fix1.md ISSUES #1 and #2).
Scope: FOCUSED re-review, taken deep on the approach — 5 changed scripts checked. AiShipService was read in full (643 lines). The other four were read as their full diff against the pre-fix tree (scratchpad/fix1r1/pre), with every hunk in context. ShipController.stepShip and setAiIntent, ShipMath, CannonMath.aimAt, the Sparring route in Content and GuideView's fight snapshot were read as the approach's integration points. The cannon pivots of the Sloop template were inspected read-only. 14 integration points checked. Out of scope: everything byte-identical to round 1 (21 scripts, djb2 unchanged), world geometry, and UI visuals.
Completeness: every in-scope script and hunk was read to its end, and the counts match. Studio djb2, bytes and lines equal the mirror (.mirror-manifest.json at 2026-09-27T18:25:43Z) for all 26 scripts, recomputed in Edit. `--!strict` is on line 1 of all 26. The only differences from the pre-fix tree are the five reviewed fixes.
Play session: none (get_studio_state: Edit). Every read was in Edit and read-only. The runtime claims below come from a kinematic twin of the code (see #1) and from the scripter's two in-Studio observations. They were not re-run in Studio.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit 0 (handlers 3, callers 3), exploit-lint 0 (26 files), content-lint 0, schema-guard skipped (M2 is session-only), selene 0, stylua 0; blocking 0. There is nothing to judge.
- The replacement code in #1 was applied to a scratch copy of the mirror. The vendored StyLua (`--check`, gamemaster/stylua.toml) and Selene (gamemaster/selene.toml) both exit 0 on it. It adds no remote, DataStore call, product id or asset id, so the regex gates see no change.

ISSUES: 2 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 1)

#1 [HIGH]: The practice ship cannot come alongside. It orbits the duel point until the 90 s respawn, sails through the player's hull from the far side, and anchors where its broadside cannot bear. This covers scripter-fix1 ISSUES #1 and #2: both are confirmed.
Location: ServerScriptService.Services.AiShipService:427-467 (approach), :122-126 (turnDiameter), :48-57, :264-282, :319-329; ServerScriptService.Services.ShipController:204-206 and :226; ReplicatedStorage.Shared.Config.Balance:423-424 and :434-440   (mirror: ServerScriptService/Services/AiShipService.luau:430, ServerScriptService/Services/ShipController.luau:206, ReplicatedStorage/Shared/Config/Balance.luau:423)
Expected: the practice ship "comes alongside 70 studs off and anchors" (architecture.md:573), reaches Duel by sailing, and "fires back about every 6 s" (walkthrough step 5). The loss drill needs its hits (step 9). The side step is there to keep it off your centre line (KeepAwayStuds: "never closer than 40 across your beam"). The architecture's own risk register flags this: "HIGH [M2]: the practice ship's approach. A 126-stud turn radius ... can leave the AI circling" (architecture.md:6176).
Actual: the code matches the spec text. The spec's steering cannot work with this hull's turn, for three reasons.
- (a) It orbits P. This is scripter #1: the approach ended at the exact duel point (-70, 0) with 60/60, the respawn's signature.
  - At PatrolSailNotch 1 the hull turns 5.45°/s. Its hard-turn circle has radius R = 126, and one lap takes 66 s.
  - Steering by heading keeps full rudder while |rel| > SteerHardDeg 20°. At a point on that circle the bearing to a carrot inside it never drops below 90° − asin(ρ/R), where ρ is the carrot's distance from the circle's centre.
  - So whenever P lies within R·sin 70° = 118 studs of the centre, the hull orbits P forever. After ApproachTimeoutSeconds (90), respawnAtDuelPoint replaces it at P with 60/60. That throws away any hits already landed.
  - Round 1's reasoning ("P lies 130 studs from E, outside that circle, so P is always reachable") covers only an E at the exact centre. P is reached from anywhere after the side step, after a "passed" E, or when there is no E, and it orbits in all of those cases. The twin's traces show exact 66 s laps with P 58 studs from the lap's centre.
  - The entry timeout itself is correct: the line-459 condition drops E at 30 s. The side-step carrot has no timeout. It moves with the hull (the hull's own local Z), so it is never "reached", and the band can be re-entered on every lap.
  - Only startApproach restarts the approach clock and E: Patrol finds a target, or onHit arrives with no duel target. Inside Approach nothing restarts it. A target that goes invalid and valid again does restart it (anchor raised and dropped, or a harness pivot), and that is by design.
- (b) It crosses the hull. This is scripter #2: ship-local (24,-51), then (-4, 1), then Duel at (-52, 34).
  - The side step always aims at P's side: `stepOut = side * (...)` at the AI's own local Z (line 452).
  - An AI inside the band on the far side (X·s < 0) is therefore sent perpendicular, straight across the target's centre line, at its current Z. Alongside the hull (|Z| < ~64) that is through the hull.
  - The 126-stud radius makes it worse. At (24,-51), heading aft, turning toward its own side would have passed the hull at X ≈ +35. Turning across, as the side step asks, passes it at X ≈ 13.
- (c) It anchors at any heading. Line 443 anchors on arrival within ArriveStuds whatever the heading.
  - Verified in Edit: the Sloop's four cannon pivots face straight outboard (±X in HullRoot space), and Balance.Cannon.YawLimitDeg is 24. fireAt clamps the yaw (line 415).
  - An AI anchored more than about 45° off parallel to its target misses every shot. That covers a bow-on AI, or one at a steep angle.
  - The respawn path spawns it parallel (`CFrame.lookAt(duelPoint, duelPoint + forward)`, line 370), but a sailed arrival is parallel only when it came in along the E→P lane.
Impact:
- Twin results, 3,000 approaches each, current code. The "realistic" set anchors you where the fight chain leads: 60-150 studs into SparringWaters from the lane exit, heading for the centre. The AI starts anywhere on its patrol hexagon.
  - 90 s respawn: 25% realistic, 48% patrol-uniform, 36% anywhere. The median for sailed arrivals is 36-47 s.
  - Through the player's hull: 29% / 36% / 26%. Of the realistic crossings, 360 of 431 started more than 90 studs away, so they could have been avoided.
  - Sailed arrivals whose broadside can hit the player: 34% / 32% / 40%. The rest cannot return fire: no "fires back", and the loss drill never gets its holes.
  - Walkthrough step 2's `dist 60..85` holds in only 29% / 19% / 23% of sailed arrivals, so the computer-player would raise HIGH on a correct build.
- For a child this means:
  - up to 90 s spent watching a ship circle;
  - a ship that sails through theirs;
  - a teleport that undoes the hits they already landed (round-1 core #2);
  - in about two thirds of duels, a practice ship that never shoots back.
Evidence and tools:
- The orbit bound is proved above. Two in-Studio observations match it: round 1 (scripter-a #3, 1 of 2 runs orbited) and this round (1 of 2 ended in the respawn). The crossing was observed in Studio this round.
- Twin: scratchpad/r2sim/sim2.mjs (the session scratchpad, under C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/).
  - It ports ShipController.stepShip exactly: speed ramps, turnRate with MinTurnFactor, the out-of-bounds rule, and HeadingDeg published at 5 Hz. It also ports AiShipService's 4 Hz think, duelGeometry, entryPoint, reachedOrPassed, the leash and steerTo, and uses the Balance values.
  - The Dubins path lengths were unit-tested.
  - Re-run the current code: `KINDS=real,patrol,anywhere node sim2.mjs 3000 '[["spec",{}]]'`. Re-run the proposal: `ARRIVE=30 TURN_SCALE=3 KINDS=real,patrol,anywhere node sim2.mjs 3000 '[["final",{}]]'`.
- Why a steering rule alone cannot fix this: seven controllers were tried at the current agility. They were circle-escape, keep-out brake, lane pursuit, vector field, holding circle, heave-to, and a receding-horizon Dubins planner with the keep-out and leash. None got the realistic respawn rate below 16%.
  - The shortest path to P arriving parallel has a median of about 900 studs, even ignoring the keep-out and the leash (about 1,000 with them). That is 75-85 s at 12 studs/s, because near the target a correct arrival needs most of a 792-stud lap.
  - The binding constraint is the ship's turn, not the controller.
Fix: architect first, then luau-scripter.
- The architect amends Approach, ShipController step 3/6 and the Balance rows (text below).
- The architect also confirms the three new tunables and the ArriveStuds value. The twin supports TurnRateScale 3. TurnRateScale 2 leaves 3.5% respawns and 14% crossings.
- Then the luau-scripter applies hunks 1-11 in one pass, Balance first. With TurnRateScale nil, ShipController.stepShip errors inside its pcall and every AI ship stops.
- Twin result of these exact hunks (the line-for-line port "final"), realistic / patrol / anywhere:
  - 90 s respawn: 0 of 9,000.
  - Median to Duel 25.3 / 24.8 / 26.4 s; p99 50.9 / 52.3 / 56.5 s.
  - Through the hull: 4.6% / 5.5% / 4.2%. See #2: most of these start with the AI already beside you.
  - Broadside can bear at anchor: 100%.
  - `dist` 60..85: 91% / 92% / 90% (55..95: 97.4% realistic).
  - No out-of-bounds in the realistic set.
- TurnRateScale 3 alone, with the spec code unchanged, already gives 0% respawns. It still leaves 7-11% crossings and only 73-75% can-bear. The CrossClearStuds and SettleDeg rows (hunk 3) with hunks 6 and 8-11 close those.

Architect text:
- architecture.md:2154-2158, current:
```text
  - The carrot:
    - while the AI's X in the target's frame has |X| < `Ai.KeepAwayStuds` + 10, a side step at target CFrame * (s × (DuelRangeStuds + KeepAwayStuds), 0, AI local Z);
    - otherwise E, until within ArriveStuds or passed, or until the approach is `Ai.EntryTimeoutSeconds` old (cycle 9 review: a hull at hard rudder can orbit an E near the centre of its 126-stud turning circle, about 90 degrees abeam, and never reach or pass it; P lies 130 studs from E, outside that circle, so P is always reachable);
    - then P.
  - Within ArriveStuds of P: `setAiIntent(ship, 0, 0, true)`, and the state goes to Duel.
```
- Replacement:
```text
  - The carrot:
    - on the far side (the AI's X in the target's frame has the opposite sign to s) while |Z| < `Ai.CrossClearStuds`: a rounding point at target CFrame * (−s × DuelRangeStuds, 0, ±(CrossClearStuds + ArriveStuds)), at the end nearer the AI. The crossing to P's side is then always past the bow or stern, never through the hull (cycle 9 review round 2: the side step sent a far-side AI straight across the hull);
    - else, while |X| < `Ai.KeepAwayStuds` + `Ai.SideStepMarginStuds`, a side step at target CFrame * (s × (DuelRangeStuds + KeepAwayStuds), 0, AI local Z);
    - otherwise E, until within ArriveStuds or passed, or until the approach is `Ai.EntryTimeoutSeconds` old;
    - then P.
  - Within ArriveStuds of P it settles. Sail 0, and full rudder toward whichever is nearer, the target's heading or its reverse, until within `Ai.SettleDeg`. Then `setAiIntent(ship, 0, 0, true)`, and the state goes to Duel. AiState stays Approach while it settles.
    - Why: the cannons yaw only Cannon.YawLimitDeg, so an AI anchored at an angle cannot hit back.
    - A ship at rest still turns at Ship.MinTurnFactor × TurnRateScale (9°/s).
  - AI ships turn `Ai.TurnRateScale` times faster than player ships (ShipController step 3): a 42-stud hard-turn radius at half sail.
    - At 1 the 126-stud circle is larger than the duel geometry. Steering by heading keeps full rudder round any carrot within R·sin(90° − SteerHardDeg) = 118 studs of the circle's centre, so the hull orbited P until the 90 s respawn in about a quarter of approaches (cycle 9 review round 2).
```
- architecture.md:1013, step 3: append `, times Ai.TurnRateScale on an AI ship (OwnerUserId 0) [M2]`.
- architecture.md:1017, roll: `- rad(BankPerTurnDeg)*clamp(turn/maxTurn, -1, 1)`.
- architecture.md:2445: `1 / 30 / 190` and "half sail (12 studs/s, turn radius 42 with TurnRateScale 3); a waypoint counts within 30; …".
- New Balance-table rows:
  - `Ai.TurnRateScale [M2] | 3 | ShipController, AiShipService`;
  - `Ai.CrossClearStuds [M2] | 70 | AiShipService`;
  - `Ai.SettleDeg [M2] | 15 | AiShipService`.
  - The meanings are as in hunks 1 and 3.
- architecture.md:5876, walkthrough step 2: `dist 55..95` (97% in the twin; 60..85 holds 91%). Add the read "the practice ship's HeadingDeg within Ai.SettleDeg of yours, mod 180".
- architecture.md:1562: "During Approach the practice ship rounds your bow or stern if it starts on your far side, then comes in on the side nearer the centre."
- architecture.md:2146: "126-stud turn radius" becomes "42-stud turn radius".
- architecture.md:6176-6183, the risk register: add "AI turn rate scaled (Ai.TurnRateScale), far-side rounding, settle to parallel". Proof: "the review twin (0 respawns in 9,000) and M2 walkthrough step 2".

Hunk 1 — Balance (ReplicatedStorage.Shared.Config.Balance:423-424)
Current code:
```lua
		PatrolSailNotch = 1, -- half sail: 12 studs/s, turn radius 126
		ArriveStuds = 40, -- a waypoint, the entry point or the duel point counts within this
```
Replacement code (paste as-is):
```lua
		PatrolSailNotch = 1, -- half sail: 12 studs/s, turn radius 42 (TurnRateScale 3)
		-- The practice ship turns this many times faster than a player ship (ShipController). At 1
		-- its 126-stud hard-turn circle is larger than the duel geometry (P 70 off your beam, a full
		-- circle 66 s): it orbited P until the 90 s respawn (cycle 9 review round 2).
		TurnRateScale = 3,
		ArriveStuds = 30, -- a waypoint, the entry point or the duel point counts within this
```

Hunk 2 — Balance (:434-436)
Current code:
```lua
		-- A waypoint or entry point counts as passed once it lies more than this off the bow within
		-- two turn radii (2 x Ship.SailSpeeds[max] / rad(Ship.MaxTurnDegPerSec), about 252 studs).
		PassedWaypointDeg = 100,
```
Replacement code (paste as-is):
```lua
		-- A waypoint or entry point counts as passed once it lies more than this off the bow within
		-- two turn radii (2 x Ship.SailSpeeds[max] / rad(Ship.MaxTurnDegPerSec) / TurnRateScale,
		-- about 84 studs).
		PassedWaypointDeg = 100,
```

Hunk 3 — Balance (:440)
Current code:
```lua
		EntryTimeoutSeconds = 30,
```
Replacement code (paste as-is):
```lua
		EntryTimeoutSeconds = 30,
		-- A practice ship on the far side of your ship, within this of your centre fore or aft, runs
		-- on past your bow or stern on its own side before it crosses to the duel side: it never
		-- sails through your hull (the Sloop hull is 64 studs long).
		CrossClearStuds = 70,
		-- At the duel point it turns to within this of your heading (either way) before it anchors,
		-- so its broadside bears (its cannons yaw only Cannon.YawLimitDeg).
		SettleDeg = 15,
```

Hunk 4 — ShipController (ServerScriptService.Services.ShipController:204-206)
Current code:
```lua
	-- 3. Turn from the rudder (none while anchored or halted).
	local maxTurn = math.rad(shipProps.MaxTurnDegPerSec)
	local turn = if stopped then 0 else ShipMath.turnRate(state.rudderNotch, state.speed)
```
Replacement code (paste as-is):
```lua
	-- 3. Turn from the rudder (none while anchored or halted). [M2] An AI ship turns
	-- Ai.TurnRateScale times faster (cycle 9 review round 2).
	local maxTurn = math.rad(shipProps.MaxTurnDegPerSec)
	local turnScale = if state.isPlayerShip then 1 else Balance.Ai.TurnRateScale
	local turn = if stopped
		then 0
		else ShipMath.turnRate(state.rudderNotch, state.speed) * turnScale
```

Hunk 5 — ShipController (:226). This keeps the AI's lean at BankPerTurnDeg. Player ships never exceed maxTurn, so they are unchanged.
Current code:
```lua
		- math.rad(shipProps.BankPerTurnDeg) * turn / maxTurn
```
Replacement code (paste as-is):
```lua
		- math.rad(shipProps.BankPerTurnDeg) * math.clamp(turn / maxTurn, -1, 1)
```

Hunk 6 — AiShipService (ServerScriptService.Services.AiShipService:53-55, type AiState)
Current code:
```lua
	approachStartedAt: number,
	entryDone: boolean,
	lastFireAt: number,
```
Replacement code (paste as-is):
```lua
	approachStartedAt: number,
	entryDone: boolean,
	settling: boolean, -- within Ai.ArriveStuds of P: turning parallel to the target, then anchoring
	lastFireAt: number,
```

Hunk 7 — AiShipService (:122-126, turnDiameter; used by reachedOrPassed)
Current code:
```lua
-- Two turn radii at full speed: 2 x Ship.SailSpeeds[max] / rad(Ship.MaxTurnDegPerSec).
local function turnDiameter(): number
	local shipProps = Balance.Ship
	return 2 * shipProps.SailSpeeds[#shipProps.SailSpeeds] / math.rad(shipProps.MaxTurnDegPerSec)
end
```
Replacement code (paste as-is):
```lua
-- Two turn radii at full speed: 2 x Ship.SailSpeeds[max] / rad(Ship.MaxTurnDegPerSec), for a ship
-- that turns Ai.TurnRateScale times faster (ShipController scales every AI ship's turn).
local function turnDiameter(): number
	local shipProps = Balance.Ship
	local maxTurnRad = math.rad(shipProps.MaxTurnDegPerSec) * Balance.Ai.TurnRateScale
	return 2 * shipProps.SailSpeeds[#shipProps.SailSpeeds] / maxTurnRad
end
```

Hunk 8 — AiShipService (:268-270, backToPatrol)
Current code:
```lua
	ship:SetAttribute("AiState", STATE_PATROL)
	state.entryDone = false
	state.waypointIndex = nearestWaypoint(state.route, state.hullRoot.Position)
```
Replacement code (paste as-is):
```lua
	ship:SetAttribute("AiState", STATE_PATROL)
	state.entryDone = false
	state.settling = false
	state.waypointIndex = nearestWaypoint(state.route, state.hullRoot.Position)
```

Hunk 9 — AiShipService (:279-281, startApproach)
Current code:
```lua
	state.approachStartedAt = now
	state.entryDone = false
	state.lastFireAt = now
```
Replacement code (paste as-is):
```lua
	state.approachStartedAt = now
	state.entryDone = false
	state.settling = false
	state.lastFireAt = now
```

Hunk 10 — AiShipService (:325-327, spawnShip's state)
Current code:
```lua
		approachStartedAt = 0,
		entryDone = false,
		lastFireAt = 0,
```
Replacement code (paste as-is):
```lua
		approachStartedAt = 0,
		entryDone = false,
		settling = false,
		lastFireAt = 0,
```

Hunk 11 — AiShipService (:427-454, approach: from its header comment to `elseif not state.entryDone then`). The entry-point block and `steerTo` below it (455-467) are unchanged.
Current code:
```lua
-- Approach: a side step while the AI lies within Ai.KeepAwayStuds + Ai.SideStepMarginStuds of the
-- target's centre line, else the entry point until reached or passed, then the duel point. Within
-- Ai.ArriveStuds of P it anchors and duels.
local function approach(state: AiState, now: number)
	local _, targetShip = targetOf(state)
	local targetRoot = if targetShip then findPart(targetShip, "HullRoot") else nil
	if targetRoot == nil then
		backToPatrol(state)
		return
	end
	if now - state.approachStartedAt > Balance.Ai.ApproachTimeoutSeconds then
		respawnAtDuelPoint(state, targetRoot)
		return
	end
	local duelPoint, forward, side = duelGeometry(targetRoot)
	local position = state.hullRoot.Position
	if flatDistance(position, duelPoint) <= Balance.Ai.ArriveStuds then
		ShipController.setAiIntent(state.ship, 0, 0, true)
		state.ship:SetAttribute("AiState", STATE_DUEL)
		return
	end
	local ai = Balance.Ai
	local aiLocal = targetRoot.CFrame:PointToObjectSpace(position)
	local carrot = duelPoint
	if math.abs(aiLocal.X) < ai.KeepAwayStuds + ai.SideStepMarginStuds then
		local stepOut = side * (ai.DuelRangeStuds + ai.KeepAwayStuds)
		carrot = (targetRoot.CFrame * CFrame.new(stepOut, 0, aiLocal.Z)).Position
	elseif not state.entryDone then
```
Replacement code (paste as-is):
```lua
-- Approach (cycle 9 review round 2): on the far side of the target, alongside its hull (within
-- Ai.CrossClearStuds of its centre fore or aft), a rounding point on the AI's own side past the
-- nearer end, so it never crosses the target's hull; else a side step while the AI lies within
-- Ai.KeepAwayStuds + Ai.SideStepMarginStuds of the target's centre line; else the entry point until
-- reached, passed or Ai.EntryTimeoutSeconds old; then the duel point. Within Ai.ArriveStuds of P it
-- drops sail and turns to within Ai.SettleDeg of the target's heading (either way), so its
-- broadside bears, then anchors and duels.
local function approach(state: AiState, now: number)
	local _, targetShip = targetOf(state)
	local targetRoot = if targetShip then findPart(targetShip, "HullRoot") else nil
	if targetRoot == nil then
		backToPatrol(state)
		return
	end
	if now - state.approachStartedAt > Balance.Ai.ApproachTimeoutSeconds then
		respawnAtDuelPoint(state, targetRoot)
		return
	end
	local ai = Balance.Ai
	local duelPoint, forward, side = duelGeometry(targetRoot)
	local position = state.hullRoot.Position
	if state.settling or flatDistance(position, duelPoint) <= ai.ArriveStuds then
		state.settling = true
		local heading = numberAttribute(state.ship, "HeadingDeg")
		local targetHeading = ShipMath.bearingDeg(Vector3.zero, forward)
		local rel = ShipMath.relDeg(heading, targetHeading)
		local relAstern = ShipMath.relDeg(heading, targetHeading + 180)
		if math.abs(relAstern) < math.abs(rel) then
			rel = relAstern
		end
		if math.abs(rel) <= ai.SettleDeg then
			ShipController.setAiIntent(state.ship, 0, 0, true)
			state.ship:SetAttribute("AiState", STATE_DUEL)
		else
			local rudder = Balance.Ship.RudderNotchMax * math.sign(rel)
			ShipController.setAiIntent(state.ship, 0, rudder, false)
		end
		return
	end
	local aiLocal = targetRoot.CFrame:PointToObjectSpace(position)
	local carrot = duelPoint
	if aiLocal.X * side < 0 and math.abs(aiLocal.Z) < ai.CrossClearStuds then
		local endZ = (if aiLocal.Z >= 0 then 1 else -1) * (ai.CrossClearStuds + ai.ArriveStuds)
		carrot = (targetRoot.CFrame * CFrame.new(-side * ai.DuelRangeStuds, 0, endZ)).Position
	elseif math.abs(aiLocal.X) < ai.KeepAwayStuds + ai.SideStepMarginStuds then
		local stepOut = side * (ai.DuelRangeStuds + ai.KeepAwayStuds)
		carrot = (targetRoot.CFrame * CFrame.new(stepOut, 0, aiLocal.Z)).Position
	elseif not state.entryDone then
```
Proof of the hunks:
- scratchpad/r2patch/hunks.mjs holds the 11 pairs and apply.mjs applies them to a copy of the mirror (scratchpad/r2patch/tree).
- Every current block matches exactly once. Balance goes 457→469 lines, ShipController 448→452 and AiShipService 643→669. StyLua `--check` and Selene both exit 0.
- Three or more edits land in AiShipService, so per luau-notes the scripter may rewrite the whole Source from the patched copy instead. After the write, the djb2 must equal that of scratchpad/r2patch/tree/ServerScriptService/Services/AiShipService.luau.

Verification (roblox-playtester / computer-player, after the fix):
- Fight walkthrough step 2, three times, with the practice ship starting from different patrol legs:
  - `state=Duel` within 45 s each time;
  - the practice ship's ship-local position at Duel is never exactly (±70.0, 0), the respawn's signature;
  - its HeadingDeg is within 15° of yours, mod 180;
  - `dist` is 55..95.
- During each approach, sample the AI's HullRoot in your HullRoot's space every 2 s. No sample may have |X| < 20 with |Z| < 64 (hull overlap), unless the AI was already that close when you anchored.
- Step 5: within 3 fire intervals after your first hit, the practice ship's ball lands, and `holes` reaches ≥ 1.

#2 [LOW]: A residual hull overlap remains when the practice ship is already beside you as the approach starts, and Patrol still passes through ships it is not duelling.
Location: ServerScriptService.Services.AiShipService:495-513 (patrol) and the approach's first seconds   (mirror: ServerScriptService/Services/AiShipService.luau:495)
Expected: the practice ship never visibly sails through a player's ship.   Actual:
- With #1's fix, 4.2-5.5% of twin approaches still overlap the target's hull at some point.
- In the realistic set, 53 of 72 of those started with the AI within 90 studs of the target. You anchored on or next to its patrol leg, which passes within about 45 studs of the typical anchoring spot, and at 12 studs/s it cannot stop in time.
- Patrol steers by waypoints only, and AiShips vs Ships do not collide by design. So it also sails through any ship that is not its duel target: a pre-tutorial player anchored in the zone, or your ship before the next think picks it as the target.
Impact: cosmetic (no collision, no damage; DeckFollow ignores AiShips, per round 1). A child can still see a ship pass through theirs, in about 1 fight in 20.
Fix: architect. Decide whether to accept this. If not, the smallest spec-consistent options are:
- (i) While `nearestTarget` returns a ship within 90 studs, patrol at sail 0 with the rudder turning away from it.
- (ii) Add `Ai.KeepAwayStuds` avoidance to patrol for every anchored player ship. The twin's brake variant cut overlaps to about 1-2%, but it stalled the approach (4-21% respawns), so it is not recommended without more work.
There is no code change until the architect decides.

KID SAFETY:
- Paid grants: no purchases in the place. script_grep "PurchaseFinished" finds 0 matches, and a Studio source scan finds no PromptProductPurchase or PromptGamePassPurchase.
- ProcessReceipt count: 0. No products are sold (script_grep "ProcessReceipt": 0 matches).
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none. The Edit scan finds 0 TextBox under Workspace, ReplicatedStorage, ServerStorage, StarterGui, StarterPlayer, ServerScriptService, Lighting and ReplicatedFirst.
- Client-supplied amount/reward/position/outcome: none.
  - script_grep FireServer finds exactly 3 sites, all in HudController. By Source line they are Helm_Command(index) at 554, Cannon_Command(index) at 623, and Ship_ReturnRequest() at 1401.
  - The round-1 fixes add no remote traffic. The aim repeat still sends only a CannonCommands index while AtCannon.
  - #1's code runs server-side and reads only server state.
  - The Edit scans find 0 Explosion, 0 Fire, and no TakeDamage, BreakJoints, loadstring or GetDataStore in any script.

VERIFIED CORRECT:
- Security:
  - The three handlers are unchanged (djb2 equal to round 1): CannonService.onCannonCommand, HelmService.onHelmCommand and BoardingService's Ship_ReturnRequest. Each keeps RateLimiter first, then typeof/NaN/integer/range, the character guard, and the owner/Sinking/state gates.
  - HudController's new code (824-880, 953-986, 1175-1177) fires nothing new.
  - The prompt filter only hides prompts. It re-enables only the ones it hid (applyFilter unchanged), and the server still refuses a Sinking ship at every handler (HelmService:263, BoardingService:301/337, CannonService:146, HullService:233).
- Round-1 fixes, each diffed against its reviewed replacement block:
  - Client #1 (HudController 824-880). The hold also ends on the pressing InputObject's End/Cancel. stopAimRepeat(commandIndex) stops only a matching heldIndex (633-638), so a second finger's aim is not cut by the first finger's release. The watch disconnects itself on End, and a tap that ended before the handler ran stops at once.
  - Client #2 (HudController 953-986, 1175-1177). The berth and ship branches both refuse a Sinking ship, and refilterAll runs on your ship's Sinking edge only (never per tick).
  - Core #1 (AiShipService 604-617). A Sinking AI keeps AiState Sinking and its halted notches, and only drops DuelTargetUserId and Provoked.
  - Core #2 (AiShipService 454-465, Balance 438-440). E is dropped at `now - approachStartedAt > 30`. approachStartedAt is set only in startApproach (279) and is 0 at spawn (325).
  - Integration #1 (HelmService 158-161, 321-325; SeatStation 288-292).
    - The helm now waits for the weld and then hands back unplaced on a Sinking ship. This is the same order as SeatStation's tryExit (143-149).
    - handBack is `task.defer(handBackNow, player)`, scheduled before the synchronous unseat/destroySeatWeld. By the deferred resumption the weld is gone, and handBackNow's `AssemblyRootPart == root` and `CanSetNetworkOwnership` guards hold.
    - Both helpers are defined above their callers (HelmService 94/114, SeatStation 74/93).
- Data: nothing in scope. M2 is session-only, with no DataStore, schema or ProcessReceipt.
- Memory and lifecycle:
  - The round-1 fixes add one connection: HudController's per-press `input.Changed` watch, which disconnects on the input's End/Cancel. There are no new tables.
  - #1's new `settling` field is set in spawnShip, startApproach and backToPatrol. That covers every path into and out of Approach.
  - respawnAtDuelPoint builds a fresh state, and onShipDespawning drops `_ai[ship]` (595). No new connection or thread is added.
- Cross-system:
  - Client consumers of the approach:
    - GuideView reads the practice ship's side only once `AiState == Duel` (GuideView 790-797). Before that it predicts s from the centre. #1's settle keeps AiState Approach until anchored, so the cue never flips early.
    - No client script reads Ai.ArriveStuds, and nothing but ShipController calls ShipMath.turnRate (grep).
    - ShipController's `isPlayerShip` is false for AI ships: OwnerUserId 0 is set in spawnAi step 3, before goLive → attach. setAiIntent already relies on this.
  - The architecture's client #3 text landed at architecture.md:1691-1694 and 5838-5842.
  - Balance is deep-frozen. The new rows are read only by ShipController and AiShipService, both of which require Balance.
- Conventions: `--!strict` is on all 26 scripts, and only task.* is used. #1 adds no magic number: TurnRateScale, CrossClearStuds and SettleDeg are new Balance.Ai rows, and 180 is the reverse heading. Names are descriptive.
- Scripter's ISSUES #3 (the MCP mouse fires the button's InputEnded even off the button): accepted. The new path's signal was observed (End at (1502,120) over HullGauge, and AimYawDeg held at 21), and the old path is kept as a second stop.
- Not confirmed:
  - All of #1's numbers come from the twin, and its limits are stated: it is kinematic, has no swell, and holds the target anchored and still. After the fix, the verification steps under #1 confirm it in play.
  - The look of a 42-stud turn and of turning at rest (9°/s) needs a computer-player screen capture during step 2.
  - Client #1 on a real touch screen is a device test; the MCP cannot show it.
  - The Sinking helm exit and the ejected-occupant hand-back (integration #1) were read statically only. Check them in the M2 loss drill: sink while seated at the helm, then on the Server `HumanoidRootPart:GetNetworkOwner()` equals the player within 1 s, with no "placed, not handed back" line.

WAITING ON AIDEN:
- None

FIX ORDER:
1. #1's architect text (Approach, ShipController steps 3 and 6, Balance rows, walkthrough step 2).
2. luau-scripter applies Balance hunks 1-3 first, then ShipController hunks 4-5 and AiShipService hunks 6-11, in one pass. ShipController and AiShipService read Ai.TurnRateScale, and a nil row stops every AI ship.
3. Mirror, then mirror-gate.
4. luau-reviewer: a FOCUSED re-review of the three scripts.
5. roblox-playtester and computer-player run the step-2 and step-5 checks listed under #1.
- #2 waits on the architect's decision and does not block.

VERDICT: NEEDS FIXES
