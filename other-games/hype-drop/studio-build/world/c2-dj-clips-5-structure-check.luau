assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, run S1 (FD4 DJ moves), chunk 5: read-only structure check of what chunk 1 wrote (Phase 3
-- chunk 4, adapted). For each of the eight FD4 KeyframeSequences in the Clip Editor's DJ entry (found by its
-- ObjectValue.Value): class and name, Loop, Priority, AuthoredHipHeight, children, keyframe times and Length,
-- the pose tree of every keyframe (16 poses, each under its parent part's pose, HumanoidRootPart Weight 0 and
-- every other pose Weight 1), the easing styles used, NaN in any stored CFrame, the loop seam of the looped
-- clips (first and last keyframe poses equal). Then the four published clips' checksums, the other
-- RBX_ANIMSAVES entries as they stand, the authoring rig at rest in ServerStorage.AuthoringRigs, and no
-- leftovers in Workspace. Writes nothing. Run in execute_luau, datamodel_type "Edit".
local ServerStorage = game:GetService("ServerStorage")

local SPECS = { -- key, Loop, Priority, Length (FD4)
	{ "DJ_GrooveRm", true, Enum.AnimationPriority.Action, 1 },
	{ "DJ_HeadBang", true, Enum.AnimationPriority.Action, 1 },
	{ "DJ_Scratch", false, Enum.AnimationPriority.Action2, 1 },
	{ "DJ_CrowdPump", false, Enum.AnimationPriority.Action2, 2 },
	{ "DJ_Wave", false, Enum.AnimationPriority.Action2, 2 },
	{ "DJ_Spin", false, Enum.AnimationPriority.Action2, 2 },
	{ "DJ_VictoryPose", false, Enum.AnimationPriority.Action2, 2 },
	{ "DJ_Bow", false, Enum.AnimationPriority.Action2, 2 },
}
local PUBLISHED = { "DJ_Groove", "DJ_ArmsUp", "DJ_Point", "DJ_Hush" }
local PARENT_OF = { -- pose name -> its parent pose's name (the rig's joint tree)
	LowerTorso = "HumanoidRootPart", UpperTorso = "LowerTorso", Head = "UpperTorso",
	RightUpperArm = "UpperTorso", RightLowerArm = "RightUpperArm", RightHand = "RightLowerArm",
	LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm",
	RightUpperLeg = "LowerTorso", RightLowerLeg = "RightUpperLeg", RightFoot = "RightLowerLeg",
	LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg",
}

local rigs = ServerStorage:FindFirstChild("AuthoringRigs")
local rig = rigs and rigs:FindFirstChild("DJ_R15Rig")
assert(rig, "DJ_R15Rig is not in ServerStorage.AuthoringRigs")
local saves = ServerStorage:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")
local entry = nil
for _, child in saves:GetChildren() do
	if child:IsA("ObjectValue") and child.Value == rig then
		assert(entry == nil, "two RBX_ANIMSAVES entries point at DJ_R15Rig")
		entry = child
	end
end
assert(entry, "no RBX_ANIMSAVES entry has Value = DJ_R15Rig")

local lines = {}
local function add(s: string)
	table.insert(lines, s)
end
local function keyframesOf(sequence: Instance): { Keyframe }
	local out = {}
	for _, kf in sequence:GetChildren() do
		if kf:IsA("Keyframe") then
			table.insert(out, kf)
		end
	end
	table.sort(out, function(a, b)
		return a.Time < b.Time
	end)
	return out
end
local function posesOf(keyframe: Instance): { [string]: Pose }
	local out = {}
	for _, d in keyframe:GetDescendants() do
		if d:IsA("Pose") then
			out[d.Name] = d
		end
	end
	return out
end

