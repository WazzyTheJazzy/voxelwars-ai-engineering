assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 6: REUSABLE verification of the <Clip>_Fixed sequences written by chunk 5, with
-- the REAL Animator on temporary clones of the templates at their real scale (Workspace.C2_FixCheck at (-900, 80, -900), destroyed at the end).
-- It is chunk 13 of Phase 3 (world/p3-socket-13-verify-fixed-clips.luau) with two changes: each row names the ORIGINAL keyframe index the _Fixed
-- clip starts at (`first`, 1 when it is not trimmed) so a trimmed clip is compared with the right original keyframes, and the Animator's
-- Bone.Transform is also compared with the _Fixed pose itself.
-- Method: KeyframeSequenceProvider:RegisterKeyframeSequence, an Animation with the returned id, Animator:LoadAnimation, track:Play, wait for
-- track.Length > 0, then for EVERY keyframe set track.TimePosition to the keyframe time and call Animator:StepAnimations(0) (Edit mode does not
-- advance tracks by itself), then read the bones' TransformedWorldCFrame. Per keyframe it checks, against the rest pose of the same clone:
--   flips   the signed left-right separation along Root.RightVector of LeftUpLeg/RightUpLeg (legs), LeftShoulder/RightShoulder,
--           LeftHand/RightHand and LeftFoot/RightFoot keeps the rest sign (a flip = the limbs swapped sides)
--   head    cosine between (headfront - Head) and the template's facing (Root.LookVector: -Z for the fans, +Z for VOLT); must stay > 0
--   toes    the toe vector (ToeBase - Foot) is "backward" when its cosine with the facing is below -0.1; also its smallest cosine to the rest
--   engine  the Bone.Transform the Animator produced against the formula R^-1 * C * (R * P) * C^-1 applied to the ORIGINAL clip's pose P of the
--           same moment (translation x the model scale; Hips identity): worst rotation and translation error (the last keyframe is sampled
--           0.5 ms early so it is not wrapped; it joins the sign checks, not the engine comparison)
--   apply   the Bone.Transform against the _Fixed pose itself (the Animator must apply the written pose 1:1)
--   motion  hand, foot and head heights above the stage floor, forward lean of the head over the hips
-- CONTROL clips are also played in their ORIGINAL form with the same checks, to show the checker sees the mirroring (flips expected).
-- Edit JOBS (value, template, clips = { { key, first } }) and CONTROL.
local JOBS = {
	{
		value = "ReplicatedStorage.Assets.Crowd.FanRig_A",
		template = "ReplicatedStorage.Assets.Crowd.FanRig_A",
		clips = { { key = "Crowd_Run", first = 153 }, { key = "Crowd_HandWave", first = 1 }, { key = "Crowd_Sway", first = 21 } },
	},
	{
		value = "ReplicatedStorage.Assets.Rigs.Volt",
		template = "ReplicatedStorage.Assets.Rigs.Volt",
		clips = { { key = "Rival_Challenge", first = 7 }, { key = "Rival_Spin", first = 1 }, { key = "Rival_Dance", first = 1 } },
	},
}
-- `first` = the ORIGINAL keyframe index the final _Fixed clip starts at (the trim windows of chunk 5). The run on the final clips (twice, 2026-10-26) printed for all
-- six: flips 0/0/0/0 over 567 keyframes, no toe backward, engine vs formula 0.040 deg / <= 2.1e-7 studs, Transform vs written pose 0.040 deg; the six originals as the
-- control (981 keyframes) flipped legs, shoulders, hands and feet in every keyframe and pointed the toes backward.
local CONTROL = { Crowd_Run = true, Crowd_HandWave = true, Crowd_Sway = true, Rival_Challenge = true, Rival_Spin = true, Rival_Dance = true }

local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local STAGE = Vector3.new(-900, 80, -900)
local YAW = CFrame.Angles(0, math.pi, 0)
local YAW_INVERSE = YAW:Inverse()
local TOE_BACKWARD_COS = -0.1
local saves = game:GetService("ServerStorage"):FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")
local PAIRS = {
	legs = { "LeftUpLeg", "RightUpLeg" },
	shoulders = { "LeftShoulder", "RightShoulder" },
	hands = { "LeftHand", "RightHand" },
	feet = { "LeftFoot", "RightFoot" },
}
local PAIR_ORDER = { "legs", "shoulders", "hands", "feet" }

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

local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end

local folder = workspace:FindFirstChild("C2_FixCheck")
if folder then
	folder:Destroy()
end
folder = Instance.new("Folder")
folder.Name = "C2_FixCheck"
folder.Parent = workspace

