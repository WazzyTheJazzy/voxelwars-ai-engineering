assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 13: LOOK (temporary stage only). world/c2-clip-9-view.luau made self-contained for HOOPLA and KNOX:
-- builds Workspace.C5_ClipView at (-900, 80, -900) (a bright Neon backdrop and floor and three PointLights), clones the template named by
-- each ENTRIES row (on the editor stage in Workspace, chunk 6), turns it 180 degrees so it faces the camera on the stage's -Z side (yaw on
-- top: -90 = a side view) and freezes the REAL Animator on that keyframe of that sequence (RegisterKeyframeSequence, LoadAnimation,
-- TimePosition, StepAnimations; frame 0 = the rest pose, no track). Returns camera_position / look_at_position for screen_capture. The camera
-- looks along +Z, so screen-right is -X: the first ENTRIES row stands on the RIGHT of the picture. Chunk 14 removes the stage.
-- ENTRIES rows used (one run each, in order): (1) rest, both rigs; (2) Knox_Yes _Fixed vs _FixedLegs at 68 and 136; (3) Knox_Block _Fixed vs
-- _FixedLegs at 40, side view; (4) Hoopla_Talk / Knox_Talk / Hoopla_Gasp mid-clip, _Fixed vs _FixedLegs; (5) the six published variants mid-clip.
local ENTRIES = {
	{ rig = "Hoopla", sequence = "", frame = 0 },
	{ rig = "Knox", sequence = "", frame = 0 },
}
local YAW = 0
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local STAGE = Vector3.new(-900, 80, -900)
local SPACING, GAP, FOV, HEIGHT = 5.2, 3.4, 30, 6.8

local old = workspace:FindFirstChild("C5_ClipView")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "C5_ClipView"
folder.Parent = workspace
local count = #ENTRIES
local width = SPACING * count + GAP
local function slab(name: string, size: Vector3, cframe: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.CFrame = cframe
	part.Parent = folder
end
slab("Backdrop", Vector3.new(width + 60, 40, 0.5), CFrame.new(STAGE + Vector3.new(0, 8, 9)), Color3.fromRGB(205, 210, 225))
slab("Floor", Vector3.new(width + 60, 0.2, 40), CFrame.new(STAGE + Vector3.new(0, -0.1, -4)), Color3.fromRGB(150, 155, 170))
for i, offset in { Vector3.new(-6, 7, -9), Vector3.new(6, 7, -9), Vector3.new(0, 3, -12) } do
	local part = Instance.new("Part")
	part.Name = "ViewLight" .. i
	part.Size = Vector3.new(0.5, 0.5, 0.5)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = CFrame.new(STAGE + offset)
	part.Parent = folder
	local light = Instance.new("PointLight")
	light.Brightness = 6
	light.Range = 60
	light.Parent = part
end

local saves = game.ServerStorage.RBX_ANIMSAVES
local lines = {}
for i, row in ENTRIES do
	local template = workspace:FindFirstChild(row.rig) :: Model
	assert(template, "Workspace." .. row.rig .. " missing")
	local rig = template:Clone()
	rig.Name = string.format("View_%d_%s_%s_%d", i, row.rig, row.sequence, row.frame)
	rig.Parent = folder
	local slot = i - (count + 1) / 2
	local x = slot * SPACING + (if slot > 0 then GAP / 2 else -GAP / 2)
	rig:PivotTo(CFrame.new(STAGE + Vector3.new(x, 0, 0)) * template:GetPivot().Rotation * CFrame.Angles(0, math.pi + math.rad(YAW), 0))
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then
			d.Transform = CFrame.identity
		end
	end
	if row.frame > 0 then
		local entry
		for _, child in saves:GetChildren() do
			if child:IsA("ObjectValue") and child.Value == template then
				entry = child
			end
		end
		local sequence = entry:FindFirstChild(row.sequence) :: KeyframeSequence
		assert(sequence, "missing " .. row.sequence)
		local keyframes = sequence:GetKeyframes()
		table.sort(keyframes, function(a, b)
			return (a :: Keyframe).Time < (b :: Keyframe).Time
		end)
		local keyframe = keyframes[row.frame] :: Keyframe
		local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
		local animation = Instance.new("Animation")
		animation.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
		local track = animator:LoadAnimation(animation)
		track:Play(0, 1, 1)
		local waited = 0
		while track.Length <= 0 and waited < 8 do
			waited += task.wait()
		end
		assert(track.Length > 0, row.sequence .. " never loaded")
		track.TimePosition = math.min(keyframe.Time, track.Length - 0.0005)
		animator:StepAnimations(0)
		table.insert(lines, string.format("%d %s %s kf %d @ %.2fs (x %.1f)", i, row.rig, row.sequence, row.frame, keyframe.Time, x))
	else
		table.insert(lines, string.format("%d %s rest (x %.1f)", i, row.rig, x))
	end
end
local distance = math.max((HEIGHT * 1.2 / 2) / math.tan(math.rad(FOV / 2)), (width * 0.62) / math.tan(math.rad(FOV / 2)) / 1.6)
workspace.CurrentCamera.FieldOfView = FOV
local cameraPosition = STAGE + Vector3.new(0, HEIGHT / 2, -distance)
local lookAt = STAGE + Vector3.new(0, HEIGHT / 2, 0)
return string.format("%s | camera_position [%.1f, %.1f, %.1f] look_at_position [%.1f, %.1f, %.1f]", table.concat(lines, "; "),
	cameraPosition.X, cameraPosition.Y, cameraPosition.Z, lookAt.X, lookAt.Y, lookAt.Z)
