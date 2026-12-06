assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 3: READ-ONLY structure probe of the six imported KeyframeSequences
-- (RBX_ANIMSAVES children 6-11). Prints, per clip: keyframe count, first/last time, the spacing of the keyframe times (min / max step, so
-- the 24 fps grid is confirmed), the nested pose tree of the first keyframe (name, weight, easing) and whether every keyframe has the same
-- pose count, any Keyframe children other than Poses (KeyframeMarkers), the translation magnitude of each non-root pose over all keyframes
-- (the source animates none) and the Hips pose range (position and rotation) that the Animator never applies.
local SS = game:GetService("ServerStorage")
local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "RBX_ANIMSAVES missing")
local out = {}
local function add(line: string)
	table.insert(out, line)
end
local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end
local function tree(pose: Pose, depth: number, lines: { string })
	table.insert(lines, string.format("%s%s (w %.2f, %s/%s)", string.rep("  ", depth), pose.Name, pose.Weight, pose.EasingStyle.Name, pose.EasingDirection.Name))
	for _, sub in pose:GetSubPoses() do
		tree(sub, depth + 1, lines)
	end
end
local function countPoses(pose: Pose): number
	local n = 1
	for _, sub in pose:GetSubPoses() do
		n += countPoses(sub)
	end
	return n
end

for index, entry in saves:GetChildren() do
	if index >= 6 and entry:IsA("ObjectValue") then
		for _, sequence in entry:GetChildren() do
			if sequence:IsA("KeyframeSequence") then
				local keyframes = sequence:GetKeyframes()
				table.sort(keyframes, byTime)
				local minStep, maxStep = math.huge, 0
				for i = 2, #keyframes do
					local step = keyframes[i].Time - keyframes[i - 1].Time
					minStep, maxStep = math.min(minStep, step), math.max(maxStep, step)
				end
				local poseCounts, otherChildren, markers = {}, {}, 0
				local maxNonRootTranslation, hipsPosMin, hipsPosMax, hipsTurn = 0, Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge), 0
				for _, keyframe in keyframes do
					local total = 0
					for _, child in keyframe:GetChildren() do
						if child:IsA("Pose") then
							total += countPoses(child)
						elseif child:IsA("KeyframeMarker") then
							markers += 1
						else
							otherChildren[child.ClassName] = (otherChildren[child.ClassName] or 0) + 1
						end
					end
					poseCounts[total] = (poseCounts[total] or 0) + 1
					local function walk(pose: Pose)
						if pose.Name == "Hips" then
							local p = pose.CFrame.Position
							hipsPosMin = Vector3.new(math.min(hipsPosMin.X, p.X), math.min(hipsPosMin.Y, p.Y), math.min(hipsPosMin.Z, p.Z))
							hipsPosMax = Vector3.new(math.max(hipsPosMax.X, p.X), math.max(hipsPosMax.Y, p.Y), math.max(hipsPosMax.Z, p.Z))
							local _, angle = pose.CFrame.Rotation:ToAxisAngle()
							hipsTurn = math.max(hipsTurn, math.deg(math.abs(angle)))
						end
						for _, sub in pose:GetSubPoses() do
							walk(sub)
						end
					end
					for _, pose in keyframe:GetPoses() do
						walk(pose)
					end
				end
				local countText = {}
				for n, c in poseCounts do
					table.insert(countText, string.format("%d poses x %d keyframes", n, c))
				end
				local other = {}
				for class, c in otherChildren do
					table.insert(other, class .. " x" .. c)
				end
				add(string.format("entry %d %s: %d keyframes %.4f..%.4f s, step %.5f..%.5f (1/24 = %.5f), Loop %s, %s, AuthoredHipHeight %.3f; %s; markers %d; other keyframe children: %s",
					index, sequence.Name, #keyframes, keyframes[1].Time, keyframes[#keyframes].Time, minStep, maxStep, 1 / 24, tostring(sequence.Loop), sequence.Priority.Name, sequence.AuthoredHipHeight,
					table.concat(countText, ", "), markers, if #other == 0 then "none" else table.concat(other, ", ")))
				add(string.format("    Hips pose in the import (never applied by the Animator): position min (%.2f, %.2f, %.2f) max (%.2f, %.2f, %.2f), rotation up to %.1f deg",
					hipsPosMin.X, hipsPosMin.Y, hipsPosMin.Z, hipsPosMax.X, hipsPosMax.Y, hipsPosMax.Z, hipsTurn))
				if index == 8 then
					local lines = {}
					for _, pose in keyframes[1]:GetPoses() do
						tree(pose, 0, lines)
					end
					add("    pose tree of keyframe 1 (entry 8):\n    " .. table.concat(lines, "\n    "))
				end
			end
		end
	end
end
return table.concat(out, "\n")
