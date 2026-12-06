--!strict
--[[
	RateLimiter
	===========
	Per-player, per-remote minimum gaps (Config.Meta.Remote.Gaps) plus the META
	GUARD every hub remote handler runs first:
	  1. RateLimiter.Allow(player, name)
	  2. the player is still in Players
	  3. the profile is loaded           (else Meta_Result Error "notloaded")
	  4. not in a match                  (else Meta_Result Error "inmatch")
	Main injects the profile, match and error hooks so this module requires
	nothing but Config. Handlers fail silently on type and range errors.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local GAPS = Config.Meta.Remote.Gaps

export type GuardHooks = {
	IsLoaded: (Player) -> boolean,
	InMatch: (Player) -> boolean,
	Error: (Player, string) -> (),
}

local RateLimiter = {}

local lastCall: { [Player]: { [string]: number } } = {}
local hooks: GuardHooks? = nil

function RateLimiter.Allow(player: Player, key: string): boolean
	local now = os.clock()
	local perPlayer = lastCall[player]
	if not perPlayer then
		perPlayer = {}
		lastCall[player] = perPlayer
	end
	local gap = GAPS[key] or GAPS.Default
	local last = perPlayer[key]
	if last and now - last < gap then
		return false
	end
	perPlayer[key] = now
	return true
end

function RateLimiter.Clear(player: any)
	lastCall[player] = nil
end

function RateLimiter.SetGuardHooks(h: GuardHooks)
	hooks = h
end

--[[
	The META GUARD. needsLoaded / needsHub select steps 3 and 4. Returns true
	when the handler may continue.
]]
function RateLimiter.Guard(
	player: Player,
	key: string,
	needsLoaded: boolean,
	needsHub: boolean
): boolean
	if not RateLimiter.Allow(player, key) then
		return false
	end
	if player.Parent ~= Players then
		return false
	end
	local h = hooks
	if not h then
		return false
	end
	if needsLoaded and not h.IsLoaded(player) then
		h.Error(player, "notloaded")
		return false
	end
	if needsHub and h.InMatch(player) then
		h.Error(player, "inmatch")
		return false
	end
	return true
end

-- A string id from the client: a string of 1..maxLength characters.
function RateLimiter.IsId(value: unknown, maxLength: number?): boolean
	return type(value) == "string"
		and #value > 0
		and #value <= (maxLength or Config.Meta.Remote.IdMaxLength)
end

return RateLimiter
