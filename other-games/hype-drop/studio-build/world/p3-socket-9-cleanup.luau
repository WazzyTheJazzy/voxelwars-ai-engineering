assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 9: clean-up after the templates verified and the 8 impostor PNGs were baked.
--   * restore the Studio camera that chunk 5 saved on Workspace.P3_Bake, then destroy the temporary bake stage
--   * destroy the import models: Volt_Import, FanPose_Import and the five Clip_ rigs (their clips already live in RBX_ANIMSAVES)
-- Guarded: nothing is deleted unless every character template exists and is complete. Workspace.DJ_R15Rig (the luau-scripter's)
-- and everything else is left alone.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local crowd = ReplicatedStorage.Assets.Crowd
for _, name in ipairs({ "FanRig_A", "FanRig_B", "FanRig_C", "FanRig_D", "FanPose_A", "FanPose_B", "FanPose_C", "FanPose_D" }) do
	local template = crowd:FindFirstChild(name)
	assert(template and template.PrimaryPart, "template " .. name .. " missing or has no PrimaryPart: do not delete the imports")
end
local volt = ReplicatedStorage.Assets.Rigs:FindFirstChild("Volt")
assert(volt and volt.PrimaryPart and volt:FindFirstChild("Body") and volt:FindFirstChildOfClass("AnimationController"), "Rigs.Volt incomplete")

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
	table.insert(log, string.format("camera restored: CFrame pos %s, FOV %.1f, %s; Workspace.P3_Bake destroyed", tostring(cam.CFrame.Position), cam.FieldOfView, cam.CameraType.Name))
else
	table.insert(log, "Workspace.P3_Bake already gone")
end

for _, name in ipairs({ "Volt_Import", "FanPose_Import", "Clip_Crowd_Dance", "Clip_Crowd_FistPump", "Clip_Crowd_Jump", "Clip_Rival_Wave", "Clip_Rival_Bow" }) do
	local inst = workspace:FindFirstChild(name)
	if inst then
		inst:Destroy()
		table.insert(log, "destroyed Workspace." .. name)
	end
end

local kids = {}
for _, child in ipairs(workspace:GetChildren()) do table.insert(kids, child.Name) end
table.insert(log, "Workspace children now: " .. table.concat(kids, ", "))
return table.concat(log, "\n")
