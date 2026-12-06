--!strict
--[[
	Brains.MurderMystery
	====================
	Reads its own role from the match. The murderer wanders until it has the
	knife, then hunts the nearest non-murderer through the doorways. A
	detective (or an innocent who picked up the bow) shoots a visible knife
	holder after a reaction delay. Innocents flee a visible knife and collect
	gold. Bots only use what a player could see: the held item is a world part.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Theme"))

local Bots = script.Parent.Parent
local Server = Bots.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local CombatService = require(Services:WaitForChild("CombatService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local BotNav = require(Bots:WaitForChild("BotNav"))
local Commands = require(Bots:WaitForChild("Commands"))
local Common = require(script.Parent:WaitForChild("Common"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local TUNING = BOTS.MurderMystery
local BOW_PATH = Theme.Polish.Enabled

local MurderMystery = {}

local function roleOf(match: any, p: any): string
	local ps = match:GetState(p)
	return if ps and ps.Data.Role then ps.Data.Role else "Innocent"
end

local function wander(bot: Bot, match: any)
	local root = Participant.Root(bot)
	local cells = match.Data.FloorCells
	if not root or not cells or #cells == 0 then
		return
	end
	local brain = bot.Brain
	local goal: Vector3? = brain.WanderGoal
	if
		not goal
		or brain.Stuck
		or BotNav.FlatDistance(root.Position, goal) <= BOTS.ArriveDistance * 2
	then
		local c = cells[bot.Rng:NextInteger(1, #cells)]
		goal = BotNav.StandPos(match:Cell(c.X, c.Y, c.Z))
		brain.WanderGoal = goal
		brain.Stuck = false
	end
	BotNav.PathTo(bot, goal :: Vector3)
end

-- The nearest visible participant holding the knife, if any.
local function visibleKnife(bot: Bot, match: any, within: number): any
	local root = Participant.Root(bot)
	if not root then
		return nil
	end
	local best, bestDistance = nil, within
	for _, other in match.Players do
		if other ~= bot and match:IsAlive(other) and BotNav.HeldItemOf(other) == "Knife" then
			local otherRoot = Participant.Root(other)
			if otherRoot and BotNav.CanSee(bot, other, match) then
				local d = (otherRoot.Position - root.Position).Magnitude
				if d < bestDistance then
					best, bestDistance = other, d
				end
			end
		end
	end
	return best
end

local function murderer(bot: Bot, match: any)
	if InventoryService.Count(bot, "Knife") == 0 then
		wander(bot, match)
		return
	end
	InventoryService.SelectItem(bot, "Knife")
	local root = Participant.Root(bot)
	local best, bestDistance = nil, math.huge
	for _, other in match.Players do
		if other ~= bot and match:IsAlive(other) and roleOf(match, other) ~= "Murderer" then
			local otherRoot = Participant.Root(other)
			if root and otherRoot then
				local d = (otherRoot.Position - root.Position).Magnitude
				if d < bestDistance then
					best, bestDistance = other, d
				end
			end
		end
	end
	if not best then
		BotNav.Stop(bot)
		return
	end
	local targetRoot = Participant.Root(best)
	if bestDistance > BOTS.AttackRange and targetRoot then
		BotNav.PathTo(bot, targetRoot.Position)
	else
		Common.Fight(bot, match, best)
	end
end

local function shooter(bot: Bot, match: any, ctx: { [string]: any }): boolean
	local target = visibleKnife(bot, match, BOTS.SightRange)
	local brain = bot.Brain
	if not target then
		brain.AimTarget = nil
		if BOW_PATH then
			CombatService.BowDraw(bot, false)
		end
		return false
	end
	if brain.AimTarget ~= target then
		brain.AimTarget = target
		brain.AimSince = ctx.now
	end
	BotNav.Stop(bot)
	local head, targetHead = Participant.Head(bot), Participant.Head(target)
	if head and targetHead then
		BotNav.Face(bot, targetHead.Position)
		if
			ctx.now - brain.AimSince >= BOTS.ReactionSeconds
			and InventoryService.SelectItem(bot, "Gun")
		then
			if BOW_PATH then
				Commands.BowTick(bot, target, ctx)
			else
				local aim = Commands.Aim(head.Position, targetHead.Position, ctx.aimSpread, ctx.rng)
				CombatService.Shoot(bot, aim)
			end
		end
	end
	return true
end

local function nearestGold(bot: Bot, match: any): Vector3?
	local root = Participant.Root(bot)
	if not root then
		return nil
	end
	local best, bestDistance = nil, TUNING.GoldSearchRadius
	for _, prop in match.Arena.PropFolder:GetChildren() do
		if prop:IsA("BasePart") and prop.Name == "GoldPickup" then
			local d = (prop.Position - root.Position).Magnitude
			if d < bestDistance then
				best, bestDistance = prop.Position, d
			end
		end
	end
	return best
end

local function innocent(bot: Bot, match: any)
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local threat = visibleKnife(bot, match, TUNING.FleeRadius)
	local threatRoot = threat and Participant.Root(threat)
	local gold = nearestGold(bot, match)
	if threatRoot then
		local away = root.Position - threatRoot.Position
		local flat = Vector3.new(away.X, 0, away.Z)
		local dir = if flat.Magnitude > 0.01 then flat.Unit else root.CFrame.LookVector
		local toGold = if gold
			then Vector3.new(gold.X - root.Position.X, 0, gold.Z - root.Position.Z)
			else nil
		-- Keep collecting when the gold lies away from the knife; otherwise run.
		if not toGold or toGold.Magnitude < 0.01 or toGold.Unit:Dot(dir) < TUNING.GoldAwayDot then
			BotNav.MoveTo(bot, root.Position + dir * TUNING.FleeDistance)
			return
		end
	end
	if gold then
		BotNav.PathTo(bot, gold)
	else
		wander(bot, match)
	end
end

function MurderMystery.Tick(bot: Bot, match: any, ctx: { [string]: any })
	local role = roleOf(match, bot)
	if role == "Murderer" then
		murderer(bot, match)
		return
	end
	if InventoryService.Count(bot, "Gun") > 0 and shooter(bot, match, ctx) then
		return
	end
	if role == "Detective" then
		wander(bot, match)
	else
		innocent(bot, match)
	end
end

return MurderMystery
