=== REVIEW REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-reviewer-core.md
Architecture: gamemaster/architecture.md
Task: review round 1 of cycle 9 (M2 Fight), core scope: CannonMath, CannonService, ProjectileService, HullService, SeatStation, AiShipService, and the M2 rows of Config.Balance and Config.Content.
Scope: MEDIUM — 6 scripts read in full (2474 lines: CannonMath 101, CannonService 413, ProjectileService 211, HullService 729, SeatStation 387, AiShipService 633), plus the M2 rows of Balance (43-57, 355-453) and Content (169-313). 3 scripts were also read in full for integration and the line-by-line seat diff: ShipRegistry 704, HelmService 455, Main 203. 12 integration points checked (listed under Cross-system). Out of scope, read only where the core calls them: the M1 shell edits (ShipController, BoardingService, CourseService, TutorialService) and every client script (HudController, GuideView, GuideTrail, GuideRules, GuideTrailRules, DeckFollow, ShipVisuals). Those belong to the shell and client reviews.
Completeness: every in-scope script was read to its last line. Studio Source equals the mirror by lines, bytes and djb2 for all 8 in-scope files: CannonMath 101/3575/3783585277, Balance 454/19892/951464604, Content 314/10325/1835774481, AiShipService 633/22457/2183183207, CannonService 413/13719/1701242066, HullService 729/23426/3033376296, ProjectileService 211/6602/1927583660 and SeatStation 387/12836/615391593. These match .mirror-manifest.json.
Play session: none (get_studio_state: Edit). All reads were in Edit and read-only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: AiShipService.clear sends a Sinking practice ship "back to Patrol" and raises its sail and anchor during the settle
Location: ServerScriptService.Services.AiShipService:600-607 (backToPatrol 264-272)   (mirror: ServerScriptService/Services/AiShipService.luau:601)
Expected: once onSinking (579-583) sets AiState Sinking, the settle owns the ship until despawnAi, halted and unchanged. Architecture, AiShipService: "onSinking(AI) sets AiState Sinking."   Actual: clear(player) calls backToPatrol on every AI whose DuelTargetUserId is the leaving player, including a Sinking one. AiState flips from Sinking to Patrol, and `ShipController.setAiIntent(ship, Ai.PatrolSailNotch, 0, false)` publishes SailNotch 1 and AnchorDown false on the halted hull as it settles.
Impact: if the duel target leaves during the practice ship's 8 s settle (for example, right after the win), every other player sees the sinking ship unfurl a half sail and raise its anchor. ShipVisuals.client.luau:281-291 draws both from SailNotch and AnchorDown. AiState also reads Patrol on a Sinking ship. Gameplay is not affected: the hull stays halted, think() returns on Sinking (513), and waterCap and applyHit both ignore a Sinking AI.
Fix: luau-scripter — replace AiShipService.clear so that a Sinking AI only drops its target and keeps its state and notches.
Current code:
```lua
-- The player is leaving: an AI duelling their ship goes back to Patrol.
function AiShipService.clear(player: Player)
	for ship, state in _ai do
		if ship:GetAttribute("DuelTargetUserId") == player.UserId then
			backToPatrol(state)
		end
	end
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- The player is leaving: an AI duelling their ship goes back to Patrol. A Sinking AI only drops
-- the target: its settle ends in despawnAi, so it keeps AiState Sinking and its halted notches.
function AiShipService.clear(player: Player)
	for ship, state in _ai do
		if ship:GetAttribute("DuelTargetUserId") == player.UserId then
			if ship:GetAttribute("Sinking") == true then
				ship:SetAttribute("DuelTargetUserId", 0)
				ship:SetAttribute("Provoked", false)
			else
				backToPatrol(state)
			end
		end
	end
end
```

