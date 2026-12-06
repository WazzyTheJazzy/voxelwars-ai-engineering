--[[
	LurkerService — the night threat.
	Every 25–40s at night: pick a dock zone → 5s warning (ripples + red glow + UI) → strike.
	Anyone still in the zone gets flung toward shore and loses their UNSOLD bag (never coins,
	never their Fish Index). They can rescue it once a day for free, or with Robux.
]]

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)
local FishingService = require(script.Parent.FishingService)
local WorldClock = require(script.Parent.WorldClock)
local WorldBuilder = require(script.Parent.WorldBuilder)
local Util = require(script.Parent.Util)

local LurkerService = {}
local rng = Random.new()

local function makeWarning(zone: WorldBuilder.Zone): BasePart
	local ring = Instance.new("Part")
	ring.Name = "LurkerWarning"
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.Shape = Enum.PartType.Cylinder
	local diameter = math.max(zone.size.X, zone.size.Z) + 8
	ring.Size = Vector3.new(0.4, diameter, diameter)
	ring.CFrame = CFrame.new(zone.cframe.Position.X, Config.WATER_LEVEL + 0.2, zone.cframe.Position.Z) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromRGB(200, 20, 20)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.75

	local bubbles = Instance.new("ParticleEmitter")
	bubbles.Rate = 60
	bubbles.Lifetime = NumberRange.new(0.6, 1.2)
	bubbles.Speed = NumberRange.new(4, 8)
	bubbles.Size = NumberSequence.new(0.6, 0)
	bubbles.Color = ColorSequence.new(Color3.fromRGB(180, 230, 230))
	bubbles.SpreadAngle = Vector2.new(20, 20)
	bubbles.Parent = ring
	ring.Parent = workspace

	TweenService:Create(ring, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.35 }):Play()
	return ring
end

local function playersInZone(zone: WorldBuilder.Zone): { Player }
	local victims = {}
	for _, player in Players:GetPlayers() do
		local root = Util.getRoot(player)
		if root then
			local rel = zone.cframe:PointToObjectSpace(root.Position)
			local half = zone.size / 2
			if math.abs(rel.X) <= half.X and math.abs(rel.Z) <= half.Z and math.abs(rel.Y) <= half.Y then
				table.insert(victims, player)
			end
		end
	end
	return victims
end

local function strike(forced: boolean?, forcedZone: WorldBuilder.Zone?)
	local zones = WorldBuilder.Info.zones
	local zone = forcedZone or zones[rng:NextInteger(1, #zones)]
	Remotes.LurkerWarning:FireAllClients(zone.name, zone.cframe, zone.size, Config.LURKER_WARNING)
	local warning = makeWarning(zone)
	task.wait(Config.LURKER_WARNING)
	warning:Destroy()
	if not forced and not WorldClock.isNight() then
		return -- dawn broke during the warning: saved by the sun
	end

	-- rise
	local template = ServerStorage:FindFirstChild("Lurker") :: Model?
	local lurker = template and template:Clone()
	local head = lurker and lurker.PrimaryPart
	if lurker and head then
		-- rises out of the sinkhole, leaning toward the threatened part of the ring
		local hole = Config.SINKHOLE_CENTER
		local toward = Vector3.new(zone.cframe.Position.X - hole.X, 0, zone.cframe.Position.Z - hole.Z)
		local risePos = Vector3.new(hole.X, 0, hole.Z) + (if toward.Magnitude > 0 then toward.Unit * 18 else Vector3.zero)
		local x, z = risePos.X, risePos.Z
		head.CFrame = CFrame.new(x, -40, z)
		lurker.Parent = workspace
		TweenService:Create(head, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = CFrame.new(x, 4, z) }):Play()
	end
	task.wait(0.3)

	-- bite
	for _, player in playersInZone(zone) do
		local data = DataService.get(player)
		local root = Util.getRoot(player)
		if data and root then
			FishingService.cancel(player)
			local lost = #data.bag
			if lost > 0 then
				data.lostBag = data.bag
				data.lostAt = os.time()
				data.bag = {}
			end
			data.stats.lurkerHits += 1
			DataService.push(player)
			-- The client owns its character's physics, so the CLIENT applies the fling toward shore.
			Remotes.LurkerStrike:FireClient(player, lost)
			Util.custom(player, "LurkerHit", lost)
		end
	end

	-- sink
	task.wait(2.2)
	if lurker and head then
		local tween = TweenService:Create(head, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = head.CFrame - Vector3.new(0, 45, 0) })
		tween:Play()
		tween.Completed:Wait()
		lurker:Destroy()
	end
end

-- Strike now at the zone nearest `position` (or a random zone). Studio dev tools only.
function LurkerService.strikeNow(position: Vector3?)
	local zone = nil
	if position then
		local best = math.huge
		for _, z in WorldBuilder.Info.zones do
			local d = (z.cframe.Position - position).Magnitude
			if d < best then
				best, zone = d, z
			end
		end
	end
	task.spawn(strike, true, zone)
end

local nightId = 0
function LurkerService.init()
	WorldClock.Changed.Event:Connect(function(phase)
		nightId += 1 -- any phase change ends the previous night's loop
		if phase ~= "Night" then
			return
		end
		local myNight = nightId
		task.spawn(function()
			task.wait(Config.LURKER_FIRST_DELAY)
			while WorldClock.isNight() and nightId == myNight do
				-- a Frenzy (all beacons lit) keeps the Lurker down
				local raid = ReplicatedStorage:GetAttribute("RaidState")
				if os.time() >= (ReplicatedStorage:GetAttribute("FrenzyUntil") or 0) and (raid == nil or raid == "idle") then
					strike()
				end
				task.wait(rng:NextNumber(Config.LURKER_INTERVAL_MIN, Config.LURKER_INTERVAL_MAX))
			end
		end)
	end)
end

return LurkerService
