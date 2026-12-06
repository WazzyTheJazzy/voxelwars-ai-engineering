--!strict
--[[
	Brains.Spleef
	=============
	Chases the nearest opponent on its own layer and digs the snow out from
	under their feet with VoxelService.Request (the shovel breaks snow at
	once). When the opponent is a layer below, it digs through its own floor
	to follow.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))

local Bots = script.Parent.Parent
local Server = Bots.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local VoxelService = require(Services:WaitForChild("VoxelService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local BotNav = require(Bots:WaitForChild("BotNav"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local TUNING = BOTS.Spleef

local Spleef = {}

local function nearestOpponent(bot: Bot, match: any, from: Vector3): any
	local best, bestDistance = nil, math.huge
	for _, other in match.Players do
		if other ~= bot and match:IsAlive(other) then
			local root = Participant.Root(other)
			if root then
				local d = (root.Position - from).Magnitude
				if d < bestDistance then
					best, bestDistance = other, d
				end
			end
		end
	end
	return best
end

function Spleef.Tick(bot: Bot, match: any, ctx: { [string]: any })
	local root = Participant.Root(bot)
	local feet = BotNav.FeetCell(bot)
	if not root or not feet then
		return
	end
	local target = nearestOpponent(bot, match, root.Position)
	local targetRoot = target and Participant.Root(target)
	local targetFeet = target and BotNav.FeetCell(target)
	if not target or not targetRoot or not targetFeet then
		BotNav.Stop(bot)
		return
	end
	InventoryService.SelectKind(bot, "Tool")
	local brain = bot.Brain
	local canBreak = ctx.now - (brain.LastDig or -math.huge) >= 1 / TUNING.BreaksPerSecond

	if targetFeet.Y < feet.Y then
		-- They dropped a layer: follow, but only onto a floor (never into the void).
		local landing = Vector3.new(feet.X, targetFeet.Y, feet.Z)
		if not VoxelService.Get(landing) or not VoxelService.Get(targetFeet) then
			BotNav.Stop(bot)
		elseif VoxelService.Get(feet) then
			BotNav.Stop(bot)
			if canBreak then
				brain.LastDig = ctx.now
				VoxelService.Request(bot, "Break", Grid.Key(feet))
			end
		else
			-- At a hole edge: step in and drop. An R6 MoveTo stops short of its goal,
			-- so aim past the hole's centre or the bot hovers on the rim forever.
			local center = BotNav.StandPos(feet)
			local away = Vector3.new(center.X - root.Position.X, 0, center.Z - root.Position.Z)
			BotNav.MoveTo(
				bot,
				if away.Magnitude > 0.01 then center + away.Unit * TUNING.HoleOvershoot else center
			)
		end
		return
	end

	if BotNav.FlatDistance(root.Position, targetRoot.Position) > TUNING.ChaseDistance then
		-- Step only toward cells that still hold snow.
		local toward = BotNav.LineCells(feet, Vector3.new(targetFeet.X, feet.Y, targetFeet.Z))
		local nextCell = toward[1]
		if nextCell and VoxelService.Get(nextCell) then
			BotNav.MoveTo(bot, targetRoot.Position)
		else
			BotNav.Stop(bot)
		end
	else
		BotNav.Stop(bot)
		BotNav.Face(bot, targetRoot.Position)
	end
	if canBreak and targetFeet.Y == feet.Y and VoxelService.Get(targetFeet) then
		brain.LastDig = ctx.now
		VoxelService.Request(bot, "Break", Grid.Key(targetFeet))
	end
end

return Spleef
