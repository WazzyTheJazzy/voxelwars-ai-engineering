assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-31-lib-selftest.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; needs _G.D41 from d41-30)
-- Does the new leg proof reproduce report 140's numbers for its five stroll loops (every leg planner Success at ratio 1.000, chord 0, body clear; nearest decor L1 3.9, L2 2.5, L3 2.5, L4 2.5)?
-- Runs the loops' legs in the pre-opening dressing the place stands in, and reports the floor under each waypoint.
local D41: any = (_G :: any).D41
assert(D41, "run d41-30-proof-lib first")
local LOOPS = {
	L1 = { { -30, -41.5 }, { -22, -41.5 }, { 3, -41.5 }, { 28, -41.5 }, { 43, -41.5 }, { 43, -31 }, { 18, -31 }, { -7, -31 }, { -30, -31 } },
	L2 = { { -28, -12 }, { -28, -3.5 }, { -28, 8 }, { -10, 8 }, { -10, -12 } },
	L3 = { { -30, 41.5 }, { -6, 41.5 }, { 18, 41.5 }, { 43, 41.5 }, { 43, 31 }, { 18, 31 }, { -7, 31 }, { -30, 31 } },
	L4 = { { 34, 20 }, { 44, 27 }, { 54, 34 }, { 47, 39 }, { 40, 33 }, { 34, 27 } },
}
local out = {}
local t0 = os.clock()
local floors = {}
for name, wps in LOOPS do
	local pts = {}
	for i, w in wps do
		local f, inst = D41.floorAt(w[1], w[2])
		assert(f, "no floor under " .. name .. " " .. i)
		pts[i] = f
		floors[string.format("%.2f %s", f.Y, inst.Name)] = (floors[string.format("%.2f %s", f.Y, inst.Name)] or 0) + 1
	end
	local fails, worstRatio, minDecor = 0, 0, math.huge
	for i = 1, #pts do
		local j = if i == #pts then 1 else i + 1
		local r = D41.leg(`{name}_{i}`, pts[i], pts[j])
		if not r.pass then
			fails += 1
			table.insert(out, D41.legLine(r))
		end
		worstRatio = math.max(worstRatio, r.ratio)
		minDecor = math.min(minDecor, r.decor or math.huge)
		if not r.pass or i <= 2 then
			table.insert(out, "   " .. D41.legLine(r))
		end
	end
	table.insert(out, string.format("%s: %d legs, %d failing, worst ratio %.3f, nearest decor %.1f", name, #pts, fails, worstRatio, minDecor))
end
local fl = {}
for k, v in floors do
	table.insert(fl, k .. " x" .. v)
end
table.sort(fl)
table.insert(out, "floors under the waypoints: " .. table.concat(fl, "; "))
table.insert(out, string.format("%.1f s", os.clock() - t0))
return table.concat(out, "\n")
