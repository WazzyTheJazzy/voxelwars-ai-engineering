=== CYCLE 17 FIX 1 PATCHES ===

### F1 — Changelog, rules in brief: who reclaims
<<<<<<< FIND
- **Taking your own chest back** is a reclaim. It is the grabber's own chest again, at full value.
=======
- **Taking your own chest back** is a reclaim. It is the grabber's own chest again, at full value. [fix round 1] "Your own" means you are the chest's first victim. A stolen chest keeps its first victim through every later grab, so robbing a robber never makes the chest the robber's again: its let-go, its salvage and its reclaim all follow the first victim.
>>>>>>> REPLACE

### F2 — Changelog decision: one owner of record per stolen chest (replaces "re-stamped at every grab")
<<<<<<< FIND
- **`originUserId` is SET at every grab** to the rack owner's key, and the stolen fields are re-stamped, so robbing a robber pays that robber the salvage.
  - **Reclaim** (verifier): when the grabber is the chest's own victim, the stolen fields clear at once. It is the grabber's own chest again, with no salvage and no robbery.
=======
- **A stolen chest has one owner of record: its first victim** (fix round 1). This replaces the cycle-17 rule that re-stamped the stolen fields at every grab and paid a robbed robber the salvage.
  - The first grab SETS `stolenFromUserId`, `stolenFromShipId` and `originUserId` to the rack owner's key. It never keeps an earlier owner.
  - A later grab (robbing a robber) keeps all three. It re-stamps only `payoutPercent` and the stow anchor.
  - So a let-go sends the chest home to its first victim, a bank pays the first victim the salvage, and a robbed robber never gets it back clean.
  - **Reclaim** (verifier; fix round 1): when the grabber is the chest's first victim, from any rack, the stolen fields clear at once. It is the grabber's own chest again, with no salvage and no robbery. The first robber taking it back from a later robber is not a reclaim: it stays stolen from the first victim.
>>>>>>> REPLACE

### F3 — Changelog case list: the re-grab case
<<<<<<< FIND
- **Stow:** carried → the thief's rack, still stolen.
=======
- **Stow:** carried → the thief's rack, still stolen.
- **Re-grab (robbing a robber), fix round 1:** rack → the second thief's hands. The chest is still stolen from the first victim: stampStolen keeps that key and re-stamps only the percent and the stow anchor.
  - Its let-go goes to the first victim, and its bank pays the first victim's salvage.
  - Only the first victim's grab is a reclaim.
  - The robbed robber gets the Raided toast and the shield, never the chest's value.
>>>>>>> REPLACE

### F4 — Changelog case list: a failed restore
<<<<<<< FIND
  - the thief: his rack, stolen chests included with their fields, is held as data and restored once.
=======
  - the thief: his rack, stolen chests included with their fields, is held as data and restored once. [fix round 1] A stolen chest whose restore fails lets go to its first victim (letGoInClear). It is never destroyed.
>>>>>>> REPLACE

### F5 — Changelog: the fix-round decision
<<<<<<< FIND
Only L14 of Aiden's M5g live script proves a real two-client steal. It is never quality-gate evidence.
=======
Only L14 of Aiden's M5g live script proves a real two-client steal. It is never quality-gate evidence.

**Fix round 1 (cycle 17).** Source: the value-conservation review, gamemaster/reports/cycle-017/luau-reviewer-value.md. The exploit lens and the harbor lens passed with 0 issues. The value lens found three items, all dark on live servers.

- **#1 MEDIUM, a design gap. Decided: a stolen chest has one owner of record, its first victim.**
  - **The gap.** Until this round, stampStolen re-stamped a stolen chest to whichever rack owner was robbed last. Example: A robs B; an alt account C grabs the chest from A and lets it go. The chest went back to A clean, A banked it at 100 %, and B's 25 % salvage and `timesRobbed` were lost. In the same state, B taking his chest back from C was not a reclaim.
  - **The reviewer's draft:** a `priorStolenFromUserId` field (the first victim) sends a let-go home to the first victim, and the salvage still goes to the robbed robber. This round keeps the draft's let-go destination and improves the rest, for three reasons:
    1. **The draft still launders.** C stows the chest; A grabs it back from C's rack. `stolenFromUserId` is A's key, so the draft's reclaim test matches. The chest becomes A's own at full value, and B's salvage is gone. With one owner key, A's grab back is an ordinary steal, and the chest stays B's.
    2. **The draft's salvage rule lets two accounts take the whole chest.** If the robbed robber gets the salvage, the pair splits B's chest 75 + 25 = 100 % of v (C banks, A takes the salvage) and B gets nothing. With the first victim as the only key, the pair can never get more than the 75 % that A alone would have banked. B always gets his 25 % when he is in the server.
    3. **One key needs no new field.** releaseStolen, grabFromRack, BankService, StealRules and bankSplit do not change. Only stampStolen's first-victim writes move into an `item.stolenFromUserId == nil` branch. Every grab still re-stamps `payoutPercent` (this thief against this rack owner) and the stow anchor.
  - **Every let-go path of a re-robbed chest goes through releaseStolen, home to the first victim.** The paths: a drop off your own deck, a landed hit on the carrier's ship, the mid-carry Heartbeat let-go, death or reset, a leave, clear's carried, racked and held branches, a rival despawn, and a failed restore. The outcomes, in order:
    - back on the first victim's rack, when he is in this server with a ship that is not Sinking and has a free slot (ChestBack);
    - otherwise floating for him only (ChestFloating);
    - otherwise lost.

    It never goes to the robbed robber or to the carrier.
  - **A bank by the second robber** pays him `v × 75 × p // 10000` (p is the percent stamped at his grab) and `robberies` +1. It pays the first victim `v × 25 // 100` and `timesRobbed` +1, when the first victim is in the server and writable. The robbed robber gets nothing.
  - **Grabs back:**
    - a grab by the first victim, from any rack, is a reclaim (his own chest again, full value);
    - a grab by the first robber from a later robber's rack is an ordinary steal: the chest stays the first victim's.
  - **Rules kept:**
    - thief share + salvage ≤ v; one salvage per banked chest, to one key, never retried;
    - a floating chest is never stolen: releaseStolen clears the fields before floatItem;
    - the shield and the pair lock stay keyed by the rack owner who was robbed: the robbed robber is shielded, and the second robber is pair-locked against him;
    - the M5c2 chase uid, marker and splash follow `stolenFromUserId`. So only the first victim's crew ever sees or answers the chase, and a robbed robber never learns where the chest went.
  - **Residual:** an owner can buy a shield by letting his own second account rob him. That predates this round and is not made worse by it (Risk Areas, LOW; M5c2 decides).
- **#2 MEDIUM, folded as written.** `letGoCarried` gives onDrop and letGoFromShip the r4 rule. letGoUnanswerable and onCarrierDown already have it and stay byte-identical.
- **#3 LOW, folded with one change.** A despawn's owner-gone branch and a failed restore now let a stolen chest go instead of forgetting it.
  - Both go through `letGoInClear`, which moves above onShipDespawning and gains an optional `where` for its warning. The reviewer's inline pcall forgot the chest on any error; letGoInClear forgets only a chest whose stolen fields were not yet cleared. So one forget rule (r2) covers every let-go of a chest no carrier holds.
  - The Studio rival-despawn let-go runs under it too, so an error there no longer skips the rival's rack.
