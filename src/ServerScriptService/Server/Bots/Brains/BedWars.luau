--!strict
--[[
	Brains.BedWars
	==============
	Collect iron on its own generator, buy wool at the kiosk (ShopService), bridge
	over the void through the arena centre to the nearest enemy island with a
	bed (VoxelService placements), break that bed (opening any shell first),
	then hunt. It defends while at home. A respawn starts over at Collect,
	because the inventory was cleared.

	The hold (BOT-RUSH-PACE, Aiden 2026-11-14, "Soften the start"): a bot with
	its wool waits within HOLD_REACH of its team spawn (phase Hold, still
	defending), off the spawn point and the iron pad, so a real teammate keeps
	the team's iron and respawns clear, until its match has been Playing for
	RushAfter(match) seconds, then bridges. That is
	Config.Bots.BedWars.RushAfterSeconds, or NewPlayerRushAfterSeconds while a
	real player still in the match is at NewPlayerMaxLevel or lower (no
	AccountLevel counts as new). It follows the real players still in the
	match at every decision (Game Master, 2026-11-14): when the last new one
	leaves, the hold drops to RushAfterSeconds and a match already older than
	that bridges at its next decision; a bot that respawns while the match is
	young holds too. Harness matches never hold. The spawn is always a good
	stand: its map block cannot be broken, and Modes.BedWars.CanPlace keeps the
	two cells above it clear. Without its three Config rows no match holds and
	the boot log carries one "[Bots]" line (C18 fails on it). Studio only:
	_SetRushAfter(seconds?) forces the hold of every other match on this
	server; nil restores the rows.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Bots = script.Parent.Parent
local Server = Bots.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local InventoryService = require(Services:WaitForChild("InventoryService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local BotNav = require(Bots:WaitForChild("BotNav"))
local Commands = require(Bots:WaitForChild("Commands"))
local Common = require(script.Parent:WaitForChild("Common"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local TUNING = BOTS.BedWars
local B = Config.BLOCK
local KIOSK_REACH = Config.Shop.Range - 2
local GENERATOR_REACH = Config.Modes.BedWars.GeneratorPickupRadius * 0.5
local RAID_REACH = Config.BlockReach - B -- studs from the bed before breaking
-- A holding bot stops on the first brain tick within two blocks of its spawn. Between ticks it
-- walks at most WalkSpeed * TickInterval (2.8 studs), so it stops 3.2 to 6 studs off the spawn
-- point: clear of a teammate who respawns or idles there, and at least 9 studs from any pad.
local HOLD_REACH = 2 * B
local LEVEL_ATTRIBUTE = "AccountLevel" -- StatsService sets it on every real player

local BedWars = {}

local rushOverride: number? = nil -- Studio only (_SetRushAfter)

-- The three BOT-RUSH-PACE rows. Without them (this brain applied before its Config rows) no match
-- holds, today's timing, and the boot log carries one "[Bots]" line, which C18 fails on.
local RUSH_ROWS_PRESENT = typeof(TUNING.RushAfterSeconds) == "number"
	and typeof(TUNING.NewPlayerMaxLevel) == "number"
	and typeof(TUNING.NewPlayerRushAfterSeconds) == "number"
if not RUSH_ROWS_PRESENT then
	warn("[Bots] Config.Bots.BedWars lacks the BOT-RUSH-PACE rows: Bed Wars bots do not hold")
end

local function homeGenerator(match: any, team: any): any
	local spawn = team.Data.Spawn.Position
	local best, bestDistance = nil, math.huge
	for _, gen in match.Data.Generators or {} do
		if gen.Resource == "Iron" then
			local d = (gen.Pos - spawn).Magnitude
			if d < bestDistance then
				best, bestDistance = gen, d
			end
		end
	end
	return best
end

local function targetTeam(match: any, bot: Bot, from: Vector3): any
	local mine = match:GetTeamName(bot)
	local best, bestDistance = nil, math.huge
	for _, team in match.TeamOrder do
		if team.Name ~= mine and team.Data.BedAlive then
			local d = (team.Data.Spawn.Position - from).Magnitude
			if d < bestDistance then
				best, bestDistance = team, d
			end
		end
	end
	return best
end

-- The bed cell of `team` nearest its spawn.
local function bedPosition(match: any, team: any): Vector3?
	local spawn = team.Data.Spawn.Position
	local best, bestDistance = nil, math.huge
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		if record.Type == "Bed" and record.Team == team.Name then
			local d = (record.Part.Position - spawn).Magnitude
			if d < bestDistance then
				best, bestDistance = record.Part.Position, d
			end
		end
	end)
	return best
end

local function setPhase(brain: { [string]: any }, phase: string)
	if brain.Phase ~= phase then
		brain.Phase = phase
		brain.Raid = {}
		brain.Waypoint = 1
	end
end

--[[
	Seconds after match.StartedAt before this match's bots may bridge (BOT-RUSH-PACE).
	A harness match gets 0, today's timing, whatever the override. Otherwise the
	Studio override when set, else 0 while Config lacks the rows, else
	NewPlayerRushAfterSeconds while any real player still in the match is new
	(AccountLevel at or below NewPlayerMaxLevel, or none yet), else RushAfterSeconds.
]]
function BedWars.RushAfter(match: any): number
	if match.Source == "harness" then
		return 0
	end
	if rushOverride ~= nil then
		return rushOverride
	end
	if not RUSH_ROWS_PRESENT then
		return 0
	end
	for _, p in match.Players do
		local state = match.PlayerStates[p]
		if Participant.IsPlayer(p) and state and state.InMatch then
			local level = Participant.GetAttribute(p, LEVEL_ATTRIBUTE)
			if typeof(level) ~= "number" or level <= TUNING.NewPlayerMaxLevel then
				return TUNING.NewPlayerRushAfterSeconds
			end
		end
	end
	return TUNING.RushAfterSeconds
end

-- True while the match is younger than its hold.
local function holding(match: any): boolean
	local startedAt = match.StartedAt
	return typeof(startedAt) == "number" and os.clock() - startedAt < BedWars.RushAfter(match)
end

-- Leaving home: Bridge, or Hold while the match is younger than its hold.
local function leaveHome(brain: { [string]: any }, match: any)
	setPhase(brain, if holding(match) then "Hold" else "Bridge")
end

-- Walks home to `pos` (round by a path once MoveTo timed out) and stops within `reach` studs.
local function walkHome(bot: Bot, pos: Vector3, reach: number)
	local brain = bot.Brain
	local root = Participant.Root(bot)
	if root and BotNav.FlatDistance(root.Position, pos) > reach then
		if brain.Stuck then
			-- MoveTo could not get it there in MoveTimeoutSeconds: go round by a path.
			brain.Stuck = false
			brain.CollectByPath = true
		end
		if brain.CollectByPath then
			BotNav.PathTo(bot, pos)
		else
			BotNav.MoveTo(bot, pos)
		end
	else
		brain.CollectByPath = nil
		BotNav.Stop(bot)
	end
end

local function collect(bot: Bot, match: any, team: any)
	local gen = homeGenerator(match, team)
	local iron = Participant.GetAttribute(bot, "Iron")
	if typeof(iron) == "number" and iron >= TUNING.WoolIronCost * TUNING.WoolPurchases then
		setPhase(bot.Brain, "Buy")
		return
	end
	if gen then
		walkHome(bot, gen.Pos, GENERATOR_REACH)
	end
end

local function buy(bot: Bot, match: any)
	local root = Participant.Root(bot)
	if not root then
		return
	end
	if InventoryService.Count(bot, "Wool") >= TUNING.WoolTarget then
		leaveHome(bot.Brain, match)
		return
	end
	local kiosk = Commands.NearestKiosk(match, root.Position)
	if not kiosk then
		leaveHome(bot.Brain, match)
		return
	end
	if (kiosk - root.Position).Magnitude > KIOSK_REACH then
		BotNav.MoveTo(bot, kiosk)
		return
	end
	BotNav.Stop(bot)
	local ok, reason = ShopService.Purchase(bot, TUNING.WoolEntryId)
	if not ok and reason ~= "rate" then
		local wool = InventoryService.Count(bot, "Wool")
		if wool > 0 then
			leaveHome(bot.Brain, match)
		else
			setPhase(bot.Brain, "Collect")
		end
	end
end

--[[
	Home with its wool until the hold ends: within HOLD_REACH of its team spawn, so it never
	stands on the spawn point where a teammate respawns or idles (CharacterService.Spawn pivots
	there, and characters collide), and at least three blocks from the iron pad (Modes.BedWars
	builds the pad at spawn + 5 cells), far outside GeneratorPickupRadius, so a real teammate
	keeps the team's iron. Two bots of one team, or a ring of blocks next to the spawn, leave
	room inside that reach, so neither presses in BotNav's unstick.
]]
local function hold(bot: Bot, match: any, team: any)
	if not holding(match) then
		bot.Brain.CollectByPath = nil
		setPhase(bot.Brain, "Bridge")
		return
	end
	walkHome(bot, team.Data.Spawn.Position, HOLD_REACH)
end

local function bridge(bot: Bot, match: any)
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local enemy = targetTeam(match, bot, root.Position)
	if not enemy then
		setPhase(bot.Brain, "Hunt")
		return
	end
	local brain = bot.Brain
	local route = { Vector3.zero, enemy.Data.SpawnCell }
	local index = brain.Waypoint or 1
	local waypoint = route[index]
	if not waypoint then
		setPhase(brain, "Raid")
		return
	end
	local goal = match:Cell(waypoint.X, 0, waypoint.Z)
	if BotNav.FlatDistance(root.Position, BotNav.StandPos(goal)) <= B then
		brain.Waypoint = index + 1
		return
	end
	local result = BotNav.Travel(bot, match, goal)
	if result == "noblocks" then
		setPhase(brain, "Collect")
	elseif brain.Stuck then
		brain.Stuck = false
		BotNav.Stop(bot)
	end
end

local function raid(bot: Bot, match: any)
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local enemy = targetTeam(match, bot, root.Position)
	if not enemy then
		setPhase(bot.Brain, "Hunt")
		return
	end
	local bed = bedPosition(match, enemy)
	if not bed then
		setPhase(bot.Brain, "Hunt")
		return
	end
	if (bed - root.Position).Magnitude > RAID_REACH then
		BotNav.MoveTo(bot, bed)
		return
	end
	BotNav.Stop(bot)
	local result = Common.BreakBedStep(bot, match, enemy.Name, false, bot.Brain.Raid)
	if result then
		-- Done, or stuck behind something unbreakable: try the next bed or fight.
		setPhase(bot.Brain, if result == "done" then "Bridge" else "Hunt")
	end
end

local function hunt(bot: Bot, match: any)
	local root = Participant.Root(bot)
	local target = Common.NearestEnemy(bot, match)
	local targetRoot = target and Participant.Root(target)
	if not root or not target or not targetRoot then
		BotNav.Stop(bot)
		return
	end
	Common.EquipBestWeapon(bot)
	local floor = BotNav.FeetCell(bot)
	local goal = BotNav.FeetCell(target)
	if
		(targetRoot.Position - root.Position).Magnitude <= BOTS.AttackRange
		or not floor
		or not goal
	then
		Common.Fight(bot, match, target)
		return
	end
	if BotNav.Travel(bot, match, Vector3.new(goal.X, floor.Y, goal.Z)) == "noblocks" then
		Common.Fight(bot, match, target)
	end
end

function BedWars.Tick(bot: Bot, match: any, _ctx: { [string]: any })
	local team = match:GetTeam(bot)
	local root = Participant.Root(bot)
	if not team or not root then
		return
	end
	local brain = bot.Brain
	if not brain.Phase then
		setPhase(brain, "Collect")
	end
	Common.MaybeEat(bot)

	-- Defend while at home (collecting, shopping or holding).
	if brain.Phase == "Collect" or brain.Phase == "Buy" or brain.Phase == "Hold" then
		local threat = Common.NearestEnemy(bot, match, BOTS.DefendRadius)
		if threat then
			Common.EquipBestWeapon(bot)
			Common.Fight(bot, match, threat)
			return
		end
	end

	if brain.Phase == "Collect" then
		collect(bot, match, team)
	elseif brain.Phase == "Buy" then
		buy(bot, match)
	elseif brain.Phase == "Hold" then
		hold(bot, match, team)
	elseif brain.Phase == "Bridge" then
		bridge(bot, match)
	elseif brain.Phase == "Raid" then
		raid(bot, match)
	else
		hunt(bot, match)
	end
end

-- Studio only (the BOT-RUSH-PACE play test): every non-harness match on this server
-- holds `seconds`; nil restores the Config rows.
function BedWars._SetRushAfter(seconds: number?)
	assert(Config.IsStudio, "BedWars._SetRushAfter runs in Studio only")
	assert(seconds == nil or seconds >= 0, "BedWars._SetRushAfter takes seconds >= 0, or nil")
	rushOverride = seconds
end

return BedWars
