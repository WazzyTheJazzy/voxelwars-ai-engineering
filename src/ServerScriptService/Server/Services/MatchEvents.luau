--!strict
--[[
	MatchEvents
	===========
	A tiny server-only event bus. Live code fires events (MatchStarted,
	MatchEnded, Damage, Death, Action, ChestOpened, GoldCollected, BedDestroyed,
	LobbySnapshot, Knockback, Spawned, Arrow). AnimationCues listens live (Action, Damage,
	and Knockback, Death and Spawned with the voxel animation pack on); the Studio
	harnesses listen to the rest. Listeners run in a pcall each.
]]

type Listener = ({ [string]: any }) -> ()

local MatchEvents = {}

local listeners: { [string]: { Listener } } = {}

function MatchEvents.Connect(name: string, fn: Listener): () -> ()
	local list = listeners[name]
	if not list then
		list = {}
		listeners[name] = list
	end
	table.insert(list, fn)
	return function()
		local current = listeners[name]
		local i = current and table.find(current, fn)
		if current and i then
			table.remove(current, i)
		end
	end
end

function MatchEvents.HasListeners(name: string): boolean
	local list = listeners[name]
	return list ~= nil and #list > 0
end

function MatchEvents.Count(name: string): number
	local list = listeners[name]
	return if list then #list else 0
end

function MatchEvents.Fire(name: string, payload: { [string]: any })
	local list = listeners[name]
	if not list or #list == 0 then
		return
	end
	for _, fn in table.clone(list) do
		local ok, err = pcall(fn, payload)
		if not ok then
			warn("[MatchEvents] listener error", name, err)
		end
	end
end

return MatchEvents
