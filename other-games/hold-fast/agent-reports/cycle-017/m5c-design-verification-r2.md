# Cycle 17 M5c design, round 2: verifier findings on the patched document (workflow wf_e78cadf1-4b9)

The architect folded these into the R2 list (roblox-architect-r2.md); its DECISION SUMMARY R2 gives every FOLD/REJECT.

## code-vs-mirror: PASS (2)

1. [LOW] architecture.patched.md HudController block (~line 8914: 'In the `_cargo` literal, after `treasureRowDone = false,`'); mirror StarterGui/ShipHud/HudController.client.luau:466 and :637: HudController is built with multi_edit, but the quoted anchor `treasureRowDone = false,` is not unique in mirror 16a. It matches the _cargo literal at :466 and is also a substring of :637 (`_cargo.liveTreasure, _cargo.treasureRowDone = false, false`). A literal multi_edit find either fails as ambiguous or edits :637, which would add `exclusive = nil, exclusiveBusy = false,` inside onDataState and break the build. The other HudController anchors (ForUserIdAttribute, promptAllows type line, ForChartSpot filter, the chartSpot tail, refreshInSparring) are each unique. CargoService E9's anchor `local ship = if result then VoxelParts.shipOf(result.Instance) else nil` also appears twice (placeOnDeath :525, onDrop :707), but CargoService is a whole-Source rewrite scoped to onDrop, so that one is harmless.
   FIX: Replace the bullet with: In the `_cargo` literal, replace the unique two-line anchor
```lua
	treasureRowDone = false,

	carrying = function(): boolean
```
with
```lua
	treasureRowDone = false,
	exclusive = nil,
	exclusiveBusy = false,

	carrying = function(): boolean
```

2. [LOW] architecture.patched.md Script Modifications Cycle 17 headroom table (~line 6925, row 'StealRules / StealService'): The table estimates StealService at 'about 65 / about +130' top-level locals and headroom. A loadstring compile in Studio Edit (padding binary search) measures +118, so it has about 82 top-level locals. The margin is still large; only the documented estimate is wrong. StealRules measures +196 (the doc says about +190).
   FIX: | StealRules / StealService | new | about 4 / about 82 | +196 / +118 (measured, r2) |

Verified:
- Anchors: every anchor in the 12 Cycle-17 blocks was found in the current mirror (gamemaster/src-mirror, 16a) exactly as quoted. A python splice (r2/splice.py) asserts each FIND exactly once. Every cited line number is correct: Balance header :8, RemoteCooldowns :87, Dev :713; Content :18 and PartyHarborFull :294; ShipRegistry header :7-9, _aiShips :72, release guard :161-167, inSafeZone :760-767; BoardingService isAboard ends :203; CargoService header ends :16, dropRay ends :477; BankService header ends :14, credit :114-139; HullService header ends :11; Main header ends :16; HudController header ends :39. The only ambiguity is the HudController `treasureRowDone = false,` anchor (issue 1).
- Scratch build: r2/src (raw splice) and r2/fmt (StyLua-formatted) hold 47 scripts. Exactly 10 files differ from the mirror (Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main, HudController), plus 2 new files (StealRules, StealService). PlayerSchema.luau is byte-identical (diff -q). No other script changed.
- StyLua --check (vendor stylua.exe with gamemaster/stylua.toml): the raw doc code needs reformatting only. These are line wraps in StealRules (thiefPayout, bankSplit), StealService (grabFacts, holdOk, the entry literal, the BankZone if, spot, the warn), BankService (credit signature), HullService (setPvpDecider), CargoService (grabFromRack signature, devGive return) and HudController (inExclusiveGroup). The doc already says 'reformatting is expected'. After stylua the whole tree passes --check.
- Selene (gamemaster/selene.toml, std roblox) on the 12 changed or new raw files: 0 errors, 0 warnings, 0 parse errors.
- Foreman mirror-gate on a scratch copy (r2/gm: foreman.json, selene.toml, stylua.toml, releases/.schema-snapshot.json, the formatted 47-script tree, manifest count 47): remote-audit 0 findings (handlers 9, callers 9); exploit-lint 0 (47 files); content-lint 0; schema-guard 0 (version 2, hash 36631f4f719c5d56, equal to the snapshot); selene 0; stylua 0 (dirty 0). Totals clean, blocking 0. Result: 'MIRROR GATE PASSED — 47 mirrored script(s)'.
- Studio Edit (read-only, compile only): the live Sources are byte-equal in size to mirror 16a. Baseline headroom: Balance +195, Content +163, ShipRegistry +141, BoardingService +140, PlayerData +80, CargoService +107, BankService +155, HullService +139, Main +126, HudController +33 (equal to the survey).
- Studio Edit, patched Sources (hunks applied in memory to the live Source; byte counts equal the scratch fmt files). Every Source compiles with loadstring. Headroom: Balance +195, Content +163, ShipRegistry +136, BoardingService +140, PlayerData +80, CargoService +100, BankService +153, HullService +137, Main +125, HudController +33 (above the +30 stop), StealRules +196, StealService +118. Every figure matches the doc table except StealService (issue 2).
- StealRules, the pure module (no require): a loadstring of the patched source ran every S1 row in the doc (pay/salv/conserve, pct, tier, prot, hold, the 19 grabRefusal rows plus grabOk, the hit, open and bankSplit rows, and the harbor split). Result: '0 failed'. Extra checks: isStolen(own)=false, isStolen(peer)=true, isStolen(none)=false, and the module is frozen.
- S2 on the patched Balance and Content clones (loadstring, pure): message indices Raided..ProtectionOver are 37..43 in order; widths (GothamBold 14) are 231, 219, 218, 241, 195, 167 and 243, all ≤ 338; steal=2/300/40/25/25/900/1.5, cooldown=1.6, protected=3, open=false. The Dev rows are as specified, the new tables are frozen by deepFreeze, and #Messages=43.
- Live geometry: 1 SafeZone. Workspace.Map.HarborCove.BankZone has every corner inside the SafeZone shrunk by 40, so StealService's boot check passes and steal would bind on an OpenSea server. The smallest chest (Small, 50) pays 9 to the thief at 25% and 12 in salvage, so init's asserts hold (and NewPlayer 3 == DEFAULTS 3).
- Templates: CannonPrompt (×4 CannonSeat), AshorePrompt (HoldHatch), BailPrompt (BailHatch) and HolePatch.RepairPrompt carry exactly the names in HudController CARGO. Each carries a tracked filter attribute (OwnerOnly and others), so it is in _trackedPrompts. LootModels chests are Base plus Lid on LidMotor only, so releasePart dropping the RootWelds leaves the chest whole.
- Strict reading: every require exists and there is no require cycle (StealRules is pure; only Main requires StealService; CargoService and BankService require StealRules). Every new upvalue is declared before its first use: _rivalShips before release (:72 < :161); stampStolen, letGoTarget and releaseStolen after dropRay, before onCarrierDown, onDrop, onShipDespawning and clear; HudController _trackedPrompts, _ownShip, ownShipId, characterRoot and CANNON all before _cargo; promptAllowed, promptPosition and refilterAll before onHeartbeat. Every Balance and Content key used exists as defined.
- Caller signatures: placeOnRack has 4 callers (stowGift and stowChart with personal true; devGive and devRivalRack with false). The decider type matches pvpAllowed. HitListener matches onHit. StealService.dev(op, player, second, third) matches Main's SpawnRival(name, tier, side) and ShieldEnd(name, target). The refreshExclusive arguments match promptAllowed and promptPosition. credit returns (boolean, boolean) and its one caller destructures both.
- Harbor parity by diff. HullService: the new branch needs serverMode()==OpenSea, so Harbor takes `elseif shooter ~= nil` and runs the old rules 3-5 unchanged. BankService: no Harbor item has stolen fields, so bankSplit gives ownCount=#items, ownPayout=Σvalue and stolenPayout=0; credit writes doubloons/valueBanked += payout, chestsBanked += #items, voyagesBanked += 1, the same four M4 writes; openSea is false so there is no decrement; the salvage loop is empty and there is no ProtectionOver. CargoService: publishCargo still adds item.value; newItem adds nil fields only; onCarrierDown takes the same placeOnDeath pcall; the onDrop guard is false; the onShipDespawning loop runs over an empty _synthShip; placeOnRack passes player.UserId; the clear branches all forget. PlayerData: protectedVoyagesLeft is written only by OpenSea credit or endProtection, so the economyChanged term never fires on Harbor, and the seed/devSession code is Studio-only. ShipRegistry: _rivalShips is never filled live, so the release guard is equivalent; releasePart and inSafeZoneGrown have no Harbor caller. Main: StealService.init returns after its asserts, and clear touches only two empty tables. HudController: refreshExclusive returns false with exclusive nil, and no Harbor prompt carries NotOwnShip.
- Live safety: StealService.init binds setPvpDecider, onHit, onShipSpawned, onShipDespawning and Heartbeat only after the OpenSea check and the BankZone check; otherwise _live stays false and dev returns 'dark'. An OpenSea server with no decider refuses every PvP hit (fails closed). Every dev entry point (ShipRegistry.devSpawnRival/devDespawnRival, CargoService.dev*, StealService.dev) errors outside Studio. No server code writes prompt.Enabled.
- Attributes: the new code sets only Carrying (existing), ClimbPrompt OwnerOnly (existing, rival only) and, on the runtime StealPrompt, WhenEmptyHanded (existing) and NotOwnShip (the new filter flag). That flag exists only on OpenSea. Shield and Protected live in server memory only. There is no new remote (still 11), and REQUIRED_REMOTES is unchanged.
- Hygiene: no git writes and no repo edits. Scratch output is under c17design/r2/ (splice.py, hunks.py, src/, fmt/, gm/, h_*.lua). Studio was used read-only in Edit; no instance was created or changed (StealService and StealRules are absent from the place), and the temporary _G scratch was cleared.