local function measure(template: Model, entry: ObjectValue, clipName: string, fixed: boolean, first: number): string
	local sequenceName = if fixed then clipName .. "_Fixed" else clipName
	local sequence = entry:FindFirstChild(sequenceName)
	local original = entry:FindFirstChild(clipName)
	assert(sequence and sequence:IsA("KeyframeSequence"), "missing " .. sequenceName)
	assert(original and original:IsA("KeyframeSequence"), "missing " .. clipName)
	local scale = template:GetScale()
	local rig = template:Clone()
	rig.Name = "FixCheck_" .. template.Name
	rig.Parent = folder
	rig:PivotTo(CFrame.new(STAGE) * template:GetPivot().Rotation)
	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	assert(animator, template.Name .. " has no Animator")
	local rootPart = rig.PrimaryPart :: BasePart
	local forward, right = rootPart.CFrame.LookVector, rootPart.CFrame.RightVector

	local bones: { [string]: Bone } = {}
	local restFrame: { [string]: CFrame } = {}
	local isRootBone: { [string]: boolean } = {}
	for _, descendant in rig:GetDescendants() do
		if descendant:IsA("Bone") then
			bones[descendant.Name] = descendant
			restFrame[descendant.Name] = descendant.CFrame
			isRootBone[descendant.Name] = not descendant.Parent:IsA("Bone")
			descendant.Transform = CFrame.identity
		end
	end
	local function at(name: string): Vector3
		return bones[name].TransformedWorldCFrame.Position
	end

	local restSeparation: { [string]: number } = {}
	for key, pair in PAIRS do
		restSeparation[key] = (at(pair[1]) - at(pair[2])):Dot(right)
	end
	local restToe = { Left = at("LeftToeBase") - at("LeftFoot"), Right = at("RightToeBase") - at("RightFoot") }
	local restFootY = { Left = at("LeftFoot").Y, Right = at("RightFoot").Y }
	local restHandY = (at("LeftHand").Y + at("RightHand").Y) / 2 - STAGE.Y
	local restHeadY = at("Head").Y - STAGE.Y
	local restLean = (at("Head") - at("Hips")):Dot(forward)

	local keyframes = sequence:GetKeyframes()
	table.sort(keyframes, byTime)
	local originals = original:GetKeyframes()
	table.sort(originals, byTime)
	local offset = if fixed then first - 1 else 0
	assert(offset + #keyframes <= #originals, "the window runs past the original")

	local animation = Instance.new("Animation")
	local track: AnimationTrack? = nil
	local report = ""
	local ok, err = pcall(function()
		animation.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
		local loaded = animator:LoadAnimation(animation)
		track = loaded
		loaded:Play(0, 1, 1)
		local waited = 0
		while loaded.Length <= 0 and waited < 8 do
			waited += task.wait()
		end
		assert(loaded.Length > 0, sequenceName .. " never loaded (" .. waited .. " s)")

		local flips = { legs = 0, shoulders = 0, hands = 0, feet = 0 }
		local toeBack = { Left = 0, Right = 0 }
		local toeMinCos, toeMinForward, headMinCos = 1, 1, 1
		local rotErr, posErr, compared, unposedErr, applyErr = 0, 0, 0, 0, 0
		local handTop, handsBothUp, footLift, headMin, headMax = -math.huge, -math.huge, -math.huge, math.huge, -math.huge
		local leanMin, leanMax = math.huge, -math.huge
		local sampled = 0

		for index, keyframe in keyframes do
			local exact = keyframe.Time < loaded.Length - 1e-6
			loaded.TimePosition = if exact then keyframe.Time else loaded.Length - 0.0005
			animator:StepAnimations(0)
			sampled += 1
			for _, key in PAIR_ORDER do
				local pair = PAIRS[key]
				local separation = (at(pair[1]) - at(pair[2])):Dot(right)
				if separation * restSeparation[key] < 0 then
					flips[key] += 1
				end
			end
			headMinCos = math.min(headMinCos, (at("headfront") - at("Head")).Unit:Dot(forward))
			for _, side in { "Left", "Right" } do
				local toe = at(side .. "ToeBase") - at(side .. "Foot")
				toeMinCos = math.min(toeMinCos, toe.Unit:Dot(restToe[side].Unit))
				local forwardCos = toe.Unit:Dot(forward)
				toeMinForward = math.min(toeMinForward, forwardCos)
				if forwardCos < TOE_BACKWARD_COS then
					toeBack[side] += 1
				end
				footLift = math.max(footLift, at(side .. "Foot").Y - restFootY[side])
			end
			local leftHandY, rightHandY = at("LeftHand").Y - STAGE.Y, at("RightHand").Y - STAGE.Y
			handTop = math.max(handTop, leftHandY, rightHandY)
			handsBothUp = math.max(handsBothUp, math.min(leftHandY, rightHandY))
			local headY = at("Head").Y - STAGE.Y
			headMin, headMax = math.min(headMin, headY), math.max(headMax, headY)
			local lean = (at("Head") - at("Hips")):Dot(forward)
			leanMin, leanMax = math.min(leanMin, lean), math.max(leanMax, lean)

			if fixed and exact then
				compared += 1
				local posed: { [string]: boolean } = {}
				local function walkOriginal(pose: Pose)
					local bone = bones[pose.Name]
					if bone then
						posed[pose.Name] = true
						local expected = CFrame.identity
						if not isRootBone[pose.Name] then
							local rest = restFrame[pose.Name]
							local scaledPose = CFrame.new(pose.CFrame.Position * scale) * pose.CFrame.Rotation
							expected = rest:Inverse() * YAW * (rest * scaledPose) * YAW_INVERSE
						end
						local _, angle = (expected:Inverse() * bone.Transform):ToAxisAngle()
						rotErr = math.max(rotErr, math.deg(math.abs(angle)))
						posErr = math.max(posErr, (expected.Position - bone.Transform.Position).Magnitude)
					end
					for _, sub in pose:GetSubPoses() do
						walkOriginal(sub)
					end
				end
				for _, pose in originals[offset + index]:GetPoses() do
					walkOriginal(pose)
				end
				local function walkFixed(pose: Pose)
					local bone = bones[pose.Name]
					if bone then
						local written = CFrame.new(pose.CFrame.Position * scale) * pose.CFrame.Rotation
						local _, angle = (written:Inverse() * bone.Transform):ToAxisAngle()
						applyErr = math.max(applyErr, math.deg(math.abs(angle)))
					end
					for _, sub in pose:GetSubPoses() do
						walkFixed(sub)
					end
				end
				for _, pose in keyframe:GetPoses() do
					walkFixed(pose)
				end
				for name, bone in bones do
					if not posed[name] then
						unposedErr = math.max(unposedErr, bone.Transform.Position.Magnitude, (bone.Transform.LookVector - Vector3.new(0, 0, -1)).Magnitude)
					end
				end
			end
		end
		report = string.format(
			"%s [%s, %d keyframes, Length %.3f, Looped %s, Priority %s, original keyframes %d..%d]\n    flips: legs %d, shoulders %d, hands %d, feet %d | head cos min %.3f | toes: backward L%d R%d, forward cos min %.2f, cos to rest min %.2f\n    engine vs formula (%d keyframes): rotation %.3f deg, translation %.2e studs, unposed bone off identity by %.1e | Transform vs written pose: %.3f deg\n    motion (rest -> range): hands max y %.2f (both hands up %.2f; rest %.2f), foot lift max %.2f, head y %.2f..%.2f (rest %.2f), head lean %.2f..%.2f (rest %.2f)",
			sequenceName, if fixed then "FIXED" else "ORIGINAL control", sampled, loaded.Length, tostring(loaded.Looped), loaded.Priority.Name, offset + 1, offset + #keyframes,
			flips.legs, flips.shoulders, flips.hands, flips.feet, headMinCos, toeBack.Left, toeBack.Right, toeMinForward, toeMinCos,
			compared, rotErr, posErr, unposedErr, applyErr,
			handTop, handsBothUp, restHandY, footLift, headMin, headMax, restHeadY, leanMin, leanMax, restLean
		)
	end)
	local liveTrack = track
	if liveTrack then
		pcall(function()
			liveTrack:Stop(0)
			animator:StepAnimations(0)
			liveTrack:Destroy()
		end)
	end
	animation:Destroy()
	rig:Destroy()
	if not ok then
		error(tostring(err))
	end
	return report
end

local out = {}
local okAll, errAll = pcall(function()
	for _, job in JOBS do
		local template = resolve(job.template)
		assert(template:IsA("Model"), job.template .. " is not a Model")
		local entry = findEntry(resolve(job.value))
		local rootPart = (template :: Model).PrimaryPart :: BasePart
		table.insert(out, string.format("== %s (scale %.6f, facing %s, entry %s)", template.Name, (template :: Model):GetScale(), tostring(rootPart.CFrame.LookVector), entry:GetFullName()))
		for _, row in job.clips do
			if CONTROL[row.key] then
				table.insert(out, measure(template :: Model, entry, row.key, false, 1))
			end
			table.insert(out, measure(template :: Model, entry, row.key, true, row.first))
		end
	end
end)
folder:Destroy()
if not okAll then
	table.insert(out, "ERROR: " .. tostring(errAll))
end
return table.concat(out, "\n")
