--[[
	Remotes — creates (server) or waits for (client) every RemoteEvent in one place.
	Usage: local Remotes = require(ReplicatedStorage.Shared.Remotes); Remotes.Cast:FireServer()

	Direction legend:  C->S = client asks server,  S->C = server tells client
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAMES = {
	-- state
	"State", -- S->C full player state snapshot
	"RequestState", -- C->S "send me my state" (in case the first push was missed)
	"Notify", -- S->C toast message
	"Announce", -- S->C server-wide banner
	"OpenPanel", -- S->C open a UI panel (from ProximityPrompts)
	-- fishing
	"Cast", -- C->S
	"CastStarted", -- S->C (token)
	"CastFailed", -- S->C (message)
	"Bite", -- S->C (token, tier, zoneSize)
	"Reel", -- C->S (token, success, usedAuto)
	"Caught", -- S->C (catch info)
	"Escaped", -- S->C
	"CancelCast", -- C->S
	"DropStart", -- S->C (drop info: depth, timings, hazards) — The Drop
	"DropResult", -- C->S (token, success, usedAuto)
	"RaidPull", -- C->S (count) — Lurker Raid
	"RaidResult", -- S->C (won, reward info)
	-- economy
	"Sell", -- C->S
	"Sold", -- S->C (total, count)
	"BuyRod", -- C->S (rodIndex)
	"BuyBag", -- C->S
	"Rebirth", -- C->S
	"ClaimDaily", -- C->S
	"Rescue", -- C->S
	"ClaimQuest", -- C->S (slot)
	-- +1 power & aquarium
	"PowerTick", -- S->C (power, perSecond) every second
	"Display", -- C->S (bagIndex) put a fish from the bag in the aquarium
	"Undisplay", -- C->S (slot) take a fish out of the aquarium (back to the bag)
	"BuyAquarium", -- C->S buy +2 aquarium slots
	"Collected", -- S->C (amount, offline?) cash collected from the pad
	-- lurker
	"LurkerWarning", -- S->C all (zoneName, cframe, size, seconds)
	"LurkerStrike", -- S->C (lostCount)
	-- Studio-only developer tools (the server ignores these outside Studio)
	"DevCommand", -- C->S (command)
	"DevLog", -- S->C (source, message, trace)
}

local Remotes: { [string]: RemoteEvent } = {}

if RunService:IsServer() then
	local folder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
	folder.Name = "Remotes"
	for _, name in NAMES do
		local remote = folder:FindFirstChild(name) or Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		Remotes[name] = remote :: RemoteEvent
	end
	folder.Parent = ReplicatedStorage
else
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	for _, name in NAMES do
		Remotes[name] = folder:WaitForChild(name) :: RemoteEvent
	end
end

return Remotes