## steal-safety: NEEDS FIXES (7)

1. [MEDIUM] architecture.patched.md 7016-7021 (HitFacts), 7181-7186 (StealRules.hitAllowed), 8460-8480 (StealService.pvpAllowed); mirror CannonService.luau:93-100: PvP immunity is one-sided. CannonService only refuses to fire from inside the ungrown SafeZone (ShipRegistry.inSafeZone). pvpAllowed only checks whether the TARGET's HullRoot is in the zone grown by 40 studs. So a shooter parked in the 40-stud band (HarborSafeZone X ±260..300, Z -200..-160 / 400..440, read from Studio) can fire, and its balls land on any unprotected ship just outside the band, roughly 70-170 studs of cannon reach. Return fire on the shooter is refused, because its hull is inside the grown zone. A griefer can sit at the harbor mouth and keep sinking players as they leave. That is a harassment vector with no counterplay.
   FIX: StealRules:
export type HitFacts = {
	mode: string,
	targetInZone: boolean,
	shooterInZone: boolean, -- [cycle 17] the firing ship's HullRoot inside the grown SafeZone
	shooterProtected: boolean,
	targetProtected: boolean,
}
function StealRules.hitAllowed(f: HitFacts): boolean
	return f.mode == OPEN_SEA_MODE
		and not f.targetInZone
		and not f.shooterInZone
		and not f.shooterProtected
		and not f.targetProtected
end

StealService.pvpAllowed:
local function pvpAllowed(ship: Model, shooter: Player, firingShip: Model): boolean
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local firingRoot = findPart(firingShip, HULL_ROOT_NAME)
	if hullRoot == nil or firingRoot == nil then
		_lastPvp = "refused nohull"
		return false
	end
	local facts: StealRules.HitFacts = {
		mode = ShipRegistry.serverMode(),
		targetInZone = inGrownZone(hullRoot.Position),
		shooterInZone = inGrownZone(firingRoot.Position),
		shooterProtected = isPlayerProtected(shooter),
		targetProtected = isShipProtected(ship),
	}
	local allowed = StealRules.hitAllowed(facts)
	_lastPvp = if allowed then "allowed"
		elseif facts.mode ~= OPEN_SEA_MODE then "refused mode"
		elseif facts.targetInZone then "refused zone"
		elseif facts.shooterInZone then "refused shooterzone"
		elseif facts.shooterProtected then "refused shooter"
		else "refused target"
	return allowed
end

Also add an S1 row: shooterInZone=true gives false.

2. [MEDIUM] architecture.patched.md 6995-7014 (GrabFacts), 7144-7145 (grabRefusal), 8289-8326 (grabFacts), 8635-8654 (devRaidMe facts); CargoService.letGoFromShip 7696-7712: The thief's let-go counterplay can be dodged. The only way a victim forces a carried stolen chest to let go is a landed hit on the thief's own ship (letGoFromShip). That hit needs the thief's hull outside the grown zone (targetInZone). A thief can park his ship in the 40-stud band, or at his berth: no grab check looks at the thief's ship. He then swims out at most about 250 studs (MaxStowFromPickupStuds) to a victim just outside the band, grabs, swims back and stows. His ship cannot be shot and his rack cannot be robbed, so the steal has no answer. Once the chest is stowed it is permanently safe from the let-go (letGoFromShip only covers carried chests), so the carry window is the whole counterplay.
   FIX: Add a grab fact: the thief must have a ship, and it must be outside the grown zone. In M5c1 crew means the owner alone, so the ship cannot be sailed into the band while the thief is away. Re-check this in M5d.

GrabFacts: add `thiefShipInZone: boolean, -- the thief has no ship, or its HullRoot is inside the grown SafeZone`
grabRefusal: `elseif f.targetInZone or f.thiefInZone or f.thiefShipInZone then
		return "safezone"`
grabFacts (StealService), before the return:
	local thiefShip = ShipRegistry.getShip(thief)
	local thiefHull = if thiefShip then findPart(thiefShip, HULL_ROOT_NAME) else nil
	... thiefShipInZone = thiefHull == nil or inGrownZone(thiefHull.Position),
devRaidMe facts: `thiefShipInZone = false,`
Add S1 rows for the new fact, and note it in the Steal rules 'Where' list.