#2 [LOW]: The approach can circle the entry point until the 90 s timeout, and the replacement ship throws away hits already landed (this adds to luau-scripter-a.md #3)
Location: ServerScriptService.Services.AiShipService:454-461 (approach, the E branch). Also reachedOrPassed at 133-142 and respawnAtDuelPoint at 362-382.   (mirror: ServerScriptService/Services/AiShipService.luau:454)
Expected: Fight walkthrough step 2 reads `state=Duel` within 100 s of the anchor. Step 4 reads the practice ship at 40/60 after the first hit.
Actual: E stays the carrot until the ship is within Ai.ArriveStuds (40) or E is more than Ai.PassedWaypointDeg (100°) off the bow. At hard rudder the turn radius is 126 studs at every speed from 6.6 studs/s (2R = turnDiameter() = 252). An E that falls near the centre of that circle stays about 90° abeam while the hull circles it, so neither rule ever fires. The ship orbits E until the 90 s timeout; the scripter saw this in 1 of 2 runs. The timeout's despawnAi then runs HullService.unbindShip, which clears _states and _hitters, and the replacement is bound fresh at 60/60. A hit the target landed during the orbit (range at +12° is about 197 studs) is thrown away after its "Hit! 2 more to go" toast.
Impact: a child can sit at anchor for up to 90 s before the duel. A hit landed during the approach is undone: the toast counted down, but the new ship needs 3 more hits. The walkthrough's 40/60 read fails whenever the first hit came during the orbit.
Fix: architect — amend Approach, then luau-scripter pastes the two blocks below. Proposal: drop E once the approach is Ai.EntryTimeoutSeconds old. P lies 130 studs from E, outside the circle the hull is orbiting, so P is always reachable. An alternative is to carry HullHealth and _hitters into the timeout's replacement. That is the architect's call.
Current code (Balance, Ai table):
```lua
		ApproachTimeoutSeconds = 90, -- a slower approach respawns it at the duel point
```
Replacement code (paste as-is; the architect sets the value):
```lua
		ApproachTimeoutSeconds = 90, -- a slower approach respawns it at the duel point
		-- The entry point is dropped this long into an approach: a hull circling it (the point near
		-- the centre of its turning circle, about 90 degrees abeam) heads for the duel point instead.
		EntryTimeoutSeconds = 30,
```
Current code (AiShipService, approach):
```lua
	elseif not state.entryDone then
		local entry = entryPoint(duelPoint, forward, position)
		if entry and not reachedOrPassed(state, entry) then
			carrot = entry
		else
			state.entryDone = true
		end
	end
```
Replacement code (complete block, paste as-is):
```lua
	elseif not state.entryDone then
		local entry = entryPoint(duelPoint, forward, position)
		if
			entry
			and not reachedOrPassed(state, entry)
			and now - state.approachStartedAt <= ai.EntryTimeoutSeconds
		then
			carrot = entry
		else
			state.entryDone = true
		end
	end
```

KID SAFETY:
- Paid grants: no purchases in the place. script_grep "PurchaseFinished" finds no matches, and a Studio source scan finds no PromptProductPurchase or PromptGamePassPurchase.
- ProcessReceipt count: 0 (script_grep "ProcessReceipt": no matches). No products are sold in M2.
- PolicyService: not applicable. M2 has no paid random items and no trading.
- Free text between players: none. The DataModel has no TextBox (Edit scan).
- Client-supplied amount/reward/position/outcome: none. Cannon_Command carries only an index 1-6 into Content.CannonCommands. The server computes the aim from its own clamped state, the muzzle from the cannon pivot (CannonService 209-217) and every step and hit (ProjectileService, HullService.applyHit). By construction there is no Humanoid Health or MaxHealth write, and no Explosion, Fire, TakeDamage, BreakJoints or ChangeState Dead. A source scan of all 26 scripts in Studio has 0 hits, and the DataModel holds 0 Explosion or Fire instances.

