assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 08: ReplicatedStorage.Assets.Fx.GustStreaks and
-- CheerPuff (architecture 239 section 6.5), in the house template form Fx.luau reads: an Attachment holding emitters with
-- Enabled false, BurstDefault on the attachment, BurstShare on each emitter; engine textures only (as the 18 shipped templates).
--   GustStreaks: white wind streaks round your own kite while a gust lasts, at most 6 a second (Kite.GustStreaksPerSecond):
--     Fx.attach("GustStreaks", sail, CFrame.identity, Balance.Kite.GustStreaksPerSecond) at the gust's start, Fx.release at its
--     end. It streams along the attachment's +Z (EmissionDirection Back): on the kite's Sail that is downwind (+X), since the
--     kite's front (-Z) faces the flyer upwind. Never a burst (BurstDefault 0).
--   CheerPuff: a soft puff and a few paper bits over a cheering spectator's head, 12 at most: Fx.burst("CheerPuff", head + up 2)
--     (row 38). Half cream puffs, a quarter gold bits, a quarter red bits.
local fx = game:GetService("ReplicatedStorage").Assets.Fx
local built = {}
local function emitter(parent: Instance, name: string, props: { [string]: any }, share: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Enabled = false
	for k, v in props do
		(e :: any)[k] = v
	end
	e:SetAttribute("BurstShare", share)
	e.Parent = parent
	return e
end
if fx:FindFirstChild("GustStreaks") == nil then
	local a = Instance.new("Attachment")
	a.Name = "GustStreaks"
	a:SetAttribute("BurstDefault", 0)
	a:SetAttribute("Emission", "Point")
	a:SetAttribute("Use", "a gust at Kite Hill: Fx.attach on your own kite's Sail (identity), streaks downwind, 6 a second at most; never burst")
	emitter(a, "Streaks", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Rate = 6,
		Lifetime = NumberRange.new(0.5, 0.8),
		Speed = NumberRange.new(26, 34),
		SpreadAngle = Vector2.new(30, 30),
		EmissionDirection = Enum.NormalId.Back,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Squash = NumberSequence.new(2.2),
		Size = NumberSequence.new(0.9, 0.5),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.35), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(Color3.fromHex("#ffffff"), Color3.fromHex("#e3f3fc")),
		LightEmission = 0.5,
		LightInfluence = 0.3,
		Drag = 1,
	}, 1)
	a.Parent = fx
	table.insert(built, "GustStreaks")
end
if fx:FindFirstChild("CheerPuff") == nil then
	local a = Instance.new("Attachment")
	a.Name = "CheerPuff"
	a:SetAttribute("BurstDefault", 12)
	a:SetAttribute("Emission", "Point")
	a:SetAttribute("Use", "a spectator's cheer (S4, row 38): over the cheerer's head, 12 at most: a soft puff and gold and red paper bits")
	emitter(a, "Puff", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Rate = 4,
		Lifetime = NumberRange.new(0.6, 0.9),
		Speed = NumberRange.new(2, 4),
		SpreadAngle = Vector2.new(60, 60),
		EmissionDirection = Enum.NormalId.Top,
		Acceleration = Vector3.new(0, 1, 0),
		Drag = 2,
		Size = NumberSequence.new(0.6, 1.3),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.6, 0.6), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(Color3.fromHex("#fff3dc")),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-30, 30),
		LightEmission = 0,
		LightInfluence = 0.6,
	}, 0.5)
	for _, c in { { "BitsGold", "#f2c230" }, { "BitsRed", "#c8473a" } } do
		emitter(a, c[1], {
			Texture = "rbxasset://textures/particles/SquareParticle.png",
			Rate = 2,
			Lifetime = NumberRange.new(1, 1.4),
			Speed = NumberRange.new(5, 8),
			SpreadAngle = Vector2.new(50, 50),
			EmissionDirection = Enum.NormalId.Top,
			Acceleration = Vector3.new(0, -7, 0),
			Drag = 1.5,
			Size = NumberSequence.new(0.22, 0.16),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) }),
			Color = ColorSequence.new(Color3.fromHex(c[2])),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-180, 180),
			LightEmission = 0,
			LightInfluence = 0.4,
		}, 0.25)
	end
	a.Parent = fx
	table.insert(built, "CheerPuff")
end
local out = {}
for _, n in { "GustStreaks", "CheerPuff" } do
	local a = fx:FindFirstChild(n)
	local list = {}
	for _, e in a:GetChildren() do
		if e:IsA("ParticleEmitter") then
			table.insert(list, string.format("%s(rate %d, share %.2f, enabled %s)", e.Name, e.Rate, e:GetAttribute("BurstShare"), tostring(e.Enabled)))
		end
	end
	table.insert(out, string.format("%s BurstDefault %s: %s", n, tostring(a:GetAttribute("BurstDefault")), table.concat(list, ", ")))
end
return "built now: " .. (if #built > 0 then table.concat(built, ", ") else "nothing") .. "\n" .. table.concat(out, "\n")
