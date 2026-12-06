=== REVIEW REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-reviewer-integration.md
Architecture: gamemaster/architecture.md
Task: review round 1 of cycle 9 (M2 Fight), integration scope: the M2 changes to the M1 server (Main, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService), each diffed against 776faa9.
Scope: MEDIUM — 8 scripts read in full (3294 lines: Main 203, ShipRegistry 704, ShipController 447, BoardingService 522, HelmService 455, CourseService 284, TutorialService 293, plus SeatStation 386 for the line-by-line forceRelease/exit parity), 19 integration points checked (targeted reads of HullService bindShip/openHole/prompts/beginSinking/settle/waterCap/applyHit/onFightComplete, AiShipService spawnShip/scheduleRespawn/respawnAtDuelPoint/isValidTarget/listeners, CannonService bindShip/unbindShip/onSinking/init, DeckFollow's ray group, HudController's GateArrow rule); out of scope: combat internals (Cannon_Command validation, ProjectileService stepping, AiShipService steering, HullService hit maths) and the client scripts (part B), which other review passes own; world geometry (world-builder).
Completeness: every in-scope script read to its last line, counts matched. Studio Source equals the mirror for all 9 scripts touched here (lines, bytes and djb2 read in Edit: Main 2715002520, ShipRegistry 3677139778, ShipController 1283141074, BoardingService 2835931115, HelmService 1578973336, CourseService 923457331, TutorialService 164186520, SeatStation 615391593, HullService 3033376296), each with --!strict on line 1.
Play session: none (get_studio_state: Edit only); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gamemaster/reports/last-gate.json (at 2026-09-27T17:48:16Z, on the 17:48:15Z mirror): blocking 0, findings 0. remote-audit sees 3 handlers and 3 callers, so part A's R1 on Cannon_Command (luau-scripter-a ISSUES #1) is cleared by part B.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: HelmService lacks SeatStation's Sinking exit branch and the hand-back on an ejected occupant
Location: ServerScriptService.Services.HelmService:149-157 and 304-318   (mirror: ServerScriptService/Services/HelmService.luau:149, :317); same eject at ServerScriptService.Services.SeatStation:274-289 (mirror: ServerScriptService/Services/SeatStation.luau:288)
Expected: the helm's copy of the seat protocol treats a Sinking ship the way SeatStation does (SeatStation.luau:143-149: wait for the weld, then hand back, never placed), and every eject of a welded occupant hands the root back, as forceRelease already does for an unclaimed occupant (HelmService.luau:420-428).
Actual: (a) tryHelmExit has no Sinking branch. A helmsman who presses LeaveHelm or Space in the frame or two before a sink begins has an exit thread still waiting on the SeatWeld; forceRelease then finds no claim and an empty seat (HelmService.luau:413-419) and does nothing, and the thread later places the character on the settling quarterdeck (line 160), which is SinkingShips and holds no one, so they drop through into the water. It hands back, so nobody is frozen. (b) The owner re-claim refused on a Sinking ship falls to `unseat(seat)` (line 317) with no hand-back. That path needs the engine to seat a character after a refused Sit on a CanTouch-false seat, so it is not reachable in normal play.
Impact: (a) is cosmetic, a one-frame teleport onto a fading deck before the fall. (b) is defensive only. Neither changes the M1 walkthrough (no M1 ship ever sinks) nor blocks M2.
Fix: luau-scripter — in HelmService, add the Sinking branch after the weld wait in tryHelmExit and hand back before the eject in onOccupantChanged; apply the same two eject lines in SeatStation. (Or close it when next_planned moves the helm onto SeatStation.)
Current code:
```lua
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil or not ship:IsDescendantOf(workspace) then
		handBackNow(player) -- the ship is gone: nothing to stand on, never placed
		return "done"
	end
	local root = parts.root
	if humanoid.SeatPart ~= nil or root.AssemblyRootPart ~= root then
		return "wait"
	end
```
```lua
	if
		expected == nil
		and owner ~= nil
		and occupantPlayer == owner
		and ship:GetAttribute("Sinking") ~= true
	then
		claimHelm(ship, owner, occupant)
		ShipController.setNetworkOwnerCheck(ship)
		return
	end
	unseat(seat)
end
```
Replacement code (complete function or block, paste as-is):
```lua
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil or not ship:IsDescendantOf(workspace) then
		handBackNow(player) -- the ship is gone: nothing to stand on, never placed
		return "done"
	end
	local root = parts.root
	if humanoid.SeatPart ~= nil or root.AssemblyRootPart ~= root then
		return "wait"
	end
	if ship:GetAttribute("Sinking") == true then
		handBackNow(player) -- [M2] the deck no longer holds anyone: hand back, never placed
		return "done"
	end
```
```lua
	if
		expected == nil
		and owner ~= nil
		and occupantPlayer == owner
		and ship:GetAttribute("Sinking") ~= true
	then
		claimHelm(ship, owner, occupant)
		ShipController.setNetworkOwnerCheck(ship)
		return
	end
	-- An ejected occupant was welded into the server-owned ship: hand the root back once the weld
	-- is gone (as forceRelease does for an unclaimed occupant), never placed.
	if occupantPlayer then
		handBack(occupantPlayer)
	end
	unseat(seat)
end
```
SeatStation (ServerScriptService.Services.SeatStation:278-289), replacement:
```lua
	if
		expected == nil
		and owner ~= nil
		and occupantPlayer == owner
		and ship:GetAttribute("Sinking") ~= true
	then
		claim(binding, owner, occupant)
		ShipController.setNetworkOwnerCheck(ship)
		return
	end
	-- An ejected occupant was welded into the server-owned ship: hand the root back once the weld
	-- is gone (as forceRelease does for an unclaimed occupant), never placed.
	if occupantPlayer then
		handBack(occupantPlayer)
	end
	destroySeatWeld(seat)
end
```

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0 hits).
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0 hits).
- PolicyService: not applicable, no paid random items and no paid trading.
- Free text between players: no TextBox anywhere in the DataModel (Edit scan of every descendant).
- Client-supplied amount/reward/position/outcome: none; the only handlers are Helm_Command (BoardingService/HelmService, an index), Ship_ReturnRequest (no payload) and Cannon_Command (CannonService, an index); the three Humanoid greps (`%.Health%s*[%-%+%*/]?=[^=]`, `%.MaxHealth%s*[%-%+%*/]?=[^=]`, `TakeDamage`), `Explosion`, `Instance%.new%(%s*["']Fire["']` and `BreakJoints` read 0; `HumanoidStateType%.Dead` appears only as a GetState read (HelmService:144, SeatStation:130). Cannons hit ships only by construction: player balls land only on AI ships and AI balls only on the duel target's ship (HullService.luau:497-514), and the AI never targets a player whose TutorialComplete is not true (AiShipService.luau:160-171).

