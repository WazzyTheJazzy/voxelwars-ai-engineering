-- d41-154-play-tend-take2.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel): the second own tend, from farther back: the own bed's whole BedSign hidden on this client (its parts too,
-- so that no blank board stands in the frame), the camera pulled back to the north side of the walk (25 studs from the giant, FOV 52) and the tend armed 9 s after this call. After the live season clock had been moved to the
-- next day (d41-133, CLOCK 1795348800). Its burst capture started 1.05 s AFTER the tend (the Studio window was fronted late) and its frames show no effect; the sign's brown frame stayed visible (a UnionOperation
-- does not take LocalTransparencyModifier). d41-157 is the third try.
local WB = _G.WB155
local bed1 = workspace.Map.FestivalField.PrizeBeds.Bed1
local sign = bed1:FindFirstChild("BedSign")
if sign then
	for _, d in sign:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
		end
	end
	if sign:IsA("BasePart") then
		sign.LocalTransparencyModifier = 1
	end
end
local out = { WB.look(Vector3.new(116, 3.0, -154), Vector3.new(116, 8.5, -129), 52) }
local du = DateTime.now().UnixTimestampMillis / 1000
WB.tendLog = nil
task.delay(9, function()
	WB.tendLog = WB.ownTend()
end)
table.insert(out, string.format("own tend armed: machine now %.3f; fires at about %.3f; server now %.3f; season clock now %s", du, du + 9.6, workspace:GetServerTimeNow(), tostring(workspace:GetServerTimeNow() + (game:GetService("ReplicatedStorage"):GetAttribute("SeasonClockOffset") or 0))))
return table.concat(out, "\n")
