assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, chunk 11 (EXPERIMENT on temporary clones; nothing shipped is modified): a candidate fix for the clip/rig
-- mismatch found by chunks 6c and 6d. The Meshy clips' poses behave as local transforms expressed in a frame yawed 180 degrees
-- relative to the rig's rest frames (the Hips bone's rest CFrame carries a 180 degree yaw; the Animator never applies the root Hips
-- pose; the leg and shoulder poses assume it). Conjugating every NON-ROOT pose by that yaw,
--     A_data = R * P         (R = Bone.CFrame, the rest local CFrame; P = pose CFrame, translation x model scale)
--     A_true = C * A_data * C^-1,  C = CFrame.Angles(0, pi, 0)
--     T'     = R^-1 * A_true  -> Bone.Transform (Hips left at identity, exactly what the Animator does with it)
-- kept the left/right legs and shoulders on their own sides in EVERY keyframe of all seven clips on FanRig_A and Volt (0 swaps, versus
-- 100% swapped without it). This chunk stages a temporary figure to LOOK at the converted Cheer peak (keyframe 19).
-- Parameters: VIEW "back" (the camera sees the fan's back, as the booth camera does) or "front"; NAME FanRig_A.
-- Creates Workspace.P3_Bake (backdrop + one figure) and moves the Studio camera; chunk 9's logic (restore camera, destroy the folder)
-- cleans it up (re-run the clean-up part).
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local NAME = "FanRig_A"
local VIEW = "back"
local STAGE = Vector3.new(400, 80, 400)
local C = CFrame.Angles(0, math.pi, 0)
local KEYFRAME = 19

local folder = workspace:FindFirstChild("P3_Bake")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "P3_Bake"
	folder.Parent = workspace
	local cam0 = workspace.CurrentCamera
	folder:SetAttribute("SavedCamCFrame", cam0.CFrame)
	folder:SetAttribute("SavedCamFov", cam0.FieldOfView)
	folder:SetAttribute("SavedCamType", cam0.CameraType.Name)
	local backdrop = Instance.new("Part")
	backdrop.Name = "ChromaBackdrop"
	backdrop.Size = Vector3.new(40, 40, 0.5)
	backdrop.Anchored = true
	backdrop.CanCollide = false
	backdrop.CanQuery = false
	backdrop.CanTouch = false
	backdrop.CastShadow = false
	backdrop.Material = Enum.Material.SmoothPlastic
	backdrop.Color = Color3.fromRGB(0, 255, 0)
	backdrop.CFrame = CFrame.new(STAGE + Vector3.new(0, 2.65, 8))
	backdrop.Parent = folder
end
for _, child in ipairs(folder:GetChildren()) do
	if child.Name ~= "ChromaBackdrop" then child:Destroy() end
end

local template = RS.Assets.Crowd[NAME]
local figure = template:Clone()
figure.Name = "Conv_" .. NAME
figure.Parent = folder
-- back view: turn the figure 180 degrees (faces +Z) with the camera on -Z; front view: template orientation, camera on -Z sees the face
figure:PivotTo(CFrame.new(STAGE) * (VIEW == "back" and CFrame.Angles(0, math.pi, 0) or CFrame.new()))

local cheer
for _, entry in ipairs(SS.RBX_ANIMSAVES:GetChildren()) do
	if entry:IsA("ObjectValue") and entry.Value == RS.Assets.Crowd.FanRig_A then cheer = entry:FindFirstChild("Crowd_Cheer") end
end
local keyframes = cheer:GetKeyframes()
table.sort(keyframes, function(a, b) return a.Time < b.Time end)
local scale = figure:GetScale()
local bones = {}
for _, d in ipairs(figure:GetDescendants()) do
	if d:IsA("Bone") then bones[d.Name] = d end
end
local function walk(p)
	local b = bones[p.Name]
	if b and p.Name ~= "Hips" then
		local P = CFrame.new(p.CFrame.Position * scale) * p.CFrame.Rotation
		local R = b.CFrame
		b.Transform = R:Inverse() * C * (R * P) * C:Inverse()
	end
	for _, sub in ipairs(p:GetSubPoses()) do walk(sub) end
end
for _, p in ipairs(keyframes[KEYFRAME]:GetPoses()) do walk(p) end

local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
if VIEW == "back" then
	cam.FieldOfView = 4
	cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(0, 2.65, -88.8), STAGE + Vector3.new(0, 2.65, 0))
else
	cam.FieldOfView = 8
	cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(0, 2.65, -44.4), STAGE + Vector3.new(0, 2.65, 0))
end
return string.format("converted cheer keyframe %d staged (%s view): hands y=%.3f/%.3f head y=%.3f feet y=%.3f/%.3f", KEYFRAME, VIEW,
	bones.LeftHand.TransformedWorldCFrame.Position.Y - STAGE.Y, bones.RightHand.TransformedWorldCFrame.Position.Y - STAGE.Y,
	bones.Head.TransformedWorldCFrame.Position.Y - STAGE.Y, bones.LeftFoot.TransformedWorldCFrame.Position.Y - STAGE.Y,
	bones.RightFoot.TransformedWorldCFrame.Position.Y - STAGE.Y)
