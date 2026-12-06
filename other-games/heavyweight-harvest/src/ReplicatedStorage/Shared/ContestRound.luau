--!strict
-- ContestRound: the weigh-off's round maths (architecture-v2-drop2 B3.1). Pure: it reads Balance only,
-- keeps no state and touches no Instance, so the server and every client agree. The server takes the
-- bounds from os.time() (ContestService); clients never recompute them: they read ContestStartsAt
-- and ContestEndsAt against workspace:GetServerTimeNow() and use lanternsLit and rankFor.
--
-- Prizes (B3.5): place p (1..3) pays max(PlaceMinCoins[p], lbs // PrizeDivisors[p]); any other place
-- is a thank-you, max(ThanksMinCoins, lbs // ThanksDivisor). Always whole: the integer division
-- floors, so the grant's draft is reconcile-clean.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

-- One of the shown top three, as a client reads it from the Podium attributes (UserId 0 = a grower;
-- Lbs 0 = an empty place).
export type PodiumEntry = { lbs: number, userId: number }

local Tuning = Balance.Contest

local ContestRound = {}

-- The round that holds t: startsAt = ((t - offset) // length) * length + offset, endsAt = startsAt +
-- length (whole seconds when t, length and offset are whole).
function ContestRound.bounds(t: number, length: number, offset: number): (number, number)
	local startsAt = math.floor((t - offset) / length) * length + offset
	return startsAt, startsAt + length
end

-- The lanterns lit at now: all of them while a ceremony runs (now < ceremonyUntil); otherwise each
-- lantern k whose time has come, LanternAtShare[k] of the round, and lantern 1 never before
-- LanternOneDelaySeconds (it lights after the podium clears).
function ContestRound.lanternsLit(
	now: number,
	startsAt: number,
	endsAt: number,
	ceremonyUntil: number
): number
	local shares = Tuning.LanternAtShare
	if now < ceremonyUntil then
		return #shares
	end
	local elapsed = now - startsAt
	local length = endsAt - startsAt
	local lit = 0
	for k, share in shares do
		local litAt = share * length
		if k == 1 then
			litAt = math.max(litAt, Tuning.LanternOneDelaySeconds)
		end
		if elapsed >= litAt then
			lit += 1
		end
	end
	return lit
end

-- The coins of a weigh-off result: place 1..3 (a row in PrizeDivisors and PlaceMinCoins), or any
-- other place (0) for a thank-you. Whole.
function ContestRound.prizeFor(place: number, lbs: number): number
	local weight = math.max(0, math.floor(lbs))
	local divisor = Tuning.PrizeDivisors[place]
	local minimum = Tuning.PlaceMinCoins[place]
	if divisor ~= nil and minimum ~= nil then
		return math.max(minimum, math.floor(weight / divisor))
	end
	return math.max(Tuning.ThanksMinCoins, math.floor(weight / Tuning.ThanksDivisor))
end

-- The rank a pumpkin of lbs would take if weighed now (a client estimate for the ripe tag, A4): 1 +
-- the shown entries that are not the viewer's own and weigh at least as much (the earlier weigh keeps
-- the higher place). An empty place (lbs 0) never counts. 4 or more means outside the top three.
function ContestRound.rankFor(lbs: number, podium: { PodiumEntry }, selfUserId: number): number
	local rank = 1
	for _, entry in podium do
		if entry.userId ~= selfUserId and entry.lbs > 0 and entry.lbs >= lbs then
			rank += 1
		end
	end
	return rank
end

return table.freeze(ContestRound)