- **Studio drill support.**
  - RaidMe gains an optional "stow" mode (`CargoService.devSynthStow`): the synthetic thief racks the chest on the rival, still stolen. This makes the robbed-robber case and the despawn branch drillable solo, with no Main change.
  - The Steal read's synth rows gain `stolenFrom`.
- **Counts:**
  - 0 parts; 47 scripts, of which CargoService and StealService change; 11 remotes;
  - no Balance, Content or schema change; PlayerSchema is byte-identical;
  - headroom about +98 for CargoService and +115 for StealService.
  - Harbor parity: every changed live line sits in a `stolenFromUserId ~= nil` branch, or in an OpenSea-only or Studio-only function.
- **Proof:**
  - TH13, rewritten: `banked salvage=0 paid=false`;
  - TH13c, new: robbing the chest back from the robber is not a reclaim, and its drop floats it for the first victim;
  - TH13d, new: a reclaim from a robber's rack, then a rival despawn returns your chest;
  - V1: the synth row's `stolenFrom`;
  - the value reviewer's re-walk.
>>>>>>> REPLACE

### F6 — Data Flow, Crew_Splash (M5c2): the splash belongs to the first victim's crew
<<<<<<< FIND
that carries a chest stolen from the caller's crew ship
=======
that carries a chest whose first victim (`stolenFromUserId`; cycle 17 fix round 1) is in the caller's crew
>>>>>>> REPLACE

