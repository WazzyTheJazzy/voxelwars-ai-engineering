-- HYPE DROP pilot P8 chunk 1: socket Templates.Gear.speakers from the imported Stack and Cone meshes.
-- Run through execute_luau (Edit). Sources: Workspace["speakers.Stack"] and Workspace["speakers.Cone"]
-- (the names contain a literal dot). Idempotent: rebuilds the template and the GearPreview copy.
-- Findings baked in (measured with screen_capture and ray scans, see report):
--   * both meshes face -Z as imported, so every part is rotated 180 degrees about Y (front = +Z)
--   * Stack scale 4.5 / 0.5474 = 8.2212 (uniform), Size 4.50 x 7.836 x 3.878
--   * round recess centre (-0.05, 5.50), diameter about 2.3, panel front at z +1.81
--   * Cone scale 2.4 (uniform): Size 2.298 x 2.286 x 1.070; centre z 1.27 so the front is flush at z 1.805
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local STACK_WIDTH = 4.5
local CONE_SCALE = 2.4
local STACK_X = 9
local CONE_OFFSET = Vector3.new(-0.05, 5.5, 1.27) -- from the stack centre column, base y 0, in template space
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)

local stackSrc = workspace:FindFirstChild("speakers.Stack").Node0_Node.Node0
local coneSrc = workspace:FindFirstChild("speakers.Cone").Node0_Node.Node0

local function folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local function applyA2(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Automatic
	p.DoubleSided = false
end

local templates = folder(ServerStorage, "Templates")
local gear = folder(templates, "Gear")
local old = gear:FindFirstChild("speakers")
if old then old:Destroy() end

local model = Instance.new("Model")
model.Name = "speakers"

local stackK = STACK_WIDTH / stackSrc.Size.X
local stackSize = stackSrc.Size * stackK

local function makeStack(name, x)
	local p = stackSrc:Clone()
	p.Name = name
	p.Size = stackSize
	p.CFrame = CFrame.new(x, stackSize.Y / 2, 0) * FACE_PLUS_Z
	applyA2(p)
	local cable = Instance.new("Attachment")
	cable.Name = "CableTop"
	cable.CFrame = CFrame.new(0, stackSize.Y / 2, 0)
	cable.Parent = p
	p.Parent = model
	return p
end

local function makeCone(name, x)
	local p = coneSrc:Clone()
	p.Name = name
	p.Size = coneSrc.Size * CONE_SCALE
	p.CFrame = CFrame.new(x + CONE_OFFSET.X, CONE_OFFSET.Y, CONE_OFFSET.Z) * FACE_PLUS_Z
	applyA2(p)
	p:SetAttribute("BaseSize", p.Size)

	local fx = Instance.new("Attachment")
	fx.Name = "Fx_Ripple"
	fx.CFrame = CFrame.new(0, 0, -p.Size.Z / 2) -- cone-local -Z is world +Z (front face centre)
	fx.Parent = p

	local e = Instance.new("ParticleEmitter")
	e.Name = "Ripple"
	e.Color = ColorSequence.new(Color3.fromHex("2EF2FF"))
	e.LightEmission = 1
	e.Rate = 0
	e.Lifetime = NumberRange.new(0.4, 0.6)
	e.Speed = NumberRange.new(0)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 3) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Orientation = Enum.ParticleOrientation.FacingCamera -- P9: VelocityPerpendicular with Speed 0 renders nothing
	e.EmissionDirection = Enum.NormalId.Front
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Enabled = false
	e.Parent = fx

	p.Parent = model
	return p
end

local stackL = makeStack("StackL", -STACK_X)
local stackR = makeStack("StackR", STACK_X)
makeCone("ConeL", -STACK_X)
makeCone("ConeR", STACK_X)

local hum = Instance.new("Sound")
hum.Name = "SpeakerHum"
hum.SoundId = ""
hum.Volume = 0.3
hum.Looped = true
hum.RollOffMaxDistance = 60
hum.Parent = stackL

-- pivot: Anchor_speakers (centre x, floor y) = local origin. With a PrimaryPart the model pivot is
-- PrimaryPart.CFrame * PivotOffset, so the offset puts the pivot at the origin.
model.PrimaryPart = stackL
stackL.PivotOffset = stackL.CFrame:Inverse() * CFrame.new(0, 0, 0)
model.WorldPivot = CFrame.new(0, 0, 0)
model.Parent = gear

local assets = folder(ReplicatedStorage, "Assets")
local preview = folder(assets, "GearPreview")
local oldPrev = preview:FindFirstChild("speakers")
if oldPrev then oldPrev:Destroy() end
local copy = model:Clone()
copy.Parent = preview

-- GOTCHA: MeshPart.CollisionFidelity assignments are silently ignored (stays Default) while the part is outside
-- Workspace (parent nil, ServerStorage, ReplicatedStorage). Set it with the model temporarily in Workspace.
for _, pair in ipairs({ { model, gear }, { copy, preview } }) do
	local m, home = pair[1], pair[2]
	m.Parent = workspace
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
	end
	task.wait(0.2)
	m.Parent = home
end

return string.format("template parts=%d pivot=%s preview parts=%d stackSize=%s",
	#model:GetDescendants(), tostring(model:GetPivot().Position), #copy:GetDescendants(), tostring(stackSize))
