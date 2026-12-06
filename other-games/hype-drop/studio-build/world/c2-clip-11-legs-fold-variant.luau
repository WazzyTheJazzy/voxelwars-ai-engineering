assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 11: WRITE (one new KeyframeSequence), REUSABLE. First written as an optional variant and tested on a
-- temporary sequence (2026-10-26); RUN FOR REAL on the same day at the Game Master's request (issue #1, option (b) of world-builder-2-clip-fix.md), self-contained now
-- (it no longer needs shared.C2Lib). Writes <key>_FixedLegs next to <key>_Fixed: the same clip with the source's PELVIS rotation folded into the two UpLeg bones, so the feet
-- stay planted as in the source animation while the spine and the arms stay exactly as in <key>_Fixed. <key>_Fixed and the original are only READ (their digests are printed
-- before and after). Re-running replaces only <key>_FixedLegs.
--
-- Why: the Animator never applies the root bone's (Hips) pose (report 10 finding 32), so every <key>_Fixed clip plays with an upright, motionless pelvis. Where the
-- source tilts the pelvis a lot the legs, which were animated relative to the tilted pelvis, swing out: in Rival_Challenge the pelvis pitches forward up to 38 degrees
-- (Hips rotation up to 39.5 degrees) and the legs, posed to stay vertical in the source, swing 36-47 degrees forward for 1.5 s and lift 0.65 studs.
-- The source's Hips rotation is recovered exactly from the imported Hips pose P as X_h = P.Rotation * CFrame.Angles(0, pi, 0) (tested against the glb: 0.000 degrees on
-- 7 keyframes), and folding it into a child bone c of the Hips with rest frame R_c (local to the Hips, at scale 1)
--     pose_c' = R_c^-1 * X_h * R_c * pose_c
-- reproduces the world transform that bone would have had with the Hips pose applied (tested on the real rig: every non-Hips bone within 8e-6 studs over 10 keyframes
-- when ALL THREE Hips children (Spine02, LeftUpLeg, RightUpLeg) are folded: chunk 12). Folding only the two legs keeps the feet planted and leaves the torso upright.
-- Yaw: X_h also carries the pelvis yaw (up to 75 degrees in Rival_Dance, where it would turn the legs away from the stage); this chunk folds the whole rotation,
-- so use it only on clips whose pelvis yaw is small (Rival_Challenge: -14..+9 degrees).
--
-- JOBS: key, first (the original keyframe index the _Fixed clip starts at), bones that get the fold.
local JOBS = {
	{ key = "Rival_Challenge", first = 7, bones = { LeftUpLeg = true, RightUpLeg = true } },
}
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local C = CFrame.Angles(0, math.pi, 0)

local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end

-- the same digest as chunk 23 of Phase 3 (sum of every pose component weighted by position and keyframe), to show a sequence was not changed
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
	local isCrowd = string.sub(job.key, 1, 5) == "Crowd"
	local template = if isCrowd then RS.Assets.Crowd.FanRig_A else RS.Assets.Rigs.Volt
	local scale = template:GetScale()
	local rest: { [string]: CFrame } = {} -- Bone.CFrame (local to the parent bone) at the template's own scale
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
				local rcClip = CFrame.new(rc.Position / scale) * rc.Rotation -- the pose wants clip units (scale 1)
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
	table.insert(out, string.format("%s.%s: %d keyframes (%.4f s), %d poses folded, Loop %s, Priority %s, digest %.4f", entry.Name, variant.Name, #variant:GetKeyframes(),
		keyframes[#keyframes].Time, changed, tostring(variant.Loop), variant.Priority.Name, digestOf(variant)))
	table.insert(out, string.format("%s_Fixed digest before %.4f after %.4f, %s digest before %.4f after %.4f (must be equal)", job.key, before, after, job.key, originalBefore, originalAfter))
	assert(before == after and originalBefore == originalAfter, "an input sequence changed")
end
return table.concat(out, "\n")
