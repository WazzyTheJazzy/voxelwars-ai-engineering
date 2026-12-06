--!strict
--[[
	UpgradeService
	==============
	Permanent Gold upgrades (remote Upgrade_Buy). The client sends an upgrade
	id; the server checks the row, the level cap and the Gold balance, then
	applies Add HubGold -cost and Max Upgrades.<id> level + 1. LoadoutService
	and RewardService read the levels.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

local UPGRADES = Config.Meta.Upgrades

local UpgradeService = {}

function UpgradeService.Level(player: Player, upgradeId: string): number
	local profile = StatsService.Read(player)
	local value = profile and profile.Upgrades[upgradeId]
	return if type(value) == "number" then math.max(0, math.floor(value)) else 0
end

-- Gold cost of the next level, or nil at max level / unknown id.
function UpgradeService.NextCost(player: Player, upgradeId: string): number?
	local row = UPGRADES.Rows[upgradeId]
	if not row then
		return nil
	end
	local current = UpgradeService.Level(player, upgradeId)
	if current >= row.MaxLevel then
		return nil
	end
	return row.Costs[current + 1]
end

local function buy(player: Player, upgradeId: unknown)
	if not RateLimiter.Guard(player, "Upgrade_Buy", true, true) then
		return
	end
	if not RateLimiter.IsId(upgradeId) then
		return
	end
	local id = upgradeId :: string
	local row = UPGRADES.Rows[id]
	local profile = StatsService.Read(player)
	if not row or not profile then
		return
	end
	local current = UpgradeService.Level(player, id)
	local cost = UpgradeService.NextCost(player, id)
	if not cost then
		StatsService.Result(player, "Error", { code = "maxlevel", upgradeId = id })
		return
	end
	if profile.HubGold < cost then
		StatsService.Result(player, "Error", { code = "funds", upgradeId = id })
		return
	end
	local ok = StatsService.Apply(player, {
		{ Op = "Add", Path = "HubGold", Amount = -cost },
		{ Op = "Max", Path = "Upgrades." .. id, Value = current + 1 },
	}, "Upgrade_Buy")
	if ok then
		StatsService.Result(player, "Bought", { upgradeId = id, level = current + 1 })
	end
end

function UpgradeService.Init()
	Net.Get("Upgrade_Buy").OnServerEvent:Connect(buy)
end

return UpgradeService