VERIFIED CORRECT:
- Security:
  - Cannon_Command (CannonService 236-283) validates in the Data Flow order:
    - It picks the per-kind rate-limit key from the raw payload, and that is its first call (237-243). The keys are Cannon_Aim 0.1, Cannon_Fire 0.3 and Cannon_Leave 0.3, with no shared key (Balance 49-51).
    - It then checks typeof number, NaN, integer and the range 1..#CannonCommands (244-252).
    - Next the character guard. A nil or non-Seat SeatPart is rejected before any lookup. The seat must be a bound CannonSeat, with Occupant == humanoid and a SeatStation claim == player (253-268).
    - Last, the owner, not Sinking, and TutorialComplete (269-278).
  - Fire (197-226) needs Loaded, `now >= max(cannon readyAt, _readyAt[player])`, and a HullRoot inside Sparring.RadiusStuds. The reload is spent only when a ball actually fired.
    - Switching cannons cannot beat the reload: onClaim loads at max(now + LoadSeconds, _readyAt[player], cannon readyAt) (116-121).
    - The claim token stops stale load timers (99-107, 111).
  - Another player's cannon is refused twice: by the owner check, and by SeatStation's Occupant handler, which ejects any non-owner (SeatStation 271-288).
  - CannonPrompt (134-167) runs checks 1-7 in the architecture's order.
  - RepairPrompt and BailPrompt (HullService 215-276) check: rate limit, guard, owner, not Sinking, isAboard, reach. A stale closure is caught by `_states[state.ship] ~= state`.
  - applyHit (485-563) runs rules 1, 3, 4 and 5 as architected:
    - a player's ball hits only an AI ship;
    - an AI's ball hits only the ship owned by its DuelTargetUserId (never 0), and nothing once its firing ship is Sinking;
    - damage is type- and NaN-checked.
    - An AI ball still in flight when the duel ends finds DuelTargetUserId 0 and is refused.
  - The practice ship:
    - It targets only an owner with TutorialComplete, in Harbor mode, whose ship is anchored, not Sinking, and inside the zone (160-172).
    - Provoked is set only by a hit from the duel target's owner. With no duel target, a hitter whose ship is a valid target becomes the target (555-577).
    - The mercy hold is at 481-483. The first return shot comes one interval after the provocation.
- Data:
  - M2 is session-only. There is no DataStore call, no schema and no ProcessReceipt.
- Memory and lifecycle:
  - Tables cleared on teardown:
    - CannonService: _cannons, _shipCannons, _shipConnections and _claimToken in unbindShip (357-374), and _readyAt in clear (387-390).
    - SeatStation: _claimPlayer, _claimHumanoid and _watch in release/stopWatch, and _bindings in unbind (365-375).
    - HullService: _states, the patch Triggered connections, _hitters[ship] and _warnedShips in unbindShip (676-689). A leaving player is dropped from every _hitters table (707-711).
    - AiShipService: _ai, _warnedShips and _noRespawn in onShipDespawning (587-598).
    - ProjectileService: _balls is capped at 24, and impact parts are destroyed after ImpactHoldSeconds.
  - Main's PlayerRemoving clear order is TutorialService, CourseService, CannonService, HelmService, HullService, AiShipService, BoardingService, then ShipRegistry.despawn, as architected.
  - Sinking:
    - beginSinking runs once (384-387).
    - A hit is refused while Sinking (493), and Cannonballs does not collide with SinkingShips.
    - The settle exits on `_states[ship] ~= state or ship.Parent == nil` (360). An owner leaving mid-settle therefore ends it through despawn → release → unbindShip, and despawn cancels the pending sink respawn.
    - An AI ends through despawnAi (375-377), never a bare Destroy.
  - Races and signal ordering:
    - respawnAtDuelPoint (362-382): despawnAi releases synchronously, so the index is free for the next spawnAi under Deferred or Immediate signals. The listener reads and clears _noRespawn, so no 15 s respawn and no PracticeBack.
    - A spawn that fails after registration (abortSpawn → release) is retried by the despawn listener's scheduleRespawn. PracticeBack is sent only after a real spawn.
    - The HullService water loop mutates no _states key while iterating: onSinking listeners and the first settle step add no ship.
  - Water cap and repairs:
    - waterCap (425-440) is the architecture's liveDuel snippet.
    - onFightComplete (568-580) and restoreIfIdle (584-605) match the delta.
    - The Leak toast only fires after FightComplete (536-543).
  - pcall isolation:
    - per ball (ProjectileService 128-133), per listener (HullService 141-159), per ship's water step (470-474), per AI think (543-547);
    - SeatStation's callOption, and HelmService.forceRelease inside beginSinking (394-402).
  - Per-frame cost:
    - ProjectileService returns at once with no balls, and does one raycast per ball plus one BulkMoveTo.
    - HullService runs at 5 Hz and AiShipService at 4 Hz over a snapshot.
    - Each sinking ship has one settle thread, bounded to 8 s.
  - SeatStation against HelmService, diffed line by line, runs the same protocol:
    - claim → Sit → setNetworkOwnerCheck → deferred undo;
    - the Occupant handler's three branches, with the owner re-claim refused while Sinking;
    - forceRelease takes the claim first, then the SeatWeld, and hands back an unclaimed occupant;
    - handBackNow is guarded by AssemblyRootPart == root and CanSetNetworkOwnership, inside pcall.
  - The only deltas are:
    - it is keyed by seat;
    - onClaim and onRelease go through pcall'd callbacks;
    - an exitCFrame callback that may return nil (hand back only);
    - the cycle-9 Sinking branch in tryExit (143-149): it waits for the weld, then hands back and never places the character, exactly as specified.
