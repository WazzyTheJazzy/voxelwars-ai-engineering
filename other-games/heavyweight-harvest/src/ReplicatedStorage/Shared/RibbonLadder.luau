--!strict
-- RibbonLadder: the personal-best ribbon ladder's maths (architecture-v2 A5, B2). Pure: it reads
-- Content.Ribbons and Balance.Ribbons, keeps no state and touches no Instance, so the server's grant and
-- every client view agree.
--
-- The rungs are the Content.Ribbons rows with rung = true, in ladder order: ordinals 1..n (Green 100,
-- Red 250, Blue 500, Purple 1,000, Gold 2,000). Past the last rung the last ribbon repeats every
-- Ribbons.GoldRepeatLbs: ordinal n + k is Gold at 2,000 + k x 1,000. White (the rung = false row) is the
-- tier below the first rung; it is ordinal 0 and never pays. A rung's first-time bonus is its lbs x
-- Ribbons.CoinsPerRungLb, whole. GardenService pays each rung once, on the harvest that first crosses
-- it, inside the same update as the record, so a rung at or below records.heaviestLbs never pays again.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)

export type Rung = {
	ordinal: number, -- 0 White, 1..n the base rungs, n + k the k-th repeat
	lbs: number,
	ribbonId: string, -- a Content.Ribbons id
	bonus: number, -- whole coins, paid once
}

local Tuning = Balance.Ribbons

local RibbonLadder = {}

-- A rung's first-time bonus in whole coins.
function RibbonLadder.bonusFor(lbs: number): number
	return math.floor(lbs * Tuning.CoinsPerRungLb)
end

local function newRung(ordinal: number, lbs: number, ribbonId: string, bonus: number): Rung
	return table.freeze({ ordinal = ordinal, lbs = lbs, ribbonId = ribbonId, bonus = bonus })
end

local _base: { Rung } = {}
local _white: Rung? = nil
for _, ribbon in Content.Ribbons do
	if ribbon.rung then
		local previous = _base[#_base]
		assert(
			ribbon.lbs % 1 == 0
				and ribbon.lbs > 0
				and (previous == nil or ribbon.lbs > previous.lbs),
			"RibbonLadder: rung " .. ribbon.id .. " needs whole lbs above the previous rung"
		)
		table.insert(
			_base,
			newRung(#_base + 1, ribbon.lbs, ribbon.id, RibbonLadder.bonusFor(ribbon.lbs))
		)
	elseif _white == nil then
		_white = newRung(0, ribbon.lbs, ribbon.id, 0)
	end
end
assert(_white ~= nil and #_base > 0, "RibbonLadder: Content.Ribbons needs a White row and a rung")
assert(
	Tuning.GoldRepeatLbs % 1 == 0 and Tuning.GoldRepeatLbs > 0,
	"RibbonLadder: Ribbons.GoldRepeatLbs must be a whole number above 0"
)

local WHITE: Rung = _white :: Rung
local LAST: Rung = _base[#_base]
local BASE_COUNT = #_base

local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

-- The rung of an ordinal: 1..n are the base rungs, n + k the k-th repeat of the last ribbon. nil for
-- anything that is not a whole ordinal of 1 or more.
function RibbonLadder.rungAt(ordinal: number): Rung?
	if not isFinite(ordinal) or ordinal % 1 ~= 0 or ordinal < 1 then
		return nil
	end
	local base = _base[ordinal]
	if base then
		return base
	end
	local lbs = LAST.lbs + (ordinal - BASE_COUNT) * Tuning.GoldRepeatLbs
	return newRung(ordinal, lbs, LAST.ribbonId, RibbonLadder.bonusFor(lbs))
end

-- The repeat k of the last ribbon (k >= 1).
local function repeatRung(k: number): Rung
	return RibbonLadder.rungAt(BASE_COUNT + k) :: Rung
end

-- The highest rung reached at lbs; White below the first rung.
function RibbonLadder.tierFor(lbs: number): Rung
	if not isFinite(lbs) then
		return WHITE
	end
	if lbs >= LAST.lbs then
		local k = math.floor((lbs - LAST.lbs) / Tuning.GoldRepeatLbs)
		return if k >= 1 then repeatRung(k) else LAST
	end
	for index = BASE_COUNT, 1, -1 do
		local rung = _base[index]
		if lbs >= rung.lbs then
			return rung
		end
	end
	return WHITE
end

-- The lowest rung above lbs (there is always one: the last ribbon repeats).
function RibbonLadder.nextAbove(lbs: number): Rung
	if not isFinite(lbs) then
		return _base[1]
	end
	for _, rung in _base do
		if rung.lbs > lbs then
			return rung
		end
	end
	return repeatRung(math.floor((lbs - LAST.lbs) / Tuning.GoldRepeatLbs) + 1)
end

-- Every rung with previous < rung.lbs <= current, ascending, at most Ribbons.MaxRungsPerHarvest. The
-- repeat walk starts at the first repeat above previous, so it never iterates over rungs already passed.
function RibbonLadder.crossed(previous: number, current: number): { Rung }
	local crossed: { Rung } = {}
	if not (isFinite(previous) and isFinite(current)) or current <= previous then
		return crossed
	end
	local limit = Tuning.MaxRungsPerHarvest
	for _, rung in _base do
		if rung.lbs > previous and rung.lbs <= current then
			if #crossed >= limit then
				return crossed
			end
			table.insert(crossed, rung)
		end
	end
	local k = math.max(1, math.floor((previous - LAST.lbs) / Tuning.GoldRepeatLbs) + 1)
	while #crossed < limit do
		local rung = repeatRung(k)
		if rung.lbs > current then
			break
		end
		table.insert(crossed, rung)
		k += 1
	end
	return crossed
end

return table.freeze(RibbonLadder)
