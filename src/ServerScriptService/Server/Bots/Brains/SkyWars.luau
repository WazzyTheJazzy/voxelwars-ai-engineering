--!strict
--[[
	Brains.SkyWars
	==============
	Waits for the cages, loots the chest on its own island (Mode.OpenChest, the
	same server check a prompt uses), arms itself, then bridges to the centre
	and hunts when it has enough blocks; otherwise it defends its island.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Bots = script.Parent.Parent
local Server = Bots.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local InventoryService = require(Services:WaitForChild("InventoryService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local BotNav = require(Bots:WaitForChild("BotNav"))
local Common = require(script.Parent:WaitForChild("Common"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local TUNING = BOTS.SkyWars
local B = Config.BLOCK
local CHEST_REACH = Config.Modes.SkyWars.ChestRange - 2

local SkyWars = {}

local function nearestChest(match: any, from: Vector3): (number?, any)
	local bestIndex, bestChest, bestDistance = nil, nil, TUNING.IslandChestRadius * B
	for i, chest in match.Data.Chests or {} do
		local d = (chest.Record.Part.Position - from).Magnitude
		if not chest.Opened and d <= bestDistance then
			bestIndex, bestChest, bestDistance = i, chest, d
		end
	end
	return bestIndex, bestChest
end

function SkyWars.Tick(bot: Bot, match: any, _ctx: { [string]: any })
	local root = Participant.Root(bot)
	if not root or not match.Data.Released then
		BotNav.Stop(bot)
		return
	end
	local brain = bot.Brain
	Common.MaybeEat(bot)

	-- Fight back when approached.
	local threat = Common.NearestEnemy(bot, match, BOTS.DefendRadius)
	if threat and brain.Looted then
		Common.EquipBestWeapon(bot)
		Common.Fight(bot, match, threat)
		return
	end

	if not brain.Looted then
		local index, chest = nearestChest(match, root.Position)
		local floor = BotNav.FeetCell(bot)
		local grounded = floor ~= nil and VoxelService.Get(floor) ~= nil
		if (not index and grounded) or (brain.LootTries and brain.LootTries > 3) then
			brain.Looted = true
		elseif not index then
			return -- still dropping from the cage; look again once landed
		else
			local pos = chest.Record.Part.Position
			if (pos - root.Position).Magnitude > CHEST_REACH then
				BotNav.MoveTo(bot, pos)
			else
				BotNav.Stop(bot)
				brain.LootTries = (brain.LootTries or 0) + 1
				match.Mode.OpenChest(match, bot, index)
			end
			return
		end
	end
	Common.EquipBestWeapon(bot)

	if brain.Phase ~= "Hunt" then
		-- Release 4 Wave B: a B Sky Wars match names its own (Modes.SkyWars writes match.Data.BridgeMinBlocks); else
		-- Config.Bots.SkyWars' row, as before.
		local need: number = match.Data.BridgeMinBlocks or TUNING.BridgeMinBlocks
		if InventoryService.CountKind(bot, "Block") >= need then
			local centre = match:Cell(0, 0, 0)
			local result = BotNav.Travel(bot, match, centre)
			if
				result == "walked"
				and BotNav.FlatDistance(root.Position, BotNav.StandPos(centre)) < B * 3
			then
				brain.Phase = "Hunt"
			end
			return
		end
		if threat then
			Common.Fight(bot, match, threat)
		else
			BotNav.Stop(bot)
		end
		return
	end

	local target = Common.NearestEnemy(bot, match)
	local targetRoot = target and Participant.Root(target)
	if not target or not targetRoot then
		BotNav.Stop(bot)
		return
	end
	local floor = BotNav.FeetCell(bot)
	if (targetRoot.Position - root.Position).Magnitude <= BOTS.AttackRange or not floor then
		Common.Fight(bot, match, target)
		return
	end
	local goal = BotNav.FeetCell(target)
	if goal then
		BotNav.Travel(bot, match, Vector3.new(goal.X, floor.Y, goal.Z))
	end
end

return SkyWars
