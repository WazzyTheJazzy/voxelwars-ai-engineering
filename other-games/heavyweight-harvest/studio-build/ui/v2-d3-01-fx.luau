assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-01-fx.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit; refuses to run twice)
-- Two FX templates in ReplicatedStorage.Assets.Fx, pooled like the Drop 1/2 ones: an Attachment holding emitters that ship
-- Enabled false. CountrysideLife attaches copies through Fx.attach (the copy's emitters go Enabled at the template Rate).
-- Assets.Fx is outside Workspace.Map, so these are permanent and need no D3 mark (CountrysideLife is quiet in the Drop 2 layout).
--   ChimneySmoke: a thin, warm-grey wisp. Fx.attach puts it at each ChimneyTop (its own CFrame is ignored). Rate 2 (B8: chimney 2/s).
--   PondRipple:   soft, flat rings on the water. Fx.attach puts it on each Duck part at THIS template's CFrame, so its Position is the
--                 waterline: the Duck union is 1.5 tall with its centre 0.75 above the model pivot, and the pond's surface sits 0.5
--                 below that centre; -0.46 keeps the rings just above the water. Rate 1 per duck (B8: ripples 3/s for three ducks).
-- Textures: engine built-ins only (rbxasset://textures/particles/smoke_main.dds as CartDust and ScaleDust use, and
-- explosion01_shockwave_main.dds, the engine's soft ring).
local fx = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("Fx")
assert(fx:FindFirstChild("ChimneySmoke") == nil, "ChimneySmoke exists")
assert(fx:FindFirstChild("PondRipple") == nil, "PondRipple exists")

local function ns(points: { { number } }): NumberSequence
	local keys = {}
	for _, p in points do
		table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0))
	end
	return NumberSequence.new(keys)
end

-- ChimneySmoke ---------------------------------------------------------------------------------------------------------------------------
local smoke = Instance.new("Attachment")
smoke.Name = "ChimneySmoke"
smoke:SetAttribute("BurstDefault", 0)
smoke:SetAttribute("Emission", "Point")
smoke:SetAttribute("Use", "ambient: CountrysideLife Fx.attach at each ChimneyTop (Rate 2); never burst")
local wisp = Instance.new("ParticleEmitter")
wisp.Name = "Smoke"
wisp.Enabled = false
wisp.Rate = 2
wisp.Lifetime = NumberRange.new(4.5, 5.5)
wisp.Speed = NumberRange.new(1.3, 1.9)
wisp.SpreadAngle = Vector2.new(7, 7)
wisp.EmissionDirection = Enum.NormalId.Top
wisp.Acceleration = Vector3.new(-0.35, 0.15, 0.25) -- leans the way the fair's leaves drift (DriftLeaves: -X, +Z)
wisp.Drag = 0.35
wisp.Size = ns({ { 0, 0.8, 0.1 }, { 0.45, 2, 0.2 }, { 1, 3.2, 0.3 } })
wisp.Transparency = ns({ { 0, 1 }, { 0.1, 0.5 }, { 0.6, 0.72 }, { 1, 1 } })
wisp.Color = ColorSequence.new(Color3.fromHex("#ddd7cb"), Color3.fromHex("#c2bbb0"))
wisp.LightEmission = 0
wisp.LightInfluence = 0.9
wisp.Texture = "rbxasset://textures/particles/smoke_main.dds"
wisp.Orientation = Enum.ParticleOrientation.FacingCamera
wisp.Rotation = NumberRange.new(0, 360)
wisp.RotSpeed = NumberRange.new(-15, 15)
wisp.LockedToPart = false
wisp.VelocityInheritance = 0
wisp.ZOffset = 0
wisp:SetAttribute("BurstShare", 1)
wisp.Parent = smoke
smoke.Parent = fx

-- PondRipple -----------------------------------------------------------------------------------------------------------------------------
local ripple = Instance.new("Attachment")
ripple.Name = "PondRipple"
ripple.CFrame = CFrame.new(0, -0.46, 0) -- the waterline under a Duck part's centre (read by CountrysideLife as the offset)
ripple:SetAttribute("BurstDefault", 0)
ripple:SetAttribute("Emission", "Point")
ripple:SetAttribute("Use", "ambient: CountrysideLife Fx.attach on each Duck part at this template's CFrame (the waterline); Rate 1; never burst")
local ring = Instance.new("ParticleEmitter")
ring.Name = "Ring"
ring.Enabled = false
ring.Rate = 1
ring.Lifetime = NumberRange.new(2.4, 3)
ring.Speed = NumberRange.new(0.02, 0.02) -- a hair upward, so VelocityPerpendicular lays every ring flat on the water
ring.SpreadAngle = Vector2.new(0, 0)
ring.EmissionDirection = Enum.NormalId.Top
ring.Acceleration = Vector3.zero
ring.Drag = 0
ring.Size = ns({ { 0, 2 }, { 1, 6 } }) -- the texture's ring spans about 0.45 of the quad: from about 0.9 to 2.7 studs across
ring.Transparency = ns({ { 0, 0.75 }, { 0.15, 0.35 }, { 1, 1 } })
ring.Color = ColorSequence.new(Color3.fromHex("#f2fbff"))
ring.LightEmission = 0.2
ring.LightInfluence = 0.6
ring.Texture = "rbxasset://textures/particles/explosion01_shockwave_main.dds"
ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
ring.Rotation = NumberRange.new(0, 360)
ring.RotSpeed = NumberRange.new(0, 0)
ring.LockedToPart = false -- the rings stay where they formed, so a swimming duck leaves a short wake
ring.VelocityInheritance = 0
ring.ZOffset = 0
ring:SetAttribute("BurstShare", 1)
ring.Parent = ripple
ripple.Parent = fx

return string.format("v2-d3-01-fx: %s (%d emitter), %s (%d emitter) at %s", smoke:GetFullName(), #smoke:GetChildren(), ripple:GetFullName(), #ripple:GetChildren(), tostring(ripple.Position))
