assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 11: READ-ONLY. world/c2-clip-14-verify-fixedlegs.luau run for each of the six clips (temporary clones in
-- Workspace.C2_FixCheck at (-900, 80, -900), destroyed at the end): <key>_FixedLegs (chunk 10) and <key>_Fixed played side by side by the REAL
-- Animator on every keyframe. Per clip: structure (only the two UpLeg poses differ), limb-side flips, head, toes, feet (height above the rest pose
-- and above keyframe 1, forward offset, hip-to-ankle swing), the Animator against the formula, torso and arms equal to _Fixed. Added to c2-clip-14:
-- each foot's horizontal slide from its keyframe-1 position and the largest toe yaw away from the facing (degrees), for both clips, to judge
-- which variant keeps the feet planted. The right-hand reach line of c2-clip-14 is dropped (no hit moment is needed here).
local KEYS = { "Knox_Block", "Knox_Yes", "Knox_Talk", "Hoopla_Talk", "Hoopla_Gasp", "Hoopla_Hype" }
local FIRST = 1
local FOLDED = { LeftUpLeg = true, RightUpLeg = true }
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local SS = game:GetService("ServerStorage")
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
local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end
local out = {}
local function add(line: string)
	table.insert(out, line)
end
local folder = workspace:FindFirstChild("C2_FixCheck")
if folder then
	folder:Destroy()
end
folder = Instance.new("Folder")
folder.Name = "C2_FixCheck"
folder.Parent = workspace

local function runKey(KEY: string)
	local template = workspace:FindFirstChild(string.match(KEY, "^(%a+)_") :: string) :: Model
	local scale = template:GetScale()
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
	local originals = original:GetKeyframes()
	table.sort(originals, byTime)
	local fixedKeyframes = fixed:GetKeyframes()
	table.sort(fixedKeyframes, byTime)
	local legsKeyframes = legs:GetKeyframes()
	table.sort(legsKeyframes, byTime)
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
				firstFootLocal = {}, slideMax = 0, toeYawMax = 0,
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
					local footLocal = info.rig:GetPivot():PointToObjectSpace(foot)
					if index == 1 then
						s.firstFootLocal[side] = footLocal
					end
					local slide = footLocal - s.firstFootLocal[side]
					s.slideMax = math.max(s.slideMax, Vector3.new(slide.X, 0, slide.Z).Magnitude)
					s.toeYawMax = math.max(s.toeYawMax, math.abs(math.deg(math.atan2(toe:Dot(right), toe:Dot(forward)))))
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

		local function describe(label: string, s): string
			return string.format("%s: flips legs %d, shoulders %d, hands %d, feet %d | head cos min %.3f | toes: backward %d, forward cos min %.2f, cos to rest min %.2f\n    feet above the rest pose: left %.3f..%.3f, right %.3f..%.3f studs; above keyframe 1: at most %.3f; forward of the rest pose: left %.2f, right %.2f; hip-to-ankle swing up to %.1f deg; torso lean %.1f..%.1f deg\n    feet slide from keyframe 1 up to %.3f studs (horizontal); toe yaw from the facing up to %.1f deg; hands max y %.2f",
				label, s.flips.legs, s.flips.shoulders, s.flips.hands, s.flips.feet, s.headMin, s.toeBack, s.toeMinForward, s.toeMinRest,
				s.liftMin.Left, s.liftMax.Left, s.liftMin.Right, s.liftMax.Right, s.deltaFirstMax, s.forwardMax.Left, s.forwardMax.Right, s.swingMax, s.leanMin, s.leanMax,
				s.slideMax, s.toeYawMax, s.handTop)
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
	if not ok then
		error(err)
	end
end

for _, key in KEYS do
	add("== " .. key)
	local ok, err = pcall(runKey, key)
	if not ok then
		add("ERROR: " .. tostring(err))
	end
end
folder:Destroy()
return table.concat(out, "\n")
