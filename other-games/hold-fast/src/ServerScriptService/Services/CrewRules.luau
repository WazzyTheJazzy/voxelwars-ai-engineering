--!strict
-- CrewRules [cycle 19, M5d1]: the pure crew rules (architecture "Crews"). No service, instance or clock:
-- callers pass every fact and every Balance number, so the drills test each row on a clone in Edit.
-- CrewService and BankService use it.

export type CommandFacts = {
	verb: string, -- a CrewRules.Verb value; anything else is refused
	live: boolean, -- an open-sea server (crews exist only there)
	inCrew: boolean, -- the player captains or serves in a crew
	isOwner: boolean, -- ShipRegistry.getOwner(ship) == player
	isCrewShip: boolean, -- the ship is the player's crew ship
	isCaptain: boolean, -- the player captains that crew
}

export type JoinFacts = {
	live: boolean,
	synthetic: boolean, -- a Studio synthetic joiner: no ship, character, seat or profile facts
	captainIsJoiner: boolean,
	joinerInCrew: boolean,
	captainIsMember: boolean, -- the captain serves in another crew
	captainGraduated: boolean,
	joinerGraduated: boolean,
	captainShipOk: boolean, -- the crew ship exists and is not Sinking
	crewSize: number, -- the captain plus members now (1 for a new crew)
	maxSize: number,
	hopLocked: boolean, -- the joiner and the captain or a member left one crew within Crew.LeaveGrabLockSeconds
	joinerWritable: boolean,
	carrying: boolean,
	seated: boolean, -- SeatPart, AtHelm or AtCannon
	ownShipLaidUp: boolean, -- own ship present, not Sinking, anchored, HullRoot inside a SafeZone
	ownRackEmpty: boolean, -- own ship's CargoCount is 0
}

local VERBS: { [string]: string } = {
	Helm = "Helm", -- HelmService: HelmPrompt, the seat re-claim
	Cannon = "Cannon", -- CannonService: CannonPrompt, Cannon_Command; SeatStation's re-claim
	Stow = "Stow", -- CargoService: stowSlot, placeOnDeath, onDrop
	Repair = "Repair", -- HullService: RepairPrompt, BailPrompt
	Ashore = "Ashore", -- BoardingService: AshorePrompt
	Bank = "Bank", -- BankService: BankPrompt (the captain alone)
}

local CrewRules = {}

-- The closed verb set every crew call site names (Script Modifications "Cycle 19", the site table).
CrewRules.Verb = table.freeze(VERBS)

function CrewRules.isVerb(verb: string): boolean
	return VERBS[verb] == verb
end

-- May the player use this verb on this ship? Off the open sea, or with no crew, it is the owner test every call
-- site used before (getOwner(ship) == player), for every known verb. In a crew only the crew ship counts, and
-- Bank is the captain's. An unknown verb is always refused.
function CrewRules.canCommand(f: CommandFacts): boolean
	if not CrewRules.isVerb(f.verb) then
		return false
	end
	if not f.live or not f.inCrew then
		return f.isOwner
	end
	if not f.isCrewShip then
		return false -- a member's own laid-up ship is not his to command while he serves
	end
	return f.verb ~= VERBS.Bank or f.isCaptain
end

-- The join's refusal reason (the first match), or nil when the join may go. A Studio synthetic joiner skips the
-- rows that need a Player.
function CrewRules.joinRefusal(f: JoinFacts): string?
	if not f.live then
		return "dark"
	elseif f.captainIsJoiner then
		return "self"
	elseif f.joinerInCrew then
		return "increw"
	elseif f.captainIsMember then
		return "captain"
	elseif not f.captainGraduated or not f.joinerGraduated then
		return "graduation"
	elseif not f.captainShipOk then
		return "captainship"
	elseif f.crewSize >= f.maxSize then
		return "full"
	elseif f.hopLocked then
		return "crewhop"
	elseif f.synthetic then
		return nil
	elseif not f.joinerWritable then
		return "notsaving"
	elseif f.carrying then
		return "carrying"
	elseif f.seated then
		return "seated"
	elseif not f.ownShipLaidUp then
		return "laidup"
	elseif not f.ownRackEmpty then
		return "cargo"
	end
	return nil
end

-- One crew bank: total split between the captain and paidMembers members. Each member gets
-- total // (paidMembers + 1); the captain gets the rest, so the parts sum to total exactly and the captain's
-- part is the largest by at most paidMembers. Whole numbers in, whole numbers out.
function CrewRules.bankShares(total: number, paidMembers: number): (number, number)
	local share = total // (paidMembers + 1)
	return share, total - share * paidMembers
end

-- The key of an unordered pair of keys (the crew-hop lock).
function CrewRules.pairKey(a: number, b: number): string
	return tostring(math.min(a, b)) .. ":" .. tostring(math.max(a, b))
end

return table.freeze(CrewRules)