local failures = 0
for _, spec in SPECS do
	local key, loop, priority, length = spec[1], spec[2], spec[3], spec[4]
	local sequence = entry:FindFirstChild(key)
	if not sequence or not sequence:IsA("KeyframeSequence") then
		add(key .. ": MISSING or not a KeyframeSequence")
		failures += 1
		continue
	end
	local problems = {}
	local named = 0
	for _, child in entry:GetChildren() do
		if child.Name == key then
			named += 1
		end
	end
	if named ~= 1 then
		table.insert(problems, string.format("%d children named %s", named, key))
	end
	if sequence.Loop ~= loop then
		table.insert(problems, "Loop " .. tostring(sequence.Loop))
	end
	if sequence.Priority ~= priority then
		table.insert(problems, "Priority " .. sequence.Priority.Name)
	end
	local keyframes = keyframesOf(sequence)
	local others = {}
	for _, child in sequence:GetChildren() do
		if not child:IsA("Keyframe") then
			table.insert(others, child.ClassName .. " " .. child.Name)
		end
	end
	local times = {}
	for _, kf in keyframes do
		table.insert(times, string.format("%.4g", kf.Time))
	end
	local last = keyframes[#keyframes]
	if not last or math.abs(last.Time - length) > 1e-6 or keyframes[1].Time ~= 0 then
		table.insert(problems, "keyframes do not run 0 .. " .. length)
	end
	local poseCount, easings, nan, treeBad, weightBad = 0, {}, 0, 0, 0
	for _, kf in keyframes do
		local roots = kf:GetChildren()
		if #roots ~= 1 or roots[1].Name ~= "HumanoidRootPart" or not roots[1]:IsA("Pose") then
			treeBad += 1
		end
		local poses = posesOf(kf)
		local n = 0
		for name, pose in poses do
			n += 1
			if name == "HumanoidRootPart" then
				if pose.Weight ~= 0 then
					weightBad += 1
				end
			else
				if pose.Weight ~= 1 then
					weightBad += 1
				end
				local parent = pose.Parent
				if not parent or parent.Name ~= PARENT_OF[name] then
					treeBad += 1
				end
			end
			local style = pose.EasingStyle.Name .. "/" .. pose.EasingDirection.Name
			easings[style] = (easings[style] or 0) + 1
			for _, v in { pose.CFrame:GetComponents() } do
				if v ~= v or v == math.huge or v == -math.huge then
					nan += 1
				end
			end
		end
		if n ~= 16 then
			treeBad += 1
		end
		poseCount += n
	end
	if treeBad > 0 then
		table.insert(problems, string.format("%d pose tree faults", treeBad))
	end
	if weightBad > 0 then
		table.insert(problems, string.format("%d pose weights off", weightBad))
	end
	if nan > 0 then
		table.insert(problems, string.format("%d NaN or infinite components", nan))
	end
	local seam = "n/a"
	if loop and #keyframes > 1 then
		local a, b = posesOf(keyframes[1]), posesOf(last)
		local worst = 0
		for name, pose in a do
			local other = b[name]
			if not other then
				worst = math.huge
			else
				local ca, cb = { pose.CFrame:GetComponents() }, { other.CFrame:GetComponents() }
				for i = 1, 12 do
					worst = math.max(worst, math.abs(ca[i] - cb[i]))
				end
			end
		end
		seam = string.format("%.6f", worst)
		if worst > 1e-5 then
			table.insert(problems, "loop seam " .. seam)
		end
	end
	local easingList = {}
	for style, count in easings do
		table.insert(easingList, style .. " x" .. count)
	end
	table.sort(easingList)
	if #problems > 0 then
		failures += 1
	end
	add(string.format("%s: %s | %d keyframes [%s], Length %.3f, Loop %s, %s, AuthoredHipHeight %.3f | %d poses (16 per keyframe), root Weight 0 | easing %s | first-last pose difference %s | other children: %s",
		key, if #problems == 0 then "OK" else "PROBLEMS: " .. table.concat(problems, "; "), #keyframes, table.concat(times, ", "), if last then last.Time else -1,
		tostring(sequence.Loop), sequence.Priority.Name, sequence.AuthoredHipHeight, poseCount, table.concat(easingList, ", "), seam,
		if #others == 0 then "none" else table.concat(others, ", ")))
end

-- the four published clips: the same checksum as chunk 1
local function checksum(sequence: Instance): string
	local parts = {}
	for _, kf in keyframesOf(sequence) do
		table.insert(parts, string.format("%.4f", kf.Time))
		local poses = {}
		for _, d in kf:GetDescendants() do
			if d:IsA("Pose") then
				table.insert(poses, d)
			end
		end
		table.sort(poses, function(a, b)
			return a.Name < b.Name
		end)
		for _, pose in poses do
			local comps = { pose.CFrame:GetComponents() }
			for i, v in comps do
				comps[i] = string.format("%.5f", v)
			end
			table.insert(parts, pose.Name .. ":" .. table.concat(comps, ",") .. ":" .. pose.Weight .. ":" .. tostring(pose.EasingStyle))
		end
	end
	local s = table.concat(parts, "|") .. "|" .. tostring((sequence :: any).Loop) .. tostring((sequence :: any).Priority)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (bit32.lshift(h, 24) + h * 403) % 4294967296
	end
	return string.format("%08x", h)
end
local sums = {}
for _, key in PUBLISHED do
	local sequence = entry:FindFirstChild(key)
	table.insert(sums, key .. "=" .. (if sequence then checksum(sequence) else "MISSING"))
end
add("published clips: " .. table.concat(sums, " ") .. " (expected DJ_Groove=3fddfddd DJ_ArmsUp=4ea4d933 DJ_Point=b726da45 DJ_Hush=4bbcb26e)")
local names = {}
for _, child in entry:GetChildren() do
	table.insert(names, child.Name)
end
add(string.format("entry %s (Value %s): %d children: %s", entry:GetFullName(), rig:GetFullName(), #names, table.concat(names, ", ")))

-- the other entries, as they stand now (this run never writes to them)
for _, child in saves:GetChildren() do
	if child ~= entry then
		local value = if child:IsA("ObjectValue") and child.Value then child.Value:GetFullName() else "nil"
		add(string.format("other entry: %s (%s) Value %s, %d children", child.Name, child.ClassName, value, #child:GetChildren()))
	end
end

-- the authoring rig at rest, and no leftovers
local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
local off, scripts = 0, 0
for _, d in rig:GetDescendants() do
	if d.ClassName == "AnimationConstraint" then
		local t = (d :: any).Transform :: CFrame
		off = math.max(off, t.Position.Magnitude, (t.LookVector - Vector3.new(0, 0, -1)).Magnitude)
	elseif d:IsA("LuaSourceContainer") then
		scripts += 1
	end
end
local animator = rig:FindFirstChildOfClass("Humanoid") and rig:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
add(string.format("rig: parent %s, root %s look %s, joint transforms off identity %.5f, scripts %d, playing tracks %d",
	rig.Parent:GetFullName(), tostring(root.Position), tostring(root.CFrame.LookVector), off, scripts, if animator then #animator:GetPlayingAnimationTracks() else -1))
local leftovers = {}
if workspace:FindFirstChild("DJ_R15Rig") then
	table.insert(leftovers, "Workspace.DJ_R15Rig")
end
for _, container in { workspace, ServerStorage, game:GetService("ReplicatedStorage") } do
	for _, d in container:GetDescendants() do
		if (d:IsA("KeyframeSequence") and d.Name == "RestPose") or (d:IsA("Animation") and string.find(d.AnimationId, "^active://") ~= nil) then
			table.insert(leftovers, d:GetFullName())
		end
	end
end
add("leftovers (a DJ rig in Workspace, RestPose sequences, active:// Animations): " .. (if #leftovers == 0 then "none" else table.concat(leftovers, ", ")))
add(string.format("RESULT: %d of %d clips with problems", failures, #SPECS))
return table.concat(lines, "\n")
