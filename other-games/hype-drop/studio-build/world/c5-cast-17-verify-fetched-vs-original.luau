assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 17: READ-ONLY. The third, fully independent leg of the published-content proof: each published id, fetched
-- fresh through AnimationClipProvider, against the mirror-fix formula applied directly to the ORIGINAL imported clip (which neither the fix chunks
-- nor the Clip Editor ever wrote): every non-Hips bone pose must equal R^-1 * C * (R * P) * C^-1 (R = bone rest frame at scale 1, P = original pose,
-- C = CFrame.Angles(0, pi, 0)), and for a _FixedLegs publish the UpLegs must equal Rc^-1 * X_h * Rc * that (X_h = original Hips rotation * C).
-- This covers Hoopla_Hype, whose local Hoopla_Hype_Fixed the Clip Editor rewrote on publishing (chunk 16 could only compare it with itself).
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
	local restClip: { [string]: CFrame } = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then
			restClip[d.Name] = CFrame.new(d.CFrame.Position / scale) * d.CFrame.Rotation
		end
	end
	local entry
	for _, e in saves:GetChildren() do
		if e:IsA("ObjectValue") and e.Value == rig then
			entry = e
		end
	end
	local original = flatten(entry:FindFirstChild(clip.key) :: KeyframeSequence)
	local fetched = flatten(ACP:GetAnimationClipAsync("rbxassetid://" .. clip.id) :: KeyframeSequence)
	assert(#fetched == #original, clip.key .. ": keyframe counts differ")
	local boneRot, bonePos, legRot, compared, missing = 0, 0, 0, 0, 0
	for i, kf in fetched do
		local xh = original[i].poses.Hips.CFrame.Rotation * C
		for name, p in original[i].poses do
			if name == "Hips" then
				continue
			end
			local r = restClip[name]
			local expected = r:Inverse() * C * (r * p.CFrame) * C:Inverse()
			local isLeg = name == "LeftUpLeg" or name == "RightUpLeg"
			if isLeg and clip.folded then
				expected = r:Inverse() * xh * r * expected
			end
			local got = kf.poses[name]
			if not got then
				missing += 1
				continue
			end
			compared += 1
			local deg = degrees(expected, got.CFrame)
			if isLeg then
				legRot = math.max(legRot, deg)
			else
				boneRot = math.max(boneRot, deg)
			end
			bonePos = math.max(bonePos, (expected.Position - got.CFrame.Position).Magnitude)
		end
	end
	table.insert(out, string.format("%s %d vs formula(original %s): %d bone poses, missing %d | non-leg bones rotation max %.3f deg | UpLegs (%s) rotation max %.3f deg | translation max %.1e units",
		clip.key, clip.id, clip.key, compared, missing, boneRot, if clip.folded then "with the fold" else "no fold", legRot, bonePos))
end
return table.concat(out, "\n")
