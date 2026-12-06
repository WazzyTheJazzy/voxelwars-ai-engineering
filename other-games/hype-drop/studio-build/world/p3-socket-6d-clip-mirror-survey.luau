assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, chunk 6d (read-only on templates and RBX_ANIMSAVES; temporary clones only): do the Phase 3 clips keep the left
-- and right limbs on their own sides when applied the way the Animator applies them (every pose except the dropped root Hips pose,
-- translations multiplied by the model scale)? For every keyframe of every clip, the signed lateral separation of LeftUpLeg-RightUpLeg
-- and LeftShoulder-RightShoulder (along Root.RightVector) is compared with the rest pose.
-- Result (2026-10-23, Edit mode): FanRig_A rest leg separation -0.435, shoulders -0.184; VOLT -0.704 / -0.287. In EVERY keyframe of
-- ALL seven clips (Crowd_Groove 149, Cheer 46, Dance 169, FistPump 37, Jump 89 on FanRig_A; Rival_Wave 129, Rival_Bow 185 on Volt)
-- the separation is exactly mirrored (+0.435 / +0.704): the legs and shoulders swap sides (crossed legs, pinched torso).
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local saves = SS.RBX_ANIMSAVES
local fanEntry, voltEntry
for _, c in ipairs(saves:GetChildren()) do
	if c:IsA("ObjectValue") and c.Value == RS.Assets.Crowd.FanRig_A then fanEntry = c end
	if c:IsA("ObjectValue") and c.Value == RS.Assets.Rigs.Volt then voltEntry = c end
end
assert(fanEntry and voltEntry, "RBX_ANIMSAVES entries missing (run chunk 8 first)")
local folder = workspace:FindFirstChild("P3_Bake")
assert(folder, "run chunk 5 first")
local old = folder:FindFirstChild("DiagRig")
if old then old:Destroy() end
local out = {}
local function analyse(template, entry)
	local rig = template:Clone()
	rig.Name = "DiagRig"
	rig.Parent = folder
	rig:PivotTo(CFrame.new(400, 80, 400) * (template.Root.CFrame.Rotation))
	local scale = rig:GetScale()
	local bones = {}
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("Bone") then bones[d.Name] = d end
	end
	local right = rig.Root.CFrame.RightVector
	local function sep(a, b) return (bones[a].TransformedWorldCFrame.Position - bones[b].TransformedWorldCFrame.Position):Dot(right) end
	for _, b in pairs(bones) do b.Transform = CFrame.new() end
	local restLeg, restSho = sep("LeftUpLeg", "RightUpLeg"), sep("LeftShoulder", "RightShoulder")
	out[#out + 1] = string.format("%s: rest leg separation %.3f, shoulder separation %.3f (signed along Root.RightVector)", template.Name, restLeg, restSho)
	for _, clip in ipairs(entry:GetChildren()) do
		if clip:IsA("KeyframeSequence") and clip.Name ~= "Armature|clip0|baselayer" then
			local kfs = clip:GetKeyframes()
			table.sort(kfs, function(a, b) return a.Time < b.Time end)
			local swappedLeg, swappedSho, minLeg, maxLeg = 0, 0, math.huge, -math.huge
			for _, kf in ipairs(kfs) do
				for _, b in pairs(bones) do b.Transform = CFrame.new() end
				local function walk(p)
					local b = bones[p.Name]
					if b and p.Name ~= "Hips" then b.Transform = CFrame.new(p.CFrame.Position * scale) * p.CFrame.Rotation end
					for _, s in ipairs(p:GetSubPoses()) do walk(s) end
				end
				for _, p in ipairs(kf:GetPoses()) do walk(p) end
				local l, s = sep("LeftUpLeg", "RightUpLeg"), sep("LeftShoulder", "RightShoulder")
				if l * restLeg < 0 then swappedLeg += 1 end
				if s * restSho < 0 then swappedSho += 1 end
				minLeg, maxLeg = math.min(minLeg, l), math.max(maxLeg, l)
			end
			out[#out + 1] = string.format("   %-14s keyframes=%3d legs swapped in %3d, shoulders swapped in %3d; leg separation range %.3f .. %.3f", clip.Name,
				#kfs, swappedLeg, swappedSho, minLeg, maxLeg)
		end
	end
	rig:Destroy()
end
analyse(RS.Assets.Crowd.FanRig_A, fanEntry)
analyse(RS.Assets.Rigs.Volt, voltEntry)
return table.concat(out, "\n")
