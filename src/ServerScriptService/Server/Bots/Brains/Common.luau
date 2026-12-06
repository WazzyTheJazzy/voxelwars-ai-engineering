--!strict
--[[
	Brains.Common
	=============
	Shared bot behaviour (and the Duels brain): pick the best weapon, eat when
	low, find the nearest enemy and fight it with CombatService.Attack, the same
	server function a player's Combat_Attack reaches. Also the bed-break step
	used by the Bed Wars brain and the harness BreakBed command.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Grid = require(Shared:WaitForChild("Grid"))

local Server = script.Parent.Parent.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local CombatService = require(Services:WaitForChild("CombatService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local BotNav = require(script.Parent.Parent:WaitForChild("BotNav"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local WEAPON_KINDS: { [string]: boolean } = { Sword = true, Tool = true, Knife = true }
local MAX_BREAK_FAILS = 3 -- failed blocker breaks before a bed raid gives up

local Common = {}

-- Selects the slot with the highest Damage among swords and tools.
function Common.EquipBestWeapon(bot: Bot)
	local best, bestDamage = nil, -1
	for _, slot in InventoryService.Snapshot(bot) do
		if slot then
			local item = Items[slot.Id]
			if item and WEAPON_KINDS[item.Kind] and (item.Damage or 0) > bestDamage then
				best, bestDamage = slot.Id, item.Damage or 0
			end
		end
	end
	if best then
		InventoryService.SelectItem(bot, best)
	end
end

-- Eats a held-able food when health is low, at most once per EatCooldown.
function Common.MaybeEat(bot: Bot)
	local humanoid = Participant.Humanoid(bot)
	if not humanoid or humanoid.Health >= BOTS.EatBelowHealth then
		return
	end
	local now = os.clock()
	if now - (bot.Brain.LastEat or -math.huge) < BOTS.EatCooldown then
		return
	end
	if InventoryService.SelectKind(bot, "Food") then
		bot.Brain.LastEat = now
		CombatService.UseItem(bot)
	end
end

function Common.IsEnemy(match: any, bot: Bot, other: any): boolean
	if other == bot or not match:IsAlive(other) then
		return false
	end
	if match.Mode.CanDamage then
		return match.Mode.CanDamage(match, bot, other) == true
	end
	local mine, theirs = match:GetTeamName(bot), match:GetTeamName(other)
	return mine == nil or mine ~= theirs
end

function Common.NearestEnemy(bot: Bot, match: any, within: number?): any
	local root = Participant.Root(bot)
	if not root then
		return nil
	end
	local best, bestDistance = nil, within or math.huge
	for _, other in match.Players do
		if Common.IsEnemy(match, bot, other) then
			local otherRoot = Participant.Root(other)
			if otherRoot then
				local d = (otherRoot.Position - root.Position).Magnitude
				if d < bestDistance then
					best, bestDistance = other, d
				end
			end
		end
	end
	return best
end

-- Chases `target` and swings every SwingInterval once in range (after reacting).
function Common.Fight(bot: Bot, _match: any, target: any)
	local root, targetRoot = Participant.Root(bot), Participant.Root(target)
	if not root or not targetRoot then
		return
	end
	local brain = bot.Brain
	local now = os.clock()
	if brain.FightTarget ~= target then
		brain.FightTarget = target
		brain.FirstSeen = now
	end
	local distance = (targetRoot.Position - root.Position).Magnitude
	if distance > BOTS.AttackRange * 0.6 then
		BotNav.MoveTo(bot, targetRoot.Position)
	else
		BotNav.Face(bot, targetRoot.Position)
	end
	if
		distance <= BOTS.AttackRange
		and now - brain.FirstSeen >= BOTS.ReactionSeconds
		and now - (brain.LastSwing or -math.huge) >= BOTS.SwingInterval
	then
		brain.LastSwing = now
		CombatService.Attack(bot, target)
	end
end

local function nearestBed(match: any, teamName: string, from: Vector3): any
	local best, bestDistance = nil, math.huge
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		if record.Type == "Bed" and record.Team == teamName then
			local d = (record.Part.Position - from).Magnitude
			if d < bestDistance then
				best, bestDistance = record, d
			end
		end
	end)
	return best
end

--[[
	One step of breaking team `teamName`'s bed from where the bot stands.
	direct = true: one timed break on the nearest bed cell, whatever blocks it.
	direct = false: while no bed face is visible, break the block that hides the
	nearest face first. `state` is the caller's per-command table. Returns nil while
	working, "done", or "failed:<reason>".
]]
function Common.BreakBedStep(
	bot: Bot,
	match: any,
	teamName: string,
	direct: boolean,
	state: { [string]: any }
): string?
	local team = match.Teams[teamName]
	if not team or not team.Data.BedAlive then
		return "done"
	end
	if bot.Busy then
		return nil
	end
	local head = Participant.Head(bot)
	if not head then
		return nil
	end
	local bed = nearestBed(match, teamName, head.Position)
	if not bed then
		return "done"
	end
	local last = bot.LastBreak
	if last and state.BedBreakKey == last.Key and last.Result ~= "pending" then
		state.BedBreakKey = nil
		if last.Result ~= "ok" then
			state.Fails = (state.Fails or 0) + 1
			if direct or last.Key == bed.Key or state.Fails > MAX_BREAK_FAILS then
				return "failed:" .. last.Result
			end
		end
	end
	if direct then
		if state.DirectTried then
			return nil
		end
		state.DirectTried = true
		state.BedBreakKey = bed.Key
		BotNav.BreakTimed(bot, bed.Cell)
		return nil
	end
	local visible, blocker = VoxelService.FirstBlocker(match.Arena, head.Position, bed.Part)
	local target = if visible then bed else blocker
	if not target then
		return "failed:blocked"
	end
	state.BedBreakKey = Grid.Key(target.Cell)
	BotNav.Face(bot, VoxelService.CentreOf(target))
	local ok, reason = BotNav.BreakTimed(bot, target.Cell)
	if not ok and reason ~= "pending" and target ~= bed then
		return "failed:" .. reason
	end
	return nil
end

function Common.Tick(bot: Bot, match: any, _ctx: { [string]: any })
	Common.MaybeEat(bot)
	Common.EquipBestWeapon(bot)
	local target = Common.NearestEnemy(bot, match)
	if target then
		Common.Fight(bot, match, target)
	else
		BotNav.Stop(bot)
	end
end

return Common
