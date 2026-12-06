--!strict
--[[
	LoadoutService
	==============
	Applies the equipped class and the permanent upgrades, server-side, to real
	players in the modes Config.Meta.Classes.Modes names (Bed Wars, Sky Wars).
	Duels, TNT Run, Spleef and Murder Mystery stay fixed-kit. Bots never get a
	loadout. A harness match applies it only with Data.Meta. Training plays as its
	mode's LoadoutMode, and its class and upgrade trial (match.Data.Trial) sits on top
	for that match only: nothing here ever writes the profile.
	  ApplySpawn(match, p)  every life: health, speed, armour floor, Sharp Start
	  ApplyStart(match)     once, after mode.Start: class items, Block Pouch,
	                        Iron Purse, Apple Pouch
	The advantage is bounded: MaxHealth <= Loadout.MaxHealthCap, WalkSpeed in
	[WalkSpeedMin, WalkSpeedMax].
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local Participant = require(Services.Parent:WaitForChild("Participant"))

local META = Config.Meta
local LOADOUT = META.Loadout
local UPGRADES = META.Upgrades

local LoadoutService = {}

type Kit = { classId: string, upgrades: { [string]: number } }

local function kitOf(match: any, player: Player): Kit
	local profile = if StatsService.IsLoaded(player) then StatsService.Read(player) else nil
	local classId = META.Profile.DefaultClass
	local upgrades: { [string]: number } = {}
	if profile then
		classId = profile.Equipped.Class
		if not META.Classes.Rows[classId] or not profile.Owned.Classes[classId] then
			classId = META.Profile.DefaultClass
		end
		upgrades = profile.Upgrades
	end
	local trial = match.Data.Trial
	if trial then
		classId = trial.Class or classId
		upgrades = table.clone(upgrades) -- the profile's own table stays as it is
		for id, value in trial.Upgrades do
			upgrades[id] = value
		end
	end
	return { classId = classId, upgrades = upgrades }
end

local function modeOf(match: any): string
	return match.Mode.LoadoutMode or match.Mode.Id
end

local function level(kit: Kit, id: string): number
	local row = UPGRADES.Rows[id]
	local value = kit.upgrades[id]
	if not row or type(value) ~= "number" then
		return 0
	end
	return math.clamp(math.floor(value), 0, row.MaxLevel)
end

function LoadoutService.Applies(match: any, p: any): boolean
	return Participant.IsPlayer(p)
		and META.Classes.Modes[modeOf(match)] == true
		and (match.Source ~= "harness" or match.Data.Meta == true)
end

-- The class this player has on in this match.
function LoadoutService.ClassOf(match: any, player: Player): string
	return kitOf(match, player).classId
end

-- An upgrade's level in this match.
function LoadoutService.UpgradeLevel(match: any, player: Player, id: string): number
	return level(kitOf(match, player), id)
end

function LoadoutService.ApplySpawn(match: any, p: any)
	if not LoadoutService.Applies(match, p) then
		return
	end
	local player = p :: Player
	local kit = kitOf(match, player)
	local class = META.Classes.Rows[kit.classId]
	local modeId = modeOf(match)
	local humanoid = Participant.Humanoid(player)
	if humanoid then
		local health = LOADOUT.BaseHealth
			+ (class.Stats.MaxHealth or 0)
			+ level(kit, "ToughSkin") * UPGRADES.HealthPerLevel
		humanoid.MaxHealth = math.clamp(health, 1, LOADOUT.MaxHealthCap)
		humanoid.Health = humanoid.MaxHealth
		local speed = Config.Character.WalkSpeed + (class.Stats.WalkSpeed or 0)
		humanoid.WalkSpeed = math.clamp(speed, LOADOUT.WalkSpeedMin, LOADOUT.WalkSpeedMax)
	end
	if class.Armor then
		local floor = Config.ArmorLevels[class.Armor] or 0
		local current = Participant.GetAttribute(player, "Armor")
		if type(current) ~= "number" or current < floor then
			Participant.SetAttribute(player, "Armor", floor)
		end
	end
	if level(kit, "SharpStart") > 0 then
		local sword = UPGRADES.SharpStartItem[modeId]
		if sword and modeId == "BedWars" then
			-- A trial keeps what the player gave or bought: only the plain start sword is lifted. No other match has a Trial.
			if
				not match.Data.Trial
				or InventoryService.HasKind(player, "Sword") == Config.Training.StartItem
			then
				InventoryService.ReplaceKind(player, "Sword", sword)
			end
		elseif sword and not InventoryService.HasKind(player, "Sword") then
			InventoryService.Give(player, sword, 1)
		end
	end
end

-- One player's start items. Training's class change comes through here again, on the new class.
function LoadoutService.ApplyStartFor(match: any, p: any)
	local state = match:GetState(p)
	if
		not LoadoutService.Applies(match, p)
		or (match.Mode.LoadoutMode and state and not state.InMatch) -- left Training while it loaded
	then
		return
	end
	local player = p :: Player
	local kit = kitOf(match, player)
	local class = META.Classes.Rows[kit.classId]
	local modeId = modeOf(match)
	for _, entry in class.StartItems[modeId] or {} do
		InventoryService.Give(player, entry.Item, entry.Count)
	end
	local blocks = level(kit, "StartBlocks") * UPGRADES.BlocksPerLevel
	local blockId = UPGRADES.StartBlock[modeId]
	if blocks > 0 and blockId then
		InventoryService.Give(player, blockId, blocks)
	end
	local iron = level(kit, "StartIron") * UPGRADES.IronPerLevel
	if iron > 0 and modeId == "BedWars" then
		local current = Participant.GetAttribute(player, "Iron")
		Participant.SetAttribute(
			player,
			"Iron",
			(if type(current) == "number" then current else 0) + iron
		)
	end
	if level(kit, "ApplePouch") > 0 then
		InventoryService.Give(player, UPGRADES.ApplePouchItem, 1)
	end
	InventoryService.RefreshHeld(player)
end

function LoadoutService.ApplyStart(match: any)
	for _, p in match.Players do
		LoadoutService.ApplyStartFor(match, p)
	end
end

return LoadoutService
