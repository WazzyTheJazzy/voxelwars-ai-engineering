assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 16: READ-ONLY. On publishing, the Clip Editor rewrote each sequence it published (a clip-root pose
-- "Body", Weight 0, identity, above Hips; an AnimationRigData child; a numeric CollectionService tag), so the fetch-back of chunk 15 compares
-- against an editor-touched copy. This chunk closes the loop against sequences the editor never loaded: every published id is fetched and
-- compared with <key>_Fixed (untouched since chunk 8, matched to the source glb to 0.028 deg in chunk 12):
--   * every bone pose except the two UpLegs must equal _Fixed (rotation, translation, easing, weight);
--   * for a _FixedLegs publish, each UpLeg pose must equal the fold of the _Fixed pose, R_c^-1 * X_h * R_c * pose (X_h = the ORIGINAL's Hips pose
--     rotation * CFrame.Angles(0, pi, 0); chunk 12 matched X_h to the glb exactly and the folded legs to the source to 0.028 deg);
--     for Hoopla_Hype (published _Fixed) the UpLegs must equal _Fixed too;
--   * Hips must be identity (the Animator ignores it) and the only extra pose is the editor's clip root "Body" (Weight 0, identity).
-- GOTCHA found here: KeyframeSequenceProvider:GetKeyframeSequenceAsync caches the instance per asset id for the session, and chunk 15 called
-- :Destroy() on what it fetched, so every later KSP fetch of these ids returns an EMPTY sequence (0 keyframes, any URL form). This chunk
-- fetches through AnimationClipProvider:GetAnimationClipAsync instead (a fresh KeyframeSequence) and never destroys it.
local ACP = game:GetService("AnimationClipProvider")
local saves = game.ServerStorage.RBX_ANIMSAVES
local C = CFrame.Angles(0, math.pi, 0)
local CLIPS = {
	{ key = "Hoopla_Talk", id = 121400055266415, rig = "Hoopla", folded = true },
	{ key = "Hoopla_Gasp", id = 126774037730998, rig = "Hoopla", folded = true },
	{ key = "Hoopla_Hype", id = 134121348724829, rig = "Hoopla", folded = false },
	{ key = "Knox_Block", id = 105144906381429, rig = "Knox", folded = true },
	{ key = "Knox_Talk", id = 87832088869712, rig = "Knox", folded = true },
	{ key = "Knox_Yes", id = 97484469602842, rig = "Knox", folded = true },
}
local function template(name: string): Model
	return (workspace:FindFirstChild(name) or game.ReplicatedStorage.Assets.Rigs:FindFirstChild(name)) :: Model
end
local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end
local function flatten(seq: KeyframeSequence)
	local keyframes = seq:GetKeyframes()
	table.sort(keyframes, byTime)
	local list = {}
	for _, kf in keyframes do
		local poses = {}
		local function walk(p: Pose)
			poses[p.Name] = p
			for _, s in p:GetSubPoses() do
				walk(s)
			end
		end
		for _, p in (kf :: Keyframe):GetPoses() do
			walk(p)
		end
		table.insert(list, { time = (kf :: Keyframe).Time, poses = poses })
	end
	return list
end
local function degrees(a: CFrame, b: CFrame): number
	local _, angle = (a.Rotation:Inverse() * b.Rotation):ToAxisAngle()
	return math.deg(math.abs(angle))
end
local out = {}
for _, clip in CLIPS do
	local rig = template(clip.rig)
	local scale = rig:GetScale()
	local rest: { [string]: CFrame } = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then
			rest[d.Name] = d.CFrame
		end
	end
	local entry
	for _, e in saves:GetChildren() do
		if e:IsA("ObjectValue") and e.Value == rig then
			entry = e
		end
	end
	local fixed = flatten(entry:FindFirstChild(clip.key .. "_Fixed") :: KeyframeSequence)
	local original = flatten(entry:FindFirstChild(clip.key) :: KeyframeSequence)
	local fetchedSeq = ACP:GetAnimationClipAsync("rbxassetid://" .. clip.id) :: KeyframeSequence
	local fetched = flatten(fetchedSeq)
	assert(#fetched == #fixed and #fixed == #original, clip.key .. ": keyframe counts differ")
	local dt, otherRot, otherPos, otherMeta, legRot, legPos, hipsOff, extras, rootBad, compared = 0, 0, 0, 0, 0, 0, 0, {}, 0, 0
	for i, kf in fetched do
		dt = math.max(dt, math.abs(kf.time - fixed[i].time))
		local xh = (original[i].poses.Hips.CFrame.Rotation * C)
		for name, pose in kf.poses do
			local reference = fixed[i].poses[name]
			if not reference then
				extras[name] = true
				if pose.Weight ~= 0 or pose.CFrame ~= CFrame.identity then
					rootBad += 1
				end
				continue
			end
			compared += 1
			if name == "Hips" then
				hipsOff = math.max(hipsOff, degrees(CFrame.identity, pose.CFrame), pose.CFrame.Position.Magnitude)
			end
			local expected = reference.CFrame
			local isLeg = name == "LeftUpLeg" or name == "RightUpLeg"
			if isLeg and clip.folded then
				local rc = rest[name]
				local rcClip = CFrame.new(rc.Position / scale) * rc.Rotation
				expected = rcClip:Inverse() * xh * rcClip * reference.CFrame
				legRot = math.max(legRot, degrees(expected, pose.CFrame))
				legPos = math.max(legPos, (expected.Position - pose.CFrame.Position).Magnitude)
			elseif isLeg then
				legRot = math.max(legRot, degrees(expected, pose.CFrame))
				legPos = math.max(legPos, (expected.Position - pose.CFrame.Position).Magnitude)
			else
				otherRot = math.max(otherRot, degrees(expected, pose.CFrame))
				otherPos = math.max(otherPos, (expected.Position - pose.CFrame.Position).Magnitude)
			end
			if pose.EasingStyle ~= reference.EasingStyle or pose.EasingDirection ~= reference.EasingDirection or math.abs(pose.Weight - reference.Weight) > 1e-6 then
				otherMeta += 1
			end
		end
	end
	local extraNames = {}
	for name in extras do
		table.insert(extraNames, name)
	end
	table.insert(out, string.format("%s %d vs %s_Fixed: %d kf, times max diff %.1e s, %d poses compared | bones other than the UpLegs: rotation max %.3f deg, translation max %.1e | UpLegs %s: rotation max %.3f deg, translation max %.1e | easing/weight mismatches %d | Hips off identity %.3f | extra poses [%s], not Weight-0 identity: %d",
		clip.key, clip.id, clip.key, #fetched, dt, compared, otherRot, otherPos, if clip.folded then "vs the fold of _Fixed" else "vs _Fixed", legRot, legPos, otherMeta, hipsOff,
		table.concat(extraNames, ","), rootBad))
end
return table.concat(out, "\n")