VERIFIED CORRECT:
- Security: Helm_Command keeps rate limit, typeof, NaN/integer, range, character guard, SeatPart-before-lookup, seat/occupant/helmsman state and now Sinking (HelmService.luau:321-365). HelmPrompt refuses a Sinking ship right after its rate limit (:259). BoardPrompt (BoardingService.luau:301, after the ship lookup), ClimbPrompt (:337, after rate limit and guard), Ship_ReturnRequest (:378) and boardTo itself (:192, the backstop) all refuse a Sinking ship; isAboard is false on one (:156). Only three OnServerEvent connections exist in the place, each with RateLimiter first.
- Data: no DataStore in M1/M2 (PlayerData is M3); nothing to save, so no BindToClose (Main.server.luau:5).
- Memory and lifecycle: ShipRegistry.release knows AI ships through _aiShips, guards re-entry with _releasing, disconnects the Destroying hook and clears _aiShips last (ShipRegistry.luau:141-171); despawnAi releases synchronously before Destroy (:512-518), used by AiShipService's approach timeout (AiShipService.luau:368) and HullService's AI settle end (HullService.luau:376); a bare Destroy still releases through the Destroying hook (:499-501). Held berths: spawnFor skips a berth held for someone else (:258-267), takes the preferred one first (:341-347) and clears its own hold (:362-364); sinkDespawn holds, releases, destroys, then schedules (:611-627); the respawn thread clears the hold, returns for a departed owner, fires onShipRespawned in pcall, and retries once with a re-hold, then HarborFull with the hold freed (:576-609); despawn cancels the pending thread (pcall task.cancel) and frees every hold before its no-ship return (:631-656). ShipController.attach/detach keep _attachedCount exact (counted once per ship) and publish AttachedShips on each (:320-335). Every service's despawn listener clears its per-ship tables (Boarding :460-474, Helm :395-406, Hull :676-689, Cannon unbindShip, Course :277-280, AiShipService :587-598). Main's PlayerRemoving order is TutorialService, CourseService, CannonService, HelmService, HullService, AiShipService, BoardingService, then ShipRegistry.despawn (Main.server.luau:186-196), as specified.
- Motion and ownership: setAiIntent returns for any ship with isPlayerShip (ShipController.luau:351-353; isPlayerShip is OwnerUserId ~= 0, set before goLive), clamps, and raises instantly; setHalted makes `stopped = anchorDown or halted` drive target, deceleration, turn and the out-of-bounds skip (:182-216), which is identical to M1 for any ship never halted; setRideOffset is the only SeaHold writer (grep: SeaHold/AlignPosition appear only in ShipController; HullService goes through setRide at HullService.luau:174-179). SetNetworkOwner(nil) runs in pcall in goLive for both spawn kinds and aborts on failure (ShipRegistry.luau:242-246); adoptPart re-asserts in place on a live ship without requiring ShipController (:564-569); HelmService (:279, :298, :314) and SeatStation (:268, :285, :321) call setNetworkOwnerCheck after every Sit. forceRelease releases the claim first (deferred hand-back, never placed), then destroys the SeatWeld whenever there is an occupant, and hands back an unclaimed occupant (HelmService.luau:412-431; SeatStation.luau:339-357), called from beginSinking in pcall before the onSinking listeners (HullService.luau:394-403).
- Cross-system: require graph has no cycle (ShipRegistry requires no service; BoardingService → ShipRegistry/RateLimiter; ShipController → BoardingService/ShipRegistry; HelmService/SeatStation → Boarding/Controller/Registry; HullService → Boarding/Helm/Controller/Registry/RateLimiter; ProjectileService → Hull/Registry; CannonService → Boarding/Hull/Projectile/SeatStation/Registry; AiShipService → Hull/Projectile/Controller/Registry; TutorialService → Boarding/Hull/Registry); nothing requires TutorialService, CourseService or AiShipService. Spawn listener order is attach, Boarding, Helm, Hull, Cannon (Main init order :131-140); Boarding, Helm and Cannon bindShip return at once for OwnerUserId 0, and Cannon/Hull bindShip warn rather than error on a missing part, so an M2 template gap cannot abort an M1 spawn. Collision groups: all 7 registered idempotently and the 15 M2 pairs match Scripts Detail, Main, step 2 (Main.server.luau:30-56); the place already holds the 8 groups in Edit. Remotes folder holds Helm_Command, Ship_ReturnRequest, Ui_Notify, Cannon_Command, all asserted (:59, :104-112). Every Content.FightSteps Check (InSparring, AnchoredInSparring, AtCannon, FirstHit, SankPractice) has a TutorialService check. CourseService's post-course bearing runs only while FightStep is 1..#FightSteps and FightComplete is not true, targets the lane exit then Balance.Sparring.Center and never writes NextGateIndex (CourseService.luau:118-178, 204-211); HudController shows the GateArrow after the course only while that chain runs (HudController.client.luau:514-515). DeckFollow's down-ray now runs in LocalCharacter (DeckFollow.client.luau:54), so part A's ISSUES #2 (lock onto the practice ship's deck) is closed.
- M1 unchanged for a player before TutorialComplete: ShipRegistry.spawnFor's rewrite keeps the M1 step order (attributes, ladders, name, physics, pivot, stream mode, parent, persist, maps, Destroying hook, unanchor, assert, ownership, listeners); CourseService's M1 path is the cycle-8 logic with laneExitPoint/publishBearing factored out (same targets, same throttle, same finish return); TutorialService runs the 8 steps as before and only adds FightStep 1 in the finishing tick (TutorialService.luau:234-237); the Sinking guards and halted flag are inert while no ship sinks, and no M1 ship can sink (water only comes from holes, holes only from an AI ball, and the AI only duels an owner with TutorialComplete true). The fight chain moves one step per tick, sends FightStepDone(step), and sets FightComplete then calls pcall(HullService.onFightComplete) in the same tick (:181-211).
- Conventions: --!strict line 1 everywhere in scope; no wait(/spawn(/delay(, no two-argument Instance.new, no TODO/FIXME, no loadstring; new tunables read from Balance (Sparring, Sink, Ai); SINK_RESPAWN_RETRIES = 1 is the architecture's "retries once", named.
- Not confirmed: (1) the hand-back at a sink for a helmsman seated at the helm (part A's loss-path run sank the ship with the player at a cannon, so the SeatStation path is proven, the HelmService.forceRelease path is not): roblox-playtester or computer-player, in the M2 loss drill, sink while seated at the helm, then on the Server read `HumanoidRootPart:GetNetworkOwner()` equals the player within 1 s, with no "placed, not handed back" or "timed out" line. (2) sinkDespawn's retry branch (spawnFor returning nil) was read statically only; it cannot run in a healthy place. (3) The M1 walkthrough as a regression, and the ActionButton/prompt filters with the new cannon and bail prompts on deck, are runtime and client matters for the playtester, the computer-player and the part-B review.

WAITING ON AIDEN:
- None (open gate #7, questionnaire, already covers M2's ship-only cannon fire; not duplicated)

FIX ORDER: n/a

VERDICT: PASS
