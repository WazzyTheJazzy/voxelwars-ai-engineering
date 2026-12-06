assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 impostor bake, chunk 6 (read-only on every template and on RBX_ANIMSAVES): find the Crowd_Cheer keyframe where
-- the hands are highest. Edit-mode Animator:StepAnimations does not advance tracks by itself, so the bones are posed directly on a
-- TEMPORARY clone of FanRig_A (Workspace.P3_Bake.PeakProbe, destroyed at the end): for each keyframe every Bone.Transform is set to
-- the Pose CFrame of the same name (poses are nested: Mesh_0 > Hips > ...) and the hand height is read from
-- Bone.TransformedWorldCFrame.
-- Two corrections found while doing it (both verified, see chunks 6c and 6d):
--   1. a direct Bone.Transform is in studs, so the pose translations must be multiplied by the model scale (the Animator does that
--      itself; the first run without it put the hands at y -7..+3 on a 4.5 stud fan);
--   2. the Animator never applies the root Hips pose (Hips.Transform stays identity), so the evaluation skips it.
-- Result: hands plateau at 4.43..4.62 studs across keyframes 16..23; by the sum of both hands keyframe 19 (t 0.747) is the highest.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local template = ReplicatedStorage.Assets.Crowd.FanRig_A
local cheer
for _, entry in ipairs(ServerStorage.RBX_ANIMSAVES:GetChildren()) do
	if entry:IsA("ObjectValue") and entry.Value == template then cheer = entry:FindFirstChild("Crowd_Cheer") end
end
assert(cheer and cheer:IsA("KeyframeSequence"), "Crowd_Cheer KeyframeSequence not found under the FanRig_A entry")

local folder = workspace:FindFirstChild("P3_Bake")
assert(folder, "run chunk 5 first")
local old = folder:FindFirstChild("PeakProbe")
if old then old:Destroy() end
local probe = template:Clone()
probe.Name = "PeakProbe"
probe.Parent = folder
probe:PivotTo(CFrame.new(400, 80, 400) * CFrame.Angles(0, math.pi, 0))
local SCALE = probe:GetScale()

local bones = {}
for _, d in ipairs(probe:GetDescendants()) do
	if d:IsA("Bone") then bones[d.Name] = d end
end

local function pose(keyframe)
	for _, b in pairs(bones) do b.Transform = CFrame.new() end
	local function walk(p)
		local b = bones[p.Name]
		if b and p.Name ~= "Hips" then b.Transform = CFrame.new(p.CFrame.Position * SCALE) * p.CFrame.Rotation end
		for _, sub in ipairs(p:GetSubPoses()) do walk(sub) end
	end
	for _, p in ipairs(keyframe:GetPoses()) do walk(p) end
end

local keyframes = cheer:GetKeyframes()
table.sort(keyframes, function(a, b) return a.Time < b.Time end)
local out = {}
local bestIndex, bestScore, bestSum, bestSumIndex = 0, -math.huge, -math.huge, 0
for i, kf in ipairs(keyframes) do
	pose(kf)
	local ly = bones.LeftHand.TransformedWorldCFrame.Position.Y - 80
	local ry = bones.RightHand.TransformedWorldCFrame.Position.Y - 80
	local score = math.min(ly, ry)
	if score > bestScore then bestScore, bestIndex = score, i end
	if ly + ry > bestSum then bestSum, bestSumIndex = ly + ry, i end
	if i >= 12 and i <= 30 then out[#out + 1] = string.format("%2d t=%.3f L=%.3f R=%.3f", i, kf.Time, ly, ry) end
end
local summary = string.format("by min hand: keyframe %d t=%.3f (%.3f); by hand sum: keyframe %d t=%.3f", bestIndex, keyframes[bestIndex].Time, bestScore,
	bestSumIndex, keyframes[bestSumIndex].Time)
probe:Destroy()
return summary .. "\n" .. table.concat(out, "\n")
