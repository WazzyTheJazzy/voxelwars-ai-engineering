--[[
	State — the client's copy of the server's player state (read-only mirror).
	The server pushes a snapshot whenever something changes. Never trust it for security;
	it only drives the UI.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local State = {}
State.data = nil :: any
State.Changed = Instance.new("BindableEvent") -- fires (data)

Remotes.State.OnClientEvent:Connect(function(data)
	State.data = data
	State.Changed:Fire(data)
end)
Remotes.RequestState:FireServer()

-- Calls fn now (if data exists) and on every change.
function State.observe(fn: (any) -> ())
	if State.data then
		task.spawn(fn, State.data)
	end
	State.Changed.Event:Connect(fn)
end

return State