### F7 — Data Flow pushes: the chase uid goes to the first victim only
<<<<<<< FIND
[M5c2] the chase uid, and the owner's own shield and Protected state, each delivered to that one player only.
=======
[M5c2] the chase uid (to the chest's first victim, `stolenFromUserId`, never to a robbed robber; cycle 17 fix round 1), and the owner's own shield and Protected state, each delivered to that one player only.
>>>>>>> REPLACE

### F8 — Steal rules, Grab: the stamp, robbing a robber, the reclaim
<<<<<<< FIND
    - It stamps `stolenFromUserId` (the rack owner's key), `stolenFromShipId` and `payoutPercent`. It SETS `originUserId` to the rack owner's key and never keeps an earlier owner, so robbing a robber pays that robber the salvage.
    - **Reclaim:** when the chest was stolen from the grabber himself, the stolen fields clear at once. It is his own chest again: full value, no salvage, no robbery.
=======
    - It stamps the chest's first victim (fix round 1).
      - A chest that is not yet stolen gets `stolenFromUserId` (the rack owner's key) and `stolenFromShipId`, and its `originUserId` is SET to the rack owner's key, never kept from an earlier owner.
      - A chest that is already stolen (robbing a robber) keeps all three. It has one owner of record, its first victim, until a reclaim, a let-go or a bank.
      - Every grab re-stamps `payoutPercent` (this thief against this rack owner).
    - **Robbing a robber** (fix round 1): the robbed robber gets the Raided toast, the shield and the pair lock, as any robbed owner does, but never the chest's value.
      - A let-go sends the chest home to its first victim.
      - A bank pays the first victim the salvage (and `timesRobbed`).
      - The robbed robber's own grab of it from a later robber's rack is an ordinary steal, not a reclaim.

      So two accounts can never launder a stolen chest to full value or move its salvage.
    - **Reclaim:** when the grabber is the chest's first victim, from any rack (its first robber's or a later robber's), the stolen fields clear at once. It is his own chest again: full value, no salvage, no robbery. M5d extends the test to the first victim's crew.
>>>>>>> REPLACE

### F9 — Steal rules, Let go: the new paths
<<<<<<< FIND
  - a Studio rival's despawn, and `RivalLetGo`;
=======
  - a Studio rival's despawn (its synthetic carry and, from fix round 1, any stolen chest on its rack), and `RivalLetGo`;
  - [fix round 1, review c17 #3] a held stolen chest that cannot be restored at its thief's respawn, and a stolen chest on a despawning ship whose owner is gone. The owner-gone case cannot happen for a real player, because Main's leave runs `clear` first;
>>>>>>> REPLACE

### F10 — Steal rules, Let go: every let-go runs under a pcall
<<<<<<< FIND
  - from M5c2, the splash.
=======
  - from M5c2, the splash.

  [fix round 1, review c17 #2] Every real carrier's let-go runs under a pcall with the r4 rule: the death watch, `letGoUnanswerable`, and `letGoCarried` from the drop and the landed hit. A let-go that throws while the chest is still carried forgets the chest, so it is never kept, stowed or banked as the carrier's own. Every let-go of a chest that no real carrier holds (clear, a despawn, a failed restore) runs under `letGoInClear`'s pcall.
>>>>>>> REPLACE

### F11 — Steal rules, Let go: whose "victim"
<<<<<<< FIND
  Where the chest goes:
=======
  Where the chest goes (the victim is always the chest's first victim, `stolenFromUserId`, never a robbed robber; fix round 1):
>>>>>>> REPLACE

### F12 — Steal rules, Bank: salvage goes to the first victim
<<<<<<< FIND
A synthetic victim gets none;
=======
A synthetic victim gets none. [fix round 1] The victim is the chest's first victim: a chest re-robbed from a robber pays its salvage to the player it was first taken from, never to the robbed robber;
>>>>>>> REPLACE

### F13 — Steal rules, Solo proof: RaidMe "stow"
<<<<<<< FIND
  - `RaidMe(name)`: the rival's synthetic thief grabs your top non-personal chest, under every target-side rule. The chest is welded to the rival's deck;
=======
  - `RaidMe(name)`: the rival's synthetic thief grabs your top non-personal chest, under every target-side rule. The chest is welded to the rival's deck;
  - `RaidMe(name, "stow")` [fix round 1]: the same grab, then the synthetic thief racks the chest on the rival's lowest free slot, still stolen (`… stowed=<slot>`). You can then grab it back from the rival's rack;
>>>>>>> REPLACE

### F14 — Script Modifications: the "Cycle 17 fix round 1" block, at the top of "Cycle 17"
<<<<<<< FIND
**Cycle 17** (M5c1 Steal, TYPE B). CURRENTLY = mirror 16a (45 scripts, 11 remotes; staged as v196). Mirror line numbers are cited as file:line. The cycle-16 section follows, from the next bold "Cycle 16" line.
=======
**Cycle 17** (M5c1 Steal, TYPE B). CURRENTLY = mirror 16a (45 scripts, 11 remotes; staged as v196). Mirror line numbers are cited as file:line. The cycle-16 section follows, from the next bold "Cycle 16" line.
- **Cycle 17 fix round 1.** It fixes #1-#3 of the value-conservation review (gamemaster/reports/cycle-017/luau-reviewer-value.md). The decision is in the changelog, "Fix round 1". CURRENTLY = mirror 17a (commit d3f8b1c: 47 scripts, 11 remotes). Line numbers below are mirror 17a's (file:line).
  - **Changed (2):** CargoService and StealService.
    - Every other script is byte-identical to mirror 17a, above all PlayerSchema, PlayerData, BankService, StealRules and Main.
    - There is no Balance, Content, remote, attribute, tag, template or world change.
  - **Supersedes** these cycle-17 edits below:
    - in CargoService: E3 (the stolen-field comments), E7 (stampStolen), E9 (onDrop's let-go call), E10 (onShipDespawning), E12 (letGoInClear, which moves and gains `where`), E13 (letGoFromShip) and E14 (devStealState);
    - in StealService: devRaidMe and StealService.dev.

    onShipPreparing is no longer byte-identical. A rebuild applies the cycle-17 edits first, then these blocks.
  - **Method:**
    - CargoService takes more than three edits, so the luau-scripter rewrites its whole Source from mirror 17a, chunked at function boundaries (per luau-notes), with FR1-FR11. Every other line stays byte-identical, including releaseStolen, grabFromRack, onCarrierDown, letGoUnanswerable, clear, devSynthGrab, devSynthLetGo, devSynthTake, newItem and publishCargo.
    - StealService takes two multi_edit edits, FR12 and FR13.
    - Order: CargoService first, then StealService (FR12 calls `CargoService.devSynthStow`).
    - StyLua is the formatter of record.
  - **Headroom:**
    - CargoService goes from +99 to about +98: letGoCarried is a new top-level local; letGoInClear only moves; devSynthStow is a module field.
    - StealService goes from about +116 to +115 (STOW_MODE).
    - The reviewer re-measures both.
  - **Harbor parity, and dark on live servers.** Every changed live line sits in one of three places:
    - a `stolenFromUserId ~= nil` branch (onDrop, onShipDespawning, onShipPreparing);
    - a function that only StealService reaches, on an open-sea server (letGoFromShip);
    - code behind `RunService:IsStudio()` (devSynthStow, devStealState, StealService.dev).

    Harbor never sets a stolen field, so every M4 path writes exactly what it wrote before.
  - **FR1. CargoService header.** After `-- so every M4 path behaves exactly as before. Requires StealRules (pure).` (:22), add:
```lua
-- [cycle 17 fix round 1, review c17 #1-#3] A stolen chest keeps its first victim through every later grab
-- (stampStolen), so its let-go, its salvage and its reclaim follow that victim and a robbed robber never
-- gets it back clean. A real carrier's let-go runs under the r4 pcall (letGoCarried, letGoUnanswerable, the
-- death watch); a let-go of a chest no real carrier holds (clear, a despawn, a failed restore) runs under
-- letGoInClear. Studio only: devSynthStow racks a synthetic carry on its rival (DevHooks RaidMe "stow").
```
  - **FR2. CargoItem.** Replace the five lines from `-- [cycle 17, M5c1] Server memory only. Set by stampStolen at a grab, cleared by releaseStolen.` through `personal: boolean?, -- gift and chart chests: never stealable` (:83-87) with:
```lua
	-- [cycle 17, M5c1] Server memory only. Set by stampStolen at a grab, cleared by releaseStolen.
	-- [fix round 1] stolenFromUserId and stolenFromShipId name the chest's first victim (the rack owner at the
	-- grab that first made it stolen); a later grab keeps them. Only that victim's reclaim, a let-go or a
	-- bank ends them.
	stolenFromUserId: number?, -- the first victim's key (a UserId, or a Studio rival key)
	stolenFromShipId: string?, -- the first victim's ship at that grab
	payoutPercent: number?, -- StealRules.payoutPercent, re-stamped at every grab (this thief, this rack owner)
	personal: boolean?, -- gift and chart chests: never stealable
```
  - **FR3. stampStolen** (:505-517). Complete replacement, with its comment:
```lua
-- [cycle 17, M5c1] The grab's stamp. [fix round 1, review c17 #1] A chest that is not yet stolen gets its
-- first victim, the rack owner: stolenFromUserId, stolenFromShipId and originUserId (SET, never kept from an
-- earlier owner). A chest that is already stolen keeps all three through every later grab (robbing a
-- robber), so its let-go goes home to that first victim, its bank pays that victim the salvage, and only
-- that victim's grab is a reclaim (grabFromRack). Every grab re-stamps the payout percent (this thief
-- against this rack owner) and resets the stow anchor to the robbed ship's HullRoot (flat).
local function stampStolen(item: CargoItem, victimShip: Model, payoutPercent: number)
	local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
	if item.stolenFromUserId == nil then
		local key = victimShip:GetAttribute("OwnerUserId")
		local shipId = victimShip:GetAttribute("ShipId")
		local victimKey = if typeof(key) == "number" then key else 0
		item.stolenFromUserId = victimKey
		item.stolenFromShipId = if typeof(shipId) == "string" then shipId else nil
		item.originUserId = victimKey
	end
	item.payoutPercent = payoutPercent
	item.pickupPos = if hullRoot then hullRoot.Position * HORIZONTAL else nil
end
```
  - **FR4. letGoInClear moves up.**
    - Delete it from its old place (:1306-1317: the three comment lines, the function and the blank line after it).
    - Add this block directly after releaseStolen's closing `end` (:616), before `-- Stow checks 3-9` (:618).
    - clear's three call sites are unchanged, and so is clear's warning text.
```lua
-- [cycle 17 r2] The let-go of a stolen chest that no real carrier holds: clear's carried, racked and held
-- chests and, [fix round 1, review c17 #3] a despawn's (a Studio rival's synthetic carry or rack; an
-- owner-gone rack) and a failed restore's. An error never stops the caller's loop (Main's safeCall would
-- only warn, and the other chests would leak). A chest whose stolen fields were not yet cleared is
-- forgotten (a loss, never a chest kept as anyone's own); the caller then drops its lists as usual.
local function letGoInClear(item: CargoItem, where: string?)
	local ok, err = pcall(releaseStolen, item)
	if not ok then
		warn("CargoService: a let-go failed in " .. (where or "clear") .. ": " .. tostring(err))
		if item.stolenFromUserId ~= nil then
			forget(item)
		end
	end
end
```
  - **FR5. letGoCarried** (new), directly after FR4's block:
```lua
-- [fix round 1, review c17 #2] A real carrier's stolen let-go with the r4 rule (onCarrierDown's and
-- letGoUnanswerable's): a releaseStolen that throws while the chest is still carried forgets it and ends
-- the carry, so it is never kept, stowed or banked as the carrier's own. True when the let-go ran.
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
  - **FR6. onDrop** (:836-874). Complete replacement:
```lua
-- Cargo_Drop (Data Flow): the client sends nothing; extra arguments are ignored. Rate limit, a
-- carry, the character guard (alive, not seated); then the server's own drop ray decides: your own
-- deck auto-stows (stow checks 3-9, no hatch reach; refused, the chest stays carried), another
-- ship refuses, the map takes it on the ground, and open water floats it at sea level.
local function onDrop(player: Player)
	if not RateLimiter.allow(player, DROP_KEY) then
		return
	end
	local item = _carried[player]
	if item == nil then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	local root = parts.root
	local result = dropRay(root.Position, parts.character)
	local ship = if result then VoxelParts.shipOf(result.Instance) else nil
	-- [cycle 17, M5c1] A stolen chest dropped anywhere but your own deck lets go (Steal rules).
	if item.stolenFromUserId ~= nil and (ship == nil or ShipRegistry.getOwner(ship) ~= player) then
		letGoCarried(player, item) -- [fix round 1, review c17 #2] the r4 rule
		return
	end
	if ship then
		if ShipRegistry.getOwner(ship) ~= player then
			return
		end
		local slot = stowSlot(player, ship, item, nil)
		if slot then
			stowInto(ship, item, slot)
		end
		return
	end
	local position = if result
		then result.Position
		else Vector3.new(root.Position.X, Balance.World.SeaLevelY, root.Position.Z)
	floatItem(item, CFrame.new(position) * yawOf(root.CFrame))
end
```
  - **FR7. onShipDespawning** (:917-951). Complete replacement:
```lua
-- A despawn (a sink's settle end, a DevHooks Respawn, an abort) holds the rack as data for an
-- owner still in the game; the visuals go with the ship. Otherwise the items are forgotten.
-- [fix round 1, review c17 #3] A stolen chest is never destroyed with a ship: it lets go to its first
-- victim (a Studio rival's rack; for a real owner the branch is defensive, because Main's leave runs
-- clear first).
local function onShipDespawning(ship: Model)
	-- [cycle 17] Studio: a rival going away first lets go of what its synthetic thief holds.
	-- [fix round 1] under letGoInClear's pcall, so an error never skips the rack below
	for key, rivalShip in table.clone(_synthShip) do
		local synth = _synthCarried[key]
		if rivalShip == ship and synth ~= nil then
			letGoInClear(synth, "a rival despawn")
		end
	end
	local connection = _stowConnections[ship]
	if connection then
		connection:Disconnect()
		_stowConnections[ship] = nil
	end
	local items = _shipCargo[ship]
	_shipCargo[ship] = nil
	if items == nil or #items == 0 then
		return
	end
	local owner = ShipRegistry.getOwner(ship)
	if owner and owner.Parent == Players then
		local held = _held[owner] or {}
		for _, item in items do
			item.model = nil
			setHolder(item, HOLDER_HELD)
			table.insert(held, item)
		end
		_held[owner] = held
	else
		for _, item in items do
			if item.stolenFromUserId ~= nil then
				letGoInClear(item, "a despawn") -- [fix round 1, review c17 #3]
			else
				forget(item)
			end
		end
	end
end
```
  - **FR8. onShipPreparing** (:953-983). Complete replacement:
```lua
-- spawnFor step 7, on the anchored clone (after LoadoutService): the held rack is re-created at its
-- old slots through stowInto, and step 8's PivotTo carries the chests. A harbor sink keeps your
-- cargo. [fix round 1, review c17 #3] A held stolen chest that cannot be restored lets go to its first
-- victim instead of being destroyed.
local function onShipPreparing(ship: Model, player: Player)
	local held = _held[player]
	if held == nil then
		return
	end
	_held[player] = nil
	local restored = 0
	for _, item in held do
		local chest = cloneChest(item)
		local slot = item.slot
		item.model = chest
		if
			chest == nil
			or slot == nil
			or slotTaken(ship, slot)
			or not stowInto(ship, item, slot)
		then
			warn("CargoService: a held " .. item.typeId .. " chest could not be restored")
			if item.stolenFromUserId ~= nil then
				letGoInClear(item, "a restore") -- [fix round 1, review c17 #3] it goes home
			else
				forget(item)
			end
		else
			restored += 1
		end
	end
	publishCargo(ship)
	if restored > 0 then
		task.defer(notify, player, "CargoSaved")
	end
end
```
  - **FR9. letGoFromShip** (:1262-1281). Complete replacement:
```lua
-- [cycle 17, M5c1] StealService's onHit listener (and the Studio HitOwn): a landed hit on a carrier's
-- own ship (a real thief's ShipRegistry ship, or a Studio rival) makes every stolen chest that carrier
-- holds let go. [fix round 1, review c17 #2] A real carrier's let-go has the r4 rule (letGoCarried), one
-- pcall per chest, so one failure never stops the rest and counts nothing.
function CargoService.letGoFromShip(ship: Model): number
	local released = 0
	for player, item in table.clone(_carried) do
		if
			item.stolenFromUserId ~= nil
			and _carried[player] == item
			and ShipRegistry.getShip(player) == ship
			and letGoCarried(player, item)
		then
			released += 1
		end
	end
	for key, rivalShip in table.clone(_synthShip) do
		local item = _synthCarried[key]
		if rivalShip == ship and item ~= nil then
			releaseStolen(item)
			released += 1
		end
	end
	return released
end
```
  - **FR10. devSynthStow** (new module function), directly after `CargoService.devSynthLetGo` (:1504-1518):
```lua
-- [fix round 1, review c17 #1] Studio only (RaidMe "stow"): the synthetic thief racks its carry on the
-- rival's lowest free slot, still stolen (a real thief's stow keeps the fields too), so a real player can
-- grab it back from the rival's rack. The slot, or nil with nothing changed (no carry, the rival gone or
-- Sinking, or a full rack).
function CargoService.devSynthStow(thiefKey: number): number?
	if not RunService:IsStudio() then
		error("CargoService.devSynthStow is Studio only")
	end
	local item = _synthCarried[thiefKey]
	local ship = _synthShip[thiefKey]
	if item == nil or ship == nil or not ship:IsDescendantOf(workspace) or isSinking(ship) then
		return nil
	end
	local slot = CargoService.freeSlot(ship)
	if slot == nil or not stowInto(ship, item, slot) then
		return nil
	end
	_synthCarried[thiefKey] = nil
	_synthShip[thiefKey] = nil
	return slot
end
```
  - **FR11. devStealState** (:1544-1589). Complete replacement:
```lua
-- [cycle 17] Studio only (DevHooks Steal): a read-only view of the steal fields. [fix round 1] A synthetic
-- carry's row also names its first victim (stolenFrom).
function CargoService.devStealState(player: Player): { [string]: any }
	if not RunService:IsStudio() then
		error("CargoService.devStealState is Studio only")
	end
	local carried = _carried[player]
	local ship = ShipRegistry.getShip(player)
	local rack = {}
	for _, item in (if ship then _shipCargo[ship] else nil) or {} do
		table.insert(rack, {
			slot = item.slot,
			typeId = item.typeId,
			stolenFrom = item.stolenFromUserId,
			personal = item.personal == true,
		})
	end
	local synth = {}
	for key, item in _synthCarried do
		local model = item.model
		table.insert(synth, {
			key = key,
			uid = item.uid,
			typeId = item.typeId,
			holder = item.holder,
			model = model ~= nil and model:IsDescendantOf(workspace),
			stolenFrom = item.stolenFromUserId, -- [fix round 1] the first victim, kept through a re-grab
		})
	end
	local floatingFor: { [string]: number } = {}
	for _, item in _floating do
		local id = tostring(item.originUserId)
		floatingFor[id] = (floatingFor[id] or 0) + 1
	end
	return {
		carrying = if carried
			then {
				uid = carried.uid,
				typeId = carried.typeId,
				stolenFrom = carried.stolenFromUserId,
				percent = carried.payoutPercent,
			}
			else nil,
		rack = rack,
		synth = synth,
		floatingFor = floatingFor,
	}
end
```
  - **FR12. StealService: STOW_MODE and devRaidMe** (multi_edit 1). Replace the whole `local function devRaidMe(player: Player): string` (StealService.luau:612-675) with:
```lua
-- [fix round 1, review c17 #1] RaidMe's optional second argument: "stow" racks the synthetic carry on the
-- rival (DevHooks only).
local STOW_MODE = "stow"

-- RaidMe: the rival's synthetic thief grabs your top non-personal chest under every target-side rule.
-- [fix round 1] With mode STOW_MODE it then racks the chest on the rival's lowest free slot, still stolen
-- (CargoService.devSynthStow), so you can grab it back from the rival's rack; the reply gains
-- " stowed=<slot>" (0 when the stow was refused and the synthetic carry stays).
local function devRaidMe(player: Player, mode: unknown): string
	local rival = _rival
	if rival == nil or rival.ship.Parent == nil then
		return "refused norival"
	end
	local ship = ShipRegistry.getShip(player)
	local hullRoot = if ship then findPart(ship, HULL_ROOT_NAME) else nil
	if ship == nil or hullRoot == nil then
		return "refused noship"
	end
	local top = CargoService.stealableItem(ship)
	local refusal = StealRules.grabRefusal({
		mode = ShipRegistry.serverMode(),
		character = true,
		carrying = false,
		ownShip = false,
		sinking = ship:GetAttribute("Sinking") == true,
		bankBusy = BankService.isBusy(ship),
		protected = isShipProtected(ship),
		now = serverNow(),
		shieldUntil = shieldUntilOf(ship),
		pairLocked = (_pairLocks[pairKey(rival.key, player.UserId)] or 0) > os.clock(),
		-- [r2, r3] the rival is the thief's ship (SpawnRival refused the grown zone); a Sinking rival
		-- refuses, as a real thief's Sinking ship does
		thiefShipInZone = rival.ship:GetAttribute("Sinking") == true,
		targetInZone = inGrownZone(hullRoot.Position),
		thiefInZone = false,
		standing = true,
		inReach = true,
		rayClear = true,
		holdOk = true,
		writable = true,
		hasStealable = top ~= nil and CargoService.canGrab(ship),
	})
	if refusal ~= nil then
		return "refused " .. refusal
	end
	local slot = if top then top.slot else nil
	local steal = Balance.Steal
	local percent = StealRules.payoutPercent(
		rival.tier,
		StealRules.tierOf(player),
		steal.LevelGapThreshold,
		steal.LowTargetPayoutPercent
	)
	local item = CargoService.devSynthGrab(rival.key, rival.ship, ship, percent)
	if item == nil then
		return "refused nothing"
	end
	_shieldUntil[player.UserId] = serverNow() + steal.ShieldSeconds -- [r2] keyed by owner
	_pairLocks[pairKey(rival.key, player.UserId)] = os.clock() + steal.RepeatVictimLockSeconds
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	notify(player, "Raided")
	local reply = string.format(
		"grabbed uid=%d type=%s slot=%d shieldLeft=%d",
		item.uid,
		item.typeId,
		slot or 0,
		steal.ShieldSeconds
	)
	if mode == STOW_MODE then
		local stowed = CargoService.devSynthStow(rival.key)
		local rivalEntry = _ships[rival.ship]
		if rivalEntry then
			refreshShip(rivalEntry) -- the rival's prompt opens at once on the racked chest
		end
		reply ..= " stowed=" .. tostring(stowed or 0)
	end
	return reply
end
```
  - **FR13. StealService.dev** (multi_edit 2). Replace the dev function and its two comment lines (StealService.luau:764-792) with:
```lua
-- Studio DevHooks only (Main): SpawnRival, RaidMe ([fix round 1] optionally "stow"), RivalLetGo, RivalBank,
-- ShieldEnd, HitOwn, Steal, StealRay.
function StealService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("StealService.dev is Studio only")
	end
	if not _live then
		return "dark"
	end
	if op == "SpawnRival" then
		return devSpawnRival(player, first, second)
	elseif op == "RaidMe" then
		return devRaidMe(player, first) -- [fix round 1] first: nil, or "stow"
	elseif op == "RivalLetGo" then
		local rival = _rival
		return if rival then CargoService.devSynthLetGo(rival.key) else "none"
	elseif op == "RivalBank" then
		return devRivalBank()
	elseif op == "ShieldEnd" then
		return devShieldEnd(player, first)
	elseif op == "HitOwn" then
		return devHitOwn(player)
	elseif op == "Steal" then
		return devRead(player)
	elseif op == "StealRay" then
		return devRay(player)
	end
	return "unknown op"
end
```
  - **READS:** no new Balance or Content key. devSynthStow reads `Cargo.MaxSlots` through freeSlot. Main is unchanged: DevHooks already forwards a third argument (`StealService.dev(op, target, second, third)`), so `DH("RaidMe", "<name>", "stow")` reaches devRaidMe as `mode`.
  - **EDGE CASES:**
    - **Robbing a robber.** stampStolen keeps the first victim. The reclaim test, `item.stolenFromUserId == thief.UserId`, is read before stampStolen and matches only that victim. The first robber's grab from a later robber's rack is an ordinary steal, at his own percent.
    - **A first victim who left the server.** The chest stays stolen from his key. A bank pays no salvage (GetPlayerByUserId is nil). A let-go floats the chest for nobody until it expires. That is a loss, never a gain, as for a single robbery whose victim left.
    - **The robbed robber answers with a landed hit.** The second robber's carry lets go home to the first victim, not to the shooter.
    - **CargoValue of a re-robbed chest** on the second robber's rack is his own payout: publishCargo reads the re-stamped percent.
    - **devSynthStow refused** (no carry, the rival gone or Sinking, or a full rack): it returns nil and changes nothing. RaidMe reports `stowed=0`, and the synthetic carry stays.
    - **A rival despawn with stolen chests on its rack.** Each one lets go through letGoInClear to its first victim. The rival's own chests are forgotten as before. ShipRegistry's release runs every despawn listener before the caller destroys the Model, so releasePart still finds the chest under the rival ship.
    - **letGoInClear's forget** runs only when releaseStolen threw before the stolen fields cleared. This is r2's rule, now applied to every let-go of a chest no carrier holds. A throw after a successful placement leaves the chest where it now belongs.
    - **letGoCarried's forget** runs only while the chest is still in that carrier's hands (r4's rule).
  - **INTERACTION:**
    - StealService: onGrab → grabFromRack (unchanged); onHit → letGoFromShip; devRaidMe → devSynthGrab, then devSynthStow;
    - BankService: unchanged. bankSplit's salvage key is `stolenFromUserId`, which is now always the first victim;
    - ShipRegistry: releasePart inside a despawn listener.
  - **Verify** (Game Master, Edit, after the luau-scripter):
    - both Sources compile, and the luau-scripter reports both headrooms;
    - script_grep in CargoService:
      - there is no `priorStolenFromUserId`;
      - letGoCarried is called only in onDrop and letGoFromShip;
      - letGoInClear is called only in clear (3 calls), onShipDespawning (2) and onShipPreparing (1);
      - releaseStolen is called directly (not through pcall) only in letGoFromShip's second loop and in devSynthLetGo;
      - devSynthStow is called only by StealService's devRaidMe;
    - script_read the last 20 lines of CargoService (it ends `return table.freeze(CargoService)`) and of StealService;
    - then the mirror and mirror-gate: PASS, with no S0-S3 and no R1-R3;
    - then the value reviewer re-reviews #1-#3 against Build Order M5c step 3's focus lines;
    - then the drills: TH13, TH13c and TH13d in session S, and V1 in session V.
>>>>>>> REPLACE

### F15 — Script Modifications, CargoService (cycle 17): pointer to the fix round
<<<<<<< FIND
- **CargoService** (luau-scripter). REWRITE the whole Source from mirror 16a with these edits only.
=======
- **CargoService** (luau-scripter). [fix round 1: the "Cycle 17 fix round 1" block at the top of this section supersedes:
  - E3's stolen-field comments, E7's stampStolen, E9, E10, E12's letGoInClear (it moves up, after releaseStolen), E13's letGoFromShip and E14's devStealState.

  That block also adds letGoCarried and devSynthStow and changes onShipPreparing. A rebuild applies these edits, then that block.] REWRITE the whole Source from mirror 16a with these edits only.
>>>>>>> REPLACE

### F16 — Script Modifications, StealService (cycle 17): pointer to the fix round
<<<<<<< FIND
- **StealService** (luau-scripter). NEW ModuleScript `ServerScriptService.Services.StealService`:
=======
- **StealService** (luau-scripter). NEW ModuleScript `ServerScriptService.Services.StealService`. [fix round 1: devRaidMe (with STOW_MODE) and StealService.dev are superseded by the "Cycle 17 fix round 1" block at the top of this section.]:
>>>>>>> REPLACE

### F17 — Build Order M5c Terms: the RaidMe stow shorthand
<<<<<<< FIND
        - 'RaidMe', 'RivalLetGo', 'RivalBank', 'HitOwn' and 'StealRay' each take only the name.
=======
        - 'RaidMe', 'RivalLetGo', 'RivalBank', 'HitOwn' and 'StealRay' each take only the name.
        - 'RaidMe stow' (fix round 1) is `DH("RaidMe", "<name>", "stow")`: the same grab, then the rival racks the chest on its lowest free slot, still stolen. The reply gains ` stowed=<slot>`. It reads `stowed=0` when the stow was refused, and the synthetic carry then stays.
>>>>>>> REPLACE

### F18 — Build Order M5c Terms: the Steal read's synth rows
<<<<<<< FIND
      - `cargo`: carrying, rack, synth and floatingFor.
=======
      - `cargo`: carrying, rack, synth and floatingFor. From fix round 1, each synth row also has `stolenFrom` (the chest's first victim).
>>>>>>> REPLACE

### F19 — Build Order M5c step 3: reviewer-focus invariant lines
<<<<<<< FIND
       - `stampStolen(` has exactly 2 call sites (grabFromRack, devSynthGrab);
       - `stolenFromUserId =` is assigned only in newItem's nil initialiser (E6), stampStolen, grabFromRack's reclaim branch and releaseStolen;
       - every `forget(` of an item that may be stolen sits in a branch that checked `stolenFromUserId` (clear, onCarrierDown, letGoUnanswerable);
       - releaseStolen never stows onto the carrier's ship, and it sets `pickupPos` only on the float path.
=======
       - `stampStolen(` has exactly 2 call sites (grabFromRack, devSynthGrab);
       - `stolenFromUserId =` is assigned only in newItem's nil initialiser (E6), stampStolen, grabFromRack's reclaim branch and releaseStolen. [fix round 1] The assignment rules:
         - inside stampStolen, `stolenFromUserId =`, `stolenFromShipId =` and `originUserId =` sit only in its `if item.stolenFromUserId == nil then` branch, so a re-grab never moves a chest's first victim. stampStolen's only other writes are `payoutPercent` and `pickupPos`;
         - outside stampStolen, `originUserId =` is assigned only in newItem, onPickup, the reclaim branch and releaseStolen;
         - no `priorStolenFromUserId` field (the reviewer's draft) exists;
       - [fix round 1] grabFromRack's reclaim test is exactly `item.stolenFromUserId == thief.UserId`, read before stampStolen. Only the chest's first victim reclaims, from any rack;
       - every `forget(` of an item that may be stolen sits in a branch that checked `stolenFromUserId`, or comes after a failed pcall of releaseStolen. The sites: clear (through letGoInClear), onCarrierDown, letGoUnanswerable and, from fix round 1, letGoCarried, letGoInClear, onShipDespawning's owner-gone branch and onShipPreparing's failed restore;
       - [fix round 1] releaseStolen is called directly only for Studio synthetic carries (letGoFromShip's second loop, devSynthLetGo). Every other let-go runs under a pcall:
         - every real carrier's let-go, with the r4 rule: onCarrierDown, letGoUnanswerable, and letGoCarried from onDrop and letGoFromShip;
         - every let-go of a chest no carrier holds, under letGoInClear: clear, onShipDespawning, onShipPreparing;
       - releaseStolen never stows onto the carrier's ship, and it sets `pickupPos` only on the float path.
>>>>>>> REPLACE

### F20 — Build Order M5c step 3: Studio-only paths include devSynthStow
<<<<<<< FIND
       - every negative-key path is behind `RunService:IsStudio()`: devSpawnRival, devSynthGrab, devSynthLetGo, devSynthTake, devRivalRack, devStealState and StealService.dev (HitOwn included).
=======
       - every negative-key path is behind `RunService:IsStudio()`: devSpawnRival, devSynthGrab, devSynthLetGo, devSynthTake, [fix round 1] devSynthStow, devRivalRack, devStealState and StealService.dev (HitOwn and RaidMe's "stow" mode included).
>>>>>>> REPLACE

### F21 — Session S, TH13 (the robbed-robber check): the chest keeps its first victim
<<<<<<< FIND
       - TH13, robbing a robber:
         - SpawnRival (port) → `Rival_7 …`;
         - teleport and hold → grabbed (Gilded);
         - teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`;
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0`;
         - SpawnRival (port) → `Rival_8 …`;
         - `DH("RaidMe", "<name>")` → `grabbed uid=<n> type=Gilded slot=1 shieldLeft=300`;
         - `DH("RivalBank", "<name>")` → `banked salvage=100 paid=true`. The robber is paid salvage because Rival_8's grab re-stamped the chest's stolenFromUserId from -1007 to your UserId (stampStolen), and devRivalBank pays `Players:GetPlayerByUserId(item.stolenFromUserId)`. -1007 is not a Player, so it gets nothing;
         - the toasts contain 37, then 40;
         - SaveNow, then PeekStore: doubloons 275, timesRobbed 1, robberies 1.
=======
       - TH13, robbing a robber (fix round 1: the chest keeps its first victim):
         - SpawnRival (port) → `Rival_7 …`;
         - teleport and hold → grabbed (Gilded);
         - teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`;
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0`;
         - SpawnRival (port) → `Rival_8 …`;
         - `DH("RaidMe", "<name>")` → `grabbed uid=<n> type=Gilded slot=1 shieldLeft=300`;
         - the Steal read has `own.cargo=0` and `cargo.synth[1].typeId=Gilded stolenFrom=-1007`. Rival_8's grab kept the chest's first victim, Rival_7 (stampStolen's already-stolen branch). Before fix round 1 this read your UserId;
         - `DH("RivalBank", "<name>")` → `banked salvage=0 paid=false`. devRivalBank pays `Players:GetPlayerByUserId(item.stolenFromUserId)`. The first victim, -1007, is not a Player, so nobody is paid. You, the robbed robber, get nothing of the chest's value. Before fix round 1 this read `salvage=100 paid=true`: that is the salvage half of review c17 #1;
         - the toasts contain 37, and no 40;
         - SaveNow, then PeekStore: doubloons 175, timesRobbed 0, robberies 1 (all unchanged since TH11).
>>>>>>> REPLACE

### F22 — Session S: new drills TH13c (#1 solo proof, and #2) and TH13d (reclaim, and #3)
<<<<<<< FIND
       - TH14: the console shows no error and no `StealService:` warn.
=======
       - TH13c, robbing it back from the robber (fix round 1, review c17 #1 and #2; the apron is still away):
         - SpawnRival (port) → `rival=Rival_10 key=-1010 tier=0 cargo=2 value=550 inSafe=false`;
         - teleport to the stand point and hold (`Rival_10`) → grabbed. The Steal read has `last=grabbed uid=<u>` and `cargo.carrying.typeId=Gilded stolenFrom=-1010 percent=100`;
         - teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`, `own.value=300` and `cargo.rack[1].stolenFrom=-1010`;
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0` (TH13's RaidMe shield);
         - SpawnRival (port) → `rival=Rival_11 key=-1011 tier=0 cargo=2 value=550 inSafe=false`;
         - `DH("RaidMe", "<name>", "stow")` → `grabbed uid=<u> type=Gilded slot=1 shieldLeft=300 stowed=3`. Within 0.5 s:
           - the Steal read has `own.cargo=0`, `cargo.synth` `[]`, `rival.cargo=3`, `rival.value=850` (150 + 400 + the stolen Gilded at its payout, 300) and `rival.prompt=true`;
           - the toasts contain 37;
         - teleport to Rival_11's stand point and run the Steal hold (`Rival_11`) → `enabled=true`. Within 1 s:
           - `Carrying=true`;
           - the Steal read has `last=grabbed uid=<u>` (the same chest), `rival.cargo=2` and `cargo.carrying.typeId=Gilded stolenFrom=-1010 percent=100`.

           Taking it back from Rival_11 is NOT a reclaim: it is still Rival_10's chest. A `cargo.carrying` with no `stolenFrom` (a reclaim, as in the reviewer's draft and in mirror 17a) is a FAIL;
         - Client `game.ReplicatedStorage.Remotes.Cargo_Drop:FireServer()` on Rival_11's deck (a reported transport). Within 1 s:
           - `Carrying=false`;
           - the Steal read has `cargo.floatingFor["-1010"]=1`, `own.cargo=0` and no `cargo.carrying` key;
           - after this grab's 41, the toasts contain 42.

           The chest went home to its first victim (absent, so it floats for -1010), never onto your rack. `Carrying=true` or `own.cargo=1` here is a FAIL: that is the laundering of review c17 #1.
       - TH13d, a reclaim, then a rival despawn with your chest on its rack (fix round 1, review c17 #3):
         - `DH("GiveChest", "<name>", "Gilded", 1)` → `given`; `DH("ShieldEnd", "<name>", "own")` → `shield=0` (TH13c's RaidMe shield);
         - SpawnRival (port) → `rival=Rival_12 key=-1012 tier=0 cargo=2 value=550 inSafe=false`;
         - `DH("RaidMe", "<name>", "stow")` → `grabbed uid=<g> type=Gilded slot=1 shieldLeft=300 stowed=3`. Within 0.5 s: `own.cargo=0`, `rival.cargo=3` and `rival.prompt=true`;
         - teleport to Rival_12's stand point and run the Steal hold (`Rival_12`) → `enabled=true`. Within 1 s:
           - `Carrying=true`;
           - `last=grabbed uid=<g>`;
           - `cargo.carrying.typeId=Gilded`, with no `stolenFrom` and no `percent` key. Your own chest back from the robber's rack is a reclaim;
         - teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`, `own.value=400` (full value), and `cargo.rack[1]` has no `stolenFrom`;
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0`; SpawnRival (port) → `rival=Rival_13 key=-1013 …`;
         - `DH("RaidMe", "<name>", "stow")` → `grabbed uid=<g> type=Gilded slot=1 shieldLeft=300 stowed=3`, and `own.cargo=0`;
         - SpawnRival (port) → `rival=Rival_14 key=-1014 tier=0 cargo=2 value=550 inSafe=false`. Rival_13 despawns with your chest on its rack. Within 1 s:
           - `own.cargo=1` and `own.value=400`;
           - `cargo.rack` is exactly one row, `slot=1 typeId=Gilded`, with no `stolenFrom`;
           - after the last 37, the toasts contain 38 (ChestBack).

           Before fix round 1 the despawn destroyed the chest (`own.cargo=0`, no 38).
       - TH14: the console shows no error and no `StealService:` warn.
>>>>>>> REPLACE

### F23 — Session V, V1: the synth row names its first victim
<<<<<<< FIND
`cargo.synth[1].typeId=Gilded holder=carried model=true`;
=======
`cargo.synth[1].typeId=Gilded holder=carried model=true stolenFrom=<UserId>` (fix round 1 adds `stolenFrom`; a first grab stamps your UserId);
>>>>>>> REPLACE

### F24 — Build Order step 8, next_planned: M5c2 and M5d follow the first victim
<<<<<<< FIND
       - amend the M5c2 row above: "plus a stow travel-time floor for stolen chests (a new Balance row, Steal.StowTravelSlackStuds). It reads a grab time kept only on stolen items, so Harbor's stowSlot path stays unchanged (Risk Areas, cycle 17 r2)".
=======
       - amend the M5c2 row above: "plus a stow travel-time floor for stolen chests (a new Balance row, Steal.StowTravelSlackStuds). It reads a grab time kept only on stolen items, so Harbor's stowSlot path stays unchanged (Risk Areas, cycle 17 r2)".
       - [fix round 1] amend the M5c2 row again: "the chase uid, the ChaseMarker and the splash follow the chest's first victim (`stolenFromUserId`) and that victim's crew only, never a robbed robber; decide the shield bought with a second account (Risk Areas, cycle 17 fix round 1)". Amend M5d: "grabFromRack's reclaim test and StealRules.isStolen become first-victim crew tests".
>>>>>>> REPLACE

### F25 — Build Order step 8, decisions.md entries
<<<<<<< FIND
       - the reclaim;
=======
       - the reclaim (fix round 1: only the chest's first victim reclaims, from any rack);
       - a stolen chest keeps its first victim through every re-grab. Its let-go, its salvage and its reclaim follow that victim. A robbed robber gets the toast, the shield and the pair lock, never the chest. This is fix round 1, review c17 #1, and it improves the reviewer's priorStolenFromUserId draft;
       - every real carrier's let-go runs under the r4 pcall, and a despawn or a failed restore lets a stolen chest go instead of destroying it (fix round 1, review c17 #2 and #3);
>>>>>>> REPLACE

### F26 — Risk Areas, HIGH duplicated-or-lost chest: mitigation and proof
<<<<<<< FIND
    - canGrab runs before the protection write.
  - Proof:
    - thief side: TH4, TH5, TH8-TH13 and TH13b;
=======
    - canGrab runs before the protection write;
    - [fix round 1] a stolen chest keeps its first victim through every re-grab, so no second account can launder it to full value or move its salvage;
    - [fix round 1] every real carrier's let-go runs under the r4 pcall, and a despawn or a failed restore lets a stolen chest go.
  - Proof:
    - thief side: TH4, TH5, TH8-TH13, TH13b and, from fix round 1, TH13c and TH13d;
>>>>>>> REPLACE

### F27 — Risk Areas: new LOW, a shield bought with a second account
<<<<<<< FIND
- **LOW [cycle 17 r3]: an unanswerable carry lets go.**
=======
- **LOW [cycle 17 fix round 1]: a shield bought with a second account.**
  - Any owner whose own second account robs him gets the 300 s shield.
    - With his own chest, the alt's let-go returns it, so the shield costs nothing.
    - With a stolen chest, the chest goes home to its first victim.
  - No value moves and no salvage is redirected. But three alts could keep one owner shielded, because the pair lock is 900 s and the shield is 300 s.
  - This predates fix round 1, which neither causes nor worsens it.
  - M5c2 decides it before the M5g gate. One candidate: a let-go that sends a chest back to the owner it was grabbed from ends the shield that grab started.
  - Proof today: the reviewer's walk only.
- **LOW [cycle 17 r3]: an unanswerable carry lets go.**
>>>>>>> REPLACE

=== DECISION SUMMARY ===
- **#1 (MEDIUM, design): decided.** I kept the reviewer's let-go destination (home to the first victim) and changed the rest of the draft. A stolen chest now has one owner of record, its first victim. stampStolen writes `stolenFromUserId`, `stolenFromShipId` and `originUserId` only when the chest is not yet stolen. Every grab still re-stamps `payoutPercent` and `pickupPos`.
  - **Why not the reviewer's draft:**
    - The draft leaves the laundering open. A robs B; alt C robs A and stows; A grabs it back from C. `stolenFromUserId` is then A's key, so the draft's reclaim test (`stolenFromUserId == thief or prior == thief`) fires, and the chest becomes A's own at 100 %. B's salvage is gone.
    - Paying the salvage to the robbed robber lets an A+C pair take 75 + 25 = 100 % of B's chest while B gets 0.
    - With the first victim as the only key, the pair's maximum is the 75 % A alone could bank, and B's 25 % is never redirected.
    - It also needs no new field and no change to releaseStolen, grabFromRack, BankService, StealRules or bankSplit.
  - **Rejected alternative: "undo the last grab".** A let-go would return the chest to the robbed robber's rack, still stolen. That needs a second key and a second placement rule. It also breaks "a floating chest is never stolen" whenever the robbed robber has no free slot: the float would have to be clean, and that reopens the laundering.
  - **Where a re-robbed chest goes, on every path.** The paths:
    - a drop off your own deck (onDrop → letGoCarried);
    - a landed hit (letGoFromShip → letGoCarried);
    - the mid-carry Heartbeat (letGoUnanswerable);
    - death or reset (onCarrierDown);
    - a leave, and clear's carried, racked and held branches (letGoInClear);
    - a rival despawn and the owner-gone branch (letGoInClear);
    - a failed restore (letGoInClear).

    Every one goes through releaseStolen to the first victim. In order: back on his rack (ChestBack) when he is in this server with a ship that is not Sinking and has a free slot; otherwise floating for him only (ChestFloating); otherwise lost. Never to the robbed robber, never to the carrier.
  - **Salvage when the second robber banks.** The second robber gets `v×75×p//10000` and robberies +1. The first victim gets `v×25//100` and timesRobbed +1, if he is in the server and writable. The robbed robber gets 0.
  - **Reclaim:**
    - by the first victim, from any rack: clean, full value, his own;
    - by the first robber, from a later robber's rack: not a reclaim. The chest stays stolen from the first victim; he banks his thief share and the first victim gets the salvage.
  - **Invariants checked:**
    - thief share + salvage ≤ v, with one salvage per banked chest, to one key;
    - a floating chest is never stolen: releaseStolen still clears the fields before floatItem, and devSynthStow only racks;
    - the shield and the pair lock are unchanged, keyed by the rack owner who was robbed;
    - privacy: the M5c2 chase uid, marker and splash follow `stolenFromUserId`, so exactly one victim's crew (F6, F7, F24).
  - **Residual risk:** a shield bought with an alt. It predates this round and is not made worse; F27 hands it to M5c2.
- **#2 (MEDIUM): folded as written.** letGoCarried, used by onDrop and letGoFromShip. letGoUnanswerable and onCarrierDown already apply r4 and stay byte-identical.
- **#3 (LOW): folded, with one refinement.** The despawn owner-gone branch and the failed restore now use letGoInClear, moved above onShipDespawning with an optional `where`, instead of the reviewer's inline pcall-then-forget. That way one forget rule (r2) covers every let-go of a chest no carrier holds. The Studio rival-despawn synth let-go also moves under it, so an error there no longer skips the rival's rack.
- **Studio drill support.** I overloaded RaidMe with a "stow" mode (CargoService.devSynthStow) instead of adding a new op, so Main stays byte-identical. Main already forwards a third DevHooks argument. The Steal read's synth rows gain `stolenFrom`.
- **Drills:**
  - TH13 rewritten (F21): synth `stolenFrom=-1007`, `banked salvage=0 paid=false`, and PeekStore 175 / timesRobbed 0 / robberies 1;
  - new TH13c (F22): "a rival robs you, you rob it back from the rival, then a let-go". It proves #1 solo, and #2 through onDrop. It FAILS on mirror 17a and on the reviewer's draft (a reclaim, the chest kept clean);
  - new TH13d (F22): the reclaim branch and #3's despawn branch, both drilled solo for the first time;
  - V1 gains `stolenFrom=<UserId>` (F23).

  These lines read stolen fields but keep their values, because each reads a first grab: TH4, TH11, call S step 7, and the first-grab let-gos in TH5, TH8-TH10, TH12, TH13b and V3-V9.
- **Patches F1-F27 cover:** the changelog decision and the case list (F1-F5); the Steal rules text and Data Flow (F6-F13); the fix-round code block (F14), with pointers at the cycle-17 CargoService and StealService entries (F15, F16); the DevHooks terms (F17, F18); the reviewer-focus invariants (F19, F20); the drills (F21-F23); the step-8 lists (F24, F25); and Risk Areas (F26, F27).
- **Counts:**
  - 0 parts; 47 scripts, with 2 changed this round (CargoService, StealService); 11 remotes;
  - no Balance, Content, tag, attribute or template change;
  - PlayerSchema, PlayerData, BankService, StealRules and Main are byte-identical;
  - headroom is about +98 for CargoService and about +115 for StealService.
- **The slice stays dark.** Every changed live line is keyed on `stolenFromUserId`, sits in an OpenSea-only function, or sits behind IsStudio.
- **Carried forward unchanged:** the HOOK, ORIGINALITY CHECK PASS (carried from cycle 17), CONTENT LABEL TARGET Minimal, KITS USED none, and the 2800 part budget.
- **Suggested review order:**
  1. the luau-scripter applies F14 (FR1-FR13);
  2. the value-lens reviewer re-reviews the CargoService and StealService diffs against mirror 17a and step 3's focus lines (F19, F20). The exploit and harbor lenses need only a diff check (no new remote, no Harbor path);
  3. mirror and mirror-gate;
  4. sessions S (TH13, TH13c, TH13d) and V (V1) as planned.

=== WAITING ON AIDEN ===
- None. This is a design decision inside the architect's remit: no price, no questionnaire descriptor, no spend, no schema change and no Studio UI action. The slice stays dark on live servers. Gates from earlier rounds carry forward unchanged.

PATCHES COMPLETE