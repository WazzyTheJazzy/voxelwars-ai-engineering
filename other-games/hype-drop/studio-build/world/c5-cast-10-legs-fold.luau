assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 10: WRITE (new KeyframeSequences only). world/c2-clip-11-legs-fold-variant.luau, the method unchanged:
-- writes <key>_FixedLegs next to <key>_Fixed = the same clip with the source's PELVIS rotation folded into the two UpLeg bones, so the feet
-- stay planted as in the source while the spine and arms stay exactly as in <key>_Fixed. The Animator never applies the Hips pose (report 10
-- finding 32); the source Hips rotation is recovered from the imported Hips pose P as X_h = P.Rotation * CFrame.Angles(0, pi, 0), and folding
-- it into a Hips child c with rest frame R_c (local to the Hips, clip units) is pose_c' = R_c^-1 * X_h * R_c * pose_c.
-- Changes from c2-clip-11: the template comes from the key prefix (Hoopla / Knox, on the editor stage in Workspace, chunk 6) and no clip is
-- trimmed (first = 1). Run on Knox_Block (Hips pitch up to 38 deg, the same library move as Rival_Challenge) and Knox_Yes (Hips yaw -52..+43:
-- the torso twist; without the fold the feet swivel, chunk 9: toes backward on 20 keyframes) as the brief asks, and on the four others as
-- CANDIDATES to judge by measurement (chunk 11); candidates that are not used are destroyed by a later chunk. <key>_Fixed and the original are
-- only READ (digests printed before and after, asserted equal). Re-running replaces only <key>_FixedLegs.
local JOBS = {
	{ key = "Knox_Block", first = 1, bones = { LeftUpLeg = true, RightUpLeg = true } },
	{ key = "Knox_Yes", first = 1, bones = { LeftUpLeg = true, RightUpLeg = true } },
	{ key = "Knox_Talk", first = 1, bones = { LeftUpLeg = true, RightUpLeg = true } },
	{ key = "Hoopla_Talk", first = 1, bones = { LeftUpLeg = true, RightUpLeg = true } },
	{ key = "Hoopla_Gasp", first = 1, bones = { LeftUpLeg = true, RightUpLeg = true } },
	{ key = "Hoopla_Hype", first = 1, bones = { LeftUpLeg = true, RightUpLeg = true } },
}
local SS = game:GetService("ServerStorage")
local C = CFrame.Angles(0, math.pi, 0)

local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end

local function digestOf(sequence: KeyframeSequence): number
	local keyframes = sequence:GetKeyframes()
	table.sort(keyframes, byTime)
	local digest = 0
	for index, keyframe in keyframes do
		local function walk(pose: Pose)
			for i, v in { pose.CFrame:GetComponents() } do
				digest += v * (i + (index % 7))
			end
			for _, sub in pose:GetSubPoses() do
				walk(sub)
			end
		end
		for _, pose in keyframe:GetPoses() do
			walk(pose)
		end
	end
	return digest
end

local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "RBX_ANIMSAVES missing")
local out = {}
for _, job in JOBS do
	local rigName = string.match(job.key, "^(%a+)_")
	local template = workspace:FindFirstChild(rigName) :: Model
	assert(template and template:IsA("Model"), "Workspace." .. tostring(rigName) .. " missing")
	local scale = template:GetScale()
	local rest: { [string]: CFrame } = {}
	for _, descendant in template:GetDescendants() do
		if descendant:IsA("Bone") then
			rest[descendant.Name] = descendant.CFrame
		end
	end
	local entry: ObjectValue? = nil
	local entries = 0
	for _, child in saves:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == template then
			entry = child
			entries += 1
		end
	end
	assert(entry and entries == 1, "expected exactly one RBX_ANIMSAVES entry for " .. template:GetFullName())
	local original = entry:FindFirstChild(job.key)
	local fixed = entry:FindFirstChild(job.key .. "_Fixed")
	assert(original and original:IsA("KeyframeSequence") and fixed and fixed:IsA("KeyframeSequence"), "missing " .. job.key .. " or " .. job.key .. "_Fixed")
	local before = digestOf(fixed :: KeyframeSequence)
	local originalBefore = digestOf(original :: KeyframeSequence)
	local previous = entry:FindFirstChild(job.key .. "_FixedLegs")
	if previous then
		previous:Destroy()
	end
	local originals = (original :: KeyframeSequence):GetKeyframes()
	table.sort(originals, byTime)
	local variant = (fixed :: KeyframeSequence):Clone()
	variant.Name = job.key .. "_FixedLegs"
	local keyframes = variant:GetKeyframes()
	table.sort(keyframes, byTime)
	assert(job.first + #keyframes - 1 <= #originals, "the window runs past the original")
	local changed = 0
	for k, keyframe in keyframes do
		local hips: CFrame? = nil
		for _, pose in originals[job.first + k - 1]:GetPoses() do
			if pose.Name == "Hips" then
				hips = pose.CFrame
			end
		end
		assert(hips, "no Hips pose in original keyframe " .. (job.first + k - 1))
		local xh = CFrame.new() * (hips.Rotation * C)
		local function walk(pose: Pose)
			if job.bones[pose.Name] then
				local rc = rest[pose.Name]
				local rcClip = CFrame.new(rc.Position / scale) * rc.Rotation
				pose.CFrame = rcClip:Inverse() * xh * rcClip * pose.CFrame
				changed += 1
			end
			for _, sub in pose:GetSubPoses() do
				walk(sub)
			end
		end
		for _, pose in keyframe:GetPoses() do
			walk(pose)
		end
	end
	variant.Parent = entry
	local after = digestOf(fixed :: KeyframeSequence)
	local originalAfter = digestOf(original :: KeyframeSequence)
	table.insert(out, string.format("%s.%s: %d keyframes (%.4f s), %d poses folded, Loop %s, Priority %s, digest %.4f | _Fixed digest %.4f -> %.4f, original %.4f -> %.4f",
		entry.Name, variant.Name, #variant:GetKeyframes(), keyframes[#keyframes].Time, changed, tostring(variant.Loop), variant.Priority.Name, digestOf(variant),
		before, after, originalBefore, originalAfter))
	assert(before == after and originalBefore == originalAfter, "an input sequence changed")
end
return table.concat(out, "\n")
