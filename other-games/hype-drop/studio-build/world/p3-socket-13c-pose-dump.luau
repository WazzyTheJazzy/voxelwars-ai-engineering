assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 13c: DIAGNOSTIC dump (read-only): the 12 CFrame components of every pose of selected keyframes
-- of an original clip and its _Fixed clip, plus each bone's rest CFrame at scale 1, to compare with the glb's own animation data
-- (scratchpad/fix/gt_fistpump.py: for keyframe 14 of Crowd_FistPump the _Fixed rotations equal the glb's G^-1 * L to 0.00-0.14 degrees).
-- The original poses show the problem: LeftUpLeg translation (-12.9, -1.3, -1.7) = the rest side offset mirrored, Hips a ~180 degree yaw;
-- the _Fixed poses have ~0 translation on every non-root bone and an identity Hips.
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local CLIP = "Crowd_FistPump"
local KEYS = { 1, 14, 30 }
local template = RS.Assets.Crowd.FanRig_A
local entry
for _, c in ipairs(SS.RBX_ANIMSAVES:GetChildren()) do
	if c:IsA("ObjectValue") and c.Value == template then entry = c end
end
local scale = template:GetScale()
local out = {}
local function comps(cf)
	local t = { cf:GetComponents() }
	for i, v in ipairs(t) do t[i] = string.format("%.5f", v) end
	return table.concat(t, " ")
end
out[#out + 1] = "REST (scale 1)"
for _, d in ipairs(template:GetDescendants()) do
	if d:IsA("Bone") then
		local cf = CFrame.new(d.CFrame.Position / scale) * d.CFrame.Rotation
		out[#out + 1] = d.Name .. " " .. comps(cf)
	end
end
for _, name in ipairs({ CLIP, CLIP .. "_Fixed" }) do
	local kfs = entry[name]:GetKeyframes()
	table.sort(kfs, function(a, b) return a.Time < b.Time end)
	for _, k in ipairs(KEYS) do
		out[#out + 1] = string.format("%s kf %d t %.4f", name, k, kfs[k].Time)
		local function walk(p)
			out[#out + 1] = p.Name .. " " .. comps(p.CFrame)
			for _, s in ipairs(p:GetSubPoses()) do walk(s) end
		end
		for _, p in ipairs(kfs[k]:GetPoses()) do walk(p) end
	end
end
return table.concat(out, "\n")
