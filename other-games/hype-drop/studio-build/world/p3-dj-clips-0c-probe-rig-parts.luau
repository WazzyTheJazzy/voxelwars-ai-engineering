assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, probe 0c (read-only, run once after chunk 1): part sizes in root space; it found no Motor6D (see 0d).
local rig = workspace.DJ_R15Rig
local root = rig.HumanoidRootPart
local out = {}
local function p(s) table.insert(out, s) end
local function v3(v) return string.format("(%.4f, %.4f, %.4f)", v.X, v.Y, v.Z) end
local function rot(cf)
	local rx, ry, rz = cf:ToOrientation()
	return string.format("[%.2f, %.2f, %.2f]", math.deg(rx), math.deg(ry), math.deg(rz))
end
for _, m in rig:GetDescendants() do
	if m:IsA("Motor6D") then
		local rel = root.CFrame:PointToObjectSpace((m.Part0.CFrame * m.C0).Position)
		p(string.format("%s: P0=%s P1=%s C0=%s%s C1=%s%s jointInRoot=%s", m.Name, m.Part0.Name, m.Part1.Name,
			v3(m.C0.Position), rot(m.C0), v3(m.C1.Position), rot(m.C1), v3(rel)))
	end
end
for _, part in rig:GetChildren() do
	if part:IsA("BasePart") then
		local rel = root.CFrame:ToObjectSpace(part.CFrame)
		p(string.format("PART %s size=%s inRoot=%s%s", part.Name, v3(part.Size), v3(rel.Position), rot(rel)))
	end
end
local hum = rig.Humanoid
p("Animator: " .. tostring(hum:FindFirstChildOfClass("Animator")))
p("RigType: " .. tostring(hum.RigType) .. " HipHeight=" .. hum.HipHeight)
return table.concat(out, "\n")
