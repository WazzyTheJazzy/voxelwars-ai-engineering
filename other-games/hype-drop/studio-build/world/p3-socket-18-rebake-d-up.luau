assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (correction run), chunk 18 = chunk 7 (the first bake's figure stager) with NAME "FanRig_D", MODE "cheer": stages ONE
-- figure on the temporary stage Workspace.P3_Bake (chunk 16 builds the folder and the backdrop and saves the camera) and aims the
-- long-lens Studio camera at it, exactly as the first bake did; the capture is then made with tools/capture.ps1 (PrintWindow) and
-- processed with scratchpad/fix/bake_fix.py. Only the pose code below differs by the two parameters from chunk 7:
--   NAME     the template to bake: FanPose_A..D (rigid, the one-fist-up fan) or FanRig_A..D (skinned)
--   MODE     "rest" = the template as built (FanPose, the _Sway cards); "cheer" = FanRig posed at the Crowd_Cheer peak (_Up cards)
--   RECIPE   how "cheer" is posed; the delivered _Up cards use "converted"
--   BACKDROP the chroma colour (the spec: #00FF00)
-- Layout: stage origin (400, 80, 400) far from the place's content; the figure is turned 180 degrees about Y (faces +Z) so the
-- camera on the stage's -Z side sees its BACK and the sun (world -Z side in the place's current lighting, untouched) lights it.
-- Camera: FieldOfView 4 at 88.8 studs = nearly orthographic; looks at y 2.65 so feet (y 0) and raised hands both stay in frame.
-- Posing: Edit-mode Animator:StepAnimations does not advance tracks by itself, so Bone.Transform is set directly from Crowd_Cheer
-- keyframe 19 (t 0.747, the hands-highest keyframe, chunk 6). Findings behind the recipes (chunks 6c, 6d, 11, 13, 14):
--   * a direct Transform is in studs: the pose translations are multiplied by the model scale (the Animator does that itself);
--   * the Animator never applies the root Hips pose (Hips.Transform stays identity) while the leg and shoulder poses assume it, so
--     with the engine's own evaluation the left/right legs and shoulders swap sides in every keyframe of every clip;
--   * RECIPE "converted" (the fix, now also shipped as the Crowd_Cheer_Fixed clip, chunk 12): every NON-ROOT pose is conjugated by the
--     180 degree yaw the Hips rest frame carries:
--         A_data = R * P;  A_true = C * A_data * C^-1;  Transform = R^-1 * A_true   (R = Bone.CFrame, C = Angles(0, pi, 0));
--     Hips stays identity. Chunk 14 proved it equals the clips' source animation to 0.04 degrees.
--   * RECIPE "engine_upper_only": the engine's literal evaluation on the upper body only (Hips and legs at rest); funnel-shaped torso.
--   * RECIPE "engine_rotation_only": the pose rotations only, upper body; sleeves bunch behind the head.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local NAME = "FanRig_D"
local MODE = "cheer"
local RECIPE = "converted"
local BACKDROP = Color3.fromRGB(0, 255, 0)

local STAGE = Vector3.new(400, 80, 400)
local FOV, DISTANCE, LOOK_Y = 4, 88.8, 2.65
local PEAK_KEYFRAME = 19
local YAW = CFrame.Angles(0, math.pi, 0)
local LOWER_BODY = {
	Hips = true, LeftUpLeg = true, LeftLeg = true, LeftFoot = true, LeftToeBase = true,
	RightUpLeg = true, RightLeg = true, RightFoot = true, RightToeBase = true,
}

local folder = workspace:FindFirstChild("P3_Bake")
assert(folder, "Workspace.P3_Bake missing (run chunk 16)")
for _, child in ipairs(folder:GetChildren()) do
	if child.Name ~= "ChromaBackdrop" then child:Destroy() end
end

local backdrop = folder.ChromaBackdrop
backdrop.Size = Vector3.new(40, 40, 0.5)
backdrop.Color = BACKDROP
backdrop.CFrame = CFrame.new(STAGE + Vector3.new(0, LOOK_Y, 8))

local template = ReplicatedStorage.Assets.Crowd:FindFirstChild(NAME)
assert(template, "template " .. NAME .. " missing")
local figure = template:Clone()
figure.Name = "Bake_" .. NAME
figure.Parent = folder
local lift = template:FindFirstChild("Root") and 0 or template.PrimaryPart.Size.Y / 2
figure:PivotTo(CFrame.new(STAGE + Vector3.new(0, lift, 0)) * YAW)

local info = ""
if MODE == "cheer" then
	local cheer
	for _, entry in ipairs(ServerStorage.RBX_ANIMSAVES:GetChildren()) do
		if entry:IsA("ObjectValue") and entry.Value == ReplicatedStorage.Assets.Crowd.FanRig_A then
			cheer = entry:FindFirstChild("Crowd_Cheer")
		end
	end
	assert(cheer, "Crowd_Cheer not found")
	local keyframes = cheer:GetKeyframes()
	table.sort(keyframes, function(a, b) return a.Time < b.Time end)
	local keyframe = keyframes[PEAK_KEYFRAME]
	local scale = figure:GetScale()
	local bones = {}
	for _, d in ipairs(figure:GetDescendants()) do
		if d:IsA("Bone") then bones[d.Name] = d end
	end
	local function walk(p)
		local b = bones[p.Name]
		if b and p.Name ~= "Hips" then
			local cf = p.CFrame
			if RECIPE == "converted" then
				local pose = CFrame.new(cf.Position * scale) * cf.Rotation
				local rest = b.CFrame
				b.Transform = rest:Inverse() * YAW * (rest * pose) * YAW:Inverse()
			elseif RECIPE == "engine_upper_only" and not LOWER_BODY[p.Name] then
				b.Transform = CFrame.new(cf.Position * scale) * cf.Rotation
			elseif RECIPE == "engine_rotation_only" and not LOWER_BODY[p.Name] then
				b.Transform = cf.Rotation
			end
		end
		for _, sub in ipairs(p:GetSubPoses()) do walk(sub) end
	end
	for _, p in ipairs(keyframe:GetPoses()) do walk(p) end
	info = string.format(" recipe %s keyframe %d t=%.3f; hands y=%.3f/%.3f feet y=%.3f/%.3f head y=%.3f", RECIPE, PEAK_KEYFRAME, keyframe.Time,
		bones.LeftHand.TransformedWorldCFrame.Position.Y - STAGE.Y, bones.RightHand.TransformedWorldCFrame.Position.Y - STAGE.Y,
		bones.LeftFoot.TransformedWorldCFrame.Position.Y - STAGE.Y, bones.RightFoot.TransformedWorldCFrame.Position.Y - STAGE.Y,
		bones.Head.TransformedWorldCFrame.Position.Y - STAGE.Y)
end

local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = FOV
cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(0, LOOK_Y, -DISTANCE), STAGE + Vector3.new(0, LOOK_Y, 0))

return string.format("staged %s (%s) backdrop %s;%s", figure.Name, MODE, tostring(BACKDROP), info)
