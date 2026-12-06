assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 impostor bake, chunk 6c (temporary clone only): what does the REAL Animator do with a Meshy clip in Edit mode?
-- Method: clone FanRig_A into Workspace.P3_Bake as StepProbe, load the published Crowd_Cheer (rbxassetid://139693873646257, from
-- report 07) onto its Animator, set track.TimePosition by hand and call Animator:StepAnimations (Edit mode does not advance a track
-- by itself, but a hand-set TimePosition plus a step does pose the bones), then compare every Bone.Transform with the raw Pose CFrame
-- of the same name in keyframe 19 of the KeyframeSequence (translation multiplied by the model scale).
-- Findings (2026-10-23, Studio Edit, place "music game"):
--   * every bone's engine Transform equals its pose (rotation within 0.1 degree, translation 0.0000) EXCEPT Hips: the Animator leaves
--     Hips.Transform at identity, i.e. the root Hips pose (a ~170 degree yaw) is never applied;
--   * renaming the MeshPart from Body to Mesh_0 (the clip's root pose name) makes no difference.
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local folder = workspace:FindFirstChild("P3_Bake")
assert(folder, "run chunk 5 first")
local old = folder:FindFirstChild("StepProbe")
if old then old:Destroy() end
local rig = RS.Assets.Crowd.FanRig_A:Clone()
rig.Name = "StepProbe"
rig.Parent = folder
rig:PivotTo(CFrame.new(400, 80, 400) * CFrame.Angles(0, math.pi, 0))
local scale = rig:GetScale()
local bones = {}
for _, d in ipairs(rig:GetDescendants()) do
	if d:IsA("Bone") then
		d.Transform = CFrame.new()
		bones[d.Name] = d
	end
end

local animator = rig.AnimationController.Animator
local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://139693873646257"
local track = animator:LoadAnimation(anim)
track.Priority = Enum.AnimationPriority.Action
track.Looped = false
track:Play(0)
track.TimePosition = 0.747
animator:StepAnimations(0.001)
task.wait(0.2)

local cheer
for _, entry in ipairs(SS.RBX_ANIMSAVES:GetChildren()) do
	if entry:IsA("ObjectValue") and entry.Value == RS.Assets.Crowd.FanRig_A then cheer = entry:FindFirstChild("Crowd_Cheer") end
end
local keyframes = cheer:GetKeyframes()
table.sort(keyframes, function(a, b) return a.Time < b.Time end)
local poses = {}
local function walk(p)
	poses[p.Name] = p.CFrame
	for _, sub in ipairs(p:GetSubPoses()) do walk(sub) end
end
for _, p in ipairs(keyframes[19]:GetPoses()) do walk(p) end

local function angleBetween(a, b)
	local _, ang = (a:Inverse() * b):ToAxisAngle()
	return math.deg(math.abs(ang))
end
local out = {}
local names = {}
for n in pairs(bones) do table.insert(names, n) end
table.sort(names)
for _, n in ipairs(names) do
	local b, p = bones[n], poses[n]
	local isIdentity = angleBetween(b.Transform, CFrame.new()) < 0.01 and b.Transform.Position.Magnitude < 1e-5
	local info = "no pose in the clip"
	if p then
		local scaled = CFrame.new(p.Position * scale) * p.Rotation
		info = string.format("rotDiff(engine vs pose)=%5.1f deg posDiff=%.4f", angleBetween(b.Transform, scaled), (b.Transform.Position - scaled.Position).Magnitude)
	end
	out[#out + 1] = string.format("%-13s engineIdentity=%-5s %s", n, tostring(isIdentity), info)
end
pcall(function() track:Stop(0) end)
anim:Destroy()
rig:Destroy()
return table.concat(out, "\n")
