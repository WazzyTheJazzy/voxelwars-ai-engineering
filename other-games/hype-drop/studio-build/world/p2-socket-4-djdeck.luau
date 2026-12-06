-- HYPE DROP Phase 2 socketing, chunk 4: ServerStorage.Templates.Booth.DJDeck (DeckBody + JogL + JogR). No GearPreview copy (not gear).
-- Run through execute_luau (Edit). Needs the Meshy imports in Workspace: "deck.DeckBody" (MeshId 118873045391514), "deck.Jog" (84529716427820).
-- Idempotent while the imports exist. Template frame: origin = the deck's BOTTOM CENTRE, +Y up, front = +Z (crowd). Measured with
-- EditableMesh top-down ray scans after fitting DeckBody to exactly 8 x 4 x 3 (per-axis factors 8.363 / 8.389 / 7.150, all within 15% of uniform):
--   * main top surface at y 3.58..3.65, peak plateau 3.64-3.65 (heights 4.0 are the mixer knobs and faders); rim steps 3.1-3.2; the bbox top 4.0 is NOT the surface
--   * two round wells (elliptical after the Z squash), floor at y 2.80 (0.8 deep): left x -3.23..-1.32, right x +1.33..+3.23, both z -0.77..+0.77,
--     so the well centres are x +-2.28, z 0 (C1/C4 said x +-2.5; C4's world z -25 is 0.5 behind the deck centre, the wells are centred on it)
--   * Jog: scale 2.0888 -> 2.000 x 0.183 x 2.004. Platter top 0.075 above the jog bottom, spindle 0.183. The 2.0 disc is wider than the
--     1.91 x 1.54 well opening, so it is seated ON the top surface over the well: centre y 3.65 + 0.1 = 3.75 (C4's "0.1 above the top surface";
--     the first build used 3.60/3.70 and the 6b check showed the surface poking 0.04 through the disc, so the plateau top 3.65 is used).
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ServerStorage = game:GetService("ServerStorage")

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
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Automatic
	p.DoubleSided = false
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

local booth = folder(folder(ServerStorage, "Templates"), "Booth")
local old = booth:FindFirstChild("DJDeck")
if old then old:Destroy() end

local srcDeck = importMesh("deck.DeckBody")
local srcJog = importMesh("deck.Jog")

local model = Instance.new("Model")
model.Name = "DJDeck"

local deckSize = Vector3.new(8, 4, 3)
local deck = meshPart(srcDeck, "DeckBody", deckSize, CFrame.new(0, deckSize.Y / 2, 0) * FACE_PLUS_Z)
deck.Parent = model

local jogSize = srcJog.Size * (2 / srcJog.Size.X)
local TOP_SURFACE = 3.65 -- measured top of the main surface plateau above the deck bottom
local WELL_X = 2.28 -- measured well centres
for _, spec in ipairs({ { "JogL", -WELL_X }, { "JogR", WELL_X } }) do
	local jog = meshPart(srcJog, spec[1], jogSize, CFrame.new(spec[2], TOP_SURFACE + 0.1, 0) * FACE_PLUS_Z)
	jog.Parent = model
end

model.PrimaryPart = deck
deck.PivotOffset = deck.CFrame:Inverse() * CFrame.new()
model.WorldPivot = CFrame.new()
model.Parent = booth

-- GOTCHA: MeshPart.CollisionFidelity is silently ignored outside Workspace: set it with the model in Workspace, then move back.
model.Parent = workspace
for _, d in ipairs(model:GetDescendants()) do
	if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
end
task.wait(0.3)
model.Parent = booth

local out = {}
local n, box = 0, 0
for _, d in ipairs(model:GetDescendants()) do
	if d:IsA("BasePart") then
		n += 1
		out[#out + 1] = string.format("  %s size=(%.3f,%.3f,%.3f) pos=(%.3f,%.3f,%.3f)", d.Name, d.Size.X, d.Size.Y, d.Size.Z, d.Position.X, d.Position.Y, d.Position.Z)
	end
	if d:IsA("MeshPart") and d.CollisionFidelity == Enum.CollisionFidelity.Box then box += 1 end
end
local pv = model:GetPivot().Position
table.insert(out, 1, string.format("%s parts=%d meshBox=%d pivot=(%.3f,%.3f,%.3f) primary=%s", model:GetFullName(), n, box, pv.X, pv.Y, pv.Z, model.PrimaryPart.Name))
return table.concat(out, "\n")
