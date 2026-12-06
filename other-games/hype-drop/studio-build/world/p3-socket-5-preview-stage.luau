assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 5: TEMPORARY preview/bake stage Workspace.P3_Bake (destroyed by chunk 9 after the bake).
-- Lineup of every character template at the stage origin, turned 180 degrees about Y so the camera (on the stage's -Z side)
-- sees the fans' BACKS lit by the sun (the sun is on the world -Z side of the place's current lighting; Lighting is not touched)
-- and VOLT's back. (Chunk 5b re-poses the lineup with identity orientation to look at the faces.) Stage far from everything else:
-- Workspace.P3_Bake at (400, 80, 400). The chroma backdrop is a SmoothPlastic Part, Color (0,255,0), CastShadow false; in this
-- place's lighting it renders about (27, 224, 49), uniform to +-3.
-- Run through execute_luau, datamodel_type "Edit". Saves the Studio camera to P3_Bake attributes so chunk 9 can restore it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local STAGE = Vector3.new(400, 80, 400)
local TURN = CFrame.Angles(0, math.pi, 0)

local old = workspace:FindFirstChild("P3_Bake")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "P3_Bake"
folder.Parent = workspace

-- remember the Studio camera once
local cam = workspace.CurrentCamera
folder:SetAttribute("SavedCamCFrame", cam.CFrame)
folder:SetAttribute("SavedCamFov", cam.FieldOfView)
folder:SetAttribute("SavedCamType", cam.CameraType.Name)

local backdrop = Instance.new("Part")
backdrop.Name = "ChromaBackdrop"
backdrop.Size = Vector3.new(90, 40, 0.5)
backdrop.Anchored = true
backdrop.CanCollide = false
backdrop.CanQuery = false
backdrop.CanTouch = false
backdrop.CastShadow = false
backdrop.Material = Enum.Material.SmoothPlastic
backdrop.Color = Color3.fromRGB(0, 255, 0)
backdrop.CFrame = CFrame.new(STAGE + Vector3.new(0, 10, 10))
backdrop.Parent = folder

local assets = ReplicatedStorage.Assets
local lineup = {
	{ assets.Crowd.FanRig_A, 0 }, { assets.Crowd.FanRig_B, 0 }, { assets.Crowd.FanRig_C, 0 }, { assets.Crowd.FanRig_D, 0 },
	{ assets.Rigs.Volt, 0 },
	{ assets.Crowd.FanPose_A, 2.25 }, { assets.Crowd.FanPose_B, 2.25 }, { assets.Crowd.FanPose_C, 2.25 }, { assets.Crowd.FanPose_D, 2.25 },
}
local spacing = 4
local startX = -spacing * (#lineup - 1) / 2
for i, entry in ipairs(lineup) do
	local template, lift = entry[1], entry[2]
	local clone = template:Clone()
	clone.Name = "Preview_" .. template.Name
	clone.Parent = folder
	clone:PivotTo(CFrame.new(STAGE + Vector3.new(startX + (i - 1) * spacing, lift, 0)) * TURN)
end

-- camera: on the stage's -Z side looking +Z, wide enough for the whole row
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 20
cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(0, 3, -75), STAGE + Vector3.new(0, 3, 0))

return "stage built with " .. #folder:GetChildren() .. " children; camera saved and moved"
