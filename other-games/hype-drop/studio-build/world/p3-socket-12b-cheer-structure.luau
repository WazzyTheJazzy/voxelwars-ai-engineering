assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 12b: READ-ONLY: the structure of a Meshy clip. Crowd_Cheer: Loop true, Priority Action, 46 keyframes
-- 0..1.8667 s (24 fps), every keyframe holds ONE top pose "Mesh_0" (Weight 0, identity: the clip root, no part or bone of that name)
-- with the whole tree beneath it: Mesh_0 > Hips (Weight 1, Linear/In, translation up to a few units, a ~170 degree yaw) > Spine02 >
-- Spine01 > Spine > neck > Head and the arms, and Hips > LeftUpLeg > ... and RightUpLeg > ...; 23 poses per keyframe (Mesh_0 + 22 bones;
-- the 23rd bone of the rig, headfront, has no pose); no KeyframeMarkers.
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local out = {}
local function add(s) out[#out + 1] = s end
local fanEntry
for _, c in ipairs(SS.RBX_ANIMSAVES:GetChildren()) do
	if c:IsA("ObjectValue") and c.Value == RS.Assets.Crowd.FanRig_A then fanEntry = c end
end
local cheer = fanEntry.Crowd_Cheer
add(string.format("Cheer: Loop %s Priority %s AuthoredHipHeight %s children %d", tostring(cheer.Loop), cheer.Priority.Name, tostring(cheer.AuthoredHipHeight), #cheer:GetChildren()))
local kfs = cheer:GetKeyframes()
table.sort(kfs, function(a, b) return a.Time < b.Time end)
add(string.format("first kf time %.4f last kf time %.4f, count %d", kfs[1].Time, kfs[#kfs].Time, #kfs))
local function dump(p, depth, maxDepth)
	local cf = p.CFrame
	local x, y, z = cf:ToOrientation()
	add(string.rep("  ", depth) .. string.format("%s w=%.2f ease=%s/%s pos=(%.3f,%.3f,%.3f) rotDeg=(%.1f,%.1f,%.1f) kids=%d", p.Name, p.Weight, p.EasingStyle.Name, p.EasingDirection.Name, cf.X, cf.Y, cf.Z, math.deg(x), math.deg(y), math.deg(z), #p:GetSubPoses()))
	if depth < maxDepth then
		for _, s in ipairs(p:GetSubPoses()) do dump(s, depth + 1, maxDepth) end
	end
end
add("keyframe 1 children: " .. #kfs[1]:GetChildren())
for _, c in ipairs(kfs[1]:GetChildren()) do add("  child " .. c.Name .. " [" .. c.ClassName .. "]") end
for _, p in ipairs(kfs[1]:GetPoses()) do dump(p, 0, 3) end
-- count poses per keyframe
local counts = {}
local function count(p) local n = 1 for _, s in ipairs(p:GetSubPoses()) do n += count(s) end return n end
for i, kf in ipairs(kfs) do
	local n = 0
	for _, p in ipairs(kf:GetPoses()) do n += count(p) end
	counts[n] = (counts[n] or 0) + 1
end
local cs = {}
for n, c in pairs(counts) do cs[#cs + 1] = n .. " poses x" .. c end
add("poses per keyframe: " .. table.concat(cs, ", "))
-- any KeyframeMarker?
local markers = 0
for _, kf in ipairs(kfs) do for _, c in ipairs(kf:GetChildren()) do if c:IsA("KeyframeMarker") then markers += 1 end end end
add("markers " .. markers)
return table.concat(out, "\n")
