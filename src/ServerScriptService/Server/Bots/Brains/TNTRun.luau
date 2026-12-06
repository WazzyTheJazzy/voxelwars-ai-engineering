--!strict
--[[
	Brains.TNTRun
	=============
	Never stands still: every RepickSeconds, on arrival or when stuck, it picks
	a random solid cell on its current layer (not a barrier, not already
	falling) and runs to it. Falling is real physics, like a player's.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Bots = script.Parent.Parent
local Server = Bots.Parent
local Participant = require(Server:WaitForChild("Participant"))
local VoxelService = require(Server:WaitForChild("Services"):WaitForChild("VoxelService"))
local BotNav = require(Bots:WaitForChild("BotNav"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local TUNING = BOTS.TNTRun

local TNTRun = {}

local function pickGoal(bot: Bot, match: any, feet: Vector3): Vector3?
	local radius = TUNING.WaypointRadiusCells
	local pending = match.Data.Pending or {}
	for _ = 1, TUNING.PickAttempts do
		local cell = feet
			+ Vector3.new(
				bot.Rng:NextInteger(-radius, radius),
				0,
				bot.Rng:NextInteger(-radius, radius)
			)
		local record = VoxelService.Get(cell)
		if
			record
			and record.ArenaId == match.Arena.Id
			and record.Type ~= "Barrier"
			and not pending[record.Key]
			and cell ~= feet
		then
			return cell
		end
	end
	return nil
end

function TNTRun.Tick(bot: Bot, match: any, ctx: { [string]: any })
	local root = Participant.Root(bot)
	local feet = BotNav.FeetCell(bot)
	if not root or not feet then
		return
	end
	local brain = bot.Brain
	local goal: Vector3? = brain.RunGoal
	local arrived = goal ~= nil
		and BotNav.FlatDistance(root.Position, BotNav.StandPos(goal)) <= BOTS.ArriveDistance
	local goalGone = goal ~= nil and not VoxelService.Get(goal)
	if
		not goal
		or arrived
		or goalGone
		or brain.Stuck
		or goal.Y ~= feet.Y
		or ctx.now - (brain.PickedAt or 0) >= TUNING.RepickSeconds
	then
		local picked = pickGoal(bot, match, feet)
		if picked then
			brain.RunGoal = picked
			brain.PickedAt = ctx.now
			brain.Stuck = false
			goal = picked
		end
	end
	if goal then
		BotNav.MoveTo(bot, BotNav.StandPos(goal))
	end
end

return TNTRun