3. [MEDIUM] architecture.patched.md 8125, 8161-8163, 8362, 8445, 8670, 8706 (StealService _shieldUntil keyed by Model); edge case 8862: The shield is keyed by the ship Model, so a sink or respawn wipes it. unbindShip clears _shieldUntil[ship], and the respawned ship is a new Model. Harassment chain: thief A robs V (V's shield starts, 300 s). A or a friend B lands 5 PvP hits and sinks V. V respawns at its berth unshielded, sails out past the band, and thief C (not pair-locked) robs V again at once. That breaks the stated rule 'A ship loses at most one chest per shield'. The arch lists this as an accepted edge case, but the case analysis did not combine it with the new PvP sink.
   FIX: Key the shield by owner key (UserId or rival key), not by Model:
local _shieldUntil: { [number]: number } = {} -- owner key -> GetServerTimeNow deadline; never an attribute
local function shieldUntilOf(ship: Model): number
	return _shieldUntil[ownerKeyOf(ship)] or 0
end
onGrab: `_shieldUntil[victimKey] = serverNow() + steal.ShieldSeconds`
devRaidMe: `_shieldUntil[player.UserId] = serverNow() + steal.ShieldSeconds`
devShieldEnd: `_shieldUntil[ownerKeyOf(ship)] = serverNow()`
unbindShip: delete `_shieldUntil[ship] = nil`
onHeartbeat, after the pair-lock sweep:
	local nowServer = serverNow()
	for key, untilAt in _shieldUntil do
		if nowServer >= untilAt then
			_shieldUntil[key] = nil
		end
	end
Then replace the edge-case line 8862 with 'A respawned ship keeps its owner's shield (keyed by owner).'

4. [LOW] architecture.patched.md 7630-7637 (CargoService.canGrab) vs 7656 (grabFromRack → ShipRegistry.releasePart 7230): canGrab does not check everything grabFromRack needs. releasePart also refuses when the model is not a descendant of the victim ship, and canGrab does not test that. onGrab commits BankService.endProtection (a saved write) before grabFromRack. If that one check differs, the thief's protection ends for a grab that moved nothing, which breaks the stated rule 'a profile write never happens for a grab that moves nothing'. Today it should not happen, because stowInto's adoptPart parents the model to the ship. But the stated invariant should be exact.
   FIX: function CargoService.canGrab(ship: Model): boolean
	local item = CargoService.stealableItem(ship)
	local model = if item then item.model else nil
	return item ~= nil
		and model ~= nil
		and baseOf(item) ~= nil
		and _items[item.uid] == item
		and model:IsDescendantOf(ship)
		and lootFolder() ~= nil
end

5. [LOW] architecture.patched.md 7576-7604 (CargoService.clear E12, three releaseStolen call sites): clear calls releaseStolen without pcall. onCarrierDown wraps it; clear does not. If any stowInto, cloneChest or adoptPart error is thrown inside releaseStolen during a leave, it aborts the rest of clear, and Main's safeCall only warns. The leaver's other rack and held chests (other stolen ones included) are then neither released nor forgotten. The despawn that follows runs while the Player is still parented during PlayerRemoving, so onShipDespawning moves them into _held[owner], where nothing ever clears them. Stolen chests never go back to their victims, and _items and _held leak for the server's life. There is no dupe, but there is a loss and a leak.
   FIX: Add above clear:
-- [cycle 17] clear's let-go: an error never stops the rest of a leave. A chest the rule had not yet un-stolen goes (it is in no list).
local function letGoInClear(item: CargoItem)
	local ok, err = pcall(releaseStolen, item)
	if not ok then
		warn("CargoService: a let-go failed in clear: " .. tostring(err))
		if item.stolenFromUserId ~= nil then
			forget(item)
		end
	end
end
and use `letGoInClear(carried)` / `letGoInClear(item)` at the three E12 sites in place of `releaseStolen(...)`. Add letGoInClear to the CargoService locals headroom row (+1).

6. [LOW] architecture.patched.md 7645-7691 (grabFromRack), mirror CargoService.luau:356-367 (withinStowRange), 483-510 (stowSlot): Residual client trust. Standing, reach, the ray and the stow-side 'aboard' all read the client-owned character position. An exploiter can teleport onto a victim deck, hold 2 s and grab, then teleport back to his own deck (within 250 studs) and stow at once. That collapses the carry window, which is the victim's only counterplay. Value is still conserved (no dupe), and M4 own-chest carries have the same exposure. This is not a design defect, but the 'nothing client-trusted' claim is too strong. Dark until M5g.
   FIX: Optional hardening, keyed on stolen items only, so Harbor is unchanged:
- in grabFromRack after stampStolen: `item.grabbedAt = os.clock()` (add `grabbedAt: number?` to CargoItem; releaseStolen sets it nil);
- in stowSlot, after withinStowRange: `if item.stolenFromUserId ~= nil and item.grabbedAt ~= nil and item.pickupPos ~= nil then local hull = findPart(ship, HULL_ROOT_NAME) local dist = if hull then math.max(0, ((hull.Position - item.pickupPos) * HORIZONTAL).Magnitude - Balance.Steal.StowTravelSlackStuds) else 0 if os.clock() - item.grabbedAt < dist / (StarterPlayer.CharacterWalkSpeed * Balance.Cargo.CarrySpeedFactor) then return nil end end` with a Balance row `Steal.StowTravelSlackStuds = 40`.
At minimum, reword the changelog to say character position is client-reported and bounded only by the 250-stud stow anchor.

7. [LOW] architecture.patched.md 1404-1409 (M5c2 scope), 20382 (M5g live script): M5c1 ships PvP sinking with no respawn grace; the grace was moved to M5c2. That is fine while dark. But the M5g live gate must not open on M5c1 alone, because an unprotected kid could be sunk again the moment they leave the harbor margin.
   FIX: In the M5g live script and the WAITING ON AIDEN list, add a precondition: 'M5c2 (PvP respawn grace) has passed the quality gate'.

Verified:
- The design is value-safe: none of the paths read creates a duplicate. Every move is synchronous with no yield. grabFromRack removes the item from the victim's list and calls releasePart, which moves it to Workspace.Loot. The item stays in _items with one holder (carried). releaseStolen clears the stolen fields before it places the chest, so a second call returns 'none'. onCarrierDown early-returns when _carried[player] ~= item. letGoFromShip iterates table.clone(_carried) and table.clone(_synthShip).
- releaseStolen reaches a rack item only from clear, where _shipCargo[ship] is already nil, so there is no stale list entry. Held items keep their stolen fields through onShipDespawning and onShipPreparing (CargoService.luau:768-825), and clear's held loop lets them go after _held[player] is set to nil.
- The victim's sink cannot restore a grabbed chest, because it already left the rack list. The victim's leave (clear) touches only _carried[victim], the victim's rack, _held[victim] and floats with originUserId == victim. A chest the thief carries or racks sits in none of these.
- Bank: credit commits before takeForBank removes the items from _items in the same frame (BankService.luau:259-263, patched 7989-7995). Salvage runs once per stolen chest after that, only for Players:GetPlayerByUserId(victim) through PlayerData.update, which refuses not-writable, releasing or handoff sessions. It is never retried. Rival keys (< -1000) get none.
- StealRules arithmetic was run on a pure loadstring clone in Edit: across values {1,3,7,50,99,150,400,2400}, payout percents {1,25,33,100} and salvage percents {1,25,50,99}, thief + salvage <= value with no fractional or negative result. bankSplit(150 own, 400 stolen at 25%, 50 'stolen' from the banker) gave own 2/200, stolen 1/75, robberies 1, salvage 7:100. holdOk rows: (began 0, now 1.6) true; ended 0.5 false; now 3.6 false; ended 2.0 true. payoutPercent(0,0)=100 and (2,0)=25. The smallest chest (50) pays the thief 9 and the victim 12, so the init assert holds.
- Writes: the thief's credit writes doubloons and robberies only when ownCount == 0; own chests write the M4 four fields. protectedVoyagesLeft decrements only inside the credit mutator when openSea and ownCount > 0. endProtection runs only after grabRefusal passed writable (canWrite) and hasStealable. Salvage writes doubloons and timesRobbed. economyChanged gains protectedVoyagesLeft; robberies and timesRobbed always change together with doubloons, so save-soon fires.
- Harbor darkness: StealService.init returns after its asserts unless serverMode is OpenSea. PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft = 3 matches NewPlayer.ProtectedVoyages, so the asserts cannot stop a live boot. HullService's new branch requires OpenSea and fails closed with no decider; otherwise the M2 text runs. bankSplit on an all-own rack equals the M4 sum. No stolen field can be set on Harbor.
- Personal chests: stealableItem is the only selector, and it skips personal == true. stowGift and stowChart pass true. The flag survives the sink hold and restore (same item table). Floating loot keeps ForUserId and the originUserId check (CargoService.luau:611).
- Exploit checks: the rate limit runs first; then standingOn at HoldBegan and at Triggered (no grace); server reach with LagLead slack; the Include ray to RackBase (rack chests are CanQuery false through adoptPart); a server-measured hold (began >= 1.6 s, <= 3.5 s, not ended early); the target and thief root against the grown zone; the shield; the 900 s pair lock keyed by UserId; the Protected target and shooter (fail-closed on canWrite). A PvP hit takes the isPlayerShip branch, so there is no _hitters entry and no sink credit. Ship_ReturnRequest's boardTo refuses carriers.
- Studio surfaces: StealService.dev, devSpawnRival, devDespawnRival, devRivalRack, devSynthGrab, devSynthLetGo, devSynthTake and devStealState all error outside Studio. The DevHooks BindableFunction exists only in Studio (Main.server.luau:611-620). _synthCarried, _synthShip and _rivalShips are filled only by those functions, so they are empty on a live server.
- Kid safety: Messages 37-43 carry no names and no taunts. The rival plate is the fixed 'Rival'. There is no TextBox or free text, and no Robux or paid item is cargo.
- Studio Edit geometry: HarborSafeZone is (0,52,120) size (520,200,560); BankZone is (0,10,155) size (280,40,190). The BankZone corners sit inside the SafeZone shrunk by 40, and the SafeZone Y span covers deck heights, so bankZonesInsideShrunkSafeZones passes and steal is not silently off.

## drills-and-proofs: NEEDS FIXES (12)

1. [MEDIUM] architecture.patched.md 17134-17137 (Terms end, before 'Render gate') and 17280 ('6. Game Master drill sessions'); D0 at 17140 expects helpers=false: Sessions H, S, V, P and N call AgentControl.teleport (Pier respawn, the stand point, the hatch stand point, own-local points) and AgentControl.resetCharacter (TH9). Those live in ServerStorage.AgentHelpers. Step 0a's D0 asserts helpers=false, and no step installs the helpers before session H. Only the call-S Setup says 'the helpers are installed'. Run as written, the first teleport in H2 errors.
   FIX: Add after the 'Dev attributes.' bullet (17138): "- **Helpers.** After D0 (which reads helpers=false) and before session H, run `node scripts/build-install.mjs --out <scratch>/install.luau` and execute it in Edit. Expect `AgentHelpers installed: GameStateBridge (N bytes), AgentControl (N bytes)`, and confirm both modules under ServerStorage.AgentHelpers with search_game_tree. They stay installed through sessions H, S, V, P, N and computer-player calls H, T and S. Step 8 runs scripts/Uninstall.luau in Edit (`AgentHelpers removed (2): GameStateBridge, AgentControl`) before roblox-publisher. AgentControl.teleport lands the root 3 studs above the given point (resolveTarget + (0, 3, 0)), so the 2 s wait after every teleport also covers the fall."

2. [MEDIUM] architecture.patched.md 17489 (ROLLBACK line): Three problems. (1) `git revert --no-edit <first cycle-17 commit>..<last cycle-17 commit>` leaves out <first>, because A..B excludes A, so the first cycle-17 commit is never reverted. Cycles 14-16 pin the last pre-cycle commit instead. (2) 'No instance was created in Edit' contradicts the line's own instruction to delete the two new ModuleScripts. (3) Cycle 16's waiting_on_aiden preservation clause is missing. HEAD db19793 holds the cycle-16 STAGED v196 record and cycle 17 step 1, and mirror 16a (e5d5ed2) is unchanged up to HEAD (git diff empty).
   FIX: "git revert --no-edit db19793..<last cycle-17 commit>. This reverts every cycle-17 commit after db19793. db19793 stays: it holds the cycle-16 STAGED v196 record and cycle 17 step 1. In Studio (Edit), delete ServerScriptService.Services.StealRules and ServerScriptService.Services.StealService, then re-sync the 10 changed scripts (Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main, HudController) from the reverted mirror. No other instance (part, remote, tag or attribute) was created or destroyed in Edit. There is no data step: PlayerSchema is unchanged, every new saved write went to an existing v2 field, it ran only on a Studio open-sea server (Memory store), and the switch stayed off. If Aiden has answered or annotated any waiting_on_aiden entry since db19793, restore his state.json entries after the revert; a rollback never removes one. Restoring v196 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."

3. [MEDIUM] architecture.patched.md 20480-20489 (M5g live script L14, 'The bank'): 'After the shield ends, B grabs another chest and banks it at home' cannot pass. The second grab is B robbing A again, and StealService refuses it on the pair lock (Steal.RepeatVictimLockSeconds 900, keyed thief:victim; grabRefusal checks pairLocked right after the shield). The shield is 300 s, so in the window from 5 to 15 minutes the prompt shows on A's ship but B's hold does nothing. That is exactly the 'prompt showed but the grab did nothing' failure L14 records. 'A's ship can show no Grab for 5 min' also needs to say whose screen is read, because A never sees his own StealPrompt (NotOwnShip).
   FIX: Replace the grab PASS and the bank bullets with: "PASS: B carries the chest. A sees 'A chest was taken from your ship 🧰'. On B's screen, A's ship shows no '🧰 Grab' for 5 min (the shield). After the shield, B's screen shows '🧰 Grab' again, but B's hold does nothing until 15 min after the grab (the pair lock, Steal.RepeatVictimLockSeconds 900). Record that as expected, not as a FAIL." and "**The bank:** at least 15 min after the first grab (the pair lock), B grabs another chest from A and banks it at home. PASS: A sees '+N 🟡 salvage for your taken chest'. (A third account, C, with no pair lock on A, can do this step after the 5-min shield instead.)"

4. [MEDIUM] architecture.patched.md 17432-17436 (P1), 17437-17440 (P2), 17401-17402 (V5): P1 and P2 say 'seat at CannonPort1' straight after a Pier respawn, which leaves the root on the pier near x -10. CannonPort1's seat is at own-local (-5.5, 5.5, -9), about 20 studs away, and CannonPrompt reach is 8, so the force-hold (FORCE = false) never seats. V5 has the teleport; P1 and P2 do not. Also, a seated cannon auto-loads after Cannon.LoadSeconds (1 s), and a Fire before that is dropped silently. V5's and P1's '…still 100 after 2 s → AimDown' rule would then blame aim for a load drop.
   FIX: P1: "Pier respawn; apron away; SpawnRival (port); teleport to own-local (-5.5, 8, -5) (wait 2 s), seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true; wait 1.5 s (Cannon.LoadSeconds 1); then Fire 3 shots, each at least 3.5 s after the previous one, with AimDown as in V5; …" P2: "`DH("Rejoin", "<name>", GV)` → `started`; wait 8 s; Pier respawn; SpawnRival (port), a new rival; teleport to own-local (-5.5, 8, -5) (wait 2 s); seat at CannonPort1 (force-hold `FORCE = false`) → AtCannon=true; wait 1.5 s; Fire → `rival.hull=80`, `pvp=allowed`; …" V5: after "→ AtCannon=true" insert "; wait 1.5 s (Cannon.LoadSeconds 1) before the first Fire".

5. [MEDIUM] architecture.patched.md 17286 (H2 'the T7 method'), 17297-17299 (H4 bank), 17321-17322 (TH11 bank), 17401/17432/17438 (cannon force-holds), 17134 (Cannon controls), 17138 (Render gate): The testing constraint says every prompt hold faces the camera first and needs RenderStepped > 0. Only the Steal hold chunk faces the camera. The bank holds use 'the T7 method' (InputHoldBegin, 1.1 s, InputHoldEnd, with no camera step), and the cannon force-hold has no Face either. The render gate runs only at session start. Its cycle-13 rule re-runs the Render snippet only for bounds= reads and captures, not for prompt holds or the PromptShown-driven Prompt read (ActionButton). On a long session (S runs TH0-TH14), a backgrounded Studio silently voids holds and Prompt reads.
   FIX: Add to Terms after **Face**: "- **Prompt holds.** Before every BankPrompt hold (H2, H4, TH11: run Face with `own.HoldHatch`, then the T7 method: Client `InputHoldBegin`, wait 1.1 s, `InputHoldEnd` on `HoldHatch.BankPrompt`) and before every cannon force-hold (V5, P1, P2: run Face with `own.CannonPort1.CannonSeat`), run Face first. The Steal hold faces the camera itself." Append to **Render gate**: "Re-run the Render snippet (expect RenderStepped > 0) in the same round as every prompt hold (Steal hold, BankPrompt, force-hold, N2 and N4's E) and every Prompt read. With 0, the hold or read is VOID (a test-environment note), never a FAIL. Bring Studio to the front and repeat it."

6. [LOW] architecture.patched.md 17410-17417 (N3, N5): N3's and N5's last expected lines are not exact. On the built slice, refreshExclusive disables every non-winning group member on the client, so N3 at (5.5, 8, -5) also reads cannonP1=false, and N1 reads cannonS1=false. N5's last read says 'action reading the BailPrompt's ActionText' but never gives it (the template has 'Bail water'). After that teleport there is also no Face, so PromptShown, and with it the ActionButton, may not update.
   FIX: N1: "… The Prompt read shows `action=true/Man cannon ashore=false cannonP1=true cannonS1=false`." N3: "Teleport to own-local (5.5, 8, -5), Face with `own.HoldHatch`, wait 1 s: `action=true/Man cannon ashore=false cannonP1=false cannonS1=true`." N5 last read: "Teleport to own-local (0, 8, 3.5), run Face with `own.BailHatch`, wait 1 s. The Prompt read shows `action=true/Bail water` and `bail=true`."

7. [LOW] architecture.patched.md 17060-17062 (Seeds GD, GP) and 17059 (G): GD and GP are given as diffs of GV ('GV with …'), not as exact JSON, but every other seed in the doc is exact. GD also silently resets doubloons to 100 and protectedVoyagesLeft to 0 on merge. H4 relies on the 0 (the 'unchanged' read), but the line does not say so. G is referenced to cycle 15, and its exact JSON is at line 15996.
   FIX: "`GD` = `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":<today-1>,"loginStreak":1,"dailyClaims":{"Streak":<today-1>,"Chart":<today>},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}` (merged, it also resets doubloons to 100 and protectedVoyagesLeft to 0)." "`GP` = `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":<today>,"loginStreak":1,"dailyClaims":{"Streak":<today>,"Chart":<today>},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":3}}`." "`G` is line 15996's JSON verbatim (with ownedCosmetics and loadout); `<today>`, `<today-1>` = `math.floor(os.time() / 86400)` (− 1), in the same call."

8. [LOW] architecture.patched.md 17048 (Terms, DH) and every 'SpawnRival (port)' shorthand: Every shorthand 'SpawnRival (port)' depends on the tier being passed as the second argument. `DH("SpawnRival", "<name>", "port")` gives tier "port", and devSpawnRival returns `bad tier`. 'ShieldEnd own' has the same kind of gap.
   FIX: Add to the DH bullet: "Shorthands: 'SpawnRival (port)' is `DH("SpawnRival", "<name>", 0, "port")`; 'ShieldEnd own' / 'ShieldEnd rival' are `DH("ShieldEnd", "<name>", "own")` / `(…, "rival")`; 'RaidMe', 'RivalLetGo', 'RivalBank', 'HitOwn', 'StealRay' each take only the name."

9. [LOW] architecture.patched.md 17367 (TH13): The explanation is wrong about the mechanism. devRivalBank pays salvage to `Players:GetPlayerByUserId(item.stolenFromUserId)`, not to originUserId. Rival_8's devSynthGrab → stampStolen overwrote stolenFromUserId (-1007) with your UserId.
   FIX: "… → `banked salvage=100 paid=true`. The robber is paid salvage because Rival_8's grab re-stamped the chest's stolenFromUserId (from -1007 to your UserId; stampStolen); -1007 is no Player and gets nothing;"

10. [LOW] architecture.patched.md 17073-17074 (Pier respawn), 20357 (walkthrough step 4): No instance is named Pier1. The pier deck is Workspace.Map.HarborCove.Pier.PierSection01.Deck, at (0, 3.5, 106), size 24×1×12. The point (-10, 7.5, 110) also lies over Berth3.Gangplank (x -14.5..-8.5, top 5.0), so the character lands on the gangplank, one stud from the hull's beam line. Respawn answers `busy` if BoardingService ever counts that as aboard.
   FIX: "teleport to the pier deck (-2, 7.5, 106) (Workspace.Map.HarborCove.Pier.PierSection01.Deck, clear of Berth3.Gangplank) with `AgentControl.teleport`, a reported transport;" and, in the walkthrough step 4: "character_navigation onto the pier (Workspace.Map.HarborCove.Pier) near (-2, 7.5, 106), then across `Berth3.Gangplank` …"

11. [LOW] architecture.patched.md 17140-17143 (step 0a, 0b): D0 gives the expected line but no chunk; cycle 16 named "cycle 14's chunk with cycle 15's dev list of 10 names". 0b diffs against HEAD, which moves as cycle-17 commits land; cycle 16 pinned the mirror commit.
   FIX: 0a: "**D0** (cycle 14's chunk with cycle 15's dev list of 10 names; cycle 17 adds no Dev attribute): expect …" 0b: "`git diff --stat e5d5ed2 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing (mirror 16a);"

