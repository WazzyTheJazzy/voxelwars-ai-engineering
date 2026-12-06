assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 8: WRITE. world/p3-socket-12-fix-clip.luau UNCHANGED except the JOBS rows: writes <Clip>_Fixed
-- next to each of the six HOOPLA / KNOX clips in the Clip Editor's own entries, so the real Animator plays them without mirroring the
-- limbs (report 10 finding 31). Per posed bone: fixed pose = R^-1 * C * (R * P) * C^-1 with R = the bone's rest CFrame at scale 1,
-- C = CFrame.Angles(0, pi, 0); the root bone Hips = identity (the Animator never applies it). The originals are never touched.
-- The templates sit on the temporary editor stage in Workspace (chunk 6) while the editor session runs, so value and template name
-- Workspace.Hoopla / Workspace.Knox (the same instances as Assets.Rigs.Hoopla / Knox). Run through execute_luau, datamodel_type "Edit".
-- Below the JOBS table: the text of p3-socket-12 from "local YAW" on, verbatim.
local JOBS = {
	{
		value = "Workspace.Hoopla",
		template = "Workspace.Hoopla",
		clips = { "Hoopla_Talk", "Hoopla_Gasp", "Hoopla_Hype" },
	},
	{
		value = "Workspace.Knox",
		template = "Workspace.Knox",
		clips = { "Knox_Block", "Knox_Talk", "Knox_Yes" },
	},
}

local YAW = CFrame.Angles(0, math.pi, 0)
local YAW_INVERSE = YAW:Inverse()
local saves = game:GetService("ServerStorage"):FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")

local function resolve(path: string): Instance
	local node: Instance = game
	for segment in string.gmatch(path, "[^%.]+") do
		local child = node:FindFirstChild(segment)
		assert(child, "path not found: " .. path .. " (stopped at " .. segment .. ")")
		node = child
	end
	return node
end

local function findEntry(value: Instance): ObjectValue
	local found: ObjectValue? = nil
	local count = 0
	for _, child in saves:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == value then
			found = child
			count += 1
		end
	end
	assert(found and count == 1, string.format("expected exactly one RBX_ANIMSAVES entry for %s, found %d", value:GetFullName(), count))
	return found
end

-- Rest frames at scale 1: a ScaleTo(1) clone of the template, cross-checked against the template's own frames divided by its scale.
local function unscaledRest(template: Model): ({ [string]: CFrame }, { [string]: boolean })
	local scale = template:GetScale()
	local leftover = workspace:FindFirstChild("P3_FixRestProbe")
	if leftover then
		leftover:Destroy()
	end
	local probe = template:Clone()
	probe.Name = "P3_FixRestProbe"
	probe.Parent = workspace
	probe:ScaleTo(1)
	task.wait()
	local rest: { [string]: CFrame } = {}
	local isRootBone: { [string]: boolean } = {}
	local duplicate: string? = nil
	for _, descendant in probe:GetDescendants() do
		if descendant:IsA("Bone") then
			if rest[descendant.Name] then
				duplicate = descendant.Name
			end
			rest[descendant.Name] = descendant.CFrame
			isRootBone[descendant.Name] = not descendant.Parent:IsA("Bone")
		end
	end
	probe:Destroy()
	assert(not duplicate, "two bones are named " .. tostring(duplicate))
	for _, descendant in template:GetDescendants() do
		if descendant:IsA("Bone") then
			local expected = descendant.CFrame.Position / scale
			local got = rest[descendant.Name].Position
			assert((expected - got).Magnitude <= 1e-3 * math.max(1, got.Magnitude), "rest frame of " .. descendant.Name .. " does not scale linearly")
		end
	end
	return rest, isRootBone
end

local function fixClip(entry: ObjectValue, clipName: string, rest: { [string]: CFrame }, isRootBone: { [string]: boolean }): string
	local original = entry:FindFirstChild(clipName)
	assert(original and original:IsA("KeyframeSequence"), "no KeyframeSequence " .. clipName .. " under " .. entry:GetFullName())
	assert(string.sub(clipName, -6) ~= "_Fixed", clipName .. " is already a _Fixed clip")
	local fixed = original:Clone()
	fixed.Name = clipName .. "_Fixed"
	local converted, zeroed, roots, hipsMove, hipsTurn = 0, 0, 0, 0, 0
	local function walk(pose: Pose, depth: number)
		local bone = rest[pose.Name]
		if bone then
			if isRootBone[pose.Name] then
				local _, angle = pose.CFrame.Rotation:ToAxisAngle()
				hipsMove = math.max(hipsMove, pose.CFrame.Position.Magnitude)
				hipsTurn = math.max(hipsTurn, math.deg(math.abs(angle)))
				pose.CFrame = CFrame.identity
				zeroed += 1
			else
				pose.CFrame = bone:Inverse() * YAW * (bone * pose.CFrame) * YAW_INVERSE
				converted += 1
			end
		else
			assert(depth == 0, "pose " .. pose.Name .. " in " .. clipName .. " matches no bone of the template")
			roots += 1
		end
		for _, sub in pose:GetSubPoses() do
			walk(sub, depth + 1)
		end
	end
	local keyframes = fixed:GetKeyframes()
	for _, keyframe in keyframes do
		for _, pose in keyframe:GetPoses() do
			walk(pose, 0)
		end
	end
	local previous = entry:FindFirstChild(fixed.Name)
	if previous then
		assert(previous:IsA("KeyframeSequence"), entry:GetFullName() .. "." .. fixed.Name .. " exists and is not a KeyframeSequence")
		previous:Destroy()
	end
	fixed.Parent = entry
	local count = #keyframes
	local times = {}
	for _, keyframe in keyframes do
		table.insert(times, keyframe.Time)
	end
	table.sort(times)
	return string.format(
		"%s.%s: %d keyframes (%.3f..%.3f s), Loop %s, Priority %s (original: Loop %s, %s); per keyframe %.0f bones converted + %.0f root bone zeroed + %.0f clip root kept; dropped Hips pose: up to %.2f units and %.1f deg",
		entry.Name, fixed.Name, count, times[1], times[count], tostring(fixed.Loop), fixed.Priority.Name,
		tostring((original :: KeyframeSequence).Loop), (original :: KeyframeSequence).Priority.Name,
		converted / count, zeroed / count, roots / count, hipsMove, hipsTurn
	)
end

local out = {}
for _, job in JOBS do
	local template = resolve(job.template)
	assert(template:IsA("Model"), job.template .. " is not a Model")
	local entry = findEntry(resolve(job.value))
	local rest, isRootBone = unscaledRest(template)
	local boneCount = 0
	for _ in rest do
		boneCount += 1
	end
	table.insert(out, string.format("%s: rest frames at scale 1 for %d bones (template scale %.6f), entry %s -> %s", template.Name, boneCount, template:GetScale(), entry:GetFullName(), job.value))
	for _, clipName in job.clips do
		table.insert(out, fixClip(entry, clipName, rest, isRootBone))
	end
end
return table.concat(out, "\n")
