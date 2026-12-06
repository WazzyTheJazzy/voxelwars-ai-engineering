--!strict
-- RateLimiter: the first call of every remote handler and every ProximityPrompt trigger.
-- Keyed by remote or prompt name; the minimum gap comes from Balance.RemoteCooldowns
-- (Default when the key has no row). Each player and key has a token bucket that refills one call
-- per gap and holds at most Balance.RemoteBursts[key] calls (1 without a row, which is exactly a
-- plain minimum gap): remote events are reliable and ordered, so calls sent apart can arrive
-- together after a network stall, and a burst row lets them through. Main calls clear(player) on
-- PlayerRemoving.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

type Bucket = { tokens: number, at: number }

local RateLimiter = {}

local _buckets: { [Player]: { [string]: Bucket } } = {}

function RateLimiter.allow(player: Player, key: string): boolean
	if player.Parent == nil then
		return false -- a late event from a player who already left must not recreate their entry
	end
	local now = os.clock()
	local perPlayer = _buckets[player]
	if not perPlayer then
		perPlayer = {}
		_buckets[player] = perPlayer
	end
	local minGap = Balance.RemoteCooldowns[key] or Balance.RemoteCooldowns.Default
	local burst = Balance.RemoteBursts[key] or 1
	local bucket = perPlayer[key]
	if not bucket then
		perPlayer[key] = { tokens = burst - 1, at = now }
		return true
	end
	local tokens = if minGap > 0
		then math.min(burst, bucket.tokens + (now - bucket.at) / minGap)
		else burst
	bucket.at = now
	if tokens < 1 then
		bucket.tokens = tokens
		return false
	end
	bucket.tokens = tokens - 1
	return true
end

function RateLimiter.clear(player: Player)
	_buckets[player] = nil
end

return table.freeze(RateLimiter)
