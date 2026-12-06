--[[
	Lake (client) — the story, happening live: picnic junk (toast, sneakers, coffee cups, pizza
	boxes, a rubber duck…) floats across Hook Lake, drifts into the sinkhole's pull and sinks
	toward the Brainrot Core in a rainbow sparkle. That's where the fish get their "ingredients".
	Purely local visuals (no network), respawning forever.
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local Assets = require(Shared.Assets)

local Lake = {}
Lake.items = {} :: { any }

local hole = Config.SINKHOLE_CENTER
local rng = Random.new()
local folder = Instance.new("Folder")
folder.Name = "DebrisFX"
folder.Parent = workspace

local FALLBACK_COLOR = {
	Debris_Toast = Color3.fromRGB(225, 170, 95),
	Debris_Sneaker = Color3.fromRGB(50, 110, 220),
	Debris_Cup = Color3.fromRGB(245, 245, 240),
	Debris_PizzaBox = Color3.fromRGB(215, 170, 110),
	Debris_Donut = Color3.fromRGB(250, 140, 190),
	Debris_RubberDuck = Color3.fromRGB(255, 215, 60),
	Debris_Sock = Color3.fromRGB(240, 130, 110),
	Debris_Trumpet = Color3.fromRGB(210, 170, 80),
}

local function randomStart(): Vector3
	for _ = 1, 30 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(Config.RING_OUTER + 25, 150)
		local x, z = hole.X + math.cos(a) * r, hole.Z + math.sin(a) * r
		if Formulas.inLake(x, z, 10) then
			return Vector3.new(x, Config.WATER_LEVEL + 0.3, z)
		end
	end
	return hole + Vector3.new(0, 0.3, 120)
end

local function makeModel(name: string): Model
	local m = Assets.spawn(name, CFrame.new(), { size = 2.2 })
	if not m then
		m = Instance.new("Model")
		local p = Instance.new("Part")
		p.Name = "Body"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.Size = Vector3.new(1.6, 0.8, 1.6)
		p.Color = FALLBACK_COLOR[name] or Color3.new(1, 1, 1)
		p.Parent = m
		m.PrimaryPart = p
	end
	m.Name = name
	return m
end

local function spawnItem()
	local name = Config.DebrisAssets[rng:NextInteger(1, #Config.DebrisAssets)]
	local item = { model = makeModel(name), pos = randomStart(), spin = rng:NextNumber(-0.6, 0.6), phase = rng:NextNumber(0, 6), sinking = 0 }
	item.model.Parent = folder
	return item
end

for _ = 1, Config.DEBRIS_COUNT do
	table.insert(Lake.items, spawnItem())
end

local function sparkle(at: Vector3)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.one
	p.Position = at
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.Speed = NumberRange.new(3, 8)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Lifetime = NumberRange.new(0.6, 1.2)
	e.LightEmission = 1
	e.Size = NumberSequence.new(0.5, 0)
	e.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 230, 80)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 90, 255)),
	})
	e.Parent = p
	p.Parent = workspace
	e:Emit(25)
	task.delay(1.5, function()
		p:Destroy()
	end)
end

local t = 0
RunService.RenderStepped:Connect(function(dt)
	t += dt
	for i, item in Lake.items do
		local flat = Vector3.new(hole.X - item.pos.X, 0, hole.Z - item.pos.Z)
		local dist = flat.Magnitude
		if item.sinking > 0 then
			-- caught by the Core's pull: spiral down and vanish, then a new piece floats in
			item.sinking += dt
			local depth = item.sinking * item.sinking * 12
			item.model:PivotTo(CFrame.new(item.pos - Vector3.new(0, depth, 0)) * CFrame.Angles(item.sinking * 3, t * 2, 0))
			if item.sinking > 2.5 then
				item.model:Destroy()
				Lake.items[i] = spawnItem()
			end
		else
			-- drift toward the sinkhole, faster as it gets close (a gentle whirlpool)
			local speed = 2.5 + 30 / math.max(dist, 10)
			if dist > 0.1 then
				local inward = flat.Unit
				local swirl = Vector3.new(-inward.Z, 0, inward.X) * 0.6
				item.pos += (inward + swirl).Unit * speed * dt
			end
			local bob = math.sin(t * 1.6 + item.phase) * 0.15
			item.model:PivotTo(CFrame.new(item.pos + Vector3.new(0, bob, 0)) * CFrame.Angles(math.sin(t + item.phase) * 0.12, t * item.spin + item.phase, 0))
			if dist < Config.HOLE_RADIUS - 6 then
				item.sinking = 0.01
				sparkle(item.pos + Vector3.new(0, 0.5, 0))
			end
		end
	end
end)

return Lake
