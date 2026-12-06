assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-47-marks-vs-install.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; needs _G.D41 (d41-30, d41-35) and _G.D41Install (d41-90))
-- The 79 rows typed into d41-90-install.luau against the working table the proofs ran on (_G.D41.marks, d41-35): the same MarkIds, the same x and z, the same Kind, the same yaw (within 0.06 degree).
-- Whatever the proofs (d41-36, d41-42) proved is what the install puts in the world. Lists every difference; "0 differences" is the pass. (The first version of this chunk, numbered 47, printed the table
-- as Lua source for the install and was not saved; this one checks the typed copy.)
local D41: any = (_G :: any).D41
local I: any = (_G :: any).D41Install
assert(D41 and D41.marks and D41.markOrder and I and I.MARKS, "load d41-30, d41-35 and d41-90 first")
local out = {}
local diffs = 0
local rows: { [string]: any } = {}
for _, row in I.MARKS do
	rows[row[1]] = row
end
local function yawDiff(a: number, b: number): number
	return math.abs(((a - b + 540) % 360) - 180)
end
for _, id in D41.markOrder do
	local m = D41.marks[id]
	local row = rows[id]
	if not row then
		diffs += 1
		table.insert(out, id .. ": in the proof table, not in the install")
	else
		local myaw = m.yaw
		if math.abs(m.x - row[2]) > 0.001 or math.abs(m.z - row[3]) > 0.001 or m.kind ~= row[4] or yawDiff(myaw, row[5]) > 0.06 then
			diffs += 1
			table.insert(out, string.format("%s: proof (%.2f, %.2f) %s yaw %.2f; install (%.2f, %.2f) %s yaw %.2f", id, m.x, m.z, m.kind, myaw, row[2], row[3], row[4], row[5]))
		end
	end
end
local n = 0
for id in rows do
	n += 1
	if not D41.marks[id] then
		diffs += 1
		table.insert(out, id .. ": in the install, not in the proof table")
	end
end
table.insert(out, string.format("proof table %d marks, install %d marks, %d differences", #D41.markOrder, n, diffs))
return table.concat(out, "\n")
