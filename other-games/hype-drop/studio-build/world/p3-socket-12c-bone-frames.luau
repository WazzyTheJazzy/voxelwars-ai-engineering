assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 12c: READ-ONLY: the bone tree of FanRig_A and VOLT with each bone's rest local CFrame (at the
-- template's own scale) and whether the clip poses it. 23 bones each, 22 posed; "headfront" (a helper bone on the face) has no pose.
-- Hips carries the 180 degree yaw in its rest frame (FanRig_A rot (-1.5, 179.5, -0.5), VOLT (-5.3, -180, 0)); LeftUpLeg and RightUpLeg
-- rest frames carry a 180 degree turn about X (the glTF skeleton's leg convention).
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local out = {}
local function add(s) out[#out + 1] = s end
local function describe(template, entryValue, clipName)
	local entry
	for _, c in ipairs(SS.RBX_ANIMSAVES:GetChildren()) do
		if c:IsA("ObjectValue") and c.Value == entryValue then entry = c end
	end
	local clip = entry[clipName]
	local kfs = clip:GetKeyframes()
	table.sort(kfs, function(a, b) return a.Time < b.Time end)
	local posed = {}
	local function walk(p) posed[p.Name] = true for _, s in ipairs(p:GetSubPoses()) do walk(s) end end
	for _, p in ipairs(kfs[1]:GetPoses()) do walk(p) end
	add(template.Name .. " bones (depth-indented), rest local CFrame at scale " .. template:GetScale())
	local function dump(inst, depth)
		for _, c in ipairs(inst:GetChildren()) do
			if c:IsA("Bone") then
				local x, y, z = c.CFrame:ToOrientation()
				add(string.rep("  ", depth) .. string.format("%s pos=(%.4f,%.4f,%.4f) rotDeg=(%.1f,%.1f,%.1f) posed=%s", c.Name, c.CFrame.X, c.CFrame.Y, c.CFrame.Z, math.deg(x), math.deg(y), math.deg(z), tostring(posed[c.Name] == true)))
				dump(c, depth + 1)
			end
		end
	end
	dump(template.Body, 1)
end
describe(RS.Assets.Crowd.FanRig_A, RS.Assets.Crowd.FanRig_A, "Crowd_Cheer")
describe(RS.Assets.Rigs.Volt, RS.Assets.Rigs.Volt, "Rival_Wave")
return table.concat(out, "\n")
