assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 20: LOOK at the <Clip>_Fixed clips (temporary stage Workspace.P3_FixView at (400, 80, 400); chunk 22
-- destroys it and restores the Studio camera). Seven figures stand in two rows facing the camera on the stage's -Z side, each driven by
-- the REAL Animator playing its _Fixed sequence (RegisterKeyframeSequence + Animator:StepAnimations), frozen on the keyframe where a
-- metric peaks:
--   group A (x -10 .. +2):  Crowd_Cheer (both hands highest), Crowd_FistPump (deepest forward lean), Crowd_Jump (highest foot lift),
--                           Crowd_Dance (hands highest together)       all on FanRig_A
--   group B (x +38 .. +46): Crowd_Groove (highest foot lift) on FanRig_A, Rival_Wave (highest hand) and Rival_Bow (deepest lean) on VOLT,
--                           VOLT turned 180 degrees so its visor faces the camera (the template faces +Z)
-- A grey floor slab and a grey backdrop make the feet and the silhouettes readable. Lighting is untouched. The camera is aimed at group A
-- here; chunk 21 aims it at group B.
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local STAGE = Vector3.new(400, 80, 400)
local SPACING = 4
local FACE_CAMERA = CFrame.Angles(0, math.pi, 0)

local ITEMS = {
	{ group = "A", slot = 0, template = RS.Assets.Crowd.FanRig_A, clip = "Crowd_Cheer", metric = "handsUp" },
	{ group = "A", slot = 1, template = RS.Assets.Crowd.FanRig_A, clip = "Crowd_FistPump", metric = "lean" },
	{ group = "A", slot = 2, template = RS.Assets.Crowd.FanRig_A, clip = "Crowd_Jump", metric = "footLift" },
	{ group = "A", slot = 3, template = RS.Assets.Crowd.FanRig_A, clip = "Crowd_Dance", metric = "handsSum" },
	{ group = "B", slot = 0, template = RS.Assets.Crowd.FanRig_A, clip = "Crowd_Groove", metric = "footLift" },
	{ group = "B", slot = 1, template = RS.Assets.Rigs.Volt, clip = "Rival_Wave", metric = "handTop" },
	{ group = "B", slot = 2, template = RS.Assets.Rigs.Volt, clip = "Rival_Bow", metric = "lean" },
}
local GROUP_X = { A = -10, B = 38 }

local old = workspace:FindFirstChild("P3_FixView")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "P3_FixView"
folder.Parent = workspace
local cam = workspace.CurrentCamera
folder:SetAttribute("SavedCamCFrame", cam.CFrame)
folder:SetAttribute("SavedCamFov", cam.FieldOfView)
folder:SetAttribute("SavedCamType", cam.CameraType.Name)

local function slab(name: string, size: Vector3, cframe: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.CFrame = cframe
	part.Parent = folder
end
slab("Backdrop", Vector3.new(120, 30, 0.5), CFrame.new(STAGE + Vector3.new(20, 8, 8)), Color3.fromRGB(96, 104, 120))
slab("Floor", Vector3.new(120, 0.2, 24), CFrame.new(STAGE + Vector3.new(20, -0.1, -4)), Color3.fromRGB(150, 156, 168))

local function entryFor(value: Instance): ObjectValue
	for _, child in SS.RBX_ANIMSAVES:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == value then
			return child
		end
	end
	error("no RBX_ANIMSAVES entry for " .. value:GetFullName())
end

local metrics = {
	handsUp = function(at, forward): number
		return math.min(at("LeftHand").Y, at("RightHand").Y)
	end,
	handsSum = function(at, forward): number
		return at("LeftHand").Y + at("RightHand").Y
	end,
	handTop = function(at, forward): number
		return math.max(at("LeftHand").Y, at("RightHand").Y)
	end,
	footLift = function(at, forward): number
		return math.max(at("LeftFoot").Y, at("RightFoot").Y)
	end,
	lean = function(at, forward): number
		return (at("Head") - at("Hips")):Dot(forward)
	end,
}

local out = {}
for _, item in ITEMS do
	local template = item.template :: Model
	local entry = entryFor(template)
	local sequence = entry:FindFirstChild(item.clip .. "_Fixed")
	assert(sequence and sequence:IsA("KeyframeSequence"), "missing " .. item.clip .. "_Fixed")
	local rig = template:Clone()
	rig.Name = "View_" .. item.clip
	rig.Parent = folder
	local pivot = template:GetPivot().Rotation
	if template.Name == "Volt" then
		pivot = pivot * FACE_CAMERA
	end
	rig:PivotTo(CFrame.new(STAGE + Vector3.new(GROUP_X[item.group] + item.slot * SPACING, 0, 0)) * pivot)
	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	local forward = rig.PrimaryPart.CFrame.LookVector
	local bones: { [string]: Bone } = {}
	for _, descendant in rig:GetDescendants() do
		if descendant:IsA("Bone") then
			bones[descendant.Name] = descendant
		end
	end
	local function at(name: string): Vector3
		return bones[name].TransformedWorldCFrame.Position
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
	local track = animator:LoadAnimation(animation)
	track:Play(0, 1, 1)
	local waited = 0
	while track.Length <= 0 and waited < 8 do
		waited += task.wait()
	end
	assert(track.Length > 0, item.clip .. "_Fixed never loaded")
	local keyframes = sequence:GetKeyframes()
	table.sort(keyframes, function(a, b)
		return a.Time < b.Time
	end)
	local best, bestIndex = -math.huge, 1
	for index, keyframe in keyframes do
		track.TimePosition = math.min(keyframe.Time, track.Length - 0.0005)
		animator:StepAnimations(0)
		local value = metrics[item.metric](at, forward)
		if value > best then
			best, bestIndex = value, index
		end
	end
	track.TimePosition = math.min(keyframes[bestIndex].Time, track.Length - 0.0005)
	animator:StepAnimations(0)
	table.insert(out, string.format("%s %s_Fixed: %s peaks at keyframe %d of %d (t %.3f)", item.group .. item.slot, item.clip, item.metric, bestIndex, #keyframes, keyframes[bestIndex].Time))
end

cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 16
cam.CFrame = CFrame.lookAt(STAGE + Vector3.new(GROUP_X.A + 6, 2.8, -45), STAGE + Vector3.new(GROUP_X.A + 6, 2.8, 0))
return table.concat(out, "\n")
