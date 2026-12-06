assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 6: the 16 moving heads (A:965; rev 3 C3 "SkyRig.Head1..16").
--   Arena.SkyRig.Head<n>        MeshPart cloned from ServerStorage.Templates.Arena.SkyHead.Head, centre (-90 + 12(n-1), 35.75, -43.75), front (the lens) +Z, resting upright
--   Arena.SkyRig.Head<n>.Sky    the template's lens Attachment (one per head)
--   Arena.SkyRig.Head<n>.SkyBeam<n>   Beam Attachment0 = Head<n>.Sky, Attachment1 = Arena.Floor.SkyTarget<n>, Enabled false
--   Arena.Floor.SkyTarget<n>    Attachment at world (-90 + 12(n-1), 0, 20), on the floor in front of the row
-- Run through execute_luau (Edit). Idempotent: heads, beams and targets are rebuilt.
local ServerStorage = game:GetService("ServerStorage")
local arena = workspace.Map.Arena
local floor = arena.Floor
local template = ServerStorage.Templates.Arena.SkyHead

local rig = arena:FindFirstChild("SkyRig")
if not rig then
	rig = Instance.new("Folder")
	rig.Name = "SkyRig"
	rig.Parent = arena
end
for _, old in ipairs(rig:GetChildren()) do
	old:Destroy()
end
for n = 1, 16 do
	local old = floor:FindFirstChild("SkyTarget" .. n)
	if old then
		old:Destroy()
	end
end

local COLORS = { Color3.fromHex("8A5CFF"), Color3.fromHex("FF3DA8"), Color3.fromHex("2EF2FF") } -- violet, magenta, cyan in turn along the row

for n = 1, 16 do
	local x = -90 + 12 * (n - 1)

	local m = template:Clone()
	m:PivotTo(CFrame.new(x, 35.75, -43.75)) -- identity template pivot: the MeshPart keeps its 180 degree turn, the lens faces +Z
	local head = m.PrimaryPart
	head.Name = "Head" .. n
	head.PivotOffset = CFrame.new()
	head.Parent = rig
	m:Destroy()

	local target = Instance.new("Attachment")
	target.Name = "SkyTarget" .. n
	target.Parent = floor
	target.WorldCFrame = CFrame.new(x, 0, 20)

	local beam = Instance.new("Beam")
	beam.Name = "SkyBeam" .. n
	beam.Attachment0 = head:FindFirstChild("Sky")
	beam.Attachment1 = target
	beam.Color = ColorSequence.new(COLORS[(n - 1) % 3 + 1])
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.85) })
	beam.Width0 = 0.25
	beam.Width1 = 3
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Enabled = false
	beam.Parent = head
end

local h1, h16 = rig.Head1, rig.Head16
local sky = h1.Sky.WorldPosition
return string.format("SkyRig heads %d (Head1 x %.1f y %.2f z %.2f, Head16 x %.1f); Head1.Sky world (%.3f, %.3f, %.3f); Head1 LookVector %s; Head1.SkyBeam1 Attachment1 %s",
	#rig:GetChildren(), h1.Position.X, h1.Position.Y, h1.Position.Z, h16.Position.X, sky.X, sky.Y, sky.Z, tostring(h1.CFrame.LookVector), h1.SkyBeam1.Attachment1:GetFullName())
