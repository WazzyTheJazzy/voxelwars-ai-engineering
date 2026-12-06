=== REVIEW REPORT ===
Cycle: 17
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-017/luau-reviewer-value.md
Architecture: gamemaster/architecture.md (commit f880d43)
Task: M5c1 Steal (dark: StealService.init returns on Harbor) plus bug #55 client fix. Value lens: dupe and value conservation, and Data.
Scope: MEDIUM (value lens) — 4 scripts read in full (CargoService 1620, BankService 578, StealService 847, StealRules 217 = 3262 lines). Also read: PlayerData update, economyChanged, canWrite, mergeSeed/SEED_STATS_FIELDS, devSeed and dev; HullService applyHit and fireHit; ShipRegistry release, adoptPart, releasePart, inSafeZoneGrown, devSpawnRival and devDespawnRival, plus the spawnFor preparing order (453 vs 468); Main leave; BoardingService.standingOn. 14 integration points checked. Out of scope: HudController (bug #55), the Balance and Content rows beyond the keys used here, and the exploit and live-safety lenses (other reviewer runs).
Completeness: every in-scope script read to its last line. Studio byte counts match mirror 17a for all 8 scripts I checked (CargoService 55380, BankService 21501, StealService 29211, StealRules 6339, PlayerData 57582, HullService 25221, ShipRegistry 31912, Main 28974). Every cited line was confirmed with script_read.
Play session: none (get_studio_state: Edit only). Edit was read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Scripter ISSUES #1 (StyLua puts inExclusiveGroup's or-chain on one 143-column line): accepted. StyLua 2.5.2 forces this layout, F1 and Selene are clean, and no convention that gates applies. No issue.
- Scripter ISSUES #2 (76 comment lines over 100 columns, verbatim from the spec): accepted. StyLua does not reflow comments, the line-length rule is not one that gates, and Selene reports 0. No issue.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 1)

#1 [MEDIUM]: A failed re-robbery returns a stolen chest clean to the first robber, erasing the first victim's salvage and adding a shield
Location: ServerScriptService.Services.CargoService:507-517 (stampStolen), :544-616 (releaseStolen), :1229-1237 (grabFromRack reclaim)   (mirror: ServerScriptService/Services/CargoService.luau:507, 544, 1229)
Expected: Steal rules say a stolen chest that a thief banks pays the thief v×75%×p and pays its victim 25% salvage. The only way to get a chest back clean is a reclaim by its own victim.
Actual: stampStolen re-stamps a chest that is already stolen to the rack owner (`item.stolenFromUserId = victimKey`, `item.originUserId = victimKey`). Then any let-go (drop, death, reset, leave, landed hit, unanswerable carry) runs releaseStolen, which clears every stolen field and stows the chest back on that rack owner's rack as his own.
Case walk: A robs B, so the chest is stolen from B and sits on A's rack. An alt C grabs it from A (the stamp now says stolen from A). C drops it overboard. releaseStolen puts it back on A's rack with no stolen fields. A banks 100% as own (valueBanked, chestsBanked, voyagesBanked) with robberies +0. B's 25% salvage and timesRobbed are gone. A also gets the 300 s shield from C's grab, so nobody else can rob A for 5 minutes.
The second half of the same gap: B reclaiming his own chest from C's rack is no longer a reclaim (`stolenFromUserId` is A, not B), so B gets his own chest back at 75% and pays C 25% salvage.
Value is conserved (thief share + salvage stays at or below v) and nothing is duplicated. This is a rule bypass you can farm with alt accounts, once per alt per 15-minute pair lock.
Impact: Dark today (OpenSeaEnabled=false). Once live, two accounts can launder stolen chests to full value and shield the launderer. It must be closed before the M5g live gate.
Fix: architect — decide where a re-robbed chest goes on a let-go. The option below sends it home to its first victim, keeps "robbing a robber pays that robber the salvage" when the chest is banked, and keeps "a floating chest is never stolen". Then luau-scripter pastes the blocks below. The focus-list invariant gains `priorStolenFromUserId =`, assigned only in newItem, stampStolen, the grabFromRack reclaim and releaseStolen.
Current code (CargoItem type, the payoutPercent/personal fields):
```lua
	payoutPercent: number?, -- StealRules.payoutPercent, stamped at the grab
	personal: boolean?, -- gift and chart chests: never stealable
}
```
Replacement code:
```lua
	payoutPercent: number?, -- StealRules.payoutPercent, stamped at the grab
	priorStolenFromUserId: number?, -- [review c17 #1] the first victim when a stolen chest is robbed again
	personal: boolean?, -- gift and chart chests: never stealable
}
```
Current code (newItem):
```lua
		payoutPercent = nil,
		personal = nil,
	}
end
```
Replacement code:
```lua
		payoutPercent = nil,
		priorStolenFromUserId = nil,
		personal = nil,
	}
end
```
Current code (stampStolen, lines 507-517):
```lua
local function stampStolen(item: CargoItem, victimShip: Model, payoutPercent: number)
	local key = victimShip:GetAttribute("OwnerUserId")
	local shipId = victimShip:GetAttribute("ShipId")
	local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
	local victimKey = if typeof(key) == "number" then key else 0
	item.stolenFromUserId = victimKey
	item.stolenFromShipId = if typeof(shipId) == "string" then shipId else nil
	item.payoutPercent = payoutPercent
	item.originUserId = victimKey
	item.pickupPos = if hullRoot then hullRoot.Position * HORIZONTAL else nil
end
```
Replacement code:
```lua
local function stampStolen(item: CargoItem, victimShip: Model, payoutPercent: number)
	local key = victimShip:GetAttribute("OwnerUserId")
	local shipId = victimShip:GetAttribute("ShipId")
	local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
	local victimKey = if typeof(key) == "number" then key else 0
	-- [review c17 #1] robbing a robber keeps the chest's first victim for the let-go
	local earlier = item.stolenFromUserId
	item.priorStolenFromUserId = if earlier ~= nil
		then (item.priorStolenFromUserId or earlier)
		else nil
	item.stolenFromUserId = victimKey
	item.stolenFromShipId = if typeof(shipId) == "string" then shipId else nil
	item.payoutPercent = payoutPercent
	item.originUserId = victimKey
	item.pickupPos = if hullRoot then hullRoot.Position * HORIZONTAL else nil
end
```
Current code (grabFromRack, lines 1229-1237):
```lua
	local reclaim = item.stolenFromUserId == thief.UserId
	stampStolen(item, victimShip, payoutPercent)
	if reclaim then
		-- [cycle 17] your own chest back: no longer stolen (full value, no salvage, no robbery)
		item.stolenFromUserId = nil
		item.stolenFromShipId = nil
		item.payoutPercent = nil
		item.originUserId = thief.UserId
	end
```
Replacement code:
```lua
	local reclaim = item.stolenFromUserId == thief.UserId
		or item.priorStolenFromUserId == thief.UserId -- [review c17 #1] the first victim takes it back
	stampStolen(item, victimShip, payoutPercent)
	if reclaim then
		-- [cycle 17] your own chest back: no longer stolen (full value, no salvage, no robbery)
		item.stolenFromUserId = nil
		item.stolenFromShipId = nil
		item.payoutPercent = nil
		item.priorStolenFromUserId = nil
		item.originUserId = thief.UserId
	end
```
Current code (releaseStolen, lines 544-616): the function as quoted in Studio, from `local function releaseStolen(item: CargoItem): string` to its closing `end` (return "floated").
Replacement code (complete function):
```lua
local function releaseStolen(item: CargoItem): string
	local victimKey = item.stolenFromUserId
	if victimKey == nil then
		return "none"
	end
	-- [review c17 #1] a re-robbed chest goes home to its first victim, never clean to the robber
	local homeKey = item.priorStolenFromUserId or victimKey
	local carrier = carrierOf(item)
	for key, synth in _synthCarried do
		if synth == item then
			_synthCarried[key] = nil
			_synthShip[key] = nil
		end
	end
	local model = item.model
	if item.holder == HOLDER_RACK and model ~= nil then
		local rackShip = VoxelParts.shipOf(model)
		if rackShip ~= nil then
			removeFromList(_shipCargo[rackShip] or {}, item)
			ShipRegistry.releasePart(rackShip, model)
			publishCargo(rackShip)
		end
	end
	local base = baseOf(item)
	local letGoAt: CFrame? = if base ~= nil and base:IsDescendantOf(workspace)
		then letGoTarget(base.Position)
		else nil
	item.stolenFromUserId = nil
	item.stolenFromShipId = nil
	item.payoutPercent = nil
	item.priorStolenFromUserId = nil
	item.originUserId = homeKey
	if item.model == nil then
		item.model = cloneChest(item) -- a held chest had data only
	end
	local victim = Players:GetPlayerByUserId(homeKey) -- nil for a Studio rival key
	local victimShip = if victim then ShipRegistry.getShip(victim) else nil
	if item.model ~= nil and victimShip ~= nil and not isSinking(victimShip) then
		local slot = CargoService.freeSlot(victimShip)
		if slot ~= nil and stowInto(victimShip, item, slot) then
			if victim then
				notify(victim, "ChestBack")
			end
			if carrier then
				notify(carrier, "ChestSlipped")
			end
			return "back"
		end
	end
	if letGoAt == nil and victimShip ~= nil then
		local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
		if hullRoot then
			local outboard = hullRoot.CFrame * CFrame.new(Balance.Cargo.OutboardStuds, 0, 0)
			letGoAt = CFrame.new(outboard.X, Balance.World.SeaLevelY, outboard.Z)
				* yawOf(hullRoot.CFrame)
		end
	end
	if item.model == nil or letGoAt == nil then
		forget(item)
		if carrier and _carried[carrier] == item then
			endCarry(carrier, true)
		end
		return "lost"
	end
	-- The victim's stow anchor is where the server floats it: ships move only on the server, so the
	-- anti-teleport rule holds, and a victim who sailed on can still stow it.
	item.pickupPos = letGoAt.Position * HORIZONTAL
	floatItem(item, letGoAt)
	if victim then
		notify(victim, "ChestFloating")
	end
	if carrier then
		notify(carrier, "ChestSlipped")
	end
	return "floated"
end
```
Proof to add (computer-player or a Studio drill): rob a rival, stow, RaidMe-style re-grab, let go. The chest must go to the first victim and never come back clean to the first robber's rack.

#2 [MEDIUM]: The drop and landed-hit let-go paths lack the r4 rule, so a let-go that throws can leave a clean chest in the thief's hands
Location: ServerScriptService.Services.CargoService:855-859 (onDrop) and :1265-1281 (letGoFromShip)   (mirror: ServerScriptService/Services/CargoService.luau:857, 1269)
Expected: [r4] (letGoUnanswerable 1288-1304, and the same rule in onCarrierDown 706-712): a let-go that throws while the chest is still carried forgets it, so the chest is never kept or banked as the carrier's own.
Actual: onDrop calls `releaseStolen(item)` bare, inside the Cargo_Drop OnServerEvent handler. letGoFromShip calls it bare inside a loop; fireHit's pcall contains the error, but the loop stops at that chest. releaseStolen clears the stolen fields at lines 569-572, before stowInto or floatItem. A throw after that line leaves `_carried[thief] == item` with no stolen fields. letGoUnanswerable then skips the chest (`item.stolenFromUserId ~= nil` fails), so the thief stows it (withinStowRange still uses the victim-hull anchor) and banks it at 100%, and the victim gets no salvage.
Impact: Needs an internal error, so it is rare. When it happens, the split and the victim's salvage are bypassed. No value is duplicated.
Fix: luau-scripter — add one helper after `releaseStolen`, then call it from onDrop and letGoFromShip.
Replacement code (new block, paste directly after releaseStolen's closing `end`, before the `-- Stow checks 3-9` comment):
```lua
-- [review c17 #2] A carried stolen chest's let-go with the r4 rule: a releaseStolen that throws while
-- the chest is still carried forgets it, so it is never kept (or banked) as the carrier's own.
local function letGoCarried(player: Player, item: CargoItem): boolean
	local ok, err = pcall(releaseStolen, item)
	if ok then
		return true
	end
	warn("CargoService: a stolen let-go failed for " .. player.Name .. ": " .. tostring(err))
	if _carried[player] == item then
		forget(item)
		endCarry(player, true)
	end
	return false
end
```
Current code (onDrop):
```lua
	if item.stolenFromUserId ~= nil and (ship == nil or ShipRegistry.getOwner(ship) ~= player) then
		releaseStolen(item)
		return
	end
```
Replacement code:
```lua
	if item.stolenFromUserId ~= nil and (ship == nil or ShipRegistry.getOwner(ship) ~= player) then
		letGoCarried(player, item) -- [review c17 #2] the r4 rule
		return
	end
```
Current code (letGoFromShip, first loop):
```lua
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and ShipRegistry.getShip(player) == ship then
			releaseStolen(item)
			released += 1
		end
	end
```
Replacement code:
```lua
	for player, item in table.clone(_carried) do
		if
			item.stolenFromUserId ~= nil
			and _carried[player] == item
			and ShipRegistry.getShip(player) == ship
			and letGoCarried(player, item) -- [review c17 #2] one pcall per chest (r4)
		then
			released += 1
		end
	end
```
Headroom: one top-level local in CargoService, which measured +99.

#3 [LOW]: Two forget paths in the ship lifecycle can destroy a stolen chest instead of letting it go
Location: ServerScriptService.Services.CargoService:946-950 (onShipDespawning, owner gone) and :972-974 (onShipPreparing, restore failed)   (mirror: CargoService.luau:948, 974)
Expected: the focus list says every `forget(` of an item that may be stolen sits in a branch that checked `stolenFromUserId`.
Actual: line 948 forgets every rack item when the owner is gone. Main's leave runs CargoService.clear first, which drains `_shipCargo`, so I found no reachable path today. Line 974 forgets a held stolen chest whose restore fails (no LootModels clone, slot nil or taken, or stowInto false) instead of sending it home.
Impact: rare, and a downward loss (nobody gains). Defence in depth.
Fix: luau-scripter — on the next touch of CargoService, route stolen items through releaseStolen in both branches. releaseStolen is defined above both functions.
Current code (line 946-950):
```lua
	else
		for _, item in items do
			forget(item)
		end
	end
```
Replacement code:
```lua
	else
		for _, item in items do
			if item.stolenFromUserId ~= nil then
				-- [review c17 #3] never destroyed with its thief's ship: it lets go
				local ok, err = pcall(releaseStolen, item)
				if not ok then
					warn("CargoService: a let-go failed in a despawn: " .. tostring(err))
					forget(item)
				end
			else
				forget(item)
			end
		end
	end
```
Current code (line 972-975):
```lua
		then
			warn("CargoService: a held " .. item.typeId .. " chest could not be restored")
			forget(item)
		else
```
Replacement code:
```lua
		then
			warn("CargoService: a held " .. item.typeId .. " chest could not be restored")
			if item.stolenFromUserId ~= nil then
				-- [review c17 #3] a stolen chest that cannot be restored goes home, never destroyed
				local ok, err = pcall(releaseStolen, item)
				if not ok then
					warn("CargoService: a let-go failed in a restore: " .. tostring(err))
					forget(item)
				end
			else
				forget(item)
			end
		else
```
Both branches key on stolenFromUserId, so Harbor parity holds.

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0)
- PolicyService: not applicable, no paid random items or trading. Doubloons are earned only, and steal is not a paid flow.
- Free text between players: no TextBox in the place (Edit scan: textboxes=0)
- Client-supplied amount/reward/position/outcome: none. StealPrompt.Triggered takes no payload. The server picks the chest (stealableItem: top non-personal slot), stamps the percent, computes split and salvage, and owns the hold timing. Cargo_Drop's payload is ignored. The character position is client-reported as in M4, bounded by the 250-stud anchor (accepted, Risk Areas cycle 17). StealService has no AssemblyLinearVelocity, ApplyImpulse, VectorForce, TakeDamage, BreakJoints, Explosion or .Health (Edit scan: 0).

VERIFIED CORRECT:
- Security (value paths):
  - onGrab (StealService 286-328) order: RateLimiter.allow first (287), then the prompt identity check (290), then grabRefusal over grabFacts, where `hasStealable = CargoService.canGrab(ship)` (280) and `writable` (279) are checked before `BankService.endProtection` (301). After that: grabFromRack (312), shield and pair lock (318-319), dropPrompt (321).
  - PlayerData.update is synchronous: deepCopy, pcall(mutator), reconcile, no yield (1194-1252). The grab is therefore one frame.
  - canGrab (1194-1202) tests exactly what grabFromRack needs: model, base, `_items` registration, IsDescendantOf(ship) (releasePart's own test) and the Loot folder. grabFromRack's character, seat and carry checks mirror grabFacts. A protection write never happens for a grab that moves nothing.
- Dupe case walk:
  - Grab: releasePart moves the model to Workspace.Loot, the item leaves the victim's list (1225-1228), its holder becomes carried, and the victim CargoValue republishes (1258). A victim sink, despawn or bank can no longer touch it.
  - Reclaim: the stolen fields clear at 1231-1237.
  - Drop off your own deck (856): releaseStolen.
  - Death and reset (701-702): releaseStolen, never placeOnDeath. On an error the chest is forgotten while still carried (709-711).
  - Landed hit: HullService.fireHit (pcall) calls onHit (411), which calls letGoFromShip with the carrier's ShipRegistry ship (1268).
  - Mid-carry Heartbeat (471): letGoUnanswerable with a per-chest pcall and forget (1288-1304). carryUnanswerable (447-455) covers no ship, no HullRoot, Sinking, grown zone and Protected, fail-closed.
  - Leave: Main.leave runs CargoService.clear first (Main 352), before ShipRegistry.despawn. clear (1323-1374) lets go the carried, racked and held stolen chests through letGoInClear, after `_carried` and `_shipCargo` are detached, and forgets only the non-stolen ones.
  - A stowed stolen chest returns when the thief leaves: rack branch (557-564), then `back` onto the victim's ship.
  - Victim leaving: their floats are forgotten (1357-1362); a carried chest stays with the thief, and later salvage is skipped because GetPlayerByUserId is nil (Bank 333-336).
  - Personal chests: stowGift and stowChart pass `true` (1067, 1097); devGive and devRivalRack pass `false`. stealableItem excludes `personal == true` (1180).
  - Thief sink with a stolen chest racked: it is held with its fields (941-943) and restored stolen (963-971). The preparing listeners run (ShipRegistry 453) before `_shipByPlayer` is set (468), so a let-go "back" cannot race a restore into the same slot.
  - Victim sink mid-carry: the chest is already outside the ship. On a let-go, a Sinking or absent victim ship floats it.
- Placement rules:
  - `stampStolen(` has exactly 2 call sites (1230, 1482).
  - `stolenFromUserId =` is assigned only at 279 (newItem), 512 (stampStolen), 1233 (reclaim) and 569 (releaseStolen).
  - releaseStolen picks the ship from the victim key, never the carrier's (576-577), and sets pickupPos only on the float path (607).
  - Floating chests are never stolen, because the fields clear before floatItem. So the float-expiry and FloatingLootMax forgets (467, 889) cannot destroy a stolen chest.
- Bank:
  - credit refuses a bad payout and makes one update (Bank 125-162). takeForBank (327) runs before the salvage loop (332-337).
  - salvage (204-216) requires a whole amount, `Parent == Players` and a writable update, and is never retried.
  - bankSplit (StealRules 102-135) gives exactly the M4 sum on a rack with no stolen chest.
  - thiefPayout plus salvageOf stays at or below v under integer floor division. The init asserts (801-823) keep the smallest chest at 1 or more each.
  - The openSea decrement applies only with an own chest (148-156).
  - CargoValue counts a stolen chest at thiefPayout (215-221), so the HUD matches the bank.
- Data:
  - PlayerData.update call sites: BankService credit 145, spend 182, salvage 208, endProtection 221, grantGift 378 (+undo 405), grantChart 447 (+undo 473); HullService 424 (pcall, shipsSunk); TutorialService 87; ShipwrightService 157 (the existing M4 loadout equip write, loadout field only, unchanged this cycle); the PlayerData Studio dev probes 1636 and 1655.
  - `doubloons` is written only in BankService (147, 190, 209).
  - economyChanged gains protectedVoyagesLeft (601). robberies and timesRobbed change in the same update as doubloons, so save-soon fires.
  - SEED_STATS_FIELDS and devSession are reachable only through PlayerData.dev, which is IsStudio-gated (1662-1665).
  - PlayerSchema is unchanged (schema-guard 0, v2 36631f4f719c5d56).
  - CargoService never calls PlayerData.update.
- Memory and lifecycle:
  - StealService.clear drops `_holds` and `_lastResult`. Pair locks, shields and holds are swept on the Heartbeat (476-491).
  - unbindShip drops the prompt connections and `_protected`/`_warned`.
  - ShipRegistry.release clears `_rivalShips` (202).
  - Synth tables are cleared in releaseStolen (550-555) and devSynthTake (1530-1531). A rival despawn lets the synthetic carry go first (921-926).
- Cross-system:
  - Studio OpenSeaEnabled=false.
  - The StealService.init `serverMode() ~= OPEN_SEA_MODE` return (824) comes before setPvpDecider, onHit, onShipSpawned and Heartbeat (834-844).
  - HullService's new branch tests OPEN_SEA_MODE, and fails closed with no decider (518-522).
  - Every dev path (StealService.dev 767, CargoService dev* 1380-1547, ShipRegistry devSpawnRival/devDespawnRival 827, 881) errors outside Studio.
- Conventions: all 8 scripts checked start with `--!strict` and use task.* only. Scripter issues #1 and #2 are accepted (see FOREMAN FINDINGS).
- Not confirmed:
  - The case walk is static. The playtester or computer-player should run session S with, at minimum: (a) TH4/TH5 grab then drop overboard (ChestBack or ChestFloating, victim CargoCount restored); (b) HitOwn with a stolen carry (`released=1`); (c) a thief leave with a stowed stolen chest (DevHooks Rejoin, victim rack +1); (d) a thief bank of one stolen Captain chest (PeekStore: thief doubloons +v×75//100, robberies +1; victim +v×25//100, timesRobbed +1).
  - Issue #1's laundering needs two real players and cannot be reproduced solo. It is proven by reading only.

WAITING ON AIDEN:
- None

FIX ORDER: #1 needs an architect decision before it is pasted (the field and the four blocks). #2 is independent and can land in the same build; its letGoCarried calls the releaseStolen from #1 unchanged. #3 at the scripter's next touch of CargoService.

VERDICT: NEEDS FIXES