assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-72-hfern-subject.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: written in the repo, never run in Studio; Edit via execute_luau; READ ONLY; needs d41-30, d41-32 and d5-70)
-- "The subject rule at H_FERN (58, 12) is re-run with d41-42 at D 4, 8, 14 and 20. She must stand behind the pumpkin, never in front" (reports/v2/185 B2). d41-42-zone3.luau does the whole zone-3 restatement
-- for every standing mark (run it unchanged after d5-70: it reads _G.D41.marks, which d5-70 filled from the world, and prints "zone 3 OK, SUBJECT" for a home that overlaps the pumpkin's rectangle).
-- This file answers the question that line leaves open, per mark, per D and per aspect: where is the person on screen (u across, v up), does the body overlap the pumpkin, the display or the platform,
-- and is the person BEHIND the pumpkin (the nearest point of the body is farther from the eye than the farthest corner of the pumpkin's box) or not. Verdicts:
--   clear                 no overlap with any of the three subjects
--   behind the pumpkin    overlaps the pumpkin's rectangle only, and stands beyond its far side (accepted: Fern's home at (58, 14) did so before 4.1, reported apart)
--   FAIL in front         overlaps the pumpkin and is not behind it: the rebase's fallback applies (Fern stays at (58, 14) and only Mabel moves, spacing 6, then 8)
--   FAIL display/platform overlaps the display or the platform
-- Also printed: the angle off the camera axis (horizontal) of the person's centre and of the pumpkin's two side edges, the numbers the rebase quotes (19.7 to 17 degrees for Fern, a D 20 edge near 20,
-- a D 14 edge near 15).
local MARKS = { "H_FERN", "H_THEO", "H_MABEL" }
local DIAMETERS = { 4, 8, 14, 20 }
local ASPECTS = { { "16:9", 16 / 9 }, { "844x390", 844 / 390 } }
local D41: any = (_G :: any).D41
local P: any = (_G :: any).D5Proof
assert(D41 and D41.shot and D41.personRects and D41.subjectAt and P and P.marks, "load d41-30, d41-32 and d5-70-marks-routes first")

local function corners(centre: Vector3, size: Vector3): { Vector3 }
	local t = {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(t, centre + Vector3.new(sx * size.X / 2, sy * size.Y / 2, sz * size.Z / 2))
			end
		end
	end
	return t
end
local function depthRange(cam: CFrame, pts: { Vector3 }): (number, number)
	local lo, hi = math.huge, -math.huge
	for _, p in pts do
		local d = -cam:PointToObjectSpace(p).Z
		lo, hi = math.min(lo, d), math.max(hi, d)
	end
	return lo, hi
end
-- the horizontal angle (degrees) between the camera's axis and the direction to a point, positive to the camera's right
local function signedOff(cam: CFrame, p: Vector3): number
	local look = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z).Unit
	local right = Vector3.new(-look.Z, 0, look.X)
	local to = Vector3.new(p.X - cam.Position.X, 0, p.Z - cam.Position.Z)
	return math.deg(math.atan2(to:Dot(right), to:Dot(look)))
end

local out: { string } = {}
local fails = 0
for _, id in MARKS do
	local m = P.marks[id]
	if not m then
		table.insert(out, id .. ": no FolkMark")
		fails += 1
		continue
	end
	local hits = D41.subjectAt(m.x, m.z, m.y)
	table.insert(out, string.format("%s at (%.2f, %.2f) y %.2f", id, m.x, m.z, m.y))
	local body = corners(Vector3.new(m.x, m.y + 2.6, m.z), Vector3.new(2, 5.2, 2))
	for _, D in DIAMETERS do
		local cam, subjects = D41.shot(D)
		local _, pumpkinFar = depthRange(cam, subjects.pumpkin)
		local personNear, personFar = depthRange(cam, body)
		-- the pumpkin's side edges as seen from the eye: the extreme horizontal angles over its box corners; the one on the person's side is quoted
		local lo, hi = math.huge, -math.huge
		for _, c in subjects.pumpkin do
			local a = signedOff(cam, c)
			lo, hi = math.min(lo, a), math.max(hi, a)
		end
		local personAngle = signedOff(cam, Vector3.new(m.x, m.y + 2.6, m.z))
		local edge = if personAngle >= 0 then hi else -lo
		for _, asp in ASPECTS do
			local r = D41.personRects(m.x, m.z, m.y, D, asp[2])
			local overPumpkin, overOther = false, {}
			local prefix = `D{D} {asp[1]} ` -- subjectAt's hits read "D20 16:9 pumpkin"
			for _, h in hits do
				if string.sub(h, 1, #prefix) == prefix then
					local what = string.sub(h, #prefix + 1)
					if what == "pumpkin" then
						overPumpkin = true
					else
						table.insert(overOther, what)
					end
				end
			end
			local behind = personNear >= pumpkinFar
			local verdict = "clear"
			if #overOther > 0 then
				verdict = "FAIL display/platform: " .. table.concat(overOther, ", ")
			elseif overPumpkin and not behind then
				verdict = "FAIL in front"
			elseif overPumpkin then
				verdict = "behind the pumpkin"
			end
			if string.sub(verdict, 1, 4) == "FAIL" then
				fails += 1
			end
			table.insert(
				out,
				string.format(
					"  D%-2d %-8s | %s | body depth %.1f..%.1f, pumpkin far side %.1f | %.1f deg off axis, pumpkin edge on her side %.1f deg | %s",
					D, asp[1], if r then string.format("u %.2f..%.2f v %.2f..%.2f", r[1], r[2], r[3], r[4]) else "behind the camera", personNear, personFar, pumpkinFar, math.abs(personAngle), edge, verdict
				)
			)
		end
	end
end
table.insert(out, if fails == 0 then "SUBJECT: no mark is in front of the pumpkin or over the display or the platform at D 4, 8, 14 and 20" else `SUBJECT: {fails} FAIL line(s): if H_FERN is among them, Fern stays at (58, 14) and only Mabel moves (spacing 6, then 8): a row change in the install's A04 and Content, not a re-proof`)
return table.concat(out, "\n")
