assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 13d: READ-ONLY: do FanRig_B, FanRig_C and FanRig_D share FanRig_A's skeleton exactly (same bone names,
-- same rest CFrames, same model scale)? One _Fixed clip serves all four outfits only if they do.
-- Result (2026-10-23): yes. 23 bones each, 0 missing, 0 extra, rest position difference 0, rest rotation difference 0, scale 0.034615,
-- PivotOffset equal.
local crowd = game.ReplicatedStorage.Assets.Crowd
local function restOf(model)
	local rest = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Bone") then rest[d.Name] = d.CFrame end
	end
	return rest
end
local a = restOf(crowd.FanRig_A)
local out = {}
for _, name in ipairs({ "FanRig_B", "FanRig_C", "FanRig_D" }) do
	local b = restOf(crowd[name])
	local count, missing, worstPos, worstRot = 0, 0, 0, 0
	for boneName, cf in pairs(a) do
		count += 1
		local other = b[boneName]
		if not other then
			missing += 1
		else
			worstPos = math.max(worstPos, (cf.Position - other.Position).Magnitude)
			local _, ang = (cf.Rotation:Inverse() * other.Rotation):ToAxisAngle()
			worstRot = math.max(worstRot, math.deg(math.abs(ang)))
		end
	end
	out[#out + 1] = string.format("%s vs FanRig_A: %d bones, %d missing, extra bones %d, worst rest position difference %.2e studs, worst rest rotation difference %.4f deg, scale %.6f vs %.6f, PivotOffset equal %s",
		name, count, missing, (function() local n = 0 for k in pairs(b) do if not a[k] then n += 1 end end return n end)(), worstPos, worstRot,
		crowd[name]:GetScale(), crowd.FanRig_A:GetScale(), tostring(crowd[name]:GetPivot() == crowd.FanRig_A:GetPivot()))
end
return table.concat(out, "\n")
