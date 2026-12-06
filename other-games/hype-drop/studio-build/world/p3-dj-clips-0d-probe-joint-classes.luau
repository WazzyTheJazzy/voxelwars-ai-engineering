assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, probe 0d (read-only, run once): the rig's joint classes (AnimationConstraint + BallSocketConstraint, no Motor6D).
local rig = workspace.DJ_R15Rig
local counts = {}
local out = {}
for _, d in rig:GetDescendants() do
	counts[d.ClassName] = (counts[d.ClassName] or 0) + 1
end
for k, v in counts do table.insert(out, k .. "=" .. v) end
table.sort(out)
local lines = { table.concat(out, ", ") }
for _, d in rig:GetDescendants() do
	if d:IsA("JointInstance") or d:IsA("Constraint") or d.ClassName == "AnimationConstraint" then
		local extra = ""
		if d:IsA("JointInstance") then
			extra = " P0=" .. tostring(d.Part0) .. " P1=" .. tostring(d.Part1)
		elseif d:IsA("Constraint") then
			extra = " A0=" .. tostring(d.Attachment0 and d.Attachment0:GetFullName()) .. " A1=" .. tostring(d.Attachment1 and d.Attachment1:GetFullName())
		end
		table.insert(lines, d.ClassName .. " " .. d:GetFullName() .. extra)
	end
end
return table.concat(lines, "\n")
