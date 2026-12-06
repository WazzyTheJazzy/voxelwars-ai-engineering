=== CYCLE 17 PATCHES R2 ===

### M1 — Changelog intro: the stage facts (finding 29)
<<<<<<< FIND
M5b2 passed the quality gate in cycle 16 and is staged as v196.
=======
M5b2 passed the quality gate in cycle 16 and is STAGED as v196 (2026-10-07; Path B; roblox-publisher verify IDENTICAL; rollback v185).
>>>>>>> REPLACE

### M2 — Changelog: who can grab (finding 4)
<<<<<<< FIND
a thief standing on another ship's deck, outside the safe zone grown by 40 studs.
=======
a thief standing on another ship's deck, outside the safe zone grown by 40 studs, whose own ship is also outside it (r2).
>>>>>>> REPLACE

### M3 — Changelog: player hits (finding 3)
<<<<<<< FIND
  - outside the grown safe zone;
  - when neither ship is Protected.
=======
  - when neither the target nor the shooter's ship is inside the grown safe zone (r2: a ship parked in the 40-stud band cannot fire out);
  - when neither ship is Protected.
>>>>>>> REPLACE

### M4 — Changelog: the stow anchor and the position the client reports (finding 8)
<<<<<<< FIND
re-anchored to the server-chosen float point (verifier). A victim who sailed on can still stow it. Ships move only on the server, so the anti-teleport rule holds.
=======
re-anchored to the server-chosen float point (verifier). A victim who sailed on can still stow it. The anchor is server-chosen. The character's position is still client-reported, as for every M4 carry, so the 250-stud stow anchor is the only limit on an exploiter who teleports. Such an exploiter could collapse the carry window, but value is still conserved. This is accepted while the slice is dark. M5c2 adds a stow travel-time floor for stolen chests (Risk Areas, cycle 17).
>>>>>>> REPLACE

### M5 — Changelog: the shield is keyed by owner (finding 5)
<<<<<<< FIND
  - M5c2 decides how the owner's badge learns them, owner-only.
=======
  - The shield is keyed by the owner (a UserId, or a Studio rival key), not by the ship Model. A PvP sink or a respawn therefore never reopens a robbed owner to a second thief (r2).
  - M5c2 decides how the owner's badge learns them, owner-only.
>>>>>>> REPLACE

### M6 — Changelog: safe water is no shelter for an attacker (findings 3, 4)
<<<<<<< FIND
Cycle 3's "the shooter's protection ends" is superseded.
=======
Cycle 3's "the shooter's protection ends" is superseded.
- **Safe water is no shelter for an attacker** (r2):
  - a shooter whose ship's HullRoot is inside the grown zone deals no player hit;
  - a thief whose own ship is inside it, or who has no ship, cannot grab.

  Without these rules, a ship parked in the 40-stud band could shoot out, or a thief could stow at home, and the victim would have no answer.
>>>>>>> REPLACE

### M7 — Live-safety contract 3: who reads the personal flag (finding 27)
<<<<<<< FIND
   - Only `stealableItem` and `canGrab` read the personal flag.
=======
   - Only `stealableItem` (and canGrab through it) and the Studio-only `devStealState` read the personal flag.
>>>>>>> REPLACE

### M8 — Scripts Detail CargoService: Requires (finding 23)
<<<<<<< FIND
- **Requires** ShipRegistry, BoardingService, PlayerData, RateLimiter, VoxelParts, Balance and Content.
=======
- **Requires** ShipRegistry, BoardingService, PlayerData, RateLimiter, VoxelParts, Balance and Content. [cycle 17] Also StealRules (pure).
>>>>>>> REPLACE

### M9 — Scripts Detail CargoService: CargoItem fields (finding 23)
<<<<<<< FIND
pickupPos: Vector3?, floatUntil: number? }`.
=======
pickupPos: Vector3?, floatUntil: number? }`. [cycle 17] It also has the server-memory-only fields `stolenFromUserId: number?, stolenFromShipId: string?, payoutPercent: number?, personal: boolean?`. These are never attributes (Script Modifications, "Cycle 17", CargoService E3).
>>>>>>> REPLACE

### M10 — Scripts Detail CargoService: pickupPos (finding 23)
<<<<<<< FIND
  - `pickupPos` is set once, at the first pickup from a spawn point, and never moves after that.
=======
  - `pickupPos` is set once, at the first pickup from a spawn point. [cycle 17] Only a stolen chest's anchor moves: stampStolen resets it to the victim HullRoot's flat position at the grab, and releaseStolen re-anchors it to the float point.
>>>>>>> REPLACE

### M11 — Scripts Detail CargoService: clear (finding 23)
<<<<<<< FIND
  - destroys the carried chest and every rack chest of the player's ship (then `_shipCargo[ship] = nil`);
=======
  - destroys the carried chest and every rack chest of the player's ship (then `_shipCargo[ship] = nil`). [cycle 17] It never destroys a carried, racked or held chest that has `stolenFromUserId`: that chest lets go to its victim through releaseStolen (via letGoInClear);
>>>>>>> REPLACE

### M12 — Scripts Detail BankService: Requires (finding 24)
<<<<<<< FIND
- Requires CargoService, BoardingService, ShipRegistry, PlayerData, RateLimiter, Balance and Content.
=======
- Requires CargoService, BoardingService, ShipRegistry, PlayerData, RateLimiter, Balance and Content. [cycle 17] Also StealRules.
>>>>>>> REPLACE

