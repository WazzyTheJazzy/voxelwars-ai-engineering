assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, probe 0e (read-only, run once): each AnimationConstraint's attachment frames (the C0/C1 the solver uses) and flags.
local rig = workspace.DJ_R15Rig
local root = rig.HumanoidRootPart
local out = {}
local function v3(v) return string.format("(%.4f,%.4f,%.4f)", v.X, v.Y, v.Z) end
local function rot(cf)
	local rx, ry, rz = cf:ToOrientation()
	return string.format("[%.2f,%.2f,%.2f]", math.deg(rx), math.deg(ry), math.deg(rz))
end
local first = true
for _, c in rig:GetDescendants() do
	if c.ClassName == "AnimationConstraint" then
		local a0, a1 = c.Attachment0, c.Attachment1
		local props = ""
		if first then
			first = false
			for _, name in { "IsKinematic", "Enabled", "MaxForce", "MaxTorque", "Transform" } do
				local ok, val = pcall(function() return (c :: any)[name] end)
				props ..= " " .. name .. "=" .. (ok and tostring(val) or "ERR")
			end
		end
		local jointInRoot = root.CFrame:PointToObjectSpace(a0.WorldPosition)
		table.insert(out, string.format("%s %s->%s A0=%s%s A1=%s%s joint=%s kin=%s%s", c.Name, a0.Parent.Name, a1.Parent.Name,
			v3(a0.Position), rot(a0.CFrame), v3(a1.Position), rot(a1.CFrame), v3(jointInRoot), tostring((c :: any).IsKinematic), props))
	end
end
return table.concat(out, "\n")
