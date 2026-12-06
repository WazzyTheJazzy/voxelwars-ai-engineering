-- HYPE DROP Phase 2 socketing, chunk 2: ServerStorage.Templates.Gear lasers, ledpanels, jumbotrons (+ GearPreview copies).
-- Run through execute_luau (Edit). Needs the Meshy imports in Workspace (names contain a literal dot):
--   "lasers.Body" (MeshId 96274498930661), "ledpanels.LedFrame" (134515020022084), "jumbotrons.JumboFrame" (106764168073845).
-- Idempotent while the imports exist. Template frame: origin = the gear anchor, +Y up, front = +Z. Measured with EditableMesh
-- ray scans of the imported meshes (and a texture read for the painted laser apertures):
--   * lasers: scale 6.4397 (Z-limited by C1's 3.5) -> Body 6.166 x 2.490 x 3.500, pivot = the body centre (voxel asset map:
--     "Anchor_lasers = the centre of the body"), rotated 180 deg. The front plane is z +1.75; the painted dark panel with the six round
--     apertures spans x -2.5..+2.5 (= Heads' 5 studs), centred at y 0, apertures at x +-0.41 / +-1.23 / +-2.05 (spacing 0.82).
--     Heads (Neon, 5 x 0.5 x 0.5) sits in front of the panel (z 1.65..2.15); the six Beam attachments are on its front face.
--   * ledpanels: scale 8.049 -> frame 4.500 x 7.667 x 1.113 (base y 0). The screen opening is 3.40 wide x 6.44 tall (NOT C1's 4 x 8),
--     recessed 0.21 behind the front plane; the Screen Part (3.40 x 6.44 x 0.5) front face sits 0.05 in front of the recess floor.
--   * jumbotrons: scale 7.687 -> frame 4.500 x 7.323 x 1.146 (base y 0; the top 0.36 is the hanging eyelet). Opening 3.40 x 5.80, centre
--     0.12 below the frame centre, recess 0.42 deep; Screen Part 3.38 x 5.78 x 0.5 with its front 0.05 in front of the recess floor.
--     Frame back plane at z -0.5 (the frames' backs rest on the truss fronts, voxel asset map).
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)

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
	if p:IsA("MeshPart") then
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = Enum.RenderFidelity.Automatic
		p.DoubleSided = false
	end
end

local function importMesh(importName)
	local imp = workspace:FindFirstChild(importName)
	assert(imp, "missing import " .. importName)
	for _, d in ipairs(imp:GetDescendants()) do
		if d:IsA("MeshPart") then return d end
	end
	error("no MeshPart inside " .. importName)
end

local function meshPart(src, name, size, cf)
	local p = src:Clone()
	p.Name = name
	p.Size = size
	p.CFrame = cf
	applyA2(p)
	return p
end

local function plainPart(name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	applyA2(p)
	return p
end

local function attach(parent, name, worldCF)
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = parent.CFrame:ToObjectSpace(worldCF)
	a.Parent = parent
	return a
end

local function destroyOld(id)
	local gear = folder(folder(ServerStorage, "Templates"), "Gear")
	local preview = folder(folder(ReplicatedStorage, "Assets"), "GearPreview")
	local a = gear:FindFirstChild(id)
	if a then a:Destroy() end
	local b = preview:FindFirstChild(id)
	if b then b:Destroy() end
end

local function finishGear(model, primary)
	model.PrimaryPart = primary
	primary.PivotOffset = primary.CFrame:Inverse() * CFrame.new()
	model.WorldPivot = CFrame.new()
	local gear = folder(folder(ServerStorage, "Templates"), "Gear")
	local preview = folder(folder(ReplicatedStorage, "Assets"), "GearPreview")
	model.Parent = gear
	local copy = model:Clone()
	copy.Parent = preview
	return { { model, gear }, { copy, preview } }
end

local COLOR = {
	magenta = Color3.fromHex("FF3DA8"), cyan = Color3.fromHex("2EF2FF"), violet = Color3.fromHex("8A5CFF"),
	gold = Color3.fromHex("FFD34D"), white = Color3.fromHex("F2EEFF"), floor = Color3.fromHex("1E1236"),
	ink = Color3.fromHex("0B0716"), truss = Color3.fromHex("4A4066"),
}

local homes = {}

-- ===================================================================== lasers
destroyOld("lasers")
do
	local src = importMesh("lasers.Body")
	local k = math.min(6.5 / src.Size.X, 2.5 / src.Size.Y, 3.5 / src.Size.Z)
	local size = src.Size * k
	local model = Instance.new("Model")
	model.Name = "lasers"

	local body = meshPart(src, "Body", size, CFrame.new(0, 0, 0) * FACE_PLUS_Z)
	body.Parent = model

	local frontZ = size.Z / 2 -- 1.75
	local heads = plainPart("Heads", Vector3.new(5, 0.5, 0.5), CFrame.new(0, 0, frontZ + 0.15), COLOR.cyan, Enum.Material.Neon)
	heads.Parent = model

	local xs = { -2.05, -1.23, -0.41, 0.41, 1.23, 2.05 }
	for i, x in ipairs(xs) do
		local a = attach(heads, "Beam" .. i, CFrame.new(x, 0, frontZ + 0.4))
		local beam = Instance.new("Beam") -- LaserBeams style; Attachment1 wired to Booth<i>.AnchorRoot.LaserTarget<i> by StageService
		beam.Name = "LaserBeam" .. i
		beam.Attachment0 = a
		beam.Attachment1 = nil
		beam.Color = ColorSequence.new(i % 2 == 1 and COLOR.cyan or COLOR.magenta)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0 = 0.3
		beam.Width1 = 0.3
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Enabled = false
		beam.Parent = heads
	end

	local spot = Instance.new("SpotLight")
	spot.Name = "LaserSpot"
	spot.Face = Enum.NormalId.Front -- Body is rotated 180 deg about Y: its local -Z (Front) is world +Z, toward the crowd
	spot.Angle = 55
	spot.Range = 28
	spot.Brightness = 2
	spot.Color = COLOR.cyan
	spot.Shadows = false
	spot.Enabled = false
	spot.Parent = body

	attach(body, "CableTop", CFrame.new(0, size.Y / 2, 0))

	for _, h in ipairs(finishGear(model, body)) do homes[#homes + 1] = h end
end

-- ===================================================================== ledpanels
destroyOld("ledpanels")
do
	local src = importMesh("ledpanels.LedFrame")
	local k = math.min(4.5 / src.Size.X, 8.5 / src.Size.Y, 1.2 / src.Size.Z)
	local size = src.Size * k
	local model = Instance.new("Model")
	model.Name = "ledpanels"

	local frames = {}
	for _, spec in ipairs({ { "FrameL", -7 }, { "FrameR", 7 } }) do
		local f = meshPart(src, spec[1], size, CFrame.new(spec[2], size.Y / 2, 0) * FACE_PLUS_Z)
		f.Parent = model
		frames[#frames + 1] = f
	end

	local FLOOR = size.Z / 2 - 0.21 -- recess floor (z from the frame centre)
	local SCREEN_Z = FLOOR + 0.05 - 0.25 -- screen front face 0.05 in front of the floor, 0.5 thick
	for i, spec in ipairs({ { "ScreenL", -7 }, { "ScreenR", 7 } }) do
		local s = plainPart(spec[1], Vector3.new(3.40, 6.44, 0.5), CFrame.new(spec[2], size.Y / 2, SCREEN_Z), COLOR.ink)
		s.Parent = model

		local gui = Instance.new("SurfaceGui")
		gui.Name = "PanelGui"
		gui.Face = Enum.NormalId.Back
		gui.LightInfluence = 0
		gui.Brightness = 1.2
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(340, 644)
		for b = 1, 12 do -- placeholder equaliser: StageFx sets the heights each beat
			local bar = Instance.new("Frame")
			bar.Name = string.format("Bar%02d", b)
			bar.AnchorPoint = Vector2.new(0, 1)
			bar.Position = UDim2.fromScale((b - 1) / 12 + 0.006, 0.98)
			bar.Size = UDim2.fromScale(1 / 12 - 0.012, 0.15 + 0.05 * ((b * 5) % 7))
			bar.BackgroundColor3 = COLOR.cyan
			bar.BorderSizePixel = 0
			bar.Parent = gui
		end
		gui.Parent = s
	end

	for _, f in ipairs(frames) do attach(f, "CableTop", CFrame.new(f.Position.X, size.Y, 0)) end

	for _, h in ipairs(finishGear(model, frames[1])) do homes[#homes + 1] = h end
end

-- ===================================================================== jumbotrons
destroyOld("jumbotrons")
do
	local src = importMesh("jumbotrons.JumboFrame")
	local k = math.min(4.5 / src.Size.X, 7.5 / src.Size.Y, 1.2 / src.Size.Z)
	local size = src.Size * k
	local frameZ = -0.5 + size.Z / 2 -- back plane at z -0.5
	local model = Instance.new("Model")
	model.Name = "jumbotrons"

	local frames = {}
	for _, spec in ipairs({ { "FrameL", -9.5 }, { "FrameR", 9.5 } }) do
		local f = meshPart(src, spec[1], size, CFrame.new(spec[2], size.Y / 2, frameZ) * FACE_PLUS_Z)
		f.Parent = model
		frames[#frames + 1] = f
	end

	local FLOOR = size.Z / 2 - 0.42 -- recess floor (z from the frame centre)
	local SCREEN_Z = frameZ + FLOOR + 0.05 - 0.25
	for _, spec in ipairs({ { "ScreenL", -9.5 }, { "ScreenR", 9.5 } }) do
		local s = plainPart(spec[1], Vector3.new(3.38, 5.78, 0.5), CFrame.new(spec[2] + 0.01, size.Y / 2 - 0.12, SCREEN_Z), COLOR.ink)
		s.Parent = model

		local gui = Instance.new("SurfaceGui")
		gui.Name = "JumboGui"
		gui.Face = Enum.NormalId.Back
		gui.LightInfluence = 0
		gui.Brightness = 1.2
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(338, 578)

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Name = "DisplayName"
		nameLabel.BackgroundTransparency = 1
		nameLabel.Position = UDim2.fromScale(0.05, 0.05)
		nameLabel.Size = UDim2.fromScale(0.9, 0.1)
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.Text = "DJ NAME"
		nameLabel.TextColor3 = COLOR.white
		nameLabel.TextScaled = false
		nameLabel.TextSize = 40
		nameLabel.Parent = gui

		local comboLabel = Instance.new("TextLabel")
		comboLabel.Name = "Combo"
		comboLabel.BackgroundTransparency = 1
		comboLabel.Position = UDim2.fromScale(0.05, 0.16)
		comboLabel.Size = UDim2.fromScale(0.9, 0.1)
		comboLabel.Font = Enum.Font.GothamBold
		comboLabel.Text = "COMBO x0"
		comboLabel.TextColor3 = COLOR.gold
		comboLabel.TextScaled = false
		comboLabel.TextSize = 40
		comboLabel.Parent = gui

		local headshot = Instance.new("ImageLabel")
		headshot.Name = "Headshot"
		headshot.BackgroundColor3 = COLOR.floor
		headshot.BorderSizePixel = 0
		headshot.Image = ""
		headshot.Position = UDim2.fromScale(0.25, 0.3)
		headshot.Size = UDim2.fromScale(0.5, 0.2913) -- square on the 338 x 578 canvas
		headshot.Parent = gui

		gui.Parent = s
	end

	for _, f in ipairs(frames) do attach(f, "CableTop", CFrame.new(f.Position.X, size.Y, frameZ)) end

	for _, h in ipairs(finishGear(model, frames[1])) do homes[#homes + 1] = h end
end

-- GOTCHA: MeshPart.CollisionFidelity is silently ignored outside Workspace: set it with each model in Workspace, then move back.
for _, pair in ipairs(homes) do
	local m = pair[1]
	m.Parent = workspace
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
	end
end
task.wait(0.3)
for _, pair in ipairs(homes) do pair[1].Parent = pair[2] end

local out = {}
for _, pair in ipairs(homes) do
	local m = pair[1]
	local n, box = 0, 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then n += 1 end
		if d:IsA("MeshPart") and d.CollisionFidelity == Enum.CollisionFidelity.Box then box += 1 end
	end
	local pv = m:GetPivot().Position
	out[#out + 1] = string.format("%s parts=%d meshBox=%d pivot=(%.3f,%.3f,%.3f) primary=%s", m:GetFullName(), n, box, pv.X, pv.Y, pv.Z, m.PrimaryPart.Name)
end
return table.concat(out, "\n")
