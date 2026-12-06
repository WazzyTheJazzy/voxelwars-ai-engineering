--[[
	Hooked After Dark — server entry point.
	Order matters: build the world first (other services read WorldBuilder.Info).
	Each step is isolated: if one service fails, the error is printed loudly and the rest still run.
]]

local Services = script.Parent:WaitForChild("Services")

local failures = {}
local function step(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if not ok then
		table.insert(failures, name)
		warn("[Hooked After Dark] " .. name .. " FAILED: " .. tostring(err))
	end
end

step("WorldBuilder", function()
	require(Services.WorldBuilder).build()
end)

local DataService, WorldClock, FishingService, ShopService, LurkerService, MonetizationService, DevService
local QuestService, BeaconService, LeaderboardService, PowerService, AquariumService, RaidService
step("require services", function()
	DataService = require(Services.DataService)
	WorldClock = require(Services.WorldClock)
	FishingService = require(Services.FishingService)
	ShopService = require(Services.ShopService)
	LurkerService = require(Services.LurkerService)
	MonetizationService = require(Services.MonetizationService)
	DevService = require(Services.DevService)
	QuestService = require(Services.QuestService)
	BeaconService = require(Services.BeaconService)
	LeaderboardService = require(Services.LeaderboardService)
	PowerService = require(Services.PowerService)
	AquariumService = require(Services.AquariumService)
	RaidService = require(Services.RaidService)
end)

-- Hook up listeners BEFORE DataService starts loading players, so no "loaded" event is missed.
step("FishingService", function()
	FishingService.init()
end)
step("ShopService", function()
	ShopService.init()
end)
step("MonetizationService", function()
	MonetizationService.init()
end)
step("LurkerService", function()
	LurkerService.init()
end)
step("QuestService", function()
	QuestService.init()
end)
step("BeaconService", function()
	BeaconService.init()
end)
step("LeaderboardService", function()
	LeaderboardService.init()
end)
step("PowerService", function()
	PowerService.init()
end)
step("AquariumService", function()
	AquariumService.init()
end)
step("RaidService", function()
	RaidService.init()
end)
step("DevService", function()
	DevService.init()
end)
step("WorldClock", function()
	WorldClock.start()
end)
step("DataService", function()
	DataService.init()
end)

if #failures == 0 then
	print("[Hooked After Dark] server ready")
else
	warn("[Hooked After Dark] server started WITH FAILURES: " .. table.concat(failures, ", "))
end