### M13 — Scripts Detail BankService: writes and exports (finding 24)
<<<<<<< FIND
- It exports `spend`, `grantGift`, [cycle 12] `grantChart`,
=======
  - [cycle 17, M5c1] `stats.robberies` and, on open-sea servers, `stats.protectedVoyagesLeft − 1` (credit's split); the victim's `doubloons` and `stats.timesRobbed` (`salvage`); `stats.protectedVoyagesLeft = 0` (`endProtection`, at the grab).
- It exports `spend`, `grantGift`, [cycle 12] `grantChart`, [cycle 17] `salvage`, `endProtection`, `isBusy`,
>>>>>>> REPLACE

### M14 — Scripts Detail BankService: credit superseded (finding 24)
<<<<<<< FIND
- **`credit(player, items, payout): boolean`** (module-local)
=======
- [cycle 17: superseded by `credit(player, split: StealRules.BankSplit, openSea): (committed, lastProtectedVoyageEnded)`; Script Modifications, "Cycle 17", BankService] **`credit(player, items, payout): boolean`** (module-local)
>>>>>>> REPLACE

### M15 — Data Flow StealPrompt check 11 (finding 4)
<<<<<<< FIND
11. the target HullRoot and the thief's root are both outside every SafeZone grown by 40 on X and Z;
=======
11. the target HullRoot, the thief's root and the thief's own ship's HullRoot are all outside every SafeZone grown by 40 on X and Z. A thief with no ship cannot grab (r2);
>>>>>>> REPLACE

### M16 — Data Flow pushes: shield key (finding 5)
<<<<<<< FIND
the shield deadline and Protected, per ship (StealService);
=======
the shield deadline (per owner key) and Protected (per ship) (StealService);
>>>>>>> REPLACE

### M17 — Steal rules, Where (finding 4)
<<<<<<< FIND
  - Neither the target's HullRoot nor the thief's root is inside a SafeZone grown by `Steal.SafeZoneMarginStuds` (40) on X and Z (`ShipRegistry.inSafeZoneGrown`; Y keeps the box).
=======
  - None of these is inside a SafeZone grown by `Steal.SafeZoneMarginStuds` (40) on X and Z (`ShipRegistry.inSafeZoneGrown`; Y keeps the box): the target's HullRoot, the thief's root, or the thief's own ship's HullRoot.
    - A thief with no ship cannot grab (r2), because his carry must stay answerable by a landed hit on his ship.
    - Until M5d, crew means the owner alone, so nobody can sail that ship into safe water during his carry. M5d re-checks this.
>>>>>>> REPLACE

### M18 — Steal rules, Protection: the shooter in safe water (finding 3)
<<<<<<< FIND
  - A Protected target takes no player hit either (cycle 17).
=======
  - A Protected target takes no player hit either (cycle 17).
  - A shooter whose ship's HullRoot is inside the grown zone deals no player hit (r2). A ship parked in the 40-stud band cannot shoot out at ships just outside it.
>>>>>>> REPLACE

### M19 — Steal rules, Grab: the stow anchor (finding 8)
<<<<<<< FIND
resets to the victim HullRoot's flat position. Ships move only on the server, so the anti-teleport rule holds.
=======
resets to the victim HullRoot's flat position. The anchor is server-chosen, but the character's position is client-reported, so the stow anchor limits a teleporting exploiter only to 250 studs (Risk Areas, cycle 17).
>>>>>>> REPLACE

### M20 — Steal rules, Grab: the shield is keyed by owner (finding 5)
<<<<<<< FIND
kept in server memory. A ship loses at most one chest per shield.
=======
kept in server memory and keyed by the owner (a UserId, or a Studio rival key), so a sink or a respawn keeps it (r2). An owner loses at most one chest per shield.
>>>>>>> REPLACE

### M21 — Solo proof: RivalLetGo and RivalBank (finding 25)
<<<<<<< FIND
- `RivalLetGo(name)` and `RivalBank(name)`: the synthetic thief banks, and you get salvage;
=======
- `RivalLetGo(name)`: the synthetic thief lets go: `back slot=<n>` (onto your rack), else `floated` (for you), else `lost` or `none`;
  - `RivalBank(name)`: the synthetic thief banks, and you get salvage (`banked salvage=<n> paid=<bool>`);
>>>>>>> REPLACE

### M22 — Headroom: CargoService gains letGoInClear (finding 7)
<<<<<<< FIND
| CargoService | +107 | StealRules, FULL_PERCENT, _synthCarried, _synthShip, stampStolen, letGoTarget, releaseStolen | +100 |
=======
| CargoService | +107 | StealRules, FULL_PERCENT, _synthCarried, _synthShip, stampStolen, letGoTarget, releaseStolen, letGoInClear | +99 |
>>>>>>> REPLACE

### M23 — Headroom: StealRules and StealService measured (finding 2)
<<<<<<< FIND
| StealRules / StealService | new | about 6 / about 65 | about +190 / about +130 |
=======
| StealRules / StealService | new | about 4 / about 82 | +196 / +118 (measured in Studio Edit by the r2 verifier; r2 adds no top-level local to either) |
>>>>>>> REPLACE

### M24 — StealRules GrabFacts: thiefShipInZone (finding 4)
<<<<<<< FIND
thiefInZone: boolean,
=======
thiefInZone: boolean,
	thiefShipInZone: boolean, -- [r2] the thief has no ship, or its HullRoot is inside the grown SafeZone
>>>>>>> REPLACE

### M25 — StealRules HitFacts: shooterInZone (finding 3)
<<<<<<< FIND
shooterProtected: boolean,
=======
shooterInZone: boolean, -- [r2] the firing ship's HullRoot is inside the grown SafeZone
	shooterProtected: boolean,
>>>>>>> REPLACE

### M26 — StealRules.grabRefusal: the thief's ship (finding 4)
<<<<<<< FIND
elseif f.targetInZone or f.thiefInZone then
=======
elseif f.targetInZone or f.thiefInZone or f.thiefShipInZone then
>>>>>>> REPLACE

### M27 — StealRules.hitAllowed: the shooter's ship (finding 3)
<<<<<<< FIND
and not f.shooterProtected
=======
and not f.shooterInZone
		and not f.shooterProtected
>>>>>>> REPLACE

### M28 — CargoService E12: clear's let-go never aborts a leave (finding 7)
<<<<<<< FIND
    - The three destroy sites become:
```lua
	if carried then
		-- [cycle 17] a stolen chest is never destroyed with its thief: it lets go
		if carried.stolenFromUserId ~= nil then
			releaseStolen(carried)
		else
			forget(carried)
		end
	end
	-- (rack loop)
		for _, item in items or {} do
			if item.stolenFromUserId ~= nil then
				releaseStolen(item) -- [cycle 17]
			else
				forget(item)
			end
		end
	-- (held loop)
	for _, item in held or {} do
		if item.stolenFromUserId ~= nil then
			releaseStolen(item) -- [cycle 17]
		else
			forget(item)
		end
	end
```
=======
    - Above `function CargoService.clear`, add (r2):
```lua
-- [cycle 17 r2] clear's let-go: an error never stops the rest of a leave (Main's safeCall would only
-- warn, and the leaver's other chests would leak). A chest whose stolen fields were not yet cleared is
-- forgotten; clear then drops the rack list, the hold and the carry as usual.
local function letGoInClear(item: CargoItem)
	local ok, err = pcall(releaseStolen, item)
	if not ok then
		warn("CargoService: a let-go failed in clear: " .. tostring(err))
		if item.stolenFromUserId ~= nil then
			forget(item)
		end
	end
end
```
    - The three destroy sites become:
```lua
	if carried then
		-- [cycle 17] a stolen chest is never destroyed with its thief: it lets go
		if carried.stolenFromUserId ~= nil then
			letGoInClear(carried)
		else
			forget(carried)
		end
	end
	-- (rack loop)
		for _, item in items or {} do
			if item.stolenFromUserId ~= nil then
				letGoInClear(item) -- [cycle 17]
			else
				forget(item)
			end
		end
	-- (held loop)
	for _, item in held or {} do
		if item.stolenFromUserId ~= nil then
			letGoInClear(item) -- [cycle 17]
		else
			forget(item)
		end
	end
```
>>>>>>> REPLACE

### M29 — CargoService.canGrab: releasePart's own test (finding 6)
<<<<<<< FIND
and lootFolder() ~= nil
=======
and (item.model :: Model):IsDescendantOf(ship) -- [r2] releasePart's own test, so canGrab is exact
		and lootFolder() ~= nil
>>>>>>> REPLACE

### M30 — StealService: the shield table is keyed by owner (finding 5)
<<<<<<< FIND
local _shieldUntil: { [Model]: number } = {} -- the shield deadline (GetServerTimeNow seconds); never an attribute
=======
local _shieldUntil: { [number]: number } = {} -- owner key (UserId or Studio rival key) -> the shield deadline (GetServerTimeNow seconds); never an attribute. [r2] Keyed by owner, so a sink or a respawn keeps it
>>>>>>> REPLACE

### M31 — StealService.shieldUntilOf by owner (finding 5)
<<<<<<< FIND
return _shieldUntil[ship] or 0
=======
return _shieldUntil[ownerKeyOf(ship)] or 0 -- [r2] keyed by owner
>>>>>>> REPLACE

### M32 — StealService.grabFacts: the thief's ship (finding 4)
<<<<<<< FIND
local hold = _holds[thief]
=======
local thiefShip = ShipRegistry.getShip(thief) -- [r2] the carry must stay answerable by a hit on it
	local thiefHull = if thiefShip then findPart(thiefShip, HULL_ROOT_NAME) else nil
	local hold = _holds[thief]
>>>>>>> REPLACE

### M33 — StealService.grabFacts: the thiefShipInZone fact (finding 4)
<<<<<<< FIND
thiefInZone = parts == nil or inGrownZone(parts.root.Position),
=======
thiefInZone = parts == nil or inGrownZone(parts.root.Position),
		thiefShipInZone = thiefHull == nil or inGrownZone(thiefHull.Position),
>>>>>>> REPLACE

### M34 — StealService.onGrab: the shield by victim key (finding 5)
<<<<<<< FIND
_shieldUntil[ship] = serverNow() + steal.ShieldSeconds
	_pairLocks[pairKey(thief.UserId, victimKey)]
=======
_shieldUntil[victimKey] = serverNow() + steal.ShieldSeconds -- [r2] keyed by owner
	_pairLocks[pairKey(thief.UserId, victimKey)]
>>>>>>> REPLACE

### M35 — StealService.unbindShip: the shield outlives the Model (finding 5)
<<<<<<< FIND
_shieldUntil[ship] = nil
=======
-- [r2] _shieldUntil is keyed by owner and outlives this Model; the Heartbeat sweep drops it
>>>>>>> REPLACE

### M36 — StealService.pvpAllowed: the firing ship's HullRoot (finding 3)
<<<<<<< FIND
local function pvpAllowed(ship: Model, shooter: Player, _firingShip: Model): boolean
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	if hullRoot == nil then
=======
local function pvpAllowed(ship: Model, shooter: Player, firingShip: Model): boolean
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local firingRoot = findPart(firingShip, HULL_ROOT_NAME) -- [r2] the shooter's own ship
	if hullRoot == nil or firingRoot == nil then
>>>>>>> REPLACE

### M37 — StealService.pvpAllowed: the shooterInZone fact (finding 3)
<<<<<<< FIND
shooterProtected = isPlayerProtected(shooter),
=======
shooterInZone = inGrownZone(firingRoot.Position), -- [r2] no shelter for a harbor-mouth camper
		shooterProtected = isPlayerProtected(shooter),
>>>>>>> REPLACE

### M38 — StealService.pvpAllowed: the verdict text (finding 3)
<<<<<<< FIND
elseif facts.targetInZone then "refused zone"
=======
elseif facts.targetInZone then "refused zone"
		elseif facts.shooterInZone then "refused shooterzone"
>>>>>>> REPLACE

### M39 — StealService.onHeartbeat: the expired-shield sweep (finding 5)
<<<<<<< FIND
for key, untilClock in _pairLocks do
=======
for key, untilAt in _shieldUntil do -- [r2] expired shields (keyed by owner)
		if serverNow() >= untilAt then
			_shieldUntil[key] = nil
		end
	end
	for key, untilClock in _pairLocks do
>>>>>>> REPLACE

### M40 — StealService.devRaidMe: the thiefShipInZone fact (finding 4)
<<<<<<< FIND
pairLocked = (_pairLocks[pairKey(rival.key, player.UserId)] or 0) > os.clock(),
=======
pairLocked = (_pairLocks[pairKey(rival.key, player.UserId)] or 0) > os.clock(),
		thiefShipInZone = false, -- [r2] the rival is the thief's ship; SpawnRival refused the grown zone
>>>>>>> REPLACE

### M41 — StealService.devRaidMe: the shield by owner (finding 5)
<<<<<<< FIND
_shieldUntil[ship] = serverNow() + steal.ShieldSeconds
	_pairLocks[pairKey(rival.key, player.UserId)]
=======
_shieldUntil[player.UserId] = serverNow() + steal.ShieldSeconds -- [r2] keyed by owner
	_pairLocks[pairKey(rival.key, player.UserId)]
>>>>>>> REPLACE

### M42 — StealService.devShieldEnd: the shield by owner (finding 5)
<<<<<<< FIND
_shieldUntil[ship] = serverNow()
	local entry = _ships[ship]
=======
_shieldUntil[ownerKeyOf(ship)] = serverNow() -- [r2] keyed by owner
	local entry = _ships[ship]
>>>>>>> REPLACE

### M43 — StealService EDGE CASES (findings 3, 4, 5, 33)
<<<<<<< FIND
    - **A respawned ship** is a new Model, so it starts unshielded. The pair lock still binds the same thief.
    - **The prompt's presence shows every client that a ship can be robbed now.** That is the gameplay cue. Who was robbed, and who is new, stays server-side.
=======
    - **A respawned ship keeps its owner's shield** (keyed by owner), so a PvP sink cannot reopen a robbed owner to a second thief. The pair lock still binds the same thief. The Heartbeat sweep drops expired shields.
    - **The prompt's presence shows every client that a ship can be robbed now.** That is the gameplay cue. A client can infer that a ship with CargoCount > 0, outside safe water, but with no prompt is shielded, Protected or mid-bank. The reason, the deadline and the player's protected-voyage count stay server-side.
    - **A shooter or a thief sheltering in safe water** (r2):
      - pvpAllowed refuses a hit fired from a ship whose HullRoot is in the grown zone (`refused shooterzone`);
      - grabRefusal refuses a thief with no ship, or with his ship in that zone (`safezone`).

      The check reads the firing ship when the ball lands. So a ship that fires from outside and then retreats into the band before the ball lands is also refused, which errs toward safety.
>>>>>>> REPLACE

### M44 — HudController: a unique multi_edit anchor (finding 1)
<<<<<<< FIND
  - In the `_cargo` literal, after `treasureRowDone = false,`, add `exclusive = nil,` and `exclusiveBusy = false,`.
=======
  - In the `_cargo` literal, replace the unique two-line anchor below. A bare `treasureRowDone = false,` also matches inside onDataState (`_cargo.liveTreasure, _cargo.treasureRowDone = false, false`), so multi_edit must use this anchor:
```lua
	treasureRowDone = false,

	carrying = function(): boolean
```
    with:
```lua
	treasureRowDone = false,
	exclusive = nil,
	exclusiveBusy = false,

	carrying = function(): boolean
```
>>>>>>> REPLACE

### M45 — Terms, DH: shorthands (finding 17)
<<<<<<< FIND
Every SpawnRival in this cycle passes `"port"`: the starboard default overlaps the piers at Berth 3 and returns `refused blocked`.
=======
Every SpawnRival in this cycle passes `"port"`: the starboard default overlaps the piers at Berth 3 and returns `refused blocked`.
      - **Shorthands:**
        - 'SpawnRival (port)' is `DH("SpawnRival", "<name>", 0, "port")`. The tier is the second argument, so `DH("SpawnRival", "<name>", "port")` returns `bad tier`;
        - 'ShieldEnd own' and 'ShieldEnd rival' are `DH("ShieldEnd", "<name>", "own")` and `DH("ShieldEnd", "<name>", "rival")`;
        - 'RaidMe', 'RivalLetGo', 'RivalBank', 'HitOwn' and 'StealRay' each take only the name.
>>>>>>> REPLACE

### M46 — Seeds: G (finding 16)
<<<<<<< FIND
- `G` (cycle 15): graduated, 100 doubloons, the gift and chart suppressed. On a fresh store (DevSeedJson) it has protectedVoyagesLeft 3 by default.
=======
- `G` is cycle 15's seed, verbatim (Build Order M5b, Terms; with ownedCosmetics and loadout): graduated, 100 doubloons, the gift and chart suppressed. On a fresh store (DevSeedJson) it has protectedVoyagesLeft 3 by default. `<today>` and `<today-1>` are `math.floor(os.time() / 86400)` and that minus 1, computed in the same call.
>>>>>>> REPLACE

### M47 — Seeds: GD as exact JSON (finding 16)
<<<<<<< FIND
- `GD` = GV with `"loginDay":<today-1>` and `"dailyClaims":{"Streak":<today-1>,"Chart":<today>}`. A day-2 gift (125, personal) is due at join.
=======
- `GD` = `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":<today-1>,"loginStreak":1,"dailyClaims":{"Streak":<today-1>,"Chart":<today>},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}`. A day-2 gift (125, personal) is due at join. As a merge, it also resets doubloons to 100 and protectedVoyagesLeft to 0; H4's "unchanged" read relies on that 0.
>>>>>>> REPLACE

### M48 — Seeds: GP as exact JSON (finding 16)
<<<<<<< FIND
- `GP` = GV with `"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":3}`.
=======
- `GP` = `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":<today>,"loginStreak":1,"dailyClaims":{"Streak":<today>,"Chart":<today>},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":3}}`.
>>>>>>> REPLACE

### M49 — Pier respawn: a point clear of the gangplank (finding 19)
<<<<<<< FIND
teleport to Pier1 (-10, 7.5, 110) with `AgentControl.teleport`, a reported transport;
=======
teleport to the pier deck at (-2, 7.5, 106) with `AgentControl.teleport`, a reported transport. That is Workspace.Map.HarborCove.Pier.PierSection01.Deck ("Pier1" in this document), clear of Berth3.Gangplank (x -14.5..-8.5);
>>>>>>> REPLACE

### M50 — Terms: prompt holds face the camera (finding 14)
<<<<<<< FIND
    - **Steal census** (Server):
=======
    - **Prompt holds.** Run Face before every hold:
      - every BankPrompt hold (H2, H4, TH11): Face with `own.HoldHatch`, then the T7 method (Client `InputHoldBegin`, wait 1.1 s, `InputHoldEnd` on `HoldHatch.BankPrompt`);
      - every cannon force-hold (V5, P1, P2): Face with `own.CannonPort1.CannonSeat`.

      The Steal hold faces the camera itself.
    - **Steal census** (Server):
>>>>>>> REPLACE

### M51 — Render gate re-run and the helper install (findings 10, 14)
<<<<<<< FIND
  - **Dev attributes.** Set them in Edit before start_stop_play, and clear them after play stops. The apron moves and N5's Client-local WaterLevel are play-datamodel writes only.
=======
  - **Render gate, every hold and read.** Re-run the Render snippet (expect RenderStepped > 0) in the same round as every prompt hold (the Steal hold, BankPrompt, the cannon force-hold, N2's and N4's E) and every Prompt read.
    - With 0, that hold or read is VOID, never a FAIL. Log it as a test-environment note.
    - Bring Studio to the front and repeat it.
  - **Dev attributes.** Set them in Edit before start_stop_play, and clear them after play stops. The apron moves and N5's Client-local WaterLevel are play-datamodel writes only.
  - **Helpers.**
    - Install them after D0 (which reads helpers=false) and before session H: run `node scripts/build-install.mjs --out <scratch>/install.luau` and execute the output in Edit.
    - Expect `AgentHelpers installed: GameStateBridge (N bytes), AgentControl (N bytes)`. Confirm both modules under ServerStorage.AgentHelpers with search_game_tree.
    - They stay installed through sessions H, S, V, P and N and computer-player calls H, T and S.
    - Step 8 runs scripts/Uninstall.luau in Edit (`AgentHelpers removed (2): …`) before roblox-publisher.
    - AgentControl.teleport lands the root 3 studs above the given point (resolveTarget + (0, 3, 0)). The 2 s wait after every teleport also covers the fall.
>>>>>>> REPLACE

### M52 — Step 0a: the D0 chunk (finding 20)
<<<<<<< FIND
a. **D0:** expect
=======
a. **D0** (cycle 14's chunk with cycle 15's dev list of 10 names; cycle 17 adds no Dev attribute): expect
>>>>>>> REPLACE

### M53 — Step 0b: pin the mirror commit (finding 20)
<<<<<<< FIND
`git diff --stat HEAD -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
=======
`git diff --stat e5d5ed2 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing. That is mirror 16a, pinned, because HEAD moves as cycle-17 commits land;
>>>>>>> REPLACE

### M54 — S1: the G grab table (finding 4)
<<<<<<< FIND
targetInZone = false, thiefInZone = false, standing = true
=======
targetInZone = false, thiefInZone = false, thiefShipInZone = false, standing = true
>>>>>>> REPLACE

### M55 — S1: the thiefShipInZone row (finding 4)
<<<<<<< FIND
{ { thiefInZone = true }, "safezone" },
=======
{ { thiefInZone = true }, "safezone" }, { { thiefShipInZone = true }, "safezone" },
>>>>>>> REPLACE

### M56 — S1: the H hit table (finding 3)
<<<<<<< FIND
local H = { mode = "OpenSea", targetInZone = false, shooterProtected = false, targetProtected = false }
=======
local H = { mode = "OpenSea", targetInZone = false, shooterInZone = false, shooterProtected = false, targetProtected = false }
>>>>>>> REPLACE

### M57 — S1: the shooterInZone row (finding 3)
<<<<<<< FIND
check("hitZone", hit({ targetInZone = true }), false)
=======
check("hitZone", hit({ targetInZone = true }), false) check("hitShooterZone", hit({ shooterInZone = true }), false)
>>>>>>> REPLACE

### M58 — Reviewer grep: stolenFromUserId sites (finding 28)
<<<<<<< FIND
`stolenFromUserId =` is assigned only in stampStolen, grabFromRack's reclaim branch and releaseStolen;
=======
`stolenFromUserId =` is assigned only in newItem's nil initialiser (E6), stampStolen, grabFromRack's reclaim branch and releaseStolen;
>>>>>>> REPLACE

### M59 — Reviewer exploit checks: the client-reported position and the r2 zone facts (findings 3, 4, 8)
<<<<<<< FIND
- no client value reaches a decision;
=======
- no client value reaches a decision, except the character's position. That position is client-reported, as in every M4 carry, and the stow anchor bounds it (Risk Areas, cycle 17);
       - pvpAllowed refuses a shooter whose ship is inside the grown zone, and grabFacts refuses a thief with no ship or with his ship inside it (r2);
>>>>>>> REPLACE

### M60 — Playtester expectations: Tests 2, 4, 5 and a full Test 6 (finding 31)
<<<<<<< FIND
both `--!strict` and not skeletons.
     - Test 3: 11 remotes, unchanged. Cargo_Drop is still fired only by HudController.
     - Test 6: the Balance Steal and NewPlayer keys match S2, and Content has Messages 37-43.
=======
both `--!strict` and not skeletons.
     - Test 2: StealRules and StealService have substance.
       - StealService is over 15 KB.
       - StealRules exports tierOf, payoutPercent, salvageOf, thiefPayout, isStolen, bankSplit, isProtected, shipOpen, grabRefusal, holdOk and hitAllowed.
       - There is no `wait(`, `spawn(`, `loadstring` or `TODO`.
     - Test 3: 11 remotes, unchanged. Cargo_Drop is still fired only by HudController.
     - Test 4: Workspace has 306 BaseParts, the Sloop template has 179, and there is no new tag. D0's chunk reads prompts=29.
     - Test 5: no GuiObject is added or changed. Every ScreenGui is as in mirror 16a.
     - Test 6, the config reads:
       - Balance.Steal = {GrabHoldSeconds 2, HoldFraction 0.8, HoldGraceSeconds 1.5, PromptMaxDistance 6, ServerSlackStuds 2, StealPointOffset (0, 0.5, 4), RayOvershootStuds 1, RayLiftStuds 1.5, ShieldSeconds 300, RepeatVictimLockSeconds 900, SafeZoneMarginStuds 40, SalvagePercent 25, LevelGapThreshold 2, LowTargetPayoutPercent 25, ProtectionToastDelaySeconds 4, CheckHz 4};
       - NewPlayer.ProtectedVoyages 3, and RemoteCooldowns.StealPrompt 1.6;
       - Dev.RivalKeyBase -1000, RivalAbeamStuds 40, RivalHoldOffset CFrame(4, 5, -13), RivalMaxTier 5, RivalRackTypes {Captain, Gilded}, RivalClearanceSize (20, 12, 64), RivalClearanceOffset CFrame(0, 4, 0);
       - there is no Splash table and no RemoteCooldowns.Crew_Splash;
       - Server.OpenSeaEnabled is false;
       - Content.Messages 37-43 are Raided..ProtectionOver.
>>>>>>> REPLACE

### M61 — TH13: the salvage mechanism (finding 18)
<<<<<<< FIND
The robber is paid salvage, because originUserId was SET to you when Rival_8 re-grabbed the chest;
=======
The robber is paid salvage because Rival_8's grab re-stamped the chest's stolenFromUserId from -1007 to your UserId (stampStolen), and devRivalBank pays `Players:GetPlayerByUserId(item.stolenFromUserId)`. -1007 is not a Player, so it gets nothing;
>>>>>>> REPLACE

### M62 — V5: wait for the cannon to load (finding 13)
<<<<<<< FIND
teleport to own-local (-5.5, 8, -5) and seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true;
=======
teleport to own-local (-5.5, 8, -5) and seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true. Wait 1.5 s (Cannon.LoadSeconds 1) before the first Fire;
>>>>>>> REPLACE

### M63 — V7: end the owner-keyed shield first (finding 5)
<<<<<<< FIND
SpawnRival (port); RaidMe → `refused nothing`.
=======
ShieldEnd own (the shield is keyed by your UserId, so V6's shield is still running); SpawnRival (port); RaidMe → `refused nothing`.
>>>>>>> REPLACE

### M64 — V9: end the owner-keyed shield first (finding 5)
<<<<<<< FIND
GiveChest Gilded 1; SpawnRival (port); RaidMe → grabbed;
=======
GiveChest Gilded 1; ShieldEnd own (V6's shield is keyed by your UserId); SpawnRival (port); RaidMe → grabbed;
>>>>>>> REPLACE

### M65 — P1: teleport to the seat and wait for the load (finding 13)
<<<<<<< FIND
seat at CannonPort1 and Fire 3 shots, each at least 3.5 s after the previous one, with AimDown as in V5;
=======
teleport to own-local (-5.5, 8, -5) and wait 2 s. Seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true, then wait 1.5 s (Cannon.LoadSeconds 1). Then Fire 3 shots, each at least 3.5 s after the previous one, with AimDown as in V5;
>>>>>>> REPLACE

### M66 — P2: teleport to the seat and wait for the load (finding 13)
<<<<<<< FIND
seat and Fire → `rival.hull=80`, `pvp=allowed`;
=======
teleport to own-local (-5.5, 8, -5) and wait 2 s. Seat at CannonPort1 (the force-hold with `FORCE = false`) → AtCannon=true, then wait 1.5 s. Fire (AimDown and up to 3 shots, as in V5) → `rival.hull=80`, `pvp=allowed`;
>>>>>>> REPLACE

### M67 — N1: the exact read (finding 15)
<<<<<<< FIND
The Prompt read shows `action=true/Man cannon ashore=false cannonP1=true`.
=======
The Prompt read shows `action=true/Man cannon ashore=false cannonP1=true cannonS1=false`.
>>>>>>> REPLACE

### M68 — N3: the exact read (finding 15)
<<<<<<< FIND
- N3: the same at (5.5, 8, -5) → `action=true/Man cannon ashore=false`.
=======
- N3: teleport to own-local (5.5, 8, -5), run Face with `own.HoldHatch` and wait 1 s. The Prompt read shows `action=true/Man cannon ashore=false cannonP1=false cannonS1=true`. Then E (`user_keyboard_input`, hold 0.6 s) → AtCannon=true, then LeaveCannon.
>>>>>>> REPLACE

### M69 — N4: hold E (finding 32)
<<<<<<< FIND
- Press E → within 2 s your root is within 4 studs of IsleLanding.Bollard.AshorePoint (-380, 7.5, -697).
=======
- E (`user_keyboard_input`, hold 0.6 s; AshorePrompt holds 0.3 s) → within 2 s, your root is within 4 studs of IsleLanding.Bollard.AshorePoint (-380, 7.5, -697).
>>>>>>> REPLACE

### M70 — N5: the exact last read (findings 15, 32)
<<<<<<< FIND
- Teleport to (0, 8, 3.5). The Prompt read shows `bail=true`, with `action` reading the BailPrompt's ActionText.
=======
- Teleport to own-local (0, 8, 3.5), run Face with `own.BailHatch` and wait 1 s. The Prompt read shows `action=true/Bail water` and `bail=true`.
>>>>>>> REPLACE

### M71 — next_planned M5d: re-check the thief's ship for crews (finding 4)
<<<<<<< FIND
become crew tests (canCommand); the crew-hop lock (Crew.LeaveGrabLockSeconds)";
=======
become crew tests (canCommand); the crew-hop lock (Crew.LeaveGrabLockSeconds); re-check the grab's thiefShipInZone fact for crews (a crewmate could sail the thief's ship into safe water during his carry, where the let-go hit cannot land)";
>>>>>>> REPLACE

### M72 — next_planned M5g: the M5c2 precondition; M5c2: the stow travel floor (findings 8, 9)
<<<<<<< FIND
- amend M5g: "answer #7 (and #6 if the splash changes) before live_publish; L14 steal step".
=======
- amend M5g: "answer #7 (and #6 if the splash changes) before live_publish; L14 steal step; the M5g live gate opens only after M5c2 (the PvP respawn grace) has passed the quality gate".
       - amend the M5c2 row above: "plus a stow travel-time floor for stolen chests (a new Balance row, Steal.StowTravelSlackStuds). It reads a grab time kept only on stolen items, so Harbor's stowSlot path stays unchanged (Risk Areas, cycle 17 r2)".
>>>>>>> REPLACE

### M73 — decisions.md list (findings 3, 4, 5, 8, 21)
<<<<<<< FIND
- a Protected target takes no player hit;
=======
- a Protected target takes no player hit, and a Protected shooter deals none;
       - a ship inside safe water grown by 40 neither takes nor deals a player hit, and a thief's own ship must be outside it to grab (r2);
       - the shield is keyed by the owner, so a sink or a respawn keeps it (r2);
       - the character's position is client-reported, so the stow anchor bounds a teleporting exploiter only to 250 studs (accepted while dark; M5c2 adds the travel-time floor);
>>>>>>> REPLACE

### M74 — Step 8 waiting_on_aiden: #7 and #35 annotations (findings 3, 9, 21)
<<<<<<< FIND
       - annotate #7: "(cycle 17: from M5g, cannon hits also damage other players' ships at sea, ships only, no avatar effect, no sink credit, never inside safe water or on Protected ships. Answer before the M5g live_publish.)";
=======
       - annotate #7: "(cycle 17: from M5g, cannon hits also damage other players' ships at sea. They hit ships only, with no avatar effect and no sink credit. They never land inside safe water (grown by 40), never come from a ship inside it, never land on a Protected ship and never come from a Protected shooter. Answer before the M5g live_publish.)";
       - annotate #35 (the M5g live script): "(cycle 17: L14, a real two-client steal, is added. The M5g live gate also needs M5c2 (the PvP respawn grace) to have passed the quality gate; M5c1 alone never opens it.)";
>>>>>>> REPLACE

### M75 — ROLLBACK line (findings 11, 22)
<<<<<<< FIND
git revert --no-edit <first cycle-17 commit>..<last cycle-17 commit>. In Studio (Edit), delete ServerScriptService.Services.StealRules and StealService, then re-sync the 10 changed scripts (Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main, HudController) from the reverted mirror. No instance was created in Edit. No data step: every new write ran only on a Studio open-sea server (Memory store), and the switch stayed off.
=======
git revert --no-edit db19793..<last cycle-17 commit>. This reverts every cycle-17 commit after db19793. db19793 stays: it holds the cycle-16 STAGED v196 record and cycle 17 step 1. In Studio (Edit), delete ServerScriptService.Services.StealRules and ServerScriptService.Services.StealService, then re-sync the 10 changed scripts (Balance, Content, ShipRegistry, BoardingService, PlayerData, CargoService, BankService, HullService, Main, HudController) from the reverted mirror. No other instance (part, remote, tag or attribute) was created or destroyed in Edit. There is no data step: PlayerSchema is unchanged, every new saved write went to an existing v2 field, those writes ran only on a Studio open-sea server (Memory store), and the switch stayed off. If Aiden has answered or annotated any waiting_on_aiden entry since db19793, restore his state.json entries after the revert; a rollback never removes one. v196 is the cycle-17 stage's rollback target (v196's own rollback is v185).
>>>>>>> REPLACE

### M76 — Steal walkthrough Setup: PeekStore takes the UserId (finding 26)
<<<<<<< FIND
- Its DevHooks calls are Respawn, SpawnRival, Steal, SaveNow and PeekStore, each with the player name first. The apron moves are Server-datamodel writes. Every other action is navigation, keys or buttons.
=======
- Its DevHooks calls are Respawn, SpawnRival, Steal and SaveNow, each with the player name first, and PeekStore with the UserId (`DH("PeekStore", <UserId>)`, as in the proof). The apron moves are Server-datamodel writes. Every other action is navigation, keys or buttons.
>>>>>>> REPLACE

### M77 — Steal walkthrough step 4: a pier point clear of the gangplank (finding 19)
<<<<<<< FIND
4. character_navigation onto Pier1 at (-10, 7.5, 110), then across
=======
4. character_navigation onto the pier (Workspace.Map.HarborCove.Pier, "Pier1") near (-2, 7.5, 106), then across
>>>>>>> REPLACE

### M78 — M5g live script L0: the M5c2 precondition (finding 9)
<<<<<<< FIND
- **L0 Preconditions:**
  - M5b2 is staged.
=======
- **L0 Preconditions:**
  - M5b2 is staged.
  - [cycle 17] M5c2 (the PvP respawn grace) has passed the quality gate and is staged. M5c1 alone never opens this gate.
>>>>>>> REPLACE

### M79 — L14 precondition (finding 9)
<<<<<<< FIND
B may still be Protected; the grab ends that.
=======
B may still be Protected; the grab ends that. M5c2 has passed the quality gate (L0).
>>>>>>> REPLACE

### M80 — L14 grab PASS: whose screen, and the pair lock (finding 12)
<<<<<<< FIND
- PASS: B carries the chest. A sees "A chest was taken from your ship 🧰". A's ship can show no "Grab" for 5 min.
=======
- PASS: B carries the chest, and A sees "A chest was taken from your ship 🧰".
      - On B's screen, A's ship shows no "🧰 Grab" for 5 min (the shield).
      - After the shield, B's screen shows "🧰 Grab" again, but B's hold does nothing until 15 min after the grab (the pair lock, Steal.RepeatVictimLockSeconds 900). Record that as expected, not as a FAIL.
>>>>>>> REPLACE

### M81 — L14 bank: after the pair lock (finding 12)
<<<<<<< FIND
  - **The bank:** after the shield ends, B grabs another chest and banks it at home.
=======
  - **The bank:** at least 15 min after the first grab (the pair lock), B grabs another chest from A and banks it at home. A third account, C, has no pair lock on A, so C can do this step as soon as the 5-min shield ends.
>>>>>>> REPLACE

### M82 — Risk Areas, PvP harassment: shooter mitigation (finding 3)
<<<<<<< FIND
    - safe water is grown by 40, and every berth is more than 40 studs inside it;
=======
    - safe water is grown by 40, and every berth is more than 40 studs inside it;
    - a ship inside the grown zone neither deals nor takes a player hit (r2), so a camper parked in the 40-stud band cannot fire out;
    - the shield is keyed by the owner, so a sink does not reopen a robbed owner (r2);
>>>>>>> REPLACE

### M83 — Risk Areas, PvP harassment: the residual and the live gate (finding 9)
<<<<<<< FIND
  - Residual: there is no respawn grace yet. A camper can sink an unprotected ship again as it leaves the zone. A grace (`Steal.RespawnGraceSeconds`) is required in M5c2, before M5g.
=======
  - Residual: there is no respawn grace yet. A camper outside the band can sink an unprotected ship again as it leaves the zone. A grace (`Steal.RespawnGraceSeconds`) is required in M5c2. The M5g live gate opens only after M5c2 passes the quality gate (L0; #35).
>>>>>>> REPLACE

### M84 — Risk Areas: the prompt-presence wording, and the client-reported position (findings 8, 33)
<<<<<<< FIND
- **LOW [cycle 17]: the StealPrompt's presence tells every client that a ship can be robbed right now.** That is the gameplay cue. Who was robbed and who is new stay server-side.
=======
- **LOW [cycle 17]: the StealPrompt's presence tells every client that a ship can be robbed right now,** and its absence on a laden ship outside safe water hints that the ship is shielded or Protected. That is the gameplay cue. The reason, the deadline and who is new are never sent. Accepted.
- **LOW [cycle 17 r2]: the character's position is client-reported.**
  - Standing, reach, the ray and the stow-side aboard test all read it, as every M4 carry does.
  - An exploiter could teleport onto a victim's deck, hold and grab, then teleport home and stow at once. That collapses the carry window, which is the victim's only counterplay.
  - The 250-stud stow anchor bounds it, and value is conserved (no dupe).
  - Accepted while dark. M5c2 adds a stow travel-time floor for stolen chests before M5g.
>>>>>>> REPLACE

### M85 — Risk Areas, rage budget (findings 3, 4, 5)
<<<<<<< FIND
  - only unbanked, non-personal cargo can be taken, one chest at a time, only at sea, outside safe water grown by 40, and never from a Protected ship;
  - protection ends only on your own grab or after 3 open-sea banks. A Protected shooter's hit does nothing and protection stays, and a Protected target takes no player hit;
  - a 25% salvage share, a 5-min shield from the first grab, and a 15-min lock on the same thief and victim;
=======
  - only unbanked, non-personal cargo can be taken, one chest at a time, only at sea, outside safe water grown by 40 (the thief's own ship too), and never from a Protected ship;
  - protection ends only on your own grab or after 3 open-sea banks. A Protected shooter's hit does nothing and protection stays, and a Protected target takes no player hit. A ship inside safe water grown by 40 neither deals nor takes a player hit;
  - a 25% salvage share, a 5-min shield per owner from the first grab (a sink or a respawn keeps it), and a 15-min lock on the same thief and victim;
>>>>>>> REPLACE

### M86 — WAITING ON AIDEN: the step-8 annotations (findings 3, 9, 21)
<<<<<<< FIND
At step 8 the Game Master annotates two existing entries, and never removes one:
- #7: from M5g, cannon hits also damage other players' ships at sea (ships only). It must be answered before the M5g live_publish.
- #6: still not needed. The grab is a hold prompt, and the M5c2 splash is cargo-only.
=======
At step 8 the Game Master annotates three existing entries, and never removes one:
- #7: from M5g, cannon hits also damage other players' ships at sea (ships only). They never land inside safe water grown by 40 (neither ship may be in it), never land on a Protected ship and never come from a Protected shooter. It must be answered before the M5g live_publish.
- #6: still not needed. The grab is a hold prompt, and the M5c2 splash is cargo-only.
- #35 (the M5g live script): L14 (steal) is added. The M5g live gate also needs M5c2 (the PvP respawn grace) to have passed the quality gate; M5c1 alone never opens it.
>>>>>>> REPLACE

### M87 — Sources: cycle 17 (finding 30)
<<<<<<< FIND
- Cycle 16 (M5b2 Party facts, 2026-10-06):
=======
- Cycle 17 (TYPE B re-check, 2026-10-07):
  - [Cargo Pirates (BETA)](https://www.roblox.com/games/2992586197) (the game page; r2 re-found it with a web search for "Cargo Pirates [BETA] roblox game", 2026-10-07)
  - the round-1 re-check's web search (2026-10-07; its query was not recorded)
- Cycle 16 (M5b2 Party facts, 2026-10-06):
>>>>>>> REPLACE

### M88 — Files read: cycle 17 (finding 30)
<<<<<<< FIND
Files read (cycle 16):
=======
Files read (cycle 17):
- Round 1:
  - gamemaster\architecture.md: changelog 16, Scripts Detail (CargoService, BankService, HullService, ShipRegistry), Data Flow, Steal rules, Config, Script Modifications "Cycle 16", Build Order M5b2, PLAY-TEST WALKTHROUGH (the M5g live script), Risk Areas and WAITING ON AIDEN;
  - gamemaster\src-mirror\ (mirror 16a): CargoService, BankService, HullService, ShipRegistry, BoardingService, PlayerData, Main, HudController, Balance, Content and PlayerSchema, through the four surveys (Studio facts marked "survey read");
  - gamemaster\state.json: stats.last_stage, next_planned and waiting_on_aiden.
- Round 2:
  - C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\8f989eb9-4744-44a1-b0f1-c4c2a555b19c\scratchpad\c17design\architecture.patched.md: changelog 17, Scripts Detail CargoService and BankService, Data Flow, Steal rules, Script Modifications "Cycle 17", Build Order M5c, the Steal walkthrough, the M5g live script, Risk Areas, WAITING ON AIDEN and Sources;
  - gamemaster\src-mirror\:
    - HudController (the `_cargo` literal, onDataState);
    - CargoService (watchCarrier, placeOnDeath);
    - BoardingService (boardTo, onReturnRequest: it refuses while Carrying);
    - Main (PeekStore forwarding);
    - Balance (Cannon.LoadSeconds, Landing.AshoreHoldSeconds, Boarding.Return*);
    - grep for inSafeZone;
  - scripts\AgentControl.luau (teleport, resetCharacter) and scripts\Uninstall.luau;
  - gamemaster\state.json: stats.last_stage;
  - gamemaster\reports\cycle-017\.
Files read (cycle 16):
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
I have no Studio or shell access. For the Studio facts (findings 2, 19, 20 and 32) and the git facts (findings 11, 20 and 22), I relied on the verifiers' quoted reads and checked everything else against the files.

1. FOLD (M44). Mirror :466 and :637 both contain `treasureRowDone = false,`, so I replaced the bullet with the unique two-line anchor.
2. FOLD (M23). Measured +196 / +118. The r2 patches add no top-level local to either module.
3. FOLD (M25, M27, M36-M38, M43, M56-M57, M3, M6, M18, M82, M85). CannonService.luau:100 refuses only the raw zone, so the camper vector is real. The check is HitFacts.shooterInZone, read from the firing ship's HullRoot. The P1 and P3 verdicts are unchanged, because the own ship sits at x -25, outside the grown zone in both apron positions.
4. FOLD (M24, M26, M32, M33, M40, M55, M54, M15, M17, M2, M71). The thief must have a ship and it must be outside the grown zone. Every TH drill and call S already put the own ship at Berth 3 with the apron away. M5d re-checks this for crews.
5. FOLD (M30, M31, M34, M35, M39, M41, M42, M43, M5, M20, M16). The shield is keyed by owner and swept on Heartbeat. As a consequence, V7 and V9 now need "ShieldEnd own" first, because V6's shield follows your UserId (M63, M64).
6. FOLD (M29). canGrab now also tests `IsDescendantOf(ship)`. That is releasePart's own refusal, so the endProtection-before-grab invariant is now exact.
7. FOLD (M28, M22). letGoInClear wraps releaseStolen in pcall at all three clear sites. CargoService headroom is now about +99.
8. Split decision:
   - FOLD the rewording (M4, M19, M59, M84, M73).
   - REJECT the optional hardening for M5c1. It changes stowSlot, which the Harbor-parity contract keeps byte-identical. It adds a Balance row. Its distance model (pickupPos to the current hull, both ships movable) is unproven. The slice is dark, value is conserved, and M4 has the same exposure.
   - Deferred to M5c2 as a next_planned amendment (M72).
9. FOLD (M78, M79, M83, M72, M74, M86). The M5g live gate requires M5c2 (the respawn grace) to have passed the quality gate.
10. FOLD (M51). The helper install goes after D0 and before session H. The uninstall happens at step 8. AgentControl.teleport's +3 offset is confirmed in scripts/AgentControl.luau:128.
11. FOLD (M75), merged with finding 22. `A..B` excludes A, so the range is anchored at db19793. Other fixes: the "no instance" contradiction is gone, and the waiting_on_aiden clause is restored.
12. FOLD (M80, M81). The pair lock (900 s) outlasts the shield (300 s). The read is now from B's screen, and a third account C is an alternative.
13. FOLD (M65, M66, M62). Each now has a teleport to the seat point and a 1.5 s load wait (Balance Cannon.LoadSeconds 1, confirmed in the mirror).
14. FOLD (M50, M51). Face runs before every BankPrompt hold and cannon force-hold, and the render gate is re-run for every hold and every Prompt read (VOID, never a FAIL).
15. FOLD (M67, M68, M70). promptAllows hides the group members that do not win, so the cannonS1 and cannonP1 reads are exact. The BailPrompt ActionText is "Bail water" (document line 13743).
16. FOLD (M46-M48). GD and GP are now exact JSON. G points to cycle 15's seed by section, not by line number, because line numbers shift.
17. FOLD (M45). The tier is the second argument (Main forwards second and third to StealService.dev).
18. FOLD (M61). devRivalBank pays stolenFromUserId, which stampStolen re-stamped.
19. FOLD in part (M49, M77). "Pier1" is defined in this document as HarborCove.Pier (World Layout, M5 berths), so the name itself was not wrong. The gangplank overlap is real, so the point moves to (-2, 7.5, 106) on PierSection01.Deck.
20. FOLD (M52, M53). D0 names its chunk. 0b is pinned to e5d5ed2, on the verifier's git read.
21. FOLD (M74, M86, M73). The #7 annotation and the decisions list now carry the shooter rules (Protected, and the r2 zone rule).
22. FOLD (M75), merged with finding 11.
23. FOLD (M8-M11). CargoService Scripts Detail is annotated: Requires, the stolen fields, pickupPos, and clear.
24. FOLD (M12-M14). BankService Scripts Detail is annotated: Requires, the writes, the exports, and credit superseded.
25. FOLD (M21). RivalLetGo lets go; it never banks.
26. FOLD (M76). Main forwards PeekStore with its first argument as the UserId (Main.server.luau:528-529).
27. FOLD (M7).
28. FOLD (M58).
29. FOLD (M1). The text matches state.json stats.last_stage.
30. FOLD (M87, M88). The URL was recovered by a web search: https://www.roblox.com/games/2992586197. The round-1 query was not recorded, and the source list says so.
31. FOLD (M60), with one change: the size floor is StealService > 15 KB, not 20 KB, because StyLua reflow makes 20 KB a risk of a false FAIL. Test 5 says "every ScreenGui as mirror 16a" rather than naming three ScreenGuis I could not verify.
32. FOLD (M69, M70). AshorePrompt holds 0.3 s, so a 0.6 s hold is needed.
33. FOLD (M43, M84).
- Extra check (no finding): Ship_ReturnRequest cannot teleport a carrier home. boardTo refuses while Carrying (BoardingService.luau:254), so no change is needed.
- PlayerSchema stays byte-identical, and the slice stays dark. No r2 change touches a saved field or a live path.

=== WAITING ON AIDEN ===
- None new: nothing is priced, sold, random-for-money, tradeable or spent, and PlayerSchema is unchanged.
- For the Game Master at step 8, these are annotations to existing entries; never remove one:
  - #7: the shooter rules, Protected and r2's safe-water rule (M74);
  - #6: unchanged;
  - #35: L14 is added. The M5g live gate needs M5c2 (the PvP respawn grace) to have passed the quality gate first (M74, M86).

Sources:
- [Cargo Pirates (BETA)](https://www.roblox.com/games/2992586197)

PATCHES COMPLETE