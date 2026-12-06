assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 3: ServerStorage.Templates.Venues.festival (Shell, Flags, FestoonLights).
-- Run through execute_luau (Edit). Needs the Meshy imports "festival.Shell" (MeshId 133795973882616), "festival.Flags" (108701021281525) and
-- "festival.FestoonLights" (118753059742304, untextured Neon) in Workspace. Idempotent while the imports exist: rebuilds only Templates.Venues.festival.
-- Frame: origin = booth back centre, +Y up from the stage floor, front = +Z. Every import faces -Z natively, so each mesh is turned 180 deg about Y.
-- Measured with EditableMesh ray scans (chunk 0b): the scaffold is an open truss frame, 22 x 16.06 x 3.00 at 22 wide (no squash needed, < 4); its
-- front-most plane (truss tubes) is at the front, the three fabric flats lie 0.3..0.6 behind it; the top truss runs y 13.95..16.06.
--   * Shell: natural depth 2.998, back plane at z -2.45 (0.05 inside the +-2.5 box, so float noise cannot trip the A3 item 6 bounding-box assert) -> front plane z +0.548.
--   * FestoonLights: native 21.023 x 0.947 x 0.408, Neon #FFD34D. RB12: its lit parts must sit at local y >= 15.6 (or within |x| 4.4..7.1 below that),
--     because the flown fireworks rack hangs in front of the facade from this venue on (x +-4.25, y 11.5..13.61, z +2.66..+4.94): bottom at y 15.65 (0.05 margin,
--     top 16.597), in front of the top truss at z +0.85.
--   * Flags: bunting 20 x 3.916 x 0.397 hung under the festoon, y 11.5..15.4 (top = the cord ends), in front of the truss and the fabric at z +0.80.
--     Single-sided cloth (DoubleSided false), so the turn about Y matters: its coloured side faces +Z.
local ServerStorage = game:GetService("ServerStorage")
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)
local GOLD = Color3.fromHex("FFD34D")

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

local function meshPart(importName, name, size, cf)
	local src = importMesh(importName)
	local p = src:Clone()
	p.Name = name
	p.Size = size
	p.CFrame = cf
	applyA2(p)
	return p, src
end

local venues = folder(folder(ServerStorage, "Templates"), "Venues")
local old = venues:FindFirstChild("festival")
if old then old:Destroy() end

local model = Instance.new("Model")
model.Name = "festival"

-- Shell (keeps its MetalnessMap, the table lists one)
local shellSrc = importMesh("festival.Shell")
local k = 22 / shellSrc.Size.X
local shellH = shellSrc.Size.Y * k
local shellD = shellSrc.Size.Z * k
local BACK_Z = -2.45
local shell = meshPart("festival.Shell", "Shell", Vector3.new(22, shellH, shellD), CFrame.new(0, shellH / 2, BACK_Z + shellD / 2) * FACE_PLUS_Z)
shell.Parent = model
local frontZ = BACK_Z + shellD

-- FestoonLights (Neon pulse part, untextured)
local festSrc = importMesh("festival.FestoonLights")
local festoon = meshPart("festival.FestoonLights", "FestoonLights", festSrc.Size, CFrame.new(0, 15.65 + festSrc.Size.Y / 2, frontZ + 0.3) * FACE_PLUS_Z)
festoon.Material = Enum.Material.Neon
festoon.Color = GOLD
festoon.TextureID = ""
festoon.Parent = model

-- Flags (bunting)
local flagsSrc = importMesh("festival.Flags")
local kf = 20 / flagsSrc.Size.X
local flagsSize = flagsSrc.Size * kf
local flags = meshPart("festival.Flags", "Flags", flagsSize, CFrame.new(0, 15.4 - flagsSize.Y / 2, frontZ + 0.25) * FACE_PLUS_Z)
flags.SurfaceAppearance.MetalnessMap = "" -- the row has no metal (task table)
flags.Parent = model

model.PrimaryPart = shell
shell.PivotOffset = shell.CFrame:Inverse()
model.WorldPivot = CFrame.new()
model:SetAttribute("VenueId", "festival")
model.Parent = workspace
for _, d in ipairs(model:GetDescendants()) do
	if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
end
task.wait(0.3)
model.Parent = venues

local lines = {}
for _, d in ipairs(model:GetChildren()) do
	if d:IsA("BasePart") then
		lines[#lines + 1] = string.format("%s size (%.3f, %.3f, %.3f) pos (%.3f, %.3f, %.3f)", d.Name, d.Size.X, d.Size.Y, d.Size.Z, d.Position.X, d.Position.Y, d.Position.Z)
	end
end
return model:GetFullName() .. "\n" .. table.concat(lines, "\n")
