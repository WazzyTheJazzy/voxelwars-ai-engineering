assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 14: READ-ONLY proof of <key>_FixedLegs (chunk 11) with the REAL Animator on every keyframe, played side by
-- side with <key>_Fixed on two temporary clones of the template (Workspace.C2_FixCheck at (-900, 80, -900), destroyed at the end). Chunk 6 of this run, extended:
--   structure  keyframe count and times, Loop, Priority, AuthoredHipHeight equal to _Fixed; pose by pose, only the folded bones' poses differ (the largest difference of any other pose is printed)
--   flips      limb-side flips of legs, shoulders, hands and feet along Root.RightVector against the rest pose (expected 0), head cosine, toes (forward cosine, backward count)
--   feet       every foot's height above the rest pose (all Transform identity) and above keyframe 1, its forward offset, and the hip-to-ankle swing, for BOTH clips
--   engine     the Bone.Transform the Animator produced against the formula applied to the ORIGINAL clip's poses of the same moment:
--              R^-1 * C * (R * P) * C^-1 for every non-root bone, and for the folded bones R^-1 * X_h * R * (that), X_h = Hips pose rotation * C; the last keyframe is sampled 0.5 ms early
--   torso/arm  the world position and rotation of the spine, neck, head and both arms (every bone but the legs) equal to _Fixed's at every keyframe
--   hit        the time of the right hand tip's maximum forward reach in both clips
-- Edit KEY, FIRST (the original keyframe the clip starts at) and FOLDED.
local KEY, FIRST = "Rival_Challenge", 7
local FOLDED = { LeftUpLeg = true, RightUpLeg = true }
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local isCrowd = string.sub(KEY, 1, 5) == "Crowd"
local template = if isCrowd then RS.Assets.Crowd.FanRig_A else RS.Assets.Rigs.Volt
local scale = template:GetScale()
local STAGE = Vector3.new(-900, 80, -900)
local YAW = CFrame.Angles(0, math.pi, 0)
local YAW_INVERSE = YAW:Inverse()
local TOE_BACKWARD_COS = -0.1
local TIP = 0.35
local PAIRS = {
	legs = { "LeftUpLeg", "RightUpLeg" },
	shoulders = { "LeftShoulder", "RightShoulder" },
	hands = { "LeftHand", "RightHand" },
	feet = { "LeftFoot", "RightFoot" },
}
local PAIR_ORDER = { "legs", "shoulders", "hands", "feet" }
local TORSO_ARM = { "Spine02", "Spine01", "Spine", "neck", "Head", "headfront", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand" }

local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")
local entry: ObjectValue? = nil
local entries = 0
for _, child in saves:GetChildren() do
	if child:IsA("ObjectValue") and child.Value == template then
		entry = child
		entries += 1
	end
end
assert(entry and entries == 1, "expected exactly one RBX_ANIMSAVES entry for " .. template:GetFullName())
local original = entry:FindFirstChild(KEY) :: KeyframeSequence
local fixed = entry:FindFirstChild(KEY .. "_Fixed") :: KeyframeSequence
local legs = entry:FindFirstChild(KEY .. "_FixedLegs") :: KeyframeSequence
assert(original and fixed and legs, "missing " .. KEY .. ", " .. KEY .. "_Fixed or " .. KEY .. "_FixedLegs")

local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end
local originals = original:GetKeyframes()
table.sort(originals, byTime)
local fixedKeyframes = fixed:GetKeyframes()
table.sort(fixedKeyframes, byTime)
local legsKeyframes = legs:GetKeyframes()
table.sort(legsKeyframes, byTime)
local out = {}
local function add(line: string)
	table.insert(out, line)
end

-- structure: same keyframes and times, and pose by pose only the folded bones differ
assert(#fixedKeyframes == #legsKeyframes, "keyframe counts differ")
local maxDt, differing, otherMax, posesTotal = 0, 0, 0, 0
for index, keyframe in legsKeyframes do
	maxDt = math.max(maxDt, math.abs(keyframe.Time - fixedKeyframes[index].Time))
	local reference: { [string]: CFrame } = {}
	local function collect(pose: Pose)
		reference[pose.Name] = pose.CFrame
		for _, sub in pose:GetSubPoses() do
			collect(sub)
		end
	end
	for _, pose in fixedKeyframes[index]:GetPoses() do
		collect(pose)
	end
	local function compare(pose: Pose)
		posesTotal += 1
		local a, b = reference[pose.Name], pose.CFrame
		local difference = 0
		for i, v in { a:GetComponents() } do
			difference = math.max(difference, math.abs(v - ({ b:GetComponents() })[i]))
		end
		if FOLDED[pose.Name] then
			if difference > 1e-7 then
				differing += 1
			end
		else
			otherMax = math.max(otherMax, difference)
		end
		for _, sub in pose:GetSubPoses() do
			compare(sub)
		end
	end
	for _, pose in keyframe:GetPoses() do
		compare(pose)
	end
end
add(string.format("structure: %s_FixedLegs %d keyframes, Length %.4f s, Loop %s, Priority %s, AuthoredHipHeight %.3f | %s_Fixed %d keyframes, Length %.4f s, Loop %s, Priority %s, AuthoredHipHeight %.3f | keyframe times differ by at most %.2e s",
	KEY, #legsKeyframes, legsKeyframes[#legsKeyframes].Time, tostring(legs.Loop), legs.Priority.Name, legs.AuthoredHipHeight,
	KEY, #fixedKeyframes, fixedKeyframes[#fixedKeyframes].Time, tostring(fixed.Loop), fixed.Priority.Name, fixed.AuthoredHipHeight, maxDt))
add(string.format("poses: %d poses compared; folded bones' poses that differ from _Fixed: %d (of %d); largest difference of any OTHER pose: %.2e", posesTotal, differing, #legsKeyframes * 2, otherMax))

local folder = workspace:FindFirstChild("C2_FixCheck")
if folder then
	folder:Destroy()
end
folder = Instance.new("Folder")
folder.Name = "C2_FixCheck"
folder.Parent = workspace

local function makeRig(name: string, offset: Vector3, sequence: KeyframeSequence)
	local rig = template:Clone()
	rig.Name = name
	rig.Parent = folder
	rig:PivotTo(CFrame.new(STAGE + offset) * template:GetPivot().Rotation)
	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	assert(animator, template.Name .. " has no Animator")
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
	local animation = Instance.new("Animation")
	animation.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
	local track = animator:LoadAnimation(animation)
	track:Play(0, 1, 1)
	local waited = 0
	while track.Length <= 0 and waited < 8 do
		waited += task.wait()
	end
	assert(track.Length > 0, sequence.Name .. " never loaded (" .. waited .. " s)")
	return { rig = rig, animator = animator, bones = bones, restFrame = restFrame, isRootBone = isRootBone, track = track, animation = animation }
end

local ok, err = pcall(function()
	local A = makeRig("FixCheck_Fixed", Vector3.new(0, 0, 0), fixed)
	local B = makeRig("FixCheck_FixedLegs", Vector3.new(12, 0, 0), legs)
	local rootPart = B.rig.PrimaryPart :: BasePart
	local forward, right, up = rootPart.CFrame.LookVector, rootPart.CFrame.RightVector, rootPart.CFrame.UpVector

	local function at(rigInfo, name: string): Vector3
		return rigInfo.bones[name].TransformedWorldCFrame.Position
	end
	-- rest pose (every Transform identity)
	local restSeparation: { [string]: number } = {}
	for key, pair in PAIRS do
		restSeparation[key] = (at(B, pair[1]) - at(B, pair[2])):Dot(right)
	end
	local restToe = { Left = at(B, "LeftToeBase") - at(B, "LeftFoot"), Right = at(B, "RightToeBase") - at(B, "RightFoot") }
	local restFootY = { Left = at(B, "LeftFoot").Y, Right = at(B, "RightFoot").Y }
	local restFootF = { Left = (at(B, "LeftFoot") - at(B, "Hips")):Dot(forward), Right = (at(B, "RightFoot") - at(B, "Hips")):Dot(forward) }

	local function stats()
		return {
			flips = { legs = 0, shoulders = 0, hands = 0, feet = 0 }, toeBack = 0, toeMinForward = 1, toeMinRest = 1, headMin = 1,
			liftMax = { Left = -math.huge, Right = -math.huge }, liftMin = { Left = math.huge, Right = math.huge },
			deltaFirstMax = 0, forwardMax = { Left = -math.huge, Right = -math.huge }, swingMax = 0, leanMax = -math.huge, leanMin = math.huge,
			tipForwardMax = -math.huge, tipForwardTime = 0, tipPlateau = {}, tips = {}, firstFootY = {}, handTop = -math.huge,
		}
	end
	local sA, sB = stats(), stats()
	local rotErr, posErr, applyErr, compared = 0, 0, 0, 0
	local bodyPos, bodyRot, transformRot, transformPos = 0, 0, 0, 0
	local worstBodyBone = ""
	local TRACKS = { { info = A, s = sA }, { info = B, s = sB } }

	for index, keyframe in legsKeyframes do
		local exact = keyframe.Time < A.track.Length - 1e-6
		local t = if exact then keyframe.Time else A.track.Length - 0.0005
		A.track.TimePosition = t
		B.track.TimePosition = t
		A.animator:StepAnimations(0)
		B.animator:StepAnimations(0)
		for _, row in TRACKS do
			local info, s = row.info, row.s
			for _, key in PAIR_ORDER do
				local pair = PAIRS[key]
				if ((at(info, pair[1]) - at(info, pair[2])):Dot(right)) * restSeparation[key] < 0 then
					s.flips[key] += 1
				end
			end
			s.headMin = math.min(s.headMin, (at(info, "headfront") - at(info, "Head")).Unit:Dot(forward))
			for _, side in { "Left", "Right" } do
				local toe = at(info, side .. "ToeBase") - at(info, side .. "Foot")
				local forwardCos = toe.Unit:Dot(forward)
				s.toeMinForward = math.min(s.toeMinForward, forwardCos)
				s.toeMinRest = math.min(s.toeMinRest, toe.Unit:Dot(restToe[side].Unit))
				if forwardCos < TOE_BACKWARD_COS then
					s.toeBack += 1
				end
				local foot = at(info, side .. "Foot")
				local lift = foot.Y - restFootY[side]
				s.liftMax[side] = math.max(s.liftMax[side], lift)
				s.liftMin[side] = math.min(s.liftMin[side], lift)
				if index == 1 then
					s.firstFootY[side] = foot.Y
				end
				s.deltaFirstMax = math.max(s.deltaFirstMax, math.abs(foot.Y - s.firstFootY[side]))
				s.forwardMax[side] = math.max(s.forwardMax[side], (foot - at(info, "Hips")):Dot(forward) - restFootF[side])
				local legVector = foot - at(info, side .. "UpLeg")
				s.swingMax = math.max(s.swingMax, math.abs(math.deg(math.atan2(legVector:Dot(forward), -legVector:Dot(up)))))
			end
			local headVector = at(info, "Head") - at(info, "Hips")
			local lean = math.deg(math.atan2(headVector:Dot(forward), headVector:Dot(up)))
			s.leanMax, s.leanMin = math.max(s.leanMax, lean), math.min(s.leanMin, lean)
			local tip = (info.bones.RightHand.TransformedWorldCFrame * CFrame.new(0, TIP, 0)).Position - at(info, "Hips")
			local tipForward = tip:Dot(forward)
			s.tips[index] = tipForward
			if tipForward > s.tipForwardMax then
				s.tipForwardMax, s.tipForwardTime = tipForward, keyframe.Time
			end
			s.handTop = math.max(s.handTop, at(info, "LeftHand").Y - STAGE.Y, at(info, "RightHand").Y - STAGE.Y)
		end

		-- torso and arms: the same world transforms in both clips (the rigs stand 12 studs apart: compare relative to each rig's own Hips)
		for _, name in TORSO_ARM do
			local ca = A.rig:GetPivot():ToObjectSpace(A.bones[name].TransformedWorldCFrame)
			local cb = B.rig:GetPivot():ToObjectSpace(B.bones[name].TransformedWorldCFrame)
			local d = (ca.Position - cb.Position).Magnitude
			local _, angle = (ca.Rotation:Inverse() * cb.Rotation):ToAxisAngle()
			if d > bodyPos then
				worstBodyBone = name
			end
			bodyPos = math.max(bodyPos, d)
			bodyRot = math.max(bodyRot, math.deg(math.abs(angle)))
		end
		for name, boneB in B.bones do
			if not FOLDED[name] then
				local boneA = A.bones[name]
				local _, angle = (boneA.Transform:Inverse() * boneB.Transform):ToAxisAngle()
				transformRot = math.max(transformRot, math.deg(math.abs(angle)))
				transformPos = math.max(transformPos, (boneA.Transform.Position - boneB.Transform.Position).Magnitude)
			end
		end

		-- engine against the formula (the folded bones with the fold), from the ORIGINAL clip's poses of the same moment
		if exact then
			compared += 1
			local hipsRotation: CFrame? = nil
			for _, pose in originals[FIRST + index - 1]:GetPoses() do
				if pose.Name == "Hips" then
					hipsRotation = pose.CFrame.Rotation
				end
			end
			assert(hipsRotation, "no Hips pose in the original")
			local xh = CFrame.new() * (hipsRotation * YAW)
			local function walk(pose: Pose)
				local bone = B.bones[pose.Name]
				if bone then
					local expected = CFrame.identity
					if not B.isRootBone[pose.Name] then
						local rest = B.restFrame[pose.Name]
						local scaledPose = CFrame.new(pose.CFrame.Position * scale) * pose.CFrame.Rotation
						expected = rest:Inverse() * YAW * (rest * scaledPose) * YAW_INVERSE
						if FOLDED[pose.Name] then
							expected = rest:Inverse() * xh * rest * expected
						end
					end
					local _, angle = (expected:Inverse() * bone.Transform):ToAxisAngle()
					rotErr = math.max(rotErr, math.deg(math.abs(angle)))
					posErr = math.max(posErr, (expected.Position - bone.Transform.Position).Magnitude)
				end
				for _, sub in pose:GetSubPoses() do
					walk(sub)
				end
			end
			for _, pose in originals[FIRST + index - 1]:GetPoses() do
				walk(pose)
			end
			local function walkWritten(pose: Pose)
				local bone = B.bones[pose.Name]
				if bone then
					local written = CFrame.new(pose.CFrame.Position * scale) * pose.CFrame.Rotation
					local _, angle = (written:Inverse() * bone.Transform):ToAxisAngle()
					applyErr = math.max(applyErr, math.deg(math.abs(angle)))
				end
				for _, sub in pose:GetSubPoses() do
					walkWritten(sub)
				end
			end
			for _, pose in keyframe:GetPoses() do
				walkWritten(pose)
			end
		end
	end

	local function plateau(s): string
		local first, last = nil, nil
		for index, keyframe in legsKeyframes do
			if s.tips[index] >= s.tipForwardMax - 0.02 then
				first = first or keyframe.Time
				last = keyframe.Time
			end
		end
		return string.format("%.3f-%.3f s", first, last)
	end
	local function describe(label: string, s): string
		return string.format("%s: flips legs %d, shoulders %d, hands %d, feet %d | head cos min %.3f | toes: backward %d, forward cos min %.2f, cos to rest min %.2f\n    feet above the rest pose: left %.3f..%.3f, right %.3f..%.3f studs; above keyframe 1: at most %.3f; forward of the rest pose: left %.2f, right %.2f; hip-to-ankle swing up to %.1f deg; torso lean %.1f..%.1f deg\n    right hand tip forward reach max %.3f studs at %.3f s (within 0.02 of it: %s); hands max y %.2f",
			label, s.flips.legs, s.flips.shoulders, s.flips.hands, s.flips.feet, s.headMin, s.toeBack, s.toeMinForward, s.toeMinRest,
			s.liftMin.Left, s.liftMax.Left, s.liftMin.Right, s.liftMax.Right, s.deltaFirstMax, s.forwardMax.Left, s.forwardMax.Right, s.swingMax, s.leanMin, s.leanMax,
			s.tipForwardMax, s.tipForwardTime, plateau(s), s.handTop)
	end
	add(describe(KEY .. "_FixedLegs (the new clip)", sB))
	add(describe(KEY .. "_Fixed (for comparison)", sA))
	add(string.format("engine vs formula for _FixedLegs (%d keyframes, the folded bones with the fold): rotation %.3f deg, translation %.2e studs | Transform vs the written pose: %.3f deg", compared, rotErr, posErr, applyErr))
	add(string.format("torso and arms equal to _Fixed at all %d keyframes: world position difference at most %.2e studs (%s), rotation %.4f deg; Bone.Transform of every non-folded bone: rotation %.4f deg, translation %.2e studs", #legsKeyframes, bodyPos, worstBodyBone, bodyRot, transformRot, transformPos))
	for _, row in { A, B } do
		pcall(function()
			row.track:Stop(0)
			row.animator:StepAnimations(0)
			row.track:Destroy()
		end)
		row.animation:Destroy()
	end
end)
folder:Destroy()
if not ok then
	add("ERROR: " .. tostring(err))
end
return table.concat(out, "\n")
