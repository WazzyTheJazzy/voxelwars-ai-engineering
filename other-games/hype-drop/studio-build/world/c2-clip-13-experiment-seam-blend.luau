assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 13: EXPERIMENT, run once on a temporary sequence (Crowd_Run_BlendTest, destroyed at the end of the chunk).
-- The best pure-trim loop seam of Crowd_Run (keyframes 153..191: first-vs-last J 0.190 studs, V 0.109, bones max 25.5 deg, mean 7.3 deg) is not seamless. Test: blend the
-- last M = 8 keyframes (slerp, weight 0 -> 1) toward the same moment one loop earlier (the converted ORIGINAL keyframes first + j - N, i.e. the 8 keyframes before the window),
-- so the last keyframe equals the first. Result (2026-10-26): seam J 0.000 studs and 0.00 deg, but the velocity mismatch V rises to 0.363 (from 0.109) and the blended
-- keyframes move up to 0.504 studs away from the source poses (clip median step 0.183): not clearly better, so it was NOT applied. Needs shared.C2Lib (chunk 7).
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local lib = shared.C2Lib
local rig = lib.rig("FanRig_A")
local YAW = CFrame.Angles(0, math.pi, 0)
local entry
for _, child in SS.RBX_ANIMSAVES:GetChildren() do
	if child:IsA("ObjectValue") and child.Value == RS.Assets.Crowd.FanRig_A then entry = child end
end
local KEY, FIRST, M = "Crowd_Run", 153, 8
local old = entry:FindFirstChild(KEY .. "_BlendTest")
if old then old:Destroy() end
local originals = entry[KEY]:GetKeyframes()
table.sort(originals, function(a, b) return a.Time < b.Time end)
local tmp = entry[KEY .. "_Fixed"]:Clone()
tmp.Name = KEY .. "_BlendTest"
local keyframes = tmp:GetKeyframes()
table.sort(keyframes, function(a, b) return a.Time < b.Time end)
local N = #keyframes

local function converted(index)
	local map = {}
	local function walk(pose)
		local rc = rig.rest[pose.Name]
		if rc and pose.Name ~= "Hips" then
			local rcClip = CFrame.new(rc.Position / rig.scale) * rc.Rotation
			map[pose.Name] = (rcClip:Inverse() * YAW * (rcClip * pose.CFrame) * YAW:Inverse()).Rotation
		end
		for _, sub in pose:GetSubPoses() do walk(sub) end
	end
	for _, pose in originals[index]:GetPoses() do walk(pose) end
	return map
end

local blended = 0
for j = N - M + 1, N do
	local w = (j - (N - M)) / M
	local partner = converted(FIRST + j - N)
	local function walk(pose)
		local other = partner[pose.Name]
		if other then
			pose.CFrame = pose.CFrame.Rotation:Lerp(other, w)
			blended += 1
		end
		for _, sub in pose:GetSubPoses() do walk(sub) end
	end
	for _, pose in keyframes[j]:GetPoses() do walk(pose) end
end
tmp.Parent = entry
lib.cache = {}
local plain = lib.load(KEY)
local blend = lib.load(KEY, KEY .. "_BlendTest")
local function describe(d, label)
	local J, V = lib.distance(d, lib.POINTS, 1, d.N), lib.velocityMismatch(d, 1, d.N)
	local worstAngle, meanAngle = lib.boneAngles(d, 1, d.N)
	local maxStep = 0
	for k = d.N - M - 1, d.N - 1 do maxStep = math.max(maxStep, lib.distance(d, lib.POINTS, k, k + 1)) end
	return string.format("%s: seam J %.3f studs, V %.3f, bones max %.2f deg mean %.2f deg; largest step inside the last %d keyframes %.3f studs (clip median %.3f)", label, J, V, worstAngle, meanAngle, M + 1, maxStep, d.median)
end
local out = { string.format("blended %d poses (M = %d keyframes of %d)", blended, M, N), describe(plain, "plain Crowd_Run_Fixed"), describe(blend, "blended") }
local worstDev = 0
for k = 1, N do
	local worst = 0
	for _, name in lib.POINTS do worst = math.max(worst, (plain.P[k][name] - blend.P[k][name]).Magnitude) end
	worstDev = math.max(worstDev, worst)
end
table.insert(out, string.format("largest effector deviation of a blended keyframe from the plain one: %.3f studs", worstDev))
tmp:Destroy()
lib.cache = {}
return table.concat(out, "\n")
