--!strict
--[[
	HubStatusService
	================
	The HUD's goal chip and badges, as Player attributes the client only reads:
	  GoalText (string, "" hides the chip), GoalProgress (0..1, -1 for none)
	  Badge_Crates, Badge_Classes, Badge_Upgrades, Badge_Index (numbers)
	Badges count only what the player can act on now. Refreshed after every
	profile change, after a policy change and on a weekly or season roll.
	Slice 12 (Shared.LootRules): a chest counts for Badge_Crates only while it is open (IsOpen) and not closed to
	the player (Blocked), and the "Open a Wood Chest" goal is skipped while the Wood Chest is closed to him (with
	Theme.KitArt on it is PolicyBlocked, so a restricted player or one whose policy is still loading never sees it).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Progression = require(Shared:WaitForChild("Progression"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local PolicyGate = require(Services:WaitForChild("PolicyGate"))
local ClassService = require(Services:WaitForChild("ClassService"))
local UpgradeService = require(Services:WaitForChild("UpgradeService"))
local IndexService = require(Services:WaitForChild("IndexService"))

local META = Config.Meta
local GOALS = META.Goals
local ROLL_CHECK_SECONDS = 60

local HubStatusService = {}

local function goal(profile: any, player: Player): (string, number)
	if profile.Matches == 0 then
		return GOALS.FirstMatch, -1
	end
	local wood = META.Crates.Rows.Wood
	if
		profile.CrateOpens == 0
		and profile.HubGold >= wood.Price
		and not LootRules.Blocked(wood, PolicyGate.CanBuyRandomItem(player))
	then
		return string.format(GOALS.OpenWoodCrate, wood.Price), 1
	end
	local cheapest: any = nil
	for _, classId in META.Classes.Order do
		local row = META.Classes.Rows[classId]
		if row.Unlock.Kind == "Gold" and not profile.Owned.Classes[classId] then
			if not cheapest or row.Unlock.Amount < cheapest.Unlock.Amount then
				cheapest = row
			end
		end
	end
	if cheapest then
		local price = cheapest.Unlock.Amount
		return string.format(
			GOALS.NextClass,
			cheapest.Name,
			math.min(profile.HubGold, price),
			price
		),
			math.clamp(profile.HubGold / price, 0, 1)
	end
	local level, into, toNext = Progression.FromXp(profile.Xp)
	if toNext > 0 then
		return string.format(GOALS.NextLevel, level + 1, into, toNext), into / toNext
	end
	return "", -1
end

function HubStatusService.Refresh(player: Player)
	local profile = StatsService.Read(player)
	if not profile or player.Parent ~= Players then
		return
	end
	local text, progress = goal(profile, player)
	player:SetAttribute("GoalText", text)
	player:SetAttribute("GoalProgress", progress)

	local crates = 0
	local now = os.time()
	local allowed = PolicyGate.CanBuyRandomItem(player)
	for _, crateId in META.Crates.Order do
		local crate = META.Crates.Rows[crateId]
		if
			crate.Enabled
			and LootRules.IsOpen(crate, now)
			and not LootRules.Blocked(crate, allowed)
			and profile[crate.Currency] >= crate.Price
		then
			crates += 1
		end
	end
	local classes = 0
	for _, classId in META.Classes.Order do
		if ClassService.UnlockBlocker(player, classId) == nil then
			classes += 1
		end
	end
	local upgrades = 0
	for _, upgradeId in META.Upgrades.Order do
		local cost = UpgradeService.NextCost(player, upgradeId)
		if cost and profile.HubGold >= cost then
			upgrades += 1
		end
	end
	local cap = META.UI.BadgeMax
	player:SetAttribute("Badge_Crates", math.min(crates, cap))
	player:SetAttribute("Badge_Classes", math.min(classes, cap))
	player:SetAttribute("Badge_Upgrades", math.min(upgrades, cap))
	player:SetAttribute("Badge_Index", math.min(IndexService.UnseenCount(profile), cap))
end

function HubStatusService.Init()
	StatsService.OnChanged(function(player)
		HubStatusService.Refresh(player)
	end)
	-- Weekly offer and season rolls: refresh everyone when the number changes.
	task.spawn(function()
		local lastWeek = Progression.WeekAt(os.time())
		local lastSeason = StatsService.CurrentSeason()
		while true do
			task.wait(ROLL_CHECK_SECONDS)
			local week = Progression.WeekAt(os.time())
			local season = StatsService.CurrentSeason()
			if week ~= lastWeek or season ~= lastSeason then
				lastWeek, lastSeason = week, season
				for _, player in Players:GetPlayers() do
					StatsService.Touch(player, "roll")
				end
			end
		end
	end)
	for _, player in Players:GetPlayers() do
		HubStatusService.Refresh(player)
	end
end

return HubStatusService
