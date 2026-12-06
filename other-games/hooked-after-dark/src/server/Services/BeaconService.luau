--[[
	BeaconService — server-wide co-op goal.
	5 beacons around the lake cost coins to light. When all 5 burn, the whole server gets a
	FRENZY: x1.5 luck for everyone and the Lurker stays down. Everyone who lit one gets bait.
	Replicates: ReplicatedStorage attributes "BeaconsLit" (0-5) and "FrenzyUntil" (os.time()).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)

local DataService = require(script.Parent.DataService)
local QuestService = require(script.Parent.QuestService)
local WorldBuilder = require(script.Parent.WorldBuilder)
local Util = require(script.Parent.Util)

local BeaconService = {}

local lit: { [number]: boolean } = {}
local contributors: { [Player]: boolean } = {}

function BeaconService.isFrenzy(): boolean
	return os.time() < (ReplicatedStorage:GetAttribute("FrenzyUntil") or 0)
end

local function setVisual(i: number, on: boolean)
	local beacon = WorldBuilder.Info.beacons[i]
	if not beacon then
		return
	end
	local flame = beacon.flame
	flame.Transparency = if on then 0 else 1
	local light = flame:FindFirstChildOfClass("PointLight")
	if light then
		light.Enabled = on
	end
	local fire = flame:FindFirstChildOfClass("ParticleEmitter")
	if fire then
		fire.Enabled = on
	end
	beacon.prompt.Enabled = not on
end

local function countLit(): number
	local n = 0
	for i = 1, #WorldBuilder.Info.beacons do
		if lit[i] then
			n += 1
		end
	end
	return n
end

local function startFrenzy()
	ReplicatedStorage:SetAttribute("FrenzyUntil", os.time() + Config.FRENZY_DURATION)
	Util.announce("🔥 ALL BEACONS LIT — FRENZY! x" .. Config.FRENZY_LUCK_MULT .. " luck for everyone and the Lurker is driven back!", Color3.fromRGB(255, 150, 60))
	for player in contributors do
		local data = DataService.get(player)
		if data and player.Parent then
			data.goldenBait += Config.FRENZY_CONTRIBUTOR_BAIT
			DataService.push(player)
			Util.notify(player, "🔥 Thanks for lighting a beacon: +" .. Config.FRENZY_CONTRIBUTOR_BAIT .. " Golden Bait", "success")
		end
	end
	contributors = {}
	task.delay(Config.FRENZY_DURATION, function()
		for i = 1, #WorldBuilder.Info.beacons do
			lit[i] = false
			setVisual(i, false)
		end
		ReplicatedStorage:SetAttribute("BeaconsLit", 0)
		Util.announce("The beacons burn out… light them again for another Frenzy.", Color3.fromRGB(200, 200, 200))
	end)
end

local function doLight(player: Player, i: number, free: boolean)
	local data = DataService.get(player)
	if not data or lit[i] or BeaconService.isFrenzy() or not WorldBuilder.Info.beacons[i] then
		return
	end
	if not free then
		if data.coins < Config.BEACON_COST then
			Util.notify(player, "Lighting a beacon costs 💰 " .. Config.BEACON_COST .. ".", "error")
			return
		end
		data.coins -= Config.BEACON_COST
		Util.economy(player, false, Config.BEACON_COST, data.coins, Enum.AnalyticsEconomyTransactionType.Gameplay, "Beacon")
	end
	data.beaconsLit += 1
	QuestService.progress(player, "beacon", 1)
	DataService.push(player)
	lit[i] = true
	contributors[player] = true
	setVisual(i, true)
	local n = countLit()
	ReplicatedStorage:SetAttribute("BeaconsLit", n)
	if n >= #WorldBuilder.Info.beacons then
		startFrenzy()
	else
		Util.announce(string.format("🔥 %s lit a beacon! (%d/%d)", player.DisplayName, n, #WorldBuilder.Info.beacons), Color3.fromRGB(255, 180, 90))
	end
	Util.custom(player, "BeaconLit", n)
end

function BeaconService.light(player: Player, i: number)
	if Util.allow(player, "Beacon", 0.3) then
		doLight(player, i, false)
	end
end

-- Studio dev tools: light every unlit beacon for free (credited to `player`).
function BeaconService.devLightAll(player: Player)
	for i = 1, #WorldBuilder.Info.beacons do
		if not lit[i] then
			doLight(player, i, true)
		end
	end
end

function BeaconService.init()
	ReplicatedStorage:SetAttribute("BeaconsLit", 0)
	ReplicatedStorage:SetAttribute("FrenzyUntil", 0)
	for i, beacon in WorldBuilder.Info.beacons do
		setVisual(i, false)
		beacon.prompt.ObjectText = "Beacon " .. i
		beacon.prompt.ActionText = "Light (💰 " .. Formulas.comma(Config.BEACON_COST) .. ")"
		beacon.prompt.Triggered:Connect(function(player)
			BeaconService.light(player, i)
		end)
	end
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		contributors[player] = nil
	end)
end

return BeaconService
