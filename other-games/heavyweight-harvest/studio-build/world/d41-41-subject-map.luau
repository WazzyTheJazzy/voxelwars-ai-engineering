assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-41-subject-map.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; needs _G.D41 (d41-30, -32))
-- Where in the stage yard a 2 x 5.2 x 2 person overlaps the pumpkin, the display or the platform in the real weigh-in shot (report 140 2D's projection; the rule "never overlap the subject"):
-- a map of x 30..70 (columns) by z -45..45 (rows, north first), '#' = overlaps in at least one of the 8 shots (D 4/8/14/20 at 16:9 and 844 x 390), a digit = the smallest D that overlaps there
-- (1 = D4, 2 = D8, 3 = D14, 4 = D20), '.' = clear. Every 2nd stud (columns) and 2nd row. Read to decide where a walker may cross, and what Fern's home (58, 14) does.
local D41: any = (_G :: any).D41
assert(D41 and D41.subjectAt, "load d41-30 and d41-32 first")
local out = {}
local DS = { ["D4"] = 1, ["D8"] = 2, ["D14"] = 3, ["D20"] = 4 }
table.insert(out, "columns x 30..70 step 2; rows z -45..45 step 3 (north first); digit = smallest D overlapping (1=D4 2=D8 3=D14 4=D20)")
for z = -45, 45, 3 do
	local row = {}
	for x = 30, 70, 2 do
		local hits = D41.subjectAt(x, z, 1)
		local best = 9
		for _, h in hits do
			local d = DS[string.match(h, "^(D%d+)")]
			if d and d < best then
				best = d
			end
		end
		table.insert(row, if best == 9 then "." else tostring(best))
	end
	table.insert(out, string.format("z %4d %s", z, table.concat(row)))
end
for _, id in { "H_FERN", "H_THEO", "H_MABEL", "H_BOARD", "C2", "C5", "C6", "C7", "C8", "C9", "C10" } do
	local m = D41.marks[id]
	table.insert(out, string.format("%-8s (%.1f, %.1f): [%s]", id, m.x, m.z, table.concat(D41.subjectAt(m.x, m.z, m.y), ", ")))
end
return table.concat(out, "\n")
