assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 22: clean-up after the clip look (chunks 20 and 21): restore the Studio camera that chunk 20 saved on
-- Workspace.P3_FixView, destroy that stage and any leftover Workspace.P3_Bake / P3_FixCheck / P3_FixRestProbe, then list Workspace.
-- Registered KeyframeSequences are not instances; nothing under ServerStorage or ReplicatedStorage is touched.
local log = {}
local stage = workspace:FindFirstChild("P3_FixView")
if stage then
	local cam = workspace.CurrentCamera
	local cf = stage:GetAttribute("SavedCamCFrame")
	local fov = stage:GetAttribute("SavedCamFov")
	local camType = stage:GetAttribute("SavedCamType")
	if typeof(cf) == "CFrame" then cam.CFrame = cf end
	if type(fov) == "number" then cam.FieldOfView = fov end
	if type(camType) == "string" and Enum.CameraType[camType] then cam.CameraType = Enum.CameraType[camType] end
	stage:Destroy()
	table.insert(log, string.format("camera restored: pos %s, FOV %.1f, %s; Workspace.P3_FixView destroyed", tostring(cam.CFrame.Position), cam.FieldOfView, cam.CameraType.Name))
else
	table.insert(log, "Workspace.P3_FixView already gone")
end
for _, leftover in ipairs({ "P3_Bake", "P3_FixCheck", "P3_FixRestProbe" }) do
	local inst = workspace:FindFirstChild(leftover)
	if inst then
		inst:Destroy()
		table.insert(log, "destroyed leftover Workspace." .. leftover)
	end
end
local kids = {}
for _, child in ipairs(workspace:GetChildren()) do table.insert(kids, child.Name) end
table.insert(log, "Workspace children now: " .. table.concat(kids, ", "))
return table.concat(log, "\n")
