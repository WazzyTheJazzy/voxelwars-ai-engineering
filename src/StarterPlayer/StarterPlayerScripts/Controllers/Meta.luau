--!strict
--[[
	Meta (client)
	=============
	Caches the server's profile snapshot (Profile_Sync) and relays Meta_Result
	events. Display only: every change the player asks for goes to the server
	as an id (MetaUI fires the remotes) and the server decides.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

local Meta = {}

local view: { [string]: any }? = nil
local changed = Instance.new("BindableEvent")
local results = Instance.new("BindableEvent")

Meta.Changed = changed.Event -- (view)
Meta.Result = results.Event -- (kind, data)

function Meta.Get(): { [string]: any }?
	return view
end

function Meta.Init()
	Net.Get("Profile_Sync").OnClientEvent:Connect(function(v: unknown)
		if type(v) == "table" then
			view = v :: { [string]: any }
			changed:Fire(view)
		end
	end)
	Net.Get("Meta_Result").OnClientEvent:Connect(function(kind: unknown, data: unknown)
		if type(kind) == "string" then
			results:Fire(kind, if type(data) == "table" then data else {})
		end
	end)
	Net.Get("Profile_Ready"):FireServer()
end

return Meta
