assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 5: WRITE, REUSABLE. The chunk-12 conjugation of Phase 3
-- (world/p3-socket-12-fix-clip.luau, unchanged formula) plus an optional TRIM WINDOW. For every row of JOBS it writes <key>_Fixed next to the
-- imported clip <key> in the template's own RBX_ANIMSAVES entry (found by its Value) and sets Loop and Priority on both. The original is never
-- touched except for those two properties (chunk 4 already set them). Re-running replaces only <key>_Fixed.
--
-- The fix, per posed bone: with R = the bone's rest CFrame (Bone.CFrame, local to its parent bone, taken at SCALE 1 from a ScaleTo(1) clone of
-- the template), P = the imported pose CFrame and C = CFrame.Angles(0, pi, 0):
--     fixed pose = R^-1 * C * (R * P) * C^-1      (every bone except the root bone)
--     fixed pose = identity                        (the root bone, Hips: the Animator never applies it)
-- Unlike the Phase 3 imports these six have NO clip-root pose (Mesh_0): the top pose of every keyframe is Hips, so 22 poses per keyframe.
--
-- The window: first / last = keyframe indices (1-based, inclusive, in the ORIGINAL's time order). Keyframes outside are destroyed in the
-- clone, the kept ones are re-timed to start at 0 (time - time of keyframe `first`), everything else (easing, weights, names) is kept.
-- A row without first / last keeps the whole clip.
local JOBS = {
	{
		value = "ReplicatedStorage.Assets.Crowd.FanRig_A",
		template = "ReplicatedStorage.Assets.Crowd.FanRig_A",
		clips = {
			-- the claps only: 6.333 s (hands together) to 7.917 s (hands together), two claps, the best loop seam of the claps region
			{ key = "Crowd_Run", loop = true, priority = Enum.AnimationPriority.Action, first = 153, last = 191 },
			-- the whole clip: its first and last keyframes already match (seam 0.079 studs against a 0.198 median per-keyframe step)
			{ key = "Crowd_HandWave", loop = true, priority = Enum.AnimationPriority.Action },
			-- one wave stroke with the hand fully raised: 0.837 s to 1.297 s
			{ key = "Crowd_Sway", loop = true, priority = Enum.AnimationPriority.Movement, first = 21, last = 32 },
		},
	},
	{
		value = "ReplicatedStorage.Assets.Rigs.Volt",
		template = "ReplicatedStorage.Assets.Rigs.Volt",
		clips = {
			-- idle lead-in cut (arm moves 0.125 s after the start), idle tail after the arm is back down cut: 0.250 s to 3.708 s
			{ key = "Rival_Challenge", loop = false, priority = Enum.AnimationPriority.Action, first = 7, last = 90 },
			-- no idle lead-in or tail (motion from the first keyframe, the last 0.17 s move less than 0.06 studs): whole clip
			{ key = "Rival_Spin", loop = false, priority = Enum.AnimationPriority.Action },
			-- the whole clip: its first and last keyframes already match (seam 0.082 studs against a 0.303 median per-keyframe step)
			{ key = "Rival_Dance", loop = true, priority = Enum.AnimationPriority.Action },
		},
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
	local leftover = workspace:FindFirstChild("C2_RestProbe")
	if leftover then
		leftover:Destroy()
	end
	local probe = template:Clone()
	probe.Name = "C2_RestProbe"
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

local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end

local function fixClip(entry: ObjectValue, row, rest: { [string]: CFrame }, isRootBone: { [string]: boolean }): string
	local clipName: string = row.key
	local original = entry:FindFirstChild(clipName)
	assert(original and original:IsA("KeyframeSequence"), "no KeyframeSequence " .. clipName .. " under " .. entry:GetFullName())
	assert(string.sub(clipName, -6) ~= "_Fixed", clipName .. " is already a _Fixed clip")
	local originalSequence = original :: KeyframeSequence
	originalSequence.Loop = row.loop
	originalSequence.Priority = row.priority
	local fixed = originalSequence:Clone()
	fixed.Name = clipName .. "_Fixed"
	fixed.Loop = row.loop
	fixed.Priority = row.priority

	local keyframes = fixed:GetKeyframes()
	table.sort(keyframes, byTime)
	local total = #keyframes
	local first: number = row.first or 1
	local last: number = row.last or total
	assert(first >= 1 and last <= total and first < last, string.format("%s: window %d..%d is not inside 1..%d", clipName, first, last, total))
	local startTime = keyframes[first].Time
	for index, keyframe in keyframes do
		if index < first or index > last then
			keyframe:Destroy()
		end
	end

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
	local kept = 0
	for index, keyframe in keyframes do
		if index >= first and index <= last then
			kept += 1
			for _, pose in keyframe:GetPoses() do
				walk(pose, 0)
			end
			keyframe.Time = keyframe.Time - startTime
		end
	end

	local previous = entry:FindFirstChild(fixed.Name)
	if previous then
		assert(previous:IsA("KeyframeSequence"), entry:GetFullName() .. "." .. fixed.Name .. " exists and is not a KeyframeSequence")
		previous:Destroy()
	end
	fixed.Parent = entry
	local after = fixed:GetKeyframes()
	table.sort(after, byTime)
	return string.format(
		"%s.%s: window %d..%d of %d (source %.4f..%.4f s) -> %d keyframes %.4f..%.4f s, Loop %s, Priority %s (original: Loop %s, %s); per keyframe %.0f bones converted + %.0f root bone zeroed + %.0f clip root kept; dropped Hips pose: up to %.2f units and %.1f deg",
		entry.Name, fixed.Name, first, last, total, startTime, startTime + after[#after].Time, #after, after[1].Time, after[#after].Time, tostring(fixed.Loop), fixed.Priority.Name,
		tostring(originalSequence.Loop), originalSequence.Priority.Name, converted / kept, zeroed / kept, roots / kept, hipsMove, hipsTurn
	)
end

local out = {}
for _, job in JOBS do
	local template = resolve(job.template)
	assert(template:IsA("Model"), job.template .. " is not a Model")
	local entry = findEntry(resolve(job.value))
	local rest, isRootBone = unscaledRest(template :: Model)
	local boneCount = 0
	for _ in rest do
		boneCount += 1
	end
	table.insert(out, string.format("%s: rest frames at scale 1 for %d bones (template scale %.6f), entry %s -> %s", template.Name, boneCount, (template :: Model):GetScale(), entry:GetFullName(), job.value))
	for _, row in job.clips do
		table.insert(out, fixClip(entry, row, rest, isRootBone))
	end
end
return table.concat(out, "\n")
