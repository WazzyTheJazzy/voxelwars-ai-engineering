assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 07: ReplicatedStorage.Assets.Fx.DuckHop (the
-- Fx.burst template: an Attachment, emitters Enabled false, BurstDefault 6, BurstShare per emitter) and Assets.Ui.DuckPeep
-- (Enabled false: the hidden duckling's call shown as a little bubble, since report 222 found no licensed peep to hear).
-- Not built (scope cut 2026-10-24): GustStreaks (S2 Kite Hill), CheerPuff (S4 cheer). Needs v2-d5-00-kit for DuckPeep.
local K = _G.XDKit
assert(K, "run v2-d5-00-kit.luau first")
local C, F = K.C, K.F
local RS = game:GetService("ReplicatedStorage")
local fx, ui = RS.Assets.Fx, RS.Assets.Ui
assert(fx:FindFirstChild("DuckHop") == nil and ui:FindFirstChild("DuckPeep") == nil, "already built")
local a = Instance.new("Attachment")
a.Name = "DuckHop"
a:SetAttribute("BurstDefault", 6)
a:SetAttribute("Emission", "Point")
a:SetAttribute("Use", "a duckling hops into your line (at its feet; 6 at most): a soft puff and two bits of yellow down")
local puff = Instance.new("ParticleEmitter")
puff.Name = "Puff"
puff.Enabled = false
puff.Texture = "rbxasset://textures/particles/smoke_main.dds"
puff.Rate = 4
puff.Lifetime = NumberRange.new(0.4, 0.7)
puff.Speed = NumberRange.new(1.5, 3)
puff.SpreadAngle = Vector2.new(70, 70)
puff.Acceleration = Vector3.new(0, -2, 0)
puff.Drag = 3
puff.Size = NumberSequence.new(0.3, 0.9)
puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.6, 0.55), NumberSequenceKeypoint.new(1, 1) })
puff.Color = ColorSequence.new(Color3.fromHex("#e9dcc0"), Color3.fromHex("#d9c9a2"))
puff.Rotation = NumberRange.new(0, 360)
puff.RotSpeed = NumberRange.new(-40, 40)
puff.LightEmission = 0
puff.LightInfluence = 0.6
puff.EmissionDirection = Enum.NormalId.Top
puff:SetAttribute("BurstShare", 0.67)
puff.Parent = a
local down = Instance.new("ParticleEmitter")
down.Name = "Down"
down.Enabled = false
down.Texture = "rbxasset://textures/particles/SquareParticle.png"
down.Rate = 2
down.Lifetime = NumberRange.new(0.8, 1.2)
down.Speed = NumberRange.new(2, 3.5)
down.SpreadAngle = Vector2.new(50, 50)
down.Acceleration = Vector3.new(0, -3, 0)
down.Drag = 2
down.Size = NumberSequence.new(0.12, 0.08)
down.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) })
down.Color = ColorSequence.new(Color3.fromHex("#f5cf3d"))
down.Rotation = NumberRange.new(0, 360)
down.RotSpeed = NumberRange.new(-120, 120)
down.LightEmission = 0
down.LightInfluence = 0.5
down.EmissionDirection = Enum.NormalId.Top
down:SetAttribute("BurstShare", 0.33)
down.Parent = a
a.Parent = fx
local b = Instance.new("BillboardGui")
b.Name = "DuckPeep"
b.Enabled = false
b.Size = UDim2.fromOffset(104, 46)
b.SizeOffset = Vector2.new(0, 0.5)
b.StudsOffset = Vector3.new(0, 1.6, 0)
b.MaxDistance = 40
b.AlwaysOnTop = false
b.LightInfluence = 0
b.ResetOnSpawn = false
b.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
K.new("UIScale", { Name = "PopScale", Scale = 1 }, b)
local tail = K.frame("Tail", b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(12, 12), Rotation = 45, BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 1 })
K.stroke(tail, 2.5, C.brown)
local card = K.frame("Card", b, { Size = UDim2.new(1, 0, 1, -8), BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 2 })
K.corner(card, 0, 12)
K.stroke(card, 2.5, C.brown)
K.image("Picture", card, K.IDS.Duckling, "Items.Duckling", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(30, 30), ZIndex = 3 })
K.label("Label", card, "Peep!", F.NH, 16, 16, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 38, 0.5, 0), Size = UDim2.new(1, -42, 1, -6),
	TextScaled = false, TextWrapped = false, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })
K.frame("TailCover", b, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -11), Size = UDim2.fromOffset(11, 5), BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 3 })
b.Parent = ui
return "Assets.Fx.DuckHop and Assets.Ui.DuckPeep built (both off)"
