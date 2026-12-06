assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, run S1 (FD4 DJ moves), chunk 3: stands the authoring rig at home with every joint at
-- rest, then parents it back to ServerStorage.AuthoringRigs. Home: HumanoidRootPart at (200, HipHeight +
-- RootPart.Size.Y / 2, 0) facing +Z, feet on y 0 (Phase 3's home). The rig's joints are kinematic
-- AnimationConstraints: the parts follow a joint only while the rig is in Workspace (the joints read Active
-- false in ServerStorage) and when the Animator steps, and the joints make one rigid assembly, so a part's
-- CFrame cannot be set on its own. The chunk therefore plays a throwaway identity pose on the rig's own
-- Animator in Workspace (one step slightly off rest, one step at rest), reads every part there, stops the
-- track, and proves the result: every joint Transform identity and every joint's two attachments in the
-- same place, measured again after the rig is back in ServerStorage.
-- Run in execute_luau, datamodel_type "Edit". It touches only the rig; the throwaway sequence is never
-- parented and is destroyed. Chunk 2 ends with the same steps.
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local ServerStorage = game:GetService("ServerStorage")

local rigs = ServerStorage:FindFirstChild("AuthoringRigs")
assert(rigs, "ServerStorage.AuthoringRigs is missing")
local rig = rigs:FindFirstChild("DJ_R15Rig") or workspace:FindFirstChild("DJ_R15Rig")
assert(rig and rig:IsA("Model"), "DJ_R15Rig is missing")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
local root = rig:FindFirstChild("HumanoidRootPart")
assert(humanoid and animator and root and root:IsA("BasePart"), "DJ_R15Rig is missing its Humanoid, Animator or HumanoidRootPart")

local JOINTS = { -- child part, joint, parent part (parents first)
	{ "LowerTorso", "Root", "HumanoidRootPart" }, { "UpperTorso", "Waist", "LowerTorso" }, { "Head", "Neck", "UpperTorso" },
	{ "RightUpperArm", "RightShoulder", "UpperTorso" }, { "RightLowerArm", "RightElbow", "RightUpperArm" }, { "RightHand", "RightWrist", "RightLowerArm" },
	{ "LeftUpperArm", "LeftShoulder", "UpperTorso" }, { "LeftLowerArm", "LeftElbow", "LeftUpperArm" }, { "LeftHand", "LeftWrist", "LeftLowerArm" },
	{ "RightUpperLeg", "RightHip", "LowerTorso" }, { "RightLowerLeg", "RightKnee", "RightUpperLeg" }, { "RightFoot", "RightAnkle", "RightLowerLeg" },
	{ "LeftUpperLeg", "LeftHip", "LowerTorso" }, { "LeftLowerLeg", "LeftKnee", "LeftUpperLeg" }, { "LeftFoot", "LeftAnkle", "LeftLowerLeg" },
}
local joints = {}
for _, row in JOINTS do
	local part = rig:FindFirstChild(row[1])
	local joint = part and part:FindFirstChild(row[2])
	assert(joint and joint.ClassName == "AnimationConstraint", "DJ_R15Rig is missing " .. row[1] .. "." .. row[2])
	table.insert(joints, joint)
end
local HOME = CFrame.new(200, humanoid.HipHeight + root.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0)

local function state(): string
	local off, apart = 0, 0
	for _, joint in joints do
		local t = (joint :: any).Transform :: CFrame
		off = math.max(off, t.Position.Magnitude, (t.LookVector - Vector3.new(0, 0, -1)).Magnitude, (t.UpVector - Vector3.new(0, 1, 0)).Magnitude)
		local a0, a1 = joint.Attachment0.WorldCFrame, joint.Attachment1.WorldCFrame
		apart = math.max(apart, (a0.Position - a1.Position).Magnitude, (a0.LookVector - a1.LookVector).Magnitude, (a0.UpVector - a1.UpVector).Magnitude)
	end
	local lowest = math.huge
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") and d ~= root then
			for _, x in { -0.5, 0.5 } do
				for _, y in { -0.5, 0.5 } do
					for _, z in { -0.5, 0.5 } do
						lowest = math.min(lowest, d.CFrame:PointToWorldSpace(d.Size * Vector3.new(x, y, z)).Y)
					end
				end
			end
		end
	end
	return string.format("parent %s, root %s look %s, joint transforms off identity %.5f, joint attachment pairs apart %.5f, lowest part y %.3f, anchored %s, playing tracks %d",
		rig.Parent and rig.Parent:GetFullName() or "nil", tostring(root.Position), tostring(root.CFrame.LookVector), off, apart, lowest, tostring(root.Anchored), #animator:GetPlayingAnimationTracks())
end

local lines = { "before: " .. state() }
local function settle(label: string)
	-- read every part while the rig is in Workspace, so the joints' poses land on the parts
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then
			local _ = d.CFrame
		end
	end
	table.insert(lines, label .. ": " .. state())
end
local function restPose(): boolean
	-- a throwaway sequence: rest at 0 and 0.2, the hips turned 2 degrees at 0.1 so the step moves the joints
	local sequence = Instance.new("KeyframeSequence")
	sequence.Name = "RestPose"
	for _, time in { 0, 0.1, 0.2 } do
		local keyframe = Instance.new("Keyframe")
		keyframe.Time = time
		local poses = { HumanoidRootPart = Instance.new("Pose") }
		poses.HumanoidRootPart.Name = "HumanoidRootPart"
		poses.HumanoidRootPart.Weight = 0
		for _, row in JOINTS do
			local pose = Instance.new("Pose")
			pose.Name = row[1]
			pose.Weight = 1
			if time == 0.1 and row[1] == "LowerTorso" then
				pose.CFrame = CFrame.Angles(0, math.rad(2), 0)
			end
			pose.Parent = poses[row[3]]
			poses[row[1]] = pose
		end
		poses.HumanoidRootPart.Parent = keyframe
		keyframe.Parent = sequence
	end
	local ok, id = pcall(function()
		return KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
	end)
	if not ok then
		table.insert(lines, "RegisterKeyframeSequence failed: " .. tostring(id))
		sequence:Destroy()
		return false
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = animator:LoadAnimation(animation)
	track:Play(0, 1, 1)
	local waited = 0
	while track.Length <= 0 and waited < 5 do
		waited += task.wait()
	end
	local loaded = track.Length > 0
	if loaded then
		track.TimePosition = 0.1
		animator:StepAnimations(0)
		settle("stepped 2 degrees off rest")
		track.TimePosition = 0
		animator:StepAnimations(0)
		settle("stepped at rest")
	end
	track:Stop(0)
	animator:StepAnimations(0)
	settle("track stopped")
	track:Destroy()
	animation:Destroy()
	sequence:Destroy()
	table.insert(lines, string.format("rest pose %s (waited %.2f s)", if loaded then "played" else "NEVER LOADED", waited))
	return loaded
end

for _, track in animator:GetPlayingAnimationTracks() do
	track:Stop(0)
	track:Destroy()
end
rig.Parent = workspace
rig:PivotTo(HOME)
settle("in Workspace at home")
local ok, err = pcall(restPose)
if not ok then
	table.insert(lines, "REST POSE ERROR: " .. tostring(err))
end
for _, joint in joints do
	(joint :: any).Transform = CFrame.identity
end
rig:PivotTo(HOME)
settle("transforms identity, at home, still in Workspace")
rig.Parent = rigs
table.insert(lines, "after: " .. state())
return table.concat(lines, "\n")
