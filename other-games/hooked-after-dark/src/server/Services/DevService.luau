--[[
	DevService — STUDIO-ONLY test commands + error forwarding.
	On a live server RunService:IsStudio() is false, so init() returns before connecting
	anything: exploiters firing DevCommand on a real server get nothing.
]]

local RunService = game:GetService("RunService")
local ScriptContext = game:GetService("ScriptContext")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FishData = require(Shared.FishData)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)
local FishingService = require(script.Parent.FishingService)
local LurkerService = require(script.Parent.LurkerService)
local WorldClock = require(script.Parent.WorldClock)
local BeaconService = require(script.Parent.BeaconService)
local PowerService = require(script.Parent.PowerService)
local AquariumService = require(script.Parent.AquariumService)
local RaidService = require(script.Parent.RaidService)
local WorldBuilder = require(script.Parent.WorldBuilder)
local Config = require(Shared.Config)
local Util = require(script.Parent.Util)

local DevService = {}
local rng = Random.new()

local commands: { [string]: (Player, any) -> () } = {
	coins = function(player, data)
		data.coins += 1000
		DataService.push(player)
		Util.notify(player, "[DEV] +1,000 coins", "success")
	end,
	night = function(player)
		WorldClock.skipTo("Night")
		Util.notify(player, "[DEV] Skipped to night")
	end,
	day = function(player)
		WorldClock.skipTo("Day")
		Util.notify(player, "[DEV] Skipped to day")
	end,
	lurker = function(player)
		local root = Util.getRoot(player)
		LurkerService.strikeNow(root and root.Position)
		Util.notify(player, "[DEV] Lurker strikes the nearest dock zone in 5s", "error")
	end,
	fillbag = function(player, data)
		local capacity = Formulas.capacity(data.bagLevel, player:GetAttribute("Pass_BiggerBag") == true)
		while #data.bag < capacity do
			local id = FishData.roll(2, true, Formulas.castDistance(data.power), rng)
			table.insert(data.bag, { id = id, kg = FishData.rollKg(id, rng), n = false })
		end
		DataService.push(player)
		Util.notify(player, "[DEV] Bag filled")
	end,
	power = function(player, data)
		-- jump to the next zone
		local current = Formulas.castDistance(data.power)
		local nextZone = nil
		for _, z in Config.Zones do
			if z.from > current then
				nextZone = z
				break
			end
		end
		local target = if nextZone then Formulas.powerForDistance(nextZone.from + 1) else data.power * 2
		PowerService.add(player, math.max(0, target - data.power))
		DataService.push(player)
		Util.notify(player, "[DEV] Power → " .. Formulas.short(data.power) .. (if nextZone then (" (" .. nextZone.name .. ")") else ""))
	end,
	rainbow = function(player, data)
		local fish = FishData.list[rng:NextInteger(1, #FishData.list)]
		table.insert(data.bag, { id = fish.id, kg = fish.avgKg, n = false, m = "Rainbow" })
		DataService.push(player)
		Util.notify(player, "[DEV] Rainbow " .. fish.name .. " added to your bag")
	end,
	collect = function(player, data)
		data.pending += 1000
		AquariumService.render(player)
		Util.notify(player, "[DEV] +1,000 waiting on your collect pad")
	end,
	raid = function(player)
		WorldClock.skipTo("Night")
		task.spawn(RaidService.start)
		Util.notify(player, "[DEV] Lurker Raid starting!")
	end,
	jump = function(player, data)
		-- enough power to reach the next waterfall ledge
		local h = Formulas.jumpHeight(data.power)
		local target = nil
		for i = 1, #Config.Ledges do
			if Formulas.ledgeGap(i) > h then
				target = Formulas.ledgeGap(i) + 0.5
				break
			end
		end
		if target then
			PowerService.add(player, math.max(0, Formulas.powerForJump(target) - data.power))
			DataService.push(player)
		end
		Util.notify(player, "[DEV] Jump → " .. math.floor(Formulas.jumpHeight(data.power)) .. " studs")
	end,
	frenzy = function(player)
		BeaconService.devLightAll(player)
	end,
	reset = function(player)
		FishingService.cancel(player)
		DataService.resetData(player)
		FishingService.updateRodLook(player)
		Util.notify(player, "[DEV] Progress reset to a fresh save")
	end,
}

function DevService.init()
	if not RunService:IsStudio() then
		return
	end
	Remotes.DevCommand.OnServerEvent:Connect(function(player, command)
		if typeof(command) ~= "string" or not commands[command] then
			return
		end
		local data = DataService.get(player)
		if data then
			commands[command](player, data)
		end
	end)
	-- forward server errors to everyone's screen (Studio only) so nothing fails silently
	ScriptContext.Error:Connect(function(message, trace)
		Remotes.DevLog:FireAllClients("server", message, trace)
	end)
	print("[DevService] Studio dev tools enabled")
	-- show the pond check on everyone's screen in Studio (so terrain problems are never silent)
	if string.sub(WorldBuilder.Info.pondCheck, 1, 2) ~= "OK" then
		task.delay(3, function()
			Remotes.DevLog:FireAllClients("world", "Pond check: " .. WorldBuilder.Info.pondCheck, "")
		end)
	end
end

return DevService
