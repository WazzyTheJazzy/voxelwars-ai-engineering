assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 12: EXPERIMENT, run once on temporary objects (a clone of VOLT in Workspace.C2_Experiment, destroyed at
-- the end). It tests the "pelvis fold" for Rival_Challenge: the Animator never applies the root bone's (Hips) pose, so the source's pelvis rotation is lost. Is folding
-- that rotation into the Hips' child bones (Spine02, LeftUpLeg, RightUpLeg) equivalent to applying it?
--   A (the source): Hips.Transform = X_h, every other bone its fixed pose;      B: Hips identity, the three children replaced by  R_c^-1 * X_h * R_c * X_c
-- with X_h = (imported Hips pose rotation) * CFrame.Angles(0, pi, 0) (this map was found by trying 16 candidates against the glb: 0.000 degrees on 7 keyframes) and
-- R_c = the child's rest CFrame at the template's scale. Result (2026-10-26, 10 keyframes of Rival_Challenge_Fixed, Hips rotation 1.6 .. 39.5 degrees): every bone
-- except the Hips itself lands within 7.6e-6 studs of A. The glb's own forward kinematics agree (torso lean 49.7 degrees and left leg swing 8.8 degrees at original
-- keyframe 27: the same as the fold of all three children). Folding all three children gives the source pose, a deep forward bow with the head down (torso 32-50
-- degrees forward for 1.5 s); folding only the two legs keeps the feet planted and the torso upright (chunk 11).
-- Needs shared.C2Lib (chunk 7). Writes nothing outside its own temporary folder.
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local lib = shared.C2Lib
local rig = lib.rig("Volt")
local scale = rig.scale
local C = CFrame.Angles(0, math.pi, 0)
local entry
for _, child in SS.RBX_ANIMSAVES:GetChildren() do
	if child:IsA("ObjectValue") and child.Value == RS.Assets.Rigs.Volt then entry = child end
end
local original = entry.Rival_Challenge:GetKeyframes()
table.sort(original, function(a, b) return a.Time < b.Time end)
local fixed = entry.Rival_Challenge_Fixed:GetKeyframes()
table.sort(fixed, function(a, b) return a.Time < b.Time end)

local stage = workspace:FindFirstChild("C2_Experiment")
if stage then stage:Destroy() end
stage = Instance.new("Folder")
stage.Name = "C2_Experiment"
stage.Parent = workspace
local clone = RS.Assets.Rigs.Volt:Clone()
clone.Name = "ExperimentVolt"
clone.Parent = stage
clone:PivotTo(CFrame.new(-900, 80, -940))
local bones = {}
for _, d in clone:GetDescendants() do
	if d:IsA("Bone") then bones[d.Name] = d end
end
local CHILDREN = { "Spine02", "LeftUpLeg", "RightUpLeg" }
local out = {}
local worstAll = 0
for _, k in { 1, 10, 15, 21, 24, 28, 34, 44, 60, 84 } do
	local first = 7
	local poses = {}
	local function collect(pose)
		poses[pose.Name] = pose.CFrame
		for _, sub in pose:GetSubPoses() do collect(sub) end
	end
	for _, pose in fixed[k]:GetPoses() do collect(pose) end
	local hipsPose
	for _, pose in original[first + k - 1]:GetPoses() do
		if pose.Name == "Hips" then hipsPose = pose.CFrame end
	end
	local Xh = CFrame.new() * (hipsPose.Rotation * C)
	for name, bone in bones do
		bone.Transform = if name == "Hips" then Xh else CFrame.new((poses[name] or CFrame.identity).Position * scale) * (poses[name] or CFrame.identity).Rotation
	end
	local a = {}
	for name, bone in bones do a[name] = bone.TransformedWorldCFrame end
	for name, bone in bones do
		if name == "Hips" then
			bone.Transform = CFrame.identity
		else
			local x = CFrame.new((poses[name] or CFrame.identity).Position * scale) * (poses[name] or CFrame.identity).Rotation
			if table.find(CHILDREN, name) then
				local rc = rig.rest[name]
				x = rc:Inverse() * Xh * rc * x
			end
			bone.Transform = x
		end
	end
	local worst, worstName = 0, ""
	for name, bone in bones do
		if name ~= "Hips" then
			local d = (bone.TransformedWorldCFrame.Position - a[name].Position).Magnitude
			if d > worst then worst, worstName = d, name end
			worstAll = math.max(worstAll, d)
		end
	end
	local _, hipAngle = Xh:ToAxisAngle()
	table.insert(out, string.format("final frame %2d: Hips rotation %.1f deg; folded vs applied: worst bone position error %.2e studs (%s)", k, math.deg(math.abs(hipAngle)), worst, worstName))
end
stage:Destroy()
table.insert(out, string.format("worst over all frames: %.2e studs", worstAll))
return table.concat(out, "\n")