12. [LOW] architecture.patched.md 17497 (#7 annotation) and 17483 (decisions list): The #7 annotation and the decisions list cover a Protected target, but not the shooter rule. pvpAllowed and StealRules.hitAllowed also refuse a hit from a Protected shooter (P1 proves it).
   FIX: #7: "(cycle 17: from M5g, cannon hits also damage other players' ships at sea, ships only, no avatar effect, no sink credit, never inside safe water (grown by 40 studs), never on a Protected ship and never from a Protected shooter. Answer before the M5g live_publish.)" decisions: "a Protected target takes no player hit, and a Protected shooter deals none;"

Verified:
- S1 arithmetic against the patched StealRules: payouts 300/75/112/37/9, salvage 100/37/12, conservation, payoutPercent rows, holdOk rows (needed 1.6, stale > 3.5), all 19 grabRefusal rows (shield 100.01 vs 100, protected before shield), hitAllowed, shipOpen, bankSplit 2/450/2/187/2 with salvage 7:37 and -1001:100, harbor 2/200/0/0/0. All give '0 failed '. On mirror 16a it errors (no StealRules).
- S2 expected tail ' | steal=2/300/40/25/25/900/1.5 cooldown=1.6 protected=3 open=false' matches the Balance rows. Messages 1-36 in mirror 16a put PracticeSunk 9, Banked 18, GiftChest 21, CargoSaved 22 and PartyHarborFull 36, so the new rows are 37-43. Content and Balance require nothing, so the clones require cleanly.
- Studio (Edit, read-only): StealPrompt, StealService and NotOwnShip have 0 hits; OpenSeaEnabled=false; StudioDataMode=Memory; no Dev attributes set; compile headroom CargoService +107, BankService +155, HullService +139, ShipRegistry +141, BoardingService +140, PlayerData +80, Main +126, HudController +33 (equals the survey).
- Template reads: RackBase (0,5.5,-20) 12×1×8 CanQuery true; RackFrame union CanQuery false; Capstan (0,6,-12) 4×2×4; HoldHatch (0,5.5,-7) with Stow/Bank/Ashore (reach 8); CannonSeats (±5.5,5.5,∓9); BailPrompt (0,5.5,10) reach 10, 'Bail water'; all 11 prompts E and OnePerButton; IsleLanding AshorePoint (-380,7.5,-697).
- Ray geometry (manual OBB slab test on the template): from the stand point (3,8,-13)+1.5 and from (2.5,8,-11)+1.5, the first hit is RackBase (clear=true; without the 1.5 lift the second ray would hit the Capstan). From (14,1,-16) the first hit is the HullBody voxels (clear=false).
- #55 distances: N1 4.72 vs 6.36, N4 6.34 vs 7.84, N5 4.72 (CannonStarboard2) vs 7.84, bail-alone at (0,8,3.5) 6.96 with the aft seats at 8.17 > 8. On mirror 16a the Prompt read's Enabled fields (ashore/cannonS1/bail) read true, so N1-N5 fail there.
- World: BankZone (0,10,155) 280×40×190 contains Berths 1-4. HarborSafeZone (0,52,120) 520×200×560, shrunk by 40, contains the BankZone, so StealService turns live. Apron west puts the raw zone at x -605..-85 and the grown zone at -645..-45, so the rival at -65 is inside grown but not raw, and DH Mode(-65,110) → inSafe=false. The port rival box at (-65,0,110) is clear; starboard has 13 blockers (refused blocked).
- Berth orders: OpenSeaBerthOrder {1,2,5,6,7,8,3,4}, so a Rejoin lands at Berth 1 and a Pier respawn plus Respawn 3 is needed before every SpawnRival. Respawn returns 'Ship_<UserId> berth=3'.
- DevHooks grammar: Main onDevInvoke(op, first, second, third) → StealService.dev(op, target, second, third), and SpawnRival(name, tier, side) maps correctly. PeekStore takes a UserId; SaveNow, Cargo and GiveChest take the name. The SpawnRival, RaidMe, RivalLetGo, RivalBank, ShieldEnd, HitOwn and Steal return strings match the expected lines (including 'grabbed uid=%d type=%s slot=%d shieldLeft=%d' and 'banked salvage=%d paid=%s').
- Values: Small 50, Captain 150, Gilded 400, so the rival rack totals 550. Payouts: walkthrough 100+300=400; TH11 175 (75 at 25%); TH13 175+100=275; V4 100+100=200. A stolen-only bank leaves voyagesBanked, chestsBanked and valueBanked unchanged and does not decrement protection (credit's ownCount guard).
- Let-go paths: the TH5 drop (E9), the TH8 HitOwn, the TH9 death (CharacterRemoving is watched, so LoadCharacter triggers onCarrierDown), the TH10 and TH12 leave (clear → releaseStolen; dropRay excludes Loot), the V3 back slot=2 (freeSlot lowest-first) and the V6 float with ForUserId = originUserId. A held/restored rack keeps the same CargoItem objects, so the stolen and personal fields survive a Respawn (TH11, V7).
- Timing: StealService CheckHz 4 (0.25 s) meets the 0.5 s reads. ProtectionOver is delayed 4 s (within 6 s). Hull 100 with Cannon.Damage 20 gives P2 80 and P4 four more hits to sink. Sink.Seconds 8 is under the 12 s read. Cannon.ReloadSeconds 3 fits the 3.5 s gaps. The 900 s pair lock is respected in sessions S and V (a new rival key each time). The PvP water cap (0.8) does not block sinking, because health 0 sinks.
- HudController: CANNON.ServerModeAttribute and OpenSeaMode exist; _trackedPrompts, _ownShip, ownShipId and characterRoot are declared before _cargo; applyFilter toggles prompt.Enabled, so the Prompt read and the TH6 steal=false reflect the filters. A client-local WaterLevel flips _cannon.leaking through the attribute signal, and the server's setIfChanged never overwrites it.
- Step 8: #55's buglist text matches the FIXED note; next_planned row 0 is the M5c row to replace; waiting_on_aiden #6 and #7 exist (questionnaire). Mirror 16a (e5d5ed2) equals HEAD db19793 for src-mirror.

## document-executability: NEEDS FIXES (12)

1. [MEDIUM] 17489 (Build Order M5c step 8, ROLLBACK line): `git revert --no-edit <first cycle-17 commit>..<last>` leaves out the first commit of the range, because git revert A..B never reverts A. The first cycle-17 commit is db19793 ('cycle 16 verify: STAGED v196 (M5b2, dark); cycle 17 step 1'). It mixes the cycle-16 STAGED record with cycle 17 step 1, so a literal reading reverts the wrong set. Cycle 16's line (17042) names the anchor commit and says it stays; this line should do the same.
   FIX: - **ROLLBACK line:** "git revert --no-edit db19793..<last cycle-17 commit>. This reverts every cycle-17 commit after db19793. db19793 stays: it holds the cycle-16 STAGED v196 record and cycle 17 step 1. In Studio (Edit), delete ServerScriptService.Services.StealRules and StealService, then re-sync the 10 changed scripts (Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main, HudController) from the reverted mirror. No instance was created in Edit. No data step: every new write ran only on a Studio open-sea server (Memory store), and the switch stayed off. Restoring v196 in Version History (the rollback target of the cycle-17 stage; v196's own rollback is v185) also reverts the team's working place (HOLD FAST); that restore is Aiden's call."

2. [MEDIUM] 3929, 3935, 3937, 4044 (Scripts Detail, CargoService): The M4 Scripts Detail for CargoService has no cycle-17 annotation, so three statements are now false. (1) 'pickupPos is set once ... and never moves after that': stampStolen resets it at a grab, and releaseStolen re-anchors it on a float. (2) clear 'destroys the carried chest and every rack chest': a stolen chest now lets go instead. (3) The CargoItem type and the Requires list lack the stolen fields, personal and StealRules. The luau-reviewer's case walk and the playtester both read this block. ShipRegistry (2353-2359) and HullService (3478) were annotated, but CargoService was not.
   FIX: 3929: append ' [cycle 17] and StealRules (pure).'
3935: append ' [cycle 17] Plus server-memory-only `stolenFromUserId: number?, stolenFromShipId: string?, payoutPercent: number?, personal: boolean?` (never attributes; Script Modifications, "Cycle 17", CargoService E3).'
3937 becomes: '  - `pickupPos` is set once, at the first pickup from a spawn point. [cycle 17] Only a stolen chest's anchor moves: stampStolen resets it to the victim HullRoot's flat position at the grab, and releaseStolen re-anchors it to the float point.'
4044 becomes: '  - destroys the carried chest and every rack chest of the player's ship (then `_shipCargo[ship] = nil`). [cycle 17] A carried, racked or held chest with `stolenFromUserId` is never destroyed: it lets go to its victim through releaseStolen;'

3. [LOW] 4090, 4094-4098, 4117 (Scripts Detail, BankService): The BankService detail still describes the M4 module only. It shows credit(player, items, payout): boolean and the M4 write list, and the export list omits salvage, endProtection and isBusy. Cycle 17 changes all of these (the split credit returns (boolean, boolean)).
   FIX: 4090: append ' [cycle 17] and StealRules.'
After 4097 add: '  - [cycle 17, M5c1] `stats.robberies` and, on open-sea servers, `stats.protectedVoyagesLeft − 1` (credit's split); the victim's `doubloons` and `stats.timesRobbed` (`salvage`); `stats.protectedVoyagesLeft = 0` (`endProtection`, the grab).'
4098: after '[cycle 12] `grantChart`,' insert ' [cycle 17] `salvage`, `endProtection`, `isBusy`,'.
4117: prefix '[cycle 17: superseded by `credit(player, split: StealRules.BankSplit, openSea): (committed, lastProtectedVoyageEnded)`; Script Modifications, "Cycle 17", BankService] '.

4. [LOW] 4823 (Steal rules, Solo proof): '`RivalLetGo(name)` and `RivalBank(name)`: the synthetic thief banks, and you get salvage' describes RivalLetGo wrongly. RivalLetGo calls devSynthLetGo/releaseStolen (back onto your rack, else a float). It never banks and pays no salvage, which V3 and V6 rely on.
   FIX:   - `RivalLetGo(name)`: the synthetic thief lets go (`back slot=<n>` onto your rack, else `floated` for you; `lost` or `none`);
  - `RivalBank(name)`: the synthetic thief banks, and you get salvage (`banked salvage=<n> paid=<bool>`);

5. [LOW] 20341 (Steal walkthrough, Setup): The setup says PeekStore takes 'the player name first', but Main forwards PeekStore as (op, first = UserId), and the proof on 20331 calls `DH("PeekStore", <UserId>)`. A computer-player that follows the setup line passes a name and gets no store read.
   FIX: - Its DevHooks calls are Respawn, SpawnRival, Steal and SaveNow, each with the player name first, and PeekStore with the UserId (`DH("PeekStore", <UserId>)`, as in the proof). The apron moves are Server-datamodel writes. Every other action is navigation, keys or buttons.

6. [LOW] 1480 (changelog live-safety contract 3): 'Only `stealableItem` and `canGrab` read the personal flag' is false. The Studio-only `devStealState` also reads it (`personal = item.personal == true`), and canGrab reads it only through stealableItem. A reviewer who greps `personal` will report a contradiction.
   FIX:    - Only `stealableItem` (and canGrab through it) and the Studio-only `devStealState` read the personal flag.

7. [LOW] 17236 (Build Order step 3, reviewer focus): The grep claim '`stolenFromUserId =` is assigned only in stampStolen, grabFromRack's reclaim branch and releaseStolen' misses E6's newItem initialiser (`stolenFromUserId = nil,`), so the reviewer's grep returns a fourth site.
   FIX:        - `stolenFromUserId =` is assigned only in newItem's nil initialiser (E6), stampStolen, grabFromRack's reclaim branch and releaseStolen;

8. [LOW] 1383 (changelog Cycle 17 intro); header line 3: The stage facts are incomplete. Cycle 16's intro (1547) records the stage's verify and rollback target, but cycle 17 records only 'staged as v196'. state.json stats.last_stage reads 'STAGED v196 ... IDENTICAL ... Rollback: v185 (cycles 14+15)'.
   FIX: 1383: 'This is the fourth slice of M5 "Open Sea". M5b2 passed the quality gate in cycle 16 and is STAGED as v196 (2026-10-07; Path B; roblox-publisher verify IDENTICAL; rollback v185). Mirror 16a (45 scripts, 11 remotes) is identical to v196. ...'

9. [LOW] 21254 (Sources) and 21302 (Files read): Line 119 says cycle 17 ran an online TYPE B re-check (a web search plus the Cargo Pirates game page) and adds an originality row (1820). The Sources list starts at cycle 16, and there is no 'Files read (cycle 17)' block, so the originality row has no cited source.
   FIX: Insert before '- Cycle 16 (M5b2 Party facts, 2026-10-06):':
'- Cycle 17 (TYPE B re-check, 2026-10-07):
  - [Cargo Pirates [BETA]](<the game-page URL from the cycle-17 survey>)
  - the web search used for the re-check (query and date)'
and insert before 'Files read (cycle 16):' a 'Files read (cycle 17):' block that lists the architecture sections, the mirror 16a files (CargoService, BankService, HullService, ShipRegistry, BoardingService, PlayerData, Main, HudController, Balance, Content, PlayerSchema) and state.json fields the architect read.

10. [LOW] 17270-17277 (Build Order step 5, playtester expectations): The manifest gives expectations only for Tests 1, 3, 6, 7 and 8. Tests 2, 4 and 5 have none, so the playtester must guess them. Test 6 says 'match S2', but S2 prints only 7 Steal keys. HoldFraction, HoldGraceSeconds, PromptMaxDistance, ServerSlackStuds, StealPointOffset, RayOvershootStuds, LevelGapThreshold, ProtectionToastDelaySeconds, CheckHz and the 7 Dev rival rows are never pinned.
   FIX:      - Test 2: StealRules and StealService have substance (StealService > 20 KB, StealRules exports tierOf, payoutPercent, salvageOf, thiefPayout, isStolen, bankSplit, isProtected, shipOpen, grabRefusal, holdOk and hitAllowed); no `wait(`, `spawn(`, `loadstring` or `TODO`.
     - Test 4: Workspace 306 BaseParts, the Sloop template 179, no new tag; D0 reads prompts=29.
     - Test 5: no GuiObject added or changed (ShipHud, CrewGui and ShipwrightGui as mirror 16a).
     - Test 6: Balance.Steal = {GrabHoldSeconds 2, HoldFraction 0.8, HoldGraceSeconds 1.5, PromptMaxDistance 6, ServerSlackStuds 2, StealPointOffset (0, 0.5, 4), RayOvershootStuds 1, RayLiftStuds 1.5, ShieldSeconds 300, RepeatVictimLockSeconds 900, SafeZoneMarginStuds 40, SalvagePercent 25, LevelGapThreshold 2, LowTargetPayoutPercent 25, ProtectionToastDelaySeconds 4, CheckHz 4}; NewPlayer.ProtectedVoyages 3; RemoteCooldowns.StealPrompt 1.6; Dev.RivalKeyBase -1000, RivalAbeamStuds 40, RivalHoldOffset CFrame(4, 5, -13), RivalMaxTier 5, RivalRackTypes {Captain, Gilded}, RivalClearanceSize (20, 12, 64), RivalClearanceOffset CFrame(0, 4, 0); no Splash table and no RemoteCooldowns.Crew_Splash; Server.OpenSeaEnabled false; Content.Messages 37-43 as Raided..ProtectionOver.

11. [LOW] 17452 (session N, N4); 17456 (N5): N4 says 'Press E', but AshorePrompt has HoldDuration Landing.AshoreHoldSeconds 0.3 (Studio read: '👣 Go ashore', r=8), so a tap may not trigger it. N2 states a 0.6 s hold, but N4 does not. N5 leaves the expected `action` text unnamed; the template's BailPrompt ActionText is 'Bail water'.
   FIX: 17452: '         - E (`user_keyboard_input`, hold 0.6 s; AshorePrompt holds 0.3 s) → within 2 s your root is within 4 studs of IsleLanding.Bollard.AshorePoint (-380, 7.5, -697).'
17456: '         - Teleport to (0, 8, 3.5). The Prompt read shows `bail=true` and `action=true/Bail water`.'

12. [LOW] 8863 (StealService EDGE CASES); 20539 (Risk Areas); 1460-1462 (changelog shield/Protected decision): The doc claims that who was robbed and who is new 'stays server-side'. The StealPrompt's absence, together with the replicated ship attribute CargoCount > 0 on a ship outside the grown zone, lets any client infer that the ship is Protected or shielded. A grab also drops CargoCount and removes the prompt in the same frame. The rationale overstates the privacy. It is not a safety hole, because Protected ships cannot be robbed.
   FIX: 8863: '    - **The prompt's presence shows every client that a ship can be robbed now.** That is the gameplay cue. A client can infer that a ship with CargoCount > 0 outside safe water but no prompt is shielded, Protected or mid-bank; the reason, the deadline and the player's protected-voyage count stay server-side.'
20539: '- **LOW [cycle 17]: the StealPrompt's presence tells every client that a ship can be robbed right now,** and its absence on a laden ship outside safe water hints that the ship is shielded or Protected. That is the gameplay cue. The reason, the deadline and who is new are never sent. Accepted.'

Verified:
- check_md.mjs on architecture.patched.md: exactly 1 issue, the known baseline Shore-table '|x|' row (line 5777); no new table or fence defect.
- Markers present: '# Hold Fast — Architecture Document' (line 1), HOOK:, ORIGINALITY CHECK: PASS, CONTENT LABEL TARGET: Minimal, KITS USED: none, PART BUDGET: 2800 (306 actual), Data Flow remotes table with validation on all 11 as-built rows plus Crew_Splash marked [M5c2], PLAY-TEST WALKTHROUGH with cycle-17 header and proof `Players.<name>.Doubloons == 400` + PeekStore robberies 1 / voyagesBanked 1, 'ARCHITECTURE COMPLETE' as the last line (21346).
- Studio Edit: S1's pure StealRules rows run against the doc's StealRules functions returned '0 failed'; Content.TreasureTypes Small=50, Captain=150, Gilded=400, Chart=150, Streak=100, so the boot assert (50 → 9 and 12) and rival rack value 550 hold.
- StyLua (Luau syntax) parses StealRules, StealService, S1, S2, the Steal hold, Prompt read, Face and Steal census snippets with no parse error.
- Toast widths at 14 px GothamBold (TextService, Edit): 231, 219, 218, 241 (with arg 2400), 195, 167, 243; all are 338 or less, matching the 'at most 243' survey read. Current Content has 36 Messages, so rows 37-43 are appended.
- Template reads (Edit): RackBase (0,5.5,-20) 12x1x8 CanQuery true; Capstan (0,6,-12) 4x2x4; HoldHatch (0,5.5,-7); BailHatch (0,5.5,10) BailPrompt 'Bail water' r=10; CannonPrompts at (±5.5,5.5,±9) 'Man cannon' r=8 with OwnerOnly/WhenEmptyHanded/InSparringOnly/AfterTutorial; AshorePrompt r=8 WhenAshore; every prompt is E and OnePerButton; AboardVolume (0,13,0) 20x16x64; RackFrame CanQuery false. The bug #55 distances (4.72/6.36, 6.34/7.84, 4.72/7.84, 6.96/8.17) are consistent.
- Rack-ray geometry against the template: from (±3,9.5,-13) and (2.5,9.5,-11) the first CanQuery hit is RackBase, clearing the Capstan; from the water point (14,2.5,-16) hull parts block it first (TH3's clear=false).
- World reads: Berth3 ShipPivot (-25,0,110) yaw 0; the port-side rival spot (-65,0,110) has no colliding part in the 20x12x64 box, while the starboard spot is blocked by Pier piling. HarborSafeZone (0,52,120) is 520x200x560, BankZone x±140 z60..250 fits inside the 40-shrunk apron (the boot check passes), and IsleLanding.Bollard.AshorePoint is at (-380,7.5,-697).
- Mirror 16a FIND targets exist: PlayerData SEED_STATS_FIELDS (:401-402), economyChanged chestsBanked line (:591), devSession voyagesBanked (:1608); ShipRegistry header (:9), AI_NAME_PREFIX, _aiShips (:72), release guard and `_aiShips[ship] = nil -- last` (:189), inSafeZone (:760); BoardingService isAboard/standingAboard/isSinking; BankService CHART_REFUSED, credit (:114-139), onBankPrompt `local payout = 0` through task.spawn(lidBeat) (:245-267); HullService comment (:492-493) and `-- [M5] a hull inside a SafeZone ...` branch (:508-509); Main ChartService require/init, leave comment (:345), CargoService.clear (:346), the `elseif op == "Mode"` site, and findPlayer/callDev/safeCall; Balance VoyagePrompt, Party and Dev tables; Content PartyHarborFull (:294); HudController ForUserIdAttribute, promptAllows type, treasureRowDone, refreshInSparring() -- [M2], and the locals referenced from _cargo (_trackedPrompts, _ownShip, ownShipId, characterRoot, CANNON, VoxelParts, ReplicatedStorage) are all declared above _cargo.
- Code walk: releaseStolen, stampStolen, letGoTarget and grabFromRack reference only locals defined earlier (dropRay, yawOf, stowInto, floatItem, cloneChest, forget, endCarry, watchCarrier); the death and drop paths end the carry correctly; adoptPart makes rack chests CanQuery false, so the ray can only stop on RackBase; HullService's isAiShip is OwnerUserId == 0, so rivals take player-ship rules and Hull.MaxHealth 100 (5 hits at Cannon.Damage 20); sinkDespawn on an ownerless rival releases and destroys it (P4).
- Drill arithmetic checked: H2 300, H4 +125, TH4 Gilded percent 100, TH11 own.value 75 and doubloons 175, TH13 salvage 100 and doubloons 275, V4 doubloons 200, walkthrough proof 100 + 300 = 400; RaidMe, SpawnRival, RivalBank, ShieldEnd, HitOwn and StealRay return strings match the code's string.format; the refusal order gives V2 shield, V4 pairlock, V7 nothing, V8 protected and TH7 pairlock.
- Consistency: no stale ship attribute Protected/ShieldUntil anywhere (only the census and reviewer greps that prove its absence); SinkFloatsCargo, MaxChestsPerRaid, SalvageShare and LowTargetPayoutFactor are gone from Config; Splash.* and RemoteCooldowns.Crew_Splash are tagged [M5c2] 'not added in cycle 17'; Crew_Splash [M5c2] in the tree and Data Flow; counts 47 scripts / 11 remotes / 306 parts / 0 schema change agree across the header, changelog, Script Modifications, Build Order and Mobile checklist; state.json last_stage confirms v196 IDENTICAL with rollback v185.
