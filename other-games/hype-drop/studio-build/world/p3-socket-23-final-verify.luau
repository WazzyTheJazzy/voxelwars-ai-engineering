assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (correction run), chunk 23: FINAL READ-ONLY CHECK of everything this run touched and of what it must not touch.
--   1. RBX_ANIMSAVES: every entry with its Value and children (kind, name, keyframes, Loop, Priority) so untouched entries can be compared
--   2. each of the 7 originals against its _Fixed twin: keyframe count, every keyframe time, Loop, Priority, AuthoredHipHeight, poses per
--      keyframe, the largest remaining Hips rotation (originals keep the ~180 degree yaw; the _Fixed Hips is identity), and a digest of all
--      pose CFrames of the _Fixed sequence (re-running chunk 12 must reproduce it exactly)
--   3. the nine character templates: ColorMap, Body parts, bones, scripts (0), scale
--   4. Workspace children, and any instance left over from this run's temporary stages
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local out = {}
local function add(line: string)
	table.insert(out, line)
end

local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "RBX_ANIMSAVES missing")
add("1. ServerStorage.RBX_ANIMSAVES (" .. saves.ClassName .. ")")
for _, entry in saves:GetChildren() do
	local value = "-"
	if entry:IsA("ObjectValue") then
		value = if entry.Value then entry.Value:GetFullName() else "nil"
	end
	local kids = {}
	for _, child in entry:GetChildren() do
		if child:IsA("KeyframeSequence") then
			table.insert(kids, string.format("%s[%d kf, Loop %s, %s]", child.Name, #child:GetKeyframes(), tostring(child.Loop), child.Priority.Name))
		else
			table.insert(kids, child.Name .. "(" .. child.ClassName .. ")")
		end
	end
	add(string.format("   %s (%s) -> %s: %s", entry.Name, entry.ClassName, value, table.concat(kids, "; ")))
end

local function entryFor(value: Instance): ObjectValue
	for _, child in saves:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == value then
			return child
		end
	end
	error("no entry for " .. value:GetFullName())
end
local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end
local function countPoses(pose: Pose): number
	local n = 1
	for _, sub in pose:GetSubPoses() do
		n += countPoses(sub)
	end
	return n
end

add("2. originals against their _Fixed twins")
local CLIPS = {
	{ RS.Assets.Crowd.FanRig_A, "Crowd_Groove" },
	{ RS.Assets.Crowd.FanRig_A, "Crowd_Cheer" },
	{ RS.Assets.Crowd.FanRig_A, "Crowd_Dance" },
	{ RS.Assets.Crowd.FanRig_A, "Crowd_FistPump" },
	{ RS.Assets.Crowd.FanRig_A, "Crowd_Jump" },
	{ RS.Assets.Rigs.Volt, "Rival_Wave" },
	{ RS.Assets.Rigs.Volt, "Rival_Bow" },
}
local allDigest = 0
for _, row in CLIPS do
	local entry = entryFor(row[1])
	local original = entry:FindFirstChild(row[2]) :: KeyframeSequence
	local fixed = entry:FindFirstChild(row[2] .. "_Fixed") :: KeyframeSequence
	assert(original and fixed, "missing " .. row[2])
	local ok, ks = original:GetKeyframes(), fixed:GetKeyframes()
	table.sort(ok, byTime)
	table.sort(ks, byTime)
	local maxDt, posesPerKeyframeOriginal, posesPerKeyframeFixed = 0, 0, 0
	local originalHipsTurn, fixedHipsTurn, fixedHipsMove = 0, 0, 0
	local digest = 0
	for index, keyframe in ks do
		maxDt = math.max(maxDt, math.abs(keyframe.Time - ok[index].Time))
		local function walk(pose: Pose, isFixed: boolean)
			if pose.Name == "Hips" then
				local _, angle = pose.CFrame.Rotation:ToAxisAngle()
				if isFixed then
					fixedHipsTurn = math.max(fixedHipsTurn, math.deg(math.abs(angle)))
					fixedHipsMove = math.max(fixedHipsMove, pose.CFrame.Position.Magnitude)
				else
					originalHipsTurn = math.max(originalHipsTurn, math.deg(math.abs(angle)))
				end
			end
			if isFixed then
				local c = { pose.CFrame:GetComponents() }
				for i, v in c do
					digest += v * (i + (index % 7))
				end
			end
			for _, sub in pose:GetSubPoses() do
				walk(sub, isFixed)
			end
		end
		for _, pose in keyframe:GetPoses() do
			walk(pose, true)
		end
		for _, pose in ok[index]:GetPoses() do
			walk(pose, false)
		end
	end
	for _, pose in ks[1]:GetPoses() do
		posesPerKeyframeFixed += countPoses(pose)
	end
	for _, pose in ok[1]:GetPoses() do
		posesPerKeyframeOriginal += countPoses(pose)
	end
	allDigest += digest
	add(string.format("   %s: %d kf (fixed %d), max keyframe time difference %.6f, Loop %s/%s, Priority %s/%s, AuthoredHipHeight %.3f/%.3f, poses per keyframe %d/%d, Hips yaw left in original %.1f deg, in _Fixed %.4f deg (move %.5f), digest %.4f",
		row[2], #ok, #ks, maxDt, tostring(original.Loop), tostring(fixed.Loop), original.Priority.Name, fixed.Priority.Name, original.AuthoredHipHeight, fixed.AuthoredHipHeight,
		posesPerKeyframeOriginal, posesPerKeyframeFixed, originalHipsTurn, fixedHipsTurn, fixedHipsMove, digest))
end
add(string.format("   DIGEST OF ALL 7 _Fixed SEQUENCES: %.4f", allDigest))

add("3. character templates")
local templates = {}
for _, name in { "FanRig_A", "FanRig_B", "FanRig_C", "FanRig_D", "FanPose_A", "FanPose_B", "FanPose_C", "FanPose_D" } do
	table.insert(templates, RS.Assets.Crowd[name])
end
table.insert(templates, RS.Assets.Rigs.Volt)
for _, template in templates do
	local body = template:FindFirstChild("Body") :: MeshPart
	local appearance = body:FindFirstChildOfClass("SurfaceAppearance")
	local bones, scripts, parts = 0, 0, 0
	for _, d in template:GetDescendants() do
		if d:IsA("Bone") then bones += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("BasePart") then parts += 1 end
	end
	local colorMap = if appearance then appearance.ColorMap else tostring(body.TextureID)
	add(string.format("   %s: ColorMap %s, parts %d, bones %d, scripts %d, scale %.6f, MeshId %s", template:GetFullName():gsub("ReplicatedStorage%.Assets%.", ""), colorMap, parts, bones, scripts, (template :: Model):GetScale(), tostring(body.MeshId)))
end

local kids = {}
for _, child in workspace:GetChildren() do
	table.insert(kids, child.Name)
end
add("4. Workspace children: " .. table.concat(kids, ", "))
local map = workspace:FindFirstChild("Map")
local mapParts = 0
if map then
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") then mapParts += 1 end
	end
end
add("   BaseParts under Workspace.Map: " .. mapParts .. (if map then "" else " (no Map folder)"))
return table.concat(out, "\n")
