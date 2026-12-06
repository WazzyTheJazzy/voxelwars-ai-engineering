=== REVIEW REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-reviewer-r3.md
Architecture: gamemaster/architecture.md (M2 Fight, with the round-2 architect text applied: lines 1013, 1017, 2130-2175, 2450-2455, 5884, 6186)
Task: review round 3 of cycle 9 (M2 Fight). This is a FOCUSED re-review of fix round 2 (luau-scripter-fix2.md), which applied hunks 1-11 of luau-reviewer-r2 #1 [HIGH] (the practice ship cannot come alongside).
Scope: FOCUSED. 3 scripts were read. AiShipService (669 lines) and ShipController (452 lines) were read in full. Balance was read as its full diff, plus lines 70-97 (Ship) and 395-469 (Ai, through its last line). 12 integration points were checked: ShipMath.turnRate/bearingDeg/relDeg; the ShipRegistry.spawnAi → setSpawnAttributes → goLive order; ShipController.setAiIntent; onHit; clear; respawnAtDuelPoint; the onHeartbeat snapshot; patrol's reachedOrPassed; GuideRules' R; the client readers of HeadingDeg; the CourseService HeadingDeg read; the three FireServer sites. Out of scope: the 23 byte-identical scripts, world geometry, UI visuals, and r2 #2 [LOW] (decided; not re-raised).
Completeness: every in-scope script and hunk was read to its end, and the counts match. In Edit I recomputed djb2, bytes and lines for all 26 Studio scripts. All 26 equal the repo mirror (.mirror-manifest.json at 2026-09-27T19:37:33Z) and my r2patch tree. All 26 are `--!strict`. The pre-fix tree (scratchpad/fix2r2/pre) holds the round-2 hashes 2614760724 / 1283141074 / 3557725570.
Play session: none (get_studio_state: Edit). Every read was in Edit and read-only. The runtime claims come from the scripter's in-play traces and from re-running the round-2 kinematic twin; nothing was re-run in Studio.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- remote-audit 0 (handlers 3, callers 3, purchaseRegions 0), exploit-lint 0 (26 files), content-lint 0 (26 files), schema-guard skipped (M2 is session-only), selene 0, stylua 0 dirty, blocking 0. There is nothing to judge.
- The #1 replacement block was applied to a scratch copy (scratchpad/r3patch/ServerScriptService/Services/ShipController.luau: djb2 81122484, 15459 B, 454 lines). The vendored StyLua `--check` (gamemaster/stylua.toml) passes, and Selene (gamemaster/selene.toml) reports 0 errors and 0 warnings. It adds no remote, DataStore call, product id or asset id.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: An AI ship's out-of-bounds turn still runs at the player-ship rate, one third of its own rudder rate
Location: ServerScriptService.Services.ShipController:212-219   (mirror: ServerScriptService/Services/ShipController.luau:212)
Expected: "Out of bounds, steer toward the bearing to (0,0,0) at the maximum rate" (architecture.md:1014). Since hunk 4, an AI ship's maximum rate is Ai.TurnRateScale × maxTurn (architecture.md:1013).
Actual: step 4 clamps the homing turn to the unscaled `maxTurn` (10°/s). At 12 studs/s an AI ship's recovery circle therefore has a radius of 69 studs, not 23, and the AI's own steering is suspended while it is out of bounds. This is round 2's own gap: hunk 4 scaled only the rudder turn, and the twin modelled the out-of-bounds turn the same way.
Impact: none in the realistic set, where the twin has 0 out-of-bounds runs in 3,000. It matters only at the zone's west edge (x −560 is 10 studs outside the leash). Twin, 3,000 runs per set (scratchpad/r3sim/edge.mjs), with the current code versus the replacement:
- edgeRadial (target 120-150 studs from the centre, bow within ±30° of radial, AI on the far side):
  - 8 approaches loop to the 90 s respawn (0.27%). With the replacement: 1.
  - The longest time out of bounds is 53.8 s. With the replacement: 15.3 s.
  - The farthest the AI gets from the centre is 369 studs. With the replacement: 289.
- farBeside: respawns 2 → 0.
- nearEdgeX: respawns 3 → 1.
- The loop is the leash pulling the far-side rounding point (at the end nearer the AI, pointing out of the zone) back inside the |Z| < 70 band, with E at the other end. Trace: T (−490, −324), heading 275, rounding → step → E → rounding every ~40 s, 48.8 s out of bounds.
- The standard sets are unchanged or better with the replacement:
  - real: identical;
  - patrol: max Duel 65.1 → 62.4 s;
  - anywhere: 80.3 → 61.3 s;
  - 0 respawns in all three either way.