- Cross-system:
  - Require graph: HullService requires neither CannonService, AiShipService nor TutorialService, so there is no cycle.
  - Main (131-140) inits in the architected order. The listener order that follows is: spawn attach → Boarding → Helm → Hull → Cannon; sinking CannonService → AiShipService; despawn ending with AiShipService.
  - Main's 15 M2 non-colliding pairs (38-55) match Service Architecture step 2. A ray can never stop on a character:
    - Cannonballs does not collide with Characters or LocalCharacter;
    - BoardingService.bindCharacter moves every current and later character part into Characters;
    - even a Default-group part resolves to "World" through getShipFromPart nil, because applyHit only ever touches ship state.
  - ProjectileService RaycastParams (179-184): Exclude {firingShip, Projectiles}, CollisionGroup Cannonballs, IgnoreWater false, RespectCanCollide true.
  - CannonMath matches the architecture formulas for step, muzzleCFrame, flatRange, solvePitchDeg and aimAt. The AI clamps yaw and pitch to the cannon limits and writes baseC0 × fromOrientation, as CannonService does.
  - Balance:
    - The M2 rows (Cannon, Hull, Sink, Sparring, Ai and RemoteCooldowns) are at the architecture defaults and deep-frozen.
    - The two literal-to-Balance rows, Ai.SideStepMarginStuds 10 and Ai.PassedWaypointDeg 100, match the architecture's literals.
    - turnDiameter() = 2 × 22 / rad(10) = 252.1, matching the stated 252.
  - Content:
    - 6 CannonCommands (Fire 5, LeaveCannon 6), 5 FightSteps, 14 Messages in kind words, and 14 GuideButtons;
    - AiRoutes.Sparring is keyed by Id, with 6 waypoints.
  - Callers:
    - applyHit is called only by ProjectileService;
    - setAiIntent only by AiShipService, and it ignores player ships (ShipController 353);
    - despawnAi by AiShipService and HullService;
    - onFightComplete by TutorialService, in pcall.
- Conventions:
  - `--!strict` is on line 1 of all 6 scripts, and only task.* is used. There is no Instance.new(x, parent), TODO or deprecated call.
  - Every tunable reads Balance. The file constants are structural: TRUNNION_Y and MUZZLE_LENGTH (the Cannon.json contract), WATER_STEPS_PER_UNIT, FULL_WATER, HIDDEN, MIN_FLAT_LENGTH and TWO_PI.
  - Names are descriptive.
  - ServerStorage.AgentHelpers is absent.
- Not confirmed (runtime; a static read cannot see these):
  - The approach orbit rate (issue #2): Fight walkthrough step 2, three reads 10 s apart.
  - The DeckFollow deck-lock when the practice ship crosses the target hull (luau-scripter-a.md #2, client scope).
  - Ball and Impact replication timing, and the 40/60 read at step 4.
  - The loss drill's water rising past 0.8 only in a provoked duel.
  - roblox-playtester Test 8 and computer-player's Fight walkthrough confirm these. The scripter's play-session claims were not re-run here.

WAITING ON AIDEN:
- None

FIX ORDER: #1 at any time. #2 after the architect amends Approach (a new Balance row).

VERDICT: PASS
