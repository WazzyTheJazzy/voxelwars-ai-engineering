--!strict
-- RateLimiter: the first call of every remote handler and every ProximityPrompt trigger.
-- Keyed by remote or prompt name; the minimum gap comes from Balance.RemoteCooldowns
-- (Default when the key has no row). Main calls clear(player) on PlayerRemoving.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

local RateLimiter = {}

local _lastCall: { [Player]: { [string]: number } } = {}

function RateLimiter.allow(player: Player, key: string): boolean
	if player.Parent == nil then
		return false -- a late event from a player who already left must not recreate their entry
	end
	local now = os.clock()
	local perPlayer = _lastCall[player]
	if not perPlayer then
		perPlayer = {}
		_lastCall[player] = perPlayer
	end
	local minGap = Balance.RemoteCooldowns[key] or Balance.RemoteCooldowns.Default
	local last = perPlayer[key]
	if last and now - last < minGap then
		return false
	end
	perPlayer[key] = now
	return true
end

function RateLimiter.clear(player: Player)
	_lastCall[player] = nil
end

return table.freeze(RateLimiter)
