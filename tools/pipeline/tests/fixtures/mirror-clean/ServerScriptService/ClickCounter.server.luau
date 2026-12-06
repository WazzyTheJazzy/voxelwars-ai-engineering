--!strict
-- Server-authoritative click counter. The client sends an intent with no
-- payload; the server rate-limits, counts and publishes the total.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local clickRequest = Instance.new("RemoteEvent")
clickRequest.Name = "Click_Request"
clickRequest.Parent = remotes

local lastClickAt: { [Player]: number } = {}

local function onPlayerAdded(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local clicks = Instance.new("IntValue")
	clicks.Name = "Clicks"
	clicks.Value = 0
	clicks.Parent = leaderstats
	leaderstats.Parent = player
	lastClickAt[player] = 0
end

local function onPlayerRemoving(player: Player)
	lastClickAt[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

remotes.Click_Request.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	local last = lastClickAt[player] or 0
	if now - last < Balance.Clicks.CooldownSeconds then
		return
	end
	lastClickAt[player] = now
	local leaderstats = player:FindFirstChild("leaderstats")
	local clicks = leaderstats and leaderstats:FindFirstChild("Clicks")
	if clicks and clicks:IsA("IntValue") then
		clicks.Value += 1
	end
end)
