assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 12: REUSABLE. Writes <Clip>_Fixed next to a Meshy clip in ServerStorage.RBX_ANIMSAVES so the
-- real Animator plays it without mirroring the left and right limbs. The original clip is never touched.
--
-- Why (chunks 6c, 6d, 11; confirmed in a play session by the Game Master): the Animator never applies a clip's root Hips pose, while
-- every other pose of a Meshy clip is expressed in a frame that carries the Hips rest frame's 180 degree yaw. Played as imported,
-- the legs, shoulders and hands swap sides on every keyframe of every clip (legs -0.43 at rest become +0.43), and the toes point back.
--
-- The fix, per posed bone: with R = the bone's rest CFrame (Bone.CFrame, local to its parent bone), P = the pose CFrame and
-- C = CFrame.Angles(0, pi, 0),
--     fixed pose = R^-1 * C * (R * P) * C^-1          (every bone except the root bone)
--     fixed pose = identity                           (the root bone, Hips: the Animator ignores it anyway)
-- The Animator multiplies pose translations by the model scale (FanRig 0.034615, Volt 0.035294), so R is taken at scale 1 (a ScaleTo(1)
-- clone of the template) and the written poses stay in the clip's own units: the clip does not depend on the rig scale, and one _Fixed
-- clip serves every outfit of the same skeleton (FanRig_A..D). The root pose of the clip (Mesh_0, Weight 0) and everything else
-- (keyframe times, Loop, Priority, AuthoredHipHeight, easing, weights, names) is kept: the _Fixed sequence is a Clone of the original.
--
-- HOW TO RUN IT ON ANOTHER CLIP: add a row to JOBS (or replace the rows) and run the whole chunk through execute_luau, datamodel_type
-- "Edit".
--     value    path of the instance the RBX_ANIMSAVES entry (an ObjectValue) points at (the entry is found by its Value, because
--              several entries share the name "Scene")
--     template path of the rig whose skeleton the clip plays on (its bones give R; FanRig_B..D share FanRig_A's skeleton)
--     clips    names of the KeyframeSequences under that entry
-- Example for VOLT's own clip: { value = "ReplicatedStorage.Assets.Rigs.Volt", template = "ReplicatedStorage.Assets.Rigs.Volt",
-- clips = { "Rival_Groove" } }. Re-running a clip replaces its own <Clip>_Fixed and nothing else. Then run chunk 13 to verify.
local JOBS = {
	{
		value = "ReplicatedStorage.Assets.Crowd.FanRig_A",
		template = "ReplicatedStorage.Assets.Crowd.FanRig_A",
		clips = { "Crowd_Groove", "Crowd_Cheer", "Crowd_Dance", "Crowd_FistPump", "Crowd_Jump" },
	},
	{
		value = "ReplicatedStorage.Assets.Rigs.Volt",
		template = "ReplicatedStorage.Assets.Rigs.Volt",
		clips = { "Rival_Wave", "Rival_Bow" },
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
