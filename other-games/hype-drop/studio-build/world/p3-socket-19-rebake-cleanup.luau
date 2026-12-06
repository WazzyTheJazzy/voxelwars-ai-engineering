assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (correction run), chunk 19: clean-up after the two card re-bakes: restore the Studio camera that chunk 16 saved on
-- Workspace.P3_Bake, then destroy the temporary stage (and any leftover Workspace.P3_FixCheck / P3_FixRestProbe from the clip checks).
-- Nothing else is touched. Reports what Workspace holds afterwards.
local log = {}
local stage = workspace:FindFirstChild("P3_Bake")
if stage then
	local cam = workspace.CurrentCamera
	local cf = stage:GetAttribute("SavedCamCFrame")
	local fov = stage:GetAttribute("SavedCamFov")
	local camType = stage:GetAttribute("SavedCamType")
	if typeof(cf) == "CFrame" then cam.CFrame = cf end
	if type(fov) == "number" then cam.FieldOfView = fov end
	if type(camType) == "string" and Enum.CameraType[camType] then cam.CameraType = Enum.CameraType[camType] end
	stage:Destroy()
	table.insert(log, string.format("camera restored: pos %s, FOV %.1f, %s; Workspace.P3_Bake destroyed", tostring(cam.CFrame.Position), cam.FieldOfView, cam.CameraType.Name))
else
	table.insert(log, "Workspace.P3_Bake already gone")
end
for _, leftover in ipairs({ "P3_FixCheck", "P3_FixRestProbe" }) do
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
