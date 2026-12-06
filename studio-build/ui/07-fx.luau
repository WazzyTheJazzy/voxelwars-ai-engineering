-- VoxelWars UI replay, chunk 07: ReplicatedStorage.Assets.Fx templates (experience-designer). Standalone (no 00 needed).
-- Each template is an Attachment holding ParticleEmitters with Enabled = false. Bursts: clone once into a pool,
-- parent the Attachment where the moment happens, call emitter:Emit(emitter:GetAttribute("EmitCount")).
-- Loops (LeafFall, PortalShimmer, DropTrail_*): clone and set Enabled = true; at most 2 LeafFall on screen.
-- Textures are engine defaults (rbxasset://textures/particles/*); attribute TextureKey names the drawn icon
-- (art/icons) that MetaUI may swap in once the Game Master uploads it. Every burst <= 40 particles.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local fx = assets:FindFirstChild("Fx")
if fx then fx:Destroy() end
fx = Instance.new("Folder")
fx.Name = "Fx"

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local function cs(a: Color3, b: Color3?): ColorSequence
	return if b then ColorSequence.new(a, b) else ColorSequence.new(a)
end
local function ns(a: number, b: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b) })
end
local function hex(h: string): Color3 return Color3.fromHex(h) end

local function emitter(parent: Instance, name: string, props: { [string]: any }, emitCount: number?, textureKey: string?)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Enabled = false
	e.Rate = 0
	e.Texture = SPARK
	e.LockedToPart = false
	for k, v in props do (e :: any)[k] = v end
	if emitCount then e:SetAttribute("EmitCount", emitCount) end
	if textureKey then e:SetAttribute("TextureKey", textureKey) end
	e.Parent = parent
	return e
end
local function template(name: string, kind: string, note: string): Attachment
	local a = Instance.new("Attachment")
	a.Name = name
	a:SetAttribute("Kind", kind) -- "Burst" or "Loop"
	a:SetAttribute("Note", note)
	a.Parent = fx
	return a
end

-- CrateBurst: lid bursts at 1.4 s; MetaUI tints Color to the rarity colour. 30 particles.
local cb = template("CrateBurst", "Burst", "CrateReveal 1.4 s, tint Color to the rarity")
emitter(cb, "Burst", {
	Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(14, 22), SpreadAngle = Vector2.new(180, 180),
	Size = ns(0.6, 0), Transparency = ns(0, 1), Color = cs(Color3.new(1, 1, 1)), LightEmission = 0.6, Drag = 4,
	Acceleration = Vector3.new(0, -12, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-180, 180),
}, 30)

-- RaritySparkle: Legendary and Mythic reveals, around the item. 16 particles.
local rs = template("RaritySparkle", "Burst", "Legendary and up, after the item rises")
emitter(rs, "Sparkle", {
	Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(180, 180),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(1, 0) }),
	Color = cs(hex("#ffb02e"), hex("#fff2c0")), LightEmission = 1, Drag = 2,
}, 16)

-- Confetti: LevelUp and Victory. Three colours x 8 = 24 particles.
local cf = template("Confetti", "Burst", "LevelUp and Victory; emit all three emitters")
for _, row in { { "Gold", "#f5c033" }, { "Green", "#5fd35a" }, { "Pink", "#ff5a8a" } } do
	emitter(cf, "Confetti_" .. row[1], {
		Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(18, 26), SpreadAngle = Vector2.new(35, 35),
		Acceleration = Vector3.new(0, -20, 0), Drag = 1.5, Size = ns(0.35, 0.3), Transparency = ns(0, 0.2),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-220, 220), Color = cs(hex(row[2])),
		EmissionDirection = Enum.NormalId.Top,
	}, 8, "Fx_Confetti")
end

-- LevelUpRing: gold rise around the player on level-up. 20 particles.
local lr = template("LevelUpRing", "Burst", "LevelUp, at the HumanoidRootPart")
emitter(lr, "Ring", {
	Lifetime = NumberRange.new(0.8, 1.2), Speed = NumberRange.new(8, 12), SpreadAngle = Vector2.new(25, 25),
	EmissionDirection = Enum.NormalId.Top, Size = ns(0.5, 0), Color = cs(hex("#f5c033"), hex("#fff2c0")),
	LightEmission = 0.8, Drag = 3,
}, 20)

-- StatueDust: new champion statue swap (signature moment 2). 24 particles.
local sd = template("StatueDust", "Burst", "LeaderboardRow statue swap")
emitter(sd, "Dust", {
	Texture = SMOKE, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(80, 80),
	EmissionDirection = Enum.NormalId.Top, Size = ns(1.2, 2.2), Transparency = ns(0.3, 1), Color = cs(hex("#d9c9a8")),
	Drag = 3,
}, 24)

-- LeafFall: ambient loop under the hub trees (world life). Calm: 1.5 leaves a second.
local lf = template("LeafFall", "Loop", "Hub trees; at most 2 enabled on screen")
emitter(lf, "Leaves", {
	Rate = 1.5, Lifetime = NumberRange.new(6, 9), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(60, 60),
	EmissionDirection = Enum.NormalId.Bottom, Acceleration = Vector3.new(0.3, -1.2, 0), Size = ns(0.35, 0.3),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), Color = cs(hex("#e8742a"), hex("#f5b82e")),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) }),
}, nil, "Fx_Leaf")

-- PortalShimmer: ArenaPortal face loop.
local ps = template("PortalShimmer", "Loop", "ArenaPortal face")
emitter(ps, "Shimmer", {
	Rate = 6, Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(0.5, 1), SpreadAngle = Vector2.new(180, 180),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.4), NumberSequenceKeypoint.new(1, 0) }),
	Color = cs(hex("#b26cff"), hex("#e2c8ff")), LightEmission = 1,
})

-- DropTrail_<ItemId>: drop-in trails (Locker slot DropTrail), loop while the player falls into a match.
for _, row in {
	{ "Trail_Leaves", "#e8742a", "#f5b82e", SMOKE, "Fx_Leaf" }, { "Trail_Sparks", "#f5c033", "#ffffff", SPARK, nil },
	{ "Trail_Emerald", "#2fcf72", "#b8ffd8", SPARK, nil }, { "Trail_Ember", "#ff7a2e", "#c9442a", SPARK, nil },
	{ "Trail_Void", "#7a4fd0", "#1d1030", SMOKE, nil },
} do
	local t = template("DropTrail_" .. row[1], "Loop", "Locker DropTrail " .. row[1] .. ", on the HumanoidRootPart")
	emitter(t, "Trail", {
		Texture = row[4], Rate = 18, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(0.5, 1.5),
		SpreadAngle = Vector2.new(25, 25), EmissionDirection = Enum.NormalId.Top, Size = ns(0.6, 0),
		Transparency = ns(0.1, 1), Color = cs(hex(row[2]), hex(row[3])), LightEmission = 0.5,
	}, nil, row[5])
end

fx.Parent = assets
local n, e = 0, 0
for _, c in fx:GetChildren() do
	n += 1
	for _, d in c:GetChildren() do if d:IsA("ParticleEmitter") then e += 1 end end
end
return string.format("Fx templates=%d emitters=%d", n, e)
