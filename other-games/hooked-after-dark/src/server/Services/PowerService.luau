--[[
	PowerService — the "+1". Every second each player gains Power:
	  +1 x rod multiplier x (1 + rebirths) x 2 (2x Power pass)
	Power → cast distance → farther zones → rarer fish. The client shows "+N" popping every second.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)

local PowerService = {}

function PowerService.perSecond(player: Player, data: any): number
	return Formulas.powerPerSecond(data.rod, data.rebirths, player:GetAttribute("Pass_DoublePower") == true)
end

-- Add power (ticks, daily rewards, Power Surge product, dev tools).
function PowerService.add(player: Player, amount: number)
	local data = DataService.get(player)
	if not data then
		return
	end
	data.power += amount
	data.bestPower = math.max(data.bestPower, data.power)
	local ls = player:FindFirstChild("leaderstats")
	local pv = ls and ls:FindFirstChild("Power")
	if pv and pv:IsA("IntValue") then
		pv.Value = math.floor(data.power)
	end
end

-- +1 jump: the character's jump grows with Power (that's how you climb the waterfall)
function PowerService.applyJump(player: Player, data: any)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.UseJumpPower = true
		local jp = Formulas.jumpPower(data.power)
		if math.abs(humanoid.JumpPower - jp) > 0.05 then
			humanoid.JumpPower = jp
		end
	end
end

function PowerService.tick()
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			local gain = PowerService.perSecond(player, data)
			PowerService.add(player, gain)
			PowerService.applyJump(player, data)
			Remotes.PowerTick:FireClient(player, data.power, gain)
		end
	end
end

function PowerService.init()
	task.spawn(function()
		while true do
			task.wait(1)
			PowerService.tick()
		end
	end)
end

return PowerService
