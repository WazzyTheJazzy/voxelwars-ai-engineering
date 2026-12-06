--!strict
-- StealRules [cycle 17, M5c1]: the pure steal and combat rules (architecture "Steal rules"). No
-- service, instance or clock: callers pass every fact and every Balance number, so the drills test
-- each row on a clone in Edit. StealService, CargoService and BankService use it.
-- [cycle 18, M5c2] splashMiss (one splash candidate: zone, immunity, range, cone) and stowTravelOk (the stolen
-- stow's travel-time floor); hitAllowed also refuses a graced target (targetGraced).
-- [cycle 19, M5d1] grabRefusal gains crewhop (the crew-hop lock) and crew (the M5d1 interim: a crew member who is
-- not its captain cannot grab until M5d2); ownShip now also covers the thief's crew.

local OPEN_SEA_MODE = "OpenSea"
local FULL_PERCENT = 100
local PERCENT_SQUARED = 10000
local MIN_FLAT = 0.001 -- [cycle 18] studs: a flat vector shorter than this has no direction

export type GrabFacts = {
	mode: string,
	character: boolean, -- alive and not seated
	carrying: boolean,
	ownShip: boolean, -- the target is the thief's own ship, [cycle 19] his crew's ship or a crewmate's laid-up ship
	crewHop: boolean?, -- [cycle 19] a crew-hop lock pairs the thief with the ship's owner key (nil = no)
	crewMember: boolean?, -- [cycle 19, M5d1 interim] the thief serves in a crew he does not captain (nil = no)
	sinking: boolean,
	bankBusy: boolean,
	protected: boolean, -- the target ship is Protected
	now: number, -- workspace:GetServerTimeNow()
	shieldUntil: number,
	pairLocked: boolean,
	targetInZone: boolean, -- target HullRoot inside a SafeZone grown by Steal.SafeZoneMarginStuds
	thiefInZone: boolean,
	thiefShipInZone: boolean, -- [r2, r3] the thief has no ship, it is Sinking, or its HullRoot is inside the grown SafeZone
	standing: boolean, -- standing on the target deck right now (no grace)
	inReach: boolean,
	rayClear: boolean,
	holdOk: boolean,
	writable: boolean, -- the thief's session can record the end of protection
	hasStealable: boolean, -- a grabbable non-personal chest on the target rack
}

export type HitFacts = {
	mode: string,
	targetInZone: boolean,
	shooterInZone: boolean, -- [r2] the firing ship's HullRoot is inside the grown SafeZone
	shooterProtected: boolean,
	targetProtected: boolean,
	targetGraced: boolean?, -- [cycle 18] the target's owner is in his respawn grace (nil = no)
}

export type ShipFacts = {
	sinking: boolean,
	bankBusy: boolean,
	protected: boolean,
	now: number,
	shieldUntil: number,
	inZone: boolean,
	hasStealable: boolean,
}

-- [cycle 18, M5c2] One splash candidate, all from the server's copies.
export type SplashTarget = {
	callerPos: Vector3, -- the caller's HumanoidRootPart (or its lead point)
	callerLook: Vector3, -- that root's LookVector (the remote carries nothing)
	targetPos: Vector3, -- the carrier's root (a real carrier, or the Studio RivalCarrier), or its lead point
	targetInZone: boolean, -- the carrier's root is inside a SafeZone grown by Steal.SafeZoneMarginStuds
	sinceGrab: number, -- os.clock() - the chest's grabbedAt
}

export type BankItem = { value: number, stolenFromUserId: number?, payoutPercent: number? }
export type Salvage = { userId: number, amount: number }
export type BankSplit = {
	ownCount: number,
	ownPayout: number,
	stolenCount: number,
	stolenPayout: number,
	robberies: number,
	salvage: { Salvage },
}

local StealRules = {}

-- Until M5f every real player is tier 0: no saved field and no derivation (M5 needs no v3).
function StealRules.tierOf(_player: unknown): number
	return 0
end

-- The payout percent stamped at the grab: low when the victim's tier is gap or more below the thief's.
function StealRules.payoutPercent(
	thiefTier: number,
	victimTier: number,
	gap: number,
	lowPercent: number
): number
	if victimTier <= thiefTier - gap then
		return lowPercent
	end
	return FULL_PERCENT
end

-- The victim's salvage: value x salvagePercent%, floored.
function StealRules.salvageOf(value: number, salvagePercent: number): number
	return (value * salvagePercent) // FULL_PERCENT
end

-- The thief's bank of one stolen chest: value x (100 - salvagePercent)% x payoutPercent%, floored.
function StealRules.thiefPayout(
	value: number,
	payoutPercent: number,
	salvagePercent: number
): number
	return (value * (FULL_PERCENT - salvagePercent) * payoutPercent) // PERCENT_SQUARED
end

-- Stolen for this banker: it has a victim, and the victim is someone else (crew from M5d).
function StealRules.isStolen(item: BankItem, bankerUserId: number): boolean
	return item.stolenFromUserId ~= nil and item.stolenFromUserId ~= bankerUserId
end

-- One bank's split: own chests pay their value; stolen chests pay the thief's share, count as
-- robberies, and owe each victim a salvage. A rack with no stolen chest gives the M4 numbers.
function StealRules.bankSplit(
	items: { BankItem },
	bankerUserId: number,
	salvagePercent: number
): BankSplit
	local split: BankSplit = {
		ownCount = 0,
		ownPayout = 0,
		stolenCount = 0,
		stolenPayout = 0,
		robberies = 0,
		salvage = {},
	}
	for _, item in items do
		local victim = item.stolenFromUserId
		if victim ~= nil and victim ~= bankerUserId then
			split.stolenCount += 1
			split.robberies += 1
			split.stolenPayout += StealRules.thiefPayout(
				item.value,
				item.payoutPercent or FULL_PERCENT,
				salvagePercent
			)
			table.insert(
				split.salvage,
				{ userId = victim, amount = StealRules.salvageOf(item.value, salvagePercent) }
			)
		else
			split.ownCount += 1
			split.ownPayout += item.value
		end
	end
	return split
end

-- Protected, failing closed: a session that cannot write, or protected voyages left.
function StealRules.isProtected(ready: boolean, protectedVoyagesLeft: number): boolean
	return not ready or protectedVoyagesLeft > 0
end

-- The StealPrompt exists only while this holds.
function StealRules.shipOpen(f: ShipFacts): boolean
	return not f.sinking
		and not f.bankBusy
		and not f.protected
		and f.now >= f.shieldUntil
		and not f.inZone
		and f.hasStealable
end

-- The grab's refusal reason (the first match), or nil when the grab may go.
function StealRules.grabRefusal(f: GrabFacts): string?
	if f.mode ~= OPEN_SEA_MODE then
		return "mode"
	elseif not f.character then
		return "character"
	elseif f.carrying then
		return "carrying"
	elseif f.ownShip then
		return "own"
	elseif f.crewHop == true then
		return "crewhop" -- [cycle 19]
	elseif f.crewMember == true then
		return "crew" -- [cycle 19, M5d1] until M5d2 answers a member's carry by the crew ship
	elseif f.sinking then
		return "sinking"
	elseif f.bankBusy then
		return "banking"
	elseif f.protected then
		return "protected"
	elseif f.now < f.shieldUntil then
		return "shield"
	elseif f.pairLocked then
		return "pairlock"
	elseif f.targetInZone or f.thiefInZone or f.thiefShipInZone then
		return "safezone"
	elseif not f.standing then
		return "standing"
	elseif not f.inReach then
		return "reach"
	elseif not f.rayClear then
		return "ray"
	elseif not f.holdOk then
		return "hold"
	elseif not f.writable then
		return "notsaving"
	elseif not f.hasStealable then
		return "nothing"
	end
	return nil
end

-- The server's hold check: began at least fraction x holdSeconds ago, is not stale, and did not
-- end early (a HoldEnded may arrive before or after Triggered).
function StealRules.holdOk(
	beganAt: number,
	endedAt: number?,
	now: number,
	holdSeconds: number,
	fraction: number,
	graceSeconds: number
): boolean
	local needed = holdSeconds * fraction
	local elapsed = now - beganAt
	if elapsed < needed or elapsed > holdSeconds + graceSeconds then
		return false
	end
	return endedAt == nil or endedAt - beganAt >= needed
end

-- Rules 2-3 for a player's ball on a player ship.
function StealRules.hitAllowed(f: HitFacts): boolean
	return f.mode == OPEN_SEA_MODE
		and not f.targetInZone
		and not f.shooterInZone
		and not f.shooterProtected
		and not f.targetProtected
		and not f.targetGraced -- [cycle 18]
end

-- [cycle 18, M5c2] One splash candidate: nil when the splash lands on it, else the first miss: "zone" (the
-- carrier is in safe water), "immune" (grabbed less than immunitySeconds ago), "range" (flat distance over
-- range) or "cone" (coneDeg is the FULL angle, half each side of the caller's flat facing). Flat (X, Z)
-- vectors throughout; a target closer than MIN_FLAT is in the cone (facing unread); otherwise a NaN position or facing always misses.
function StealRules.splashMiss(
	t: SplashTarget,
	range: number,
	coneDeg: number,
	immunitySeconds: number
): string?
	if t.targetInZone then
		return "zone"
	elseif t.sinceGrab < immunitySeconds then
		return "immune"
	end
	local offset = Vector3.new(t.targetPos.X - t.callerPos.X, 0, t.targetPos.Z - t.callerPos.Z)
	local distance = offset.Magnitude
	if distance ~= distance or distance > range then
		return "range" -- a NaN position never splashes
	elseif distance < MIN_FLAT then
		return nil
	end
	local look = Vector3.new(t.callerLook.X, 0, t.callerLook.Z)
	if look.Magnitude < MIN_FLAT then
		return "cone"
	end
	local inCone = look.Unit:Dot(offset.Unit) >= math.cos(math.rad(coneDeg / 2))
	if not inCone then
		return "cone" -- a NaN facing fails closed too
	end
	return nil
end

-- [cycle 18, M5c2] The stolen stow's travel-time floor: a body moves at most maxSpeed studs a second (the
-- top sail speed plus a carrier's walk on that deck), so a stow distance studs from the grab point needs
-- elapsed x maxSpeed >= distance - slack. slack covers where the thief stood on each deck.
function StealRules.stowTravelOk(
	distance: number,
	elapsed: number,
	slack: number,
	maxSpeed: number
): boolean
	return elapsed * maxSpeed >= distance - slack
end

return table.freeze(StealRules)
