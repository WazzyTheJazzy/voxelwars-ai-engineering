--!strict
--[[
	Commands
	========
	Harness overrides for one bot (BotService.SetCommand). Each command uses
	the same server functions a player reaches through the remotes, and sets
	bot.CommandStatus: "running", "done" or "failed:<reason>".
	Cell values are arena-local cells; the harness resolves refs before this.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Theme = require(Shared:WaitForChild("Theme"))

local Bots = script.Parent
local Server = Bots.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local CombatService = require(Services:WaitForChild("CombatService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local BotNav = require(Bots:WaitForChild("BotNav"))
local Common = require(Bots:WaitForChild("Brains"):WaitForChild("Common"))

type Bot = Participant.Bot
type Ctx = { [string]: any }

local BOTS = Config.Bots
local KIOSK_REACH = Config.Shop.Range - 2
local CHEST_REACH = Config.Modes.SkyWars.ChestRange - 2
local BOW = Config.Combat.Bow
local BOW_PATH = Theme.Polish.Enabled
local BowFlight: any = if BOW_PATH then require(Shared:WaitForChild("BowFlight")) else nil

local Commands = {}

local function worldCell(match: any, cell: Vector3): Vector3
	return match:Cell(cell.X, cell.Y, cell.Z)
end

-- A direction toward `to` turned by up to `spreadDegrees` on two axes.
function Commands.Aim(from: Vector3, to: Vector3, spreadDegrees: number, rng: Random): Vector3
	local direction = (to - from).Unit
	if spreadDegrees <= 0 then
		return direction
	end
	local s = math.rad(spreadDegrees)
	local cf = CFrame.lookAt(Vector3.zero, direction)
		* CFrame.Angles(rng:NextNumber(-s, s), rng:NextNumber(-s, s), 0)
	return cf.LookVector
end

-- A direction that lands a full-power arrow on `to`: the lead on a target moving at `velocity` and the arrow's drop
-- over the time it flies, then the same spread as any other shot.
function Commands.BowAim(
	from: Vector3,
	to: Vector3,
	velocity: Vector3,
	spreadDegrees: number,
	rng: Random
): Vector3
	local point = to
	for _ = 1, BOW.BotAimSteps do
		local seconds = (point - from).Magnitude / BowFlight.Speed
		point = to + velocity * seconds - BowFlight.Gravity * (0.5 * seconds * seconds)
	end
	return Commands.Aim(from, point, spreadDegrees, rng)
end

-- One tick of a bot's shot with the bow, which never blocks the tick: nil while it draws, then what the release said.
function Commands.BowTick(bot: Bot, target: any, ctx: Ctx): (boolean?, string?)
	local head, targetHead = Participant.Head(bot), Participant.Head(target)
	local targetRoot = Participant.Root(target)
	if not head or not targetHead or not targetRoot then
		CombatService.BowDraw(bot, false)
		return false, "target"
	end
	BotNav.Face(bot, targetHead.Position)
	local held = CombatService.BowHeld(bot)
	if not held then
		local ok, reason = CombatService.BowDraw(bot, true)
		if ok then
			return nil, nil
		end
		return false, reason
	end
	if held < BOW.FullDrawSeconds then
		return nil, nil
	end
	local aim = Commands.BowAim(
		head.Position,
		targetHead.Position,
		targetRoot.AssemblyLinearVelocity,
		ctx.aimSpread,
		ctx.rng
	)
	return CombatService.Shoot(bot, aim)
end

local HANDLERS: { [string]: (Bot, any, Ctx, { [string]: any }) -> string? } = {}

HANDLERS.Idle = function(bot: Bot)
	BotNav.Stop(bot)
	return nil
end

HANDLERS.Auto = function()
	return "done"
end

HANDLERS.Approach = function(bot: Bot, match: any)
	local cmd = bot.Command :: any
	local target = cmd.Target
	local root, targetRoot = Participant.Root(bot), Participant.Root(target)
	if not match:IsAlive(target) or not root or not targetRoot then
		return "failed:target"
	end
	local reach = cmd.Distance or BOTS.AttackRange
	if (targetRoot.Position - root.Position).Magnitude <= reach then
		BotNav.Stop(bot)
		BotNav.Face(bot, targetRoot.Position)
		return "done"
	end
	BotNav.MoveTo(bot, targetRoot.Position)
	return nil
end

HANDLERS.Attack = function(bot: Bot, match: any)
	local target = (bot.Command :: any).Target
	if not Participant.IsPresent(target) or not match:IsAlive(target) then
		return "done"
	end
	Common.MaybeEat(bot)
	Common.EquipBestWeapon(bot)
	Common.Fight(bot, match, target)
	return nil
end

HANDLERS.WalkTo = function(bot: Bot, match: any)
	local cell = (bot.Command :: any).Cell
	local root = Participant.Root(bot)
	if not cell or not root then
		return "failed:cell"
	end
	local goal = BotNav.StandPos(worldCell(match, cell))
	if BotNav.FlatDistance(root.Position, goal) <= BOTS.ArriveDistance then
		BotNav.Stop(bot)
		return "done"
	end
	BotNav.MoveTo(bot, goal)
	return nil
end

HANDLERS.Bridge = function(bot: Bot, match: any)
	local cell = (bot.Command :: any).Cell
	if not cell then
		return "failed:cell"
	end
	local goal = worldCell(match, cell)
	if BotNav.FeetCell(bot) == goal then
		BotNav.Stop(bot)
		return "done"
	end
	local result = BotNav.Travel(bot, match, goal)
	if result == "noblocks" then
		return "failed:noblocks"
	end
	return nil
end

HANDLERS.Place = function(bot: Bot, match: any)
	local cmd = bot.Command :: any
	if not cmd.Cell or not cmd.Normal then
		return "failed:cell"
	end
	InventoryService.SelectKind(bot, "Block")
	local ok, reason =
		VoxelService.Request(bot, "Place", Grid.Key(worldCell(match, cmd.Cell)), cmd.Normal)
	return if ok then "done" else "failed:" .. reason
end

HANDLERS.BreakBed = function(bot: Bot, match: any, _ctx: Ctx, state: { [string]: any })
	local cmd = bot.Command :: any
	if type(cmd.Team) ~= "string" then
		return "failed:team"
	end
	return Common.BreakBedStep(bot, match, cmd.Team, cmd.Direct == true, state)
end

local function nearestKiosk(match: any, from: Vector3): Vector3?
	local best, bestDistance = nil, math.huge
	for _, pos in match.Data.Kiosks or {} do
		local d = (pos - from).Magnitude
		if d < bestDistance then
			best, bestDistance = pos, d
		end
	end
	return best
end
Commands.NearestKiosk = nearestKiosk

HANDLERS.Buy = function(bot: Bot, match: any)
	local entry = (bot.Command :: any).Entry
	local root = Participant.Root(bot)
	if type(entry) ~= "string" or not root then
		return "failed:entry"
	end
	local kiosk = nearestKiosk(match, root.Position)
	if not kiosk then
		return "failed:nokiosk"
	end
	if (kiosk - root.Position).Magnitude > KIOSK_REACH then
		BotNav.MoveTo(bot, kiosk)
		return nil
	end
	BotNav.Stop(bot)
	local ok, reason = ShopService.Purchase(bot, entry)
	return if ok then "done" else "failed:" .. reason
end

HANDLERS.OpenChest = function(bot: Bot, match: any)
	local root = Participant.Root(bot)
	local chests = match.Data.Chests
	if not root or not chests or not match.Mode.OpenChest then
		return "failed:nochest"
	end
	local index = (bot.Command :: any).Index
	if not index then
		local bestDistance = math.huge
		for i, chest in chests do
			local d = (chest.Record.Part.Position - root.Position).Magnitude
			if not chest.Opened and d < bestDistance then
				index, bestDistance = i, d
			end
		end
	end
	local chest = index and chests[index]
	if not chest then
		return "failed:nochest"
	end
	local pos = chest.Record.Part.Position
	if (pos - root.Position).Magnitude > CHEST_REACH then
		BotNav.MoveTo(bot, pos)
		return nil
	end
	BotNav.Stop(bot)
	local ok, reason = match.Mode.OpenChest(match, bot, index)
	return if ok then "done" else "failed:" .. reason
end

HANDLERS.Shoot = function(bot: Bot, _match: any, ctx: Ctx)
	local target = (bot.Command :: any).Target
	local head, targetHead = Participant.Head(bot), Participant.Head(target)
	if not head or not targetHead then
		return "failed:target"
	end
	if not InventoryService.SelectItem(bot, "Gun") then
		return "failed:noitem"
	end
	if BOW_PATH then
		BotNav.Stop(bot)
		local done, reason = Commands.BowTick(bot, target, ctx)
		if done == nil or reason == "cooldown" or reason == "noitem" then
			return nil
		end
		return if done then "done" else "failed:" .. tostring(reason)
	end
	BotNav.Face(bot, targetHead.Position)
	local aim = Commands.Aim(head.Position, targetHead.Position, ctx.aimSpread, ctx.rng)
	local ok, reason = CombatService.Shoot(bot, aim)
	if ok then
		return "done"
	end
	return if reason == "cooldown" or reason == "noitem" then nil else "failed:" .. reason
end

HANDLERS.Eat = function(bot: Bot)
	InventoryService.SelectKind(bot, "Food")
	local ok, reason = CombatService.UseItem(bot)
	return if ok then "done" else "failed:" .. reason
end

function Commands.IsKnown(kind: string): boolean
	return HANDLERS[kind] ~= nil
end

-- Runs bot.Command for one tick. "Auto" hands the bot back to its mode brain.
function Commands.Tick(bot: Bot, match: any, ctx: Ctx)
	local cmd = bot.Command
	if not cmd then
		return
	end
	local handler = HANDLERS[cmd.Kind]
	if not handler then
		bot.Command = nil
		bot.CommandStatus = "failed:unknown"
		return
	end
	local state = bot.Brain.Cmd
	if not state then
		state = {}
		bot.Brain.Cmd = state
	end
	local result = handler(bot, match, ctx, state)
	if result then
		bot.CommandStatus = result
		if cmd.Kind == "Auto" then
			bot.Command = nil
		elseif result == "done" or string.sub(result, 1, 7) == "failed:" then
			-- Finished commands idle the bot until the harness sends the next one.
			bot.Command = { Kind = "Idle", Finished = true }
		end
	elseif not cmd.Finished then
		bot.CommandStatus = "running"
	end
end

return Commands