- Player ships are unchanged (turnScale 1).
- The roll term already clamps turn/maxTurn to ±1 (hunk 5), so the lean stays at BankPerTurnDeg.
Fix: luau-scripter — replace ShipController step 4 with the block below, the next time ShipController is touched. It does not block this cycle. The Game Master then amends architecture.md:1014 (see #2).
Current code:
```lua
	-- 4. Out of bounds: steer toward (0,0,0) at the maximum rate and cap the speed.
	local position = state.hullRoot.Position
	if not stopped and isOutOfBounds(position, bounds) then
		local homeBearing = ShipMath.bearingDeg(position, Vector3.zero)
		local offset = math.rad(ShipMath.relDeg(math.deg(state.heading), homeBearing))
		turn = math.clamp(offset / dt, -maxTurn, maxTurn)
		state.speed = math.min(state.speed, Balance.World.OutOfBoundsMaxSpeed)
	end
```
Replacement code (complete block, paste as-is; `turnScale` is the step-3 local at line 207):
```lua
	-- 4. Out of bounds: steer toward (0,0,0) at the ship's maximum rate (an AI ship's is turnScale
	-- times a player ship's, as in step 3) and cap the speed.
	local position = state.hullRoot.Position
	if not stopped and isOutOfBounds(position, bounds) then
		local homeBearing = ShipMath.bearingDeg(position, Vector3.zero)
		local offset = math.rad(ShipMath.relDeg(math.deg(state.heading), homeBearing))
		local maxHomeTurn = maxTurn * turnScale
		turn = math.clamp(offset / dt, -maxHomeTurn, maxHomeTurn)
		state.speed = math.min(state.speed, Balance.World.OutOfBoundsMaxSpeed)
	end
```
After the write: ShipController djb2 81122484, 454 lines (the scratch copy named above).

#2 [LOW]: Four architecture lines disagree with the code as built (the code is right)
Location: gamemaster/architecture.md:1014, 2143, 5884, 6186 (and optionally 2159)
Expected: the text describes the built approach.   Actual:
- 2143 still says a waypoint counts as passed "within 252 studs (2R)". Hunk 7's turnDiameter is now 2 × 22 / (rad 10 × 3) = 84 studs, and Balance:438-440 says so.
- 5884 asks for the practice ship's HeadingDeg "within Ai.SettleDeg of yours, mod 180", but a correct build can anchor 15-17° off:
  - The settle reads HeadingDeg, which is published at Ship.AttributeHz 5.
  - On the first settle tick the hull is still turning with the approach rudder, at up to 16.4°/s.
  - A read of ≤ 15° can therefore trail the real heading by up to about 3.3°.
  - Twin (scratchpad/r3sim/std.mjs): 23 / 12 / 15 of 3,000 arrivals are over 15° (real / patrol / anywhere), with a maximum of 17.0°. None is over 18°, and the broadside bears in 100% (Cannon.YawLimitDeg 24).
  - The walkthrough would have the computer-player file a false HIGH in about 1 run in 150.
- 1014, step 4: "at the maximum rate" needs the AI scale once #1 lands.
- 6186, the risk register: it cites "0 respawns in 9,000". That is still true for the standard sets. It should also name the edge residual that #1 reduces.
Impact: documentation only. The only effect on play is 5884's possible false HIGH.
Fix: architect / the Game Master edits the text (no code):
- 1014: replace "at the maximum rate" with "at the maximum rate (times Ai.TurnRateScale on an AI ship [M2], as in step 3)".
- 2143: replace "within 252 studs (2R)" with "within about 84 studs (two AI turn radii at full speed: 2 × Ship.SailSpeeds[max] / (rad(Ship.MaxTurnDegPerSec) × Ai.TurnRateScale), AiShipService.turnDiameter)".
- 5884: replace "within Ai.SettleDeg of yours, mod 180" with "within 19° of yours, mod 180 (Ai.SettleDeg plus up to about 3° of HeadingDeg lag: the attribute is published at Ship.AttributeHz while the practice ship turns up to 16°/s)".
- 6186: after "(0 respawns in 9,000; 100% broadside can bear)", add "; residual: a target anchored near the zone's west edge with its bow or stern pointing out of the zone can still loop the practice ship to the 90 s respawn (13 of 9,000 adversarial twin approaches, 2 with the out-of-bounds turn scaled, review round 3)".
- 2159 (optional clarity): append "Once it starts settling it keeps settling, even if its glide (up to about 18 studs from 12 studs/s at Ship.Deceleration) carries it back out of ArriveStuds." The code does exactly this (`state.settling`, AiShipService:454-455).

KID SAFETY:
- Paid grants: no purchases in the place. script_grep "PurchaseFinished" finds 0 matches, and none of the three changed scripts contains PromptProductPurchase or PromptGamePassPurchase.
- ProcessReceipt count: 0. No products are sold (script_grep "ProcessReceipt": 0 matches).
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none. The Edit scan finds 0 TextBox in the place.
- Client-supplied amount/reward/position/outcome: none. script_grep FireServer finds the same 3 sites, all in HudController:
  - Helm_Command(commandIndex) at 506;
  - Cannon_Command(commandIndex) at 567;
  - Ship_ReturnRequest() at 1294.
  - The three changed scripts contain no OnServerEvent/OnServerInvoke. The new code reads only server state: the HeadingDeg the server writes, and the target's HullRoot CFrame.

VERIFIED CORRECT:
- Hunks 1-11 are exactly what landed:
  - `diff -u` of the Studio-identical mirror against scratchpad/fix2r2/pre shows only the 11 reviewed blocks. Balance +12 lines (hunks 1-3); ShipController +4 (hunks 4-5); AiShipService +26 (hunks 6-10, with hunk 11 as two diff chunks).
  - Each script matches r2patch/tree byte for byte (cmp), with djb2 1861464828 / 2424224472 / 289360793.
  - Every line cited here was re-read in Studio with script_read: ShipController 200-240 and AiShipService 440-493.
- Security:
  - No handler changed. HelmService, CannonService and BoardingService are djb2-identical to round 2.
  - setAiIntent still returns for player ships (ShipController:357).
  - Balance carries only tunables; nothing sensitive is in ReplicatedStorage.
  - No loadstring, GetDataStore, TakeDamage or BreakJoints appears in the three changed scripts. The place has 0 Explosion and 0 Fire.
- Data: nothing in scope. M2 is session-only, with no DataStore, schema or ProcessReceipt.
- Memory and lifecycle (the round-3 edge cases):
  - The settle while the target stops being valid. approach calls targetOf first (441-446). isValidTarget (163-175) fails the moment the target is Sinking, outside SparringWaters, not in Harbor mode, or has AnchorDown false. After a raise, AnchorDown stays true for Anchor.RaiseSeconds, 2 s (ShipController:174-178), so the AI keeps settling for up to 2 s. Then backToPatrol clears `settling` (273), `entryDone` and the target.
  - The owner leaves. clear (632-643) → backToPatrol. A Sinking AI keeps AiState Sinking and is despawned; its replacement starts with `settling = false` (332).
  - onHit during a settle:
    - DuelTargetUserId is non-zero for the whole Approach. startApproach writes it at 280. Only backToPatrol, clear and spawnShip write 0, and each also leaves Approach.
    - So a settling AI takes the 592-597 branch. The duel target's first hit sets Provoked and lastFireAt, and the settle continues. The first return shot comes Ai.FireIntervalSeconds after the hit, or on the first Duel tick if the settle took longer.
    - The no-target branch (599-606) is reachable only in Patrol, where `settling` is already false. startApproach clears it again (285).
    - A stale `settling = true` left in Duel is harmless: Duel exits only through backToPatrol, a sink or a respawn, and each resets or replaces the state.
  - ApproachTimeoutSeconds mid-settle:
    - The timeout test (447) runs before the settle block. respawnAtDuelPoint (368-388) despawns the old ship, and onShipDespawning drops its state (621). The fresh state comes from spawnShip (`settling = false`) straight into Duel, anchored and parallel.
    - onHeartbeat's `_ai[ship] == state` guard (572) skips the stale state.
    - A settle lasts at most about 10 s (≤ 90° at ≥ 9°/s), so this needs an arrival after about 80 s. The standard twin sets show none: max Duel 80.3 s, and 0 respawns in 9,000.
  - Patrol with the new 84-stud turnDiameter cannot orbit a waypoint for ever. An orbit needs the waypoint more than ArriveStuds from the 42-stud circle (ρ < 12 from its centre). The bearing to it then swings to 90° + asin(12/42) ≈ 106.6° each lap, which is more than PassedWaypointDeg 100, so it counts as passed.
  - No new connection, table or thread. The three changed scripts add one state field (`settling`), set in spawnShip, startApproach and backToPatrol.
- Cross-system:
  - The roll clamp leaves player ships unchanged:
    - A player ship's turn is `turnRate × 1`, where rudder/RudderNotchMax ≤ 1 and speedFactor ≤ 1. The out-of-bounds turn is clamped to maxTurn. So |turn/maxTurn| ≤ 1 and `math.clamp` is the identity.
    - isPlayerShip is `OwnerUserId ~= 0` at attach (ShipController:311).
    - spawnAi sets OwnerUserId 0 in setSpawnAttributes (ShipRegistry:459 → 209) before goLive runs the spawn listeners (247-253). Player ships get player.UserId, which is non-zero; Studio test players are negative.
    - A ship with no attribute counts as a player ship, so it gets no scale. This fails safe.
  - At rest an AI turns rad(10) × 0.3 × 3 = 9°/s (ShipMath.turnRate floors the speed factor at MinTurnFactor), and 16.4°/s at 12 studs/s. That gives R = 42 at half sail, as architecture.md:2161-2162 states.
  - The settle's sign is right. relDeg > 0 means the target heading is clockwise; rudder +2 turns clockwise (ShipMath header), so the error shrinks. Choosing the smaller of rel and relAstern bounds the turn at 90°. With a 30° band and at most about 4°/tick at 4 Hz, it cannot step over the band.
  - The settle cannot run out of bounds in practice:
    - P lies on the centre side of the target, so its x is at least about −525.
    - 4,000 twin runs with P.x < −505 (scratchpad/r3sim/settleoob.mjs) had no settle tick past x −556 (MinX −560).
    - If one did, the out-of-bounds turn would override the settle rudder at rest and only the 90 s respawn would end it (see Not confirmed).
  - Only ShipController and AiShipService read the new rows (grep). No client reads Ai.* or turns an AI heading. HudController and CourseService read HeadingDeg only for player ships, and GuideRules' R is the player ship's.
  - GuideView still reads the duel side only at AiState Duel, and the settle keeps AiState at Approach.
- NaN and division:
  - turnDiameter divides by a non-zero Balance constant, and the roll divides by the constant maxTurn.
  - The settle's bearingDeg takes a unit flat forward (NORTH fallback, AiShipService:232).
  - math.sign(rel) is used only when |rel| > 15.
  - `side` is ±1, never 0.
  - dt ≤ 0 is refused (ShipController:242).
  - numberAttribute returns 0 for a missing or non-number HeadingDeg.
  - No new division by a runtime value.
- Architecture versus code: 1013, 1017, 1562, 2146, 2154-2163 and 2450-2455 match the code exactly (TurnRateScale 3, CrossClearStuds 70, SettleDeg 15, ArriveStuds 30; the rounding point at (−s × 70, ±100) at the end nearer the AI; the side step; the entry timeout; the settle). #2 lists the lines that do not.
- Conventions:
  - `--!strict` on all 26 scripts, and task.* only.
  - The new tunables are Balance.Ai rows. The literal 180 is the reverse heading, and 1 is the player ship's scale.
  - The names are descriptive (turnScale, settling, relAstern, endZ).
- The round-2 twin was re-run on the applied code (scratchpad/r2sim/sim2.mjs "final", a line-for-line port) with the same results:
  - 0 respawns in 9,000;
  - median to Duel 25.3 / 24.8 / 26.4 s;
  - hull overlap 4.6 / 5.5 / 4.2%. These are r2 #2's "already beside you" cases: 28 of the 28 realistic anchorings closer than 55 started under 90 studs away;
  - broadside bears 100%;
  - dist 60..85 in 91 / 92 / 90%.
- The scripter's three in-play runs agree with the twin:
  - 24.1 / 18.2 / 38.3 s to Duel;
  - 11.6 / 12.0 / 11.9° off parallel;
  - 80 / 65 / 87 studs away;
  - no overlap samples;
  - the first return ball 5.97 s after the provoking hit.
- Not confirmed:
  - The twin is kinematic: no swell, and the target held still. The 42-stud turn and the 9°/s turn at rest were not seen by a human eye (Studio was not rendering, RenderStepped 0). A computer-player screen capture during walkthrough step 2 shows them.
  - The out-of-bounds settle lock-up. The twin never produced it (westmost settle x −556). A sweep that anchors the target about 140 studs west of Sparring.Center, bow north-east, would show whether it exists in Studio. The 90 s respawn ends it if it does.
  - The CannonPrompt/click path was not exercised this round (scripter ISSUES #1). It is unchanged since round 1.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. Neither LOW blocks. Apply #1 the next time ShipController is touched, then #2's line 1014 with it; #2's other lines can be edited now.

VERDICT: PASS
