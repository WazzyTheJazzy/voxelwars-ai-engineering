-- Read-only: on-screen pixels per stud of height at the field's sign faces, from their audience spots, on an 844x390 phone
-- (the Drop 3 method, ui/v2-d3-99-verify.luau section 3: feet at the spot, the Classic camera 12.5 studs behind a focus 4.5 studs
-- above the feet, yawed at the point, pitched 10 / 15 / 20 degrees down; vertical FOV 70, f = 195 / tan 35 = 278.5 px).
local F = 195 / math.tan(math.rad(35))
local function pxPerStud(feet: Vector3, point: Vector3, pitchDeg: number): number
	local focus = feet + Vector3.new(0, 4.5, 0)
	local flat = Vector3.new(point.X - focus.X, 0, point.Z - focus.Z).Unit
	local p = math.rad(pitchDeg)
	local look = flat * math.cos(p) - Vector3.yAxis * math.sin(p)
	local cam = CFrame.lookAt(focus - look * 12.5, focus)
	local function sy(w: Vector3): number
		local c = cam:PointToObjectSpace(w)
		return 195 - F * (c.Y / -c.Z)
	end
	return math.abs(sy(point - Vector3.yAxis * 0.5) - sy(point + Vector3.yAxis * 0.5))
end
local function line(name: string, feet: Vector3, point: Vector3): string
	local v = {}
	for _, pitch in { 10, 15, 20 } do table.insert(v, string.format("%.1f", pxPerStud(feet, point, pitch))) end
	return string.format("%-58s feet (%.1f, %.1f, %.1f) -> point (%.1f, %.1f, %.1f): px/stud %s", name, feet.X, feet.Y, feet.Z, point.X, point.Y, point.Z, table.concat(v, " / "))
end
local out = {}
local ff = workspace.Map.FestivalField
for _, b in { "WeekRaceBoard", "PrizeRaceBoard" } do
	local face = ff[b].RaceFace
	local z = face.Position.Z
	local rows = Vector3.new(face.Position.X - 0.26, 5.6, z) -- the rows' middle on the face
	local title = Vector3.new(face.Position.X - 0.26, 9.1, z)
	table.insert(out, line(b .. " rows, FieldPath centre", Vector3.new(90, 1, z), rows))
	table.insert(out, line(b .. " rows, FieldPath east edge", Vector3.new(93.5, 1, z), rows))
	table.insert(out, line(b .. " rows, 2 studs from the face", Vector3.new(96.75, 1, z), rows))
	table.insert(out, line(b .. " title, FieldPath east edge", Vector3.new(93.5, 1, z), title))
end
for k = 1, 6 do
	local bed = ff.PrizeBeds["Bed" .. k]
	local sign = bed.BedSign
	local walkZ = -147
	local owner = Vector3.new(sign.Position.X, 2.2, sign.Position.Z)
	table.insert(out, line("Bed" .. k .. " sign owner line, BedWalk centre in front", Vector3.new(sign.Position.X, 1, walkZ), owner))
	table.insert(out, line("Bed" .. k .. " sign owner line, BedWalk 2 studs in front", Vector3.new(sign.Position.X, 1, sign.Position.Z + (if sign.CFrame.LookVector.Z < 0 then -2 else 2)), owner))
end
local arch = ff.Entrance.ArchSign
for _, z in { -53, -48, -40 } do
	table.insert(out, line("ArchSign title from the walk", Vector3.new(90, 1, z), arch.Position))
end
return table.concat(out, "\n")
