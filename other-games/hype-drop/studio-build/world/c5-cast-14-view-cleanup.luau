assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 14: WRITE (clean-up). Destroys the temporary look stage Workspace.C5_ClipView (chunk 13) and any leftover
-- check folder (C2_FixCheck, P3_FixRestProbe), restores the Studio camera as found at the start of the run (Scriptable, (0, 14, 30) looking
-- down 18.4 degrees toward -Z, FieldOfView 70), and destroys the one legs-fold CANDIDATE that is not published: Hoopla_Hype_FixedLegs (its pelvis
-- turns at most 5.2 degrees; chunk 11: no clear gain, feet slide 0.194 against 0.167 studs for _Fixed). The five _FixedLegs that are published
-- (Hoopla_Talk, Hoopla_Gasp, Knox_Block, Knox_Talk, Knox_Yes) and every original and _Fixed sequence stay.
local log = {}
for _, name in { "C5_ClipView", "C2_FixCheck", "P3_FixRestProbe" } do
	local leftover = workspace:FindFirstChild(name)
	if leftover then
		leftover:Destroy()
		table.insert(log, "destroyed Workspace." .. name)
	end
end
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 70
cam.CFrame = CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 14, 30) + Vector3.new(0, -0.316228, -0.948683))
table.insert(log, string.format("camera %s %s look %s FOV %.0f", cam.CameraType.Name, tostring(cam.CFrame.Position), tostring(cam.CFrame.LookVector), cam.FieldOfView))
local entry = game.ServerStorage.RBX_ANIMSAVES:FindFirstChild("Hoopla")
assert(entry and entry:IsA("ObjectValue") and entry.Value == workspace:FindFirstChild("Hoopla"), "the Hoopla editor entry is not where expected")
local candidate = entry:FindFirstChild("Hoopla_Hype_FixedLegs")
if candidate and candidate:IsA("KeyframeSequence") then
	candidate:Destroy()
	table.insert(log, "destroyed RBX_ANIMSAVES.Hoopla.Hoopla_Hype_FixedLegs (unused candidate)")
end
for _, e in { entry, game.ServerStorage.RBX_ANIMSAVES:FindFirstChild("Knox") } do
	local names = {}
	for _, s in e:GetChildren() do
		table.insert(names, s.Name)
	end
	table.sort(names)
	table.insert(log, e.Name .. ": " .. table.concat(names, ", "))
end
return table.concat(log, "\n")
