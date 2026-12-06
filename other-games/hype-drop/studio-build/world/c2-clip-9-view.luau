assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 9: LOOK at the final <key>_Fixed clips. Installs two functions in shared.C2Lib (the in-memory
-- table of chunk 7, which must be installed first; installing changes nothing in the place):
--     shared.C2Lib.view(key, frames, opts)  builds a temporary stage Workspace.C2_ClipView at (-900, 80, -900): a bright Neon backdrop and floor (so a dark figure reads
--                                           as a silhouette) and three PointLights, then clones the template (FanRig_A or Volt) once per entry of `frames` (keyframe
--                                           indices of the FINAL clip, 1-based) and plays <key>_Fixed on each clone with the REAL Animator frozen on that keyframe
--                                           (RegisterKeyframeSequence, LoadAnimation, TimePosition, StepAnimations). It sets the Studio camera's FieldOfView (default 30)
--                                           and returns camera_position / look_at_position for screen_capture.
--                                           opts: fov (30), gap (3.4 studs left free in the middle, where the game's TAP button covers the viewport), spacing,
--                                           yaw (degrees about Y on top of facing the camera; -90 = a side view), sequence (default <key>_Fixed).
--     shared.C2Lib.viewClean()              destroys Workspace.C2_ClipView (and any C2_FixCheck / C2_RestProbe / C2_Analysis) and restores the Studio camera saved in
--                                           shared.C2Lib.cam0 (type, FieldOfView, CFrame, Focus); save it first:  shared.C2Lib.cam0 = { cf = cam.CFrame, fov = cam.FieldOfView,
--                                           ctype = cam.CameraType, focus = cam.Focus }
-- Reading the captures: the camera looks along +Z, so screen-right is -X: figures listed first stand on the RIGHT of the picture (pass the frames in reverse to read
-- them left to right in time). The figures face the camera on the stage's -Z side (the fan template faces -Z; VOLT faces +Z and is turned 180 degrees).
local lib = shared.C2Lib
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local STAGE = Vector3.new(-900, 80, -900)

function lib.view(key, frames, opts)
	opts = opts or {}
	local isCrowd = string.sub(key, 1, 5) == "Crowd"
	local template = if isCrowd then RS.Assets.Crowd.FanRig_A else RS.Assets.Rigs.Volt
	local entry
	for _, child in SS.RBX_ANIMSAVES:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == template then
			entry = child
		end
	end
	local sequenceName = opts.sequence or (key .. "_Fixed")
	local sequence = entry:FindFirstChild(sequenceName)
	assert(sequence and sequence:IsA("KeyframeSequence"), "missing " .. sequenceName)
	local keyframes = sequence:GetKeyframes()
	table.sort(keyframes, function(a, b)
		return a.Time < b.Time
	end)
	local old = workspace:FindFirstChild("C2_ClipView")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "C2_ClipView"
	folder.Parent = workspace
	local spacing = opts.spacing or (if isCrowd then 2.9 else 5.0)
	local gap = opts.gap or 3.4
	local fov = opts.fov or 30
	local yaw = opts.yaw or 0
	local count = #frames
	local width = spacing * count + gap
	local function slab(name, size, cframe, color, material)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = material
		part.Color = color
		part.CFrame = cframe
		part.Parent = folder
	end
	slab("Backdrop", Vector3.new(width + 60, 40, 0.5), CFrame.new(STAGE + Vector3.new(0, 8, 9)), Color3.fromRGB(205, 210, 225), Enum.Material.Neon)
	slab("Floor", Vector3.new(width + 60, 0.2, 40), CFrame.new(STAGE + Vector3.new(0, -0.1, -4)), Color3.fromRGB(150, 155, 170), Enum.Material.Neon)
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
	local lines = {}
	for i, frame in frames do
		local keyframe = keyframes[frame]
		assert(keyframe, key .. ": no keyframe " .. frame)
		local rig = template:Clone()
		rig.Name = string.format("View_%s_%03d", key, frame)
		rig.Parent = folder
		local pivot = template:GetPivot().Rotation
		if not isCrowd then
			pivot = pivot * CFrame.Angles(0, math.pi, 0)
		end
		pivot = pivot * CFrame.Angles(0, math.rad(yaw), 0)
		local slot = i - (count + 1) / 2
		local x = slot * spacing + (if slot > 0 then gap / 2 else -gap / 2)
		rig:PivotTo(CFrame.new(STAGE + Vector3.new(x, 0, 0)) * pivot)
		local animator = rig:FindFirstChildWhichIsA("Animator", true)
		local animation = Instance.new("Animation")
		animation.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
		local track = animator:LoadAnimation(animation)
		track:Play(0, 1, 1)
		local waited = 0
		while track.Length <= 0 and waited < 8 do
			waited += task.wait()
		end
		assert(track.Length > 0, sequenceName .. " never loaded")
		track.TimePosition = math.min(keyframe.Time, track.Length - 0.0005)
		animator:StepAnimations(0)
		table.insert(lines, string.format("%d@%.2fs", frame, keyframe.Time))
	end
	local bodyHeight = if isCrowd then 4.6 else 6.1
	local centreY = bodyHeight / 2
	local distance = (bodyHeight * 1.2 / 2) / math.tan(math.rad(fov / 2))
	workspace.CurrentCamera.FieldOfView = fov
	local cameraPosition = STAGE + Vector3.new(0, centreY, -distance)
	local lookAt = STAGE + Vector3.new(0, centreY, 0)
	return string.format("%s: frames %s | yaw %d | camera_position [%.1f, %.1f, %.1f] look_at_position [%.1f, %.1f, %.1f]", sequenceName, table.concat(lines, " "), yaw,
		cameraPosition.X, cameraPosition.Y, cameraPosition.Z, lookAt.X, lookAt.Y, lookAt.Z)
end

function lib.viewClean()
	local log = {}
	local stage = workspace:FindFirstChild("C2_ClipView")
	if stage then
		stage:Destroy()
		table.insert(log, "Workspace.C2_ClipView destroyed")
	end
	for _, name in { "C2_FixCheck", "C2_RestProbe", "C2_Analysis" } do
		local leftover = workspace:FindFirstChild(name)
		if leftover then
			leftover:Destroy()
			table.insert(log, "destroyed leftover Workspace." .. name)
		end
	end
	local cam = workspace.CurrentCamera
	local saved = lib.cam0
	if saved then
		cam.CameraType = saved.ctype
		cam.FieldOfView = saved.fov
		cam.CFrame = saved.cf
		cam.Focus = saved.focus
	end
	table.insert(log, string.format("camera: %s pos %s fov %.1f", cam.CameraType.Name, tostring(cam.CFrame.Position), cam.FieldOfView))
	return table.concat(log, "; ")
end

return "view and viewClean installed"
